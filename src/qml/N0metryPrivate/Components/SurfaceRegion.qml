import QtQuick

Item {
    id: root

    property string surfaceRole: ""
    property var stateContext: ({})
    readonly property var runtime: typeof n0metryRuntime === "undefined" ? null : n0metryRuntime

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

    readonly property string materialExport: exportBySurfaceRole[surfaceRole] || ""
    readonly property bool roleValid: materialExport.length > 0
    readonly property bool providerAvailable: runtime !== null && runtime.materialProvider !== undefined && runtime.materialProvider !== null
    readonly property bool resolved: materialLoader.item !== null && materialLoader.item.geometryReady === true
    readonly property string diagnostic: !roleValid ? "Unknown canonical Surface role: " + surfaceRole : !providerAvailable ? "The active Material provider is unavailable." : materialLoader.item && materialLoader.item.geometryMaskDiagnostic ? materialLoader.item.geometryMaskDiagnostic : "The Surface role is waiting for its provider geometry."
    readonly property real providerBorderWidth: {
        const material = materialLoader.item
        const geometry = material && material.geometryMask
        const width = geometry ? geometry.effectiveBorderWidth : 0
        return Number.isFinite(width) ? Math.max(0, width) : 0
    }

    Loader {
        id: materialLoader

        anchors.fill: parent
        sourceComponent: root.roleValid && root.providerAvailable ? root.runtime.materialProvider[root.materialExport] : null

        onLoaded: {
            if (item && item.stateContext !== undefined)
                item.stateContext = root.stateContext
        }
    }

    onStateContextChanged: {
        if (materialLoader.item && materialLoader.item.stateContext !== undefined)
            materialLoader.item.stateContext = stateContext
    }
}
