import QtQuick
import "./data.d/qml/ColorMath.js" as ColorMath

QtObject {
    id: provider

    // N0metry owns global controls; this provider consumes a resolved snapshot.
    property var globalSettings: ({})

    readonly property var tokens: ColorMath.buildPalette(globalSettings)

    readonly property var settingsMetadata: ({
        schemaVersion: 1,
        properties: []
    })
}
