import QtQuick
import QtQuick.Controls as Controls
import N0metryPrivate.Components 1.0 as Private

Controls.ProgressBar {
    id: root

    Accessible.role: Accessible.ProgressBar

    background: Private.SurfaceRegion {
        objectName: "n0metry-progress-track"
        implicitHeight: Private.DimensionScale.resolve(6, false)
        surfaceRole: "n0.surface.background.sunken"
        stateContext: ({
                indeterminate: root.indeterminate
            })
    }

    contentItem: Item {
        implicitHeight: Private.DimensionScale.resolve(6, false)

        Private.SurfaceRegion {
            objectName: "n0metry-progress-indicator"
            width: root.indeterminate ? parent.width * 0.35 : root.position * parent.width
            height: parent.height
            surfaceRole: "n0.surface.feedback.information"
            stateContext: ({
                    indeterminate: root.indeterminate
                })
        }
    }
}
