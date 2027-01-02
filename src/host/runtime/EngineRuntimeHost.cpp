#include "EngineRuntimeHost.h"

#include "EngineRuntimeContext.h"
#include "../configuration/EngineGlobalSettingsAdapter.h"
#include "../configuration/GlobalConfigurationCoordinator.h"
#include "../configuration/ProviderSettingsStore.h"
#include "../provider-composition/ProviderCompositionResolver.h"

#include <QDir>
#include <QMetaType>
#include <QtAlgorithms>
#include <QFile>
#include <QFileInfo>
#include <QJsonArray>
#include <QJsonObject>
#include <QQmlComponent>
#include <QQmlContext>
#include <QQmlEngine>
#include <QSet>
#include <QUrl>
#include <QVariant>

#include <unistd.h>
#include <QVector>

#include <cmath>

namespace N0metry::Host {
namespace {

const QStringList categories{
    QStringLiteral("Geometry"),
    QStringLiteral("Material"),
    QStringLiteral("Color"),
    QStringLiteral("Effects"),
    QStringLiteral("Typography"),
    QStringLiteral("Iconography"),
    QStringLiteral("Motion"),
    QStringLiteral("SFX")
};

QString componentErrors(const QQmlComponent &component)
{
    QStringList messages;
    for (const QQmlError &error : component.errors())
        messages.append(error.toString());
    return messages.join(QLatin1Char('\n'));
}

bool hasProperty(QObject *object, const char *name)
{
    return object && object->metaObject()->indexOfProperty(name) >= 0;
}

QVariantMap globalSettingsWithRevision(const QVariantMap &snapshot, qulonglong revision)
{
    QVariantMap result = snapshot;
    result.insert(QStringLiteral("revision"), QVariant::fromValue(revision));
    return result;
}

QVariantMap mergeSettingsMaps(QVariantMap base, const QVariantMap &overrides)
{
    for (auto iterator = overrides.constBegin(); iterator != overrides.constEnd(); ++iterator) {
        const QVariant current = base.value(iterator.key());
        if (current.canConvert<QVariantMap>() && iterator.value().canConvert<QVariantMap>()) {
            base.insert(iterator.key(),
                        mergeSettingsMaps(current.toMap(), iterator.value().toMap()));
        } else {
            // Arrays and scalar values replace atomically; only declared objects merge.
            base.insert(iterator.key(), iterator.value());
        }
    }
    return base;
}

bool validateSfxEventOverrides(
    QObject *provider,
    const QVariantMap &settings,
    const QString &packageDirectory,
    QString *diagnostic
)
{
    const QVariantMap eventOverrides =
        settings.value(QStringLiteral("eventOverrides")).toMap();
    if (eventOverrides.isEmpty())
        return true;

    const QVariantList registeredValues = provider->property("eventIds").toList();
    QSet<QString> registeredEvents;
    for (const QVariant &value : registeredValues)
        registeredEvents.insert(value.toString());

    const QString canonicalPackage = QFileInfo(packageDirectory).canonicalFilePath();
    if (canonicalPackage.isEmpty()) {
        *diagnostic = QStringLiteral("The SFX provider package has no canonical installation path.");
        return false;
    }
    const QString packagePrefix = canonicalPackage.endsWith(QLatin1Char('/'))
        ? canonicalPackage : canonicalPackage + QLatin1Char('/');

    for (auto iterator = eventOverrides.constBegin();
         iterator != eventOverrides.constEnd(); ++iterator) {
        const QString eventId = iterator.key();
        const QString path = iterator.value().toString();
        if (!registeredEvents.contains(eventId)) {
            *diagnostic = QStringLiteral("The SFX override references an unregistered event.");
            return false;
        }
        if (!QDir::isAbsolutePath(path)) {
            *diagnostic = QStringLiteral("An SFX override must use an absolute local file path.");
            return false;
        }

        const QFileInfo audioFile(path);
        if (audioFile.isSymLink() || !audioFile.exists() || !audioFile.isFile()
            || !audioFile.isReadable()
            || audioFile.ownerId() != static_cast<uint>(::getuid())
            || audioFile.suffix().compare(QStringLiteral("wav"), Qt::CaseInsensitive) != 0) {
            *diagnostic = QStringLiteral("An SFX override must be a readable, user-owned local WAV file.");
            return false;
        }

        const QString canonicalAudio = audioFile.canonicalFilePath();
        if (canonicalAudio.isEmpty() || canonicalAudio.startsWith(packagePrefix)
            || canonicalAudio == canonicalPackage) {
            *diagnostic = QStringLiteral("An SFX override must resolve outside installed provider assets.");
            return false;
        }

        QFile file(canonicalAudio);
        if (!file.open(QIODevice::ReadOnly)) {
            *diagnostic = QStringLiteral("An SFX override could not be opened by the host.");
            return false;
        }
        const QByteArray header = file.read(12);
        if (header.size() != 12 || header.left(4) != QByteArrayLiteral("RIFF")
            || header.mid(8, 4) != QByteArrayLiteral("WAVE")) {
            *diagnostic = QStringLiteral("An SFX override is not a valid RIFF/WAVE asset.");
            return false;
        }
    }
    return true;
}

bool validateDescriptorValue(
    const QVariant &value,
    const QVariantMap &descriptor,
    const QString &path,
    QString *diagnostic
);

bool validateObjectValues(
    const QVariantMap &values,
    const QVariantList &descriptors,
    const QString &path,
    QString *diagnostic
)
{
    QHash<QString, QVariantMap> byName;
    for (const QVariant &entry : descriptors) {
        const QVariantMap descriptor = entry.toMap();
        const QString name = descriptor.value(QStringLiteral("name")).toString();
        if (name.isEmpty() || byName.contains(name)) {
            *diagnostic = QStringLiteral("%1 contains a missing or duplicate settings descriptor name.").arg(path);
            return false;
        }
        byName.insert(name, descriptor);
    }

    for (auto iterator = values.constBegin(); iterator != values.constEnd(); ++iterator) {
        const auto descriptor = byName.constFind(iterator.key());
        if (descriptor == byName.cend()) {
            *diagnostic = QStringLiteral("%1 contains undeclared setting '%2'.").arg(path, iterator.key());
            return false;
        }
        if (!validateDescriptorValue(iterator.value(), descriptor.value(),
                                     path + QLatin1Char('.') + iterator.key(), diagnostic))
            return false;
    }
    return true;
}

bool validateDescriptorValue(
    const QVariant &value,
    const QVariantMap &descriptor,
    const QString &path,
    QString *diagnostic
)
{
    const QString type = descriptor.value(QStringLiteral("type")).toString();
    bool typeValid = false;
    double numericValue = 0;

    if (type == QStringLiteral("boolean")) {
        typeValid = value.metaType().id() == QMetaType::Bool;
    } else if (type == QStringLiteral("integer") || type == QStringLiteral("real")) {
        bool ok = false;
        numericValue = value.toDouble(&ok);
        typeValid = ok && std::isfinite(numericValue)
            && (type != QStringLiteral("integer") || std::floor(numericValue) == numericValue);
    } else if (type == QStringLiteral("string")) {
        typeValid = value.metaType().id() == QMetaType::QString;
    } else if (type == QStringLiteral("object")) {
        typeValid = value.canConvert<QVariantMap>();
    } else if (type == QStringLiteral("array")) {
        typeValid = value.canConvert<QVariantList>();
    } else {
        *diagnostic = QStringLiteral("%1 uses unsupported provider setting type '%2'.").arg(path, type);
        return false;
    }

    if (!typeValid) {
        *diagnostic = QStringLiteral("%1 has the wrong value type; expected %2.").arg(path, type);
        return false;
    }

    if (type == QStringLiteral("integer") || type == QStringLiteral("real")) {
        if (descriptor.contains(QStringLiteral("minimum"))
            && numericValue < descriptor.value(QStringLiteral("minimum")).toDouble()) {
            *diagnostic = QStringLiteral("%1 is below its declared minimum.").arg(path);
            return false;
        }
        if (descriptor.contains(QStringLiteral("maximum"))
            && numericValue > descriptor.value(QStringLiteral("maximum")).toDouble()) {
            *diagnostic = QStringLiteral("%1 exceeds its declared maximum.").arg(path);
            return false;
        }
    }

    if (descriptor.contains(QStringLiteral("enumValues"))) {
        const QVariantList allowed = descriptor.value(QStringLiteral("enumValues")).toList();
        if (!allowed.contains(value)) {
            *diagnostic = QStringLiteral("%1 is not one of its declared enum values.").arg(path);
            return false;
        }
    }

    if (type == QStringLiteral("object")) {
        const QVariantList children = descriptor.value(QStringLiteral("properties")).toList();
        if (children.isEmpty() && !value.toMap().isEmpty()) {
            *diagnostic = QStringLiteral("%1 has no declared child properties.").arg(path);
            return false;
        }
        if (!validateObjectValues(value.toMap(), children, path, diagnostic))
            return false;
    }
    return true;
}

QStringList canonicalSurfaceRoles()
{
    return {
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
}

} // namespace

EngineRuntimeHost::EngineRuntimeHost(
    QQmlEngine *engine,
    const QString &providerRoot,
    const QString &skinRoot,
    const QString &configurationDirectory,
    qint64 trustedOwnerId,
    QObject *parent
)
    : QObject(parent)
    , m_engine(engine)
    , m_providerRoot(QDir::cleanPath(QFileInfo(providerRoot).absoluteFilePath()))
    , m_skinRoot(QDir::cleanPath(QFileInfo(skinRoot).absoluteFilePath()))
    , m_configurationDirectory(configurationDirectory)
    , m_trustedOwnerId(trustedOwnerId)
{
    if (m_engine) {
        m_runtimeContext = new EngineRuntimeContext(m_engine);
        m_engine->rootContext()->setContextProperty(QStringLiteral("n0metryRuntime"), m_runtimeContext);
    }
}

bool EngineRuntimeHost::initialize(QString *diagnostic)
{
    if (!m_engine) {
        const QString message = QStringLiteral("N0metry Runtime cannot initialize without a QQmlEngine.");
        if (diagnostic)
            *diagnostic = message;
        return false;
    }

    m_configurationCoordinator = new GlobalConfigurationCoordinator(
        m_configurationDirectory, this
    );
    QString configurationDiagnostic;
    const bool configurationLoaded = m_configurationCoordinator->initialize(&configurationDiagnostic);
    m_globalSettingsAdapter = m_configurationCoordinator->attachEngine(
        m_engine, QStringLiteral("n0metryGlobalSettings"), nullptr
    );

    applyGlobalSnapshot(m_configurationCoordinator->snapshot(),
                        m_configurationCoordinator->revision());
    connect(m_configurationCoordinator, &GlobalConfigurationCoordinator::snapshotChanged,
            this, &EngineRuntimeHost::applyGlobalSnapshot);

    QString compositionDiagnostic;
    const bool compositionLoaded = loadDefaultComposition(&compositionDiagnostic);
    if (!compositionLoaded) {
        m_runtimeContext->setDiagnostic(compositionDiagnostic);
        if (diagnostic)
            *diagnostic = compositionDiagnostic;
        return false;
    }

    QStringList diagnostics = m_providerSettingsDiagnostics;
    if (!configurationLoaded && !configurationDiagnostic.isEmpty())
        diagnostics.append(configurationDiagnostic);
    const QString combinedDiagnostic = diagnostics.join(QLatin1Char('\\n'));
    m_runtimeContext->setDiagnostic(combinedDiagnostic);
    if (diagnostic)
        *diagnostic = combinedDiagnostic;
    return true;
}

EngineRuntimeContext *EngineRuntimeHost::runtimeContext() const
{
    return m_runtimeContext;
}

GlobalConfigurationCoordinator *EngineRuntimeHost::configurationCoordinator() const
{
    return m_configurationCoordinator;
}

bool EngineRuntimeHost::loadDefaultComposition(QString *diagnostic)
{
    m_providerSettingsDiagnostics.clear();
    ProviderCompositionResolver resolver(m_trustedOwnerId);
    ProviderCompositionSelection selection;
    if (!resolver.resolve(m_providerRoot, m_skinRoot,
                          QStringLiteral("n0ctanedev.n0ir"),
                          &selection, diagnostic))
        return false;

    QHash<QString, QObject *> candidate;
    QVector<QObject *> stagedObjects;
    for (const QString &category : categories) {
        const auto package = selection.providers.constFind(category);
        if (package == selection.providers.cend()) {
            *diagnostic = QStringLiteral("The validated N0ir skin is missing provider category '%1'.").arg(category);
            qDeleteAll(stagedObjects);
            return false;
        }

        QObject *provider = nullptr;
        if (!loadProvider(category, package->packageDirectory, package->defaults,
                          &provider, diagnostic)) {
            qDeleteAll(stagedObjects);
            return false;
        }
        stagedObjects.append(provider);
        candidate.insert(category, provider);
    }

    QObject *geometry = candidate.value(QStringLiteral("Geometry"));
    QObject *material = candidate.value(QStringLiteral("Material"));
    const QStringList roles = canonicalSurfaceRoles();
    const QVariantMap exports = material->property("surfaceRoleExportNames").toMap();
    const QStringList exportKeys = exports.keys();
    QSet<QString> actualRoles(exportKeys.cbegin(), exportKeys.cend());
    const QSet<QString> expectedRoles(roles.cbegin(), roles.cend());
    if (actualRoles != expectedRoles) {
        *diagnostic = QStringLiteral("The candidate Material provider does not expose exactly the 25 canonical Surface roles.");
        qDeleteAll(stagedObjects);
        return false;
    }
    if (!hasProperty(geometry, "surfaceShape") || !geometry->property("surfaceShape").isValid()) {
        *diagnostic = QStringLiteral("The candidate Geometry provider does not expose its role-aware surfaceShape factory.");
        qDeleteAll(stagedObjects);
        return false;
    }

    for (const QString &role : roles) {
        const QString exportName = exports.value(role).toString();
        if (exportName.isEmpty() || !hasProperty(material, exportName.toUtf8().constData())
            || !material->property(exportName.toUtf8().constData()).isValid()) {
            *diagnostic = QStringLiteral("The candidate Material provider is missing the factory for '%1'.").arg(role);
            qDeleteAll(stagedObjects);
            return false;
        }
    }

    for (QObject *object : stagedObjects)
        object->setParent(m_engine);
    m_runtimeContext->publishProviders(candidate, selection.skinId, {});
    applyGlobalSnapshot(m_configurationCoordinator->snapshot(),
                        m_configurationCoordinator->revision());
    diagnostic->clear();
    return true;
}

bool EngineRuntimeHost::loadProvider(
    const QString &category,
    const QString &packageDirectory,
    const QJsonObject &defaults,
    QObject **provider,
    QString *diagnostic
)
{
    const QString rootPath = QDir(packageDirectory).filePath(QStringLiteral("Provider.qml"));
    QQmlComponent component(m_engine, QUrl::fromLocalFile(rootPath));
    if (component.isError()) {
        *diagnostic = QStringLiteral("Could not load %1 provider entry:\n%2")
                          .arg(category, componentErrors(component));
        return false;
    }

    QVariantMap initialProperties;
    const QVariantMap defaultValues = defaults.toVariantMap();
    if (category == QStringLiteral("Geometry")
        || category == QStringLiteral("Material")
        || category == QStringLiteral("Typography")
        || category == QStringLiteral("Motion")
        || category == QStringLiteral("SFX")) {
        initialProperties.insert(QStringLiteral("settings"), defaultValues);
    }
    if (category == QStringLiteral("SFX"))
        initialProperties.insert(QStringLiteral("packageRoot"), packageDirectory);
    if (category == QStringLiteral("Color")) {
        initialProperties.insert(
            QStringLiteral("globalSettings"),
            globalSettingsWithRevision(m_configurationCoordinator->snapshot(),
                                       m_configurationCoordinator->revision())
        );
    }
    if (category == QStringLiteral("Typography")) {
        initialProperties.insert(QStringLiteral("globalContext"), m_runtimeContext->globalContext());
    }
    if (category == QStringLiteral("Motion")) {
        initialProperties.insert(QStringLiteral("accessibilityContext"),
                                 m_runtimeContext->accessibilityContext());
    }

    QObject *root = component.createWithInitialProperties(initialProperties, m_engine->rootContext());
    if (!root) {
        *diagnostic = QStringLiteral("Could not instantiate %1 provider entry:\n%2")
                          .arg(category, componentErrors(component));
        return false;
    }
    if (!validateProvider(root, category, defaults, diagnostic)) {
        delete root;
        return false;
    }

    if (hasProperty(root, "settings") && hasProperty(root, "settingsMetadata")) {
        const QVariantMap metadata = root->property("settingsMetadata").toMap();
        const int schemaVersion = metadata.value(QStringLiteral("schemaVersion")).toInt();
        QJsonObject overrides;
        QString overrideDiagnostic;
        ProviderSettingsStore settingsStore(m_configurationDirectory);
        const QString packageId = QFileInfo(packageDirectory).dir().dirName();
        bool overridesValid = settingsStore.loadOverrides(
            packageId, category, schemaVersion, &overrides, &overrideDiagnostic
        );

        const QVariantList descriptors =
            metadata.value(QStringLiteral("properties")).toList();
        if (overridesValid
            && !validateObjectValues(overrides.toVariantMap(), descriptors,
                                     category + QStringLiteral(" user settings"),
                                     &overrideDiagnostic)) {
            overridesValid = false;
        }
        if (overridesValid && category == QStringLiteral("SFX")
            && !validateSfxEventOverrides(root, overrides.toVariantMap(),
                                          packageDirectory, &overrideDiagnostic)) {
            overridesValid = false;
        }

        QVariantMap effectiveSettings = defaults.toVariantMap();
        if (overridesValid)
            effectiveSettings = mergeSettingsMaps(effectiveSettings, overrides.toVariantMap());
        else if (!overrideDiagnostic.isEmpty())
            m_providerSettingsDiagnostics.append(
                category + QStringLiteral(" user settings were ignored: ") + overrideDiagnostic
            );

        if (!root->setProperty("settings", effectiveSettings)) {
            *diagnostic = QStringLiteral("The %1 provider rejected its validated settings snapshot.")
                              .arg(category);
            delete root;
            return false;
        }
    }

    *provider = root;
    return true;
}

bool EngineRuntimeHost::validateProvider(
    QObject *provider,
    const QString &category,
    const QJsonObject &defaults,
    QString *diagnostic
) const
{
    if (!provider) {
        *diagnostic = QStringLiteral("The %1 provider entry did not create an object.").arg(category);
        return false;
    }

    if (!hasProperty(provider, "settingsMetadata")) {
        if (!defaults.isEmpty()) {
            *diagnostic = QStringLiteral("The %1 provider has defaults but exposes no settingsMetadata.").arg(category);
            return false;
        }
        return true;
    }

    const QVariantMap metadata = provider->property("settingsMetadata").toMap();
    if (metadata.value(QStringLiteral("schemaVersion")).toInt() != 1
        || !metadata.value(QStringLiteral("properties")).canConvert<QVariantList>()) {
        *diagnostic = QStringLiteral("The %1 provider exposes an unsupported settingsMetadata schema.").arg(category);
        return false;
    }

    if (!validateObjectValues(defaults.toVariantMap(),
                              metadata.value(QStringLiteral("properties")).toList(),
                              category, diagnostic))
        return false;

    diagnostic->clear();
    return true;
}

void EngineRuntimeHost::applyGlobalSnapshot(const QVariantMap &snapshot, qulonglong revision)
{
    if (!m_runtimeContext)
        return;
    m_runtimeContext->setGlobalSnapshot(snapshot, revision);
}

} // namespace N0metry::Host
