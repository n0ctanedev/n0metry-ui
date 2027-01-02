import {
  normalizeHex,
  rgbToOklch,
  contrastRatio,
} from "./color-math.js";

const clamp = (value, min = 0, max = 1) => Math.min(max, Math.max(min, value));
const round = (value, digits = 4) => Number(value.toFixed(digits));

/*
 * Appearance modes have independent, intentional role maps. Contrast expands
 * each role away from the OKLCH lightness midpoint; it never changes WCAG targets.
 * Role values are normalized to 0..1 in canonical OKLCH lightness.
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
    "icon.primary": 0.500,
    "icon.secondary": 0.455,
    "icon.muted": 0.410,
    "border.subtle": 0.845,
    "border.strong": 0.705,
    "selection.background": 0.855,
    "selection.foreground": 0.205,
    "action.primary": 0.607,
    "focus.ring": 0.565,
    "status.success": 0.535,
    "status.warning": 0.585,
    "status.danger": 0.555,
    "status.info": 0.535,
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
    "icon.primary": 0.585,
    "icon.secondary": 0.535,
    "icon.muted": 0.485,
    "border.subtle": 0.335,
    "border.strong": 0.450,
    "selection.background": 0.350,
    "selection.foreground": 0.915,
    "action.primary": 0.607,
    "focus.ring": 0.585,
    "status.success": 0.625,
    "status.warning": 0.665,
    "status.danger": 0.585,
    "status.info": 0.625,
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
  { id: "icon.primary", label: "Primary icon", group: "Icon", chroma: 0.82, contrastInfluence: 0.12, against: "surface.base", minimum: "nonText" },
  { id: "icon.secondary", label: "Secondary icon", group: "Icon", chroma: 0.68, contrastInfluence: 0.12, against: "surface.base", minimum: "nonText" },
  { id: "icon.muted", label: "Muted icon", group: "Icon", chroma: 0.54, contrastInfluence: 0.10, against: "surface.base", minimum: "nonText" },
  { id: "border.subtle", label: "Subtle border", group: "Border", chroma: 0.20, contrastInfluence: 0.10 },
  { id: "border.strong", label: "Strong border", group: "Border", chroma: 0.42, contrastInfluence: 0.22, against: "surface.base", minimum: "nonText" },
  { id: "selection.background", label: "Selection background", group: "Selection", chroma: 0.60, contrastInfluence: 0.18 },
  { id: "selection.foreground", label: "Selection foreground", group: "Selection", chroma: 0.035, against: "selection.background", minimum: "text" },
  { id: "action.primary", label: "Primary action", group: "Action", chroma: 1.00, contrastInfluence: 0.08 },
  { id: "focus.ring", label: "Focus ring", group: "Focus", chroma: 0.92, contrastInfluence: 0.10, against: "background.canvas", minimum: "nonText" },
  { id: "status.success", label: "Success", group: "Status", hue: 145, chroma: 0.82, contrastInfluence: 0.10, against: "surface.base", minimum: "nonText" },
  { id: "status.warning", label: "Warning", group: "Status", hue: 84, chroma: 0.82, contrastInfluence: 0.10, against: "surface.base", minimum: "nonText" },
  { id: "status.danger", label: "Danger", group: "Status", hue: 25, chroma: 0.86, contrastInfluence: 0.10, against: "surface.base", minimum: "nonText" },
  { id: "status.info", label: "Information", group: "Status", hue: 245, chroma: 0.82, contrastInfluence: 0.10, against: "surface.base", minimum: "nonText" },
];

function contrastTone(baseTone, strength, influence = 1) {
  // Contrast shapes the neutral tonal hierarchy. Chromatic identity roles
  // use a smaller influence so a saturated accent does not turn pastel merely
  // because the global neutral/surface contrast preference is high.
  const expansion = clamp(strength / 100) * 0.42 * clamp(influence);
  const endpointDistance = 1 - expansion;
  return baseTone >= 0.5
    ? 1 - ((1 - baseTone) * endpointDistance)
    : baseTone * endpointDistance;
}

function makeTint(generator, args, initialTone, againstHex, minimum) {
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
    neonProgress: round(generated.neonProgress ?? 0, 4),
    neonBaseProgress: round(generated.neonBaseProgress ?? generated.neonProgress ?? 0, 4),
    neonOverdrive: round(generated.neonOverdrive ?? 0, 4),
    neonBaseLightnessLift: round(generated.neonBaseLightnessLift ?? generated.neonLightnessLift ?? 0, 4),
    neonOverdriveLightnessLift: round(generated.neonOverdriveLightnessLift ?? 0, 4),
    toneAfterContrast: round(args.tone, 4),
    contrastInfluence: round(args.contrastInfluence ?? 1, 3),
    finalTone: round(generated.finalTone ?? args.tone, 4),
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
  chroma = 100,
  contrast = 100,
  neon = 100,
  generator,
}) {
  if (typeof generator !== "function") throw new TypeError("A Color layer must provide its own generator.");
  const seedHex = normalizeHex(seed);
  const mode = appearance === "light" ? "light" : "dark";
  const chromaStrength = clamp(Number(chroma), 0, 100);
  const contrastStrength = clamp(Number(contrast), 0, 100);
  const neonStrength = clamp(Number(neon), 0, 300);
  // The seed hue must be measured in the same coordinate system used by the
  // generator. HSL hue degrees are not interchangeable with OKLCH hue degrees.
  const baseHue = rgbToOklch(seedHex).h;
  const roles = {};

  for (const spec of ROLE_SPECS) {
    const hue = spec.hue ?? baseHue;
    const tone = contrastTone(
      ROLE_TONES[mode][spec.id] ?? 0.5,
      contrastStrength,
      spec.contrastInfluence ?? 1,
    );
    const tintScales = { tint1: 1, tint2: 0.62 };
    const tints = Object.fromEntries(Object.entries(tintScales).map(([tintName, tintScale]) => {
      const effectiveChroma = chromaStrength * spec.chroma * tintScale;
      const sourceLabel = spec.hue === undefined ? "Seed hue" : "Semantic status hue";
      const formula = layerName + ": resolve role tone → role-weighted Contrast → tint-specific Chroma target → Neon baseline (0–100) → Neon overdrive (100–300) → sRGB gamut mapping.";
      const args = {
        hue,
        tone,
        chromaStrength: effectiveChroma,
        neonStrength,
        sourceLabel,
        formula,
        model: colorSpace,
        againstRole: spec.against ?? null,
        contrastInfluence: spec.contrastInfluence ?? 1,
      };
      const generatorForTone = ({ tone: nextTone }) => generator({ ...args, tone: nextTone });
      const againstHex = spec.against ? roles[spec.against]?.[tintName]?.value ?? null : null;
      return [tintName, makeTint(generatorForTone, args, tone, againstHex, spec.minimum)];
    }));

    roles[spec.id] = {
      id: spec.id,
      label: spec.label,
      group: spec.group,
      formula: layerName + " uses " + colorSpace + " for this semantic role. " + (spec.hue === undefined
        ? "Its hue comes from the single source seed."
        : "Its hue is a stable semantic status hue."),
      tint1: tints.tint1,
      tint2: tints.tint2,
    };
  }

  const roleList = Object.values(roles);
  const correctionFailures = roleList.flatMap((role) => [role.tint1, role.tint2]
    .filter((tint) => tint.contrast && !tint.contrast.passed)
    .map((tint) => role.id + " " + tint.source));

  return {
    metadata: {
      layer: layerName,
      layerId,
      layerVersion: "1.0.0",
      canonical: true,
      description,
      colorSpace,
      outputSpace: "sRGB",
      gamutMapping: gamutModel,
      contrastModel: "WCAG 2.2 relative-luminance ratio; 4.5:1 text and 3:1 meaningful non-text. Targets do not move with Contrast.",
      pipeline: "sRGB seed → OKLCH hue resolution → appearance/role base tone → role-weighted Contrast → Chroma normal target → Neon saturation headroom + small lightness lift → hue-preserving sRGB gamut mapping → accessibility guard.",
      chromaModel: "Normal Chroma target is 78% of the role's effective in-gamut chroma allowance. N0ir's provider-specific tint1/tint2 scales determine its two outputs; other providers own their tint relationship.",
      neonModel: "Neon 100 is the existing canonical baseline and preserves its exact output. Values 0–100 scale that baseline. Values 100–300 add a nonlinear chromatic overdrive that progressively fills remaining role-specific sRGB chroma headroom and adds up to another 0.024 OKLCH L of chroma-weighted lightness (0.036 total maximum coefficient). Neutral roles receive no boost. No glow or bloom.",
      tintModel: "The Color provider supplies tint1 and tint2 for every semantic role. Their relationship is provider-defined; N0ir currently uses its existing first/second calculation scales.",
      accessibility: {
        textTarget: 4.5,
        nonTextTarget: 3,
        failedPairings: correctionFailures,
      },
      seedHueModel: "The source hue is calculated from the seed's OKLCH conversion; HSL hue angles are never reused as OKLCH angles.",
      contrastModelDetails: "Contrast influence is role-specific. Neutral surfaces and text use the full tonal response; chromatic identity roles use a smaller response to protect saturation and hue character.",
    },
    inputs: {
      layerId,
      appearance: mode,
      seed: { value: seedHex, hue: round(baseHue, 2) },
      chromaStrength: round(chromaStrength, 1),
      contrastStrength: round(contrastStrength, 1),
      neonStrength: round(neonStrength, 1),
      neonBaseline: 100,
      neonMaximum: 300,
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
