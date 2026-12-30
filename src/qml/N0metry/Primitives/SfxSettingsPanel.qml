import QtQuick
import N0metry.Runtime 1.0 as Runtime

Item {
    id: root
    implicitWidth: 520
    implicitHeight: panel.implicitHeight
    readonly property var _runtime: typeof n0metryRuntime === "undefined" ? null : n0metryRuntime
    Loader {
        id: panel
        anchors.fill: parent
        active: root._runtime && root._runtime.sfxProvider
        sourceComponent: active ? root._runtime.sfxProvider.settingsPanel : null
        onLoaded: if (item) item.provider = root._runtime.sfxProvider
    }
}
