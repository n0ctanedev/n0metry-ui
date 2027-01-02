#include "ProviderSettingsStore.h"

#include <QDir>
#include <QFile>
#include <QFileDevice>
#include <QFileInfo>
#include <QJsonDocument>
#include <QTemporaryDir>
#include <QThread>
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

    void updateOverridePatchesNestedValuesAndResetIsNarrow()
    {
        QTemporaryDir directory;
        QVERIFY(directory.isValid());
        ProviderSettingsStore store(directory.path());
        QString diagnostic;
        QJsonObject published;
        const auto accept = [](const QJsonObject &, QString *message) {
            message->clear();
            return true;
        };

        QVERIFY2(store.updateOverride(
            QStringLiteral("n0ctanedev.n0ir"), QStringLiteral("SFX"), 1,
            QStringList{QStringLiteral("channels"), QStringLiteral("Events"), QStringLiteral("gain")},
            QJsonValue(0.25), false, accept, &published, &diagnostic
        ), qPrintable(diagnostic));
        QVERIFY2(store.updateOverride(
            QStringLiteral("n0ctanedev.n0ir"), QStringLiteral("SFX"), 1,
            QStringList{QStringLiteral("channels"), QStringLiteral("Attentions"), QStringLiteral("gain")},
            QJsonValue(0.65), false, accept, &published, &diagnostic
        ), qPrintable(diagnostic));

        const QJsonObject channels = published.value(QStringLiteral("channels")).toObject();
        QCOMPARE(channels.value(QStringLiteral("Events")).toObject()
                     .value(QStringLiteral("gain")).toDouble(), 0.25);
        QCOMPARE(channels.value(QStringLiteral("Attentions")).toObject()
                     .value(QStringLiteral("gain")).toDouble(), 0.65);

        QVERIFY2(store.updateOverride(
            QStringLiteral("n0ctanedev.n0ir"), QStringLiteral("SFX"), 1,
            QStringList{QStringLiteral("channels"), QStringLiteral("Events"), QStringLiteral("gain")},
            QJsonValue(), true, accept, &published, &diagnostic
        ), qPrintable(diagnostic));
        const QJsonObject afterReset = published.value(QStringLiteral("channels")).toObject();
        QVERIFY(!afterReset.contains(QStringLiteral("Events")));
        QCOMPARE(afterReset.value(QStringLiteral("Attentions")).toObject()
                     .value(QStringLiteral("gain")).toDouble(), 0.65);

        const QString path = store.settingsFilePath(
            QStringLiteral("n0ctanedev.n0ir"), QStringLiteral("SFX")
        );
        const QFileDevice::Permissions permissions = QFile::permissions(path);
        QVERIFY(permissions.testFlag(QFileDevice::ReadOwner));
        QVERIFY(permissions.testFlag(QFileDevice::WriteOwner));
        QVERIFY(!permissions.testFlag(QFileDevice::ReadGroup));
        QVERIFY(!permissions.testFlag(QFileDevice::WriteGroup));
        QVERIFY(!permissions.testFlag(QFileDevice::ReadOther));
        QVERIFY(!permissions.testFlag(QFileDevice::WriteOther));
    }

    void rejectedUpdateLeavesPreviouslyCommittedDocumentUntouched()
    {
        QTemporaryDir directory;
        QVERIFY(directory.isValid());
        ProviderSettingsStore store(directory.path());
        QString diagnostic;
        QJsonObject published;
        const auto accept = [](const QJsonObject &, QString *message) {
            message->clear();
            return true;
        };
        QVERIFY2(store.updateOverride(
            QStringLiteral("n0ctanedev.n0ir"), QStringLiteral("Material"), 1,
            QStringList{QStringLiteral("opacityScale")}, QJsonValue(0.8),
            false, accept, &published, &diagnostic
        ), qPrintable(diagnostic));

        const QString path = store.settingsFilePath(
            QStringLiteral("n0ctanedev.n0ir"), QStringLiteral("Material")
        );
        QFile beforeFile(path);
        QVERIFY(beforeFile.open(QIODevice::ReadOnly));
        const QByteArray before = beforeFile.readAll();
        beforeFile.close();

        const auto reject = [](const QJsonObject &, QString *message) {
            *message = QStringLiteral("Rejected by test validator.");
            return false;
        };
        QVERIFY(!store.updateOverride(
            QStringLiteral("n0ctanedev.n0ir"), QStringLiteral("Material"), 1,
            QStringList{QStringLiteral("opacityScale")}, QJsonValue(2.5),
            false, reject, &published, &diagnostic
        ));
        QVERIFY(diagnostic.contains(QStringLiteral("Rejected by test validator.")));

        QFile afterFile(path);
        QVERIFY(afterFile.open(QIODevice::ReadOnly));
        QCOMPARE(afterFile.readAll(), before);
    }


    void concurrentUpdatesPreserveIndependentSettingLeaves()
    {
        QTemporaryDir directory;
        QVERIFY(directory.isValid());
        const QString configurationDirectory = directory.path();

        bool eventsSucceeded = false;
        bool attentionsSucceeded = false;
        QString eventsDiagnostic;
        QString attentionsDiagnostic;

        QThread *const eventsThread = QThread::create([&] {
            ProviderSettingsStore store(configurationDirectory);
            QJsonObject published;
            const auto accept = [](const QJsonObject &, QString *message) {
                message->clear();
                return true;
            };
            eventsSucceeded = store.updateOverride(
                QStringLiteral("n0ctanedev.n0ir"), QStringLiteral("SFX"), 1,
                QStringList{QStringLiteral("channels"), QStringLiteral("Events"),
                            QStringLiteral("gain")},
                QJsonValue(0.25), false, accept, &published, &eventsDiagnostic
            );
        });
        QThread *const attentionsThread = QThread::create([&] {
            ProviderSettingsStore store(configurationDirectory);
            QJsonObject published;
            const auto accept = [](const QJsonObject &, QString *message) {
                message->clear();
                return true;
            };
            attentionsSucceeded = store.updateOverride(
                QStringLiteral("n0ctanedev.n0ir"), QStringLiteral("SFX"), 1,
                QStringList{QStringLiteral("channels"), QStringLiteral("Attentions"),
                            QStringLiteral("gain")},
                QJsonValue(0.65), false, accept, &published, &attentionsDiagnostic
            );
        });
        QVERIFY(eventsThread);
        QVERIFY(attentionsThread);

        eventsThread->start();
        attentionsThread->start();
        const bool eventsFinished = eventsThread->wait(7000);
        const bool attentionsFinished = attentionsThread->wait(7000);
        if (!eventsFinished)
            eventsThread->wait();
        if (!attentionsFinished)
            attentionsThread->wait();
        delete eventsThread;
        delete attentionsThread;

        QVERIFY2(eventsFinished, "Concurrent Events settings update did not finish.");
        QVERIFY2(attentionsFinished, "Concurrent Attentions settings update did not finish.");
        QVERIFY2(eventsSucceeded, qPrintable(eventsDiagnostic));
        QVERIFY2(attentionsSucceeded, qPrintable(attentionsDiagnostic));

        ProviderSettingsStore store(configurationDirectory);
        QJsonObject persisted;
        QString diagnostic;
        QVERIFY2(store.loadOverrides(
            QStringLiteral("n0ctanedev.n0ir"), QStringLiteral("SFX"), 1,
            &persisted, &diagnostic
        ), qPrintable(diagnostic));
        const QJsonObject channels = persisted.value(QStringLiteral("channels")).toObject();
        QCOMPARE(channels.value(QStringLiteral("Events")).toObject()
                     .value(QStringLiteral("gain")).toDouble(), 0.25);
        QCOMPARE(channels.value(QStringLiteral("Attentions")).toObject()
                     .value(QStringLiteral("gain")).toDouble(), 0.65);
    }


};

QTEST_GUILESS_MAIN(ProviderSettingsStoreTests)

#include "tst_provider_settings_store.moc"
