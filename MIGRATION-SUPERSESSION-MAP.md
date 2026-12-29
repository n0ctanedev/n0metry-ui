# N0metry Architecture Supersession Map — M01

**Status:** M01 audit deliverable. This map records repository evidence and assigns migration treatment; it does not itself implement or approve any later migration step.

**Audited branch snapshot:** Migration at 361cad7d5ef64e3c8783c67c2c6c41e44d324b70  
**Audited tree:** f558b5b66d2facf2ebb1f9a9a08aa14a4c3f0618  
**Repository:** https://github.com/n0ctanedev/n0metry-ui  
**Migration PR:** #37 — open, draft, base main, head Migration.

The remote branch and PR references were verified against GitHub. The local shell could not resolve github.com, so no local Git checkout was available; this audit and checkpoint are applied to the already-verified remote branch using non-forced Git object/ref operations. No new branch or PR was created.

## 1. Controlling architecture

The owner-directed target is a Linux desktop UI framework implemented primarily with Qt Quick and QML.

- The runtime is Linux/QML-dependent. There is no portable TypeScript/JavaScript Engine, JavaScript ESM provider root, compile(context) provider interface, generic JSON visual-generation document, renderer adapter ABI, Web renderer, or platform-neutral UI runtime.
- Public applications consume canonical hierarchical N0metry QML modules and stable application-facing facades. They do not import N0ir or any other provider to construct ordinary UI.
- Providers expose actual QML types, objects, and Components. N0metry selects and wires the selected implementation behind its public facade.
- The current model has eight provider responsibility domains: Geometry, Material, Color, Effects, Typography, Iconography, Motion and SFX. This supersedes the seven-category inventory recorded by the initial M01 audit before the Component/SFX and provider-lifecycle decisions.
- Quickshell is an integration target, not a dependency of ordinary Qt Quick applications. Native Qt/C++ is limited to justified host/system integration.
- Design laws remain mathematical, visual, semantic, and behavioral authorities independent of QML syntax wherever meaningful. Qt/QML details belong in runtime/provider contracts.
- N0ir remains the built-in/default Color provider by owner direction. The existing repository contains the N0ir Color calculation implementation and tests; it does not contain a complete eight-category N0ir QML skin yet.
- The proposed public namespaces include N0metry.Components, N0metry.Layouts, N0metry.Primitives, N0metry.Geometry, N0metry.Theme, N0metry.Icons, N0metry.Effects, N0metry.Motion, and N0metry.Runtime. These are candidates, not finalized exports; exact URIs, registrations, type names, and exports belong to M04.

## 2. Repository inventory and file-by-file treatment

The audited recursive Git tree contains **49 tracked files**. The table assigns a treatment to every file in that tree. “Update” and “supersede” mean later documentation reconciliation unless stated otherwise; M01 makes no runtime or implementation changes.

