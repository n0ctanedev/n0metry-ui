<p align="center"><img src="public/logos/n0metry.svg" alt="N0metry logo" width="190"></p>

# N0metry

**A unified, modular desktop UI design ecosystem.**

N0metry is an independently governed design system owned by N0ctaneTeam and intended for anyone to use, extend, and build applications with. Its goal is to make Linux desktop applications feel like one coherent ecosystem while allowing users and creators to change the visual language through installable skins and providers.

N0metry is a Linux desktop UI framework and design ecosystem. Its mathematical design laws define the visual system; QML-native providers supply actual components and visual objects; the N0metry runtime wires those implementations behind a stable hierarchical QML API.

## Project status

N0metry is undergoing an **owner-directed architecture migration** to a Linux desktop + Qt Quick + QML-native system.

- Runtime target: Linux desktop and Qt Quick/QML.
- Desktop-shell integration: Quickshell.
- Application API: hierarchical canonical QML modules such as `N0metry.Components`, `N0metry.Layouts` and `N0metry.Theme`.
- Providers: actual QML modules, types, objects and Components; applications do not import provider-specific implementations.
- Default provider skin: N0ir.
- Design laws: mathematical/semantic rules remain independent of QML wherever meaningful.
- Web renderer and portable JavaScript Engine/JSON provider architecture: not part of the new target.
- Native foundation: the CMake/Qt build and nine versioned public QML module shells are introduced by M11; these type-empty packages do not claim product Components or providers are implemented. Remaining implementation work is tracked in [MIGRATION-PLAN.md](MIGRATION-PLAN.md).

The migration is deliberately sequential. The next agent must complete one numbered step, verify it, mark and save its checkpoint on the `Migration` branch, and only then proceed to the next step.

## Project master plan

The [N0metry Migration Plan](MIGRATION-PLAN.md) is the controlling execution/handover document for the QML-native rewrite, including strict step-by-step checkpoints. The [N0metry Master Plan](N0METRY-MASTER-PLAN.md) retains the wider project history and rationale.

## Native QML build

Requirements: Qt 6.12 or newer within Qt 6, CMake 3.25 or newer, Ninja, and a C++17 compiler.

```sh
cmake --preset linux-qt-6.12
cmake --build --preset linux-qt-6.12
ctest --test-dir build --output-on-failure
cmake --build build --target tst_qml_platform_qmllint n0metry_qmlformat_check
```

Install the public QML module packages to a staging prefix:

```sh
cmake --install build --prefix build/install-root
```

The public modules retain their approved 1.0 URI baseline. Their product types are added by their assigned migration steps; the module shells are not placeholder product APIs.

## Documentation

The public documentation is built separately with Astro, Starlight, and Starlight-N0ct.

- [Foundations](src/content/docs/foundations/index.mdx)
- [Design Laws](src/content/docs/design-laws/index.mdx)
- [Design Principles](src/content/docs/design-laws/principles.mdx)
- [Architecture and ecosystem overview](src/content/docs/foundations/architecture.mdx)
- [Design Law and Runtime Boundaries](src/content/docs/foundations/architecture-boundaries.mdx)
- [Linux and Qt Platform Baseline](src/content/docs/foundations/platform-baseline.mdx)
- [Proposed Public QML Namespace](src/content/docs/foundations/qml-namespace.mdx)
- [Guides](src/content/docs/guides/index.mdx)
- [Reference](src/content/docs/reference/index.mdx)

The published documentation site is configured separately from the project-planning files in the repository root.

## Repository map

| Path | Purpose |
|---|---|
| MIGRATION-PLAN.md | Authoritative QML architecture rewrite, ordered migration steps and checkpoint log |
| AGENTS.md | Instructions for AI agents and automated contributors |
| MIGRATION-BOUNDARY-MAP.md | M03 requirement ownership and existing-document supersession map |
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
