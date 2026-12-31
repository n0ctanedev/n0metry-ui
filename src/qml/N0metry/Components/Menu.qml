import QtQuick
import QtQuick.Controls as Controls
import N0metryPrivate.Components 1.0 as Private

Item {
    id: root

    default property alias contentData: menu.contentData

    signal opened()
    signal closed()

    implicitWidth: 0
    implicitHeight: 0

    Private.ComponentSfx {
        id: sfx
        controlKind: "menu"
    }

    Controls.Menu {
        id: menu

        parent: Controls.Overlay.overlay

        background: Private.SurfaceRegion {
            anchors.fill: parent
            surfaceRole: "n0.surface.overlay.popover"
        }

        onOpened: {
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
