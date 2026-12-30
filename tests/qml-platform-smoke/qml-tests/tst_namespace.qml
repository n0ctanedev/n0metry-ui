import QtQuick
import QtTest

import N0metry.Test.Components 1.0 as Components
import N0metry.Test.Layouts 1.0 as Layouts
import N0metry.Test.Theme 1.0 as TestTheme
import N0metry.Theme 1.0 as N0metryTheme

Item {
    width: 320
    height: 120
    visible: true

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

    TestCase {
        name: "N0metryHierarchicalNamespaceSmoke"
        when: windowShown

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

            // Inspect pixels from the installed Material QML implementation.
            // The center proves it paints the active semantic Color token; the
            // transparent corner and covered interior prove Geometry supplies
            // the clipping/mask rather than an application-facing radius value.
            tryVerify(function () {
                return probe.providerGeometryReady
            }, 3000, "Installed Material Geometry did not become ready: " + probe.implementationObject["geometryMaskDiagnostic"])
            verify(probe.providerGeometryPath.length > 0,
                   "Geometry path is empty: " + probe.implementationObject["geometryMaskDiagnostic"])
            verify(probe.providerRendererBounds.width > 0,
                   "Material Shape has empty bounds: " + JSON.stringify(probe.providerRendererBounds))
            verify(probe.visible, "Test scene probe is not visible.")
            verify(probe.implementationObject.visible,
                   "Installed Material implementation is not visible in the scene.")
            verify(probe.providerRendererItem !== null,
                   "Installed Material provider did not expose its renderer item.")
            verify(probe.providerRendererItem.visible,
                   "Installed Material Shape is not visible in the scene.")
            verify(waitForRendering(probe.providerRendererItem, 5000),
                   "Installed Material Shape did not render within 5 seconds.")
            compare(probe.providerRendererItem.width, 160)
            compare(probe.providerRendererItem.height, 72)
            const rendered = grabImage(probe.providerRendererItem)
            compare(rendered.width, 160)
            compare(rendered.height, 72)
            fuzzyCompare(rendered.pixel(80, 36), semanticCanvas, 0.01)
            // Qt Quick Test captures the item composited over the test window,
            // so transparent areas are observed as the white scene backdrop.
            // A white corner proves the rounded Geometry path does not paint it;
            // the interior remains fully covered by Material.
            fuzzyCompare(rendered.pixel(0, 0), Qt.rgba(1, 1, 1, 1), 0.01)
            fuzzyCompare(rendered.pixel(20, 20), semanticCanvas, 0.01)
        }
    }
}
