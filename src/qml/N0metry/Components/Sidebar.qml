import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Window
import N0metryPrivate.Components 1.0 as Private

FocusScope {
    id: root

    enum Edge {
        Start,
        End
    }

    enum Presentation {
        Docked,
        Overlay
    }

    property int edge: Sidebar.Start
    property int presentation: Sidebar.Docked
    property bool expanded: true
    property bool open: false
    property bool modal: false
    property bool dismissOnEscape: true
    property bool closeOnOutsidePress: false

    Accessible.role: presentation === Sidebar.Overlay && modal ? Accessible.Dialog : Accessible.Pane
    Accessible.focusable: presentation === Sidebar.Overlay && modal
    Accessible.focused: drawer.activeFocus || drawerHost.activeFocus

    implicitWidth: presentation === Sidebar.Docked && expanded ? body.implicitWidth : 0
    implicitHeight: body.implicitHeight

    default property alias contentData: content.data

    signal opened()
    signal closed()

    QtObject {
        id: internal

        property var previousFocusItem: null
        readonly property int physicalEdge: {
            const rtl = Qt.application.layoutDirection === Qt.RightToLeft
            if (root.edge === Sidebar.Start)
                return rtl ? Qt.RightEdge : Qt.LeftEdge
            return rtl ? Qt.LeftEdge : Qt.RightEdge
        }
        function syncPresentation() {
            if (root.presentation === Sidebar.Overlay && root.open) {
                if (!drawer.opened && root.modal && root.Window.window)
                    internal.previousFocusItem = root.Window.window.activeFocusItem
                drawer.open()
                if (root.modal)
                    scrim.open()
            } else {
                scrim.close()
                drawer.close()
            }
        }
    }

    Private.ComponentSfx {
        id: sfx
        controlKind: "sidebar"
    }

    Item {
        id: body

        parent: root.presentation === Sidebar.Docked ? root : drawerHost
        anchors.fill: parent
        implicitWidth: content.implicitWidth
        implicitHeight: content.implicitHeight

        Private.SurfaceRegion {
            anchors.fill: parent
            surfaceRole: root.presentation === Sidebar.Docked
                         ? "n0.surface.background.panel"
                         : "n0.surface.background.raised"
        }

        Item {
            id: content

            anchors.fill: parent
            implicitWidth: childrenRect.width
            implicitHeight: childrenRect.height
        }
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

        contentItem: MouseArea {
            objectName: "n0metry-sidebar-scrim-hit-area"
            anchors.fill: parent

            function containsDrawerPoint(position) {
                const overlayPoint = mapToItem(Controls.Overlay.overlay, position.x, position.y)
                return overlayPoint.x >= drawer.x && overlayPoint.y >= drawer.y
                        && overlayPoint.x <= drawer.x + drawer.width
                        && overlayPoint.y <= drawer.y + drawer.height
            }

            onPressed: function (mouse) {
                mouse.accepted = !containsDrawerPoint(mouse)
            }

            onClicked: {
                if (root.closeOnOutsidePress)
                    root.open = false
            }
        }

        background: Private.SurfaceRegion {
            anchors.fill: parent
            surfaceRole: "n0.surface.overlay.scrim"
        }
    }

    Controls.Drawer {
        id: drawer

        parent: Controls.Overlay.overlay
        width: root.width > 0 ? root.width : body.implicitWidth
        height: root.height > 0 ? root.height : (parent ? parent.height : body.implicitHeight)
        edge: internal.physicalEdge
        modal: root.presentation === Sidebar.Overlay && root.modal
        focus: root.presentation === Sidebar.Overlay && root.modal
        interactive: false
        dim: false
        closePolicy: (root.dismissOnEscape ? Controls.Popup.CloseOnEscape
                                          : Controls.Popup.NoAutoClose)
                     | (root.closeOnOutsidePress ? Controls.Popup.CloseOnPressOutside
                                                 : Controls.Popup.NoAutoClose)
        background: Item {
            visible: false
        }
        contentItem: FocusScope {
            id: drawerHost

            focus: root.presentation === Sidebar.Overlay && root.modal
            activeFocusOnTab: root.presentation === Sidebar.Overlay && root.modal
            Keys.onPressed: function (event) {
                if (event.key === Qt.Key_Escape && root.dismissOnEscape
                        && root.presentation === Sidebar.Overlay) {
                    root.open = false
                    event.accepted = true
                }
            }
            implicitWidth: body.implicitWidth
            implicitHeight: body.implicitHeight
        }

        onOpened: {
            if (root.modal)
                drawerHost.forceActiveFocus()
            sfx.dispatch("sidebar.open", {
                inputSource: "programmatic",
                stateTransition: "closedToOpen",
                presentation: "Overlay"
            })
            root.opened()
        }

        onClosed: {
            if (root.open)
                root.open = false
            scrim.close()
            sfx.dispatch("sidebar.close", {
                inputSource: "programmatic",
                stateTransition: "openToClosed",
                presentation: "Overlay"
            })
            root.closed()
            if (internal.previousFocusItem
                    && typeof internal.previousFocusItem.forceActiveFocus === "function") {
                internal.previousFocusItem.forceActiveFocus()
            }
            internal.previousFocusItem = null
        }
    }



    onOpenChanged: internal.syncPresentation()
    onPresentationChanged: internal.syncPresentation()
    onModalChanged: {
        if (presentation === Sidebar.Docked && modal)
            console.warn("N0metry Sidebar: modal is only valid for Overlay presentation.")
        internal.syncPresentation()
    }
}
