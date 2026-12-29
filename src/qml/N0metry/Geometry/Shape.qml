import QtQuick

// Application-facing facade; provider owns visual styling.

Item {
    id: root

    readonly property var _runtime: typeof n0metryRuntime === "undefined" ? null : n0metryRuntime
    readonly property var _factory: _runtime && _runtime.geometryProvider ? _runtime.geometryProvider.standardShape : null

    readonly property bool providerReady: _factory !== null && _implementation.item !== null
    readonly property bool geometryValid: providerReady && _implementation.item.geometryValid
    readonly property string diagnostic: {
        if (!_runtime)
            return "The N0metry Geometry runtime context is not initialized."
        if (!_factory)
            return "The active Geometry provider has no standardShape factory."
        if (_implementation.status === Loader.Error)
            return "The Geometry provider component failed to load: "
                + (_factory ? _factory.errorString() : "no factory")
        if (_implementation.status === Loader.Loading)
            return "The Geometry provider component is still loading."
        if (!_implementation.item)
            return "The Geometry provider component has not been instantiated (Loader status "
                + _implementation.status + ")."
        return _implementation.item.diagnostic
    }

    // Provider-computed, read-only outputs. No shape-specific setter exists.
    readonly property string outerPathData: geometryValid ? _implementation.item.outerPathData : ""
    readonly property string innerPathData: geometryValid ? _implementation.item.innerPathData : ""
    readonly property string borderPathData: geometryValid ? _implementation.item.borderPathData : ""

    Loader {
        id: _implementation
        anchors.fill: parent
        active: root._factory !== null
        sourceComponent: root._factory
    }
}
