#include <QtQuickTest>

#include <QDir>
#include <QFile>
#include <QHash>
#include <QPointer>
#include <QFileInfo>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonParseError>
#include <QJsonObject>
#include <QQmlComponent>
#include <QQmlContext>
#include <QQmlEngine>
#include <QQmlPropertyMap>
#include <QRegularExpression>
#include <QSet>
#include <QStringList>
#include <QUrl>
#include <QVariantMap>
#include <QVariantList>
#include <utility>

class SharedGlobalSettingsFixture final : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QVariantMap snapshot READ snapshot NOTIFY snapshotChanged)

public:
    explicit SharedGlobalSettingsFixture(QObject *parent = nullptr)
        : QObject(parent)
    {
    }

    QVariantMap snapshot() const
    {
        return m_snapshot;
    }

    bool publish(QVariantMap snapshot, QString *diagnostic = nullptr)
    {
        const QString appearance = snapshot.value(QStringLiteral("appearance.mode")).toString();
        if (appearance != QStringLiteral("light") && appearance != QStringLiteral("dark")) {
            if (diagnostic) {
                *diagnostic = QStringLiteral("Global setting 'appearance.mode' must be 'light' or 'dark'.");
            }
            return false;
        }
        if (!snapshot.value(QStringLiteral("revision")).canConvert<int>()) {
            if (diagnostic) {
                *diagnostic = QStringLiteral("Global settings snapshot requires an integer revision.");
            }
            return false;
        }
        if (diagnostic) {
            diagnostic->clear();
        }
        if (m_snapshot == snapshot) {
            return true;
        }

        m_snapshot = std::move(snapshot);
        emit snapshotChanged(m_snapshot);
        return true;
    }

signals:
    void snapshotChanged(const QVariantMap &snapshot);

private:
    QVariantMap m_snapshot;
};

class EngineGlobalSettingsSnapshot final : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QVariantMap snapshot READ snapshot NOTIFY snapshotChanged)

public:
    explicit EngineGlobalSettingsSnapshot(
        SharedGlobalSettingsFixture *source,
        QObject *parent = nullptr
    )
        : QObject(parent)
    {
        connect(source, &SharedGlobalSettingsFixture::snapshotChanged,
                this, &EngineGlobalSettingsSnapshot::setSnapshot);
        setSnapshot(source->snapshot());
    }

    QVariantMap snapshot() const
    {
        return m_snapshot;
    }

public slots:
    void setSnapshot(const QVariantMap &snapshot)
    {
        if (m_snapshot == snapshot) {
            return;
        }

        m_snapshot = snapshot;
        emit snapshotChanged(m_snapshot);
    }

signals:
    void snapshotChanged(const QVariantMap &snapshot);

private:
    QVariantMap m_snapshot;
};

class ComponentSfxDispatcherFixture final : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QVariantList events READ events NOTIFY eventsChanged)

public:
    explicit ComponentSfxDispatcherFixture(QObject *parent = nullptr)
        : QObject(parent)
    {
    }

    QVariantList events() const
    {
        return m_events;
    }

    Q_INVOKABLE bool dispatch(const QString &eventId, const QVariantMap &context)
    {
        if (!eventId.startsWith(QStringLiteral("n0.sfx."))) {
            return false;
        }
        m_events.append(QVariantMap{
            {QStringLiteral("eventId"), eventId},
            {QStringLiteral("context"), context}
        });
        emit eventsChanged();
        return true;
    }

    Q_INVOKABLE void clear()
    {
        if (m_events.isEmpty()) {
            return;
        }
        m_events.clear();
        emit eventsChanged();
    }

signals:
    void eventsChanged();

private:
    QVariantList m_events;
};

namespace {

bool verifyCrossEngineGlobalSnapshot(
    QQmlEngine *firstEngine,
    QString *diagnostic,
    QString *invalidUpdateDiagnostic
)
{
    SharedGlobalSettingsFixture sharedSource;
    if (!sharedSource.publish({
            {QStringLiteral("appearance.mode"), QStringLiteral("dark")},
            {QStringLiteral("revision"), 1}
        })) {
        *diagnostic = QStringLiteral("Could not publish the initial valid global settings snapshot.");
        return false;
    }

    auto *firstSnapshot = new EngineGlobalSettingsSnapshot(&sharedSource, firstEngine);
    QQmlEngine secondEngine;
    auto *secondSnapshot = new EngineGlobalSettingsSnapshot(&sharedSource, &secondEngine);

    firstEngine->rootContext()->setContextProperty(
        QStringLiteral("globalSettings"), firstSnapshot
    );
    secondEngine.rootContext()->setContextProperty(
        QStringLiteral("globalSettings"), secondSnapshot
    );

    const QByteArray observerQml = R"(
        import QtQml
        QtObject {
            property var observed: globalSettings.snapshot
        }
    )";

    QQmlComponent firstObserverComponent(firstEngine);
    firstObserverComponent.setData(observerQml, QUrl(QStringLiteral("qrc:/first-settings-observer.qml")));
    QObject *firstObserver = firstObserverComponent.create(firstEngine->rootContext());
    if (!firstObserver) {
        *diagnostic = QStringLiteral(
            "First QML engine could not create its settings observer (status %1): %2"
        ).arg(static_cast<int>(firstObserverComponent.status()))
         .arg(firstObserverComponent.errorString());
        return false;
    }
    firstObserver->setParent(firstEngine);

    QQmlComponent secondObserverComponent(&secondEngine);
    secondObserverComponent.setData(observerQml, QUrl(QStringLiteral("qrc:/second-settings-observer.qml")));
    QObject *secondObserver = secondObserverComponent.create(secondEngine.rootContext());
    if (!secondObserver) {
        *diagnostic = QStringLiteral(
            "Second QML engine could not create its settings observer (status %1): %2"
        ).arg(static_cast<int>(secondObserverComponent.status()))
         .arg(secondObserverComponent.errorString());
        return false;
    }
    secondObserver->setParent(&secondEngine);

