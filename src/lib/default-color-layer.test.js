import test from "node:test";
import assert from "node:assert/strict";

import { calculateN0irColorLayer } from "./n0ir-color-layer.js";
import { calculatePrismColorLayer } from "./prism-color-layer.js";
import { colorLayerInternals } from "./color-layer-calculation.js";

const seedA = "#00E5FF";
const seedB = "#F25CFF";

test("seed inputs resolve to HSL 100% saturation and 50% lightness", () => {
  const seed = colorLayerInternals.normalizeSeed("#43A8B2");
  assert.equal(seed.hsl.s, 100);
  assert.equal(seed.hsl.l, 50);
  assert.match(seed.value, /^#[0-9A-F]{6}$/);
});

test("N0ir is an independent one-seed layer with two tint variants", () => {
  const result = calculateN0irColorLayer({
    seed: seedA,
    chroma: 70,
    contrast: 45,
  });
  const background = result.roles["background.canvas"];
  assert.equal(result.metadata.layerId, "n0ir");
  assert.equal(result.inputs.seed.value, colorLayerInternals.normalizeSeed(seedA).value);
  assert.equal(result.inputs.seedB, null);
  assert.equal(background.variants.length, 2);
  assert.deepEqual(background.variants.map((variant) => variant.source), ["Tint 01", "Tint 02"]);
  assert.ok(background.variants[0].requestedChroma > background.variants[1].requestedChroma);
  assert.ok(background.variants[0].oklch.c > background.variants[1].oklch.c);
});

test("Prism is an independent two-seed layer mapping one seed to each variant", () => {
  const result = calculatePrismColorLayer({
    seedA,
    seedB,
    chroma: 70,
    contrast: 45,
  });
  const base = result.roles["surface.base"];
  assert.equal(result.metadata.layerId, "prism");
  assert.equal(result.inputs.seed, null);
  assert.deepEqual(base.variants.map((variant) => variant.source), ["Seed A", "Seed B"]);
  assert.ok(Math.abs(base.variants[0].oklch.h - colorLayerInternals.normalizeSeed(seedA).oklch.h) < 3);
  assert.ok(Math.abs(base.variants[1].oklch.h - colorLayerInternals.normalizeSeed(seedB).oklch.h) < 3);
});

test("Chroma interpolates from a neutral role shade toward its seed hue", () => {
  const neutral = calculateN0irColorLayer({ seed: seedA, chroma: 0, contrast: 50, neon: 0 });
  const middle = calculateN0irColorLayer({ seed: seedA, chroma: 50, contrast: 50, neon: 0 });
  const full = calculateN0irColorLayer({ seed: seedA, chroma: 100, contrast: 50, neon: 0 });
  const role = "surface.base";
  assert.ok(neutral.roles[role].variants[0].oklch.c < 0.005);
  assert.ok(middle.roles[role].variants[0].oklch.c > neutral.roles[role].variants[0].oklch.c);
  assert.ok(full.roles[role].variants[0].oklch.c > middle.roles[role].variants[0].oklch.c);
});

test("Contrast changes the role-base tonal ramp and its text target", () => {
  const low = calculateN0irColorLayer({ seed: seedA, chroma: 0, contrast: 0 });
  const high = calculateN0irColorLayer({ seed: seedA, chroma: 0, contrast: 100 });
  assert.notEqual(low.roles["background.canvas"].variants[0].value, high.roles["background.canvas"].variants[0].value);
  assert.equal(low.inputs.contrastTarget, 4.5);
  assert.equal(high.inputs.contrastTarget, 7);
  assert.notEqual(low.roles["text.primary"].variants[0].value, high.roles["text.primary"].variants[0].value);
});

test("Contrast establishes the role shade before Chroma adds hue", () => {
  const neutral = calculateN0irColorLayer({ seed: seedA, chroma: 0, contrast: 62, neon: 0 });
  const chromatic = calculateN0irColorLayer({ seed: seedA, chroma: 100, contrast: 62, neon: 0 });
  for (const role of ["background.canvas", "surface.base", "action.primary"]) {
    const neutralL = neutral.roles[role].variants[0].oklch.l;
    const chromaticL = chromatic.roles[role].variants[0].oklch.l;
    assert.ok(Math.abs(neutralL - chromaticL) < 0.004, role + " lightness changed during Chroma interpolation");
  }
});

test("each independent layer publishes two valid variants for every semantic role", () => {
  const results = [
    calculateN0irColorLayer({ seed: seedA, chroma: 65, contrast: 60 }),
    calculatePrismColorLayer({ seedA, seedB, chroma: 65, contrast: 60 }),
  ];
  for (const result of results) {
    assert.ok(result.roleList.length >= 18);
    for (const role of result.roleList) {
      assert.equal(role.variants.length, 2, role.id);
      for (const variant of role.variants) {
        assert.match(variant.value, /^#[0-9A-F]{6}$/, role.id);
        assert.ok(variant.oklch.l >= 0 && variant.oklch.l <= 1, role.id);
        assert.ok(variant.oklch.c >= 0, role.id);
      }
    }
  }
});

test("text and non-text roles meet their requested contrast where achievable", () => {
  const result = calculatePrismColorLayer({
    appearance: "dark",
    seedA,
    seedB,
    chroma: 72,
    contrast: 70,
  });
  for (const id of ["text.primary", "text.secondary", "text.muted", "selection.foreground"]) {
    for (const variant of result.roles[id].variants) {
      assert.ok(variant.contrast, id);
      assert.ok(variant.contrast.ratio >= variant.contrast.target - 0.02, id + " " + variant.contrast.ratio);
    }
  }
  for (const id of ["border.strong", "focus.ring", "status.success", "status.warning", "status.danger", "status.info", "icon.primary", "icon.secondary", "icon.muted"]) {
    for (const variant of result.roles[id].variants) {
      assert.ok(variant.contrast, id);
      assert.ok(variant.contrast.ratio >= 2.98, id + " " + variant.contrast.ratio);
    }
  }
});

test("light and dark appearances derive from the same layer inputs", () => {
  const dark = calculatePrismColorLayer({ appearance: "dark", seedA, seedB, contrast: 55 });
  const light = calculatePrismColorLayer({ appearance: "light", seedA, seedB, contrast: 55 });
  assert.equal(dark.inputs.seedA.value, light.inputs.seedA.value);
  assert.equal(dark.inputs.seedB.value, light.inputs.seedB.value);
  assert.notEqual(dark.roles["background.canvas"].variants[0].value, light.roles["background.canvas"].variants[0].value);
});

test("Neon expands chroma beyond Chroma's target and adds chroma-weighted luminosity", () => {
  const restrained = calculatePrismColorLayer({ seedA, seedB, chroma: 100, contrast: 55, neon: 0 });
  const neon = calculatePrismColorLayer({ seedA, seedB, chroma: 100, contrast: 55, neon: 100 });
  for (const id of ["action.primary", "focus.ring", "status.success"]) {
    const a = restrained.roles[id].variants[0];
    const b = neon.roles[id].variants[0];
    assert.ok(b.neonChroma > a.neonChroma, id + " did not gain chroma");
    assert.ok(b.oklch.l > a.oklch.l, id + " did not gain luminosity");
    assert.ok(b.neonLightnessLift > 0, id + " did not record a luminosity lift");
  }
  assert.ok(
    neon.roles["action.primary"].variants[0].neonLightnessLift >
      neon.roles["background.canvas"].variants[0].neonLightnessLift,
    "stronger chromatic roles should receive the stronger Neon lift",
  );
  const neutralWithNeon = calculatePrismColorLayer({ seedA, seedB, chroma: 0, contrast: 55, neon: 100 });
  assert.ok(neutralWithNeon.roles["surface.base"].variants[0].oklch.c < 0.005);
  assert.equal(neutralWithNeon.roles["surface.base"].variants[0].neonLightnessLift, 0);
  assert.equal(neon.inputs.neonStrength, 100);
});

test("light borders remain softer than the previous high-contrast draft ramp", () => {
  const light = calculateN0irColorLayer({ appearance: "light", seed: seedA, chroma: 55, contrast: 55, neon: 0 });
  const base = light.roles["surface.base"].variants[0].oklch.l;
  const subtle = light.roles["border.subtle"].variants[0].oklch.l;
  assert.ok(base - subtle < 0.18, "border separation was " + (base - subtle));
});

test("light-mode icons retain seed-derived color instead of collapsing to black", () => {
  const light = calculatePrismColorLayer({
    appearance: "light",
    seedA: "#FF3B6B",
    seedB: "#B45CFF",
    chroma: 75,
    contrast: 55,
    neon: 65,
  });
  for (const id of ["icon.primary", "icon.secondary", "icon.muted"]) {
    for (const variant of light.roles[id].variants) {
      assert.ok(variant.oklch.c > 0.025, id + " lost its chromatic identity");
      assert.ok(variant.oklch.l > 0.38, id + " collapsed into near-black");
      assert.ok(variant.contrast?.ratio >= 2.98, id + " lost non-text contrast");
      assert.notEqual(variant.value, "#000000");
    }
  }
});
