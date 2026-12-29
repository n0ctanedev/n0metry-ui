import QtQuick
import "../data.d/qml" as Internal

Item {
    id: root

    visible: false

    property real cornerExtent: 12
    property real cornerPower: 1
    property real cornerSmoothing: 0
    property real borderWidth: 0
    property string borderAlignment: "center"

    readonly property var result: geometryMath.build(
        width,
        height,
        cornerExtent,
        cornerPower,
        cornerSmoothing,
        borderWidth,
        borderAlignment
    )

    readonly property bool geometryValid: result.valid
    readonly property string diagnostic: result.diagnostic
    readonly property string outerPathData: result.outerPathData
    readonly property string innerPathData: result.innerPathData
    readonly property string borderPathData: result.borderPathData
    readonly property real effectiveCornerExtent: result.effectiveCornerExtent
    readonly property real effectiveBorderWidth: result.effectiveBorderWidth
    readonly property real effectiveInnerCornerExtent: result.effectiveInnerCornerExtent
    readonly property real effectiveOuterCornerExtent: result.effectiveOuterCornerExtent
    readonly property real approximationTolerance: result.approximationTolerance
    readonly property real sampledApproximationDeviation:
        result.sampledApproximationDeviation
    readonly property real g1JoinError: result.g1JoinError

    Internal.GeometryMath {
        id: geometryMath
    }
}
