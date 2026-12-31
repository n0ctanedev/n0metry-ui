import QtQuick
import N0metryPrivate.Components 1.0 as Private

Item {
    id: root

    enum Orientation {
        Horizontal,
        Vertical
    }

    property int orientation: Divider.Horizontal
    property string role: "n0.surface.frame.subtle"
    property real inset: 0

    readonly property var runtime: typeof n0metryRuntime === "undefined" ? null : n0metryRuntime
    readonly property real providerThickness: {
        const geometry = runtime && runtime.geometryProvider
        const settings = geometry ? geometry.settings : null
        const surfaceProfiles = settings ? settings.surfaceProfiles : null
        const profileId = surfaceProfiles ? surfaceProfiles[role] : ""
        const profiles = settings ? settings.profiles : null
        const profile = profileId && profiles ? profiles[profileId] : null
        const width = profile && Number.isFinite(profile.borderWidth) ? profile.borderWidth : 0
        return Math.max(0, width)
    }

    readonly property bool roleValid:
        role === "n0.surface.frame.subtle"
        || role === "n0.surface.frame.default"
        || role === "n0.surface.frame.strong"

    implicitWidth: orientation === Divider.Horizontal ? 0 : providerThickness
    implicitHeight: orientation === Divider.Horizontal ? providerThickness : 0

    Private.SurfaceRegion {
        anchors.fill: parent
        anchors.leftMargin: root.orientation === Divider.Horizontal ? root.inset : 0
        anchors.rightMargin: root.orientation === Divider.Horizontal ? root.inset : 0
        anchors.topMargin: root.orientation === Divider.Vertical ? root.inset : 0
        anchors.bottomMargin: root.orientation === Divider.Vertical ? root.inset : 0
        surfaceRole: root.roleValid ? root.role : ""
    }
}
