/home/runner/work/n0metry-ui/n0metry-ui/providers/n0ctanedev.n0ir/Geometry/Provider.qml
---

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
                    type: "string",
                    description: "Profile used by standalone Geometry.Shape instances.",
                    enumValues: ["rounded", "square"]
                },
                {
                    name: "profiles",
                    type: "object",
                    description: "Provider-owned named geometric profiles.",
                    properties: [
                        {
                            name: "rounded",
                            type: "object",
                            description: "N0ir rounded four-corner profile.",
                            properties: [
                                {
                                    "name": "cornerExtent",
                                    "type": "real",
                                    "description": "Provider-owned requested corner extent in nu.",
                                    "minimum": 0
                                },
                                {
                                    "name": "cornerPower",
                                    "type": "real",
                                    "description": "Provider-owned canonical cut-to-round profile parameter.",
                                    "minimum": 0,
                                    "maximum": 1
                                },
                                {
                                    "name": "cornerSmoothing",
                                    "type": "real",
                                    "description": "Provider-owned corner-join smoothing ratio.",
                                    "minimum": 0,
                                    "maximum": 0.25
                                },
                                {
                                    "name": "borderWidth",
                                    "type": "real",
                                    "description": "Provider-owned border-region width in nu.",
                                    "minimum": 0
                                },
                                {
                                    "name": "borderAlignment",
                                    "type": "string",
                                    "description": "Provider-owned border alignment.",
                                    "enumValues": ["inside", "center", "outside"]
                                }
                            ]
                        },
                        {
                            name: "square",
                            type: "object",
                            description: "Square-corner profile with no corner treatment.",
                            properties: [
                                {
                                    "name": "cornerExtent",
                                    "type": "real",
                                    "description": "Provider-owned requested corner extent in nu.",
                                    "minimum": 0
                                },
                                {
                                    "name": "cornerPower",
                                    "type": "real",
                                    "description": "Provider-owned canonical cut-to-round profile parameter.",
                                    "minimum": 0,
                                    "maximum": 1
                                },
                                {
                                    "name": "cornerSmoothing",
                                    "type": "real",
                                    "description": "Provider-owned corner-join smoothing ratio.",
                                    "minimum": 0,
                                    "maximum": 0.25
                                },
                                {
                                    "name": "borderWidth",
                                    "type": "real",
                                    "description": "Provider-owned border-region width in nu.",
                                    "minimum": 0
                                },
                                {
                                    "name": "borderAlignment",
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
                    type: "object",
                    description: "Mapping from canonical Surface roles to provider-local profile IDs.",
                    properties: [
                        {
                            "name": "n0.surface.background.canvas",
                            "type": "string",
                            "description": "Profile assigned to canonical n0.surface.background.canvas.",
                            "enumValues": ["rounded", "square"]
                        },
                        {
                            "name": "n0.surface.background.content",
                            "type": "string",
                            "description": "Profile assigned to canonical n0.surface.background.content.",
                            "enumValues": ["rounded", "square"]
                        },
                        {
                            "name": "n0.surface.background.panel",
                            "type": "string",
                            "description": "Profile assigned to canonical n0.surface.background.panel.",
                            "enumValues": ["rounded", "square"]
                        },
                        {
                            "name": "n0.surface.background.raised",
                            "type": "string",
                            "description": "Profile assigned to canonical n0.surface.background.raised.",
                            "enumValues": ["rounded", "square"]
                        },
                        {
                            "name": "n0.surface.background.sunken",
                            "type": "string",
                            "description": "Profile assigned to canonical n0.surface.background.sunken.",
                            "enumValues": ["rounded", "square"]
                        },
                        {
                            "name": "n0.surface.overlay.scrim",
                            "type": "string",
                            "description": "Profile assigned to canonical n0.surface.overlay.scrim.",
                            "enumValues": ["rounded", "square"]
                        },
                        {
                            "name": "n0.surface.overlay.modal",
                            "type": "string",
                            "description": "Profile assigned to canonical n0.surface.overlay.modal.",
                            "enumValues": ["rounded", "square"]
                        },
                        {
                            "name": "n0.surface.overlay.popover",
                            "type": "string",
                            "description": "Profile assigned to canonical n0.surface.overlay.popover.",
                            "enumValues": ["rounded", "square"]
                        },
                        {
                            "name": "n0.surface.overlay.tooltip",
                            "type": "string",
                            "description": "Profile assigned to canonical n0.surface.overlay.tooltip.",
                            "enumValues": ["rounded", "square"]
                        },
                        {
                            "name": "n0.surface.overlay.notification",
                            "type": "string",
                            "description": "Profile assigned to canonical n0.surface.overlay.notification.",
                            "enumValues": ["rounded", "square"]
                        },
                        {
                            "name": "n0.surface.interactive.primary",
                            "type": "string",
                            "description": "Profile assigned to canonical n0.surface.interactive.primary.",
                            "enumValues": ["rounded", "square"]
                        },
                        {
                            "name": "n0.surface.interactive.secondary",
                            "type": "string",
                            "description": "Profile assigned to canonical n0.surface.interactive.secondary.",
                            "enumValues": ["rounded", "square"]
                        },
                        {
                            "name": "n0.surface.interactive.quiet",
                            "type": "string",
                            "description": "Profile assigned to canonical n0.surface.interactive.quiet.",
                            "enumValues": ["rounded", "square"]
                        },
                        {
                            "name": "n0.surface.interactive.destructive",
                            "type": "string",
                            "description": "Profile assigned to canonical n0.surface.interactive.destructive.",
                            "enumValues": ["rounded", "square"]
                        },
                        {
                            "name": "n0.surface.frame.subtle",
                            "type": "string",
                            "description": "Profile assigned to canonical n0.surface.frame.subtle.",
                            "enumValues": ["rounded", "square"]
                        },
                        {
                            "name": "n0.surface.frame.default",
                            "type": "string",
                            "description": "Profile assigned to canonical n0.surface.frame.default.",
                            "enumValues": ["rounded", "square"]
                        },
                        {
                            "name": "n0.surface.frame.strong",
                            "type": "string",
                            "description": "Profile assigned to canonical n0.surface.frame.strong.",
                            "enumValues": ["rounded", "square"]
                        },
                        {
                            "name": "n0.surface.frame.focus",
                            "type": "string",
                            "description": "Profile assigned to canonical n0.surface.frame.focus.",
                            "enumValues": ["rounded", "square"]
                        },
                        {
                            "name": "n0.surface.feedback.success",
                            "type": "string",
                            "description": "Profile assigned to canonical n0.surface.feedback.success.",
                            "enumValues": ["rounded", "square"]
                        },
                        {
                            "name": "n0.surface.feedback.warning",
                            "type": "string",
                            "description": "Profile assigned to canonical n0.surface.feedback.warning.",
                            "enumValues": ["rounded", "square"]
                        },
                        {
                            "name": "n0.surface.feedback.danger",
                            "type": "string",
                            "description": "Profile assigned to canonical n0.surface.feedback.danger.",
                            "enumValues": ["rounded", "square"]
                        },
                        {
                            "name": "n0.surface.feedback.information",
                            "type": "string",
                            "description": "Profile assigned to canonical n0.surface.feedback.information.",
                            "enumValues": ["rounded", "square"]
                        },
                        {
                            "name": "n0.surface.selection.selected",
                            "type": "string",
                            "description": "Profile assigned to canonical n0.surface.selection.selected.",
                            "enumValues": ["rounded", "square"]
                        },
                        {
                            "name": "n0.surface.selection.highlighted",
                            "type": "string",
                            "description": "Profile assigned to canonical n0.surface.selection.highlighted.",
                            "enumValues": ["rounded", "square"]
                        },
                        {
                            "name": "n0.surface.selection.range",
                            "type": "string",
                            "description": "Profile assigned to canonical n0.surface.selection.range.",
                            "enumValues": ["rounded", "square"]
                        }
                    ]
                }
            ]
        })

}
