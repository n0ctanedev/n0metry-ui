import QtQuick
import "./qml" as Exports

QtObject {
    // Fixed provider entry point. Category identity and compatibility live
    // exclusively in metadata.json.
    readonly property Component standardShape: Component {
        Exports.StandardShape {}
    }
}
