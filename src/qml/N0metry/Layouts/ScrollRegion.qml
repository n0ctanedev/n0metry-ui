import QtQuick

Item {
    id: root

    property bool horizontalScrollingEnabled: false
    property bool verticalScrollingEnabled: true
    property bool interactive: true
    property alias contentX: viewport.contentX
    property alias contentY: viewport.contentY

    default property alias contentData: contentRoot.data

    readonly property real contentWidth: viewport.contentWidth
    readonly property real contentHeight: viewport.contentHeight

    implicitWidth: viewport.implicitWidth
    implicitHeight: viewport.implicitHeight

    Accessible.role: Accessible.Pane
    Accessible.focusable: enabled
    Accessible.focused: viewport.activeFocus

    Flickable {
        id: viewport
        objectName: "n0metry-scroll-region-viewport"

        anchors.fill: parent
        clip: true
        interactive: root.interactive && (root.horizontalScrollingEnabled || root.verticalScrollingEnabled)
        activeFocusOnTab: true
        flickableDirection: {
            if (root.horizontalScrollingEnabled && root.verticalScrollingEnabled)
                return Flickable.AutoFlickDirection
            if (root.horizontalScrollingEnabled)
                return Flickable.HorizontalFlick
            if (root.verticalScrollingEnabled)
                return Flickable.VerticalFlick
            return Flickable.AutoFlickDirection
        }
        contentWidth: contentRoot.width
        contentHeight: contentRoot.height
        boundsBehavior: Flickable.StopAtBounds
        focus: true

        Item {
            id: contentRoot

            width: Math.max(viewport.width, childrenRect.width)
            height: Math.max(viewport.height, childrenRect.height)
        }

        Keys.onPressed: function (event) {
            switch (event.key) {
            case Qt.Key_Left:
                if (root.horizontalScrollingEnabled) {
                    contentX = Math.max(0, contentX - width)
                    event.accepted = true
                }
                break
            case Qt.Key_Right:
                if (root.horizontalScrollingEnabled) {
                    contentX = Math.min(contentWidth - width, contentX + width)
                    event.accepted = true
                }
                break
            case Qt.Key_PageDown:
            case Qt.Key_Down:
                if (root.verticalScrollingEnabled) {
                    contentY = Math.min(contentHeight - height, contentY + height)
                    event.accepted = true
                }
                break
            case Qt.Key_PageUp:
            case Qt.Key_Up:
                if (root.verticalScrollingEnabled) {
                    contentY = Math.max(0, contentY - height)
                    event.accepted = true
                }
                break
            case Qt.Key_Home:
                if (root.verticalScrollingEnabled) {
                    contentY = 0
                    event.accepted = true
                }
                break
            case Qt.Key_End:
                if (root.verticalScrollingEnabled) {
                    contentY = Math.max(0, contentHeight - height)
                    event.accepted = true
                }
                break
            default:
                break
            }
        }
    }
}
