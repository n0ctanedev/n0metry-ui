import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import N0metry.Components 1.0 as Components
import N0metry.Layouts 1.0 as Layouts
import N0metry.Primitives 1.0 as Primitives
import N0metry.Runtime 1.0 as Runtime
import N0metry.Theme 1.0 as Theme

ApplicationWindow {
    id: root

    width: 640
    height: 420
    minimumWidth: 420
    minimumHeight: 320
    visible: true
    title: "N0metry — Qt Quick consumer"

    Primitives.Surface {
        anchors.fill: parent
        role: "n0.surface.background.canvas"
        padding: 28

        Layouts.Column {
            anchors.fill: parent
            spacing: 14

            Text {
                Layout.fillWidth: true
                text: "N0metry / independent Qt Quick"
                color: Theme.Palette.tokens["n0.color.text.primary"]
                       ? Theme.Palette.tokens["n0.color.text.primary"].tint1 : "white"
                font.family: Theme.Typography.role("headline").family
                font.pixelSize: Theme.Typography.role("headline").pixelSize
                font.weight: Theme.Typography.role("headline").weight
            }

            Text {
                Layout.fillWidth: true
                text: Runtime.Status.ready
                      ? "Active skin: " + Runtime.Status.activeSkin
                      : "Runtime unavailable: " + Runtime.Status.diagnostic
                color: Theme.Palette.tokens["n0.color.text.secondary"]
                       ? Theme.Palette.tokens["n0.color.text.secondary"].tint1 : "white"
                wrapMode: Text.Wrap
            }

            Components.TextField {
                id: input
                Layout.fillWidth: true
                placeholderText: "Type something"
                onAccepted: feedback.text = "Submitted: " + text
            }

            Components.Button {
                Layout.fillWidth: true
                text: "Apply"
                onClicked: feedback.text = input.text.length > 0
                           ? "Applied: " + input.text : "Enter some text first."
            }

            Text {
                id: feedback
                Layout.fillWidth: true
                text: "This window uses canonical N0metry components and the installed skin."
                color: Theme.Palette.tokens["n0.color.text.primary"]
                       ? Theme.Palette.tokens["n0.color.text.primary"].tint1 : "white"
                wrapMode: Text.Wrap
            }
        }
    }
}
