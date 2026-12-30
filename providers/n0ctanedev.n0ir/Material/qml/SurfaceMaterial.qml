import QtQuick
import QtQuick.Shapes as Shapes
import N0metry.Theme 1.0 as Theme
import "../data.d/qml/MaterialMath.js" as MaterialMath

Item {
    id: root

    property string surfaceRole: ""
    property var definition: ({ fill: { kind: "none" }, opacity: 1 })
    property var statePresentation: ({})
    property var stateContext: ({})
    property var settings: ({ opacityScale: 1 })

    readonly property var currentDefinition: {
        const state = stateContext || ({})
        if (state.disabled && statePresentation.disabled)
            return statePresentation.disabled
        if (state.pressed && statePresentation.pressed)
            return statePresentation.pressed
        if (state.hovered && statePresentation.hovered)
            return statePresentation.hovered
        return definition
    }
    readonly property var fill: currentDefinition.fill || ({ kind: "none" })
    readonly property bool isGradient: fill.kind === "linear_gradient" || fill.kind === "radial_gradient"
    readonly property bool isSolid: fill.kind === "solid"
    readonly property real resolvedOpacity: Number(currentDefinition.opacity) * Number(settings.opacityScale === undefined ? 1 : settings.opacityScale)
    readonly property color resolvedFill: isSolid ? resolveColor(fill.color) : "transparent"
    property string gradientImageSource: ""
    readonly property bool gradientTextureReady:
        !isGradient || (gradientImageSource.length > 0 && gradientTexture.status === Image.Ready)
    readonly property int gradientImageStatus: gradientTexture.status
    readonly property int gradientImageSourceLength: gradientImageSource.length
    readonly property var gradientDiagnostic: {
        if (resolvedStops.length === 0)
            return ({ kind: fill.kind, stopCount: 0 })
        const color = resolvedStops[0].color
        return ({ kind: fill.kind, stopCount: resolvedStops.length,
                  r: color.r, g: color.g, b: color.b, a: color.a,
                  firstPosition: resolvedStops[0].position,
                  lastPosition: resolvedStops[resolvedStops.length - 1].position })
    }

    readonly property var resolvedStops: {
        const raw = fill.stops || []
        const result = []
        for (let i = 0; i < raw.length; ++i)
            result.push({ position: raw[i].position, color: resolveColor(raw[i].color),
                          alphaMultiplier: raw[i].alphaMultiplier === undefined ? 1 : raw[i].alphaMultiplier })
        return result
    }

    readonly property var geometryMask: geometryLoader.item
    readonly property var runtimeContext: typeof n0metryRuntime === "undefined" ? null : n0metryRuntime
    readonly property bool geometryReady: geometryMask !== null
        && geometryMask.geometryValid === true && resolvedGeometryPath.length > 0
    readonly property string geometryMaskDiagnostic:
        geometryMask ? geometryMask.diagnostic : "The active Geometry provider has no role-aware surfaceShape factory."
    readonly property bool isFrameRole: surfaceRole.indexOf("n0.surface.frame.") === 0
    readonly property string resolvedGeometryPath: {
        if (!geometryMask || !geometryMask.geometryValid)
            return ""
        if (isFrameRole && geometryMask.borderPathData && geometryMask.borderPathData.length > 0)
            return geometryMask.borderPathData
        return geometryMask.outerPathData || ""
    }

    objectName: surfaceRole.replace(/^n0\.surface\./, "n0ir.material.surface.")
    readonly property color rendererFill: materialPath.fillColor
    readonly property bool gradientCanvasAvailable: gradientRaster.available
    readonly property Item rendererItem: materialRenderer
    readonly property bool rendererFillItemBound: materialPath.fillItem === gradientTexture
    readonly property Item gradientTextureItem: gradientTexture
    readonly property Item gradientCanvasItem: gradientRaster
    readonly property int gradientCanvasWidth: gradientRaster.width
    readonly property int gradientCanvasHeight: gradientRaster.height
    readonly property int gradientCanvasWidthPixels: gradientRaster.canvasSize.width
    readonly property int gradientCanvasHeightPixels: gradientRaster.canvasSize.height
    readonly property rect rendererBounds: materialRenderer.boundingRect
    readonly property int rendererStatus: materialRenderer.status
    readonly property real radius: 0

    function resolveColor(input) {
        if (!input)
            return Qt.rgba(0, 0, 0, 0)
        if (input.kind === "token") {
            const record = Theme.Palette.tokens[input.token]
            return record ? record[input.tint || "tint1"] : Qt.rgba(0, 0, 0, 0)
        }
        if (input.kind === "literal" && input.space === "srgb" && input.alphaMode === "straight")
            return Qt.rgba(input.red, input.green, input.blue, input.alpha === undefined ? 1 : input.alpha)
        return Qt.rgba(0, 0, 0, 0)
    }

    function refreshGradient() {
        gradientImageSource = ""
        gradientRaster.requestPaint()
    }

    onWidthChanged: refreshGradient()
    onHeightChanged: refreshGradient()
    onFillChanged: refreshGradient()
    onResolvedStopsChanged: refreshGradient()
    Component.onCompleted: refreshGradient()

    Loader {
        id: geometryLoader
        anchors.fill: parent
        sourceComponent: root.runtimeContext && root.runtimeContext.geometryProvider
            ? root.runtimeContext.geometryProvider.surfaceShape : null
        onLoaded: {
            if (root.geometryMask)
                root.geometryMask["surfaceRole"] = root.surfaceRole
        }
    }

    Canvas {
        id: gradientRaster
        width: root.width
        height: root.height
        visible: false
        renderTarget: Canvas.Image
        renderStrategy: Canvas.Immediate
        contextType: "2d"

        onPaint: {
            if (!root.isGradient || width <= 0 || height <= 0)
                return
            MaterialMath.paintGradient(getContext("2d"), Math.max(1, Math.ceil(width)),
                                       Math.max(1, Math.ceil(height)), root.fill, root.resolvedStops)
            root.gradientImageSource = toDataURL("image/png")
        }
    }

    Image {
        id: gradientTexture

        parent: root
        visible: false
        width: root.width
        height: root.height
        source: root.gradientImageSource
        asynchronous: false
        cache: false
        fillMode: Image.Stretch
    }

    Shapes.Shape {
        id: materialRenderer
        anchors.fill: parent
        visible: root.fill.kind !== "none" && root.resolvedGeometryPath.length > 0

        Shapes.ShapePath {
            id: materialPath
            fillRule: Shapes.ShapePath.WindingFill
            fillColor: root.isSolid ? root.resolvedFill : "transparent"
            fillItem: root.isGradient ? gradientTexture : null
            strokeColor: "transparent"
            strokeWidth: -1
            PathSvg { path: root.resolvedGeometryPath }
        }
    }

    opacity: Number.isFinite(resolvedOpacity) ? Math.max(0, Math.min(1, resolvedOpacity)) : 0
}
