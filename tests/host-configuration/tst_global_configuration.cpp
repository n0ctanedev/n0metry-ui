#include "GlobalConfigurationCoordinator.h"
#include "EngineGlobalSettingsAdapter.h"

#include <QCoreApplication>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QJsonDocument>
#include <QJsonObject>
#include <QQmlEngine>
#include <QSaveFile>
#include <QTemporaryDir>
#include <QTest>
#include <unistd.h>

using N0metry::Host::EngineGlobalSettingsAdapter;
using N0metry::Host::GlobalConfigurationCoordinator;

class GlobalConfigurationTests final : public QObject
{
    Q_OBJECT

private:
    static bool writeJson(const QString &path, const QByteArray &bytes)
    {
        QSaveFile file(path);
        file.setDirectWriteFallback(false);
        file.setPermissions(QFileDevice::ReadOwner | QFileDevice::WriteOwner);
        if (!file.open(QIODevice::WriteOnly))
            return false;
        if (file.write(bytes) != bytes.size())
            return false;
        return file.commit();
    }

private slots:
    void defaultsAreEffectiveWithoutCreatingAnOverrideFile()
    {
        QTemporaryDir temporaryDirectory;
        QVERIFY(temporaryDirectory.isValid());
        GlobalConfigurationCoordinator coordinator(
            QDir(temporaryDirectory.path()).filePath(QStringLiteral("n0metry"))
        );

        QString diagnostic;
        QVERIFY2(coordinator.initialize(&diagnostic), qPrintable(diagnostic));
        QCOMPARE(coordinator.snapshot().value(QStringLiteral("appearance.mode")).toString(),
                 QStringLiteral("dark"));
        QCOMPARE(coordinator.snapshot().value(QStringLiteral("density.mode")).toString(),
                 QStringLiteral("comfortable"));
        QCOMPARE(coordinator.snapshot().value(QStringLiteral("ui.scale")).toInt(), 100);
        QCOMPARE(coordinator.snapshot().value(QStringLiteral("text.scale")).toInt(), 100);
        QCOMPARE(coordinator.snapshot().value(QStringLiteral("color.seed")).toString(),
                 QStringLiteral("#FF0000"));
        QVERIFY(!QFileInfo::exists(coordinator.globalFilePath()));
        QCOMPARE(coordinator.revision(), qulonglong(0));
    }

    void configurationDirectoryUsesOwnerOnlyPermissions()
    {
        QTemporaryDir temporaryDirectory;
        QVERIFY(temporaryDirectory.isValid());
        const QString configDirectory =
            QDir(temporaryDirectory.path()).filePath(QStringLiteral("n0metry"));
        GlobalConfigurationCoordinator coordinator(configDirectory);

        QString diagnostic;
        QVERIFY2(coordinator.initialize(&diagnostic), qPrintable(diagnostic));
        const QFileDevice::Permissions permissions = QFile::permissions(configDirectory);
        QVERIFY(permissions.testFlag(QFileDevice::ReadOwner));
        QVERIFY(permissions.testFlag(QFileDevice::WriteOwner));
        QVERIFY(permissions.testFlag(QFileDevice::ExeOwner));
        QVERIFY(!permissions.testFlag(QFileDevice::ReadGroup));
        QVERIFY(!permissions.testFlag(QFileDevice::WriteGroup));
        QVERIFY(!permissions.testFlag(QFileDevice::ExeGroup));
        QVERIFY(!permissions.testFlag(QFileDevice::ReadOther));
        QVERIFY(!permissions.testFlag(QFileDevice::WriteOther));
        QVERIFY(!permissions.testFlag(QFileDevice::ExeOther));
    }

