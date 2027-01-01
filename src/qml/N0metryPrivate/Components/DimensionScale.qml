pragma Singleton

import QtQuick

QtObject {
    readonly property var _runtime: typeof n0metryRuntime === "undefined" ? null : n0metryRuntime

    function baseValueForSpacingRole(role) {
        switch (role) {
        case "n0.dimension.padding.surface":
            return 16
        default:
            console.warn("N0metry DimensionScale: unknown spacing role " + role)
            return 0
        }
    }

    function resolve(value, densityAdjustable, snapshotOverride) {
        const numericValue = Number(value)
        if (!Number.isFinite(numericValue))
            return 0

        const snapshot = snapshotOverride === undefined
            ? (_runtime && _runtime.globalContext ? _runtime.globalContext : null)
            : snapshotOverride

        let uiScale = snapshot ? snapshot["ui.scale"] : 100
        if (typeof uiScale !== "number" || !Number.isFinite(uiScale)
            || uiScale < 75 || uiScale > 200 || uiScale % 5 !== 0) {
            uiScale = 100
        }

        let density = 1
        if (densityAdjustable === true && snapshot) {
            switch (snapshot["density.mode"]) {
            case "compact":
                density = 0.875
                break
            case "spacious":
                density = 1.125
                break
            case "comfortable":
            default:
                density = 1
                break
            }
        }

        // Keep fractional nu values until the Qt Quick rendering boundary.
        return numericValue * uiScale / 100 * density
    }
}
