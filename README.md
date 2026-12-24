<p align="center"><img src="public/logos/n0metry.svg" alt="N0metry logo" width="190"></p>

# N0metry

**A unified, modular desktop UI design ecosystem.**

N0metry is an independently governed design system owned by N0ctaneTeam and intended for anyone to use, extend, and build applications with. Its goal is to make Linux desktop applications feel like one coherent ecosystem while allowing users and creators to change the visual language through installable skins and providers.

N0metry is more than a theme or a widget library. Its design specification defines the visual laws; providers describe implementations of those laws; the N0metry Engine composes and compiles the selected providers; platform renderers consume the compiled result.

## Project status

N0metry is in its **design-specification and architecture phase**. The architecture is being documented and reviewed before implementation begins.

- V1 target: Linux desktop.
- Initial renderer targets: Qt / Qt Quick and Quickshell.
- Engine: TypeScript-authored, distributed as one portable JavaScript bundle.
- Provider roots: JavaScript ECMAScript modules; TypeScript provider source is allowed after transpilation.
- Compilation output: one complete, versioned JSON document consumed by platform renderers.
- Rendering: Qt/QML, Quickshell, web, and other compatible frameworks own all drawing and platform-specific behavior.
- Web renderer: a future implementation target; the Engine itself is designed to be host-neutral.
- Qt libraries and runtime implementation: not started.

The design specification is authoritative and must remain independent of Qt or any other rendering framework.

## Project master plan

The [N0metry Master Plan](N0METRY-MASTER-PLAN.md) is the comprehensive project-context and AI handover document. It records the vision, accepted decisions, architecture, design domains, open questions, and execution order.

## Documentation

The public documentation is built with Astro, Starlight, and Starlight-N0ct.

- [Foundations](src/content/docs/foundations/index.mdx)
- [Design Laws](src/content/docs/design-laws/index.mdx)
- [Design Principles](src/content/docs/design-laws/principles.mdx)
- [Architecture and ecosystem overview](src/content/docs/foundations/architecture.mdx)
- [Guides](src/content/docs/guides/index.mdx)
- [Reference](src/content/docs/reference/index.mdx)

The published documentation site is configured separately from the project-planning files in the repository root.

## Repository map

| Path | Purpose |
|---|---|
| AGENTS.md | Instructions for AI agents and automated contributors |
| VISION.md | Mission, long-term direction, and product goals |
| PROJECT-STATE.md | Current agreed architecture, decisions, and unresolved work |
| DECISIONS.md | Durable record of accepted and deferred decisions |
| ROADMAP.md | Milestones and completion checklist |
| src/content/docs/ | Human-facing N0metry documentation |
| n0ct.config.mjs | Starlight-N0ct site and sidebar configuration |

## Work on the documentation site

Requirements: Node.js version declared in package.json and npm.

~~~sh
npm install
npm run dev
~~~

Build and preview:

~~~sh
npm run build
npm run preview
~~~

## Governance

N0ctaneTeam maintains the canonical N0metry design laws and compatibility contracts. Anyone may use N0metry and develop compatible skins or providers. Changes to canonical primitives, provider contracts, or design laws must be proposed through the repository's review process.

The documentation describes the intended system. It must not present unimplemented architecture as shipped software.
