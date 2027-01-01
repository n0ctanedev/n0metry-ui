import QtQuick
import QtQuick.Controls as Controls
import N0metryPrivate.Components 1.0 as Private
import N0metry.Theme 1.0 as Theme

FocusScope {
    id: root

    property string text: ""
    property string placeholderText: ""
    property bool readOnly: false
    property int wrapMode: Text.WordWrap
    property bool invalid: false
    property string validationMessage: ""

    readonly property bool focusVisible: control ? (control.activeFocus
        && (control.visualFocus
            || control.focusReason === Qt.TabFocusReason
            || control.focusReason === Qt.BacktabFocusReason
            || control.focusReason === Qt.ShortcutFocusReason
            || control.focusReason === Qt.OtherFocusReason)) : false

    implicitWidth: control.implicitWidth
    implicitHeight: control.implicitHeight + (validationLabel.visible ? validationLabel.implicitHeight + Private.DimensionScale.resolve(6, true) : 0)
    activeFocusOnTab: true

    Accessible.role: Accessible.EditableText
    Accessible.name: root.placeholderText
    Accessible.description: invalid ? validationMessage : ""
    Accessible.editable: enabled && !readOnly
    Accessible.readOnly: readOnly || !enabled
    Accessible.multiLine: true
    Accessible.selectableText: true
    Accessible.focusable: enabled
    Accessible.focused: activeFocus

    QtObject {
        id: internal
        readonly property var textStyle: Theme.Typography.role("body")
        property var activeContext: ({
                inputSource: "unknown"
            })
        property bool editSession: false
        property bool editStarted: false
        property string previousText: ""
    }

    Private.ComponentSfx {
        id: sfx
        controlKind: "textArea"
    }

    Private.SurfaceRegion {
        objectName: "n0metry-text-area-frame"
        anchors.fill: control
        z: 0
        surfaceRole: "n0.surface.frame.default"
        stateContext: ({
                invalid: root.invalid,
                disabled: !root.enabled,
                focused: root.focusVisible
            })
    }

    Private.SurfaceRegion {
        anchors.fill: control
        objectName: "n0metry-text-area-well"
        anchors.margins: Private.DimensionScale.resolve(1, true)
        z: 0
        surfaceRole: "n0.surface.background.sunken"
        stateContext: ({
                invalid: root.invalid,
                disabled: !root.enabled,
                focused: root.focusVisible
            })
    }

    Controls.TextArea {
        id: control

        anchors.fill: parent
        focus: true
        text: root.text
        placeholderText: root.placeholderText
        readOnly: root.readOnly
        wrapMode: root.wrapMode
        enabled: root.enabled
        font.family: internal.textStyle.family
        font.pixelSize: internal.textStyle.pixelSize
        font.weight: internal.textStyle.weight
        color: Theme.Palette.tokens["n0.color.text.primary"].tint1
        background: Item {
            visible: false
        }
        Accessible.ignored: true

        Keys.priority: Keys.BeforeItem
        Keys.onPressed: function (event) {
            internal.activeContext = {
                inputSource: "keyboard",
                keyboardKind: "unknown",
                keyClass: "unknown",
                keyIdentity: "other",
                isAutoRepeat: event.isAutoRepeat === true
            }
            internal.editSession = true
        }

        onTextChanged: {
            if (root.text !== control.text) {
                if (internal.editSession && !internal.editStarted) {
                    internal.editStarted = true
                    sfx.dispatch("control.edit.begin", internal.activeContext)
                }
                if (internal.editSession && internal.previousText.length > 0 && control.text.length === 0)
                    sfx.dispatch("control.edit.clear", internal.activeContext)
                root.text = control.text
                internal.previousText = control.text
            }
        }
    }

    TapHandler {
        acceptedButtons: Qt.LeftButton
        onPressedChanged: {
            if (pressed) {
                internal.activeContext = {
                    inputSource: "pointer",
                    pointerDevice: "unknown",
                    pointerType: "unknown",
                    pointerButton: "primary",
                    gesture: "tap"
                }
                internal.editSession = true
            }
        }
    }

    Private.SurfaceRegion {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: control.bottom
        objectName: "n0metry-text-area-validation-region"
        height: validationLabel.implicitHeight + Private.DimensionScale.resolve(6, true)
        visible: root.invalid && root.validationMessage.length > 0
        z: 0
        surfaceRole: "n0.surface.feedback.danger"
    }

    Text {
        id: validationLabel
        objectName: "n0metry-text-area-validation-label"
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: control.bottom
        anchors.margins: Private.DimensionScale.resolve(4, true)
        text: root.validationMessage
        visible: root.invalid && text.length > 0
        wrapMode: Text.Wrap
        color: Theme.Palette.tokens["n0.color.text.primary"].tint1
        font.family: internal.textStyle.family
        font.pixelSize: internal.textStyle.pixelSize
    }

    Private.FocusIndicator {
        anchors.fill: control
        z: 2
        focusVisible: root.focusVisible
    }

    onActiveFocusChanged: {
        if (activeFocus) {
            sfx.dispatch("control.focus.enter", {
                inputSource: "unknown",
                keyboardKind: "unknown"
            })
        } else {
            sfx.dispatch("control.focus.leave", {
                inputSource: "unknown",
                keyboardKind: "unknown"
            })
            internal.editSession = false
            internal.editStarted = false
        }
    }
}
