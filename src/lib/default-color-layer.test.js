import test from "node:test";
import assert from "node:assert/strict";

import {
  calculateDefaultColorLayer,
  colorLayerInternals,
} from "./default-color-layer.js";

const seedA = "#00E5FF";
const seedB = "#F25CFF";

test("seed inputs resolve to HSL 100% saturation and 50% lightness", () => {
  const seed = colorLayerInternals.normalizeSeed("#43A8B2");
  assert.equal(seed.hsl.s, 100);
  assert.equal(seed.hsl.l, 50);
  assert.equal(seed.value.length, 7);
  assert.match(seed.value, /^#[0-9A-F]{6}$/);
});

test("N0ir returns two tinted variants from the same seed, with a softer second tint", () => {
  const result = calculateDefaultColorLayer({
    mode: "noir",
    seedA,
    chroma: 70,
    contrast: 45,
  });
  const background = result.roles["background.canvas"];
  assert.equal(background.variants.length, 2);
  assert.equal(background.variants[0].source, "Tint 01");
  assert.equal(background.variants[1].source, "Tint 02");
  assert.ok(background.variants[0].requestedChroma > background.variants[1].requestedChroma);
  assert.ok(background.variants[0].oklch.c > background.variants[1].oklch.c);
});

test("Prism variants are independently derived from Seed A and Seed B", () => {
  const result = calculateDefaultColorLayer({
    mode: "prism",
    seedA,
    seedB,
    chroma: 70,
    contrast: 45,
  });
  const base = result.roles["surface.base"];
  assert.deepEqual(base.variants.map((variant) => variant.source), ["Seed A", "Seed B"]);
  assert.ok(Math.abs(base.variants[0].oklch.h - colorLayerInternals.normalizeSeed(seedA).oklch.h) < 3);
  assert.ok(Math.abs(base.variants[1].oklch.h - colorLayerInternals.normalizeSeed(seedB).oklch.h) < 3);
});

test("Chroma strength changes background and surface tint calculations", () => {
  const low = calculateDefaultColorLayer({ mode: "noir", seedA, chroma: 10, contrast: 50 });
  const high = calculateDefaultColorLayer({ mode: "noir", seedA, chroma: 90, contrast: 50 });
  assert.notEqual(low.roles["background.canvas"].variants[0].value, high.roles["background.canvas"].variants[0].value);
  assert.ok(high.roles["surface.base"].variants[0].oklch.c > low.roles["surface.base"].variants[0].oklch.c);
});

test("Contrast strength changes the neutral tonal ramp and WCAG target", () => {
  const low = calculateDefaultColorLayer({ mode: "noir", seedA, chroma: 55, contrast: 0 });
  const high = calculateDefaultColorLayer({ mode: "noir", seedA, chroma: 55, contrast: 100 });
  assert.notEqual(low.roles["background.canvas"].variants[0].value, high.roles["background.canvas"].variants[0].value);
  assert.equal(low.inputs.contrastTarget, 4.5);
  assert.equal(high.inputs.contrastTarget, 7);
  assert.notEqual(low.roles["text.primary"].variants[0].value, high.roles["text.primary"].variants[0].value);
});

test("all semantic roles expose two valid calculated variants", () => {
  for (const mode of ["noir", "prism"]) {
    const result = calculateDefaultColorLayer({ mode, seedA, seedB, chroma: 65, contrast: 60 });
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
  const result = calculateDefaultColorLayer({
    mode: "prism",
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
  for (const id of ["border.strong", "focus.ring", "status.success", "status.warning", "status.danger", "status.info"]) {
    for (const variant of result.roles[id].variants) {
      assert.ok(variant.contrast, id);
      assert.ok(variant.contrast.ratio >= 2.98, id + " " + variant.contrast.ratio);
    }
  }
});

test("light and dark palettes are both calculated from the same input seeds", () => {
  const dark = calculateDefaultColorLayer({ mode: "prism", appearance: "dark", seedA, seedB, contrast: 55 });
  const light = calculateDefaultColorLayer({ mode: "prism", appearance: "light", seedA, seedB, contrast: 55 });
  assert.equal(dark.inputs.seedA.value, light.inputs.seedA.value);
  assert.equal(dark.inputs.seedB.value, light.inputs.seedB.value);
  assert.notEqual(dark.roles["background.canvas"].variants[0].value, light.roles["background.canvas"].variants[0].value);
});


test("Neon boosts chroma and exposure of colored outputs independently", () => {
  const restrained = calculateDefaultColorLayer({ mode: "prism", seedA, seedB, chroma: 70, contrast: 55, neon: 0 });
  const neon = calculateDefaultColorLayer({ mode: "prism", seedA, seedB, chroma: 70, contrast: 55, neon: 100 });
  for (const id of ["action.primary", "focus.ring", "status.success"]) {
    const a = restrained.roles[id].variants[0];
    const b = neon.roles[id].variants[0];
    assert.notEqual(a.value, b.value, id);
    assert.ok(b.oklch.c >= a.oklch.c - 0.005, id);
  }
  assert.equal(neon.inputs.neonStrength, 100);
});

test("light borders remain softer than the previous high-contrast draft ramp", () => {
  const light = calculateDefaultColorLayer({ mode: "noir", appearance: "light", seedA, chroma: 55, contrast: 55, neon: 0 });
  const base = light.roles["surface.base"].variants[0].oklch.l;
  const subtle = light.roles["border.subtle"].variants[0].oklch.l;
  assert.ok(base - subtle < 0.18, "border separation was " + (base - subtle));
});


test("semantic icon roles are seed-derived and expose two variants", () => {
  const result = calculateDefaultColorLayer({ mode: "prism", seedA: "#FF3B6B", seedB: "#B45CFF", chroma: 75, contrast: 55, neon: 65 });
  for (const id of ["icon.primary", "icon.secondary", "icon.muted"]) {
    assert.equal(result.roles[id].variants.length, 2);
    assert.ok(result.roles[id].variants.every((variant) => variant.oklch.c > 0.01));
  }
  assert.notEqual(result.roles["icon.primary"].variants[0].value, result.roles["icon.primary"].variants[1].value);
});
