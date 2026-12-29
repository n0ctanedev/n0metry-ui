import QtQml

QtObject {
    id: math

    readonly property real quarterTurn: Math.PI / 2

    function finiteNumber(value) {
        return typeof value === "number" && isFinite(value)
    }

    function distance(first, second) {
        const dx = second.x - first.x
        const dy = second.y - first.y
        return Math.sqrt(dx * dx + dy * dy)
    }

    function addScaled(point, direction, scale) {
        return {
            x: point.x + direction.x * scale,
            y: point.y + direction.y * scale
        }
    }

    // Provisional intermediate profile: the superellipse exponent is
    // n = 1 + Pc. Its endpoints are the exact 45-degree line and exact
    // quarter-circle; Pc itself is used without easing or remapping.
    function profilePoint(extent, power, angle) {
        const exponent = 1 + power
        const curveExponent = 2 / exponent
        const sine = Math.sin(angle)
        const cosine = Math.cos(angle)

        return {
            x: extent * (1 - Math.pow(sine, curveExponent)),
            y: extent * (1 - Math.pow(cosine, curveExponent))
        }
    }

    function profileTangent(extent, power, angle) {
        if (power === 0) {
            const diagonal = 1 / Math.sqrt(2)
            return { x: -diagonal, y: diagonal }
        }

        if (angle <= 1e-8)
            return { x: -1, y: 0 }

        if (math.quarterTurn - angle <= 1e-8)
            return { x: 0, y: 1 }

        const exponent = 1 + power
        const curveExponent = 2 / exponent
        const sine = Math.sin(angle)
        const cosine = Math.cos(angle)
        const dx = -extent * curveExponent
            * Math.pow(sine, curveExponent - 1) * cosine
        const dy = extent * curveExponent
            * Math.pow(cosine, curveExponent - 1) * sine
        const magnitude = Math.sqrt(dx * dx + dy * dy)

        if (magnitude <= 1e-12)
            return { x: -1, y: 0 }

        return { x: dx / magnitude, y: dy / magnitude }
    }

    function cubicPoint(start, control1, control2, end, parameter) {
        const inverse = 1 - parameter
        const inverse2 = inverse * inverse
        const parameter2 = parameter * parameter
        const startWeight = inverse2 * inverse
        const firstWeight = 3 * inverse2 * parameter
        const secondWeight = 3 * inverse * parameter2
        const endWeight = parameter2 * parameter

        return {
            x: start.x * startWeight + control1.x * firstWeight
                + control2.x * secondWeight + end.x * endWeight,
            y: start.y * startWeight + control1.y * firstWeight
                + control2.y * secondWeight + end.y * endWeight
        }
    }

    function cubicSegment(start, end, tangentStart, tangentEnd) {
        const handle = distance(start, end) / 3
        return {
            type: "cubic",
            start: start,
            control1: addScaled(start, tangentStart, handle),
            control2: addScaled(end, tangentEnd, -handle),
            end: end
        }
    }

    function tangentError(actual, expected) {
        const magnitude = Math.sqrt(
            actual.x * actual.x + actual.y * actual.y
        )
        if (magnitude <= 1e-12)
            return 1

        const x = actual.x / magnitude
        const y = actual.y / magnitude
        const dot = x * expected.x + y * expected.y
        const cross = x * expected.y - y * expected.x
        return Math.max(Math.abs(cross), 1 - Math.min(1, dot))
    }

    function cubicJoinError(start, control1, control2, end, tangentStart, tangentEnd) {
        return Math.max(
            tangentError(
                { x: control1.x - start.x, y: control1.y - start.y },
                tangentStart
            ),
            tangentError(
                { x: end.x - control2.x, y: end.y - control2.y },
                tangentEnd
            )
        )
    }

    // Adaptive cubic fitting uses sampled deviations at seven interior
    // parameters. The reported value is empirical, not a certified Hausdorff
    // bound; the numerical profile remains subject to owner review.
    function fitCurveSegment(
        extent,
        power,
        angleStart,
        angleEnd,
        tolerance,
        depth,
        output,
        metrics
    ) {
        const start = profilePoint(extent, power, angleStart)
        const end = profilePoint(extent, power, angleEnd)
        const tangentStart = profileTangent(extent, power, angleStart)
        const tangentEnd = profileTangent(extent, power, angleEnd)
        const handle = distance(start, end) * 0.36
        const control1 = addScaled(start, tangentStart, handle)
        const control2 = addScaled(end, tangentEnd, -handle)
        metrics.maxJoinError = Math.max(
            metrics.maxJoinError,
            cubicJoinError(
                start, control1, control2, end, tangentStart, tangentEnd
            )
        )

        let segmentError = 0
        const samples = [0.125, 0.25, 0.375, 0.5, 0.625, 0.75, 0.875]
        for (let index = 0; index < samples.length; ++index) {
            const parameter = samples[index]
            const exact = profilePoint(
                extent,
                power,
                angleStart + (angleEnd - angleStart) * parameter
            )
            const approximate = cubicPoint(
                start,
                control1,
                control2,
                end,
                parameter
            )
            segmentError = Math.max(segmentError, distance(exact, approximate))
        }

        if (segmentError > tolerance && depth < 14) {
            const midpoint = (angleStart + angleEnd) / 2
            return fitCurveSegment(
                    extent, power, angleStart, midpoint, tolerance,
                    depth + 1, output, metrics
                )
                && fitCurveSegment(
                    extent, power, midpoint, angleEnd, tolerance,
                    depth + 1, output, metrics
                )
        }

        if (segmentError > tolerance) {
            metrics.failure = "Adaptive corner fitting reached its subdivision limit."
            metrics.maxDeviation = Math.max(metrics.maxDeviation, segmentError)
            return false
        }

        output.push({
            type: "cubic",
            start: start,
            control1: control1,
            control2: control2,
            end: end
        })
        metrics.maxDeviation = Math.max(metrics.maxDeviation, segmentError)
        metrics.segmentCount += 1
        return true
    }

    function localCorner(extent, power, smoothing, tolerance, metrics) {
        const trim = smoothing * math.quarterTurn
        const angleEnd = math.quarterTurn - trim
        const startProfile = profilePoint(extent, power, trim)
        const endProfile = profilePoint(extent, power, angleEnd)
        const startEdge = { x: extent * (1 + smoothing), y: 0 }
        const endEdge = { x: 0, y: extent * (1 + smoothing) }
        const segments = []

        if (smoothing > 0) {
            const startTangent = { x: -1, y: 0 }
            const profileStartTangent = profileTangent(extent, power, trim)
            const join = cubicSegment(
                startEdge,
                startProfile,
                startTangent,
                profileStartTangent
            )
            metrics.maxJoinError = Math.max(
                metrics.maxJoinError,
                cubicJoinError(
                    join.start, join.control1, join.control2, join.end,
                    startTangent, profileStartTangent
                )
            )
            segments.push(join)
        }

        if (power === 0) {
            segments.push({
                type: "line",
                start: startProfile,
                end: endProfile
            })
        } else if (power === 1) {
            segments.push({
                type: "arc",
                start: startProfile,
                end: endProfile,
                radius: extent
            })
        } else if (!fitCurveSegment(
            extent,
            power,
            trim,
            angleEnd,
            tolerance,
            0,
            segments,
            metrics
        )) {
            return {
                valid: false,
                diagnostic: metrics.failure,
                segments: []
            }
        }

        if (smoothing > 0) {
            const profileEndTangent = profileTangent(extent, power, angleEnd)
            const edgeEndTangent = { x: 0, y: 1 }
            const join = cubicSegment(
                endProfile,
                endEdge,
                profileEndTangent,
                edgeEndTangent
            )
            metrics.maxJoinError = Math.max(
                metrics.maxJoinError,
                cubicJoinError(
                    join.start, join.control1, join.control2, join.end,
                    profileEndTangent, edgeEndTangent
                )
            )
            segments.push(join)
        }

        return {
            valid: true,
            start: startEdge,
            end: endEdge,
            segments: segments
        }
    }

    function mapPoint(point, corner, width, height, originX, originY) {
        if (corner === "TR")
            return { x: originX + width - point.x, y: originY + point.y }
        if (corner === "BR")
            return { x: originX + width - point.y, y: originY + height - point.x }
        if (corner === "BL")
            return { x: originX + point.x, y: originY + height - point.y }
        return { x: originX + point.y, y: originY + point.x }
    }

    function mapCorner(local, corner, width, height, originX, originY) {
        const segments = []
        for (let index = 0; index < local.segments.length; ++index) {
            const source = local.segments[index]
            const segment = {
                type: source.type,
                start: mapPoint(source.start, corner, width, height, originX, originY),
                end: mapPoint(source.end, corner, width, height, originX, originY)
            }

            if (source.type === "cubic") {
                segment.control1 = mapPoint(
                    source.control1, corner, width, height, originX, originY
                )
                segment.control2 = mapPoint(
                    source.control2, corner, width, height, originX, originY
                )
            } else if (source.type === "arc") {
                segment.radius = source.radius
            }
            segments.push(segment)
        }

        return {
            start: mapPoint(local.start, corner, width, height, originX, originY),
            end: mapPoint(local.end, corner, width, height, originX, originY),
            segments: segments
        }
    }

    function formatNumber(value) {
        return Number(value.toFixed(6)).toString()
    }

    function formatPoint(point) {
        return formatNumber(point.x) + " " + formatNumber(point.y)
    }

    function appendForward(path, segments) {
        let output = path
        for (let index = 0; index < segments.length; ++index) {
            const segment = segments[index]
            if (segment.type === "line") {
                output += " L " + formatPoint(segment.end)
            } else if (segment.type === "arc") {
                output += " A " + formatNumber(segment.radius) + " "
                    + formatNumber(segment.radius) + " 0 0 1 "
                    + formatPoint(segment.end)
            } else {
                output += " C " + formatPoint(segment.control1) + " "
                    + formatPoint(segment.control2) + " "
                    + formatPoint(segment.end)
            }
        }
        return output
    }

    function appendReverse(path, segments) {
        let output = path
        for (let index = segments.length - 1; index >= 0; --index) {
            const segment = segments[index]
            if (segment.type === "line") {
                output += " L " + formatPoint(segment.start)
            } else if (segment.type === "arc") {
                output += " A " + formatNumber(segment.radius) + " "
                    + formatNumber(segment.radius) + " 0 0 0 "
                    + formatPoint(segment.start)
            } else {
                output += " C " + formatPoint(segment.control2) + " "
                    + formatPoint(segment.control1) + " "
                    + formatPoint(segment.start)
            }
        }
        return output
    }

    function rectanglePath(width, height, originX, originY, reverse) {
        if (!reverse) {
            return "M " + formatPoint({ x: originX, y: originY })
                + " L " + formatPoint({ x: originX + width, y: originY })
                + " L " + formatPoint({ x: originX + width, y: originY + height })
                + " L " + formatPoint({ x: originX, y: originY + height })
                + " Z"
        }

        return "M " + formatPoint({ x: originX, y: originY })
            + " L " + formatPoint({ x: originX, y: originY + height })
            + " L " + formatPoint({ x: originX + width, y: originY + height })
            + " L " + formatPoint({ x: originX + width, y: originY })
            + " Z"
    }

    function contourPath(
        width,
        height,
        extent,
        power,
        smoothing,
        originX,
        originY,
        reverse,
        tolerance,
        metrics
    ) {
        if (extent <= 0) {
            return {
                valid: true,
                path: rectanglePath(width, height, originX, originY, reverse)
            }
        }

        const trLocal = localCorner(extent, power, smoothing, tolerance, metrics)
        const brLocal = localCorner(extent, power, smoothing, tolerance, metrics)
        const blLocal = localCorner(extent, power, smoothing, tolerance, metrics)
        const tlLocal = localCorner(extent, power, smoothing, tolerance, metrics)
        if (!trLocal.valid || !brLocal.valid || !blLocal.valid || !tlLocal.valid) {
            return {
                valid: false,
                path: "",
                diagnostic: metrics.failure
            }
        }

        const tr = mapCorner(trLocal, "TR", width, height, originX, originY)
        const br = mapCorner(brLocal, "BR", width, height, originX, originY)
        const bl = mapCorner(blLocal, "BL", width, height, originX, originY)
        const tl = mapCorner(tlLocal, "TL", width, height, originX, originY)

        let path
        if (!reverse) {
            path = "M " + formatPoint(tl.end) + " L " + formatPoint(tr.start)
            path = appendForward(path, tr.segments)
            path += " L " + formatPoint(br.start)
            path = appendForward(path, br.segments)
            path += " L " + formatPoint(bl.start)
            path = appendForward(path, bl.segments)
            path += " L " + formatPoint(tl.start)
            path = appendForward(path, tl.segments)
        } else {
            path = "M " + formatPoint(tl.start) + " L " + formatPoint(bl.end)
            path = appendReverse(path, bl.segments)
            path += " L " + formatPoint(br.end)
            path = appendReverse(path, br.segments)
            path += " L " + formatPoint(tr.end)
            path = appendReverse(path, tr.segments)
            path += " L " + formatPoint(tl.end)
            path = appendReverse(path, tl.segments)
        }

        return { valid: true, path: path + " Z" }
    }

    function invalidResult(message) {
        return {
            valid: false,
            diagnostic: message,
            outerPathData: "",
            innerPathData: "",
            borderPathData: "",
            effectiveCornerExtent: 0,
            effectiveBorderWidth: 0,
            effectiveInnerCornerExtent: 0,
            effectiveOuterCornerExtent: 0,
            approximationTolerance: 0,
            sampledApproximationDeviation: 0,
            g1JoinError: 0
        }
    }

    function build(width, height, requestedExtent, power, smoothing, borderWidth, alignment) {
        if (!finiteNumber(width) || !finiteNumber(height) || width <= 0 || height <= 0)
            return invalidResult("Shape width and height must be finite positive nu values.")
        if (!finiteNumber(requestedExtent) || requestedExtent < 0)
            return invalidResult("Corner extent must be a finite non-negative nu value.")
        if (!finiteNumber(power) || power < 0 || power > 1)
            return invalidResult("Corner power must be within the canonical 0–1 interval.")
        if (!finiteNumber(smoothing) || smoothing < 0 || smoothing > 0.25)
            return invalidResult("This proof supports corner smoothing ratios from 0 to 0.25.")
        if (!finiteNumber(borderWidth) || borderWidth < 0)
            return invalidResult("Border width must be a finite non-negative nu value.")
        if (alignment !== "inside" && alignment !== "center" && alignment !== "outside")
            return invalidResult("Border alignment must be inside, center, or outside.")

        const minimumDimension = Math.min(width, height)
        const extentFactor = requestedExtent > 0
            ? Math.min(1, minimumDimension / (2 * requestedExtent * (1 + smoothing)))
            : 1
        const extent = requestedExtent * extentFactor
        const tolerance = 0.005 + 0.0001 * Math.max(width, height)
        const metrics = {
            maxDeviation: 0,
            maxJoinError: 0,
            segmentCount: 0,
            failure: ""
        }

        const outer = contourPath(
            width, height, extent, power, smoothing, 0, 0,
            false, tolerance, metrics
        )
        if (!outer.valid)
            return invalidResult(outer.diagnostic)

        let effectiveBorderWidth = borderWidth
        let outwardDistance = 0
        let inwardDistance = 0

        if (alignment === "inside")
            inwardDistance = borderWidth
        else if (alignment === "center") {
            outwardDistance = borderWidth / 2
            inwardDistance = borderWidth / 2
        } else {
            outwardDistance = borderWidth
        }

        if (borderWidth > 0 && extent > 0
                && (power !== 0 && power !== 1 || smoothing > 0)) {
            return invalidResult(
                "True border offsets are implemented only for unsmoothed chamfer and circular endpoints; intermediate/smoothed offsets are not approximated."
            )
        }

        if (inwardDistance > 0) {
            let maximumInset = minimumDimension / 2 * (1 - 1e-6)
            if (power === 0 && extent > 0) {
                maximumInset = Math.min(
                    maximumInset,
                    Math.max(0, (minimumDimension / 2 - extent) / (Math.SQRT2 - 1))
                )
            }
            if (inwardDistance > maximumInset) {
                const factor = maximumInset / inwardDistance
                effectiveBorderWidth *= factor
                outwardDistance *= factor
                inwardDistance *= factor
            }
        }

        const offsetCoefficient = 2 - Math.SQRT2
        let outerExtent = extent
        let innerExtent = extent
        if (power === 1) {
            outerExtent = extent + outwardDistance
            innerExtent = Math.max(0, extent - inwardDistance)
        } else if (power === 0) {
            outerExtent = extent + offsetCoefficient * outwardDistance
            innerExtent = Math.max(0, extent - offsetCoefficient * inwardDistance)
        }

        const outerBorder = borderWidth > 0
            ? contourPath(
                width + 2 * outwardDistance,
                height + 2 * outwardDistance,
                outerExtent,
                power,
                0,
                -outwardDistance,
                -outwardDistance,
                false,
                tolerance,
                metrics
            )
            : { valid: true, path: "" }

        const innerBorder = borderWidth > 0
            ? contourPath(
                width - 2 * inwardDistance,
                height - 2 * inwardDistance,
                innerExtent,
                power,
                0,
                inwardDistance,
                inwardDistance,
                true,
                tolerance,
                metrics
            )
            : { valid: true, path: "" }

        if (!outerBorder.valid || !innerBorder.valid)
            return invalidResult("The requested border produces invalid constrained geometry.")

        const ring = borderWidth > 0
            ? outerBorder.path + " " + innerBorder.path
            : ""

        return {
            valid: true,
            diagnostic: "",
            outerPathData: outer.path,
            innerPathData: innerBorder.path,
            borderPathData: ring,
            effectiveCornerExtent: extent,
            effectiveBorderWidth: effectiveBorderWidth,
            effectiveInnerCornerExtent: innerExtent,
            effectiveOuterCornerExtent: outerExtent,
            approximationTolerance: tolerance,
            sampledApproximationDeviation: metrics.maxDeviation,
            // This is the maximum normalized tangent residual for the cubic
            // joins against their analytic endpoint directions.
            // G2 continuity is not claimed by this QML-path approximation.
            g1JoinError: metrics.maxJoinError
        }
    }
}
