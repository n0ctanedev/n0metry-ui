
import QtQuick



Item {

    id: root



    property string name: ""
    property real size: 24
    property color color: "#E8EDF5"



    readonly property var _runtime: typeof n0metryRuntime === "undefined" ? null : n0metryRuntime
    readonly property var _factory: _runtime && _runtime.iconProvider ? _runtime.iconProvider.iconAsset : null
    readonly property bool available: iconLoader.item ? iconLoader.item.valid : false
    readonly property string diagnostic: iconLoader.item
        ? iconLoader.item.diagnostic : "Iconography provider unavailable."



    width: size
    height: size
    implicitWidth: size
    implicitHeight: size



    Loader {
        id: iconLoader
        anchors.fill: parent
        active: root._factory !== null
        sourceComponent: root._factory



        onLoaded: {
            if (!item)
                return
            item.name = Qt.binding(function () {
                return root.name
            })
            item.iconSize = Qt.binding(function () {
                return root.size
            })
            item.color = Qt.binding(function () {
                return root.color
            })
        }
    }

}
