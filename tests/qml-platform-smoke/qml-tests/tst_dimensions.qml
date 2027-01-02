import QtQuick
import QtTest

import N0metryPrivate.Components 1.0 as Private

TestCase {
    name: "N0metryDimensionScale"

    function test_uiScaleAndDensityComposeExactlyOnce() {
        const comfortable = {
            "ui.scale": 100,
            "density.mode": "comfortable",
            "text.scale": 150
        }
        const compact = {
            "ui.scale": 100,
            "density.mode": "compact",
            "text.scale": 150
        }
        const spacious = {
            "ui.scale": 100,
            "density.mode": "spacious",
            "text.scale": 150
        }

        fuzzyCompare(Private.DimensionScale.resolve(4, true, comfortable), 4, 0.001)
        fuzzyCompare(Private.DimensionScale.resolve(4, true, compact), 3.5, 0.001)
        fuzzyCompare(Private.DimensionScale.resolve(4, true, spacious), 4.5, 0.001)
    }

    function test_uiScalePrecedesDensityAndPreservesFractions() {
        const context = {
            "ui.scale": 125,
            "density.mode": "compact",
            "text.scale": 200
        }

        fuzzyCompare(Private.DimensionScale.resolve(4, true, context), 4.375, 0.001)
        fuzzyCompare(Private.DimensionScale.resolve(4, false, context), 5, 0.001)
    }

    function test_nonAdjustableDimensionsIgnoreDensityAndTextScale() {
        const context = {
            "ui.scale": 150,
            "density.mode": "spacious",
            "text.scale": 200
        }

        fuzzyCompare(Private.DimensionScale.resolve(8, false, context), 12, 0.001)
        fuzzyCompare(Private.DimensionScale.resolve(8, true, context), 13.5, 0.001)
    }

    function test_invalidSnapshotUsesSafeBaseline() {
        const context = {
            "ui.scale": 122,
            "density.mode": "unrecognized",
            "text.scale": 200
        }

        fuzzyCompare(Private.DimensionScale.resolve(4, true, context), 4, 0.001)
        fuzzyCompare(Private.DimensionScale.resolve(4, false, context), 4, 0.001)
        fuzzyCompare(Private.DimensionScale.resolve(0 / 0, true, context), 0, 0.001)
    }

    function test_runtimeSnapshotIsUsedByDefault() {
        fuzzyCompare(Private.DimensionScale.resolve(4, true), 4, 0.001)
    }
}
