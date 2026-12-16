# Instructions for AI Agents and Automated Contributors

## Project identity

This repository defines and documents **N0metry**, a modular desktop UI design ecosystem governed by N0ctaneTeam. It is not currently the Qt library or the N0metry Engine implementation repository.

## Read before working

Before making project changes, read these files in order:

1. PROJECT-STATE.md — current agreed facts, status, and open questions.
2. VISION.md — purpose and long-term direction.
3. DECISIONS.md — durable decisions and their status.
4. ROADMAP.md — milestones and the next incomplete task.
5. The relevant documentation under src/content/docs/.

The documentation under src/content/docs/ is the public, human-facing source of N0metry design and architecture rules. Root-level files are for project coordination, agent instructions, planning, and decision tracking.

## Non-negotiable project principles

- The N0metry Design Specification is the authority. Platform libraries implement it; they do not redefine it.
- Keep design laws independent of Qt, QML, Quickshell, and other rendering technologies.
- V1 is focused on Linux desktop. The web implementation is deferred.
- Complete and review the design specification before starting Qt/Quickshell library implementation.
- Do not invent or silently settle unresolved design laws. Mark assumptions and open questions clearly.
- Preserve functional clarity, accessibility, consistency, and performance alongside the futuristic visual identity.
- All N0metry-compatible applications consume one global UI configuration. Do not introduce per-application N0metry configuration.
- Skins are compositions of providers. They are not independent component libraries or rendering engines.
- There is one active provider per provider category in a resolved skin.
- Provider calculations run in the central compiler. Application renderers consume compiled data and do not execute provider scripts.
- Canonical output fields, types, and semantics are engine-owned contracts. Providers populate those contracts; they do not invent incompatible output schemas.
- Reuse existing abstractions. Propose additions to canonical primitives or contracts through a pull request instead of duplicating existing behavior.

## Documentation rules

- Use normative language precisely: MUST, MUST NOT, SHOULD, SHOULD NOT, and MAY.
- Distinguish accepted decisions, proposed designs, deferred work, and unresolved questions.
- Do not describe a proposed or planned feature as implemented.
- Put public design and architecture documentation in src/content/docs/.
- Keep agent instructions, planning, project status, and decision history at the repository root.
- Keep terminology generic and reusable. Prefer terms such as corner radius, edge, surface, and spacing over names tied to a single visual skin.
- When a decision changes, update the relevant public documentation and DECISIONS.md. Update PROJECT-STATE.md and ROADMAP.md when status or next steps change.
- Keep pages focused. Architecture explains how the ecosystem works; domain specifications define the exact visual and behavioral laws.

## Layer-language and compilation rules

The current direction is Lua-based provider definitions. Lua is a source language for the central compiler, not a runtime extension language for Qt applications.

- Providers MAY use Lua functions, tables, loops, helpers, imports, and internal calculations within the supported environment.
- Providers MUST expose machine-readable structural output and configuration metadata.
- Provider compile output MUST conform to engine-defined contracts and types.
- Providers MUST NOT add arbitrary canonical output fields or redefine their meaning.
- The compiler MUST validate provider output before publishing a compiled bundle.
- Compiled bundles MUST contain resolved data/assets, not executable Lua functions or closures.
- Only active providers required by the selected skin are compiled. Unchanged providers should reuse valid cached outputs.
- A change to an active provider's source, dependencies, version, relevant configuration, or contract inputs invalidates that provider and affected downstream outputs.

Exact package formats, schemas, API functions, sandbox boundaries, cache formats, and compiled bundle formats are not yet finalized. Do not fabricate them.

## Contribution workflow

- Check ROADMAP.md before choosing work. Do not skip ahead over an unresolved prerequisite.
- Make a focused change that can be reviewed independently.
- Use a branch and pull request for repository changes unless the project owner explicitly requests another workflow.
- Keep project-state and decision records synchronized with substantive changes.
- Report what changed, what was verified, what was not verified, and any remaining questions.
- Do not claim a build passed unless it was actually run and its result was inspected.

## Documentation site

This site uses Astro, Starlight, and Starlight-N0ct. Respect the existing content collection, frontmatter, sidebar-topic configuration, and versioning setup. Update n0ct.config.mjs when adding or reorganizing top-level documentation topics.

The N0metry design system is not the same thing as the visual theme used by this documentation website.

Project branding assets are public/logos/n0metry-monitor.svg (full monitor mark) and public/favicons/n0metry.svg (standalone N mark). Keep the monitor variant in the README, Starlight header, and documentation homepage; keep the standalone N variant as the favicon. Do not reintroduce the starter's N0ctane or Dracula logos as N0metry branding.
