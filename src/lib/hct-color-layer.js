// Import the HCT leaf module directly: the package barrel eagerly imports
// unrelated Dynamic Color modules with extensionless Node ESM imports.
import { Hct } from "../../node_modules/@material/material-color-utilities/hct/hct.js";
import { buildColorLayer } from "./color-layer-core.js";
import { normalizeHex, seedHue } from "./color-math.js";

const clamp = (value, min = 0, max = 1) => Math.min(max, Math.max(min, value));
const toArgb = (hex) => (0xff000000 | Number.parseInt(normalizeHex(hex).slice(1), 16)) >>> 0;
const fromArgb = (argb) => "#" + (argb >>> 0).toString(16).slice(-6).toUpperCase();

function maxHctChroma(hue, tone) {
  return Hct.from(hue, 200, clamp(tone) * 100).chroma;
}

function generateHct({ hue, tone, chromaStrength, neonStrength }) {
  const initialTone = clamp(tone) * 100;
  const initialMax = maxHctChroma(hue, tone);
  const strength = clamp(chromaStrength / 100);
  const requestedChroma = initialMax * 0.74 * Math.pow(strength, 1.05);
  const chromaticWeight = initialMax > 0 ? clamp(requestedChroma / initialMax) : 0;
  const neon = clamp(neonStrength / 100);
  const neonLightnessLift = 2.8 * neon * chromaticWeight;
  const finalTone = clamp((initialTone + neonLightnessLift) / 100) * 100;
  const finalMax = maxHctChroma(hue, finalTone / 100);
  const neonChroma = requestedChroma + (finalMax - requestedChroma) * neon * chromaticWeight;
  const color = Hct.from(hue, neonChroma, finalTone);
  const actual = color.chroma;
  return {
    hex: fromArgb(color.toInt()),
    requestedChroma,
    neonChroma: actual,
    actualChroma: actual,
    maxChroma: finalMax,
    chromaticWeight,
    neonLightnessLift: neonLightnessLift / 100,
    gamutMapped: actual + 0.15 < neonChroma,
  };
}

export const hctColorLayer = Object.freeze({
  id: "hct",
  name: "HCT",
  seedCount: 1,
  model: "CAM16 hue/chroma + CIE L* tone (HCT)",
  description: "Appearance-oriented CAM16 hue/chroma with a CIE L* tone axis and the Material Color Utilities HCT gamut solver.",
});

export function calculateHctColorLayer(options = {}) {
  const seed = normalizeHex(options.seed ?? "#00D5FF");
  const hue = Hct.fromInt(toArgb(seed)).hue ?? seedHue(seed);
  return buildColorLayer({
    layerId: hctColorLayer.id,
    layerName: hctColorLayer.name,
    description: hctColorLayer.description,
    colorSpace: hctColorLayer.model,
    gamutModel: "CAM16 HCT solver resolves requested hue, chroma and L* tone into the sRGB gamut.",
    seed,
    appearance: options.appearance,
    chroma: options.chroma,
    contrast: options.contrast,
    neon: options.neon,
    generator: generateHct,
  });
}

export const hctColorLayerInternals = { generateHct, maxHctChroma, toArgb, fromArgb };
