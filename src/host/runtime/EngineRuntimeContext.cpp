#include "EngineRuntimeContext.h"
#include "EngineRuntimeHost.h"

#include <QMetaObject>
#include <QMetaType>
#include <QStringList>
#include <QVariant>

namespace N0metry::Host {

EngineSfxDispatcher::EngineSfxDispatcher(QObject *parent)
    : QObject(parent)
{
}

void EngineSfxDispatcher::setProvider(QObject *provider)
{
    m_provider = provider;
}

bool EngineSfxDispatcher::dispatch(const QString &eventId, const QVariantMap &context)
{
    if (eventId.isEmpty() || !m_provider) {
        emit dispatchFailed(QStringLiteral("The active SFX provider is unavailable."));
        return false;
    }

    QVariant result;
    const bool invoked = QMetaObject::invokeMethod(
        m_provider,
        "dispatchEvent",
        Qt::DirectConnection,
        Q_RETURN_ARG(QVariant, result),
        Q_ARG(QVariant, QVariant(eventId)),
        Q_ARG(QVariant, QVariant::fromValue(context))
    );
    if (!invoked) {
        emit dispatchFailed(QStringLiteral("The active SFX provider does not expose dispatchEvent."));
        return false;
    }
    if (result.metaType().id() == QMetaType::Bool)
        return result.toBool();
    if (result.canConvert<QVariantMap>())
        return result.toMap().value(QStringLiteral("accepted")).toBool();
    return true;
}

EngineRuntimeContext::EngineRuntimeContext(QObject *parent)
    : QObject(parent)
{
    m_sfxDispatcher = new EngineSfxDispatcher(this);
}

QObject *EngineRuntimeContext::geometryProvider() const { return m_geometryProvider; }
QObject *EngineRuntimeContext::materialProvider() const { return m_materialProvider; }
QObject *EngineRuntimeContext::colorProvider() const { return m_colorProvider; }
QObject *EngineRuntimeContext::effectsProvider() const { return m_effectsProvider; }
QObject *EngineRuntimeContext::typographyProvider() const { return m_typographyProvider; }
QObject *EngineRuntimeContext::iconProvider() const { return m_iconProvider; }
QObject *EngineRuntimeContext::motionProvider() const { return m_motionProvider; }
QObject *EngineRuntimeContext::sfxProvider() const { return m_sfxProvider; }
QObject *EngineRuntimeContext::sfxDispatcher() const { return m_sfxDispatcher; }
QVariantMap EngineRuntimeContext::globalContext() const { return m_globalContext; }
QVariantMap EngineRuntimeContext::accessibilityContext() const { return m_accessibilityContext; }
bool EngineRuntimeContext::ready() const { return m_ready; }
qulonglong EngineRuntimeContext::generation() const { return m_generation; }
QString EngineRuntimeContext::activeSkin() const { return m_activeSkin; }

QString EngineRuntimeContext::diagnostic() const { return m_diagnostic; }
qulonglong EngineRuntimeContext::settingsRevision() const { return m_settingsRevision; }
QString EngineRuntimeContext::settingsDiagnostic() const { return m_settingsDiagnostic; }

QVariantMap EngineRuntimeContext::updateProviderSetting(
    const QString &category, const QVariantList &path, const QVariant &value
)
{
    if (!m_host)
        return {{QStringLiteral("success"), false},
                {QStringLiteral("diagnostic"), QStringLiteral("N0metry Runtime host is unavailable.")}};
    QStringList segments;
    for (const QVariant &part : path) {
        if (part.metaType().id() != QMetaType::QString || part.toString().isEmpty())
            return {{QStringLiteral("success"), false},
                    {QStringLiteral("diagnostic"), QStringLiteral("A provider setting path must contain non-empty string segments.")}};
        segments.append(part.toString());
    }
    if (segments.isEmpty())
        return {{QStringLiteral("success"), false},
                {QStringLiteral("diagnostic"), QStringLiteral("A provider setting path cannot be empty.")}};
    return m_host->updateProviderSetting(category, segments, value);
}

QVariantMap EngineRuntimeContext::resetProviderSetting(
    const QString &category, const QVariantList &path
)
{
    if (!m_host)
        return {{QStringLiteral("success"), false},
                {QStringLiteral("diagnostic"), QStringLiteral("N0metry Runtime host is unavailable.")}};
    QStringList segments;
    for (const QVariant &part : path) {
        if (part.metaType().id() != QMetaType::QString || part.toString().isEmpty())
            return {{QStringLiteral("success"), false},
                    {QStringLiteral("diagnostic"), QStringLiteral("A provider setting path must contain non-empty string segments.")}};
        segments.append(part.toString());
    }
    if (segments.isEmpty())
        return {{QStringLiteral("success"), false},
                {QStringLiteral("diagnostic"), QStringLiteral("A provider setting path cannot be empty.")}};
    return m_host->resetProviderSetting(category, segments);
}

void EngineRuntimeContext::setHost(EngineRuntimeHost *host)
{
    m_host = host;
}

void EngineRuntimeContext::bumpProviderSettingsRevision(const QString &category)
{
    ++m_settingsRevision;
    emit settingsRevisionChanged();
    emit providerSettingsChanged(category);
}

void EngineRuntimeContext::setSettingsDiagnostic(const QString &diagnostic)
{
    if (m_settingsDiagnostic == diagnostic)
        return;
    m_settingsDiagnostic = diagnostic;
    emit settingsDiagnosticChanged();
}

void EngineRuntimeContext::publishProviders(
    const QHash<QString, QObject *> &providers,
    const QString &skinId,
    const QString &diagnostic
)
{
    m_geometryProvider = providers.value(QStringLiteral("Geometry"));
    m_materialProvider = providers.value(QStringLiteral("Material"));
    m_colorProvider = providers.value(QStringLiteral("Color"));
    m_effectsProvider = providers.value(QStringLiteral("Effects"));
    m_typographyProvider = providers.value(QStringLiteral("Typography"));
    m_iconProvider = providers.value(QStringLiteral("Iconography"));
    m_motionProvider = providers.value(QStringLiteral("Motion"));
    m_sfxProvider = providers.value(QStringLiteral("SFX"));
    m_sfxDispatcher->setProvider(m_sfxProvider);
    m_activeSkin = skinId;
    m_diagnostic = diagnostic;
    m_ready = providers.size() == 8;
    if (m_ready)
        ++m_generation;
    emit providersChanged();
    emit statusChanged();
}

void EngineRuntimeContext::setGlobalSnapshot(const QVariantMap &snapshot, qulonglong revision)
{
    QVariantMap context{
        {QStringLiteral("ui.scale"), snapshot.value(QStringLiteral("ui.scale"), 100)},
        {QStringLiteral("text.scale"), snapshot.value(QStringLiteral("text.scale"), 100)},
        {QStringLiteral("density.mode"), snapshot.value(QStringLiteral("density.mode"), QStringLiteral("comfortable"))}
    };
    if (m_globalContext == context && m_globalRevision == revision)
        return;
    m_globalContext = context;
    m_globalRevision = revision;

    QVariantMap colorSettings = snapshot;
    colorSettings.insert(QStringLiteral("revision"), QVariant::fromValue(revision));
    if (m_colorProvider)
        m_colorProvider->setProperty("globalSettings", colorSettings);
    if (m_typographyProvider)
        m_typographyProvider->setProperty("globalContext", context);
    emit globalContextChanged();
}

void EngineRuntimeContext::setDiagnostic(const QString &diagnostic)
{
    if (m_diagnostic == diagnostic)
        return;
    m_diagnostic = diagnostic;
    emit statusChanged();
}

} // namespace N0metry::Host
