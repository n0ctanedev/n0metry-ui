.pragma library

function clamp(value, min, max) {
    if (min === undefined) min = 0
    if (max === undefined) max = 1
    return Math.min(max, Math.max(min, value))
}
function normalizeHex(value) {
    var match = /^#?([0-9a-f]{6})$/i.exec(String(value === undefined || value === null ? "" : value).trim())
    return match ? "#" + match[1].toUpperCase() : "#FF0000"
}
function hexToRgb(hex) {
    var value = normalizeHex(hex).slice(1)
    return [parseInt(value.slice(0, 2), 16) / 255, parseInt(value.slice(2, 4), 16) / 255, parseInt(value.slice(4, 6), 16) / 255]
}
function rgbToHex(rgb) {
    var result = "#"
    for (var i = 0; i < 3; ++i) {
        var value = Math.round(clamp(rgb[i]) * 255).toString(16)
        result += (value.length < 2 ? "0" : "") + value
    }
    return result.toUpperCase()
}
function srgbToLinear(value) {
    return value <= 0.04045 ? value / 12.92 : Math.pow((value + 0.055) / 1.055, 2.4)
}
function linearToSrgb(value) {
    var channel = clamp(value)
    return channel <= 0.0031308 ? 12.92 * channel : 1.055 * Math.pow(channel, 1 / 2.4) - 0.055
}
function rgbToOklab(hex) {
    var rgb = hexToRgb(hex)
    var r = srgbToLinear(rgb[0])
    var g = srgbToLinear(rgb[1])
    var b = srgbToLinear(rgb[2])
    var l = Math.cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b)
    var m = Math.cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b)
    var ss = Math.cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b)
    return [
        0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * ss,
        1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * ss,
        0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * ss
    ]
}
function oklabToLinearRgb(lab) {
    var l = lab[0] + 0.3963377774 * lab[1] + 0.2158037573 * lab[2]
    var m = lab[0] - 0.1055613458 * lab[1] - 0.0638541728 * lab[2]
    var ss = lab[0] - 0.0894841775 * lab[1] - 1.291485548 * lab[2]
    var l3 = l * l * l
    var m3 = m * m * m
    var s3 = ss * ss * ss
    return [
        4.0767416621 * l3 - 3.3077115913 * m3 + 0.2309699292 * s3,
        -1.2684380046 * l3 + 2.6097574011 * m3 - 0.3413193965 * s3,
        -0.0041960863 * l3 - 0.7034186147 * m3 + 1.707614701 * s3
    ]
}
function rgbToOklch(hex) {
    var lab = rgbToOklab(hex)
    var hue = Math.atan2(lab[2], lab[1]) * 180 / Math.PI
    if (hue < 0) hue += 360
    return { l: lab[0], c: Math.hypot(lab[1], lab[2]), h: hue }
}
function oklchToLinearRgb(lightness, chroma, hue) {
    var radians = hue * Math.PI / 180
    return oklabToLinearRgb([
        clamp(lightness),
        Math.max(0, chroma) * Math.cos(radians),
        Math.max(0, chroma) * Math.sin(radians)
    ])
}
function oklchToHex(lightness, chroma, hue) {
    function inGamut(channels) {
        return channels[0] >= -1e-7 && channels[0] <= 1 + 1e-7
            && channels[1] >= -1e-7 && channels[1] <= 1 + 1e-7
            && channels[2] >= -1e-7 && channels[2] <= 1 + 1e-7
    }
    var actualChroma = Math.max(0, chroma)
    var linear = oklchToLinearRgb(lightness, actualChroma, hue)
    var gamutMapped = false
    if (!inGamut(linear)) {
        gamutMapped = true
        var low = 0
        var high = actualChroma
        for (var i = 0; i < 36; ++i) {
            var mid = (low + high) / 2
            var candidate = oklchToLinearRgb(lightness, mid, hue)
            if (inGamut(candidate)) low = mid
            else high = mid
        }
        actualChroma = low
        linear = oklchToLinearRgb(lightness, actualChroma, hue)
    }
    var hex = rgbToHex([linearToSrgb(linear[0]), linearToSrgb(linear[1]), linearToSrgb(linear[2])])
    return { hex: hex, actualChroma: rgbToOklch(hex).c, gamutMapped: gamutMapped }
}
function maxOklchChroma(lightness, hue) {
    return oklchToHex(lightness, 0.5, hue).actualChroma
}
function relativeLuminance(hex) {
    var rgb = hexToRgb(hex)
    return 0.2126 * srgbToLinear(rgb[0]) + 0.7152 * srgbToLinear(rgb[1]) + 0.0722 * srgbToLinear(rgb[2])
}
function contrastRatio(foreground, background) {
    var a = relativeLuminance(foreground)
    var b = relativeLuminance(background)
    return (Math.max(a, b) + 0.05) / (Math.min(a, b) + 0.05)
}

