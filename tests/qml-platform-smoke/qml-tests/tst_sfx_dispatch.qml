import QtQuick
import QtTest

import N0metryPrivate.Runtime 1.0 as Runtime

TestCase {
    name: "N0metrySfxDispatch"

    QtObject {
        id: sfxProviderFixture

        property string lastRequestedEventToken: ""

        function audioFileForEvent(eventToken, context) {
            lastRequestedEventToken = eventToken

            switch (eventToken) {
            case "n0.sfx.pointer.hover.enter":
                return "/usr/share/n0metry/providers/n0ctanedev.n0ir/SFX/data.d/audio/pointer-hover-enter.wav"
            case "n0.sfx.pointer.hover.leave":
                return "/usr/share/n0metry/providers/n0ctanedev.n0ir/SFX/data.d/audio/pointer-hover-leave.wav"
            case "n0.sfx.control.activate":
                // A known event may intentionally have no provider default.
                return ""
            default:
                return ""
            }
        }
    }

    QtObject {
        id: playbackFixture

        property int playCount: 0
        property string lastFilePath: ""
        property string lastEventToken: ""
        property string lastChannel: ""
        property real lastGain: 0

        function play(filePath, gain, eventToken, channel) {
            playCount += 1
            lastFilePath = filePath
            lastEventToken = eventToken
            lastChannel = channel
            lastGain = gain
        }

        function reset() {
            playCount = 0
            lastFilePath = ""
            lastEventToken = ""
            lastChannel = ""
            lastGain = 0
        }
    }

    Runtime.SfxDispatcher {
        id: dispatcher

        sfxProvider: sfxProviderFixture
        playbackService: playbackFixture
    }

    SignalSpy {
        id: dispatchedSpy
        target: dispatcher
        signalName: "eventDispatched"
    }

    SignalSpy {
        id: skippedSpy
        target: dispatcher
        signalName: "playbackSkipped"
    }

    function init() {
        dispatcher.preset = "All sounds"
        dispatcher.userMappings = ({})
        sfxProviderFixture.lastRequestedEventToken = ""
        playbackFixture.reset()
        dispatchedSpy.clear()
        skippedSpy.clear()
    }

    function test_distinctEventTokensMapToDistinctAudioFilePaths() {
        verify(dispatcher.dispatch("n0.sfx.pointer.hover.enter", ({
            inputSource: "pointer",
            pointerDevice: "mouse"
        })))
        verify(dispatcher.dispatch("n0.sfx.pointer.hover.leave", ({
            inputSource: "pointer",
            pointerDevice: "mouse"
        })))

        compare(dispatchedSpy.count, 2)
        compare(dispatchedSpy.signalArguments[0][0], "n0.sfx.pointer.hover.enter")
        compare(dispatchedSpy.signalArguments[1][0], "n0.sfx.pointer.hover.leave")
        compare(playbackFixture.playCount, 2)
        compare(playbackFixture.lastEventToken, "n0.sfx.pointer.hover.leave")
        compare(playbackFixture.lastFilePath,
            "/usr/share/n0metry/providers/n0ctanedev.n0ir/SFX/data.d/audio/pointer-hover-leave.wav")
    }

    function test_userOverrideChangesThePathButNotTheEventIdentity() {
        const eventToken = "n0.sfx.pointer.hover.enter"
        dispatcher.userMappings = ({
            "n0.sfx.pointer.hover.enter": "/home/test/Sounds/hover-custom.wav"
        })

        verify(dispatcher.dispatch(eventToken, ({})))

        compare(playbackFixture.playCount, 1)
        compare(playbackFixture.lastEventToken, eventToken)
        compare(playbackFixture.lastFilePath, "/home/test/Sounds/hover-custom.wav")
        compare(sfxProviderFixture.lastRequestedEventToken, "")
    }

    function test_eventsPresetSilencesResponseWithoutSuppressingDispatch() {
        dispatcher.preset = "Events"

        verify(dispatcher.dispatch("n0.sfx.pointer.hover.enter", ({})))

        compare(dispatchedSpy.count, 1)
        compare(playbackFixture.playCount, 0)
        compare(skippedSpy.count, 1)
        compare(skippedSpy.signalArguments[0][0], "n0.sfx.pointer.hover.enter")
    }

    function test_missingMappingDoesNotCancelSemanticEvent() {
        verify(dispatcher.dispatch("n0.sfx.control.activate", ({})))

        compare(dispatchedSpy.count, 1)
        compare(playbackFixture.playCount, 0)
        compare(skippedSpy.count, 1)
    }

    function test_unknownEventTokenIsRejected() {
        verify(!dispatcher.dispatch("n0.sfx.pointer.unknown", ({})))

        compare(dispatchedSpy.count, 0)
        compare(playbackFixture.playCount, 0)
    }
}
