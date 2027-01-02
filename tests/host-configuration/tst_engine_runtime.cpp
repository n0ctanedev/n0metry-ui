#include "EngineRuntimeHost.h"
#include "EngineRuntimeContext.h"
#include "GlobalConfigurationCoordinator.h"

#include <QDir>
#include <QFile>
#include <QFileDevice>
#include <QJsonDocument>
#include <QJsonObject>
#include <QJsonValue>
#include <QQmlComponent>
#include <QSaveFile>
#include <QQmlEngine>
#include <QPointer>
#include <QTemporaryDir>
#include <QtTest>

#include <unistd.h>

using N0metry::Host::EngineRuntimeContext;
using N0metry::Host::EngineRuntimeHost;


namespace {

bool writeProviderSettings(const QString &configurationDirectory, const QByteArray &document)
{
    const QString packageDirectory = QDir(configurationDirectory)
        .filePath(QStringLiteral("n0ctanedev.n0ir"));
    if (!QDir().mkpath(packageDirectory))
        return false;

    const QString path = QDir(packageDirectory).filePath(QStringLiteral("SFX.json"));
    QFile file(path);
    if (!file.open(QIODevice::WriteOnly | QIODevice::Truncate))
        return false;
    if (file.write(document) != document.size())
        return false;
    file.close();
    return QFile::setPermissions(path,
                                 QFileDevice::ReadOwner | QFileDevice::WriteOwner);
}

QVariantMap sfxSettings(EngineRuntimeHost &host)
{
    QObject *provider = host.runtimeContext()->sfxProvider();
    return provider ? provider->property("settings").toMap() : QVariantMap{};
}


bool writeProviderSettingsAtomically(
    const QString &configurationDirectory,
    const QByteArray &document
)
{
    const QString packageDirectory = QDir(configurationDirectory)
        .filePath(QStringLiteral("n0ctanedev.n0ir"));
    if (!QDir().mkpath(packageDirectory))
        return false;

    const QString path = QDir(packageDirectory).filePath(QStringLiteral("SFX.json"));
    QSaveFile file(path);
    file.setDirectWriteFallback(false);
    if (!file.open(QIODevice::WriteOnly))
        return false;
    if (!file.setPermissions(QFileDevice::ReadOwner | QFileDevice::WriteOwner))
        return false;
    if (file.write(document) != document.size())
        return false;
    return file.commit();
}

} // namespace

