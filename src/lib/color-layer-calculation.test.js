import test from "node:test";
import assert from "node:assert/strict";

import { calculateOklchColorLayer } from "./oklch-color-layer.js";
import { calculateHctColorLayer } from "./hct-color-layer.js";
import { calculateHsluvColorLayer } from "./hsluv-color-layer.js";
import { calculateLabColorLayer } from "./lab-color-layer.js";
import { contrastRatio } from "./color-math.js";
import { colorLayerCoreInternals } from "./color-layer-core.js";

const seed = "#00D5FF";
const layers = [
  ["OKLCH", calculateOklchColorLayer],
  ["HCT", calculateHctColorLayer],
  ["HSLuv", calculateHsluvColorLayer],
  ["CIELAB", calculateLabColorLayer],
];

function calculateAll(calculator, options = {}) {
  return calculator({ seed, appearance: "light", chroma: 72, contrast: 55, neon: 45, ...options });
}

test("four independent Color layers each accept exactly one seed", () => {
  for (const [name, calculator] of layers) {
    const result = calculateAll(calculator);
    assert.equal(result.metadata.layer, name);
    assert.equal(result.inputs.seed.value, seed);
    assert.equal(result.inputs.layerId, result.metadata.layerId);
    assert.equal(Object.hasOwn(result.inputs, "seedB"), false);
    assert.equal(result.metadata.canonical, false);
    assert.equal(result.roleList.length, 21);
  }
});

