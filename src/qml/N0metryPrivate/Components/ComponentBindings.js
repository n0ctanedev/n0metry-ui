.pragma library

function freezeArray(values) {
    return Object.freeze(values.slice())
}

function surface(region, role, condition) {
    return Object.freeze({
        region: region,
        role: role,
        condition: condition || "always"
    })
}

function event(relativeId, channel, trigger, context) {
    return Object.freeze({
        id: "n0.sfx." + relativeId,
        channel: channel,
        trigger: trigger,
        context: freezeArray(context)
    })
}

var hoverContext = ["controlKind", "inputSource", "pointerDevice", "pointerType"]
var focusContext = ["controlKind", "inputSource", "keyboardKind"]
var inputContext = [
    "controlKind", "inputSource", "pointerDevice", "pointerType", "pointerButton",
    "keyboardKind", "keyClass", "keyIdentity", "keyLocation", "isAutoRepeat",
    "gamepadButton", "gesture", "controlRole"
]
var pressContext = inputContext
var clickContext = ["controlKind", "inputSource", "pointerDevice", "pointerType", "pointerButton", "gesture", "tapCount"]
var actionContext = inputContext
var transitionContext = inputContext.concat(["stateTransition"])
var valueContext = inputContext.concat(["valueDirection"])
var overlayContext = ["controlKind", "inputSource", "stateTransition"]

