import QtQuick

import "./qml" as Exports

QtObject {
    id: provider

    property var settings: ({})
    // N0metry-owned global snapshot; this provider cannot persist or override it.
    property var globalContext: null

    function roleFields() {
        return [
            {
                name: "family",
                applyBehavior: "Live",
                type: "string",
                description: "Installed font family name or generic Qt font family."
            },
            {
                name: "pixelSize",
                applyBehavior: "Live",
                type: "real",
                description: "Baseline role size in N0metry logical units.",
                minimum: 1
            },
            {
                name: "weight",
                applyBehavior: "Live",
                type: "integer",
                description: "Qt font weight from 100 through 900.",
                minimum: 100,
                maximum: 900
            },
            {
                name: "lineHeight",
                applyBehavior: "Live",
                type: "real",
                description: "Proportional line-height factor.",
                minimum: 0.8,
                maximum: 3
            },
            {
                name: "letterSpacing",
                applyBehavior: "Live",
                type: "real",
                description: "Baseline letter-spacing adjustment."
            }
        ]
    }

    function roleDescriptors() {
        const names = ["display", "headline", "title", "title.small", "body", "body.strong", "label", "caption", "overline", "code"]
        return names.map(function (name) {
            return {
                name: name,
                applyBehavior: "Live",
                type: "object",
                description: "Provider-owned values for the " + name + " typography role.",
                properties: roleFields()
            }
        })
    }

    readonly property var settingsMetadata: ({
            schemaVersion: 1,
            properties: [
                {
                    name: "roles",
                    applyBehavior: "Live",
                    type: "object",
                    description: "N0ir baseline family, size, weight, line-height and tracking per semantic role.",
                    properties: roleDescriptors()
                }
            ]
        })

    readonly property var roles: settings.roles || ({})

    function scalePercent(key, minimum) {
        const value = globalContext ? globalContext[key] : undefined
        if (typeof value !== "number" || !Number.isFinite(value) || value < minimum || value > 200 || value % 5 !== 0)
            return 1
        return value / 100
    }

    function resolve(roleId) {
        const knownRole = Object.prototype.hasOwnProperty.call(roles, roleId)
        const base = knownRole ? roles[roleId] : roles.body
        if (!base)
            return {
                role: "body",
                family: "sans-serif",
                pixelSize: 16 * scalePercent("ui.scale", 75) * scalePercent("text.scale", 100),
                weight: Font.Normal,
                lineHeight: 1.4,
                letterSpacing: 0
            }
        const uiScale = scalePercent("ui.scale", 75)
        const textScale = scalePercent("text.scale", 100)
        return Object.freeze({
            role: knownRole ? roleId : "body",
            family: base.family || "sans-serif",
            pixelSize: base.pixelSize * uiScale * textScale,
            weight: base.weight,
            lineHeight: base.lineHeight,
            letterSpacing: base.letterSpacing * uiScale * textScale
        })
    }

    readonly property Component textStyle: Component {
        Exports.TextStyle {
            typographyProvider: provider
        }
    }
}
