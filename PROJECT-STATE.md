# N0metry Project State

> Concise current-state snapshot. Read the complete N0METRY-MASTER-PLAN.md before making project changes.

## Current phase

**Base architecture and selected V1 design-law directions — owner-reviewed; detailed specification remains in progress.**

The owner reviewed and approved the core token architecture, provider/Lua boundary, dependency direction, dimensional scale model, and Geometry baseline. Color is currently in a four-model algorithm experiment; no Color algorithm is canonical yet.

## Active workstream

- **Base branch:** `main` (read-only for routine agent work).
- **Current work branch:** `feat/experimental-color-layers` (based on `main` at `c98fa1e2d5fbafce1622b4b77938ef8451068caa`).
- **Current PR:** [PR #13 — feat: rebuild Color Visualizer with four experimental single-seed layers](https://github.com/n0ctanedev/n0metry-ui/pull/13) (open draft; latest verified run #136 passed 14/14 tests, Astro build, and Pages artifact inspection; a subsequent OKLab matrix coefficient correction has triggered a fresh run). PR #12 is historical.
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
- **D-044 / D-098:** Historical N0ir/Prism lineup, superseded for the current Visualizer experiment by D-100.
- **D-045:** All source seeds are 100% saturation; remaining colors are mathematically derived.
- **D-046:** Chroma strength controls chromatic tint/mix; contrast controls tonal separation. They are independent controls.
- **D-094:** The owner-supplied N0metry SVG is the canonical artwork for every brand placement; the area outside its rounded gradient tile is transparent while the tile background remains opaque.
- **D-095:** Color calculations belong to the active Color layer. The Engine validates and publishes outputs; it does not own the default palette formula. Developers may provide custom Color layers.
- **D-096:** Every active layer publishes two variants per semantic role. In the current experiment, Expressive and Restrained variants both derive from one seed.
- **D-097:** Neon boosts chroma beyond Chroma's normal target and adds a chroma-weighted positive tone/luminosity lift; no glow/bloom.
- **D-099:** Rendering order is role base shade → Contrast → Chroma → Neon → final accessibility guard. Numeric curves remain provisional.
- **D-100:** Four independent single-seed Visualizer experiments: OKLCH, CAM16-HCT, HSLuv, and CIELAB. No winner is selected yet.
- **D-101:** Light/Dark role tone maps are independent; Contrast cannot change fixed WCAG targets (4.5:1 normal text; 3:1 meaningful non-text UI).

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
- [x] Implemented four independent single-seed algorithms with a shared semantic contract and separate calculation/gamut implementations.
- [x] Updated the Color Visualizer to select among four independent single-seed layers using an Operating Layer dropdown, keeping one seed input, a common semantic inspector, and three isolated application previews.
- [x] Added 14 cross-layer tests for four single-seed algorithms, both appearances, Chroma/Contrast/Neon response, gamut behavior, seven seed hues, tonal hierarchy, and text/non-text contrast; CI run #136 passed.
- [x] Removed the obsolete Color Mode Comparison route/component and its documentation references.
- [x] Adopted the owner-supplied N0metry logo across README, Starlight header, homepage, and favicon; transparent outside its rounded gradient tile and opaque inside (D-094).
- [x] Kept the Color Visualizer route as a Starlight splash page with a direct Color System return action; the old B/C showcase route and CTA were removed.
- [x] Documented the four-model experimental architecture and added a Color Perception & Readability research page. The current formulas are prototypes, not canonical Color law.

## Remaining design work

- Complete semantic token catalogue, serialization, provenance, and deprecation/versioning details. The new Color Visualizer demonstrates prototype token resolution but does not define the canonical token registry.
- Final provider package/manifest format, Lua runtime/version, exact API schemas, and process-isolation mechanics.
- Compare OKLCH, HCT, HSLuv, and CIELAB across varied hues, both appearances, all semantic roles, and application previews; select or revise the canonical Color model only after owner review.
- Finalize each layer's Chroma/Neon curves, role coefficients, gamut tolerances, and accessibility correction behavior. Numeric values remain experimental.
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


## Current four-model Color System reset — 2026-12-19

The owner reported that Light mode was unacceptable and requested a complete color-calculation restart grounded in visual science and readability research. The active branch is `feat/experimental-color-layers`, based on latest main commit c98fa1e2d5fbafce1622b4b77938ef8451068caa. The previous N0ir/Prism Visualizer lineup is replaced by four independent single-seed experiments:

- OKLCH: OKLab/OKLCH polar generation with hue-preserving sRGB chroma reduction.
- HCT: CAM16 hue/chroma with CIE L* tone, using Material Color Utilities.
- HSLuv: CIELUV hue/lightness with saturation normalized to the sRGB boundary.
- CIELAB: CIE 1976 L*a*b* / L*C*h° with a per-tone/hue gamut search.

Every layer accepts one seed and emits Expressive and Restrained variants for the same semantic roles. Shared code contains role definitions, appearance-specific tone maps, contrast measurement, the accessibility guard, diagnostics, and serialization; it does not generate the palette for every layer. The Visualizer has an Operating Layer dropdown.

Light and Dark use separately authored role-tone maps. Contrast expands each role away from the midpoint of its tone coordinate and does not alter readability thresholds. Chroma introduces role-weighted seed color. Neon expands chroma beyond the normal Chroma target and adds a chroma-weighted positive tone lift; it does not add glow. The experiment uses fixed WCAG AA baselines: 4.5:1 for normal text and 3:1 for meaningful non-text UI pairings.

Research and implementation limitations are documented in `src/content/docs/design-laws/color-perception.mdx`. The four models are comparison experiments, not approved final formulas. CI and generated-site artifact review are required before owner evaluation; do not merge automatically.

