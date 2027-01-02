#include "ProviderSettingsStore.h"

#include <QDir>
#include <QFile>
#include <QFileDevice>
#include <QFileInfo>
#include <QJsonDocument>
#include <QTemporaryDir>
#include <QtTest>

using N0metry::Host::ProviderSettingsStore;

class ProviderSettingsStoreTests final : public QObject
{
    Q_OBJECT

private:
    static bool writeDocument(const QString &path, const QByteArray &bytes)
    {
        if (!QDir().mkpath(QFileInfo(path).absolutePath()))
            return false;
        QFile file(path);
        if (!file.open(QIODevice::WriteOnly | QIODevice::Truncate))
            return false;
        if (file.write(bytes) != bytes.size())
            return false;
        file.close();
        return QFile::setPermissions(path,
            QFileDevice::ReadOwner | QFileDevice::WriteOwner);
    }

private slots:
    void absentOverrideUsesInstalledDefaults()
    {
        QTemporaryDir directory;
        QVERIFY(directory.isValid());
        ProviderSettingsStore store(directory.path());
        QJsonObject overrides{{QStringLiteral("existing"), true}};
        QString diagnostic;
        QVERIFY2(store.loadOverrides(
            QStringLiteral("n0ctanedev.n0ir"), QStringLiteral("SFX"), 1,
            &overrides, &diagnostic
        ), qPrintable(diagnostic));
        QVERIFY(overrides.isEmpty());
        QVERIFY(diagnostic.isEmpty());
    }

    void readsVersionedPartialProviderOverride()
    {
        QTemporaryDir directory;
        QVERIFY(directory.isValid());
        ProviderSettingsStore store(directory.path());
        const QString path = store.settingsFilePath(
            QStringLiteral("n0ctanedev.n0ir"), QStringLiteral("SFX")
        );
        const QByteArray bytes = R"({
            "schemaVersion": 1,
            "settings": {
                "channels": { "Events": { "gain": 0.45 } },
                "eventOverrides": {
                    "n0.sfx.pointer.hover.enter": "/tmp/custom-hover.wav"
                }
            }
        })";
        QVERIFY(writeDocument(path, bytes));

        QJsonObject overrides;
        QString diagnostic;
        QVERIFY2(store.loadOverrides(
            QStringLiteral("n0ctanedev.n0ir"), QStringLiteral("SFX"), 1,
            &overrides, &diagnostic
        ), qPrintable(diagnostic));
        QCOMPARE(overrides.value(QStringLiteral("channels")).toObject()
                     .value(QStringLiteral("Events")).toObject()
                     .value(QStringLiteral("gain")).toDouble(), 0.45);
        QCOMPARE(overrides.value(QStringLiteral("eventOverrides")).toObject()
                     .value(QStringLiteral("n0.sfx.pointer.hover.enter")).toString(),
                 QStringLiteral("/tmp/custom-hover.wav"));
    }

    void rejectsFutureSchemaWithoutReturningPartialValues()
    {
        QTemporaryDir directory;
        QVERIFY(directory.isValid());
        ProviderSettingsStore store(directory.path());
        const QString path = store.settingsFilePath(
            QStringLiteral("n0ctanedev.n0ir"), QStringLiteral("Material")
        );
        QVERIFY(writeDocument(path,
            R"({"schemaVersion":2,"settings":{"opacityScale":0.5}})"));

        QJsonObject overrides{{QStringLiteral("stale"), true}};
        QString diagnostic;
        QVERIFY(!store.loadOverrides(
            QStringLiteral("n0ctanedev.n0ir"), QStringLiteral("Material"), 1,
            &overrides, &diagnostic
        ));
        QVERIFY(overrides.isEmpty());
        QVERIFY(!diagnostic.isEmpty());
    }

    void rejectsDuplicateKeysIncludingEscapedEquivalent()
    {
        QTemporaryDir directory;
        QVERIFY(directory.isValid());
        ProviderSettingsStore store(directory.path());
        const QString path = store.settingsFilePath(
            QStringLiteral("n0ctanedev.n0ir"), QStringLiteral("Geometry")
        );
        QVERIFY(writeDocument(path,
            R"({"schemaVersion":1,"settings":{"gain":1,"\u0067ain":2}})"));

        QJsonObject overrides;
        QString diagnostic;
        QVERIFY(!store.loadOverrides(
            QStringLiteral("n0ctanedev.n0ir"), QStringLiteral("Geometry"), 1,
            &overrides, &diagnostic
        ));
        QVERIFY(overrides.isEmpty());
        QVERIFY(diagnostic.contains(QStringLiteral("Duplicate JSON object key")));
    }

    void rejectsInvalidCategoryAndSymlinkedSettingsFile()
    {
        QTemporaryDir directory;
        QVERIFY(directory.isValid());
        ProviderSettingsStore store(directory.path());
        QJsonObject overrides;
        QString diagnostic;
        QVERIFY(!store.loadOverrides(
            QStringLiteral("n0ctanedev.n0ir"), QStringLiteral("../SFX"), 1,
            &overrides, &diagnostic
        ));

        const QString path = store.settingsFilePath(
            QStringLiteral("n0ctanedev.n0ir"), QStringLiteral("SFX")
        );
        QVERIFY(writeDocument(path + QStringLiteral(".target"),
            R"({"schemaVersion":1,"settings":{}})"));
        QVERIFY(QFile::link(path + QStringLiteral(".target"), path));
        QVERIFY(!store.loadOverrides(
            QStringLiteral("n0ctanedev.n0ir"), QStringLiteral("SFX"), 1,
            &overrides, &diagnostic
        ));
        QVERIFY(diagnostic.contains(QStringLiteral("symbolic link")));
    }
};

QTEST_GUILESS_MAIN(ProviderSettingsStoreTests)

#include "tst_provider_settings_store.moc"
