import QtQuick

// Stable application-facing facade. The host injects one engine-owned
// n0metryRuntime snapshot; applications never import a provider package.
Item {
    id: root

    readonly property var _runtime:
        typeof n0metryRuntime === "undefined" ? null : n0metryRuntime
    readonly property var _defaults:
        _runtime ? _runtime.geometryDefaults : null
    readonly property var _factory:
        _runtime && _runtime.geometryProvider
            ? _runtime.geometryProvider.standardShape
            : null

    // Package defaults are read by the host from immutable defaults.json.
    // Corner smoothing is a N0metry-wide resolved input, not a provider
    // setting, and is supplied by the runtime context.
    property real cornerExtent: _defaults ? _defaults.cornerExtent : 0
    property real cornerPower: _defaults ? _defaults.cornerPower : 1
    property real cornerSmoothing:
        _runtime ? _runtime.cornerSmoothing : 0
    property real borderWidth: _defaults ? _defaults.borderWidth : 0
    property string borderAlignment:
        _defaults ? _defaults.borderAlignment : "center"

    readonly property bool providerReady:
        _factory !== null && _implementation.item !== null
    readonly property bool geometryValid:
        providerReady && _implementation.item.geometryValid
    readonly property string diagnostic: {
        if (!_runtime)
            return "The N0metry Geometry runtime context is not initialized."
        if (!_factory)
            return "The active Geometry provider has no standardShape factory."
        if (_implementation.status === Loader.Error)
            return "The Geometry provider component failed to load."
        if (!_implementation.item)
            return "The Geometry provider component has not been instantiated."
        return _implementation.item.diagnostic
    }

    readonly property string outerPathData:
        geometryValid ? _implementation.item.outerPathData : ""
    readonly property string innerPathData:
        geometryValid ? _implementation.item.innerPathData : ""
    readonly property string borderPathData:
        geometryValid ? _implementation.item.borderPathData : ""

    readonly property real effectiveCornerExtent:
        providerReady ? _implementation.item.effectiveCornerExtent : 0
    readonly property real effectiveBorderWidth:
        providerReady ? _implementation.item.effectiveBorderWidth : 0
    readonly property real effectiveInnerCornerExtent:
        providerReady ? _implementation.item.effectiveInnerCornerExtent : 0
    readonly property real effectiveOuterCornerExtent:
        providerReady ? _implementation.item.effectiveOuterCornerExtent : 0
    readonly property real approximationTolerance:
        providerReady ? _implementation.item.approximationTolerance : 0
    readonly property real sampledApproximationDeviation:
        providerReady ? _implementation.item.sampledApproximationDeviation : 0
    readonly property real g1JoinError:
        providerReady ? _implementation.item.g1JoinError : 0

    Loader {
        id: _implementation

        anchors.fill: parent
        active: root._factory !== null
        sourceComponent: root._factory
    }

    Binding {
        target: _implementation.item
        property: "width"
        value: root.width
        when: _implementation.item !== null
    }

    Binding {
        target: _implementation.item
        property: "height"
        value: root.height
        when: _implementation.item !== null
    }

    Binding {
        target: _implementation.item
        property: "cornerExtent"
        value: root.cornerExtent
        when: _implementation.item !== null
    }

    Binding {
        target: _implementation.item
        property: "cornerPower"
        value: root.cornerPower
        when: _implementation.item !== null
    }

    Binding {
        target: _implementation.item
        property: "cornerSmoothing"
        value: root.cornerSmoothing
        when: _implementation.item !== null
    }

    Binding {
        target: _implementation.item
        property: "borderWidth"
        value: root.borderWidth
        when: _implementation.item !== null
    }

    Binding {
        target: _implementation.item
        property: "borderAlignment"
        value: root.borderAlignment
        when: _implementation.item !== null
    }
}
