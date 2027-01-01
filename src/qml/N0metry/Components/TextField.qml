import QtQuick
import QtQuick.Controls as Controls
import N0metryPrivate.Components 1.0 as Private
import N0metry.Theme 1.0 as Theme

FocusScope {
    id: root

    property string text: ""
    property string placeholderText: ""
    property bool readOnly: false
    property int echoMode: TextInput.Normal
    property int maximumLength: 32767
    property var validator: null
    property bool invalid: false
    property string validationMessage: ""

    readonly property bool focusVisible: control ? (control.activeFocus
        && (control.visualFocus
            || control.focusReason === Qt.TabFocusReason
            || control.focusReason === Qt.BacktabFocusReason
            || control.focusReason === Qt.ShortcutFocusReason
            || control.focusReason === Qt.OtherFocusReason)) : false

    signal accepted
    signal textEdited
    signal editingFinished

    implicitWidth: control.implicitWidth
    implicitHeight: control.implicitHeight + (validationLabel.visible ? validationLabel.implicitHeight + Private.DimensionScale.resolve(6, true) : 0)
    activeFocusOnTab: true

    Accessible.role: Accessible.EditableText
    Accessible.name: root.placeholderText
    Accessible.description: invalid ? validationMessage : ""
    Accessible.editable: enabled && !readOnly
    Accessible.readOnly: readOnly || !enabled
    Accessible.passwordEdit: echoMode !== TextInput.Normal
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
        property bool editCommitted: false
        property string previousText: ""
        function finishEdit() {
            if (!internal.editSession || internal.editCommitted)
                return
            if (root.validator !== null) {
                if (control.acceptableInput)
                    sfx.dispatch("control.validation.accept", internal.activeContext)
                else {
                    sfx.dispatch("control.validation.reject", internal.activeContext)
                    return
                }
            }
            sfx.dispatch("control.edit.commit", internal.activeContext)
            internal.editCommitted = true
        }
    }

    Private.ComponentSfx {
        id: sfx
        controlKind: "textField"
    }

    Private.SurfaceRegion {
        objectName: "n0metry-text-field-frame"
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
        objectName: "n0metry-text-field-well"
        anchors.margins: Private.DimensionScale.resolve(1, true)
        z: 0
        surfaceRole: "n0.surface.background.sunken"
        stateContext: ({
                invalid: root.invalid,
                disabled: !root.enabled,
                focused: root.focusVisible
            })
    }

    Controls.TextField {
        id: control
        objectName: "n0metry-text-field-input"

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        height: implicitHeight
        focus: true
        text: root.text
        placeholderText: root.placeholderText
        readOnly: root.readOnly
        echoMode: root.echoMode
        maximumLength: root.maximumLength
        validator: root.validator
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
                keyClass: event.key === Qt.Key_Return || event.key === Qt.Key_Enter ? "confirm" : "unknown",
                keyIdentity: "other",
                isAutoRepeat: event.isAutoRepeat === true
            }
        }

        onTextChanged: root.text = control.text
        onTextEdited: {
            if (!internal.editSession) {
                internal.editSession = true
                internal.editCommitted = false
                sfx.dispatch("control.edit.begin", internal.activeContext)
            }
            if (internal.previousText.length > 0 && control.text.length === 0)
                sfx.dispatch("control.edit.clear", internal.activeContext)
            internal.previousText = control.text
            root.textEdited()
        }
        onAccepted: {
            internal.finishEdit()
            root.accepted()
        }
        onEditingFinished: {
            internal.finishEdit()
            root.editingFinished()
        }
        onActiveFocusChanged: {
            if (!activeFocus && internal.editSession)
                internal.editSession = false
        }
    }

    Private.SurfaceRegion {
        id: validationSurface
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: control.bottom
        objectName: "n0metry-text-field-validation-region"
        height: validationLabel.implicitHeight + Private.DimensionScale.resolve(6, true)
        visible: root.invalid && root.validationMessage.length > 0
        z: 0
        surfaceRole: "n0.surface.feedback.danger"
    }

    Text {
        id: validationLabel
        objectName: "n0metry-text-field-validation-label"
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
            }
        }
    }

    Private.FocusIndicator {
        anchors.fill: control
        z: 2
        focusVisible: root.focusVisible
    }

    onActiveFocusChanged: sfx.dispatch(activeFocus ? "control.focus.enter" : "control.focus.leave", {
        inputSource: "unknown",
        keyboardKind: "unknown"
    })
}
