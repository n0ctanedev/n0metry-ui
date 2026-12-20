# N0metry Project State

> Concise current-state snapshot. Read the complete N0METRY-MASTER-PLAN.md before making project changes.

## Current phase

**Base architecture and selected V1 design-law directions — owner-reviewed; detailed specification remains in progress.**

The owner has now selected OKLCH as the canonical V1 Color calculation space (D-102). The four-model comparison PR #13 is historical; the active work locks the Visualizer and Default Color layer to OKLCH and corrects the red hue/tone/saturation pipeline.

## Active workstream

- **Base branch:** `main` (read-only for routine agent work).
- **Current work branch:** `feat/neon-overdrive` (based on `main` at `522127cd0b479bffc0e03af572b1236d45251e77`).
- **Latest merged PR:** [PR #14 — fix: lock canonical OKLCH and restore saturated red accents](https://github.com/n0ctanedev/n0metry-ui/pull/14) (merged; CI run #158 passed). **Current PR:** [PR #15 — feat: extend Neon beyond its current 100% baseline](https://github.com/n0ctanedev/n0metry-ui/pull/15) (open draft; CI run #162 passed 16/16 tests, built 37 pages, and artifact inspected).
- PR #8 ([docs: technical Surface spec and live Color Visualizer](https://github.com/n0ctanedev/n0metry-ui/pull/8)) was merged into `main` on 2026-12-18 at `8fd9edaee8281df8aa649f69142d59413c811561`; it is historical.
- PR #7 ([docs: finalize Geometry offset and path contracts](https://github.com/n0ctanedev/n0metry-ui/pull/7)) was merged into `main` on 2026-12-17 at `2a2f51abc7528db8b1601f17a356711ba125edda`; it is historical.
- PR #6 was merged into `main` on 2026-12-17; PR #5 was merged on 2026-12-16. Both are historical.
- All routine work MUST remain on a dedicated branch and be delivered through a PR. Never commit directly to main unless the owner explicitly authorizes it for the specific task.
- Do not merge or close PRs without explicit owner approval.

## Owner-approved decisions

- **D-030:** Design Principles baseline approved.
- **D-031:** N0metry Unit (`nu`) approved.
- **D-032–D-035:** Spacing scale, density factors, UI/text scaling ranges and composition, and constrained-layout priority approved.
- **D-036–D-037:** Typed token taxonomy, type/ownership model, identifier grammar, acyclic aliasing, resolution sequence, and one-time transform ownership approved; serialization and full catalogue remain open.
- **D-038:** Provider package anatomy, central-only Lua execution, declarative output, and machine-readable settings direction approved; package/manifest/runtime schemas remain open.
- **D-039:** Explicit, versioned, acyclic dependencies approved, including Geometry + Color → Surface and Geometry + Color + Surface → Effects.
- **D-093:** V1 Surface scope is solid paint, transparent/no-fill, translucent paint, and gradients; glass/frosted is deferred. The low-level Surface execution contract remains a technical draft.
- **D-040–D-041:** V1 semantic color architecture, perceptual color-processing direction, sRGB compatibility baseline, and applicable WCAG contrast validation approved; exact formulas and correction algorithms remain open.
- **D-042:** Atomic generation publication and last-known-good preservation approved; Engine recovery mechanics remain open.
- **D-043:** Corner radius/extent is the shared size parameter; corner power maps 0 = cut and 1 = round.
- **D-047:** Corner power continuously and progressively morphs the same corner profile between exact cut/round endpoints; radius/extent remains the sole size parameter.
- **D-048–D-049:** One canonical linear progression (t = power) applies across providers; the rounded endpoint is an exact circular arc (quarter-circle for 90-degree corners).
- **D-050–D-051:** Smoothing is join-only, system-default with semantic-role overrides; G2 joins are required where feasible, G1 at minimum, with no visible tangent kink.
- **D-052–D-054:** Corners share radius/power/smoothing by default within a selected pattern; oversized geometry is automatically constrained proportionally; zero radius gives an exact sharp 90-degree corner.
- **D-055 / D-057:** Canonical representation is an engine-owned renderer-independent shape/path model; SVG is import/export; custom provider profiles must obey canonical laws.
- **D-056:** The earlier Geometry notch proposal is superseded; Frame is a separate deferred design topic.
- **D-059–D-063 / D-070 / D-075–D-082:** Shape-local nu coordinates; normalized post-transform bounds; top-left origin with X-right/Y-down; typed Move/Line/Bezier/Arc/Close path records; absolute coordinates in compiled paths; preserved affine transform groups with column-vector parent × local composition; reflections with corrected contour winding; explicit closure for filled contours; non-zero winding with arbitrary alternating contour nesting; complete elliptical-arc parameters; zero-radius arcs become lines and negative radii are invalid.
- **D-064–D-074 / D-083–D-087:** True inward parallel offsets toward filled space (outer contours contract, hole contours expand), exact analytic offset forms where possible and adaptive approximation otherwise, absolute-plus-relative error bounds, region splitting/classification for self-intersections, preservation of disconnected components, hole-collapse rules, proportional inset constraints; D-043's scalar clamp retired from active Geometry; Geometry/Surface stroke ownership and common-factor shared geometry constraints.
- **D-044 / D-098:** Historical N0ir/Prism proposal, superseded by the canonical OKLCH layer (D-102).
- **D-045:** All source seeds are 100% saturation; remaining colors are mathematically derived.
- **D-046:** Chroma strength controls chromatic tint/mix; contrast controls tonal separation. They are independent controls.
- **D-094:** The owner-supplied N0metry SVG is the canonical artwork for every brand placement; the area outside its rounded gradient tile is transparent while the tile background remains opaque.
- **D-095:** Color calculation belongs to the active Color layer. The Engine validates and publishes outputs; the canonical N0metry default layer is OKLCH. Developers may provide custom Color layers.
- **D-096:** Every Color layer publishes two variants per semantic role. The canonical OKLCH default derives Expressive (1.00) and Restrained (0.62) from one seed.
- **D-097 / D-103:** Neon 100 is the exact existing baseline; the new 100–300% range adds nonlinear chroma-weighted overdrive and up to another 0.024 OKLCH L. No glow/bloom.
- **D-099:** Rendering order is role base tone → role-weighted Contrast → Chroma normal target → Neon headroom/tiny lightness lift → sRGB gamut mapping → accessibility guard.
- **D-100:** Historical four-model single-seed comparison (OKLCH, HCT, HSLuv, CIELAB); completed and superseded by D-102.
- **D-101:** Light/Dark role tone maps are independent; Contrast cannot change fixed WCAG targets (4.5:1 normal text; 3:1 meaningful non-text UI).
- **D-102:** OKLCH selected as canonical N0metry V1 Color layer.
- **D-103:** Neon 100 is the baseline and default; the range extends to 300% for nonlinear overdrive without changing the 100% result.

## Completed documentation changes in this update

- [x] Reconciled Geometry: radius/extent replaces cut depth as the corner size parameter; power maps cut to round.
- [x] Approved continuous, progressive corner-power morphing with exact cut/round endpoints (D-047).
- [x] Approved the canonical linear morph progression, exact circular-arc endpoint, join-only smoothing, and G2/G1 continuity contract (D-048–D-051).
- [x] Approved shared corner settings, proportional geometry constraints, and zero-radius behavior (D-052–D-054).
- [x] Approved the renderer-independent shape/path model and custom-provider conformance boundary (D-055/D-057).
- [x] Superseded the Geometry notch proposal and deferred Frame as a separate concept (D-056/D-058).
- [x] Approved shape-local nu coordinates, top-left orientation, broad SVG-like path commands, closed/open path rules, winding and holes (D-059–D-063).
- [x] Approved true parallel inward offsets, intersection trimming, concave topology resolution, valid-inset constraints and hole-collapse behavior; retired D-043's scalar clamp from active Geometry; finalized non-zero compound fill, arbitrary nesting, local-bounds normalization, canonical affine transforms, geometry-only SVG interchange and elliptical arcs, Geometry/Surface stroke ownership, and common-factor shared-group constraints (D-067–D-074).
- [x] Replaced the earlier scalar padding-aware inner-corner rule with actual true-offset-derived inner geometry (D-067–D-069).
- [x] Marked D-032–D-042 owner-reviewed and approved at the design level.
- [x] Specified the historical N0ir/Prism experiment with separate seed contracts.
- [x] Replace the active Visualizer implementation with four independent single-seed algorithms publishing the common semantic output shape (OKLCH, HCT, HSLuv, CIELAB).
- [x] Specified fully saturated seeds and mathematical derivation of all remaining colors.
- [x] Separated Contrast, Chroma, and Neon into ordered calculation stages.
- [x] Synchronized token, provider, terminology, architecture, roadmap, and master-plan documents.
- [x] Approved typed path records, absolute canonical coordinates, preserved transform hierarchy, matrix composition order, reflection/winding behavior, post-transform bounds normalization, explicit contour closure, and elliptical-arc zero/negative-radius behavior (D-075–D-082).
- [x] Approved analytic/adaptive offset representations, dual-component approximation bounds, filled-region offset direction, region-based self-intersection resolution, disconnected component preservation, stroke cap/join ownership and styles, and SVG import diagnostics/rejection (D-083–D-092).
- [x] Added the initial Surface and Materials domain draft, preserving the established Geometry/Color/Surface/Effects ownership boundaries.
- [x] Owner approved the V1 Surface scope: solid paint, transparent/no-fill, translucent paint, and gradients; glass/frosted is deferred (D-093).
- [x] Expanded the Surface draft into a technical rendering specification with coverage mathematics, shape-local gradient evaluation, premultiplied stop interpolation, sRGB transfer functions, source-over compositing, renderer shader-stage pseudocode, validation, fallback behavior, and conformance tests. Implementation details not explicitly approved remain proposals.
- [x] Historical four-algorithm implementation was tested and merged in PR #13; its non-OKLCH modules have now been retired.
- [x] Historical four-option Visualizer was delivered in PR #13; the current follow-up locks the interface to OKLCH.
- [x] Added 12 canonical OKLCH/red-focused regression tests, including exact `#FF0905` at Neon 100, seven hues, both appearances, and all declared WCAG pairings (merged PR #14).
- [x] Removed the obsolete Color Mode Comparison route/component and its documentation references.
- [x] Adopted the owner-supplied N0metry logo across README, Starlight header, homepage, and favicon; transparent outside its rounded gradient tile and opaque inside (D-094).
- [x] Kept the Color Visualizer route as a Starlight splash page with a direct Color System return action; the old B/C showcase route and CTA were removed.
- [x] Documented the four-model comparison and perceptual research (historical); the canonical OKLCH law now supersedes it.

## Remaining design work

- Complete semantic token catalogue, serialization, provenance, and deprecation/versioning details. The new Color Visualizer demonstrates prototype token resolution but does not define the canonical token registry.
- Final provider package/manifest format, Lua runtime/version, exact API schemas, and process-isolation mechanics.
- Finalize engine-owned token schema/versioning, advanced wide-gamut capability policy, forced-colors mode, and alpha/compositing integration with Surface.
- Validate the canonical OKLCH curve defaults in the new red-focused suite; future numeric changes require an explicit Color-law revision.
- Intermediate corner-profile construction, smoothing range/response, exact offset-curve algorithms and numeric topology/approximation tolerances, maximum-inset and shared-group factor calculation, exact typed field/serialization schema, transform matrix serialization and degenerate-transform validation, SVG conversion equivalence/diagnostic schema, stroke-width roles and miter-limit values/fallback behavior, and overall validation tolerances. Frame design remains deferred.
- Numeric component/accessibility minima, responsive content-fit thresholds, and precision tolerances.
- Surface: D-093 approves the V1 scope (solid, transparent/no-fill, translucent, gradients; glass/frosted deferred). The technical draft specifies coverage, shape-local paint evaluation, linear-gradient projection, stop interpolation, sRGB transfer, premultiplied alpha, source-over math, shader responsibilities, fill/stroke integration, capability fallback, validation, and conformance tests. Remaining open choices include gradient coordinate/type/interpolation, composite policy, paint layering, fallback schema, stroke subset, record schema, and numeric tolerances.
- Effects, typography, iconography, motion, components, interaction, accessibility, and performance laws.
- Engine/bundle/cache/rollback/IPC architecture remains a later phase.

## Next gates

1. Finish and cross-check the detailed Dimensions, Geometry, and Color laws against the owner-approved directions.
2. Complete the exact token catalogue and provider contracts without changing approved semantics.
3. Resolve remaining Critical/High architecture risks or explicitly defer implementation-specific items.
4. Only after V1 design laws and provider contracts are approved, begin Engine architecture. Do not implement Qt, QML, Quickshell, or provider runtime in this workstream.

## Verification

The owner-supplied SVG was checked after removing only the full-artboard background; the rounded tile background remains present. A 2400×1500 side-by-side comparison preview was rendered locally. GitHub Actions run #107 passed on the active branch head. All 8 Default Color Calculation Layer tests passed, the Astro build succeeded, and the Pages artifact uploaded. The generated HTML was inspected: the header, splash hero, and in-app logo all resolve to the bundled `/n0metry-ui/_astro/n0metry...svg` asset; the obsolete Color Mode Comparison route is absent. The deploy job was skipped for the pull-request event; no production deployment has occurred.



## Canonical OKLCH Color implementation — 2026-12-20

The owner selected OKLCH as the canonical N0metry V1 Color space (D-102). PR #13's four-model experiment is historical. The active branch is `feat/canonical-oklch-color`; [PR #14](https://github.com/n0ctanedev/n0metry-ui/pull/14) is open as a draft. No merge or production deployment has occurred.

### Root cause of the washed-out red

The uploaded screenshot used seed `#FF0000`, Dark appearance, and Chroma/Contrast/Neon at 100%. Three defects compounded:

1. **Hue-coordinate mismatch:** the previous helper returned HSL hue 0° for red, then reused that angle as OKLCH hue. Pure sRGB red is about 29.23° in OKLCH, so this rotated the seed toward pink/magenta.
2. **Accent lightness too high:** the previous Dark `action.primary` base tone was L=0.715. Contrast 100% raised it to about L=0.835, then Neon lifted it to about L=0.852. At that high L, the sRGB red gamut has much less available chroma, so the output became pastel.
3. **Neon headroom was double-weighted:** the old formula multiplied the remaining chroma headroom by the existing chromatic weight again. Neon 100% therefore stopped short of the available gamut boundary.

### Canonical OKLCH pipeline

- **Seed conversion:** sRGB hex → linear sRGB → OKLab → OKLCH. The hue is derived in OKLCH coordinates, never copied from HSL/HSV.
- **Base tone:** each role starts from its independent Light/Dark OKLCH L value. `action.primary` now starts at L=0.607 in both appearances.
- **Contrast:** `e = 0.42 × (Contrast/100) × roleInfluence`. For L≥0.5, `L_contrast = 1 − (1 − L_base) × (1 − e)`; otherwise `L_contrast = L_base × (1 − e)`. Primary action influence is only 0.08, keeping the global surface contrast slider from bleaching the accent.
- **Chroma:** `q = (Chroma/100) × roleChromaWeight × variantScale`; `C_normal = C_max × 0.78 × q^1.05`. Expressive scale is 1.00; Restrained is 0.62.
- **Neon:** `ΔL = 0.012 × (Neon/100) × (C_normal/C_max)`. Then `p = (Neon/100) × q` and `C_final = C_normal + (C_max_final − C_normal) × p`. Full Chroma + full Neon on Expressive primary action reaches the final tone's sRGB chroma boundary. Neon lifts OKLCH L by at most 0.012; it is not exposure/contrast and creates no glow.
- **Gamut mapping:** out-of-sRGB colors are mapped by reducing OKLCH chroma while preserving requested L and hue as far as possible.
- **Accessibility guard:** final declared foreground/background pairings are measured using sRGB relative luminance. Targets remain fixed at 4.5:1 for normal text and 3:1 for meaningful non-text UI.

### Confirmed red output

At seed `#FF0000`, Dark, Chroma 100, Contrast 100, Neon 100, the primary Expressive action starts at L=0.607, reaches L≈0.620 after Contrast, then L≈0.630 after Neon. Its final hue remains about 29.23° and the exact regression output is **`#FF0905`**. It keeps the red channel at full output with only a tiny green/blue lift; it is not pastel pink or dark crimson. Large surfaces deliberately remain mostly neutral with only a subtle seed tint.

### Implementation and verification

- The Visualizer is locked to one canonical OKLCH implementation. The HCT/HSLuv/CIELAB prototypes and Material Color Utilities dependency have been removed from the active code.
- Default Visualizer values: red seed `#FF0000`, Dark appearance, Chroma 100, Contrast 100, Neon 100.
- The inspector exposes tone after Contrast, final tone, normal/final/maximum chroma, Neon progress, gamut mapping, and contrast correction.
- The 12-test canonical regression suite checks the exact `#FF0905` output, red OKLCH hue, Neon gamut progression/lift, neutral behavior, both appearances, seven seed hues, deterministic output, and all declared contrast pairings.
- **GitHub Actions run #155** (`50606293810`) passed 12/12 tests, built 37 Astro pages, and uploaded artifact `17359510495`. The generated Visualizer artifact was inspected: the red seed and all three controls at 100% are present, as are the canonical OKLCH lock and stage diagnostics; no alternate-model selector or second-seed control remains.
- The deploy job was skipped for PR #14; PR #14 has since been merged.


## Neon overdrive follow-up — 2026-12-20

The owner requested that the existing 100% Neon effect become the default/base and that the Neon parameter become more powerful. The new branch `feat/neon-overdrive` starts from main SHA `522127cd0b479bffc0e03af572b1236d45251e77`.

- Neon slider range is now 0–300%, with 100% as the default and compatibility baseline.
- Neon 0–100 scales the existing effect. At exactly 100, the prior palette output MUST remain unchanged, including `action.primary = #FF0905` for the canonical red settings.
- Neon 100–300 adds a nonlinear overdrive: `d = clamp((N−100)/200)^1.25`.
- The original lightness response remains `0.012 × n_base × r`; additional overdrive adds up to `0.024 × d × r`. The total lightness coefficient is capped at 0.036, weighted by existing chroma.
- Gamut progress above 100 fills more of the role's remaining sRGB chroma headroom. Neutral roles receive no color or lightness boost; no glow/bloom is introduced.
- UI displays BASE at 100 and OVERDRIVE above 100; per-token diagnostics expose overdrive progress and total lightness lift.
- 16 tests verify exact compatibility at 100, increasing response at 200/300, red hue retention, neutral protection, and fixed WCAG pairings (CI run #164 passed). The generated artifact (17360572857) was inspected: range max 300, value 100, `100% · BASE` label, correct helper text, and compiled overdrive diagnostics are present. Deploy was skipped; PR #15 remains draft and unmerged.


### Neon overdrive verification — 2026-12-20

PR #15 is open as a draft on `feat/neon-overdrive`. GitHub Actions run #164 (`50613338778`) passed all 16 tests, built all 37 Astro pages, and uploaded artifact `17360572857`. The exact baseline regression still returns `#FF0905` at Neon 100. Additional tests verify stronger response at 200 and 300, more headroom fill for restrained chromatic roles, neutral-role protection, red hue retention, and fixed WCAG contrast. The compiled artifact was inspected: Neon slider `min=0 max=300 value=100`, initial output `100% · BASE`, clarified baseline/overdrive helper text, and compiled overdrive diagnostics. Deploy was skipped; no production deployment or merge has occurred.

The handover records are synchronized to the final run: GitHub Actions #164 completed successfully on PR #15's current head, with 16/16 tests and a 37-page Astro build. Artifact 17360572857 confirms the 0–300 slider, 100% default/base state, updated explanatory text, and compiled overdrive diagnostics.