    const QVariantMap updatedSnapshot = {
        {QStringLiteral("appearance.mode"), QStringLiteral("light")},
        {QStringLiteral("revision"), 2}
    };
    const bool validUpdatePublished = sharedSource.publish(updatedSnapshot);
    const QVariantMap invalidSnapshot = {
        {QStringLiteral("appearance.mode"), QStringLiteral("ultraviolet")},
        {QStringLiteral("revision"), 3}
    };
    const bool invalidUpdateRejected = !sharedSource.publish(invalidSnapshot, invalidUpdateDiagnostic)
        && invalidUpdateDiagnostic && !invalidUpdateDiagnostic->isEmpty();

    const QVariantMap firstObserved = firstObserver->property("observed").toMap();
    const QVariantMap secondObserved = secondObserver->property("observed").toMap();
    const bool distinctEngineObjects = firstSnapshot != secondSnapshot
        && firstObserver != secondObserver;
    const bool bothEnginesUpdated = validUpdatePublished
        && invalidUpdateRejected
        && firstObserved == updatedSnapshot
        && secondObserved == updatedSnapshot;

    if (!distinctEngineObjects || !bothEnginesUpdated) {
        *diagnostic = QStringLiteral(
            "Independent QML engines did not receive the same immutable global snapshot "
            "through distinct engine-owned adapters."
        );
        return false;
    }

    diagnostic->clear();
    return true;
}

QString validateProviderMetadata(
    const QJsonObject &metadata,
    const QString &expectedPackageGroup,
    const QString &categoryDirectory
)
{
    if (metadata.value(QStringLiteral("schemaVersion")).toInt() != 1) {
        return QStringLiteral("Unsupported provider metadata schema version.");
    }

    const QString packageId = metadata.value(QStringLiteral("packageId")).toString();
    const QString category = metadata.value(QStringLiteral("category")).toString();
    const QString providerVersion = metadata.value(QStringLiteral("providerVersion")).toString();

    static const QRegularExpression packageIdPattern(
        QStringLiteral("^[A-Za-z][A-Za-z0-9_]*\\.[A-Za-z][A-Za-z0-9_]*$")
    );
    if (!packageIdPattern.match(packageId).hasMatch()) {
        return QStringLiteral("Invalid provider package identity '%1'.").arg(packageId);
    }

    if (packageId != expectedPackageGroup) {
        return QStringLiteral("Provider package identity does not match its package-group directory.");
    }

    static const QStringList canonicalCategories = {
        QStringLiteral("Geometry"), QStringLiteral("Material"), QStringLiteral("Color"),
        QStringLiteral("Effects"), QStringLiteral("Typography"), QStringLiteral("Iconography"),
        QStringLiteral("Motion"), QStringLiteral("SFX")
    };
    if (!canonicalCategories.contains(category) || category != categoryDirectory) {
        return QStringLiteral("Provider category does not match its canonical package directory.");
    }

    static const QStringList forbiddenDuplicatedFields = {
        QStringLiteral("moduleUri"),
        QStringLiteral("entryType"),
        QStringLiteral("dataDirectory")
    };
    for (const QString &field : forbiddenDuplicatedFields) {
        if (metadata.contains(field)) {
            return QStringLiteral("Provider metadata duplicates the fixed package convention '%1'.")
                .arg(field);
        }
    }

    static const QRegularExpression versionPattern(
        QStringLiteral("^[0-9]+\\.[0-9]+\\.[0-9]+$")
    );
    if (!versionPattern.match(providerVersion).hasMatch()) {
        return QStringLiteral("Provider version '%1' is not semantic major.minor.patch.")
            .arg(providerVersion);
    }

    const int apiMajor = metadata.value(QStringLiteral("apiMajor")).toInt(-1);
    if (apiMajor != 1) {
        return QStringLiteral("Provider API major mismatch: expected 1, found %1.").arg(apiMajor);
    }

    if (!metadata.value(QStringLiteral("dependencies")).isArray()) {
        return QStringLiteral("Provider dependencies must be an array.");
    }

    QSet<QString> dependencyCategories;
    const QJsonArray dependencies = metadata.value(QStringLiteral("dependencies")).toArray();
    for (const QJsonValue &dependencyValue : dependencies) {
        if (!dependencyValue.isObject()) {
            return QStringLiteral("Every provider dependency must be an object.");
        }
        const QJsonObject dependency = dependencyValue.toObject();
        const QString dependencyCategory = dependency.value(QStringLiteral("category")).toString();
        const int dependencyApiMajor = dependency.value(QStringLiteral("apiMajor")).toInt(-1);
        if (!canonicalCategories.contains(dependencyCategory) || dependencyApiMajor < 1) {
            return QStringLiteral("Provider dependency has an invalid category or API major.");
        }
        if (dependencyCategory == category || dependencyCategories.contains(dependencyCategory)) {
            return QStringLiteral("Provider dependencies cannot repeat or depend on their own category.");
        }
        dependencyCategories.insert(dependencyCategory);
    }

    return {};
}

QJsonObject readJsonObject(const QString &path, QString *diagnostic)
{
    QFile file(path);
    if (!file.open(QIODevice::ReadOnly)) {
        *diagnostic = QStringLiteral("Could not read '%1': %2").arg(path, file.errorString());
        return {};
    }

    QJsonParseError parseError;
    const QJsonDocument document = QJsonDocument::fromJson(file.readAll(), &parseError);
    if (parseError.error != QJsonParseError::NoError || !document.isObject()) {
        *diagnostic = QStringLiteral("Invalid JSON in '%1': %2")
            .arg(path, parseError.errorString());
        return {};
    }

    diagnostic->clear();
    return document.object();
}

} // namespace


class TestRuntimePropertyMap final : public QQmlPropertyMap
{
    Q_OBJECT

public:
    explicit TestRuntimePropertyMap(QObject *parent = nullptr)
        : QQmlPropertyMap(this, parent)
    {
    }

