import QtQuick
import N0metry.Motion 1.0 as Motion

Behavior {
    enabled: Motion.Policy.enabled()
    NumberAnimation {
        duration: Motion.Policy.duration("standard")
        easing.type: Easing.OutCubic
    }
}
