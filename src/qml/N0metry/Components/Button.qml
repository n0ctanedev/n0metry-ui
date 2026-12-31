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

    readonly property bool focusVisible: control.visualFocus

    signal clicked()
    signal toggled(bool checked)
    signal pressed()
    signal released()

    property var _activeContext: ({ inputSource: "unknown" })
    property var _hoverContext: ({ inputSource: "pointer", pointerDevice: "unknown", pointerType: "unknown" })
    property bool _interactionActive: false
    property int _pendingMultipleTapCount: 0

    readonly property var _labelStyle: Theme.Typography.role("label")
    readonly property color _labelColor: Theme.Palette.tokens["n0.color.text.primary"]
        ? Theme.Palette.tokens["n0.color.text.primary"].tint1 : "black"

    implicitWidth: control.implicitWidth
    implicitHeight: control.implicitHeight
    activeFocusOnTab: true

    Accessible.role: Accessible.Button
    Accessible.name: text
    Accessible.focusable: enabled && !busy
    Accessible.focused: activeFocus
    Accessible.checkable: checkable
    Accessible.checked: checked
    Accessible.onPressAction: activateFromAccessibility()

    function pointerDeviceName(eventPoint) {
        if (!eventPoint || !eventPoint.device)
            return "unknown"
        switch (eventPoint.device.deviceType) {
        case PointerDevice.Mouse: return "mouse"
        case PointerDevice.TouchPad: return "touchpad"
        case PointerDevice.TouchScreen: return "touchscreen"
        case PointerDevice.Stylus: return "stylus"
        case PointerDevice.Airbrush: return "airbrush"
        case PointerDevice.Puck: return "puck"
        default: return "unknown"
        }
    }

    function pointerTypeName(eventPoint) {
        if (!eventPoint || !eventPoint.device)
            return "unknown"
        switch (eventPoint.device.pointerType) {
        case PointerDevice.Generic: return "generic"
        case PointerDevice.Finger: return "finger"
        case PointerDevice.Pen: return "pen"
        case PointerDevice.Eraser: return "eraser"
        case PointerDevice.Cursor: return "cursor"
        default: return "unknown"
        }
    }

    function pointerButtonName(button) {
        switch (button) {
        case Qt.LeftButton: return "primary"
        case Qt.RightButton: return "secondary"
        case Qt.MiddleButton: return "middle"
        case Qt.BackButton: return "back"
        case Qt.ForwardButton: return "forward"
        case Qt.NoButton: return "none"
        default: return "other"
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
        if (!enabled || busy)
            return
        _activeContext = {
            inputSource: "accessibility",
            keyboardKind: "accessibility",
            keyClass: "confirm",
            keyIdentity: "other"
        }
        _interactionActive = true
        control.click()
        resetInteractionTimer.start()
    }

    Private.ComponentSfx {
        id: sfx
        controlKind: "button"
    }

    Private.SurfaceRegion {
        id: actionSurface

        anchors.fill: parent
        z: 0
        surfaceRole: "n0.surface.interactive.primary"
        stateContext: ({
            hovered: hoverHandler.hovered,
            pressed: control.down,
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
            color: root._labelColor
            font.family: root._labelStyle.family
            font.pixelSize: root._labelStyle.pixelSize
            font.weight: root._labelStyle.weight
            font.letterSpacing: root._labelStyle.letterSpacing
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            opacity: control.enabled ? 1 : 0.65
        }

        Accessible.ignored: true

        Keys.priority: Keys.BeforeItem
        Keys.onPressed: function(event) {
            if (event.key === Qt.Key_Space || event.key === Qt.Key_Return
                    || event.key === Qt.Key_Enter) {
                root._activeContext = {
                    inputSource: "keyboard",
                    keyboardKind: "unknown",
                    keyClass: "confirm",
                    keyIdentity: event.key === Qt.Key_Space ? "space"
                        : event.key === Qt.Key_Return ? "return" : "enter",
                    isAutoRepeat: event.isAutoRepeat
                }
            }
        }

        onPressed: {
            if (pointerTap.pressed) {
                root._activeContext = root.pointerContext(pointerTap.point, Qt.LeftButton, "tap")
            } else if (root._activeContext.inputSource === "unknown") {
                root._activeContext = { inputSource: "unknown" }
            }
            root._interactionActive = true
            sfx.dispatch("control.press.begin", root._activeContext)
            root.pressed()
        }

        onReleased: {
            sfx.dispatch("control.press.end", root._activeContext)
            root.released()
            resetInteractionTimer.start()
        }

        onCanceled: {
            if (root._interactionActive)
                sfx.dispatch("control.press.cancel", root._activeContext)
            root._interactionActive = false
            root._activeContext = ({ inputSource: "unknown" })
            resetInteractionTimer.stop()
        }

        onClicked: {
            sfx.dispatch("control.activate", root._activeContext)
            root.clicked()
            root._interactionActive = false
            root._activeContext = ({ inputSource: "unknown" })
            resetInteractionTimer.stop()
        }

        onToggled: function(checked) {
            root.checked = checked
            root.toggled(checked)
            if (root.checkable && root._interactionActive) {
                const context = Object.assign({}, root._activeContext, {
                    stateTransition: checked ? "uncheckedToChecked" : "checkedToUnchecked"
                })
                sfx.dispatch(checked ? "control.toggle.activate" : "control.toggle.deactivate", context)
            }
        }
    }

    HoverHandler {
        id: hoverHandler

        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
            | PointerDevice.Stylus | PointerDevice.Airbrush | PointerDevice.Puck

        onHoveredChanged: {
            if (hovered) {
                root._hoverContext = root.pointerContext(point, Qt.NoButton, "none")
                sfx.dispatch("control.hover.enter", root._hoverContext)
            } else {
                sfx.dispatch("control.hover.leave", root._hoverContext)
            }
        }
    }

    TapHandler {
        id: pointerTap

        acceptedButtons: Qt.AllButtons
        acceptedDevices: PointerDevice.AllDevices
        exclusiveSignals: TapHandler.SingleTap | TapHandler.DoubleTap

        onPressedChanged: {
            if (pressed)
                root._activeContext = root.pointerContext(point, Qt.LeftButton, "tap")
        }

        onLongPressed: {
            const context = root.pointerContext(point, Qt.LeftButton, "longPress")
            sfx.dispatch("control.press.hold", context)
        }

        onTapped: function(eventPoint, button) {
            if (button === Qt.RightButton) {
                sfx.dispatch("control.click.context", root.pointerContext(eventPoint, button, "tap"))
            } else if (tapCount >= 3) {
                root._pendingMultipleTapCount = tapCount
                multipleTapTimer.restart()
            }
        }

        onSingleTapped: function(eventPoint, button) {
            if (button !== Qt.RightButton) {
                const context = root.pointerContext(eventPoint, button, "tap")
                context.tapCount = "1"
                sfx.dispatch("control.click.single", context)
            }
        }

        onDoubleTapped: function(eventPoint, button) {
            if (button !== Qt.RightButton) {
                const context = root.pointerContext(eventPoint, button, "doubleTap")
                context.tapCount = "2"
                sfx.dispatch("control.click.double", context)
            }
        }

        onCanceled: {
            if (root._interactionActive && control.down) {
                sfx.dispatch("control.press.cancel", root._activeContext)
                root._interactionActive = false
                root._activeContext = ({ inputSource: "unknown" })
            }
        }
    }

    Timer {
        id: multipleTapTimer

        interval: Qt.styleHints.mouseDoubleClickInterval
        repeat: false

        onTriggered: {
            if (root._pendingMultipleTapCount >= 3) {
                const context = Object.assign({}, root._activeContext, {
                    inputSource: "pointer",
                    gesture: "tap",
                    tapCount: root._pendingMultipleTapCount >= 4 ? "4plus" : "3"
                })
                sfx.dispatch("control.click.multiple", context)
            }
            root._pendingMultipleTapCount = 0
        }
    }

    Timer {
        id: resetInteractionTimer

        interval: 0
        repeat: false

        onTriggered: {
            root._interactionActive = false
            root._activeContext = ({ inputSource: "unknown" })
        }
    }

    Private.FocusIndicator {
        anchors.fill: parent
        z: 2
        focusVisible: control.visualFocus
    }

    onActiveFocusChanged: {
        sfx.dispatch(activeFocus ? "control.focus.enter" : "control.focus.leave", {
            inputSource: "unknown",
            keyboardKind: "unknown"
        })
    }
}
