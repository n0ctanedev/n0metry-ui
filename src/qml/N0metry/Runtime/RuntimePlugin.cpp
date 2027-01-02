#include <QDebug>
#include <QQmlEngine>
#include <QQmlEngineExtensionPlugin>

#include "../../../host/runtime/EngineRuntimeHost.h"

class N0metryRuntimePlugin final : public QQmlEngineExtensionPlugin
{
    Q_OBJECT
    Q_PLUGIN_METADATA(IID QQmlEngineExtensionInterface_iid)

public:
    void initializeEngine(QQmlEngine *engine, const char *uri) override
    {
        Q_UNUSED(uri);
        auto *host = new N0metry::Host::EngineRuntimeHost(engine, {}, {}, {}, 0, engine);
        QString diagnostic;
        if (!host->initialize(&diagnostic) && !diagnostic.isEmpty())
            qWarning().noquote() << "N0metry Runtime:" << diagnostic;
    }
};

#include "RuntimePlugin.moc"
