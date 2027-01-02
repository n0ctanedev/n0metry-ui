import QtQuick
import QtTest
import N0metry.PlatformSmoke 1.0

TestCase {
    id: testCase

    name: "N0metryQmlPlatformSmoke"

    Component {
        id: surfaceFactory

        PlatformSurface {}
    }

    function test_publicQmlModuleLoads() {
        const surface = surfaceFactory.createObject(testCase)

        verify(surface !== null)
        compare(surface.objectName, "platformSurface")
        compare(surface.width, 320)
        compare(surface.height, 120)
        compare(surface.buttonText, "N0metry QML platform smoke")

        surface.destroy()
    }
}
