import QtQuick
import QtTest
import N0metry.Theme 1.0 as Theme

TestCase {
    id: testCase
    name: "N0metryColorProvider"
    when: windowShown

    property var provider: providerTestHost.colorProvider
    property var baselineSettings: ({})

    readonly property var snapshots: [
        ["background.canvas", "#020202", "#020202", "#F9F8F8", "#F9F8F8"],
        ["surface.base", "#060404", "#050404", "#F6F4F4", "#F5F4F4"],
        ["surface.raised", "#0D0808", "#0C0908", "#FDFCFC", "#FDFCFC"],
        ["surface.sunken", "#010101", "#010101", "#F1EDEC", "#F0EDED"],
        ["surface.overlay", "#0A0605", "#090606", "#FAF9F9", "#FAF9F9"],
        ["text.primary", "#F1F0F0", "#F1F0F0", "#060505", "#060505"],
        ["text.secondary", "#DBD6D5", "#D9D6D5", "#1B1615", "#1A1716"],
        ["text.muted", "#CBC1BF", "#C8C2C0", "#2E2524", "#2C2625"],
        ["icon.primary", "#F1251B", "#D84F40", "#C81D14", "#B24034"],
        ["icon.secondary", "#D03226", "#B84F43", "#942118", "#82362D"],
        ["icon.muted", "#A2362A", "#8E463D", "#7A261E", "#6B342C"],
        ["border.subtle", "#472B27", "#402E2C", "#DFC9C5", "#D9CBC8"],
        ["border.strong", "#964035", "#844C43", "#D96E60", "#C37A6F"],
        ["selection.background", "#601811", "#54241E", "#F7C8C0", "#EDCBC5"],
        ["selection.foreground", "#F0EEEE", "#EFEEEE", "#060505", "#060505"],
        ["action.primary", "#FF0905", "#EA4435", "#FF0905", "#EA4435"],
        ["focus.ring", "#F4130C", "#DC4739", "#EA110A", "#D34436"],
        ["status.success", "#24AB39", "#4FA454", "#1B8D2D", "#408644"],
        ["status.warning", "#C09222", "#B6944E", "#A47C1B", "#9B7E42"],
        ["status.danger", "#F01D30", "#D84B49", "#E11C2C", "#CA4644"],
        ["status.info", "#2195E4", "#4C94CE", "#1A7BBD", "#3E7AAA"]
    ]

    function cloneSettings() {
        return JSON.parse(JSON.stringify(baselineSettings))
    }

    function withSetting(key, value) {
        const settings = cloneSettings()
        settings[key] = value
        provider.globalSettings = settings
    }

    function byteHex(value) {
        const byte = Math.round(value * 255)
        const encoded = byte.toString(16).toUpperCase()
        return encoded.length < 2 ? "0" + encoded : encoded
    }

    function colorHex(value) {
        return "#" + byteHex(value.r) + byteHex(value.g) + byteHex(value.b)
    }

    function verifySnapshot(appearance, tintIndex) {
        withSetting("appearance.mode", appearance)
        compare(Object.keys(Theme.Palette.tokens).length, 21)
        compare(Theme.Palette.tokenIds.length, 21)
        for (let i = 0; i < snapshots.length; ++i) {
            const row = snapshots[i]
            const tokenId = "n0.color." + row[0]
            verify(Theme.Palette.tokens[tokenId] !== undefined, "Missing " + tokenId)
            const token = Theme.Palette.tokens[tokenId]
            compare(colorHex(token.tint1), row[tintIndex])
            compare(colorHex(token.tint2), row[tintIndex + 1])
        }
    }

    function initTestCase() {
        verify(provider !== null)
        baselineSettings = JSON.parse(JSON.stringify(provider.globalSettings))
    }

    function init() {
        provider.globalSettings = cloneSettings()
    }

    function test_dark_and_light_n0ir_v1_snapshot() {
        verifySnapshot("dark", 1)
        verifySnapshot("light", 3)
    }

    function test_global_seed_chroma_and_neon_are_live_inputs() {
        withSetting("appearance.mode", "dark")
        var baseline = colorHex(Theme.Palette.tokens["n0.color.action.primary"].tint1)

        let settings = cloneSettings()
        settings["color.seed"] = "#00C853"
        provider.globalSettings = settings
        const seeded = colorHex(Theme.Palette.tokens["n0.color.action.primary"].tint1)
        verify(seeded !== baseline)

        settings = cloneSettings()
        settings["color.chroma"] = 0
        provider.globalSettings = settings
        const neutral = colorHex(Theme.Palette.tokens["n0.color.action.primary"].tint1)
        verify(neutral !== baseline)

        settings = cloneSettings()
        settings["color.neon"] = 0
        provider.globalSettings = settings
        const noNeon = colorHex(Theme.Palette.tokens["n0.color.action.primary"].tint1)
        verify(noNeon !== baseline)
    }

    function test_palette_is_immutable_and_exposes_typed_color_pairs() {
        const tokens = Theme.Palette.tokens
        const primary = tokens["n0.color.action.primary"]
        const tint1 = primary.tint1
        const tint2 = primary.tint2

        // Qt 6.12 exposes QColor value types to QML JavaScript as objects.
        // Validate them through Qt's QColor conversion/comparison API instead
        // of expecting JavaScript's typeof operator to return a C++ type name.
        compare(typeof tint1, "object")
        compare(typeof tint2, "object")
        verify(tint1.valid)
        verify(tint2.valid)
        verify(Qt.colorEqual(tint1, "#FF0905"))
        verify(Qt.colorEqual(tint2, "#EA4435"))
        verify(Number.isFinite(tint1.r) && Number.isFinite(tint1.g)
               && Number.isFinite(tint1.b) && Number.isFinite(tint1.a))
        verify(Number.isFinite(tint2.r) && Number.isFinite(tint2.g)
               && Number.isFinite(tint2.b) && Number.isFinite(tint2.a))

        verify(Object.isFrozen(tokens))
        verify(Object.isFrozen(primary))
        verify(Object.isFrozen(Theme.Palette.tokenIds))

        // Frozen records and the readonly Theme property must preserve both
        // the token identity and the original QColor values after attempted writes.
        try {
            primary.tint1 = Qt.color("#FFFFFF")
        } catch (error) {
        }
        try {
            tokens["n0.color.action.primary"] = ({ tint1: Qt.color("#FFFFFF"), tint2: tint2 })
        } catch (error) {
        }

        verify(tokens["n0.color.action.primary"] === primary)
        verify(Qt.colorEqual(primary.tint1, tint1))
        verify(Qt.colorEqual(primary.tint2, tint2))
    }
}
