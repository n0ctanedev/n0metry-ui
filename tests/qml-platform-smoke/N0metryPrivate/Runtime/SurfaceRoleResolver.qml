import QtQml

// Test-only proof of the complete fixed Surface-to-provider factory map.
QtObject {
    id: root
    property var geometryProvider
    property var materialProvider
    property string lastError: ""

    readonly property var exportBySurfaceRole: ({
        "n0.surface.background.canvas": "surfaceBackgroundCanvas",
        "n0.surface.background.content": "surfaceBackgroundContent",
        "n0.surface.background.panel": "surfaceBackgroundPanel",
        "n0.surface.background.raised": "surfaceBackgroundRaised",
        "n0.surface.background.sunken": "surfaceBackgroundSunken",
        "n0.surface.overlay.scrim": "surfaceOverlayScrim",
        "n0.surface.overlay.modal": "surfaceOverlayModal",
        "n0.surface.overlay.popover": "surfaceOverlayPopover",
        "n0.surface.overlay.tooltip": "surfaceOverlayTooltip",
        "n0.surface.overlay.notification": "surfaceOverlayNotification",
        "n0.surface.interactive.primary": "surfaceInteractivePrimary",
        "n0.surface.interactive.secondary": "surfaceInteractiveSecondary",
        "n0.surface.interactive.quiet": "surfaceInteractiveQuiet",
        "n0.surface.interactive.destructive": "surfaceInteractiveDestructive",
        "n0.surface.frame.subtle": "surfaceFrameSubtle",
        "n0.surface.frame.default": "surfaceFrameDefault",
        "n0.surface.frame.strong": "surfaceFrameStrong",
        "n0.surface.frame.focus": "surfaceFrameFocus",
        "n0.surface.feedback.success": "surfaceFeedbackSuccess",
        "n0.surface.feedback.warning": "surfaceFeedbackWarning",
        "n0.surface.feedback.danger": "surfaceFeedbackDanger",
        "n0.surface.feedback.information": "surfaceFeedbackInformation",
        "n0.surface.selection.selected": "surfaceSelectionSelected",
        "n0.surface.selection.highlighted": "surfaceSelectionHighlighted",
        "n0.surface.selection.range": "surfaceSelectionRange"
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
        const geometryFactory = geometryProvider.surfaceShape
        const materialFactory = materialProvider[exportName]
        if (!geometryFactory || typeof geometryFactory.createObject !== "function") {
            lastError = "Geometry provider is missing its role-aware surfaceShape factory."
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
