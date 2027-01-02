import QtQuick
import N0metryPrivate.Components 1.0 as Private

Item {
    id: root

    enum Orientation {
        Horizontal,
        Vertical
    }

    property int orientation: Divider.Horizontal
    property string role: "n0.surface.frame.subtle"
    property real inset: 0

    QtObject {
        id: internal

        readonly property bool roleValid: root.role === "n0.surface.frame.subtle" || root.role === "n0.surface.frame.default" || root.role === "n0.surface.frame.strong"
    }

    implicitWidth: orientation === Divider.Horizontal ? 0 : surfaceRoleRegion.providerBorderWidth
    implicitHeight: orientation === Divider.Horizontal ? surfaceRoleRegion.providerBorderWidth : 0

    Private.SurfaceRegion {
        id: surfaceRoleRegion
        objectName: "n0metry-divider-surface-region"
        anchors.fill: parent
        anchors.leftMargin: root.orientation === Divider.Horizontal ? Private.DimensionScale.resolve(root.inset, true) : 0
        anchors.rightMargin: root.orientation === Divider.Horizontal ? Private.DimensionScale.resolve(root.inset, true) : 0
        anchors.topMargin: root.orientation === Divider.Vertical ? Private.DimensionScale.resolve(root.inset, true) : 0
        anchors.bottomMargin: root.orientation === Divider.Vertical ? Private.DimensionScale.resolve(root.inset, true) : 0
        surfaceRole: internal.roleValid ? root.role : ""
    }
}
