# N0metry — Master Plan, Vision, Architecture Context & AI Handover

> **CURRENT ARCHITECTURE NOTICE — 2026-12-26:** The owner has directed a full migration to a Linux desktop, Qt Quick and QML-native architecture. The controlling execution plan is [MIGRATION-PLAN.md](MIGRATION-PLAN.md). Mathematical and semantic Design Laws remain implementation-independent wherever their meaning can be stated without a platform; the public application API and runtime are intentionally QML/Qt-dependent. Quickshell is optional desktop-shell integration. This master plan preserves project history: TypeScript/JavaScript Engine, ESM provider roots, `compile(context)`, JSON visual generation, generic renderer separation, and Web-runtime aspirations are superseded and MUST NOT be treated as active requirements. Follow the [Design Law and Runtime Boundaries](/foundations/architecture-boundaries/) and [MIGRATION-BOUNDARY-MAP.md](MIGRATION-BOUNDARY-MAP.md) for the current four-layer model. Preserve approved Geometry, N0ir, Material, token, dimensional, interaction, and accessibility semantics.



## Current Linux/QML architecture boundary (D-131/D-132)

This is the active architecture authority for the migration. N0metry V1 is a Linux desktop + Qt Quick/QML framework. Ordinary Qt Quick applications are first-class consumers; Quickshell is an optional shell-integration target. There is no Web renderer, browser host, portable JavaScript N0metry Engine, JSON visual-generation document, generic renderer-adapter ABI, or cross-framework runtime target.

The architecture has four ownership layers:

1. **Mathematical/semantic Design Laws:** canonical meanings and outcomes, including Geometry, Color/N0ir, Material, Surface/Color roles, dimensions, interaction states, accessibility, typography, iconography, effects, motion, and semantic SFX event meaning. These laws remain independent of QML syntax wherever their meaning can be stated without a platform.
2. **Public QML API and canonical Component definitions:** canonical hierarchical modules, exported types, documented application properties/signals/states, layouts, and stable N0metry facades. The framework/N0metry-owned Component implementation hardcodes an immutable internal manifest of its canonical Surface-role and SFX-event bindings, as defined by N0metry's normative Component semantics. Category providers supply only the Geometry, Material, Color, Effects, Typography, Iconography, Motion or SFX capabilities resolved behind those bindings.
3. **Qt/QML runtime and providers:** QML module loading/registration, provider selection/wiring/lifetime, actual QML types/objects/Components, and Qt Quick rendering. Providers resolve the roles/events already selected by a Component; they cannot replace the Component's semantic bindings.
4. **Linux host/system integration:** persistence, file watching, import paths, installed package locations, process/session services, and shared configuration coordination across independent QML engines.

N0metry selects and wires provider implementations behind stable public facades. Canonical Components internally define which Surface roles and SFX event IDs they use; those bindings are immutable and are not loaded from runtime overrides. Geometry/Material/Color/visual Effects providers resolve the selected roles, and SFX resolves dispatched event IDs into audio playback. SFX packages provide `data.d/` audio assets and event/variant mappings; users may remap any canonical event to a compatible local SFX file. Playback preferences use exactly three fixed channels—Events, Attentions and Response—with All sounds, Events (Events + Attentions, excluding Response), and None presets and one gain control per channel. There are no per-event/per-variant gain controls or fourth N0metry master slider. These presentation settings cannot change Component semantics. Providers supply actual QML objects/types/Components, not JavaScript roots that return serialized category data. C++ is permitted only for justified Qt/Linux host duties and is not a second provider UI language.

Pure mathematical calculations MAY be isolated, tested, or reused by unrelated software. That does not create a supported non-Qt N0metry runtime, a public cross-platform provider ABI, or a Web renderer. Reuse MUST preserve the applicable canonical laws. See [Design Law and Runtime Boundaries](/foundations/architecture-boundaries/) and [MIGRATION-BOUNDARY-MAP.md](MIGRATION-BOUNDARY-MAP.md).

### M12 Geometry provider proof-of-concept — complete (2026-12-29; bounded scope)

M12 implements one symmetric four-corner rectangle profile in the flat N0ir Geometry package at `providers/n0ctanedev.n0ir/Geometry/`, exposed to applications through the public `N0metry.Geometry.Shape` facade. The package has the fixed `Provider.qml` root, metadata, immutable defaults, one public QML export and private `data.d/qml/` math helper. The facade accepts per-instance dimensions, corner extent/power/smoothing, border width/alignment and explicit overrides, including zero. Applications import only `N0metry.Geometry`; they do not know the selected provider. The QML test host loads the staged package and injects the factory/defaults/resolved smoothing baseline. This is a proof harness, not the production provider selector, Runtime, settings persistence or cross-process host.

The proof exercises exact chamfer/circular endpoints, a provisional direct-`Pc` superellipse-like intermediate profile, G1 cubic endpoint tangents, smoothing joins, shared proportional size constraints, exact inward/outward offsets for unsmoothed supported endpoint shapes, invalid/unsupported input rejection and dynamic rendering. QML platform smoke #52584899913 passed on implementation head `0bf8d56cf04ab73763d3aceb0f94d9cb52851398` (46 Qt Quick Test cases, CTest 1/1, staged source-hidden install, lint and formatting). The primary CI runner is Ubuntu 24.04 x86_64 with an Intel Xeon Platinum 8370C, four logical CPUs, Qt 6.12.1, CMake 3.31.6, Ninja 1.13.2 and GCC 13.3.0. Software/offscreen measurements were 10 ms for both static render cases, 202 ms for the 180 ms animation, and 2.299 s median / 2.319 s max for 256 combined property regenerations (about 9 ms per shape regeneration). This is evidence for the documented CI software path only; multiple simultaneous shapes and physical GPU/window-system sessions remain M17 hardening work.

M10-OD-07 remains open. The intermediate profile, smoothing range/construction, G1 residual proposal, sampled curve tolerance and path precision are implementation proposals, not frozen canonical law. G2 is not claimed; the sample-based cubic deviation is not a certified global/Hausdorff bound. True parallel offsets are limited to unsmoothed circular endpoints and non-degenerate chamfers; intermediate/smoothed border offsets and general compound/hole/self-intersection/disconnected-component topology are unsupported or rejected. No full Geometry conformance is claimed and no native C++ geometry was introduced. The public facade/test proof and open questions are documented in the Geometry Design Law, provider-module contract and QML runtime contract.

**Next:** M13 — N0ir Color and Material/Effects providers, only after owner review of this bounded Geometry proof and the M10-OD-07 proposals.

### Owner-directed extension recorded 2026-12-26 (D-134/D-135)

The active provider model has **eight** categories: Geometry, Material, Color, Effects, Typography, Iconography, Motion and SFX. SFX is the audio-feedback provider, distinct from visual Effects and Motion. Every QML implementation backing a canonical Component hardcodes its Surface-role and SFX-event bindings exactly as required by N0metry's semantics, as part of the framework/N0metry-owned Component implementation. The detailed event catalogue covers pointer hover/press/release/click/drag/scroll; keyboard key down/up/repeat/shortcut/navigation; gamepad; control lifecycle; toggle/check/select/value/edit; overlays/menus; feedback/notifications/operations. Typed variants distinguish input source, pointer device/type/button, keyboard kind/key class/key identity, gamepad button, gesture, control kind/role and state transition. Provider packages ship `data.d/` audio assets with event/variant mappings; users may remap any event to a compatible local SFX file. Playback settings use the fixed Events, Attentions and Response channels, with All sounds, Events (Events + Attentions, no Response), and None presets and exactly one volume gain per channel. There are no per-event/per-variant gain controls or per-event enable matrices. Provider-side fallback, cue composition, rate limiting, coalescing, priority and voice/overlap behavior remain implementation policies. These settings customize audio presentation only and cannot change event identity, trigger phase, dispatch conditions, channel assignment or Component binding manifests. Typed events never carry entered text, passwords, raw key text/scan codes, URLs, pointer coordinates or accessibility text; N0metry is not a keystroke logger. Installed package defaults remain immutable. See D-134/D-136/D-137/D-138.



### Owner-directed SFX playback model recorded 2026-12-27 (D-138)

The SFX provider package supplies default sound files through its category `data.d/` directory and maps those files to immutable canonical event IDs/typed variants. A user may remap any canonical event to a compatible local SFX file without changing the event binding. Every event is assigned to exactly one of three fixed volume channels: **Events** (buttons, clicks, actions and verification), **Attentions** (notifications, alerts, dialogs and popups), or **Response** (keyboard typing, hover/focus and other cosmetic feedback). The only N0metry gain controls are one per channel. Presets are **All sounds** (all three channels), **Events** (Events + Attentions, excluding Response), and **None** (all off). Per-event and per-variant volume controls, per-event enable matrices and a fourth master-gain control are excluded. See D-138.

The owner-approved M05 public API baseline (D-139) includes DialogSurface, SidebarSurface and FloatingPanelSurface primitives, plus Dialog, Sidebar, FloatingPanel, Menu and MenuItem semantic Components. These types reuse the existing 25 Surface roles; specialized surface primitives do not add role IDs or own overlay interaction semantics. The framework/N0metry-owned Component implementation carries each Component's immutable role/event bindings. The exhaustive thirteen-Component Surface-role/SFX-event/trigger/variant/channel inventory is recorded in Section 3.5.1 of [Public Component and Primitive API](src/content/docs/foundations/component-api.mdx), audited against the canonical catalogues and D-137/D-138, and checkpointed on PR #37. M05 is complete. M06's owner-approved flat QML package contract (D-141) is now complete and CI-verified: a real Material fixture at `providers/n0ctanedev.n0ir/Material/` is loaded from the staged installation via `Provider.qml`, with flat `qml/` exports, private `data.d/qml/` helpers, single-source metadata/default ownership, and stable-facade instantiation. QML platform smoke #52364716810 passed the source-hidden installed-path test and CTest 1/1; docs build #52364716803 passed on head `b1f0e5b332b2c0c6f31c85adb4362c40207253c2`. This remains test-fixture evidence, not a production provider/runtime implementation. D-142 clarifies that each canonical `n0.sfx.*` token is one distinct event identity; the SFX provider maps that exact token to an audio-file path, while the private Engine dispatcher and shared playback service own execution. M07 is active and owns runtime composition, automatic Surface-role resolution and Engine SFX dispatch. See D-134, D-135, D-137, D-138, D-141 and D-142; D-139 records API-baseline approval.

### Owner-directed M06/M07 contracts recorded 2026-12-29 (D-141/D-142)

The flat provider package layout is now approved and tested: `providers/<owner>.<pkg_group_name>/<pkg>/Provider.qml`, `metadata.json`, `defaults.json`, `qml/` and `data.d/`. The root is loaded by file URL; local directory imports expose flat provider QML files and private helpers. Metadata owns identity/dependencies and defaults.json owns installed values. The M06 Material package proof passed Qt 6.12.1 QML smoke #52364716810 (including a source-hidden installed-path CTest 1/1) and docs build #52364716803.

Every semantic Component is N0metry/framework-owned and carries an immutable binding manifest: one canonical Surface role per internal visual region and exact SFX event tokens/triggers/context. A Surface role automatically resolves the active Geometry and Material provider implementations, with Material consuming Color values when required. Each canonical `n0.sfx.*` token is one distinct event identity; the selected SFX provider maps the exact token to a package audio-file path (and may support typed variants), while a user override maps the same token to a compatible local file. A private Engine dispatcher receives the event token and a shared playback service performs audio playback. These are the owner-approved M07 runtime responsibilities; production implementation remains on the sequential migration roadmap.

### M07 runtime and dispatch — complete at design/test-contract level (2026-12-29)

The M07 contract is documented in [QML Runtime, Provider Composition and SFX Dispatch](src/content/docs/foundations/qml-runtime-and-dispatch.mdx). Each `QQmlEngine` owns its provider snapshot, Surface resolver, SFX dispatcher and shared-per-engine playback service; shared Linux host services distribute validated settings/configuration snapshots without sharing live QML QObjects across engines. Provider changes are candidate transactions that preserve the last-known-good snapshot on failure. Each canonical Surface role resolves Geometry and Material factories through one matching role/export key. Each `n0.sfx.*` token is one distinct event identity and the SFX provider maps that exact token to a file path; same-token user overrides change only the path. The test-only M07 fixture passed QML smoke #52367798089 and docs build #52367798147 on current head `0e79012a4e4c9e2b29cb18a54789bdbecbb1b51c`. It proves provider switching, rejection rollback, same-role factory pairing and Component-originated dispatch to a mock shared playback service. The M07 playback service is mocked and that proof does not claim actual audio output or a production Engine. M14 subsequently implemented and installed-path verified the SFX provider and real Qt Multimedia playback; production persistence and cross-process host integration remain M16.

### M08 global/provider configuration — complete at contract/test-proof level (2026-12-29)

The normative contract is [Global Configuration and Provider Settings](src/content/docs/foundations/configuration-and-settings.mdx), with D-144. Global configuration is stored at `~/.local/share/n0metry/global.json`; provider settings are stored separately at `~/.local/share/n0metry/<owner>.<pkg_group_name>/<pkg>.json`, resolved over immutable installed `defaults.json`. Global appearance/Color inputs are N0metry-owned and read-only to providers. Provider `settingsMetadata` describes setting schemas only and never duplicates default values. The SFX settings retain Events/Attentions/Response, exactly three gains, All sounds/Events/None presets and same-token user event-file remaps; installed event mappings/assets remain in provider `data.d/`.

The contract defines strict schema/version validation, explicit migrations, invalid-file recovery, owner-only permissions, locked atomic writes, last-valid publication and cross-process/cross-engine notification without a mandatory daemon. The test-only M08 fixture creates two independent `QQmlEngine` instances with distinct adapters, publishes one valid global snapshot update, and verifies both observe it; an invalid appearance update is rejected with an actionable diagnostic while both engines retain the last valid revision. This is not a production persistence/file-watching service or Settings UI. Production host integration remains M16; the M14 SFX backend is implemented and verified; hardening remains M17. Qt 6.12.1 QML platform smoke #52472991084 and documentation build #52472991112 passed on `315963a37c96411a26b3557b9d4d57b862301e36`; M08 is complete and M09 package/skin/trust/lifecycle specification is active.


### M09 provider packages, skin compositions and lifecycle — complete (2026-12-29)

The proposed QML-native package/lifecycle contract is [Provider Packages, Skin Compositions and Lifecycle](src/content/docs/foundations/provider-packages-and-skin-lifecycle.mdx), recorded in D-145. Provider groups contain a subset of the eight independently versioned category packages and are described by provider-group.json; each category retains the M06 flat Provider.qml/metadata.json/defaults.json/qml/data.d layout. Skin packs use a separate skin.json with one exact package/version/API reference per canonical category. The runtime resolves complete eight-category compositions and acyclic category dependencies before activation. Users may deconstruct a skin, replace categories and save custom compositions under ~/.local/share/n0metry/skins/ without changing installed packages or copying provider settings.

V1 discovery is restricted to system package roots. The OS package manager owns installation/authentication/transactions; the host validates root ownership, path containment, manifests and QML roots. Provider QML is trusted executable code, not a sandbox. Update/removal, last-known-good handling, dormant missing references and explicit-only orphan settings cleanup are documented. SFX package mappings remain exact-token and data.d-contained; the packaged low-latency profile is WAV/PCM mono/stereo with 48 kHz recommended and active-backend MIME validation. Documentation build #52474159471 and Qt 6.12.1 QML platform smoke #52474159553 passed on candidate head `772f6736f8d5697f33acbc227a5f68f40ad98f25`. The new route was generated and each internal foundation target was verified. M09 is checkpointed complete; M10 design-law reconciliation is active. This is a specification milestone only, not production package installation/loading or audio playback.

### M10 Design-Law / QML reconciliation — complete (2026-12-29)

**M10 complete:** the working matrix is [M10-DESIGN-LAW-RECONCILIATION.md](M10-DESIGN-LAW-RECONCILIATION.md). It classifies all thirteen M10 domains plus cross-cutting performance and provider/configuration boundaries. D-147 records the owner's choices: software scene-graph rendering is a reduced/basic fallback; missing effects use hybrid degradation; every canonical Color token publishes provider-computed `tint1` and `tint2` in Light/Dark; Runtime exposes read-only accessibility context while the Color provider owns color contrast/accessibility adaptation; numeric target/focus geometry is deferred to platform-independent Design Laws. The Color/Material laws, configuration and N0ir Visualizer use the tint-pair model. Documentation build #52485640714 and Qt 6.12.1 QML platform smoke #52485640762 both passed on head `5a4b60c516e30d3380b7e9ac8b9870a10c758970`.

### M11 Native QML build/module foundation — complete (2026-12-29)

The root CMake project and `linux-qt-6.12` Ninja preset build nine versioned 1.0 public URI packages under `src/qml/N0metry/`. They are plugin-only module shells with no placeholder product APIs; application-facing types are added only by their later implementation milestones. Test-only Probe/Stack/Palette modules use `N0metry.Test.*` URIs, and the private test Runtime target is distinct from the public `N0metry.Runtime` module.

