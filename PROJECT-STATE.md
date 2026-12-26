# N0metry Project State

> Concise current-state handover. Read the complete `N0METRY-MASTER-PLAN.md` and `AGENTS.md` before making repository changes.

## Current phase

**Base architecture and Engine-contract specification.** Geometry has a substantial owner-approved baseline and Color is locked through the built-in **N0ir** provider. The architecture distinguishes the fixed, specification-owned **Surface role vocabulary** from the **Material provider category**. D-109–D-118 define the Surface/Color registries and Material V1 semantics; D-119–D-126 define the portable TypeScript-authored JavaScript Engine, root-owned ESM composition, default-exported provider descriptor, synchronous compile(context), createEngine()/engine.compile(request), ES2016 ESM baseline, and JSON-only renderer boundary. D-127 now specifies the typed Material and Color category APIs and their complete output schemas. Remaining work covers other category APIs, provider metadata/settings and dependency compatibility, whole-generation JSON schema/versioning, Color-variant selection context, host integration, isolation, and numeric conformance. Rendering remains the framework's responsibility. Provider packaging/install/distribution remain deferred.

## Active workstream

- **Repository:** `n0ctanedev/n0metry-ui`
- **Base branch:** `main` (read-only for routine work).
- **Latest merged Visualizer UI PR:** [PR #20 — compact Semantic Tokens into a single-screen grid](https://github.com/n0ctanedev/n0metry-ui/pull/20), merged on 2026-12-20 at `a5a73ee90371021f8993a8a73ccf72de801b9c49`; its Pages deployment succeeded.
- **Latest merged governance PR:** [PR #21 — auto-merge PRs after successful CI](https://github.com/n0ctanedev/n0metry-ui/pull/21), merged on 2026-12-20 at `bb95e9c3d9ffcd0e08d273f739ffa36b24153b0b`.
- **Latest merged Engine architecture PR:** [PR #33 — define V1 provider root and Engine invocation API](https://github.com/n0ctanedev/n0metry-ui/pull/33), merged at `1c27bbbf3297410ab6f4cb76335f82066c9487f4`; post-merge documentation deployment run #51616269678 succeeded.
- **Completed D-127:** [PR #34 — specify typed Material and Color provider APIs](https://github.com/n0ctanedev/n0metry-ui/pull/34), merged at `7ac41d7035e62c3b4caafca22c48ee675e3e0afe`; PR build and post-merge Pages deployment succeeded.
- **Current proposal D-128/D-129/D-130:** [Compiled Generation JSON Envelope V1 — Proposal](/reference/compiled-generation-json-v1/) and [Skin Packs, Editable Compositions, and Provider Settings](/foundations/skin-packs-and-provider-settings/) on `architecture/compiled-generation-envelope-v1`. The owner confirmed the four-section envelope, package-group layout under `/usr/share/n0metry/providers/<owner.pkg_name>/<category>/`, separate N0metry-wide global/system settings and provider-level settings, `~/.local/share/n0metry/global.json`, and per-category provider overrides under `~/.local/share/n0metry/<owner.pkg_name>/<category>.json`. Provider defaults are read from the installed package first, then per-category user overrides are applied. PR #35 remains draft; asset representation and exact nested schemas remain open.
- **Latest merged Surface decision PR:** [PR #22 — approve dual Surface gradient modes (clarified as rotation references)](https://github.com/n0ctanedev/n0metry-ui/pull/22), merged on 2026-12-20 at `319a78c88830552a657a952dfd8e9446c53cd1c8`.
- **Latest merged Surface law PR:** [PR #23 — support tokenized Surface colors and dual gradient interpolation](https://github.com/n0ctanedev/n0metry-ui/pull/23), merged on 2026-12-20 at `03162e20e748169e109c64b36c4d4c067c817e44`.
- **Latest merged Surface/Material architecture PR:** [PR #29 — define Surface roles and modular Material layers](https://github.com/n0ctanedev/n0metry-ui/pull/29), merged on 2026-12-21 at `cc8c76694dc067c819de31fd969d095c92f565d8`; CI and post-merge Pages deployment succeeded.
- **Latest merged Visualizer layout follow-up:** [PR #25 — compact mobile Color controls and repair scrolling](https://github.com/n0ctanedev/n0metry-ui/pull/25), merged at `4c913f2382f2f50803418b2c4eeb2a2d0a05893e`; PR CI run #221 passed 17/17 tests, built 37 pages, and artifact `17389125906` was inspected. Post-merge Pages workflow #222 succeeded.
- **Latest merged Visualizer layout foundation:** [PR #24 — mobile one-column layout and navbar-aware sticky controls](https://github.com/n0ctanedev/n0metry-ui/pull/24), merged at `1c042d88d5a1560f81bc757a8e9ca2e4493f2c5d`; post-merge Pages workflow #219 succeeded.
- **Completed architecture milestone:** canonical Surface and Color registries are synchronized across the public laws, architecture, decisions, roadmap, and handover. D-112–D-114 settle the 25 Surface roles, mandatory role coverage, shared UI-state boundary, and 21 canonical Color tokens.
- **Current workstream:** D-127 specifies Material/Color. D-128 confirms the four-section compiled envelope; D-129 defines package/group versus category-layer composition; D-130 separates global/system configuration from provider settings and records the `/usr/share/n0metry/providers/` package layout plus user-scope overrides. The Engine/host boundary remains: host performs file/package I/O; Engine resolves and validates both config domains and provider composition. Asset representation and exact nested contracts remain open, so PR #35 stays draft. The next category work should define Geometry's typed records against its existing design law, then complete Effects/Typography/Iconography/Motion laws before those APIs are frozen. Provider metadata/settings and dependency compatibility, Color appearance/variant context, runtime isolation, host compatibility, and numeric conformance remain open. D-124–D-126 remain authoritative for provider roots and host invocation. Do not design a renderer adapter ABI or Engine-side graphics-capability protocol.
- PRs #13–#25 are merged; the Color/N0ir and Visualizer implementation/correction sequences are complete.
- The default contribution workflow is a dedicated branch and PR. Once the latest PR head is mergeable and all required checks/approvals pass, merge immediately without another owner confirmation.

## Owner-approved decisions

### Architecture and Geometry

- **D-030–D-039:** Design Principles baseline, canonical N0metry Unit, spacing/density/scale direction, typed token taxonomy, provider boundary, and acyclic provider dependencies are approved. The historical Lua language portion is superseded by D-119; D-120 defines the current provider-root structure.
- **D-043, D-047–D-092:** Geometry's radius/extent, corner power, smoothing, typed path records, affine-transform handling, filled contour semantics, true inward offsets, self-intersection reconstruction, inset constraints, stroke ownership, SVG conversion rules, and atomic validation direction are recorded in the decision register. Detailed schemas/tolerances remain in progress.
- **D-094:** Owner-supplied N0metry SVG is canonical for brand placements; outer canvas transparent, tile background retained.

### Surface roles and Materials

- **D-093:** V1 Material scope is approved: solid paint, transparent/no-fill, translucent paint, and gradient paint. Glass/frosted materials are deferred.
- **D-105:** one active Material category layer publishes one typed, declarative, renderer-independent output. The Engine uses closed-world validation and rejects unknown fields/paint types and arbitrary native code; renderers consume the JSON and implement native translation themselves.
- **D-106/D-116:** the owning visual component supplies the Material paint-orientation policy. Local orientation is the default and follows the complete component affine transform; viewport-aligned orientation keeps field direction/axes aligned to viewport while Geometry continues to transform and clip. The anchor and sample domain remain component-relative. Singular inverse transforms are diagnosed; exact context field/serialization remains open.
- **D-107:** V1 linear gradients MUST support linear-light RGB interpolation (default) and explicitly selected OKLab interpolation. The interpolation mode is declared per gradient; it does not change N0ir's internal OKLCH palette calculation.
- **D-108:** Material solid paints and individual gradient stops MUST support canonical semantic Color token references and explicit typed literal Color values. Token references SHOULD be preferred when a semantic token expresses the intended meaning; literals are allowed for intentional bespoke colors and MUST NOT create or override tokens.
- **D-112:** The closed V1 Surface registry contains 25 roles across background, overlay, interactive, frame, feedback, and selection families. Its exact identifiers use `n0.surface.<family>.<role>`.
- **D-113:** Every canonical Surface role requires one Geometry and one Material definition with identical map-key coverage. UI state context does not create new Surface IDs; Interaction remains a specification domain, not a provider. Surface `frame.*` roles do not finalize the deferred Geometry Frame concept.
- **D-114:** The closed V1 Color registry contains 21 canonical `n0.color.*` identifiers. The Surface law defines recommended Color pairings; providers may document appropriate deviations but SHOULD follow them for consistency.
- The Surface role inventory, identifier grammar, required Geometry/Material coverage, state relationship, and recommended Color pairings are settled by D-112–D-114.
- D-115–D-118 settle the V1 paint catalogue and gradient behavior, full-transform local/viewport orientation semantics, and linear-sRGB premultiplied source-over. D-119–D-126 establish the JavaScript Engine, root-owned ESM composition, default-exported provider descriptor, synchronous provider execution, direct createEngine()/compile API, ES2016 ESM target, single JSON output, and basic actionable logs. Remaining Material/Engine details include category n0 signatures, metadata/settings/output schemas, complete JSON schema, host loader and compatibility matrix, Color-variant context, provider isolation, and numeric conformance. There is no Engine renderer ABI or graphics capability negotiation. UI-state-to-paint resolution remains a shared component/Interaction concern, not a provider category or extra Material field.

### Color / N0ir

- **D-095:** Color calculations belong to the active Color provider; the Engine validates and publishes provider output.
- **D-096:** Each semantic role publishes Expressive (scale 1.00) and Restrained (scale 0.62) variants.
- **D-097 / D-103:** Neon is a vibrance/luminosity control, not glow. Its 100% response is the exact baseline; 100–300% adds nonlinear chromatic overdrive.
- **D-099:** Pipeline order is role tone → role-weighted Contrast → Chroma → Neon → sRGB gamut mapping → accessibility guard.
- **D-100:** Four-model OKLCH/HCT/HSLuv/CIELAB comparison is historical and complete.
- **D-101:** Light/Dark role-tone maps are independent; WCAG targets stay fixed.
- **D-102:** OKLCH is the canonical V1 calculation space.
- **D-104:** N0ir is the built-in default Color provider implementing the locked OKLCH calculation.

### Frozen N0ir V1 defaults

- Provider: **N0ir**; internal calculation space: **OKLCH**.
- Default seed: `#FF0000`; one source hue; status roles retain fixed semantic hues.
- Default appearance: Dark; both Dark and Light palettes are generated.
- Chroma: 100% default, range 0–100%.
- Contrast: 100% default, range 0–100%.
- Neon: 100% default baseline, range 0–300%.
- 21 semantic roles; Expressive scale 1.00 and Restrained scale 0.62.
- The exact role maps, weights, formulas, and default palette snapshot are documented in `src/content/docs/design-laws/color.mdx`.
- The Color law treats the formula constants, role coefficients, Neon response, gamut mapping, and default palette snapshot as locked V1. Any change requires a new Color-law decision, tests, documentation, and provider versioning.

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

## Current architecture focus: Surface roles, Materials and modular layer definitions

Surface is the fixed 25-role semantic registry; Material is the provider category that paints those roles. D-106–D-118 settle component-supplied orientation, interpolation and Color inputs, the two-property Material record, closed Surface/Color catalogues, and V1 paint/compositing semantics. D-119–D-123 establish the current JavaScript provider/Engine architecture and JSON-only rendering boundary. Continue with exact APIs, host integration, runtime compatibility, JSON schema, isolation, and numeric conformance; keep package installation/distribution separate.

## Governance reminders

- Read `N0METRY-MASTER-PLAN.md` first, then `AGENTS.md`, this file, `DECISIONS.md`, and `ROADMAP.md`.
- Keep owner-approved decisions distinct from provisional or open proposals.
- No direct commits to main without explicit authorization.
- Merge automatically once the latest PR head is mergeable and all required CI/status checks and approvals pass; do not wait for another owner confirmation. Explicit owner holds and unresolved required approvals still block merge.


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

## Next architecture/design task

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


## D-128 — Compiled-generation envelope proposal (not approved)

- [x] Audit the existing Engine/host contract, provider category list, Material/Color category APIs, and compiled-document requirements.
- [x] Draft a candidate four-part envelope: schema identity, composition/provider provenance, effective global configuration, and complete category outputs.
- [x] Preserve all seven provider categories, no Surface provider, no renderer ABI, no copied Color table, and no partial generations.
- [ ] Owner confirmation: top-level envelope shape and schema identifier/version representation.
- [ ] Owner confirmation: whether skin identity is separately serialized.
- [ ] Owner confirmation: full effective configuration or renderer-relevant subset.
- [ ] Owner confirmation: dependency and Engine build/API provenance.
- [ ] Owner confirmation: top-level asset manifest versus category-owned asset references.
- [ ] Only after confirmation, accept D-128 and finalize the outer schema. Geometry and Effects/Typography/Iconography/Motion payload schemas remain separate workstreams.
