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

    contentItem: Item {
        id: itemContent

        implicitWidth: itemLabel.implicitWidth + (shortcutLabel.visible ? contentRow.spacing + shortcutLabel.implicitWidth : 0)
        implicitHeight: Math.max(itemLabel.implicitHeight, shortcutLabel.visible ? shortcutLabel.implicitHeight : 0)

        Row {
            id: contentRow
            objectName: "n0metry-menu-item-content-row"

            anchors.fill: parent
            spacing: root.shortcut.length > 0 ? Private.DimensionScale.resolve(16, true) : 0

            Text {
                id: itemLabel

                width: itemContent.width > 0 ? Math.max(0, itemContent.width - (shortcutLabel.visible ? shortcutLabel.implicitWidth + contentRow.spacing : 0)) : implicitWidth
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
    }

    Accessible.role: Accessible.MenuItem
    Accessible.name: text
    Accessible.description: shortcut
    Accessible.checkable: checkable
    Accessible.checked: checked
    Accessible.focusable: enabled
    Accessible.focused: activeFocus

    onHoveredChanged: {
        sfx.dispatch(hovered ? "control.hover.enter" : "control.hover.leave", {
            inputSource: "pointer",
            pointerDevice: "unknown",
            pointerType: "unknown"
        })
    }

    onHighlightedChanged: {
        if (hovered) {
            sfx.dispatch(highlighted ? "control.focus.enter" : "control.focus.leave", {
                inputSource: "pointer"
            })
        } else {
            sfx.dispatch(highlighted ? "control.focus.enter" : "control.focus.leave", {
                inputSource: "keyboard",
                keyboardKind: "unknown"
            })
        }
    }

    onPressedChanged: {
        if (pressed) {
            internal.userChange = true
            internal.inputSource = "pointer"
        } else {
            resetInteraction.start()
        }
    }

    Keys.onPressed: function (event) {
        if (event.key === Qt.Key_Escape) {
            const owningMenu = root.menu
            if (owningMenu) {
                owningMenu.close()
                event.accepted = true
            }
            return
        }

        if (event.key === Qt.Key_Home || event.key === Qt.Key_End) {
            const owningMenu = root.menu
            if (owningMenu && owningMenu.count > 0) {
                const targetIndex = event.key === Qt.Key_Home ? 0 : owningMenu.count - 1
                owningMenu.currentIndex = targetIndex
                const targetItem = owningMenu.itemAt(targetIndex)
                if (targetItem)
                    targetItem.forceActiveFocus()
                event.accepted = true
            }
            return
        }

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
