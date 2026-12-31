
import QtQuick



import "./data.d/qml/EventRegistry.js" as EventRegistry



import "./data.d/qml/AudioMappings.js" as AudioMappings



import "./qml" as Exports



Item {

    id: provider
    visible: false
    width: 0
    height: 0
    property var settings: ({
            channels: {
                Events: {
                    enabled: true,
                    gain: 0.8
                },
                Attentions: {
                    enabled: true,
                    gain: 0.85
                },
                Response: {
                    enabled: true,
                    gain: 0.55
                }
            },
            eventOverrides: ({})
        })
    readonly property var events: EventRegistry.events
    readonly property var eventIds: Object.freeze(events.map(function (e) {
        return e.id
    }))
    readonly property var channelNames: EventRegistry.channels
    readonly property var presetMap: EventRegistry.presetChannels
    readonly property var defaultMappings: AudioMappings.mappings
    readonly property Item playbackService: playbackServiceObject
    readonly property Component settingsPanel: Component {
        Exports.SfxSettingsPanel {}
    }
    Exports.PlaybackService {
        id: playbackServiceObject
    }
    property var recentEventTimes: ({})



    function resolveEvent(id, context) {
        return EventRegistry.resolve(id, context || ({}), defaultMappings, settings.eventOverrides || ({}))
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
        settings = Object.assign({}, settings, {
            channels: channels
        })
        return {
            valid: true,
            diagnostic: ""
        }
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
                diagnostic: "Only WAV/PCM local audio overrides are supported."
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
        const overrides = Object.assign({}, settings.eventOverrides || ({}))
        overrides[id] = path
        settings = Object.assign({}, settings, {
            eventOverrides: overrides
        })
        return {
            valid: true,
            diagnostic: ""
        }
    }
    function resetEventOverride(id) {
        const overrides = Object.assign({}, settings.eventOverrides || ({}))
        delete overrides[id]
        settings = Object.assign({}, settings, {
            eventOverrides: overrides
        })
    }
    function resetAllOverrides() {
        settings = Object.assign({}, settings, {
            eventOverrides: ({})
        })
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
        const now = Date.now(), last = recentEventTimes[deduplicationKey] || 0
        if (now - last < (result.channel === "Response" ? 45 : 16))
            return {
                accepted: true,
                played: false,
                reason: "coalesced",
                channel: result.channel
            }
        const recent = Object.assign({}, recentEventTimes)
        recent[deduplicationKey] = now
        recentEventTimes = recent
        const played = playbackServiceObject.play(result.filePath, channelGain(result.channel), id, result.channel)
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
        const played = playbackServiceObject.play(result.filePath, channelGain(result.channel), id, result.channel)
        return {
            valid: played,
            diagnostic: played ? "" : "The backend could not play the WAV asset."
        }
    }
    readonly property var settingsMetadata: ({
            schemaVersion: 1,
            properties: [
                {
                    name: "channels",
                    type: "object",
                    properties: [
                        {
                            name: "Events",
                            type: "object",
                            properties: [
                                {
                                    name: "enabled",
                                    type: "boolean"
                                },
                                {
                                    name: "gain",
                                    type: "real",
                                    minimum: 0,
                                    maximum: 1
                                }
                            ]
                        },
                        {
                            name: "Attentions",
                            type: "object",
                            properties: [
                                {
                                    name: "enabled",
                                    type: "boolean"
                                },
                                {
                                    name: "gain",
                                    type: "real",
                                    minimum: 0,
                                    maximum: 1
                                }
                            ]
                        },
                        {
                            name: "Response",
                            type: "object",
                            properties: [
                                {
                                    name: "enabled",
                                    type: "boolean"
                                },
                                {
                                    name: "gain",
                                    type: "real",
                                    minimum: 0,
                                    maximum: 1
                                }
                            ]
                        }
                    ]
                },
                {
                    name: "eventOverrides",
                    type: "object",
                    description: "Exact canonical event ID to absolute local WAV path; path only, not identity.",
                    properties: [
                        {
                            name: "n0.sfx.pointer.hover.enter",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.pointer.hover.leave",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.pointer.button.down",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.pointer.button.up",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.pointer.button.cancel",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.pointer.gesture.longPress",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.pointer.gesture.drag.begin",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.pointer.gesture.drag.end",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.pointer.gesture.drag.cancel",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.pointer.scroll.begin",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.pointer.scroll.step",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.pointer.scroll.end",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.pointer.click.single",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.pointer.click.double",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.pointer.click.multiple",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.pointer.click.context",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.keyboard.key.down",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.keyboard.key.up",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.keyboard.key.repeat",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.keyboard.navigation.move",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.keyboard.shortcut.invoke",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.keyboard.confirm",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.keyboard.cancel",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.gamepad.button.down",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.gamepad.button.up",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.gamepad.button.repeat",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.gamepad.navigation.move",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.gamepad.confirm",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.gamepad.cancel",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.control.hover.enter",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.control.hover.leave",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.control.focus.enter",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.control.focus.leave",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.control.press.begin",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.control.press.end",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.control.press.cancel",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.control.press.hold",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.control.press.repeat",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.control.value.change.begin",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.control.value.change.step",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.control.value.change.cancel",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.control.edit.begin",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.control.edit.cancel",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.control.disabled.attempt",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.control.click.single",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.control.click.double",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.control.click.multiple",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.control.click.context",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.control.activate",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.control.toggle.activate",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.control.toggle.deactivate",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.control.check",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.control.uncheck",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.control.select",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.control.deselect",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.control.value.change.commit",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.control.edit.commit",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.control.edit.clear",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.control.validation.accept",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.control.validation.reject",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.control.expand",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.control.collapse",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.dialog.open",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.dialog.close",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.dialog.accept",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.dialog.reject",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.sidebar.open",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.sidebar.close",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.sidebar.expand",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.sidebar.collapse",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.floatingPanel.open",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.floatingPanel.close",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.menu.open",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.menu.close",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.menuItem.activate",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.menuItem.check",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.menuItem.uncheck",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.feedback.info",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.feedback.success",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.feedback.warning",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.feedback.error",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.operation.start",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.operation.complete",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.operation.fail",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.operation.cancel",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.notification.arrive",
                            type: "string"
                        },
                        {
                            name: "n0.sfx.notification.dismiss",
                            type: "string"
                        }
                    ]
                }
            ]
        })

}
