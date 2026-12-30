import QtQuick
import QtTest
import N0metry.Theme 1.0 as Theme

Item {
    id: sceneRoot
    width: 340
    height: 180
    visible: true

    TestCase {
        name: "N0metryMaterialProvider"
        when: windowShown
        property var provider: providerTestHost.materialProvider

        function init() {
            verify(provider !== null)
            verify(provider.validation.valid, provider.validation.diagnostic)
        }

        function test_completeCanonicalSurfaceCoverage() {
            compare(provider.surfaceRoleIds.length, 25)
            compare(Object.keys(provider.surfaceDefinitions).length, 25)
            compare(Object.keys(provider.surfaceRoleExportNames).length, 25)
            for (let i=0;i<provider.surfaceRoleIds.length;++i) {
                const role=provider.surfaceRoleIds[i], exportName=provider.surfaceRoleExportNames[role]
                verify(exportName!==undefined,"Missing export for "+role)
                const factory=provider[exportName]
                verify(factory!==null&&typeof factory.createObject==="function","Missing "+exportName)
                const surface=factory.createObject(sceneRoot,{width:100,height:60})
                verify(surface!==null,"Could not instantiate "+role)
                compare(surface.surfaceRole,role)
                verify(surface.definition!==undefined)
                surface.destroy()
            }
        }

        function test_solidPaintResolvesSemanticColorAndOpacity() {
            const surface=provider.surfaceBackgroundContent.createObject(sceneRoot,{width:120,height:64})
            verify(surface!==null)
            tryVerify(()=>surface.geometryReady,3000,surface.geometryMaskDiagnostic)
            verify(Qt.colorEqual(surface.resolvedFill,Theme.Palette.tokens["n0.color.surface.base"].tint1))
            fuzzyCompare(surface.resolvedOpacity,1,0.001)
            verify(surface.rendererItem!==null)
            surface.destroy()
        }

        function test_gradientDefinitionsCoverBothInterpolationSpaces() {
            compare(provider.surfaceDefinitions["n0.surface.interactive.primary"].fill.kind,"linear_gradient")
            compare(provider.surfaceDefinitions["n0.surface.interactive.primary"].fill.interpolation,"oklab")
            compare(provider.surfaceDefinitions["n0.surface.selection.selected"].fill.interpolation,"linear-srgb")
            compare(provider.surfaceDefinitions["n0.surface.selection.highlighted"].fill.kind,"radial_gradient")
            verify(provider.surfaceDefinitions["n0.surface.selection.highlighted"].fill.radiusX>0)
            verify(provider.surfaceDefinitions["n0.surface.selection.highlighted"].fill.radiusY>0)
            compare(provider.surfaceDefinitions["n0.surface.interactive.quiet"].fill.kind,"none")
        }

        function test_linearGradientRendersDifferentSamples() {
            const surface=provider.surfaceInteractivePrimary.createObject(sceneRoot,{width:140,height:70})
            verify(surface!==null)
            tryVerify(()=>surface.geometryReady,3000,surface.geometryMaskDiagnostic)
            tryVerify(()=>surface.gradientTextureReady,3000,"Linear gradient Canvas did not paint.")
            surface.gradientTextureItem.visible = true
            const textureImage=grabImage(surface.gradientTextureItem)
            const image=grabImage(surface.rendererItem)
            surface.gradientTextureItem.visible = false
            console.log("M13_LINEAR_TEXTURE ready=" + surface.gradientTextureReady
                        + " canvasAvailable=" + surface.gradientCanvasAvailable
                        + " rendererStatus=" + surface.rendererStatus
                        + " imageStatus=" + surface.gradientImageStatus
                        + " sourceLength=" + surface.gradientImageSourceLength
                        + " fillItemBound=" + surface.rendererFillItemBound
                        + " firstStop=" + JSON.stringify(surface.gradientDiagnostic)
                        + " secondStop=" + (surface.resolvedStops.length > 1
                            ? [surface.resolvedStops[1].color.r,surface.resolvedStops[1].color.g,
                               surface.resolvedStops[1].color.b,surface.resolvedStops[1].color.a].join(",") : "none")
                        + " urlPrefix=" + surface.gradientImageSource.slice(0,80)
                        + " canvas=" + surface.gradientCanvasWidth + "x" + surface.gradientCanvasHeight
                        + " canvasPixels=" + surface.gradientCanvasWidthPixels + "x" + surface.gradientCanvasHeightPixels
                        + " texture=" + surface.gradientTextureItem.width + "x" + surface.gradientTextureItem.height
                        + " texturePixels=" + textureImage.pixel(24,35) + "/" + textureImage.pixel(116,35)
                        + " shapePixels=" + image.pixel(24,35) + "/" + image.pixel(116,35))
            verify(!Qt.colorEqual(image.pixel(24,35),image.pixel(116,35)),
                   "Linear-gradient samples are unexpectedly identical.")
            // Qt Test composites captured items over the white window. An
            // unpainted Geometry corner therefore appears as opaque white.
            fuzzyCompare(image.pixel(0,0), Qt.rgba(1,1,1,1), 0.01)
            verify(!Qt.colorEqual(image.pixel(20,20), Qt.rgba(1,1,1,1)),
                   "The Geometry-covered gradient interior was not painted.")
            surface.destroy()
        }

        function test_radialGradientRendersEllipticalField() {
            const surface=provider.surfaceSelectionHighlighted.createObject(sceneRoot,{width:140,height:70})
            verify(surface!==null)
            tryVerify(()=>surface.geometryReady,3000,surface.geometryMaskDiagnostic)
            tryVerify(()=>surface.gradientTextureReady,3000,"Radial gradient Canvas did not paint.")
            surface.gradientTextureItem.visible = true
            const textureImage=grabImage(surface.gradientTextureItem)
            const image=grabImage(surface.rendererItem)
            surface.gradientTextureItem.visible = false
            console.log("M13_RADIAL_TEXTURE ready=" + surface.gradientTextureReady
                        + " canvasAvailable=" + surface.gradientCanvasAvailable
                        + " rendererStatus=" + surface.rendererStatus
                        + " center=" + image.pixel(70,35)
                        + " edge=" + image.pixel(8,35))
            verify(!Qt.colorEqual(image.pixel(70,35),image.pixel(8,35)),
                   "Radial center and edge samples are unexpectedly identical.")
            // Qt Test composites captured items over the white window. An
            // unpainted Geometry corner therefore appears as opaque white.
            fuzzyCompare(image.pixel(0,0), Qt.rgba(1,1,1,1), 0.01)
            verify(!Qt.colorEqual(image.pixel(20,20), Qt.rgba(1,1,1,1)),
                   "The Geometry-covered radial interior was not painted.")
            surface.destroy()
        }

        function test_noFillLeavesTheDestinationUnchanged() {
            const surface=provider.surfaceInteractiveQuiet.createObject(sceneRoot,{width:120,height:64})
            verify(surface!==null)
            compare(surface.fill.kind,"none")
            verify(surface.rendererItem!==null)
            verify(!surface.rendererItem.visible)
            surface.destroy()
        }

        function test_statePresentationUsesSemanticStateContext() {
            const surface=provider.surfaceInteractivePrimary.createObject(sceneRoot,{width:120,height:64})
            verify(surface!==null)
            fuzzyCompare(surface.resolvedOpacity,1,0.001)
            surface.stateContext={disabled:true}
            fuzzyCompare(surface.resolvedOpacity,0.48,0.001)
            compare(surface.fill.kind,"solid")
            surface.stateContext={hovered:true}
            fuzzyCompare(surface.resolvedOpacity,1,0.001)
            compare(surface.fill.kind,"solid")
            surface.stateContext={pressed:true}
            compare(surface.fill.color.tint,"tint2")
            surface.destroy()
        }

        function test_sourceOverNumericConformanceFixture() {
            const result=provider.sourceOverFixture({r:0.9063317533440594,g:0.48452920448170694,b:0.3491902126282938},1,0.4,0.75,{r:0.24780052799263164,g:0.2716997588910656,b:0.31330415714736104},1)
            fuzzyCompare(result.alpha,1,0.000001)
            fuzzyCompare(result.premultipliedLinear[0],0.275,0.00001)
            fuzzyCompare(result.premultipliedLinear[1],0.102,0.00001)
            fuzzyCompare(result.premultipliedLinear[2],0.086,0.00001)
        }
    }
}
