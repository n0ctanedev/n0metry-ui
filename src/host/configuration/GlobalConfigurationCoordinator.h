#pragma once

#include <QObject>
#include <QJsonObject>
#include <QVariantMap>
#include <QJsonValue>
#include <QString>

class QFileSystemWatcher;
class QTimer;
class QQmlEngine;

namespace N0metry::Host {

class EngineGlobalSettingsAdapter;

class GlobalConfigurationCoordinator final : public QObject
{
    Q_OBJECT

public:
    explicit GlobalConfigurationCoordinator(
        const QString &configurationDirectory = QString(),
        QObject *parent = nullptr
    );

    QString configurationDirectory() const;
    QString globalFilePath() const;
    QVariantMap snapshot() const;
    qulonglong revision() const;
    QString lastDiagnostic() const;

    bool initialize(QString *diagnostic = nullptr);
    bool reloadFromDisk(QString *diagnostic = nullptr);
    bool setOverride(const QString &settingId, const QJsonValue &value,
                     QString *diagnostic = nullptr);
    bool resetOverride(const QString &settingId, QString *diagnostic = nullptr);

    EngineGlobalSettingsAdapter *attachEngine(
        QQmlEngine *engine,
        const QString &contextPropertyName = QStringLiteral("n0metryGlobalSettings"),
        QString *diagnostic = nullptr
    );

signals:
    void snapshotChanged(const QVariantMap &snapshot, qulonglong revision);
    void diagnosticChanged(const QString &diagnostic);

private:
    bool ensureConfigurationDirectory(QString *diagnostic);
    bool readOverrides(QJsonObject *overrides, QString *diagnostic) const;
    bool writeOverrides(const QJsonObject &overrides, QString *diagnostic) const;
    bool validateSettings(const QJsonObject &settings, QString *diagnostic) const;
    bool validateSetting(const QString &settingId, const QJsonValue &value,
                         QString *diagnostic) const;
    QVariantMap resolveSnapshot(const QJsonObject &overrides) const;
    void publish(const QJsonObject &overrides);
    void setDiagnostic(const QString &diagnostic);
    void ensureDirectoryWatch();
    void scheduleReload();

    QString m_configurationDirectory;
    QJsonObject m_overrides;
    QVariantMap m_snapshot;
    qulonglong m_revision = 0;
    QString m_lastDiagnostic;
    bool m_initialized = false;
    QFileSystemWatcher *m_watcher = nullptr;
    QTimer *m_reloadTimer = nullptr;
};

} // namespace N0metry::Host
