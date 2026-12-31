import QtQuick
import QtQuick.Controls as Controls
import N0metryPrivate.Components 1.0 as Private

Controls.ProgressBar {
    id: root

    Accessible.role: Accessible.ProgressBar

    background: Private.SurfaceRegion {
        implicitHeight: 6
        surfaceRole: "n0.surface.background.sunken"
        stateContext: ({
                indeterminate: root.indeterminate
            })
    }

    contentItem: Item {
        implicitHeight: 6

        Private.SurfaceRegion {
            width: root.indeterminate ? parent.width * 0.35 : root.position * parent.width
            height: parent.height
            surfaceRole: "n0.surface.feedback.information"
            stateContext: ({
                    indeterminate: root.indeterminate
                })
        }
    }
}
