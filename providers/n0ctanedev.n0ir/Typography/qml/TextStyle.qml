import QtQuick

Text {
    id: root

    property var typographyProvider: null
    property string role: "body"

    readonly property var resolvedStyle: typographyProvider
        ? typographyProvider.resolve(role)
        : ({
              family: "sans-serif",
              pixelSize: 16,
              weight: Font.Normal,
              lineHeight: 1.4,
              letterSpacing: 0
          })

    font.family: resolvedStyle.family
    font.pixelSize: Math.max(1, Number(resolvedStyle.pixelSize || 16))
    font.weight: resolvedStyle.weight === undefined ? Font.Normal : resolvedStyle.weight
    font.letterSpacing: Number(resolvedStyle.letterSpacing || 0)
    lineHeightMode: Text.ProportionalHeight
    lineHeight: Number(resolvedStyle.lineHeight || 1.4)
    wrapMode: Text.Wrap
}
