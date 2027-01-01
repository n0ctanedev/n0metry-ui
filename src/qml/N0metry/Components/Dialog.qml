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
        property var completionContext: ({ inputSource: "unknown" })
    }

    Private.ComponentSfx {
        id: sfx
        controlKind: "dialog"
    }

    Controls.Dialog {
        id: dialog

        parent: Controls.Overlay.overlay
        title: root.title
        modal: true
        focus: true
        dim: false
        closePolicy: root.dismissOnEscape ? Controls.Popup.CloseOnEscape
                                          : Controls.Popup.NoAutoClose

        Controls.Overlay.modal: Private.SurfaceRegion {
            anchors.fill: parent
            surfaceRole: "n0.surface.overlay.scrim"
        }

        Controls.Overlay.onPressed: {
            if (root.dismissOnBackdropClick && dialog.opened) {
                internal.completionContext = {
                    inputSource: "pointer",
                    pointerDevice: "unknown",
                    pointerType: "unknown",
                    pointerButton: "primary",
                    gesture: "tap"
                }
                dialog.reject()
            }
        }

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
            sfx.dispatch("dialog.accept", internal.completionContext)
            root.accepted()
        }

        onRejected: {
            internal.completionHandled = true
            sfx.dispatch("dialog.reject", internal.completionContext)
            root.rejected()
        }

        onClosed: {
            if (!internal.completionHandled && !internal.closeRequestedByApplication) {
                internal.completionHandled = true
                sfx.dispatch("dialog.reject", internal.completionContext)
                root.rejected()
            }

            root.open = false
            sfx.dispatch("dialog.close", {
                inputSource: internal.completionContext.inputSource || "unknown",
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
            internal.completionContext = ({ inputSource: "unknown" })
        }
    }

    function accept() {
        if (dialog.opened) {
            internal.completionContext = { inputSource: "programmatic" }
            dialog.accept()
        }
    }

    function reject() {
        if (dialog.opened) {
            internal.completionContext = { inputSource: "programmatic" }
            dialog.reject()
        }
    }

    onOpenChanged: {
        if (open) {
            internal.completionHandled = false
            internal.closeRequestedByApplication = false
            internal.previousFocusItem = root.Window.window
                    ? root.Window.window.activeFocusItem : null
            internal.completionContext = ({ inputSource: "unknown" })
            dialog.open()
        } else if (dialog.opened) {
            internal.closeRequestedByApplication = true
            internal.completionContext = { inputSource: "programmatic" }
            dialog.close()
        }
    }
}
