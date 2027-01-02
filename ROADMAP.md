# N0metry Roadmap

This roadmap tracks the order of work. A milestone is complete only when its deliverables are reviewed, internally consistent, and the relevant documentation is updated. A drafted page is not an approved law.

## Active program — Linux/QML-native architecture migration

The owner-directed architecture rewrite is tracked by [MIGRATION-PLAN.md](MIGRATION-PLAN.md). That file is the single source of truth for the ordered M01–M18 migration steps, step acceptance criteria, checkboxes and checkpoint log.

**Execution rule:** complete exactly one numbered step at a time. Do not begin the next step until the current step has passed its acceptance criteria, been marked complete in MIGRATION-PLAN.md, had the current-state/checkpoint updated, and been committed to the same `Migration` branch/PR. The migration PR remains draft and unmerged until the complete plan receives owner review.

| Migration phase | Steps | Current status |
|---|---|---|
| Audit and platform/design boundaries | M01–M03 | Complete — M01, M02 and M03 checkpointed |
| Public API, providers, runtime and configuration | M04–M10 | Complete — all design/API/provider contracts checkpointed |
| QML implementation and provider migration | M11–M16 | Complete — M11–M16 checkpointed; Effects behavior remains gated by its law |
| Desktop integration and hardening | M17 | Active — performance, compatibility, packaging and security verification |
| Final documentation reconciliation and closure | M18 | Pending — final cross-repository audit and owner review preparation |

### M04 checkpoint — complete

The owner approved the nine-module public QML URI hierarchy as proposed: `N0metry.Components`, `N0metry.Layouts`, `N0metry.Primitives`, `N0metry.Geometry`, `N0metry.Theme`, `N0metry.Icons`, `N0metry.Effects`, `N0metry.Motion`, and `N0metry.Runtime`. The excluded top-level modules and public/private boundary are recorded in D-133 and [Public QML Namespace](src/content/docs/foundations/qml-namespace.mdx). The module map is frozen as the baseline; detailed exported types and properties were specified in M05, while provider module loading is M06 work.

The test-only Qt 6.12.1 proof builds three real modules (`N0metry.Components`, `N0metry.Layouts`, and `N0metry.Theme`), imports them through local aliases, instantiates two exported QML types, and reads a QML singleton. QML platform smoke and documentation workflows passed on the verified M04 implementation head; the final documentation/checkpoint head is re-verified before M05. The 25-page public MDX route audit found 0 broken internal links. No product runtime or provider implementation has shipped.

**M13 active:** Port N0ir Color and implement Material against the approved Geometry/Color/Material contracts. Effects remains a separate capability; no Effects behavior is invented while its Design Law is absent. M10-OD-07 stays provisional and does not block Color/Material.

### M06 checkpoint — complete; flat provider package contract tested

D-141 locks the provider source/install shape at `providers/<owner>.<pkg_group_name>/<pkg>/` with `Provider.qml`, `metadata.json`, `defaults.json`, flat `qml/` exports and private `data.d/`. The host loads the fixed root by installed file URL; local directory imports expose the provider's actual QML implementations and private helpers without a provider-specific module URI. Metadata is the sole identity/dependency source, Provider.qml exposes factories/settings descriptions only, and defaults.json is the sole installed-default source.

The revised Material fixture is installed from the flat source package, loaded by `QQmlComponent` from its staged install path, and consumed through a stable test-only `N0metry.Components` facade. CI hides the source package before the runtime test and removes the build-tree ProviderSupport module, proving installed-path use. QML platform smoke #52364716810 passed Qt 6.12.1 configure/build, staged install, QML lint, and CTest 1/1; documentation build #52364716803 passed on implementation head `b1f0e5b332b2c0c6f31c85adb4362c40207253c2`. The old URI-derived proof is historical only. M06 is complete, and M07 is active. This remains test infrastructure, not a production provider loader/runtime.

### M07 checkpoint — complete; runtime/facade and dispatch contract verified

The M07 contract is documented in [QML Runtime, Provider Composition and SFX Dispatch](src/content/docs/foundations/qml-runtime-and-dispatch.mdx). It defines one private runtime context per `QQmlEngine`, atomic provider candidate activation/last-known-good retention, stable facade delegation, same-key Geometry/Material resolution from canonical Surface roles, and a private Engine SFX dispatcher. Each `n0.sfx.*` token is one distinct event identity; the selected SFX provider maps the exact token to an audio-file path, while a same-token user override changes only the path. The test-only QML fixture switches between two installed Material candidates, rejects a broken candidate without publishing it, checks Surface-role factory pairing, and invokes the dispatcher from the test Component. Qt 6.12.1 QML smoke #52367798089 and docs build #52367798147 passed on current head `0e79012a4e4c9e2b29cb18a54789bdbecbb1b51c`; the QML job hid both provider sources, removed the build-tree shared support module and passed CTest 1/1. The playback service is mocked; this does not claim a production Engine, full 25-role provider composition, SFX package or real audio backend. Those remain in M11–M15, with Qt Multimedia/SFX playback in M14.

### M08 checkpoint — complete; configuration contract verified

The M08 two-domain configuration contract is [Global Configuration and Provider Settings](src/content/docs/foundations/configuration-and-settings.mdx), recorded in D-144. Qt 6.12.1 QML platform smoke #52472991084 and documentation build #52472991112 passed on implementation head `315963a37c96411a26b3557b9d4d57b862301e36`. The independent-engine observer test verifies synchronized valid snapshots and invalid-update/last-valid behavior. Production persistence/file watching remains M16; SFX backend M14; hardening M17.

### M09 checkpoint — complete; package/skin lifecycle contract verified

