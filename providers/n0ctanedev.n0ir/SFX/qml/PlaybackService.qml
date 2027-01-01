import QtQuick

import QtMultimedia

Item {
    id: root

    visible: false
    property int maxVoices: 8
    property var voices: []
    property int voiceCursor: 0
    property var preloadedPaths: []
    property string backendDiagnostic: "Initializing the Qt Multimedia backend."
    readonly property bool audioOutputAvailable: mediaDevices.audioOutputs.length > 0

    MediaDevices {
        id: mediaDevices
    }

    signal playbackStarted(string eventId, string channel)
    signal playbackSkipped(string eventId, string reason)

    Component {
        id: voiceFactory

        SoundEffect {
            id: voiceObject

            property string eventId: ""
            property string channel: ""
            property int priority: 0
            property double startedAt: 0
            property bool pendingPlayback: false
            property var fallbackSources: []
            property int fallbackIndex: 0
            loops: 1

            onStatusChanged: {
                if (status === SoundEffect.Ready && pendingPlayback) {
                    pendingPlayback = false
                    play()
                    root.playbackStarted(eventId, channel)
                } else if (status === SoundEffect.Error && pendingPlayback) {
                    root.tryFallbackOrSkip(voiceObject)
                }
                root.refreshBackendStatus()
            }
        }
    }

    Component {
        id: validatorFactory

        SoundEffect {
            loops: 1
            volume: 0
        }
    }

    Connections {
        target: mediaDevices

        function onAudioOutputsChanged() {
            root.applyPreloadedSources()
            root.refreshBackendStatus()
        }
    }

    Component.onCompleted: {
        const pool = []
        for (let i = 0; i < maxVoices; ++i)
            pool.push(voiceFactory.createObject(root))
        voices = pool
        // Component.onCompleted ordering across provider/child objects is
        // undefined. Re-apply any preload request that arrived before the
        // voice pool was created.
        applyPreloadedSources()
        refreshBackendStatus()
    }

    function refreshBackendStatus() {
        if (!audioOutputAvailable) {
            backendDiagnostic = "No audio output device is available. WAV assets can still be validated; playback will remain silent."
            return
        }
        let ready = 0
        let errors = 0
        for (let i = 0; i < voices.length; ++i) {
            if (voices[i].status === SoundEffect.Ready)
                ready++
            else if (voices[i].status === SoundEffect.Error)
                errors++
        }
        if (ready > 0)
            backendDiagnostic = "Qt Multimedia has loaded " + ready + " WAV playback voice(s)."
        else if (voices.length > 0 && errors === voices.length)
            backendDiagnostic = "All playback voices reported a multimedia load/backend error."
        else if (voices.length === 0)
            backendDiagnostic = "No bounded playback voices are available."
        else
            backendDiagnostic = "Qt Multimedia is preparing the packaged WAV assets."
    }

    function applyPreloadedSources() {
        // Source preparation is independent of device availability. A device can
        // appear after this component completes; preload now and gate only play().
        for (let i = 0; i < preloadedPaths.length && i < voices.length; ++i) {
            voices[i].volume = 0
            voices[i].source = Qt.resolvedUrl(preloadedPaths[i])
        }
    }

    function preload(paths) {
        const unique = []
        for (let i = 0; i < paths.length && unique.length < maxVoices; ++i) {
            if (paths[i] && unique.indexOf(paths[i]) < 0)
                unique.push(paths[i])
        }
        preloadedPaths = unique
        applyPreloadedSources()
        refreshBackendStatus()
        return unique.length
    }

    function validateAsset(path, onFinished) {
        const validator = validatorFactory.createObject(root)
        if (!validator)
            return false
        let finished = false
        const finish = function (valid, diagnostic) {
            if (finished)
                return
            finished = true
            validator.stop()
            if (onFinished)
                onFinished(valid, diagnostic)
            validator.destroy()
        }
        validator.statusChanged.connect(function () {
            if (validator.status === SoundEffect.Ready) {
                finish(true, "The WAV file loaded successfully through the QSoundEffect playback class.")
            } else if (validator.status === SoundEffect.Error) {
                finish(false, "The WAV file is missing, corrupt, unreadable, or unsupported by QSoundEffect.")
            }
        })
        validator.source = Qt.resolvedUrl(path)
        if (validator.status === SoundEffect.Ready)
            finish(true, "The WAV file loaded successfully through the QSoundEffect playback class.")
        else if (validator.status === SoundEffect.Error)
            finish(false, "The WAV file is missing, corrupt, unreadable, or unsupported by QSoundEffect.")
        return true
    }

    function tryFallbackOrSkip(voice) {
        const fallbacks = voice.fallbackSources || []
        while (voice.fallbackIndex < fallbacks.length) {
            const nextSource = fallbacks[voice.fallbackIndex++]
            if (!nextSource || nextSource.toString() === voice.source.toString())
                continue
            voice.pendingPlayback = true
            voice.source = nextSource
            if (voice.status === SoundEffect.Ready && voice.pendingPlayback) {
                voice.pendingPlayback = false
                voice.play()
                playbackStarted(voice.eventId, voice.channel)
            }
            return true
        }
        voice.pendingPlayback = false
        playbackSkipped(voice.eventId, "The mapped WAV and all provider fallback paths could not be loaded.")
        return false
    }

    function play(path, gain, eventId, channel, fallbackPaths) {
        if (!audioOutputAvailable) {
            playbackSkipped(eventId, "No audio output device is available; playback was safely skipped.")
            refreshBackendStatus()
            return false
        }
        if (!path || voices.length === 0) {
            playbackSkipped(eventId, "No audio path or playback voice is available.")
            return false
        }
        const resolved = Qt.resolvedUrl(path)
        const priority = channel === "Attentions" ? 3 : channel === "Events" ? 2 : 1
        let voice = null
        for (let i = 0; i < voices.length; ++i) {
            const candidate = voices[(voiceCursor + i) % voices.length]
            if (!candidate.playing && !candidate.pendingPlayback && candidate.source.toString() === resolved.toString()) {
                voice = candidate
                voiceCursor = (voiceCursor + i + 1) % voices.length
                break
            }
        }
        if (!voice) {
            for (let i = 0; i < voices.length; ++i) {
                const candidate = voices[(voiceCursor + i) % voices.length]
                if (!candidate.playing && !candidate.pendingPlayback) {
                    voice = candidate
                    voiceCursor = (voiceCursor + i + 1) % voices.length
                    break
                }
            }
        }
        if (!voice) {
            let weakest = voices[0]
            for (let i = 1; i < voices.length; ++i) {
                if (voices[i].priority < weakest.priority || (voices[i].priority === weakest.priority && voices[i].startedAt < weakest.startedAt))
                    weakest = voices[i]
            }
            if (weakest.priority > priority) {
                playbackSkipped(eventId, "All bounded playback voices are occupied by higher-priority cues.")
                return false
            }
            voice = weakest
            voice.stop()
            voice.pendingPlayback = false
        }

        voice.eventId = eventId
        voice.channel = channel
        voice.priority = priority
        voice.startedAt = Date.now()
        voice.volume = Math.max(0, Math.min(1, Number(gain) || 0))
        const requestedFallbacks = Array.isArray(fallbackPaths) ? fallbackPaths
            : fallbackPaths ? [fallbackPaths] : []
        const fallbackUrls = []
        for (let i = 0; i < requestedFallbacks.length; ++i) {
            const fallbackUrl = Qt.resolvedUrl(requestedFallbacks[i])
            if (fallbackUrl.toString() !== resolved.toString()
                    && fallbackUrls.every(function (item) {
                        return item.toString() !== fallbackUrl.toString()
                    }))
                fallbackUrls.push(fallbackUrl)
        }
        voice.fallbackSources = fallbackUrls
        voice.fallbackIndex = 0
        if (voice.source.toString() === resolved.toString() && voice.status === SoundEffect.Ready) {
            voice.play()
            playbackStarted(eventId, channel)
            return true
        }
        voice.pendingPlayback = true
        voice.source = resolved
        if (voice.status === SoundEffect.Ready && voice.pendingPlayback) {
            voice.pendingPlayback = false
            voice.play()
            playbackStarted(eventId, channel)
        } else if (voice.status === SoundEffect.Error) {
            return tryFallbackOrSkip(voice)
        }
        return true
    }

    function stopAll() {
        for (let i = 0; i < voices.length; ++i) {
            voices[i].pendingPlayback = false
            voices[i].fallbackSources = []
            voices[i].fallbackIndex = 0
            voices[i].stop()
        }
    }
}
