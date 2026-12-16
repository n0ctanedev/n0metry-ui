# Instructions for AI Agents and Automated Contributors

## Mandatory first read

Before doing any work in this repository, read the complete root-level N0METRY-MASTER-PLAN.md. Do not rely only on PROJECT-STATE.md, summaries, old chat messages, or previous agent reports. The master plan is the comprehensive context and handover source.

Then read:
1. AGENTS.md — operational rules.
2. PROJECT-STATE.md — current phase, current task, and immediate blockers.
3. DECISIONS.md — durable accepted, deferred, and superseded decisions.
4. ROADMAP.md — milestone order and next incomplete checklist item.
5. Relevant public documentation under src/content/docs/.

If the project owner gives a newer explicit instruction, follow it and update the master plan and decision register as appropriate.

## Project identity and governance

N0metry is a unified, modular desktop UI design ecosystem governed by N0ctaneTeam. Anyone may use it and create compatible applications, skins, and providers. N0ctaneTeam controls the canonical design laws and engine-owned contracts.

This repository is the design/documentation repository. It is not currently the Qt library or N0metry Engine implementation repository.

## Non-negotiable rules

- The framework-independent N0metry Design Specification is the authority.
- A design rule is not a Qt library. Complete and review design laws before implementation.
- Keep design laws independent of Qt, QML, Quickshell, and other rendering technologies.
- V1 targets Linux desktop; web is deferred.
- Do not start Qt/Quickshell libraries or engine implementation before the V1 design specification and required contracts are approved.
- Do not invent or silently settle unresolved requirements.
- Preserve functional clarity, accessibility, system-wide uniformity, and performance alongside the futuristic visual identity.
- There is one global N0metry UI configuration. Do not introduce application-scoped N0metry appearance configuration.
- Configuration precedence is layer-defined defaults → system configuration under /etc/n0metry/ → user configuration under $XDG_CONFIG_HOME/n0metry/ (default ~/.config/n0metry/).
- Skins are provider compositions, not monolithic renderer or component implementations.
- Exactly one provider is active per provider category in a resolved skin.
- Provider categories: Geometry, Surface, Color, Effects, Typography, Iconography, Motion. There is no Component Style Provider.
- Lua provider source is executed by the central compiler only. Qt/Quickshell renderers do not execute provider Lua.
- The engine owns canonical API namespaces, output variables, fields, types, units, and semantics. Providers set values and may perform private calculations; they do not redefine canonical output contracts.
- Compiled bundles contain resolved data/assets, not executable Lua functions or closures.
- Only active providers needed by the selected skin are compiled. Unchanged outputs should be reused; relevant source, dependency, version, configuration, or contract changes invalidate affected outputs.
- Reuse existing abstractions. New canonical primitives/contracts require a PR and specification review.

## Documentation rules

- Put human-facing architecture and design documentation under src/content/docs/.
- Keep comprehensive project context in N0METRY-MASTER-PLAN.md.
- Keep operational instructions here, concise project state in PROJECT-STATE.md, durable decision history in DECISIONS.md, and checklists in ROADMAP.md.
- Use MUST, MUST NOT, SHOULD, SHOULD NOT, and MAY precisely.
- Distinguish agreed decisions, agreed directions, drafts, proposals, open questions, deferred work, and superseded ideas.
- Never describe planned features as implemented.
- Prefer generic reusable terminology. Avoid naming a universal property after one visual skin.
- Update the master plan and DECISIONS.md when owner-approved decisions change.
- Update PROJECT-STATE.md and ROADMAP.md when current tasks or status change.
- Keep architecture, design laws, platform implementation guidance, and guides separate.

## Lua/provider rules

- Lua is the selected layer-definition language direction; the exact runtime version and permitted libraries remain open.
- Providers may use functions, tables, loops, helpers, imports, and internal calculations within the eventual restricted compiler environment.
- The engine defines the canonical n0.* API and provider output contracts.
- Providers must submit final output only through supported engine-owned contracts.
- Provider configuration metadata must be machine-readable for Settings Application discovery.
- Provider output must be validated before publication.
- Provider Lua must never execute in Qt/Quickshell renderers.
- Never fabricate final API names, constructors, schemas, bundle formats, or runtime versions from illustrative pseudocode.

## Contribution workflow

- Check N0METRY-MASTER-PLAN.md and ROADMAP.md before selecting work.
- Prefer coherent, substantial batches of related work when the owner asks to sprint or complete a broader architecture/documentation scope. Update the relevant checklists and state as part of that batch; do not artificially split the requested work into one-item checkpoints.
- Use one-item-at-a-time execution only when the owner explicitly requests that workflow for the current task.
- **Never commit directly to `main` or another default/protected branch by default.** Every task MUST start or continue on a dedicated working branch and be delivered through a pull request.
- Direct changes to `main` are permitted only when the project owner explicitly instructs the agent to work directly on `main` for that specific task. A general request to fix, implement, or continue work is NOT permission to bypass the branch-and-PR workflow.
- Before creating a branch, fetch the latest base-branch head and branch from that exact commit. Never assume a previous head is current.
- Keep working on the current PR/branch when the owner asks to continue there. Do not create a replacement PR unnecessarily.
- Do not merge or close a PR without explicit owner authorization.
- Report changes, verification, unverified checks, and remaining questions.
- Do not claim a build passed unless it was actually run and inspected.

## Documentation-site and branding rules

The documentation site uses Astro, Starlight, and Starlight-N0ct. Its visual theme is not the N0metry product implementation.

Use the existing N0ctane theme values from n0ct.config.mjs for the documentation site's theme identity. The current logo direction is a separate, yellow-forward engineering mark; do not assume the site's cyan/violet/pink gradient is also the logo palette.

- Full monitor logo: public/logos/n0metry-monitor.svg.
- Standalone N mark with opaque background: public/favicons/n0metry.svg.
- Site favicon: public/favicon.svg.
- Keep the monitor logo in README, Starlight header, and documentation homepage.
- Keep the standalone N mark as favicon.
- The logo MUST read as a conventional upright capital N: two vertical stems connected by a diagonal descending from upper-left to lower-right.
- Mirrored, reversed, M-like, ribbon-like, or ambiguous N marks are rejected.
- The latest desired style is minimal-tech and engineering-oriented, inspired by Starlight-N0ct, with deliberate geometric construction such as circles, grids, and precise intersections. The direction is yellow-forward and intended to speak to **FELLOW ENGINEERS**.
- Do not invent exact yellow values or decide whether “FELLOW ENGINEERS” is tagline copy; those details remain open for owner input.
- The favicon MUST retain an opaque background.
- The ruler/compass and interlocking-rail logo proposals were rejected. Do not reintroduce them.
