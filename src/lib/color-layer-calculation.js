/**
 * Shared color-layer calculation primitives.
 *
 * This module contains implementation utilities and the common semantic-role
 * palette composer used by the independent N0ir and Prism Color layers. It is
 * not itself a selectable Color layer and does not select between providers.
 * Its numeric curves are a deterministic visualizer draft, not canonical law.
 */

const clamp = (value, min = 0, max = 1) => Math.min(max, Math.max(min, value));
const lerp = (a, b, t) => a + (b - a) * t;
const round = (value, digits = 4) => Number(value.toFixed(digits));

function normalizeHex(value) {
  const input = String(value ?? "").trim();
  const match = /^#?([0-9a-f]{6})$/i.exec(input);
  if (!match) throw new TypeError(`Invalid sRGB hex seed: ${input}`);
  return `#${match[1].toUpperCase()}`;
}

function hexToRgb(hex) {
  const value = normalizeHex(hex).slice(1);
  return [0, 2, 4].map((index) => parseInt(value.slice(index, index + 2), 16) / 255);
}

function rgbToHex(rgb) {
  return "#" + rgb
    .map((channel) => Math.round(clamp(channel) * 255).toString(16).padStart(2, "0"))
    .join("")
    .toUpperCase();
}

function rgbToHsl(hex) {
  const [r, g, b] = hexToRgb(hex);
  const max = Math.max(r, g, b);
  const min = Math.min(r, g, b);
  const delta = max - min;
  const lightness = (max + min) / 2;
  let hue = 0;
  let saturation = 0;

  if (delta !== 0) {
    saturation = delta / (1 - Math.abs(2 * lightness - 1));
    if (max === r) hue = 60 * (((g - b) / delta) % 6);
    else if (max === g) hue = 60 * ((b - r) / delta + 2);
    else hue = 60 * ((r - g) / delta + 4);
  }

  return {
    h: (hue + 360) % 360,
    s: saturation,
    l: lightness,
  };
}

function hslToRgb(hue, saturation, lightness) {
  const h = ((hue % 360) + 360) % 360;
  const s = clamp(saturation);
  const l = clamp(lightness);
  const chroma = (1 - Math.abs(2 * l - 1)) * s;
  const x = chroma * (1 - Math.abs(((h / 60) % 2) - 1));
  const m = l - chroma / 2;
  let rgb;

  if (h < 60) rgb = [chroma, x, 0];
  else if (h < 120) rgb = [x, chroma, 0];
  else if (h < 180) rgb = [0, chroma, x];
  else if (h < 240) rgb = [0, x, chroma];
  else if (h < 300) rgb = [x, 0, chroma];
  else rgb = [chroma, 0, x];

  return rgb.map((channel) => channel + m);
}

/**
 * The picker supplies a hue. The layer resolves a consistent fully saturated
 * source anchor at HSL 100% / 50%, so picker brightness/saturation cannot
 * silently change the amount of available source chroma.
 */
function normalizeSeed(input) {
  const inputHex = normalizeHex(input);
  const hsl = rgbToHsl(inputHex);
  const resolved = rgbToHex(hslToRgb(hsl.h, 1, 0.5));
  const lch = rgbToOklch(resolved);

  return {
    input: inputHex,
    value: resolved,
    hue: hsl.h,
    hsl: { h: round(hsl.h, 2), s: 100, l: 50 },
    oklch: {
      l: round(lch.l, 4),
      c: round(lch.c, 4),
      h: round(lch.h, 2),
    },
  };
}

function srgbToLinear(value) {
  return value <= 0.04045
    ? value / 12.92
    : Math.pow((value + 0.055) / 1.055, 2.4);
}

function linearToSrgb(value) {
  const channel = clamp(value);
  return channel <= 0.0031308
    ? 12.92 * channel
    : 1.055 * Math.pow(channel, 1 / 2.4) - 0.055;
}

