import {
  normalizeHex,
  seedHue,
  rgbToOklch,
  contrastRatio,
} from "./color-math.js";

const clamp = (value, min = 0, max = 1) => Math.min(max, Math.max(min, value));
const lerp = (a, b, t) => a + (b - a) * t;
const round = (value, digits = 4) => Number(value.toFixed(digits));

/*
 * Appearance modes have independent, intentional role maps. Contrast expands
 * each role away from the perceptual midpoint; it never changes WCAG targets.
 * Values are normalized to 0..1 in the selected algorithm's tone coordinate.
 */
const ROLE_TONES = {
  light: {
    "background.canvas": 0.965,
    "surface.base": 0.945,
    "surface.raised": 0.985,
    "surface.sunken": 0.910,
    "surface.overlay": 0.970,
    "text.primary": 0.205,
    "text.secondary": 0.355,
    "text.muted": 0.475,
    "icon.primary": 0.405,
    "icon.secondary": 0.490,
    "icon.muted": 0.570,
    "border.subtle": 0.845,
    "border.strong": 0.705,
    "selection.background": 0.855,
    "selection.foreground": 0.205,
    "action.primary": 0.475,
    "focus.ring": 0.445,
  },
  dark: {
    "background.canvas": 0.145,
    "surface.base": 0.190,
    "surface.raised": 0.245,
    "surface.sunken": 0.115,
    "surface.overlay": 0.220,
    "text.primary": 0.925,
    "text.secondary": 0.790,
    "text.muted": 0.685,
    "icon.primary": 0.790,
    "icon.secondary": 0.705,
    "icon.muted": 0.625,
    "border.subtle": 0.335,
    "border.strong": 0.450,
    "selection.background": 0.350,
    "selection.foreground": 0.915,
    "action.primary": 0.715,
    "focus.ring": 0.735,
  },
};

const ROLE_SPECS = [
  { id: "background.canvas", label: "Canvas background", group: "Background", chroma: 0.055 },
  { id: "surface.base", label: "Base surface", group: "Surface", chroma: 0.075 },
  { id: "surface.raised", label: "Raised surface", group: "Surface", chroma: 0.090 },
  { id: "surface.sunken", label: "Sunken surface", group: "Surface", chroma: 0.110 },
  { id: "surface.overlay", label: "Overlay surface", group: "Surface", chroma: 0.105 },
  { id: "text.primary", label: "Primary text", group: "Text", chroma: 0.035, against: "background.canvas", minimum: "text" },
  { id: "text.secondary", label: "Secondary text", group: "Text", chroma: 0.055, against: "surface.base", minimum: "text" },
  { id: "text.muted", label: "Muted text", group: "Text", chroma: 0.075, against: "surface.base", minimum: "text" },
  { id: "icon.primary", label: "Primary icon", group: "Icon", chroma: 0.62, against: "surface.base", minimum: "nonText" },
  { id: "icon.secondary", label: "Secondary icon", group: "Icon", chroma: 0.52, against: "surface.base", minimum: "nonText" },
  { id: "icon.muted", label: "Muted icon", group: "Icon", chroma: 0.40, against: "surface.base", minimum: "nonText" },
  { id: "border.subtle", label: "Subtle border", group: "Border", chroma: 0.20 },
  { id: "border.strong", label: "Strong border", group: "Border", chroma: 0.32, against: "surface.base", minimum: "nonText" },
  { id: "selection.background", label: "Selection background", group: "Selection", chroma: 0.42 },
  { id: "selection.foreground", label: "Selection foreground", group: "Selection", chroma: 0.035, against: "selection.background", minimum: "text" },
  { id: "action.primary", label: "Primary action", group: "Action", chroma: 0.92 },
  { id: "focus.ring", label: "Focus ring", group: "Focus", chroma: 0.88, against: "background.canvas", minimum: "nonText" },
  { id: "status.success", label: "Success", group: "Status", hue: 145, chroma: 0.75, against: "surface.base", minimum: "nonText" },
  { id: "status.warning", label: "Warning", group: "Status", hue: 84, chroma: 0.75, against: "surface.base", minimum: "nonText" },
  { id: "status.danger", label: "Danger", group: "Status", hue: 25, chroma: 0.78, against: "surface.base", minimum: "nonText" },
  { id: "status.info", label: "Information", group: "Status", hue: 245, chroma: 0.75, against: "surface.base", minimum: "nonText" },
];

