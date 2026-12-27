import QtQuick
import N0metryProvider.n0ctanedev.n0ir.Material 1.0 as N0irMaterial

Item {
    property string label: ""
    property color accent: "transparent"

    readonly property string providerImplementationId:
        implementationLoader.item ? implementationLoader.item.objectName : ""

    N0irMaterial.Provider {
        id: providerEntry
    }

    Loader {
        id: implementationLoader

        anchors.fill: parent
        sourceComponent: providerEntry.surfaceImplementation
    }
}
