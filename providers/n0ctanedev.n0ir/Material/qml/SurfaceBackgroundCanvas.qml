import QtQuick
import QtQuick.Shapes as Shapes
import N0metry.Geometry 1.0 as Geometry
import N0metry.Theme 1.0 as Theme

Item {
    id: root

    objectName: "n0ir.material.surface.background.canvas"

    Geometry.Shape {
        id: geometryMask
        anchors.fill: parent
    }

    Shapes.Shape {
        anchors.fill: parent

        Shapes.ShapePath {
            fillRule: Shapes.ShapePath.WindingFill
            fillColor: Theme.Palette.tokens["n0.color.background.canvas"].tint1
            strokeColor: "transparent"

            PathSvg {
                path: geometryMask.outerPathData
            }
        }
    }
}