class EngineRuntimeTests final : public QObject
{
    Q_OBJECT

private slots:
    void productionRuntimePluginLoadsTheTrustedInstalledComposition()
    {
        QQmlEngine engine;
        engine.addImportPath(QString::fromUtf8(N0METRY_PUBLIC_QML_INSTALL_IMPORT_ROOT));
        engine.addImportPath(QString::fromUtf8(N0METRY_PROVIDER_SUPPORT_IMPORT_ROOT));

        QQmlComponent component(&engine);
        component.setData(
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
        QTRY_VERIFY_WITH_TIMEOUT(
            component.isReady() || component.isError(),
            5000
        );
        QVERIFY2(component.isReady(), qPrintable(component.errorString()));

        QObject *const probe = component.create();
        QVERIFY2(probe, qPrintable(component.errorString()));
        QVERIFY2(
            probe->property("runtimeReady").toBool(),
            qPrintable(probe->property("runtimeDiagnostic").toString())
        );
        QCOMPARE(probe->property("activeSkin").toString(), QStringLiteral("n0ctanedev.n0ir"));
        delete probe;
    }

    void twoEnginesLoadInstalledSkinAndShareGlobalConfiguration()
    {
        QTemporaryDir configurationDirectory;
        QVERIFY(configurationDirectory.isValid());

        QQmlEngine firstEngine;
        QQmlEngine secondEngine;
        const QString importRoot = QString::fromUtf8(N0METRY_TEST_QML_IMPORT_ROOT);
        QVERIFY(QDir(importRoot).exists());
        firstEngine.addImportPath(importRoot);
        secondEngine.addImportPath(importRoot);

        const QString providerRoot = QString::fromUtf8(N0METRY_TEST_PROVIDER_ROOT);
        const QString skinRoot = QString::fromUtf8(N0METRY_TEST_SKIN_ROOT);
        const QString sharedConfig = configurationDirectory.path();
        const QByteArray providerSettingsDocument = QJsonDocument(QJsonObject{
            {QStringLiteral("schemaVersion"), 1},
            {QStringLiteral("settings"), QJsonObject{
                {QStringLiteral("channels"), QJsonObject{
                    {QStringLiteral("Events"), QJsonObject{
                        {QStringLiteral("gain"), 0.35}
                    }}
                }}
            }}
        }).toJson(QJsonDocument::Indented);
        QVERIFY(writeProviderSettings(sharedConfig, providerSettingsDocument));

        EngineRuntimeHost firstHost(
            &firstEngine, providerRoot, skinRoot, sharedConfig, ::getuid()
        );
        EngineRuntimeHost secondHost(
            &secondEngine, providerRoot, skinRoot, sharedConfig, ::getuid()
        );

        QString diagnostic;
        QVERIFY2(firstHost.initialize(&diagnostic), qPrintable(diagnostic));
        QVERIFY2(secondHost.initialize(&diagnostic), qPrintable(diagnostic));

        QVERIFY(firstHost.runtimeContext()->ready());
        QVERIFY(secondHost.runtimeContext()->ready());
        QCOMPARE(firstHost.runtimeContext()->activeSkin(), QStringLiteral("n0ctanedev.n0ir"));
        QCOMPARE(secondHost.runtimeContext()->activeSkin(), QStringLiteral("n0ctanedev.n0ir"));
        QCOMPARE(firstHost.runtimeContext()->generation(), qulonglong(1));
        QCOMPARE(secondHost.runtimeContext()->generation(), qulonglong(1));

        QVERIFY(firstHost.runtimeContext()->geometryProvider());
        QVERIFY(secondHost.runtimeContext()->geometryProvider());
        QVERIFY(firstHost.runtimeContext()->materialProvider());
        QVERIFY(secondHost.runtimeContext()->materialProvider());
        QVERIFY(firstHost.runtimeContext()->sfxProvider());
        QVERIFY(secondHost.runtimeContext()->sfxProvider());
        QVERIFY(firstHost.runtimeContext()->geometryProvider()
                != secondHost.runtimeContext()->geometryProvider());

        QObject *const firstSfx = firstHost.runtimeContext()->sfxProvider();
        QObject *const secondSfx = secondHost.runtimeContext()->sfxProvider();
        QVERIFY(firstSfx);
        QVERIFY(secondSfx);
        QVERIFY(firstSfx != secondSfx);

        QObject *const firstPlayback = firstSfx->property("playbackService").value<QObject *>();
        QObject *const secondPlayback = secondSfx->property("playbackService").value<QObject *>();
        QVERIFY(firstPlayback);
        QVERIFY(secondPlayback);
        QVERIFY(firstPlayback != secondPlayback);
        QCOMPARE(firstPlayback->parent(), firstSfx);
        QCOMPARE(secondPlayback->parent(), secondSfx);

        const QVariantList firstVoices = firstPlayback->property("voices").toList();
        const QVariantList secondVoices = secondPlayback->property("voices").toList();
        QCOMPARE(firstVoices.size(), 8);
        QCOMPARE(secondVoices.size(), 8);
        for (qsizetype i = 0; i < firstVoices.size(); ++i) {
            QObject *const firstVoice = firstVoices.at(i).value<QObject *>();
            QVERIFY(firstVoice);
            QCOMPARE(firstVoice->parent(), firstPlayback);
            for (qsizetype j = 0; j < secondVoices.size(); ++j) {
                QObject *const secondVoice = secondVoices.at(j).value<QObject *>();
                QVERIFY(secondVoice);
                QVERIFY(firstVoice != secondVoice);
            }
            for (qsizetype j = i + 1; j < firstVoices.size(); ++j)
                QVERIFY(firstVoice != firstVoices.at(j).value<QObject *>());
        }

        const QVariantMap firstSfxSettings = sfxSettings(firstHost);
        const QVariantMap secondSfxSettings = sfxSettings(secondHost);
        const QVariantMap firstChannels = firstSfxSettings.value(QStringLiteral("channels")).toMap();
        const QVariantMap secondChannels = secondSfxSettings.value(QStringLiteral("channels")).toMap();
        const QVariantMap firstEvents = firstChannels.value(QStringLiteral("Events")).toMap();
        const QVariantMap secondEvents = secondChannels.value(QStringLiteral("Events")).toMap();
        QCOMPARE(firstEvents.value(QStringLiteral("gain")).toDouble(), 0.35);
        QCOMPARE(secondEvents.value(QStringLiteral("gain")).toDouble(), 0.35);
        QVERIFY(firstEvents.value(QStringLiteral("enabled")).toBool());
        QVERIFY(secondEvents.value(QStringLiteral("enabled")).toBool());
        QCOMPARE(firstChannels.value(QStringLiteral("Attentions")).toMap()
                     .value(QStringLiteral("gain")).toDouble(), 0.85);
        QCOMPARE(secondChannels.value(QStringLiteral("Attentions")).toMap()
                     .value(QStringLiteral("gain")).toDouble(), 0.85);

        QCOMPARE(firstHost.runtimeContext()->globalContext()
                     .value(QStringLiteral("ui.scale")).toInt(), 100);
        QCOMPARE(secondHost.runtimeContext()->globalContext()
                     .value(QStringLiteral("ui.scale")).toInt(), 100);

        QQmlComponent component(&firstEngine);
        component.setData(
            QByteArrayLiteral(
                "import QtQuick\n"
                "import N0metry.Components 1.0 as Components\n"
                "Components.Button { text: \"Runtime integration\" }\n"
            ),
            QUrl(QStringLiteral("inmemory:/RuntimeIntegration.qml"))
        );
        QTRY_VERIFY_WITH_TIMEOUT(
            component.isReady() || component.isError(),
            5000
        );
        QVERIFY2(component.isReady(), qPrintable(component.errorString()));
        QObject *button = component.create();
        QVERIFY2(button, qPrintable(component.errorString()));
        QCOMPARE(button->property("text").toString(),
                 QStringLiteral("Runtime integration"));
        delete button;

        QVERIFY2(firstHost.configurationCoordinator()->setOverride(
                     QStringLiteral("ui.scale"), QJsonValue(125), &diagnostic
                 ), qPrintable(diagnostic));
        QCOMPARE(firstHost.runtimeContext()->globalContext()
                     .value(QStringLiteral("ui.scale")).toInt(), 125);
        QTRY_COMPARE_WITH_TIMEOUT(
            secondHost.runtimeContext()->globalContext()
                .value(QStringLiteral("ui.scale")).toInt(),
            125,
            3000
        );
    }

    void corruptProviderOverrideUsesDefaultsAndPreservesFile()
    {
        QTemporaryDir configurationDirectory;
        QVERIFY(configurationDirectory.isValid());

        const QByteArray corruptDocument =
            R"({"schemaVersion":1,"schemaVersion":1,"settings":{"channels":{"Events":{"gain":0.1}}}})";
        QVERIFY(writeProviderSettings(configurationDirectory.path(), corruptDocument));

        QQmlEngine engine;
        EngineRuntimeHost host(
            &engine,
            QString::fromUtf8(N0METRY_TEST_PROVIDER_ROOT),
            QString::fromUtf8(N0METRY_TEST_SKIN_ROOT),
            configurationDirectory.path(),
            ::getuid()
        );

        QString diagnostic;
        QVERIFY2(host.initialize(&diagnostic), qPrintable(diagnostic));
        QVERIFY(host.runtimeContext()->ready());
        QVERIFY(diagnostic.contains(QStringLiteral("SFX user settings were ignored")));
        QVERIFY(!diagnostic.contains(configurationDirectory.path()));

        const QVariantMap events = sfxSettings(host)
            .value(QStringLiteral("channels")).toMap()
            .value(QStringLiteral("Events")).toMap();
        QCOMPARE(events.value(QStringLiteral("gain")).toDouble(), 0.8);

        QFile file(QDir(configurationDirectory.path())
                       .filePath(QStringLiteral("n0ctanedev.n0ir/SFX.json")));
        QVERIFY(file.open(QIODevice::ReadOnly));
        QCOMPARE(file.readAll(), corruptDocument);
    }

    void invalidSkinNeverPublishesPartialRuntime()
    {
        QTemporaryDir configurationDirectory;
        QTemporaryDir invalidSkinRoot;
        QVERIFY(configurationDirectory.isValid());
        QVERIFY(invalidSkinRoot.isValid());

        QQmlEngine engine;
        EngineRuntimeHost host(
            &engine,
            QString::fromUtf8(N0METRY_TEST_PROVIDER_ROOT),
            invalidSkinRoot.path(),
            configurationDirectory.path(),
            ::getuid()
        );

        QString diagnostic;
        QVERIFY(!host.initialize(&diagnostic));
        QVERIFY(!diagnostic.isEmpty());
        QVERIFY(!host.runtimeContext()->ready());
        QCOMPARE(host.runtimeContext()->generation(), qulonglong(0));
        QVERIFY(!host.runtimeContext()->geometryProvider());
        QVERIFY(!host.runtimeContext()->materialProvider());
        QVERIFY(!host.runtimeContext()->sfxProvider());
    }

    void providerSettingsPersistAndPropagateAcrossEngines()
    {
        QTemporaryDir configurationDirectory;
        QVERIFY(configurationDirectory.isValid());

        QQmlEngine firstEngine;
        QQmlEngine secondEngine;
        const QString importRoot = QString::fromUtf8(N0METRY_TEST_QML_IMPORT_ROOT);
        firstEngine.addImportPath(importRoot);
        secondEngine.addImportPath(importRoot);

        const QString providerRoot = QString::fromUtf8(N0METRY_TEST_PROVIDER_ROOT);
        const QString skinRoot = QString::fromUtf8(N0METRY_TEST_SKIN_ROOT);
        EngineRuntimeHost firstHost(
            &firstEngine, providerRoot, skinRoot, configurationDirectory.path(), ::getuid()
        );
        EngineRuntimeHost secondHost(
            &secondEngine, providerRoot, skinRoot, configurationDirectory.path(), ::getuid()
        );

        QString diagnostic;
        QVERIFY2(firstHost.initialize(&diagnostic), qPrintable(diagnostic));
        QVERIFY2(secondHost.initialize(&diagnostic), qPrintable(diagnostic));

        const auto eventsGain = [](EngineRuntimeHost &host) {
            return sfxSettings(host).value(QStringLiteral("channels")).toMap()
                .value(QStringLiteral("Events")).toMap()
                .value(QStringLiteral("gain")).toDouble();
        };
        QCOMPARE(eventsGain(firstHost), 0.8);
        QCOMPARE(eventsGain(secondHost), 0.8);

        const QVariantMap saved = firstHost.runtimeContext()->updateProviderSetting(
            QStringLiteral("SFX"),
            QVariantList{QStringLiteral("channels"), QStringLiteral("Events"), QStringLiteral("gain")},
            0.25
        );
        QVERIFY2(saved.value(QStringLiteral("success")).toBool(),
                 qPrintable(saved.value(QStringLiteral("diagnostic")).toString()));
        QCOMPARE(eventsGain(firstHost), 0.25);

        const QString settingsPath = QDir(configurationDirectory.path())
            .filePath(QStringLiteral("n0ctanedev.n0ir/SFX.json"));
        QFile settingsFile(settingsPath);
        QVERIFY(settingsFile.open(QIODevice::ReadOnly));
        const QByteArray committed = settingsFile.readAll();
        QVERIFY(committed.contains("\"gain\": 0.25"));
        settingsFile.close();
        QTRY_COMPARE_WITH_TIMEOUT(eventsGain(secondHost), 0.25, 5000);

        const QVariantMap rejected = firstHost.runtimeContext()->updateProviderSetting(
            QStringLiteral("SFX"),
            QVariantList{QStringLiteral("channels"), QStringLiteral("Events"), QStringLiteral("gain")},
            1.5
        );
        QVERIFY(!rejected.value(QStringLiteral("success")).toBool());
        QCOMPARE(eventsGain(firstHost), 0.25);
        QCOMPARE(eventsGain(secondHost), 0.25);

        QFile unchangedFile(settingsPath);
        QVERIFY(unchangedFile.open(QIODevice::ReadOnly));
        QCOMPARE(unchangedFile.readAll(), committed);

        const QVariantMap reset = firstHost.runtimeContext()->resetProviderSetting(
            QStringLiteral("SFX"),
            QVariantList{QStringLiteral("channels"), QStringLiteral("Events"), QStringLiteral("gain")}
        );
        QVERIFY2(reset.value(QStringLiteral("success")).toBool(),
                 qPrintable(reset.value(QStringLiteral("diagnostic")).toString()));
        QCOMPARE(eventsGain(firstHost), 0.8);
        QTRY_COMPARE_WITH_TIMEOUT(eventsGain(secondHost), 0.8, 5000);

        const QByteArray corrupt =
            R"({"schemaVersion":1,"settings":{"channels":)";
        QVERIFY(writeProviderSettingsAtomically(configurationDirectory.path(), corrupt));
        QTRY_VERIFY_WITH_TIMEOUT(
            secondHost.runtimeContext()->settingsDiagnostic().contains(
                QStringLiteral("SFX user settings were ignored")
            ),
            5000
        );
        QCOMPARE(eventsGain(firstHost), 0.8);
        QCOMPARE(eventsGain(secondHost), 0.8);

        const QByteArray recovered =
            R"({"schemaVersion":1,"settings":{"channels":{"Events":{"gain":0.35}}}})";
        QVERIFY(writeProviderSettingsAtomically(configurationDirectory.path(), recovered));
        QTRY_COMPARE_WITH_TIMEOUT(eventsGain(firstHost), 0.35, 5000);
        QTRY_COMPARE_WITH_TIMEOUT(eventsGain(secondHost), 0.35, 5000);
        QTRY_VERIFY_WITH_TIMEOUT(
            firstHost.runtimeContext()->settingsDiagnostic().isEmpty()
                && secondHost.runtimeContext()->settingsDiagnostic().isEmpty(),
            5000
        );
    }


    void repeatedInitializationDoesNotRebuildEngineState()
    {
        QTemporaryDir configurationDirectory;
        QVERIFY(configurationDirectory.isValid());

        QQmlEngine engine;
        const QString importRoot = QString::fromUtf8(N0METRY_TEST_QML_IMPORT_ROOT);
        QVERIFY(QDir(importRoot).exists());
        engine.addImportPath(importRoot);

        EngineRuntimeHost host(
            &engine,
            QString::fromUtf8(N0METRY_TEST_PROVIDER_ROOT),
            QString::fromUtf8(N0METRY_TEST_SKIN_ROOT),
            configurationDirectory.path(),
            ::getuid()
        );

        QString diagnostic;
        QVERIFY2(host.initialize(&diagnostic), qPrintable(diagnostic));
        EngineRuntimeContext *const context = host.runtimeContext();
        auto *const coordinator = host.configurationCoordinator();
        QObject *const geometry = context->geometryProvider();
        QObject *const sfx = context->sfxProvider();
        const qulonglong generation = context->generation();
        QVERIFY(geometry);
        QVERIFY(sfx);

        QVERIFY2(host.initialize(&diagnostic), qPrintable(diagnostic));
        QCOMPARE(host.runtimeContext(), context);
        QCOMPARE(host.configurationCoordinator(), coordinator);
        QCOMPARE(context->geometryProvider(), geometry);
        QCOMPARE(context->sfxProvider(), sfx);
        QCOMPARE(context->generation(), generation);
        QVERIFY(context->ready());
    }


    void engineTeardownReleasesHostProvidersAndPlaybackResources()
    {
        QTemporaryDir configurationDirectory;
        QVERIFY(configurationDirectory.isValid());

        auto *engine = new QQmlEngine;
        QVERIFY(engine);
        const QString importRoot = QString::fromUtf8(N0METRY_TEST_QML_IMPORT_ROOT);
        QVERIFY(QDir(importRoot).exists());
        engine->addImportPath(importRoot);

        auto *host = new EngineRuntimeHost(
            engine,
            QString::fromUtf8(N0METRY_TEST_PROVIDER_ROOT),
            QString::fromUtf8(N0METRY_TEST_SKIN_ROOT),
            configurationDirectory.path(),
            ::getuid(),
            engine
        );
        QPointer<EngineRuntimeHost> hostGuard(host);

        QString diagnostic;
        QVERIFY2(host->initialize(&diagnostic), qPrintable(diagnostic));
        QVERIFY(host->runtimeContext()->ready());

        QPointer<EngineRuntimeContext> runtimeGuard(host->runtimeContext());
        QObject *const sfx = host->runtimeContext()->sfxProvider();
        QVERIFY(sfx);
        QCOMPARE(sfx->parent(), engine);
        QPointer<QObject> sfxGuard(sfx);

        QObject *const playback = sfx->property("playbackService").value<QObject *>();
        QVERIFY(playback);
        QCOMPARE(playback->parent(), sfx);
        QPointer<QObject> playbackGuard(playback);

        const QVariantList voices = playback->property("voices").toList();
        QCOMPARE(voices.size(), 8);
        QList<QPointer<QObject>> voiceGuards;
        for (const QVariant &voiceValue : voices) {
            QObject *const voice = voiceValue.value<QObject *>();
            QVERIFY(voice);
            QCOMPARE(voice->parent(), playback);
            voiceGuards.append(QPointer<QObject>(voice));
        }

        delete engine;

        QVERIFY(hostGuard.isNull());
        QVERIFY(runtimeGuard.isNull());
        QVERIFY(sfxGuard.isNull());
        QVERIFY(playbackGuard.isNull());
        for (const QPointer<QObject> &voice : voiceGuards)
            QVERIFY(voice.isNull());
    }

};

QTEST_MAIN(EngineRuntimeTests)

#include "tst_engine_runtime.moc"