    void registerSettingsProvider(const QString &category, QObject *provider)
    {
        if (!category.isEmpty() && provider) {
            m_settingsProviders.insert(category, provider);
            m_defaultSettings.insert(category, provider->property("settings").toMap());
        }
    }

    Q_INVOKABLE QVariantMap updateProviderSetting(
        const QString &category, const QVariantList &path, const QVariant &value
    )
    {
        return applySetting(category, path, value, false);
    }

    Q_INVOKABLE QVariantMap resetProviderSetting(
        const QString &category, const QVariantList &path
    )
    {
        return applySetting(category, path, QVariant(), true);
    }

private:
    static bool patchObjectPath(
        QVariantMap *target,
        const QVariantMap &defaults,
        const QStringList &path,
        qsizetype depth,
        const QVariant &value,
        bool reset
    )
    {
        if (!target || depth < 0 || depth >= path.size())
            return false;

        const QString key = path.at(depth);
        if (depth == path.size() - 1) {
            if (reset) {
                if (defaults.contains(key))
                    target->insert(key, defaults.value(key));
                else
                    target->remove(key);
            } else {
                target->insert(key, value);
            }
            return true;
        }

        QVariantMap child = target->value(key).toMap();
        const QVariantMap defaultChild = defaults.value(key).toMap();
        if (!patchObjectPath(&child, defaultChild, path, depth + 1, value, reset))
            return false;

        if (reset && child.isEmpty() && !defaults.contains(key))
            target->remove(key);
        else
            target->insert(key, child);
        return true;
    }

    QVariantMap applySetting(
        const QString &category,
        const QVariantList &path,
        const QVariant &value,
        bool reset
    )
    {
        const auto fail = [](const QString &message) {
            return QVariantMap{
                {QStringLiteral("success"), false},
                {QStringLiteral("diagnostic"), message}
            };
        };

        QObject *provider = m_settingsProviders.value(category);
        if (!provider || path.isEmpty())
            return fail(QStringLiteral("The test runtime settings target is unavailable."));

        QStringList segments;
        for (const QVariant &part : path) {
            if (part.metaType().id() != QMetaType::QString || part.toString().isEmpty())
                return fail(QStringLiteral("A settings path must contain non-empty string segments."));
            segments.append(part.toString());
        }

        QVariantMap settings = provider->property("settings").toMap();
        const QVariantMap defaults = m_defaultSettings.value(category);
        if (!patchObjectPath(&settings, defaults, segments, 0, value, reset))
            return fail(QStringLiteral("The test runtime could not apply the settings path."));
        if (!provider->setProperty("settings", settings))
            return fail(QStringLiteral("The test provider rejected its settings snapshot."));

        return {
            {QStringLiteral("success"), true},
            {QStringLiteral("diagnostic"), QString()}
        };
    }

    QHash<QString, QPointer<QObject>> m_settingsProviders;
    QHash<QString, QVariantMap> m_defaultSettings;
};