| Path | Treatment | Finding and required disposition |
|---|---|---|
| .github/workflows/deploy.yml | Keep | Astro documentation build/deploy workflow only. It is not a N0metry application renderer or Qt build pipeline. Add Qt/QML CI separately in implementation stages. |
| .gitignore | Keep / update later | Retain current documentation exclusions. Review Qt/CMake/build/test artifacts when implementation directories are introduced; no runtime files exist now. |
| AGENTS.md | Update in documentation reconciliation | Preserve repository governance, contributor workflow, and design-law authority. Replace active JavaScript/ESM/JSON provider instructions with the QML-native provider/facade model and keep the strict M01–M18 checkpoint procedure. |
| DECISIONS.md | Keep history; update statuses later | Preserve historical decisions. D-131 supersedes D-119–D-127 as active runtime/provider/host/API contracts. D-011's old /etc → ~/.config precedence is superseded by the two-domain configuration direction. D-043's scalar inner-radius clamp is superseded by D-067's true inward-offset rule. Do not delete decision history. |
| MIGRATION-PLAN.md | Keep; controlling | Sole authority for M01–M18 order, acceptance criteria, checkpoint policy, and target architecture during migration. Link this supersession map from M01 and retain its sequential gate. |
| N0METRY-MASTER-PLAN.md | Split / reconcile later | Retain approved design laws and product intent. Clearly separate the new QML runtime from legacy TypeScript/JavaScript/JSON and Web-renderer text. Preserve obsolete architecture material only as explicitly historical traceability. |
| PROJECT-STATE.md | Update at each checkpoint | Keep as current-state handover. It must distinguish the new runtime target from the not-yet-implemented state and identify the last committed migration checkpoint. |
| README.md | Keep; review during final docs reconciliation | Retain repository identity, product description, and links. It is documentation/repository-facing, not a runtime API. Keep statements consistent with the QML migration and separate Astro docs site. |
| ROADMAP.md | Update at each checkpoint | Keep the M01–M18 program as the active roadmap. Retain earlier phases as historical records and do not execute their old JS Engine, JSON-schema, renderer, or Web tasks. |
| VISION.md | Update | Retain the ecosystem/product vision. Rewrite the old compiled visual-output/portable runtime and Web-renderer assumptions so they do not conflict with the Linux/QML target. |
| astro.config.mjs | Keep | Astro/Starlight documentation-site configuration only. It is not an application runtime or provider loader. |
| n0ct.config.mjs | Keep | N0ctane/Starlight documentation theme, navigation, and site configuration only. Its palette is the docs-site theme, not the N0ir Color-provider output. |
| package-lock.json | Keep | Lockfile for the Astro documentation toolchain. It must not be treated as a Qt/QML runtime dependency lockfile. |
| package.json | Keep; clarify later | Current scripts and Node engine range support the docs site and N0ir JS regression harness. They do not establish a JavaScript runtime requirement for N0metry V1. |
| public/favicon.svg | Keep | Documentation-site favicon asset. |
| public/favicons/n0metry.svg | Keep | Brand asset used by the documentation site. Preserve approved artwork. |
| public/logos/n0metry.svg | Keep | Brand asset used by the documentation site. Preserve approved artwork. |
| src/assets/n0metry.svg | Keep | Astro-imported documentation logo asset. Preserve approved artwork and its transparent outer canvas. |
| src/components/ColorVisualizer.astro | Keep as docs tooling | This is an Astro interactive documentation-site visualizer, not a N0metry application component or Web renderer. It may continue using the current calculation library as a docs preview until the N0ir QML provider is implemented. |
| src/content.config.ts | Keep | Astro/Starlight content collection configuration only. |
| src/content/docs/404.mdx | Keep | Documentation-site not-found page; no runtime architecture role. |
| src/content/docs/design-laws/color-perception.mdx | Keep; clarify | Preserve the OKLCH/perception rationale and cited evidence. Clarify the Neon 100% compatibility baseline versus the 300% overdrive ceiling; do not present the 0.012 baseline lift as the total maximum after D-103. |
| src/content/docs/design-laws/color-visualizer.mdx | Keep as docs guide; update | Keep the Astro visualizer workflow as a docs companion. Remove stale Prism wording and state explicitly that its simulated File Manager/Notes/Music previews are documentation previews, not a browser renderer for N0metry applications. |
| src/content/docs/design-laws/color.mdx | Keep mathematics; rewrite runtime contract | Preserve N0ir's locked OKLCH equations, role tone maps/weights, fixed status hues, two variants, seed/defaults, gamut mapping, accessibility guard, and exact palette snapshot. Replace the old JavaScript provider/output/JSON API language with the QML provider boundary in the relevant later documentation step. |
| src/content/docs/design-laws/design-tokens.mdx | Keep abstract laws; rewrite runtime details | Preserve token meaning, typing, ownership, closed Surface/Color registries, alias acyclicity, and one-time transform ownership where compatible. Replace the old Engine/JSON serialization and /etc + ~/.config configuration contract. |
| src/content/docs/design-laws/dimensions-and-spacing.mdx | Keep laws; correct superseded detail | Preserve nu, the approved spacing scale, density factors, independent UI/text scaling and constrained-layout priority (D-031–D-035). Remove the obsolete D-043 scalar inner-radius formula and avoid implying notches are a current Geometry feature. |
| src/content/docs/design-laws/geometry.mdx | Keep mathematics; rewrite provider implementation | Preserve corner-power morph/endpoints, shared radius/extent, join-only smoothing, continuity, proportional constraints, compound contours, affine transforms, true inward offsets, topology, caps/joins, and SVG equivalence rules. Do not make the old JS/JSON path-record API an application contract. The actual QML geometry implementation must be validated later without weakening these laws. |
| src/content/docs/design-laws/index.mdx | Update | Keep the domain index. Correct the stale N0ir/Prism tool description and state that the laws remain implementation-independent where meaningful while the runtime itself is QML-native. |
| src/content/docs/design-laws/materials.mdx | Keep paint laws; rewrite implementation boundary | Preserve the four V1 paint kinds, gradient coordinates/stops/interpolation, component-supplied orientation, alpha/coverage separation, linear-light sRGB premultiplied source-over, and Geometry/Material ownership. Supersede the JavaScript constructor, Engine compile, JSON payload, and separate renderer language. |
| src/content/docs/design-laws/principles.mdx | Update | Preserve functional-first, ecosystem consistency, composability, accessibility, performance and governance principles. Clarify the distinction between technology-independent design laws and the QML-dependent runtime; replace the old single global configuration chain with the two configuration domains. |
| src/content/docs/design-laws/surfaces.mdx | Keep registry; reconcile provider contract | Preserve the closed 25-role Surface registry, meanings, exact IDs, state identity, and recommended Color pairings. Surface remains specification-owned, not a provider. Replace any requirement that the QML runtime must publish JSON maps; Geometry and Material must instead expose compatible QML definitions through their contracts. |
| src/content/docs/foundations/architecture-risks.mdx | Rewrite | Retain risk/ownership/governance/accessibility/failure analysis. Replace JS execution/sandbox, JSON publication, host-neutral renderer and Web risks with QML engine/import-path trust, provider object lifetime, cross-engine configuration, module loading, dynamic selection and Geometry performance risks. |
| src/content/docs/foundations/architecture.mdx | Supersede as active architecture | Rewrite around Linux/Qt Quick/QML, canonical public modules, stable facades, actual QML provider objects/Components, internal provider selection, and limited native host duties. Keep reusable design laws and historical architecture links appropriately. |
| src/content/docs/foundations/engine-and-host-integration.mdx | Supersede / rewrite | Replace portable JS Engine loading and JSON-generation host integration with QML Engine/module loading, provider composition, shared configuration across independent application engines, and justified C++/Linux host services. |
| src/content/docs/foundations/index.mdx | Update | Retain foundations navigation but rename/re-describe pages as QML-native runtime documentation when those pages are rewritten. |
| src/content/docs/foundations/layers-and-scripting.mdx | Supersede / rewrite | Replace the JS ESM root and compile model with actual QML provider modules, QML types/objects/Components, eight category responsibilities, package/skin composition, and facade-owned selection. QML expression JavaScript is not a standalone provider runtime. |
| src/content/docs/foundations/provider-root-and-engine-api.mdx | Supersede / rewrite | Retire createEngine(), compile(request), default-export descriptors, compile(context), and JSON results as active contracts. Specify QML module/object/component entry and ownership in its planned replacement. |
| src/content/docs/foundations/terminology.mdx | Update | Retain shared design-law terms. Replace stale meanings for Engine, provider root, compilation, renderer, host, generation and configuration with QML-native terms; distinguish a QML Engine from the retired portable JavaScript Engine. |
| src/content/docs/guides/index.mdx | Keep | Empty/planned guide index; add QML development and application-consumption guidance only when those later steps produce real contracts. |
| src/content/docs/index.mdx | Update | Keep the documentation landing page, but replace the old “central engine compiles provider definitions into renderer data” description with the QML-native facade/provider architecture. |
| src/content/docs/reference/index.mdx | Update | Retain the reference index, but stop presenting D-127's JavaScript/JSON Material and Color interface as a current API. Point to the replacement QML API only after it is specified. |
| src/content/docs/reference/material-color-api-v1.mdx | Supersede as active API | This is the D-127 TypeScript/JavaScript constructor and JSON payload reference. Retire it from active reference navigation after preserving its reusable paint/Color semantics in the design laws and QML provider specification. |
| src/content/i18n/root.json | Keep | Starlight documentation localization only. |
| src/content/versions/.gitkeep | Keep | Empty directory marker for Astro/Starlight documentation versioning. |
| src/icons/.gitkeep | Keep | Empty directory marker for documentation-site icons. |
| src/lib/color-layer-calculation.test.js | Preserve as regression source; port later | Holds N0ir Color calculation expectations. Port equivalent checks into Qt Quick Test/appropriate C++ tests when the QML-native Color provider is implemented; preserve the exact V1 default palette fixtures. |
| src/lib/color-layer-core.js | Preserve as mathematical reference; port later | Contains role tone maps, Contrast/Chroma generation, variant generation and accessibility correction. It is not a QML provider root or a runtime module under the new architecture. |
| src/lib/color-math.js | Preserve as mathematical reference; port later | Contains sRGB/linear RGB and OKLab/OKLCH conversions, luminance/contrast helpers and gamut mapping. Port with numerical parity tests; do not retain a standalone JS Engine dependency. |
| src/lib/oklch-color-layer.js | Preserve as N0ir reference; port later | Contains N0ir identity/defaults, seed hue resolution, Chroma and Neon response including 100–300% overdrive, and the current algorithm entry. Port the calculation to the QML-native provider while preserving the golden palette. |

