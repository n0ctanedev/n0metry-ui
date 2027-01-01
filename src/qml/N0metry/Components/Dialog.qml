import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Window
import N0metryPrivate.Components 1.0 as Private

FocusScope {
    id: root

    property string title: ""
    property bool open: false
    property bool dismissOnEscape: true
    property bool dismissOnBackdropClick: false

    Accessible.role: Accessible.Dialog
    Accessible.name: title
    Accessible.focusable: true
    Accessible.focused: dialog.activeFocus

    default property alias contentData: dialog.contentData

    signal accepted()
    signal rejected()
    signal opened()
    signal closed()

    QtObject {
        id: internal

        property bool completionHandled: false
        property bool closeRequestedByApplication: false
        property var previousFocusItem: null
    }

    Private.ComponentSfx {
        id: sfx
        controlKind: "dialog"
    }

    Controls.Popup {
        id: scrim

        parent: Controls.Overlay.overlay
        x: 0
        y: 0
        width: parent ? parent.width : 0
        height: parent ? parent.height : 0
        modal: false
        focus: false
        dim: false
        closePolicy: Controls.Popup.NoAutoClose

        background: Private.SurfaceRegion {
            anchors.fill: parent
            surfaceRole: "n0.surface.overlay.scrim"
        }
    }

    Controls.Dialog {
        id: dialog

        parent: Controls.Overlay.overlay
        title: root.title
        modal: true
        focus: true
        dim: false
        closePolicy: (root.dismissOnEscape ? Controls.Popup.CloseOnEscape : Controls.Popup.NoAutoClose)
                     | (root.dismissOnBackdropClick ? Controls.Popup.CloseOnPressOutside
                                                     : Controls.Popup.NoAutoClose)

        background: Private.SurfaceRegion {
            anchors.fill: parent
            surfaceRole: "n0.surface.overlay.modal"
        }

        onOpened: {
            sfx.dispatch("dialog.open", {
                inputSource: "programmatic",
                stateTransition: "closedToOpen"
            })
            root.opened()
        }

        onAccepted: {
            internal.completionHandled = true
            sfx.dispatch("dialog.accept", { inputSource: "programmatic" })
            root.accepted()
        }

        onRejected: {
            internal.completionHandled = true
            sfx.dispatch("dialog.reject", { inputSource: "unknown" })
            root.rejected()
        }

        onClosed: {
            if (!internal.completionHandled && !internal.closeRequestedByApplication) {
                internal.completionHandled = true
                sfx.dispatch("dialog.reject", { inputSource: "unknown" })
                root.rejected()
            }

            root.open = false
            scrim.close()
            sfx.dispatch("dialog.close", {
                inputSource: "programmatic",
                stateTransition: "openToClosed"
            })
            root.closed()

            if (internal.previousFocusItem
                    && typeof internal.previousFocusItem.forceActiveFocus === "function") {
                internal.previousFocusItem.forceActiveFocus()
            }

            internal.previousFocusItem = null
            internal.completionHandled = false
            internal.closeRequestedByApplication = false
        }
    }

    function accept() {
        if (dialog.opened)
            dialog.accept()
    }

    function reject() {
        if (dialog.opened)
            dialog.reject()
    }

    onOpenChanged: {
        if (open) {
            internal.completionHandled = false
            internal.closeRequestedByApplication = false
            internal.previousFocusItem = root.Window.window
                    ? root.Window.window.activeFocusItem : null
            scrim.open()
            dialog.open()
        } else if (dialog.opened) {
            internal.closeRequestedByApplication = true
            dialog.close()
            scrim.close()
        }
    }
}
