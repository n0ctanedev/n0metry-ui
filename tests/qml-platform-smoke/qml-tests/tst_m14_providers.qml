import QtQuick
import QtMultimedia
import QtTest

import N0metry.Icons 1.0 as Icons
import N0metry.Motion 1.0 as Motion
import N0metry.Theme 1.0 as Theme
import N0metryPrivate.Components 1.0 as Private

TestCase {
    name: "N0metryM14Providers"
    when: windowShown

    property var typography: providerTestHost.typographyProvider
    property var iconography: providerTestHost.iconProvider
    property var motion: providerTestHost.motionProvider
    property var sfx: providerTestHost.sfxProvider
    property bool expectNoAudioOutput: providerTestHost.expectNoAudioOutput

    Private.ComponentSfx {
        id: manifestProbe
        controlKind: "button"
    }

    Text {
        id: captionProbe
        visible: false
        property string role: "caption"
        text: "M14"
        font.family: Theme.Typography.role(role).family
        font.pixelSize: Theme.Typography.role(role).pixelSize
        font.weight: Theme.Typography.role(role).weight
        lineHeight: Theme.Typography.role(role).lineHeight
    }

    Motion.MotionAnimation {
        id: motionAnimationProbe
        motionRole: "standard"
    }

    Motion.MotionTransition {
        id: motionTransitionProbe
        motionRole: "enter"
    }

    QtObject {
        id: fallbackVoice
        property var fallbackSources: ["file:///tmp/event.wav", "file:///tmp/family.wav"]
        property int fallbackIndex: 0
        property url source: ""
        property int status: SoundEffect.Error
        property bool pendingPlayback: false
        property string eventId: "n0.sfx.control.activate"
    }

    SignalSpy {
        id: playbackStartedSpy
        target: sfx.playbackService
        signalName: "playbackStarted"
    }

    SignalSpy {
        id: playbackSkippedSpy
        target: sfx.playbackService
        signalName: "playbackSkipped"
    }

    QtObject {
        id: priorityVoiceProbe
        property bool playing: true
        property bool pendingPlayback: false
        property int priority: 3
        property double startedAt: 0
        property var fallbackSources: []
        property int fallbackIndex: 0
        property url source: "file:///tmp/busy.wav"
        property int status: SoundEffect.Null
        property int stopCount: 0
        property double volume: 0
        property string eventId: ""
        property string channel: ""
        function stop() {
            stopCount += 1
            playing = false
        }
        function play() {
            playing = true
        }
    }

    function init() {
        verify(typography !== null)
        verify(iconography !== null)
        verify(motion !== null)
        verify(sfx !== null)
        typography.globalContext = {
            "ui.scale": 100,
            "text.scale": 100,
            "density.mode": "comfortable"
        }
        motion.accessibilityContext = {
            reducedMotion: false
        }
        sfx.resetAllOverrides()
        sfx.recentEventTimes = ({})
        sfx.setPreset("All sounds")
        playbackStartedSpy.clear()
        playbackSkippedSpy.clear()
    }

    function expectedCanonicalSfxChannel(eventId) {
        const id = eventId.indexOf("n0.sfx.") === 0 ? eventId.slice(7) : eventId
        if (id.indexOf("pointer.") === 0)
            return id.indexOf("pointer.click.") === 0 ? "Events" : "Response"
        if (id.indexOf("keyboard.key.") === 0 || id === "keyboard.navigation.move")
            return "Response"
        if (id.indexOf("gamepad.button.") === 0 || id === "gamepad.navigation.move")
            return "Response"
        if (id.indexOf("control.open") === 0 || id === "control.close")
            return "Attentions"
        if (id.indexOf("control.hover.") === 0
                || id.indexOf("control.focus.") === 0
                || id.indexOf("control.press.") === 0
                || id === "control.value.change.begin"
                || id === "control.value.change.step"
                || id === "control.value.change.cancel"
                || id === "control.edit.begin"
                || id === "control.edit.cancel"
                || id === "control.disabled.attempt")
            return "Response"
        if (id.indexOf("dialog.") === 0)
            return id === "dialog.open" || id === "dialog.close" ? "Attentions" : "Events"
        if (id.indexOf("sidebar.") === 0)
            return id === "sidebar.open" || id === "sidebar.close" ? "Attentions" : "Events"
        if (id.indexOf("floatingPanel.") === 0 || id.indexOf("menu.") === 0)
            return "Attentions"
        if (id.indexOf("feedback.") === 0
                || id.indexOf("operation.") === 0
                || id.indexOf("notification.") === 0)
            return "Attentions"
        return "Events"
    }

    function test_componentBindingManifestsAreImmutableAndMatchCanonicalSfxChannels() {
        const names = ["button", "checkBox", "radioButton", "switch", "textField", "textArea", "slider", "progressBar", "dialog", "sidebar", "floatingPanel", "menu", "menuItem"]
        compare(manifestProbe.manifest.component, "button")
        verify(Object.isFrozen(manifestProbe.manifest))
        compare(names.length, 13)

        let boundEventCount = 0
        for (let i = 0; i < names.length; ++i) {
            manifestProbe.controlKind = names[i]
            const manifest = manifestProbe.manifest
            verify(manifest !== null, "Missing immutable manifest for " + names[i])
            compare(manifest.component, names[i])
            verify(Object.isFrozen(manifest))
            verify(Object.isFrozen(manifest.surfaces))
            verify(Object.isFrozen(manifest.events))

            const seenRoles = []
            for (let j = 0; j < manifest.surfaces.length; ++j) {
                const binding = manifest.surfaces[j]
                verify(binding.role.indexOf("n0.surface.") === 0)
                verify(seenRoles.indexOf(binding.region) < 0, "Duplicate region " + binding.region)
                seenRoles.push(binding.region)
            }

            const seenEvents = []
            for (let j = 0; j < manifest.events.length; ++j) {
                const binding = manifest.events[j]
                verify(sfx.eventIds.indexOf(binding.id) >= 0, "Manifest references unknown canonical event " + binding.id)
                compare(sfx.channelFor(binding.id), binding.channel)
                verify(binding.trigger.length > 0)
                verify(Object.isFrozen(binding))
                verify(Object.isFrozen(binding.context))
                verify(binding.context.indexOf("controlKind") >= 0)
                verify(seenEvents.indexOf(binding.id) < 0, "Duplicate event binding " + binding.id + " on " + names[i])
                seenEvents.push(binding.id);
                ++boundEventCount
            }
            if (names[i] === "progressBar")
                compare(manifest.events.length, 0)
        }
        verify(boundEventCount > 0)
        manifestProbe.controlKind = "sidebar"
        const sidebarOpen = manifestProbe.manifest.events.find(function (entry) {
            return entry.id === "n0.sfx.sidebar.open"
        })
        verify(sidebarOpen !== undefined)
        verify(sidebarOpen.context.indexOf("presentation") >= 0)
        manifestProbe.controlKind = "checkBox"
        verify(!manifestProbe.dispatch("control.activate", {
            inputSource: "programmatic"
        }), "A Component dispatched an event outside its immutable manifest.")
        manifestProbe.controlKind = "button"
        verify(!manifestProbe.dispatch("n0.sfx.feedback.success", {
            inputSource: "programmatic"
        }), "A Component dispatched a host-owned outcome event.")
    }

    function test_componentSfxRejectsInvalidTypedAndUnboundContextSelectors() {
        const dispatcher = n0metryRuntime.sfxDispatcher
        dispatcher.clear()
        manifestProbe.controlKind = "button"

        const validContext = {
            inputSource: "pointer",
            pointerDevice: "mouse",
            pointerType: "generic",
            pointerButton: "primary",
            gesture: "tap",
            tapCount: "1"
        }
        verify(manifestProbe.dispatch("control.click.single", validContext))
        compare(dispatcher.events.length, 1)
        compare(dispatcher.events[0].context.controlKind, "button")
        compare(dispatcher.events[0].context.pointerDevice, "mouse")

        const acceptedCount = dispatcher.events.length
        verify(!manifestProbe.dispatch("control.click.single", {
            inputSource: "pointer",
            pointerDevice: "telepathy"
        }))
        verify(!manifestProbe.dispatch("control.focus.enter", {
            inputSource: "pointer",
            pointerDevice: "mouse"
        }))
        verify(!manifestProbe.dispatch("control.click.single", {
            inputSource: "pointer",
            secretText: "must-not-cross-the-dispatch-boundary"
        }))
        verify(!manifestProbe.dispatch("control.click.single", {
            inputSource: "pointer",
            controlKind: "sidebar"
        }))
        verify(!manifestProbe.dispatch("control.activate", {
            inputSource: "programmatic",
            controlRole: "primary"
        }))
        compare(dispatcher.events.length, acceptedCount)

        manifestProbe.controlKind = "sidebar"
        verify(manifestProbe.dispatch("sidebar.open", {
            inputSource: "programmatic",
            stateTransition: "closedToOpen",
            presentation: "Overlay"
        }))
        const overlayCount = dispatcher.events.length
        verify(!manifestProbe.dispatch("sidebar.open", {
            inputSource: "programmatic",
            stateTransition: "closedToOpen",
            presentation: "Docked"
        }))
        compare(dispatcher.events.length, overlayCount)
    }

    function test_typographyRoleFallbackAndGlobalScaleComposition() {
        const base = typography.resolve("body")
        compare(base.role, "body")
        fuzzyCompare(base.pixelSize, 16, 0.001)
        fuzzyCompare(base.lineHeight, 1.45, 0.001)
        compare(typography.settingsMetadata.properties[0].name, "roles")
        compare(typography.settingsMetadata.properties[0].properties.length, 10)
        compare(typography.settings.roles.body.family, "sans-serif")

        typography.globalContext = {
            "ui.scale": 125,
            "text.scale": 150,
            "density.mode": "spacious"
        }
        const scaled = typography.resolve("body")
        fuzzyCompare(scaled.pixelSize, 30, 0.001)
        fuzzyCompare(scaled.letterSpacing, 0, 0.001)
        // Density never multiplies text metrics.
        fuzzyCompare(scaled.lineHeight, 1.45, 0.001)

        const fallback = typography.resolve("unknown.role")
        compare(fallback.role, "body")
        fuzzyCompare(fallback.pixelSize, 30, 0.001)
    }

    function test_publicTypographyFacadeAndProviderTextStyleUseResolvedRoles() {
        const role = Theme.Typography.role("title")
        compare(role.role, "title")
        fuzzyCompare(role.pixelSize, 24, 0.001)

        compare(captionProbe.role, "caption")
        fuzzyCompare(captionProbe.font.pixelSize, 12, 0.001)
        fuzzyCompare(captionProbe.lineHeight, 1.3, 0.001)

        const providerText = typography.textStyle.createObject(this, {
            role: "caption",
            text: "provider-owned caption"
        })
        verify(providerText !== null)
        fuzzyCompare(providerText.font.pixelSize, 12, 0.001)
        fuzzyCompare(providerText.lineHeight, 1.3, 0.001)
        compare(providerText.font.family, "sans-serif")
        providerText.width = 220
        providerText.height = providerText.implicitHeight
        verify(waitForRendering(providerText, 3000), "Installed provider TextStyle did not reach the Qt Quick renderer.")
        const rendered = grabImage(providerText)
        verify(rendered.width > 0 && rendered.height > 0, "Installed provider TextStyle produced an empty render target.")
        let glyphPainted = false
        for (let y = 0; y < rendered.height && !glyphPainted; ++y) {
            for (let x = 0; x < rendered.width; ++x) {
                if (rendered.alpha(x, y) > 0) {
                    glyphPainted = true
                    break
                }
            }
        }
        verify(glyphPainted, "Installed provider TextStyle did not paint text glyphs.")
        providerText.destroy()
    }

    function test_effectsPackageIsInstalledButBehaviorRemainsUnavailableWithoutLaw() {
        const effects = providerTestHost.effectsProvider
        verify(effects !== null)
        compare(effects.available, false)
        verify(effects.diagnostic.indexOf("No approved Effects Design Law") >= 0)
        compare(effects.settingsMetadata.properties.length, 0)
    }

    function test_installedIconProviderMapsAndRejectsMissingAssets() {
        verify(iconography.hasIcon("close"))
        verify(iconography.hasIcon("search"))
        verify(!iconography.hasIcon("not-a-real-icon"))

        const icon = iconography.iconAsset.createObject(this, {
            name: "close",
            iconSize: 20,
            color: "#00E5FF"
        })
        verify(icon !== null)
        verify(icon.valid)
        compare(icon.pathData, icon.iconMap.close)
        fuzzyCompare(icon.width, 20, 0.001)
        verify(waitForRendering(icon, 3000), "Icon asset did not reach the Qt Quick renderer.")
        const rendered = grabImage(icon)
        compare(rendered.width, 20)
        compare(rendered.height, 20)
        verify(rendered.alpha(10, 10) > 0, "The Close icon did not paint its center stroke.")

        icon.name = "not-a-real-icon"
        verify(!icon.valid)
        compare(icon.pathData, "")
        icon.destroy()
    }

    function test_publicIconFacadeTracksNameSizeAndTint() {
        const icon = Qt.createQmlObject('import QtQuick; import N0metry.Icons 1.0; Icon { name: "check"; size: 18; color: "#00E5FF" }', this, "m14-icon.qml")
        verify(icon !== null)
        tryVerify(function () {
            return icon.available
        }, 3000)
        compare(icon.width, 18)
        icon.name = "close"
        tryVerify(function () {
            return icon.available
        }, 3000)
        verify(waitForRendering(icon, 3000), "Public Icon facade did not render its provider asset.")
        const rendered = grabImage(icon)
        compare(rendered.width, 18)
        compare(rendered.height, 18)
        verify(rendered.alpha(9, 9) > 0, "The public Icon facade did not paint the Close icon.")
        icon.name = "missing"
        tryVerify(function () {
            return !icon.available
        }, 3000)
        icon.destroy()
    }

    function test_motionPolicyUsesAccessibilityContextAndProviderEasing() {
        compare(Motion.Policy.reducedMotion, false)
        compare(Motion.Policy.duration("standard"), 160)
        compare(Motion.Policy.easing("enter"), Easing.OutCubic)
        verify(Motion.Policy.enabled())
        compare(motionAnimationProbe.duration, 160)
        compare(motionAnimationProbe.easing.type, Easing.OutQuad)
        verify(motionTransitionProbe.enabled)

        motion.accessibilityContext = {
            reducedMotion: true
        }
        compare(Motion.Policy.reducedMotion, true)
        compare(Motion.Policy.duration("standard"), 0)
        compare(Motion.Policy.easing("standard"), Easing.Linear)
        verify(!Motion.Policy.enabled())
        compare(motionAnimationProbe.duration, 0)
        verify(!motionTransitionProbe.enabled)

        motion.accessibilityContext = {
            reducedMotion: false
        }
        compare(Motion.Policy.duration("standard"), 160)
    }

    function test_sfxRegistryHasFixedChannelsAndCompleteCanonicalEvents() {
        compare(sfx.channelNames.join(","), "Events,Attentions,Response")
        compare(sfx.eventIds.length, 89)
        compare(new Set(sfx.eventIds).size, sfx.eventIds.length)
        const channelCounts = {
            Events: 0,
            Attentions: 0,
            Response: 0
        }
        for (let i = 0; i < sfx.eventIds.length; ++i) {
            const eventId = sfx.eventIds[i]
            const expectedChannel = expectedCanonicalSfxChannel(eventId)
            compare(sfx.channelFor(eventId), expectedChannel,
                "Canonical channel mismatch for " + eventId)
            channelCounts[expectedChannel] += 1
        }
        compare(channelCounts.Events, 34)
        compare(channelCounts.Attentions, 20)
        compare(channelCounts.Response, 35)
        compare(sfx.preset(), "All sounds")
        verify(Object.isFrozen(sfx.events))
        verify(Object.isFrozen(sfx.events[0]))
        verify(Object.isFrozen(sfx.eventIds))
        verify(sfx.channelEnabled("Events"))
        verify(sfx.channelEnabled("Attentions"))
        verify(sfx.channelEnabled("Response"))
        verify(Object.isFrozen(sfx.channelNames))
        verify(Object.isFrozen(sfx.presetMap["All sounds"]))
        verify(sfx.hasCompleteEventMappings())
        compare(sfx.channelFor("n0.sfx.control.open"), "Attentions")
        compare(sfx.channelFor("n0.sfx.control.close"), "Attentions")
        compare(sfx.settingsMetadata.properties[0].properties.length, 3)
        compare(sfx.settingsMetadata.properties[1].properties.length, 89)
        compare(sfx.defaultAssetPaths().length, 8)
        compare(sfx.playbackService.maxVoices, 8)
        compare(sfx.playbackService.preloadedPaths.length, 8)
        verify(Object.isFrozen(sfx.defaultMappings))
        verify(Object.isFrozen(sfx.presetMap))
        verify(sfx.playbackService.backendDiagnostic.length > 0)

        fallbackVoice.fallbackIndex = 0
        fallbackVoice.pendingPlayback = false
        fallbackVoice.source = ""
        verify(sfx.playbackService.tryFallbackOrSkip(fallbackVoice))
        compare(fallbackVoice.fallbackIndex, 1)
        compare(fallbackVoice.pendingPlayback, true)
        compare(fallbackVoice.source.toString(), "file:///tmp/event.wav")
        fallbackVoice.status = SoundEffect.Error
        verify(sfx.playbackService.tryFallbackOrSkip(fallbackVoice))
        compare(fallbackVoice.fallbackIndex, 2)
        compare(fallbackVoice.pendingPlayback, true)
        compare(fallbackVoice.source.toString(), "file:///tmp/family.wav")
        fallbackVoice.status = SoundEffect.Error
        compare(sfx.playbackService.tryFallbackOrSkip(fallbackVoice), false)
        compare(fallbackVoice.pendingPlayback, false)

        if (!sfx.playbackService.audioOutputAvailable) {
            const unavailable = sfx.playbackService.play("../data.d/audio/click.wav", 0.2, "n0.sfx.control.activate", "Events")
            compare(unavailable, false)
        }
    }

    function test_sfxNoOutputDeviceFailsClosed() {
        if (!expectNoAudioOutput)
            return
        verify(!sfx.playbackService.audioOutputAvailable,
            "The no-output verification process unexpectedly discovered an audio device.")
        const voices = sfx.playbackService.voices
        compare(voices.length, 8)
        tryVerify(function () {
            return voices.every(function (voice) {
                return voice.source.toString().length > 0
            })
        }, 3000, "Voice sources were not queued when no output device existed.")
        playbackSkippedSpy.clear()
        verify(!sfx.playbackService.play(
            "../data.d/audio/click.wav",
            0.8,
            "n0.sfx.control.activate",
            "Events"
        ))
        compare(playbackSkippedSpy.count, 1)
        compare(playbackSkippedSpy.signalArguments[0][0], "n0.sfx.control.activate")
        verify(playbackSkippedSpy.signalArguments[0][1].indexOf("No audio output device") >= 0)
    }

    function test_sfxPreloadedSoundEffectPlaybackReachesAvailableOutput() {
        verify(sfx.playbackService.audioOutputAvailable,
            "The Qt Multimedia test must expose the configured virtual audio output.")
        const voices = sfx.playbackService.voices
        compare(voices.length, 8)
        wait(5000)
        const allSourcesAssigned = voices.every(function (voice) {
            return voice.source.toString().length > 0
        })
        verify(allSourcesAssigned,
            "Preloaded voice sources were not assigned independently of output readiness.")
        if (!sfx.playbackService.audioOutputAvailable) {
            compare(sfx.playbackService.play(
                "../data.d/audio/click.wav",
                0.8,
                "n0.sfx.control.activate",
                "Events"
            ), false)
            return
        }
        const allVoicesReady = voices.every(function (voice) {
            return voice.status === SoundEffect.Ready
        })
        const voiceStates = voices.map(function (voice, index) {
            return index + ": status=" + voice.status
                + ", source=" + voice.source.toString()
                + ", playing=" + voice.playing
        }).join(" | ")
        verify(allVoicesReady,
            "Packaged SoundEffect voices did not reach Ready. " + voiceStates
            + "; outputs=" + sfx.playbackService.audioOutputAvailable
            + "; preloaded=" + sfx.playbackService.preloadedPaths.join(",")
            + "; backend=" + sfx.playbackService.backendDiagnostic)

        playbackStartedSpy.clear()
        verify(sfx.playbackService.play(
            "../data.d/audio/click.wav",
            0.8,
            "n0.sfx.control.activate",
            "Events"
        ), sfx.playbackService.backendDiagnostic)
        tryVerify(function () {
            return playbackStartedSpy.count === 1
        }, 3000, "The preloaded SoundEffect voice did not start playback.")
        compare(playbackStartedSpy.signalArguments[0][0], "n0.sfx.control.activate")
        compare(playbackStartedSpy.signalArguments[0][1], "Events")
        tryVerify(function () {
            for (let i = 0; i < voices.length; ++i) {
                if (voices[i].playing)
                    return false
            }
            return true
        }, 5000, "The bounded SoundEffect voice did not complete playback.")

        playbackStartedSpy.clear()
        const audition = sfx.audition("n0.sfx.control.activate")
        verify(audition.valid, audition.diagnostic)
        tryVerify(function () {
            return playbackStartedSpy.count === 1
        }, 3000, "Audition did not use the installed provider's playback path.")
        compare(playbackStartedSpy.signalArguments[0][0], "n0.sfx.control.activate")

        // Exercise actual SoundEffect error -> event fallback -> family
        // fallback progression, ending in a packaged WAV that reaches output.
        ignoreWarning(/QSoundEffect: Error decoding source file:\/\/\/tmp\/n0metry-missing-(primary|event)[.]wav/)
        playbackStartedSpy.clear()
        verify(sfx.playbackService.play(
            "file:///tmp/n0metry-missing-primary.wav",
            0.8,
            "n0.sfx.control.check",
            "Events",
            [
                "file:///tmp/n0metry-missing-event.wav",
                "../data.d/audio/click.wav"
            ]
        ))
        tryVerify(function () {
            return playbackStartedSpy.count === 1
        }, 5000, "SoundEffect did not recover through the ordered WAV fallback chain.")
        compare(playbackStartedSpy.signalArguments[0][0], "n0.sfx.control.check")
        verify(voices.some(function (voice) {
            return voice.eventId === "n0.sfx.control.check"
                && voice.source.toString().indexOf("/data.d/audio/click.wav") >= 0
        }), "Playback did not advance to the packaged final fallback asset.")

        const originalVoices = sfx.playbackService.voices
        const originalCursor = sfx.playbackService.voiceCursor
        priorityVoiceProbe.playing = true
        priorityVoiceProbe.pendingPlayback = false
        priorityVoiceProbe.priority = 3
        priorityVoiceProbe.stopCount = 0
        priorityVoiceProbe.status = SoundEffect.Null
        priorityVoiceProbe.source = "file:///tmp/busy.wav"
        const occupiedVoices = []
        for (let i = 0; i < sfx.playbackService.maxVoices; ++i)
            occupiedVoices.push(priorityVoiceProbe)
        sfx.playbackService.voices = occupiedVoices
        const lowPriorityRejected = sfx.playbackService.play(
            "../data.d/audio/click.wav",
            0.5,
            "n0.sfx.pointer.hover.enter",
            "Response"
        )
        compare(lowPriorityRejected, false)
        compare(priorityVoiceProbe.stopCount, 0,
            "A lower-priority response must not interrupt an attention voice.")

        priorityVoiceProbe.priority = 1
        const higherPriorityAccepted = sfx.playbackService.play(
            "../data.d/audio/click.wav",
            0.5,
            "n0.sfx.control.activate",
            "Events"
        )
        verify(higherPriorityAccepted)
        compare(priorityVoiceProbe.stopCount, 1,
            "An event may replace the lowest-priority occupied voice.")
        compare(priorityVoiceProbe.eventId, "n0.sfx.control.activate")
        compare(priorityVoiceProbe.channel, "Events")
        compare(priorityVoiceProbe.pendingPlayback, true)
        sfx.playbackService.voices = originalVoices
        sfx.playbackService.voiceCursor = originalCursor
    }

    function test_sfxTypedVariantResolutionAndDeterministicFallback() {
        const slider = sfx.resolveEvent("n0.sfx.control.value.change.step", {
            controlKind: "slider"
        })
        compare(slider.source, "provider-variant")
        compare(slider.filePath, "../data.d/audio/scroll.wav")
        compare(slider.fallbackPath, "../data.d/audio/click.wav")

        const textField = sfx.resolveEvent("n0.sfx.control.press.begin", {
            controlKind: "textField"
        })
        compare(textField.source, "provider-variant")
        compare(textField.filePath, "../data.d/audio/key.wav")

        const defaultResult = sfx.resolveEvent("n0.sfx.control.activate", {
            controlKind: "button"
        })
        compare(defaultResult.source, "event-default")
        compare(defaultResult.filePath, "../data.d/audio/click.wav")

        const chooserOpen = sfx.resolveEvent("n0.sfx.control.open", {})
        compare(chooserOpen.known, true)
        compare(chooserOpen.channel, "Attentions")
        compare(chooserOpen.filePath, "../data.d/audio/open.wav")

        const contextFallback = sfx.resolveEvent("n0.sfx.control.value.change.step", {
            controlKind: "slider",
            inputSource: "pointer",
            pointerDevice: "mouse",
            valueDirection: "increase"
        })
        compare(contextFallback.source, "provider-variant")
        compare(contextFallback.filePath, "../data.d/audio/scroll.wav")
        compare(contextFallback.fallbackPath, "../data.d/audio/click.wav")
        compare(contextFallback.selector, "inputSource=pointer;pointerDevice=mouse;controlKind=slider;valueDirection=increase")

        const componentInputFallback = sfx.resolveEvent("n0.sfx.control.value.change.step", {
            controlKind: "slider",
            inputSource: "pointer",
            pointerDevice: "mouse",
            valueDirection: "decrease",
            gesture: "scroll"
        })
        compare(componentInputFallback.source, "provider-variant")
        compare(componentInputFallback.selector, "inputSource=pointer;pointerDevice=mouse;controlKind=slider")

        const componentFallback = sfx.resolveEvent("n0.sfx.control.value.change.step", {
            controlKind: "slider",
            controlRole: "primary"
        })
        compare(componentFallback.source, "provider-variant")
        compare(componentFallback.selector, "controlKind=slider")

        const inputDeviceFallback = sfx.resolveEvent("n0.sfx.pointer.scroll.step", {
            inputSource: "pointer",
            pointerDevice: "touchpad",
            gesture: "scroll"
        })
        compare(inputDeviceFallback.source, "provider-variant")
        compare(inputDeviceFallback.selector, "inputSource=pointer;pointerDevice=touchpad")

        const noVariantFallback = sfx.resolveEvent("n0.sfx.control.activate", {
            controlKind: "button",
            controlRole: "primary"
        })
        compare(noVariantFallback.source, "event-default")
        compare(noVariantFallback.filePath, "../data.d/audio/click.wav")

        const originalSettings = sfx.settings
        const overrideMap = Object.assign({}, sfx.settings.eventOverrides || ({}), {
            "n0.sfx.control.value.change.step": "/tmp/slider-override.wav"
        })
        sfx.settings = Object.assign({}, sfx.settings, {
            eventOverrides: overrideMap
        })
        const overriddenSlider = sfx.resolveEvent("n0.sfx.control.value.change.step", {
            controlKind: "slider"
        })
        compare(overriddenSlider.source, "user-override")
        compare(overriddenSlider.filePath, "/tmp/slider-override.wav")
        compare(overriddenSlider.channel, "Response",
            "A local override must not change the canonical event channel.")
        compare(overriddenSlider.fallbackPaths.join(","),
            "../data.d/audio/scroll.wav,../data.d/audio/click.wav")
        compare(overriddenSlider.fallbackPath, "../data.d/audio/scroll.wav")
        sfx.settings = originalSettings

        const unknown = sfx.resolveEvent("n0.sfx.not-a-canonical-event", {})
        compare(unknown.known, false)
    }

    function test_sfxPresetsChannelGainsAndEventOverrides() {
        verify(sfx.setPreset("Events").valid)
        compare(sfx.preset(), "Events")
        verify(sfx.channelEnabled("Events"))
        verify(sfx.channelEnabled("Attentions"))
        verify(!sfx.channelEnabled("Response"))

        verify(sfx.setPreset("None").valid)
        compare(sfx.preset(), "None")
        verify(!sfx.channelEnabled("Events"))
        verify(!sfx.channelEnabled("Attentions"))
        verify(!sfx.channelEnabled("Response"))

        verify(sfx.setPreset("All sounds").valid)
        compare(sfx.preset(), "All sounds")
        fuzzyCompare(sfx.channelGain("Events"), 0.8, 0.001)
        fuzzyCompare(sfx.channelGain("Attentions"), 0.85, 0.001)
        fuzzyCompare(sfx.channelGain("Response"), 0.55, 0.001)

        const originalSettings = sfx.settings
        const originalChannels = sfx.settings.channels
        const customChannels = Object.assign({}, originalChannels, {
            Events: Object.assign({}, originalChannels.Events, { gain: 0.31 }),
            Attentions: Object.assign({}, originalChannels.Attentions, { gain: 0.62 }),
            Response: Object.assign({}, originalChannels.Response, { gain: 0.93 })
        })
        sfx.settings = Object.assign({}, sfx.settings, {
            channels: customChannels
        })
        verify(sfx.setPreset("Events").valid)
        fuzzyCompare(sfx.channelGain("Events"), 0.31, 0.001)
        fuzzyCompare(sfx.channelGain("Attentions"), 0.62, 0.001)
        fuzzyCompare(sfx.channelGain("Response"), 0.93, 0.001)
        verify(sfx.setPreset("None").valid)
        fuzzyCompare(sfx.channelGain("Events"), 0.31, 0.001)
        fuzzyCompare(sfx.channelGain("Attentions"), 0.62, 0.001)
        fuzzyCompare(sfx.channelGain("Response"), 0.93, 0.001)
        verify(sfx.setPreset("All sounds").valid)
        fuzzyCompare(sfx.channelGain("Events"), 0.31, 0.001)
        fuzzyCompare(sfx.channelGain("Attentions"), 0.62, 0.001)
        fuzzyCompare(sfx.channelGain("Response"), 0.93, 0.001)
        sfx.settings = originalSettings

        verify(!sfx.setPreset("per-event-gain").valid)
        verify(!sfx.validateLocalOverride("n0.sfx.control.activate", "relative.wav").valid)
        verify(!sfx.validateLocalOverride("n0.sfx.unknown", "/tmp/unknown.wav").valid)
        verify(!sfx.validateLocalOverride("n0.sfx.control.activate", "/tmp/unsupported.ogg").valid)
        verify(sfx.validateLocalOverride("n0.sfx.control.activate", "/tmp/custom.wav").valid)

        const composed = sfx.composeGestureEvents(["n0.sfx.pointer.click.single", "n0.sfx.control.click.single", "n0.sfx.control.click.double", "n0.sfx.control.activate"])
        compare(composed.eventIds.join(","), "n0.sfx.control.activate,n0.sfx.control.click.double")
        compare(composed.suppressedEventIds.length, 2)
        const dispatched = sfx.dispatchGestureEvents(["n0.sfx.pointer.click.single", "n0.sfx.control.click.single", "n0.sfx.control.click.double"], {
            controlKind: "button",
            inputSource: "pointer",
            pointerDevice: "mouse"
        })
        compare(dispatched.composition.eventIds.length, 1)
        compare(dispatched.composition.eventIds[0], "n0.sfx.control.click.double")

        const firstDispatch = sfx.dispatchEvent("n0.sfx.control.activate", {
            controlKind: "button",
            inputSource: "programmatic"
        })
        verify(firstDispatch.accepted)
        const secondDispatch = sfx.dispatchEvent("n0.sfx.control.activate", {
            controlKind: "button",
            inputSource: "programmatic"
        })
        compare(secondDispatch.reason, "coalesced")

        const historyNow = Date.now()
        const oversizedHistory = ({})
        for (let i = 0; i < 300; ++i)
            oversizedHistory["seed-" + i] = historyNow - 10
        sfx.recentEventTimes = oversizedHistory
        const boundedHistoryDispatch = sfx.dispatchEvent("n0.sfx.control.activate", {
            controlKind: "button",
            inputSource: "programmatic"
        })
        verify(boundedHistoryDispatch.accepted)
        compare(Object.keys(sfx.recentEventTimes).length, 256,
            "SFX deduplication history must remain hard-bounded at 256 entries.")

        var invalidFinished = false
        var invalidValid = true
        var invalidDiagnostic = ""
        ignoreWarning(/Could not open media[.] FFmpeg error description: Invalid data found when processing input/)
        ignoreWarning(/QSoundEffect: Error decoding source .*metadata[.]json/)
        const invalidStarted = sfx.playbackService.validateAsset(sfx.packageRoot + "/metadata.json", function (valid, diagnostic) {
            invalidFinished = true
            invalidValid = valid
            invalidDiagnostic = diagnostic
        })
        verify(invalidStarted)
        tryVerify(function () {
            return invalidFinished
        }, 5000)
        compare(invalidValid, false)
        verify(invalidDiagnostic.length > 0)

        const realWav = sfx.packageRoot + "/data.d/audio/click.wav";
        const validation = sfx.validateAndSetEventOverride("n0.sfx.control.activate", realWav)
        verify(validation.pending, validation.diagnostic)
        tryVerify(function () {
            return sfx.lastValidation.eventId === "n0.sfx.control.activate"
        }, 5000)
        verify(sfx.lastValidation.valid, sfx.lastValidation.diagnostic)
        compare(sfx.resolveEvent("n0.sfx.control.activate", {}).source, "user-override")
        sfx.resetEventOverride("n0.sfx.control.activate")

        verify(sfx.setEventOverride("n0.sfx.control.activate", "/tmp/custom.wav").valid)
        const overridden = sfx.resolveEvent("n0.sfx.control.activate", {})
        compare(overridden.source, "user-override")
        compare(overridden.filePath, "/tmp/custom.wav")
        sfx.resetEventOverride("n0.sfx.control.activate")
        compare(sfx.resolveEvent("n0.sfx.control.activate", {}).source, "event-default")
        verify(sfx.setEventOverride("n0.sfx.control.activate", "/tmp/custom.wav").valid)
        verify(sfx.setEventOverride("n0.sfx.control.click.single", "/tmp/click.wav").valid)
        sfx.resetAllOverrides()
        compare(Object.keys(sfx.settings.eventOverrides || ({})).length, 0)
        compare(sfx.resolveEvent("n0.sfx.control.activate", {}).source, "event-default")
    }
}
