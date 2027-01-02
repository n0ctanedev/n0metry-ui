#pragma once

#include <QHash>
#include <QJsonObject>
#include <QObject>
#include <QPointer>
#include <QString>
#include <QStringList>
#include <QVariantList>
#include <QVariantMap>

class QFileSystemWatcher;
class QTimer;
class QQmlEngine;

namespace N0metry::Host {

class EngineRuntimeContext;
class GlobalConfigurationCoordinator;
class EngineGlobalSettingsAdapter;

class EngineRuntimeHost final : public QObject
{
    Q_OBJECT

public:
    explicit EngineRuntimeHost(
        QQmlEngine *engine,
        const QString &providerRoot = QStringLiteral("/usr/share/n0metry/providers"),
        const QString &skinRoot = QStringLiteral("/usr/share/n0metry/skins"),
        const QString &configurationDirectory = QString(),
        qint64 trustedOwnerId = 0,
        QObject *parent = nullptr
    );

    bool initialize(QString *diagnostic = nullptr);
    EngineRuntimeContext *runtimeContext() const;
    GlobalConfigurationCoordinator *configurationCoordinator() const;

private:
    friend class EngineRuntimeContext;

    struct ProviderSettingsState {
        QString packageId;
        QString packageDirectory;
        QJsonObject defaults;
        int schemaVersion = 0;
        QVariantList descriptors;
    };

    QVariantMap updateProviderSetting(
        const QString &category, const QStringList &path, const QVariant &value
    );
    QVariantMap resetProviderSetting(const QString &category, const QStringList &path);
    void ensureProviderSettingsWatches();
    void scheduleProviderSettingsReload();
    void reloadProviderSettings();

    bool loadDefaultComposition(QString *diagnostic);
    bool loadProvider(
        const QString &category,
        const QString &packageDirectory,
        const QJsonObject &defaults,
        QObject **provider,
        QString *diagnostic
    );
    bool validateProvider(QObject *provider, const QString &category,
                          const QJsonObject &defaults, QString *diagnostic) const;
    void applyGlobalSnapshot(const QVariantMap &snapshot, qulonglong revision);

    bool m_initialized = false;
    QPointer<QQmlEngine> m_engine;
    QString m_providerRoot;
    QString m_skinRoot;
    QString m_configurationDirectory;
    qint64 m_trustedOwnerId = 0;
    EngineRuntimeContext *m_runtimeContext = nullptr;
    GlobalConfigurationCoordinator *m_configurationCoordinator = nullptr;
    EngineGlobalSettingsAdapter *m_globalSettingsAdapter = nullptr;
    QStringList m_providerSettingsDiagnostics;
    QHash<QString, ProviderSettingsState> m_providerSettingsStates;
    QFileSystemWatcher *m_providerSettingsWatcher = nullptr;
    QTimer *m_providerSettingsReloadTimer = nullptr;
};

} // namespace N0metry::Host
