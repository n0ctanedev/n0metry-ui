# N0metry Project State

> Concise current-state snapshot. Read the complete N0METRY-MASTER-PLAN.md before making project changes.

## Current phase

**Base architecture specification — draft and owner review.**

The immediate priority is to define the framework-independent foundations before moving to the N0metry Engine: design-token system, vocabulary, provider/layer and Lua scripting boundary, and V1 color system. This repository remains the design/documentation authority. No Engine, provider runtime, compiled bundle, Qt library, or Quickshell integration is implemented.

## Active workstream

- **Base branch:** main (read-only for routine agent work).
- **Current work branch:** docs/base-dimension-unit-recommendation.
- **Current PR:** [#5 — docs: define the N0metry base architecture](https://github.com/n0ctanedev/n0metry-ui/pull/5) (open, unmerged).
- Continue on this PR and branch; do not create a replacement.
- All routine work MUST remain on a dedicated branch and be delivered through a PR. Never commit directly to main unless the owner explicitly authorizes it for the specific task.
- Do not merge or close PRs without explicit owner approval.

## Base architecture drafts added on PR #5

- [x] Expanded Architecture and Ecosystem Overview with the specification/token/provider/component/renderer authority model.
- [x] Added the Design Token System draft: token classes, type system, ownership, identifiers, aliases, resolution, and transform ownership.
- [x] Expanded Core Terminology with token, provider, dependency, generation, and color vocabulary.
- [x] Added Layers, Providers and Scripting: package anatomy, Lua boundary, settings metadata, category outputs, dependency direction, determinism, and trust risks.
- [x] Added the V1 Color System draft: source inputs, semantic role families, light/dark derivation, contrast, compositing, and gamut considerations.
- [x] Added an Architecture Risks and Design Gaps register.
- [x] Kept all new decisions proposed rather than silently converting them into owner-approved laws.

## Existing approved decisions and open proposals

- **D-030:** Design Principles baseline approved.
- **D-031:** N0metry Unit (nu) approved.
- **D-032–D-035:** Spacing rhythm, density factors, UI/text scale model, and constrained-layout behavior remain proposed pending owner review.
- **D-036–D-037:** Typed token architecture and naming/resolution model proposed.
- **D-038:** Provider package and Lua source boundary proposed; builds on the accepted Lua and engine-owned-contract direction.
- **D-039:** Explicit, acyclic provider dependency graph proposed.
- **D-040–D-041:** V1 semantic color model and perceptual processing/contrast rules proposed.
- **D-042:** Atomic resolved-generation publication and last-known-good behavior proposed.

The seven provider categories remain Geometry, Surface, Color, Effects, Typography, Iconography, and Motion. There is no Component Style Provider. Lua remains the layer-definition direction; its exact runtime and library policy remain open. Provider code is not executed by renderers.

## Current review gates

1. Review the vocabulary and token model together; settle naming, types, ownership, aliases, and resolution.
2. Review the provider/layer contract and dependency graph; settle package and script boundaries before Engine design.
3. Review the Color System; settle seeds, semantic roles, color space, contrast correction, alpha, and gamut policy.
4. Reconcile D-032 through D-035 with the token/architecture model.
5. Update the decision register, public specifications, roadmap, and master plan with every owner-approved decision.

## Major unresolved design gaps

- Token identifiers, complete token catalogue, schema/versioning, and provenance.
- Provider package/manifest format, dependency syntax, Lua runtime, API contracts, and isolation.
- Color seeds, semantic role inventory, tonal algorithms, contrast correction, compositing, and gamut mapping.
- Dimensional spacing/density/scale proposals and accessibility minima.
- Geometry path serialization, smoothing, and offset semantics.
- Surfaces, effects, typography, iconography, motion, components, interaction, accessibility, and performance laws.
- Engine/bundle/cache/rollback/IPC architecture remains a later phase.

## Verification

The previous PR #5 site build and Pages artifact upload passed in Actions run #37 on the previous PR head. The expanded documentation in this update requires a fresh build before the PR can be reported as verified. PR events are expected to upload a Pages artifact and skip production deployment.
