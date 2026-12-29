/home/runner/work/n0metry-ui/n0metry-ui/providers/n0ctanedev.n0ir/Geometry/qml/StandardShape.qml
---

import QtQuick

import "../data.d/qml" as Internal



Item {

    id: root
    visible: false



    // Provider-private resolved settings and immutable framework role context.
    property var settings: ({})
    property string surfaceRole: ""



    readonly property string selectedProfileId: {
        if (surfaceRole.length === 0)
            return settings.defaultProfile || ""
        const roleProfiles = settings.surfaceProfiles || ({})
        return roleProfiles[surfaceRole] || ""
    }
    readonly property var profile: {
        const profiles = settings.profiles || ({})
        return selectedProfileId.length > 0 ? (profiles[selectedProfileId] || null) : null
    }
    readonly property var result: profile ? geometryMath.build(width, height, profile.cornerExtent, profile.cornerPower, profile.cornerSmoothing, profile.borderWidth, profile.borderAlignment) : geometryMath.invalidResult(surfaceRole.length > 0 ? "The active Geometry provider has no profile for canonical Surface role '" + surfaceRole + "'." : "The active Geometry provider has no valid defaultProfile.")



    readonly property bool geometryValid: profile !== null && result.valid
    readonly property string diagnostic: result.diagnostic
    readonly property string outerPathData: geometryValid ? result.outerPathData : ""
    readonly property string innerPathData: geometryValid ? result.innerPathData : ""
    readonly property string borderPathData: geometryValid ? result.borderPathData : ""



    // Internal conformance diagnostics; not exposed from N0metry.Geometry.Shape.
    readonly property real effectiveCornerExtent: result.effectiveCornerExtent
    readonly property real effectiveBorderWidth: result.effectiveBorderWidth
    readonly property real effectiveInnerCornerExtent: result.effectiveInnerCornerExtent
    readonly property real effectiveOuterCornerExtent: result.effectiveOuterCornerExtent
    readonly property real approximationTolerance: result.approximationTolerance
    readonly property real sampledApproximationDeviation: result.sampledApproximationDeviation
    readonly property real g1JoinError: result.g1JoinError



    Internal.GeometryMath {
        id: geometryMath
    }

}
