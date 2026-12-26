import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Shapes

Item {
    id: root

    objectName: "platformSurface"
    width: 320
    height: 120

    property alias buttonText: actionButton.text

    ColumnLayout {
        anchors.fill: parent
        spacing: 8

        Button {
            id: actionButton

            text: "N0metry QML platform smoke"
        }

        Shape {
            Layout.fillWidth: true
            Layout.preferredHeight: 24

            ShapePath {
                fillColor: "#00E5FF"
                strokeWidth: 0
                startX: 0
                startY: 0

                PathLine {
                    x: 120
                    y: 0
                }
                PathLine {
                    x: 120
                    y: 24
                }
                PathLine {
                    x: 0
                    y: 24
                }
                PathLine {
                    x: 0
                    y: 0
                }
            }
        }
    }
}