function rgbToOklab(hex) {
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

function rgbToOklch(hex) {
  const [l, a, b] = rgbToOklab(hex);
  let hue = Math.atan2(b, a) * 180 / Math.PI;
  if (hue < 0) hue += 360;
  return { l, c: Math.hypot(a, b), h: hue };
}

/**
 * OKLCH -> sRGB. Out-of-gamut colors retain requested lightness/hue and are
 * mapped by binary-searching the largest in-gamut chroma.
 */
function oklchToSrgb(lightness, requestedChroma, hue) {
  const l = clamp(lightness);
  const requestedC = Math.max(0, requestedChroma);
  const radians = hue * Math.PI / 180;
  const toLinear = (chroma) => oklabToLinearRgb([
    l,
    chroma * Math.cos(radians),
    chroma * Math.sin(radians),
  ]);
  const inGamut = (rgb) => rgb.every((channel) => channel >= -1e-7 && channel <= 1 + 1e-7);

  let actualC = requestedC;
  let linear = toLinear(actualC);

  if (!inGamut(linear)) {
    let low = 0;
    let high = requestedC;
    let best = toLinear(0);

    for (let iteration = 0; iteration < 36; iteration += 1) {
      const candidateC = (low + high) / 2;
      const candidate = toLinear(candidateC);
      if (inGamut(candidate)) {
        low = candidateC;
        best = candidate;
      } else {
        high = candidateC;
      }
    }

    actualC = low;
    linear = best;
  }

  const hex = rgbToHex(linear.map(linearToSrgb));
  const actual = rgbToOklch(hex);

  return {
    hex,
    requestedChroma: requestedC,
    actualChroma: actual.c,
    gamutMapped: actualC + 1e-7 < requestedC,
    oklch: {
      l: round(actual.l, 4),
      c: round(actual.c, 4),
      h: round(actual.h, 2),
    },
  };
}

function relativeLuminance(hex) {
  const [r, g, b] = hexToRgb(hex).map(srgbToLinear);
  return 0.2126 * r + 0.7152 * g + 0.0722 * b;
}

export function contrastRatio(foreground, background) {
  const values = [relativeLuminance(foreground), relativeLuminance(background)]
    .sort((a, b) => b - a);
  return (values[0] + 0.05) / (values[1] + 0.05);
}

/**
 * Move a candidate toward black or white in OKLCH until its paired WCAG
 * contrast requirement is met. The least lightness movement wins.
 */
function correctContrast(candidateHex, backgroundHex, target) {
  const before = normalizeHex(candidateHex);
  const initial = rgbToOklch(before);
  const initialRatio = contrastRatio(before, backgroundHex);

  if (initialRatio >= target) {
    return {
      value: before,
      ratio: initialRatio,
      target,
      corrected: false,
      passed: true,
      adjustment: 0,
    };
  }

  const options = [];

  for (const endpoint of [0, 1]) {
    const endpointHex = oklchToSrgb(endpoint, initial.c, initial.h).hex;
    if (contrastRatio(endpointHex, backgroundHex) < target) continue;

    let low = Math.min(initial.l, endpoint);
    let high = Math.max(initial.l, endpoint);
    let best = endpointHex;

    for (let iteration = 0; iteration < 34; iteration += 1) {
      const middle = (low + high) / 2;
      const candidate = oklchToSrgb(middle, initial.c, initial.h).hex;
      const passes = contrastRatio(candidate, backgroundHex) >= target;

      if (endpoint < initial.l) {
        if (passes) {
          low = middle;
          best = candidate;
        } else {
          high = middle;
        }
      } else {
        if (passes) {
          high = middle;
          best = candidate;
        } else {
          low = middle;
        }
      }
    }

    options.push({
      value: best,
      ratio: contrastRatio(best, backgroundHex),
      target,
      corrected: true,
      passed: true,
      adjustment: Math.abs(rgbToOklch(best).l - initial.l),
    });
  }

  if (options.length) {
    options.sort((a, b) => a.adjustment - b.adjustment);
    return options[0];
  }

  const endpoints = [0, 1].map((endpoint) => {
    const value = oklchToSrgb(endpoint, initial.c, initial.h).hex;
    return {
      value,
      ratio: contrastRatio(value, backgroundHex),
      target,
      corrected: true,
      passed: false,
      adjustment: Math.abs(endpoint - initial.l),
    };
  });
  endpoints.sort((a, b) => b.ratio - a.ratio);
  return endpoints[0];
}

function bestTextColor(background) {
  const dark = "#080B12";
  const light = "#FFFFFF";
  return contrastRatio(dark, background) >= contrastRatio(light, background) ? dark : light;
}

const TONES = {
  dark: {
    "background.canvas": [0.24, 0.045],
    "surface.base": [0.31, 0.12],
    "surface.raised": [0.39, 0.22],
    "surface.sunken": [0.22, 0.075],
    "surface.overlay": [0.35, 0.18],
    "text.primary": [0.72, 0.985],
    "text.secondary": [0.65, 0.87],
    "text.muted": [0.58, 0.77],
    "icon.primary": [0.73, 0.94],
    "icon.secondary": [0.67, 0.86],
    "icon.muted": [0.61, 0.78],
    "border.subtle": [0.37, 0.29],
    "border.strong": [0.49, 0.43],
    "selection.background": [0.43, 0.31],
    "action.primary": [0.62, 0.68],
    "focus.ring": [0.58, 0.82],
  },
  light: {
    "background.canvas": [0.76, 0.985],
    "surface.base": [0.72, 0.945],
    "surface.raised": [0.81, 0.975],
    "surface.sunken": [0.67, 0.89],
    "surface.overlay": [0.75, 0.955],
    "text.primary": [0.31, 0.055],
    "text.secondary": [0.41, 0.17],
    "text.muted": [0.48, 0.30],
    "icon.primary": [0.53, 0.40],
    "icon.secondary": [0.57, 0.44],
    "icon.muted": [0.61, 0.49],
    "border.subtle": [0.82, 0.68],
    "border.strong": [0.70, 0.50],
    "selection.background": [0.68, 0.84],
    "action.primary": [0.56, 0.49],
    "focus.ring": [0.60, 0.43],
  },
};

const ROLE_SPECS = [
  { id: "background.canvas", label: "Canvas background", group: "Background", tone: "background.canvas", note: "Contrast establishes the canvas shade; Chroma adds seed hue at that same lightness; Neon boosts vividness." },
  { id: "surface.base", label: "Base surface", group: "Surface", tone: "surface.base", note: "The main working surface uses its own appearance-aware role shade and seed hue." },
  { id: "surface.raised", label: "Raised surface", group: "Surface", tone: "surface.raised", note: "Raised surfaces retain a distinct role shade while following the active seed hue." },
  { id: "surface.sunken", label: "Sunken surface", group: "Surface", tone: "surface.sunken", note: "Sunken surfaces use a lower neutral tone with the same seed relationship." },
  { id: "surface.overlay", label: "Overlay surface", group: "Surface", tone: "surface.overlay", note: "Overlay surfaces are separately derived; they are not copied from the website theme." },
  { id: "text.primary", label: "Primary text", group: "Text", tone: "text.primary", contrastAgainst: "background.canvas", minimum: "text" },
  { id: "text.secondary", label: "Secondary text", group: "Text", tone: "text.secondary", contrastAgainst: "surface.base", minimum: "text" },
  { id: "text.muted", label: "Muted text", group: "Text", tone: "text.muted", contrastAgainst: "surface.base", minimum: "text" },
  { id: "icon.primary", label: "Primary icon", group: "Icon", tone: "icon.primary", contrastAgainst: "surface.base", minimum: "nonText" },
  { id: "icon.secondary", label: "Secondary icon", group: "Icon", tone: "icon.secondary", contrastAgainst: "surface.base", minimum: "nonText" },
  { id: "icon.muted", label: "Muted icon", group: "Icon", tone: "icon.muted", contrastAgainst: "surface.base", minimum: "nonText" },
  { id: "border.subtle", label: "Subtle border", group: "Border", tone: "border.subtle" },
  { id: "border.strong", label: "Strong border", group: "Border", tone: "border.strong", contrastAgainst: "surface.base", minimum: "nonText" },
  { id: "selection.background", label: "Selection background", group: "Selection", tone: "selection.background" },
  { id: "selection.foreground", label: "Selection foreground", group: "Selection", tone: "text.primary", contrastAgainst: "selection.background", minimum: "text" },
  { id: "action.primary", label: "Primary action", group: "Action", tone: "action.primary" },
  { id: "focus.ring", label: "Focus ring", group: "Focus", tone: "focus.ring", contrastAgainst: "background.canvas", minimum: "nonText" },
];

const STATUS_HUES = [
  { id: "status.success", label: "Success", hue: 145, tone: [0.67, 0.72] },
  { id: "status.warning", label: "Warning", hue: 82, tone: [0.73, 0.69] },
  { id: "status.danger", label: "Danger", hue: 25, tone: [0.66, 0.63] },
  { id: "status.info", label: "Information", hue: 240, tone: [0.68, 0.70] },
];

function getTone(toneKey, appearance, contrast) {
  const [fromGrey, endpoint] = TONES[appearance][toneKey];
  return lerp(fromGrey, endpoint, contrast / 100);
}

const CHROMA_TARGET_FRACTION = 0.78;
const MAX_NEON_LIGHTNESS_LIFT = 0.06;
const MAX_NEON_CHROMA_REFERENCE = 0.22;

/**
 * Maximum usable OKLCH chroma for one hue/lightness pair in the sRGB output
 * gamut. Chroma and Neon operate against this per-role limit, not a fixed
 * seed-chroma multiplier.
 */
function maxChromaAt(lightness, hue) {
  return oklchToSrgb(lightness, 0.5, hue).actualChroma;
}

function makeVariant({
  source,
  lightness,
  chromaStrength,
  against = null,
  minimum = null,
  contrastTarget = 4.5,
  neonStrength = 0,
}) {
  const seedLch = rgbToOklch(source.seed.value);

  // Contrast has already established this role's neutral/base lightness.
  // Chroma interpolates from that exact grey shade toward a seed-hued color
  // with a deliberately reserved amount of sRGB chroma headroom for Neon.
  const maxBaseChroma = maxChromaAt(lightness, seedLch.h);
  const normalSaturationTarget = maxBaseChroma * CHROMA_TARGET_FRACTION;
  const chromaInputWeight = clamp((chromaStrength / 100) * source.chromaScale);
  const requestedChroma = normalSaturationTarget * chromaInputWeight;
  // Weight Neon by the actual perceptual chroma magnitude, not merely by the
  // slider position. Roles/hues that produce more absolute chroma get a
  // stronger luminosity lift and a stronger push into the remaining gamut.
  const chromaticWeight = clamp(requestedChroma / MAX_NEON_CHROMA_REFERENCE);

  // Neon uses the remaining in-gamut chroma headroom. Its lightness lift is
  // weighted by the amount of chroma already present, so neutral roles do not
  // brighten just because the Neon control is enabled.
  const neon = clamp(neonStrength / 100);
  const neonLightnessLift = MAX_NEON_LIGHTNESS_LIFT * neon * chromaticWeight;
  const finalLightness = clamp(lightness + neonLightnessLift);
  const maxFinalChroma = maxChromaAt(finalLightness, seedLch.h);
  const startingChroma = Math.min(requestedChroma, maxFinalChroma);
  const neonChroma = lerp(
    startingChroma,
    maxFinalChroma,
    neon * chromaticWeight,
  );
  const generated = oklchToSrgb(finalLightness, neonChroma, seedLch.h);

  let result = {
    value: generated.hex,
    ratio: null,
    target: null,
    corrected: false,
    passed: true,
  };

  // This is a final accessibility guard, not the Contrast control's tonal
  // generation stage. It only moves lightness when the final pairing fails.
  if (against && minimum) {
    const target = minimum === "text" ? contrastTarget : 3;
    const correction = correctContrast(generated.hex, against, target);
    result = { ...correction };
  }

  const actual = rgbToOklch(result.value);
  return {
    value: result.value,
    source: source.label,
    sourceHue: round(seedLch.h, 2),
    requestedChroma: round(requestedChroma, 4),
    neonChroma: round(neonChroma, 4),
    maxChroma: round(maxFinalChroma, 4),
    chromaticWeight: round(chromaticWeight, 4),
    neonLightnessLift: round(neonLightnessLift, 4),
    oklch: { l: round(actual.l, 4), c: round(actual.c, 4), h: round(actual.h, 2) },
    contrast: result.ratio === null ? null : {
      ratio: round(result.ratio, 2),
      target: round(result.target, 2),
      against,
      corrected: result.corrected,
      passed: result.passed,
    },
    gamutMapped: generated.gamutMapped,
    formula: `Role base shade → Contrast tone → Chroma interpolation (neutral to seed hue) → Neon chroma expansion + chroma-weighted lightness lift.`,
  };
}

export function calculateColorPalette({
  layerId,
  layerName,
  appearance = "dark",
  sourceInputs = [],
  variantSources = [],
  chroma = 55,
  contrast = 55,
  neon = 0,
} = {}) {
  if (typeof layerId !== "string" || !layerId.trim()) {
    throw new TypeError("A Color layer must provide a stable layerId.");
  }
  if (!Array.isArray(sourceInputs) || sourceInputs.length < 1) {
    throw new TypeError("A Color layer must provide at least one source seed.");
  }
  if (!Array.isArray(variantSources) || variantSources.length !== 2) {
    throw new TypeError("A Color layer must define exactly two semantic-role variants.");
  }

  const colorAppearance = appearance === "light" ? "light" : "dark";
  const chromaStrength = Math.round(clamp(Number(chroma), 0, 100));
  const contrastStrength = Math.round(clamp(Number(contrast), 0, 100));
  const neonStrength = Math.round(clamp(Number(neon), 0, 100));

  const normalizedInputs = sourceInputs.map((input) => ({
    id: input.id,
    label: input.label,
    normalized: normalizeSeed(input.value),
  }));
  const seedById = new Map(normalizedInputs.map((input) => [input.id, input.normalized]));
  const sources = variantSources.map((variant) => {
    const seed = seedById.get(variant.seedId);
    if (!seed) throw new TypeError(`Variant source references unknown seed "${variant.seedId}".`);
    return {
      label: variant.label,
      seed,
      chromaScale: clamp(Number(variant.chromaScale ?? 1)),
    };
  });

  const tone = (key) => getTone(key, colorAppearance, contrastStrength);
  const roles = {};
  const baseColors = {};

  // Every layer publishes the same two-variant semantic role contract.
  for (const spec of ROLE_SPECS) {
    const against = spec.contrastAgainst
      ? (roles[spec.contrastAgainst]?.variants ?? null)
      : null;
    const variants = sources.map((source, index) => makeVariant({
      source,
      lightness: tone(spec.tone),
      chromaStrength,
      contrastTarget: 4.5 + (contrastStrength / 100) * 2.5,
      neonStrength,
      against: against?.[index]?.value ?? null,
      minimum: spec.minimum,
    }));

    roles[spec.id] = {
      id: spec.id,
      label: spec.label,
      group: spec.group,
      formula: spec.note ?? variants[0].formula,
      variants,
    };
    baseColors[spec.id] = variants.map((variant) => variant.value);
  }

  // Status semantics retain their own stable hues, independent of accent seeds.
  for (const status of STATUS_HUES) {
    const statusTone = lerp(
      status.tone[colorAppearance === "dark" ? 0 : 1],
      colorAppearance === "dark" ? 0.94 : 0.12,
      contrastStrength / 100,
    );
    const statusSources = sources.map((source, index) => ({
      ...source,
      seed: {
        ...source.seed,
        value: oklchToSrgb(statusTone, 0, status.hue).hex,
        oklch: { h: status.hue },
      },
      chromaScale: index === 0 ? 1 : 0.64,
    }));
    const variants = statusSources.map((source, index) => {
      const neutralizedSeed = {
        ...source.seed,
        value: oklchToSrgb(0.5, 0.14, status.hue).hex,
      };
      return makeVariant({
        source: { ...source, seed: neutralizedSeed },
        lightness: statusTone,
        chromaStrength: 100,
        against: baseColors["surface.base"][index],
        minimum: "nonText",
        contrastTarget: 4.5 + (contrastStrength / 100) * 2.5,
        neonStrength,
      });
    });
    roles[status.id] = {
      id: status.id,
      label: status.label,
      group: "Status",
      formula: `Stable status hue (${status.hue}°), independently calculated from accent seed inputs.`,
      variants,
    };
  }

  const contrastTarget = 4.5 + (contrastStrength / 100) * 2.5;
  const roleList = Object.values(roles).map((role) => ({
    ...role,
    variants: role.variants.map((variant) => ({
      ...variant,
      contrast: variant.contrast ? {
        ...variant.contrast,
        target: round(variant.contrast.target, 2),
      } : null,
    })),
  }));

  const firstSeed = normalizedInputs[0].normalized;
  const secondSeed = normalizedInputs[1]?.normalized ?? null;

  return {
    metadata: {
      layer: layerName ?? layerId,
      layerId,
      layerVersion: "0.2.0-preview",
      canonical: false,
      colorSpace: "OKLab / OKLCH",
      outputSpace: "sRGB",
      gamutMapping: "Preserve OKLCH hue; reduce chroma to the sRGB boundary at the resolved role lightness.",
      contrastModel: "WCAG relative luminance and contrast ratio; final correction only when a required pairing fails.",
      pipeline: "Role base shade → Contrast → Chroma → Neon → final accessibility correction.",
      chromaModel: `Interpolate neutral role-base shade toward a seed-hued color at ${Math.round(CHROMA_TARGET_FRACTION * 100)}% of the role's available sRGB chroma, retaining headroom for Neon.`,
      neonModel: "Expand chroma toward the role's available sRGB gamut and lift OKLCH lightness in proportion to the chroma already present.",
      variantModel: variantSources.map((source) => source.label).join(" / "),
    },
    inputs: {
      layerId,
      appearance: colorAppearance,
      chromaStrength,
      contrastStrength,
      neonStrength,
      contrastTarget: round(contrastTarget, 2),
      seed: normalizedInputs.length === 1 ? firstSeed : null,
      seedA: firstSeed,
      seedB: secondSeed,
      sourceSeeds: normalizedInputs.map((input) => ({
        id: input.id,
        label: input.label,
        ...input.normalized,
      })),
    },
    roles,
    roleList,
  };
}

export const colorLayerInternals = {
  normalizeSeed,
  rgbToOklch,
  oklchToSrgb,
  relativeLuminance,
  maxChromaAt,
};
