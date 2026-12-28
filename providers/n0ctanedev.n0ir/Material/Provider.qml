import QtQuick
import "./qml" as Exports

QtObject {
    // The root is an implementation/factory object only. Package identity,
    // category, API compatibility and dependencies are owned by metadata.json.
    readonly property Component surfaceBackgroundCanvas: Component {
        Exports.SurfaceBackgroundCanvas {}
    }

    // Settings descriptions only. defaults.json remains the sole source of
    // installed default values.
    readonly property var settingsMetadata: ({
        schemaVersion: 1,
        properties: [
            {
                name: "opacityScale",
                type: "real",
                description: "Multiplier applied to Material provider output opacity."
            }
        ]
    })
}
