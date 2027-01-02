import QtQuick

Item {
    id: root

    property bool focusVisible: false

    visible: focusVisible
    enabled: false
    Accessible.ignored: true

    SurfaceRegion {
        anchors.fill: parent
        surfaceRole: "n0.surface.frame.focus"
    }
}
