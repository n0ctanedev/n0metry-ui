
import QtQuick
import QtQuick.Controls as Controls
import N0metryPrivate.Components 1.0 as Private

FocusScope {
    id: root

    property real from: 0
    property real to: 1
    property real value: 0
    property real stepSize: 0
    property bool live: true

    readonly property bool focusVisible: control.visualFocus

    signal moved

    implicitWidth: control.implicitWidth
    implicitHeight: control.implicitHeight
    activeFocusOnTab: true

    Accessible.role: Accessible.Slider
    Accessible.focusable: enabled && from < to && stepSize >= 0
    Accessible.focused: activeFocus
    Accessible.minimumValue: from
    Accessible.maximumValue: to
    Accessible.value: value

    QtObject {
        id: internal
        property var activeContext: ({ inputSource: "unknown" })
        property real previousValue: root.value
        property real initialValue: root.value
        property string lastDirection: "other"
        property bool interactionActive: false
        property bool valueChanged: false
    }

    Private.ComponentSfx {
        id: sfx
        controlKind: "slider"
    }

    Controls.Slider {
        id: control

        anchors.fill: parent
        focus: true
        from: root.from
        to: root.to
        value: root.value
        stepSize: root.stepSize
        live: root.live
        enabled: root.enabled && root.from < root.to && root.stepSize >= 0
        background: Item {
            x: control.leftPadding
            y: control.topPadding + (control.availableHeight - height) / 2
            width: control.availableWidth
            height: 6

            Private.SurfaceRegion {
                anchors.fill: parent
                surfaceRole: "n0.surface.background.sunken"
                stateContext: ({ disabled: !control.enabled, pressed: control.pressed })
            }

            Private.SurfaceRegion {
                width: control.visualPosition * parent.width
                height: parent.height
                surfaceRole: "n0.surface.interactive.primary"
                stateContext: ({ disabled: !control.enabled, pressed: control.pressed })
            }
        }

        handle: Private.SurfaceRegion {
            implicitWidth: 18
            implicitHeight: 18
            x: control.leftPadding + control.visualPosition * (control.availableWidth - width)
            y: control.topPadding + (control.availableHeight - height) / 2
            surfaceRole: "n0.surface.interactive.primary"
            stateContext: ({ disabled: !control.enabled, pressed: control.pressed, focused: control.visualFocus })
        }

        Keys.priority: Keys.BeforeItem
        Keys.onPressed: function(event) {
            internal.activeContext = {
                inputSource: "keyboard",
                keyboardKind: "unknown",
                keyClass: "navigation",
                keyIdentity: event.key === Qt.Key_Left || event.key === Qt.Key_Down ? "arrowDown" : "arrowUp",
                isAutoRepeat: event.isAutoRepeat === true
            }
            internal.interactionActive = true
            if (!control.pressed) {
                internal.initialValue = control.value
                internal.valueChanged = false
                internal.previousValue = control.value
            }
        }
        Keys.onReleased: function(event) {
            if (event.key === Qt.Key_Left || event.key === Qt.Key_Right || event.key === Qt.Key_Up || event.key === Qt.Key_Down) {
                finishAdjustment()
            }
        }

        onPressedChanged: {
            if (pressed) {
                internal.interactionActive = true
                internal.activeContext = internal.activeContext.inputSource === "unknown"
                    ? { inputSource: "pointer", pointerDevice: "unknown", pointerType: "unknown", pointerButton: "primary" }
                    : internal.activeContext
                internal.initialValue = value
                internal.previousValue = value
                internal.valueChanged = false
                sfx.dispatch("control.press.begin", internal.activeContext)
            } else if (internal.interactionActive) {
                sfx.dispatch("control.press.end", internal.activeContext)
                finishAdjustment()
            }
        }

        onValueChanged: {
            if (root.value !== control.value)
                root.value = control.value
            if (internal.interactionActive && Math.abs(control.value - internal.previousValue) > 0.0000001) {
                const direction = control.value > internal.previousValue ? "increase" : "decrease"
                internal.lastDirection = direction
                const context = Object.assign({}, internal.activeContext, { valueDirection: direction })
                if (!internal.valueChanged)
                    sfx.dispatch("control.value.change.begin", context)
                sfx.dispatch("control.value.change.step", context)
                internal.valueChanged = true
                internal.previousValue = control.value
            }
        }

        onMoved: root.moved()
    }

    function finishAdjustment() {
        if (internal.valueChanged && Math.abs(control.value - internal.initialValue) > 0.0000001) {
            sfx.dispatch("control.value.change.commit",
                         Object.assign({}, internal.activeContext, { valueDirection: internal.lastDirection }))
        }
        internal.interactionActive = false
        internal.valueChanged = false
        internal.activeContext = ({ inputSource: "unknown" })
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
        focusVisible: control.visualFocus
    }

    onActiveFocusChanged: sfx.dispatch(activeFocus ? "control.focus.enter" : "control.focus.leave", {
        inputSource: "unknown",
        keyboardKind: "unknown"
    })
}
