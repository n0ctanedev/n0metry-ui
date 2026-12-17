# N0metry Project State

> Concise current-state snapshot. Read the complete N0METRY-MASTER-PLAN.md before making project changes.

## Current phase

**Base architecture and selected V1 design-law directions — owner-reviewed; detailed specification remains in progress.**

The owner reviewed and approved the core token architecture, provider/Lua boundary, dependency direction, dimensional scale model, corner power/radius semantics, and the two V1 color-generation modes. This repository remains the design/documentation authority. No Engine, provider runtime, compiled bundle, Qt library, or Quickshell integration is implemented.

## Active workstream

- **Base branch:** `main` (read-only for routine agent work).
- **Current work branch:** `docs/owner-approved-geometry-color-laws`.
- **Current PR:** [PR #6 — docs: approve geometry and color generation directions](https://github.com/n0ctanedev/n0metry-ui/pull/6) (open, unmerged).
- PR #5 was merged into `main` on 2026-12-16 and is historical, not an active review.
- All routine work MUST remain on a dedicated branch and be delivered through a PR. Never commit directly to main unless the owner explicitly authorizes it for the specific task.
- Do not merge or close PRs without explicit owner approval.

## Owner-approved decisions

- **D-030:** Design Principles baseline approved.
- **D-031:** N0metry Unit (`nu`) approved.
- **D-032–D-035:** Spacing scale, density factors, UI/text scaling ranges and composition, and constrained-layout priority approved.
- **D-036–D-037:** Typed token taxonomy, type/ownership model, identifier grammar, acyclic aliasing, resolution sequence, and one-time transform ownership approved; serialization and full catalogue remain open.
- **D-038:** Provider package anatomy, central-only Lua execution, declarative output, and machine-readable settings direction approved; package/manifest/runtime schemas remain open.
- **D-039:** Explicit, versioned, acyclic dependencies approved, including Geometry + Color → Surface and Geometry + Color + Surface → Effects.
- **D-040–D-041:** V1 semantic color architecture, perceptual color-processing direction, sRGB compatibility baseline, and applicable WCAG contrast validation approved; exact formulas and correction algorithms remain open.
- **D-042:** Atomic generation publication and last-known-good preservation approved; Engine recovery mechanics remain open.
- **D-043:** Corner radius/extent is the shared size parameter; corner power maps 0 = cut and 1 = round.
- **D-047:** Corner power continuously and progressively morphs the same corner profile between those exact endpoints; radius/extent remains the sole size parameter. Exact interpolation math remains open.
- **D-044:** N0ir (single saturated accent seed + black/chroma-black neutrals) and Prism (two saturated seeds + subtle calculated gradients and component variation) approved as V1 generation modes.
- **D-045:** All source seeds are 100% saturation; remaining colors are mathematically derived.
- **D-046:** Chroma strength controls chromatic tint/mix; contrast controls tonal separation. They are independent controls.

## Completed documentation changes in this update

- [x] Reconciled Geometry: radius/extent replaces cut depth as the corner size parameter; power maps cut to round.
- [x] Approved continuous, progressive corner-power morphing with exact cut/round endpoints (D-047).
- [x] Translated the padding-aware inner-corner rule to radius/extent.
- [x] Marked D-032–D-042 owner-reviewed and approved at the design level.
- [x] Specified N0ir and Prism palette-generation modes.
- [x] Specified fully saturated seeds and mathematical derivation of all remaining colors.
- [x] Separated chroma strength from contrast.
- [x] Synchronized token, provider, terminology, architecture, roadmap, and master-plan documents.

## Remaining design work

- Complete semantic token catalogue, serialization, provenance, and deprecation/versioning details.
- Final provider package/manifest format, Lua runtime/version, exact API schemas, and process-isolation mechanics.
- Exact perceptual color representation, seed normalization, N0ir chroma-black formulas, Prism interpolation/gradient curves, contrast correction, alpha/compositing, and gamut mapping.
- Exact corner-power interpolation curve, smoothing mathematics, vector serialization, notch profiles, and edge-offset semantics.
- Numeric component/accessibility minima, responsive content-fit thresholds, and precision tolerances.
- Surfaces, effects, typography, iconography, motion, components, interaction, accessibility, and performance laws.
- Engine/bundle/cache/rollback/IPC architecture remains a later phase.

## Next gates

1. Finish and cross-check the detailed Dimensions, Geometry, and Color laws against the owner-approved directions.
2. Complete the exact token catalogue and provider contracts without changing approved semantics.
3. Resolve remaining Critical/High architecture risks or explicitly defer implementation-specific items.
4. Only after V1 design laws and provider contracts are approved, begin Engine architecture. Do not implement Qt, QML, Quickshell, or provider runtime in this workstream.

## Verification

The documentation changes in the current branch require a fresh PR build. Confirm GitHub Actions build and Pages artifact upload before reporting the update as verified. The PR deployment job should remain skipped; do not deploy production from a pull-request event.
