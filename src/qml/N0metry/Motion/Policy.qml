pragma Singleton
import QtQuick

QtObject {
    readonly property var _runtime: typeof n0metryRuntime === "undefined" ? null : n0metryRuntime
    readonly property var _provider: _runtime ? _runtime.motionProvider : null
    readonly property bool reducedMotion: !_provider || _provider.reducedMotion === true

    function duration(role) {
        return _provider ? _provider.duration(role) : 0
    }

    function enabled() {
        return !!_provider && _provider.enabled()
    }

    function easing(role) {
        return _provider ? _provider.easing(role) : Easing.Linear
    }
}
