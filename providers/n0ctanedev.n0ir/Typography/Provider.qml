import QtQuick
import "./qml" as Exports

QtObject {
    id: provider
    property var globalSettings: ({ "ui.scale": 100, "text.scale": 100 })
    readonly property var roles: ({
        "display": { family: "Noto Sans", pixelSize: 40, weight: Font.DemiBold, lineHeight: 1.08, letterSpacing: -0.6 },
        "headline": { family: "Noto Sans", pixelSize: 30, weight: Font.DemiBold, lineHeight: 1.12, letterSpacing: -0.35 },
        "title": { family: "Noto Sans", pixelSize: 24, weight: Font.DemiBold, lineHeight: 1.18, letterSpacing: -0.2 },
        "title.small": { family: "Noto Sans", pixelSize: 20, weight: Font.Medium, lineHeight: 1.22, letterSpacing: -0.1 },
        "body": { family: "Noto Sans", pixelSize: 16, weight: Font.Normal, lineHeight: 1.45, letterSpacing: 0 },
        "body.strong": { family: "Noto Sans", pixelSize: 16, weight: Font.DemiBold, lineHeight: 1.4, letterSpacing: 0 },
        "label": { family: "Noto Sans", pixelSize: 14, weight: Font.Medium, lineHeight: 1.25, letterSpacing: 0.05 },
        "caption": { family: "Noto Sans", pixelSize: 12, weight: Font.Normal, lineHeight: 1.3, letterSpacing: 0.1 },
        "overline": { family: "Noto Sans", pixelSize: 11, weight: Font.DemiBold, lineHeight: 1.2, letterSpacing: 0.8 },
        "code": { family: "monospace", pixelSize: 14, weight: Font.Normal, lineHeight: 1.35, letterSpacing: 0 }
    })
    function resolve(roleId) {
        const base = roles[roleId] || roles.body
        const uiScale = Number(globalSettings["ui.scale"] === undefined ? 100 : globalSettings["ui.scale"]) / 100
        const textScale = Number(globalSettings["text.scale"] === undefined ? 100 : globalSettings["text.scale"]) / 100
        return Object.freeze({
            role: roles[roleId] ? roleId : "body",
            family: base.family,
            pixelSize: base.pixelSize * uiScale * textScale,
            weight: base.weight,
            lineHeight: base.lineHeight,
            letterSpacing: base.letterSpacing * uiScale * textScale
        })
    }
    readonly property var settingsMetadata: ({ schemaVersion: 1, properties: [] })
    readonly property Component textStyle: Component { Exports.TextStyle {} }
}
