
import QtQuick
import QtQuick.Controls as Controls
import N0metryPrivate.Components 1.0 as Private

Item {
    id: root

    property real from: 0
    property real to: 1
    property real value: 0
    property bool indeterminate: false

    implicitWidth: control.implicitWidth
    implicitHeight: control.implicitHeight

    Accessible.role: Accessible.ProgressBar
    Accessible.minimumValue: from
    Accessible.maximumValue: to
    Accessible.value: indeterminate ? undefined : value

    Controls.ProgressBar {
        id: control

        anchors.fill: parent
        from: root.from
        to: root.to
        value: root.value
        indeterminate: root.indeterminate
        enabled: root.enabled

        background: Private.SurfaceRegion {
            implicitHeight: 6
            surfaceRole: "n0.surface.background.sunken"
            stateContext: ({ indeterminate: root.indeterminate })
        }

        contentItem: Item {
            implicitHeight: 6

            Private.SurfaceRegion {
                width: root.indeterminate ? parent.width * 0.35 : control.position * parent.width
                height: parent.height
                surfaceRole: "n0.surface.feedback.information"
                stateContext: ({ indeterminate: root.indeterminate })
            }
        }
    }
}
