import QtQuick
import QtQuick.Shapes as Shapes
import N0metry.Geometry 1.0 as Geometry
import N0metry.Theme 1.0 as Theme

Item {
    id: root

    objectName: "n0ir.material.surface.background.canvas"
    readonly property bool geometryReady:
        geometryMask.geometryValid && geometryMask.outerPathData.length > 0
    readonly property color resolvedFill:
        Theme.Palette.tokens["n0.color.background.canvas"].tint1
    readonly property color rendererFill: materialPath.fillColor
    readonly property int rendererPathElementCount: materialPath.pathElements.length
    readonly property string rendererSvgPath: svgPath.path
    readonly property string resolvedGeometryPath: geometryMask.outerPathData
    readonly property int rendererStatus: materialRenderer.status
    readonly property rect rendererBounds: materialRenderer.boundingRect
    Geometry.Shape {
        id: geometryMask
        anchors.fill: parent
    }

    Shapes.Shape {
        id: materialRenderer
        anchors.fill: parent

        Shapes.ShapePath {
            id: materialPath

            fillRule: Shapes.ShapePath.WindingFill
            fillColor: root.resolvedFill
            strokeColor: "transparent"

            PathSvg {
                id: svgPath
                path: geometryMask.outerPathData
            }
        }
    }
}
