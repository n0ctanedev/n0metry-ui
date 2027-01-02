#pragma once

#include <QHash>
#include <QObject>
#include <QPointer>
#include <QString>
#include <QVariantList>
#include <QVariantMap>

namespace N0metry::Host {

class EngineRuntimeHost;

class EngineSfxDispatcher final : public QObject
{
    Q_OBJECT

public:
    explicit EngineSfxDispatcher(QObject *parent = nullptr);
    void setProvider(QObject *provider);

    Q_INVOKABLE bool dispatch(const QString &eventId, const QVariantMap &context);

signals:
    void dispatchFailed(const QString &diagnostic);

private:
    QPointer<QObject> m_provider;
};

class EngineRuntimeContext final : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QObject *geometryProvider READ geometryProvider NOTIFY providersChanged)
    Q_PROPERTY(QObject *materialProvider READ materialProvider NOTIFY providersChanged)
    Q_PROPERTY(QObject *colorProvider READ colorProvider NOTIFY providersChanged)
    Q_PROPERTY(QObject *effectsProvider READ effectsProvider NOTIFY providersChanged)
    Q_PROPERTY(QObject *typographyProvider READ typographyProvider NOTIFY providersChanged)
    Q_PROPERTY(QObject *iconProvider READ iconProvider NOTIFY providersChanged)
    Q_PROPERTY(QObject *motionProvider READ motionProvider NOTIFY providersChanged)
    Q_PROPERTY(QObject *sfxProvider READ sfxProvider NOTIFY providersChanged)
    Q_PROPERTY(QObject *sfxDispatcher READ sfxDispatcher CONSTANT)
    Q_PROPERTY(QVariantMap globalContext READ globalContext NOTIFY globalContextChanged)
    Q_PROPERTY(QVariantMap accessibilityContext READ accessibilityContext CONSTANT)
    Q_PROPERTY(bool ready READ ready NOTIFY statusChanged)
    Q_PROPERTY(qulonglong generation READ generation NOTIFY statusChanged)
    Q_PROPERTY(QString activeSkin READ activeSkin NOTIFY statusChanged)
    Q_PROPERTY(QString diagnostic READ diagnostic NOTIFY statusChanged)
    Q_PROPERTY(qulonglong settingsRevision READ settingsRevision NOTIFY settingsRevisionChanged)
    Q_PROPERTY(QString settingsDiagnostic READ settingsDiagnostic NOTIFY settingsDiagnosticChanged)

public:
    explicit EngineRuntimeContext(QObject *parent = nullptr);

    QObject *geometryProvider() const;
    QObject *materialProvider() const;
    QObject *colorProvider() const;
    QObject *effectsProvider() const;
    QObject *typographyProvider() const;
    QObject *iconProvider() const;
    QObject *motionProvider() const;
    QObject *sfxProvider() const;
    QObject *sfxDispatcher() const;
    QVariantMap globalContext() const;
    QVariantMap accessibilityContext() const;
    bool ready() const;
    qulonglong generation() const;
    QString activeSkin() const;
    QString diagnostic() const;
    qulonglong settingsRevision() const;
    QString settingsDiagnostic() const;

    Q_INVOKABLE QVariantMap updateProviderSetting(
        const QString &category, const QVariantList &path, const QVariant &value
    );
    Q_INVOKABLE QVariantMap resetProviderSetting(
        const QString &category, const QVariantList &path
    );

signals:
    void providersChanged();
    void globalContextChanged();
    void statusChanged();
    void settingsRevisionChanged();
    void settingsDiagnosticChanged();
    void providerSettingsChanged(const QString &category);

private:
    friend class EngineRuntimeHost;
    void publishProviders(const QHash<QString, QObject *> &providers,
                          const QString &skinId, const QString &diagnostic);
    void setGlobalSnapshot(const QVariantMap &snapshot, qulonglong revision);
    void setDiagnostic(const QString &diagnostic);
    void setHost(EngineRuntimeHost *host);
    void bumpProviderSettingsRevision(const QString &category);
    void setSettingsDiagnostic(const QString &diagnostic);

    EngineRuntimeHost *m_host = nullptr;
    QPointer<QObject> m_geometryProvider;
    QPointer<QObject> m_materialProvider;
    QPointer<QObject> m_colorProvider;
    QPointer<QObject> m_effectsProvider;
    QPointer<QObject> m_typographyProvider;
    QPointer<QObject> m_iconProvider;
    QPointer<QObject> m_motionProvider;
    QPointer<QObject> m_sfxProvider;
    EngineSfxDispatcher *m_sfxDispatcher = nullptr;
    QVariantMap m_globalContext;
    QVariantMap m_accessibilityContext{{QStringLiteral("reducedMotion"), false}};
    bool m_ready = false;
    qulonglong m_generation = 0;
    qulonglong m_globalRevision = 0;
    QString m_activeSkin;
    QString m_diagnostic;
    qulonglong m_settingsRevision = 0;
    QString m_settingsDiagnostic;
};

} // namespace N0metry::Host
