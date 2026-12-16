# N0metry Project State

> This file is the handover snapshot for the current project state. Update it whenever an accepted decision, active milestone, or next task changes.

## Current phase

**Phase 0 — Repository and documentation foundation.**

The repository has been initialized from a Starlight-N0ct starter. The current work is specification and architecture definition. There is no N0metry Engine, provider runtime, compiled bundle, Qt library, or Quickshell integration implemented yet.

## Current next task

Review and approve the architecture, Design Principles, and Geometry drafts:

- src/content/docs/foundations/architecture.mdx
- src/content/docs/design-laws/principles.mdx
- src/content/docs/design-laws/geometry.mdx

The repository also has a foundations glossary at src/content/docs/foundations/terminology.mdx. The next design work is to resolve the geometry questions listed at the end of the Geometry draft, then proceed through the remaining visual domains. Geometry is the first recommended domain because its shape model and cut mathematics are central to N0metry's identity.

The N0metry monitor logo and standalone N favicon are maintained under public/logos/ and public/favicons/ respectively.

## Accepted project direction

### Ownership and ecosystem

- Project name: N0metry.
- Governance: N0ctaneTeam owns and maintains the canonical design laws and contracts.
- Use and extension: anyone may use N0metry and create compatible skins and providers.
- N0metry is a complete design ecosystem, not just a component library or theme.

### V1 and platforms

- V1 target: Linux desktop.
- Initial platform work is intended for Qt / Qt Quick, independent Qt applications, and Quickshell.
- Web implementation is deferred to a future version.
- Design laws must remain framework-independent.
- Design specification and architecture must be completed before Qt/Quickshell implementation.

### Visual direction

- Functional first; Sci-Fi and neon-capable, but minimal, familiar, and readable.
- Both light and dark appearances are required.
- Users can adjust global typography, spacing, density, and supported appearance settings.
- Accessibility is mandatory. WCAG 2.2 AA is the baseline for applicable requirements.
- Performance controls govern rendering quality and resource restrictions, not named performance presets.

### Provider model

- Provider categories: Geometry, Surface, Color, Effects, Typography, Iconography, and Motion.
- There is no Component Style Provider category.
- One provider is active per category in a resolved skin.
- Skins are compositions of selected layers/providers. Users may install multiple skins and switch between them.
- Every layer exposes structural data/calculations and machine-readable configuration options.
- Settings UI should discover provider options from metadata.

### Layer language and engine

- Lua is the selected direction for provider source files.
- Providers may use ordinary Lua constructs, helpers, functions, imports, and internal calculations within the supported compiler environment.
- The engine defines canonical variables, types, APIs, and output contracts. Providers populate those contracts; they do not invent incompatible canonical fields.
- A provider compilation function receives the engine API and effective provider configuration, performs its own internal calculations, and returns structured values conforming to the engine's contracts.
- Provider Lua runs in the central compiler only. Qt and Quickshell renderers do not execute provider scripts.
- Exact Lua runtime pinning, provider packaging, API schemas, and sandbox implementation remain to be specified.

### Compilation model

- Initial composition compiles all active providers needed by the selected skin.
- Active provider source, dependency, version, relevant configuration, or contract changes trigger recompilation of affected outputs.
- Unchanged providers remain cached; installed but inactive providers are not compiled.
- Compiled output is a ready-to-consume data/assets bundle. It must not contain executable Lua functions or closures.
- Renderers still perform normal on-screen drawing and runtime animation; they do not interpret provider definitions or perform provider calculations.

### Global configuration

Resolution order:

1. Layer-defined defaults.
2. System-wide configuration in /etc/n0metry/.
3. User configuration in $XDG_CONFIG_HOME/n0metry/, defaulting to ~/.config/n0metry/.

- Configuration is global to N0metry-compatible applications.
- There is no per-application N0metry configuration.
- Configuration is split across multiple files/modules.
- The settings/configuration manager handles validation, live updates, import/export, and schema migration.
- Applications consume the effective global configuration and receive change notifications.

### Color direction

- V1 uses a small set of user-configurable color inputs, with derived colors calculated internally.
- The exact input fields and color mathematics remain undecided.
- Wallpaper extraction and the advanced dynamic color engine are deferred to V2.

## Open decisions / not yet specified

- Exact provider package layout and manifest schema.
- Exact Lua runtime version pin and supported standard library.
- Canonical provider API namespaces and output schemas.
- How provider dependencies and dependency graphs are declared.
- How geometry vector data is represented and validated.
- Compiled bundle format, cache layout, and atomic publication mechanism.
- Compiler process isolation and resource limits for community providers.
- The global configuration file syntax and file discovery/merge rules.
- The complete list of settings exposed by each provider.
- Exact V1 color inputs and calculations.
- Detailed material, effect, typography, iconography, motion, component, and interaction laws.
- Qt / Qt Quick / Quickshell implementation boundaries.

Do not silently resolve these questions in implementation code. Record accepted decisions in DECISIONS.md and update this file when they change.
