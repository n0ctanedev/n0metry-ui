import QtQml

QtObject {
    id: root

    property string controlKind: ""
    readonly property var runtime: typeof n0metryRuntime === "undefined" ? null : n0metryRuntime
    readonly property var dispatcher:
        runtime && runtime.sfxDispatcher !== undefined ? runtime.sfxDispatcher : null

    function dispatch(eventId, context) {
        if (typeof eventId !== "string" || eventId.length === 0)
            return false
        const canonicalId = eventId.indexOf("n0.sfx.") === 0
            ? eventId : "n0.sfx." + eventId
        if (!dispatcher || typeof dispatcher.dispatch !== "function")
            return false
        const eventContext = Object.assign({}, context || ({}), {
            controlKind: controlKind
        })
        return dispatcher.dispatch(canonicalId, eventContext)
    }
}