## 3. Durable design requirements to retain

### 3.1 Geometry and dimensions

The following remain design-law requirements even though the old Geometry provider API/serialization is retired:

- Continuous corner-power transition from exact cut to exact circular endpoint; linear progression by the approved power parameter.
- Shared radius/extent semantics, join-only smoothing, G2 continuity where feasible and at least G1 otherwise.
- Canonical chamfer/slanted-edge behavior; do not distort an SVG to fake responsive geometry.
- Proportional validity constraints at small sizes and responsive instance width/height.
- Compound filled contours with explicit closure and correct outer/hole/nested-island semantics; affine transforms and winding normalization remain mathematically meaningful.
- True inward parallel offsets toward filled space, including correct hole behavior, self-intersection region classification and preservation of disconnected valid components.
- Geometry owns stroke regions, caps, joins, alignment and border geometry. Material paints the regions Geometry defines.
- Preserve approved exact/adaptive offset construction directions and the still-open numeric tolerance work. Do not substitute the retired D-043 scalar clamp for true offsets.
- Preserve the N0metry Unit, 4-nu rhythm/2-nu half-step, approved density factors, separate UI/text scales and constrained-layout priority.

### 3.2 Color and Material

- Preserve the closed 21-token Color registry and 25-role Surface registry with their canonical identifiers and meanings.
- N0ir remains default; retain the one fully saturated sRGB seed, #FF0000 default, Dark default, Chroma 100, Contrast 100, Neon 100 (0–300 range), Expressive 1.00 and Restrained 0.62 variants.
- Preserve the locked OKLCH role-tone maps, role weights, Contrast influence, Chroma 0.78/1.05 response, Neon baseline/overdrive response, hue-preserving sRGB gamut mapping, fixed status hues and applicable WCAG guard.
- The existing generated 21-role Light/Dark × Expressive/Restrained default palette is a regression fixture. In particular, retain the action-primary #FF0905 baseline and the exact snapshot from the Color law.
- Preserve Material's none, solid, linear_gradient and elliptical radial_gradient semantics, stop order, pad spread, linear-light sRGB default/OKLab alternative, component-supplied orientation, distinct Geometry coverage/paint alpha/Material opacity and premultiplied linear-sRGB source-over.
- Keep Geometry, Material, Color and Effects responsibility boundaries separate.

