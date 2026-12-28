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
#include <QVariantMap>

namespace {

QString validateProviderMetadata(const QJsonObject &metadata)
{
    if (metadata.value("schemaVersion").toInt() != 1) {
        return QStringLiteral("Unsupported provider metadata schema version.");
    }

    const QString packageId = metadata.value("packageId").toString();
    const QString category = metadata.value("category").toString();
    const QString moduleUri = metadata.value("moduleUri").toString();
    const QString entryType = metadata.value("entryType").toString();
    const QString providerVersion = metadata.value("providerVersion").toString();

    static const QRegularExpression packageIdPattern(
        QStringLiteral("^[A-Za-z][A-Za-z0-9_]*\\.[A-Za-z][A-Za-z0-9_]*$")
    );
    if (!packageIdPattern.match(packageId).hasMatch()) {
        return QStringLiteral("Invalid provider package identity '%1'.").arg(packageId);
    }

    static const QStringList canonicalCategories = {
        QStringLiteral("Geometry"), QStringLiteral("Material"), QStringLiteral("Color"),
        QStringLiteral("Effects"), QStringLiteral("Typography"), QStringLiteral("Iconography"),
        QStringLiteral("Motion"), QStringLiteral("SFX")
    };
    if (!canonicalCategories.contains(category) || moduleUri.isEmpty()
        || entryType != QStringLiteral("Provider")) {
        return QStringLiteral("Provider metadata has an unknown category or missing module URI/Provider entry type.");
    }

    const QStringList packageParts = packageId.split(QLatin1Char('.'));
    const QString expectedModuleUri = QStringLiteral("N0metryProvider.%1.%2.%3")
        .arg(packageParts.value(0), packageParts.value(1), category);
    if (moduleUri != expectedModuleUri) {
        return QStringLiteral("Provider module URI '%1' does not match package/category identity '%2'.")
            .arg(moduleUri, expectedModuleUri);
    }

    static const QRegularExpression versionPattern(
        QStringLiteral("^[0-9]+\\.[0-9]+\\.[0-9]+$")
    );
    if (!versionPattern.match(providerVersion).hasMatch()) {
        return QStringLiteral("Provider version '%1' is not semantic major.minor.patch.")
            .arg(providerVersion);
    }

    const int apiMajor = metadata.value("apiMajor").toInt(-1);
    if (apiMajor != 1) {
        return QStringLiteral("Provider API major mismatch: expected 1, found %1.").arg(apiMajor);
    }

    if (!metadata.value("dependencies").isArray()) {
        return QStringLiteral("Provider dependencies must be an array.");
    }
    QSet<QString> dependencyCategories;
    const QJsonArray dependencies = metadata.value("dependencies").toArray();
    for (const QJsonValue &dependencyValue : dependencies) {
        if (!dependencyValue.isObject()) {
            return QStringLiteral("Every provider dependency must be an object.");
        }
        const QJsonObject dependency = dependencyValue.toObject();
        const QString dependencyCategory = dependency.value("category").toString();
        const int dependencyApiMajor = dependency.value("apiMajor").toInt(-1);
        if (!canonicalCategories.contains(dependencyCategory) || dependencyApiMajor < 1) {
            return QStringLiteral("Provider dependency has an invalid category or API major.");
        }
        if (dependencyCategory == category || dependencyCategories.contains(dependencyCategory)) {
            return QStringLiteral("Provider dependencies cannot repeat or depend on their own category.");
        }
        dependencyCategories.insert(dependencyCategory);
    }

    if (!metadata.value("dataDirectory").isString()
        || metadata.value("dataDirectory").toString() != QStringLiteral("data.d/")) {
        return QStringLiteral("Provider dataDirectory must identify the package-owned data.d/ directory.");
    }

    return {};
}

} // namespace

