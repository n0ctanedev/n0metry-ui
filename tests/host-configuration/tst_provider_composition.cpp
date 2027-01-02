#include "ProviderCompositionResolver.h"

#include <QDir>
#include <QFile>
#include <QFileDevice>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QTemporaryDir>
#include <QtTest>

#include <unistd.h>

using N0metry::Host::ProviderCompositionResolver;
using N0metry::Host::ProviderCompositionSelection;

namespace {

QJsonObject readObject(const QString &path)
{
    QFile file(path);
    if (!file.open(QIODevice::ReadOnly))
        return {};
    const QJsonDocument document = QJsonDocument::fromJson(file.readAll());
    return document.isObject() ? document.object() : QJsonObject{};
}

bool writeSkinManifest(
    const QString &skinRoot,
    const QJsonObject &manifest,
    QString *manifestPath
)
{
    const QString directory = QDir(skinRoot).filePath(QStringLiteral("n0ctanedev.n0ir"));
    if (!QDir().mkpath(directory))
        return false;
    *manifestPath = QDir(directory).filePath(QStringLiteral("skin.json"));
    QFile file(*manifestPath);
    if (!file.open(QIODevice::WriteOnly | QIODevice::Truncate))
        return false;
    const QByteArray bytes = QJsonDocument(manifest).toJson(QJsonDocument::Indented);
    if (file.write(bytes) != bytes.size())
        return false;
    file.close();
    return QFile::setPermissions(*manifestPath,
                                 QFileDevice::ReadOwner | QFileDevice::WriteOwner);
}

} // namespace

class ProviderCompositionTests final : public QObject
{
    Q_OBJECT

private slots:
    void resolvesCompleteInstalledSkin()
    {
        ProviderCompositionResolver resolver(N0METRY_TEST_TRUSTED_UID);
        ProviderCompositionSelection selection;
        QString diagnostic;
        QVERIFY2(resolver.resolve(
                     QString::fromUtf8(N0METRY_TEST_PROVIDER_ROOT),
                     QString::fromUtf8(N0METRY_TEST_SKIN_ROOT),
                     QStringLiteral("n0ctanedev.n0ir"),
                     &selection,
                     &diagnostic
                 ), qPrintable(diagnostic));

        QCOMPARE(selection.skinId, QStringLiteral("n0ctanedev.n0ir"));
        QCOMPARE(selection.providers.size(), 8);
        QCOMPARE(selection.providers.value(QStringLiteral("Geometry")).packageId,
                 QStringLiteral("n0ctanedev.n0ir"));
        QCOMPARE(selection.providers.value(QStringLiteral("Geometry")).apiMajor, 1);
        QCOMPARE(selection.providers.value(QStringLiteral("Material")).providerVersion,
                 QStringLiteral("1.0.0"));
        const QJsonArray materialDependencies =
            selection.providers.value(QStringLiteral("Material")).metadata
                .value(QStringLiteral("dependencies")).toArray();
        QCOMPARE(materialDependencies.size(), 2);
        QCOMPARE(selection.providers.value(QStringLiteral("Geometry")).defaults
                     .value(QStringLiteral("surfaceProfiles")).toObject().size(), 25);
    }

    void rejectsVersionDriftWithoutPublishingPartialSelection()
    {
        QTemporaryDir temporaryDirectory;
        QVERIFY(temporaryDirectory.isValid());
        QJsonObject skin = readObject(QDir(QString::fromUtf8(N0METRY_TEST_SKIN_ROOT))
                                          .filePath(QStringLiteral("n0ctanedev.n0ir/skin.json")));
        QVERIFY(!skin.isEmpty());
        QJsonObject pins = skin.value(QStringLiteral("providers")).toObject();
        QJsonObject materialPin = pins.value(QStringLiteral("Material")).toObject();
        materialPin.insert(QStringLiteral("providerVersion"), QStringLiteral("9.9.9"));
        pins.insert(QStringLiteral("Material"), materialPin);
        skin.insert(QStringLiteral("providers"), pins);
        QString writtenPath;
        QVERIFY(writeSkinManifest(temporaryDirectory.path(), skin, &writtenPath));

        ProviderCompositionResolver resolver(N0METRY_TEST_TRUSTED_UID);
        ProviderCompositionSelection selection;
        QString diagnostic;
        QVERIFY(!resolver.resolve(
            QString::fromUtf8(N0METRY_TEST_PROVIDER_ROOT),
            temporaryDirectory.path(),
            QStringLiteral("n0ctanedev.n0ir"),
            &selection,
            &diagnostic
        ));
        QVERIFY(diagnostic.contains(QStringLiteral("does not match")));
        QVERIFY(selection.providers.isEmpty());
    }

