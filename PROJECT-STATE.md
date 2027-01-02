# N0metry Project State

> Current-state handover. Read [MIGRATION-PLAN.md](MIGRATION-PLAN.md) first while the QML migration is active, then the complete `N0METRY-MASTER-PLAN.md` and `AGENTS.md`.

## Current phase

**Owner-directed Linux/QML-native architecture migration — M01–M16 complete and checkpointed; M17 hardening active.** N0metry is being rewritten as a Linux desktop UI system built primarily with Qt Quick and QML. The public API will use hierarchical QML modules (for example `N0metry.Components`, `N0metry.Layouts`, `N0metry.Theme`), and applications will consume stable canonical N0metry types while N0metry internally wires actual QML provider implementations. No Web renderer, portable JavaScript Engine, JavaScript ESM provider roots, or JSON visual-generation pipeline is part of the new target.

The runtime is Qt/QML-dependent. The design laws and N0ir's mathematical Color/Geometry calculations remain platform-independent where meaningful. The provider model now has eight responsibility domains, adding SFX as a distinct audio-feedback provider separate from visual Effects and Motion. The full ordered scope, acceptance criteria and checkpoint rules are in [MIGRATION-PLAN.md](MIGRATION-PLAN.md).

## Active workstream

- **Repository:** `n0ctanedev/n0metry-ui`.
- **Base branch:** `main`; routine work remains off main.
- **Migration branch:** `Migration`, created from main at `7ac41d7035e62c3b4caafca22c48ee675e3e0afe`.
- **Migration PR:** [#37 — docs: plan Linux/QML-native N0metry architecture migration](https://github.com/n0ctanedev/n0metry-ui/pull/37) (draft, intentionally unmerged).
- **Migration plan:** [MIGRATION-PLAN.md](MIGRATION-PLAN.md).
- **Execution checkpoint:** M01–M14 are complete and checkpointed. D-139 approved the M05 Component/Primitive baseline; D-141 approved the flat provider package; D-142 clarified Component/Engine Surface/SFX ownership. M08 is complete: D-144 and [Global Configuration and Provider Settings](src/content/docs/foundations/configuration-and-settings.mdx) are verified by Qt 6.12.1 QML smoke #52472991084 and documentation build #52472991112 on `315963a37c96411a26b3557b9d4d57b862301e36`; the two-engine observer fixture passes, including invalid-update rejection/last-valid retention. M09 is complete: [Provider Packages, Skin Compositions and Lifecycle](src/content/docs/foundations/provider-packages-and-skin-lifecycle.mdx) and D-145 define provider-group/category manifests, complete eight-category skin.json maps, exact API/version pins and acyclic dependencies, user-owned custom compositions, system trust roots, package-manager lifecycle, explicit orphan cleanup and SFX WAV/PCM asset policy. Documentation build #52474159471 and QML platform smoke #52474159553 passed on candidate `772f6736f8d5697f33acbc227a5f68f40ad98f25`. M10 is complete: D-147 records the owner's decisions; every canonical Color token now supplies provider-computed `tint1`/`tint2` in Light/Dark; Material consumes one or both; Runtime exposes read-only accessibility context for provider layers; Color owns contrast/accessibility adaptation; numeric target/focus geometry is deferred to platform-independent Design Laws. Documentation build #52485640714 and Qt 6.12.1 QML platform smoke #52485640762 both passed on candidate head `5a4b60c516e30d3380b7e9ac8b9870a10c758970`. M11 is complete: the root CMake project builds nine versioned public QML module shells, isolates test modules under `N0metry.Test.*`, and verifies staged public/provider imports after build-tree module copies and source provider packages are hidden. Qt 6.12.1 QML smoke #52534360189 and docs build #52534360217 passed on `f8dcf2aeaac228bdc3f2642d99140d9f7b5788f3`; CTest reported 1/1 passed. M12 is complete as a bounded QML Geometry proof-of-concept after the D-148 API/provider ownership correction. Applications supply only ordinary Qt Quick Item sizing/layout inputs; all corner/smoothing/border parameters and profile/Surface-role mapping are owned by the Geometry provider's recursive settings schema and installed defaults. N0ir supplies rounded and square profiles and maps all 25 canonical Surface roles. The public facade exposes only read-only computed geometry/diagnostics. Qt 6.12.1 QML smoke #52610517331 and docs build #52610517318 passed on `d4bb38c8d2b68ccb03e8b98c1457cb2fec1974f7` (48 Qt Quick Test cases, CTest 1/1). Software/offscreen measurement: 10 ms static renders and 84–85 ms for 256 dimension regenerations per round. The intermediate profile, smoothing and numerical tolerances remain provisional under M10-OD-07. M13 is complete: Qt 6.12.1 QML smoke #52812449350 and documentation build #52812449313 passed on `db5f0f76f8877db75af0918894db14325c85b977` (63 Qt Quick Test cases, CTest 1/1). N0ir Color publishes all 21 tint-pair tokens and Material provides all 25 Surface factories with four paint kinds and tested Geometry-clipped gradients. Effects behavior remains gated on an approved Effects law. M14 Typography/Iconography/Motion/SFX, M15 canonical Components/Layouts/Primitives, and M16 desktop integration are complete and checkpointed. M16 production host persistence, provider-settings refresh/recovery, shared global configuration/active skin, and independent Qt Quick plus Quickshell consumers are verified; M17 hardening is next. M01 audit: [MIGRATION-SUPERSESSION-MAP.md](MIGRATION-SUPERSESSION-MAP.md). M02 platform contract: [Linux and Qt Platform Baseline](src/content/docs/foundations/platform-baseline.mdx). M03 ownership/classification: [MIGRATION-BOUNDARY-MAP.md](MIGRATION-BOUNDARY-MAP.md) and [Design Law and Runtime Boundaries](src/content/docs/foundations/architecture-boundaries.mdx). M04 namespace baseline: [Public QML Namespace](src/content/docs/foundations/qml-namespace.mdx) and D-133 in `DECISIONS.md`. M05 approved API and exhaustive binding inventory: [Public Component and Primitive API](src/content/docs/foundations/component-api.mdx).
- **Workflow:** exactly one migration step at a time. Verify it, mark its checkbox, update this status/roadmap as appropriate, commit the checkpoint to `Migration`, and verify the branch head before starting the next step.
- **Migration PR:** keep draft and unmerged until all steps are complete and the owner reviews the final migration.
- **Legacy draft PR #35:** contains the old compiled-JSON envelope and package/configuration proposals. Inspect and reconcile reusable configuration/package concepts; do not merge its JSON generation contract into the QML design.
- **Legacy draft PR #36:** contains the old Geometry JavaScript/JSON API proposal. Preserve reusable mathematical laws, not the JS constructor/JSON serialization contract.
- **Migration scope is specification-first:** M06 adds a test-only QML provider package/module fixture to prove the contract. It is not a production provider, production runtime, provider selector or installable release.
- **Current repository website:** Astro/Starlight documentation remains a separate documentation-site build; that does not imply a N0metry Web UI runtime.

## M05 public Component/Primitive API — complete

The M05 API catalogue is maintained at [Public Component and Primitive API](src/content/docs/foundations/component-api.mdx). It retains the original eight controls and five layouts, and adds Dialog, Sidebar, FloatingPanel, Menu and MenuItem Components; Primitives now include Surface, Divider, DialogSurface, SidebarSurface and FloatingPanelSurface. Specialized surfaces own visual composition only; semantic Components own overlay lifecycle, placement, focus, dismissal, keyboard navigation and accessibility. Each QML implementation backing a canonical Component hardcodes its exact internal Surface-role and SFX-event bindings as required by N0metry's specification, as part of the framework/N0metry-owned Component implementation; category providers supply only the visual/audio capabilities resolved behind those bindings. Application code only composes Components and sets documented behavior/content, action handlers, enable/state/sizing/layout properties. Runtime configuration, skins and category providers cannot override those bindings. Geometry/Material/Color resolve the bound Surface roles; SFX resolves already-dispatched event IDs to audio. Playback settings follow the owner-directed three-channel model: provider `data.d/` assets and event mappings, user remapping of any canonical event to a compatible local SFX file, Events/Attentions/Response volume gains, and All sounds/Events/None presets. There are no per-event or per-variant gain controls. The existing 25 Surface-role registry is reused unchanged. The SFX proposal includes low-level pointer/keyboard/gamepad phases, per-control lifecycle and semantic outcomes, typed device/key/button/control/state variants, privacy boundaries, deterministic fallback, provider-side cue composition/deduplication, asset preview/validation/reset, and rate-limit/voice implementation policies. D-136/D-137/D-138 record the event, binding and playback-preference contracts. The owner approved the API baseline on 2026-12-27 (D-139). Section 3.5.1 of `component-api.mdx` now records the thirteen-Component inventory, with each Component's internal Surface regions/roles, exact event set, triggering phase, typed context selectors and fixed channel; it also separates host input and host/application outcome events, identifies intentionally unused catalogue events, and audits all Layout/Primitive boundaries. The inventory was audited against the 25-role Surface catalogue, canonical SFX event/channel tables, D-137 immutable-binding rules and D-138 playback controls. All thirteen V1 Components, fourteen used Surface roles, all bound event IDs and Layout/Primitive boundaries are accounted for; intentionally unbound catalogue relationships are explicit. Documentation run #372 and QML smoke run #103 passed on `9d285b7d678b4053c14fffacd27bc533b9dc3abe`. M05 is complete; M06 prototype and owner review are active. No production QML Component, provider implementation or runtime selector has been shipped.

## M06 flat provider package and entry object — complete

The M06 contract is documented in [QML Provider Package and Entry-Object Contract](src/content/docs/foundations/provider-module-contract.mdx). The owner-approved D-141 package has one fixed root `Provider.qml`, host-readable `metadata.json`, immutable `defaults.json`, flat public `qml/` exports, and private `data.d/` assets/helpers. The host loads the root from its staged installed file URL; directory imports supply the exported QML implementation without a provider-specific URI or plugin. Metadata owns identity/dependencies, settingsMetadata owns descriptions/types/constraints only, and defaults.json owns installed values. The Material fixture's public export uses a private `data.d/qml/` helper and is instantiated through the stable test-only N0metry.Components facade. CI hides the source package and removes the build-tree shared support module before CTest, then passes QML platform smoke #52364716810 (Qt 6.12.1, lint and CTest 1/1) and docs build #52364716803 on head `b1f0e5b332b2c0c6f31c85adb4362c40207253c2`. It remains test-only evidence; no production loader/provider selector is shipped.

## M07 runtime/facade and dispatch — complete (design contract and test proof)

The M07 contract is documented in [QML Runtime, Provider Composition and SFX Dispatch](src/content/docs/foundations/qml-runtime-and-dispatch.mdx). It defines one runtime context per engine, atomic provider snapshot activation, stable facade switching, matching Geometry/Material resolution by canonical Surface role, and the private SFX dispatcher. The test-only private QML module proves switching between two installed Material candidates, rejects an invalid candidate without replacing the active snapshot, and resolves a canonical Surface role to matching category factories. Its SFX test Component calls the dispatcher with exact event tokens; the provider map returns file paths for those tokens, same-token user overrides change only paths, and playback goes to a mock shared service. Current-head QML smoke #52367798089 and docs build #52367798147 passed on `0e79012a4e4c9e2b29cb18a54789bdbecbb1b51c`. No actual sound is played and no production Engine/backend is claimed. The M14 provider implementation now supplies the installed SFX registry/assets, typed/fallback resolution and Qt Multimedia SoundEffect playback; the production persistence/file-watching and cross-process host remain M16.

## M08 global/provider configuration — complete; Qt verification passed

M09 is complete and CI-verified. D-145 and [Provider Packages, Skin Compositions and Lifecycle](src/content/docs/foundations/provider-packages-and-skin-lifecycle.mdx) define provider-group/category manifests, complete eight-category skin selection, user-owned custom compositions, exact API/version compatibility, system package trust, lifecycle/removal behavior and SFX asset fallback. The docs build #52474159471 and QML smoke #52474159553 passed; the route and four referenced foundation targets were verified. M10 design-law reconciliation is active.

D-144 and [Global Configuration and Provider Settings](src/content/docs/foundations/configuration-and-settings.mdx) define the two domains, exact paths, strict schemas, independent precedence, provider settings metadata/default separation, inactive-provider retention, SFX channel/preset/gain/remapping behavior, atomic writes, migration/recovery and cross-process/cross-engine propagation. The test-only Qt fixture creates two independent QQmlEngine instances with distinct engine-owned adapters, confirms synchronized valid snapshots, rejects an invalid appearance update and retains the last valid snapshot. Qt 6.12.1 QML platform smoke #52472991084 and documentation build #52472991112 passed on head `315963a37c96411a26b3557b9d4d57b862301e36`.

M14 SFX playback is implemented and installed-path verified; production persistence/file watching and cross-process host integration remain M16; hardware/performance hardening remains M17.
## M04 public QML namespace — complete

The owner approved the nine-module URI hierarchy and responsibility boundaries as proposed. D-133 records the exact public module list and exclusions. The QML platform smoke fixture proves real dotted module imports, per-document aliases, exported QML types, and a Theme singleton using Qt 6.12.1. The 25-page/102-link audit found no broken routes. This remains a namespace and API-baseline specification only: no product QML modules, runtime, or provider implementation has shipped. The M05 Component/Primitive type, property, interaction, accessibility and composition contracts were approved under D-139; provider module/entry-object loading is M06.

## M03 design-law/runtime boundary — complete

- Defined and documented the four ownership layers: mathematical/semantic Design Laws, public QML API, Qt/QML runtime/providers, and Linux host/system integration.
- Classified every major domain in [MIGRATION-BOUNDARY-MAP.md](MIGRATION-BOUNDARY-MAP.md), preserving approved Geometry topology/offset/continuity rules, N0ir mathematics and palette, Material paint/compositing laws, the 25 Surface/21 Color registries, dimensional rules, interaction and accessibility semantics.
- Reconciled Geometry, Color, Material, Design Tokens, Dimensions/Spacing and Surface pages so mathematical meaning is separated from QML properties, object representation and Linux implementation. Updated architecture overview, risk register, terminology, principles, Vision, README and contributor guidance.
- Marked JavaScript Engine/provider-root/JSON contracts D-119–D-127 superseded as active interfaces; revised affected decision records including D-055/D-061/D-066/D-071/D-075/D-077/D-079/D-080/D-081 and Material/renderer decisions. Retained the applicable mathematics and dependency/diagnostic principles.
- Clearly labelled the former provider-root, Engine/host and Material/Color API pages as historical references. Legacy master-plan parts and old roadmap sections are explicitly historical/superseded; the current architecture is stated at the top.
- Corrected the stale Effects destination to the existing `/design-laws/` index. The M03 scan covered 24 public pages; the M04 follow-up audit covers all 25 current public MDX pages and reports zero broken internal routes. Provider-path placeholders remain safely code-formatted.
- CI on checkpoint parent `19f17cb53b7af21d4fc958a753b46d7c5500caf6`: [QML platform smoke #51889256223](https://github.com/n0ctanedev/n0metry-ui/actions/runs/51889256223) passed (Qt 6.12.1 configure/build, qmllint, QML tests); [documentation build #51889256196](https://github.com/n0ctanedev/n0metry-ui/actions/runs/51889256196) passed.
- No product runtime, provider, or public QML module was implemented. M04/M05 have completed the namespace and public API specifications; provider module and entry-object implementation is M06 work.

## M02 platform baseline — complete

- Selected Qt 6.12.0 as the minimum public Qt API baseline and pinned Qt 6.12.1 for CI.
- Selected CMake 3.25+, Ninja, C++17 for any native host code, Qt Quick Test, `qmllint`, and `qmlformat`.
- Added [the platform support contract](src/content/docs/foundations/platform-baseline.mdx) and a minimal `N0metry.PlatformSmoke` QML module fixture. This is test infrastructure only; no N0metry provider or product module has been implemented.
- Quickshell 0.3.2 is tracked as an optional integration reference; it remains outside normal Qt Quick application dependencies and requires a build matching the exact Qt release.
- CI measured Qt 6.12.1, CMake 3.31.6, Ninja 1.13.2, GCC 13.3.0, and Qt-matched `qmllint`/`qmlformat` 6.12.1. The QML module build and lint target passed; Qt Quick Test/CTest passed 1/1.
- QML smoke runs [#1](https://github.com/n0ctanedev/n0metry-ui/actions/runs/51881805162) and [#2](https://github.com/n0ctanedev/n0metry-ui/actions/runs/51881809013), plus the Astro documentation build [#271](https://github.com/n0ctanedev/n0metry-ui/actions/runs/51881808992), passed on the M02 implementation commit.
- The smoke run uses offscreen/software rendering; real Wayland/X11 session, compositor, GPU, accessibility and Quickshell integration remain future verification.

## M01 audit result

- The audited Migration snapshot contained 49 tracked files and no QML, CMake, Qt Quick Test, C++ host, runtime or QML provider implementation. M01 made no implementation changes.
- The current N0ir JavaScript calculation library and golden palette tests are retained as a mathematical/regression reference to port in the ordered implementation steps.
- PR #35 and #36 remain open drafts and untouched. The historical architecture branches and merged PRs are classified in the supersession map.
- M01 recorded the stale Effects index reference. M03/M04 corrected it to `/design-laws/`; the current 25-page MDX audit reports zero broken internal links. Stale JS/JSON contracts and old configuration-chain statements were reconciled or explicitly labelled historical; Prism prototype history remains retained but is not a built-in V1 requirement.

## Active architecture direction

### N0metry runtime

- Linux desktop + Qt 6 / Qt Quick / QML, with Quickshell integration.
- QML modules and actual QML provider objects/components.
- Stable canonical public facade modules; provider implementations are private to the runtime composition.
- A small C++ host bridge is allowed for justified OS/Qt boundary work, not as a replacement UI/provider language.
- Global configuration and provider-level settings remain separate domains; preserve the owner-directed `global.json` and provider defaults/user override model in the migration plan.

### Design laws and N0ir

- Design laws remain mathematically/semantically independent where possible.
- N0ir remains the built-in/default provider skin.
- Preserve approved OKLCH palette calculations, semantic roles, contrast behavior, Geometry corner/offset laws and dimensional rules unless a later owner-approved decision explicitly changes them.
- The existing Surface and Color role catalogues remain specification-owned semantic contracts. Their meaning and complete role coverage are retained; the retired JSON output maps are not active APIs, and QML-facing representations are assigned to later API/provider steps.

### Superseded implementation direction

The prior D-119–D-127 TypeScript/JavaScript Engine, ESM provider-root, JSON output and renderer-owned drawing contracts are superseded as the active implementation target. Their history remains in the decision and master-plan files; do not continue implementing them. The M01/M10 steps will inventory and classify every existing requirement before legacy documents are rewritten.

## Retained project history

The detailed records below describe earlier architecture and completed documentation/Visualizer work. They are retained for traceability; any old statement that conflicts with the QML migration direction above is historical and MUST NOT override MIGRATION-PLAN.md.

## Current Color implementation batch

The merged PR #16 completes the N0ir provider lock-in. PR #17 corrects the Visualizer workbench layout and interaction regression:

- [x] Give the built-in provider the explicit N0ir identity while keeping OKLCH as its internal calculation space.
- [x] Set the provider's calculation defaults to Chroma 100, Contrast 100, Neon 100 and the default seed to `#FF0000`.
- [x] Establish the N0ir Visualizer workbench; [ ] correct its follow-up layout and selection regression in PR #17.
- [x] Add a live palette overview for Canvas, Surface, Text, Icon, and Accent; PR #17 fixes collection iteration and unifies swatch/token selection with the left-rail inspector.
- [x] Export both appearances with per-stage calculation diagnostics.
- [x] Document all 21 N0ir semantic roles, role weights, Contrast influences, fixed status hues, formulas, defaults, and generated Dark/Light palette values.
- [x] Add a regression snapshot asserting the complete default N0ir palette for both appearances and both variants.
- [x] Run initial CI and inspect the generated Astro artifact for the N0ir workbench and docs (run #173, 17/17, 37 pages; final consistency edits are re-running CI).
- [x] Record PR #16 as merged and verify the Visualizer correction in PR #17; run #183 passed 17/17 tests, built 37 pages, and the generated artifact was inspected.

## Historical architecture focus — Surface roles, Materials and modular layer definitions

Surface is the fixed 25-role semantic registry; Material is the provider category that paints those roles. D-106–D-118 preserve component-supplied orientation, interpolation, Color inputs, closed Surface/Color catalogues, and V1 paint/compositing semantics. D-119–D-127 describe the superseded JavaScript provider/Engine and JSON boundary; they are historical only under D-131. Continue with the QML-native provider/facade architecture and the ordered M02–M18 work. Keep the Astro Visualizer as documentation tooling and package installation/distribution separate.

## Historical governance reminders — migration override applies

- During the QML migration, read `MIGRATION-PLAN.md` first and follow its one-step/checkpoint workflow.
- Keep owner-approved decisions distinct from provisional or open proposals.
- No direct commits to main without explicit authorization.
- The active Migration PR is an explicit owner hold: keep it draft and unmerged until M01–M18 are complete and the owner reviews it.
- The records below are retained for historical traceability; they do not override the active migration plan.


### N0ir implementation CI checkpoint

PR #16 is open as a draft on `feat/lock-n0ir-color-visualizer`. GitHub Actions run #173 (`50616377897`) passed all 17 tests, including the exact 21-role palette snapshot across Dark/Light and Expressive/Restrained. The 37-page Astro build passed and artifact `17362021990` uploaded. The final generated HTML/CSS/JS artifact was inspected: three workbench zones, responsive layout classes, live overview buttons, three application previews, N0ir export filename/diagnostic fields, and 21-role Color law snapshot are present. The bundled Visualizer JS passes `node --check`. Final output-section numbering and normative wording are included in the verified run #173 head.

## Current follow-up — N0ir Visualizer correction (2026-12-20)

PR #16 is merged at `498205756b4daeb59905b494c4ada3589f7b4fc4`. The current follow-up is [PR #17](https://github.com/n0ctanedev/n0metry-ui/pull/17), on `fix/color-visualizer-workbench-layout`.

- [x] Move the selected-role Snippet Inspector into the left settings rail beneath the live role swatches.
- [x] Stack File Manager, Notes, and Music Player previews vertically in the center column.
- [x] Fix the broken overview/token collection iteration by using the multi-element query helper.
- [x] Unify swatch and token-row selection so the left-rail inspector and selected-state indicators stay in sync.
- [x] Update the Visualizer guide and record D-105's closed-world Material compiler boundary.
- [x] Run #183 passed 17/17 Color tests and the 37-page Astro build; artifact #17364011826 confirms the left-rail inspector, vertical previews, live swatch/token event path, and valid compiled JavaScript.

PR #18 merge state was rechecked on GitHub after the merge; this follow-up does not authorize additional deployment. Surface design continues after this correction is reviewed.


## Current follow-up — Semantic Tokens app and Surface KaTeX correction (2026-12-20)

- [x] Start from current main after PR #17 was merged.
- [x] Normalize the full Materials page to Markdown math delimiters: inline `$...$` and display `$$...$$`; repair formulas that had been placed in code spans.
- [x] Replace the palette-snapshot panel and remove the old standalone semantic-output and snippet-inspector panels.
- [x] Rebuild the Visualizer as a two-column workbench: controls on the left, app previews on the right.
- [x] Add the Semantic Tokens application preview with in-app search and one card per role.
- [x] Render Tint 1 (Expressive) and Tint 2 (Restrained) as color-filled hex tiles with contrast-aware foreground text.
- [x] Stack Semantic Tokens, File Manager, Notes, and Music Player vertically in that order.
- [x] Verify Actions run #191: 17/17 Color tests passed, all 37 Astro pages built, and artifact #17365661172 was inspected. The generated Surface Roles page contains 49 inline KaTeX nodes and 21 display-math blocks; the Visualizer contains Semantic Tokens, File Manager, Notes, and Music Player in the requested order, with the old panels absent. The deploy job was skipped.
- [x] Inspect final generated Pages artifact #17365661172 and update PR #18 with verification results. PR #18 was subsequently merged on 2026-12-20; a screenshot-driven styling correction is tracked separately.

No merge or deployment is authorized by this task.


## Semantic Tokens visual QA correction

- PR #18 was confirmed merged on 2026-12-20 (merge commit on `main`: `1401e85fe29c1cf80faf40d595c2e94fa6df3cb7`).
- Owner-provided screenshot showed that dynamically generated role labels and swatches were falling back to inline browser defaults. Root cause: Astro-scoped selectors did not match JavaScript-created descendants because those nodes do not receive Astro's scope attribute.
- Follow-up branch: `fix/semantic-token-app-styling`, created from the merged `main` head.
- The Semantic Tokens CSS now explicitly targets generated descendants with Astro `:global(...)` selectors. Rows use three aligned columns, clear group dividers, readable role/identifier hierarchy, two distinct full-size swatches, and responsive compact layouts. The guide now documents the grouped three-column presentation.
- Component commit: `094f009415dce7ebe9569d320ccfc104c017d91a`; guide commit: `c591852e5f012cf5dd6d8c3a75ee9b04eb402d7e`.
- GitHub Actions run #196 passed all 17 Color tests and built all 37 Astro pages. Artifact #17371604344 was inspected: compiled CSS now targets JavaScript-generated token descendants, includes all role/group/swatch states and the three-column + responsive grids, preview order is correct, and `node --check` passes. Deploy was skipped.


## Semantic Tokens compact no-scroll pass

- PR #19 was merged into `main` on 2026-12-20 (merge commit `f0c1748aae19c616c621a4e10ad25e1c450bed92`).
- New follow-up branch: `fix/semantic-tokens-compact-layout`, based on that merged head.
- The token catalogue now builds one compact card per category, arranged in a three-column grid. Each card contains its role rows and its own T1/T2 header; the catalogue no longer has a fixed-height scroll container.
- Both the semantic token ID and each hex label explicitly reset inherited code-chip background, padding, border, radius, and shadow. The colored swatch itself remains the only filled tile.
- Palette calculation, all 21 role values, search matching, and role selection remain unchanged.
- Component commit `473d7514fd890c5a3dc280cdc03a60ee33eec928`; guide commit `6f271ba0691639f4c4e80e504699061685c572a9`.
- GitHub Actions run #201 passed all 17 Color tests and built all 37 Astro pages. Final artifact #17372887714 was inspected: the Semantic Tokens list compiles to a three-column category grid with no max-height or overflow scrolling; generated token ID / hex `code` styling compiles with transparent background and no padding, border, radius, or shadow. Search mount and app preview order remain intact; compiled Visualizer JS passes `node --check`. PR #20 was subsequently merged on 2026-12-20; the Pages deployment succeeded.


## Current Material decisions — D-107 and D-108

- Owner selected **C** for gradient interpolation: support both linear-light RGB (default) and explicitly selected OKLab interpolation.
- Owner clarified that Material definitions and paint expressions should consume the shared tokenized Color system for UI uniformity. Canonical semantic Color token references are the preferred input whenever a matching token exists.
- Explicit typed literal Color values remain permitted for bespoke or otherwise unrepresented colors. Literals must declare color-space/alpha interpretation, pass Color validation, and must not create or override semantic tokens.
- Solid paints and each gradient stop support either input form. Token references resolve through the active Color provider and current appearance/variant context; Material does not copy provider-specific palette hex values or recalculate colors.
- The Surface and Color registries are now complete (D-112–D-114). D-115–D-118 finalize the V1 paint kinds/gradient rules, complete-transform local and viewport-aligned orientation, linear-sRGB source-over, and provider-selected module assembly. Implementation remains deferred only for the exact Engine-facing API, schemas, renderer ABI, capabilities, and numeric tolerances.


## Color Visualizer mobile and navbar anchoring follow-up

- Owner requested the two-column workbench to collapse to one column on mobile/tablet, with the controls above the preview stack.
- The controls panel remains sticky below the Starlight navigation bar. Its max-height is calculated from the live `--sl-nav-height` value and viewport height; the panel gets its own scroll area when needed.
- The workspace breakpoint is `860px`: controls occupy row 1, previews occupy row 2, and every preview spans the single available column.
- Desktop sticky positioning also uses the Starlight nav-height offset. The Color Visualizer section has matching `scroll-margin-top` so an anchor jump does not place it underneath the navbar.
- Component commit: `fbcf7ffbf04ef3e9cc2cd6118d4fc95008b03864`; guide commit: `22c3c4bbb928b19e67afcb03e23a85d37752ea54`.
- GitHub Actions run #215 passed all 17 tests and built all 37 Astro pages. Final Pages artifact #17377808016 was inspected: workspace DOM order is controls then previews; compiled CSS places them in grid rows 1 and 2 at <=860px, keeps controls sticky with a Starlight `--sl-nav-height` offset and viewport-bounded internal scrolling, and includes the Visualizer anchor scroll margin. The built site defines nav heights 3.25rem / 3.5rem / 4rem at its responsive breakpoints, confirming the offset follows the real navbar. Deploy was skipped for the PR event.


## Completed follow-up — compact mobile Color controls (PR #25)

- The controls use a compact responsive grid: provider and appearance share a row, the seed is compact, and Chroma/Contrast/Neon sit side-by-side on wider phones with a two-column fallback on narrow phones. Non-essential helper copy is hidden at mobile/tablet widths; every control, action, and live status remains available.
- The settings wrapper remains sticky below Starlight's `--sl-nav-height`. The inner controls region is independently keyboard-focusable and touch-scrollable with an explicit dynamic-viewport max-height, `overflow-y:auto`, contained overscroll, and momentum scrolling. This avoids relying on the sticky wrapper itself as the scroll surface.
- PR #25 merged at `4c913f2382f2f50803418b2c4eeb2a2d0a05893e`.
- PR CI run #221 passed all 17 Color tests and built all 37 Astro pages. Artifact `17389125906` was inspected: one focusable controls region remains before the previews; the wrapper is sticky and does not own overflow; the inner region has a viewport-derived max-height and vertical overflow; touch momentum/overscroll, 860px and 460px responsive control grids, and the navbar offset are present.
- Post-merge Pages workflow run #222 completed successfully. The desktop layout, N0ir calculations, semantic role values, and export behavior remain unchanged.

## Historical next architecture/design task — superseded by the QML migration

The canonical Surface and Color registries and V1 Material paint semantics are owner-approved. D-119–D-126 define the Engine and provider-root invocation contract. D-127 now specifies the Material and Color n0 namespaces, types, constructor signatures, category output schemas, synchronous validation, and JSON payload representation. Remaining contracts are Geometry/Effects/Typography/Iconography/Motion APIs, provider metadata/settings and dependency compatibility, host module loading, minimum Qt/Quickshell integration matrix, the whole-generation JSON schema/versioning, Color-variant context, component orientation-context fields, provider isolation, and numeric conformance. Package/install/distribution remains separate.

## Owner-approved Material V1 semantics — D-115 through D-117; provider composition is D-120

- V1 Material paints are exactly none, solid, linear_gradient, and radial_gradient; radial gradients are elliptical with a center and positive X/Y radii.
- Both gradient types use normalized component-local coordinates, pad spread, at least two ordered stops, and duplicate stop positions for hard transitions. The exact duplicate-boundary tie rule remains a shared, versioned Material/renderer conformance detail.
- Local orientation follows the full component affine transform; viewport-aligned orientation keeps field direction/axes aligned to viewport axes while the anchor and sampling domain remain component-relative.
- Linear-light sRGB is the V1 compositor working space. D-107's interpolation choices remain linear-light sRGB by default or explicitly selected OKLab. Premultiplied source-over is the only V1 compositing operator.
- Rendering frameworks MUST preserve the same semantics across their available drawing paths. If a framework cannot provide the required behavior, it must report that limitation rather than silently changing color, opacity, paint kind, or orientation. This is not an Engine capability-negotiation task.
- Material roots explicitly import and compose their own helper modules, then return the complete 25-role final map. The host loads the import graph; the Engine validates the complete result (D-120; supersedes D-118's Engine-assembly alternative).
- Exact JavaScript n0 signatures, host module-loading interface, metadata/settings/output schemas, JSON schema/versioning, token context fields, provider isolation, and numeric tolerances remain open. The provider descriptor, synchronous compile entry, Engine host API, and ES2016 ESM baseline are fixed by D-124–D-126. Renderer ABI and graphics capability negotiation are not Engine work.


## Owner-approved JavaScript Engine architecture — D-119 through D-126 (2026-12-24)

- The Engine is authored in TypeScript and distributed as one portable JavaScript ECMAScript-module bundle. Provider roots use JavaScript ESM; provider TypeScript is permitted after transpilation.
- Each category layer has one root module supplied by the host. The root imports, organizes, and composes its own modules and returns one complete category output. The Engine never scans folders, selects private modules, or merges fragments.
- Web, QML/Qt, Quickshell, CLI, and other supported hosts call the Engine API directly. The host owns module loading/resolution, file observation/scheduling, and persistence; no daemon or IPC requirement is imposed.
- A successful compile emits one complete, versioned JSON document with all active category data: Color tokens, Surface-to-Color pairings, Geometry, Material, Effects enablement/parameters, Typography, Iconography metadata/references, Motion, and required configuration/compatibility data.
- The Engine does not render, emit framework code, negotiate graphics capabilities, or provide a renderer adapter ABI. Rendering frameworks consume JSON and implement drawing/layout/backend behavior themselves while preserving N0metry semantics.
- Engine failures use basic actionable logs: where the failure occurred, what/why it failed, and how the provider author can fix it.
- Still open: Geometry/Effects/Typography/Iconography/Motion n0 signatures/types, metadata/settings/output schemas, provider ID/version/dependency compatibility, host loader details, minimum Qt/Quickshell and compatibility test matrix, full JSON schema/versioning and asset strategy, provider runtime isolation, Color appearance/variant selection context, component orientation-context fields, and numeric conformance. Material/Color category APIs are specified by D-127.
- Expressive/Restrained Color variant policy remains open: whether one variant applies to the whole theme or components may select separately has not been decided.


## V1 provider-root and Engine invocation contract — D-124 through D-126 (2026-12-24)

- Each provider root exposes one default-exported descriptor with declarative metadata and a synchronous `compile(context)` entry.
- The compile context contains the canonical `n0` API, validated provider `settings`, and only the declared `dependencies`.
- Roots use static ESM imports, deterministic side-effect-free module initialization, and no mutable module-global state, dynamic import, top-level await, I/O, wall-clock, uncontrolled randomness, or asynchronous compile result.
- The Engine exports `createEngine()`; each instance exposes synchronous `engine.compile(request)`. The request supplies one descriptor per canonical provider category plus effective global configuration.
- Successful compilation returns one complete serialized JSON document. Failure returns diagnostics and no partial JSON. The host publishes only success and retains its last-known-good generation.
- V1 targets ECMAScript 2016 (ECMA-262 7th edition) syntax/built-ins and ESM. This does not declare the minimum Qt/Quickshell release.
- Still open: Geometry/Effects/Typography/Iconography/Motion n0 category schemas, settings metadata, provider ID/version/dependency compatibility, host-loader integration, minimum host matrix, full JSON schema/versioning/assets, isolation/resource limits, Color appearance/variant context, component orientation-context fields, and numeric conformance. Material/Color category signatures and outputs are specified by D-127.


## Material and Color typed category contract — D-127 (2026-12-25)

- [x] Define the canonical 21-ID ColorTokenId union.
- [x] Define Color literals as encoded sRGB with straight alpha and a default alpha of 1; define symbolic canonical token references.
- [x] Define the complete Color provider category map: 21 token keys, Light/Dark appearances, Expressive/Restrained values.
- [x] Define the four Material constructors and the closed tagged paint union with typed linear/elliptical radial gradient fields.
- [x] Define all 25 Surface IDs in the Material output type and preserve exactly two properties, fill and opacity, per role.
- [x] Specify synchronous constructor validation, TypeError/RangeError behavior, complete Engine validation, Color dependency/reference checking, and portable JSON payloads.
- [x] Preserve open questions: global-versus-component variant selection, whole-generation JSON schema, orientation-context serialization, duplicate-stop tie rule, numeric tolerances, other categories, metadata/dependency schemas, runtime support/isolation.
- The change is documentation only; no Engine runtime or provider implementation is claimed.


## Active owner direction — D-148 Geometry API/provider-settings correction (2026-12-30)




## Active owner direction — D-148 Geometry API/provider-settings correction (2026-12-30)

M12 is reopened. The previous public Shape facade exposed writable corner/power/smoothing/border properties; application code must not control provider visual policy. Public Geometry primitives inherit normal Qt Quick Item sizing/layout inputs and expose only read-only computed outputs. Geometry providers own named profiles, every shape-specific parameter, and the complete mapping from the fixed 25 canonical Surface roles to provider-local profile IDs. N0ir's example contains rounded and square profiles. A square-only provider may map every role to its square profile without changing app code.

The corrected M12 implementation and documentation must pass source-hidden QML platform smoke and documentation CI on the same head before M13 starts. M10-OD-07 remains provisional and is not resolved by this API change.


## M13 Color/Material implementation — complete

The installed N0ir Color and Material QML providers are checkpointed on `db5f0f76f8877db75af0918894db14325c85b977`. Color preserves the approved Light/Dark snapshots and all 21 canonical token tint pairs through the public immutable Theme Palette. Material provides 25 canonical Surface factories and covers no-fill, solid, linear-gradient and elliptical radial-gradient paint, with Geometry-owned clipping and provider-owned state/opacity treatment.

Qt 6.12.1 QML platform smoke #52812449350 passed 63/63 Qt Quick Test cases and CTest 1/1; documentation build #52812449313 passed on the same implementation head. M10-OD-07 remains provisional. Effects behavior/presets remain absent pending an approved Effects Design Law.

## M14 provider implementation — complete (checkpointed 2027-01-01)

M14 is complete on the current migration checkpoint. Typography provides ten installed semantic roles through the public Theme facade and composes UI/text scaling without applying density to typography; generic system font fallbacks are used because no brand font was approved. Iconography is an installed vector registry exposed through the public Icons facade, with missing-icon fallback; no complete canonical icon pack is claimed. Motion consumes the read-only per-engine accessibility context and respects reduced motion. SFX provides 89 immutable canonical event mappings, typed variants and ordered user-override/event/family fallback, eight bounded SoundEffect voices, three fixed channels/gains, All sounds/Events/None presets, validation/audition/reset, rate/coalescing and priority. Actual audio output and no-device fallback were both verified. Effects remains intentionally unavailable pending an approved Effects Design Law.

Verification on implementation head `df6f7a8a1cb9653f3d023c1c4578c7de1c050b5e`: QML smoke #53082655613 passed 99/99 Qt Quick tests and CTest 1/1, including source-hidden installed-provider verification, full M14 provider qmllint/qmlformat, 727,292 captured PCM samples (peak 6,165; RMS 466.55), and the separate no-output test (3/3). Docs build #53082655615 passed. M10-OD-07 remains provisional. Keep PR #37 draft/open/unmerged.


## M15 implementation checkpoint — complete (2027-01-02)

M15 is complete on implementation head ea4462323929bee3d64bf029136228227acb4e6a. The canonical V1 inventory is implemented: thirteen Components, five Layouts and five Primitives. The public components guide uses only canonical N0metry modules and its Section 3 example now declares the page id referenced by its export handler.

**M15 checkpoint (2027-01-02; implementation head ea4462323929bee3d64bf029136228227acb4e6a):** All thirteen canonical Components, five Layouts and five Primitives are implemented behind the public QML modules. The application-facing guide is corrected and built. The installed-path test fixture imports public N0metry modules without provider imports; runtime tests preserve Button semantics during a Material provider replacement. Behavior/accessibility coverage includes keyboard and pointer activation, disabled and busy state, radio exclusivity, text-input semantics, focus restoration, overlay placement/dismissal, menu navigation and semantic SFX dispatch. Visual tests verify provider-backed Button/Surface rendering and all seven additional standard control visuals; the complete provider-backed surface manifest is checked through installed providers. The per-control visual test now waits for one shared window frame before taking each cropped control image, because Qt Quick Test's wait helper observes the parent window's frame-swapped signal rather than a frame per item.

**Verification:** [Qt 6.12.1 / Ubuntu 24.04 QML platform smoke #53208610175](https://github.com/n0ctanedev/n0metry-ui/actions/runs/53208610175) passed: 108 Qt Quick tests, CTest 1/1, public module/provider staging and installed-path verification after source/build-tree hiding, qmllint, and qmlformat (77 QML files parsed; 40 curated sources checked). Real PulseAudio monitor capture: 808,278 PCM samples, peak 7,246, RMS 545.69. Separate no-output fallback: 3/3 passed. [Documentation build #53208610173](https://github.com/n0ctanedev/n0metry-ui/actions/runs/53208610173) passed.

D-149 closes the previous Surface padding issue: n0.dimension.padding.surface resolves through the shared n0.dimension.space.16 alias and the regression test passes. No M15 owner decision remains unresolved. M10-OD-07 remains a separate provisional Geometry numerical-conformance gap; Effects behavior remains unavailable pending an approved Effects Design Law.


## M16 production desktop integration — complete (2027-01-02)

The standalone Qt Quick application and Quickshell consumer now use canonical N0metry modules over the production host/runtime. The regular Qt Quick application remains independent of Quickshell. One host-owned global configuration coordinator supplies compatible snapshots to independent engines; each engine owns separate runtime/provider QObjects. Provider setting edits are schema/apply-behavior validated, atomically persisted, applied live and observed by other engines through debounced filesystem watching. Invalid external settings retain the last valid snapshot and recover when a valid file is restored. SFX presets, channel gains and WAV remaps use the same persistence path.

**Verification:** [Qt 6.12.1 QML platform smoke #53231463856](https://github.com/n0ctanedev/n0metry-ui/actions/runs/53231463856) and [documentation build #53231463989](https://github.com/n0ctanedev/n0metry-ui/actions/runs/53231463989) passed on implementation head `3a2c5d039ba20091d2d5aa17bd5b3eb525db37b3`: 108 Qt Quick tests; 5/5 CTest targets; two-engine global/provider integration and recovery tests; 807,076 PCM samples (peak 12,183; RMS 659.04); no-output fallback 3/3. Native build, provider install, lint, formatting and installed-path tests passed.

The CI environment is offscreen; physical Wayland/X11, multi-display sessions, package matrix and hardware/performance testing remain explicit M17 work. M10-OD-07 remains provisional and Effects remains unavailable pending its approved law. PR #37 is still open/draft/unmerged.
