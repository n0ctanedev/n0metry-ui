import QtQuick
import QtTest

import N0metry.Test.Components 1.0 as Components
import N0metry.Test.Layouts 1.0 as Layouts
import N0metry.Test.Theme 1.0 as TestTheme
import N0metry.Theme 1.0 as N0metryTheme

TestCase {
    name: "N0metryHierarchicalNamespaceSmoke"
    when: windowShown

    Components.Probe {
        id: probe

        objectName: "componentsProbe"
        width: 160
        height: 72
        label: "component-module"
        accent: TestTheme.Palette.accent
        implementationFactory: providerTestHost.materialProvider.surfaceBackgroundCanvas
    }

    Layouts.Stack {
        id: stack

        objectName: "layoutsStack"
    }

    function test_dottedModulesAndAliasesResolveRealTestTypes() {
        compare(probe.objectName, "componentsProbe")
        compare(probe.label, "component-module")
        compare(probe.accent, "#00e5ff")
        compare(stack.objectName, "layoutsStack")
        compare(stack.spacing, 6)
        compare(TestTheme.Palette.accent, "#00e5ff")
    }

    function test_stableFacadeUsesInstalledProviderImplementation() {
        compare(probe.providerImplementationId, "n0ir.material.surface.background.canvas")

        const semanticCanvas = N0metryTheme.Palette.tokens["n0.color.background.canvas"].tint1
        verify(Qt.colorEqual(semanticCanvas, Qt.color(semanticCanvas)))
        compare(probe.providerResolvedFill, semanticCanvas)
        compare(probe.providerRendererFill, semanticCanvas)
        console.log("M13_MATERIAL_DEBUG fill=" + probe.providerResolvedFill
                    + " pathFill=" + probe.providerRendererFill
                    + " path=" + probe.providerGeometryPath)

        // Inspect pixels from the installed Material QML implementation.
        // The center proves it paints the active semantic Color token; the
        // transparent corner and covered interior prove Geometry supplies
        // the clipping/mask rather than an application-facing radius value.
        tryVerify(function () {
            return probe.providerGeometryReady
        }, 3000, "Installed Material Geometry did not become ready: " + probe.implementationObject["geometryMaskDiagnostic"])
        verify(probe.providerGeometryPath.length > 0,
               "Geometry path is empty: " + probe.implementationObject["geometryMaskDiagnostic"])
        // Shape.status is only meaningful when Shape.asynchronous is true.
        // This provider intentionally keeps synchronous rendering enabled;
        // grabImage() below forces the render and the pixel assertions prove
        // the installed Material implementation produced the expected output.
        verify(probe.providerRendererBounds.width > 0,
               "Material Shape has empty bounds: " + JSON.stringify(probe.providerRendererBounds))
        const rendered = grabImage(probe)
        console.log("M13_MATERIAL_PIXELS centerAlpha=" + rendered.alpha(80, 36)
                    + " cornerAlpha=" + rendered.alpha(0, 0)
                    + " interiorAlpha=" + rendered.alpha(20, 20)
                    + " pathElements=" + probe.providerRendererPathElementCount
                    + " svgPath=" + probe.providerRendererSvgPath)
        compare(rendered.width, 160)
        compare(rendered.height, 72)
        fuzzyCompare(rendered.pixel(80, 36), semanticCanvas, 0.01)
        compare(rendered.alpha(0, 0), 0)
        compare(rendered.alpha(20, 20), 255)
    }
}
