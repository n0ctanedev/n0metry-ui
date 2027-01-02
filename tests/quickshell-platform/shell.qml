import QtQuick
import Quickshell
import Quickshell.Io

import N0metry.Components 1.0 as Components
import N0metry.Layouts 1.0 as Layouts
import N0metry.Primitives 1.0 as Primitives
import N0metry.Runtime 1.0 as Runtime
import N0metry.Theme 1.0 as Theme

Scope {
    id: root

    Variants {
        id: panelVariants
        model: Quickshell.screens

        PanelWindow {
            required property var modelData

            screen: modelData
            visible: true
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
                        text: "N0metry / " + modelData.name
                        onClicked: root.lastInteraction = modelData.name
                    }

                    Text {
                        text: Runtime.Status.ready
                              ? "Skin: " + Runtime.Status.activeSkin
                              : "Runtime is initializing"
                        color: Theme.Palette.tokens["n0.color.text.primary"]
                               ? Theme.Palette.tokens["n0.color.text.primary"].tint1 : "white"
                        verticalAlignment: Text.AlignVCenter
                    }
                }
            }
        }
    }

    property string lastInteraction: ""

    IpcHandler {
        target: "n0metry-m17"

        function getScreenCount(): int {
            return Quickshell.screens.length
        }

        function getPanelCount(): int {
            return panelVariants.instances.length
        }

        function getRuntimeReady(): bool {
            return Runtime.Status.ready
        }

        function getActiveSkin(): string {
            return Runtime.Status.activeSkin
        }

        function getLastInteraction(): string {
            return root.lastInteraction
        }
    }
}