var definitions = {
    button: {
        surfaces: [
            surface("primaryAction", "n0.surface.interactive.primary"),
            surface("focusIndicator", "n0.surface.frame.focus", "focusVisible")
        ],
        events: [
            event("control.hover.enter", "Response", "eligible pointer enters the control", hoverContext),
            event("control.hover.leave", "Response", "eligible pointer leaves the control", hoverContext),
            event("control.focus.enter", "Response", "control receives keyboard or accessibility focus", focusContext),
            event("control.focus.leave", "Response", "control loses keyboard or accessibility focus", focusContext),
            event("control.press.begin", "Response", "activation press begins", pressContext),
            event("control.press.end", "Response", "activation press ends normally", pressContext),
            event("control.press.cancel", "Response", "activation press is canceled or loses its grab", pressContext),
            event("control.press.hold", "Response", "pointer long-press is recognized", ["controlKind", "inputSource", "pointerDevice", "pointerType", "gesture"]),
            event("control.press.repeat", "Response", "accepted auto-repeat activation occurs", ["controlKind", "inputSource", "isAutoRepeat"]),
            event("control.click.single", "Events", "single pointer click is the terminal recognized classification", clickContext),
            event("control.click.double", "Events", "double pointer click is the terminal recognized classification", clickContext),
            event("control.click.multiple", "Events", "multiple pointer click is the terminal recognized classification", clickContext),
            event("control.click.context", "Events", "context invocation is recognized", clickContext),
            event("control.activate", "Events", "enabled non-busy Button accepts activation", actionContext),
            event("control.toggle.activate", "Events", "checkable Button commits unchecked-to-checked", transitionContext),
            event("control.toggle.deactivate", "Events", "checkable Button commits checked-to-unchecked", transitionContext)
        ]
    },
    checkBox: {
        surfaces: [
            surface("indicator", "n0.surface.interactive.quiet"),
            surface("focusIndicator", "n0.surface.frame.focus", "focusVisible")
        ],
        events: [
            event("control.hover.enter", "Response", "eligible pointer enters the control", hoverContext),
            event("control.hover.leave", "Response", "eligible pointer leaves the control", hoverContext),
            event("control.focus.enter", "Response", "control receives keyboard or accessibility focus", focusContext),
            event("control.focus.leave", "Response", "control loses keyboard or accessibility focus", focusContext),
            event("control.press.begin", "Response", "toggle press begins", pressContext),
            event("control.press.end", "Response", "toggle press ends normally", pressContext),
            event("control.press.cancel", "Response", "toggle press is canceled", pressContext),
            event("control.check", "Events", "accepted interaction commits unchecked-to-checked", transitionContext),
            event("control.uncheck", "Events", "accepted interaction commits checked-to-unchecked", transitionContext)
        ]
    },
    radioButton: {
        surfaces: [
            surface("radioControl", "n0.surface.interactive.quiet"),
            surface("selectedMarker", "n0.surface.selection.selected", "checked"),
            surface("focusIndicator", "n0.surface.frame.focus", "focusVisible")
        ],
        events: [
            event("control.hover.enter", "Response", "eligible pointer enters the option", hoverContext),
            event("control.hover.leave", "Response", "eligible pointer leaves the option", hoverContext),
            event("control.focus.enter", "Response", "option receives keyboard or accessibility focus", focusContext),
            event("control.focus.leave", "Response", "option loses keyboard or accessibility focus", focusContext),
            event("control.press.begin", "Response", "selection press begins", pressContext),
            event("control.press.end", "Response", "selection press ends normally", pressContext),
            event("control.press.cancel", "Response", "selection press is canceled", pressContext),
            event("control.select", "Events", "option becomes the selected group member", transitionContext),
            event("control.deselect", "Events", "option loses selection to another group member", transitionContext)
        ]
    },
    switch: {
        surfaces: [
            surface("track", "n0.surface.interactive.quiet"),
            surface("thumb", "n0.surface.interactive.primary"),
            surface("focusIndicator", "n0.surface.frame.focus", "focusVisible")
        ],
        events: [
            event("control.hover.enter", "Response", "eligible pointer enters the switch", hoverContext),
            event("control.hover.leave", "Response", "eligible pointer leaves the switch", hoverContext),
            event("control.focus.enter", "Response", "switch receives keyboard or accessibility focus", focusContext),
            event("control.focus.leave", "Response", "switch loses keyboard or accessibility focus", focusContext),
            event("control.press.begin", "Response", "toggle press begins", pressContext),
            event("control.press.end", "Response", "toggle press ends normally", pressContext),
            event("control.press.cancel", "Response", "toggle press is canceled", pressContext),
            event("control.toggle.activate", "Events", "accepted interaction commits unchecked-to-checked", transitionContext),
            event("control.toggle.deactivate", "Events", "accepted interaction commits checked-to-unchecked", transitionContext)
        ]
    },
    textField: {
        surfaces: [
            surface("editableWell", "n0.surface.background.sunken"),
            surface("fieldBoundary", "n0.surface.frame.default"),
            surface("focusIndicator", "n0.surface.frame.focus", "focusVisible"),
            surface("validationMessage", "n0.surface.feedback.danger", "invalid && validationMessage is non-empty")
        ],
        events: [
            event("control.focus.enter", "Response", "field receives focus", focusContext),
            event("control.focus.leave", "Response", "field loses focus", focusContext),
            event("control.edit.begin", "Response", "first user-originated text mutation in an edit session", inputContext),
            event("control.edit.clear", "Events", "user edit changes a non-empty value to empty", inputContext),
            event("control.validation.accept", "Events", "configured validator accepts at user commit boundary", inputContext),
            event("control.validation.reject", "Events", "configured validator rejects at user commit boundary", inputContext),
            event("control.edit.commit", "Events", "edit session is successfully accepted or finished", inputContext)
        ]
    },
    textArea: {
        surfaces: [
            surface("editableWell", "n0.surface.background.sunken"),
            surface("fieldBoundary", "n0.surface.frame.default"),
            surface("focusIndicator", "n0.surface.frame.focus", "focusVisible"),
            surface("validationMessage", "n0.surface.feedback.danger", "invalid && validationMessage is non-empty")
        ],
        events: [
            event("control.focus.enter", "Response", "text area receives focus", focusContext),
            event("control.focus.leave", "Response", "text area loses focus", focusContext),
            event("control.edit.begin", "Response", "first user-originated text mutation in an edit session", inputContext),
            event("control.edit.clear", "Events", "user edit changes non-empty content to empty", ["controlKind", "inputSource"])
        ]
    },
    slider: {
        surfaces: [
            surface("unfilledTrack", "n0.surface.background.sunken"),
            surface("filledTrack", "n0.surface.interactive.primary"),
            surface("thumb", "n0.surface.interactive.primary"),
            surface("focusIndicator", "n0.surface.frame.focus", "focusVisible")
        ],
        events: [
            event("control.focus.enter", "Response", "slider receives focus", focusContext),
            event("control.focus.leave", "Response", "slider loses focus", focusContext),
            event("control.press.begin", "Response", "value-adjustment press begins", pressContext),
            event("control.press.end", "Response", "value-adjustment press ends normally", pressContext),
            event("control.press.cancel", "Response", "value-adjustment press is canceled", pressContext),
            event("control.value.change.begin", "Response", "first effective user-originated value change in a session", valueContext),
            event("control.value.change.step", "Response", "each effective intermediate user value adjustment", valueContext),
            event("control.value.change.commit", "Events", "changed value is committed when adjustment ends", valueContext)
        ]
    },
    progressBar: {
        surfaces: [
            surface("track", "n0.surface.background.sunken"),
            surface("progress", "n0.surface.feedback.information")
        ],
        events: []
    },
    dialog: {
        surfaces: [
            surface("modalBody", "n0.surface.overlay.modal", "open"),
            surface("modalScrim", "n0.surface.overlay.scrim", "open")
        ],
        events: [
            event("dialog.open", "Attentions", "closed-to-open presentation completes", overlayContext),
            event("dialog.close", "Attentions", "open-to-closed visibility transition completes", overlayContext),
            event("dialog.accept", "Events", "accept() completes the accepted result", actionContext),
            event("dialog.reject", "Events", "reject() completes the rejected result", actionContext)
        ]
    },
    sidebar: {
        surfaces: [
            surface("dockedBody", "n0.surface.background.panel", "presentation=Docked"),
            surface("overlayBody", "n0.surface.background.raised", "presentation=Overlay && open"),
            surface("modalScrim", "n0.surface.overlay.scrim", "presentation=Overlay && modal && open")
        ],
        events: [
            event("sidebar.open", "Attentions", "Overlay visibility changes closed-to-open", ["controlKind", "inputSource", "stateTransition", "presentation"]),
            event("sidebar.close", "Attentions", "Overlay visibility changes open-to-closed", ["controlKind", "inputSource", "stateTransition", "presentation"])
        ]
    },
    floatingPanel: {
        surfaces: [
            surface("panelBody", "n0.surface.overlay.popover", "open")
        ],
        events: [
            event("floatingPanel.open", "Attentions", "anchored panel presentation completes closed-to-open", overlayContext),
            event("floatingPanel.close", "Attentions", "panel visibility transition completes open-to-closed", overlayContext)
        ]
    },
    menu: {
        surfaces: [
            surface("menuBody", "n0.surface.overlay.popover", "menu presentation")
        ],
        events: [
            event("menu.open", "Attentions", "menu presentation completes closed-to-open", overlayContext),
            event("menu.close", "Attentions", "menu visibility transition completes open-to-closed", overlayContext)
        ]
    },
    menuItem: {
        surfaces: [
            surface("actionRow", "n0.surface.interactive.quiet"),
            surface("currentItemHighlight", "n0.surface.selection.highlighted", "hovered or keyboard-active"),
            surface("focusIndicator", "n0.surface.frame.focus", "focusVisible")
        ],
        events: [
            event("control.hover.enter", "Response", "eligible pointer enters the menu item", hoverContext),
            event("control.hover.leave", "Response", "eligible pointer leaves the menu item", hoverContext),
            event("control.focus.enter", "Response", "menu item receives navigation focus", focusContext),
            event("control.focus.leave", "Response", "menu item loses navigation focus", focusContext),
            event("menuItem.activate", "Events", "enabled MenuItem completes triggered action", actionContext),
            event("menuItem.check", "Events", "checkable MenuItem commits unchecked-to-checked", transitionContext),
            event("menuItem.uncheck", "Events", "checkable MenuItem commits checked-to-unchecked", transitionContext)
        ]
    }
}

