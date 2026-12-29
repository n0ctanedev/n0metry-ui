import test from "node:test";
import assert from "node:assert/strict";

import { calculateN0irColorLayer } from "./oklch-color-layer.js";
import { contrastRatio, seedHue } from "./color-math.js";
import { colorLayerCoreInternals } from "./color-layer-core.js";

const red = "#FF0000";

function calculate(options = {}) {
  return calculateN0irColorLayer({
    seed: red,
    appearance: "dark",
    chroma: 100,
    contrast: 55,
    neon: 100,
    ...options,
  });
}

function channel(hex, index) {
  return Number.parseInt(hex.slice(1 + index * 2, 3 + index * 2), 16);
}

test("N0ir is the one canonical built-in Color provider and accepts one seed", () => {
  const result = calculate();
  assert.equal(result.metadata.layer, "N0ir");
  assert.equal(result.metadata.layerId, "n0ir");
  assert.equal(result.metadata.canonical, true);
  assert.equal(result.metadata.description.includes("built-in default Color provider"), true);
  assert.equal(result.inputs.seed.value, red);
  assert.equal(Object.hasOwn(result.inputs, "seedB"), false);
  assert.equal(result.roleList.length, 21);
  for (const role of result.roleList) {
    assert.match(role.tint1.value, /^#[0-9A-F]{6}$/);
    assert.match(role.tint2.value, /^#[0-9A-F]{6}$/);
    assert.equal(Object.hasOwn(role, "variants"), false);
  }
});

test("N0ir default palette snapshot is stable across Dark and Light appearances", () => {
  const settings = { seed: "#FF0000", chroma: 100, contrast: 100, neon: 100 };
  const dark = calculate({ ...settings, appearance: "dark" });
  const light = calculate({ ...settings, appearance: "light" });
  const snapshot = Object.fromEntries(dark.roleList.map((role) => [
    role.id,
    [
      role.tint1.value,
      role.tint2.value,
      light.roles[role.id].tint1.value,
      light.roles[role.id].tint2.value,
    ],
  ]));
  assert.deepEqual(snapshot, {
    "background.canvas": ["#020202", "#020202", "#F9F8F8", "#F9F8F8"],
    "surface.base": ["#060404", "#050404", "#F6F4F4", "#F5F4F4"],
    "surface.raised": ["#0D0808", "#0C0908", "#FDFCFC", "#FDFCFC"],
    "surface.sunken": ["#010101", "#010101", "#F1EDEC", "#F0EDED"],
    "surface.overlay": ["#0A0605", "#090606", "#FAF9F9", "#FAF9F9"],
    "text.primary": ["#F1F0F0", "#F1F0F0", "#060505", "#060505"],
    "text.secondary": ["#DBD6D5", "#D9D6D5", "#1B1615", "#1A1716"],
    "text.muted": ["#CBC1BF", "#C8C2C0", "#2E2524", "#2C2625"],
    "icon.primary": ["#F1251B", "#D84F40", "#C81D14", "#B24034"],
    "icon.secondary": ["#D03226", "#B84F43", "#942118", "#82362D"],
    "icon.muted": ["#A2362A", "#8E463D", "#7A261E", "#6B342C"],
    "border.subtle": ["#472B27", "#402E2C", "#DFC9C5", "#D9CBC8"],
    "border.strong": ["#964035", "#844C43", "#D96E60", "#C37A6F"],
    "selection.background": ["#601811", "#54241E", "#F7C8C0", "#EDCBC5"],
    "selection.foreground": ["#F0EEEE", "#EFEEEE", "#060505", "#060505"],
    "action.primary": ["#FF0905", "#EA4435", "#FF0905", "#EA4435"],
    "focus.ring": ["#F4130C", "#DC4739", "#EA110A", "#D34436"],
    "status.success": ["#24AB39", "#4FA454", "#1B8D2D", "#408644"],
    "status.warning": ["#C09222", "#B6944E", "#A47C1B", "#9B7E42"],
    "status.danger": ["#F01D30", "#D84B49", "#E11C2C", "#CA4644"],
    "status.info": ["#2195E4", "#4C94CE", "#1A7BBD", "#3E7AAA"],
  });
});

test("seed hue is resolved in OKLCH coordinates, not copied from HSL degrees", () => {
  const result = calculate();
  assert.ok(Math.abs(result.inputs.seed.hue - 29.23) < 0.15,
    "Expected OKLCH red hue close to 29.23 degrees; got " + result.inputs.seed.hue);
  assert.ok(Math.abs(seedHue(red) - 29.23) < 0.15);
});

test("pure red remains red through the maximum Chroma/Contrast/Neon pipeline", () => {
  const result = calculate({ contrast: 100, chroma: 100, neon: 100 });
  const action = result.roles["action.primary"].tint1;
  assert.ok(action.oklch.h > 27 && action.oklch.h < 32, "Expected red hue; got " + action.oklch.h);
  assert.ok(channel(action.value, 0) >= 220, action.value);
  assert.ok(channel(action.value, 1) <= 20, action.value);
  assert.ok(channel(action.value, 2) <= 20, action.value);
  assert.equal(action.value, "#FF0905", "Canonical boiling-red target with a subtle Neon lightness lift");
  assert.ok(action.oklch.l > 0.62 && action.oklch.l < 0.64, "Accent should remain vivid red with a slight lift; got " + action.oklch.l);
});

test("maximum Neon fills the primary accent's remaining sRGB chroma headroom", () => {
  const result = calculate({ chroma: 100, neon: 100 });
  const action = result.roles["action.primary"].tint1;
  assert.ok(action.maxChroma > 0);
  assert.ok(action.oklch.c >= action.maxChroma * 0.985,
    "Expected full in-gamut chroma; actual " + action.oklch.c + ", limit " + action.maxChroma);
  assert.ok(Math.abs(action.neonProgress - 1) < 0.001);
});

test("Neon creates only a slight tone lift and never brightens neutral output", () => {
  const noNeon = calculate({ neon: 0, chroma: 100 });
  const fullNeon = calculate({ neon: 100, chroma: 100 });
  const a = noNeon.roles["action.primary"].tint1;
  const b = fullNeon.roles["action.primary"].tint1;
  assert.ok(b.oklch.l > a.oklch.l);
  assert.ok(b.neonLightnessLift > 0 && b.neonLightnessLift <= 0.012);
  const neutral = calculate({ chroma: 0, neon: 100 });
  for (const id of ["background.canvas", "surface.base", "surface.raised"]) {
    assert.ok([neutral.roles[id].tint1, neutral.roles[id].tint2].every((variant) =>
      variant.neonLightnessLift === 0 && variant.neonProgress === 0));
  }
});

test("Neon 100 remains the exact existing baseline and default operating point", () => {
  const baseline = calculate({ chroma: 100, contrast: 100, neon: 100 });
  const action = baseline.roles["action.primary"].tint1;
  assert.equal(action.value, "#FF0905");
  assert.equal(action.neonOverdrive, 0);
  assert.ok(Math.abs(action.neonLightnessLift - 0.00936) < 0.0001);
  assert.equal(baseline.inputs.neonStrength, 100);
  assert.equal(baseline.inputs.neonBaseline, 100);
  assert.equal(baseline.inputs.neonMaximum, 300);
});

test("Neon overdrive above 100 increases chromatic luminosity progressively", () => {
  const baseline = calculate({ chroma: 100, contrast: 100, neon: 100 });
  const middle = calculate({ chroma: 100, contrast: 100, neon: 200 });
  const maximum = calculate({ chroma: 100, contrast: 100, neon: 300 });
  const a = baseline.roles["action.primary"].tint1;
  const b = middle.roles["action.primary"].tint1;
  const c = maximum.roles["action.primary"].tint1;

  assert.equal(a.value, "#FF0905", "100% must preserve the former baseline exactly");
  assert.ok(b.neonOverdrive > 0 && b.neonOverdrive < 1);
  assert.equal(c.neonOverdrive, 1);
  assert.ok(b.neonLightnessLift > a.neonLightnessLift);
  assert.ok(c.neonLightnessLift > b.neonLightnessLift);
  assert.ok(c.neonLightnessLift <= 0.036);
  assert.ok(a.oklch.l < b.oklch.l && b.oklch.l < c.oklch.l);
  assert.ok(a.oklch.h > 27 && a.oklch.h < 32);
  assert.ok(c.oklch.h > 27 && c.oklch.h < 32);
  assert.ok(channel(c.value, 0) >= 240, "maximum overdrive must retain a strong red channel: " + c.value);
  assert.ok(channel(c.value, 1) <= 65 && channel(c.value, 2) <= 65,
    "maximum overdrive must remain visibly red, not pastel pink: " + c.value);
  assert.ok(Math.abs(c.oklch.c - c.maxChroma) < 0.003,
    "Expressive action should remain at the final-tone gamut boundary");
});

test("Neon overdrive fills additional gamut headroom for restrained chromatic roles", () => {
  const baseline = calculate({ chroma: 100, contrast: 100, neon: 100 });
  const boosted = calculate({ chroma: 100, contrast: 100, neon: 300 });
  const baseIcon = baseline.roles["icon.primary"].tint2;
  const boostedIcon = boosted.roles["icon.primary"].tint2;
  assert.ok(boostedIcon.neonProgress > baseIcon.neonProgress);
  assert.ok(boostedIcon.neonOverdrive > 0.99);
  assert.ok(boostedIcon.oklch.c > baseIcon.oklch.c);
});

test("Neon overdrive never introduces colour or lightness into neutral roles", () => {
  const neutral = calculate({ chroma: 0, neon: 300 });
  for (const id of ["background.canvas", "surface.base", "surface.raised", "text.primary"]) {
    assert.ok([neutral.roles[id].tint1, neutral.roles[id].tint2].every((variant) =>
      variant.neonLightnessLift === 0 &&
      variant.neonProgress === 0 &&
      variant.neonOverdrive === 1));
  }
});

test("Chroma scales from neutral to its normal 78% target before Neon", () => {
  const low = calculate({ chroma: 0, neon: 0 });
  const mid = calculate({ chroma: 50, neon: 0 });
  const high = calculate({ chroma: 100, neon: 0 });
  const id = "action.primary";
  const c0 = low.roles[id].tint1.oklch.c;
  const c50 = mid.roles[id].tint1.oklch.c;
  const c100 = high.roles[id].tint1.oklch.c;
  assert.ok(c0 < c50 && c50 < c100);
  assert.ok(high.roles[id].tint1.oklch.c < high.roles[id].tint1.maxChroma);
});

test("Contrast strongly shapes neutral hierarchy but barely changes chromatic accent tone", () => {
  const low = calculate({ contrast: 0, chroma: 100, neon: 0 });
  const high = calculate({ contrast: 100, chroma: 100, neon: 0 });
  const lowCanvas = low.roles["background.canvas"].tint1.oklch.l;
  const highCanvas = high.roles["background.canvas"].tint1.oklch.l;
  const lowAction = low.roles["action.primary"].tint1.oklch.l;
  const highAction = high.roles["action.primary"].tint1.oklch.l;
  assert.ok(highCanvas < lowCanvas, "Dark canvas should become darker");
  assert.ok(highAction > lowAction, "Accent keeps a small positive tone response");
  assert.ok(highAction - lowAction < 0.02, "Accent tone must not be bleached by global Contrast");
  assert.equal(low.inputs.contrastTarget, 4.5);
  assert.equal(high.inputs.contrastTarget, 4.5);
});

test("Light and Dark surfaces retain their ordering at every Contrast setting", () => {
  const { contrastTone, ROLE_TONES } = colorLayerCoreInternals;
  for (const strength of [0, 25, 50, 75, 100]) {
    const light = ["surface.sunken", "surface.base", "background.canvas", "surface.raised"]
      .map((id) => ROLE_TONES.light[id])
      .map((tone) => contrastTone(tone, strength));
    assert.ok(light[0] < light[1] && light[1] < light[2] && light[2] < light[3]);
    const dark = ["surface.sunken", "background.canvas", "surface.base", "surface.raised"]
      .map((id) => ROLE_TONES.dark[id])
      .map((tone) => contrastTone(tone, strength));
    assert.ok(dark[0] < dark[1] && dark[1] < dark[2] && dark[2] < dark[3]);
  }
});

test("Light and Dark semantic palettes satisfy all declared text and non-text pairings", () => {
  const seeds = ["#FF0000", "#00C853", "#245BFF", "#FFD400", "#00D5FF", "#EA00FF", "#FF7A18"];
  for (const seed of seeds) {
    for (const appearance of ["light", "dark"]) {
      const result = calculate({
        seed,
        appearance,
        chroma: 100,
        contrast: 100,
        neon: 100,
      });
      for (const role of result.roleList) {
        for (const variant of [role.tint1, role.tint2]) {
          assert.match(variant.value, /^#[0-9A-F]{6}$/);
          assert.ok(Number.isFinite(variant.oklch.l) && Number.isFinite(variant.oklch.c));
          if (!variant.contrast) continue;
          assert.ok(variant.contrast.passed,
            seed + " " + appearance + " " + role.id + " " + variant.value + " " + variant.contrast.ratio + ":1");
          assert.ok(variant.contrast.ratio >= variant.contrast.target - 0.02);
        }
      }
    }
  }
});

test("primary action foreground selection maintains the best available text contrast", () => {
  for (const appearance of ["light", "dark"]) {
    const result = calculate({ appearance, seed: red, chroma: 100, contrast: 100, neon: 100 });
    const action = result.roles["action.primary"].tint1.value;
    const best = Math.max(contrastRatio("#080B12", action), contrastRatio("#FFFFFF", action));
    assert.ok(best >= 4.5, "Best action-text contrast was " + best + ":1 on " + action);
  }
});

test("OKLCH generation is deterministic for identical inputs", () => {
  const first = calculate({ seed: "#6D53E8", neon: 88, contrast: 73 });
  const second = calculate({ seed: "#6D53E8", neon: 88, contrast: 73 });
  assert.deepEqual(
    first.roleList.map((role) => [role.tint1.value, role.tint2.value]),
    second.roleList.map((role) => [role.tint1.value, role.tint2.value]),
  );
});

test("WCAG contrast uses sRGB relative luminance", () => {
  assert.equal(contrastRatio("#000000", "#FFFFFF"), 21);
  assert.equal(contrastRatio("#FFFFFF", "#000000"), 21);
});
