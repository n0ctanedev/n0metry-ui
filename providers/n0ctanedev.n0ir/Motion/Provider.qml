import QtQuick

QtObject {
    id: provider
    property bool reducedMotion: false
    property var settings: ({})
    readonly property var durations: ({
        "instant": 0,
        "micro": 70,
        "standard": 160,
        "emphasized": 240,
        "long": 320,
        "enter": 180,
        "exit": 130,
        "loop": 800
    })
    function duration(role) {
        if (reducedMotion)
            return 0
        return durations[role] === undefined ? durations.standard : durations[role]
    }
    function enabled() { return !reducedMotion }
    function easing(role) {
        if (role === "enter") return Easing.OutCubic
        if (role === "exit") return Easing.InCubic
        if (role === "emphasized") return Easing.InOutCubic
        return Easing.OutQuad
    }
    readonly property var settingsMetadata: ({ schemaVersion: 1, properties: [] })
}
