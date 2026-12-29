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

    readonly property string providerImplementationId:
        implementationLoader.item ? implementationLoader.item.objectName : ""
    readonly property color providerResolvedFill:
        implementationLoader.item ? implementationLoader.item["resolvedFill"] : "transparent"
    readonly property real providerResolvedRadius:
        implementationLoader.item ? implementationLoader.item["radius"] : 0

    Loader {
        id: implementationLoader

        anchors.fill: parent
        sourceComponent: root.implementationFactory
    }
}
