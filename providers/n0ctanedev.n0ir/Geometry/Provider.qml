pragma ComponentBehavior: Bound
import QtQuick

import "./qml" as Exports

QtObject {
    id: provider

    // Set only by the trusted host after validating the provider settings.
    property var settings: ({})

    readonly property Component standardShape: Component {
        Exports.StandardShape {
            settings: provider.settings
        }
    }

    // Private role-aware capability used by N0metry Components, not app code.
    readonly property Component surfaceShape: Component {
        Exports.StandardShape {
            settings: provider.settings
        }
    }

    // Recursive schema only. Actual installed values live in defaults.json.
    readonly property var settingsMetadata: ({
            schemaVersion: 1,
            properties: [
                {
                    name: "defaultProfile",
                    applyBehavior: "Live",
                    type: "string",
                    description: "Profile used by standalone Geometry.Shape instances.",
                    enumValues: ["rounded", "square"]
                },
                {
                    name: "profiles",
                    applyBehavior: "Live",
                    type: "object",
                    description: "Provider-owned named geometric profiles.",
                    properties: [
                        {
                            name: "rounded",
                            applyBehavior: "Live",
                            type: "object",
                            description: "N0ir rounded four-corner profile.",
                            properties: [
                                {
                                    "name": "cornerExtent",
                                    applyBehavior: "Live",
                                    "type": "real",
                                    "description": "Provider-owned requested corner extent in nu.",
                                    "minimum": 0
                                },
                                {
                                    "name": "cornerPower",
                                    applyBehavior: "Live",
                                    "type": "real",
                                    "description": "Provider-owned canonical cut-to-round profile parameter.",
                                    "minimum": 0,
                                    "maximum": 1
                                },
                                {
                                    "name": "cornerSmoothing",
                                    applyBehavior: "Live",
                                    "type": "real",
                                    "description": "Provider-owned corner-join smoothing ratio.",
                                    "minimum": 0,
                                    "maximum": 0.25
                                },
                                {
                                    "name": "borderWidth",
                                    applyBehavior: "Live",
                                    "type": "real",
                                    "description": "Provider-owned border-region width in nu.",
                                    "minimum": 0
                                },
                                {
                                    "name": "borderAlignment",
                                    applyBehavior: "Live",
                                    "type": "string",
                                    "description": "Provider-owned border alignment.",
                                    "enumValues": ["inside", "center", "outside"]
                                }
                            ]
                        },
                        {
                            name: "square",
                            applyBehavior: "Live",
                            type: "object",
                            description: "Square-corner profile with no corner treatment.",
                            properties: [
                                {
                                    "name": "cornerExtent",
                                    applyBehavior: "Live",
                                    "type": "real",
                                    "description": "Provider-owned requested corner extent in nu.",
                                    "minimum": 0
                                },
                                {
                                    "name": "cornerPower",
                                    applyBehavior: "Live",
                                    "type": "real",
                                    "description": "Provider-owned canonical cut-to-round profile parameter.",
                                    "minimum": 0,
                                    "maximum": 1
                                },
                                {
                                    "name": "cornerSmoothing",
                                    applyBehavior: "Live",
                                    "type": "real",
                                    "description": "Provider-owned corner-join smoothing ratio.",
                                    "minimum": 0,
                                    "maximum": 0.25
                                },
                                {
                                    "name": "borderWidth",
                                    applyBehavior: "Live",
                                    "type": "real",
                                    "description": "Provider-owned border-region width in nu.",
                                    "minimum": 0
                                },
                                {
                                    "name": "borderAlignment",
                                    applyBehavior: "Live",
                                    "type": "string",
                                    "description": "Provider-owned border alignment.",
                                    "enumValues": ["inside", "center", "outside"]
                                }
                            ]
                        }
                    ]
                },
                {
                    name: "surfaceProfiles",
                    applyBehavior: "Live",
                    type: "object",
                    description: "Mapping from canonical Surface roles to provider-local profile IDs.",
                    properties: [
                        {
                            "name": "n0.surface.background.canvas",
                            applyBehavior: "Live",
                            "type": "string",
                            "description": "Profile assigned to canonical n0.surface.background.canvas.",
                            "enumValues": ["rounded", "square"]
                        },
                        {
                            "name": "n0.surface.background.content",
                            applyBehavior: "Live",
                            "type": "string",
                            "description": "Profile assigned to canonical n0.surface.background.content.",
                            "enumValues": ["rounded", "square"]
                        },
                        {
                            "name": "n0.surface.background.panel",
                            applyBehavior: "Live",
                            "type": "string",
                            "description": "Profile assigned to canonical n0.surface.background.panel.",
                            "enumValues": ["rounded", "square"]
                        },
                        {
                            "name": "n0.surface.background.raised",
                            applyBehavior: "Live",
                            "type": "string",
                            "description": "Profile assigned to canonical n0.surface.background.raised.",
                            "enumValues": ["rounded", "square"]
                        },
                        {
                            "name": "n0.surface.background.sunken",
                            applyBehavior: "Live",
                            "type": "string",
                            "description": "Profile assigned to canonical n0.surface.background.sunken.",
                            "enumValues": ["rounded", "square"]
                        },
                        {
                            "name": "n0.surface.overlay.scrim",
                            applyBehavior: "Live",
                            "type": "string",
                            "description": "Profile assigned to canonical n0.surface.overlay.scrim.",
                            "enumValues": ["rounded", "square"]
                        },
                        {
                            "name": "n0.surface.overlay.modal",
                            applyBehavior: "Live",
                            "type": "string",
                            "description": "Profile assigned to canonical n0.surface.overlay.modal.",
                            "enumValues": ["rounded", "square"]
                        },
                        {
                            "name": "n0.surface.overlay.popover",
                            applyBehavior: "Live",
                            "type": "string",
                            "description": "Profile assigned to canonical n0.surface.overlay.popover.",
                            "enumValues": ["rounded", "square"]
                        },
                        {
                            "name": "n0.surface.overlay.tooltip",
                            applyBehavior: "Live",
                            "type": "string",
                            "description": "Profile assigned to canonical n0.surface.overlay.tooltip.",
                            "enumValues": ["rounded", "square"]
                        },
                        {
                            "name": "n0.surface.overlay.notification",
                            applyBehavior: "Live",
                            "type": "string",
                            "description": "Profile assigned to canonical n0.surface.overlay.notification.",
                            "enumValues": ["rounded", "square"]
                        },
                        {
                            "name": "n0.surface.interactive.primary",
                            applyBehavior: "Live",
                            "type": "string",
                            "description": "Profile assigned to canonical n0.surface.interactive.primary.",
                            "enumValues": ["rounded", "square"]
                        },
                        {
                            "name": "n0.surface.interactive.secondary",
                            applyBehavior: "Live",
                            "type": "string",
                            "description": "Profile assigned to canonical n0.surface.interactive.secondary.",
                            "enumValues": ["rounded", "square"]
                        },
                        {
                            "name": "n0.surface.interactive.quiet",
                            applyBehavior: "Live",
                            "type": "string",
                            "description": "Profile assigned to canonical n0.surface.interactive.quiet.",
                            "enumValues": ["rounded", "square"]
                        },
                        {
                            "name": "n0.surface.interactive.destructive",
                            applyBehavior: "Live",
                            "type": "string",
                            "description": "Profile assigned to canonical n0.surface.interactive.destructive.",
                            "enumValues": ["rounded", "square"]
                        },
                        {
                            "name": "n0.surface.frame.subtle",
                            applyBehavior: "Live",
                            "type": "string",
                            "description": "Profile assigned to canonical n0.surface.frame.subtle.",
                            "enumValues": ["rounded", "square"]
                        },
                        {
                            "name": "n0.surface.frame.default",
                            applyBehavior: "Live",
                            "type": "string",
                            "description": "Profile assigned to canonical n0.surface.frame.default.",
                            "enumValues": ["rounded", "square"]
                        },
                        {
                            "name": "n0.surface.frame.strong",
                            applyBehavior: "Live",
                            "type": "string",
                            "description": "Profile assigned to canonical n0.surface.frame.strong.",
                            "enumValues": ["rounded", "square"]
                        },
                        {
                            "name": "n0.surface.frame.focus",
                            applyBehavior: "Live",
                            "type": "string",
                            "description": "Profile assigned to canonical n0.surface.frame.focus.",
                            "enumValues": ["rounded", "square"]
                        },
                        {
                            "name": "n0.surface.feedback.success",
                            applyBehavior: "Live",
                            "type": "string",
                            "description": "Profile assigned to canonical n0.surface.feedback.success.",
                            "enumValues": ["rounded", "square"]
                        },
                        {
                            "name": "n0.surface.feedback.warning",
                            applyBehavior: "Live",
                            "type": "string",
                            "description": "Profile assigned to canonical n0.surface.feedback.warning.",
                            "enumValues": ["rounded", "square"]
                        },
                        {
                            "name": "n0.surface.feedback.danger",
                            applyBehavior: "Live",
                            "type": "string",
                            "description": "Profile assigned to canonical n0.surface.feedback.danger.",
                            "enumValues": ["rounded", "square"]
                        },
                        {
                            "name": "n0.surface.feedback.information",
                            applyBehavior: "Live",
                            "type": "string",
                            "description": "Profile assigned to canonical n0.surface.feedback.information.",
                            "enumValues": ["rounded", "square"]
                        },
                        {
                            "name": "n0.surface.selection.selected",
                            applyBehavior: "Live",
                            "type": "string",
                            "description": "Profile assigned to canonical n0.surface.selection.selected.",
                            "enumValues": ["rounded", "square"]
                        },
                        {
                            "name": "n0.surface.selection.highlighted",
                            applyBehavior: "Live",
                            "type": "string",
                            "description": "Profile assigned to canonical n0.surface.selection.highlighted.",
                            "enumValues": ["rounded", "square"]
                        },
                        {
                            "name": "n0.surface.selection.range",
                            applyBehavior: "Live",
                            "type": "string",
                            "description": "Profile assigned to canonical n0.surface.selection.range.",
                            "enumValues": ["rounded", "square"]
                        }
                    ]
                }
            ]
        })
}
