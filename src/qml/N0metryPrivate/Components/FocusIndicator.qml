import QtQuick
import N0metryPrivate.Components 1.0 as Private

Item {
    id: root

    property bool focusVisible: false

    visible: focusVisible
    enabled: false
    Accessible.ignored: true

    Private.SurfaceRegion {
        anchors.fill: parent
        surfaceRole: "n0.surface.frame.focus"
    }
}
