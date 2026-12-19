import { buildColorLayer } from "./color-layer-core.js";
import { normalizeHex, seedHue, hexToRgb, rgbToHex, srgbToLinear, linearToSrgb } from "./color-math.js";

const clamp = (value, min = 0, max = 1) => Math.min(max, Math.max(min, value));
const epsilon = 216 / 24389;
const kappa = 24389 / 27;
const white = [0.95047, 1, 1.08883];

function labF(value) {
  return value > epsilon ? Math.cbrt(value) : (kappa * value + 16) / 116;
}

function labFInverse(value) {
  const cube = value * value * value;
  return cube > epsilon ? cube : (116 * value - 16) / kappa;
}

function rgbToLab(hex) {
  const [r, g, b] = hexToRgb(hex).map(srgbToLinear);
  const x = (0.4124564 * r + 0.3575761 * g + 0.1804375 * b) / white[0];
  const y = (0.2126729 * r + 0.7151522 * g + 0.0721750 * b) / white[1];
  const z = (0.0193339 * r + 0.1191920 * g + 0.9503041 * b) / white[2];
  const fx = labF(x);
  const fy = labF(y);
  const fz = labF(z);
  const a = 500 * (fx - fy);
  const bAxis = 200 * (fy - fz);
  return {
    l: 116 * fy - 16,
    a,
    b: bAxis,
    c: Math.hypot(a, bAxis),
    h: (Math.atan2(bAxis, a) * 180 / Math.PI + 360) % 360,
  };
}

function labToLinearRgb(lightness, chroma, hue) {
  const radians = hue * Math.PI / 180;
  const a = chroma * Math.cos(radians);
  const b = chroma * Math.sin(radians);
  const fy = (lightness + 16) / 116;
  const fx = fy + a / 500;
  const fz = fy - b / 200;
  const x = white[0] * labFInverse(fx);
  const y = white[1] * labFInverse(fy);
  const z = white[2] * labFInverse(fz);
  return [
    3.2404542 * x - 1.5371385 * y - 0.4985314 * z,
    -0.9692660 * x + 1.8760108 * y + 0.0415560 * z,
    0.0556434 * x - 0.2040259 * y + 1.0572252 * z,
  ];
}

function maxLabChroma(lightness, hue) {
  let low = 0;
  let high = 180;
  const inGamut = (values) => values.every((value) => value >= -1e-7 && value <= 1 + 1e-7);
  for (let i = 0; i < 38; i += 1) {
    const mid = (low + high) / 2;
    if (inGamut(labToLinearRgb(lightness, mid, hue))) low = mid;
    else high = mid;
  }
  return low;
}

function labToHex(lightness, chroma, hue) {
  const max = maxLabChroma(lightness, hue);
  const actualChroma = Math.min(chroma, max);
  const linear = labToLinearRgb(lightness, actualChroma, hue);
  return {
    hex: rgbToHex(linear.map(linearToSrgb)),
    actualChroma: rgbToLab(rgbToHex(linear.map(linearToSrgb))).c,
    requestedChroma: chroma,
    gamutMapped: chroma > max + 1e-5,
    maxChroma: max,
  };
}

function generateLab({ hue, tone, chromaStrength, neonStrength }) {
  const initialLightness = clamp(tone) * 100;
  const initialMax = maxLabChroma(initialLightness, hue);
  const strength = clamp(chromaStrength / 100);
  const requestedChroma = initialMax * 0.74 * Math.pow(strength, 1.05);
  const chromaticWeight = initialMax > 0 ? clamp(requestedChroma / initialMax) : 0;
  const neon = clamp(neonStrength / 100);
  const neonLightnessLift = 2.8 * neon * chromaticWeight;
  const finalLightness = clamp((initialLightness + neonLightnessLift) / 100) * 100;
  const finalMax = maxLabChroma(finalLightness, hue);
  const neonChroma = requestedChroma + (finalMax - requestedChroma) * neon * chromaticWeight;
  return {
    ...labToHex(finalLightness, neonChroma, hue),
    requestedChroma,
    neonChroma: labToHex(finalLightness, neonChroma, hue).actualChroma,
    chromaticWeight,
    neonLightnessLift: neonLightnessLift / 100,
    maxChroma: finalMax,
  };
}

export const labColorLayer = Object.freeze({
  id: "cielab",
  name: "CIELAB",
  seedCount: 1,
  model: "CIE 1976 L*a*b* / L*C*h°",
  description: "Classic CIE Lab lightness and polar chroma as a reference model; useful for exposing where older uniform-space assumptions differ from newer models.",
});

export function calculateLabColorLayer(options = {}) {
  return buildColorLayer({
    layerId: labColorLayer.id,
    layerName: labColorLayer.name,
    description: labColorLayer.description,
    colorSpace: labColorLayer.model,
    gamutModel: "Binary-search the maximum CIELAB chroma at each L* and hue, reducing C* to remain in sRGB.",
    seed: normalizeHex(options.seed ?? "#00D5FF"),
    appearance: options.appearance,
    chroma: options.chroma,
    contrast: options.contrast,
    neon: options.neon,
    generator: generateLab,
  });
}

export const labColorLayerInternals = { rgbToLab, labToLinearRgb, maxLabChroma, labToHex, generateLab, seedHue };