### 3.3 Provider, skin and configuration direction

- Keep the eight provider responsibility domains, modular skins, and one selected implementation per provider category in a skin composition. A provider group may contain only a subset; a resolved skin composition selects one compatible provider for all eight categories.
- Applications consume canonical N0metry QML APIs. They never need provider-specific imports to construct normal UI.
- Provider implementations expose QML objects, components and types. Provider selection is internal to N0metry's stable facades.
- Preserve independent configuration domains:
  - Global configuration: ~/.local/share/n0metry/global.json.
  - Provider defaults: /usr/share/n0metry/providers/<owner>.<pkg_group_name>/<pkg>/defaults.json.
  - Provider user overrides: ~/.local/share/n0metry/<owner>.<pkg_group_name>/<pkg>.json.
- Do not restore the earlier one-chain /etc/n0metry → ~/.config/n0metry model.
- Preserve compatible skin/package concepts from PR #35, but package manifest details, package lifecycle, validation and installation remain to be specified. A package is not a provider category and is not a compiled visual-generation envelope.
- QML module registration, type URIs, provider discovery/selection, global config ownership across independent QQmlEngine instances and the native host boundary remain open until their ordered migration steps.

## 4. Legacy decision and proposal disposition

| Record / proposal | Current disposition | What survives |
|---|---|---|
| D-011 old configuration precedence | Superseded by owner-directed two-domain configuration | Global settings and provider settings remain distinct; use the paths in Section 3.3. |
| D-043 scalar inner-radius clamp | Superseded by D-067 | Shared radius/extent concepts survive; true inward parallel offsets govern inner contours. |
| D-047–D-054 | Retain mathematical requirements | Corner-power progression/endpoints, smoothing and continuity, shared dimensions, zero-radius behavior and proportional constraints. |
| D-055–D-092 | Retain law semantics; re-evaluate representation | Contours, transforms, topology, offsets, caps/joins and SVG rules survive. The old serialized path API is not a required application boundary. |
| D-095–D-104 | Retain | Color-layer ownership, N0ir identity, OKLCH formulas, defaults, palette snapshot and accessibility requirements. |
| D-105–D-118 | Retain applicable paint/role mathematics and ownership | Surface/Color roles, four paint kinds, orientation semantics, interpolation, alpha/opacity and source-over survive. Any renderer- or JS-specific mechanism must be replaced. |
| D-119–D-126 | Superseded by D-131 as active architecture | Preserve only independent ideas explicitly re-approved by the migration plan, such as acyclic dependencies, diagnostics, atomic activation and host integration needs. No portable JS Engine, ESM roots or compile(context). |
| D-127 | Superseded as an active API/serialization contract | Preserve the approved Color/Material paint input meanings and mathematical semantics; define their actual QML provider/component interfaces later. |
| PR #35 D-128 envelope proposal | Reject/retire as the target visual architecture | Do not carry the four-part compiled-generation JSON envelope forward. |
| PR #35 D-129 skin/package composition | Preserve compatible owner-directed concept | Skins combine modular provider packages; exact manifests and lifecycle remain open. |
| PR #35 D-130 two-domain configuration | Preserve owner-directed model | Keep the distinct global and provider-level file scopes and paths in Section 3.3. |
| PR #36 typed Geometry JS/JSON API | Retire its implementation API | Preserve underlying Geometry laws and requirements, not its JS constructors, output maps or JSON records. |

