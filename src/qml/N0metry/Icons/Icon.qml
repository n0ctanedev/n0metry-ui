import QtQuick

Item {
    id: root
    property string name: ""
    property real size: 24
    property color color: "#E8EDF5"
    readonly property var _runtime: typeof n0metryRuntime === "undefined" ? null : n0metryRuntime
    readonly property var _factory: _runtime && _runtime.iconProvider ? _runtime.iconProvider.iconAsset : null
    width: size
    height: size
    Loader {
        anchors.fill: parent
        active: root._factory !== null
        sourceComponent: root._factory
        onLoaded: {
            if (item) {
                item.name = root.name
                item.iconSize = root.size
                item.color = root.color
            }
        }
    }
}
