pragma ComponentBehavior: Bound
import QtQuick
import "./qml" as Exports
import "./data.d/qml" as Internal
import "./data.d/qml/MaterialMath.js" as MaterialMath

QtObject {
    id: provider

    property var settings: ({ opacityScale: 1 })

    readonly property var surfaceRoleExportNames: ({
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
    readonly property var surfaceRoleIds: Object.freeze(Object.keys(surfaceRoleExportNames).sort())

    // Exactly one Material { fill, opacity } definition for each closed Surface ID.
    readonly property var surfaceDefinitions: ({
        "n0.surface.background.canvas": {"fill":{"kind":"solid","color":{"kind":"token","token":"n0.color.background.canvas","tint":"tint1"}},"opacity":1},
        "n0.surface.background.content": {"fill":{"kind":"solid","color":{"kind":"token","token":"n0.color.surface.base","tint":"tint1"}},"opacity":1},
        "n0.surface.background.panel": {"fill":{"kind":"solid","color":{"kind":"token","token":"n0.color.surface.base","tint":"tint1"}},"opacity":1},
        "n0.surface.background.raised": {"fill":{"kind":"solid","color":{"kind":"token","token":"n0.color.surface.raised","tint":"tint1"}},"opacity":1},
        "n0.surface.background.sunken": {"fill":{"kind":"solid","color":{"kind":"token","token":"n0.color.surface.sunken","tint":"tint1"}},"opacity":1},
        "n0.surface.overlay.scrim": {"fill":{"kind":"solid","color":{"kind":"literal","space":"srgb","alphaMode":"straight","red":0,"green":0,"blue":0,"alpha":0.48}},"opacity":1},
        "n0.surface.overlay.modal": {"fill":{"kind":"solid","color":{"kind":"token","token":"n0.color.surface.overlay","tint":"tint1"}},"opacity":1},
        "n0.surface.overlay.popover": {"fill":{"kind":"solid","color":{"kind":"token","token":"n0.color.surface.raised","tint":"tint1"}},"opacity":1},
        "n0.surface.overlay.tooltip": {"fill":{"kind":"solid","color":{"kind":"token","token":"n0.color.surface.raised","tint":"tint1"}},"opacity":1},
        "n0.surface.overlay.notification": {"fill":{"kind":"solid","color":{"kind":"token","token":"n0.color.surface.overlay","tint":"tint1"}},"opacity":1},
        "n0.surface.interactive.primary": {"fill":{"kind":"linear_gradient","p0":{"x":0,"y":0},"p1":{"x":1,"y":1},"interpolation":"oklab","spread":"pad","stops":[{"position":0,"color":{"kind":"token","token":"n0.color.action.primary","tint":"tint1"}},{"position":1,"color":{"kind":"token","token":"n0.color.action.primary","tint":"tint2"}}]},"opacity":1},
        "n0.surface.interactive.secondary": {"fill":{"kind":"solid","color":{"kind":"token","token":"n0.color.surface.raised","tint":"tint1"}},"opacity":1},
        "n0.surface.interactive.quiet": {"fill":{"kind":"none"},"opacity":1},
        "n0.surface.interactive.destructive": {"fill":{"kind":"solid","color":{"kind":"token","token":"n0.color.status.danger","tint":"tint1"}},"opacity":1},
        "n0.surface.frame.subtle": {"fill":{"kind":"solid","color":{"kind":"token","token":"n0.color.border.subtle","tint":"tint1"}},"opacity":1},
        "n0.surface.frame.default": {"fill":{"kind":"solid","color":{"kind":"token","token":"n0.color.border.subtle","tint":"tint1"}},"opacity":1},
        "n0.surface.frame.strong": {"fill":{"kind":"solid","color":{"kind":"token","token":"n0.color.border.strong","tint":"tint1"}},"opacity":1},
        "n0.surface.frame.focus": {"fill":{"kind":"solid","color":{"kind":"token","token":"n0.color.focus.ring","tint":"tint1"}},"opacity":1},
        "n0.surface.feedback.success": {"fill":{"kind":"solid","color":{"kind":"token","token":"n0.color.status.success","tint":"tint1"}},"opacity":1},
        "n0.surface.feedback.warning": {"fill":{"kind":"solid","color":{"kind":"token","token":"n0.color.status.warning","tint":"tint1"}},"opacity":1},
        "n0.surface.feedback.danger": {"fill":{"kind":"solid","color":{"kind":"token","token":"n0.color.status.danger","tint":"tint1"}},"opacity":1},
        "n0.surface.feedback.information": {"fill":{"kind":"solid","color":{"kind":"token","token":"n0.color.status.info","tint":"tint1"}},"opacity":1},
        "n0.surface.selection.selected": {"fill":{"kind":"linear_gradient","p0":{"x":0,"y":0},"p1":{"x":1,"y":0},"interpolation":"linear-srgb","spread":"pad","stops":[{"position":0,"color":{"kind":"token","token":"n0.color.selection.background","tint":"tint1"}},{"position":1,"color":{"kind":"token","token":"n0.color.selection.background","tint":"tint2"}}]},"opacity":1},
        "n0.surface.selection.highlighted": {"fill":{"kind":"radial_gradient","center":{"x":0.5,"y":0.5},"radiusX":0.78,"radiusY":0.78,"interpolation":"oklab","spread":"pad","stops":[{"position":0,"color":{"kind":"token","token":"n0.color.selection.background","tint":"tint1"}},{"position":1,"color":{"kind":"token","token":"n0.color.selection.background","tint":"tint2"}}]},"opacity":0.78},
        "n0.surface.selection.range": {"fill":{"kind":"solid","color":{"kind":"token","token":"n0.color.selection.background","tint":"tint1"}},"opacity":1}
    })

    // Provider-owned visual treatments consume, but never redefine, the
    // immutable semantic state context supplied by N0metry Components.
    readonly property var statePresentations: ({
        "n0.surface.interactive.primary": {
            hovered: {
                fill: { kind: "solid", color: { kind: "token", token: "n0.color.action.primary", tint: "tint1" } },
                opacity: 1
            },
            pressed: {
                fill: { kind: "solid", color: { kind: "token", token: "n0.color.action.primary", tint: "tint2" } },
                opacity: 1
            },
            disabled: {
                fill: { kind: "solid", color: { kind: "token", token: "n0.color.surface.base", tint: "tint1" } },
                opacity: 0.48
            }
        },
        "n0.surface.interactive.secondary": {
            hovered: {
                fill: { kind: "solid", color: { kind: "token", token: "n0.color.surface.raised", tint: "tint2" } },
                opacity: 1
            },
            pressed: {
                fill: { kind: "solid", color: { kind: "token", token: "n0.color.surface.raised", tint: "tint1" } },
                opacity: 1
            },
            disabled: {
                fill: { kind: "solid", color: { kind: "token", token: "n0.color.surface.base", tint: "tint1" } },
                opacity: 0.48
            }
        },
        "n0.surface.interactive.quiet": {
            hovered: {
                fill: { kind: "solid", color: { kind: "token", token: "n0.color.surface.base", tint: "tint1" } },
                opacity: 1
            },
            pressed: {
                fill: { kind: "solid", color: { kind: "token", token: "n0.color.surface.sunken", tint: "tint1" } },
                opacity: 1
            },
            disabled: { fill: { kind: "none" }, opacity: 0.48 }
        }
    })

    function sourceOverFixture(source, paintAlpha, materialOpacity, coverage, destination, destinationAlpha) {
        return MaterialMath.sourceOver(source, paintAlpha, materialOpacity, coverage, destination, destinationAlpha)
    }

    readonly property QtObject materialHelpers: Internal.MaterialHelpers { }

    readonly property var validation: materialHelpers.validateSurfaceDefinitions(
        surfaceDefinitions, surfaceRoleIds, surfaceRoleExportNames, settings
    )

    readonly property var settingsMetadata: ({
        schemaVersion: 1,
        properties: [{
            name: "opacityScale",
            type: "real",
            description: "Provider-wide Material opacity multiplier.",
            minimum: 0,
            maximum: 1
        }]
    })


    readonly property Component surfaceBackgroundCanvas: Component {
        Exports.SurfaceMaterial {
            surfaceRole: "n0.surface.background.canvas"
            definition: provider.surfaceDefinitions["n0.surface.background.canvas"]
            statePresentation: provider.statePresentations["n0.surface.background.canvas"] || ({})
            settings: provider.settings
        }
    }

    readonly property Component surfaceBackgroundContent: Component {
        Exports.SurfaceMaterial {
            surfaceRole: "n0.surface.background.content"
            definition: provider.surfaceDefinitions["n0.surface.background.content"]
            statePresentation: provider.statePresentations["n0.surface.background.content"] || ({})
            settings: provider.settings
        }
    }

    readonly property Component surfaceBackgroundPanel: Component {
        Exports.SurfaceMaterial {
            surfaceRole: "n0.surface.background.panel"
            definition: provider.surfaceDefinitions["n0.surface.background.panel"]
            statePresentation: provider.statePresentations["n0.surface.background.panel"] || ({})
            settings: provider.settings
        }
    }

    readonly property Component surfaceBackgroundRaised: Component {
        Exports.SurfaceMaterial {
            surfaceRole: "n0.surface.background.raised"
            definition: provider.surfaceDefinitions["n0.surface.background.raised"]
            statePresentation: provider.statePresentations["n0.surface.background.raised"] || ({})
            settings: provider.settings
        }
    }

    readonly property Component surfaceBackgroundSunken: Component {
        Exports.SurfaceMaterial {
            surfaceRole: "n0.surface.background.sunken"
            definition: provider.surfaceDefinitions["n0.surface.background.sunken"]
            statePresentation: provider.statePresentations["n0.surface.background.sunken"] || ({})
            settings: provider.settings
        }
    }

    readonly property Component surfaceOverlayScrim: Component {
        Exports.SurfaceMaterial {
            surfaceRole: "n0.surface.overlay.scrim"
            definition: provider.surfaceDefinitions["n0.surface.overlay.scrim"]
            statePresentation: provider.statePresentations["n0.surface.overlay.scrim"] || ({})
            settings: provider.settings
        }
    }

    readonly property Component surfaceOverlayModal: Component {
        Exports.SurfaceMaterial {
            surfaceRole: "n0.surface.overlay.modal"
            definition: provider.surfaceDefinitions["n0.surface.overlay.modal"]
            statePresentation: provider.statePresentations["n0.surface.overlay.modal"] || ({})
            settings: provider.settings
        }
    }

    readonly property Component surfaceOverlayPopover: Component {
        Exports.SurfaceMaterial {
            surfaceRole: "n0.surface.overlay.popover"
            definition: provider.surfaceDefinitions["n0.surface.overlay.popover"]
            statePresentation: provider.statePresentations["n0.surface.overlay.popover"] || ({})
            settings: provider.settings
        }
    }

    readonly property Component surfaceOverlayTooltip: Component {
        Exports.SurfaceMaterial {
            surfaceRole: "n0.surface.overlay.tooltip"
            definition: provider.surfaceDefinitions["n0.surface.overlay.tooltip"]
            statePresentation: provider.statePresentations["n0.surface.overlay.tooltip"] || ({})
            settings: provider.settings
        }
    }

    readonly property Component surfaceOverlayNotification: Component {
        Exports.SurfaceMaterial {
            surfaceRole: "n0.surface.overlay.notification"
            definition: provider.surfaceDefinitions["n0.surface.overlay.notification"]
            statePresentation: provider.statePresentations["n0.surface.overlay.notification"] || ({})
            settings: provider.settings
        }
    }

    readonly property Component surfaceInteractivePrimary: Component {
        Exports.SurfaceMaterial {
            surfaceRole: "n0.surface.interactive.primary"
            definition: provider.surfaceDefinitions["n0.surface.interactive.primary"]
            statePresentation: provider.statePresentations["n0.surface.interactive.primary"] || ({})
            settings: provider.settings
        }
    }

    readonly property Component surfaceInteractiveSecondary: Component {
        Exports.SurfaceMaterial {
            surfaceRole: "n0.surface.interactive.secondary"
            definition: provider.surfaceDefinitions["n0.surface.interactive.secondary"]
            statePresentation: provider.statePresentations["n0.surface.interactive.secondary"] || ({})
            settings: provider.settings
        }
    }

    readonly property Component surfaceInteractiveQuiet: Component {
        Exports.SurfaceMaterial {
            surfaceRole: "n0.surface.interactive.quiet"
            definition: provider.surfaceDefinitions["n0.surface.interactive.quiet"]
            statePresentation: provider.statePresentations["n0.surface.interactive.quiet"] || ({})
            settings: provider.settings
        }
    }

    readonly property Component surfaceInteractiveDestructive: Component {
        Exports.SurfaceMaterial {
            surfaceRole: "n0.surface.interactive.destructive"
            definition: provider.surfaceDefinitions["n0.surface.interactive.destructive"]
            statePresentation: provider.statePresentations["n0.surface.interactive.destructive"] || ({})
            settings: provider.settings
        }
    }

    readonly property Component surfaceFrameSubtle: Component {
        Exports.SurfaceMaterial {
            surfaceRole: "n0.surface.frame.subtle"
            definition: provider.surfaceDefinitions["n0.surface.frame.subtle"]
            statePresentation: provider.statePresentations["n0.surface.frame.subtle"] || ({})
            settings: provider.settings
        }
    }

    readonly property Component surfaceFrameDefault: Component {
        Exports.SurfaceMaterial {
            surfaceRole: "n0.surface.frame.default"
            definition: provider.surfaceDefinitions["n0.surface.frame.default"]
            statePresentation: provider.statePresentations["n0.surface.frame.default"] || ({})
            settings: provider.settings
        }
    }

    readonly property Component surfaceFrameStrong: Component {
        Exports.SurfaceMaterial {
            surfaceRole: "n0.surface.frame.strong"
            definition: provider.surfaceDefinitions["n0.surface.frame.strong"]
            statePresentation: provider.statePresentations["n0.surface.frame.strong"] || ({})
            settings: provider.settings
        }
    }

    readonly property Component surfaceFrameFocus: Component {
        Exports.SurfaceMaterial {
            surfaceRole: "n0.surface.frame.focus"
            definition: provider.surfaceDefinitions["n0.surface.frame.focus"]
            statePresentation: provider.statePresentations["n0.surface.frame.focus"] || ({})
            settings: provider.settings
        }
    }

    readonly property Component surfaceFeedbackSuccess: Component {
        Exports.SurfaceMaterial {
            surfaceRole: "n0.surface.feedback.success"
            definition: provider.surfaceDefinitions["n0.surface.feedback.success"]
            statePresentation: provider.statePresentations["n0.surface.feedback.success"] || ({})
            settings: provider.settings
        }
    }

    readonly property Component surfaceFeedbackWarning: Component {
        Exports.SurfaceMaterial {
            surfaceRole: "n0.surface.feedback.warning"
            definition: provider.surfaceDefinitions["n0.surface.feedback.warning"]
            statePresentation: provider.statePresentations["n0.surface.feedback.warning"] || ({})
            settings: provider.settings
        }
    }

    readonly property Component surfaceFeedbackDanger: Component {
        Exports.SurfaceMaterial {
            surfaceRole: "n0.surface.feedback.danger"
            definition: provider.surfaceDefinitions["n0.surface.feedback.danger"]
            statePresentation: provider.statePresentations["n0.surface.feedback.danger"] || ({})
            settings: provider.settings
        }
    }

    readonly property Component surfaceFeedbackInformation: Component {
        Exports.SurfaceMaterial {
            surfaceRole: "n0.surface.feedback.information"
            definition: provider.surfaceDefinitions["n0.surface.feedback.information"]
            statePresentation: provider.statePresentations["n0.surface.feedback.information"] || ({})
            settings: provider.settings
        }
    }

    readonly property Component surfaceSelectionSelected: Component {
        Exports.SurfaceMaterial {
            surfaceRole: "n0.surface.selection.selected"
            definition: provider.surfaceDefinitions["n0.surface.selection.selected"]
            statePresentation: provider.statePresentations["n0.surface.selection.selected"] || ({})
            settings: provider.settings
        }
    }

    readonly property Component surfaceSelectionHighlighted: Component {
        Exports.SurfaceMaterial {
            surfaceRole: "n0.surface.selection.highlighted"
            definition: provider.surfaceDefinitions["n0.surface.selection.highlighted"]
            statePresentation: provider.statePresentations["n0.surface.selection.highlighted"] || ({})
            settings: provider.settings
        }
    }

    readonly property Component surfaceSelectionRange: Component {
        Exports.SurfaceMaterial {
            surfaceRole: "n0.surface.selection.range"
            definition: provider.surfaceDefinitions["n0.surface.selection.range"]
            statePresentation: provider.statePresentations["n0.surface.selection.range"] || ({})
            settings: provider.settings
        }
    }
}