class ProviderTestSetup final : public QObject
{
    Q_OBJECT

public slots:
    void qmlEngineAvailable(QQmlEngine *engine)
    {
        // Exercise the real engine-extension bootstrap used by ordinary Qt Quick
        // and Quickshell consumers. This engine receives no injected test host;
        // the Runtime plugin must find the root-owned installed system packages.
        for (int attempt = 0; attempt < 2; ++attempt) {
            QQmlEngine productionEngine;
            productionEngine.addImportPath(
                QString::fromUtf8(N0METRY_PUBLIC_QML_INSTALL_IMPORT_ROOT)
            );
            productionEngine.addImportPath(
                QString::fromUtf8(N0METRY_PROVIDER_SUPPORT_IMPORT_ROOT)
            );

            QQmlComponent productionRuntimeComponent(&productionEngine);
            productionRuntimeComponent.setData(
                QByteArrayLiteral(
                    "import QtQml\n"
                    "import N0metry.Runtime 1.0 as Runtime\n"
                    "QtObject {\n"
                    "    readonly property bool runtimeReady: Runtime.Status.ready\n"
                    "    readonly property string activeSkin: Runtime.Status.activeSkin\n"
                    "    readonly property string runtimeDiagnostic: Runtime.Status.diagnostic\n"
                    "}\n"
                ),
                QUrl(QStringLiteral("qrc:/n0metry-production-runtime-bootstrap.qml"))
            );
            if (productionRuntimeComponent.isError()) {
                qFatal("Could not compile the production Runtime bootstrap probe: %s",
                       qPrintable(productionRuntimeComponent.errorString()));
            }
            QObject *productionRuntimeProbe = productionRuntimeComponent.create(
                productionEngine.rootContext()
            );
            if (!productionRuntimeProbe) {
                qFatal("Could not instantiate the production Runtime bootstrap probe: %s",
                       qPrintable(productionRuntimeComponent.errorString()));
            }
            const bool productionRuntimeReady =
                productionRuntimeProbe->property("runtimeReady").toBool();
            const QString productionActiveSkin =
                productionRuntimeProbe->property("activeSkin").toString();
            const QString productionRuntimeDiagnostic =
                productionRuntimeProbe->property("runtimeDiagnostic").toString();
            if (!productionRuntimeReady
                || productionActiveSkin != QStringLiteral("n0ctanedev.n0ir")) {
                qFatal(
                    "Default N0metry Runtime extension bootstrap failed to load installed "
                    "system providers (ready=%d skin='%s'): %s",
                    productionRuntimeReady,
                    qPrintable(productionActiveSkin),
                    qPrintable(productionRuntimeDiagnostic)
                );
            }
        }
        const QString packageDirectory = QString::fromUtf8(N0METRY_PROVIDER_TEST_PACKAGE_DIR);
        const QString metadataPath = QString::fromUtf8(N0METRY_PROVIDER_TEST_METADATA_FILE);
        const QString packageGroup = QString::fromUtf8(N0METRY_PROVIDER_TEST_PACKAGE_GROUP);
        const QString supportImportRoot = QString::fromUtf8(N0METRY_PROVIDER_SUPPORT_IMPORT_ROOT);
        const QString entryPath = QString::fromUtf8(N0METRY_PROVIDER_TEST_ROOT_FILE);

        engine->addImportPath(supportImportRoot);

        if (!QFileInfo::exists(packageDirectory)
            || !QFileInfo::exists(QDir(packageDirectory).filePath(QStringLiteral("qml/qmldir")))
            || !QFileInfo::exists(QDir(packageDirectory).filePath(QStringLiteral("data.d/qml/qmldir")))) {
            qFatal("Installed provider package or its public/private directory listings are incomplete at %s.",
                   qPrintable(packageDirectory));
        }

        QString metadataDiagnostic;
        const QJsonObject metadata = readJsonObject(metadataPath, &metadataDiagnostic);
        if (!metadataDiagnostic.isEmpty()) {
            qFatal("%s", qPrintable(metadataDiagnostic));
        }

        const QString categoryDirectory = QFileInfo(packageDirectory).fileName();
        metadataDiagnostic = validateProviderMetadata(metadata, packageGroup, categoryDirectory);
        if (!metadataDiagnostic.isEmpty()) {
            qFatal("Installed provider metadata failed validation: %s", qPrintable(metadataDiagnostic));
        }

        const QString defaultsPath = QDir(packageDirectory).filePath(QStringLiteral("defaults.json"));
        const QString markerAssetPath = QDir(packageDirectory).filePath(
            QStringLiteral("data.d/assets/material-provider-marker.txt")
        );
        const bool packageFilesPresent =
            QFileInfo::exists(entryPath)
            && QFileInfo::exists(defaultsPath)
            && QFileInfo::exists(markerAssetPath);
        if (!packageFilesPresent) {
            qFatal("Installed provider package is missing Provider.qml, defaults.json or data.d assets.");
        }

        QString defaultsDiagnostic;
        const QJsonObject defaults = readJsonObject(defaultsPath, &defaultsDiagnostic);
        if (!defaultsDiagnostic.isEmpty()) {
            qFatal("%s", qPrintable(defaultsDiagnostic));
        }

        const QJsonValue defaultOpacityScaleValue = defaults.value(QStringLiteral("opacityScale"));
        const bool defaultsValid = defaultOpacityScaleValue.isDouble();
        if (!defaultsValid) {
            qFatal("Provider defaults must define numeric opacityScale independently of settings metadata.");
        }

        QJsonObject duplicatedMetadata = metadata;
        duplicatedMetadata.insert(QStringLiteral("moduleUri"), QStringLiteral("N0metryProvider.example"));
        const bool duplicateMetadataFieldRejected =
            validateProviderMetadata(duplicatedMetadata, packageGroup, categoryDirectory)
                .contains(QStringLiteral("duplicates"));

        QJsonObject mismatchedMetadata = metadata;
        mismatchedMetadata.insert(QStringLiteral("packageId"), QStringLiteral("wrong.package"));
        const bool packagePathMismatchRejected =
            validateProviderMetadata(mismatchedMetadata, packageGroup, categoryDirectory)
                .contains(QStringLiteral("does not match"));

        QJsonObject incompatibleMetadata = metadata;
        incompatibleMetadata.insert(QStringLiteral("apiMajor"), 2);
        const bool incompatibleApiRejected =
            validateProviderMetadata(incompatibleMetadata, packageGroup, categoryDirectory)
                .contains(QStringLiteral("API major mismatch"));

        QJsonObject malformedDependencyMetadata = metadata;
        malformedDependencyMetadata.insert(
            QStringLiteral("dependencies"),
            QJsonArray{QJsonObject{{QStringLiteral("category"), QStringLiteral("SFX")},
                                   {QStringLiteral("apiMajor"), 0}}}
        );
        const bool malformedDependencyRejected =
            validateProviderMetadata(malformedDependencyMetadata, packageGroup, categoryDirectory)
                .contains(QStringLiteral("invalid category or API major"));

        QQmlComponent missingEntry(engine, QUrl::fromLocalFile(
            QDir(packageDirectory).filePath(QStringLiteral("MissingProvider.qml"))
        ));
        const bool missingEntryRejected = missingEntry.isError()
            && !missingEntry.errors().isEmpty();
        const QString missingEntryDiagnostic = missingEntry.errorString();

        QQmlComponent providerEntry(engine, QUrl::fromLocalFile(entryPath));
        if (providerEntry.isError()) {
            qFatal("Could not load installed Provider.qml: %s", qPrintable(providerEntry.errorString()));
        }

        QObject *materialProvider = providerEntry.create(engine->rootContext());
        if (!materialProvider) {
            qFatal("Could not instantiate installed Provider.qml: %s",
                   qPrintable(providerEntry.errorString()));
        }
        materialProvider->setParent(engine);

        const QString geometryPackageDirectory =
            QString::fromUtf8(N0METRY_GEOMETRY_PROVIDER_PACKAGE_DIR);
        const QString geometryMetadataPath =
            QString::fromUtf8(N0METRY_GEOMETRY_PROVIDER_METADATA_FILE);
        const QString geometryPackageGroup =
            QString::fromUtf8(N0METRY_GEOMETRY_PROVIDER_PACKAGE_GROUP);
        const QString geometryEntryPath =
            QString::fromUtf8(N0METRY_GEOMETRY_PROVIDER_ROOT_FILE);
        const QString geometryDefaultsPath = QDir(geometryPackageDirectory).filePath(
            QStringLiteral("defaults.json")
        );
        if (!QFileInfo::exists(geometryEntryPath)
            || !QFileInfo::exists(QDir(geometryPackageDirectory).filePath(
                QStringLiteral("qml/qmldir")
            ))
            || !QFileInfo::exists(QDir(geometryPackageDirectory).filePath(
                QStringLiteral("data.d/qml/qmldir")
            ))) {
            qFatal("Installed Geometry provider package is incomplete at %s.",
                   qPrintable(geometryPackageDirectory));
        }

        QString geometryMetadataDiagnostic;
        const QJsonObject geometryMetadata =
            readJsonObject(geometryMetadataPath, &geometryMetadataDiagnostic);
        if (!geometryMetadataDiagnostic.isEmpty()) {
            qFatal("%s", qPrintable(geometryMetadataDiagnostic));
        }
        geometryMetadataDiagnostic = validateProviderMetadata(
            geometryMetadata,
            geometryPackageGroup,
            QFileInfo(geometryPackageDirectory).fileName()
        );
        if (!geometryMetadataDiagnostic.isEmpty()) {
            qFatal("Installed Geometry provider metadata failed validation: %s",
                   qPrintable(geometryMetadataDiagnostic));
        }

        QString geometryDefaultsDiagnostic;
        const QJsonObject geometryDefaults =
            readJsonObject(geometryDefaultsPath, &geometryDefaultsDiagnostic);
        if (!geometryDefaultsDiagnostic.isEmpty()) {
            qFatal("%s", qPrintable(geometryDefaultsDiagnostic));
        }
        const QString defaultProfileId =
            geometryDefaults.value(QStringLiteral("defaultProfile")).toString();
        const QJsonObject geometryProfiles = geometryDefaults.value(QStringLiteral("profiles")).toObject();
        const QJsonObject surfaceProfiles = geometryDefaults.value(QStringLiteral("surfaceProfiles")).toObject();
        const QStringList canonicalSurfaceRoles = {
            QStringLiteral("n0.surface.background.canvas"),
            QStringLiteral("n0.surface.background.content"),
            QStringLiteral("n0.surface.background.panel"),
            QStringLiteral("n0.surface.background.raised"),
            QStringLiteral("n0.surface.background.sunken"),
            QStringLiteral("n0.surface.overlay.scrim"),
            QStringLiteral("n0.surface.overlay.modal"),
            QStringLiteral("n0.surface.overlay.popover"),
            QStringLiteral("n0.surface.overlay.tooltip"),
            QStringLiteral("n0.surface.overlay.notification"),
            QStringLiteral("n0.surface.interactive.primary"),
            QStringLiteral("n0.surface.interactive.secondary"),
            QStringLiteral("n0.surface.interactive.quiet"),
            QStringLiteral("n0.surface.interactive.destructive"),
            QStringLiteral("n0.surface.frame.subtle"),
            QStringLiteral("n0.surface.frame.default"),
            QStringLiteral("n0.surface.frame.strong"),
            QStringLiteral("n0.surface.frame.focus"),
            QStringLiteral("n0.surface.feedback.success"),
            QStringLiteral("n0.surface.feedback.warning"),
            QStringLiteral("n0.surface.feedback.danger"),
            QStringLiteral("n0.surface.feedback.information"),
            QStringLiteral("n0.surface.selection.selected"),
            QStringLiteral("n0.surface.selection.highlighted"),
            QStringLiteral("n0.surface.selection.range")
        };
        const auto validGeometryProfile = [](const QJsonObject &profile) {
            const QString alignment = profile.value(QStringLiteral("borderAlignment")).toString();
            return profile.value(QStringLiteral("cornerExtent")).isDouble()
                && profile.value(QStringLiteral("cornerPower")).isDouble()
                && profile.value(QStringLiteral("cornerSmoothing")).isDouble()
                && profile.value(QStringLiteral("borderWidth")).isDouble()
                && (alignment == QStringLiteral("inside")
                    || alignment == QStringLiteral("center")
                    || alignment == QStringLiteral("outside"));
        };
        bool geometryDefaultsValid = !defaultProfileId.isEmpty()
            && geometryProfiles.contains(defaultProfileId)
            && validGeometryProfile(geometryProfiles.value(defaultProfileId).toObject())
            && validGeometryProfile(geometryProfiles.value(QStringLiteral("rounded")).toObject())
            && validGeometryProfile(geometryProfiles.value(QStringLiteral("square")).toObject())
            && surfaceProfiles.size() == canonicalSurfaceRoles.size();
        for (const QString &role : canonicalSurfaceRoles) {
            const QString profileId = surfaceProfiles.value(role).toString();
            geometryDefaultsValid = geometryDefaultsValid
                && !profileId.isEmpty() && geometryProfiles.contains(profileId);
        }
        if (!geometryDefaultsValid) {
            qFatal("Geometry defaults.json must define valid named profiles and map all 25 canonical Surface roles.");
        }

        QQmlComponent geometryProviderEntry(engine, QUrl::fromLocalFile(geometryEntryPath));
        if (geometryProviderEntry.isError()) {
            qFatal("Could not load installed Geometry Provider.qml: %s",
                   qPrintable(geometryProviderEntry.errorString()));
        }
        QObject *geometryProvider = geometryProviderEntry.create(engine->rootContext());
        if (!geometryProvider) {
            qFatal("Could not instantiate installed Geometry Provider.qml: %s",
                   qPrintable(geometryProviderEntry.errorString()));
        }
        geometryProvider->setParent(engine);

        if (!geometryProvider->setProperty("settings", geometryDefaults.toVariantMap())) {
            qFatal("Installed Geometry provider does not accept its validated settings snapshot.");
        }

        const QString colorPackageDirectory =
            QString::fromUtf8(N0METRY_COLOR_PROVIDER_PACKAGE_DIR);
        const QString colorMetadataPath =
            QString::fromUtf8(N0METRY_COLOR_PROVIDER_METADATA_FILE);
        const QString colorPackageGroup =
            QString::fromUtf8(N0METRY_COLOR_PROVIDER_PACKAGE_GROUP);
        const QString colorEntryPath =
            QString::fromUtf8(N0METRY_COLOR_PROVIDER_ROOT_FILE);
        const QString colorDefaultsPath = QDir(colorPackageDirectory).filePath(
            QStringLiteral("defaults.json")
        );
        if (!QFileInfo::exists(colorEntryPath)
            || !QFileInfo::exists(QDir(colorPackageDirectory).filePath(
                QStringLiteral("data.d/qml/ColorMath.js")
            ))
            || !QFileInfo::exists(QDir(colorPackageDirectory).filePath(
                QStringLiteral("data.d/qml/qmldir")
            ))
            || !QFileInfo::exists(QDir(colorPackageDirectory).filePath(
                QStringLiteral("qml/qmldir")
            ))) {
            qFatal("Installed Color provider package is incomplete at %s.",
                   qPrintable(colorPackageDirectory));
        }

        QString colorMetadataDiagnostic;
        const QJsonObject colorMetadata =
            readJsonObject(colorMetadataPath, &colorMetadataDiagnostic);
        if (!colorMetadataDiagnostic.isEmpty()) {
            qFatal("%s", qPrintable(colorMetadataDiagnostic));
        }
        colorMetadataDiagnostic = validateProviderMetadata(
            colorMetadata,
            colorPackageGroup,
            QFileInfo(colorPackageDirectory).fileName()
        );
        if (!colorMetadataDiagnostic.isEmpty()) {
            qFatal("Installed Color provider metadata failed validation: %s",
                   qPrintable(colorMetadataDiagnostic));
        }

        QString colorDefaultsDiagnostic;
        const QJsonObject colorDefaults =
            readJsonObject(colorDefaultsPath, &colorDefaultsDiagnostic);
        if (!colorDefaultsDiagnostic.isEmpty()) {
            qFatal("%s", qPrintable(colorDefaultsDiagnostic));
        }
        if (!colorDefaults.isEmpty()) {
            qFatal("N0metry global Color controls MUST NOT be duplicated in provider defaults.json.");
        }

        QQmlComponent colorProviderEntry(engine, QUrl::fromLocalFile(colorEntryPath));
        if (colorProviderEntry.isError()) {
            qFatal("Could not load installed Color Provider.qml: %s",
                   qPrintable(colorProviderEntry.errorString()));
        }
        QObject *colorProvider = colorProviderEntry.create(engine->rootContext());
        if (!colorProvider) {
            qFatal("Could not instantiate installed Color Provider.qml: %s",
                   qPrintable(colorProviderEntry.errorString()));
        }
        colorProvider->setParent(engine);

        QVariantMap colorGlobalSettings;
        colorGlobalSettings.insert(QStringLiteral("revision"), 0);
        colorGlobalSettings.insert(QStringLiteral("appearance.mode"), QStringLiteral("dark"));
        colorGlobalSettings.insert(QStringLiteral("color.seed"), QStringLiteral("#FF0000"));
        colorGlobalSettings.insert(QStringLiteral("color.chroma"), 100);
        colorGlobalSettings.insert(QStringLiteral("color.contrast"), 100);
        colorGlobalSettings.insert(QStringLiteral("color.neon"), 100);
        if (!colorProvider->setProperty("globalSettings", colorGlobalSettings)) {
            qFatal("Installed Color provider does not accept the N0metry global settings snapshot.");
        }


        const QVariantMap globalContextSnapshot = {
            {QStringLiteral("ui.scale"), 100},
            {QStringLiteral("text.scale"), 100},
            {QStringLiteral("density.mode"), QStringLiteral("comfortable")}
        };

        const QString m14ProviderRoot = QString::fromUtf8(N0METRY_M14_PROVIDER_ROOT);
        const auto loadM14Provider = [&](const QString &category) -> QObject * {
            const QString directory = QDir(m14ProviderRoot).filePath(category);
            const QString entryPath = QDir(directory).filePath(QStringLiteral("Provider.qml"));
            const QString metadataPath = QDir(directory).filePath(QStringLiteral("metadata.json"));
            const QString defaultsPath = QDir(directory).filePath(QStringLiteral("defaults.json"));
            if (!QFileInfo::exists(entryPath) || !QFileInfo::exists(metadataPath)
                || !QFileInfo::exists(defaultsPath)) {
                qFatal("Installed M14 %s provider package is incomplete at %s.",
                       qPrintable(category), qPrintable(directory));
            }

            const QString publicQmlDirectory = QDir(directory).filePath(QStringLiteral("qml"));
            if (QFileInfo::exists(publicQmlDirectory)
                && !QFileInfo::exists(QDir(publicQmlDirectory).filePath(QStringLiteral("qmldir")))) {
                qFatal("Installed M14 %s package is missing its public qml/qmldir.",
                       qPrintable(category));
            }
            const QString privateQmlDirectory = QDir(directory).filePath(QStringLiteral("data.d/qml"));
            if (QFileInfo::exists(privateQmlDirectory)
                && !QFileInfo::exists(QDir(privateQmlDirectory).filePath(QStringLiteral("qmldir")))) {
                qFatal("Installed M14 %s package is missing its private data.d/qml/qmldir.",
                       qPrintable(category));
            }

            QString diagnostic;
            const QJsonObject categoryMetadata = readJsonObject(metadataPath, &diagnostic);
            if (!diagnostic.isEmpty()) {
                qFatal("%s", qPrintable(diagnostic));
            }
            diagnostic = validateProviderMetadata(
                categoryMetadata, QStringLiteral("n0ctanedev.n0ir"), category
            );
            if (!diagnostic.isEmpty()) {
                qFatal("Installed M14 %s metadata failed validation: %s",
                       qPrintable(category), qPrintable(diagnostic));
            }

            const QJsonObject categoryDefaults = readJsonObject(defaultsPath, &diagnostic);
            if (!diagnostic.isEmpty()) {
                qFatal("%s", qPrintable(diagnostic));
            }
            if (category == QStringLiteral("Iconography") && !categoryDefaults.isEmpty()) {
                qFatal("Iconography defaults must remain empty until provider-owned settings are defined.");
            }

            QQmlComponent entry(engine, QUrl::fromLocalFile(entryPath));
            if (entry.isError()) {
                qFatal("Could not load installed M14 %s Provider.qml: %s",
                       qPrintable(category), qPrintable(entry.errorString()));
            }
            QObject *provider = entry.create(engine->rootContext());
            if (!provider) {
                qFatal("Could not instantiate installed M14 %s Provider.qml: %s",
                       qPrintable(category), qPrintable(entry.errorString()));
            }
            provider->setParent(engine);

            if (category == QStringLiteral("Typography")) {
                if (!provider->setProperty("settings", categoryDefaults.toVariantMap())) {
                    qFatal("Typography provider does not accept its installed role defaults.");
                }
                if (!provider->setProperty("globalContext", globalContextSnapshot)) {
                    qFatal("Typography provider does not accept N0metry's global context snapshot.");
                }
            } else if (category == QStringLiteral("Motion")) {
                if (!provider->setProperty("settings", categoryDefaults.toVariantMap())) {
                    qFatal("Motion provider does not accept its installed defaults.");
                }
                if (!provider->setProperty("accessibilityContext", QVariantMap{
                        {QStringLiteral("reducedMotion"), false}
                    })) {
                    qFatal("Motion provider does not accept read-only accessibility context.");
                }
            } else if (category == QStringLiteral("SFX")) {
                if (!provider->setProperty("settings", categoryDefaults.toVariantMap())) {
                    qFatal("SFX provider does not accept its installed defaults.");
                }
                if (!provider->setProperty("packageRoot", directory)) {
                    qFatal("SFX provider does not accept its installed package root.");
                }
                const QStringList assets = {
                    QStringLiteral("click.wav"), QStringLiteral("error.wav"),
                    QStringLiteral("hover.wav"), QStringLiteral("key.wav"),
                    QStringLiteral("open.wav"), QStringLiteral("scroll.wav"),
                    QStringLiteral("success.wav"), QStringLiteral("warning.wav")
                };
                for (const QString &asset : assets) {
                    const QString assetPath = QDir(directory).filePath(
                        QStringLiteral("data.d/audio/") + asset
                    );
                    if (!QFileInfo::exists(assetPath)) {
                        qFatal("Installed SFX provider is missing package asset %s.",
                               qPrintable(assetPath));
                    }
                }
            }

            return provider;
        };

        QObject *effectsProvider = loadM14Provider(QStringLiteral("Effects"));
        QObject *typographyProvider = loadM14Provider(QStringLiteral("Typography"));
        QObject *iconProvider = loadM14Provider(QStringLiteral("Iconography"));
        QObject *motionProvider = loadM14Provider(QStringLiteral("Motion"));
        QObject *sfxProvider = loadM14Provider(QStringLiteral("SFX"));

        auto *componentSfxDispatcher = new ComponentSfxDispatcherFixture(engine);

        QVariantMap geometryRuntime;
        geometryRuntime.insert(
            QStringLiteral("globalContext"),
            globalContextSnapshot
        );
        geometryRuntime.insert(
            QStringLiteral("sfxDispatcher"),
            QVariant::fromValue(static_cast<QObject *>(componentSfxDispatcher))
        );
        geometryRuntime.insert(
            QStringLiteral("materialProvider"),
            QVariant::fromValue(materialProvider)
        );
        geometryRuntime.insert(
            QStringLiteral("geometryProvider"),
            QVariant::fromValue(geometryProvider)
        );
        geometryRuntime.insert(
            QStringLiteral("colorProvider"),
            QVariant::fromValue(colorProvider)
        );
        geometryRuntime.insert(
            QStringLiteral("effectsProvider"),
            QVariant::fromValue(effectsProvider)
        );
        geometryRuntime.insert(
            QStringLiteral("typographyProvider"),
            QVariant::fromValue(typographyProvider)
        );
        geometryRuntime.insert(
            QStringLiteral("iconProvider"),
            QVariant::fromValue(iconProvider)
        );
        geometryRuntime.insert(
            QStringLiteral("motionProvider"),
            QVariant::fromValue(motionProvider)
        );
        geometryRuntime.insert(
            QStringLiteral("sfxProvider"),
            QVariant::fromValue(sfxProvider)
        );
        geometryRuntime.insert(
            QStringLiteral("accessibilityContext"),
            QVariantMap{{QStringLiteral("reducedMotion"), false}}
        );
        // The runtime context is observable so the public Component suite can
        // exercise provider replacement without changing any public API.
        auto *runtimePropertyMap = new TestRuntimePropertyMap(engine);
        for (auto it = geometryRuntime.cbegin(); it != geometryRuntime.cend(); ++it) {
            runtimePropertyMap->insert(it.key(), it.value());
        }
        runtimePropertyMap->registerSettingsProvider(QStringLiteral("SFX"), sfxProvider);
        runtimePropertyMap->freeze();
        engine->rootContext()->setContextProperty(
            QStringLiteral("n0metryRuntime"),
            runtimePropertyMap
        );

        const QString alternatePackageDirectory = QString::fromUtf8(N0METRY_PROVIDER_ALT_PACKAGE_DIR);
        const QString alternateMetadataPath = QString::fromUtf8(N0METRY_PROVIDER_ALT_METADATA_FILE);
        const QString alternateEntryPath = QString::fromUtf8(N0METRY_PROVIDER_ALT_ROOT_FILE);
        const QString alternatePackageGroup = QString::fromUtf8(N0METRY_PROVIDER_ALT_PACKAGE_GROUP);

        QString alternateMetadataDiagnostic;
        const QJsonObject alternateMetadata =
            readJsonObject(alternateMetadataPath, &alternateMetadataDiagnostic);
        if (!alternateMetadataDiagnostic.isEmpty()) {
            qFatal("%s", qPrintable(alternateMetadataDiagnostic));
        }

        alternateMetadataDiagnostic = validateProviderMetadata(
            alternateMetadata,
            alternatePackageGroup,
            QFileInfo(alternatePackageDirectory).fileName()
        );
        if (!alternateMetadataDiagnostic.isEmpty()) {
            qFatal("Alternate installed Material metadata failed validation: %s",
                   qPrintable(alternateMetadataDiagnostic));
        }

        if (!QFileInfo::exists(alternateEntryPath)
            || !QFileInfo::exists(QDir(alternatePackageDirectory).filePath(QStringLiteral("qml/qmldir")))) {
            qFatal("Alternate installed provider package is incomplete at %s.",
                   qPrintable(alternatePackageDirectory));
        }

        QQmlComponent alternateProviderEntry(engine, QUrl::fromLocalFile(alternateEntryPath));
        if (alternateProviderEntry.isError()) {
            qFatal("Could not load alternate installed Provider.qml: %s",
                   qPrintable(alternateProviderEntry.errorString()));
        }

        QObject *alternateMaterialProvider = alternateProviderEntry.create(engine->rootContext());
        if (!alternateMaterialProvider) {
            qFatal("Could not instantiate alternate installed Provider.qml: %s",
                   qPrintable(alternateProviderEntry.errorString()));
        }
        alternateMaterialProvider->setParent(engine);

        QString crossEngineDiagnostic;
        QString invalidGlobalUpdateDiagnostic;
        const bool crossEngineGlobalSnapshotConsistent =
            verifyCrossEngineGlobalSnapshot(
                engine, &crossEngineDiagnostic, &invalidGlobalUpdateDiagnostic
            );
        if (!crossEngineGlobalSnapshotConsistent) {
            qFatal("Cross-engine global configuration proof failed: %s",
                   qPrintable(crossEngineDiagnostic));
        }

        QVariantMap hostDiagnostics;
        hostDiagnostics.insert(QStringLiteral("metadataValid"), true);
        hostDiagnostics.insert(QStringLiteral("crossEngineGlobalSnapshotConsistent"),
            crossEngineGlobalSnapshotConsistent);
        hostDiagnostics.insert(QStringLiteral("crossEngineDiagnostic"), crossEngineDiagnostic);
        hostDiagnostics.insert(QStringLiteral("invalidGlobalUpdateDiagnostic"),
            invalidGlobalUpdateDiagnostic);
        hostDiagnostics.insert(QStringLiteral("metadataDiagnostic"), metadataDiagnostic);
        hostDiagnostics.insert(QStringLiteral("metadataPackageId"), metadata.value(QStringLiteral("packageId")).toString());
        hostDiagnostics.insert(QStringLiteral("metadataCategory"), metadata.value(QStringLiteral("category")).toString());
        hostDiagnostics.insert(QStringLiteral("metadataProviderVersion"), metadata.value(QStringLiteral("providerVersion")).toString());
        hostDiagnostics.insert(QStringLiteral("metadataApiMajor"), metadata.value(QStringLiteral("apiMajor")).toInt());
        hostDiagnostics.insert(QStringLiteral("metadataDependencyCount"), metadata.value(QStringLiteral("dependencies")).toArray().size());
        hostDiagnostics.insert(
            QStringLiteral("metadataDependencies"),
            metadata.value(QStringLiteral("dependencies")).toArray().toVariantList()
        );
        hostDiagnostics.insert(QStringLiteral("packageFilesPresent"), packageFilesPresent);
        hostDiagnostics.insert(QStringLiteral("defaultsValid"), defaultsValid);
        hostDiagnostics.insert(QStringLiteral("defaultOpacityScale"), defaultOpacityScaleValue.toDouble());
        hostDiagnostics.insert(QStringLiteral("duplicateMetadataFieldRejected"), duplicateMetadataFieldRejected);
        hostDiagnostics.insert(QStringLiteral("packagePathMismatchRejected"), packagePathMismatchRejected);
        hostDiagnostics.insert(QStringLiteral("incompatibleApiRejected"), incompatibleApiRejected);
        hostDiagnostics.insert(QStringLiteral("malformedDependencyRejected"), malformedDependencyRejected);
        hostDiagnostics.insert(QStringLiteral("missingEntryRejected"), missingEntryRejected);
        hostDiagnostics.insert(QStringLiteral("missingEntryDiagnostic"), missingEntryDiagnostic);
        hostDiagnostics.insert(QStringLiteral("sharedSupportModuleFilesPresent"),
            QFileInfo::exists(QDir(supportImportRoot).filePath(
                QStringLiteral("N0metryPrivate/ProviderSupport/qmldir")
            )));
        hostDiagnostics.insert(QStringLiteral("componentSfxDispatcher"),
            QVariant::fromValue(componentSfxDispatcher));
        hostDiagnostics.insert(QStringLiteral("materialProvider"), QVariant::fromValue(materialProvider));
        hostDiagnostics.insert(QStringLiteral("colorProvider"), QVariant::fromValue(colorProvider));
        hostDiagnostics.insert(QStringLiteral("geometryProvider"), QVariant::fromValue(geometryProvider));
        hostDiagnostics.insert(QStringLiteral("alternateMaterialProvider"), QVariant::fromValue(alternateMaterialProvider));
        hostDiagnostics.insert(QStringLiteral("alternateMetadataValid"), true);
        hostDiagnostics.insert(QStringLiteral("effectsProvider"), QVariant::fromValue(effectsProvider));
        hostDiagnostics.insert(QStringLiteral("typographyProvider"), QVariant::fromValue(typographyProvider));
        hostDiagnostics.insert(QStringLiteral("iconProvider"), QVariant::fromValue(iconProvider));
        hostDiagnostics.insert(QStringLiteral("motionProvider"), QVariant::fromValue(motionProvider));
        hostDiagnostics.insert(QStringLiteral("sfxProvider"), QVariant::fromValue(sfxProvider));
        hostDiagnostics.insert(
            QStringLiteral("expectNoAudioOutput"),
            qEnvironmentVariable("N0METRY_EXPECT_NO_AUDIO_OUTPUT") == QStringLiteral("1")
        );
        engine->rootContext()->setContextProperty(QStringLiteral("providerTestHost"), hostDiagnostics);
    }
};

QUICK_TEST_MAIN_WITH_SETUP(n0metry_qml_platform, ProviderTestSetup)

#include "tst_qml_platform.moc"
