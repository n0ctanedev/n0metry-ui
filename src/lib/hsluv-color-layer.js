import { buildColorLayer } from "./color-layer-core.js";
import { normalizeHex, seedHue, hexToRgb, rgbToHex, srgbToLinear, linearToSrgb } from "./color-math.js";

const clamp = (value, min = 0, max = 1) => Math.min(max, Math.max(min, value));
const epsilon = 0.0088564516;
const kappa = 903.2962962;
const refU = 0.19783000664283;
const refV = 0.46831999493879;
const xyzToRgb = [
  [3.240969941904521, -1.537383177570093, -0.498610760293],
  [-0.96924363628087, 1.87596750150772, 0.041555057407175],
  [0.055630079696993, -0.20397695888897, 1.056971514242878],
];

function getBounds(lightness) {
  const sub1 = Math.pow(lightness + 16, 3) / 1560896;
  const sub2 = sub1 > epsilon ? sub1 : lightness / kappa;
  const bounds = [];
  for (let channel = 0; channel < 3; channel += 1) {
    const m1 = xyzToRgb[channel][0];
    const m2 = xyzToRgb[channel][1];
    const m3 = xyzToRgb[channel][2];
    for (let boundary = 0; boundary < 2; boundary += 1) {
      const top1 = (284517 * m1 - 94839 * m3) * sub2;
      const top2 = (838422 * m3 + 769860 * m2 + 731718 * m1) * lightness * sub2 - 769860 * boundary * lightness;
      const top3 = (632260 * m3 - 126452 * m2) * sub2 + 126452 * boundary;
      bounds.push([top1 / top3, top2 / top3]);
    }
  }
  return bounds;
}

function maxChromaForHue(lightness, hue) {
  if (lightness < 1e-6 || lightness > 99.999999) return 0;
  const theta = hue * Math.PI / 180;
  const sin = Math.sin(theta);
  const cos = Math.cos(theta);
  let minimum = Infinity;
  for (const [slope, intercept] of getBounds(lightness)) {
    const denominator = sin - slope * cos;
    if (Math.abs(denominator) < 1e-12) continue;
    const length = intercept / denominator;
    if (length >= 0) minimum = Math.min(minimum, length);
  }
  return Number.isFinite(minimum) ? Math.max(0, minimum) : 0;
}

function luvToXyz(lightness, u, v) {
  if (lightness <= 0) return [0, 0, 0];
  const varU = u / (13 * lightness) + refU;
  const varV = v / (13 * lightness) + refV;
  const y = lightness > 8 ? Math.pow((lightness + 16) / 116, 3) : lightness / kappa;
  const denominator = (varU - 4) * varV - varU * varV;
  if (Math.abs(denominator) < 1e-12 || Math.abs(varV) < 1e-12) return [0, y, 0];
  const x = -(9 * y * varU) / denominator;
  const z = (9 * y - 15 * varV * y - varV * x) / (3 * varV);
  return [x, y, z];
}

function xyzToHex(xyz) {
  const linear = xyzToRgb.map((row) => row[0] * xyz[0] + row[1] * xyz[1] + row[2] * xyz[2]);
  return rgbToHex(linear.map(linearToSrgb));
}

function hsluvToHex(hue, saturation, lightness) {
  if (lightness >= 99.999999) return "#FFFFFF";
  if (lightness <= 1e-7) return "#000000";
  const maxChroma = maxChromaForHue(lightness, hue);
  const chroma = maxChroma * clamp(saturation / 100);
  const radians = hue * Math.PI / 180;
  const xyz = luvToXyz(lightness, Math.cos(radians) * chroma, Math.sin(radians) * chroma);
  return xyzToHex(xyz);
}

function rgbToLuvChroma(hex) {
  const [r, g, b] = hexToRgb(hex).map(srgbToLinear);
  const x = 0.4123907993 * r + 0.3575843394 * g + 0.1804807884 * b;
  const y = 0.2126390059 * r + 0.7151686788 * g + 0.0721923154 * b;
  const z = 0.0193308187 * r + 0.1191947798 * g + 0.9505321522 * b;
  const denominator = x + 15 * y + 3 * z;
  if (denominator <= 1e-12) return { l: 0, c: 0, h: 0 };
  const up = 4 * x / denominator;
  const vp = 9 * y / denominator;
  const l = y > epsilon ? 116 * Math.cbrt(y) - 16 : kappa * y;
  const refDenominator = 0.95047 + 15 * 1 + 3 * 1.08883;
  const un = 4 * 0.95047 / refDenominator;
  const vn = 9 / refDenominator;
  const u = 13 * l * (up - un);
  const v = 13 * l * (vp - vn);
  return { l, c: Math.hypot(u, v), h: (Math.atan2(v, u) * 180 / Math.PI + 360) % 360 };
}

function generateHsluv({ hue, tone, chromaStrength, neonStrength }) {
  const initialLightness = clamp(tone) * 100;
  const initialMax = maxChromaForHue(initialLightness, hue);
  const strength = clamp(chromaStrength / 100);
  const normalSaturation = 74 * Math.pow(strength, 1.05);
  const chromaticWeight = normalSaturation / 100;
  const neon = clamp(neonStrength / 100);
  const neonLightnessLift = 2.8 * neon * chromaticWeight;
  const finalLightness = clamp((initialLightness + neonLightnessLift) / 100) * 100;
  const finalMax = maxChromaForHue(finalLightness, hue);
  const saturation = normalSaturation + (100 - normalSaturation) * neon * chromaticWeight;
  const hex = hsluvToHex(hue, saturation, finalLightness);
  const luv = rgbToLuvChroma(hex);
  return {
    hex,
    requestedChroma: initialMax * normalSaturation / 100,
    neonChroma: luv.c,
    actualChroma: luv.c,
    maxChroma: finalMax,
    chromaticWeight,
    neonLightnessLift: neonLightnessLift / 100,
    gamutMapped: false,
  };
}

export const hsluvColorLayer = Object.freeze({
  id: "hsluv",
  name: "HSLuv",
  seedCount: 1,
  model: "HSLuv / CIELUV",
  description: "A hue-aware saturation model that scales saturation against the available sRGB chroma boundary at each lightness and hue.",
});

export function calculateHsluvColorLayer(options = {}) {
  const seed = normalizeHex(options.seed ?? "#00D5FF");
  return buildColorLayer({
    layerId: hsluvColorLayer.id,
    layerName: hsluvColorLayer.name,
    description: hsluvColorLayer.description,
    colorSpace: hsluvColorLayer.model,
    gamutModel: "HSLuv constrains saturation to the ray intersection with the sRGB gamut boundary at the requested L* and hue.",
    seed,
    appearance: options.appearance,
    chroma: options.chroma,
    contrast: options.contrast,
    neon: options.neon,
    generator: generateHsluv,
  });
}

export const hsluvColorLayerInternals = { getBounds, maxChromaForHue, hsluvToHex, rgbToLuvChroma, generateHsluv, seedHue };