    void rejectsDuplicateManifestKeys()
    {
        QTemporaryDir temporaryDirectory;
        QVERIFY(temporaryDirectory.isValid());
        const QString directory = QDir(temporaryDirectory.path()).filePath(
            QStringLiteral("n0ctanedev.n0ir")
        );
        QVERIFY(QDir().mkpath(directory));
        const QString path = QDir(directory).filePath(QStringLiteral("skin.json"));
        QFile file(path);
        QVERIFY(file.open(QIODevice::WriteOnly));
        const QByteArray duplicate =
            R"({"schemaVersion":1,"schemaVersion":1,"providers":{}})";
        QCOMPARE(file.write(duplicate), qint64(duplicate.size()));
        file.close();
        QVERIFY(QFile::setPermissions(path,
                                      QFileDevice::ReadOwner | QFileDevice::WriteOwner));

        ProviderCompositionResolver resolver(N0METRY_TEST_TRUSTED_UID);
        ProviderCompositionSelection selection;
        QString diagnostic;
        QVERIFY(!resolver.resolve(
            QString::fromUtf8(N0METRY_TEST_PROVIDER_ROOT),
            temporaryDirectory.path(),
            QStringLiteral("n0ctanedev.n0ir"),
            &selection,
            &diagnostic
        ));
        QVERIFY(diagnostic.contains(QStringLiteral("Duplicate JSON object key")));
    }

    void rejectsUnknownOrIncompleteCategoryMap()
    {
        QTemporaryDir temporaryDirectory;
        QVERIFY(temporaryDirectory.isValid());
        QJsonObject skin = readObject(QDir(QString::fromUtf8(N0METRY_TEST_SKIN_ROOT))
                                          .filePath(QStringLiteral("n0ctanedev.n0ir/skin.json")));
        QJsonObject pins = skin.value(QStringLiteral("providers")).toObject();
        pins.remove(QStringLiteral("Iconography"));
        pins.insert(QStringLiteral("Icons"), QJsonObject{
            {QStringLiteral("packageId"), QStringLiteral("n0ctanedev.n0ir")},
            {QStringLiteral("providerVersion"), QStringLiteral("1.0.0")},
            {QStringLiteral("apiMajor"), 1}
        });
        skin.insert(QStringLiteral("providers"), pins);
        QString writtenPath;
        QVERIFY(writeSkinManifest(temporaryDirectory.path(), skin, &writtenPath));

        ProviderCompositionResolver resolver(N0METRY_TEST_TRUSTED_UID);
        ProviderCompositionSelection selection;
        QString diagnostic;
        QVERIFY(!resolver.resolve(
            QString::fromUtf8(N0METRY_TEST_PROVIDER_ROOT),
            temporaryDirectory.path(),
            QStringLiteral("n0ctanedev.n0ir"),
            &selection,
            &diagnostic
        ));
        QVERIFY(diagnostic.contains(QStringLiteral("exactly the eight canonical")));
    }

    void rejectsSymbolicLinkProviderAndSkinRoots()
    {
        QTemporaryDir temporaryDirectory;
        QVERIFY(temporaryDirectory.isValid());

        const QString providerRoot = QString::fromUtf8(N0METRY_TEST_PROVIDER_ROOT);
        const QString skinRoot = QString::fromUtf8(N0METRY_TEST_SKIN_ROOT);
        const QString linkedProviderRoot =
            QDir(temporaryDirectory.path()).filePath(QStringLiteral("providers-link"));
        const QByteArray providerTarget = QFile::encodeName(providerRoot);
        const QByteArray providerLink = QFile::encodeName(linkedProviderRoot);
        QCOMPARE(::symlink(providerTarget.constData(), providerLink.constData()), 0);

        ProviderCompositionResolver resolver(N0METRY_TEST_TRUSTED_UID);
        ProviderCompositionSelection selection;
        QString diagnostic;
        QVERIFY(!resolver.resolve(
            linkedProviderRoot, skinRoot, QStringLiteral("n0ctanedev.n0ir"),
            &selection, &diagnostic
        ));
        QVERIFY(diagnostic.contains(QStringLiteral("symbolic link")));
        QVERIFY(selection.providers.isEmpty());

        const QString linkedSkinRoot =
            QDir(temporaryDirectory.path()).filePath(QStringLiteral("skins-link"));
        const QByteArray skinTarget = QFile::encodeName(skinRoot);
        const QByteArray skinLink = QFile::encodeName(linkedSkinRoot);
        QCOMPARE(::symlink(skinTarget.constData(), skinLink.constData()), 0);

        diagnostic.clear();
        QVERIFY(!resolver.resolve(
            providerRoot, linkedSkinRoot, QStringLiteral("n0ctanedev.n0ir"),
            &selection, &diagnostic
        ));
        QVERIFY(diagnostic.contains(QStringLiteral("symbolic link")));
        QVERIFY(selection.providers.isEmpty());
    }

