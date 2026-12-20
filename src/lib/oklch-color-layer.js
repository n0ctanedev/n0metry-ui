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
  const neonValue = clamp(neonStrength, 0, 300);
  // 0–100 is the existing Neon response. Exactly 100 preserves the former
  // canonical output. 100–300 adds a second, stronger chromatic overdrive.
  const neonBase = clamp(neonValue / 100);
  const neonOverdrive = Math.pow(clamp((neonValue - 100) / 200), 1.25);

  // Preserve the old 100% lightness lift exactly, then add up to another
  // 0.024 OKLCH L above the baseline. Both terms are weighted by existing
  // chroma, so neutral roles remain neutral.
  const neonBaseLightnessLift = 0.012 * neonBase * chromaticWeight;
  const neonOverdriveLightnessLift = 0.024 * neonOverdrive * chromaticWeight;
  const neonLightnessLift = neonBaseLightnessLift + neonOverdriveLightnessLift;
  const finalTone = clamp(tone + neonLightnessLift);
  const finalMax = maxOklchChroma(finalTone, hue);

  // The original headroom response is unchanged through 100%. Above baseline,
  // overdrive progressively fills the role's remaining gamut headroom.
  const baseNeonProgress = neonBase * strength;
  const neonProgress = baseNeonProgress +
    neonOverdrive * strength * (1 - baseNeonProgress);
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
    neonBaseProgress: baseNeonProgress,
    neonOverdrive,
    neonBaseLightnessLift,
    neonOverdriveLightnessLift,
    finalTone,
    neonLightnessLift,
    gamutMapped: mapped.gamutMapped,
  };
}

export const n0irColorLayer = Object.freeze({
  id: "n0ir",
  name: "N0ir",
  seedCount: 1,
  model: "OKLab / OKLCH",
  description: "N0metry built-in default Color provider. N0ir uses the locked OKLCH calculation, a single source seed, role-aware tone/chroma weights, and hue-preserving sRGB gamut mapping.",
});

export function calculateN0irColorLayer(options = {}) {
  return buildColorLayer({
    layerId: n0irColorLayer.id,
    layerName: n0irColorLayer.name,
    description: n0irColorLayer.description,
    colorSpace: n0irColorLayer.model,
    gamutModel: "Reduce OKLCH chroma with a binary search while preserving requested OKLab lightness and the seed's OKLCH hue.",
    seed: normalizeHex(options.seed ?? "#FF0000"),
    appearance: options.appearance,
    chroma: options.chroma,
    contrast: options.contrast,
    neon: options.neon,
    generator: generateOklch,
  });
}

export const n0irColorLayerInternals = { generateOklch, seedHue };
