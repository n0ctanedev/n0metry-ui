#pragma once

#include <QJsonObject>
#include <QObject>
#include <QPointer>
#include <QString>
#include <QStringList>
#include <QVariantMap>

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

    QPointer<QQmlEngine> m_engine;
    QString m_providerRoot;
    QString m_skinRoot;
    QString m_configurationDirectory;
    qint64 m_trustedOwnerId = 0;
    EngineRuntimeContext *m_runtimeContext = nullptr;
    GlobalConfigurationCoordinator *m_configurationCoordinator = nullptr;
    EngineGlobalSettingsAdapter *m_globalSettingsAdapter = nullptr;
    QStringList m_providerSettingsDiagnostics;
};

} // namespace N0metry::Host
