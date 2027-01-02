import QtQuick
import QtQuick as Quick

import N0metryPrivate.Components 1.0 as Private

Item {
    id: root

    enum Direction {
        LeftToRight,
        TopToBottom
    }

    property int flowDirection: Quick.Flow.LeftToRight
    property real spacing: 4

    onFlowDirectionChanged: {
        if (flowDirection !== Direction.LeftToRight && flowDirection !== Direction.TopToBottom)
            flowDirection = Direction.LeftToRight
    }

    onSpacingChanged: {
        if (spacing < 0)
            spacing = 0
    }

    default property alias contentData: flow.data

    implicitWidth: flow.childrenRect.width
    implicitHeight: flow.childrenRect.height

    Quick.Flow {
        id: flow

        anchors.fill: parent
        flow: root.flowDirection
        spacing: Private.DimensionScale.resolve(root.spacing, true)
    }
}
