pragma Singleton

import QtQml

QtObject {
    readonly property var _runtime: typeof n0metryRuntime === "undefined" ? null : n0metryRuntime
    readonly property bool ready: _runtime ? _runtime.ready : false
    readonly property string activeSkin: _runtime ? _runtime.activeSkin : ""
    readonly property double generation: _runtime ? Number(_runtime.generation) : 0
    readonly property string diagnostic: _runtime ? _runtime.diagnostic : "N0metry Runtime bootstrap has not run."
}
