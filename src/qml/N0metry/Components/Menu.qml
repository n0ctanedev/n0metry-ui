import QtQuick
import QtQuick.Controls as Controls
import N0metryPrivate.Components 1.0 as Private

Item {
    id: root

    default property alias contentData: menu.contentData

    signal opened
    signal closed

    Accessible.role: Accessible.PopupMenu
    Accessible.focusable: menu.opened
    Accessible.focused: menu.activeFocus || (menu.currentIndex >= 0 && menu.itemAt(menu.currentIndex) ? menu.itemAt(menu.currentIndex).activeFocus : false)

    implicitWidth: 0
    implicitHeight: 0

    QtObject {
        id: internal

        readonly property real resolvedContentWidth: {
            const itemCount = menu.count
            let widest = 0
            for (let i = 0; i < itemCount; ++i) {
                const item = menu.itemAt(i)
                if (item)
                    widest = Math.max(widest, item.implicitWidth)
            }
            return widest
        }
    }

    Private.ComponentSfx {
        id: sfx
        controlKind: "menu"
    }

    Controls.Menu {
        id: menu

        parent: Controls.Overlay.overlay
        focus: true
        contentWidth: internal.resolvedContentWidth

        background: Private.SurfaceRegion {
            anchors.fill: parent
            surfaceRole: "n0.surface.overlay.popover"
        }

        onOpened: {
            if (count > 0) {
                currentIndex = 0
                const initialItem = itemAt(0)
                if (initialItem)
                    initialItem.forceActiveFocus()
            }
            sfx.dispatch("menu.open", {
                inputSource: "programmatic",
                stateTransition: "closedToOpen"
            })
            root.opened()
        }

        onClosed: {
            sfx.dispatch("menu.close", {
                inputSource: "programmatic",
                stateTransition: "openToClosed"
            })
            root.closed()
        }
    }

    function open() {
        menu.open()
    }

    function close() {
        menu.close()
    }

    function popupAtPoint(point) {
        menu.popup(point)
    }

    function popupForItem(item) {
        menu.popup(item)
    }

    function popupAtItem(parentItem, item) {
        menu.popup(parentItem, item)
    }
}
