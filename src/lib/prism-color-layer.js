/**
 * Prism Color Layer — dual-seed chromatic palette generation.
 *
 * Prism is an independent Color layer. It accepts two saturated seeds and
 * maps Seed A and Seed B to the two variants of every semantic role.
 */
import { calculateColorPalette } from "./color-layer-calculation.js";

export const prismColorLayer = Object.freeze({
  id: "prism",
  name: "Prism",
  version: "0.2.0-preview",
  seedCount: 2,
  variantModel: "Seed A and Seed B independently produce the paired variants.",
});

export function calculatePrismColorLayer({
  appearance = "dark",
  seedA = "#00E5FF",
  seedB = "#F25CFF",
  chroma = 55,
  contrast = 55,
  neon = 0,
} = {}) {
  return calculateColorPalette({
    layerId: prismColorLayer.id,
    layerName: prismColorLayer.name,
    appearance,
    sourceInputs: [
      { id: "seedA", label: "Seed A", value: seedA },
      { id: "seedB", label: "Seed B", value: seedB },
    ],
    variantSources: [
      { label: "Seed A", seedId: "seedA", chromaScale: 1 },
      { label: "Seed B", seedId: "seedB", chromaScale: 1 },
    ],
    chroma,
    contrast,
    neon,
  });
}
