import QtQuick
import QtQuick.Layouts
import Quickshell

import N0metry.Components 1.0 as Components
import N0metry.Layouts 1.0 as Layouts
import N0metry.Primitives 1.0 as Primitives
import N0metry.Runtime 1.0 as Runtime
import N0metry.Theme 1.0 as Theme

Scope {
    id: shell

    property string message: Runtime.Status.ready
                              ? "N0metry · " + Runtime.Status.activeSkin
                              : "N0metry · runtime unavailable"

    Variants {
        model: Quickshell.screens

        PanelWindow {
            required property var modelData
            screen: modelData

            anchors {
                top: true
                left: true
                right: true
            }

            implicitHeight: 48
            color: "transparent"

            Primitives.Surface {
                anchors.fill: parent
                role: "n0.surface.background.panel"
                padding: 6
                leftPadding: 12
                rightPadding: 12

                Layouts.Row {
                    anchors.fill: parent
                    spacing: 12

                    Components.Button {
                        text: shell.message
                        onClicked: shell.message = Runtime.Status.ready
                                    ? "Skin: " + Runtime.Status.activeSkin
                                    : Runtime.Status.diagnostic
                    }

                    Text {
                        text: Runtime.Status.ready
                              ? "Generation " + Runtime.Status.generation
                              : "Check the runtime diagnostic"
                        color: Theme.Palette.tokens["n0.color.text.primary"]
                               ? Theme.Palette.tokens["n0.color.text.primary"].tint1 : "white"
                        verticalAlignment: Text.AlignVCenter
                    }
                }
            }
        }
    }
}
