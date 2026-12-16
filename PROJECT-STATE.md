# N0metry Project State

> Concise current-state snapshot. Read the complete `N0METRY-MASTER-PLAN.md` before making project changes.

## Current phase

**Phase 1 — Core design laws and human-facing documentation.**

This repository is the public design/documentation repository for N0metry. Work remains specification-first. There is no N0metry Engine, provider runtime, compiled bundle implementation, Qt library, or Quickshell integration implemented.

## Active workstream

- **Base branch:** `main` (read-only for routine agent work).
- **Current work branch:** `docs/base-dimension-unit-recommendation`.
- **Current PR:** [#5 — docs: expand dimensions, spacing and scaling foundations](https://github.com/n0ctanedev/n0metry-ui/pull/5) (open, unmerged; owner review pending).
- PR #2 was merged at `345eaea1df5f17b25ec9cab0eebfe623b057cdad`; PR #3 was merged into `main` at `c0bc316f1f78fc18837a3e191d461bd97a421690`; PR #4 was merged into `main` at `bc5fcee508fc48fb2f986a3652d4d9451048d055`. All three are historical.
- All work MUST be performed on a dedicated branch and delivered through a PR by default. Direct commits to `main` are allowed only when the owner explicitly authorizes them for that specific task.
- When the owner says to work on an existing PR, continue on that PR's branch. Do not create a replacement PR or branch.
- Do not merge or close PRs without explicit owner approval.
- Do not begin engine, Qt, QML, or Quickshell implementation.

## Current next task

1. **Completed:** The Design Principles baseline was approved on 2026-12-16 and recorded as D-030.
2. **Completed:** The owner approved N0metry Unit (`nu`) as the canonical dimensional reference on 2026-12-16 (D-031).
3. **Current task:** Review the expanded Dimensions and Spacing draft on PR #5. It now proposes a 4-`nu` base rhythm with 2-`nu` half-steps (D-032), role-scoped Compact / Comfortable / Spacious density factors (D-033), separate UI and text scaling controls with a deterministic composition order (D-034), and content-first constrained-layout behavior (D-035). These remain proposals, not accepted laws.
4. Numeric accessibility target/focus dimensions still require the dedicated Accessibility review. The overall Dimensions and Spacing domain is not approved until the remaining proposals and cross-domain constraints are reviewed.
5. After the dimensional model is reviewed and approved, review and finalize Geometry, then continue in roadmap order: Color, Surfaces, Effects, Typography, Iconography, Motion, Components, Interaction, Accessibility, and Performance.
6. Keep the comprehensive master plan synchronized with owner-approved changes.
7. Continue treating branding as a parallel task; it does not block the design-law documentation sequence.

## Recent work and verification

- Added `N0METRY-MASTER-PLAN.md` as the comprehensive project handover and architecture source.
- Added the working terminology glossary and defined the normative meanings of MUST, MUST NOT, SHOULD, SHOULD NOT, and MAY.
- The Design Principles baseline was approved on 2026-12-16; see D-030 and the approved status in the public page.
- Drafted the Dimensions and Spacing specification in PR #4; PR #4 was merged at `bc5fcee508fc48fb2f986a3652d4d9451048d055`.
- PR #3 established the mandatory branch-and-PR workflow and was merged at `c0bc316f1f78fc18837a3e191d461bd97a421690`.
- PR #5 records the owner's approval of `nu` (D-031) and proposes the spacing, density, scale, and constrained-layout model (D-032 through D-035). The branch was created from the then-current `main` head `bc5fcee508fc48fb2f986a3652d4d9451048d055`.
- PR #5 also aligns the Geometry draft with the shared dimensional-resolution model and keeps the full Dimensions and Spacing domain in draft status pending owner review.
- Extended the Core terminology glossary with the approved `nu` unit and shared terms for spacing tokens, density, UI/text/display scale, intrinsic/preferred sizing, and constrained layouts; linked the Dimensions and Spacing page to that glossary.
- GitHub Actions run #36 for PR #5 (commit `74f1cd428aa93f48fff9b1f2e1a89da51810ff29`) passed the expanded site-content build and Pages artifact upload, including the dimensional glossary and Geometry handoff. The deploy job was skipped as intended for a pull-request event; later commits changed only root-level handover metadata.
- Checked the roadmap item for terminology and normative language in a separate checkpoint commit.
- Fixed the Starlight header logo build error by adding a source asset at `src/assets/n0metry-monitor.svg` and referencing it through Starlight's source-image configuration. The public logo copy remains for static uses.
- Converted the five display-math blocks in the Geometry draft from `\\[...\\]` syntax to Sätteri-compatible `$$...$$` syntax. The build had otherwise failed because the math delimiters were not parsed and `Edge` was evaluated as an MDX expression.
- GitHub Actions production build passed at commit `79d1b8266734bc1fb41e1e2802283941d6f9c1ce` (run #8). The later glossary/roadmap checkpoint commits are documentation-only; their own subsequent CI status should still be checked.
- Astro is configured with `base: /n0metry-ui` in the GitHub Pages workflow. The `basePath` integration is enabled in `n0ct.config.mjs`. The generated site uses that base during the successful build; verify actual emitted links again after the next deploy.

## Accepted architecture direction

### Identity and governance

- N0metry is governed by N0ctaneTeam.
- Anyone may use N0metry and create compatible applications, skins, and providers.
- N0ctaneTeam controls canonical design laws and engine-owned contracts.
- N0metry is a complete UI ecosystem, not merely a theme or component library.

### V1 scope

- Linux desktop.
- Qt / Qt Quick and Quickshell are initial rendering targets.
- Web is deferred.
- Design laws remain framework-independent.
- Complete the specification before implementation.

### Visual philosophy

- Functional first.
- Minimal, familiar, readable, and recognizably futuristic.
- Geometric, customizable, and capable of controlled neon effects.
- Light and dark appearances are first-class.
- Compatible applications share one visual system.
- WCAG 2.2 AA is the baseline for applicable requirements, supplemented by desktop accessibility requirements.

### Providers and skins

- Categories: Geometry, Surface, Color, Effects, Typography, Iconography, and Motion.
- There is no Component Style Provider.
- Exactly one provider is active per category in a resolved skin.
- A skin is only a composition of selected providers and their configuration.
- Providers expose structural data/calculations and machine-readable settings metadata.

### Lua and engine

- Lua is the selected provider-language direction; runtime version is not pinned.
- Providers may use ordinary Lua features and private calculations.
- The engine owns the `n0.*` API, output fields, types, units, and semantics.
- Lua executes in the central compiler only.
- Compiled output contains resolved data/assets, not executable provider functions.
- Compilation is incremental and dependency-aware.

### Global configuration

- One global N0metry UI configuration only; no per-application appearance configuration.
- Precedence: layer defaults → `/etc/n0metry/` → `$XDG_CONFIG_HOME/n0metry/` (default `~/.config/n0metry/`).
- Configuration is modular.
- The central manager validates, migrates, and publishes live updates.

### Color

- V1 uses a small set of user inputs and derives semantic colors internally.
- Approximately 10–15 exposed input/calculation controls is the target; exact fields remain open.
- Wallpaper color extraction and advanced dynamic color are V2.

## Branding status

- The ruler/compass, interlocking-rail, mirrored, and reversed-N concepts are rejected.
- The latest direction is a yellow-forward, minimal-tech mark inspired by Starlight-N0ct, with a clearly upright capital N and deliberate circles, grids, and precise geometric construction; it should speak to FELLOW ENGINEERS.
- Exact yellow tokens, supporting copy/tagline treatment, and final monitor/N symbol construction remain open.
- The latest requested artwork has not yet been generated or approved. Do not describe existing SVGs as the approved final logo.
- Keep the monitor lockup and standalone opaque-background favicon as the required variants unless the owner changes that requirement.

## Existing human-facing drafts

- `src/content/docs/foundations/architecture.mdx`
- `src/content/docs/foundations/terminology.mdx`
- `src/content/docs/design-laws/principles.mdx` (approved high-level baseline)
- `src/content/docs/design-laws/dimensions-and-spacing.mdx` (draft for owner review)
- `src/content/docs/design-laws/geometry.mdx` (draft)
- `src/content/docs/design-laws/index.mdx`

The Design Principles baseline is approved; the remaining design-domain pages are drafts, not a frozen specification.

## Major unresolved topics

- Lua runtime version, package format, imports, and sandbox.
- Provider manifests, dependencies, `n0.*` APIs, output schemas, and settings metadata.
- Vector serialization, curve/smoothing mathematics, padding-offset semantics, and geometry-token values.
- Remaining owner-review decisions for spacing tokens, density factors, scale ranges/composition, responsive thresholds, and numeric accessibility dimensions.
- Configuration syntax, discovery, merging, migration, and IPC.
- Compiled bundle format, cache, atomic publication, and notifications.
- Color formulas, material model, effect quality, typography, iconography, motion, components, and interaction contracts.
- Renderer capabilities, fallbacks, and exact Qt/Quickshell boundaries.

Do not silently settle these topics. The master plan records their context and intended sequence.
