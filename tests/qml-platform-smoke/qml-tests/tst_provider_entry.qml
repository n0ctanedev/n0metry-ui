import QtQuick
import QtTest

import N0metryProvider.n0ctanedev.n0ir.Material 1.0 as N0irMaterial

TestCase {
    name: "N0metryProviderEntryContract"

    N0irMaterial.Provider {
        id: provider
    }

    function test_installedProviderEntryMetadata() {
        compare(provider.packageId, "n0ctanedev.n0ir")
        compare(provider.category, "Material")
        compare(provider.moduleUri, "N0metryProvider.n0ctanedev.n0ir.Material")
        compare(provider.providerVersion, "1.0.0")
        compare(provider.apiMajor, 1)

        compare(provider.dependencies.length, 1)
        compare(provider.dependencies[0].category, "Color")
        compare(provider.dependencies[0].apiMajor, 1)

        compare(provider.settingsMetadata.schemaVersion, 1)
        compare(provider.settingsMetadata.properties.length, 1)
        const opacityScaleSetting = provider.settingsMetadata.properties[0]
        compare(opacityScaleSetting.name, "opacityScale")
        compare(opacityScaleSetting.type, "real")
        verify(opacityScaleSetting.description.length > 0)
        verify(!("defaultValue" in opacityScaleSetting))
        verify(providerTestHost.defaultsValid)
        compare(providerTestHost.defaultOpacityScale, 1.0)
        verify(providerTestHost.sharedSupportModuleFilesPresent)

        verify(provider.markerAsset.toString().indexOf("data.d/provider-marker.txt") >= 0)
        verify(provider.surfaceImplementation !== null)
    }

    function test_typedComponentFactoryCreatesProviderImplementation() {
        const implementation = provider.surfaceImplementation.createObject(null)
        verify(implementation !== null)
        compare(implementation.objectName, "n0ir.material.surface")
        implementation.destroy()
    }

    function test_hostMetadataAndFailureDiagnostics() {
        verify(providerTestHost.metadataValid)
        compare(providerTestHost.metadataDiagnostic, "")
        verify(providerTestHost.packageFilesPresent)

        compare(providerTestHost.metadataPackageId, provider.packageId)
        compare(providerTestHost.metadataCategory, provider.category)
        compare(providerTestHost.metadataModuleUri, provider.moduleUri)
        compare(providerTestHost.metadataProviderVersion, provider.providerVersion)
        compare(providerTestHost.metadataApiMajor, provider.apiMajor)
        compare(providerTestHost.metadataDependencyCount, provider.dependencies.length)
        compare(providerTestHost.metadataDependencies[0].category, provider.dependencies[0].category)
        compare(providerTestHost.metadataDependencies[0].apiMajor, provider.dependencies[0].apiMajor)

        verify(providerTestHost.incompatibleApiDiagnostic.indexOf("API major mismatch") >= 0)
        verify(providerTestHost.missingProviderRejected)
        verify(providerTestHost.missingModuleDiagnostic.indexOf(
            "N0metryProvider.n0ctanedev.missing.Material"
        ) >= 0)
        verify(providerTestHost.missingEntryTypeRejected)
        verify(providerTestHost.missingEntryTypeDiagnostic.indexOf("MissingProvider") >= 0)
    }
}
