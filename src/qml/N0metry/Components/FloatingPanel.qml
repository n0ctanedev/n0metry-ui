import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Window
import N0metryPrivate.Components 1.0 as Private

FocusScope {
    id: root

    enum Placement {
        Auto,
        Above,
        Below,
        Start,
        End
    }

    property bool open: false
    property Item anchorItem: null
    property var anchorPoint: null
    property int preferredPlacement: FloatingPanel.Auto
    property bool closeOnOutsidePress: true
    property bool closeOnEscape: true

    Accessible.role: Accessible.Pane
    Accessible.focusable: open
    Accessible.focused: body.activeFocus || popup.activeFocus

    default property alias contentData: content.data

    signal opened()
    signal closed()

    implicitWidth: popup.implicitWidth
    implicitHeight: popup.implicitHeight

    QtObject {
        id: internal

        property var previousFocusItem: null
        function updatePopupPosition() {
            if (!popup.parent || !popup.width || !popup.height)
                return
    
            let anchor
            let anchorWidth = 0
            let anchorHeight = 0
            if (root.anchorItem) {
                anchor = root.anchorItem.mapToItem(popup.parent, 0, 0)
                anchorWidth = root.anchorItem.width
                anchorHeight = root.anchorItem.height
            } else if (root.anchorPoint !== null && root.anchorPoint !== undefined) {
                anchor = root.anchorPoint
            } else {
                return
            }
    
            const boundsWidth = popup.parent.width
            const boundsHeight = popup.parent.height
            const rtl = Qt.application.layoutDirection === Qt.RightToLeft
            let placement = root.preferredPlacement
            if (placement === FloatingPanel.Auto) {
                if (anchor.y + anchorHeight + popup.height <= boundsHeight)
                    placement = FloatingPanel.Below
                else if (anchor.y - popup.height >= 0)
                    placement = FloatingPanel.Above
                else
                    placement = rtl ? FloatingPanel.Start : FloatingPanel.End
            }
    
            let x = anchor.x
            let y = anchor.y + anchorHeight
            if (placement === FloatingPanel.Above) {
                y = anchor.y - popup.height
                if (y < 0 && anchor.y + anchorHeight + popup.height <= boundsHeight)
                    y = anchor.y + anchorHeight
            } else if (placement === FloatingPanel.Start) {
                x = rtl ? anchor.x + anchorWidth : anchor.x - popup.width
                if ((x < 0 || x + popup.width > boundsWidth)) {
                    const opposite = rtl ? anchor.x - popup.width : anchor.x + anchorWidth
                    if (opposite >= 0 && opposite + popup.width <= boundsWidth)
                        x = opposite
                }
            } else if (placement === FloatingPanel.End) {
                x = rtl ? anchor.x - popup.width : anchor.x + anchorWidth
                if ((x < 0 || x + popup.width > boundsWidth)) {
                    const opposite = rtl ? anchor.x + anchorWidth : anchor.x - popup.width
                    if (opposite >= 0 && opposite + popup.width <= boundsWidth)
                        x = opposite
                }
            } else if (placement === FloatingPanel.Below
                       && anchor.y + anchorHeight + popup.height > boundsHeight
                       && anchor.y - popup.height >= 0) {
                y = anchor.y - popup.height
            }
    
            popup.x = Math.max(0, Math.min(x, Math.max(0, boundsWidth - popup.width)))
            popup.y = Math.max(0, Math.min(y, Math.max(0, boundsHeight - popup.height)))
        }
    }

    Private.ComponentSfx {
        id: sfx
        controlKind: "floatingPanel"
    }

    FocusScope {
        id: body

        focus: true
        activeFocusOnTab: true
        Keys.onPressed: function (event) {
            if (event.key === Qt.Key_Escape && root.closeOnEscape) {
                root.open = false
                event.accepted = true
            }
        }
        implicitWidth: content.implicitWidth
        implicitHeight: content.implicitHeight

        Item {
            id: content

            anchors.fill: parent
            implicitWidth: childrenRect.width
            implicitHeight: childrenRect.height
        }
    }

    Controls.Popup {
        id: popup
        objectName: "n0metry-floating-panel-popup"

        parent: Controls.Overlay.overlay
        modal: false
        focus: true
        dim: false
        padding: 0
        margins: 0
        contentItem: body
        contentWidth: body.implicitWidth
        contentHeight: body.implicitHeight
        closePolicy: (root.closeOnEscape ? Controls.Popup.CloseOnEscape
                                         : Controls.Popup.NoAutoClose)
                     | (root.closeOnOutsidePress ? Controls.Popup.CloseOnPressOutside
                                                 : Controls.Popup.NoAutoClose)

        background: Private.SurfaceRegion {
            anchors.fill: parent
            surfaceRole: "n0.surface.overlay.popover"
        }

        onWidthChanged: positionTimer.restart()
        onHeightChanged: positionTimer.restart()

        onOpened: {
            body.forceActiveFocus()
            sfx.dispatch("floatingPanel.open", {
                inputSource: "programmatic",
                stateTransition: "closedToOpen"
            })
            root.opened()
            positionTimer.restart()
        }

        onClosed: {
            root.open = false
            sfx.dispatch("floatingPanel.close", {
                inputSource: "programmatic",
                stateTransition: "openToClosed"
            })
            root.closed()

            if (internal.previousFocusItem
                    && typeof internal.previousFocusItem.forceActiveFocus === "function") {
                internal.previousFocusItem.forceActiveFocus()
            }
            internal.previousFocusItem = null
        }
    }

    Timer {
        id: positionTimer
        interval: 0
        onTriggered: internal.updatePopupPosition()
    }

    Connections {
        target: popup.parent
        ignoreUnknownSignals: true

        function onWidthChanged() { positionTimer.restart() }
        function onHeightChanged() { positionTimer.restart() }
    }

    Connections {
        target: root.anchorItem
        ignoreUnknownSignals: true

        function onXChanged() { positionTimer.restart() }
        function onYChanged() { positionTimer.restart() }
        function onWidthChanged() { positionTimer.restart() }
        function onHeightChanged() { positionTimer.restart() }
    }



    onOpenChanged: {
        if (open) {
            if (!anchorItem && (anchorPoint === null || anchorPoint === undefined)) {
                console.warn("N0metry FloatingPanel: set anchorItem or anchorPoint before opening.")
                open = false
                return
            }
            if (anchorItem && root.Window.window
                    && anchorItem.Window.window !== root.Window.window) {
                console.warn("N0metry FloatingPanel: anchorItem must belong to the same Window.")
                open = false
                return
            }
            internal.previousFocusItem = root.Window.window
                    ? root.Window.window.activeFocusItem : null
            popup.open()
            positionTimer.restart()
        } else if (popup.opened) {
            popup.close()
        }
    }

    onAnchorItemChanged: if (open) positionTimer.restart()
    onAnchorPointChanged: if (open) positionTimer.restart()
    onPreferredPlacementChanged: if (open) positionTimer.restart()
}
