import QtQuick
import "../data.d/qml" as Internal
import N0metry.Test.Theme 1.0 as Theme

Rectangle {
    id: root

    objectName: "n0ir.material.surface.background.canvas"
    color: root.resolvedFill
    radius: materialHelpers.canvasRadius

    readonly property color resolvedFill: Theme.Palette.accent

    Internal.MaterialHelpers {
        id: materialHelpers
    }
}