var manifests = Object.freeze((function () {
    var result = {}
    Object.keys(definitions).forEach(function (kind) {
        var definition = definitions[kind]
        result[kind] = Object.freeze({
            component: kind,
            controlKind: kind === "progressBar" ? "" : kind,
            surfaces: freezeArray(definition.surfaces),
            events: freezeArray(definition.events)
        })
    })
    return result
})())

var componentNames = Object.freeze(Object.keys(manifests))

function manifestFor(componentName) {
    return manifests[componentName] || null
}
 
var contextValueSets = Object.freeze({
    inputSource: freezeArray(["pointer", "keyboard", "gamepad", "accessibility", "programmatic", "unknown"]),
    pointerDevice: freezeArray(["mouse", "touchpad", "touchscreen", "stylus", "airbrush", "puck", "unknown"]),
    pointerType: freezeArray(["generic", "finger", "pen", "eraser", "cursor", "unknown"]),
    pointerButton: freezeArray(["primary", "secondary", "middle", "back", "forward", "barrel", "eraser", "none", "other"]),
    keyboardKind: freezeArray(["physical", "onScreen", "accessibility", "remote", "unknown"]),
    keyClass: freezeArray(["printable", "whitespace", "modifier", "navigation", "editing", "confirm", "cancel", "function", "system", "keypad", "media", "unknown"]),
    keyIdentity: freezeArray(["enter", "return", "space", "escape", "tab", "backspace", "delete", "arrow", "home", "end", "page", "modifier", "function", "keypad", "other"]),
    keyLocation: freezeArray(["main", "keypad", "unknown"]),
    tapCount: freezeArray(["1", "2", "3", "4plus"]),
    gamepadButton: freezeArray(["confirm", "cancel", "primary", "secondary", "shoulder", "trigger", "dpad", "stickClick", "other"]),
    gesture: freezeArray(["tap", "doubleTap", "longPress", "drag", "scroll", "none"]),
    controlKind: freezeArray(["button", "toolButton", "checkBox", "radioButton", "switch", "slider", "textField", "textArea", "comboBox", "menu", "menuItem", "dialog", "sidebar", "floatingPanel", "scrollRegion"]),
    controlRole: freezeArray(["primary", "secondary", "destructive", "confirm", "cancel", "navigation", "utility"]),
    stateTransition: freezeArray(["inactiveToActive", "activeToInactive", "uncheckedToChecked", "checkedToUnchecked", "collapsedToExpanded", "expandedToCollapsed", "closedToOpen", "openToClosed"]),
    valueDirection: freezeArray(["increase", "decrease", "other"]),
    presentation: freezeArray(["Overlay"])
})

