import QtQuick

import QtQuick.Shapes as QuickShapes

import QtTest

import N0metry.Geometry 1.0 as Geometry

TestCase {
    id: testCase

    Component {
        id: multiInstanceSurfaceComponent

        Item {
            id: multiInstanceSurface
            property alias geometry: multiInstanceGeometry
            property alias renderer: multiInstanceRenderer

            Geometry.Shape {
                id: multiInstanceGeometry
                anchors.fill: parent
            }

            QuickShapes.Shape {
                id: multiInstanceRenderer
                anchors.fill: parent

                QuickShapes.ShapePath {
                    fillColor: "#9bc9ef"
                    strokeColor: "#294f70"
                    strokeWidth: 1

                    QuickShapes.PathSvg {
                        path: multiInstanceGeometry.outerPathData
                    }
                }
            }
        }
    }

    name: "N0metryGeometryProvider"
    when: windowShown

    property var provider: providerTestHost.geometryProvider
    property var baselineSettings: ({})

    readonly property var canonicalSurfaceRoles: ["n0.surface.background.canvas", "n0.surface.background.content", "n0.surface.background.panel", "n0.surface.background.raised", "n0.surface.background.sunken", "n0.surface.overlay.scrim", "n0.surface.overlay.modal", "n0.surface.overlay.popover", "n0.surface.overlay.tooltip", "n0.surface.overlay.notification", "n0.surface.interactive.primary", "n0.surface.interactive.secondary", "n0.surface.interactive.quiet", "n0.surface.interactive.destructive", "n0.surface.frame.subtle", "n0.surface.frame.default", "n0.surface.frame.strong", "n0.surface.frame.focus", "n0.surface.feedback.success", "n0.surface.feedback.warning", "n0.surface.feedback.danger", "n0.surface.feedback.information", "n0.surface.selection.selected", "n0.surface.selection.highlighted", "n0.surface.selection.range"]

    Geometry.Shape {
        id: shape
        x: 12
        y: 12
        width: 180
        height: 110
    }

    QuickShapes.Shape {
        id: renderer
        x: 210
        y: 12
        width: shape.width
        height: shape.height

        QuickShapes.ShapePath {
            fillRule: QuickShapes.ShapePath.WindingFill
            fillColor: "#ffffff"
            strokeColor: "transparent"
            PathSvg {
                path: shape.outerPathData
            }
        }
        QuickShapes.ShapePath {
            fillRule: QuickShapes.ShapePath.WindingFill
            fillColor: "#222222"
            strokeColor: "transparent"
            PathSvg {
                path: shape.borderPathData
            }
        }
    }

    NumberAnimation {
        id: widthAnimation
        target: shape
        property: "width"
        from: 180
        to: 220
        duration: 180
        easing.type: Easing.Linear
    }

    function cloneSettings(value) {
        return JSON.parse(JSON.stringify(value))
    }

    function updateSelectedProfile(overrides) {
        const settings = cloneSettings(provider.settings)
        const profile = settings.profiles[settings.defaultProfile]
        Object.keys(overrides).forEach(function (key) {
            profile[key] = overrides[key]
        })
        provider.settings = settings
    }

    function setDefaultProfile(profileId) {
        const settings = cloneSettings(baselineSettings)
        settings.defaultProfile = profileId
        provider.settings = settings
    }

    function initTestCase() {
        verify(provider !== null)
        verify(provider.settingsMetadata !== null)
        compare(provider.settingsMetadata.schemaVersion, 1)
        baselineSettings = cloneSettings(provider.settings)

        compare(shape.width, 180)
        compare(shape.height, 110)
    }

    function init() {
        provider.settings = cloneSettings(baselineSettings)
        shape.width = 180
        shape.height = 110
    }

    function test_publicFacadeExposesUniversalItemInputsOnly() {
        tryVerify(function () {
            return shape.providerReady && shape.geometryValid
        }, 3000, "Provider ready=" + shape.providerReady + ", valid=" + shape.geometryValid + ", diagnostic=" + shape.diagnostic)
        verify(shape.providerReady)
        verify(shape.geometryValid, shape.diagnostic)
        compare(shape.width, 180)
        compare(shape.height, 110)
        verify(shape.outerPathData.length > 0)
        for (const propertyName of ["cornerExtent", "cornerPower", "cornerSmoothing", "borderWidth", "borderAlignment"])
            compare(shape[propertyName], undefined)
        compare(typeof shape.width, "number")
        compare(typeof shape.height, "number")
        compare(typeof shape.implicitWidth, "number")
        compare(typeof shape.implicitHeight, "number")
        verify(shape.outerPathData.length > 0)
        for (const propertyName of ["cornerExtent", "cornerPower", "cornerSmoothing", "borderWidth", "borderAlignment"])
            compare(shape[propertyName], undefined)
    }

    function test_providerOwnsRoundedAndSquareProfiles() {
        const rounded = shape.outerPathData
        setDefaultProfile("square")
        verify(shape.geometryValid, shape.diagnostic)
        const square = shape.outerPathData
        verify(square !== rounded)
        verify(square.indexOf(" A ") === -1)
        verify(square.indexOf(" C ") === -1)
        setDefaultProfile("rounded")
        verify(shape.geometryValid, shape.diagnostic)
        compare(shape.outerPathData, rounded)
    }

    function test_allCanonicalSurfaceRolesHaveProviderProfiles() {
        compare(Object.keys(baselineSettings.surfaceProfiles).length, 25)
        for (let index = 0; index < canonicalSurfaceRoles.length; ++index) {
            const role = canonicalSurfaceRoles[index]
            const surface = provider.surfaceShape.createObject(testCase, {
                width: 180,
                height: 110,
                surfaceRole: role
            })
            verify(surface !== null, "Could not create Geometry for " + role)
            verify(surface.geometryValid, role + ": " + surface.diagnostic)
            verify(surface.outerPathData.length > 0)
            surface.destroy()
        }
    }

    function test_providerRoleMappingCanChooseSquareOrRounded() {
        const square = provider.surfaceShape.createObject(testCase, {
            width: 180,
            height: 110,
            surfaceRole: "n0.surface.overlay.scrim"
        })
        verify(square.geometryValid, square.diagnostic)
        verify(square.outerPathData.indexOf(" A ") === -1)
        square.destroy()

        const rounded = provider.surfaceShape.createObject(testCase, {
            width: 180,
            height: 110,
            surfaceRole: "n0.surface.background.panel"
        })
        verify(rounded.geometryValid, rounded.diagnostic)
        verify(rounded.outerPathData.indexOf(" A ") >= 0)
        rounded.destroy()
    }

    function test_exactEndpointProfilesAreProviderSettings() {
        updateSelectedProfile({
            cornerPower: 0,
            borderWidth: 0
        })
        verify(shape.geometryValid, shape.diagnostic)
        const chamfer = shape.outerPathData
        verify(chamfer.indexOf(" A ") === -1)
        verify(chamfer.indexOf(" C ") === -1)

        updateSelectedProfile({
            cornerPower: 1
        })
        verify(shape.geometryValid, shape.diagnostic)
        const circular = shape.outerPathData
        compare(circular.split(" A ").length - 1, 4)
        verify(circular !== chamfer)
    }

    function test_intermediatePowerProgressionAndExtentIndependence() {
        updateSelectedProfile({
            cornerExtent: 10,
            cornerPower: 0.25,
            borderWidth: 0
        })
        const first = shape.outerPathData
        updateSelectedProfile({
            cornerPower: 0.5
        })
        const second = shape.outerPathData
        updateSelectedProfile({
            cornerPower: 0.75
        })
        const third = shape.outerPathData
        verify(shape.geometryValid, shape.diagnostic)
        verify(first !== second)
        verify(second !== third)
    }

    function test_providerOwnedSmoothingChangesOnlyCornerJoins() {
        updateSelectedProfile({
            cornerPower: 0.5,
            cornerSmoothing: 0,
            borderWidth: 0
        })
        const sharp = shape.outerPathData
        updateSelectedProfile({
            cornerSmoothing: 0.12
        })
        verify(shape.geometryValid, shape.diagnostic)
        const smooth = shape.outerPathData
        verify(smooth !== sharp)
        verify(smooth.indexOf(" C ") >= 0)
        verify(smooth.indexOf("M 12 0 L 168 0") === 0)
    }

    function test_resizingRecomputesGeometryAndConstrainsSmallSizes() {
        updateSelectedProfile({
            cornerExtent: 40,
            borderWidth: 0
        })
        const large = shape.outerPathData
        shape.width = 40
        shape.height = 30
        verify(shape.geometryValid, shape.diagnostic)
        verify(shape.outerPathData !== large)
        shape.width = 180
        shape.height = 110
        verify(shape.geometryValid, shape.diagnostic)
        compare(shape.outerPathData, large)
    }

    function test_trueOffsetsAndBorderAlignmentAreProviderOwned() {
        updateSelectedProfile({
            cornerPower: 1,
            borderWidth: 6,
            borderAlignment: "inside"
        })
        verify(shape.geometryValid, shape.diagnostic)
        const inside = shape.borderPathData
        updateSelectedProfile({
            borderAlignment: "center"
        })
        verify(shape.geometryValid, shape.diagnostic)
        const centered = shape.borderPathData
        verify(centered !== inside)
        updateSelectedProfile({
            borderAlignment: "outside"
        })
        verify(shape.geometryValid, shape.diagnostic)
        verify(shape.borderPathData !== centered)
    }

    function test_chamferOffsetAndUnsupportedIntermediateOffset() {
        updateSelectedProfile({
            cornerPower: 0,
            borderWidth: 4,
            borderAlignment: "inside"
        })
        verify(shape.geometryValid, shape.diagnostic)
        verify(shape.borderPathData.length > 0)
        updateSelectedProfile({
            cornerPower: 0.5
        })
        verify(!shape.geometryValid)
        verify(shape.diagnostic.indexOf("True border offsets") >= 0)
        compare(shape.outerPathData, "")
        compare(shape.borderPathData, "")
    }

    function test_invalidProviderValuesFailClosed() {
        updateSelectedProfile({
            cornerPower: 1.01
        })
        verify(!shape.geometryValid)
        compare(shape.outerPathData, "")
        updateSelectedProfile({
            cornerPower: 1,
            borderWidth: -2
        })
        verify(!shape.geometryValid)
        compare(shape.borderPathData, "")
    }

    function test_unmappedSurfaceRoleFailsClosed() {
        const surface = provider.surfaceShape.createObject(testCase, {
            width: 180,
            height: 110,
            surfaceRole: "n0.surface.private.not-real"
        })
        verify(surface !== null)
        verify(!surface.geometryValid)
        verify(surface.diagnostic.indexOf("no profile") >= 0)
        compare(surface.outerPathData, "")
        surface.destroy()
    }

    function test_staticShapeAndBorderRendering() {
        updateSelectedProfile({
            cornerPower: 0.5,
            borderWidth: 0
        })
        verify(shape.geometryValid, shape.diagnostic)
        const start = Date.now()
        verify(waitForRendering(renderer, 5000))
        console.log("M12_GEOMETRY_RENDER backend=software-offscreen case=intermediate elapsed_ms=" + (Date.now() - start))

        updateSelectedProfile({
            cornerPower: 1,
            borderWidth: 5,
            borderAlignment: "center"
        })
        verify(shape.geometryValid, shape.diagnostic)
        const borderStart = Date.now()
        verify(waitForRendering(renderer, 5000))
        console.log("M12_GEOMETRY_RENDER backend=software-offscreen case=circular-border elapsed_ms=" + (Date.now() - borderStart))
    }

    function test_animatedDimensionsChangeProviderGeometry() {
        const before = shape.outerPathData
        widthAnimation.start()
        tryVerify(function () {
            return !widthAnimation.running
        }, 3000)
        compare(shape.width, 220)
        verify(shape.geometryValid, shape.diagnostic)
        verify(shape.outerPathData !== before)
    }


    function test_multiInstanceSceneCreationMeasurement() {
        updateSelectedProfile({
            cornerPower: 0.5,
            borderWidth: 0
        })

        const instanceCount = 20
        const roundCount = 3
        const creationSamples = []
        const renderSamples = []
        const destructionSamples = []

        for (let round = 0; round < roundCount; ++round) {
            const instances = []
            const creationStart = Date.now()

            for (let index = 0; index < instanceCount; ++index) {
                const instance = multiInstanceSurfaceComponent.createObject(testCase, {
                    x: 12 + (index % 4) * 72,
                    y: 150 + Math.floor(index / 4) * 48,
                    width: 64,
                    height: 40
                })
                verify(instance !== null, "Multi-instance geometry component creation failed.")
                instances.push(instance)
            }

            creationSamples.push(Date.now() - creationStart)
            tryVerify(function () {
                return instances.every(function (instance) {
                    return instance.geometry.geometryValid
                        && instance.geometry.outerPathData.length > 0
                })
            }, 5000)

            const renderStart = Date.now()
            verify(waitForRendering(instances[0].renderer, 5000))
            renderSamples.push(Date.now() - renderStart)

            const destructionStart = Date.now()
            for (let index = 0; index < instances.length; ++index)
                instances[index].destroy()
            wait(0)
            destructionSamples.push(Date.now() - destructionStart)
        }

        function median(values) {
            const sorted = values.slice().sort(function (a, b) {
                return a - b
            })
            return sorted[Math.floor(sorted.length / 2)]
        }

        console.log(
            "M17_GEOMETRY_SCENE backend=software-offscreen"
            + " instances=" + instanceCount
            + " rounds=" + roundCount
            + " create_ms=" + creationSamples.join(",")
            + " create_median_ms=" + median(creationSamples)
            + " render_ms=" + renderSamples.join(",")
            + " render_median_ms=" + median(renderSamples)
            + " destroy_ms=" + destructionSamples.join(",")
            + " destroy_median_ms=" + median(destructionSamples)
        )
    }

    function test_repeatedDimensionRegenerationMeasurement() {
        const rounds = []
        for (let round = 0; round < 3; ++round) {
            const start = Date.now()
            for (let index = 0; index < 256; ++index) {
                shape.width = 150 + (index % 11)
                shape.height = 90 + (index % 7)
                verify(shape.geometryValid, shape.diagnostic)
                verify(shape.outerPathData.length > 0)
            }
            rounds.push(Date.now() - start)
        }
        const ordered = rounds.slice().sort(function (a, b) {
            return a - b
        })
        console.log("M12_GEOMETRY_REGEN backend=software-offscreen samples=256 rounds=" + rounds.join(",") + " median_ms=" + ordered[1] + " max_ms=" + ordered[2])
        compare(rounds.length, 3)
    }
}
