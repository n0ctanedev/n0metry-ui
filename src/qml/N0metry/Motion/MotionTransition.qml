import QtQuick
import N0metry.Motion 1.0 as Motion

Transition {
    id: root

    // One semantic role controls the transition's provider-owned timing.
    property string motionRole: "standard"

    enabled: Motion.Policy.enabled()

    NumberAnimation {
        duration: Motion.Policy.duration(root.motionRole)
        easing.type: Motion.Policy.easing(root.motionRole)
    }
}
