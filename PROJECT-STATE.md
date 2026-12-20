# N0metry Project State

> Concise current-state snapshot. Read the complete N0METRY-MASTER-PLAN.md before making project changes.

## Current phase

**Base architecture and selected V1 design-law directions — owner-reviewed; detailed specification remains in progress.**

The owner has now selected OKLCH as the canonical V1 Color calculation space (D-102). The four-model comparison PR #13 is historical; the active work locks the Visualizer and Default Color layer to OKLCH and corrects the red hue/tone/saturation pipeline.

## Active workstream

- **Base branch:** `main` (read-only for routine agent work).
- **Current work branch:** `feat/canonical-oklch-color` (based on `main` at `64ddefb0e0c277e0de4092d17e1ee75b548a9b31`).
- **Current PR:** [PR #14 — fix: lock canonical OKLCH and restore saturated red accents](https://github.com/n0ctanedev/n0metry-ui/pull/14) (open draft; CI run #147 passed 12/12 OKLCH tests, Astro build of 37 pages, and Pages artifact upload/inspection). PR #13 is historical.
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
- **D-097:** Neon advances toward the final tone's maximum usable sRGB chroma and lifts OKLCH L by at most 0.012 weighted by existing chroma; it is not exposure, contrast, or glow.
- **D-099:** Rendering order is role base tone → role-weighted Contrast → Chroma normal target → Neon headroom/tiny lightness lift → sRGB gamut mapping → accessibility guard.
- **D-100:** Historical four-model single-seed comparison (OKLCH, HCT, HSLuv, CIELAB); completed and superseded by D-102.
- **D-101:** Light/Dark role tone maps are independent; Contrast cannot change fixed WCAG targets (4.5:1 normal text; 3:1 meaningful non-text UI).
- **D-102:** OKLCH selected as canonical N0metry V1 Color layer. Seed hue is resolved in OKLCH coordinates; the active Visualizer contains one OKLCH implementation.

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
- [x] Added 12 canonical OKLCH/red-focused regression tests, including exact `#FF0905` output at max Chroma/Contrast/Neon, seven hues, both appearances, and all declared WCAG pairings (CI run #153 passed).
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



## Current canonical OKLCH Color implementation — 2026-12-20

The owner selected OKLCH after reviewing the four-model experiment. The active branch `feat/canonical-oklch-color` is based on main commit `64ddefb0e0c277e0de4092d17e1ee75b548a9b31`. PR #13 was merged to main and is historical; the active follow-up is a dedicated canonicalization/fix branch.

### Why the previous red looked washed out

The uploaded screenshot used seed `#FF0000`, Dark appearance, and Chroma/Contrast/Neon at 100%. The previous generator had three compounding defects:

1. The seed was converted to an HSL hue (0° for red), then the number 0° was treated as OKLCH hue. Pure sRGB red is about 29.23° in OKLCH. Reusing the HSL angle rotated it toward pink/magenta.
2. Dark `action.primary` started at OKLCH L=0.715. Contrast 100% moved it to L=0.8347; Neon then lifted it to about L=0.8523. That lightness is inherently pastel for red because the sRGB red gamut narrows at high L.
3. Chroma and Neon both multiplied the remaining chroma headroom by the same chromatic weight. At the screenshot's settings the Expressive action reached only about 90% of the available chroma, even at Neon 100%.

### Canonical response

- The seed is converted sRGB → linear sRGB → OKLab → OKLCH. Hue values are always OKLCH hue angles.
- Role tones are mode-specific. Action primary is L=0.607 in both appearances and has Contrast influence 0.08, so global Contrast primarily affects neutral surfaces/text rather than bleaching accent identity.
- Chroma uses `q = normalized Chroma × role chroma weight × variant scale`, then `C_normal = C_max × 0.78 × q^1.05`.
- Neon uses `p = normalized Neon × q` to fill the remaining headroom toward the final tone's maximum sRGB chroma. Its maximum lightness lift is 0.012 OKLCH L weighted by existing chroma.
- Expressive uses variant scale 1.00; Restrained uses 0.62. Gamut mapping reduces chroma while preserving hue and tone. Final pairings use fixed WCAG 2.2 AA thresholds.

At seed `#FF0000`, Chroma 100, Contrast 100, and Neon 100, the Expressive primary action should land near OKLCH L=0.630 at the red hue, close to the final sRGB chroma boundary (approximately `#FF0905`). The surface family remains mostly neutral by design; high seed chroma is concentrated on actions, icons, focus, selection, and status roles.

### Implementation status

- Active Color Visualizer is locked to one canonical OKLCH entry point; the four-option dropdown is removed.
- Default seed is `#FF0000`; initial controls are Chroma 100, Contrast 100, Neon 100.
- The inspector exposes tone after Contrast, final tone, requested/final/max chroma, Neon progress, and final contrast.
- HCT/HSLuv/CIELAB experiment modules and the HCT dependency are removed from the active project.
- Automated red-hue, maximum gamut headroom, role tone response, both appearances, seven seed hues, and WCAG pairing tests are being added before PR/CI review.
- No PR for this follow-up has been opened yet; no merge or deployment has occurred.



## Canonical OKLCH verification result — 2026-12-20

PR #14 is open as a draft on `feat/canonical-oklch-color`. GitHub Actions run #153 (`50606121371`) passed all 12 canonical OKLCH tests, built 37 Astro pages, and uploaded the Pages artifact. The red regression pins the Expressive primary action at `#E80000` for seed `#FF0000`, Dark, Chroma 100, Contrast 100, Neon 100. It also verifies the OKLCH seed hue (~29.23°), full Neon gamut progression, ≤0.012 L lift, both appearances, seven hue seeds, and all declared contrast pairings. The generated page was inspected: only OKLCH is selectable/active, the canonical lock and red seed are present, and the previous HCT/HSLuv/CIELAB selector and second-seed controls are absent. The deploy job was skipped; no production deployment or merge has occurred.

## Brighter red calibration and final CI — 2026-12-20

The owner clarified the desired accent: full-strength red with only a small lightness/white lift from Neon. The canonical action-primary base tone was raised from L=0.560 to L=0.607 in both appearances; Contrast influence remains 0.08, and Neon remains capped at 0.012 L. For the screenshot's max settings (seed #FF0000, Dark, Chroma 100, Contrast 100, Neon 100), the regression test now pins the Expressive primary action to **#FF0905**. This is a fully saturated red hue with a very small positive green/blue lift, not pastel pink or dark crimson.

GitHub Actions run #153 passed all 12 tests, built 37 pages, and uploaded the Pages artifact. The artifact was inspected: the Visualizer starts with red seed and all three sliders at 100; canonical OKLCH lock, token-stage diagnostics and perception research page are present; HCT/HSLuv/CIELAB controls and Seed B are absent. Deployment remains skipped; PR #14 is draft, open, and unmerged.
