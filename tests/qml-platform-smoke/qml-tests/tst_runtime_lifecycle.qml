import QtQuick
import QtTest

import N0metry.Components 1.0 as PublicComponents
import N0metry.Test.Components 1.0 as Components
import N0metryPrivate.Runtime 1.0 as Runtime

TestCase {
    name: "N0metryRuntimeComposition"

    Runtime.ProviderComposition {
        id: composition
    }

    QtObject {
        id: geometryProviderFixture

        readonly property Component surfaceShape: Component {
            Item {
                property string surfaceRole: ""
                objectName: "fixture.geometry.surface.shape"
            }
        }
    }

    Runtime.SurfaceRoleResolver {
        id: surfaceResolver

        geometryProvider: geometryProviderFixture
        materialProvider: providerTestHost.materialProvider
    }

    Components.Probe {
        id: probe

        width: 160
        height: 72
        implementationFactory: composition.activeProviders.Material
            ? composition.activeProviders.Material.surfaceBackgroundCanvas
            : null
    }

    PublicComponents.Button {
        id: publicButton

        text: "Provider-stable button"
        width: 180
        height: 44
    }

    SignalSpy {
        id: publicButtonClickedSpy
        target: publicButton
        signalName: "clicked"
    }

    function dynamicProperty(object, propertyName) {
        return object ? object[propertyName] : undefined
    }

    function init() {
        n0metryRuntime.materialProvider = providerTestHost.materialProvider
        n0metryRuntime.sfxDispatcher.clear()
        publicButtonClickedSpy.clear()
        verify(composition.activate({
            Material: providerTestHost.materialProvider
        }))
        tryCompare(probe, "providerImplementationId", "n0ir.material.surface.background.canvas")
    }

    function test_providerCanSwitchBehindTheStableFacade() {
        const previousGeneration = composition.generation

        verify(composition.activate({
            Material: providerTestHost.alternateMaterialProvider
        }))

        compare(composition.generation, previousGeneration + 1)
        compare(composition.state, "ready")
        tryCompare(probe, "providerImplementationId", "n0ir.alt.material.surface.background.canvas")
        compare(probe.providerResolvedFill, "#f25cff")
        compare(probe.providerResolvedRadius, 6)
    }

    function test_publicButtonRemainsStableWhenMaterialProviderChanges() {
        const actionSurface = findChild(publicButton, "n0metry-button-action-surface")
        verify(actionSurface !== null)
        const previousProvider = n0metryRuntime.materialProvider

        try {
            tryVerify(function () {
                return dynamicProperty(actionSurface, "resolved")
                    && findChild(actionSurface, "n0ir.material.surface.interactive.primary") !== null
            }, 3000, "Public Button did not resolve its canonical Material surface.")

            n0metryRuntime.materialProvider = providerTestHost.alternateMaterialProvider
            tryVerify(function () {
                return dynamicProperty(actionSurface, "resolved")
                    && findChild(actionSurface, "n0ir.alt.material.surface.interactive.primary") !== null
            }, 3000, "Public Button did not switch its Material implementation.")

            compare(publicButton.text, "Provider-stable button")
            publicButton.Accessible.pressAction()
            tryCompare(publicButtonClickedSpy, "count", 1)

            const activationEvents = n0metryRuntime.sfxDispatcher.events.filter(function (entry) {
                return entry.eventId === "n0.sfx.control.activate"
            })
            compare(activationEvents.length, 1)
        } finally {
            n0metryRuntime.materialProvider = previousProvider
        }
    }

    function test_failedCandidateRetainsLastKnownGoodComposition() {
        const activeProvider = composition.activeProviders.Material
        const previousGeneration = composition.generation

        verify(!composition.activate({
            Material: ({})
        }))

        verify(composition.activeProviders.Material === activeProvider)
        compare(composition.generation, previousGeneration)
        compare(composition.state, "ready")
        verify(composition.lastError.indexOf("surfaceBackgroundCanvas") >= 0)
        tryCompare(probe, "providerImplementationId", "n0ir.material.surface.background.canvas")
    }

    function test_surfaceRoleBindsMatchingGeometryAndMaterialFactories() {
        const binding = surfaceResolver.resolve("n0.surface.background.canvas")

        verify(binding !== null)
        compare(binding.role, "n0.surface.background.canvas")
        compare(binding.exportName, "surfaceBackgroundCanvas")
        verify(binding.geometryFactory !== null)
        verify(binding.materialFactory !== null)

        verify(surfaceResolver.resolve("n0.surface.private.unknown") === null)
        verify(surfaceResolver.lastError.indexOf("Unknown canonical Surface role") >= 0)
    }
}
