#include "EngineRuntimeHost.h"
#include "EngineRuntimeContext.h"
#include "GlobalConfigurationCoordinator.h"

#include <QDir>
#include <QJsonValue>
#include <QQmlComponent>
#include <QQmlEngine>
#include <QTemporaryDir>
#include <QtTest>

#include <unistd.h>

using N0metry::Host::EngineRuntimeHost;

class EngineRuntimeTests final : public QObject
{
    Q_OBJECT

private slots:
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
};

QTEST_MAIN(EngineRuntimeTests)

#include "tst_engine_runtime.moc"
