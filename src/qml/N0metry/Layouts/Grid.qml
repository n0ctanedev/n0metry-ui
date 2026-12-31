import QtQuick
import QtQuick.Layouts

GridLayout {
    id: root

    columns: 1
    rowSpacing: 4
    columnSpacing: 4
    layoutDirection: Qt.application.layoutDirection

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
}