The M09 contract is [Provider Packages, Skin Compositions and Lifecycle](src/content/docs/foundations/provider-packages-and-skin-lifecycle.mdx), recorded in D-145. Documentation build #52474159471 passed on candidate head `772f6736f8d5697f33acbc227a5f68f40ad98f25` and generated the route. All four internal foundation links were verified against existing files. QML platform smoke #52474159553 passed configure/build, staged package installation, QML lint and source-hidden installed-path test. This is a specification/verification checkpoint, not production package-manager, provider-loader, sandbox or audio-backend implementation.

**M10 complete (2026-12-29):** D-147 records the owner's decisions. The Color/Material laws and N0ir Visualizer use provider-computed `tint1`/`tint2` pairs; Runtime supplies accessibility context while Color owns color adaptation; numeric target/focus dimensions remain deferred to platform-independent Design Laws. Documentation build #52485640714 and Qt 6.12.1 QML platform smoke #52485640762 passed on candidate head `5a4b60c516e30d3380b7e9ac8b9870a10c758970`.

### M11 checkpoint — complete (2026-12-29)

The native project entry point is the root `CMakeLists.txt`, with the `linux-qt-6.12` Ninja preset and Qt 6.12.1 pinned CI. Nine canonical public URI packages are built and installed at version 1.0 under `src/qml/N0metry/<Module>/`; they remain plugin-only shells and intentionally export no placeholder product types. M04's old Probe/Stack/Palette smoke modules are now test-only `N0metry.Test.*` packages. The private test Runtime target is distinct from the public `N0metry.Runtime` target.

