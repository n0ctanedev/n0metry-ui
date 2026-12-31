import QtQuick

Text {
    property string role: "body"
    property var style: ({})

    font.family: style.family || "sans-serif"
    font.pixelSize: Math.max(1, Number(style.pixelSize || 16))
    font.weight: style.weight === undefined ? Font.Normal : style.weight
    font.letterSpacing: Number(style.letterSpacing || 0)
    lineHeightMode: Text.ProportionalHeight
    lineHeight: Number(style.lineHeight || 1.4)
    wrapMode: Text.Wrap
}
