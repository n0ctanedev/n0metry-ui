import QtQuick
import "./qml" as Exports

QtObject {
    readonly property Component surfaceBackgroundCanvas: Component {
        Exports.SurfaceBackgroundCanvas {}
    }
}
