import QtQml

import "./ComponentBindings.js" as ComponentBindings

QtObject {
    id: root

    property string controlKind: ""
    readonly property var runtime: typeof n0metryRuntime === "undefined" ? null : n0metryRuntime
    readonly property var dispatcher: runtime && runtime.sfxDispatcher !== undefined ? runtime.sfxDispatcher : null
    readonly property var manifest: ComponentBindings.manifestFor(controlKind)

    function dispatch(eventId, context) {
        if (typeof eventId !== "string" || eventId.length === 0)
            return false
        const canonicalId = eventId.indexOf("n0.sfx.") === 0 ? eventId : "n0.sfx." + eventId
        if (!manifest || !dispatcher || typeof dispatcher.dispatch !== "function")
            return false
        const bound = manifest.events.some(function (entry) {
            return entry.id === canonicalId
        })
        if (!bound) {
            console.warn("N0metry Component " + controlKind + " rejected an unbound SFX event: " + canonicalId)
            return false
        }
        const eventContext = Object.assign({}, context || ({}), {
            controlKind: manifest.controlKind
        })
        return dispatcher.dispatch(canonicalId, eventContext)
    }
}
