pragma Singleton
import QtQuick

QtObject {
    id: palette

    readonly property var _runtime: typeof n0metryRuntime === "undefined" ? null : n0metryRuntime

    // Public values are immutable records containing typed Qt Colors.
    readonly property var tokens: {
        var source = _runtime && _runtime.colorProvider ? _runtime.colorProvider.tokens : ({})
        var published = {}
        for (var id in source) {
            if (source.hasOwnProperty(id)) {
                var token = source[id]
                published[id] = Object.freeze({
                    tint1: Qt.color(token.tint1),
                    tint2: Qt.color(token.tint2)
                })
            }
        }
        return Object.freeze(published)
    }

    readonly property var tokenIds: Object.freeze(Object.keys(tokens))
}
