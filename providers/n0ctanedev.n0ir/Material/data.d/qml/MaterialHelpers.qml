import QtQuick

QtObject {
    function fail(message) { return { valid: false, diagnostic: message } }

    function validColorInput(input) {
        if (!input) return false
        if (input.kind === "token")
            return typeof input.token === "string" && input.token.indexOf("n0.color.") === 0
                && (input.tint === undefined || input.tint === "tint1" || input.tint === "tint2")
        if (input.kind !== "literal" || input.space !== "srgb" || input.alphaMode !== "straight")
            return false
        const channels=[input.red,input.green,input.blue,input.alpha===undefined?1:input.alpha]
        return channels.every(v=>Number.isFinite(v)&&v>=0&&v<=1)
    }
    function validStops(stops) {
        if (!Array.isArray(stops) || stops.length<2) return false
        let prior=-Infinity
        for(let i=0;i<stops.length;++i) {
            const s=stops[i], a=s && s.alphaMultiplier!==undefined?s.alphaMultiplier:1
            if(!s||!Number.isFinite(s.position)||s.position<0||s.position>1||s.position<prior
                    ||!validColorInput(s.color)||!Number.isFinite(a)||a<0||a>1) return false
            prior=s.position
        }
        return true
    }
    function validateFill(fill) {
        if(!fill||typeof fill.kind!=="string") return "Material fill must be a typed paint expression."
        if(fill.kind==="none") return ""
        if(fill.kind==="solid") return validColorInput(fill.color)?"":"Solid paint has an invalid Color input."
        if(fill.kind==="linear_gradient") {
            if(!fill.p0||!fill.p1||![fill.p0.x,fill.p0.y,fill.p1.x,fill.p1.y].every(Number.isFinite))
                return "Linear gradient anchors must be finite."
            const dx=fill.p1.x-fill.p0.x,dy=fill.p1.y-fill.p0.y
            if(dx*dx+dy*dy<=0) return "Linear gradient direction must be non-zero."
            if(fill.spread!=="pad"||(fill.interpolation!=="linear-srgb"&&fill.interpolation!=="oklab"))
                return "Linear gradient spread or interpolation is unsupported."
            return validStops(fill.stops)?"":"Linear gradient stops are invalid."
        }
        if(fill.kind==="radial_gradient") {
            if(!fill.center||![fill.center.x,fill.center.y,fill.radiusX,fill.radiusY].every(Number.isFinite)
                    ||fill.radiusX<=0||fill.radiusY<=0) return "Radial gradient radii must be finite and positive."
            if(fill.spread!=="pad"||(fill.interpolation!=="linear-srgb"&&fill.interpolation!=="oklab"))
                return "Radial gradient spread or interpolation is unsupported."
            return validStops(fill.stops)?"":"Radial gradient stops are invalid."
        }
        return "Unsupported Material paint kind '"+fill.kind+"'."
    }
    function validateSurfaceDefinitions(defs, roles, exports, settings) {
        const keys=Object.keys(defs||{}).sort(), expected=roles.slice().sort()
        if(keys.length!==25||keys.join("|")!==expected.join("|")) return fail("Exactly 25 canonical Surface definitions are required.")
        if(Object.keys(exports||{}).length!==25) return fail("Exactly 25 Material exports are required.")
        const scale=settings&&settings.opacityScale!==undefined?settings.opacityScale:1
        if(!Number.isFinite(scale)||scale<0||scale>1) return fail("opacityScale must be finite and in [0, 1].")
        for(let i=0;i<keys.length;++i) {
            const d=defs[keys[i]]
            if(!d||!Number.isFinite(d.opacity)||d.opacity<0||d.opacity>1) return fail(keys[i]+" requires opacity in [0, 1].")
            const error=validateFill(d.fill)
            if(error) return fail(keys[i]+": "+error)
            if(typeof exports[keys[i]]!=="string"||!exports[keys[i]]) return fail("Missing factory name for "+keys[i]+".")
        }
        return {valid:true,diagnostic:""}
    }
}
