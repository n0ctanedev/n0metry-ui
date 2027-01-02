import QtQuick
import QtQuick.Controls as Controls
import N0metryPrivate.Components 1.0 as Private

Controls.Slider {
    id: root

    readonly property bool focusVisible: activeFocus
        && (visualFocus || focusReason === Qt.TabFocusReason
            || focusReason === Qt.BacktabFocusReason
            || focusReason === Qt.ShortcutFocusReason
            || focusReason === Qt.OtherFocusReason)

    activeFocusOnTab: true

    Accessible.role: Accessible.Slider
    Accessible.focusable: enabled && from < to && stepSize >= 0
    Accessible.focused: activeFocus

    QtObject {
        id: internal
        property var activeContext: ({
                inputSource: "unknown"
            })
        property real previousValue: root.value
        property real initialValue: root.value
        property string lastDirection: "other"
        property bool interactionActive: false
        property bool valueChanged: false
        function finishAdjustment() {
            if (internal.valueChanged && Math.abs(root.value - internal.initialValue) > 0.0000001) {
                sfx.dispatch("control.value.change.commit", Object.assign({}, internal.activeContext, {
                    valueDirection: internal.lastDirection
                }))
            }
            internal.interactionActive = false
            internal.valueChanged = false
            internal.activeContext = ({
                    inputSource: "unknown"
                })
        }
    }

    Private.ComponentSfx {
        id: sfx
        controlKind: "slider"
    }

    background: Item {
        objectName: "n0metry-slider-track"
        x: root.leftPadding
        y: root.topPadding + (root.availableHeight - height) / 2
        width: root.availableWidth
        height: Private.DimensionScale.resolve(6, false)

        Private.SurfaceRegion {
            objectName: "n0metry-slider-track-surface"
            anchors.fill: parent
            surfaceRole: "n0.surface.background.sunken"
            stateContext: ({
                    disabled: !root.enabled,
                    pressed: root.pressed
                })
        }

        Private.SurfaceRegion {
            objectName: "n0metry-slider-value-surface"
            width: root.visualPosition * parent.width
            height: parent.height
            surfaceRole: "n0.surface.interactive.primary"
            stateContext: ({
                    disabled: !root.enabled,
                    pressed: root.pressed
                })
        }
    }

    handle: Private.SurfaceRegion {
        objectName: "n0metry-slider-handle"
        implicitWidth: Private.DimensionScale.resolve(18, true)
        implicitHeight: Private.DimensionScale.resolve(18, true)
        x: root.leftPadding + root.visualPosition * (root.availableWidth - width)
        y: root.topPadding + (root.availableHeight - height) / 2
        surfaceRole: "n0.surface.interactive.primary"
        stateContext: ({
                disabled: !root.enabled,
                pressed: root.pressed,
                focused: root.focusVisible
            })
    }

    Keys.priority: Keys.BeforeItem
    Keys.onPressed: function (event) {
        if (event.key !== Qt.Key_Left && event.key !== Qt.Key_Right && event.key !== Qt.Key_Up && event.key !== Qt.Key_Down)
            return
        internal.activeContext = {
            inputSource: "keyboard",
            keyboardKind: "unknown",
            keyClass: "navigation",
            keyIdentity: "arrow",
            isAutoRepeat: event.isAutoRepeat === true
        }
        internal.interactionActive = true
        if (!root.pressed) {
            internal.initialValue = root.value
            internal.valueChanged = false
            internal.previousValue = root.value
        }
    }
    Keys.onReleased: function (event) {
        if (event.key === Qt.Key_Left || event.key === Qt.Key_Right || event.key === Qt.Key_Up || event.key === Qt.Key_Down) {
            internal.finishAdjustment()
        }
    }

    onPressedChanged: {
        if (pressed) {
            internal.interactionActive = true
            internal.activeContext = internal.activeContext.inputSource === "unknown" ? {
                inputSource: "pointer",
                pointerDevice: "unknown",
                pointerType: "unknown",
                pointerButton: "primary"
            } : internal.activeContext
            internal.initialValue = value
            internal.previousValue = value
            internal.valueChanged = false
            sfx.dispatch("control.press.begin", internal.activeContext)
        } else if (internal.interactionActive) {
            sfx.dispatch("control.press.end", internal.activeContext)
            internal.finishAdjustment()
        }
    }

    onValueChanged: {
        if (internal.interactionActive && Math.abs(root.value - internal.previousValue) > 0.0000001) {
            const direction = root.value > internal.previousValue ? "increase" : "decrease"
            internal.lastDirection = direction
            const context = Object.assign({}, internal.activeContext, {
                valueDirection: direction
            })
            if (!internal.valueChanged)
                sfx.dispatch("control.value.change.begin", context)
            sfx.dispatch("control.value.change.step", context)
            internal.valueChanged = true
            internal.previousValue = root.value
        }
    }

    TapHandler {
        acceptedButtons: Qt.LeftButton
        onPressedChanged: {
            if (pressed)
                internal.activeContext = {
                    inputSource: "pointer",
                    pointerDevice: "unknown",
                    pointerType: "unknown",
                    pointerButton: "primary",
                    gesture: "drag"
                }
        }
    }

    Private.FocusIndicator {
        anchors.fill: parent
        z: 2
        focusVisible: root.focusVisible
    }

    onActiveFocusChanged: sfx.dispatch(activeFocus ? "control.focus.enter" : "control.focus.leave", {
        inputSource: "unknown",
        keyboardKind: "unknown"
    })
}
