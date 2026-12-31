import QtQuick
import QtQuick as Quick

Item {
    id: root

    enum Direction {
        LeftToRight,
        TopToBottom
    }

    property int flowDirection: Quick.Flow.LeftToRight
    property real spacing: -1

    default property alias contentData: flow.data

    implicitWidth: flow.childrenRect.width
    implicitHeight: flow.childrenRect.height

    Quick.Flow {
        id: flow

        anchors.fill: parent
        flow: root.flowDirection
        spacing: root.spacing
    }
}
