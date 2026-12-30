import QtQuick
import N0metry.Theme 1.0 as Theme

Text {
    id: root
    property string role: "body"
    readonly property var _style: Theme.Typography.role(role)
    font.family: _style.family
    font.pixelSize: _style.pixelSize
    font.weight: _style.weight
    font.letterSpacing: _style.letterSpacing
    lineHeight: _style.lineHeight
    wrapMode: Text.Wrap
}
