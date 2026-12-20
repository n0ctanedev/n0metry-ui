# N0metry Project State

> Concise current-state handover. Read the complete `N0METRY-MASTER-PLAN.md` and `AGENTS.md` before making repository changes.

## Current phase

**V1 design-law specification.** Geometry has a substantial owner-approved baseline with detailed contracts still being completed. Color is now locked for V1 through the built-in **N0ir** provider. **Surface is the next design domain**; its V1 paint scope is approved, but its execution model remains open.

## Active workstream

- **Repository:** `n0ctanedev/n0metry-ui`
- **Base branch:** `main` (read-only for routine work).
- **Work branch:** `feat/lock-n0ir-color-visualizer`, created from main SHA `a31ecff01d222c94f177b9d6416a8db37e31d352`.
- **Current PR:** [PR #16 — feat: lock N0ir Color and revamp the default Visualizer](https://github.com/n0ctanedev/n0metry-ui/pull/16) (open draft; CI run #169 passed 17/17 tests and 37-page build; final consistency commits require a fresh run).
- **Latest merged Color changes:** PR #13 (four-model comparison) is historical; PR #14 selected and fixed the canonical OKLCH calculation; PR #15 extended Neon to 300% while preserving the exact 100% baseline. All three are merged.
- All routine work MUST remain on a dedicated branch and be delivered through a PR. Do not merge or close a PR without explicit owner approval.

## Owner-approved decisions

### Architecture and Geometry

- **D-030–D-039:** Design Principles baseline, canonical N0metry Unit, spacing/density/scale direction, typed token taxonomy, provider/Lua boundary, and acyclic provider dependencies are approved. Some serialization and runtime schemas remain open.
- **D-043, D-047–D-092:** Geometry's radius/extent, corner power, smoothing, typed path records, affine-transform handling, filled contour semantics, true inward offsets, self-intersection reconstruction, inset constraints, stroke ownership, SVG conversion rules, and atomic validation direction are recorded in the decision register. Detailed schemas/tolerances remain in progress.
- **D-094:** Owner-supplied N0metry SVG is canonical for brand placements; outer canvas transparent, tile background retained.

### Surface

- **D-093:** V1 Surface scope is approved: solid paint, transparent/no-fill, translucent paint, and gradient paint. Glass/frosted materials are deferred.
- Surface execution details are NOT frozen: paint schema, gradient subtype/coordinates/interpolation, compositing policy, opacity ownership, paint layering, stroke-paint binding, fallback metadata, working color space, precision, and conformance tolerances require owner design decisions.
- Surface is the next domain to discuss after the current N0ir implementation PR. Do not begin Surface implementation before those choices are discussed and approved.

### Color / N0ir

- **D-095:** Color calculations belong to the active Color provider; the Engine validates and publishes provider output.
- **D-096:** Each semantic role publishes Expressive (scale 1.00) and Restrained (scale 0.62) variants.
- **D-097 / D-103:** Neon is a vibrance/luminosity control, not glow. Its 100% response is the exact baseline; 100–300% adds nonlinear chromatic overdrive.
- **D-099:** Pipeline order is role tone → role-weighted Contrast → Chroma → Neon → sRGB gamut mapping → accessibility guard.
- **D-100:** Four-model OKLCH/HCT/HSLuv/CIELAB comparison is historical and complete.
- **D-101:** Light/Dark role-tone maps are independent; WCAG targets stay fixed.
- **D-102:** OKLCH is the canonical V1 calculation space.
- **D-104:** N0ir is the built-in default Color provider implementing the locked OKLCH calculation.

### Frozen N0ir V1 defaults

- Provider: **N0ir**; internal calculation space: **OKLCH**.
- Default seed: `#FF0000`; one source hue; status roles retain fixed semantic hues.
- Default appearance: Dark; both Dark and Light palettes are generated.
- Chroma: 100% default, range 0–100%.
- Contrast: 100% default, range 0–100%.
- Neon: 100% default baseline, range 0–300%.
- 21 semantic roles; Expressive scale 1.00 and Restrained scale 0.62.
- The exact role maps, weights, formulas, and default palette snapshot are documented in `src/content/docs/design-laws/color.mdx`.
- The Color law treats the formula constants, role coefficients, Neon response, gamut mapping, and default palette snapshot as locked V1. Any change requires a new Color-law decision, tests, documentation, and provider versioning.

## Current Color implementation batch

The active branch completes the requested lock-in as one change:

- [x] Give the built-in provider the explicit N0ir identity while keeping OKLCH as its internal calculation space.
- [x] Set the provider's calculation defaults to Chroma 100, Contrast 100, Neon 100 and the default seed to `#FF0000`.
- [x] Redesign the Visualizer into a settings / live-preview / semantic-output workbench.
- [x] Add a live palette overview for Canvas, Surface, Text, Icon, and Accent; clicking a swatch selects that semantic role in the inspector.
- [x] Export both appearances with per-stage calculation diagnostics.
- [x] Document all 21 N0ir semantic roles, role weights, Contrast influences, fixed status hues, formulas, defaults, and generated Dark/Light palette values.
- [x] Add a regression snapshot asserting the complete default N0ir palette for both appearances and both variants.
- [x] Run initial CI and inspect the generated Astro artifact for the N0ir workbench and docs (run #169, 17/17, 37 pages; final consistency edits are re-running CI).
- [ ] Update this state and the master plan with the final PR and verification run.

## Next design domain: Surface

After the N0ir PR is verified and delivered, begin the Surface design discussion. The owner has agreed that Surface is next; do not assume answers for any unresolved Surface technical choices. Use the existing Surface draft and D-093 as context, ask the owner for the first decision, then implement the approved Surface work as its own coherent batch.

## Governance reminders

- Read `N0METRY-MASTER-PLAN.md` first, then `AGENTS.md`, this file, `DECISIONS.md`, and `ROADMAP.md`.
- Keep owner-approved decisions distinct from provisional or open proposals.
- No direct commits to main without explicit authorization.
- No merge or deployment without explicit owner authorization.


### N0ir implementation CI checkpoint

PR #16 is open as a draft on `feat/lock-n0ir-color-visualizer`. GitHub Actions run #169 (`50616088634`) passed all 17 tests, including the exact 21-role palette snapshot across Dark/Light and Expressive/Restrained. The 37-page Astro build passed and artifact `17361737559` uploaded. The generated HTML/CSS/JS was inspected: three workbench zones, responsive layout classes, live overview buttons, three application previews, N0ir export filename/diagnostic fields, and 21-role Color law snapshot are present. The bundled Visualizer JS passes `node --check`. Minor output-section numbering and normative wording updates were made after run #169 and are being revalidated on the new head.