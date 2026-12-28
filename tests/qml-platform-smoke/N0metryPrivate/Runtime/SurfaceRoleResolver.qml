import QtQml

// Test-only proof that one canonical role selects matching Geometry and
// Material exports by the same role key. The registry is N0metry-owned.
QtObject {
    id: root

    property var geometryProvider
    property var materialProvider
    property string lastError: ""

    readonly property var exportBySurfaceRole: ({
        "n0.surface.background.canvas": "surfaceBackgroundCanvas"
    })

    function resolve(surfaceRole) {
        const exportName = exportBySurfaceRole[surfaceRole]
        if (!exportName) {
            lastError = "Unknown canonical Surface role: " + surfaceRole
            return null
        }

        if (!geometryProvider || !materialProvider) {
            lastError = "The active Geometry and Material providers are required."
            return null
        }

        const geometryFactory = geometryProvider[exportName]
        const materialFactory = materialProvider[exportName]
        if (!geometryFactory || typeof geometryFactory.createObject !== "function") {
            lastError = "Geometry provider is missing export " + exportName + "."
            return null
        }
        if (!materialFactory || typeof materialFactory.createObject !== "function") {
            lastError = "Material provider is missing export " + exportName + "."
            return null
        }

        lastError = ""
        return Object.freeze({
            role: surfaceRole,
            exportName: exportName,
            geometryFactory: geometryFactory,
            materialFactory: materialFactory
        })
    }
}
