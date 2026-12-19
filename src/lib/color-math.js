const clamp = (value, min = 0, max = 1) => Math.min(max, Math.max(min, value));

export function normalizeHex(value) {
  const input = String(value ?? "").trim();
  const match = /^#?([0-9a-f]{6})$/i.exec(input);
  if (!match) throw new TypeError("Expected a six-digit sRGB hex color.");
  return "#" + match[1].toUpperCase();
}

export function hexToRgb(hex) {
  const value = normalizeHex(hex).slice(1);
  return [0, 2, 4].map((index) => parseInt(value.slice(index, index + 2), 16) / 255);
}

export function rgbToHex(rgb) {
  return "#" + rgb
    .map((channel) => Math.round(clamp(channel) * 255).toString(16).padStart(2, "0"))
    .join("")
    .toUpperCase();
}

export function seedHue(hex) {
  const [r, g, b] = hexToRgb(hex);
  const max = Math.max(r, g, b);
  const min = Math.min(r, g, b);
  const delta = max - min;
  if (delta === 0) return 210;
  let hue;
  if (max === r) hue = 60 * (((g - b) / delta) % 6);
  else if (max === g) hue = 60 * ((b - r) / delta + 2);
  else hue = 60 * ((r - g) / delta + 4);
  return (hue + 360) % 360;
}

export function srgbToLinear(value) {
  return value <= 0.04045 ? value / 12.92 : Math.pow((value + 0.055) / 1.055, 2.4);
}

export function linearToSrgb(value) {
  const channel = clamp(value);
  return channel <= 0.0031308
    ? 12.92 * channel
    : 1.055 * Math.pow(channel, 1 / 2.4) - 0.055;
}

export function rgbToOklab(hex) {
  const [r8, g8, b8] = hexToRgb(hex);
  const r = srgbToLinear(r8);
  const g = srgbToLinear(g8);
  const b = srgbToLinear(b8);
  const l = Math.cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b);
  const m = Math.cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b);
  const s = Math.cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b);
  return [
    0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
    1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
    0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s,
  ];
}

function oklabToLinearRgb(lab) {
  const l = lab[0] + 0.3963377774 * lab[1] + 0.2158037573 * lab[2];
  const m = lab[0] - 0.1055613458 * lab[1] - 0.0638541728 * lab[2];
  const s = lab[0] - 0.0894841775 * lab[1] - 1.291485548 * lab[2];
  const l3 = l * l * l;
  const m3 = m * m * m;
  const s3 = s * s * s;
  return [
    4.0767416621 * l3 - 3.3077115913 * m3 + 0.2309699292 * s3,
    -1.2684380046 * l3 + 2.6097574011 * m3 - 0.3413193965 * s3,
    -0.0041960863 * l3 - 0.7034186147 * m3 + 1.707614701 * s3,
  ];
}

export function rgbToOklch(hex) {
  const [l, a, b] = rgbToOklab(hex);
  let h = Math.atan2(b, a) * 180 / Math.PI;
  if (h < 0) h += 360;
  return { l, c: Math.hypot(a, b), h };
}

export function oklchToLinearRgb(lightness, chroma, hue) {
  const radians = hue * Math.PI / 180;
  return oklabToLinearRgb([
    clamp(lightness),
    Math.max(0, chroma) * Math.cos(radians),
    Math.max(0, chroma) * Math.sin(radians),
  ]);
}

export function oklchToHex(lightness, chroma, hue) {
  const inGamut = (channels) => channels.every((value) => value >= -1e-7 && value <= 1 + 1e-7);
  let actualChroma = Math.max(0, chroma);
  let linear = oklchToLinearRgb(lightness, actualChroma, hue);
  let gamutMapped = false;
  if (!inGamut(linear)) {
    gamutMapped = true;
    let low = 0;
    let high = actualChroma;
    for (let i = 0; i < 36; i += 1) {
      const mid = (low + high) / 2;
      const candidate = oklchToLinearRgb(lightness, mid, hue);
      if (inGamut(candidate)) low = mid;
      else high = mid;
    }
    actualChroma = low;
    linear = oklchToLinearRgb(lightness, actualChroma, hue);
  }
  const hex = rgbToHex(linear.map(linearToSrgb));
  return {
    hex,
    actualChroma: rgbToOklch(hex).c,
    requestedChroma: chroma,
    gamutMapped,
  };
}

export function maxOklchChroma(lightness, hue) {
  return oklchToHex(lightness, 0.5, hue).actualChroma;
}

export function relativeLuminance(hex) {
  const [r, g, b] = hexToRgb(hex).map(srgbToLinear);
  return 0.2126 * r + 0.7152 * g + 0.0722 * b;
}

export function contrastRatio(foreground, background) {
  const values = [relativeLuminance(foreground), relativeLuminance(background)].sort((a, b) => b - a);
  return (values[0] + 0.05) / (values[1] + 0.05);
}

export const colorMathInternals = {
  clamp,
  normalizeHex,
  hexToRgb,
  rgbToHex,
  seedHue,
  srgbToLinear,
  linearToSrgb,
  rgbToOklab,
  rgbToOklch,
  oklchToLinearRgb,
  oklchToHex,
  maxOklchChroma,
  relativeLuminance,
};
