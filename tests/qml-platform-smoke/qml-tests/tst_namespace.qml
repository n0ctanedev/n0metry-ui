import QtQuick
import QtTest

import N0metry.Test.Components 1.0 as Components
import N0metry.Test.Layouts 1.0 as Layouts
import N0metry.Test.Theme 1.0 as Theme

TestCase {
    name: "N0metryHierarchicalNamespaceSmoke"

    Components.Probe {
        id: probe

        objectName: "componentsProbe"
        width: 160
        height: 72
        label: "component-module"
        accent: Theme.Palette.accent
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
        compare(Theme.Palette.accent, "#00e5ff")
    }

    function test_stableFacadeUsesInstalledProviderImplementation() {
        compare(probe.providerImplementationId, "n0ir.material.surface.background.canvas")
        compare(probe.providerResolvedFill, "#00e5ff")
        compare(probe.providerResolvedRadius, 10)
    }
}
