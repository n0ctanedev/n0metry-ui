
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
    readonly property string diagnostic:
        valid ? "" : "Icon asset is missing or unsupported: " + name



    implicitWidth: iconSize
    implicitHeight: iconSize



    Shape {
        id: glyph
        anchors.fill: parent
        visible: root.valid
        antialiasing: true



        ShapePath {
            strokeColor: root.color
            strokeWidth: Math.max(1, root.iconSize / 12)
            strokeCapStyle: ShapePath.RoundCap
            strokeJoinStyle: ShapePath.RoundJoin
            fillColor: "transparent"



            PathSvg {
                path: root.pathData
            }
        }
    }

}