function validateContext(manifest, eventBinding, context) {
    var candidate = context === undefined || context === null ? {} : context
    if (!candidate || typeof candidate !== "object" || Array.isArray(candidate))
        return { valid: false, diagnostic: "SFX context must be a plain selector object." }

    var validated = {}
    var keys = Object.keys(candidate)
    for (var i = 0; i < keys.length; ++i) {
        var key = keys[i]
        var value = candidate[key]
        if (eventBinding.context.indexOf(key) < 0)
            return { valid: false, diagnostic: "SFX selector '" + key + "' is not permitted for " + eventBinding.id + "." }

        if (key === "controlKind") {
            if (value !== manifest.controlKind)
                return { valid: false, diagnostic: "SFX controlKind is owned by the canonical Component manifest." }
        } else if (key === "isAutoRepeat") {
            if (typeof value !== "boolean")
                return { valid: false, diagnostic: "SFX selector 'isAutoRepeat' must be boolean." }
        } else {
            var allowedValues = contextValueSets[key]
            if (!allowedValues || typeof value !== "string" || allowedValues.indexOf(value) < 0)
                return { valid: false, diagnostic: "SFX selector '" + key + "' has an unsupported value." }
        }
        validated[key] = value
    }

    validated.controlKind = manifest.controlKind
    return { valid: true, context: Object.freeze(validated), diagnostic: "" }
}
