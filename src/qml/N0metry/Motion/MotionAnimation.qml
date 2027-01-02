import QtQuick
import N0metry.Motion 1.0 as Motion

NumberAnimation {
    id: root

    // Semantic Motion role, not a provider-specific duration or easing value.
    property string motionRole: "standard"

    duration: Motion.Policy.duration(root.motionRole)
    easing.type: Motion.Policy.easing(root.motionRole)
}
