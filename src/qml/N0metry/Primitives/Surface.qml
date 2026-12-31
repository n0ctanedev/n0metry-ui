import QtQuick
import N0metryPrivate.Components 1.0 as Private

Item {
    id: root

    property string role: ""
    property real padding: 0
    property real leftPadding: padding
    property real rightPadding: padding
    property real topPadding: padding
    property real bottomPadding: padding

    default property alias contentData: content.data

    readonly property bool roleValid: surfaceRoleRegion.roleValid
    readonly property bool providerReady: surfaceRoleRegion.resolved
    readonly property string diagnostic: surfaceRoleRegion.diagnostic

    implicitWidth: content.childrenRect.width + leftPadding + rightPadding
    implicitHeight: content.childrenRect.height + topPadding + bottomPadding

    Private.SurfaceRegion {
        id: surfaceRoleRegion

        anchors.fill: parent
        z: -1
        surfaceRole: root.role
    }

    Item {
        id: content

        anchors.fill: parent
        anchors.leftMargin: root.leftPadding
        anchors.rightMargin: root.rightPadding
        anchors.topMargin: root.topPadding
        anchors.bottomMargin: root.bottomPadding
    }
}
