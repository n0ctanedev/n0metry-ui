import QtQuick
import QtQuick.Layouts

import N0metryPrivate.Components 1.0 as Private

Item {
    id: root

    property int columns: 1
    property real rowSpacing: 4
    property real columnSpacing: 4
    property alias layoutDirection: layout.layoutDirection

    default property alias contentData: layout.data

    implicitWidth: layout.implicitWidth
    implicitHeight: layout.implicitHeight

    onColumnsChanged: {
        if (columns < 1)
            columns = 1
    }

    onRowSpacingChanged: {
        if (rowSpacing < 0)
            rowSpacing = 0
    }

    onColumnSpacingChanged: {
        if (columnSpacing < 0)
            columnSpacing = 0
    }

    GridLayout {
        id: layout

        anchors.fill: parent
        columns: root.columns
        rowSpacing: Private.DimensionScale.resolve(root.rowSpacing, true)
        columnSpacing: Private.DimensionScale.resolve(root.columnSpacing, true)
        layoutDirection: Qt.application.layoutDirection
    }
}
