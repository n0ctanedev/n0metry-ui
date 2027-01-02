.pragma library
function clamp(v, a, b) { return Math.max(a, Math.min(b, v)) }
function srgbToLinear(v) { return v <= 0.04045 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4) }
function linearToSrgb(v) { const c = clamp(v, 0, 1); return c <= 0.0031308 ? 12.92 * c : 1.055 * Math.pow(c, 1 / 2.4) - 0.055 }
function linearSrgbToOklab(rgb) {
    const l = Math.cbrt(0.4122214708*rgb[0]+0.5363325363*rgb[1]+0.0514459929*rgb[2])
    const m = Math.cbrt(0.2119034982*rgb[0]+0.6806995451*rgb[1]+0.1073969566*rgb[2])
    const s = Math.cbrt(0.0883024619*rgb[0]+0.2817188376*rgb[1]+0.6299787005*rgb[2])
    return [0.2104542553*l+0.7936177850*m-0.0040720468*s,
            1.9779984951*l-2.4285922050*m+0.4505937099*s,
            0.0259040371*l+0.7827717662*m-0.8086757660*s]
}
function oklabToLinearSrgb(c) {
    const l=c[0]+0.3963377774*c[1]+0.2158037573*c[2]
    const m=c[0]-0.1055613458*c[1]-0.0638541728*c[2]
    const s=c[0]-0.0894841775*c[1]-1.291485548*c[2]
    const l3=l*l*l, m3=m*m*m, s3=s*s*s
    return [4.0767416621*l3-3.3077115913*m3+0.2309699292*s3,
            -1.2684380046*l3+2.6097574011*m3-0.3413193965*s3,
            -0.0041960863*l3-0.7034186147*m3+1.707614701*s3]
}
function prepare(stops, space) {
    const result=[]
    for(let i=0;i<stops.length;++i) {
        const c=stops[i].color, a=clamp(c.a*stops[i].alphaMultiplier,0,1)
        const linear=[srgbToLinear(c.r),srgbToLinear(c.g),srgbToLinear(c.b)]
        const components=space==="oklab"?linearSrgbToOklab(linear):linear
        result.push({position:stops[i].position,alpha:a,
                     p:[components[0]*a,components[1]*a,components[2]*a]})
    }
    return result
}
function unpremultiply(a,b,t,space) {
    const alpha=a.alpha+(b.alpha-a.alpha)*t
    if(alpha<=0) return {r:0,g:0,b:0,a:0}
    const v=[(a.p[0]+(b.p[0]-a.p[0])*t)/alpha,
             (a.p[1]+(b.p[1]-a.p[1])*t)/alpha,
             (a.p[2]+(b.p[2]-a.p[2])*t)/alpha]
    const linear=space==="oklab"?oklabToLinearSrgb(v):v
    return {r:linearToSrgb(linear[0]),g:linearToSrgb(linear[1]),b:linearToSrgb(linear[2]),a:alpha}
}
function sample(stops,t,space) {
    t=clamp(t,0,1)
    if(t<stops[0].position) return unpremultiply(stops[0],stops[0],0,space)
    for(let i=1;i<stops.length;++i) {
        const left=stops[i-1], right=stops[i]
        if(t<right.position) return unpremultiply(left,right,(t-left.position)/(right.position-left.position),space)
        if(t===right.position) {
            let last=i
            while(last+1<stops.length && stops[last+1].position===t) ++last
            return unpremultiply(stops[last],stops[last],0,space)
        }
    }
    const last=stops[stops.length-1]
    return unpremultiply(last,last,0,space)
}
function traceGeometryPath(ctx, pathData) {
    const tokens = pathData.match(/[A-Za-z]|[-+]?(?:[0-9]+(?:[.][0-9]+)?|[.][0-9]+)/g) || []
    if (tokens.length === 0)
        throw new Error("Geometry path is empty.")

    let index = 0
    let command = ""
    let x = 0
    let y = 0
    let subpathX = 0
    let subpathY = 0
    ctx.beginPath()

    function number() {
        if (index >= tokens.length || /^[A-Za-z]$/.test(tokens[index]))
            throw new Error("Geometry SVG path ended before a required coordinate.")
        const value = Number(tokens[index++])
        if (!Number.isFinite(value))
            throw new Error("Geometry SVG path contains a non-finite coordinate.")
        return value
    }

    while (index < tokens.length) {
        if (/^[A-Za-z]$/.test(tokens[index]))
            command = tokens[index++]

        switch (command) {
        case "M":
            x = number()
            y = number()
            ctx.moveTo(x, y)
            subpathX = x
            subpathY = y
            command = "L"
            break
        case "L":
            x = number()
            y = number()
            ctx.lineTo(x, y)
            break
        case "C": {
            const c1x = number()
            const c1y = number()
            const c2x = number()
            const c2y = number()
            const endX = number()
            const endY = number()
            ctx.bezierCurveTo(c1x, c1y, c2x, c2y, endX, endY)
            x = endX
            y = endY
            break
        }
        case "A": {
            const rx = Math.abs(number())
            const ry = Math.abs(number())
            const rotation = number()
            const largeArc = number()
            const sweep = number()
            const endX = number()
            const endY = number()
            if (Math.abs(rx - ry) > 1e-5 || Math.abs(rotation % 360) > 1e-5)
                throw new Error("M13 Canvas clip currently requires circular, unrotated Geometry arcs.")
            traceCircularSvgArc(ctx, x, y, rx, largeArc, sweep, endX, endY)
            x = endX
            y = endY
            break
        }
        case "Z":
        case "z":
            ctx.closePath()
            x = subpathX
            y = subpathY
            command = ""
            break
        default:
            throw new Error("Unsupported Geometry SVG path command '" + command + "'.")
        }
    }
}

