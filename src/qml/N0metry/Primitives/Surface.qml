import QtQuick
import N0metryPrivate.Components 1.0 as Private

Item {
    id: root

    property string role: ""
    property real padding: Private.DimensionScale.baseValueForSpacingRole("n0.dimension.padding.surface")
    property real leftPadding: padding
    property real rightPadding: padding
    property real topPadding: padding
    property real bottomPadding: padding

    default property alias contentData: content.data

    readonly property bool roleValid: surfaceRoleRegion.roleValid
    readonly property bool providerReady: surfaceRoleRegion.resolved
    readonly property string diagnostic: surfaceRoleRegion.diagnostic

    implicitWidth: content.childrenRect.width + Private.DimensionScale.resolve(leftPadding, true) + Private.DimensionScale.resolve(rightPadding, true)
    implicitHeight: content.childrenRect.height + Private.DimensionScale.resolve(topPadding, true) + Private.DimensionScale.resolve(bottomPadding, true)

    Private.SurfaceRegion {
        id: surfaceRoleRegion

        anchors.fill: parent
        z: -1
        surfaceRole: root.role
    }

    Item {
        id: content
        objectName: "n0metry-surface-content"

        anchors.fill: parent
        anchors.leftMargin: Private.DimensionScale.resolve(root.leftPadding, true)
        anchors.rightMargin: Private.DimensionScale.resolve(root.rightPadding, true)
        anchors.topMargin: Private.DimensionScale.resolve(root.topPadding, true)
        anchors.bottomMargin: Private.DimensionScale.resolve(root.bottomPadding, true)
    }
}
