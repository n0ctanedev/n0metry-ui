import QtQuick

import "./data.d/qml/EventRegistry.js" as EventRegistry

import "./data.d/qml/AudioMappings.js" as AudioMappings

import "./qml" as Exports

Item {
    id: provider

    visible: false
    width: 0
    height: 0

    // Installed defaults are injected from defaults.json by the host.
    property var settings: ({})
    property string packageRoot: ""
    property var recentEventTimes: ({})
    property var pendingOverrideValidations: ({})
    property var lastValidation: ({})

    readonly property var events: EventRegistry.events
    readonly property var eventIds: Object.freeze(events.map(function (event) {
        return event.id
    }))
    readonly property var channelNames: EventRegistry.channels
    readonly property var presetMap: EventRegistry.presetChannels
    readonly property var defaultMappings: AudioMappings.mappings
    readonly property Item playbackService: playbackServiceObject
    readonly property Component settingsPanel: Component {
        Exports.SfxSettingsPanel {}
    }
    readonly property string backendDiagnostic: playbackServiceObject.backendDiagnostic

    signal localOverrideValidationFinished(string eventId, string path, bool valid, string diagnostic)

    Exports.PlaybackService {
        id: playbackServiceObject
    }

    Component.onCompleted: playbackServiceObject.preload(defaultAssetPaths())

    function overrideSettingDescriptors() {
        return events.map(function (event) {
            return {
                name: event.id,
                applyBehavior: "Live",
                type: "string",
                description: "Absolute local WAV path overriding only this event's packaged sound."
            }
        })
    }

    readonly property var settingsMetadata: ({
            schemaVersion: 1,
            properties: [
                {
                    name: "channels",
                    applyBehavior: "Live",
                    type: "object",
                    description: "The fixed N0metry Events, Attentions and Response playback channels.",
                    properties: [
                        {
                            name: "Events",
                            applyBehavior: "Live",
                            type: "object",
                            description: "Direct interaction and semantic action-result playback.",
                            properties: [
                                {
                                    name: "enabled",
                                    applyBehavior: "Live",
                                    type: "boolean",
                                    description: "Whether Events-channel playback is enabled."
                                },
                                {
                                    name: "gain",
                                    applyBehavior: "Live",
                                    type: "real",
                                    description: "Normalized Events-channel gain.",
                                    minimum: 0,
                                    maximum: 1
                                }
                            ]
                        },
                        {
                            name: "Attentions",
                            applyBehavior: "Live",
                            type: "object",
                            description: "Attention cues for overlays, notifications and outcomes.",
                            properties: [
                                {
                                    name: "enabled",
                                    applyBehavior: "Live",
                                    type: "boolean",
                                    description: "Whether Attentions-channel playback is enabled."
                                },
                                {
                                    name: "gain",
                                    applyBehavior: "Live",
                                    type: "real",
                                    description: "Normalized Attentions-channel gain.",
                                    minimum: 0,
                                    maximum: 1
                                }
                            ]
                        },
                        {
                            name: "Response",
                            applyBehavior: "Live",
                            type: "object",
                            description: "Cosmetic and low-level input-response playback.",
                            properties: [
                                {
                                    name: "enabled",
                                    applyBehavior: "Live",
                                    type: "boolean",
                                    description: "Whether Response-channel playback is enabled."
                                },
                                {
                                    name: "gain",
                                    applyBehavior: "Live",
                                    type: "real",
                                    description: "Normalized Response-channel gain.",
                                    minimum: 0,
                                    maximum: 1
                                }
                            ]
                        }
                    ]
                },
                {
                    name: "eventOverrides",
                    applyBehavior: "Live",
                    type: "object",
                    description: "User-owned event-to-local-file mappings. A mapping changes the clip, never the event identity or channel.",
                    properties: overrideSettingDescriptors()
                }
            ]
        })

    function channelFor(id) {
        return EventRegistry.channelFor(id)
    }

    function defaultAssetPaths() {
        const result = []
        const seen = ({})
        for (let i = 0; i < eventIds.length; ++i) {
            const mapping = defaultMappings[eventIds[i]]
            if (!mapping)
                continue
            if (mapping.default && !seen[mapping.default]) {
                seen[mapping.default] = true
                result.push(mapping.default)
            }
            const variants = mapping.variants || ({})
            Object.keys(variants).forEach(function (key) {
                const path = variants[key]
                if (path && !seen[path]) {
                    seen[path] = true
                    result.push(path)
                }
            })
        }
        return result
    }

    function hasCompleteEventMappings() {
        for (let i = 0; i < eventIds.length; ++i) {
            const mapping = defaultMappings[eventIds[i]]
            if (!mapping || (!mapping.default && !Object.keys(mapping.variants || ({})).length))
                return false
        }
        return true
    }

    function resolveEvent(id, context) {
        return EventRegistry.resolve(id, context || ({}), defaultMappings, settings.eventOverrides || ({}))
    }

    function persistSetting(path, value) {
        if (typeof n0metryRuntime === "undefined" || !n0metryRuntime)
            return {
                valid: false,
                diagnostic: "N0metry Runtime settings service is unavailable."
            }
        const result = n0metryRuntime.updateProviderSetting("SFX", path, value)
        return {
            valid: !!result.success,
            diagnostic: result.diagnostic || ""
        }
    }

    function resetPersistentSetting(path) {
        if (typeof n0metryRuntime === "undefined" || !n0metryRuntime)
            return {
                valid: false,
                diagnostic: "N0metry Runtime settings service is unavailable."
            }
        const result = n0metryRuntime.resetProviderSetting("SFX", path)
        return {
            valid: !!result.success,
            diagnostic: result.diagnostic || ""
        }
    }

    function setChannelSetting(name, field, value) {
        return persistSetting(["channels", name, field], value)
    }

    function channelEnabled(name) {
        const item = settings.channels && settings.channels[name]
        return !!(item && item.enabled)
    }

    function channelGain(name) {
        const item = settings.channels && settings.channels[name]
        return item && Number.isFinite(item.gain) ? Math.max(0, Math.min(1, item.gain)) : 0
    }

    function preset() {
        return EventRegistry.presetName(settings.channels)
    }

    function setPreset(name) {
        const presetSettings = EventRegistry.presetChannels[name]
        if (!presetSettings)
            return {
                valid: false,
                diagnostic: "Choose All sounds, Events, or None."
            }
        const channels = Object.assign({}, settings.channels || ({}))
        for (let i = 0; i < EventRegistry.channels.length; ++i) {
            const channel = EventRegistry.channels[i]
            const current = Object.assign({}, channels[channel] || ({}))
            current.enabled = presetSettings[channel] === true
            channels[channel] = current
        }
        return persistSetting(["channels"], channels)
    }

    function validateLocalOverride(id, path) {
        if (!EventRegistry.isKnownEvent(id))
            return {
                valid: false,
                diagnostic: "Unknown canonical event ID."
            }
        if (typeof path !== "string" || !path.length || path[0] !== "/")
            return {
                valid: false,
                diagnostic: "Use an absolute local file path."
            }
        if (!/\.wav$/i.test(path))
            return {
                valid: false,
                diagnostic: "Only WAV/PCM local audio overrides are supported by this provider."
            }
        return {
            valid: true,
            diagnostic: ""
        }
    }

    function setEventOverride(id, path) {
        const result = validateLocalOverride(id, path)
        if (!result.valid)
            return result
        return persistSetting(["eventOverrides", id], path)
    }

    function validateAndSetEventOverride(id, path) {
        const syntax = validateLocalOverride(id, path)
        if (!syntax.valid)
            return syntax
        if (pendingOverrideValidations[id])
            return {
                valid: false,
                pending: true,
                diagnostic: "This event's file is already being validated."
            }
        const pending = Object.assign({}, pendingOverrideValidations)
        pending[id] = true
        pendingOverrideValidations = pending
        const started = playbackServiceObject.validateAsset(path, function (valid, diagnostic) {
            const next = Object.assign({}, pendingOverrideValidations)
            delete next[id]
            pendingOverrideValidations = next
            const applied = valid ? setEventOverride(id, path) : {
                valid: false,
                diagnostic: diagnostic
            }
            const accepted = valid && applied.valid
            const finalDiagnostic = accepted ? diagnostic : applied.diagnostic
            lastValidation = {
                eventId: id,
                path: path,
                valid: accepted,
                diagnostic: finalDiagnostic
            }
            localOverrideValidationFinished(id, path, accepted, finalDiagnostic)
        })
        if (!started) {
            const next = Object.assign({}, pendingOverrideValidations)
            delete next[id]
            pendingOverrideValidations = next
            return {
                valid: false,
                pending: false,
                diagnostic: "Could not start WAV validation."
            }
        }
        return {
            valid: false,
            pending: true,
            diagnostic: "Validating the WAV with the active Qt Multimedia loader."
        }
    }

    function resetEventOverride(id) {
        return resetPersistentSetting(["eventOverrides", id])
    }

    function resetAllOverrides() {
        return resetPersistentSetting(["eventOverrides"])
    }

    // Playback-only gesture composition. Canonical events remain dispatched by
    // the Component; this helper selects one audible terminal click cue.
    function composeGestureEvents(eventTokens) {
        const clickRank = {
            single: 1,
            double: 2,
            multiple: 3
        }
        let winner = ""
        let winnerRank = -1
        const preserved = []
        for (let i = 0; i < eventTokens.length; ++i) {
            const token = eventTokens[i]
            if (!EventRegistry.isKnownEvent(token))
                continue
            const match = token.match(/^n0\.sfx\.(pointer|control)\.click\.(single|double|multiple)$/)
            if (!match) {
                preserved.push(token)
                continue
            }
            const semanticRank = match[1] === "control" ? 10 : 0
            const rank = semanticRank + clickRank[match[2]]
            if (rank > winnerRank) {
                winner = token
                winnerRank = rank
            }
        }
        if (winner)
            preserved.push(winner)
        return {
            eventIds: preserved,
            suppressedEventIds: eventTokens.filter(function (token) {
                return EventRegistry.isKnownEvent(token) && preserved.indexOf(token) < 0
            })
        }
    }

    function dispatchGestureEvents(eventTokens, context) {
        const composition = composeGestureEvents(eventTokens)
        const results = []
        for (let i = 0; i < composition.eventIds.length; ++i)
            results.push(dispatchEvent(composition.eventIds[i], context || ({})))
        return {
            accepted: true,
            composition: composition,
            playbackResults: results
        }
    }

    function dispatchEvent(id, context) {
        const result = resolveEvent(id, context || ({}))
        if (!result.known)
            return {
                accepted: false,
                played: false,
                reason: "unknown-event"
            }
        if (!channelEnabled(result.channel))
            return {
                accepted: true,
                played: false,
                reason: "channel-disabled",
                channel: result.channel
            }
        if (!result.filePath)
            return {
                accepted: true,
                played: false,
                reason: "silent-fallback",
                channel: result.channel
            }
        const deduplicationKey = id + "|" + EventRegistry.contextKey(context || ({}))
        const now = Date.now()
        const last = recentEventTimes[deduplicationKey] || 0
        if (now - last < (result.channel === "Response" ? 45 : 16))
            return {
                accepted: true,
                played: false,
                reason: "coalesced",
                channel: result.channel
            }
        const recent = Object.assign({}, recentEventTimes)
        recent[deduplicationKey] = now
        Object.keys(recent).forEach(function (key) {
            if (now - recent[key] > 1000)
                delete recent[key]
        })
        const recentKeys = Object.keys(recent).sort(function (left, right) {
            return recent[left] - recent[right] || (left < right ? -1 : left > right ? 1 : 0)
        })
        while (recentKeys.length > 256)
            delete recent[recentKeys.shift()]
        recentEventTimes = recent
        const played = playbackServiceObject.play(result.filePath, channelGain(result.channel), id, result.channel, result.fallbackPaths)
        return {
            accepted: true,
            played: played,
            eventId: id,
            channel: result.channel,
            source: result.source
        }
    }

    function audition(id) {
        const result = resolveEvent(id, {
            inputSource: "programmatic"
        })
        if (!result.known || !result.filePath)
            return {
                valid: false,
                diagnostic: "No mapped WAV is available for this event."
            }
        const played = playbackServiceObject.play(result.filePath, channelGain(result.channel), id, result.channel, result.fallbackPaths)
        return {
            valid: played,
            diagnostic: played ? "Playback requested." : playbackServiceObject.backendDiagnostic
        }
    }
}
