import QtQuick
import N0metry.Motion 1.0 as Motion

Behavior {
    id: root

    // Semantic Motion role, never a provider-specific duration/easing value.
    property string motionRole: "standard"

    enabled: Motion.Policy.enabled()

    NumberAnimation {
        duration: Motion.Policy.duration(root.motionRole)
        easing.type: Motion.Policy.easing(root.motionRole)
    }
}
