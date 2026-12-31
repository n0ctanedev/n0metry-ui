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
        var binding = null
        for (var i = 0; i < manifest.events.length; ++i) {
            if (manifest.events[i].id === canonicalId) {
                binding = manifest.events[i]
                break
            }
        }
        if (!binding) {
            console.warn("N0metry Component " + controlKind + " rejected an unbound SFX event: " + canonicalId)
            return false
        }

        const validation = ComponentBindings.validateContext(manifest, binding, context || ({}))
        if (!validation.valid) {
            console.warn("N0metry Component " + controlKind + " rejected invalid SFX context for "
                         + canonicalId + ": " + validation.diagnostic)
            return false
        }
        return dispatcher.dispatch(canonicalId, validation.context)
    }
}
