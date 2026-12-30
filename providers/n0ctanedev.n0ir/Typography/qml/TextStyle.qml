import QtQuick
Text {
    property string role: "body"
    property var style: ({})
    font.family: style.family || "Noto Sans"
    font.pixelSize: style.pixelSize || 16
    font.weight: style.weight === undefined ? Font.Normal : style.weight
    font.letterSpacing: style.letterSpacing || 0
    lineHeight: style.lineHeight || 1.4
    wrapMode: Text.Wrap
}