The workflow installs all nine public packages, removes their build-tree copies and hides the two provider source roots before testing. It then imports the public modules from the staged installation and executes the existing staged flat-provider discovery/load/instantiation test. Public/test and provider QML lint passes. The formatter checks all QML files with Qt 6.12 `qmlformat` and enforces canonical output for the three minimal new fixture QML files. QML platform smoke [#52534360189](https://github.com/n0ctanedev/n0metry-ui/actions/runs/52534360189) and docs build [#52534360217](https://github.com/n0ctanedev/n0metry-ui/actions/runs/52534360217) both passed on `f8dcf2aeaac228bdc3f2642d99140d9f7b5788f3`; CTest reported 1/1 passed. These are build/module/test foundations only, not production Component, provider selector or Runtime implementations.

**Next: M13 — Port N0ir Color and implement Material/Effects providers (pending owner review of M12).**

### M12 checkpoint — complete after D-148 correction (2026-12-30)

The corrected M12 public `N0metry.Geometry.Shape` inherits universal Qt Quick Item sizing/layout inputs and exposes only read-only computed outputs. It has no application-facing corner, smoothing, border, profile or Surface-role setters. The installed N0ir Geometry provider owns its recursive settings schema, rounded/square named profiles, and complete assignment for all 25 canonical Surface roles. A square-only provider can map every role to square without changing app code. The test host supplies the validated provider settings snapshot; it is not the production Runtime or selector.

Qt 6.12.1 QML platform smoke [#52610517331](https://github.com/n0ctanedev/n0metry-ui/actions/runs/52610517331) and docs build [#52610517318](https://github.com/n0ctanedev/n0metry-ui/actions/runs/52610517318) passed on corrected head `d4bb38c8d2b68ccb03e8b98c1457cb2fec1974f7`: 48 Qt Quick Test cases, CTest 1/1, lint/format and source-hidden installed-path tests all passed. Software/offscreen timings were 10 ms for each static render and 84–85 ms per 256 dimension regenerations. This is not GPU or multi-shape certification.

The intermediate superellipse-like profile, smoothing construction/range and numerical approximation values remain proposals under M10-OD-07, not canonical law. G2, general compound/hole/self-intersection offsets and disconnected components are unsupported; positive border offsets for smoothed/intermediate profiles are rejected. See the [Geometry Design Law](/design-laws/geometry/) and [QML Runtime/Facade proof](/foundations/qml-runtime-and-dispatch/). M10-OD-07 remains open; this correction does not freeze its provisional mathematical choices. M13 Color/Material work can proceed independently.

### M05 checkpoint — complete

The M05 catalogue is documented in [Public Component and Primitive API](src/content/docs/foundations/component-api.mdx). In addition to the original eight controls and five layouts, the approved baseline includes Dialog, Sidebar, FloatingPanel, Menu and MenuItem Components; Primitives include DialogSurface, SidebarSurface and FloatingPanelSurface alongside Surface and Divider. Specialized surface containers are separate from semantic overlay lifecycle, focus, keyboard, dismissal and accessibility behavior. Every QML implementation backing a canonical Component hardcodes its exact internal Surface-role and SFX-event bindings as defined by N0metry, as part of the framework/N0metry-owned Component implementation; category providers supply only the Geometry, Material, Color, Effects or SFX capabilities resolved behind those bindings. App code, runtime configuration, skins and selected category providers cannot override them. Geometry/Material/Color resolve the fixed roles, while SFX resolves fixed event IDs to audio. The eighth SFX provider exposes pointer/keyboard/gamepad phases, control-specific events, typed device/key/button/control/state variants, deterministic fallback and provider-side cue composition. Provider packages ship audio in `data.d/` and map it to canonical events; users may remap any event to a compatible local SFX file. Playback has exactly three channels—Events, Attentions and Response—with All sounds, Events (Events + Attentions, no Response), and None presets plus one volume gain per channel. No per-event/per-variant gain controls are exposed. D-136/D-137/D-138 record the taxonomy, immutable bindings and playback-preference model. The 25 canonical Surface roles remain unchanged. Qt Quick Controls Popup/Dialog/Drawer/Menu and Qt Multimedia SoundEffect are implementation candidates, not shipped dependencies or implementations. Tooltip, Menu submenus/type-ahead, custom path authoring, icon registry details, theme singleton member names, exact accessibility dimensions and incomplete Interaction/Accessibility laws remain deferred.

**Status:** COMPLETE. D-139 approved the API baseline; the exhaustive thirteen-Component immutable binding inventory is recorded in Section 3.5.1 of `component-api.mdx`. It covers every visual region/Surface role, bound SFX ID and trigger/phase, typed context and fixed channel; it separates host/input/outcome ownership and intentionally unbound V1 catalogue relationships; and audits Layout/Primitive boundaries. The 25-role registry and canonical SFX vocabulary are unchanged. Inventory commit `9d285b7d678b4053c14fffacd27bc533b9dc3abe` passed documentation run #372 and Qt 6.12.1 QML smoke run #103. M05 is closed; M06 is active, with the installed-provider proof under test and owner review pending. No product QML code or provider implementation was added.

### M01 checkpoint — complete

M01 audited the current 49-file repository snapshot, open legacy PRs and historical architecture branches; recorded a complete file-by-file disposition matrix; separated retained design laws from retired JS/JSON runtime contracts; and identified stale documentation/link references. No runtime or provider implementation was changed. See [MIGRATION-SUPERSESSION-MAP.md](MIGRATION-SUPERSESSION-MAP.md). The next permitted step is M02 after this checkpoint commit is verified on PR #37.

### M02 checkpoint — complete

M02 selected Qt 6.12.0 as the minimum public API baseline, pinned Qt 6.12.1 for CI, and documented Linux/session support boundaries, required/optional Qt modules, Quickshell separation, and explicit distribution/compositor gaps. A test-only QML module was built on Ubuntu 24.04 with CMake 3.31.6, Ninja 1.13.2, GCC 13.3.0, and Qt's 6.12.1 `qmllint`/`qmlformat`. The generated lint target passed and Qt Quick Test/CTest reported 1/1 passed. Both QML workflow executions and the documentation build passed. See [Linux and Qt Platform Baseline](src/content/docs/foundations/platform-baseline.mdx). No product provider or runtime was implemented.

### M03 checkpoint — complete

M03 defined the four-layer boundary between mathematical/semantic Design Laws, the public QML API, the Qt/QML runtime/provider implementation, and Linux host/system integration. It reconciled Geometry, Color/N0ir, Material, token, dimension, Surface, interaction and accessibility requirements; superseded the old JS/ESM/JSON Engine APIs while preserving approved math; updated master/decision/contributor/public guidance; and labelled legacy architecture pages as historical. The stale Effects reference now targets the existing `/design-laws/` index. The M03 scan covered 24 pages; M04's follow-up audit covers all 25 current MDX pages and found zero broken internal links. CI on the checkpoint parent passed: Qt 6.12.1 build, `qmllint`, QML tests, and Astro documentation build. No runtime/provider code was introduced. See [MIGRATION-BOUNDARY-MAP.md](MIGRATION-BOUNDARY-MAP.md) and [Design Law and Runtime Boundaries](src/content/docs/foundations/architecture-boundaries.mdx). **M04 is complete; the owner-approved public namespace baseline is recorded in D-133. M05 is also complete, with the public Component/Primitive API approved under D-139 and its immutable binding inventory checkpointed. M06 is next.**

The phases below record the **pre-migration architecture roadmap**. They remain historical progress records; their incomplete JavaScript Engine, JSON schema, renderer and Web tasks are superseded by MIGRATION-PLAN.md and MUST NOT be executed as the current roadmap.

## Phase 0 — Repository and documentation foundation

- [x] Establish repository identity and documentation structure.
- [x] Add root-level agent instructions and handover documents.
- [x] Record the vision, decisions, project state, and milestones.
- [x] Create the first architecture document and terminology glossary.
- [x] Establish the Design Principles baseline (owner-approved 2026-12-16).
- [ ] Review and approve the complete project master plan.
- [x] Adopt the owner-supplied N0metry logo for every brand placement; transparent outside the rounded gradient tile and opaque inside (D-094).

## Phase 1 — Base architecture specification

The token system, fixed Surface role vocabulary, root-owned JavaScript module model, typed Material authoring API, and Color architecture are designed together with the Engine/host boundary.

- [x] Expand the architecture overview with design-authority, token, provider, component, and renderer boundaries.
- [x] Draft the shared typed Design Token System.
- [x] Expand the core vocabulary and terminology.
- [x] Define one JavaScript ESM root per category layer, with host-supplied module loading and root-owned composition; fixed filesystem layout and package procedure remain deferred (D-119–D-120).
- [x] Draft provider ownership, output validation, and declared dependency rules.
- [x] Draft the V1 Color System, including semantic roles and light/dark derivation.
- [x] Prototype independent N0ir and Prism Color layers (historical; superseded by the later four-model experiment).
- [x] Build four independent single-seed algorithms (OKLCH, HCT, HSLuv, CIELAB) for comparison; completed in PR #13 and now historical.
- [x] Compare the four single-seed algorithms in the Visualizer (PR #13; historical).
- [x] Keep the Color Visualizer on a Starlight splash route with a direct Color System return action and resolve the N0metry SVG through Astro asset imports for base-path-safe rendering.
- [x] Add Node calculation tests and run them in CI before the Astro build.
- [x] Complete the four-model comparison and select OKLCH as N0metry V1's calculation space (PR #13 historical; D-102). The built-in N0ir provider now owns the locked implementation (D-104).
- [x] Verify the previous Neon/multi-app Color Visualizer follow-up in CI (run #118: 11/11 tests, Astro build, Pages artifact upload, and artifact inspection).
- [x] Remove the obsolete four-strategy Color Mode Comparison route, component, and documentation links.
- [x] Prototype the role-base → Contrast → Chroma → Neon → accessibility pipeline (PR #12 historical); lock its coefficients and default provider identity as N0ir (D-102–D-104).
- [x] Verify the independent Color-layer Visualizer, both seed-input contracts, and the updated light-mode icon roles in the generated Pages artifact (PR #12, CI run #127).


- [x] Record cross-domain architecture flaws and failure risks.
- [x] Review and approve the shared vocabulary and token taxonomy.
- [x] Establish Surface as the fixed specification-owned, tokenized semantic role vocabulary, not a provider category (D-109).
- [x] Define role-addressed Geometry and Material outputs joined by canonical Surface role identifiers (D-109).
- [x] Define one host-supplied JavaScript root per category layer; the root explicitly imports and composes its own modules and returns one complete category output (D-119/D-120).
- [x] Define the two-property Material object and typed paint-constructor/compiler architecture (D-111).
- [x] Approve token identifier grammar, types, aliases, ownership, and resolution rules.
- [x] Approve the provider-root boundary, JavaScript module execution, root-owned composition, typed category outputs, and declared dependency direction; defer package/archive/install/distribution procedure.
- [x] Review and approve the V1 color inputs, semantic roles, color space, contrast, alpha, and gamut behavior.
- [x] Reconcile D-032 through D-035 with the token model and the other design laws.
- [ ] Resolve or explicitly defer every remaining Critical/High architecture risk after detailed provider, token, color, and generation-failure contracts are complete.
- [ ] Mark the base architecture specification ready for Engine design.

## Phase 2 — Complete V1 visual and behavioral laws

- [x] Approve the renderer-independent N0metry Unit (nu) as the canonical dimensional reference (D-031).
- [x] Prepare the proposed 4-nu spacing rhythm and 2-nu half-step (D-032).
- [x] Prepare proposed Compact / Comfortable / Spacious density factors and role coverage (D-033).
- [x] Prepare separate global UI-scale and text-scale controls with a one-pass composition model (D-034).
- [x] Prepare content-first constrained-layout behavior and the Geometry dimensional handoff (D-035).
- [x] Approve the D-032–D-035 spacing, density, scale/composition, and constrained-layout baseline; retain detailed minima and responsive thresholds as open specification work.
- [ ] Define numeric accessibility target/focus dimensions in the Accessibility domain.
- [ ] Review and finalize Dimensions and Spacing.
- [ ] Finalize Geometry contracts: exact typed path field schema/serialization/versioning; intermediate-profile construction for linear corner power; smoothing range/response and G2 validation; numerical true-parallel-offset construction and adaptive approximation strategy/tolerances; region topology and largest-inset/common-factor calculations; transform matrix serialization and degenerate-transform validation; SVG conversion equivalence/diagnostics; stroke-width roles and miter-limit values/fallback; and global shape validation tolerances. Owner-approved laws D-043/D-047–D-092 include: exact cut/round endpoints and shared radius/extent; linear power; join-only smoothing; explicit typed Move/Line/Bezier/Arc/Close records with absolute compiled coordinates; preserved transform groups with column-vector parent × local composition, reflection/winding normalization, post-transform bounds normalization; explicit Close for filled contours; full elliptical arcs and zero-radius-to-Line/negative-radius-invalid behavior; non-zero compound fill with arbitrary alternating nesting; true inward offsets toward filled space with exact analytic forms where possible and adaptive bounded approximation otherwise; split/classify/reconstruct self-intersections; preserve disconnected filled components and remove holes only when the offset closes them; proportional valid-inset/shared-group constraints; Geometry-owned path/cap/join/alignment and Material-owned paint for Geometry-defined stroke regions; butt/square/round caps; miter/bevel/round stroke joins with bounded miter; geometry-only SVG import/export with structured ignored-style diagnostics and rejection of unsupported geometry when no reliable conversion exists; and atomic invalid-output rejection. D-043's scalar clamp is historical only. Frame is separate and deferred; notches are not Geometry features.
- [x] Select and document OKLCH as the canonical V1 Color space, including seed conversion, role tones, Contrast, Chroma, Neon, gamut mapping, and contrast validation (D-102).
- [x] Finalize the canonical Surface role catalogue: exact 25 role IDs/meanings, required Geometry/Material key coverage, shared state identity, and recommended Color pairings (D-112–D-114).
- [x] Finalize the V1 Material semantics: component-supplied orientation, gradient types/parameters, stop/spread rules, compositing, opacity evaluation, typed fill-expression laws, working color space, and renderer semantic conformance (D-105–D-117). Material definitions retain exactly fill and opacity at top level (D-111); provider JSON contains no renderer code.
- [x] Specify the V1 Material and Color `n0` constructors, typed values, category output maps, validation/error behavior, and JSON payload forms (D-127).
- [ ] Complete the remaining Engine/category contracts: Geometry/Effects/Typography/Iconography/Motion APIs, provider metadata/settings and dependency compatibility, complete JSON schema/versioning, Expressive/Restrained selection context, component orientation-context serialization, and numeric conformance. The root/host invocation API is complete under D-124–D-126. Renderer capability/fallback implementation belongs to rendering frameworks, not the Engine.
- [ ] Define effects, shadows, glow, blur, and direct rendering-quality controls.
- [ ] Define typography, font roles, metrics, hierarchy, and text behavior.
- [ ] Define iconography rules and icon-provider requirements.
- [ ] Define motion, animation, transitions, and reduced-motion behavior.
- [ ] Define primitives, semantic components, states, and composition laws.
- [ ] Define interaction and input conventions.
- [ ] Define accessibility requirements, including desktop-specific behavior.
- [ ] Define performance, capabilities, resource limits, and fallbacks.
- [ ] Run a cross-domain contradiction and conformance review.
- [ ] Approve and freeze the complete V1 design specification.

## Phase 3 — Provider and skin contracts

- [x] Finalize the provider category vocabulary and category-layer source entry/module layout.
- [ ] Define the separate provider-group/category-layer packaging, archive/manifest, installation, update/removal, discovery, and distribution procedure (explicitly deferred by owner).
- [ ] Define provider identity, versioning, compatibility, and dependency declarations.
- [x] Set the ES2016 ESM syntax/built-in target; [ ] select minimum supported Qt/Quickshell runtime and host integration matrix; [ ] define allowed host-provided capabilities.
- [ ] Define category-layer entry metadata and settings schema, including supported control types.
- [x] Define the V1 provider-root descriptor and synchronous `compile(context)` invocation shape (D-124).
- [x] Define the direct `createEngine()` / `engine.compile(request)` host API and success/failure result boundary (D-125).
- [x] Set the ECMAScript 2016 ESM compatibility baseline without claiming a minimum Qt/Quickshell version (D-126).
- [x] Define Material and Color n0 constructor signatures, typed values, and complete category output contracts (D-127).
- [ ] Define Geometry, Effects, Typography, Iconography, and Motion n0 APIs/output contracts, plus provider metadata/settings schemas and dependency compatibility.
- [ ] Define category-specific provider validation, asset references/handling, and remaining actionable-log fields. Renderer capability negotiation remains outside the Engine.
- [ ] Define skin composition, provider selection, compatibility, and lifecycle.
- [ ] Define trust, sandbox, isolation, and resource-limit requirements.

## Phase 4 — Engine architecture specification

This phase begins only after the base architecture, V1 design laws, and provider contracts are approved.

- [ ] Define configuration syntax, discovery, merging, and migration.
- [x] Define the synchronous provider/Engine compile invocation and dependency-respecting execution order.
- [ ] Define the host-owned worker/thread scheduling and process/isolation boundary.
- [ ] Define deterministic cache keys and incremental invalidation.
- [ ] Define the single complete JSON document schema, versioning/migration policy, and host persistence contract.
- [ ] Define validation failure, last-known-good, atomic publication, and rollback behavior.
- [ ] Define renderer conformance responsibilities in renderer-specific specifications; do not add renderer ABI or graphics capability negotiation to the Engine.
- [ ] Define live update, notifications, and application consumption.
- [ ] Define Settings Application and central configuration-manager interfaces.
- [ ] Define build, test, conformance, compatibility, and release requirements.

## Phase 5 — V1 implementation

Implementation starts only after the V1 design specification and required Engine/provider contracts are approved.

- [ ] Implement the central Engine and compiler.
- [ ] Implement configuration resolution and schema migration.
- [ ] Implement provider loading, validation, and compilation.
- [ ] Implement compiled bundle generation, caching, and atomic publication.
- [ ] Implement the Qt / Qt Quick renderer and primitives.
- [ ] Implement the global Settings Application.
- [ ] Integrate Quickshell.
- [ ] Build reference providers and the initial skin.
- [ ] Validate uniformity across independent applications.

## Phase 6 — Future expansion

- [ ] Evaluate a web renderer using the same design laws and compatible resolved data.
- [ ] Design wallpaper extraction and advanced dynamic color generation (V2).
- [ ] Expand community provider distribution and discovery.

## Workflow guardrails

- All repository work MUST be performed on a dedicated branch and delivered through a PR by default.
- Direct changes to main require explicit owner authorization for that task.
- When continuing an existing PR, keep working on that PR's branch.
- Automatically merge a PR once its latest head is mergeable and all required CI/status checks and approvals pass; do not wait for separate owner confirmation. An explicit owner hold, failing/pending check, conflict, or missing required approval blocks merge.
- PR #5 (docs/base-dimension-unit-recommendation) was merged on 2026-12-16. PR #6 ([docs: approve geometry and color generation directions](https://github.com/n0ctanedev/n0metry-ui/pull/6)) was merged into main on 2026-12-17 at b8d22b0e82ca8aa9b4b05938a67d5fa31dc8e4ae. The Geometry offset/path contract follow-up is tracked in [PR #7 — docs: finalize Geometry offset and path contracts](https://github.com/n0ctanedev/n0metry-ui/pull/7) (open, unmerged).



## Canonical OKLCH implementation and verification

- [x] Select OKLCH as the single canonical V1 Color calculation space (D-102).
- [x] Correct seed hue mapping to convert the sRGB seed to OKLCH hue rather than reusing HSL hue angles.
- [x] Add role-specific Contrast influence so high global Contrast does not bleach saturated identity colors.
- [x] Rebalance dark/light action and icon tones and role chroma weights for more assertive seed-colored accents.
- [x] Give Neon the final remaining sRGB chroma headroom at full Chroma/Neon and cap its tone lift at 0.012 OKLCH L.
- [x] Lock the Visualizer to one OKLCH operating layer and remove the retired HCT/HSLuv/CIELAB implementation modules.
- [x] Pass red-specific and cross-seed tests, including exact `#FF0905` maximum-gamut red, both appearances, and fixed WCAG pairings (CI run #157; 12/12).
- [x] Build 37 Astro pages and inspect the generated site artifact; canonical OKLCH lock, red seed, one-seed UI, diagnostics, and research route verified (CI run #157).


## Neon overdrive follow-up

- [x] Preserve the existing Neon 100% output as the exact baseline and make 100% the default.
- [x] Extend the Neon slider to 300% with a separate nonlinear overdrive above the baseline.
- [x] Preserve near-neutral roles and keep artificial glow/bloom outside the Color layer.
- [x] Add per-token Neon baseline/overdrive diagnostics.
- [x] Verify exact compatibility at 100%, progressive overdrive at 200/300%, red hue retention, neutral protection, and WCAG pairings through CI (run #166; 16/16).
- [x] Inspect the generated Neon overdrive artifact (17361385683): 0–300 range, 100% default/base label, helper text, and compiled diagnostics confirmed (run #166).


## N0ir V1 Color lock-in and Visualizer redesign

- [x] Name N0ir as the built-in default Color provider while retaining OKLCH as its internal calculation space (D-104).
- [x] Freeze the one-seed provider defaults: `#FF0000`, Dark, Chroma 100, Contrast 100, Neon 100 (range 0–300).
- [x] Freeze the 21 semantic roles, independent Light/Dark role tones, Chroma weights, Contrast influences, fixed status hues, Expressive/Restrained variant scales, Neon curve, sRGB gamut mapping and accessibility guard.
- [x] Redesign the Color Visualizer as a three-zone N0ir workbench: settings, live File Manager/Notes/Music previews, and semantic token inspector.
- [x] Add a live palette overview with Canvas, Surface, Text, Icon and Accent swatches that select their semantic token.
- [x] Expand the JSON export to include per-stage OKLCH, Contrast, Chroma, Neon, gamut and accessibility diagnostics for both appearances.
- [x] Document the N0ir calculation, role weights and Contrast influences, locked defaults, and all 21 generated Dark/Light palette rows in the Color System law.
- [x] Add an exact default palette regression snapshot for all 21 roles, both appearances and both variants.
- [x] Pass initial CI and inspect the generated N0ir workbench and Color documentation artifact (run #175: 17/17 tests, 37 pages, artifact `17362376235`; subsequent consistency edits require a final run).

## Current architecture domain — Surface roles, Material and modular category layers

- [x] Record D-109: Surface is a fixed, specification-owned, tokenized semantic role vocabulary, not a provider category.
- [x] Record the current provider-root model (D-119/D-120): one JavaScript ESM root per category layer, host-supplied from any supported location; the root imports and composes its own modules and returns one complete category output. The old fixed .lua/.d layout is superseded; packaging remains deferred.
- [x] Record D-111: each Material definition has exactly `fill` and `opacity` as top-level properties; the fill uses typed Engine-provided paint constructors and compiles to renderer-independent output.
- [x] Geometry and Material definitions associate through the same canonical Surface role identifiers. Color references are nested inside Material fill expressions.
- [x] Finalize the closed 25-role Surface catalogue and canonical `n0.surface.<family>.<role>` identifiers (D-112).
- [x] Require identical, mandatory Geometry and Material definition coverage for all 25 roles; keep UI state context stable on the Surface role and keep Geometry Frame separately deferred (D-113).
- [x] Lock the controlled 21-token V1 Color registry and publish recommended Surface-to-Color pairings, with documented provider deviations permitted but discouraged (D-114).
- [x] Lock the V1 Material paint catalogue: none, solid, linear gradient, and elliptical radial gradient; normalized component-local coordinates; pad spread; ordered stops with duplicate-position hard transitions (D-115).
- [x] Lock complete-transform local orientation and viewport-aligned paint orientation with component-relative anchoring (D-116).
- [x] Lock linear-sRGB compositing, premultiplied source-over, and semantics-preserving GPU/CPU fallback behavior (D-117).
- [x] Require provider-root-owned ESM import and composition; Engine validates only the complete root result (D-120).
- [x] Specify provider root export/invocation and host compile API (D-124/D-125).
- [ ] Specify exact JavaScript n0 constructor signatures, host module-loading integration, typed category outputs, and compiled JSON schema/versioning.
- [ ] Specify appearance/variant token-resolution context, provider execution isolation, and versioned numeric conformance tolerances. Renderer adapter ABI and capability negotiation are not Engine work.
- [ ] Discuss provider-group and category-layer package/install/distribution procedure as a separate later task.


## N0ir Visualizer layout and interaction correction — PR #17

- [x] Move the selected-role Snippet Inspector from the output column into the left settings rail.
- [x] Stack Notes and Music Player vertically beneath the File Manager preview.
- [x] Fix the single-element querySelector / collection forEach exception that prevented overview swatches and token-row selection from initializing.
- [x] Route overview swatches and token rows through one validated role-selection function.
- [x] Update the Visualizer usage guide for the left-rail inspector and vertical previews.
- [x] Verify run #183: 17/17 Node color tests passed, all 37 Astro pages built, and artifact #17364011826 was inspected; the deploy job was skipped.
- [ ] Review PR #17 before any merge or deployment.

## Material compiler boundary

- [x] Record D-105: one active Material category layer publishes one typed, declarative, renderer-independent output.
- [x] Require closed-world validation; reject unknown Material fields/paint types and arbitrary renderer-native code with diagnostics rather than compiling or passing through unsupported input.
- [x] Record D-111's two-property Material object and typed paint-expression compiler path.
- [ ] Complete the remaining Material rendering/paint taxonomy and schema decisions.


## Semantic Tokens app and Surface KaTeX correction

- [x] Normalize Materials math to Markdown inline/display delimiters and remove formulas from code spans.
- [x] Replace the old palette snapshot and standalone semantic output with a dedicated Semantic Tokens app preview.
- [x] Add search across semantic role labels, identifiers, groups, and both Tint 1 / Tint 2 hex values.
- [x] Render each semantic role as a card with its name at left and two contrast-readable color-filled hex tiles at right.
- [x] Recompose the Visualizer with controls at left and four vertically stacked app previews at right: Semantic Tokens, File Manager, Notes, Music Player.
- [x] GitHub Actions run #191 passed all 17 Color tests and built all 37 Astro pages. Artifact #17365661172 was inspected: Surfaces renders 49 inline and 21 display KaTeX expressions; Visualizer app order and removal of old panels confirmed; generated JS passes `node --check`.
- [x] Inspect artifact #17365661172 and merge PR #18 on 2026-12-20. Screenshot-driven semantic-token CSS correction is tracked in a follow-up.


## Semantic Tokens visual QA follow-up

- [x] Reproduce the owner's reported rendering defect from the supplied screenshot.
- [x] Trace the cause to Astro-scoped selectors not matching dynamically created token rows, names, groups, and swatches.
- [x] Rebuild the role list styling with explicit global selectors, aligned role/Tint 1/Tint 2 columns, category separators, readable type scale, full-size swatches, selected/hover states, and narrow-screen layouts.
- [x] Update the Visualizer guide to describe grouped semantic roles and the three-column card structure.
- [x] GitHub Actions run #196 passed 17/17 tests and built 37 pages. Artifact #17371604344 confirms compiled global selectors target dynamic rows and all responsive grid rules are present; the Visualizer JavaScript passes `node --check`. Deploy was skipped.


## Semantic Tokens compact no-scroll refinement

- [x] Recompose the 21-role catalogue into a compact three-column grid of nine category cards, each with local T1/T2 labels.
- [x] Remove fixed-height / overflow scrolling from the Semantic Tokens list so all categories render together.
- [x] Reset inherited code-chip styles on token IDs and hex labels; only the actual color swatches retain filled backgrounds.
- [x] Preserve N0ir values, token selection, and search behavior.
- [x] Update the Visualizer guide.
- [x] GitHub Actions run #201 passed 17/17 tests and built 37 pages. Artifact #17372887714 confirms the compact three-column grid, no token-list max-height / overflow scrolling, transparent code labels with no chip styling, retained search mount and preview order, and compiled JavaScript syntax validity. Deploy was skipped.


## Color Visualizer mobile workspace and navbar anchoring

- [x] Collapse the controls / preview workbench into one column at tablet and mobile widths.
- [x] Keep controls in the first row and stack Semantic Tokens, File Manager, Notes, and Music previews directly below.
- [x] Keep the controls panel sticky beneath the Starlight navbar, with a viewport-bounded internal scroll area when necessary.
- [x] Replace the hardcoded top offset with the Starlight `--sl-nav-height` variable for desktop and mobile sticky positioning.
- [x] Add a matching anchor scroll margin to the Color Visualizer section so the navbar does not cover the target.
- [x] Update the Color Visualizer guide with the responsive/sticky behavior.
- [x] GitHub Actions run #215 passed 17/17 tests and built 37 pages. Artifact #17377808016 confirms controls-before-previews DOM order, mobile grid rows 1/2 at <=860px, sticky positioning below the live Starlight `--sl-nav-height` (3.25rem / 3.5rem / 4rem at responsive breakpoints), bounded control height, and anchor scroll margin. Deploy was skipped.


## Color Visualizer compact mobile controls and scrolling repair

- [x] Compact the mobile/tablet settings into a responsive control grid with provider and appearance paired, a compact seed row, and side-by-side slider controls.
- [x] Hide non-essential slider/seed helper copy at mobile/tablet widths to reduce the sticky panel height without removing controls or actions.
- [x] Keep the controls sticky beneath Starlight's responsive navbar height.
- [x] Move constrained-height scrolling to a focusable inner controls region with bounded overflow, touch momentum scrolling, and contained overscroll.
- [x] Preserve one-column controls-first mobile order and the preview stack below.
- [x] GitHub Actions run #221 passed 17/17 Color tests and built all 37 pages. Artifact #17389125906 was inspected: the focusable inner controls region has an explicit `100dvh`-based max-height and `overflow-y:auto`; the sticky wrapper stays below the navbar and does not own scrolling; compact six-/four-column control grids and touch momentum/overscroll are present.
- [x] Merge PR #25 at `4c913f2382f2f50803418b2c4eeb2a2d0a05893e`; post-merge Pages workflow run #222 completed successfully.

Owner clarification (2026-12-21), refined by D-116 (2026-12-24): D-106 is a component-level Material orientation policy. Local orientation follows the full component affine transform; viewport-aligned orientation preserves field direction/axes relative to viewport while Geometry remains the transformed clipping region. Paint anchor and sampling stay component-relative. The component abstraction's final name and exact orientation-context fields/serialization remain open.


## Material and Color typed category contract — D-127

- [x] Define `n0.color.ref(tokenId)` and `n0.color.literal(input)` with the closed 21-token registry and sRGB/straight-alpha literal representation.
- [x] Define the direct 21-role Color output map with both appearances and both precomputed variants.
- [x] Define `n0.material.none()`, `solid(color)`, `linear_gradient(options)`, and `radial_gradient(options)`.
- [x] Define all 25 canonical Surface IDs in the Material output type and preserve exactly `fill` and `opacity` on every record.
- [x] Define synchronous argument validation, closed-world Engine validation, error mapping, Color dependency/reference checks, and portable JSON values.
- [ ] Complete branch review, repository CI, PR merge, and post-merge documentation deployment.


## 2026-12-30 — D-148 Geometry provider ownership correction

M12 is reopened to remove all shape-specific writable properties from the public Geometry facade. App code supplies universal Qt Quick Item sizing/layout inputs; Geometry providers own named profiles, corner/smoothing/border parameters, and the full mapping to N0metry's fixed 25 Surface roles. N0ir's fixture includes rounded and square profiles. A square-only provider can map every role to square without an API change. M12's corrected checkpoint is verified on #52610517331/#52610517318. M10-OD-07 remains a separate provisional numerical-conformance gap.


## 2026-12-30 — D-148 Geometry provider ownership correction

M12 is reopened to remove all shape-specific writable properties from the public Geometry facade. App code supplies universal Qt Quick Item sizing/layout inputs; Geometry providers own named profiles, corner/smoothing/border parameters, and the full mapping to N0metry's fixed 25 Surface roles. N0ir's fixture includes rounded and square profiles. A square-only provider can map every role to square without an API change. M12 must be reverified before M13 starts. M10-OD-07 remains a separate provisional numerical-conformance gap.


## 2026-12-30 — M13 N0ir Color and Material provider checkpoint

- [x] Port the approved N0ir OKLCH/gamut/contrast calculations into the installed QML Color provider; preserve Light/Dark snapshots and all 21 canonical token tint pairs.
- [x] Expose the immutable semantic palette through the public Theme API; keep global Color controls separate from provider defaults.
- [x] Implement one Material definition and factory for each of the 25 canonical Surface roles, covering no-fill, solid, linear-gradient and elliptical radial-gradient paint.
- [x] Consume provider Color values without recalculating them; pair Material and Geometry by the exact same canonical Surface ID.
- [x] Verify Geometry-clipped gradients, alpha/opacity, state presentation, Color snapshots and the linear-light source-over fixture in the installed Qt Quick renderer.
- [x] Qt 6.12.1 QML platform smoke #52812449350 passed 63/63 Qt Quick Test cases and CTest 1/1; docs build #52812449313 passed on implementation head `db5f0f76f8877db75af0918894db14325c85b977`.
- [x] Keep Effects behavior/presets absent because no approved Effects Design Law exists.

M10-OD-07 remains provisional. M14 and M15 are complete; M16 desktop integration is active.

## M14 provider implementation checkpoint — complete (2027-01-01)

The installed Typography, Iconography, Motion and SFX providers are complete and verified behind canonical facades. Qt 6.12.1 QML smoke #53082655613 passed 99/99 Qt Quick tests and CTest 1/1, with expanded M14 provider-source qmllint and qmlformat, source-hidden installed-path verification, real virtual-PulseAudio output capture (727,292 PCM samples; peak 6,165; RMS 466.55), and a separate no-output test (3/3). Documentation build #53082655615 passed on the same implementation head. SFX covers all 89 canonical event IDs with fixed channel mapping, three gains/presets, typed and ordered fallback, WAV override validation/audition/reset, an eight-voice bound and no-device silence. Typography uses generic system font fallbacks; the Iconography registry remains a bounded starter set; Effects behavior remains unavailable until its Design Law is approved. M10-OD-07 remains provisional. **M15 is active; M16 remains gated on M14 and M15 checkpoints.**


## M15 canonical Components, Layouts and Primitives checkpoint — complete (2027-01-02)

All thirteen canonical Components, five Layouts and five Primitives are implemented behind public QML modules. The public guide, installed-provider boundary, component semantics, focus/accessibility, keyboard/pointer behavior, overlay lifecycles, SFX dispatch and visual control paths are covered by the QML test suite. The visual test waits for one shared frame before capturing each control region, retaining image/alpha checks without waiting for nonexistent per-item window frames.

On implementation head ea4462323929bee3d64bf029136228227acb4e6a, [QML platform smoke #53208610175](https://github.com/n0ctanedev/n0metry-ui/actions/runs/53208610175) passed 108 Qt Quick tests and CTest 1/1, with staged installed-path provider tests, QML lint and formatting (77 parsed; 40 curated formatted). The PulseAudio output capture contained 808,278 samples (peak 7,246; RMS 545.69), and no-output fallback passed 3/3. [Documentation build #53208610173](https://github.com/n0ctanedev/n0metry-ui/actions/runs/53208610173) passed. D-149's shared Surface padding alias and regression test are complete. M16 is active; PR #37 remains draft and unmerged for owner review.


## M16 production desktop integration checkpoint — complete (2027-01-02)

The Quickshell consumer and independent Qt Quick application use the canonical public N0metry modules and share the production host configuration/provider model. The standalone Qt Quick application does not depend on Quickshell. Independent engines retain separate runtime/provider objects while receiving the same global configuration/active skin and validated provider override updates. Provider edits are atomically persisted, applied live, propagated through a debounced watcher, rejected without replacing the last valid state when invalid, and recovered after the file is corrected. SFX presets, per-channel gains and event WAV remaps use the persistent host service.

Verification on `3a2c5d039ba20091d2d5aa17bd5b3eb525db37b3`: [Qt 6.12.1 QML platform smoke #53231463856](https://github.com/n0ctanedev/n0metry-ui/actions/runs/53231463856) passed 108 Qt Quick tests and all 5 CTest targets; real PulseAudio capture reached 807,076 PCM samples (peak 12,183; RMS 659.04), and no-output fallback passed 3/3. [Documentation build #53231463989](https://github.com/n0ctanedev/n0metry-ui/actions/runs/53231463989) passed. Physical compositor/multi-display sessions, hardware performance and distribution packaging remain M17 hardening, not implied by offscreen CI.

**Next:** M17 — performance, compatibility, packaging and security hardening. PR #37 remains open and draft pending the owner's final review.
