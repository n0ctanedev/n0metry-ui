.pragma library
var contextSelectors = Object.freeze(["inputSource","pointerDevice","pointerType","pointerButton","keyboardKind","keyClass","keyIdentity","keyLocation","tapCount","isAutoRepeat","gamepadButton","gesture","controlKind","controlRole","stateTransition","valueDirection","presentation"])
var channels = Object.freeze(["Events","Attentions","Response"])
var events = Object.freeze([{"id":"n0.sfx.pointer.hover.enter","family":"pointer","channel":"Response"},{"id":"n0.sfx.pointer.hover.leave","family":"pointer","channel":"Response"},{"id":"n0.sfx.pointer.button.down","family":"pointer","channel":"Response"},{"id":"n0.sfx.pointer.button.up","family":"pointer","channel":"Response"},{"id":"n0.sfx.pointer.button.cancel","family":"pointer","channel":"Response"},{"id":"n0.sfx.pointer.gesture.longPress","family":"pointer","channel":"Response"},{"id":"n0.sfx.pointer.gesture.drag.begin","family":"pointer","channel":"Response"},{"id":"n0.sfx.pointer.gesture.drag.end","family":"pointer","channel":"Response"},{"id":"n0.sfx.pointer.gesture.drag.cancel","family":"pointer","channel":"Response"},{"id":"n0.sfx.pointer.scroll.begin","family":"pointer","channel":"Response"},{"id":"n0.sfx.pointer.scroll.step","family":"pointer","channel":"Response"},{"id":"n0.sfx.pointer.scroll.end","family":"pointer","channel":"Response"},{"id":"n0.sfx.pointer.click.single","family":"pointer","channel":"Events"},{"id":"n0.sfx.pointer.click.double","family":"pointer","channel":"Events"},{"id":"n0.sfx.pointer.click.multiple","family":"pointer","channel":"Events"},{"id":"n0.sfx.pointer.click.context","family":"pointer","channel":"Events"},{"id":"n0.sfx.keyboard.key.down","family":"keyboard","channel":"Response"},{"id":"n0.sfx.keyboard.key.up","family":"keyboard","channel":"Response"},{"id":"n0.sfx.keyboard.key.repeat","family":"keyboard","channel":"Response"},{"id":"n0.sfx.keyboard.navigation.move","family":"keyboard","channel":"Response"},{"id":"n0.sfx.keyboard.shortcut.invoke","family":"keyboard","channel":"Events"},{"id":"n0.sfx.keyboard.confirm","family":"keyboard","channel":"Events"},{"id":"n0.sfx.keyboard.cancel","family":"keyboard","channel":"Events"},{"id":"n0.sfx.gamepad.button.down","family":"gamepad","channel":"Response"},{"id":"n0.sfx.gamepad.button.up","family":"gamepad","channel":"Response"},{"id":"n0.sfx.gamepad.button.repeat","family":"gamepad","channel":"Response"},{"id":"n0.sfx.gamepad.navigation.move","family":"gamepad","channel":"Response"},{"id":"n0.sfx.gamepad.confirm","family":"gamepad","channel":"Events"},{"id":"n0.sfx.gamepad.cancel","family":"gamepad","channel":"Events"},{"id":"n0.sfx.control.hover.enter","family":"control","channel":"Response"},{"id":"n0.sfx.control.hover.leave","family":"control","channel":"Response"},{"id":"n0.sfx.control.focus.enter","family":"control","channel":"Response"},{"id":"n0.sfx.control.focus.leave","family":"control","channel":"Response"},{"id":"n0.sfx.control.press.begin","family":"control","channel":"Response"},{"id":"n0.sfx.control.press.end","family":"control","channel":"Response"},{"id":"n0.sfx.control.press.cancel","family":"control","channel":"Response"},{"id":"n0.sfx.control.press.hold","family":"control","channel":"Response"},{"id":"n0.sfx.control.press.repeat","family":"control","channel":"Response"},{"id":"n0.sfx.control.value.change.begin","family":"control","channel":"Response"},{"id":"n0.sfx.control.value.change.step","family":"control","channel":"Response"},{"id":"n0.sfx.control.value.change.cancel","family":"control","channel":"Response"},{"id":"n0.sfx.control.edit.begin","family":"control","channel":"Response"},{"id":"n0.sfx.control.edit.cancel","family":"control","channel":"Response"},{"id":"n0.sfx.control.disabled.attempt","family":"control","channel":"Response"},{"id":"n0.sfx.control.click.single","family":"control","channel":"Events"},{"id":"n0.sfx.control.click.double","family":"control","channel":"Events"},{"id":"n0.sfx.control.click.multiple","family":"control","channel":"Events"},{"id":"n0.sfx.control.click.context","family":"control","channel":"Events"},{"id":"n0.sfx.control.activate","family":"control","channel":"Events"},{"id":"n0.sfx.control.toggle.activate","family":"control","channel":"Events"},{"id":"n0.sfx.control.toggle.deactivate","family":"control","channel":"Events"},{"id":"n0.sfx.control.check","family":"control","channel":"Events"},{"id":"n0.sfx.control.uncheck","family":"control","channel":"Events"},{"id":"n0.sfx.control.select","family":"control","channel":"Events"},{"id":"n0.sfx.control.deselect","family":"control","channel":"Events"},{"id":"n0.sfx.control.value.change.commit","family":"control","channel":"Events"},{"id":"n0.sfx.control.edit.commit","family":"control","channel":"Events"},{"id":"n0.sfx.control.edit.clear","family":"control","channel":"Events"},{"id":"n0.sfx.control.validation.accept","family":"control","channel":"Events"},{"id":"n0.sfx.control.validation.reject","family":"control","channel":"Events"},{"id":"n0.sfx.control.expand","family":"control","channel":"Events"},{"id":"n0.sfx.control.collapse","family":"control","channel":"Events"},{"id":"n0.sfx.dialog.open","family":"dialog","channel":"Attentions"},{"id":"n0.sfx.dialog.close","family":"dialog","channel":"Attentions"},{"id":"n0.sfx.dialog.accept","family":"dialog","channel":"Events"},{"id":"n0.sfx.dialog.reject","family":"dialog","channel":"Events"},{"id":"n0.sfx.sidebar.open","family":"sidebar","channel":"Attentions"},{"id":"n0.sfx.sidebar.close","family":"sidebar","channel":"Attentions"},{"id":"n0.sfx.sidebar.expand","family":"sidebar","channel":"Events"},{"id":"n0.sfx.sidebar.collapse","family":"sidebar","channel":"Events"},{"id":"n0.sfx.floatingPanel.open","family":"floatingPanel","channel":"Attentions"},{"id":"n0.sfx.floatingPanel.close","family":"floatingPanel","channel":"Attentions"},{"id":"n0.sfx.menu.open","family":"menu","channel":"Attentions"},{"id":"n0.sfx.menu.close","family":"menu","channel":"Attentions"},{"id":"n0.sfx.menuItem.activate","family":"menuItem","channel":"Events"},{"id":"n0.sfx.menuItem.check","family":"menuItem","channel":"Events"},{"id":"n0.sfx.menuItem.uncheck","family":"menuItem","channel":"Events"},{"id":"n0.sfx.feedback.info","family":"feedback","channel":"Attentions"},{"id":"n0.sfx.feedback.success","family":"feedback","channel":"Attentions"},{"id":"n0.sfx.feedback.warning","family":"feedback","channel":"Attentions"},{"id":"n0.sfx.feedback.error","family":"feedback","channel":"Attentions"},{"id":"n0.sfx.operation.start","family":"operation","channel":"Attentions"},{"id":"n0.sfx.operation.complete","family":"operation","channel":"Attentions"},{"id":"n0.sfx.operation.fail","family":"operation","channel":"Attentions"},{"id":"n0.sfx.operation.cancel","family":"operation","channel":"Attentions"},{"id":"n0.sfx.notification.arrive","family":"notification","channel":"Attentions"},{"id":"n0.sfx.notification.dismiss","family":"notification","channel":"Attentions"},{"id":"n0.sfx.control.open","family":"control","channel":"Attentions"},{"id":"n0.sfx.control.close","family":"control","channel":"Attentions"}].map(function(event) {
    return Object.freeze(event)
}))
var eventById = Object.freeze((function() {
    var result = {}
    for (var i=0; i<events.length; ++i) result[events[i].id]=events[i]
    return result
})())
var presetChannels = Object.freeze((function() {
    var result = {
        "All sounds": { Events: true, Attentions: true, Response: true },
        "Events": { Events: true, Attentions: true, Response: false },
        "None": { Events: false, Attentions: false, Response: false }
    }
    Object.keys(result).forEach(function(name) {
        Object.freeze(result[name])
    })
    return result
})())
function isKnownEvent(id) { return !!eventById[id] }
function channelFor(id) { return eventById[id] ? eventById[id].channel : "" }
function presetName(settings) {
    var c=settings||({})
    var e=!!(c.Events&&c.Events.enabled), a=!!(c.Attentions&&c.Attentions.enabled), r=!!(c.Response&&c.Response.enabled)
    if(e&&a&&r)return "All sounds"
    if(e&&a&&!r)return "Events"
    if(!e&&!a&&!r)return "None"
    return "Custom"
}
function contextKey(context) {
    var values=[]
    for(var i=0;i<contextSelectors.length;++i) {
        var key=contextSelectors[i], value=context&&context[key]
        if(value!==undefined&&value!==null&&value!=="") values.push(key+"="+String(value))
    }
    return values.join(";")
}
function resolve(id,context,mappings,overrides) {
    var event=eventById[id]
    if(!event)return {known:false,eventId:id,channel:"",filePath:"",fallbackPath:"",fallbackPaths:Object.freeze([]),source:"unknown"}
    var familyPath=mappings&&mappings["family:"+event.family]
    var mapping=mappings&&mappings[id]
    var selectedPath=""
    var selectedSource="silent"
    var selector=""
    if(mapping) {
        var keys=[]
        var exact=contextKey(context||({}))
        if(exact)keys.push(exact)
        var component=context&&context.controlKind
        var input=context&&context.inputSource
        var deviceField=context&&context.pointerDevice?"pointerDevice":
            context&&context.keyboardKind?"keyboardKind":
            context&&context.gamepadButton?"gamepadButton":""
        var device=deviceField?context[deviceField]:""
        var progressive=[]
        if(component&&input&&device)
            progressive.push("inputSource="+input+";"+deviceField+"="+device+";controlKind="+component)
        if(component)
            progressive.push("controlKind="+component)
        if(input&&device)
            progressive.push("inputSource="+input+";"+deviceField+"="+device)
        for(var i=0;i<progressive.length;++i)
            if(keys.indexOf(progressive[i])<0)keys.push(progressive[i])
        for(var j=0;j<keys.length;++j) {
            var candidate=mapping.variants&&mapping.variants[keys[j]]
            if(candidate) {
                selectedPath=candidate
                selectedSource="provider-variant"
                selector=keys[j]
                break
            }
        }
        if(!selectedPath&&mapping.default) {
            selectedPath=mapping.default
            selectedSource="event-default"
        }
    }
    if(!selectedPath&&typeof familyPath==="string"&&familyPath.length) {
        selectedPath=familyPath
        selectedSource="family-default"
    }
    if(!selectedPath)
        return {known:true,eventId:id,channel:event.channel,filePath:"",fallbackPath:"",fallbackPaths:Object.freeze([]),source:"silent"}
    var providerFallbacks=[]
    function addProviderFallback(path) {
        if(typeof path==="string"&&path.length&&path!==selectedPath&&providerFallbacks.indexOf(path)<0)
            providerFallbacks.push(path)
    }
    if(mapping&&mapping.default)
        addProviderFallback(mapping.default)
    addProviderFallback(familyPath)
    var overridePath=overrides&&typeof overrides[id]==="string"?overrides[id]:""
    if(overridePath.length) {
        var overrideFallbacks=[]
        function addOverrideFallback(path) {
            if(typeof path==="string"&&path.length&&path!==overridePath&&overrideFallbacks.indexOf(path)<0)
                overrideFallbacks.push(path)
        }
        addOverrideFallback(selectedPath)
        for(var k=0;k<providerFallbacks.length;++k)
            addOverrideFallback(providerFallbacks[k])
        return {known:true,eventId:id,channel:event.channel,filePath:overridePath,
            fallbackPath:overrideFallbacks.length?overrideFallbacks[0]:"",
            fallbackPaths:Object.freeze(overrideFallbacks),source:"user-override"}
    }
    return {known:true,eventId:id,channel:event.channel,filePath:selectedPath,
        fallbackPath:providerFallbacks.length?providerFallbacks[0]:"",
        fallbackPaths:Object.freeze(providerFallbacks),source:selectedSource,selector:selector}
}
