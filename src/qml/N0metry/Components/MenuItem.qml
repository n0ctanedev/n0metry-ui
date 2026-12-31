import QtQuick
import QtQuick.Controls as Controls
import N0metryPrivate.Components 1.0 as Private
import N0metry.Theme 1.0 as Theme

Controls.MenuItem {
    id: root

    property string shortcut: ""

    activeFocusOnTab: true

    Private.ComponentSfx {
        id: sfx
        controlKind: "menuItem"
    }

    QtObject {
        id: internal

        property bool userChange: false
        property string inputSource: "unknown"
    }

    background: Item {
        Private.SurfaceRegion {
            anchors.fill: parent
            surfaceRole: "n0.surface.interactive.quiet"
            stateContext: ({
                enabled: root.enabled,
                hovered: root.hovered,
                pressed: root.pressed,
                highlighted: root.highlighted
            })
        }

        Private.SurfaceRegion {
            anchors.fill: parent
            visible: root.hovered || root.highlighted
            surfaceRole: "n0.surface.selection.highlighted"
            stateContext: ({
                hovered: root.hovered,
                highlighted: root.highlighted,
                disabled: !root.enabled
            })
        }
    }

    contentItem: Row {
        spacing: root.shortcut.length > 0 ? 16 : 0

        Text {
            width: Math.max(0, parent.width - (shortcutLabel.visible ? shortcutLabel.implicitWidth + parent.spacing : 0))
            text: root.text
            color: Theme.Palette.tokens["n0.color.text.primary"].tint1
            font.family: Theme.Typography.role("body").family
            font.pixelSize: Theme.Typography.role("body").pixelSize
            font.weight: Theme.Typography.role("body").weight
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        Text {
            id: shortcutLabel
            visible: root.shortcut.length > 0
            text: root.shortcut
            color: Theme.Palette.tokens["n0.color.text.secondary"].tint1
            font.family: Theme.Typography.role("caption").family
            font.pixelSize: Theme.Typography.role("caption").pixelSize
            verticalAlignment: Text.AlignVCenter
        }
    }

    Shortcut {
        sequence: root.shortcut
        enabled: root.shortcut.length > 0 && root.enabled
        onActivated: root.click()
    }

    Shortcut {
        sequence: root.shortcut
        enabled: root.shortcut.length > 0 && root.enabled
        onActivated: {
            internal.userChange = true
            internal.inputSource = "keyboard"
            root.click()
        }
    }

    Accessible.role: Accessible.MenuItem
    Accessible.name: text
    Accessible.description: shortcut

    onHoveredChanged: {
        sfx.dispatch(hovered ? "control.hover.enter" : "control.hover.leave", {
            inputSource: "pointer",
            pointerDevice: "unknown",
            pointerType: "unknown"
        })
    }

    onHighlightedChanged: {
        sfx.dispatch(highlighted ? "control.focus.enter" : "control.focus.leave", {
            inputSource: hovered ? "pointer" : "keyboard",
            keyboardKind: "unknown"
        })
    }

    onPressedChanged: {
        if (pressed) {
            internal.userChange = true
            internal.inputSource = "pointer"
        } else {
            resetInteraction.start()
        }
    }

    Keys.onPressed: function(event) {
        if (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            internal.userChange = true
            internal.inputSource = "keyboard"
        }
    }

    onToggled: {
        if (internal.userChange && checkable) {
            sfx.dispatch(checked ? "menuItem.check" : "menuItem.uncheck", {
                inputSource: internal.inputSource,
                stateTransition: checked ? "uncheckedToChecked" : "checkedToUnchecked"
            })
        }
    }

    onTriggered: {
        if (enabled) {
            sfx.dispatch("menuItem.activate", {
                inputSource: internal.inputSource === "unknown" ? "keyboard" : internal.inputSource
            })
        }
        resetInteraction.start()
    }

    Timer {
        id: resetInteraction
        interval: 0
        onTriggered: {
            internal.userChange = false
            internal.inputSource = "unknown"
        }
    }

    Private.FocusIndicator {
        anchors.fill: parent
        focusVisible: root.highlighted && !root.hovered
    }
}