test("all four algorithms publish the same semantic roles and two variants", () => {
  const results = layers.map(([, calculator]) => calculateAll(calculator));
  const roleIds = results[0].roleList.map((role) => role.id);
  for (const result of results) {
    assert.deepEqual(result.roleList.map((role) => role.id), roleIds);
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

test("each layer generates a stable expressive and restrained variant from its one seed", () => {
  for (const [, calculator] of layers) {
    const result = calculateAll(calculator);
    const action = result.roles["action.primary"].variants;
    assert.equal(action[0].source, "Seed hue");
    assert.equal(action[1].source, "Seed hue");
    assert.ok(action[0].requestedChroma > action[1].requestedChroma);
    assert.notEqual(action[0].value, action[1].value);
  }
});

test("Chroma strengthens colour for each algorithm without relying on Neon", () => {
  for (const [name, calculator] of layers) {
    const low = calculateAll(calculator, { chroma: 0, neon: 0 });
    const mid = calculateAll(calculator, { chroma: 50, neon: 0 });
    const high = calculateAll(calculator, { chroma: 100, neon: 0 });
    const id = "action.primary";
    assert.ok(low.roles[id].variants[0].oklch.c < mid.roles[id].variants[0].oklch.c, name + " mid Chroma");
    assert.ok(mid.roles[id].variants[0].oklch.c < high.roles[id].variants[0].oklch.c, name + " full Chroma");
  }
});

test("Neon increases chroma and perceived-lightness proxy for colourful roles", () => {
  for (const [name, calculator] of layers) {
    const restrained = calculateAll(calculator, { chroma: 100, neon: 0 });
    const vivid = calculateAll(calculator, { chroma: 100, neon: 100 });
    const a = restrained.roles["action.primary"].variants[0];
    const b = vivid.roles["action.primary"].variants[0];
    assert.ok(b.neonChroma > a.neonChroma, name + " Neon chroma");
    assert.ok(b.oklch.l > a.oklch.l, name + " Neon lightness");
    assert.ok(b.neonLightnessLift > 0, name + " Neon lift metadata");
  }
});

test("near-neutral surfaces do not receive a meaningful Neon lift", () => {
  for (const [, calculator] of layers) {
    const result = calculateAll(calculator, { chroma: 0, neon: 100 });
    for (const id of ["background.canvas", "surface.base", "surface.raised"]) {
      assert.ok(result.roles[id].variants.every((variant) => variant.neonLightnessLift === 0));
    }
  }
});

test("Contrast expands light roles lighter and dark roles darker without changing WCAG targets", () => {
  for (const [name, calculator] of layers) {
    const lightLow = calculateAll(calculator, { appearance: "light", chroma: 0, contrast: 0, neon: 0 });
    const lightHigh = calculateAll(calculator, { appearance: "light", chroma: 0, contrast: 100, neon: 0 });
    const darkLow = calculateAll(calculator, { appearance: "dark", chroma: 0, contrast: 0, neon: 0 });
    const darkHigh = calculateAll(calculator, { appearance: "dark", chroma: 0, contrast: 100, neon: 0 });
    assert.ok(lightHigh.roles["background.canvas"].variants[0].oklch.l > lightLow.roles["background.canvas"].variants[0].oklch.l, name + " light canvas");
    assert.ok(darkHigh.roles["background.canvas"].variants[0].oklch.l < darkLow.roles["background.canvas"].variants[0].oklch.l, name + " dark canvas");
    assert.equal(lightLow.inputs.contrastTarget, 4.5);
    assert.equal(lightHigh.inputs.contrastTarget, 4.5);
  }
});

test("Light-mode surfaces preserve a light hierarchy and readable text roles", () => {
  for (const [name, calculator] of layers) {
    const result = calculateAll(calculator, { appearance: "light", chroma: 80, contrast: 55, neon: 50 });
    for (const id of ["background.canvas", "surface.base", "surface.raised", "surface.sunken", "surface.overlay"]) {
      for (const variant of result.roles[id].variants) {
        assert.ok(variant.oklch.l > 0.86, name + " " + id + " became too dark");
      }
    }
    for (const id of ["text.primary", "text.secondary", "text.muted"]) {
      for (const variant of result.roles[id].variants) {
        assert.ok(variant.contrast?.passed, name + " " + id + " failed text contrast");
        assert.ok(variant.contrast.ratio >= 4.48, name + " " + id + " actual ratio");
      }
    }
  }
});

test("all required text, icon, border, focus and status pairings meet fixed WCAG targets", () => {
  for (const [name, calculator] of layers) {
    for (const appearance of ["light", "dark"]) {
      const result = calculateAll(calculator, {
        appearance,
        seed: "#E83D91",
        chroma: 100,
        contrast: 100,
        neon: 100,
      });
      for (const role of result.roleList) {
        for (const variant of role.variants) {
          if (!variant.contrast) continue;
          assert.ok(variant.contrast.passed, name + " " + appearance + " " + role.id);
          assert.ok(variant.contrast.ratio >= variant.contrast.target - 0.02, name + " " + role.id);
          assert.equal(variant.contrast.target, variant.contrast.target === 4.5 ? 4.5 : 3);
        }
      }
    }
  }
});

test("light-mode icon roles do not collapse into pure black or lose their seed hue", () => {
  for (const [name, calculator] of layers) {
    const result = calculateAll(calculator, {
      appearance: "light",
      seed: "#FF3B6B",
      chroma: 75,
      contrast: 55,
      neon: 65,
    });
    for (const id of ["icon.primary", "icon.secondary", "icon.muted"]) {
      for (const variant of result.roles[id].variants) {
        assert.notEqual(variant.value, "#000000", name + " " + id);
        assert.ok(variant.oklch.c > 0.006, name + " " + id + " lost colour");
        assert.ok(variant.contrast?.passed, name + " " + id + " contrast");
      }
    }
  }
});

test("WCAG contrast calculation uses sRGB relative luminance", () => {
  assert.equal(contrastRatio("#000000", "#FFFFFF"), 21);
  assert.equal(contrastRatio("#FFFFFF", "#000000"), 21);
});

test("all layers are deterministic for identical inputs", () => {
  for (const [, calculator] of layers) {
    const first = calculateAll(calculator, { seed: "#6D53E8", neon: 88 });
    const second = calculateAll(calculator, { seed: "#6D53E8", neon: 88 });
    assert.deepEqual(first.roleList.map((role) => role.variants.map((variant) => variant.value)),
      second.roleList.map((role) => role.variants.map((variant) => variant.value)));
  }
});

test("Contrast preserves Light/Dark surface ordering and separation at slider extremes", () => {
  const { contrastTone } = colorLayerCoreInternals;
  for (const strength of [0, 25, 50, 75, 100]) {
    const light = ["surface.sunken", "surface.base", "background.canvas", "surface.raised"]
      .map((id) => colorLayerCoreInternals.ROLE_TONES.light[id])
      .map((tone) => contrastTone(tone, strength));
    assert.ok(light[0] < light[1] && light[1] < light[2] && light[2] < light[3]);
    const dark = ["background.canvas", "surface.sunken", "surface.base", "surface.raised"]
      .map((id) => colorLayerCoreInternals.ROLE_TONES.dark[id])
      .map((tone) => contrastTone(tone, strength));
    assert.ok(dark[0] < dark[1] && dark[1] < dark[2] && dark[2] < dark[3]);
  }
  const lowCanvas = contrastTone(colorLayerCoreInternals.ROLE_TONES.light["background.canvas"], 0);
  const highCanvas = contrastTone(colorLayerCoreInternals.ROLE_TONES.light["background.canvas"], 100);
  const lowDarkCanvas = contrastTone(colorLayerCoreInternals.ROLE_TONES.dark["background.canvas"], 0);
  const highDarkCanvas = contrastTone(colorLayerCoreInternals.ROLE_TONES.dark["background.canvas"], 100);
  assert.ok(highCanvas > lowCanvas);
  assert.ok(highDarkCanvas < lowDarkCanvas);
  assert.ok(highCanvas < 1, "Light canvas should not clip to pure white");
  assert.ok(highDarkCanvas > 0, "Dark canvas should not clip to pure black");
});

test("all algorithms preserve contrast and finite gamut output across representative seed hues", () => {
  const seeds = ["#F00020", "#00C853", "#245BFF", "#FFD400", "#00D5FF", "#EA00FF", "#FF7A18"];
  for (const [name, calculator] of layers) {
    for (const seedValue of seeds) {
      for (const appearance of ["light", "dark"]) {
        const result = calculator({
          seed: seedValue,
          appearance,
          chroma: 100,
          contrast: 85,
          neon: 100,
        });
        for (const role of result.roleList) {
          for (const variant of role.variants) {
            assert.match(variant.value, /^#[0-9A-F]{6}$/, name + " " + seedValue + " " + role.id);
            assert.ok(Number.isFinite(variant.oklch.l) && Number.isFinite(variant.oklch.c), name + " " + role.id);
            if (variant.contrast) {
              assert.ok(variant.contrast.passed, name + " " + seedValue + " " + appearance + " " + role.id);
              assert.ok(variant.contrast.ratio >= variant.contrast.target - 0.02, name + " " + role.id);
            }
          }
        }
      }
    }
  }
});
