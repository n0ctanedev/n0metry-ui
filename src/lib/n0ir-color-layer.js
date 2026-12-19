/**
 * N0ir Color Layer — single-seed chroma-black palette generation.
 *
 * N0ir is an independent Color layer. It accepts one saturated seed and
 * derives both semantic variants from that hue at two tint strengths.
 */
import { calculateColorPalette } from "./color-layer-calculation.js";

export const n0irColorLayer = Object.freeze({
  id: "n0ir",
  name: "N0ir",
  version: "0.2.0-preview",
  seedCount: 1,
  variantModel: "One seed hue produces two tint strengths.",
});

export function calculateN0irColorLayer({
  appearance = "dark",
  seed = "#00E5FF",
  chroma = 55,
  contrast = 55,
  neon = 0,
} = {}) {
  return calculateColorPalette({
    layerId: n0irColorLayer.id,
    layerName: n0irColorLayer.name,
    appearance,
    sourceInputs: [
      { id: "seed", label: "Seed", value: seed },
    ],
    variantSources: [
      { label: "Tint 01", seedId: "seed", chromaScale: 1 },
      { label: "Tint 02", seedId: "seed", chromaScale: 0.56 },
    ],
    chroma,
    contrast,
    neon,
  });
}
