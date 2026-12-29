import QtQuick
import QtTest

TestCase {
    name: "N0metryGlobalConfigurationSnapshots"

    function test_independentEnginesReceiveConsistentGlobalSnapshot() {
        verify(providerTestHost.crossEngineGlobalSnapshotConsistent)
        compare(providerTestHost.crossEngineDiagnostic, "")
    }
}