D-119–D-127 remain in the decision history for traceability. They must not be presented as current runtime contracts. D-128–D-130 are proposals recorded on unmerged PR #35, not changes already merged to this branch; only the compatible concepts restated in the current owner direction and migration plan are carried forward here.

## 5. Pull request and branch inventory

### 5.1 Current open pull requests

The repository search returned exactly three open pull requests:

| PR | Branch / head | State | M01 recommendation |
|---|---|---|---|
| #37 — QML-native architecture migration | Migration / 361cad7d5ef64e3c8783c67c2c6c41e44d324b70 | Open, draft; base main | Continue using this PR and branch. Do not merge, close, force-push, or create a replacement. |
| #35 — compiled-generation JSON envelope | architecture/compiled-generation-envelope-v1 / d43cd6d51d16bce6dbdf095fa154b49658918c7d | Open, draft | Leave open and untouched. Preserve only compatible skin/package and configuration concepts; retire D-128's JSON generation envelope. |
| #36 — typed Geometry provider API | architecture/geometry-provider-api-v1 / 47ea5b91d61fba34ce242d15a6ca04ea8c55481d | Open, draft | Leave open and untouched. Preserve Geometry laws; retire the JS constructor and JSON serialization contract. |

No other open PR affecting the old architecture was found. PRs #35 and #36 were not modified, merged or closed during M01.

