
import QtQuick



QtObject {

    id: provider



    property var settings: ({})
    property var accessibilityContext: null



    readonly property bool reducedMotion: !!(accessibilityContext && accessibilityContext.reducedMotion === true)



    function duration(role) {
        if (reducedMotion)
            return 0
        const durations = settings.durations || ({})
        const value = durations[role]
        return typeof value === "number" && Number.isFinite(value) && value >= 0 ? value : (typeof durations.standard === "number" ? durations.standard : 0)
    }



    function enabled() {
        return !reducedMotion
    }



    function easing(role) {
        if (reducedMotion)
            return Easing.Linear
        const names = settings.easing || ({})
        const easingName = names[role] || names.standard || "outQuad"
        switch (easingName) {
        case "linear":
            return Easing.Linear
        case "inCubic":
            return Easing.InCubic
        case "inOutCubic":
            return Easing.InOutCubic
        case "outCubic":
            return Easing.OutCubic
        case "inQuad":
            return Easing.InQuad
        case "inOutQuad":
            return Easing.InOutQuad
        case "outQuad":
            return Easing.OutQuad
        default:
            return Easing.OutQuad
        }
    }

}