function contrastTone(baseTone, strength) {
  // Move each role proportionally toward its own perceptual endpoint instead
  // of multiplying distance around 0.5 (which clips light surfaces together).
  // This preserves the role ordering and usable separation at slider extremes.
  const endpointDistance = 1 - (clamp(strength / 100) * 0.42);
  return baseTone >= 0.5
    ? 1 - ((1 - baseTone) * endpointDistance)
    : baseTone * endpointDistance;
}

function makeVariant(generator, args, initialTone, againstHex, minimum) {
  let generated = generator({ ...args, tone: initialTone });
  let ratio = againstHex ? contrastRatio(generated.hex, againstHex) : null;
  let corrected = false;
  let passed = true;
  let adjustment = 0;

  if (againstHex && minimum) {
    const target = minimum === "text" ? 4.5 : 3;
    if (ratio < target) {
      const candidates = [];
      for (const endpoint of [0, 1]) {
        const extreme = generator({ ...args, tone: endpoint });
        if (contrastRatio(extreme.hex, againstHex) < target) continue;
        let bestTone = endpoint === 0 ? 0 : 1;
        let low = Math.min(endpoint, initialTone);
        let high = Math.max(endpoint, initialTone);
        for (let i = 0; i < 30; i += 1) {
          const mid = (low + high) / 2;
          const trial = generator({ ...args, tone: mid });
          const meets = contrastRatio(trial.hex, againstHex) >= target;
          if (endpoint === 0) {
            if (meets) { low = mid; bestTone = mid; }
            else high = mid;
          } else {
            if (meets) { high = mid; bestTone = mid; }
            else low = mid;
          }
        }
        const candidate = generator({ ...args, tone: bestTone });
        candidates.push({
          tone: bestTone,
          generated: candidate,
          ratio: contrastRatio(candidate.hex, againstHex),
          adjustment: Math.abs(bestTone - initialTone),
        });
      }

      if (candidates.length) {
        candidates.sort((a, b) => a.adjustment - b.adjustment);
        generated = candidates[0].generated;
        ratio = candidates[0].ratio;
        adjustment = candidates[0].adjustment;
        corrected = true;
      } else {
        const extremes = [0, 1].map((tone) => {
          const candidate = generator({ ...args, tone });
          return { generated: candidate, ratio: contrastRatio(candidate.hex, againstHex), tone };
        }).sort((a, b) => b.ratio - a.ratio);
        generated = extremes[0].generated;
        ratio = extremes[0].ratio;
        adjustment = Math.abs(extremes[0].tone - initialTone);
        corrected = true;
        passed = ratio >= target;
      }
    }
    passed = ratio >= target;
  }

  const oklch = rgbToOklch(generated.hex);
  return {
    value: generated.hex,
    source: args.sourceLabel,
    sourceHue: round(args.hue, 2),
    oklch: { l: round(oklch.l, 4), c: round(oklch.c, 4), h: round(oklch.h, 2) },
    requestedChroma: round(generated.requestedChroma ?? 0, 4),
    neonChroma: round(generated.neonChroma ?? generated.actualChroma ?? 0, 4),
    maxChroma: round(generated.maxChroma ?? 0, 4),
    chromaticWeight: round(generated.chromaticWeight ?? 0, 4),
    neonLightnessLift: round(generated.neonLightnessLift ?? 0, 4),
    gamutMapped: Boolean(generated.gamutMapped),
    contrast: againstHex ? {
      ratio: round(ratio, 2),
      target: minimum === "text" ? 4.5 : 3,
      against: args.againstRole,
      corrected,
      adjustment: round(adjustment, 4),
      passed,
    } : null,
    formula: args.formula,
    model: args.model,
  };
}