var roleTones = {
    light: {
        "background.canvas": 0.965, "surface.base": 0.945, "surface.raised": 0.985,
        "surface.sunken": 0.910, "surface.overlay": 0.970, "text.primary": 0.205,
        "text.secondary": 0.355, "text.muted": 0.475, "icon.primary": 0.500,
        "icon.secondary": 0.455, "icon.muted": 0.410, "border.subtle": 0.845,
        "border.strong": 0.705, "selection.background": 0.855, "selection.foreground": 0.205,
        "action.primary": 0.607, "focus.ring": 0.565, "status.success": 0.535,
        "status.warning": 0.585, "status.danger": 0.555, "status.info": 0.535
    },
    dark: {
        "background.canvas": 0.145, "surface.base": 0.190, "surface.raised": 0.245,
        "surface.sunken": 0.115, "surface.overlay": 0.220, "text.primary": 0.925,
        "text.secondary": 0.790, "text.muted": 0.685, "icon.primary": 0.585,
        "icon.secondary": 0.535, "icon.muted": 0.485, "border.subtle": 0.335,
        "border.strong": 0.450, "selection.background": 0.350, "selection.foreground": 0.915,
        "action.primary": 0.607, "focus.ring": 0.585, "status.success": 0.625,
        "status.warning": 0.665, "status.danger": 0.585, "status.info": 0.625
    }
}
var roleSpecs = [
    { id: "background.canvas", chroma: 0.055 },
    { id: "surface.base", chroma: 0.075 },
    { id: "surface.raised", chroma: 0.090 },
    { id: "surface.sunken", chroma: 0.110 },
    { id: "surface.overlay", chroma: 0.105 },
    { id: "text.primary", chroma: 0.035, against: "background.canvas", minimum: "text" },
    { id: "text.secondary", chroma: 0.055, against: "surface.base", minimum: "text" },
    { id: "text.muted", chroma: 0.075, against: "surface.base", minimum: "text" },
    { id: "icon.primary", chroma: 0.82, contrastInfluence: 0.12, against: "surface.base", minimum: "nonText" },
    { id: "icon.secondary", chroma: 0.68, contrastInfluence: 0.12, against: "surface.base", minimum: "nonText" },
    { id: "icon.muted", chroma: 0.54, contrastInfluence: 0.10, against: "surface.base", minimum: "nonText" },
    { id: "border.subtle", chroma: 0.20, contrastInfluence: 0.10 },
    { id: "border.strong", chroma: 0.42, contrastInfluence: 0.22, against: "surface.base", minimum: "nonText" },
    { id: "selection.background", chroma: 0.60, contrastInfluence: 0.18 },
    { id: "selection.foreground", chroma: 0.035, against: "selection.background", minimum: "text" },
    { id: "action.primary", chroma: 1.00, contrastInfluence: 0.08 },
    { id: "focus.ring", chroma: 0.92, contrastInfluence: 0.10, against: "background.canvas", minimum: "nonText" },
    { id: "status.success", hue: 145, chroma: 0.82, contrastInfluence: 0.10, against: "surface.base", minimum: "nonText" },
    { id: "status.warning", hue: 84, chroma: 0.82, contrastInfluence: 0.10, against: "surface.base", minimum: "nonText" },
    { id: "status.danger", hue: 25, chroma: 0.86, contrastInfluence: 0.10, against: "surface.base", minimum: "nonText" },
    { id: "status.info", hue: 245, chroma: 0.82, contrastInfluence: 0.10, against: "surface.base", minimum: "nonText" }
]
function contrastTone(baseTone, strength, influence) {
    if (influence === undefined) influence = 1
    var expansion = clamp(strength / 100) * 0.42 * clamp(influence)
    var endpointDistance = 1 - expansion
    return baseTone >= 0.5
        ? 1 - ((1 - baseTone) * endpointDistance)
        : baseTone * endpointDistance
}
function generateOklch(hue, tone, chromaStrength, neonStrength) {
    var strength = clamp(chromaStrength / 100)
    var initialMax = maxOklchChroma(tone, hue)
    var requestedChroma = initialMax * (0.78 * Math.pow(strength, 1.05))
    var chromaticWeight = initialMax > 0 ? clamp(requestedChroma / initialMax) : 0
    var neon = clamp(neonStrength, 0, 300)
    var neonBase = clamp(neon / 100)
    var overdrive = Math.pow(clamp((neon - 100) / 200), 1.25)
    var baseLift = 0.012 * neonBase * chromaticWeight
    var overdriveLift = 0.024 * overdrive * chromaticWeight
    var finalTone = clamp(tone + baseLift + overdriveLift)
    var finalMax = maxOklchChroma(finalTone, hue)
    var baseProgress = neonBase * strength
    var progress = baseProgress + overdrive * strength * (1 - baseProgress)
    var neonChroma = requestedChroma + (finalMax - requestedChroma) * progress
    return oklchToHex(finalTone, neonChroma, hue).hex
}
function generateTint(hue, baseTone, chromaStrength, neonStrength, againstHex, minimum, contrastStrength, influence) {
    var tone = contrastTone(baseTone, contrastStrength, influence)
    var generated = generateOklch(hue, tone, chromaStrength, neonStrength)
    if (!againstHex || !minimum) return generated
    var target = minimum === "text" ? 4.5 : 3
    if (contrastRatio(generated, againstHex) >= target) return generated
    var candidates = []
    var endpoints = [0, 1]
    for (var e = 0; e < endpoints.length; ++e) {
        var endpoint = endpoints[e]
        var extreme = generateOklch(hue, endpoint, chromaStrength, neonStrength)
        if (contrastRatio(extreme, againstHex) < target) continue
        var bestTone = endpoint === 0 ? 0 : 1
        var low = Math.min(endpoint, tone)
        var high = Math.max(endpoint, tone)
        for (var i = 0; i < 30; ++i) {
            var mid = (low + high) / 2
            var trial = generateOklch(hue, mid, chromaStrength, neonStrength)
            var meets = contrastRatio(trial, againstHex) >= target
            if (endpoint === 0) {
                if (meets) { low = mid; bestTone = mid }
                else high = mid
            } else {
                if (meets) { high = mid; bestTone = mid }
                else low = mid
            }
        }
        var candidate = generateOklch(hue, bestTone, chromaStrength, neonStrength)
        candidates.push({ tone: bestTone, hex: candidate, ratio: contrastRatio(candidate, againstHex), adjustment: Math.abs(bestTone - tone) })
    }
    if (candidates.length > 0) {
        candidates.sort(function (a, b) { return a.adjustment - b.adjustment })
        return candidates[0].hex
    }
    var extremes = []
    for (var x = 0; x < 2; ++x) {
        var extremeTone = x === 0 ? 0 : 1
        var extremeOutput = generateOklch(hue, extremeTone, chromaStrength, neonStrength)
        extremes.push({ tone: extremeTone, hex: extremeOutput, ratio: contrastRatio(extremeOutput, againstHex) })
    }
    extremes.sort(function (a, b) { return b.ratio - a.ratio })
    return extremes[0].hex
}
function setting(settings, key, fallback) {
    return !settings || settings[key] === undefined || settings[key] === null ? fallback : settings[key]
}
function buildPalette(globalSettings) {
    var appearance = setting(globalSettings, "appearance.mode", "dark") === "light" ? "light" : "dark"
    var seed = normalizeHex(setting(globalSettings, "color.seed", "#FF0000"))
    var chroma = clamp(Number(setting(globalSettings, "color.chroma", 100)), 0, 100)
    var contrast = clamp(Number(setting(globalSettings, "color.contrast", 100)), 0, 100)
    var neon = clamp(Number(setting(globalSettings, "color.neon", 100)), 0, 300)
    var seedHue = rgbToOklch(seed).h
    var roles = {}
    var output = {}
    for (var i = 0; i < roleSpecs.length; ++i) {
        var spec = roleSpecs[i]
        var hue = spec.hue === undefined ? seedHue : spec.hue
        var baseTone = roleTones[appearance][spec.id]
        var influence = spec.contrastInfluence === undefined ? 1 : spec.contrastInfluence
        var previous = spec.against ? roles[spec.against] : null
        var tint1 = generateTint(hue, baseTone, chroma * spec.chroma, neon,
                                 previous ? previous.tint1 : null, spec.minimum, contrast, influence)
        var tint2 = generateTint(hue, baseTone, chroma * spec.chroma * 0.62, neon,
                                 previous ? previous.tint2 : null, spec.minimum, contrast, influence)
        roles[spec.id] = { tint1: tint1, tint2: tint2 }
        var tokenId = "n0.color." + spec.id
        output[tokenId] = { id: tokenId, role: spec.id, tint1: tint1, tint2: tint2 }
    }
    return output
}
