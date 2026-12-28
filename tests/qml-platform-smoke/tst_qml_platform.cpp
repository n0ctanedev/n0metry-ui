#include <QtQuickTest>

#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonParseError>
#include <QJsonObject>
#include <QQmlComponent>
#include <QQmlContext>
#include <QQmlEngine>
#include <QRegularExpression>
#include <QSet>
#include <QStringList>
#include <QUrl>
#include <QVariantMap>

namespace {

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

class ProviderTestSetup final : public QObject
{
    Q_OBJECT

public slots:
    void qmlEngineAvailable(QQmlEngine *engine)
    {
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

        QVariantMap hostDiagnostics;
        hostDiagnostics.insert(QStringLiteral("metadataValid"), true);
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
        hostDiagnostics.insert(QStringLiteral("materialProvider"), QVariant::fromValue(materialProvider));
        hostDiagnostics.insert(QStringLiteral("alternateMaterialProvider"), QVariant::fromValue(alternateMaterialProvider));
        hostDiagnostics.insert(QStringLiteral("alternateMetadataValid"), true);
        engine->rootContext()->setContextProperty(QStringLiteral("providerTestHost"), hostDiagnostics);
    }
};

QUICK_TEST_MAIN_WITH_SETUP(n0metry_qml_platform, ProviderTestSetup)

#include "tst_qml_platform.moc"
