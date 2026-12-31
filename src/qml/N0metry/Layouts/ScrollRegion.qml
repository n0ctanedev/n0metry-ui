import QtQuick

Item {
    id: root

    property bool horizontalScrollingEnabled: false
    property bool verticalScrollingEnabled: true
    property bool interactive: true

    default property alias contentData: viewport.contentData

    readonly property real contentWidth: viewport.contentWidth
    readonly property real contentHeight: viewport.contentHeight

    implicitWidth: viewport.implicitWidth
    implicitHeight: viewport.implicitHeight

    Flickable {
        id: viewport

        anchors.fill: parent
        clip: true
        interactive: root.interactive
        flickableDirection: {
            if (root.horizontalScrollingEnabled && root.verticalScrollingEnabled)
                return Flickable.AutoFlickDirection
            if (root.horizontalScrollingEnabled)
                return Flickable.HorizontalFlick
            if (root.verticalScrollingEnabled)
                return Flickable.VerticalFlick
            return Flickable.AutoFlickDirection
        }
        contentWidth: Math.max(width, childrenRect.width)
        contentHeight: Math.max(height, childrenRect.height)
        boundsBehavior: Flickable.StopAtBounds
        focus: true

        Keys.onPressed: function(event) {
            if (!root.interactive)
                return
            switch (event.key) {
            case Qt.Key_PageDown:
                if (root.verticalScrollingEnabled) {
                    contentY = Math.min(contentHeight - height, contentY + height)
                    event.accepted = true
                }
                break
            case Qt.Key_PageUp:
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