    void startupWithCorruptDocumentKeepsDefaultsAndDiagnosticUntilRecovery()
    {
        QTemporaryDir temporaryDirectory;
        QVERIFY(temporaryDirectory.isValid());
        const QString configDirectory =
            QDir(temporaryDirectory.path()).filePath(QStringLiteral("n0metry"));
        QVERIFY(QDir().mkpath(configDirectory));
        const QString filePath = QDir(configDirectory).filePath(QStringLiteral("global.json"));
        QVERIFY(writeJson(filePath, QByteArray("{ broken")));

        GlobalConfigurationCoordinator coordinator(configDirectory);
        QString diagnostic;
        QVERIFY(!coordinator.initialize(&diagnostic));
        QVERIFY(diagnostic.contains(QStringLiteral("invalid JSON")));
        QCOMPARE(coordinator.snapshot().value(QStringLiteral("appearance.mode")).toString(),
                 QStringLiteral("dark"));
        QVERIFY(!coordinator.lastDiagnostic().isEmpty());

        QString repeatedDiagnostic;
        QVERIFY(!coordinator.initialize(&repeatedDiagnostic));
        QCOMPARE(repeatedDiagnostic, diagnostic);

        const QJsonObject document{
            {QStringLiteral("schemaVersion"), 1},
            {QStringLiteral("settings"), QJsonObject{
                 {QStringLiteral("appearance.mode"), QStringLiteral("light")}
             }}
        };
        QVERIFY(writeJson(filePath, QJsonDocument(document).toJson(QJsonDocument::Compact)));
        QVERIFY2(coordinator.reloadFromDisk(&diagnostic), qPrintable(diagnostic));
        QCOMPARE(coordinator.snapshot().value(QStringLiteral("appearance.mode")).toString(),
                 QStringLiteral("light"));
        QVERIFY(coordinator.lastDiagnostic().isEmpty());
    }

    void symbolicLinkConfigurationFilesAreRejectedAndNeverFollowed()
    {
        QTemporaryDir temporaryDirectory;
        QVERIFY(temporaryDirectory.isValid());
        const QString configDirectory =
            QDir(temporaryDirectory.path()).filePath(QStringLiteral("n0metry"));
        QVERIFY(QDir().mkpath(configDirectory));
        const QString externalPath =
            QDir(temporaryDirectory.path()).filePath(QStringLiteral("outside.json"));
        const QByteArray externalDocument =
            R"({"schemaVersion":1,"settings":{"appearance.mode":"light"}})";
        QVERIFY(writeJson(externalPath, externalDocument));

        const QString linkPath =
            QDir(configDirectory).filePath(QStringLiteral("global.json"));
        const QByteArray linkTarget = QFile::encodeName(externalPath);
        const QByteArray linkName = QFile::encodeName(linkPath);
        QCOMPARE(::symlink(linkTarget.constData(), linkName.constData()), 0);

        GlobalConfigurationCoordinator coordinator(configDirectory);
        QString diagnostic;
        QVERIFY(!coordinator.initialize(&diagnostic));
        QVERIFY(diagnostic.contains(QStringLiteral("symbolic link")));
        QCOMPARE(coordinator.snapshot().value(QStringLiteral("appearance.mode")).toString(),
                 QStringLiteral("dark"));

        QFile external(externalPath);
        QVERIFY(external.open(QIODevice::ReadOnly));
        QCOMPARE(external.readAll(), externalDocument);
    }

    void writesAreAtomicAndInvalidValuesPreserveTheLastValidSnapshot()
    {
        QTemporaryDir temporaryDirectory;
        QVERIFY(temporaryDirectory.isValid());
        GlobalConfigurationCoordinator coordinator(
            QDir(temporaryDirectory.path()).filePath(QStringLiteral("n0metry"))
        );
        QString diagnostic;
        QVERIFY2(coordinator.initialize(&diagnostic), qPrintable(diagnostic));

        QVERIFY2(coordinator.setOverride(QStringLiteral("appearance.mode"),
                                         QStringLiteral("light"), &diagnostic),
                 qPrintable(diagnostic));
        QCOMPARE(coordinator.snapshot().value(QStringLiteral("appearance.mode")).toString(),
                 QStringLiteral("light"));
        QCOMPARE(coordinator.revision(), qulonglong(1));

        QFile stored(coordinator.globalFilePath());
        QVERIFY(stored.open(QIODevice::ReadOnly));
        const QByteArray committedBytes = stored.readAll();
        stored.close();

        QVERIFY(!coordinator.setOverride(QStringLiteral("ui.scale"), 102, &diagnostic));
        QVERIFY(diagnostic.contains(QStringLiteral("5-point")));
        QCOMPARE(coordinator.snapshot().value(QStringLiteral("ui.scale")).toInt(), 100);
        QCOMPARE(coordinator.revision(), qulonglong(1));

        QVERIFY(stored.open(QIODevice::ReadOnly));
        QCOMPARE(stored.readAll(), committedBytes);
        stored.close();

        const QFile::Permissions permissions = QFile::permissions(coordinator.globalFilePath());
        QVERIFY(permissions.testFlag(QFileDevice::ReadOwner));
        QVERIFY(permissions.testFlag(QFileDevice::WriteOwner));
        QVERIFY(!permissions.testFlag(QFileDevice::ReadGroup));
        QVERIFY(!permissions.testFlag(QFileDevice::WriteGroup));
        QVERIFY(!permissions.testFlag(QFileDevice::ReadOther));
        QVERIFY(!permissions.testFlag(QFileDevice::WriteOther));
    }