Qt 6.12.1 CI installs the public packages and provider fixtures, removes the build-tree public module copies and ProviderSupport module, hides the two provider source roots, then proves that all public URIs and the existing flat provider packages still load from the staged install. `qmllint` and `qmlformat` validation pass. Final M11 QML platform smoke [#52534360189](https://github.com/n0ctanedev/n0metry-ui/actions/runs/52534360189) and docs build [#52534360217](https://github.com/n0ctanedev/n0metry-ui/actions/runs/52534360217) passed on `f8dcf2aeaac228bdc3f2642d99140d9f7b5788f3`; CTest reported 1/1 passed. M11 establishes the build/test foundation only; it does not claim production Components, a provider selector or the production Runtime. **M12 Geometry provider proof-of-concept is complete; M13 is next after owner review.**


The remaining sections preserve earlier project history. Any conflict between an older proposal and this boundary is resolved in favor of D-131/D-132 and MIGRATION-PLAN.md.

> **Purpose:** This is the comprehensive project-context file for N0metry. It preserves the vision, rationale, accepted decisions, technical direction, design requirements, deferred ideas, open questions, documentation plan, and execution order discussed with the project owner. It is written so a future human or AI agent can continue the work without reconstructing the conversation.
>
> **Status:** Living master plan. This file is a detailed planning and handover source, not yet the final normative design specification.
>
> **Last consolidated:** 2027-01-02 (M01–M15 complete and checkpointed; M16 Quickshell and independent Qt Quick application integration active; D-141/D-142 provider and Component contracts, D-144 configuration, D-145 package/skin lifecycle, D-147 owner decisions and M12–M15 implementation checkpoints verified; legacy architecture sections retained for historical context)  
> **Project:** N0metry  
> **Owner / canonical governance:** N0ctaneTeam  
> **Repository:** https://github.com/n0ctanedev/n0metry-ui  
> **Merged foundation PR:** PR #2 (merged 2026-12-16; merge commit `345eaea1df5f17b25ec9cab0eebfe623b057cdad`).  
**Latest workflow PR:** PR #3 — merged into `main` on 2026-12-16 at merge commit `c0bc316f1f78fc18837a3e191d461bd97a421690`.  
**Latest completed design-law PR:** PR #4 — Dimensions and Spacing draft, merged into `main` on 2026-12-16 at merge commit `bc5fcee508fc48fb2f986a3652d4d9451048d055`.  
**Latest merged Visualizer UI PR:** [PR #20 — fix: compact Semantic Tokens into a single-screen grid](https://github.com/n0ctanedev/n0metry-ui/pull/20), merged on 2026-12-20 at `a5a73ee90371021f8993a8a73ccf72de801b9c49`; its Pages deployment succeeded. **Latest governance PR:** [PR #21 — docs: auto-merge PRs after successful CI](https://github.com/n0ctanedev/n0metry-ui/pull/21), merged on 2026-12-20 at `bb95e9c3d9ffcd0e08d273f739ffa36b24153b0b`. **Latest merged Surface law PR:** [PR #23 — support tokenized Surface colors and dual gradient interpolation](https://github.com/n0ctanedev/n0metry-ui/pull/23), merged at `03162e20e748169e109c64b36c4d4c067c817e44`. **Latest merged Visualizer layout PR:** [PR #24 — mobile one-column layout and navbar-aware sticky controls](https://github.com/n0ctanedev/n0metry-ui/pull/24), merged at `1c042d88d5a1560f81bc757a8e9ca2e4493f2c5d`; post-merge Pages workflow #219 passed. **Latest merged Visualizer mobile-controls follow-up:** [PR #25 — compact mobile Color controls and repair scrolling](https://github.com/n0ctanedev/n0metry-ui/pull/25), merged at `4c913f2382f2f50803418b2c4eeb2a2d0a05893e`; PR CI #221 passed 17/17 tests, built 37 pages, and artifact #17389125906 was inspected; post-merge Pages workflow #222 passed. PRs #13–#25 are historical and merged; no Visualizer UI follow-up is currently active.  
**Latest completed architecture PR:** [PR #5 — docs: define the N0metry base architecture](https://github.com/n0ctanedev/n0metry-ui/pull/5) (merged into `main` on 2026-12-16 at `1d219c37ea9870fb5702fa94cde644f4dd7e2464`).  
**Latest completed Geometry/color-law PR:** [PR #6 — docs: approve geometry and color generation directions](https://github.com/n0ctanedev/n0metry-ui/pull/6), merged into main on 2026-12-17 at `b8d22b0e82ca8aa9b4b05938a67d5fa31dc8e4ae`.  
**Latest brand follow-up:** [PR #9](https://github.com/n0ctanedev/n0metry-ui/pull/9) merged on 2026-12-18 at `2f839e8657715d54d77a74d0f409fe6c91561907`. The previous Color Visualizer rebuild on `fix/real-color-visualizer` is historical; its later Neon/multi-app follow-up was merged in PR #11.

---

# 0. How to use this file

## 0.1 Why this file exists

N0metry has a broad vision and several connected architectural ideas. A future contributor must understand more than a list of TODOs. They need to know:

- What the project is trying to become.
- Which decisions came directly from the owner.
- Why the system is being designed in a particular way.
- How design laws relate to layers, skins, the engine, configuration, and renderers.
- Which technologies are current choices and which are only future possibilities.
- Which parts of the specification are already drafted.
- What remains unresolved.
- What must happen next, and in which order.
- What must not be implemented prematurely.

This document deliberately keeps substantial context and rationale. Do not shorten it merely to make it look cleaner. Later, the detailed material will be transformed into smaller, focused, human-friendly documentation pages.

## 0.2 Document hierarchy

The repository uses several files with different responsibilities:

| File / location | Responsibility |
|---|---|
| N0METRY-MASTER-PLAN.md | Full project context, vision, rationale, decisions, detailed plan, open questions, sequencing, and handover. |
| AGENTS.md | Operational rules for AI agents and contributors. It MUST direct agents to this master plan first. |
| PROJECT-STATE.md | Concise snapshot of the current phase, current task, and immediate blockers/open questions. |
| DECISIONS.md | Durable decision register, including accepted, provisional, deferred, and superseded decisions. |
| ROADMAP.md | Ordered execution milestones and checklists. |
| VISION.md | Short public mission and long-term direction. |
| README.md | Public repository introduction and links to documentation. |
| src/content/docs/ | Human-facing architecture, design laws, guides, and stable references. |

The master plan is the main handover source. The public design specifications under src/content/docs/ will become the normative source for conformance after each domain is reviewed and approved.

When two files conflict:
1. Identify the exact conflict.
2. Check the latest owner-approved decision and this master plan.
3. Check whether one statement is explicitly marked superseded or deferred.
4. Do not silently choose an interpretation when owner intent is unclear.
5. Record the resolution in DECISIONS.md and update affected files.

## 0.3 Decision-status vocabulary

Use these labels:

- **Agreed:** explicitly accepted by the project owner.
- **Agreed direction:** the direction is accepted, but a precise formula, schema, version, or implementation detail is still open.
- **Draft:** documentation exists but needs owner review.
- **Proposed:** suggested by an agent and not yet accepted.
- **Open:** no final decision exists.
- **Deferred:** intentionally postponed to a later phase/version.
- **Superseded:** an earlier proposal or decision has been replaced.

Do not convert an agent recommendation into an accepted owner decision merely because it is present in a previous draft.

## 0.4 Normative language

The final design specifications should use:

- **MUST / MUST NOT:** mandatory conformance requirement or prohibition.
- **SHOULD / SHOULD NOT:** strong recommendation; an exception requires a documented reason.
- **MAY:** permitted but optional behavior.

Use normative language consistently. Do not use MUST for an unresolved idea.

---

# Part I — Vision, purpose, identity, and scope

## 1. What N0metry is

N0metry is a unified, modular desktop UI design ecosystem. It is intended to give Linux desktop applications one consistent visual language and shared design foundation, while allowing users and community creators to transform the overall appearance through installable skins and independently developed visual providers.

The ambition is comparable in ecosystem scope to Android's system-wide UI consistency and theming model, adapted for desktop applications and given a distinct futuristic / Sci-Fi identity.

N0metry is not merely:

- A Qt stylesheet.
- A QML component collection.
- A Quickshell theme.
- A Tailwind preset.
- A set of SVG assets.
- A single fixed visual theme.
- A collection of widgets that each implement their own independent styling.

N0metry is intended to include:

1. A framework-independent design specification.
2. Canonical design laws and shared terminology.
3. Modular visual providers (also called layers).
4. Installable skins composed from providers.
5. A central engine that validates, calculates, combines, and compiles providers.
6. One global N0metry UI configuration and a central configuration-management system.
7. A settings application that discovers active category-layer options from metadata.
8. Reusable visual primitives and semantic components.
9. Platform renderers, initially Qt / Qt Quick and Quickshell.
10. A community extension ecosystem governed by stable contracts.

The design system's laws must be independent from the technology used to render them.

## 2. Ownership, governance, and openness

- Project name: **N0metry**.
- N0ctaneTeam owns and governs the canonical design laws, official specifications, and engine-owned contracts.
- Anyone should be able to use N0metry and develop compatible applications, skins, providers, effects, icon packs, and other extensions.
- Community creators should be able to publish independently developed visual layers.
- N0ctaneTeam decides what enters the canonical design laws and engine contracts.
- New canonical primitives, canonical output variables, output semantics, and design laws must be proposed through pull requests and reviewed.
- A community layer may implement a new visual treatment using existing contracts without needing to change the core specification.
- A request that actually changes the shared vocabulary or canonical contract requires a core specification change.
- The system must be extensible without allowing applications and providers to fragment the shared visual language.

The goal is openness of use and extension, with centralized governance of the canonical rules.

## 3. Design philosophy and visual identity

### 3.1 Functional first

Functionality, clarity, readability, predictable interaction, and accessibility take priority over decoration.

Visual effects, geometry, typography, and motion must help users understand hierarchy, state, orientation, and feedback. They must not obscure information or make ordinary desktop interaction difficult.

The interface should be futuristic enough to have a recognizable identity, but familiar enough that people can use it naturally.

### 3.2 Desired visual character

The intended look is:

- Sci-Fi / futuristic.
- Geometric and engineered.
- Minimal, but capable of complex, information-dense layouts.
- Neon-capable, with controlled accent lighting.
- Familiar, legible, and practical.
- Strongly consistent across unrelated applications.
- Highly customizable rather than locked to one visual style.

The desired atmosphere was described as dark, minimal yet complex: strong structure and visual identity without unnecessary ornament.

The exact visual reference image is inspiration, not a final specification. Design laws must be written in measurable, reusable terms.

### 3.3 Modular appearance

Appearance must not be hardwired into all components.

The same semantic component should be able to adopt different Geometry, Material, Color, and Effects treatments by changing the active category layers and their configuration.

Potential visual directions include:

- Faceted / chamfered geometry.
- Glass / translucent surfaces.
- Solid surfaces.
- Rectangular geometry.
- Rounded geometry.
- Neon or restrained effects.
- Alternate color palettes.
- Alternate motion and iconography.

These are examples, not a finalized list of official provider packages or skin names.

A user or creator should be able to replace one layer without rewriting components or replacing unrelated layers.

### 3.4 Light and dark

Both light and dark appearances are first-class. Neither is an afterthought.

The Color Provider must produce coherent semantic values for both modes. Material, effects, and typography must remain legible in either mode.

### 3.5 User customization

Users should be able to adjust global properties exposed by the active category layers, including:

- Selected skin.
- Selected provider for each category.
- Provider-specific geometry settings.
- Surface and material settings.
- Color inputs and calculation controls.
- Effect availability and quality.
- Font family and font sizing.
- Spacing / density.
- Global UI scaling.
- Accessibility settings.
- Motion preferences.

Customization must stay within canonical contracts so all compatible applications continue to look and behave as one ecosystem.

---

# Part II — Scope and platform strategy

## 4. V1 scope

V1 targets a **Linux desktop ecosystem**.

Initial rendering targets:

1. **Qt / Qt Quick** for reusable primitives and independent desktop applications.
2. **Quickshell** for desktop-shell integration using QML / Qt Quick.

The same mathematical and semantic Design Laws should govern both; this does not make the Qt/QML runtime or application API framework-independent.

The project owner wants to build independent desktop apps using N0metry and also consume the same system from Quickshell QML.

The exact division between Qt Quick-only components, Qt Widgets support, and any adapters is not yet settled. Do not assume Qt Widgets is a mandatory V1 target without a later decision.

## 5. Historical pre-migration proposal — Web implementation (superseded; not a runtime target)

This section records an earlier proposal only. Under D-131/D-132, a Web library/browser host is not a deferred N0metry V1 runtime; it is outside the current product architecture. The Astro/Starlight project is the documentation website, not a N0metry renderer.

Mathematical and semantic Design Laws remain independent of QML wherever meaningful, but this does not create a cross-framework runtime or promise a later Web renderer. Any new platform target requires an explicit owner-approved architecture revision and migration-plan update.

## 6. Specification before implementation

This order is mandatory:

1. Establish the full design philosophy and architecture.
2. Define all design-law domains.
3. Resolve cross-domain dependencies and contradictions.
4. Review and approve the V1 design specification.
5. Define provider contracts and engine architecture.
6. Map laws and contracts to Qt / Qt Quick / Quickshell.
7. Only then begin the platform libraries and engine implementation.

**A design rule is not a Qt library.** The rule is the source of truth; code must be written according to that rule.

Do not begin building Qt/QML primitives just because a draft geometry or component page exists.

---

# Part III — Design laws: all expected domains

## 7. The full design specification

The public design specification should eventually cover:

1. Core philosophy and normative language.
2. Terminology.
3. Visual foundation and design tokens.
4. Geometry.
5. Dimensions, spacing, density, and scaling.
6. Color.
7. Surface roles and Materials.
8. Effects and rendering quality.
9. Typography.
10. Iconography.
11. Motion and animation.
12. Primitives and semantic components.
13. Interaction states and behavior.
14. Accessibility.
15. Performance and rendering constraints.
16. Provider and skin conformance requirements.

These domains are separate but related. Their rules must agree:

- Geometry depends on dimensions and spacing.
- Surfaces depend on geometry and color.
- Effects depend on materials, shape boundaries, and rendering capabilities.
- Components combine geometry, surface, effects, typography, and interaction.
- Accessibility constrains color, typography, sizing, focus, motion, and interaction.
- Performance limits the quality and cost of effects.

The system should not have unrelated one-off values in each domain where a shared token or formula is appropriate.

## 8. Geometry system

Geometry is a signature part of N0metry and needs a complete, framework-independent definition.

### 8.1 Canonical renderer-independent shape construction

The canonical Geometry representation is an engine-owned, renderer-independent shape/path model. A shape consists of one or more ordered contours, each an ordered sequence of typed segment records. Filled contours MUST be closed. Explicitly designated stroke-only roles MAY use open paths.

The canonical compiled segment kinds are Move, Line, Bezier, Arc, and Close. Bezier records represent quadratic or cubic curves with their required control points and endpoint. Arc records contain X/Y radii, axis rotation, large-arc flag, sweep flag, and endpoint. Exact field names, serialization, and schema versioning remain open. Smooth Bezier input commands normalize to ordinary Bezier records with resolved control points; horizontal/vertical line commands normalize to Line records.

Input MAY use absolute or relative path commands. Before canonical compilation, relative coordinates MUST be resolved so every point, control point, and Arc endpoint is absolute in its applicable shape-local coordinate frame. Canonical compiled paths MUST NOT retain relative command forms. Every filled contour MUST contain an explicit Close record; missing closure is invalid and MUST NOT be silently inferred.

Every path coordinate, control point, radius, and dimensional path value MUST use shape-local N0metry Units (nu). The coordinate frame uses a top-left origin, positive X to the right, and positive Y downward. Final bounds are computed after the complete transform stack. The top-left of the final outer bounds of the complete compound shape MUST be normalized to (0,0) using a final shape-root translation, without flattening child path/group transforms.

The canonical model MUST support renderer-independent affine transforms for translation, scaling, rotation, and shear. Transform data remains attached to its relevant shape/path group and MUST NOT be flattened prematurely. The canonical convention uses column vectors and parent-first composition:

The canonical composition is `M_total = M_parent × M_local`, with local transforms applied first.

The local transform therefore applies first, followed by the parent transform. Exact matrix/record fields remain open.

Negative scaling MAY reflect geometry. After the complete transform stack, contour winding MUST be normalized to the canonical orientation while preserving outer, hole, and nested-island roles. Winding correction MUST NOT require flattening the retained child transform hierarchy.

Filled compound shapes MUST use the non-zero winding fill rule. Each top-level outer contour MUST wind clockwise; nested hole contours MUST wind counter-clockwise; islands within holes MUST wind clockwise. Winding MUST alternate at every nesting level, and any valid nesting depth is supported.

Elliptical-arc commands MUST expose X/Y radii, axis rotation, large-arc flag, sweep flag, and endpoint. If either radius is exactly zero, the arc MUST resolve to a straight Line to its endpoint. Negative radii are invalid and MUST be rejected, not absolutized or clamped.

SVG import/export covers path geometry and compound contours only. SVG paint, styling, gradients, filters, masks, and material semantics are outside Geometry. During import, non-geometry SVG attributes MUST be ignored and reported through structured diagnostics. Unsupported geometry MAY be converted only when equivalence to the canonical model is reliable. Otherwise the import MUST be rejected with a clear diagnostic; unsupported elements MUST NOT be silently skipped, and partial imports MUST NOT be published.

Geometry Providers submit structural values through the engine-owned contract; they MUST NOT redefine canonical primitives or publish renderer-specific path data. The exact typed fields, command/transform serialization, normalization metadata, SVG mapping, diagnostic schema, and numeric path/contour tolerances remain open.

### 8.2 Primary shape-pattern families

Three shape-pattern families have been established.

**A. Four-corner treatment**

All four corners receive the same selected corner treatment. Intended examples: windows, panels, and large containers.

**B. Opposing-corner treatment**

A diagonally opposing pair is treated. Supported pairings:
- Top-left and bottom-right.
- Top-right and bottom-left.

Intended examples: buttons, handles, and toggles.

**C. Slanted-edge treatment**

Opposing edges are slanted in a left/right or top/bottom orientation. Intended examples: tabs, banners, and selected navigation/panel shapes.

Notches are not Geometry edge or path features. The owner has reserved Frame as a separate future concept; its purpose and relation to Geometry will be defined in a later discussion.

These are shape-pattern roles, not separate component renderers.

### 8.3 Fixed chamfer angle

The canonical chamfer/slant angle is **45 degrees**. The owner selected a fixed 45-degree angle instead of arbitrary configurable angles. Providers MUST NOT silently turn it into an unrestricted angle property.

### 8.4 Shared shape-pattern settings

By default, all corners belonging to the same selected shape pattern share the same radius/extent, corner power, and smoothing value. This preserves symmetry and uniformity. A different treatment requires an explicit, standardized shape-role or profile rule; providers MUST NOT introduce incidental per-corner variation.

### 8.5 Canonical corner-power morph

Corner power is normalized to \(0\leq P_c\leq1\) and follows one canonical N0metry rule shared identically by every Geometry Provider.

The progression is linear:

\[
t=P_c
\]

No easing, nonlinear remapping, or provider-specific response curve is permitted. Equal changes in power represent equal changes in the canonical morph parameter.

The endpoints are exact:

- \(P_c=0\): exact 45-degree chamfer; radius/extent controls the chamfer span along adjacent edges.
- \(P_c=1\): exact circular arc; for a 90-degree corner this is an exact quarter-circle of radius equal to the corner radius/extent.
- \(0<P_c<1\): an intermediate profile on the same continuous cut-to-round morph, with the same radius/extent parameter.

The outline MUST change continuously and progressively. It MUST NOT switch between discrete presets or introduce discontinuous geometry jumps. The single radius/extent input MUST retain one size meaning throughout the morph.

The exact correspondence between endpoint shapes and intermediate path/curve data remains open, but the canonical construction MUST use \(t=P_c\) and preserve the exact endpoints. A provider MUST NOT define a private alternative morph.

### 8.6 Smoothing and corner-join continuity

Smoothing controls only how a corner treatment joins its adjoining edges. It MUST NOT alter corner power, remap the morph, or change the meaning of radius/extent.

One system-wide smoothing default applies across compatible applications. Explicit canonical semantic-role overrides MAY be defined where needed. Providers MUST consume the resolved default/role value and MUST NOT silently substitute a provider-local default. The exact range, response curve, and curve-construction algorithm remain open.

Joins MUST achieve curvature continuity (G2) where geometrically feasible. Where a valid G2 join cannot be achieved without violating the canonical profile or creating invalid geometry, at least tangent continuity (G1) is required. A provider MUST NOT emit a visible tangent kink. Exact feasibility tests and numeric tolerances remain open.

### 8.7 Radius/extent, zero behavior, and proportional constraints

Corner radius/extent is the one size parameter for cut, intermediate, and rounded forms. At power 0 it controls the 45-degree chamfer span; at power 1 it is the exact circular-arc radius.

A radius/extent of zero produces an exact sharp 90-degree corner: no chamfer, no rounding, and no smoothed corner treatment. Corner power has no visible effect at zero extent. Providers MUST NOT substitute a hidden minimum.

Requested geometry that exceeds valid local shape bounds MUST be constrained automatically. The system MUST apply one common reduction factor to the smallest affected shared geometry group, preserving its relative proportions and shared values. It MUST NOT independently clip or distort one side. The exact bound calculation and factor-selection algorithm remain open.

### 8.8 True inward offsets and inner geometry

Inner paths are derived from true inward parallel offsets of their source boundaries. There is no active scalar inner-corner-radius formula. The requested inset is an offset distance in the resolved dimensional state; resulting local curves and corner geometry come from the offset path itself.

Every boundary is offset toward the filled region: outer boundaries contract into the filled shape, while hole boundaries expand into the hole. At regular boundary points, this follows the inward normal perpendicular to the local tangent. At corners/intersections, offset curves are intersected and trimmed to preserve the mathematically true parallel offset; Geometry MUST NOT add an unrelated round, bevel, miter, or corner-power join treatment.

Exact analytic representations MUST be retained where the offset can be expressed exactly by the canonical model. Otherwise, adaptive curve approximation MUST satisfy a geometric maximum-deviation bound measured in nu, with both absolute and scale-relative components. Exact numeric tolerances and their combination rule remain open.

When an offset self-intersects in a concave region, the intersecting curves MUST be split into regions. Regions MUST be classified using the non-zero winding fill rule and valid boundaries reconstructed. If an inset creates multiple disconnected non-empty filled components, every component MUST be preserved as an additional outer contour in the same compound shape. No smaller valid component may be discarded. A hole is removed only when the mathematical offset closes it; remaining valid contours are preserved. The candidate geometry MUST be rejected only when no valid region remains.

An oversized inset MUST be proportionally reduced to the largest valid local value and then validated. When the inset or other constrained features share a geometry group, the common reduction factor applies to the smallest affected shared group, preserving proportions and shared values.

**Historical D-043 note:** The earlier scalar inner-radius clamp remains in the decision register as historical context only. D-067 supersedes its active use. It MUST NOT calculate, clamp, or override true offset-derived inner geometry.


### 8.9 Geometry scaling

Geometry consumes the shared dimensional model. Global UI scale applies once; density applies only to roles explicitly classified as density-adjustable; text scale does not become an undocumented geometry multiplier; renderer/display conversion occurs at the rendering boundary. Geometry Providers MUST NOT reapply global scale or density.

The exact scaling formulas, vector normalization, and behavior under content-fit constraints must remain coordinated with Dimensions and Spacing.

### 8.10 Tentative component roles

These mappings were discussed as defaults, not immutable implementation requirements:

| Component role | Intended shape pattern |
|---|---|
| Window | Four-corner treatment |
| Panel / container | Four-corner treatment |
| Button | Opposing-corner treatment |
| Handle | Opposing-corner treatment |
| Toggle | Opposing-corner treatment |
| Tab | Slanted-edge treatment |
| Banner | Slanted-edge treatment |

Exact pairing and orientation for each semantic component remain to be decided in the component/geometry contracts.

### 8.11 Stroke geometry and material ownership

Geometry owns the canonical stroke/frame/border region, cap and join shape construction, and alignment. Material paints the Geometry-defined region associated with the same canonical Surface role. V1 caps are butt, square, and round. V1 joins are miter, bevel, and round; miter joins MUST use a finite bounded miter limit and MUST NOT create unbounded spikes. The numeric miter limit and exact over-limit fallback behavior remain open. Strokes are centered by default; explicit semantic roles MAY request inside or outside alignment. Stroke-join styles MUST NOT be used for true offset-curve intersections.

## 9. Dimensions, spacing, density, and scaling

The layout system is based on the mathematical N0metry Unit (`nu`), approved by the owner on 2026-12-16 (D-031). One `nu` has the nominal magnitude of one screen reference pixel; it is not a physical device pixel. The supported Qt Quick/QML runtime maps it into Qt device-independent logical coordinates, while the Linux display/session pipeline performs physical-pixel conversion exactly once. No Web or alternative-renderer mapping is part of the active runtime.

The owner approved the following dimensional model on 2026-12-17 (D-032–D-035):

- **D-032 — Spacing:** a 4-\`nu\` primary rhythm, a 2-\`nu\` half-step, and shared values from 0 through 128 \`nu\`; 1-\`nu\`/fractional corrections are reserved for optical or measured exceptions rather than a competing spacing grid.
- **D-033 — Density:** Compact = 0.875, Comfortable = 1.000, Spacious = 1.125; density applies only to explicitly eligible spacing/preferred-size roles, not typography, minimum accessible interaction targets, focus minima, stroke widths, corner radii/extents, icons, or effect quality.
- **D-034 — Scale composition:** global UI scale = 75%–200% (100% default, 5-point steps); text scale = 100%–200% (100% default, 5-point steps). Apply UI scale once, then density to eligible dimensions or text scale to text metrics, then resolve intrinsic/preferred sizing, accessibility constraints, layout, and renderer conversion.
- **D-035 — Responsive behavior:** reflow/wrap; use an explicit alternate composition; scroll the relevant region; then collapse only secondary non-essential content with a discoverable control. Essential content and actions must not be silently clipped or removed.

The detailed system keeps these concepts distinct:
- Canonical logical dimensions in \`nu\`.
- Global N0metry UI scale.
- Role-scoped density mapping.
- Text-scale/accessibility enlargement.
- Content/intrinsic sizing and minimum/maximum constraints.
- Renderer/display conversion.

Geometry consumes resolved dimensional inputs from this shared model. It does not independently reapply UI scale, density, text scale, or display scale.

Remaining dimensional details:
- Complete semantic token-to-role assignments.
- Numeric component/accessibility target, separation, and focus dimensions.
- Content-fit thresholds and detailed parent/child constraint conflict behavior.
- Fractional precision tolerance and renderer-boundary rasterization rules.



## 10. Color system

### 10.1 V1 Color direction

**Current V1 authority:** N0ir is the built-in default Color provider. It accepts one fully saturated sRGB seed and publishes the 21 canonical semantic Color roles under the locked OKLCH calculation in D-102–D-104. Light and Dark palettes are independently authored; every role publishes both `tint1` and `tint2` in each appearance under D-147. N0ir's current first/second calculation scales remain 1.00 and 0.62 as provider-specific implementation details; they do not define universal tint semantics.

The N0ir calculation pipeline and exact constants, role weights, tone maps, gamut mapping, accessibility guard, defaults, and regression palette are defined in [Color System](/design-laws/color/). D-127's JavaScript/typed JSON output contract is superseded by the Linux/QML-native migration; the exact QML Theme/Color value/property API is finalized by later migration steps.

Color calculations and the relationship between Tint 1 and Tint 2 belong to the active Color provider, not N0metry Runtime. A third-party provider MAY use a different calculation model and MAY publish a tonal pair or two coordinated accents, but it MUST publish the same 21 canonical token IDs with both tint slots for Light and Dark. Material chooses whether to use one tint or both as gradient inputs; it MUST NOT recalculate them. Color providers own color contrast/accessibility controls and may adapt tint outputs using read-only accessibility context exposed by Runtime. Users configure the supported Color-layer inputs; they do not directly edit derived token tints. Wallpaper extraction and advanced wallpaper-driven dynamic Color generation remain V2.

**Historical context:** The 2026-12-17 N0ir/Prism proposal and its two-layer Visualizer experiment are retained in this master plan and the decision record for traceability. The dual-seed Prism prototype is not a current built-in V1 provider requirement. The later four-model experiment selected OKLCH/N0ir; D-100 and D-102–D-104 supersede the early Color proposal where it conflicts with the current V1 contract.

### 10.2 V2 dynamic color engine

A more advanced color engine inspired by wallpaper extraction tools such as Matugen is a V2 goal.

Wallpaper-color extraction and advanced dynamic wallpaper palette generation are explicitly deferred. Do not implement them in V1 or allow them to block the first color provider.

### 10.2.1 Interactive Color Visualizer

The documentation site includes an interactive [Color Visualizer](/design-laws/color-visualizer/) as a development and inspection companion for the built-in N0ir Color provider. It presents the N0ir controls, semantic role values, both appearances, and the provider-computed Tint 1/Tint 2 pair for each token, with application previews and token inspection.

The current N0ir implementation and its calculation tests live in the repository's Color-layer source files. The Visualizer is not a provider runtime and does not change the Engine contract. Its development diagnostics are not fields in the canonical Color provider category output; that output is the closed 21-token map specified by D-127.

The earlier N0ir/Prism comparison implementation, including the dual-seed Prism draft, is historical. The active V1 built-in provider is N0ir, and the Color System law is authoritative for its calculation and output semantics. Do not describe Prism as an active built-in Color provider or revive the old two-provider Visualizer lineup unless the owner explicitly requests a separate future experiment.

### 10.3 Existing N0ctane brand palette

The documentation project's N0ctane theme is the approved current source for N0metry brand colors. Use the actual values from the N0ctane theme in n0ct.config.mjs; do not invent a competing identity palette.

**Dark palette:**

| Token | Value |
|---|---|
| Primary | #F25CFF |
| Secondary | #8C42FF |
| Accent | #00E5FF |
| Surface | #131626 |
| Text | #E6EAF8 |
| Highlight | #2A85FF |
| Highlight text | #080A15 |
| Background | #0B0D17 |

**Light palette:**

| Token | Value |
|---|---|
| Primary | #B72DBF |
| Secondary | #7540CE |
| Accent | #00AFC2 |
| Surface | #FFFFFF |
| Text | #211D32 |
| Highlight | #286DCE |
| Highlight text | #FFFFFF |
| Background | #F6F5FB |

These colors are the current N0metry brand palette because the owner explicitly requested using the N0ctane theme values from Starlight-N0ct. They are not necessarily the final default color-provider configuration or the only colors users may select.

## 11. Surface roles and Materials

**Status: Architectural ownership approved by D-109–D-111.** Surface is the fixed, specification-owned, tokenized semantic nomenclature for UI regions. It is not a provider category. Material is the provider category that supplies paint for those roles. The previous Surface paint/rendering draft has been moved to [Materials](/design-laws/materials/); the fixed role vocabulary is documented in [Surface Roles](/design-laws/surfaces/).

### 11.1 Surface is the shared role vocabulary

Surface roles identify what a UI region represents: backgrounds, overlays, interactive regions, frames, and other canonical UI roles. The catalogue is shared across all compatible applications, skins, provider groups, and renderers. It is not selected or replaced by a skin and cannot be redefined by a provider.

Every canonical Surface role has a stable specification-owned identifier and semantic meaning. Providers reference the role IDs; they MUST NOT redefine role meaning, add private aliases for canonical roles, or mutate the role registry. Adding, changing, or deprecating a canonical role is a specification change. The complete role inventory, identifier grammar, grouping, required category coverage, and compatibility/deprecation policy remain open.

The Surface role identifier answers **what this region is**. It does not describe the region's Geometry, Material fill, Color value, opacity, or Effects.

### 11.2 Category ownership and role association

Geometry and Material are separate provider categories. Their definition tables associate objects with the same canonical Surface role identifier:

**Surface role registry + Geometry definitions + Material definitions + Color values → resolved role appearance**

- **Surface specification:** owns the stable semantic role catalogue and meanings. It is not a provider.
- **Geometry Provider:** supplies the vector shape/region, compound topology, transforms, stroke/frame/border construction, and coverage for a role.
- **Material Provider:** supplies the paint for that role through one Material object with exactly two top-level properties: `fill` and `opacity` (D-111).
- **Color Provider:** supplies semantic Color tokens and calculations. Material fill expressions reference those tokens where they express the intended meaning, or use validated typed literal Color values when appropriate (D-108).
- **Effects Provider:** supplies shadows, glow, blur, lighting, and effect quality through its own category contract.

The final Geometry and Material definitions tables SHOULD be keyed by canonical Surface role IDs; each value is the category-specific payload for that role. The Engine joins them by key, not by array index, file path, filename, or provider-private convention. A missing, duplicate, or incompatible role definition must produce a diagnostic rather than silently matching unrelated definitions.

The initial dependency direction is: the Surface role registry is shared specification vocabulary; Geometry defines role regions; Material associates paint with those same roles and may consume Color output; Effects may consume declared Geometry, Material, and Color outputs where its contract requires them. The dependency graph remains explicit, versioned, and acyclic.

### 11.3 Material authoring and compiler boundary

D-093 established V1 Material capabilities at a broad level; D-105 established closed-world typed validation and renderer-independent output; D-106–D-108 established component-supplied orientation, two interpolation spaces, and semantic Color token/literal inputs. D-111 fixes exactly two top-level Material properties: fill and opacity.

D-115 through D-117 settle the V1 Material paint and rendering semantics; D-120 separately settles mandatory root-owned provider module composition:

- The closed paint catalogue is none, solid, linear_gradient, and radial_gradient. Radial paint is an ellipse defined by center and positive X/Y radii.
- Gradients use normalized component-local coordinates, pad spread, at least two ordered Color stops, and non-decreasing stop positions. Duplicate positions are permitted in authored order and represent hard transitions; exact boundary tie behavior is a shared Engine conformance detail.
- D-107 interpolation remains linear-light sRGB by default or explicitly selected OKLab. Token-backed Color inputs resolve through the active Color Provider and controlled n0.color.* catalogue; typed literal Color values remain allowed under D-108.
- Linear-light sRGB is the V1 compositor working space. Premultiplied-alpha Porter-Duff source-over is the only V1 compositing operator. Material opacity, effective paint alpha, and Geometry coverage remain distinct multiplicands.
- Local paint orientation follows the complete component affine transform. Viewport-aligned orientation preserves the field direction/axes relative to viewport while the anchor and sample domain remain component-relative; Geometry continues to transform and clip the paint. Singular inverse transforms are diagnosed.
- Every active Material/Geometry pair covers all 25 canonical Surface roles with identical role keys. The Material record remains exactly { fill, opacity }.
- Conforming renderers preserve identical Material semantics regardless of their internal drawing strategy. Unsupported rendering behavior is a renderer conformance issue, not an Engine capability negotiation feature.
- Each provider root imports and composes its own modules and returns one complete category output. The Engine owns cross-category composition and final validation; it does not load or merge provider-private modules.

The normative rendering formulas and test requirements are documented in the Materials law. The root-entry/module source convention and compiler boundary are documented in Layers, Providers and Scripting.

### 11.4 Remaining Engine implementation-contract work

The design semantics are approved; these implementation details remain open and MUST NOT be silently frozen:

- Exact JavaScript n0 constructor names/signatures, typed value representation, and diagnostic representation.
- Host-provided ESM module-loading interface and compiled Material JSON representation/versioning. The root descriptor and synchronous entry are specified by D-124.
- Whole-generation JSON schema/version policy and asset references; renderer adapter ABI and Engine graphics-capability descriptors are out of scope.
- Component-to-renderer orientation-context field names and serialized handoff.
- Appearance and Color-variant context references used during canonical token resolution.
- Exact duplicate-stop endpoint tie rule, numeric comparison precision, color conversion precision, and GPU/CPU conformance tolerances.
- Minimum supported Qt/Quickshell release, host permissions, and provider execution isolation. D-126 fixes the ES2016 syntax/built-in baseline.

Provider-group packaging, installation, updates, and distribution remain a separate later workstream. No Material or renderer implementation starts until the required V1 specification and Engine contracts have completed review.

## 12. Effects and rendering quality

The Effects Provider covers:
- Shadows.
- Glow / neon.
- Blur.
- Lighting.
- Other visual effect definitions.

Default treatment should be moderate. Glow is an option, not an obligation for every element.

Effects must strengthen hierarchy and state without obscuring information.

### 12.1 Performance controls are not visual presets

The owner rejected a required set of named Lightweight / Balanced / Visual performance presets.

Instead:
- Users can enable or disable supported effects individually.
- Performance settings directly limit effect quality and resource consumption.
- For example, blur quality may control the number of passes or samples.
- Shadow, glow, and other effects may expose appropriate quality controls.
- The renderer must respect requested and supported limits.

Open topics:
- Default quality values.
- Per-effect quality schemas.
- Global resource budgets.
- Capability declarations.
- Dynamic quality adaptation, if any.
- Fallbacks and reduced-quality output.
- How quality preferences are represented in compiled output and runtime settings.

## 13. Typography

Intended direction:
- Geometric / futuristic display typography.
- Readable everyday body typography.
- Monospace/technical typography where appropriate, especially for technical data.
- Users can change fonts to their own preference.

No exact font family has been selected. Do not treat a sample font as canonical N0metry typography.

Typography must participate in the responsive sizing system and accessibility rules.

Open topics:
- Semantic type roles.
- Font size scale.
- Weight and line-height rules.
- Letter spacing.
- Text scaling.
- Monospace role.
- Fallback fonts.
- Font availability and missing-font behavior.
- User override semantics.

## 14. Iconography

The initial direction is to use an existing icon pack rather than invent a complete proprietary icon set immediately.

A suitable futuristic/geometric icon style should be chosen later.

The eventual Iconography Provider and its laws should specify:
- Supported icon asset formats and providers.
- Size, stroke/weight, and alignment.
- Outlined versus filled usage.
- Pixel alignment and scaling.
- Consistency with N0metry geometry.
- Missing-icon fallback.
- Accessibility labels and non-visual meaning.

Do not invent a full custom icon pack now.

## 15. Motion and animation

Motion is a first-class provider category.

The Motion Provider is expected to define:
- Transitions.
- Animation behavior.
- Timing and duration.
- Easing.
- Interaction feedback.
- Related animation parameters.

Reduced-motion behavior is mandatory. Motion must support accessibility and must not carry essential information that is unavailable without animation.

Open topics:
- Motion vocabulary.
- Standard duration ranges.
- Easing definitions.
- Event/state mappings.
- Interruptibility and cancellation.
- Reduced-motion substitutions.
- Performance constraints.

## 16. Primitives, components, and compositions

The desired abstraction chain is:

Surface role + Geometry + Material → Primitive → Semantic Component → Composition

The names and precise boundaries can be refined, but deep reuse is mandatory.

- Geometry defines vector shape data and geometry mathematics.
- Shape construction turns provider geometry into reusable shape results.
- The Surface role registry supplies fixed semantic UI-region identifiers; Material defines the fill/paint behavior applied to the Geometry region associated with each role.
- Primitives combine low-level visual and behavioral building blocks.
- Semantic components represent recognizable controls and structures (button, input, card, panel, dialog, etc.).
- Compositions arrange components into application layouts.

There is **no Component Style Provider** category. Component construction belongs to the core abstraction/component system.

### 16.1 Change the base, change the system

Changing a foundational provider or primitive should change every dependent component's appearance.

For example, changing geometry should not require rewriting every button, card, window, and input. Replacing the active Material category layer should not require components to implement a new fill independently.

### 16.2 Customization boundaries

Applications may select approved geometry/component variants and configure supported properties. They must not inject arbitrary rendering logic into core components or silently violate global design laws.

The precise local override policy still needs final specification, but consistency is preferred over unrestricted one-off styling.

## 17. Interaction and component states

The component and interaction laws must cover at least:
- Resting.
- Hover.
- Focus.
- Pressed / active.
- Selected.
- Disabled.
- Loading / busy where relevant.
- Validation / error.
- Expanded / collapsed.
- Dragging / resizing where relevant.

The state vocabulary and transitions should be consistent across components and renderers.

The exact component inventory is not frozen. The initial candidate inventory includes:

| Category | Candidate components |
|---|---|
| Basic | Button, label, icon, divider |
| Input | Text field, checkbox, radio, slider, select |
| Containers | Card, panel, dialog, drawer |
| Navigation | Sidebar, navbar, tabs, breadcrumb |
| Feedback | Tooltip, toast, progress, badge |
| Advanced | Command palette, context menu, dropdown |

This is a proposed first component inventory, not a final requirement list.

---

# Part IV — Accessibility, performance, and uniformity

## 18. Accessibility

Accessibility is mandatory, not a theme option.

The owner agreed to use **WCAG 2.2 AA** as the baseline for applicable contrast and interaction requirements, supplemented by desktop-specific rules.

Expected topics:
- Text and non-text contrast.
- Focus visibility.
- Keyboard navigation and activation.
- Accessible names and descriptions.
- Screen reader semantics.
- Text scaling and font overrides.
- Reduced motion.
- Minimum interaction target dimensions.
- Non-color state indications.
- Disabled state clarity.
- High-contrast and user-selected accessibility preferences.
- Behavior when transparency, blur, or motion is reduced/disabled.

Accessibility must be considered in every domain, not isolated in one final chapter.

The earlier temporary idea of special precedence exceptions for accessibility settings was rejected by the owner. The agreed configuration resolution remains a single chain: layer defaults → system → user. Do not introduce an alternate per-category precedence hierarchy without asking.

## 19. Performance

N0metry should balance appearance and performance.

Users should be able to:
- Enable/disable supported effects.
- Select quality/restriction levels where supported.
- Control expensive effect settings, such as blur passes.
- Use a renderer fallback when a capability is missing.

Do not introduce named global performance presets as the main model; the owner wants direct controls over effect/rendering restrictions.

Open topics:
- Baseline performance requirements.
- Per-effect quality controls.
- Maximum effect budgets.
- Capability declarations.
- Runtime monitoring and optional adaptive behavior.
- How the engine compiles quality settings versus which settings can update at runtime.

## 20. Uniformity is a system-level requirement

All N0metry-compatible applications should share:
- Geometry vocabulary and calculations.
- Component construction rules.
- Typography roles.
- Semantic colors.
- Surface semantics.
- Interaction conventions.
- Motion behavior.
- Accessibility expectations.
- Global user preferences.

Applications may look different because their layouts and content differ. They must not look like unrelated design systems.

---

## 20.1 Current architecture authority model (D-131/D-132)

N0metry has four distinct authority and implementation layers:

1. **Mathematical/semantic Design Laws** own canonical meaning and required outcomes: Geometry, Color/N0ir, Material, Surface/Color roles, dimensions, interaction, accessibility and the semantics of typography, iconography, effects and motion. These laws remain independent of QML syntax wherever their meaning can be stated without a platform.
2. **Public QML component/API layer** owns canonical QML module URIs, exported types, component properties/signals/states, layouts, instance overrides, and stable facades. This API is intentionally Qt/QML-dependent.
3. **Qt/QML runtime and provider implementation** owns module loading/registration, provider selection/wiring/lifetime, QML Components/objects and Qt Quick rendering.
4. **Linux host/system integration** owns persistence, watching, installed package paths, trusted QML import paths, process/session services, and shared configuration coordination across independent QML engines.

The authority direction is: Design Laws → public QML component contracts → QML provider/runtime implementation → Linux host services. These are ownership boundaries, not a process/IPC prescription. Quickshell remains an optional desktop-shell integration target; ordinary Qt Quick applications use the same canonical public modules.

The active runtime does not use a portable JavaScript Engine, ESM provider root, `compile(context)` entry, generic category JSON output, or multi-renderer handoff. Pure mathematical calculations MAY be reused by unrelated software, but that does not make it a supported non-Qt N0metry runtime or public cross-platform provider ABI. See [Design Law and Runtime Boundaries](/foundations/architecture-boundaries/) for the normative ownership matrix.

## 20.2 Design-token architecture

A design token is a named, typed, reusable value with one documented meaning. The proposed model distinguishes foundation tokens, semantic tokens, component-role aliases, and resolved values.

Token identifiers, types, units, semantic meanings, ownership, and derivation rules belong to the Design Laws. QML providers expose the values/objects for their category behind N0metry's public facades. Components consume semantic or role tokens and MUST NOT use provider-private internals as shared design values.

Every token has one type and explicit unit/interpretation. Aliases and derived-token references must be acyclic. Domain transforms have one owner and one point of application: Dimensions owns dimensional scaling; Color owns color derivation and contrast; Geometry owns shape/region construction; the specification owns Surface role meaning; Material owns paint definitions; Effects owns effect parameters. Renderers do not reapply provider or global transformations.

The proposed conceptual namespace is documented in the Design Token System page; it is not a frozen API or serialization. See [Design Token System](/design-laws/design-tokens/).

## 20.3 Shared vocabulary

A **Provider Category** is one of the seven canonical responsibilities. A **Provider Implementation** is an installed QML module/type/object/Component set implementing one category. A **Skin** selects one implementation per category and its provider-level settings. A **Stable Facade** is the public N0metry QML type/property surface that hides provider identity. A **Design Token** is a specification-owned named, typed semantic value; it is not a provider package, module, QML singleton, serialized output, or resolved runtime generation. **Surface** remains a specification-owned role vocabulary, not a provider category.

An implementation may use private QML helper objects, mathematical calculations, resources, or internal data structures. These are not universal N0metry token types or public provider-output records. Semantic tokens describe intent, not the raw color or dimension currently assigned to that intent.

The active definitions are in [Core terminology](/foundations/terminology/).

## 20.4 Historical layer and scripting architecture (superseded by D-131/D-132)

The former model used a portable TypeScript-authored JavaScript Engine, ESM category roots supplied by a host, provider-owned imports/calculations, synchronous `compile(context)`, and one complete JSON generation. These are historical implementation proposals, not the current N0metry provider/runtime contracts.

The active model uses actual QML modules, types, objects and Components. N0metry selects/wires each category implementation behind stable public QML facades; Qt Quick renders components. Linux host services provide trusted module paths, persistence and shared configuration coordination. There is no standalone JavaScript provider root, Engine compilation API, or JSON visual-generation pipeline. Pure mathematical calculations may remain private helpers or be reused independently, but they do not form a supported alternative N0metry runtime.

Reusable semantic principles retained from the former proposal are explicit provider-category ownership, one active implementation per provider category in a selected skin, acyclic provider dependencies, package/default/user-setting separation, and N0metry-owned stable public contracts. Their actual QML object types, package manifests, settings metadata and lifecycles are defined in the numbered migration steps.


## 20.5 V1 Color architecture

The built-in default V1 Color provider is **N0ir**, using one fully saturated sRGB seed and the locked OKLCH calculation under D-102–D-104. Historical N0ir/Prism experiments are retained in the decision record, but Prism's earlier dual-seed prototype is not a current built-in provider requirement. Color derivation belongs to the selected Color provider, not to the QML runtime; third-party Color providers MAY use another algorithm while preserving the canonical semantic roles and applicable Color-law conformance.

The canonical Color registry contains exactly 21 IDs. Every role retains Light and Dark palette values, and each appearance supplies `tint1` and `tint2` together. N0ir preserves the same numeric outputs as Tint 1 (former 1.00 scale) and Tint 2 (former 0.62 scale), but those scales are not universal. The exact QML Theme/Color tint-pair value shape and provider property contract are finalized by the ordered public API steps; there is no Tint 1/Tint 2 selection context.

Components consume semantic Color roles rather than provider-private hex values. Material uses canonical Color-role references or typed literal Color inputs in its QML paint semantics. The Color System owns token meaning, N0ir calculations, gamut mapping, contrast, and accessibility checks. Material owns paint sampling and the established alpha/compositing laws. Wallpaper extraction and advanced wallpaper-driven dynamic Color generation remain V2. See [Color System](/design-laws/color/) and [Design Law and Runtime Boundaries](/foundations/architecture-boundaries/).


## 20.6 Architecture gaps and risks

The current Linux/QML design-risk register identifies these high-priority gaps:

- No completed public QML module/type inventory and versioning policy.
- Provider object ownership, activation/replacement, failure and last-known-good lifetime remain to be specified.
- QML import paths load trusted code; provider provenance/trust and package policy remain open.
- Global settings must remain coherent across independent QQmlEngine instances.
- Geometry mathematics may exceed a convenient Qt Quick drawing facility; fidelity and performance must be validated rather than weakening the law.
- N0ir QML implementation must preserve its exact mathematical reference and golden palette.
- Provider dependency, global/provider settings, explicit-zero/false overrides, accessibility and component contract details remain open.
- Offscreen CI must not be mistaken for real Wayland/X11, GPU, input, scaling or accessibility verification.

These are design risks, not claims of current implementation defects. See [Architecture Risks and Design Gaps](/foundations/architecture-risks/).

# Part V — Historical provider-root model (superseded by D-131/D-132)

> **HISTORICAL / NOT ACTIVE IMPLEMENTATION GUIDANCE.** This part records the former JavaScript ESM root and `compile(context)` provider architecture. The active providers are QML modules/types/objects/Components selected and wired behind stable N0metry facades. Preserve only reusable provider-domain responsibilities and skin-composition semantics; do not implement the ESM descriptor, JS execution, compiled outputs, or provider root API described below.

## 21. Provider categories

Current agreed categories:

| Category | Responsibility |
|---|---|
| Geometry | Shapes, vectors, edges, corners, cuts, smoothing, spacing-aware and role-addressed regions. |
| Material | Paint expressions, fill, opacity, Color references, and role-addressed material definitions. |
| Color | Small set of color inputs, calculation of derived semantic colors, light/dark. |
| Effects | Blur, shadow, glow, lighting, effect-quality definitions. |
| Typography | Font roles, text styles, hierarchy, sizing. |
| Iconography | Icon source, style, rendering conventions, alignment. |
| Motion | Animation, transitions, durations, easing, motion behavior. |

There is no Surface Provider and no Component Style Provider. Surface is the fixed, specification-owned role vocabulary shared by all providers.

The component system is core architecture and consumes the relevant category layers through shared primitives.

## 22. What a category layer is

A **category layer** is an independently addressable implementation of one canonical provider category. It has one root JavaScript ECMAScript module supplied by the host. The root may import any number of private helper modules and may be stored anywhere supported by the host's module loader.

A root uses ordinary ECMAScript imports, owns all module orchestration and composition, and returns one complete category-scoped output. N0metry does not prescribe a provider-group directory, filename convention, sibling module folder, or package layout.

### 22.1 Structural definitions and calculations

Each category root returns one complete category output. For Surface-addressed categories, the final Geometry and Material maps MUST use identical canonical Surface role keys and full 25-role coverage under D-113; each value contains only its category-specific payload. Other categories use their own canonical identifiers.

Examples:
- **Geometry:** role-addressed shape/region definitions, vector/path data, ordered edges, corners, cuts, inner geometry, and stroke/frame/border regions.
- **Material:** definitions keyed by canonical Surface roles; each object contains exactly fill and opacity. Fill is one typed V1 paint expression: no-fill, solid, linear gradient, or elliptical radial gradient.
- **Color:** source inputs and calculations that publish the canonical semantic Color token set.
- **Effects:** effect definitions, enabled state, and quality/parameter values.
- **Typography:** font roles and text style data.
- **Iconography:** icon references and metadata.
- **Motion:** timing, easing, and transition definitions.

The root MUST compose imported module contributions into the complete category map itself. The Engine joins independently validated Geometry and Material outputs through canonical Surface IDs; it does not merge module fragments or determine role precedence. The root's module/file organization MUST NOT change canonical meanings, role keys, or output schema.

### 22.2 Metadata and configuration

Each category root owns its metadata and orchestration. Metadata identifies the layer/category and describes dependencies, settings, and required resources using the Engine-owned schema. A layer may expose machine-readable configuration for the global Settings Application.

Settings metadata should describe stable identifiers, types, defaults, ranges/allowed values, units, display labels, descriptions, and grouping. The Settings Application generates consistent controls from the schema; a layer MUST NOT ship an arbitrary renderer-specific settings UI or create application-scoped N0metry configuration.

## 23. Provider language and module format

The Engine is authored in TypeScript and distributed as one bundled JavaScript ECMAScript module. Provider roots run as standard JavaScript ECMAScript modules. Provider authors MAY author source in TypeScript, but host runtimes receive JavaScript after transpilation.

The V1 Engine bundle and provider roots target ECMAScript 2016 (ECMA-262 7th edition) syntax and standard built-ins. The bundle and provider roots use ESM. The Engine itself MUST NOT depend on browser globals, Node.js modules, QML globals, or framework-specific APIs. Static module imports are the provider composition mechanism; dynamic imports and top-level await are outside the V1 provider contract.

Qt's QML JavaScript host is distinct from browser and Node.js environments. Qt 6.11 documents an ECMAScript 7 baseline, and QJSEngine provides ESM module loading. This syntax target is not a declaration of the minimum supported Qt/Quickshell release; the full host compatibility matrix remains open for integration testing.

## 24. Engine-owned API and provider root contract

The Engine owns canonical identifiers, fields, data types, units, supported operations, validation, and output semantics. Providers supply values through the Engine-defined n0 API; they MUST NOT invent a new canonical field or redefine the meaning of an Engine field.

Each category-layer root exposes one default-exported descriptor. Its `metadata` declares provider identity, category, version, provider API version, declared category dependencies, and settings metadata. Its `compile(context)` method is the only Engine entry point.

The Engine invokes the root synchronously with one read-only context object containing:
- `n0`: the canonical typed authoring API.
- `settings`: the provider's validated effective settings after the approved defaults → system → user precedence.
- `dependencies`: only the published, versioned category outputs declared by this root.

The root performs provider-private calculations, uses its own statically imported modules, and returns one complete category output. The Engine validates that complete result. API namespaces/signatures, constructor declarations, nested metadata/settings schemas, provider ID/version grammar, and category output types are maintained by their respective versioned contracts.

Illustrative JavaScript shape:

~~~js
import { roleDefinitions } from "./roles.mjs";

export default {
  metadata: {
    id: "example.n0metry.material",
    category: "material",
    version: "1.0.0",
    apiVersion: 1,
    dependencies: [],
    settings: {},
  },
  compile({ n0, settings, dependencies }) {
    return roleDefinitions(n0, settings, dependencies);
  },
};
~~~

The host loads the root and its static import graph first, then supplies the root's default export to the Engine. Provider module top-level code is evaluated during loading, so the host's trust/isolation boundary covers both module evaluation and compile invocation.

### 24.1 Private calculations versus canonical output

Provider modules may contain helper functions, loops, calculations, and implementation-specific values. These remain private to the provider root and its import graph.

The final root output MUST use Engine-defined types and fields. It MUST be complete, typed, deterministic, and serializable as JSON data. Functions, closures, Promises, executable callbacks, provider source, renderer objects, platform style strings, and shader code MUST NOT cross the output boundary. Provider modules MUST NOT depend on mutable module-global state, wall-clock time, uncontrolled randomness, or external I/O.


## 25. Provider source location and packaging boundary

A provider root and its imported modules may be stored anywhere the host can load them. Examples include local files, URL-based modules, Qt resources, or an application-provided source/module registry. The host resolves the complete import graph and supplies the root module to the Engine.

The Engine does not choose the provider's location, scan directories, infer its private module list, or resolve imports through a N0metry-specific folder convention. The root owns its imports and composition order.

**Packaging is intentionally deferred.** This source model does not decide whether grouped or individual providers are stored in archives, whether package manifests are required, how installation/discovery works, how dependencies are acquired, or how updates/removal/signing/distribution are performed. Those procedures require a separate owner-led packaging discussion.


## 26. Skins

A skin is **only a combination of selected layers/providers and their configuration**.

A skin is not:
- A separate renderer.
- A component library.
- An independent copy of every component.
- A monolithic style implementation that bypasses providers.

Users may install multiple skins and switch between them.

A skin selects one category layer for each provider category. Exactly one category layer per category is active in the resolved composition. The specification-owned Surface role vocabulary is fixed and is not selected or replaced by a skin.

Users can also customize supported options of the selected providers.

Theme/skin packages may bundle provider selections and defaults, but the skin remains a composition manifest, not a separate rendering system.

Open:
- Skin manifest schema.
- Missing-category behavior.
- Default provider selection.
- Provider compatibility checking.
- Installation/upgrade/removal.
- Skin-specific default configuration.
- Whether a skin can pin provider versions or ranges.

---

# Part VI — Historical portable Engine and JSON rendering model (superseded by D-131/D-132)

> **HISTORICAL / NOT ACTIVE.** This part describes the retired portable TypeScript/JavaScript Engine, category compilation, JSON generation, and multi-renderer handoff. N0metry's active runtime is Linux + Qt Quick/QML; N0metry selects and wires actual QML provider implementations, and Qt Quick renders. Retain only mathematical equations and validation/failure principles that are explicitly preserved in the current Design Laws and migration plan.

## 27. N0metry Engine responsibilities

The N0metry Engine is one portable JavaScript module bundle, authored in TypeScript. Its V1 public API exposes a factory and one synchronous compile operation:

- `createEngine()` creates an independent Engine instance.
- `engine.compile(request)` validates and compiles one candidate generation.

The request contains exactly one loaded default-exported provider descriptor per canonical provider category plus the effective global configuration. The compile result is either a success containing the complete JSON document or a failure containing actionable diagnostics and no partial document.

The Engine is responsible for:
- Validating root descriptors, provider API compatibility, canonical category assignment, and effective settings.
- Resolving the declared acyclic category dependency graph.
- Supplying each root the canonical n0 API, validated settings, and only its declared dependency outputs.
- Invoking provider roots synchronously in deterministic dependency order.
- Validating complete category outputs, identifiers, types, values, role coverage, and references.
- Combining validated category outputs into one coherent generation.
- Serializing one complete, versioned JSON document.
- Returning basic actionable diagnostics for failures.

The host is responsible for loading the Engine and provider ESM modules, resolving the full root import graphs, observing source/configuration changes, scheduling compilation/background execution, and storing or publishing successful JSON. The Engine MUST NOT require filesystem/network access, directory scanning, a host-specific watcher, a daemon, or mandatory IPC.

A host that needs non-blocking UI behavior owns the worker/thread/runtime scheduling. Browser hosts may load provider modules asynchronously before compilation; the provider compile entry and the Engine compile operation remain synchronous.

## 28. Compilation versus rendering

The owner requires a strict separation between design-data compilation and on-screen rendering.

The compilation flow is:

1. The host selects exactly one active root for each category and resolves the effective global configuration.
2. The host loads the Engine bundle and each provider root's static ESM import graph from any host-supported location.
3. The host extracts each provider module's default export and passes the descriptors and effective configuration to `engine.compile(request)`.
4. The Engine validates descriptors and resolves the acyclic category dependency graph.
5. The Engine invokes each root's synchronous `compile(context)` entry with n0, validated provider settings, and declared dependency outputs.
6. Each root composes its own helper modules and returns one complete category output.
7. The Engine validates and combines the complete outputs and returns one complete JSON document.
8. The host atomically persists/publishes the returned JSON only after successful compilation and provides it to the rendering framework.

The Engine MUST NOT:
- Render UI or perform layout.
- Generate QSS, QML, CSS, HTML, JavaScript drawing code, GLSL, or SPIR-V.
- Construct Qt/QML/DOM/renderer-native objects.
- Choose GPU versus CPU rendering.
- Negotiate graphics capabilities or define a renderer adapter ABI.
- Ask renderers to execute provider source or repeat provider calculations.

The rendering framework reads the JSON and performs actual layout/drawing, text/icon display, interaction integration, runtime animation, effects, and any platform-specific implementation. Qt/QML, Quickshell, web, and other renderers may use their own native APIs and techniques, provided they preserve the N0metry semantics represented by the data.


## 29. Initial and incremental compilation

Initial composition compiles each active category root required by the selected skin. An installed but inactive provider does not need to compile.

The host tells the Engine when relevant roots, configuration, dependencies, assets, or contract inputs have changed. The Engine may then invalidate affected cached results and recompute the affected downstream outputs. The host owns file watching, URL refresh, and update scheduling; the Engine owns validation and compilation.

At minimum, cache validity should account for:
- Provider root and imported module content.
- Provider identity, version, and compatibility.
- Declared dependency versions/content.
- Relevant effective configuration.
- Engine API and contract versions.
- Other declared compile inputs.

Content hashes are preferred to timestamps alone. Incremental compilation is an internal optimization: every successful publication remains one complete JSON generation. Partial category updates MUST NOT be exposed as a partially compiled global document.

## 30. Compiled JSON document

The Engine MUST produce one complete, versioned JSON document for the active N0metry generation. The document is the portable boundary between the Engine and every renderer. It is not a directory tree of provider files and is not renderer-specific.

The full document is expected to contain all resolved data required by compatible applications, including:
- Schema, compatibility, and active provider identity/version information.
- Active skin selection and relevant effective global configuration.
- Resolved semantic Color values, appearances, variants, and Color token identifiers.
- Canonical Surface roles and resolved Surface-to-Color pairings.
- Complete Geometry definitions and region/path data.
- Complete Material definitions, typed paint values, and opacity.
- Effects enabled/disabled state and each enabled effect's resolved parameters.
- Typography roles and text-style values.
- Icon references/assets metadata.
- Motion definitions and parameters.
- Other fields explicitly defined by canonical provider contracts.

Every emitted value MUST be JSON-compatible. The document MUST NOT contain TypeScript/JavaScript source, functions, closures, executable callbacks, shaders, QSS/QML/CSS/HTML, renderer-native objects, or framework-specific drawing instructions.

The complete schema, schema-version/migration policy, numeric encoding, asset embedding/reference strategy, and host persistence protocol remain open. These decisions MUST preserve one complete document as the successful output.

## 31. Renderer implementation and semantic conformance

The Engine does not declare renderer capabilities, negotiate them, select fallbacks, or lower data through an adapter ABI.

Each rendering framework owns its own implementation of the compiled JSON data. It chooses how to perform layout and drawing using its native environment. It also owns graphics backend selection, GPU/CPU strategy, resource management, runtime motion/effects, and any platform-specific fallback.

The framework MUST preserve the design semantics required by the canonical JSON and the domain laws. For Material, this includes paint kinds, gradient coordinates/interpolation, Color resolution, alpha/opacity, component-supplied orientation, Geometry coverage, and linear-sRGB premultiplied source-over under D-115–D-117. A renderer that cannot preserve a required semantic is not conforming for that behavior; the Engine does not need a graphics capability protocol to enforce it.

## 32. Provider runtime safety and trust

Provider roots and helper modules are executable JavaScript and MUST be treated as untrusted input when they come from third parties.

The host/Engine integration must evaluate:
- A restricted JavaScript execution context for provider code. The isolation boundary must cover module loading and top-level import evaluation, not only the later provider entry-function invocation.
- No ambient browser DOM, Node.js filesystem/network/process, Qt object, or renderer access by default.
- Explicitly supplied n0 APIs and declared dependency data only.
- Execution time, memory, recursion, and output-size limits.
- Cancellation and failure isolation.
- Validation of root output before publication.
- A safe way to retain the previous last-known-good JSON generation after a failed compile.

A restricted API surface alone MUST NOT be assumed to provide complete security isolation. A separate restricted JavaScript context or worker/process boundary should be evaluated. Exact isolation, supported host features, resource limits, and trust/signature policy remain open implementation decisions.


# Part VII — Configuration and settings history (reconcile with D-131/D-132)

> **SCOPE NOTE.** The global/provider separation principle remains active. The former provider defaults → `/etc/n0metry` → `~/.config/n0metry` precedence model in Section 34 is superseded. The active owner-directed locations are global `~/.local/share/n0metry/global.json`, installed provider defaults `/usr/share/n0metry/providers/<owner>.<pkg_group_name>/<pkg>/defaults.json`, and provider user overrides `~/.local/share/n0metry/<owner>.<pkg_group_name>/<pkg>.json`. Global and provider settings are independent domains; do not restore one shared precedence chain.

## 33. One global UI configuration only

There is one global N0metry UI configuration shared by all compatible applications.

The earlier discussion briefly considered app-specific settings, but the owner explicitly corrected that direction. **Do not add per-application N0metry configuration.**

A compatible application may have its own unrelated application preferences, but it must not have a separate N0metry theme/appearance configuration scope.

The N0metry configuration is global, centralized, and consumed by all compatible applications.

## 34. Historical configuration precedence (superseded)

The exact agreed precedence:

1. Layer-defined defaults.
2. System-wide configuration under /etc/n0metry/.
3. User configuration under $XDG_CONFIG_HOME/n0metry/, defaulting to ~/.config/n0metry/.

The later source overrides earlier values for the same setting.

The owner described the configuration as having two actual configuration locations (system and user) plus defaults supplied by the selected layers.

Do not introduce a special precedence exception for accessibility categories. The owner explicitly rejected the previous proposed exception; use one consistent resolution flow.

## 35. Modular configuration files

The configuration should be split into multiple files/modules, in the style of systems such as GTK or Hyprland.

The exact syntax has not been chosen.

Conceptual system/user structure:

~~~text
/etc/n0metry/
  config.conf
  skin.conf
  geometry.conf
  surfaces.conf
  colors.conf
  effects.conf
  typography.conf
  iconography.conf
  motion.conf
  accessibility.conf
  performance.conf

~/.config/n0metry/
  config.conf
  skin.conf
  geometry.conf
  surfaces.conf
  colors.conf
  effects.conf
  typography.conf
  iconography.conf
  motion.conf
  accessibility.conf
  performance.conf
~~~

This is an example only. The owner has approved modular files, not this exact list or names.

The system should support partial overrides, sensible defaults, validation, and clear diagnostics for invalid values.

## 36. Central configuration manager

The central manager should:
- Load layer-defined defaults.
- Load system configuration.
- Load user configuration.
- Resolve the effective global configuration.
- Validate values against active category-layer metadata and canonical contracts.
- Handle schema versions.
- Migrate configuration between versions.
- Watch for relevant changes.
- Publish live updates.
- Trigger compilation when changed values affect compiled provider outputs.
- Allow compatible applications/renderers to receive the latest resolved state.
- Support export/import of the user's complete configuration.

The exact process boundary and IPC method remain open.

## 37. Live updates

Changing a global setting should update compatible running applications without requiring a restart, where the setting is designed to be live-updatable.

Expected flow:
- User changes a setting in the Settings Application.
- The configuration manager validates and writes it to the user's configuration.
- Relevant provider outputs are invalidated and recompiled if necessary.
- A new compiled bundle is published.
- Running applications receive a change notification or detect the new generation.
- Renderers switch to the updated result safely.

The update mechanism, transaction boundary, and behavior on compilation failure must be specified.

## 38. Settings Application and provider metadata

The Settings Application should dynamically discover settings exposed by the active category layers.

Every layer exposes machine-readable configuration metadata. The manager/settings app can read it and generate appropriate controls.

This means:
- Provider developers define the supported settings and their schema.
- The Settings Application presents those options consistently.
- New providers can expose new supported options without requiring a hand-coded settings page.
- The engine validates values against the provider's schema.
- The compiled output/metadata remains inspectable.

The exact metadata schema and supported controls remain open.

## 39. Configuration portability and migration

The owner approved:
- Import/export of the full configuration.
- Versioned configuration schemas.
- Automatic migrations handled by the manager.
- Compatibility discipline so upgrades do not casually break user configuration.

Migration must be tested, documented, and recoverable. The exact representation and rollback policy remain open.

---

# Part VIII — Branding and visual identity assets

## 40. Brand identity

The project is named N0metry. Branding should look engineered, intentional, geometrically meaningful, and aligned with the existing N0ctane visual identity.

The branding is separate from the design system's theme/provider implementation. The documentation site may use a Starlight theme, but its branding should clearly identify N0metry.

## 41. Approved brand palette source

The documentation site's N0ctane theme palette remains the source for the site's overall theme identity and brand accents. The owner has separately supplied and approved the current N0metry logo artwork. The logo's magenta-violet-blue-cyan gradients are part of that supplied artwork and MUST NOT be substituted with the documentation theme palette.

## 42. Canonical owner-supplied logo

The owner-supplied square N0metry SVG is the canonical artwork for every N0metry brand placement in this repository.

- Use the same artwork in the README, Starlight header, documentation homepage, and site favicon.
- Preserve the upright geometric N, construction grid, circular geometry, internal atmospheric background, and magenta-violet-blue-cyan gradient frame.
- The only requested correction is removal of the full-canvas background rectangle outside the rounded gradient tile. The outer canvas MUST remain transparent; the interior background within the gradient frame MUST remain opaque.
- Do not create a monitor lockup, alternate standalone symbol, yellow treatment, or a second logo variant unless the owner explicitly requests it.
- The SVG MUST remain vector artwork and render cleanly at both header and favicon sizes.

Canonical paths:
- `public/logos/n0metry.svg` — public logo artwork.
- `src/assets/n0metry.svg` — Starlight-importable copy of the same artwork.
- `public/favicons/n0metry.svg` — site favicon.
- `public/favicon.svg` — root favicon alias, identical to the same artwork.

D-094 records the owner's direction.

# Part IX — Repository and documentation plan

## 43. Repository purpose

Repository: n0ctanedev/n0metry-ui.

It began as a boilerplate Starlight-N0ct project. It is being transformed into the public documentation and design-specification repository for N0metry.

The site is built with Astro, Starlight, and Starlight-N0ct.

The visual theme used by the documentation site is not itself the N0metry design system. Do not confuse documentation-site theming with the product's design laws or provider architecture.

## 44. Content separation

Root files are for project coordination and handover:
- Master plan.
- Agent instructions.
- Current state.
- Decision register.
- Roadmap.
- Vision and repository overview.

Everything intended as human-facing N0metry architecture or design documentation belongs under src/content/docs/.

Do not place private agent handover chatter or planning checklists into public domain-law pages.

## 45. Intended documentation structure

The existing structure is a starting point and can be refined, but the conceptual separation should remain:

~~~text
src/content/docs/
  index.mdx
  getting-started.mdx

  foundations/
    index.mdx
    architecture.mdx
    terminology.mdx

  design-laws/
    index.mdx
    principles.mdx
    geometry.mdx
    dimensions-and-spacing.mdx
    color.mdx
    surfaces-and-materials.mdx
    effects.mdx
    typography.mdx
    iconography.mdx
    motion.mdx
    primitives-and-components.mdx
    interaction.mdx
    accessibility.mdx
    performance.mdx

  guides/
    index.mdx
    ...

  reference/
    index.mdx
    providers/
    configuration/
    engine/
    compiled-bundle/
~~~

This is a planned documentation organization, not a requirement to create every empty page immediately.

## 46. Current public documentation drafts

Existing pages include:
- Foundations index.
- Architecture & Ecosystem Overview.
- Core Terminology glossary.
- Design Laws index.
- Design Principles draft.
- Geometry draft.
- Guides and Reference landing pages.

These pages are drafts. They must be reviewed against the master plan and owner decisions.

The Geometry draft records the shape families, 45-degree chamfers/slanted edges, corner power/radius/smoothing, padding-aware inner-radius formula, scaling rules, and remaining vector/curve questions.

## 47. Root-level handover files

Expected root files:
- N0METRY-MASTER-PLAN.md — this comprehensive plan.
- AGENTS.md — concise but strict agent workflow.
- PROJECT-STATE.md — current status and immediate next task.
- DECISIONS.md — durable decision history.
- ROADMAP.md — ordered checklists.
- VISION.md — public/short mission.
- README.md — repository introduction.

When a decision changes, update the master plan and decision register. Update PROJECT-STATE.md and ROADMAP.md when the current task or milestone status changes.

---

# Part X — Historical portable Engine architecture model (superseded by D-131/D-132)

> **HISTORICAL / NOT ACTIVE.** The following diagrams and principles describe the old compiled-generation/renderer architecture. They are retained as project history only. The active four-layer boundary is in Section 20.1 and the public [Design Law and Runtime Boundaries](/foundations/architecture-boundaries/) page.

## 48. Full logical architecture

The logical architecture is:

Design Specification
→ Provider Category / Layer Contracts
→ Selected Skin and effective global configuration
→ Host loads provider root ESM modules and declared imports
→ N0metry Engine API (invocation, validation, composition, compilation)
→ One complete, versioned JSON document
→ Platform renderers (Qt/QML, Quickshell, Web, other compatible hosts)

The host calls the Engine directly, supplies active roots/configuration, requests compilation, and retrieves the JSON. It is responsible for source/module loading, observation/scheduling, and persistence. The Engine does not require a service process or IPC protocol.

## 49. The specification is authoritative

The design specification:
- Defines what the UI looks and behaves like.
- Defines the canonical visual vocabulary.
- Defines component and interaction rules.
- Defines accessibility and performance expectations.
- Remains independent of Qt/QML.
- Is maintained under the public documentation.

The libraries are implementations of the specification. They do not redefine it.

## 50. Category layers are modular; skins are compositions

A skin selects one active category layer per provider category and carries the composition's configuration. Each selected category layer has one root JavaScript ESM module supplied by the host. Its root owns its explicit imports and composition, regardless of where the root and helpers are stored.

The source layout does not prescribe package installation or distribution. The host resolves and loads each root's imports before supplying that root to the Engine. The Engine validates complete category outputs and composes the active categories.

The Surface role registry is specification-owned and is not selected by the skin.

## 51. Engine composition happens once per generation

The Engine invokes each selected root, receives its complete category output, validates it, combines the active category outputs, and serializes one complete JSON generation.

The root owns module-level composition; the Engine owns cross-category composition and final validation. The host triggers compilation when inputs change and stores/publishes the resulting JSON. The Engine may use incremental compilation internally, but it never publishes an incomplete global generation.

## 52. Renderers consume JSON; they own rendering

Qt/QML, Quickshell, web, and other rendering frameworks consume the compiled JSON and render the interface using their own implementation choices.

They do not execute provider roots or helper modules, re-run provider calculations, or create a competing N0metry provider/token system. The Engine does not emit framework-native instructions or negotiate graphics capabilities. Rendering, layout, GPU/CPU strategy, and platform fallback remain renderer responsibilities.


## 53. Design Authority Principle

The N0metry Design Specification is the source of truth. Platform libraries implement it and MUST NOT redefine canonical design laws.

## 54. Separation Principle

The design specification MUST remain independent of a particular rendering framework or implementation language.

## 55. Abstraction Principle

Every visual element MUST derive its appearance from canonical tokens, geometry definitions, providers, primitives, and semantic components. Components MUST reuse existing abstractions rather than reimplementing shared visual behavior.

## 56. Global Consistency Principle

All compatible applications MUST consume the same effective global N0metry UI configuration and compiled visual system. There is no per-application N0metry appearance configuration.

## 57. Provider Independence Principle

Providers MUST implement documented category contracts. They MUST NOT require modifications to unrelated providers or individual semantic components to achieve their intended appearance.

## 58. Declarative Output / Engine-Owned Contract Principle

The engine defines canonical output variables, fields, types, units, and meanings. Providers supply values and MAY use private calculations, but MUST submit final output through the engine-defined API/contracts.

## 59. Precompilation Principle

The Engine invokes provider roots and validates their complete outputs before publication. Each root composes its own imported modules. Platform renderers MUST NOT execute provider code, recompose provider modules, or independently compile category outputs.

## 60. Determinism Principle

Equivalent provider inputs, effective configuration, dependencies, and contract versions SHOULD produce equivalent compiled results.

## 61. Incremental Compilation Principle

The host notifies the Engine when an active root, its imported module graph, dependencies, relevant configuration, or contract inputs change. The Engine invalidates affected results and MAY reuse valid unchanged outputs. Inactive category layers SHOULD NOT be compiled. Every successful publication remains one complete JSON document.

## 62. Safe Extensibility Principle

Community providers contain executable code and MUST be validated and restricted. New canonical design laws and engine contracts require review through the repository's pull-request process.

## 63. Accessibility Principle

Accessibility is mandatory throughout every visual and behavioral domain. Applicable requirements use WCAG 2.2 AA as a baseline plus desktop-specific rules.

## 64. Performance-Aware Rendering Principle

Renderers MUST respect supported quality/resource constraints and provide documented fallbacks for unsupported effects. Performance controls govern rendering restrictions and effect quality, not named global visual presets.

---

# Part XII — Historical open decisions and research (reconcile against D-131/D-132)

> **HISTORICAL.** The unresolved portable Engine, JavaScript root, JSON-generation, and renderer questions in this part are not active project blockers. The current active open contracts and order are listed only in MIGRATION-PLAN.md.

The following items are intentionally not finalized. Agents must not silently invent them.

## 65. Historical Engine architecture questions (superseded unless re-opened by owner)

- Provider-group/category-layer archive, manifest, installation, discovery, update/removal, signing, and distribution procedure.
- Provider identity grammar, semantic-versioning policy, dependency version/range syntax, and compatibility requirements.
- Host module-resolution behavior for imports from local files, URLs, Qt resources, or application-managed sources, including module-source trust restrictions.
- Minimum supported Qt/Quickshell release and full end-to-end compatibility test matrix.
- TypeScript compiler and bundler settings, source maps, and single portable Engine bundle distribution.
- Provider execution isolation, permissions, time/memory/output limits, cancellation, and trust policy; isolation must cover imports and top-level module evaluation.
- Error reporting and last-known-good JSON retention.
- Dependency graph, cache key/content-hash design, and incremental invalidation.
- Host-owned worker/thread scheduling, Engine instance lifetime/concurrency, and cancellation integration.
- Atomic host publication, persistence, and renderer notification mechanism.

## 66. Historical JavaScript provider API and compiled JSON questions (superseded)

- Exact n0 namespaces, constructors, argument signatures, and TypeScript types for Geometry, Effects, Typography, Iconography, and Motion; Material and Color category contracts are specified by D-127.
- Remaining canonical category output fields, data types, units, and validation rules for Geometry, Effects, Typography, Iconography, and Motion; Material and Color output schemas are specified by D-127.
- Full metadata/settings schema and supported settings controls.
- Cross-category dependency compatibility/range declarations and provider API compatibility policy.
- Whole-generation JSON schema, required fields, versioning, and migrations.
- Color appearance/variant resolution context, including the still-open global-versus-component Expressive/Restrained policy.
- Numeric representation, deterministic serialization, and asset reference/embedding strategy.
- Basic actionable-log formatting and source-location details.

The provider root descriptor, synchronous compile(context) entry, createEngine()/engine.compile(request) host API, and ES2016 ESM baseline are specified in D-124–D-126. Material and Color category API signatures/types and JSON representations are specified in D-127. Renderer adapter ABI and Engine graphics-capability negotiation are outside the Engine boundary.

## 67. Configuration

- Exact configuration syntax.
- File discovery and include/import rules.
- Merge behavior across multiple files.
- Conflict behavior.
- Deletion/reset semantics.
- Schema version location.
- Migration format and recovery.
- Live update protocol.
- Which settings trigger recompilation and which can update renderer state directly.
- Export/import format.
- Safe application when a user config is invalid.

The agreed precedence remains fixed unless the owner changes it:
1. Layer defaults.
2. System configuration.
3. User configuration.

## 68. Geometry

- Exact typed segment-record field names, path/transform serialization, and versioning.
- Exact intermediate path/profile construction for the approved linear morph (t=P_c).
- Smoothing range, response curve, endpoint semantics, canonical join construction, G2 feasibility tests, and numeric continuity tolerances.
- Exact offset-curve construction for supported primitives, adaptive subdivision strategy, and numeric approximation tolerances.
- Exact combination rule and values for absolute and scale-relative maximum-deviation bounds.
- Region classification/reconstruction tolerances for concave and self-intersecting offsets.
- Exact calculation of the largest valid inset and the common reduction factor for the smallest affected shared geometry group.
- Transform matrix/record representation, degenerate-transform validation, and winding-normalization tolerances. Parent/local composition order and reflection support are approved.
- SVG path/compound-contour mapping, reliable-conversion criteria, diagnostic schema, and round-trip tolerances.
- Stroke-width token ownership, stroke-role catalogue, numeric miter-limit range/fallback behavior, and renderer mapping.
- Shape/contour validity tolerances and diagnostic structure. Frame is separate and deferred; notches are not Geometry features.
- Padding/inset token assignments, Geometry scaling equations, full shape-role catalogue, and small-size/minimum-feature behavior.

## 69. Other design domains

- Spacing/density scale and responsive behavior.
- Exact V1 color inputs and calculations.
- Semantic color roles.
- Contrast correction.
- Surface fill/material model.
- Gradient grammar.
- Blur/transparency fallback.
- Effect-quality definitions and budgets.
- Typography roles and defaults.
- Icon provider choice and rules.
- Motion vocabulary and timings.
- Complete component inventory.
- Component states and interaction contracts.
- Desktop accessibility behavior.
- Performance requirements.

---

# Part XIII — Execution plan and sequencing

## 70. Phase 0 — Context and documentation foundation

Goals:
- Establish repository identity.
- Preserve the project's vision and architecture context.
- Create handover instructions for future agents.
- Establish a master plan.
- Separate root planning files from public documentation.
- Establish the N0metry logo and palette.

Tasks:
- [x] Create the N0metry documentation repository from Starlight-N0ct boilerplate.
- [x] Establish README, AGENTS, VISION, PROJECT-STATE, DECISIONS, and ROADMAP.
- [x] Create Foundations documentation topic.
- [x] Create initial Architecture & Ecosystem Overview draft.
- [x] Create initial terminology glossary.
- [x] Create Design Laws topic and index.
- [x] Create Design Principles draft.
- [x] Create Geometry draft.
- [x] Add the comprehensive N0METRY-MASTER-PLAN.md handover document.
- [ ] Review the master plan with the owner and reconcile any corrections.
- [x] Adopt the owner-supplied N0metry N-mark SVG and remove only the background outside its rounded gradient tile; interior tile background remains opaque (D-094).
- [x] Reconcile the root handover files with the current PR and branch state in the active documentation PR.
- [x] Review the merged PR #2 change set and confirm a successful production build after correcting the Starlight logo and MDX math issues.
- [ ] Obtain owner approval for the documentation foundation.

## 71. Phase 1 — Base architecture specification

Goals:
- Establish the canonical vocabulary and type-safe design-token model.
- Define Surface role vocabulary, category-layer ownership, host-supplied JavaScript roots, root-owned ESM composition, typed n0 authoring, dependencies, and output laws.
- Define the V1 color input and semantic derivation architecture.
- Identify and resolve cross-domain flaws before the Engine is designed.

Tasks:
- Review the Architecture and Ecosystem Overview.
- Approve the shared terminology and provider/layer meanings.
- Approve token classes, identifier grammar, type system, ownership, aliasing, and resolution.
- Approve one host-supplied JavaScript ESM root per category layer, with root-owned imports and composition; defer package/install/distribution procedure.
- Approve the canonical Surface role authority and role-addressed Geometry/Material ownership and dependency contracts.
- Approve the Material `fill`/`opacity` object and typed paint DSL/compiler boundary (D-109–D-111).
- Approve V1 source-color controls, semantic roles, light/dark derivation, contrast, compositing, and gamut rules.
- Review the architecture risk register and close or defer Critical/High risks.
- Update DECISIONS.md, PROJECT-STATE.md, ROADMAP.md, and the public specifications.

Do not begin Engine or platform implementation.

## 72. Phase 2 — Complete V1 design laws

Recommended order:

1. Design Principles (approved 2026-12-16; see D-030).
2. Dimensions, Spacing, Density, and Scaling, reconciled with the typed token model.
3. Geometry.
4. Expand the Color architecture draft into a complete normative V1 Color law.
5. Surface Roles — complete the fixed semantic role catalogue and role coverage rules.
6. Materials — complete paint expressions, opacity, compositing, gradients, and renderer-neutral Material conformance.
7. Effects.
8. Typography.
9. Iconography.
10. Motion.
11. Primitives and Components.
12. Interaction (generic component behavior and input laws only; not a provider category).
13. Accessibility.
14. Performance.
15. Cross-domain consistency review.

The base architecture phase establishes the vocabulary, token model, provider/layer boundary, and color architecture before these detailed laws are frozen.

Geometry and Dimensions should be coordinated because geometry uses padding, component dimensions, font metrics, and scale.

Color should precede final Surface-role and Material/Effects definitions because Material and Effects consume semantic Color values.

Components should be finalized after the primitive, Geometry, Surface-role, Material, typography, motion, and generic interaction rules are stable.

Accessibility and performance must be considered during all domains, then given dedicated conformance documents.

Each domain is drafted, reviewed, corrected, and only then marked complete. Do not create empty pages and tick them merely because the filenames exist.

## 73. Phase 3 — Provider and skin specification

Define:
- Category-layer metadata/settings schema and category-specific output schemas.
- Provider identity/version grammar, dependency compatibility/range syntax, and category-layer compatibility policy.
- Host source-loading and module-resolution interface for roots stored in arbitrary locations.
- Minimum supported Qt/Quickshell release and end-to-end compatibility test matrix.
- TypeScript authoring/build pipeline and single-bundle Engine distribution.
- Remaining Engine-owned n0.* constructor signatures and category-specific output contracts.
- One complete compiled JSON schema, versioning, migrations, and asset representation.
- Dependencies and compatibility.
- Skin selection/composition and host-to-Engine API lifecycle.
- Provider execution isolation, permissions, resource limits, and actionable diagnostics.
- Provider-group/category-layer packaging and archive/manifest/install/distribution procedure, to be discussed separately.

Provider specifications should be based on the approved design laws, not invented separately.

## 74. Phase 4 — Engine architecture specification

Define:
- Configuration syntax, effective setting derivation, and merge rules.
- Configuration manager responsibilities and provider-settings discovery.
- Versioned JSON schema and migration.
- Host module loading, compile scheduling, dependency graph, and invalidation behavior.
- Deterministic content hashes and cache behavior.
- Complete JSON serialization and host persistence/publication.
- Last-known-good retention, atomic publication, rollback, and renderer notification.
- Provider isolation, resource limits, cancellation, and trust policy.
- Settings metadata discovery and import/export.

Review and approve this architecture before implementation.

## 75. Phase 5 — Qt / Quickshell implementation planning

Only after the design laws and required contracts are approved:
- Map laws to Qt Quick rendering responsibilities.
- Define common primitives.
- Define semantic components and API boundaries.
- Define how independent Qt applications consume the bundle.
- Define Quickshell integration.
- Define configuration and engine IPC/interfaces.
- Define test and conformance suites.
- Define performance and accessibility validation.
- Define release/versioning strategy.

The desktop renderer must consume the engine's compiled output rather than reimplement the provider system.

## 76. Phase 6 — V1 implementation

Implementation sequence should be determined by the approved engine architecture, but expected work includes:
- Central engine/compiler.
- Configuration manager and migrations.
- Provider loading/validation/execution.
- Provider package handling.
- Skin composition.
- Compiled bundle generation and caching.
- Qt / Qt Quick renderer and primitives.
- Settings application.
- Quickshell integration.
- Reference providers and initial skin.
- Conformance tests across independent applications.

This phase must not start before the V1 design specification and required contracts are approved.

## 77. Phase 7 — Future expansion

Deferred/future:
- Web renderer/library based on the same specification.
- Advanced wallpaper-based color engine (V2).
- Community provider discovery/distribution expansion.
- Additional rendering backends if justified.

---

# Part XIV — Current repository and handover state

## 78. Repository status

- Repository: n0ctanedev/n0metry-ui.
- Documentation framework: Astro + Starlight + Starlight-N0ct.
- The repository was created from a Starlight-N0ct boilerplate.
- Blog/publication sample content was removed.
- The site has Foundations, Design Laws, Guides, and Reference sections.
- The default documentation theme identity was changed to N0metry; the existing brand palette was retained from the N0ctane theme.
- V1 documentation is still a collection of drafts; it is not a finished specification.

## 79. Pull-request and branch workflow

PR #2 through PR #8 are historical and merged into `main`. PR #8 (`docs: technical Surface spec and live Color Visualizer`) was merged on 2026-12-18 at `8fd9edaee8281df8aa649f69142d59413c811561`.

PR #9 — owner-supplied N0metry logo and Color Mode Comparison — was merged into `main` on 2026-12-18 at `2f839e8657715d54d77a74d0f409fe6c91561907`. The owner subsequently requested removing the comparison showcase and rebuilding the Color Visualizer around real layer-owned calculations. PR #10 and PR #11 implemented the historical N0ir/Prism experiments, Neon, semantic icon roles, and multi-app previews; both are merged. PR #12 completed the independent N0ir/Prism prototype, but that lineup was later superseded by the four-model experiment and the locked N0ir V1 default in D-100 and D-102–D-104. It is historical, not an active follow-up or current built-in provider requirement. PR #33 — [docs: define V1 provider root and Engine invocation API](https://github.com/n0ctanedev/n0metry-ui/pull/33) — is merged at `1c27bbbf3297410ab6f4cb76335f82066c9487f4`; its post-merge documentation deployment succeeded (Actions run #51616269678). PR #34 — [docs: specify typed Material and Color provider APIs](https://github.com/n0ctanedev/n0metry-ui/pull/34) — is the current D-127 workstream; check its latest CI and deployment before reporting it complete.

The owner's standing instruction is:

- All future work MUST be performed on a dedicated working branch and submitted through a pull request.
- Agents MUST NOT commit directly to `main` or another default/protected branch by default.
- Direct work on `main` is permitted only when the owner explicitly requests it for that specific task.
- A general request to continue, fix, or implement something is NOT permission to bypass the branch-and-PR workflow.
- Before creating a branch, fetch the latest base-branch head and branch from that exact commit.
- When the owner says to continue working on an existing PR, continue on that PR's branch rather than opening a replacement.
- Under the repository's owner-approved automatic CI merge policy, a contributor MUST squash-merge a mergeable PR once the latest head has all required checks successful and any repository-required approvals are present. Do not merge while checks are pending/failing, conflicts exist, or an explicit owner hold requires the PR to remain open. Do not wait for a separate merge confirmation after all required gates pass.

## 80. Existing public documentation and reference contracts

Current human-facing content under `src/content/docs/` includes:

- Foundations: architecture, architecture risks, Engine/host integration, provider-root/Engine API, layers/providers/scripting, terminology, and their cross-references.
- Design laws: Design Principles, Dimensions and Spacing, Geometry, the locked N0ir Color System, Color Perception, the Color Visualizer guide, the canonical 25-role Surface registry, the Materials V1 paint/rendering law, and the typed Design Token System.
- Reference: [Material and Color Provider API V1](/reference/material-color-api-v1/), which specifies D-127's TypeScript-facing authoring operations, complete category outputs, validation/error behavior, and portable JSON payloads.

The canonical Surface and Color registries are approved and closed. The Color provider's built-in V1 default is N0ir; older Prism and multi-model experiments remain historical rather than active built-in V1 options. Material/Color authoring and category output schemas are specified by D-127. The exact APIs for other provider categories, whole-generation JSON schema/versioning, provider metadata/settings/compatibility, host integration matrix, runtime isolation, and numeric conformance remain open.

The interactive [Color Visualizer](/design-laws/color-visualizer/) is a development companion for the N0ir provider. Its current implementation uses the N0ir/OKLCH calculation; the former two-layer N0ir/Prism Visualizer lineup is historical. Development diagnostics do not become canonical category-output fields.

## 81. Logo state

The owner supplied and approved the current N0metry logo artwork. The canonical mark is the square geometric N with its construction grid and circular geometry, inside a rounded gradient frame.

- Use the exact supplied artwork for all logo placements: README, Starlight header, documentation homepage, and favicon.
- The background outside the rounded gradient frame is transparent.
- The background inside the rounded gradient tile remains opaque.
- Preserve the supplied gradient, geometry, construction marks, and upright N. Only remove the outer full-artboard background rectangle.
- Do not restore the obsolete monitor lockup or yellow-forward logo direction, and do not create alternate logo artwork without an explicit request.

The public and source assets are `public/logos/n0metry.svg`, `src/assets/n0metry.svg`, `public/favicons/n0metry.svg`, and `public/favicon.svg`. All four files MUST contain the same cleaned SVG artwork. D-094 is the durable record of this direction.

## 82. Build and verification discipline

Do not claim the documentation build succeeds unless it has been run and verified.

A successful GitHub Actions production build was verified after the Starlight header logo source path and Sätteri-compatible Geometry math delimiters were corrected. The build generated a Pages artifact, and the artifact was inspected for the configured `/n0metry-ui/` base path and duplicate prefixes. GitHub Actions run #107 passed for the current PR #10 code and documentation head: all 8 Default Color Calculation Layer tests passed, the Astro build succeeded, and a GitHub Pages artifact was uploaded. The artifact was inspected to verify the homepage, Color Visualizer splash, and in-app logo URLs resolve to `/n0metry-ui/_astro/n0metry...svg`; the obsolete Color Mode Comparison route is absent. The deploy job was skipped for the pull-request event. Verify the latest PR workflow before merge.

The expanded site-content build passed in GitHub Actions run #37 on the previous PR head (PR #5). The owner-approved geometry/color follow-up now requires a fresh PR build. The deploy job should be gated off for a pull_request event; no production deployment should occur.

For every later documentation change, inspect the relevant GitHub Actions run and fix any new errors on the active PR branch.

Visual SVG assets should be checked at both large size and favicon size. Check:
- Legibility at small sizes.
- Opaque favicon background.
- Correct upright N letterform.
- Exact approved logo colors (do not invent yellow values before owner approval).
- Correct monitor/no-monitor variants.
- No broken asset references.
- Correct documentation base-path behavior.

## 83. Historical pre-migration next actions (superseded by MIGRATION-PLAN.md)

This section records the old D-127/JavaScript Engine workstream. PR #34 and the old JS/JSON API are historical. The current work is controlled only by M01–M18 in `MIGRATION-PLAN.md`; do not resume the old portable Engine, category JSON, host loader, or renderer contracts.

Reusable content includes the mathematical Material paint kinds and equations, the semantic fill/independent-opacity meaning, the closed 21 Color roles, both Light/Dark appearances and Expressive/Restrained palette variants, and their numerical conformance requirements. Their QML-facing API and provider-object contracts are being redefined by the current migration. Packaging and Linux host integration are addressed in their ordered steps.

# Part XV — Historical pre-migration architecture summary (superseded by D-131/D-132)

N0metry's former direction was a portable JavaScript/TypeScript Engine with ESM category roots and one compiled JSON document consumed by Qt, Quickshell, Web, and other renderers. This description is preserved only to explain the architecture that the owner later superseded. It is not a current product summary and MUST NOT be used as implementation guidance.

The active product is Linux desktop + Qt Quick/QML, with actual QML provider types/objects/Components selected behind stable N0metry facades. Mathematical/semantic Design Laws remain implementation-independent wherever meaningful; the runtime and public application API are Qt/QML-dependent. The Astro/Starlight site is documentation only. The current architecture and sequential implementation plan are maintained in `MIGRATION-PLAN.md`, [Design Law and Runtime Boundaries](/foundations/architecture-boundaries/), and `MIGRATION-BOUNDARY-MAP.md`.

---

**End of current master plan.** This document should evolve as the owner makes decisions. Preserve the full history of intent, mark superseded ideas, and never silently convert open questions into canonical rules.


### Historical Color Visualizer follow-up — Neon and multi-app preview

The visualizer exposes three distinct controls: Contrast (role-base lightness and tonal separation), Chroma (neutral-to-seed saturation interpolation), and Neon (additional vibrance plus chroma-weighted luminosity). The draft calculation adds semantic icon.primary, icon.secondary, and icon.muted roles so icon color is derived from the active seed rather than a fixed dull accent. Light-mode subtle/strong border endpoints have been brought closer to the surface tones to reduce excessive separation. The UI is reorganized into a sticky left settings/token/inspector rail and a right preview stack containing a file manager, notes editor, and music player. The logo is supplied through Starlight splash hero frontmatter. Numeric Neon curves and all role coefficients remain unapproved draft values.


The previous Color Visualizer follow-up was [PR #11](https://github.com/n0ctanedev/n0metry-ui/pull/11), merged into `main`. Its latest verified head was `ccc6a1dabdbb6d5bea7179b025490c59b4f787fd`; Actions run #118 passed and the Pages artifact was inspected. The deployment job was skipped for the pull-request event.

### Historical Color-layer proposal — independent N0ir and Prism prototypes (superseded)

**Historical snapshot:** this section records the 2026-12-19 N0ir/Prism prototype and the early two-provider architecture. That proposal was subsequently superseded by the four-model comparison and the owner's OKLCH/N0ir V1 selection (D-100 and D-102–D-104). Prism's dual-seed implementation is not a current built-in V1 provider requirement. Do not use this section to infer the current provider lineup; [Color System](/design-laws/color/) and the latest D-127 category API are authoritative.

The prior Color Visualizer refinement is historical in merged PR #11. The old follow-up was on `feat/independent-color-layers-rendering`.

The 2026-12-19 owner clarification treated N0ir and Prism as independent, separately selectable Color layers rather than a mode switch inside one provider. N0ir accepted one seed and derived two tint variants; Prism accepted two seeds and mapped one to each variant. Both used a shared semantic-role output shape. This is preserved as historical design context, not as the active V1 provider or authoring contract.

The owner-agreed pipeline is:

1. Resolve a neutral/base shade for each semantic role and selected appearance.
2. Apply Contrast to establish the role's lightness and tonal separation.
3. Apply Chroma by interpolating from neutral to the seed-hued saturation target at the same role-base lightness.
4. Apply Neon by expanding chroma beyond Chroma's normal target toward the usable output-gamut limit, plus a positive lightness lift weighted by the chroma already present.
5. Apply a final accessibility guard only where a required semantic pairing would otherwise fail.

Neon is vibrance plus luminosity, not glow/bloom. Those remain Effects responsibilities. The current preview reserves saturation headroom for Neon and uses a provisional OKLCH lightness-lift curve; exact percentages/curves are not canonical until the Color law is finalized. Light-mode icons now have independent appearance-aware tones instead of inheriting text-secondary tones.

The implementation branch has separate modules at `src/lib/n0ir-color-layer.js`, `src/lib/prism-color-layer.js`, and shared math/composition utilities at `src/lib/color-layer-calculation.js`. The draft is tracked in [PR #12](https://github.com/n0ctanedev/n0metry-ui/pull/12); CI run #127 passed (12/12 tests, Astro build, artifact upload); deployment was skipped for the pull request.


---

# Latest owner-directed Color System reset — 2026-12-19

This addendum supersedes the older current-state Color instructions above where they describe the active N0ir/Prism Visualizer lineup. The earlier N0ir/Prism work remains useful project history, but the owner has requested a fresh four-model experiment because the Light-mode output was unacceptable.

## Current branch and workflow

- Main base SHA: `c98fa1e2d5fbafce1622b4b77938ef8451068caa`.
- Working branch: `feat/experimental-color-layers`.
- The branch starts from current main, where PR #12 had already been merged.
- Do not merge the experiment without explicit owner approval.
- All implementation must remain on the dedicated branch and be delivered in a PR.

## Four single-seed algorithms

The Visualizer exposes an Operating Layer dropdown and exactly one seed control. Each algorithm independently generates the complete palette and accepts the shared settings: appearance, Chroma, Contrast, and Neon.

1. **OKLCH** — OKLab/OKLCH polar generation with hue-preserving chroma-reduction gamut mapping.
2. **HCT** — CAM16 hue/chroma plus CIE L* tone via the Material Color Utilities HCT solver.
3. **HSLuv** — CIELUV lightness/hue with saturation normalized against the sRGB gamut boundary at each hue/lightness pair.
4. **CIELAB** — classic CIE 1976 L*a*b* / L*C*h° with an explicit per-tone/hue sRGB chroma-boundary search.

These are independent algorithms, not four color skins or labels over one shared generator. Shared utilities may cover conversions, relative-luminance measurements, role metadata, accessibility checks, and the output schema. They must not supply a hidden universal palette generator.

All layers accept exactly one seed. Each publishes two variants per semantic role: Expressive and Restrained. Both variants are derived from the same seed; there is no second-seed/Prism path in the active Visualizer.

## Shared user-facing control meanings

- **Contrast:** Each Light/Dark mode has its own role-tone map. Contrast expands role tones away from the midpoint of the active model's tone coordinate: light roles become lighter and dark roles darker. This control never changes accessibility thresholds.
- **Chroma:** Adds role-weighted seed hue/chroma by moving from a neutral role tone toward that layer's normal in-gamut saturation target.
- **Neon:** Pushes chroma beyond Chroma's normal target toward the available sRGB boundary and adds a modest positive tone lift weighted by the chroma already present. Neutral roles receive little lift. Neon does not generate glow, blur, bloom, or halo.

The conceptual order remains: appearance-specific role tone → Contrast → Chroma → Neon → final accessibility guard. The four models implement these operations in their own coordinate systems and gamut solvers.

## Readability and perceptual research

The design research is maintained in `src/content/docs/design-laws/color-perception.mdx`. Principal references include:
- W3C CSS Color Module Level 4 for OKLab/OKLCH perceptual-space properties.
- CIE 248:2022 CIECAM16 for viewing-condition-aware color appearance.
- Material Color Utilities HCT and the published HSLuv gamut-boundary mathematics.
- Research on the Helmholtz–Kohlrausch effect, showing that chroma can alter perceived brightness, while the exact effect depends on stimulus/viewing conditions.
- WCAG 2.2 SC 1.4.3, 1.4.11, and 1.4.1.

Implementation requirements:
- Fixed AA baseline: 4.5:1 for normal text; 3:1 for meaningful non-text UI.
- Contrast slider values must never alter these targets.
- Both modes use separately designed role-tone maps.
- Color alone must not communicate important state.
- The H–K effect is a motivation for a vibrance-aware Neon control, not a claim that the current simple tone lift is a complete perceptual brightness model.
- Numeric curves and role weights remain experimental until visual review.

## Current implementation files

- `src/lib/color-math.js`: shared low-level conversions, sRGB relative luminance, contrast ratio, and OKLCH diagnostics.
- `src/lib/color-layer-core.js`: semantic role catalogue, appearance tone maps, fixed contrast targets, minimal final correction, and the shared output contract. It does not calculate the layer's palette.
- `src/lib/oklch-color-layer.js`: OKLCH generator.
- `src/lib/hct-color-layer.js`: HCT generator using `@material/material-color-utilities`.
- `src/lib/hsluv-color-layer.js`: HSLuv generator and its CIELUV/sRGB gamut-boundary mathematics.
- `src/lib/lab-color-layer.js`: CIELAB LCh generator.
- `src/components/ColorVisualizer.astro`: one-seed controls, Operating Layer dropdown, paired semantic token inspector, and app previews.
- `src/lib/color-layer-calculation.test.js`: cross-layer conformance and control-response tests.

The prior modules `n0ir-color-layer.js`, `prism-color-layer.js`, and `color-layer-calculation.js` were removed from the active code because they implemented the superseded calculation structure.

## Validation gates

Before requesting owner review:
1. Verify all four independent algorithms through Node tests and CI.
2. Test light/dark palettes across varied seed hues and low/high Chroma, Contrast, and Neon settings.
3. Verify the shared output contract (all semantic roles, two variants, stable metadata).
4. Verify fixed contrast pairings for text and meaningful non-text roles; report failures rather than suppressing them.
5. Build the Astro site and inspect the generated Color Visualizer artifact for the dropdown, one seed input, all four layer choices, all three controls, and all three app previews.
6. Inspect Light mode first, especially surfaces, text, icons, borders, focus, status colors, and selection.
7. Keep every layer provisional. Ask the owner to choose or revise an algorithm before making any one model canonical or merging the PR.

---


## Four-model Color experiment validation update — 2026-12-19

PR #13 is open as a draft on `feat/experimental-color-layers`. GitHub Actions run #136 (`50476041357`) completed successfully:

- 14/14 Node tests passed, including every layer, both appearances, all three control responses, fixed text and non-text contrast, tonal-role ordering, and seven representative seed hues.
- Astro built all 37 pages successfully.
- The GitHub Pages artifact was uploaded and inspected. The generated Visualizer route contains all four Operating Layer dropdown options (OKLCH, HCT, HSLuv, CIELAB), one seed input, the Chroma/Contrast/Neon controls, and the file-manager, Notes, and Music Player previews. The Color Perception & Readability route is also present.
- The deploy job was skipped for the PR event; nothing was deployed.

After run #136, the OKLab matrix coefficient in the shared diagnostic conversion was corrected to the canonical coefficient. The follow-up is verified by GitHub Actions run #140: all 14 tests passed, the 37-page Astro build passed, and the refreshed Pages artifact uploaded successfully. The artifact was re-inspected.

Automated role-pairing tests pass across both appearances and the tested seed matrix. However, this does not replace visual human review of the rendered palettes. The owner still needs to compare the four algorithms in Light and Dark previews before choosing a preferred model. No model is canonical and no merge is authorized.


---

# Latest owner decision — canonical OKLCH Color layer (2026-12-20)

This section supersedes the previous four-model comparison addendum and any older master-plan section that describes N0ir/Prism as active V1 layers, HCT/HSLuv/CIELAB as active Visualizer options, or OKLCH as merely a provisional candidate.

## Owner selection and branch

- The owner explicitly selected **OKLCH** as the canonical V1 Color calculation space.
- The merged four-model PR #13 is historical. The active implementation branch is `feat/canonical-oklch-color`, based on main SHA `64ddefb0e0c277e0de4092d17e1ee75b548a9b31`.
- Do not keep the four-way dropdown. The active Color Visualizer MUST expose only the canonical OKLCH layer.
- The active Visualizer defaults to a pure red seed `#FF0000`, Chroma 100, Contrast 100, Neon 100, Dark appearance.
- HCT, HSLuv, and CIELAB prototype modules and the Material HCT package dependency have been removed from the active project. The color-space research remains documented as background, not as active category layers.

## Root cause of the washed-out red

The owner supplied a screenshot with seed `#FF0000`, Dark appearance, Chroma 100, Contrast 100, Neon 100. The previous output appeared salmon/pink for three specific calculation reasons:

1. **Seed hue-coordinate mismatch.** The previous seed helper returned an HSL hue angle. It then reused that numerical angle in OKLCH. The spaces have different hue origins. Pure sRGB red is about 29.23° in OKLCH, not 0°. This rotated the generated hue toward a pink/magenta side of red.
2. **Accent lightness was too high.** The previous Dark `action.primary` base tone was L=0.715. Contrast 100% expanded it to L=0.8347. The previous Neon lift then moved it to approximately L=0.8523. At that very high OKLCH lightness, the available sRGB red chroma is much smaller, so the output necessarily reads as pastel.
3. **Neon could not reach full chroma.** The previous formula multiplied the remaining chroma headroom by the same reduced chromatic weight a second time. At the screenshot's primary-action role weight, full Neon still stopped around 90% of the available chroma.

The previous formula therefore had a coordinate error, an inappropriate high accent tone, and a Neon headroom calculation that never reached the gamut boundary.

## Canonical OKLCH source and pipeline

The canonical seed conversion is:

`sRGB hex → normalized sRGB → linear sRGB → OKLab → OKLCH`.

The hue MUST be taken from the OKLCH conversion. HSL/HSV hue degrees MUST NOT be reused. For `#FF0000`, the resolved hue is approximately 29.23°.

The two variants have fixed scales:
- Expressive: 1.00.
- Restrained: 0.62.

### Stage 1 — role-specific base tone

Resolve `L_base` from the independently authored Light/Dark role map. Key chromatic roles are intentionally toned around a saturated accent region; Dark and Light primary action both begin at L=0.607. The accent must not be placed close to white before Chroma is calculated.

### Stage 2 — role-weighted Contrast

Normalize `s = Contrast / 100`. Each role has a Contrast influence `k`; the neutral/surface/text roles default to 1.00, while action/focus/icons/selection/status use lower weights to preserve their identity color.

`e = 0.42 × s × k`

If `L_base ≥ 0.5`:

`L_contrast = 1 − (1 − L_base) × (1 − e)`

Otherwise:

`L_contrast = L_base × (1 − e)`

This means 100% Contrast still makes dark neutral surfaces darker and light neutral roles lighter, but it cannot push the primary red action from L≈0.56 into pastel territory.

### Stage 3 — Chroma's normal target

Normalize `c = Chroma / 100`. Each semantic role has a chroma weight `w`; the variant has scale `v` (1.00 or 0.62).

`q = c × w × v`

At the post-Contrast tone and seed hue, calculate the maximum sRGB chroma `C_max`. Chroma sets the normal target to 78% of the role-adjusted available amount:

`C_normal = C_max × 0.78 × q^1.05`

Examples of canonical role chroma weights:
- Background 0.055; surfaces 0.075–0.110.
- Text 0.035–0.075.
- Icons 0.82 / 0.68 / 0.54.
- Borders 0.20 / 0.42.
- Selection background 0.60.
- Primary action 1.00; focus 0.92.
- Status weights 0.82–0.86.

The broad surfaces remain subtly tinted rather than turning into red slabs. The strong seed identity appears in action, focus, icon, selection, and status roles.

### Stage 4 — Neon headroom and slight lightness lift

Normalize `n = Neon / 100`. Existing chroma weight is `r = C_normal / C_max`.

`ΔL_neon = 0.012 × n × r`

`L_final = clamp(L_contrast + ΔL_neon, 0, 1)`

Recalculate the maximum chroma at the final tone: `C_max_final`.

`p = n × q`

`C_final = C_normal + (C_max_final − C_normal) × p`

At Chroma 100 + Neon 100, the Expressive primary action has `q = 1` and `p = 1`, so it reaches the final tone's in-gamut chroma boundary. Neon lightens by at most 0.012 OKLCH L and does not behave like an exposure/contrast curve. It does not add a glow, blur, bloom, or halo.

### Stage 5 — sRGB gamut mapping

Convert OKLCH → OKLab → linear sRGB. If a channel is outside [0,1], binary-search downward on chroma while preserving hue and lightness. Encode to sRGB only after the color is inside the output gamut.

### Stage 6 — accessibility guard

Check the final declared foreground/background pairings using sRGB relative luminance. Keep WCAG 2.2 AA thresholds fixed: 4.5:1 normal text and 3:1 meaningful non-text UI. If a pairing fails, make the smallest required tone correction; record the correction and report any unreachable pairing.

## Expected red behavior for the supplied screenshot settings

For seed `#FF0000`, Dark appearance, Chroma 100, Contrast 100, Neon 100:

- Source hue: ≈29.23° OKLCH, not 0°.
- Primary action role starts at L=0.607.
- Contrast influence 0.08 raises it only to about L=0.620.
- Chroma sets its normal target at 78% of the final role allowance.
- Neon advances to the final sRGB chroma boundary and lifts L by about 0.0094.
- The final primary accent is approximately `#FF0905`: a strong red with a slight brightness/whitening lift, not a pastel salmon.

The runtime regression test confirms the expected primary-action hex is exactly `#FF0905` for these inputs. The dark surfaces stay dark and mostly neutral by design; vivid red is concentrated where semantic color is meant to stand out.

## Inspector and diagnostics

The Visualizer MUST expose, for each variant:
- Final hex and OKLCH L/C/h.
- Tone after Contrast and tone after Neon.
- Normal Chroma request.
- Actual Neon chroma and final maximum in-gamut chroma.
- Neon progress and the applied lightness lift.
- Gamut-mapping state and final contrast pair.

The Visualizer MUST show OKLCH as locked/canonical, not as one of several selectable experiments.

## Validation gates

- Test pure red hue conversion (approximately 29.23° OKLCH).
- Test red at maximum Chroma/Contrast/Neon: primary accent stays red, high-chroma, and below the pastel tone range.
- Test that Chroma 100 + Neon 100 fills final gamut headroom for the expressive primary action.
- Test that Neon's tone lift is no more than 0.012 and is zero for neutral outputs.
- Test that global Contrast changes neutral hierarchy strongly but only slightly changes accent tone.
- Test both appearances, seven representative hue seeds, deterministic output, and every declared text/non-text pairing.
- Build the Astro site, inspect the generated Visualizer, and verify it has no HCT/HSLuv/CIELAB selector or dependency.
- Do not merge the follow-up until CI and artifact inspection pass.

## Decision and implementation authority

D-102 is the authority for the canonical OKLCH choice and published default curves. The earlier D-100 four-model experiment remains in the history as a completed comparison, not as an open selection task. D-097 and D-099 are concretized for the OKLCH layer by the formulas in this addendum. The Color System law and Visualizer documentation are the user-facing sources of truth.


## Canonical OKLCH CI and artifact verification — 2026-12-20

PR #14 is open as a draft on `feat/canonical-oklch-color`. GitHub Actions run #157 (`50609221919`) passed all 12 canonical OKLCH tests, completed the Astro build (37 pages), and uploaded the Pages artifact. The test suite includes the exact red assertion: seed `#FF0000`, Dark, Chroma 100, Contrast 100, Neon 100 produces Expressive `action.primary = #FF0905`. It also checks OKLCH seed hue ≈29.23°, that max Neon reaches the final gamut boundary, that Neon's L lift is ≤0.012, that neutral roles receive no Neon lift, that accent tone is protected from global Contrast, and that the declared foreground/background pairings pass over seven hues in both appearances.

The artifact (`github-pages`, id 17357617629) was inspected. The generated Color Visualizer includes the canonical OKLCH label/version, `#FF0000` seed, one-seed control, Chroma/Contrast/Neon descriptions, and stage diagnostics. It contains no four-model dropdown, no HCT/HSLuv/CIELAB layer options, and no Seed B field. The Color Perception route remains present. Deploy was skipped for the PR; nothing was published or merged.


## Final boiling-red calibration — 2026-12-20

The owner clarified the desired accent should be full-strength red with just a little lightness influence from Neon. The action-primary role tone was raised from L=0.560 to **L=0.607** in both Light and Dark; the role-specific Contrast influence remains 0.08 so global Contrast cannot bleach the accent. Neon retains a maximum +0.012 L lift weighted by existing chroma. At the supplied screenshot values (seed #FF0000, Dark, Chroma 100, Contrast 100, Neon 100), the confirmed Expressive primary action is **#FF0905** (OKLCH L≈0.630, H≈29.23°, at the final sRGB chroma boundary). This keeps the red channel at full output while introducing only a tiny green/blue lift; it is not an RGB white mix.

GitHub Actions run #157 (#50609221919) passed all 12 canonical tests, built 37 Astro pages, and uploaded the updated Pages artifact. The artifact was inspected for the red seed, 100% initial controls, canonical OKLCH lock, no alternate model selector/Seed B, token calculation diagnostics, and Color Perception route. The deploy job was skipped for the PR. PR #14 remains draft and unmerged.


---

# Owner-directed Neon overdrive update — 2026-12-20

The owner requested that the current Neon 100% effect become the default/base level and that the Neon control become more powerful. This addendum supersedes earlier descriptions that Neon maxes at 100%, while retaining the existing 100% response exactly.

## Control range and compatibility

- Slider range: 0–300%.
- Default: 100% (labelled `BASE`).
- Neon 0–100 scales the original response.
- Exactly 100% MUST preserve the pre-update palette output byte-for-byte. In particular, the canonical red regression remains `#FF0905` at seed #FF0000, Dark, Chroma 100, Contrast 100, Neon 100.
- Values greater than 100 are labelled `OVERDRIVE` and add a distinct nonlinear response. At 300%, the overdrive curve reaches its maximum.

## Formula

Let `N` be the displayed Neon percentage:

`n_base = clamp(N / 100, 0, 1)`

`d = clamp((N − 100) / 200, 0, 1)^1.25`

With existing chroma ratio `r = C_normal / C_max`:

`ΔL_base = 0.012 × n_base × r`

`ΔL_overdrive = 0.024 × d × r`

`ΔL_total = ΔL_base + ΔL_overdrive`

The previous 100% output is unchanged because at N=100, `n_base=1` and `d=0`. At 300%, the maximum coefficient is 0.036 OKLCH L weighted by existing chroma, three times the previous baseline coefficient.

Baseline chroma progress is `p_base = n_base × q`; overdrive adds `d × q × (1 − p_base)`, making the total progress `p = p_base + d × q × (1 − p_base)`. This gives extra headroom fill above 100% while protecting neutral roles and preserving the old response at 100%.

No artificial glow, blur, bloom, or halo is added. Neon remains a Color-layer vibrance/luminosity control. The Effects layer retains ownership of actual optical effects.

## Implementation and verification gate

The implementation lives in `src/lib/oklch-color-layer.js` and shared validation/output in `src/lib/color-layer-core.js`. `src/components/ColorVisualizer.astro` exposes the 0–300 slider, baseline/overdrive labels, and token-level overdrive diagnostics. Tests must prove exact 100% compatibility, increasing response through 200/300%, hue retention, neutral-role protection, and all fixed accessibility pairings before the change is considered complete.


## Neon overdrive validation — 2026-12-20

PR #15 is open as a draft on `feat/neon-overdrive`. GitHub Actions run #164 (`50613338778`) passed all 16 Node tests, built 37 Astro pages, and uploaded the Pages artifact (`17360572857`). The exact 100% compatibility assertion continues to produce `#FF0905`; the new tests verify that 200% and 300% strengthen chromatic lightness/headroom, preserve red hue, protect neutral roles, and keep fixed WCAG pairings valid. The generated artifact was inspected: Neon slider range is `0–300`, default value is `100`, the output begins `100% · BASE`, helper text explains that overdrive is added on top of the baseline, and the compiled JS includes overdrive progress/lift diagnostics. The deploy job was skipped. PR #15 remains unmerged and awaiting owner review.


Final current-work state: PR #15 is the open draft for the Neon 100-baseline / 300-overdrive follow-up. CI run #164 on the fully synchronized head passed 16/16 tests and the 37-page Astro build. Artifact 17360572857 was inspected: range 0–300, default 100, initial `100% · BASE` output, updated helper text, and compiled overdrive diagnostic code are present. Deployment was skipped.

---

# Current owner-directed Color completion — N0ir V1 lock-in

**Date:** 2026-12-20  
**Active branch:** `feat/lock-n0ir-color-visualizer`  
**Base:** `main` at `a31ecff01d222c94f177b9d6416a8db37e31d352`

This addendum supersedes earlier current-state passages that describe the active built-in Color provider as a generic OKLCH layer, label its coefficients as provisional, or describe the previous Color Visualizer as a comparison experiment.

## Provider identity and calculation-space distinction

- **N0ir** is the built-in default Color provider for N0metry V1.
- **OKLCH** is the internal perceptual calculation space used by N0ir. It is not the provider's identity.
- The N0metry Engine remains provider-agnostic. It validates and publishes the semantic Color output; it MUST NOT implement or silently substitute N0ir's formula.
- The four-model OKLCH/HCT/HSLuv/CIELAB comparison is complete and historical. The active Visualizer contains one selectable/default provider: N0ir.
- Third-party Color providers may use other calculation models but must publish the same semantic role contract and meet applicable accessibility rules.

## Locked N0ir V1 defaults and contract

N0ir V1 is frozen with:
- One fully saturated sRGB seed, default `#FF0000`.
- Dark appearance as the initial mode; both independently authored Light and Dark palettes are generated.
- Chroma: default 100%, range 0–100%.
- Contrast: default 100%, range 0–100%.
- Neon: default 100% baseline, range 0–300%. 100% preserves the pre-overdrive palette exactly, including Expressive `action.primary = #FF0905` for the default red settings.
- 21 semantic roles, with Expressive (1.00) and Restrained (0.62) variants.
- Fixed semantic status hues: success 145°, warning 84°, danger 25°, info 245°.
- Fixed WCAG validation targets: 4.5:1 normal text and 3:1 meaningful non-text UI.
- sRGB output with hue-preserving OKLCH chroma-reduction gamut mapping.

The default input/settings tuple for the reference palette is: seed `#FF0000`, Dark, Chroma 100, Contrast 100, Neon 100. The complete computed palette for both appearances and both variants is published in `src/content/docs/design-laws/color.mdx` under “N0ir built-in default palette snapshot”. A 21-role regression snapshot asserts every hex value; it is a generated build output, not a hand-authored swatch table.

### Formula contract

1. Convert the sRGB seed through linear sRGB → OKLab → OKLCH and use its OKLCH hue. Pure red resolves to approximately 29.23°; HSL/HSV hue angles MUST NOT be reused.
2. Resolve the independent Light/Dark base lightness for each semantic role.
3. Apply role-weighted Contrast: `e = 0.42 × (Contrast/100) × k`; for `L_base ≥ 0.5`, `L_contrast = 1 − (1 − L_base)(1 − e)`; otherwise `L_contrast = L_base(1 − e)`.
4. Apply Chroma: `q = (Chroma/100) × w × v`; `C_normal = C_max × 0.78 × q^1.05`. The role weight `w) and variant scale `v) are frozen per semantic role.
5. Apply Neon baseline and overdrive. `n_base = clamp(N/100,0,1)`; `d = clamp((N−100)/200,0,1)^1.25); with `r = C_normal/C_max`, `ΔL = (0.012 n_base + 0.024 d)r`. Chroma progress is `p_base = n_base q), `p = p_base + d q(1−p_base)`. This preserves the old 100% output exactly and gives progressively stronger overdrive above 100%.
6. Map to sRGB by binary-searching downward on OKLCH chroma while retaining requested hue and lightness as far as the gamut boundary permits.
7. Evaluate the declared semantic foreground/background pairings and apply only a minimal accessibility correction; report an unreachable failure rather than silently passing it.

The exact role-tone map, role weights, Contrast influences, variant scales, Neon coefficients, and palette snapshot are in the normative Color System law. A change to any frozen coefficient, default, role, or expected palette requires an explicit Color-law revision, regression update, docs update, and provider-version change.

## Visualizer revamp

`src/components/ColorVisualizer.astro` is being rebuilt as a three-zone workbench:
1. **Settings rail:** N0ir provider lock, appearance, source seed, Chroma, Contrast, Neon, Reset, and JSON export.
2. **Live previews:** File Manager, Notes, and Music Player, all consuming the same live N0ir output. The File Manager is the wide primary preview; Notes and Music Player are compact side-by-side secondary previews when space permits.
3. **Semantic output:** searchable 21-role token list, Expressive/Restrained values, selected-role stage inspector, and live summary swatches for Canvas, Surface, Text, Icon, and Accent. Clicking a summary swatch selects that semantic role.

JSON export includes both appearances and both variants, including per-stage OKLCH coordinates, tone after Contrast, final tone, requested/final/maximum chroma, Neon baseline/overdrive progress and lifts, gamut mapping, formula metadata, and contrast results.

The Color Visualizer guide describes N0ir as the built-in default provider. The Color System law documents the default palette snapshot and formula. Perceptual research is background/supporting evidence; it does not supersede the frozen N0ir formula.

## Current architecture focus — Surface roles, Material and category-layer source model

Owner direction (2026-12-21) reframes the domain boundary:

- Surface is a fixed, specification-owned, tokenized semantic role vocabulary, not a provider. It defines shared names for UI regions such as backgrounds, overlays, interactive surfaces, and frames.
- Material is a provider category. The former Surface paint specification is now the Material specification. Geometry and Material definitions reference the same canonical Surface role identifier.
- D-109–D-114 settle the Surface/Color separation, closed 25-role Surface registry, mandatory Geometry/Material coverage, controlled 21-token Color registry, recommended Surface-to-Color pairings, and stable interaction-state boundary.
- D-119/D-120 supersede the old fixed file layout: one JavaScript ESM root per category layer is supplied by the host, and the root owns imports and complete output composition. Package installation and distribution remain separate.
- D-111 fixes exactly two top-level fields on a Material definition: fill and opacity. The Engine compiles the typed paint data into the single JSON generation; renderers interpret it using their own APIs.
- D-115–D-117 settle the complete V1 Material paint/rendering semantics: no-fill, solid, linear and elliptical radial gradients; normalized component-local fields; pad spread and duplicate-position hard stops; full-affine local/viewport orientation; linear-sRGB premultiplied source-over; and semantics-preserving CPU/GPU rendering.

The source layout is not an archive, installation, update, or distribution decision. The packaging process is deliberately deferred to a separate owner-led discussion.

## Detailed Surface-role and Material work

The canonical Surface and Color registries and V1 Material rendering laws are complete. The remaining Material work is the Engine-facing implementation contract only:

- Exact typed JavaScript n0 paint API/constructor signatures and value schema.
- Host source-loading integration and complete JSON schema/versioning.
- Renderer-specific semantics/conformance guidance (no Engine renderer ABI or graphics capability protocol).
- Appearance/Color-variant token-resolution context.
- Versioned numeric precision and conformance tolerances, including the exact duplicated-stop boundary tie rule.

Keep these open implementation contracts distinct from the approved V1 semantic laws. No provider package/install/distribution procedure is implied.

## Current verification gate

- Verify that the new N0ir layer identity and calculation defaults are exported as provider id `n0ir`, model `OKLab / OKLCH`.
- Run the canonical calculation tests, including the exact 21-role default palette snapshot across Dark/Light and Expressive/Restrained.
- Verify the N0ir Visualizer's settings rail, responsive three-zone workbench, interactive role overview, File Manager/Notes/Music previews, inspector, and JSON export.
- Build all Astro pages; inspect the generated artifact for the N0ir page, default palette values, and documentation.
- Do not merge or deploy without explicit owner approval.


## N0ir Color PR #16 first CI/artifact checkpoint

PR #16 is open as a draft on `feat/lock-n0ir-color-visualizer`. GitHub Actions run #169 (`50616088634`) completed successfully: 17/17 tests passed, including the 21-role default palette snapshot; 37 Astro pages built; Pages artifact `17361737559` uploaded.

The generated site was inspected. The Color Visualizer HTML contains the N0ir provider lock, seed `#FF0000`, Chroma/Contrast/Neon all at 100%, live palette overview buttons for Canvas/Surface/Text/Icon/Accent, File Manager/Notes/Music previews, a token output panel and inspector, and the N0ir JSON export name. The generated CSS contains the three-column desktop workbench and responsive breakpoint rules. The bundled Visualizer JavaScript passes Node syntax validation and includes the full stage-diagnostic export fields. The Color System page includes the 21-row palette snapshot and role-weight/Contrast table. Output section numbering and two normative-wording clarifications were then committed; a final CI run on that newer head is required before merging readiness can be reported.


## N0ir Color completion — final CI and artifact verification

PR #16 is open as a draft on `feat/lock-n0ir-color-visualizer`. GitHub Actions run #173 (`50616377897`) passed all **17 tests**, built all **37 Astro pages**, and uploaded Pages artifact `17362021990`. The new palette snapshot test compares every N0ir role's exact sRGB hex output across Dark/Light and Expressive/Restrained variants at seed `#FF0000`, Chroma 100, Contrast 100, Neon 100.

The final artifact was downloaded and inspected:
- The Color Visualizer route labels N0ir as the built-in default provider and OKLCH as its internal calculation.
- The initial seed is `#FF0000`; Chroma, Contrast, and Neon are 100%; Neon has range 0–300 and labels 100 as the baseline.
- Settings, live application previews, and semantic output/inspector are separate workbench zones.
- The live Canvas, Surface, Text, Icon, and Accent overview buttons are present.
- File Manager, Notes, and Music Player previews are present.
- The bundled JavaScript includes N0ir export filename and full stage diagnostics (tone, chroma, Neon baseline/overdrive, gamut and accessibility); `node --check` passes.
- The bundled CSS contains the three-column desktop workbench plus 1320/860/560px responsive breakpoints.
- The Color System route contains the full role-weight/Contrast table, the N0ir locked default settings, and the exact 21-role four-column palette snapshot.

The deploy job was skipped for the pull-request event. No production deployment or merge occurred. The implementation is ready for owner review. Surface remains the next domain to discuss; its unresolved decisions are explicitly recorded above and in D-093.


### Final N0ir PR verification — run #175

GitHub Actions run #175 (`50616619119`) passed on PR #16's then-current head: 17/17 tests, 37 Astro pages, Pages artifact upload; deploy skipped. Artifact `17362376235` was inspected. It confirms the N0ir provider identity/default values, five live role overview swatches, three application previews, responsive workbench breakpoints, complete per-stage JSON export diagnostics, and the 21-role Dark/Light palette documentation. The bundled Visualizer script passes `node --check`. PR #16 is open as a draft and has not been merged or deployed.

---

## Owner clarification — Material compiler boundary (2026-12-20; terminology aligned 2026-12-21)

D-105 records the accepted direction for Material category-layer output. One Material category layer is active for the category and may perform private definition composition internally. It publishes one renderer-independent declarative result through the Engine-owned Material contract. The compiler accepts only known, versioned fields and typed paint expressions; unknown or arbitrary source/style strings are rejected with diagnostics, never passed through as generated renderer code. QSS/QML/CSS/shader translation is not performed by the Engine; renderers consume the JSON and implement drawing with their own framework.

This was a historical design checkpoint. D-115–D-117 subsequently finalized the V1 paint catalogue and gradient semantics, full-affine orientation, and linear-sRGB source-over. D-119–D-123 then replaced the old provider/runtime and Engine/rendering direction with the JavaScript-root, direct-host, JSON-only architecture. Exact API, source-loading, JSON schema, isolation, Color-variant context, and numeric conformance details remain implementation-contract work.


---

# Current work update — PR #17 Visualizer correction and Surface boundary

**Date:** 2026-12-20  
**Current branch:** `fix/color-visualizer-workbench-layout`  
**Base:** merged PR #16 head `498205756b4daeb59905b494c4ada3589f7b4fc4`  
**PR:** [#17 — fix: correct N0ir Visualizer layout and swatch selection](https://github.com/n0ctanedev/n0metry-ui/pull/17)  
**Head at creation:** `e2c498adf2a5d9546977e7b487e93bbfc03c5038`

PR #16 is merged. Its Visualizer's selected-role inspector had been placed as a separate right-hand column and the mini application previews were laid out side-by-side. PR #17 corrects this:

- The Snippet Inspector is inside the left settings rail, directly below the live palette swatches.
- The File Manager preview is followed by Notes and Music Player in one vertical center column.
- The searchable semantic token catalogue remains separate on the right at wide desktop sizes.
- The overview swatches and generated token rows use the multi-element query helper; the prior implementation called `.forEach()` on single `querySelector()` results, which caused a runtime exception during initial rendering.
- Both interaction surfaces share one validated role-selection handler. It updates selected-state indicators and the left-rail inspector. Copy-chip handling precedes token-row selection.

The Visualizer guide reflects this layout. Source-level structural assertions confirm the inspector appears once inside the settings rail, the previews use a single-column stack, and role selection is unified. GitHub Actions run #183 passed all 17 Color tests and built all 37 Astro pages. Artifact #17364011826 was inspected: the selected-role inspector is inside the settings rail; the center preview stack is a single column; the right token catalogue remains separate; the compiled bundle contains the multi-element collection iteration and delegated click paths for overview swatches and token rows. The compiled Visualizer JavaScript passes `node --check`. The deploy job was skipped.

## Material compiler boundary — D-105 (terminology aligned 2026-12-21)

The owner clarified that one Material category layer is active at a time and may internally compose its role definitions and typed fill expressions. The Engine consumes one Material category output from that layer. That output is renderer-independent and declarative rather than arbitrary native QSS/QML source.

D-105 therefore requires closed-world, typed validation: only explicitly supported, versioned Material records and paint expressions may be emitted. Unknown fields/material types, arbitrary selectors/style strings, undeclared references, executable closures, shader source, and renderer-native code are rejected with structured diagnostics. Rendering frameworks consume the compiled JSON and implement native drawing themselves; there is no Engine renderer-adapter ABI. The Material layer does not ask the compiler to turn arbitrary provider data into generated platform code.

D-105 established the closed-world Material data boundary. D-111 fixed the two-property Material record. D-115–D-117 settled the V1 paint kinds and gradient behavior, affine orientation semantics, and linear-sRGB source-over. D-119–D-123 supersede the earlier language/module/renderer architecture: JavaScript roots compose themselves, the Engine returns one JSON document, and rendering/capability decisions belong to frameworks. Exact API/JSON schemas and numeric conformance remain open.


---

# Current work update — Semantic Tokens app and Surface KaTeX correction

**Date:** 2026-12-20  
**Branch:** `feat/semantic-tokens-app-visualizer`  
**Base:** `main` at `00058fa979d5b64fb3d33605b05915e16130d186`

## Visualizer layout

The requested desktop structure is a two-column workbench:

- The left column contains the N0ir provider controls only: provider identity, appearance, seed, Chroma, Contrast, Neon, Reset, JSON export, and generation status.
- The right column contains four vertically stacked application previews in this exact order: Semantic Tokens, File Manager, Notes, and Music Player.
- The Semantic Tokens preview is a distinct application, not a detached token inspector. It owns its search input and token list. The search matches semantic role label, identifier, group, and either generated tint hex.
- Every semantic role is one card. The semantic name/identifier appears on the left; Tint 1 (Expressive) and Tint 2 (Restrained) appear on the right as rectangular backgrounds filled by their actual generated color and labelled with the corresponding hex value. The foreground text is selected by comparing contrast for dark and light text.
- The prior Palette Snapshot, separate Semantic Output panel, and Snippet Inspector panel are removed.
- All four preview applications consume the same N0ir result. Changes to the provider controls recalculate the shared palette and refresh the four previews.

At narrower widths, the controls collapse above the app stack into a single column.

## Surface page KaTeX syntax

`src/content/docs/design-laws/surfaces.mdx` now uses Markdown math syntax throughout: `$...$` for inline expressions and `$$...$$` for display expressions. The old `\\(...\\)` / `\\[...\\]` wrappers were normalized, math-looking formulas previously enclosed in inline code were changed to math nodes, and transfer-function equations were rewritten as proper mathematical expressions. GLSL pseudocode remains a code block.

The source syntax audit finds no old TeX delimiters or formula-looking code spans. GitHub Actions run #191 passed all 17 Color tests and built all 37 Astro pages. Artifact #17365661172 was inspected: the generated Surfaces and Materials page contains 49 inline KaTeX nodes and 21 display blocks; the Color Visualizer has the two-column structure, Semantic Tokens/File Manager/Notes/Music app previews in order, a search field and token-list mount, and no old Palette Snapshot, Semantic Output, or Snippet Inspector panels. The compiled Visualizer JavaScript passes `node --check`. The deploy job was skipped.


---

# Semantic Tokens Visualizer — screenshot-driven styling correction

**Date:** 2026-12-20  
**Follow-up branch:** `fix/semantic-token-app-styling`  
**Base:** merged PR #18 head `1401e85fe29c1cf80faf40d595c2e94fa6df3cb7`

PR #18 is merged. Owner review of the rendered Semantic Tokens app exposed a visual defect: role labels, identifiers, and color values appeared as loosely concatenated inline fragments instead of a structured token catalogue.

## Root cause

The token groups and token cards are created at runtime by `renderTokenList()` in `src/components/ColorVisualizer.astro`. Their CSS had been authored as ordinary Astro-scoped selectors. JavaScript-created nodes do not receive Astro's generated scope attribute, so the selectors did not match the dynamic descendants. The application shell and search field were styled, but the actual role rows and swatches were not.

## Corrected presentation

- Use explicit Astro `:global(...)` selectors for every dynamically-created token group, row, role label, identifier, values container, swatch, swatch hex label, and empty state.
- Use a consistent three-column structure: role identity, Tint 1 (Expressive), and Tint 2 (Restrained).
- Keep the role name and identifier as a two-level text hierarchy; make the two actual generated colors independent, generously sized swatch cells with contrast-selected hex text.
- Separate semantic categories with readable section labels and a subtle divider rule.
- Provide selected and hover states, focus behavior through the existing control rule, compact tablet sizing, and a stacked mobile arrangement.
- Keep search and palette calculation behavior unchanged; this is a presentation correction, not a change to N0ir's semantic contract or output values.

The component CSS and Visualizer guide have been updated on the follow-up branch. GitHub Actions run #196 passed all 17 Color tests and built all 37 Astro pages; Pages artifact #17371604344 was inspected. Its generated CSS uses parent-scoped / descendant-global selectors that correctly match JavaScript-created token nodes, and includes the three-column desktop layout, category dividers, role/identifier typography, tint swatches, selected/hover states, and the 650px/460px responsive layouts. The built page retains the required preview order and one search/list mount. The compiled Visualizer JavaScript passes `node --check`. The deploy job was skipped. No further merge or deployment is implied by this follow-up.


---

# Semantic Tokens — compact single-screen catalogue

**Date:** 2026-12-20  
**Follow-up branch:** `fix/semantic-tokens-compact-layout`  
**Base:** merged PR #19 head `f0c1748aae19c616c621a4e10ad25e1c450bed92`

The next owner review requested a more compact Semantic Tokens app with all 21 semantic roles visible together without an internal scroll area, and removal of the purple inline-code backgrounds behind token IDs and hex labels.

## Structure

- Keep the existing app header, role count, and search control compact.
- Replace the single long list with a three-column grid of nine category cards: Background, Surface, Text, Icon, Border, Selection, Action, Focus, and Status.
- Each category card owns its own column captions (T1 / T2) and contains only its roles. The rows remain aligned as role identity / Tint 1 / Tint 2.
- Remove the token-list max-height and overflow scrolling. The grid must grow to show all matching role cards; search narrows the visible cards without changing the 21-role contract.
- For narrow screens, progressively collapse the category grid to two columns and then one column; preserve readability and do not introduce an inner scroll container.

## Code-label treatment

The token IDs and hex labels are semantic labels, not code blocks. Reset inherited global `code` styling in this component (background, padding, border, border radius, and shadow) explicitly. Keep the monospace typeface and text color; preserve the generated hex tile's own color fill, which is the only intended background behind the hex label.

This is a presentation-only correction. N0ir calculations, palette values, contrast-based swatch foregrounds, search matching, role selection, and export behavior must not change.

## Verification — GitHub Actions run #201

Run #201 succeeded on the final UI implementation head before the verification-only handover updates: 17/17 Color tests passed, the Astro build completed all 37 pages, and the Pages artifact `17372887714` was inspected. The generated Visualizer stylesheet contains the 3-column category grid, `max-height:none`, `overflow:visible`, and the responsive two-/one-column fallbacks. Its code-label reset compiles to `background:0 0!important`, `padding:0!important`, `border:0!important`, `border-radius:0!important`, and `box-shadow:none!important`. The generated page retains exactly one search input, one token-list mount, and the required Semantic Tokens → File Manager → Notes → Music preview order. Compiled Visualizer JavaScript passes `node --check`. The deploy job was skipped. PR #20 remains open as a draft; no merge or deployment has been performed.


---

# Owner-approved Material paint-orientation decision — D-106

**Date:** 2026-12-20; component-ownership clarification **2026-12-21**  
**Original decision branch:** `feat/surface-gradient-coordinate-modes`  
**Clarification:** owner correction recorded in this revision

The owner selected local Material paint orientation by default and explicitly selectable viewport alignment. The 2026-12-21 clarification establishes that this is a component-level policy: the owning visual component associates a canonical Surface role's Geometry region and Material definition and supplies the orientation context. The component abstraction's final name is not chosen.

## Approved behavior

- The owning visual component associates Geometry region coverage and a Material definition through the canonical Surface role. Material paint does not create an independent shape or separately positioned object.
- **Local orientation is the default.** Material paint orientation follows the component's local orientation. Rotating the component rotates Geometry and spatially varying Material paint together.
- **Viewport-aligned orientation is explicitly selectable.** Geometry continues to rotate and clip the Material paint, but the Material paint orientation remains aligned to the shared viewport axes.
- Material remains associated with the Surface role and moves with the component. Viewport alignment changes orientation behavior only; it does not make Material a viewport-sized stationary field.
- This choice is supplied by the component and applies to its Material rendering context; it is not separately selected on each gradient paint. There is no Gradient layer/provider/object. A linear gradient is one Material paint form. Solid paint and no-fill have no visible orientation difference.
- For linear-gradient paint, start-anchor placement, sample coordinates, sampling domain, and normalized interpolation parameter remain component-relative. Viewport alignment changes the direction's orientation reference only.
- Complete-transform behavior is now fixed by D-116. Local orientation follows the full affine transform, including scale, shear, and reflection. Viewport-aligned orientation keeps field direction/axes aligned to viewport axes, while Geometry continues to transform and clip the paint; anchors and sampling remain component-relative.

## Still open

D-116 now fixes the local and viewport-aligned orientation semantics, including conversion through the complete transform. Only the typed component-to-Material orientation-context field and serialized renderer handoff remain open. The final name of the owning component abstraction is intentionally unspecified. D-107's independent linear-gradient Color-stop interpolation choice (linear-light RGB default or explicitly selected OKLab) is unchanged.

The Materials public draft, Surface Roles specification, DECISIONS.md, PROJECT-STATE.md, ROADMAP.md, and this master-plan handover record use this component-owned interpretation.

# Owner-approved Material decisions — D-107 and D-108

**Date:** 2026-12-20  
**Original branch:** `feat/surface-tokenized-paints-and-interpolation`

## D-107 — two V1 linear-gradient interpolation spaces

V1 linear-gradient fill supports both linear-light RGB and OKLab interpolation. Linear-light RGB is the default; OKLab is an explicit per-gradient option. The renderer MUST use the declared mode rather than choosing independently. Stop colors are resolved first, alpha is premultiplied and unpremultiplied in the selected space, and the unassociated sample is converted to the compositor's linear-light working RGB before source-over composition. This is a Material sampling choice only and does not alter N0ir's locked OKLCH palette-generation calculation.

## D-108 — tokenized Color input with typed literal support

Material definitions SHOULD reference canonical semantic Color tokens inside their `fill` expressions whenever the token expresses the intended meaning. This is the preferred path for shared UI paint and lets the active Color provider supply coherent values across compatible applications and skins.

Material fill expressions support both semantic token references and explicit typed literal Color values for solid paint and supported gradient stops. A token reference resolves through the canonical token registry and active Color provider in the current appearance/variant context; Material consumes the resolved value without copying N0ir hex output or recalculating colors. A literal is permitted for intentional bespoke paint or where no semantic token exists. It must declare Color-space and alpha interpretation, pass validation/conversion, and must not create, override, or shadow a canonical semantic token.

D-111 fixes each Material record to exactly fill and opacity. D-115–D-117 settle the V1 paint-expression kinds, gradient geometry and stop behavior, full-transform orientation, and linear-sRGB source-over. D-119–D-126 define the JavaScript Engine, host-supplied roots, root-owned composition, default-exported provider descriptor, synchronous compile entry, direct createEngine()/compile API, ES2016 ESM baseline, one JSON output, and renderer-owned drawing. Exact category n0 signatures, metadata/settings/output schemas, host loader integration, JSON schema, Color context, provider isolation, and numeric conformance remain open.



---

# Color Visualizer — mobile controls and navbar-aware sticky layout

**Date:** 2026-12-20  
**Branch:** `fix/color-visualizer-mobile-sticky-layout`  
**Base:** `main` at `03162e20e748169e109c64b36c4d4c067c817e44`

Owner requested the Color Visualizer's two-column controls/preview workbench to collapse into one column on mobile/tablet, with controls first and previews below. The controls panel must remain sticky below the site navbar, and its offset must not assume that the navbar is zero-height or allow the panel to be obscured.

The current follow-up:

- Uses one column at and below 860px. The controls are grid row 1; the full preview stack is grid row 2. Every preview spans the available column.
- Keeps the controls sticky on mobile/tablet and desktop. The sticky top and max-height use Starlight's `--sl-nav-height` variable, with a 3.5rem fallback. The controls receive their own bounded overflow area if taller than the remaining viewport.
- Adds a matching `scroll-margin-top` to the Visualizer section so a fragment/anchor jump respects the navbar.
- Updates the public Color Visualizer guide to describe this behavior.

This is a layout/positioning-only change. It does not alter Color provider calculations, the 21 semantic roles, or any preview content.

## Verification — GitHub Actions run #215

Run #215 passed all 17 tests and built all 37 Astro pages. Pages artifact `17377808016` was inspected. The generated Visualizer HTML keeps the settings `<aside>` before the preview stack. The compiled CSS contains the <=860px one-column breakpoint, controls in grid row 1, previews in grid row 2, `position:sticky`, `top:calc(var(--sl-nav-height,3.5rem) + .5rem)`, `max-height:calc(100dvh - var(--sl-nav-height,3.5rem) - 1rem)`, and the matching anchor `scroll-margin-top`. The built site defines `--sl-nav-height` as 3.25rem on narrow screens, 3.5rem at the base breakpoint, and 4rem on wider screens, so the panel offset tracks the actual responsive navbar. The deploy job was skipped for the PR event.


---

# Color Visualizer — compact mobile controls and scroll-region repair

**Date:** 2026-12-21  
**Branch:** `fix/color-visualizer-mobile-controls`  
**Base:** `main` at `1c042d88d5a1560f81bc757a8e9ca2e4493f2c5d`

This follow-up refines the previously merged one-column, navbar-aware mobile workbench. The mobile settings were still a tall vertical form, and the scroll container was the sticky outer panel. The new layout compresses the settings into a responsive grid: provider and appearance share a row, the seed becomes one compact row, and Chroma/Contrast/Neon use a three-column slider row on wider phones with a two-column fallback on narrow phones. Explanatory helper copy is hidden at tablet/mobile widths; the actual controls, Reset, Export, and live state remain available.

The outer settings panel remains sticky below Starlight's `--sl-nav-height` and is bounded by the dynamic viewport. Its inner settings section becomes a focusable, independently scrollable region with contained vertical overscroll and touch momentum scrolling. This separates sticky positioning from scrolling, so constrained-height devices do not depend on the sticky ancestor itself being the scroll surface. The controls remain before the preview stack at <=860px. Desktop workbench layout, N0ir calculations, role output, seed behavior, and export behavior are unchanged.

CI/artifact verification is pending on this branch. The preceding layout PR #24 was merged at `1c042d88d5a1560f81bc757a8e9ca2e4493f2c5d`; its post-merge Pages workflow run #219 completed successfully.


---

# Color Visualizer — compact mobile controls completed and deployed

**Date:** 2026-12-21  
**PR:** [#25 — fix: compact mobile Color controls and repair scrolling](https://github.com/n0ctanedev/n0metry-ui/pull/25)  
**Merge commit:** `4c913f2382f2f50803418b2c4eeb2a2d0a05893e`  
**Branch:** `fix/color-visualizer-mobile-controls`

The mobile settings now use a compact responsive grid. Provider and appearance are paired; the seed has a compact row; Chroma, Contrast, and Neon align side-by-side on wider phones and reflow to a two-column layout on narrow phones. Non-essential helper copy is hidden at mobile/tablet widths without removing any controls, reset/export actions, or live status.

The controls wrapper stays sticky below the responsive Starlight navigation height. The scrollable controls content is a separate keyboard-focusable/touch-scrollable region with an explicit `100dvh`-based max-height, `overflow-y:auto`, contained overscroll, and touch momentum. The wrapper itself does not own scrolling. Controls remain before the preview stack on mobile; desktop layout and N0ir calculations/output are unchanged.

PR CI run #221 passed all 17 Color tests and built all 37 Astro pages. Artifact #17389125906 was inspected: the generated Visualizer markup contains one focusable controls region before the previews, and compiled CSS confirms the sticky navbar offset, wrapper/inner-region scroll separation, inner viewport limit, touch scrolling, and compact 860px / 460px control grids. The merged main workflow run #222 completed successfully, including GitHub Pages deployment.

## Next owner-led architecture/design task

The canonical Surface and Color registries are complete: 25 Surface roles, mandatory Geometry/Material definitions for every role, stable Surface identity across UI states, and 21 controlled Color tokens with recommended pairings. D-106/D-116 define component-supplied orientation: local by default following the complete affine transform, or viewport-aligned with component-relative anchoring while Geometry remains the clipping region.

The V1 Material paint/rendering design laws are now owner-approved under D-115–D-118. The current owner-approved Engine direction is D-119–D-126: one portable TypeScript-authored JavaScript bundle; host-supplied provider roots; root-owned ESM composition; a default-exported provider descriptor with synchronous compile(context); createEngine()/engine.compile(request); ES2016 ESM compatibility; one complete JSON output; renderer-owned drawing; and basic actionable logs. Remaining implementation work includes category n0 signatures/types, metadata/settings/output schemas, host module loading, minimum Qt/Quickshell matrix, JSON schema, Color-variant context, isolation, and numeric conformance. Package installation/distribution remains separate.

---

# Owner-approved Surface and Color catalogue decisions — D-112 through D-114

**Date:** 2026-12-24  
**Status:** Owner-approved and implemented in the public design laws.

## D-112 — Canonical Surface role identifiers and closed V1 catalogue

The exact Surface role identifier grammar is `n0.surface.<family>.<role>`. The canonical V1 registry is closed at 25 roles:

- **background:** canvas, content, panel, raised, sunken
- **overlay:** scrim, modal, popover, tooltip, notification
- **interactive:** primary, secondary, quiet, destructive
- **frame:** subtle, default, strong, focus
- **feedback:** success, warning, danger, information
- **selection:** selected, highlighted, range

The complete identifiers and semantic meanings are in `src/content/docs/design-laws/surfaces.mdx`. This is the complete V1 catalogue, not a provider extension point. Providers MUST NOT add, rename, redefine, omit, or privately alias canonical `n0.surface.*` roles. Any change requires a specification revision and compatibility review.

## D-113 — Mandatory visual coverage, stable state identity, and Geometry Frame boundary

Every one of the 25 canonical Surface roles represents a visual region and MUST have one compatible Geometry definition and one Material definition in every conforming active composition. Geometry and Material definition tables MUST have identical key coverage and MUST use the exact canonical Surface IDs as their join keys. A Material object remains exactly `fill` and `opacity`; a typed transparent/no-fill expression is valid but does not waive the Material record or Geometry definition.

N0metry retains internal UI state specifications. Hover, pressed/active, focus-visible, disabled, selected, checked, expanded, invalid, and busy/loading are examples of component state contexts; their applicability, combinations, precedence, keyboard behavior, and non-color cues belong to shared Interaction and component laws. State does not create a new Surface role ID. Interaction remains a specification domain, not a provider category. This decision does not introduce an Interactivity provider or sound-effect/SFX behavior into N0metry.

The `frame.*` Surface family is included now as semantic structural/focus vocabulary. It does not finalize Geometry's separately deferred Frame concept. Existing approved Geometry region/stroke capabilities remain in use; no notch semantics are introduced.

## D-114 — Closed V1 Color-token registry and recommended Surface pairings

The canonical V1 Color registry is closed at the existing 21 semantic roles, using `n0.color.<family>.<role>`: `background.canvas`; `surface.base`, `surface.raised`, `surface.sunken`, `surface.overlay`; `text.primary`, `text.secondary`, `text.muted`; `icon.primary`, `icon.secondary`, `icon.muted`; `border.subtle`, `border.strong`; `selection.background`, `selection.foreground`; `action.primary`; `focus.ring`; and `status.success`, `status.warning`, `status.danger`, `status.info`.

Color providers MUST publish the same identifiers and meanings. They may calculate different values, but MUST NOT add, remove, rename, redefine, or privately alias canonical `n0.color.*` tokens. New tokens require an explicit Color-law change, compatibility review, and an accepted decision.

The Surface Roles law publishes recommended Color pairings for every canonical Surface role. These are **SHOULD** guidance rather than an inflexible implementation map: independently authored Material providers MAY make a documented semantically appropriate deviation, but SHOULD follow the recommendation to preserve uniform appearance across provider combinations. Deviations do not create new canonical Color tokens. Typed literal Color values remain permitted under D-108 where the controlled catalogue has no suitable semantic token.

# Owner-approved Material V1 rendering contract — D-115 through D-117

**Date:** 2026-12-24  
**Status:** Owner-approved V1 design laws. Exact JavaScript authoring, host loader, JSON serialization, and numeric conformance schemas remain open. Rendering is framework-owned; there is no Engine renderer ABI.

## V1 paint catalogue and gradient behavior

Material V1 has four typed paint-expression kinds: none, solid, linear_gradient, and radial_gradient. Radial gradients are elliptical, defined by a center and positive X/Y radii. Gradient coordinates use the normalized component-local sampling frame. Pad is the only V1 spread mode. Gradients require at least two stops; stop positions are non-decreasing, and duplicate positions are allowed in authored order to define hard transitions. Repeat/reflect spread, focal radial gradients, conic/sweep, image/texture, procedural/noise, arbitrary layered paints, alternative blend modes, and glass/frosted Material are deferred or out of V1.

D-107 remains in force: linear-light sRGB is the default stop-interpolation space and OKLab may be explicitly selected. Both modes resolve Color tokens/literals before interpolation, use alpha-premultiplied stop interpolation, and produce the unassociated paint sample that is converted to linear-light sRGB for compositing.

## Component-supplied orientation and affine transforms

D-106/D-116 settle local orientation as the default: spatial Material paint follows the complete component affine transform alongside Geometry, including rotation, scale, reflection, and shear. Viewport-aligned orientation holds the field direction/axes to viewport axes while Geometry continues to transform and clip it. The field's anchor and sampling domain remain component-relative. A singular transform that prevents viewport-to-component coordinate conversion produces a diagnostic rather than an invented direction or silent mode switch. The exact serialized context field remains open.

## Linear-sRGB compositing and renderer fallback

D-117 sets linear-light sRGB as the canonical V1 Material working/compositing space and premultiplied Porter-Duff source-over as the only V1 compositing operator. Every conforming renderer preserves Color resolution, paint evaluation, Geometry coverage, orientation, opacity/alpha, and source-over semantics. A CPU/raster path is required when GPU execution is unavailable. If no conforming execution path exists, the renderer reports that it cannot satisfy the required behavior and must not silently force opacity, replace a gradient, substitute a Color, or change orientation. Exact GPU/CPU numeric tolerances remain renderer-conformance details; the Engine does not negotiate capabilities or report renderer capability failures.

## Provider source organization and final map assembly

D-118 is a historical decision, superseded by D-120. The current rule requires the Material root to import and compose its own helper modules and return the complete role-keyed Material map. The host resolves the root's ESM import graph. The Engine does not scan folders, load provider-private modules, or merge partial maps; it validates the complete root result and rejects duplicate keys, malformed entries, and incomplete/extra Surface coverage. The final map contains exactly one { fill, opacity } record for every canonical Surface role.

## Remaining implementation contract work

That 2026-12-24 update preceded D-127. Material and Color constructor signatures, typed category outputs, category-level JSON records, and validation are now specified by D-127. Remaining implementation decisions are the other category APIs, provider metadata/settings and dependency compatibility schemas, host-loading integration details, whole-generation JSON schema/versioning, appearance/Color-variant context, component orientation-context fields, provider isolation, duplicate-stop boundary tie rule, and numeric precision/conformance tolerances. The root descriptor and synchronous host compile API are fixed by D-124–D-125. Renderer adapter ABI and Engine graphics-capability negotiation are outside the Engine. Package installation/distribution remains a separate later workstream.


## Owner-approved Engine and provider architecture — D-119 through D-126

**Date:** 2026-12-24. These decisions supersede the earlier Lua runtime and fixed provider-directory proposals.

- **D-119 — JavaScript Engine:** The Engine is authored in TypeScript and distributed as one portable JavaScript ESM bundle. Provider roots use JavaScript ESM; provider TypeScript must be transpiled first. The Engine has no browser-, Node.js-, or QML-specific global dependencies.
- **D-120 — Root-owned composition:** The host loads one root module per selected category layer from any host-supported location. The root imports, organizes, and composes its own helper modules and returns one complete category output. No fixed provider directory, filename, sibling module folder, directory scan, or Engine-side partial-module merge is required.
- **D-121 — Direct host API:** Web, QML/Qt, Quickshell, CLI, and other supported hosts call the Engine directly. Hosts own provider source loading/module resolution, input-change observation and scheduling, and persistence. No mandatory daemon or IPC boundary is imposed.
- **D-122 — One complete JSON generation:** Each successful compile returns one complete, versioned JSON document containing all resolved active category data. The Engine does not render, emit framework code, negotiate graphics capabilities, or define a renderer adapter ABI. Rendering frameworks consume JSON and own all drawing and platform implementation.
- **D-123 — Actionable failures:** Engine failures use basic logs explaining where something failed, what/why it failed, and how the provider author can fix it.
- **D-124 — Provider root descriptor:** each root default-exports metadata and one synchronous compile(context) entry; the Engine receives n0, validated settings, and declared dependencies.
- **D-125 — Host compile API:** createEngine() returns an independent instance with synchronous compile(request); success returns one complete JSON document and failure returns diagnostics without partial output.
- **D-126 — Runtime baseline:** the Engine bundle and transpiled provider roots target ECMAScript 2016 ESM. This does not choose a minimum Qt/Quickshell release.

The following remain open: exact n0 API signatures, metadata/settings/category-output schemas, provider ID/version/dependency compatibility, host module-loader details, minimum Qt/Quickshell and end-to-end compatibility matrix, complete JSON schema/versioning and asset strategy, provider execution isolation and resource limits, Color appearance/variant context, and numeric conformance details. Expressive/Restrained selection as global versus per-component is still undecided. Provider packaging/install/distribution remains a separate workstream.


## 2026-12-30 — D-148 M12 completion and M13 start

M12's corrected QML Geometry boundary is checkpointed on `d4bb38c8d2b68ccb03e8b98c1457cb2fec1974f7` and verified by Qt 6.12.1 QML smoke #52610517331 plus docs build #52610517318. The public Shape has universal Qt Quick Item sizing/layout inputs only; providers own all shape-specific settings, named profiles and the mapping from all 25 canonical Surface roles. N0ir includes rounded/square profiles. The suite passed 48 QML test cases and CTest 1/1. M10-OD-07 remains open.

M13 is complete. The N0ir Color provider exposes the approved tint-pair palette through the public Theme module and Material consumes it against the existing law. Effects stays separate; no Effects behavior/presets may be invented while the repository lacks an approved Effects Design Law. M14 Typography/Iconography/Motion/SFX and M15 canonical Components/Layouts/Primitives are complete and checkpointed; M16 desktop integration is complete; M17 hardening is next.

## 2027-01-01 — M14 provider implementation checkpoint; M15 active

M14 completed the installed QML contracts for Typography, Iconography, Motion and SFX. The public Theme typography facade resolves ten semantic roles using N0metry's UI/text scale snapshot; density does not scale typography and generic system font families remain the fallback because no brand font was approved. The public Icons facade delegates to an installed vector registry with missing-icon diagnostics; this is a bounded starter set, not an owner-approved complete icon pack. Motion consumes the read-only per-engine accessibility snapshot and respects reduced motion. Effects has an installed category contract but remains unavailable because its Design Law is not approved.

SFX contains the complete 89-event registry and typed variants; canonical channel assignment is fixed at 34 Events, 20 Attentions and 35 Response. User overrides change only the WAV path for the same event ID. Presets (All sounds/Events/None), three channel gains, ordered override/typed/event/family fallback, WAV validation and audition/reset UX, coalescing/rate limits, a hard-bounded dedupe history, priority and an eight-voice SoundEffect pool are verified. Real virtual-PulseAudio output and safe no-output behavior are both tested.

Verification on implementation head `df6f7a8a1cb9653f3d023c1c4578c7de1c050b5e`: Qt 6.12.1 QML smoke #53082655613 passed 99 Qt Quick tests and CTest 1/1; the expanded provider-source lint and formatter checks, installed-path/source-hidden tests, 727,292-sample PCM output capture (peak 6,165; RMS 466.55) and separate three-case no-output invocation passed. Documentation build #53082655615 passed. M10-OD-07 remains provisional; production global persistence/cross-process integration remains M16 and hardening remains M17. M15 is complete; M16 is complete; M17 is active.


## 2027-01-02 — M15 canonical Components, Layouts and Primitives checkpoint; M16 active

M15 completed the thirteen approved canonical Components, five Layouts and five Primitives. Canonical Components retain ownership of their semantic state, accessibility role/actions, keyboard/pointer interaction, focus and immutable Surface/SFX bindings. Geometry/Material/Color and SFX remain behind public facades; application composition does not import provider modules. The public-components guide was corrected and its site build passed.

Verification on implementation head ea4462323929bee3d64bf029136228227acb4e6a: Qt 6.12.1 / Ubuntu 24.04 QML platform smoke #53208610175 passed 108 Qt Quick tests and CTest 1/1. Public modules and provider fixtures were staged, QML lint passed, qmlformat parsed 77 files and confirmed canonical formatting for 40 curated sources, and installed-path tests ran after build-tree modules/provider source directories were hidden. The real PulseAudio output check captured 808,278 PCM samples (peak 7,246; RMS 545.69); the separate no-output fallback passed 3/3. Documentation build #53208610173 passed. D-149's shared n0.dimension.padding.surface alias resolves to n0.dimension.space.16 and is regression-tested. The public-control visual wait now correctly waits once for the shared QQuickWindow frame before per-control image captures.

M16 is now the active step: integrate a Quickshell consumer and an independent Qt Quick app using canonical public modules, then verify cross-consumer configuration/provider state, refresh/recovery and failure behavior. M10-OD-07 remains a separate provisional Geometry numerical-conformance gap; Effects behavior remains gated on an approved law; M17 retains physical multi-instance/performance/security/package hardening. PR #37 remains owner-held, open and draft; do not merge or enable auto-merge.


## 2027-01-02 — M16 production desktop integration checkpoint; M17 active

M16 integrates the canonical public N0metry API into the optional Quickshell shell consumer and an independent Qt Quick application. The ordinary Qt Quick consumer is not linked to or dependent on Quickshell. Both consumers use the production host/runtime and share user global configuration and compatible active provider composition while retaining separate per-engine runtime/provider objects.

The Linux host now validates and atomically persists provider settings edits against the active provider's recursive settings metadata and declared Live apply behavior. A debounced filesystem watcher propagates valid changes to active engines; invalid changes retain last-known-good snapshots with diagnostics and recover when corrected. SFX presets, channel gains and WAV remaps use the same host-owned update path. Candidate provider settings state is published atomically with provider composition.

[Qt 6.12.1 QML platform smoke #53231463856](https://github.com/n0ctanedev/n0metry-ui/actions/runs/53231463856) and [documentation build #53231463989](https://github.com/n0ctanedev/n0metry-ui/actions/runs/53231463989) passed on implementation head `3a2c5d039ba20091d2d5aa17bd5b3eb525db37b3`: 108 Qt Quick tests, CTest 5/5, two-engine global/provider integration and recovery, 807,076 PulseAudio samples (peak 12,183; RMS 659.04), and no-output fallback 3/3. The Qt workflow also passed native build, provider installation, QML lint/formatting and installed-path tests after hiding source/build-tree copies.

The runner is offscreen; physical compositor/multi-display validation, hardware performance, distribution packaging and lifecycle/security hardening remain M17. The Effects category remains unavailable pending an approved Effects Design Law; M10-OD-07 remains provisional. PR #37 stays open/draft/unmerged for owner review.
