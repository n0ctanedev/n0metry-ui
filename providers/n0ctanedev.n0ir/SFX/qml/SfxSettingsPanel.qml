import QtQuick

import QtQuick.Controls

Column {
    id: root

    spacing: 12
    property var provider: typeof n0metryRuntime !== "undefined" ? n0metryRuntime.sfxProvider : null
    property string selectedEvent: ""
    property string localPath: ""
    property string statusText: ""

    function updateChannel(name, field, value) {
        if (!provider)
            return
        const result = provider.setChannelSetting(name, field, value)
        statusText = result.valid ? "Saved." : result.diagnostic
    }

    Label {
        text: "Playback preset"
    }

    ComboBox {
        width: 380
        model: ["All sounds", "Events", "None", "Custom"]
        currentIndex: model.indexOf(root.provider ? root.provider.preset() : "All sounds")
        onActivated: {
            if (currentText !== "Custom" && root.provider) {
                const result = root.provider.setPreset(currentText)
                root.statusText = result.valid ? "Saved." : result.diagnostic
            }
        }
    }

    Repeater {
        model: ["Events", "Attentions", "Response"]
        delegate: Column {
            required property string modelData

            Label {
                text: modelData
            }

            CheckBox {
                text: "Enabled"
                checked: root.provider ? root.provider.channelEnabled(modelData) : false
                onClicked: root.updateChannel(modelData, "enabled", checked)
            }

            Slider {
                id: gainSlider
                property real pendingGain: 0
                from: 0
                to: 1
                Binding {
                    target: gainSlider
                    property: "value"
                    value: root.provider ? Math.sqrt(root.provider.channelGain(modelData)) : 0
                    when: !gainSlider.pressed
                }
                onValueChanged: if (pressed)
                    pendingGain = value * value
                onPressedChanged: {
                    if (pressed)
                        pendingGain = value * value
                    else
                        root.updateChannel(modelData, "gain", pendingGain)
                }
            }
        }
    }

    Label {
        text: "Local WAV override (exact canonical event)"
    }

    ComboBox {
        id: eventPicker
        width: 380
        model: root.provider ? root.provider.eventIds : []
        onActivated: root.selectedEvent = currentText
        Component.onCompleted: if (count > 0)
            root.selectedEvent = currentText
    }

    TextField {
        width: 380
        placeholderText: "/absolute/path/to/sound.wav"
        text: root.localPath
        onTextChanged: root.localPath = text
    }

    Row {
        spacing: 8

        Button {
            text: "Validate and apply"
            onClicked: {
                const result = root.provider.validateAndSetEventOverride(root.selectedEvent, root.localPath)
                root.statusText = result.diagnostic
            }
        }

        Button {
            text: "Audition"
            onClicked: {
                const result = root.provider.audition(root.selectedEvent)
                root.statusText = result.diagnostic
            }
        }

        Button {
            text: "Reset event"
            onClicked: {
                const result = root.provider.resetEventOverride(root.selectedEvent)
                root.statusText = result.valid ? "Event override removed." : result.diagnostic
            }
        }

        Button {
            text: "Reset all"
            onClicked: {
                const result = root.provider.resetAllOverrides()
                root.statusText = result.valid ? "All overrides removed." : result.diagnostic
            }
        }
    }

    Label {
        text: root.provider && root.provider.playbackService ? root.provider.playbackService.backendDiagnostic : "SFX provider unavailable."
        wrapMode: Text.Wrap
    }

    Label {
        text: root.statusText
        wrapMode: Text.Wrap
    }

    Connections {
        target: root.provider

        function onLocalOverrideValidationFinished(eventId, path, valid, diagnostic) {
            root.statusText = valid ? "Validated and applied the WAV override for " + eventId + "." : diagnostic
        }
    }
}
