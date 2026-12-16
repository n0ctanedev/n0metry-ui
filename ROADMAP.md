# N0metry Roadmap

This roadmap tracks the order of work. A milestone is complete only when its deliverables are reviewed and the relevant documentation is updated.

## Phase 0 — Repository and documentation foundation

- [x] Establish repository identity and documentation structure.
- [x] Add root-level agent instructions and handover documents.
- [x] Record current vision, decisions, project state, and milestones.
- [x] Create the first architecture document draft.
- [x] Create first drafts of the Design Principles and Geometry laws.
- [x] Add the Foundations terminology glossary.
- [x] Create N0METRY-MASTER-PLAN.md as the comprehensive vision and AI handover source.
- [ ] Review the master plan with the project owner and reconcile any corrections.
- [ ] Finalize and approve the yellow-forward, minimal-tech N0metry monitor logo and matching opaque standalone N favicon. Preserve the N0ctane site theme separately; exact logo yellow and supporting copy remain open.
- [x] Add a Foundations glossary entry point.
- [ ] Review the architecture draft with the project owner.
- [ ] Resolve architecture-level open questions.
- [ ] Mark the architecture baseline as approved.

## Phase 1 — Core design laws

- [x] Define N0metry terminology and normative language.
- [x] Prepare the Design Principles draft in src/content/docs/design-laws/principles.mdx for owner review.
- [x] Review and approve the Design Principles baseline with the project owner (2026-12-16).
- [x] Draft the dimensions, spacing, density, and scaling foundations in `src/content/docs/design-laws/dimensions-and-spacing.mdx`.
- [x] Approve the renderer-independent N0metry Unit (`nu`) as the canonical dimensional reference (D-031, 2026-12-16).
- [x] Prepare the proposed 4-`nu` spacing rhythm, 2-`nu` half-step, and dimensional token families (D-032).
- [x] Prepare the proposed role-scoped Compact / Comfortable / Spacious density mapping (D-033).
- [x] Prepare separate global UI-scale and text-scale controls plus a deterministic one-pass composition model (D-034).
- [x] Prepare content-first constrained-layout behavior and the Geometry dimensional handoff (D-035).
- [ ] Review and approve or revise the proposed spacing scale and token vocabulary.
- [ ] Review and approve or revise the proposed density values and role coverage.
- [ ] Review and approve or revise the global UI-scale/text-scale ranges and composition order.
- [ ] Review and approve or revise the sizing, responsive-layout, and overflow behavior.
- [ ] Define numeric accessibility target/focus dimensions in coordination with the Accessibility domain.
- [ ] Review and approve the complete Dimensions and Spacing specification; approval of `nu` alone does not complete this item.
- [ ] Review and finalize the Geometry draft at src/content/docs/design-laws/geometry.mdx, including vector construction, edges, corners, cuts, smoothing, and padding mathematics.
- [ ] Define the color specification for V1, including input fields and derived semantic colors.
- [ ] Define surfaces, materials, transparency, gradients, and fills.
- [ ] Define effects, shadows, glow, blur, and rendering-quality controls.
- [ ] Define typography and text hierarchy.
- [ ] Define iconography rules and icon-provider requirements.
- [ ] Define motion, animation, transitions, and reduced-motion behavior.
- [ ] Define primitive, component, state, and composition laws.
- [ ] Define accessibility requirements, including desktop-specific behavior.
- [ ] Define performance and rendering constraints.
- [ ] Review cross-domain consistency and remove contradictions.
- [ ] Approve and freeze the V1 design specification.

## Phase 2 — Provider and skin contracts

- [ ] Define provider categories and package/manifest structure.
- [ ] Define the Lua layer contract and supported runtime environment.
- [ ] Define provider metadata and settings-schema format.
- [ ] Define engine-owned API namespaces, data types, and output contracts.
- [ ] Define provider dependency declarations and compatibility rules.
- [ ] Define skin composition and provider selection rules.
- [ ] Define provider installation, discovery, upgrade, removal, and trust model.

## Phase 3 — Engine architecture

- [ ] Define configuration file syntax and merge behavior.
- [ ] Define configuration validation, migration, and live-reload semantics.
- [ ] Define compiler lifecycle and incremental invalidation.
- [ ] Define dependency graph resolution and deterministic compilation.
- [ ] Define cache keys, cache layout, and invalidation.
- [ ] Define compiled bundle structure and compatibility/version metadata.
- [ ] Define atomic output publication and renderer notifications.
- [ ] Define provider sandboxing and resource limits.
- [ ] Define capability declarations and graceful fallback behavior.
- [ ] Review and approve the engine architecture.

## Phase 4 — Desktop implementation planning

- [ ] Map every design law to Qt / Qt Quick rendering responsibilities.
- [ ] Define the reusable primitive and semantic component architecture.
- [ ] Define the Quickshell integration boundary.
- [ ] Define independent Qt application integration.
- [ ] Define the central settings/configuration manager interface.
- [ ] Define build, test, compatibility, and release requirements.

## Phase 5 — V1 implementation

Implementation starts only after the V1 design specification and required engine contracts are approved.

- [ ] Implement the core engine and compiler.
- [ ] Implement configuration resolution and schema migration.
- [ ] Implement provider loading, validation, and compilation.
- [ ] Implement compiled bundle generation and caching.
- [ ] Implement the Qt / Qt Quick renderer and primitives.
- [ ] Implement the global settings application.
- [ ] Integrate Quickshell.
- [ ] Build reference providers and the initial skin.
- [ ] Validate uniformity across independent applications.

## Phase 6 — Future expansion

- [ ] Evaluate a web renderer using the same design laws and compatible compiled data.
- [ ] Design wallpaper extraction and advanced dynamic color generation (V2).
- [ ] Expand community provider distribution and discovery.


## Workflow guardrails

- All repository work is performed on a dedicated branch and delivered through a PR by default.
- Direct changes to `main` require explicit owner authorization for that task.
- When continuing an existing PR, keep working on that PR's branch.
- PR #3 records this contribution rule in `AGENTS.md` and was merged into `main` at `c0bc316f1f78fc18837a3e191d461bd97a421690`.
- PR #4's Dimensions and Spacing draft was merged into `main` at `bc5fcee508fc48fb2f986a3652d4d9451048d055`.
- PR #5 (`docs/base-dimension-unit-recommendation`) carries the approved `nu` unit, the proposed spacing/density/scaling/layout model, the Geometry handoff, and synchronized handover state; it remains open and unmerged pending owner review of the remaining dimensional proposals.
