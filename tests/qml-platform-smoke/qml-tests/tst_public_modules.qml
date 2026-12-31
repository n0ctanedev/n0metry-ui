import QtQuick
import QtTest
import N0metry.Components 1.0 as Components
import N0metry.Effects 1.0 as Effects
import N0metry.Geometry 1.0 as Geometry
import N0metry.Icons 1.0 as Icons
import N0metry.Layouts 1.0 as Layouts
import N0metry.Motion 1.0 as Motion
import N0metry.Primitives 1.0 as Primitives
import N0metry.Runtime 1.0 as Runtime
import N0metry.Theme 1.0 as Theme

TestCase {
    name: "N0metryPublicModuleImportSmoke"
    when: windowShown

    Primitives.Surface {
        id: standaloneSurface
        x: 12
        y: 12
        width: 180
        height: 96
        role: "n0.surface.background.panel"

        Primitives.TextBlock {
            text: "Surface content"
            width: 132
        }
    }

    Primitives.DialogSurface {
        id: dialogSurface
        width: 160
        height: 88
    }

    Primitives.SidebarSurface {
        id: sidebarSurface
        width: 160
        height: 88
    }

    Primitives.FloatingPanelSurface {
        id: floatingSurface
        width: 160
        height: 88
    }

    Layouts.Row {
        id: rowLayout
        x: 12
        y: 124
        width: 180
        height: 40

        Item {
            Layout.preferredWidth: 40
            Layout.preferredHeight: 24
        }
        Item {
            Layout.preferredWidth: 60
            Layout.preferredHeight: 24
        }
    }

    Layouts.Column {
        id: columnLayout
        x: 12
        y: 172
        width: 180
        height: 80

        Item {
            Layout.preferredWidth: 40
            Layout.preferredHeight: 20
        }
        Item {
            Layout.preferredWidth: 60
            Layout.preferredHeight: 30
        }
    }

    Layouts.Grid {
        id: gridLayout
        x: 204
        y: 124
        width: 120
        height: 80
        columns: 2
        rowSpacing: 4
        columnSpacing: 6

        Item {
            Layout.preferredWidth: 30
            Layout.preferredHeight: 20
        }
        Item {
            Layout.preferredWidth: 40
            Layout.preferredHeight: 20
        }
    }

    Layouts.Flow {
        id: flowLayout
        x: 204
        y: 212
        width: 80
        height: 80
        flowDirection: Layouts.Flow.LeftToRight
        spacing: 4

        Item {
            width: 50
            height: 20
        }
        Item {
            width: 50
            height: 20
        }
    }

    Layouts.ScrollRegion {
        id: scrollRegion
        x: 12
        y: 264
        width: 100
        height: 60

        Item {
            width: 240
            height: 120
        }
    }
    Geometry.Shape {
        id: geometryFacade
        width: 72
        height: 48
    }
    function test_allApprovedPublicModulesImport() {
        // The versioned public URIs resolve from the staged installation.
        verify(true)
    }
    function test_geometryFacadeIsExportedFromTheStableModule() {
        tryVerify(function () {
            return geometryFacade.providerReady && geometryFacade.geometryValid
        }, 3000, geometryFacade.diagnostic)
        verify(geometryFacade.outerPathData.length > 0)
    }
}

    function test_layoutTypesNegotiateChildrenWithoutProviderImports() {
        verify(rowLayout.children.length >= 2)
        verify(columnLayout.children.length >= 2)
        compare(gridLayout.columns, 2)
        verify(flowLayout.children.length >= 2)

        tryVerify(function () {
            return rowLayout.children[0].width > 0
                && columnLayout.children[0].height > 0
                && gridLayout.children[0].width > 0
        }, 3000)

        verify(scrollRegion.contentWidth >= scrollRegion.width)
        verify(scrollRegion.contentHeight >= scrollRegion.height)
        verify(scrollRegion.contentWidth >= 240)
        verify(scrollRegion.contentHeight >= 120)
        compare(scrollRegion.interactive, true)
    }

    function test_surfacePrimitiveUsesClosedCanonicalRoleAndProviderFactory() {
        compare(standaloneSurface.role, "n0.surface.background.panel")
        verify(standaloneSurface.roleValid)
        tryVerify(function () {
            return standaloneSurface.providerReady
        }, 5000, standaloneSurface.diagnostic)

        verify(standaloneSurface.implicitWidth > 0)
        verify(standaloneSurface.implicitHeight > 0)
        compare(dialogSurface.surfaceRole, "n0.surface.overlay.modal")
        compare(sidebarSurface.surfaceRole, "n0.surface.background.panel")
        compare(floatingSurface.surfaceRole, "n0.surface.overlay.popover")
    }

    Component {
        id: primitivesFactory
        Primitives.Divider {}
    }

    function test_dividerRestrictsItsSurfaceRoleVocabulary() {
        const horizontal = primitivesFactory.createObject(testCase, {
            orientation: Primitives.Divider.Horizontal,
            role: "n0.surface.frame.subtle",
            inset: 6
        })
        verify(horizontal !== null)
        verify(horizontal.roleValid)
        compare(horizontal.orientation, Primitives.Divider.Horizontal)
        compare(horizontal.role, "n0.surface.frame.subtle")

        horizontal.role = "n0.surface.background.canvas"
        verify(!horizontal.roleValid)
        horizontal.destroy()

        const vertical = primitivesFactory.createObject(testCase, {
            orientation: Primitives.Divider.Vertical,
            role: "n0.surface.frame.strong"
        })
        verify(vertical !== null)
        verify(vertical.roleValid)
        compare(vertical.orientation, Primitives.Divider.Vertical)
        vertical.destroy()
    }
