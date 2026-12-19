import { buildColorLayer } from "./color-layer-core.js";
import { normalizeHex, seedHue, oklchToHex, maxOklchChroma } from "./color-math.js";

const clamp = (value, min = 0, max = 1) => Math.min(max, Math.max(min, value));

function generateOklch({ hue, tone, chromaStrength, neonStrength }) {
  const initialMax = maxOklchChroma(tone, hue);
  const strength = clamp(chromaStrength / 100);
  const requestedChroma = initialMax * 0.74 * Math.pow(strength, 1.05);
  const chromaticWeight = initialMax > 0 ? clamp(requestedChroma / initialMax) : 0;
  const neon = clamp(neonStrength / 100);
  const neonLightnessLift = 0.026 * neon * chromaticWeight;
  const finalTone = clamp(tone + neonLightnessLift);
  const finalMax = maxOklchChroma(finalTone, hue);
  const neonChroma = requestedChroma + (finalMax - requestedChroma) * neon * chromaticWeight;
  const mapped = oklchToHex(finalTone, neonChroma, hue);
  return {
    hex: mapped.hex,
    requestedChroma,
    neonChroma: mapped.actualChroma,
    actualChroma: mapped.actualChroma,
    maxChroma: finalMax,
    chromaticWeight,
    neonLightnessLift,
    gamutMapped: mapped.gamutMapped,
  };
}

export const oklchColorLayer = Object.freeze({
  id: "oklch",
  name: "OKLCH",
  seedCount: 1,
  model: "OKLab / OKLCH",
  description: "Perceptual cylindrical model: explicit lightness, chroma and hue with hue-preserving sRGB gamut mapping.",
});

export function calculateOklchColorLayer(options = {}) {
  return buildColorLayer({
    layerId: oklchColorLayer.id,
    layerName: oklchColorLayer.name,
    description: oklchColorLayer.description,
    colorSpace: oklchColorLayer.model,
    gamutModel: "Reduce OKLCH chroma with a binary search while preserving requested OKLab lightness and hue.",
    seed: normalizeHex(options.seed ?? "#00D5FF"),
    appearance: options.appearance,
    chroma: options.chroma,
    contrast: options.contrast,
    neon: options.neon,
    generator: generateOklch,
  });
}

export const oklchColorLayerInternals = { generateOklch, seedHue };
