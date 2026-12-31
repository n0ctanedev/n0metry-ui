pragma Singleton
import QtQuick

QtObject {
    readonly property var _runtime: typeof n0metryRuntime === "undefined" ? null : n0metryRuntime

    function role(roleId) {
        if (!_runtime || !_runtime.typographyProvider)
            return Object.freeze({
                role: "body",
                family: "sans-serif",
                pixelSize: 16,
                weight: Font.Normal,
                lineHeight: 1.4,
                letterSpacing: 0
            })
        return _runtime.typographyProvider.resolve(roleId)
    }
}
