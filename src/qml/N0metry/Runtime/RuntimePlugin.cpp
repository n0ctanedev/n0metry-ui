#include <QDebug>
#include <QMetaObject>
#include <QQmlContext>
#include <QQmlEngine>
#include <QVariant>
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

        // Explicit host integrations (including embedders and test harnesses)
        // own their engine context. The optional extension must never replace
        // an already-published private runtime context.
        const QVariant existingRuntime = engine->rootContext()->contextProperty(
            QStringLiteral("n0metryRuntime")
        );
        if (existingRuntime.isValid() && !existingRuntime.isNull())
            return;

        // Use the production system provider/skin roots and parent the
        // runtime host to this engine. Passing empty roots bypasses the
        // constructor defaults and breaks installed application consumers.
        auto *host = new N0metry::Host::EngineRuntimeHost(engine, engine);

        // initializeEngine() runs while Qt is resolving the Runtime import.
        // Loading provider QML synchronously here would recursively load QML
        // modules on this same engine before the current import has completed.
        // Publish the engine-owned context in the host constructor above, then
        // activate the trusted provider composition on the next event-loop turn.
        QMetaObject::invokeMethod(
            host,
            [host] {
                QString diagnostic;
                if (!host->initialize(&diagnostic) && !diagnostic.isEmpty())
                    qWarning().noquote() << "N0metry Runtime:" << diagnostic;
            },
            Qt::QueuedConnection
        );
    }
};

#include "RuntimePlugin.moc"
