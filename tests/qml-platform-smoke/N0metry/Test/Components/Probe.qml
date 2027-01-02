import QtQuick

// Test-only stable-facade fixture. The host supplies the selected provider's
// typed Component factory; the application-facing type imports only this
// test namespace and never imports a provider package.
Item {
    id: root

    property string label: ""
    property color accent: "transparent"
    property Component implementationFactory

    // Test-only hook: real N0metry Components receive the private Engine
    // dispatcher internally and do not expose an application-facing SFX API.
    property var testSfxDispatcher

    function dispatchTestSfxEvent(eventToken, context) {
        if (!testSfxDispatcher)
            return false
        return testSfxDispatcher.dispatch(eventToken, context || ({}))
    }

    readonly property var implementationObject: implementationLoader.item
    readonly property string providerImplementationId:
        implementationObject ? implementationObject.objectName : ""
    readonly property bool providerGeometryReady:
        implementationObject && implementationObject["geometryReady"] === true
    readonly property color providerResolvedFill:
        implementationObject && implementationObject["resolvedFill"] !== undefined
            ? implementationObject["resolvedFill"] : "transparent"
    readonly property color providerRendererFill:
        implementationObject && implementationObject["rendererFill"] !== undefined
            ? implementationObject["rendererFill"] : "transparent"
    readonly property Item providerRendererItem:
        implementationObject && implementationObject["rendererItem"] !== undefined
            ? implementationObject["rendererItem"] : null
    readonly property string providerGeometryPath:
        implementationObject && implementationObject["resolvedGeometryPath"] !== undefined
            ? implementationObject["resolvedGeometryPath"] : ""
    readonly property int providerRendererStatus:
        implementationObject && implementationObject["rendererStatus"] !== undefined
            ? implementationObject["rendererStatus"] : -1
    readonly property rect providerRendererBounds:
        implementationObject && implementationObject["rendererBounds"] !== undefined
            ? implementationObject["rendererBounds"] : Qt.rect(0, 0, 0, 0)
    readonly property real providerResolvedRadius:
        implementationObject && implementationObject["radius"] !== undefined
            ? implementationObject["radius"] : 0

    Loader {
        id: implementationLoader

        anchors.fill: parent
        sourceComponent: root.implementationFactory
    }
}