### 5.2 Historical architecture branches

The following architecture branches were found by branch-name search and compared against main. Their associated proposals are already merged, or are the two open draft proposals above. Do not cherry-pick stale branch tips into the migration:

| Branch | Head observed | Related PR | Status / treatment |
|---|---|---|---|
| architecture/compiled-generation-envelope-v1 | d43cd6d51d16bce6dbdf095fa154b49658918c7d | #35 | Open draft; see Section 5.1. |
| architecture/geometry-provider-api-v1 | 47ea5b91d61fba34ce242d15a6ca04ea8c55481d | #36 | Open draft; see Section 5.1. |
| architecture/js-engine-provider-json-contract | 3d3def9fff46cda71e754da313a486971f6935a6 | #32 | PR merged; stale branch still diverges from main. Historical JS/JSON contract is superseded by D-131. |
| architecture/material-color-typed-api-v1 | 70cb743aedb8fe0d98fa2f19c540019f77c68cfb | #34 | PR merged; preserve mathematical/semantic Color and Material content, not the JS/JSON API. |
| architecture/material-v1-rendering-contract | c50256a5c30b6cd192d7d78fec6d75cff68ddd98 | #31 | PR merged; preserve V1 paint/compositing semantics, replace renderer boundary. |
| architecture/provider-root-and-host-api-v1 | 538b0940f89244c680470eb78a70db0d304a6387 | #33 | PR merged; provider-root/portable Engine API superseded. |
| architecture/surface-roles-modular-layer-packages | 2eb1378fbf5e7a745773c2cae2562e3625d89561 | #29 | PR merged; preserve Surface registry and compatible package concepts. |

