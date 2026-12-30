pragma Singleton
import QtQuick

QtObject {
    readonly property var _runtime: typeof n0metryRuntime === "undefined" ? null : n0metryRuntime
    readonly property bool reducedMotion: !_runtime || !_runtime.motionProvider ? false : _runtime.motionProvider.reducedMotion
    function duration(role) { return _runtime && _runtime.motionProvider ? _runtime.motionProvider.duration(role) : 0 }
    function enabled() { return _runtime && _runtime.motionProvider && _runtime.motionProvider.enabled() }
}
