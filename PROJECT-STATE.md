# N0metry Project State

> Concise current-state snapshot. Read the complete N0METRY-MASTER-PLAN.md before making project changes.

## Current phase

**Base architecture and selected V1 design-law directions — owner-reviewed; detailed specification remains in progress.**

The owner reviewed and approved the core token architecture, provider/Lua boundary, dependency direction, dimensional scale model, corner power/radius semantics, and the two V1 color-generation modes. This repository remains the design/documentation authority. No Engine, provider runtime, compiled bundle, Qt library, or Quickshell integration is implemented.

## Active workstream

- **Base branch:** `main` (read-only for routine agent work).
- **Current work branch:** `brand/color-mode-preview`.
- **Current PR:** [PR #9 — brand: use supplied N0metry logo and compare color-mode strategies](https://github.com/n0ctanedev/n0metry-ui/pull/9) (open; owner review pending).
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
- **D-044:** N0ir (single saturated accent seed + black/chroma-black neutrals) and Prism (two saturated seeds + subtle calculated gradients and component variation) approved as V1 generation modes.
- **D-045:** All source seeds are 100% saturation; remaining colors are mathematically derived.
- **D-046:** Chroma strength controls chromatic tint/mix; contrast controls tonal separation. They are independent controls.
- **D-094:** The owner-supplied N0metry SVG is the canonical artwork for every brand placement; the area outside its rounded gradient tile is transparent while the tile background remains opaque.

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
- [x] Specified N0ir and Prism palette-generation modes.
- [x] Specified fully saturated seeds and mathematical derivation of all remaining colors.
- [x] Separated chroma strength from contrast.
- [x] Synchronized token, provider, terminology, architecture, roadmap, and master-plan documents.
- [x] Approved typed path records, absolute canonical coordinates, preserved transform hierarchy, matrix composition order, reflection/winding behavior, post-transform bounds normalization, explicit contour closure, and elliptical-arc zero/negative-radius behavior (D-075–D-082).
- [x] Approved analytic/adaptive offset representations, dual-component approximation bounds, filled-region offset direction, region-based self-intersection resolution, disconnected component preservation, stroke cap/join ownership and styles, and SVG import diagnostics/rejection (D-083–D-092).
- [x] Added the initial Surface and Materials domain draft, preserving the established Geometry/Color/Surface/Effects ownership boundaries.
- [x] Owner approved the V1 Surface scope: solid paint, transparent/no-fill, translucent paint, and gradients; glass/frosted is deferred (D-093).
- [x] Expanded the Surface draft into a technical rendering specification with coverage mathematics, shape-local gradient evaluation, premultiplied stop interpolation, sRGB transfer functions, source-over compositing, renderer shader-stage pseudocode, validation, fallback behavior, and conformance tests. Implementation details not explicitly approved remain proposals.
- [x] Added a live Color Visualizer page and reusable Astro component with N0ir/Prism controls, normalized seed inputs, provisional OKLCH calculations, semantic-token inspection/copy/export, contrast readouts, and a themed file-explorer sample. Its formulas and role identifiers are prototype-only and do not resolve the canonical Color laws.
- [x] Adopted the owner-supplied N0metry logo across README, Starlight header, homepage, and favicon; transparent outside its rounded gradient tile and opaque inside (D-094).
- [x] Added a concept-only side-by-side Color Mode Comparison with four Dark/Light preview strategies. This is explanatory only and does not select a canonical strategy.
- [x] Converted the Color Visualizer into a Starlight splash landing page with a homepage-style hero, N0metry mark, prominent Color System and B/C comparison actions, and a context-aware same-origin previous-page action with a safe Color System fallback.

## Remaining design work

- Complete semantic token catalogue, serialization, provenance, and deprecation/versioning details. The new Color Visualizer demonstrates prototype token resolution but does not define the canonical token registry.
- Final provider package/manifest format, Lua runtime/version, exact API schemas, and process-isolation mechanics.
- Exact perceptual color representation, seed normalization, N0ir chroma-black formulas, Prism interpolation/gradient curves, contrast correction, alpha/compositing, and gamut mapping. The Color Visualizer deliberately marks its HSL/OKLCH preview calculations as provisional.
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

The owner-supplied SVG was checked after removing only the full-artboard background; the rounded tile background remains present. A 2400×1500 side-by-side comparison preview was rendered locally. GitHub Actions run #95 passed for the B/C comparison before the latest splash-page commits. No CI run for current PR head `e03c7305281509311513c1cbe5408cd6dae1a169` was visible at the time of this update; no production deployment has occurred.
