import QtQuick

import QtQuick.Shapes as Shapes

Item {
    id: root

    property string surfaceRole: ""
    property color materialColor: "transparent"

    readonly property var runtimeContext: typeof n0metryRuntime === "undefined" ? null : n0metryRuntime
    readonly property var geometryMask: geometryLoader.item
    readonly property bool isFrameRole: surfaceRole.indexOf("n0.surface.frame.") === 0
    readonly property string resolvedGeometryPath: {
        if (!geometryMask || !geometryMask.geometryValid)
            return ""
        if (isFrameRole && geometryMask.borderPathData && geometryMask.borderPathData.length > 0)
            return geometryMask.borderPathData
        return geometryMask.outerPathData || ""
    }
    readonly property bool geometryReady: geometryMask !== null && geometryMask.geometryValid === true && resolvedGeometryPath.length > 0
    readonly property string geometryMaskDiagnostic: geometryMask ? geometryMask.diagnostic : "The active Geometry provider has no role-aware surfaceShape factory."

    objectName: surfaceRole.replace(/^n0\.surface\./, "n0ir.alt.material.surface.")

    Loader {
        id: geometryLoader

        anchors.fill: parent
        sourceComponent: root.runtimeContext && root.runtimeContext.geometryProvider ? root.runtimeContext.geometryProvider.surfaceShape : null
        onLoaded: {
            if (root.geometryMask)
                root.geometryMask["surfaceRole"] = root.surfaceRole
        }
    }

    Shapes.Shape {
        anchors.fill: parent
        visible: root.resolvedGeometryPath.length > 0

        Shapes.ShapePath {
            fillRule: Shapes.ShapePath.WindingFill
            fillColor: root.materialColor
            strokeColor: "transparent"

            PathSvg {
                path: root.resolvedGeometryPath
            }
        }
    }
}