The matching documentation-site branches fix/color-visualizer-mobile-controls and fix/color-visualizer-mobile-sticky-layout correspond to merged Visualizer work (PRs #25 and #24). Keep their result as Astro documentation-site tooling; they do not define the N0metry desktop runtime. PRs #29–#34 and the Visualizer PRs are historical merged work and need no cherry-pick into Migration.

## 6. Source, test and runtime findings

- The repository contains 49 tracked files and is currently an Astro/Starlight documentation project plus the N0ir JavaScript calculation/Visualizer code.
- The recursive source inventory contains no CMakeLists.txt, .qml files, QML module metadata, C++ host code, Qt Quick Test suite, or QML runtime/provider implementation. There is no existing QML runtime to preserve or incrementally refactor.
- src/lib/color-math.js, color-layer-core.js, and oklch-color-layer.js are the present N0ir Color calculation reference/implementation. color-layer-calculation.test.js contains a regression harness and a generated default palette fixture. Keep these as the source of expected results until a QML-native implementation is ported and shown numerically equivalent.
- The existing N0ir baseline is seed #FF0000, Dark appearance by default, Chroma 100, Contrast 100 and Neon 100; Neon's permitted range is 0–300. The locked roles include 21 semantic Color IDs and the Expressive 1.00 / Restrained 0.62 variants. The current code/tests include both appearances and both variants and the distinctive action-primary baseline #FF0905.
- The Astro component and Color Visualizer guide are site tooling. Their simulated File Manager, Notes and Music previews are not actual QML applications and must not be cited as evidence of a N0metry renderer.
- package.json's Node engine range and test:color script belong to the docs/legacy Color test harness. They are not the supported Qt/QML platform baseline.
- No runtime source, provider, CMake, QML module, C++ host or test implementation was added or changed in M01. N0ir porting and all implementation verification remain future work.

## 7. Documentation conflicts, stale examples and link findings

| Finding | Evidence | Assigned treatment |
|---|---|---|
| Active JS/ESM/JSON architecture language remains across public docs | Architecture, host integration, provider-root API, layers/scripting and terminology pages still describe D-119–D-127 | Rewrite/supersede in ordered documentation reconciliation; use D-131 and this migration plan as authority. |
| Legacy config chain remains in older decisions and laws | D-011 and token/principles material refer to /etc/n0metry and ~/.config/n0metry | Replace with global ~/.local/share/n0metry/global.json and separate provider defaults/overrides. |
| Geometry scalar inner-radius example is stale | Dimensions and Spacing still shows R_i = clamp(R_o - P, R_o/2, R_o); D-067 retires this shortcut in favor of true inward offsets | Remove the old formula from the active law while keeping valid shared radius/extent concepts. |
| Prism references are stale | Color/Design Laws index and Color Visualizer guide retain Prism language although D-100–D-104 make N0ir the only built-in V1 default and retire the old experiment | Correct wording; preserve Prism only as historical experiment context where explicitly labelled. |
| Design-law independence can be misread as a platform-independent runtime requirement | Principles and index language says the complete system applies irrespective of renderer | Clarify that mathematical/semantic laws remain independent where meaningful; runtime is Linux/QML-native and has no Web renderer. |
| D-127's JS/JSON API is still presented as normative | Reference index and material-color-api-v1.mdx | Supersede as active API; transfer mathematical/semantic requirements to QML-native contracts. |
| One probable broken internal route exists | materials.mdx links to /design-laws/index/; the Starlight index page is src/content/docs/design-laws/index.mdx, whose section route is /design-laws/ | Correct to /design-laws/ during documentation cleanup. |
| Documentation link validation is disabled in site configuration | n0ct.config.mjs sets integrations.linksValidator: false | Revisit a suitable link-validation gate in documentation cleanup. The M01 route audit checked page targets; heading-fragment verification was not automated. |

The route audit examined root-relative Markdown links across the 22 public .mdx documents. Other page targets inspected resolved to existing docs routes. This was a static target check, not a full browser/anchor test or a completed Astro build.

## 8. M01 completion boundary and next step

M01 is limited to repository understanding, classification, and a durable supersession map. It does not authorize implementation, broad documentation rewrites, PR #35/#36 changes, or work from M02+.

**M01 acceptance result:**
- [x] Root guidance and planning documents reviewed.
- [x] Migration plan and current branch/PR state verified.
- [x] Public architecture, provider/host, configuration, Geometry, Dimensions, Token, Surface, Material, Color and Visualizer specifications reviewed.
- [x] Current source/test inventory and N0ir regression fixture identified.
- [x] All 49 tracked files assigned a disposition.
- [x] Open PRs and matched architecture/Visualizer branches recorded with rationale.
- [x] Retained mathematical/semantic laws separated from retired JavaScript/JSON implementation contracts.
- [x] Conflicts, stale examples and the identified broken route recorded.
- [x] No implementation changes made.

**Next permitted step:** M02 — Freeze the supported Linux/Qt/QML platform baseline. Do not begin M02 until this M01 checkpoint commit is present on the verified Migration branch and PR #37 reflects it.
