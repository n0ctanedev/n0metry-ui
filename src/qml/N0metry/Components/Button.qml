import QtQuick
import QtQuick.Controls as Controls
import N0metryPrivate.Components 1.0 as Private
import N0metry.Theme 1.0 as Theme

FocusScope {
    id: root

    property string text: ""
    property bool checkable: false
    property bool checked: false
    property bool busy: false

    readonly property bool focusVisible: control.activeFocus && (control.visualFocus || control.focusReason === Qt.OtherFocusReason || internal.accessibilityFocusActive)

    signal clicked
    signal toggled(bool checked)
    signal pressed
    signal released

    implicitWidth: control.implicitWidth
    implicitHeight: control.implicitHeight
    activeFocusOnTab: true

    Accessible.role: Accessible.Button
    Accessible.name: text
    Accessible.description: busy ? "Busy" : ""
    Accessible.focusable: enabled && !busy
    Accessible.focused: activeFocus
    Accessible.checkable: checkable
    Accessible.checked: checked
    Accessible.onPressAction: internal.activateFromAccessibility()

    QtObject {
        id: internal

        property var activeContext: ({
                inputSource: "unknown"
            })
        property var hoverContext: ({
                inputSource: "pointer",
                pointerDevice: "unknown",
                pointerType: "unknown"
            })
        property var pendingMultipleContext: ({})
        property bool interactionActive: false
        property bool accessibilityFocusActive: false
        property int pendingMultipleTapCount: 0
        readonly property var labelStyle: Theme.Typography.role("label")
        readonly property color labelColor: Theme.Palette.tokens["n0.color.text.primary"] ? Theme.Palette.tokens["n0.color.text.primary"].tint1 : "black"

        function pointerDeviceName(eventPoint) {
            if (!eventPoint || !eventPoint.device)
                return "unknown"
            switch (eventPoint.device.deviceType) {
            case PointerDevice.Mouse:
                return "mouse"
            case PointerDevice.TouchPad:
                return "touchpad"
            case PointerDevice.TouchScreen:
                return "touchscreen"
            case PointerDevice.Stylus:
                return "stylus"
            case PointerDevice.Airbrush:
                return "airbrush"
            case PointerDevice.Puck:
                return "puck"
            default:
                return "unknown"
            }
        }

        function pointerTypeName(eventPoint) {
            if (!eventPoint || !eventPoint.device)
                return "unknown"
            switch (eventPoint.device.pointerType) {
            case PointerDevice.Generic:
                return "generic"
            case PointerDevice.Finger:
                return "finger"
            case PointerDevice.Pen:
                return "pen"
            case PointerDevice.Eraser:
                return "eraser"
            case PointerDevice.Cursor:
                return "cursor"
            default:
                return "unknown"
            }
        }

        function pointerButtonName(button) {
            switch (button) {
            case Qt.LeftButton:
                return "primary"
            case Qt.RightButton:
                return "secondary"
            case Qt.MiddleButton:
                return "middle"
            case Qt.BackButton:
                return "back"
            case Qt.ForwardButton:
                return "forward"
            case Qt.NoButton:
                return "none"
            default:
                return "other"
            }
        }

        function pointerContext(eventPoint, button, gesture) {
            return {
                inputSource: "pointer",
                pointerDevice: pointerDeviceName(eventPoint),
                pointerType: pointerTypeName(eventPoint),
                pointerButton: pointerButtonName(button),
                gesture: gesture || "tap"
            }
        }

        function activateFromAccessibility() {
            if (!root.enabled || root.busy)
                return
            activeContext = {
                inputSource: "accessibility",
                keyboardKind: "accessibility",
                keyClass: "confirm",
                keyIdentity: "other"
            }
            interactionActive = true
            accessibilityFocusActive = true
            control.forceActiveFocus(Qt.OtherFocusReason)
            control.click()
            resetInteractionTimer.start()
        }
    }

    Private.ComponentSfx {
        id: sfx
        controlKind: "button"
    }

    Private.SurfaceRegion {
        id: actionSurface
        objectName: "n0metry-button-action-surface"

        anchors.fill: parent
        z: 0
        surfaceRole: "n0.surface.interactive.primary"
        stateContext: ({
                hovered: hoverHandler.hovered,
                pressed: pointerArea.pressed || control.down,
                disabled: !control.enabled
            })
    }

    Controls.Button {
        id: control

        anchors.fill: parent
        focus: true
        text: root.text
        checkable: root.checkable
        checked: root.checkable && root.checked
        enabled: root.enabled && !root.busy
        autoRepeat: false

        background: Item {
            visible: false
        }

        contentItem: Text {
            text: root.text
            color: internal.labelColor
            font.family: internal.labelStyle.family
            font.pixelSize: internal.labelStyle.pixelSize
            font.weight: internal.labelStyle.weight
            font.letterSpacing: internal.labelStyle.letterSpacing
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            opacity: control.enabled ? 1 : 0.65
        }

        Accessible.ignored: true

        Keys.priority: Keys.BeforeItem
        Keys.onPressed: function (event) {
            internal.accessibilityFocusActive = false
            if (event.isAutoRepeat) {
                // A repeated key-down must not reach Controls.Button as a new
                // semantic press. The original key release still closes the
                // one active interaction normally.
                event.accepted = true
                return
            }
            if (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                internal.activeContext = {
                    inputSource: "keyboard",
                    keyboardKind: "unknown",
                    keyClass: "confirm",
                    keyIdentity: event.key === Qt.Key_Space ? "space" : event.key === Qt.Key_Return ? "return" : "enter",
                    isAutoRepeat: false
                }
            }
        }

        onPressed: {
            if (internal.activeContext.inputSource === "pointer" || internal.interactionActive)
                return
            if (internal.activeContext.inputSource === "unknown") {
                internal.activeContext = {
                    inputSource: "unknown"
                }
            }
            internal.interactionActive = true
            sfx.dispatch("control.press.begin", internal.activeContext)
            root.pressed()
        }

        onReleased: {
            if (internal.activeContext.inputSource === "pointer")
                return
            sfx.dispatch("control.press.end", internal.activeContext)
            root.released()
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
        }

        onClicked: {
            sfx.dispatch("control.activate", internal.activeContext)
            root.clicked()
            internal.interactionActive = false
            internal.activeContext = ({
                    inputSource: "unknown"
                })
            resetInteractionTimer.stop()
        }

        onToggled: {
            const nextChecked = control.checked
            root.checked = nextChecked
            root.toggled(nextChecked)
            if (root.checkable && internal.interactionActive) {
                const context = Object.assign({}, internal.activeContext, {
                    stateTransition: nextChecked ? "uncheckedToChecked" : "checkedToUnchecked"
                })
                sfx.dispatch(nextChecked ? "control.toggle.activate" : "control.toggle.deactivate", context)
            }
        }
        MouseArea {
            id: pointerArea
            objectName: "n0metry-button-pointer-area"

            anchors.fill: parent
            z: 10
            enabled: control.enabled
            hoverEnabled: true
            acceptedButtons: Qt.LeftButton | Qt.RightButton

            onPressed: function (mouse) {
                internal.accessibilityFocusActive = false
                const context = internal.pointerContext(mouse, mouse.button, "tap")
                internal.activeContext = context
                internal.interactionActive = true
                sfx.dispatch("control.press.begin", context)
                root.pressed()
            }

            onReleased: {
                sfx.dispatch("control.press.end", internal.activeContext)
                root.released()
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
            }

            onClicked: function (mouse) {
                const context = internal.pointerContext(mouse, mouse.button, "tap")
                internal.activeContext = context
                if (mouse.button === Qt.RightButton) {
                    sfx.dispatch("control.click.context", context)
                    return
                }

                control.forceActiveFocus()
                control.click()
                internal.pendingMultipleTapCount += 1
                internal.pendingMultipleContext = context
                multipleTapTimer.restart()
            }

            onDoubleClicked: function (mouse) {
                if (mouse.button !== Qt.LeftButton)
                    return
                const context = internal.pointerContext(mouse, mouse.button, "doubleTap")
                context.tapCount = "2"
                multipleTapTimer.stop()
                internal.pendingMultipleTapCount = 2
                internal.pendingMultipleContext = context
                internal.activeContext = context
                control.forceActiveFocus()
                control.click()
                sfx.dispatch("control.click.double", context)
                multipleTapTimer.restart()
            }

            onPressAndHold: function (mouse) {
                sfx.dispatch("control.press.hold", internal.pointerContext(mouse, mouse.button, "longPress"))
            }
        }
    }

    HoverHandler {
        id: hoverHandler

        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad | PointerDevice.Stylus | PointerDevice.Airbrush | PointerDevice.Puck

        onHoveredChanged: {
            if (hovered) {
                internal.hoverContext = internal.pointerContext(point, Qt.NoButton, "none")
                sfx.dispatch("control.hover.enter", internal.hoverContext)
            } else {
                sfx.dispatch("control.hover.leave", internal.hoverContext)
            }
        }
    }

    Timer {
        id: multipleTapTimer

        interval: Application.styleHints.mouseDoubleClickInterval
        repeat: false

        onTriggered: {
            if (internal.pendingMultipleTapCount === 1) {
                const context = Object.assign({}, internal.pendingMultipleContext, {
                    tapCount: "1"
                })
                sfx.dispatch("control.click.single", context)
            } else if (internal.pendingMultipleTapCount >= 3) {
                const context = Object.assign({}, internal.pendingMultipleContext, {
                    tapCount: internal.pendingMultipleTapCount >= 4 ? "4plus" : "3"
                })
                sfx.dispatch("control.click.multiple", context)
            }
            internal.pendingMultipleTapCount = 0
            internal.pendingMultipleContext = ({})
        }
    }

    Timer {
        id: resetInteractionTimer

        interval: 0
        repeat: false

        onTriggered: {
            internal.interactionActive = false
            internal.activeContext = ({
                    inputSource: "unknown"
                })
        }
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
