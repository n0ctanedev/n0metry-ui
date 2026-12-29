import QtQuick
import QtQuick.Shapes as QuickShapes
import QtTest
import N0metry.Geometry 1.0 as Geometry

TestCase {
    id: testCase
    name: "N0metryGeometryProvider"
    when: windowShown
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
            QuickShapes.PathSvg {
                path: shape.outerPathData
            }
        }
        QuickShapes.ShapePath {
            fillRule: QuickShapes.ShapePath.WindingFill
            fillColor: "#222222"
            strokeColor: "transparent"
            QuickShapes.PathSvg {
                path: shape.borderPathData
            }
        }
    }
    NumberAnimation {
        id: powerAnimation
        target: shape
        property: "cornerPower"
        from: 0
        to: 1
        duration: 180
        easing.type: Easing.Linear
    }
    function initTestCase() {
        tryVerify(function () {
            return shape.providerReady && shape.geometryValid
        }, 3000, shape.diagnostic)
        compare(shape.cornerExtent, 12)
        compare(shape.cornerPower, 1)
        compare(shape.borderWidth, 1)
        compare(shape.borderAlignment, "center")
        compare(shape.cornerSmoothing, 0)
        verify(shape.outerPathData.length > 0)
    }
    function init() {
        shape.width = 180
        shape.height = 110
        shape.cornerExtent = 12
        shape.cornerPower = 1
        shape.cornerSmoothing = 0
        shape.borderWidth = 0
        shape.borderAlignment = "center"
    }
    function test_explicitZeroOverridesAndSharpCorner() {
        shape.cornerExtent = 0
        shape.cornerPower = 0
        shape.cornerSmoothing = 0
        shape.borderWidth = 0
        verify(shape.geometryValid, shape.diagnostic)
        compare(shape.effectiveCornerExtent, 0)
        verify(shape.outerPathData.indexOf("A ") === -1)
        verify(shape.outerPathData.indexOf("C ") === -1)
        verify(shape.outerPathData.indexOf("L ") >= 0)
    }
    function test_exactPowerEndpoints() {
        shape.cornerPower = 0
        verify(shape.geometryValid, shape.diagnostic)
        const chamfer = shape.outerPathData
        verify(chamfer.indexOf("A ") === -1)
        verify(chamfer.indexOf("C ") === -1)
        shape.cornerPower = 1
        verify(shape.geometryValid, shape.diagnostic)
        const circular = shape.outerPathData
        compare(circular.split(" A ").length - 1, 4)
        compare(circular.split(" A 12 12 0 0 1").length - 1, 4)
        verify(circular !== chamfer)
    }
    function test_intermediatePowerProgressionAndExtentIndependence() {
        shape.cornerExtent = 10
        shape.cornerPower = 0.25
        const first = shape.outerPathData
        const effectiveExtent = shape.effectiveCornerExtent
        verify(shape.geometryValid, shape.diagnostic)
        verify(first.indexOf("C ") >= 0)
        shape.cornerPower = 0.5
        const second = shape.outerPathData
        verify(shape.geometryValid, shape.diagnostic)
        verify(second !== first)
        shape.cornerPower = 0.75
        const third = shape.outerPathData
        verify(shape.geometryValid, shape.diagnostic)
        verify(third !== second)
        compare(shape.effectiveCornerExtent, effectiveExtent)
        verify(shape.sampledApproximationDeviation <= shape.approximationTolerance)
    }
    function test_smoothingChangesOnlyTheCornerJoins() {
        shape.cornerPower = 0.5
        shape.cornerSmoothing = 0
        const unsmoothed = shape.outerPathData
        const baseExtent = shape.effectiveCornerExtent
        shape.cornerSmoothing = 0.12
        verify(shape.geometryValid, shape.diagnostic)
        const smoothed = shape.outerPathData
        verify(smoothed !== unsmoothed)
        verify(smoothed.indexOf("C ") >= 0)
        verify(unsmoothed.indexOf("M 12 0 L 168 0") === 0)
        verify(smoothed.indexOf("M 12 0 L 168 0") === 0)
        compare(shape.effectiveCornerExtent, baseExtent)
        compare(shape.cornerPower, 0.5)
        verify(shape.g1JoinError <= 1e-9, "Cubic joins must retain their analytic endpoint tangents.")
        shape.cornerSmoothing = 0
        shape.cornerPower = 0
        shape.cornerSmoothing = 0.12
        verify(shape.geometryValid, shape.diagnostic)
        verify(shape.g1JoinError <= 1e-9)
    }
    function test_dynamicResizeAndSmallSizeProportionalConstraint() {
        shape.cornerExtent = 40
        shape.width = 180
        shape.height = 110
        const largePath = shape.outerPathData
        compare(shape.effectiveCornerExtent, 40)
        shape.width = 40
        shape.height = 30
        verify(shape.geometryValid, shape.diagnostic)
        compare(shape.effectiveCornerExtent, 15)
        verify(shape.outerPathData !== largePath)
        shape.cornerSmoothing = 0.1
        verify(shape.geometryValid, shape.diagnostic)
        compare(shape.effectiveCornerExtent, 15)
        shape.width = 180
        shape.height = 110
        shape.cornerSmoothing = 0
        verify(shape.geometryValid, shape.diagnostic)
        compare(shape.effectiveCornerExtent, 40)
    }
    function test_trueParallelOffsetsAndBorderAlignment() {
        shape.cornerPower = 1
        shape.borderWidth = 6
        shape.borderAlignment = "inside"
        verify(shape.geometryValid, shape.diagnostic)
        compare(shape.effectiveInnerCornerExtent, 6)
        compare(shape.effectiveOuterCornerExtent, 12)
        compare(shape.borderPathData.split("M ").length - 1, 2)
        compare(shape.borderPathData.split(" A ").length - 1, 8)
        shape.borderAlignment = "center"
        verify(shape.geometryValid, shape.diagnostic)
        compare(shape.effectiveInnerCornerExtent, 9)
        compare(shape.effectiveOuterCornerExtent, 15)
        verify(shape.borderPathData.indexOf("M 12 -3") === 0)
        verify(shape.borderPathData.indexOf("M 3 12") > 0)
        compare(shape.g1JoinError, 0)
        shape.borderAlignment = "outside"
        verify(shape.geometryValid, shape.diagnostic)
        compare(shape.effectiveInnerCornerExtent, 12)
        compare(shape.effectiveOuterCornerExtent, 18)
    }
    function test_exactChamferOffsetAndUnsupportedIntermediateOffset() {
        shape.cornerPower = 0
        shape.borderWidth = 4
        shape.borderAlignment = "inside"
        verify(shape.geometryValid, shape.diagnostic)
        const expectedExtent = 12 - (2 - Math.SQRT2) * 4
        verify(Math.abs(shape.effectiveInnerCornerExtent - expectedExtent) < 1e-6)
        verify(shape.borderPathData.length > 0)
        shape.cornerPower = 0.5
        verify(!shape.geometryValid)
        verify(shape.diagnostic.indexOf("True border offsets") >= 0)
        compare(shape.outerPathData, "")
        compare(shape.borderPathData, "")
    }
    function test_insideBorderThicknessIsProportionallyConstrained() {
        shape.cornerPower = 1
        shape.borderWidth = 120
        shape.borderAlignment = "center"
        verify(shape.geometryValid, shape.diagnostic)
        verify(shape.effectiveBorderWidth > 0)
        verify(shape.effectiveBorderWidth < 120)
        verify(shape.borderPathData.length > 0)
    }
    function test_degenerateChamferBorderOffsetIsRejected() {
        shape.width = 40
        shape.height = 30
        shape.cornerExtent = 15
        shape.cornerPower = 0
        shape.borderWidth = 2
        shape.borderAlignment = "outside"
        verify(!shape.geometryValid)
        verify(shape.diagnostic.indexOf("no straight edge segment") >= 0)
        compare(shape.borderPathData, "")
    }
    function test_invalidInputsAreRejectedWithoutPublishingPaths() {
        shape.cornerPower = 1.01
        verify(!shape.geometryValid)
        compare(shape.outerPathData, "")
        shape.cornerPower = 1
        shape.cornerExtent = -1
        verify(!shape.geometryValid)
        compare(shape.outerPathData, "")
        shape.cornerExtent = 12
        shape.borderWidth = -2
        verify(!shape.geometryValid)
        shape.borderWidth = 0
        shape.cornerSmoothing = 0.3
        verify(!shape.geometryValid)
        shape.cornerSmoothing = 0
        shape.borderAlignment = "miter"
        verify(!shape.geometryValid)
        shape.borderAlignment = "center"
        shape.width = 0
        verify(!shape.geometryValid)
    }
    function test_staticShapeAndBorderRendering() {
        shape.cornerPower = 0.5
        shape.borderWidth = 0
        verify(shape.geometryValid, shape.diagnostic)
        const intermediateStarted = Date.now()
        verify(waitForRendering(renderer, 5000))
        const intermediateElapsed = Date.now() - intermediateStarted
        console.log("M12_GEOMETRY_RENDER backend=software-offscreen case=intermediate elapsed_ms=" + intermediateElapsed)
        shape.cornerPower = 1
        shape.borderWidth = 5
        shape.borderAlignment = "center"
        verify(shape.geometryValid, shape.diagnostic)
        const borderStarted = Date.now()
        verify(waitForRendering(renderer, 5000))
        const borderElapsed = Date.now() - borderStarted
        console.log("M12_GEOMETRY_RENDER backend=software-offscreen case=circular-border elapsed_ms=" + borderElapsed)
    }
    function test_animatedPowerChanges() {
        shape.cornerPower = 0
        const animationStarted = Date.now()
        powerAnimation.start()
        tryVerify(function () {
            return !powerAnimation.running
        }, 3000)
        const animationElapsed = Date.now() - animationStarted
        console.log("M12_GEOMETRY_ANIMATION backend=software-offscreen elapsed_ms=" + animationElapsed)
        compare(shape.cornerPower, 1)
        verify(shape.geometryValid, shape.diagnostic)
    }
    function test_repeatedRegenerationMeasurement() {
        const roundDurations = []
        const generatedPerRound = 256
        for (let round = 0; round < 3; ++round) {
            const started = Date.now()
            for (let index = 0; index < generatedPerRound; ++index) {
                shape.width = 150 + (index % 11)
                shape.height = 90 + (index % 7)
                shape.cornerPower = 0.1 + (index % 8) * 0.1
                shape.cornerExtent = 9 + (index % 5)
                const path = shape.outerPathData
                verify(shape.geometryValid, shape.diagnostic)
                verify(path.length > 0)
            }
            roundDurations.push(Date.now() - started)
        }
        const orderedDurations = roundDurations.slice().sort(function (a, b) {
            return a - b
        })
        const medianMs = orderedDurations[1]
        const maxMs = orderedDurations[2]
        console.log("M12_GEOMETRY_REGEN backend=software-offscreen" + " samples=" + generatedPerRound + " rounds=" + roundDurations.join(",") + " median_ms=" + medianMs + " max_ms=" + maxMs)
        compare(roundDurations.length, 3)
    }
}
