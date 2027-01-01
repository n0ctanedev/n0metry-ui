import QtQuick
import "./qml" as Exports

QtObject {
    readonly property Component surfaceBackgroundCanvas: Component {
        Exports.SurfaceBackgroundCanvas {}
    }

    readonly property Component surfaceInteractivePrimary: Component {
        Exports.SurfaceRoleMaterial {
            surfaceRole: "n0.surface.interactive.primary"
            materialColor: "#F25CFF"
        }
    }

    readonly property Component surfaceFrameFocus: Component {
        Exports.SurfaceRoleMaterial {
            surfaceRole: "n0.surface.frame.focus"
            materialColor: "#00D8FF"
        }
    }
}
