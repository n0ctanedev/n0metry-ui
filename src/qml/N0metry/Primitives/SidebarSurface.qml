import QtQuick
import N0metryPrivate.Components 1.0 as Private

Item {
    id: root

    readonly property string surfaceRole: "n0.surface.background.panel"
    property real padding: 0

    default property alias contentData: content.data

    implicitWidth: content.childrenRect.width + padding * 2
    implicitHeight: content.childrenRect.height + padding * 2

    Private.SurfaceRegion {
        anchors.fill: parent
        z: -1
        surfaceRole: root.surfaceRole
    }

    Item {
        id: content
        anchors.fill: parent
        anchors.margins: root.padding
    }
}
