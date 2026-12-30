import QtQuick
import QtTest

import N0metryPrivate.ProviderSupport 1.0 as ProviderSupport

TestCase {
    name: "N0metryProviderPackageContract"

    ProviderSupport.ProviderDependency {
        id: parsedDependency

        category: "Color"
        apiMajor: 1
    }

    function test_installedFlatProviderEntry() {
        verify(providerTestHost.metadataValid)
        compare(providerTestHost.metadataDiagnostic, "")
        compare(providerTestHost.metadataPackageId, "n0ctanedev.n0ir")
        compare(providerTestHost.metadataCategory, "Material")
        compare(providerTestHost.metadataProviderVersion, "1.0.0")
        compare(providerTestHost.metadataApiMajor, 1)
        compare(providerTestHost.metadataDependencyCount, 2)
        compare(providerTestHost.metadataDependencies[0].category, parsedDependency.category)
        compare(providerTestHost.metadataDependencies[0].apiMajor, parsedDependency.apiMajor)
        compare(providerTestHost.metadataDependencies[1].category, "Geometry")
        compare(providerTestHost.metadataDependencies[1].apiMajor, 1)

        verify(providerTestHost.packageFilesPresent)
        verify(providerTestHost.defaultsValid)
        compare(providerTestHost.defaultOpacityScale, 1.0)
        verify(providerTestHost.sharedSupportModuleFilesPresent)

        const provider = providerTestHost.materialProvider
        verify(provider !== null)
        verify(provider.surfaceBackgroundCanvas !== null)
        verify(provider.settingsMetadata !== null)
        compare(provider.settingsMetadata.schemaVersion, 1)
        compare(provider.settingsMetadata.properties.length, 1)
        compare(provider.settingsMetadata.properties[0].name, "opacityScale")
        compare(provider.settingsMetadata.properties[0].type, "real")
        verify(provider.settingsMetadata.properties[0].description.length > 0)
        verify(!("defaultValue" in provider.settingsMetadata.properties[0]))

        // Identity, category, release, API, dependency declarations, module
        // URI and data-directory naming are not repeated on Provider.qml.
        verify(!("packageId" in provider))
        verify(!("category" in provider))
        verify(!("providerVersion" in provider))
        verify(!("apiMajor" in provider))
        verify(!("dependencies" in provider))
        verify(!("moduleUri" in provider))
    }

    function test_metadataRejectsDuplicatedOrMismatchedFields() {
        verify(providerTestHost.duplicateMetadataFieldRejected)
        verify(providerTestHost.packagePathMismatchRejected)
        verify(providerTestHost.incompatibleApiRejected)
        verify(providerTestHost.malformedDependencyRejected)
    }

    function test_missingInstalledEntryReportsFileLoadFailure() {
        verify(providerTestHost.missingEntryRejected)
        verify(providerTestHost.missingEntryDiagnostic.indexOf("MissingProvider.qml") >= 0)
    }
}