    void rejectsNestedSymbolicLinksInsideTrustedSkinTree()
    {
        QTemporaryDir temporaryDirectory;
        QVERIFY(temporaryDirectory.isValid());
        const QString linkedEntry =
            QDir(temporaryDirectory.path()).filePath(QStringLiteral("external-skin-tree"));
        const QByteArray target = QFile::encodeName(
            QString::fromUtf8(N0METRY_TEST_SKIN_ROOT)
        );
        const QByteArray link = QFile::encodeName(linkedEntry);
        QCOMPARE(::symlink(target.constData(), link.constData()), 0);

        ProviderCompositionResolver resolver(N0METRY_TEST_TRUSTED_UID);
        ProviderCompositionSelection selection;
        QString diagnostic;
        QVERIFY(!resolver.resolve(
            QString::fromUtf8(N0METRY_TEST_PROVIDER_ROOT),
            temporaryDirectory.path(),
            QStringLiteral("n0ctanedev.n0ir"),
            &selection,
            &diagnostic
        ));
        QVERIFY(diagnostic.contains(QStringLiteral("symbolic link")));
        QVERIFY(selection.providers.isEmpty());
    }

    void rejectsMissingProviderGroupWithoutPartialSelection()
    {
        QTemporaryDir temporaryDirectory;
        QVERIFY(temporaryDirectory.isValid());
        QJsonObject skin = readObject(QDir(QString::fromUtf8(N0METRY_TEST_SKIN_ROOT))
                                          .filePath(QStringLiteral("n0ctanedev.n0ir/skin.json")));
        QVERIFY(!skin.isEmpty());
        QJsonObject pins = skin.value(QStringLiteral("providers")).toObject();
        QJsonObject geometryPin = pins.value(QStringLiteral("Geometry")).toObject();
        geometryPin.insert(QStringLiteral("packageId"), QStringLiteral("missing.owner"));
        pins.insert(QStringLiteral("Geometry"), geometryPin);
        skin.insert(QStringLiteral("providers"), pins);

        QString writtenPath;
        QVERIFY(writeSkinManifest(temporaryDirectory.path(), skin, &writtenPath));
        ProviderCompositionResolver resolver(N0METRY_TEST_TRUSTED_UID);
        ProviderCompositionSelection selection;
        QString diagnostic;
        QVERIFY(!resolver.resolve(
            QString::fromUtf8(N0METRY_TEST_PROVIDER_ROOT),
            temporaryDirectory.path(),
            QStringLiteral("n0ctanedev.n0ir"),
            &selection,
            &diagnostic
        ));
        QVERIFY(!diagnostic.isEmpty());
        QVERIFY(selection.providers.isEmpty());
    }



    void rejectsProviderTreeOwnedByDifferentTrustedIdentity()
    {
        ProviderCompositionResolver resolver(
            static_cast<qint64>(N0METRY_TEST_TRUSTED_UID) + 1
        );
        ProviderCompositionSelection selection;
        QString diagnostic;
        QVERIFY(!resolver.resolve(
            QString::fromUtf8(N0METRY_TEST_PROVIDER_ROOT),
            QString::fromUtf8(N0METRY_TEST_SKIN_ROOT),
            QStringLiteral("n0ctanedev.n0ir"),
            &selection,
            &diagnostic
        ));
        QVERIFY(diagnostic.contains(QStringLiteral("not owned by the trusted system owner")));
        QVERIFY(selection.providers.isEmpty());
    }

    void rejectsGroupWritableProviderRoot()
    {
        QTemporaryDir temporaryDirectory;
        QVERIFY(temporaryDirectory.isValid());
        const QFileDevice::Permissions original = QFile::permissions(temporaryDirectory.path());
        QVERIFY(QFile::setPermissions(
            temporaryDirectory.path(), original | QFileDevice::WriteGroup
        ));

        ProviderCompositionResolver resolver(N0METRY_TEST_TRUSTED_UID);
        ProviderCompositionSelection selection;
        QString diagnostic;
        QVERIFY(!resolver.resolve(
            temporaryDirectory.path(),
            QString::fromUtf8(N0METRY_TEST_SKIN_ROOT),
            QStringLiteral("n0ctanedev.n0ir"),
            &selection,
            &diagnostic
        ));
        QVERIFY(diagnostic.contains(QStringLiteral("writable by an untrusted group")));
        QVERIFY(selection.providers.isEmpty());
    }


};

QTEST_GUILESS_MAIN(ProviderCompositionTests)

#include "tst_provider_composition.moc"