class ProviderTestSetup final : public QObject
{
    Q_OBJECT

public slots:
    void qmlEngineAvailable(QQmlEngine *engine)
    {
        const QString importRoot = QString::fromUtf8(N0METRY_PROVIDER_IMPORT_ROOT);
        const QString supportImportRoot = QString::fromUtf8(N0METRY_PROVIDER_SUPPORT_IMPORT_ROOT);
        const QString metadataPath = QString::fromUtf8(N0METRY_PROVIDER_METADATA_FILE);
        const QString moduleDirectory = QDir(importRoot).filePath(
            QStringLiteral("N0metryProvider/n0ctanedev/n0ir/Material")
        );
        const QString supportModuleDirectory = QDir(supportImportRoot).filePath(
            QStringLiteral("N0metryPrivate/ProviderSupport")
        );

        if (!QFileInfo::exists(QDir(moduleDirectory).filePath(QStringLiteral("qmldir")))) {
            qFatal("Installed provider qmldir is missing from %s.", qPrintable(moduleDirectory));
        }

        const bool sharedSupportModuleFilesPresent =
            QFileInfo::exists(QDir(supportModuleDirectory).filePath(QStringLiteral("qmldir")))
            && QFileInfo::exists(QDir(supportModuleDirectory).filePath(
                QStringLiteral("n0metry_provider_support.qmltypes")
            ));
        if (!sharedSupportModuleFilesPresent) {
            qFatal("Installed shared provider-support QML module is incomplete at %s.",
                   qPrintable(supportModuleDirectory));
        }

        engine->addImportPath(importRoot);
        engine->addImportPath(supportImportRoot);

        QFile metadataFile(metadataPath);
        if (!metadataFile.open(QIODevice::ReadOnly)) {
            qFatal("Could not read installed provider metadata at %s: %s",
                   qPrintable(metadataPath), qPrintable(metadataFile.errorString()));
        }

        QJsonParseError parseError;
        const QJsonDocument document = QJsonDocument::fromJson(metadataFile.readAll(), &parseError);
        if (parseError.error != QJsonParseError::NoError || !document.isObject()) {
            qFatal("Invalid provider metadata at %s: %s",
                   qPrintable(metadataPath), qPrintable(parseError.errorString()));
        }

        const QJsonObject metadata = document.object();
        const QString metadataDiagnostic = validateProviderMetadata(metadata);
        if (!metadataDiagnostic.isEmpty()) {
            qFatal("Installed provider metadata failed validation: %s",
                   qPrintable(metadataDiagnostic));
        }

        const QString categoryDirectory = QFileInfo(metadataPath).absolutePath();
        const QString defaultsPath = QDir(categoryDirectory).filePath(QStringLiteral("defaults.json"));
        const bool packageFilesPresent =
            QFileInfo::exists(defaultsPath)
            && QFileInfo::exists(QDir(categoryDirectory).filePath(
                QStringLiteral("data.d/provider-marker.txt")
            ));
        if (!packageFilesPresent) {
            qFatal("Installed provider package is missing defaults.json or data.d/ assets.");
        }

        QFile defaultsFile(defaultsPath);
        if (!defaultsFile.open(QIODevice::ReadOnly)) {
            qFatal("Could not read provider defaults at %s: %s",
                   qPrintable(defaultsPath), qPrintable(defaultsFile.errorString()));
        }
        QJsonParseError defaultsParseError;
        const QJsonDocument defaultsDocument =
            QJsonDocument::fromJson(defaultsFile.readAll(), &defaultsParseError);
        if (defaultsParseError.error != QJsonParseError::NoError || !defaultsDocument.isObject()) {
            qFatal("Invalid provider defaults at %s: %s",
                   qPrintable(defaultsPath), qPrintable(defaultsParseError.errorString()));
        }
        const QJsonValue defaultOpacityScaleValue =
            defaultsDocument.object().value(QStringLiteral("opacityScale"));
        const bool defaultsValid = defaultOpacityScaleValue.isDouble();
        if (!defaultsValid) {
            qFatal("Provider defaults must define numeric opacityScale independently of settings metadata.");
        }
        const double defaultOpacityScale = defaultOpacityScaleValue.toDouble();

        QJsonObject incompatibleMetadata = metadata;
        incompatibleMetadata.insert(QStringLiteral("apiMajor"), 2);
        const QString incompatibleApiDiagnostic = validateProviderMetadata(incompatibleMetadata);

        QQmlComponent missingProvider(
            engine,
            QStringLiteral("N0metryProvider.n0ctanedev.missing.Material"),
            QStringLiteral("Provider")
        );
        QString missingModuleDiagnostic;
        const bool missingProviderRejected = missingProvider.isError()
            && !missingProvider.errors().isEmpty();
        if (missingProviderRejected) {
            missingModuleDiagnostic = missingProvider.errors().first().toString();
        } else {
            missingModuleDiagnostic = QStringLiteral(
                "Unexpected success or missing Qt diagnostic for an uninstalled provider URI."
            );
        }

        QQmlComponent missingEntryType(
            engine,
            QStringLiteral("N0metryProvider.n0ctanedev.n0ir.Material"),
            QStringLiteral("MissingProvider")
        );
        const bool missingEntryTypeRejected = missingEntryType.isError()
            && !missingEntryType.errors().isEmpty();
        QString missingEntryTypeDiagnostic;
        if (missingEntryTypeRejected) {
            missingEntryTypeDiagnostic = missingEntryType.errors().first().toString();
        } else {
            missingEntryTypeDiagnostic = QStringLiteral(
                "Unexpected success or missing Qt diagnostic for an unexported provider entry type."
            );
        }

        QVariantMap hostDiagnostics;
        hostDiagnostics.insert(QStringLiteral("metadataValid"), true);
        hostDiagnostics.insert(QStringLiteral("metadataDiagnostic"), metadataDiagnostic);
        hostDiagnostics.insert(QStringLiteral("incompatibleApiDiagnostic"), incompatibleApiDiagnostic);
        hostDiagnostics.insert(QStringLiteral("missingModuleDiagnostic"), missingModuleDiagnostic);
        hostDiagnostics.insert(QStringLiteral("missingProviderRejected"), missingProviderRejected);
        hostDiagnostics.insert(QStringLiteral("missingEntryTypeRejected"), missingEntryTypeRejected);
        hostDiagnostics.insert(QStringLiteral("missingEntryTypeDiagnostic"), missingEntryTypeDiagnostic);
        hostDiagnostics.insert(QStringLiteral("packageFilesPresent"), packageFilesPresent);
        hostDiagnostics.insert(QStringLiteral("sharedSupportModuleFilesPresent"), sharedSupportModuleFilesPresent);
        hostDiagnostics.insert(QStringLiteral("defaultsValid"), defaultsValid);
        hostDiagnostics.insert(QStringLiteral("defaultOpacityScale"), defaultOpacityScale);
        hostDiagnostics.insert(QStringLiteral("metadataPackageId"), metadata.value("packageId").toString());
        hostDiagnostics.insert(QStringLiteral("metadataCategory"), metadata.value("category").toString());
        hostDiagnostics.insert(QStringLiteral("metadataModuleUri"), metadata.value("moduleUri").toString());
        hostDiagnostics.insert(QStringLiteral("metadataProviderVersion"), metadata.value("providerVersion").toString());
        hostDiagnostics.insert(QStringLiteral("metadataApiMajor"), metadata.value("apiMajor").toInt());
        hostDiagnostics.insert(QStringLiteral("metadataDependencyCount"), metadata.value("dependencies").toArray().size());
        hostDiagnostics.insert(
            QStringLiteral("metadataDependencies"),
            metadata.value("dependencies").toArray().toVariantList()
        );
        engine->rootContext()->setContextProperty(QStringLiteral("providerTestHost"), hostDiagnostics);
    }
};

QUICK_TEST_MAIN_WITH_SETUP(n0metry_qml_platform, ProviderTestSetup)

#include "tst_qml_platform.moc"
