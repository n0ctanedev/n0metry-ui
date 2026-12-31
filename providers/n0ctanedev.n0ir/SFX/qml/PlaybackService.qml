import QtQuick
import QtMultimedia

Item {
    id: root
    visible: false
    property int maxVoices: 8
    property var voices: []
    property int voiceCursor: 0

    signal playbackStarted(string eventId, string channel)
    signal playbackSkipped(string eventId, string reason)

    Component {
        id: voiceFactory
        SoundEffect {
            property string eventId: ""
            property string channel: ""
            property int priority: 0
            property double startedAt: 0
            property bool pendingPlayback: false
            loops: 1

            onStatusChanged: {
                if (status === SoundEffect.Ready && pendingPlayback) {
                    pendingPlayback = false
                    play()
                    root.playbackStarted(eventId, channel)
                } else if (status === SoundEffect.Error) {
                    pendingPlayback = false
                    root.playbackSkipped(eventId,
                        "The multimedia backend could not load the WAV file.")
                }
            }
        }
    }

    Component.onCompleted: {
        const pool = []
        for (let i = 0; i < maxVoices; ++i)
            pool.push(voiceFactory.createObject(root))
        voices = pool
    }

    function play(path, gain, eventId, channel) {
        if (!path || voices.length === 0) {
            playbackSkipped(eventId, "No audio path or playback voice is available.")
            return false
        }
        const priority = channel === "Attentions" ? 3 : channel === "Events" ? 2 : 1
        let voice = null
        for (let i = 0; i < voices.length; ++i) {
            const candidate = voices[(voiceCursor + i) % voices.length]
            if (!candidate.playing && !candidate.pendingPlayback) {
                voice = candidate
                voiceCursor = (voiceCursor + i + 1) % voices.length
                break
            }
        }
        if (!voice) {
            let weakest = voices[0]
            for (let i = 1; i < voices.length; ++i) {
                if (voices[i].priority < weakest.priority
                        || (voices[i].priority === weakest.priority
                            && voices[i].startedAt < weakest.startedAt))
                    weakest = voices[i]
            }
            if (weakest.priority > priority) {
                playbackSkipped(eventId,
                    "All bounded playback voices are occupied by higher-priority cues.")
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
        voice.pendingPlayback = true
        voice.source = Qt.resolvedUrl(path)

        if (voice.status === SoundEffect.Ready && voice.pendingPlayback) {
            voice.pendingPlayback = false
            voice.play()
            playbackStarted(eventId, channel)
            return true
        }
        if (voice.status === SoundEffect.Ready || voice.status === SoundEffect.Loading)
            return true

        voice.pendingPlayback = false
        playbackSkipped(eventId, "The WAV asset is missing, corrupt, or unsupported.")
        return false
    }

    function stopAll() {
        for (let i = 0; i < voices.length; ++i) {
            voices[i].pendingPlayback = false
            voices[i].stop()
        }
    }
}
