import QtQml
import N0metryPrivate.ProviderSupport 1.0

QtObject {
    readonly property string packageId: "n0ctanedev.n0ir"
    readonly property string category: "Material"
    readonly property string moduleUri: "N0metryProvider.n0ctanedev.n0ir.Material"
    readonly property string providerVersion: "1.0.0"
    readonly property int apiMajor: 1

    // Semantic provider dependencies are metadata, not imports of another
    // provider's private QML module or source code.
    readonly property list<ProviderDependency> dependencies: [
        ProviderDependency {
            category: "Color"
            apiMajor: 1
        }
    ]

    // M08 owns the full settings schema/validation and merge semantics.
    // M06 proves that a facade/runtime can discover the provider declaration.
    readonly property var settingsMetadata: ({
        schemaVersion: 1,
        properties: [
            {
                name: "opacityScale",
                type: "real",
                description: "Multiplier applied to Material provider output opacity."
            }
        ]
    })

    // Provider resources are package-owned. This URL resolves within the
    // QML module resource tree; the package also installs data.d/ for host
    // asset discovery and non-QML consumers.
    readonly property url markerAsset: Qt.resolvedUrl("data.d/provider-marker.txt")

    // Category implementation is supplied as a typed QML Component factory.
    readonly property Component surfaceImplementation: Component {
        MaterialImplementation {}
    }
}
