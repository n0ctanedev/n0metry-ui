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
- [x] Prepare a renderer-independent canonical-unit recommendation (`nu`) with Qt and W3C reference rationale for owner review (PR #5).
- [ ] Approve or revise the proposed N0metry Unit (`nu`) base dimensional unit.
- [ ] Review and approve the complete dimensions and spacing specification; approval of the unit alone does not complete this item.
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
- PR #5 (`docs/base-dimension-unit-recommendation`) carries the proposed `nu` base unit and handover reconciliation; it remains open and unmerged pending owner review.