    void duplicateJsonKeysAreRejectedWithoutReplacingTheLastValidState()
    {
        QTemporaryDir temporaryDirectory;
        QVERIFY(temporaryDirectory.isValid());
        GlobalConfigurationCoordinator coordinator(
            QDir(temporaryDirectory.path()).filePath(QStringLiteral("n0metry"))
        );
        QString diagnostic;
        QVERIFY2(coordinator.initialize(&diagnostic), qPrintable(diagnostic));
        QVERIFY(coordinator.setOverride(QStringLiteral("appearance.mode"),
                                        QStringLiteral("light"), &diagnostic));
        const QVariantMap validSnapshot = coordinator.snapshot();
        const qulonglong validRevision = coordinator.revision();

        const QByteArray duplicateDocument =
            R"({"schemaVersion":1,"settings":{"appearance.mode":"dark","appearance.mode":"light"}})";
        QVERIFY(writeJson(coordinator.globalFilePath(), duplicateDocument));

        QVERIFY(!coordinator.reloadFromDisk(&diagnostic));
        QVERIFY(diagnostic.contains(QStringLiteral("Duplicate JSON object key")));
        QCOMPARE(coordinator.snapshot(), validSnapshot);
        QCOMPARE(coordinator.revision(), validRevision);
    }

    void independentQmlEnginesReceiveDistinctReadOnlyAdapters()
    {
        QTemporaryDir temporaryDirectory;
        QVERIFY(temporaryDirectory.isValid());
        GlobalConfigurationCoordinator coordinator(
            QDir(temporaryDirectory.path()).filePath(QStringLiteral("n0metry"))
        );
        QString diagnostic;
        QVERIFY2(coordinator.initialize(&diagnostic), qPrintable(diagnostic));

        QQmlEngine firstEngine;
        QQmlEngine secondEngine;
        auto *first = coordinator.attachEngine(&firstEngine, QStringLiteral("n0metryGlobalSettings"),
                                               &diagnostic);
        QVERIFY2(first, qPrintable(diagnostic));
        auto *second = coordinator.attachEngine(&secondEngine, QStringLiteral("n0metryGlobalSettings"),
                                                &diagnostic);
        QVERIFY2(second, qPrintable(diagnostic));
        QVERIFY(first != second);
        QCOMPARE(first->thread(), firstEngine.thread());
        QCOMPARE(second->thread(), secondEngine.thread());
        QCOMPARE(first->snapshot(), coordinator.snapshot());
        QCOMPARE(second->snapshot(), coordinator.snapshot());

        QVERIFY(coordinator.setOverride(QStringLiteral("appearance.mode"),
                                        QStringLiteral("light"), &diagnostic));
        QTRY_COMPARE(first->snapshot().value(QStringLiteral("appearance.mode")).toString(),
                     QStringLiteral("light"));
        QTRY_COMPARE(second->snapshot().value(QStringLiteral("appearance.mode")).toString(),
                     QStringLiteral("light"));
        QCOMPARE(first->revision(), coordinator.revision());
        QCOMPARE(second->revision(), coordinator.revision());
    }

    void directoryWatcherReloadsAtomicReplacement()
    {
        QTemporaryDir temporaryDirectory;
        QVERIFY(temporaryDirectory.isValid());
        GlobalConfigurationCoordinator coordinator(
            QDir(temporaryDirectory.path()).filePath(QStringLiteral("n0metry"))
        );
        QString diagnostic;
        QVERIFY2(coordinator.initialize(&diagnostic), qPrintable(diagnostic));

        const QJsonObject settings{
            {QStringLiteral("appearance.mode"), QStringLiteral("light")},
            {QStringLiteral("ui.scale"), 125}
        };
        const QJsonObject document{
            {QStringLiteral("schemaVersion"), 1},
            {QStringLiteral("settings"), settings}
        };
        QVERIFY(writeJson(coordinator.globalFilePath(),
                          QJsonDocument(document).toJson(QJsonDocument::Indented)));

        QTRY_COMPARE_WITH_TIMEOUT(
            coordinator.snapshot().value(QStringLiteral("appearance.mode")).toString(),
            QStringLiteral("light"), 3000
        );
        QCOMPARE(coordinator.snapshot().value(QStringLiteral("ui.scale")).toInt(), 125);
    }
};

QTEST_GUILESS_MAIN(GlobalConfigurationTests)

#include "tst_global_configuration.moc"
