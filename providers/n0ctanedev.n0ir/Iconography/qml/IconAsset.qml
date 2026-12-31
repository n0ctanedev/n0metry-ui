import QtQuick

import QtQuick.Shapes

Item {
    id: root

    property string name: ""
    property real iconSize: 24
    property color color: "#E8EDF5"
    property var iconMap: ({})

    readonly property bool valid: typeof iconMap[name] === "string" && iconMap[name].length > 0
    readonly property string pathData: valid ? iconMap[name] : ""
    readonly property string diagnostic: valid ? "" : "Icon asset is missing or unsupported: " + name

    width: iconSize
    height: iconSize
    implicitWidth: iconSize
    implicitHeight: iconSize

    Shape {
        id: glyph
        width: 24
        height: 24
        anchors.centerIn: parent
        scale: root.iconSize / 24
        transformOrigin: Item.Center
        visible: root.valid
        antialiasing: true

        ShapePath {
            strokeColor: root.color
            strokeWidth: 2
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            fillColor: "transparent"

            PathSvg {
                path: root.pathData
            }
        }
    }
}
