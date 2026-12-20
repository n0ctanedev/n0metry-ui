import { buildColorLayer } from "./color-layer-core.js";
import { normalizeHex, seedHue, oklchToHex, maxOklchChroma } from "./color-math.js";

const clamp = (value, min = 0, max = 1) => Math.min(max, Math.max(min, value));

function generateOklch({ hue, tone, chromaStrength, neonStrength }) {
  const strength = clamp(chromaStrength / 100);
  const initialMax = maxOklchChroma(tone, hue);

  // Chroma chooses the normal saturation target. The 78% headroom is
  // deliberate: Neon owns the remaining range rather than duplicating Chroma.
  const normalChromaFraction = 0.78 * Math.pow(strength, 1.05);
  const requestedChroma = initialMax * normalChromaFraction;
  const chromaticWeight = initialMax > 0 ? clamp(requestedChroma / initialMax) : 0;
  const neon = clamp(neonStrength / 100);

  // The user asked for a slight whitening/brightness lift, not an exposure
  // curve. Keep the maximum movement small and weight it by existing colour.
  const neonLightnessLift = 0.012 * neon * chromaticWeight;
  const finalTone = clamp(tone + neonLightnessLift);
  const finalMax = maxOklchChroma(finalTone, hue);

  // Neon fills the remaining gamut headroom in proportion to the role's
  // effective Chroma strength. A fully-driven Expressive accent reaches the
  // final tone's sRGB boundary at Chroma 100 + Neon 100; neutral roles do not.
  const neonProgress = neon * strength;
  const neonChroma = requestedChroma + (finalMax - requestedChroma) * neonProgress;
  const mapped = oklchToHex(finalTone, neonChroma, hue);
  return {
    hex: mapped.hex,
    requestedChroma,
    neonChroma: mapped.actualChroma,
    actualChroma: mapped.actualChroma,
    maxChroma: finalMax,
    chromaticWeight,
    neonProgress,
    finalTone,
    neonLightnessLift,
    gamutMapped: mapped.gamutMapped,
  };
}

export const oklchColorLayer = Object.freeze({
  id: "oklch",
  name: "OKLCH",
  seedCount: 1,
  model: "OKLab / OKLCH",
  description: "Canonical N0metry Color layer: OKLCH hue/tone/chroma generation with hue-preserving sRGB gamut mapping.",
});

export function calculateOklchColorLayer(options = {}) {
  return buildColorLayer({
    layerId: oklchColorLayer.id,
    layerName: oklchColorLayer.name,
    description: oklchColorLayer.description,
    colorSpace: oklchColorLayer.model,
    gamutModel: "Reduce OKLCH chroma with a binary search while preserving requested OKLab lightness and the seed's OKLCH hue.",
    seed: normalizeHex(options.seed ?? "#FF0000"),
    appearance: options.appearance,
    chroma: options.chroma,
    contrast: options.contrast,
    neon: options.neon,
    generator: generateOklch,
  });
}

export const oklchColorLayerInternals = { generateOklch, seedHue };
