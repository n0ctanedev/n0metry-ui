import QtQuick
import QtQuick.Controls as Controls
import N0metryPrivate.Components 1.0 as Private
import N0metry.Theme 1.0 as Theme

FocusScope {
    id: root

    property string text: ""
    property alias checked: control.checked
    property var group: null

    readonly property bool focusVisible: control.activeFocus
        && (control.visualFocus || control.focusReason === Qt.OtherFocusReason
            || internal.accessibilityFocusActive)

    signal toggled(bool checked)

    implicitWidth: control.implicitWidth
    implicitHeight: control.implicitHeight
    activeFocusOnTab: true

    Accessible.role: Accessible.RadioButton
    Accessible.name: text
    Accessible.checkable: true
    Accessible.checked: checked
    Accessible.focusable: enabled
    Accessible.focused: activeFocus
    Accessible.onPressAction: internal.activateFromAccessibility()
    Accessible.onToggleAction: internal.activateFromAccessibility()

    QtObject {
        id: internal
        readonly property var labelStyle: Theme.Typography.role("body")
        property var activeContext: ({
                inputSource: "unknown"
            })
        property bool interactionActive: false
        property bool accessibilityFocusActive: false
        function activateFromAccessibility() {
            if (!root.enabled)
                return
            activeContext = {
                inputSource: "accessibility",
                keyboardKind: "accessibility"
            }
            interactionActive = true
            accessibilityFocusActive = true
            control.forceActiveFocus(Qt.OtherFocusReason)
            Private.RadioGroupContext.set(root.group, activeContext)
            control.click()
            groupContextReset.start()
            resetInteractionTimer.start()
        }
    }

    Private.ComponentSfx {
        id: sfx
        controlKind: "radioButton"
    }

    Controls.RadioButton {
        id: control

        anchors.fill: parent
        focus: true
        text: root.text
        enabled: root.enabled
        Controls.ButtonGroup.group: root.group

        background: Item {
            visible: false
        }

        indicator: Item {
            objectName: "n0metry-radioButton-indicator"
            implicitWidth: Private.DimensionScale.resolve(18, true)
            implicitHeight: Private.DimensionScale.resolve(18, true)
            x: control.mirrored ? control.width - width - control.rightPadding : control.leftPadding
            y: (control.height - height) / 2

            Private.SurfaceRegion {
                objectName: "n0metry-radioButton-surface"
                anchors.fill: parent
                surfaceRole: "n0.surface.interactive.quiet"
                stateContext: ({
                        checked: control.checked,
                        hovered: control.hovered,
                        pressed: pointerArea.pressed || control.pressed,
                        disabled: !control.enabled
                    })
            }

            Private.SurfaceRegion {
                objectName: "n0metry-radioButton-selected-marker"
                anchors.centerIn: parent
                width: Private.DimensionScale.resolve(8, true)
                height: Private.DimensionScale.resolve(8, true)
                visible: control.checked
                surfaceRole: "n0.surface.selection.selected"
                stateContext: ({
                        selected: control.checked
                    })
            }
        }

        contentItem: Text {
            text: root.text
            font.family: internal.labelStyle.family
            font.pixelSize: internal.labelStyle.pixelSize
            font.weight: internal.labelStyle.weight
            color: Theme.Palette.tokens["n0.color.text.primary"].tint1
            verticalAlignment: Text.AlignVCenter
            leftPadding: control.indicator.width + control.spacing
            elide: Text.ElideRight
        }

        Keys.priority: Keys.BeforeItem
        Keys.onPressed: function (event) {
            internal.accessibilityFocusActive = false
            if (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                internal.activeContext = {
                    inputSource: "keyboard",
                    keyboardKind: "unknown",
                    keyClass: "confirm",
                    keyIdentity: event.key === Qt.Key_Space ? "space" : event.key === Qt.Key_Return ? "return" : "enter",
                    isAutoRepeat: event.isAutoRepeat === true
                }
            }
        }

        onPressed: {
            if (internal.activeContext.inputSource === "pointer")
                return
            internal.interactionActive = true
            Private.RadioGroupContext.set(root.group, internal.activeContext)
            sfx.dispatch("control.press.begin", internal.activeContext)
        }
        onReleased: {
            if (internal.activeContext.inputSource === "pointer")
                return
            sfx.dispatch("control.press.end", internal.activeContext)
            resetInteractionTimer.start()
            groupContextReset.start()
        }
        onCanceled: {
            sfx.dispatch("control.press.cancel", internal.activeContext)
            internal.interactionActive = false
            internal.activeContext = ({
                    inputSource: "unknown"
                })
            Private.RadioGroupContext.clear(root.group)
            resetInteractionTimer.stop()
        }
        onCheckedChanged: {
            root.toggled(control.checked)
            if (control.checked && internal.interactionActive) {
                sfx.dispatch("control.select", Object.assign({}, internal.activeContext, {
                    stateTransition: "inactiveToActive"
                }))
            } else if (!control.checked && root.group) {
                const groupContext = Private.RadioGroupContext.take(root.group)
                if (groupContext)
                    sfx.dispatch("control.deselect", Object.assign({}, groupContext, {
                        stateTransition: "activeToInactive"
                    }))
            }
        }
        MouseArea {
            id: pointerArea
            objectName: "n0metry-radioButton-pointer-area"

            anchors.fill: parent
            z: 10
            enabled: control.enabled
            hoverEnabled: true
            acceptedButtons: Qt.LeftButton

            onPressed: {
                internal.accessibilityFocusActive = false
                internal.activeContext = {
                    inputSource: "pointer",
                    pointerDevice: "unknown",
                    pointerType: "unknown",
                    pointerButton: "primary",
                    gesture: "tap"
                }
                internal.interactionActive = true
                Private.RadioGroupContext.set(root.group, internal.activeContext)
                sfx.dispatch("control.press.begin", internal.activeContext)
            }

            onReleased: {
                sfx.dispatch("control.press.end", internal.activeContext)
                resetInteractionTimer.start()
            }

            onCanceled: {
                if (internal.interactionActive)
                    sfx.dispatch("control.press.cancel", internal.activeContext)
                internal.interactionActive = false
                internal.activeContext = ({
                        inputSource: "unknown"
                    })
                resetInteractionTimer.stop()
                Private.RadioGroupContext.clear(root.group)
            }

            onClicked: {
                control.forceActiveFocus()
                control.click()
                groupContextReset.start()
            }
        }
    }

    HoverHandler {
        onHoveredChanged: {
            sfx.dispatch(hovered ? "control.hover.enter" : "control.hover.leave", {
                inputSource: "pointer",
                pointerDevice: "unknown",
                pointerType: "unknown"
            })
        }
    }

    Timer {
        id: resetInteractionTimer
        interval: 0
        onTriggered: {
            internal.interactionActive = false
            internal.activeContext = ({
                    inputSource: "unknown"
                })
        }
    }

    Timer {
        id: groupContextReset
        interval: 0
        onTriggered: Private.RadioGroupContext.clear(root.group)
    }

    Private.FocusIndicator {
        anchors.fill: parent
        z: 2
        focusVisible: root.focusVisible
    }

    onActiveFocusChanged: {
        if (!activeFocus)
            internal.accessibilityFocusActive = false
        sfx.dispatch(activeFocus ? "control.focus.enter" : "control.focus.leave", {
        inputSource: "unknown",
        keyboardKind: "unknown"
        })
    }
}
