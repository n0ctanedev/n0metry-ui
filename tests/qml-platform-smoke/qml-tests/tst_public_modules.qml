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

    function test_allApprovedPublicModulesImport() {
        // These module shells deliberately export no product types yet.
        // Successful QML compilation and test execution proves that the
        // versioned public URIs resolve from the staged installation.
        verify(true)
    }
}