function traceCircularSvgArc(ctx, x1, y1, radius, largeArc, sweep, x2, y2) {
    const dx = x2 - x1
    const dy = y2 - y1
    const chord = Math.sqrt(dx * dx + dy * dy)
    if (chord <= 1e-8 || radius <= 0)
        throw new Error("Geometry SVG arc has a zero chord or radius.")
    if (chord > 2 * radius + 1e-4)
        throw new Error("Geometry SVG arc radius cannot span its endpoints.")

    const mx = (x1 + x2) / 2
    const my = (y1 + y2) / 2
    const height = Math.sqrt(Math.max(0, radius * radius - chord * chord / 4))
    const nx = -dy / chord
    const ny = dx / chord
    const wantedLarge = largeArc >= 0.5
    const wantedSweep = sweep >= 0.5

    for (let sign = -1; sign <= 1; sign += 2) {
        const cx = mx + sign * nx * height
        const cy = my + sign * ny * height
        const startAngle = Math.atan2(y1 - cy, x1 - cx)
        const endAngle = Math.atan2(y2 - cy, x2 - cx)
        let delta = endAngle - startAngle
        if (wantedSweep) {
            while (delta < 0)
                delta += Math.PI * 2
        } else {
            while (delta > 0)
                delta -= Math.PI * 2
        }
        const isLarge = Math.abs(delta) > Math.PI + 1e-5
        if (isLarge === wantedLarge) {
            ctx.arc(cx, cy, radius, startAngle, endAngle, !wantedSweep)
            return
        }
    }
    throw new Error("Could not resolve the requested Geometry SVG arc sweep.")
}

function paintGradient(ctx,w,h,fill,sourceStops,geometryPath) {
    const space=fill.interpolation==="oklab"?"oklab":"linear-srgb"
    const stops=prepare(sourceStops,space)
    ctx.clearRect(0,0,w,h)
    ctx.save()
    try {
        traceGeometryPath(ctx, geometryPath)
        ctx.clip()
        ctx.globalAlpha=1
        for(let y=0;y<h;++y) {
            const v=(y+0.5)/h
            for(let x=0;x<w;++x) {
                const u=(x+0.5)/w
                let t
                if(fill.kind==="linear_gradient") {
                    const dx=fill.p1.x-fill.p0.x, dy=fill.p1.y-fill.p0.y
                    t=((u-fill.p0.x)*dx+(v-fill.p0.y)*dy)/(dx*dx+dy*dy)
                } else {
                    const nx=(u-fill.center.x)/fill.radiusX, ny=(v-fill.center.y)/fill.radiusY
                    t=Math.sqrt(nx*nx+ny*ny)
                }
                const c=sample(stops,t,space)
                ctx.fillStyle="rgba("+Math.round(clamp(c.r,0,1)*255)+","
                    +Math.round(clamp(c.g,0,1)*255)+","
                    +Math.round(clamp(c.b,0,1)*255)+","+clamp(c.a,0,1)+")"
                ctx.fillRect(x,y,1,1)
            }
        }
    } finally {
        ctx.restore()
    }
}
function sourceOver(source, paintAlpha, materialOpacity, coverage, destination, destinationAlpha) {
    const a=clamp(paintAlpha*materialOpacity*coverage,0,1), da=clamp(destinationAlpha,0,1)
    const s=[srgbToLinear(source.r),srgbToLinear(source.g),srgbToLinear(source.b)]
    const d=[srgbToLinear(destination.r),srgbToLinear(destination.g),srgbToLinear(destination.b)]
    const p=s.map(v=>v*a), q=d.map(v=>v*da)
    const outA=a+da*(1-a), out=p.map((v,i)=>v+q[i]*(1-a))
    return {alpha:outA,premultipliedLinear:out}
}
