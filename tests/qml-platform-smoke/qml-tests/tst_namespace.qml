import QtQuick
import QtTest

import N0metry.Components 1.0 as Components
import N0metry.Layouts 1.0 as Layouts
import N0metry.Theme 1.0 as Theme

TestCase {
    name: "N0metryHierarchicalNamespaceSmoke"

    Component {
        id: namespaceFixture

        Item {
            id: root

            Components.Probe {
                id: componentProbe

                objectName: "componentsProbe"
                label: "component-module"
                accent: Theme.Palette.accent
            }

            Layouts.Stack {
                id: layoutStack

                objectName: "layoutsStack"
            }

            property alias probe: componentProbe
            property alias stack: layoutStack
            property color themeAccent: Theme.Palette.accent
            property int themeMarker: Theme.Palette.marker
        }
    }

    function test_dottedModulesAndAliasesResolveRealTypes() {
        const fixture = namespaceFixture.createObject(testCase)

        verify(fixture !== null)
        compare(fixture.probe.objectName, "componentsProbe")
        compare(fixture.probe.label, "component-module")
        compare(fixture.probe.accent, "#00E5FF")
        compare(fixture.stack.objectName, "layoutsStack")
        compare(fixture.stack.spacing, 6)
        compare(fixture.themeAccent, "#00E5FF")
        compare(fixture.themeMarker, 612)

        fixture.destroy()
    }
}