export function buildColorLayer({
  layerId,
  layerName,
  description,
  colorSpace,
  gamutModel,
  seed,
  appearance = "dark",
  chroma = 55,
  contrast = 50,
  neon = 35,
  generator,
}) {
  if (typeof generator !== "function") throw new TypeError("A Color layer must provide its own generator.");
  const seedHex = normalizeHex(seed);
  const mode = appearance === "light" ? "light" : "dark";
  const chromaStrength = clamp(Number(chroma), 0, 100);
  const contrastStrength = clamp(Number(contrast), 0, 100);
  const neonStrength = clamp(Number(neon), 0, 100);
  const baseHue = seedHue(seedHex);
  const roles = {};
  const roleInputs = {};

  for (const spec of ROLE_SPECS) {
    const hue = spec.hue ?? baseHue;
    const tone = contrastTone(ROLE_TONES[mode][spec.id] ?? (mode === "light" ? 0.5 : 0.5), contrastStrength);
    const variants = [1, 0.62].map((variantScale, index) => {
      const effectiveChroma = chromaStrength * spec.chroma * variantScale * 100;
      const sourceLabel = spec.hue === undefined ? "Seed hue" : "Semantic status hue";
      const formula = layerName + ": Contrast sets role tone, Chroma introduces seed colour, Neon increases colourfulness and a chroma-weighted lightness lift.";
      const args = {
        hue,
        tone,
        chromaStrength: effectiveChroma,
        neonStrength,
        sourceLabel,
        formula,
        model: colorSpace,
        againstRole: spec.against ?? null,
      };
      const generatorForTone = ({ tone: nextTone }) => generator({ ...args, tone: nextTone });
      const againstHex = spec.against ? roles[spec.against]?.variants[index]?.value ?? null : null;
      return makeVariant(generatorForTone, args, tone, againstHex, spec.minimum);
    });

    roles[spec.id] = {
      id: spec.id,
      label: spec.label,
      group: spec.group,
      formula: layerName + " uses " + colorSpace + " for this semantic role. " + (spec.hue === undefined
        ? "Its hue comes from the single source seed."
        : "Its hue is a stable semantic status hue."),
      variants,
    };
    roleInputs[spec.id] = variants.map((variant) => variant.value);
  }

  const roleList = Object.values(roles);
  const correctionFailures = roleList.flatMap((role) => role.variants
    .filter((variant) => variant.contrast && !variant.contrast.passed)
    .map((variant) => role.id + " " + variant.source));

  return {
    metadata: {
      layer: layerName,
      layerId,
      layerVersion: "1.0.0-experiment",
      canonical: false,
      description,
      colorSpace,
      outputSpace: "sRGB",
      gamutMapping: gamutModel,
      contrastModel: "WCAG 2.2 relative-luminance ratio; 4.5:1 text and 3:1 meaningful non-text. Targets do not move with Contrast.",
      pipeline: "Appearance-specific role tone → Contrast tone expansion → Chroma interpolation → Neon vibrance and chroma-weighted luminosity → accessibility guard.",
      chromaModel: "Role-weighted interpolation from the neutral role shade to the layer's normal in-gamut chroma target.",
      neonModel: "Move chroma toward the per-hue/per-tone sRGB boundary and raise tone in proportion to existing chroma. No glow or bloom.",
      variantModel: "One source seed generates an expressive variant and a restrained variant for every semantic role.",
      accessibility: {
        textTarget: 4.5,
        nonTextTarget: 3,
        failedPairings: correctionFailures,
      },
    },
    inputs: {
      layerId,
      appearance: mode,
      seed: { value: seedHex, hue: round(baseHue, 2) },
      chromaStrength: round(chromaStrength, 1),
      contrastStrength: round(contrastStrength, 1),
      neonStrength: round(neonStrength, 1),
      contrastTarget: 4.5,
    },
    roles,
    roleList,
  };
}

export const colorLayerCoreInternals = {
  ROLE_TONES,
  ROLE_SPECS,
  contrastTone,
  contrastRatio,
};
