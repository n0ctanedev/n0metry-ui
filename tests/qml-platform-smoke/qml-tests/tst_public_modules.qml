import QtQuick
import QtQuick.Layouts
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

    Components.Button {
        id: testButton
        x: 12
        y: 332
        width: 180
        height: 44
        text: "Execute"
    }

    SignalSpy {
        id: buttonClickedSpy
        target: testButton
        signalName: "clicked"
    }

    SignalSpy {
        id: buttonToggledSpy
        target: testButton
        signalName: "toggled"
    }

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

    Component {
        id: dividerFactory

        Primitives.Divider {}
    }

    function init() {
        n0metryRuntime.sfxDispatcher.clear()
        buttonClickedSpy.clear()
        buttonToggledSpy.clear()
        testButton.enabled = true
        testButton.busy = false
        testButton.checkable = false
        testButton.checked = false
    }

    function test_allApprovedPublicModulesImport() {
        verify(true)
    }

    function test_buttonKeyboardActivationAndToggleDispatchCanonicalEvents() {
        compare(testButton.text, "Execute")
        verify(testButton.enabled)
        compare(typeof testButton.focusVisible, "boolean")
        compare(typeof testButton.pointerContext, "undefined")
        compare(typeof testButton._activeContext, "undefined")

        testButton.checkable = true
        testButton.forceActiveFocus()
        tryVerify(function() {
            return testButton.activeFocus
        }, 1000)
        keyClick(Qt.Key_Space)

        tryCompare(buttonClickedSpy, "count", 1, 3000)
        tryCompare(buttonToggledSpy, "count", 1, 3000)
        compare(testButton.checked, true)

        const events = n0metryRuntime.sfxDispatcher.events
        const ids = []
        for (let i = 0; i < events.length; ++i)
            ids.push(events[i].eventId)
        verify(ids.indexOf("n0.sfx.control.press.begin") >= 0)
        verify(ids.indexOf("n0.sfx.control.press.end") >= 0)
        verify(ids.indexOf("n0.sfx.control.activate") >= 0)
        verify(ids.indexOf("n0.sfx.control.toggle.activate") >= 0)
    }

    function test_buttonProgrammaticCheckedChangeIsSilentAndBusyBlocksActivation() {
        testButton.checkable = true
        testButton.checked = true
        compare(n0metryRuntime.sfxDispatcher.events.length, 0)

        testButton.busy = true
        testButton.forceActiveFocus()
        keyClick(Qt.Key_Space)
        compare(buttonClickedSpy.count, 0)
        compare(n0metryRuntime.sfxDispatcher.events.length, 0)
    }

    function test_buttonPointerSingleClickIsClassifiedOnce() {
        mouseClick(testButton, Qt.LeftButton)
        tryVerify(function () {
            return buttonClickedSpy.count === 1
        }, 3000, "The pointer press did not reach the public Button activation path.")

        const events = n0metryRuntime.sfxDispatcher.events
        let singleCount = 0
        const observedIds = []
        for (let i = 0; i < events.length; ++i) {
            observedIds.push(events[i].eventId)
            if (events[i].eventId === "n0.sfx.control.click.single")
                singleCount += 1
        }
        verify(singleCount === 1,
               "Expected one terminal single-click event; observed: " + observedIds.join(", "))
    }

    function test_geometryFacadeIsExportedFromTheStableModule() {
        tryVerify(function () {
            return geometryFacade.providerReady && geometryFacade.geometryValid
        }, 3000, geometryFacade.diagnostic)
        verify(geometryFacade.outerPathData.length > 0)
    }

    function test_layoutTypesNegotiateChildrenWithoutProviderImports() {
        verify(rowLayout.children.length >= 2)
        verify(columnLayout.children.length >= 2)
        compare(gridLayout.columns, 2)
        verify(flowLayout.implicitWidth > 0)
        verify(flowLayout.implicitHeight >= 44)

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

    function test_dividerRestrictsItsSurfaceRoleVocabulary() {
        const horizontal = dividerFactory.createObject(standaloneSurface, {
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

        const vertical = dividerFactory.createObject(standaloneSurface, {
            orientation: Primitives.Divider.Vertical,
            role: "n0.surface.frame.strong"
        })
        verify(vertical !== null)
        verify(vertical.roleValid)
        compare(vertical.orientation, Primitives.Divider.Vertical)
        vertical.destroy()
    }
}
