import QtQuick
import "./data.d/qml/IconRegistry.js" as IconRegistry
import "./qml" as Exports

QtObject {
    id: provider

    readonly property var iconMap: IconRegistry.icons
    readonly property Component iconAsset: Component {
        Exports.IconAsset {
            iconMap: provider.iconMap
        }
    }

    function hasIcon(name) {
        return typeof iconMap[name] === "string" && iconMap[name].length > 0
    }
}
