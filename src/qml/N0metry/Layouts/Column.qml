import QtQuick
import QtQuick.Layouts

import N0metryPrivate.Components 1.0 as Private

Item {
    id: root

    property real spacing: 4
    property alias layoutDirection: layout.layoutDirection

    default property alias contentData: layout.data

    implicitWidth: layout.implicitWidth
    implicitHeight: layout.implicitHeight

    ColumnLayout {
        id: layout

        anchors.fill: parent
        spacing: Private.DimensionScale.resolve(root.spacing, true)
        layoutDirection: Qt.application.layoutDirection
    }
}
