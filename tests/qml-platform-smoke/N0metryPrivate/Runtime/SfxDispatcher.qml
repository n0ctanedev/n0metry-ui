import QtQml

// Test-only Engine dispatcher proof. The provider returns a file path for the
// exact canonical event token; the dispatcher never asks the provider to
// invent an event or rewrite its identity.
QtObject {
    id: root

    property string preset: "All sounds"
    property var channelGains: ({
        Events: 0.8,
        Attentions: 0.8,
        Response: 0.35
    })
    property var userMappings: ({})
    property var sfxProvider
    property var playbackService

    readonly property var channelByEvent: ({
        "n0.sfx.pointer.hover.enter": "Response",
        "n0.sfx.pointer.hover.leave": "Response",
        "n0.sfx.control.activate": "Events"
    })

    signal eventDispatched(string eventToken, string channel, var context)
    signal playbackSkipped(string eventToken, string reason)
    signal dispatchRejected(string eventToken, string reason)

    function channelEnabled(channel) {
        if (preset === "All sounds")
            return true
        if (preset === "Events")
            return channel !== "Response"
        return false
    }

    function dispatch(eventToken, context) {
        const channel = channelByEvent[eventToken]
        if (!channel) {
            dispatchRejected(eventToken, "Unknown canonical SFX event token.")
            return false
        }

        const safeContext = context || ({})
        // Event identity is dispatched before playback filtering. Muting or a
        // missing mapping therefore never cancels or rewrites the event.
        eventDispatched(eventToken, channel, safeContext)

        if (!channelEnabled(channel)) {
            playbackSkipped(eventToken, "Channel disabled by playback preset.")
            return true
        }

        let filePath = userMappings[eventToken]
        if (!filePath && sfxProvider
                && typeof sfxProvider.audioFileForEvent === "function") {
            filePath = sfxProvider.audioFileForEvent(eventToken, safeContext)
        }

        if (typeof filePath !== "string" || filePath.length === 0) {
            playbackSkipped(eventToken, "No valid provider or user audio-file mapping.")
            return true
        }

        const gain = Number(channelGains[channel])
        if (!Number.isFinite(gain) || gain <= 0) {
            playbackSkipped(eventToken, "Channel gain is zero or invalid.")
            return true
        }

        if (!playbackService || typeof playbackService.play !== "function") {
            playbackSkipped(eventToken, "Shared per-engine playback service is unavailable.")
            return true
        }

        // This service is shared by all Components in this engine. The real
        // Qt Multimedia playback backend is implemented in M14.
        playbackService.play(filePath, gain, eventToken, channel)
        return true
    }
}
