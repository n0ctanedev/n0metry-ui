import QtQuick

QtObject {
    id: provider

    property var settings: ({})
    // The host supplies the accessibility snapshot to this private root.
    property var accessibilityContext: null

    function durationDescriptors() {
        return ["instant", "micro", "standard", "emphasized", "long", "enter", "exit", "loop"].map(function (name) {
            return {
                name: name,
                applyBehavior: "Live",
                type: "real",
                description: "Provider duration for the " + name + " motion role, in milliseconds.",
                minimum: 0
            }
        })
    }

    function easingDescriptors() {
        return ["enter", "exit", "emphasized", "standard"].map(function (name) {
            return {
                name: name,
                applyBehavior: "Live",
                type: "string",
                description: "Provider easing function for " + name + " motion.",
                enumValues: ["linear", "inCubic", "inOutCubic", "outCubic", "inQuad", "inOutQuad", "outQuad"]
            }
        })
    }

    readonly property var settingsMetadata: ({
            schemaVersion: 1,
            properties: [
                {
                    name: "durations",
                    applyBehavior: "Live",
                    type: "object",
                    description: "N0ir motion-role durations.",
                    properties: durationDescriptors()
                },
                {
                    name: "easing",
                    applyBehavior: "Live",
                    type: "object",
                    description: "N0ir easing functions by motion role.",
                    properties: easingDescriptors()
                }
            ]
        })

    readonly property bool reducedMotion: !!(accessibilityContext && accessibilityContext.reducedMotion === true)

    function duration(role) {
        if (reducedMotion)
            return 0
        const durations = settings.durations || ({})
        const value = durations[role]
        return typeof value === "number" && Number.isFinite(value) && value >= 0 ? value : (typeof durations.standard === "number" ? durations.standard : 0)
    }

    function enabled() {
        return !reducedMotion
    }

    function easing(role) {
        if (reducedMotion)
            return Easing.Linear
        const names = settings.easing || ({})
        const easingName = names[role] || names.standard || "outQuad"
        switch (easingName) {
        case "linear":
            return Easing.Linear
        case "inCubic":
            return Easing.InCubic
        case "inOutCubic":
            return Easing.InOutCubic
        case "outCubic":
            return Easing.OutCubic
        case "inQuad":
            return Easing.InQuad
        case "inOutQuad":
            return Easing.InOutQuad
        case "outQuad":
            return Easing.OutQuad
        default:
            return Easing.OutQuad
        }
    }
}
