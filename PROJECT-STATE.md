# N0metry Project State

> Concise current-state snapshot. For the full vision and context, read N0METRY-MASTER-PLAN.md first.

## Current phase

**Phase 0 — Master-plan consolidation and design foundation.**

This repository is the public design/documentation repository for N0metry. Work is still specification-first. There is no N0metry Engine, provider runtime, compiled bundle implementation, Qt library, or Quickshell integration implemented.

## Active workstream

- PR: https://github.com/n0ctanedev/n0metry-ui/pull/2
- Branch: brand/n0metry-identity
- State: open and deliberately unmerged.
- Continue on this PR unless the owner explicitly requests a new branch/PR.
- Do not merge without owner approval.

## Current next task

1. Complete and review N0METRY-MASTER-PLAN.md as the comprehensive handover and vision source.
2. Review the redesigned N0metry logo and confirm its visual direction.
3. Keep Architecture, Design Principles, and Geometry pages marked as drafts.
4. After owner review, convert the master plan into focused, human-friendly normative documentation and finalize design laws domain by domain.
5. Do not start Qt/Quickshell or engine implementation.

## Accepted direction

### Identity and governance
- N0metry is governed by N0ctaneTeam.
- Anyone may use N0metry and create compatible skins/providers.
- N0ctaneTeam controls canonical design laws and engine-owned contracts.
- The system is a full UI ecosystem, not merely a theme or component library.

### V1 platform scope
- Linux desktop.
- Qt / Qt Quick and Quickshell are initial rendering targets.
- Web is deferred.
- Design laws remain framework-independent.
- Specification before implementation.

### Visual philosophy
- Functional first.
- Minimal, familiar, readable, but recognizably Sci-Fi/futuristic.
- Geometric, neon-capable, customizable.
- Both light and dark modes are first-class.
- Uniformity across N0metry-compatible applications is mandatory.
- WCAG 2.2 AA is the baseline for applicable requirements, supplemented by desktop accessibility laws.

### Providers and skins
- Categories: Geometry, Surface, Color, Effects, Typography, Iconography, Motion.
- No Component Style Provider.
- Exactly one active provider per category in a resolved skin.
- A skin is only a combination of selected providers and their configuration.
- Users may install multiple skins, switch between them, and customize exposed provider options.
- Every provider exposes structural data/calculations and machine-readable settings metadata.

### Lua and engine
- Lua is the selected provider-language direction; runtime version is not pinned.
- Providers may use ordinary Lua features and private calculations.
- Engine owns the n0.* API, canonical output fields, types, units, and semantics.
- Providers set values through engine contracts; they cannot invent canonical fields.
- Lua executes in the central compiler only.
- Compiler output is a ready-to-use data/assets bundle with no executable provider functions.
- Active providers compile initially; source/dependency/version/relevant-config/contract changes invalidate affected outputs. Unchanged providers reuse cached results.

### Global configuration
- One global UI configuration only; no per-app N0metry appearance configuration.
- Precedence: layer-defined defaults → /etc/n0metry/ → $XDG_CONFIG_HOME/n0metry/ (default ~/.config/n0metry/).
- Configuration is modular across multiple files.
- Manager handles validation, live updates, import/export, and schema migration.
- No special alternate accessibility precedence.

### Color
- V1 uses a small set of user inputs and derives semantic colors internally.
- Around 10–15 exposed input/calculation controls at most is the target; exact fields remain open.
- Wallpaper color extraction and advanced dynamic color are V2.

### Branding
- Use the exact N0ctane theme palette from n0ct.config.mjs.
- Full monitor logo for README/site.
- Same N symbol without the monitor, on an opaque background, for favicon.
- Ruler-and-compass concept is rejected.
- Current geometric modular-N concept is a proposal awaiting owner review.

## Existing draft documentation

- src/content/docs/foundations/architecture.mdx
- src/content/docs/foundations/terminology.mdx
- src/content/docs/design-laws/principles.mdx
- src/content/docs/design-laws/geometry.mdx
- src/content/docs/design-laws/index.mdx

These are drafts, not a frozen specification.

## Major unresolved topics

- Exact Lua runtime version, package format, imports, and sandbox.
- Provider manifests, dependency model, n0.* APIs, output schemas, settings metadata.
- Vector/SVG serialization, curve/smoothing mathematics, padding offset rules, geometry scaling.
- Configuration file syntax, discovery, merge, migration, and IPC/update behavior.
- Compiled bundle format, cache keys, atomic publication, notifications.
- Color inputs/formulas, material model, effects quality, typography, icons, motion, component and interaction contracts.
- Renderer capabilities/fallbacks and exact Qt/Quickshell boundaries.

Do not silently decide these. The master plan contains the detailed context and intended order.
