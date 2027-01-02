## Mandatory first read

While the owner-directed QML migration is active, read the complete root-level `MIGRATION-PLAN.md` first. It is the controlling architecture target, ordered migration plan, and checkpoint contract.

Then read:
1. `N0METRY-MASTER-PLAN.md` — full project context and historical rationale; identify legacy architecture statements.
2. `AGENTS.md` — operational rules.
3. `PROJECT-STATE.md` — latest migration checkpoint and active blockers.
4. `DECISIONS.md` — accepted, deferred, superseded and migration decisions.
5. `ROADMAP.md` — current migration milestone summary.
6. Relevant public design laws and technical specifications.

Do not rely only on summaries, old chat messages, or previous agent reports. If a newer explicit owner instruction changes the migration direction, update the migration plan and all affected governance documents.

## Project identity and governance

N0metry is a unified, modular Linux desktop + Qt Quick/QML design ecosystem governed by N0ctaneTeam. Anyone may use it and create compatible applications, skins, and QML providers. N0ctaneTeam controls the canonical mathematical/semantic Design Laws and public QML API/provider contracts.

This repository contains the canonical design/specification and native CMake/Qt QML build foundation. Through M15 it includes installed N0ir Geometry, Material, Color, Typography, Iconography, Motion and SFX provider packages, stable public category facades, and the canonical thirteen Components, five Layouts and five Primitives. M16 implements the production desktop host integration and two canonical-module consumers; M17 hardens packaging, compatibility, performance and security. The migration plan determines the contracts and implementation sequence.

## Active QML migration override

The owner has directed a full architecture migration to a Linux desktop + Qt Quick + QML-native system. While the migration PR is active, `MIGRATION-PLAN.md` overrides conflicting legacy architecture text in this file and in older specifications.

- N0metry V1 targets Linux desktop, Qt Quick/QML and Quickshell integration. There is no Web renderer target.
- The N0metry runtime is allowed to depend on Linux/Qt/QML. The design laws remain mathematically/semantically independent from QML wherever that makes sense.
- Providers supply actual QML modules, types, objects and Components. There is no JavaScript ESM provider root, JavaScript compile() entry, portable JS Engine or JSON visual-generation pipeline.
- Applications use the hierarchical public N0metry QML module API. They do not import provider implementations.
- N0metry facades keep stable public names and delegate internally to the active provider composition.
- N0ir is the default provider skin. Preserve its approved mathematical Color/Geometry laws and regression baselines unless the owner approves a change.
- Follow the exact one-step/checkpoint process in MIGRATION-PLAN.md. Never advance to the next migration step before the current step has passed verification, been checked off, and been committed to the Migration branch.
- Keep the migration PR draft and unmerged until the full plan is complete and the owner reviews it.
- PR #37 is an explicit owner hold: never merge it, close it, mark it ready, or enable auto-merge. The owner alone controls the eventual PR review and merge.

## Non-negotiable rules

- Preserve functional clarity, accessibility, system-wide uniformity, and performance alongside the visual identity.
- There is one global N0metry UI configuration; do not introduce application-scoped N0metry appearance configuration.
- Keep global N0metry configuration separate from provider-level settings. Follow the owner-directed two-domain model in MIGRATION-PLAN.md; do not restore the legacy one-chain defaults → /etc → ~/.config model.
- Skins are compositions of category provider implementations, not monolithic application themes.
- Surface roles remain a specification-owned semantic vocabulary. Preserve the existing canonical role meanings unless a reviewed design-law change says otherwise; do not make role identity depend on an application or provider.
- Color roles/tokens remain a separate specification-owned semantic vocabulary. Preserve canonical meanings and approved N0ir math unless explicitly revised.
- Shared UI interaction/state semantics remain N0metry-owned. Hover, pressed, focus-visible, disabled, selected, checked, expanded, invalid, busy/loading and accessibility behavior do not become private provider semantics.
- M05 Component/Primitive API baseline was explicitly approved by the owner on 2026-12-27 (D-139). Do not ask for the same review again. The exhaustive thirteen-Component Surface/SFX manifest in Section 3.5.1 of `component-api.mdx` is complete, audited, CI-verified and checkpointed.
- M06 is complete: D-141's flat `Provider.qml` package root, `qml/` exports and `data.d/` private tree are owner-approved and verified by the installed-path QML smoke proof. The proof is test infrastructure only; it does not claim a production provider selector/loader. Do not reintroduce the superseded URI-derived provider module tree.
- M07 is complete at the runtime/facade/dispatch design and test-contract level. Current-head QML smoke #52367798089 and docs build #52367798147 passed. The test-only proof includes provider switching/rollback, role pairing and Component-to-private-dispatcher exact-token mapping, but no real audio backend or full production runtime.
- M08 is complete and CI-verified: Qt 6.12.1 QML platform smoke #52472991084 and docs build #52472991112 passed on `315963a37c96411a26b3557b9d4d57b862301e36`. The test-only fixture uses two independent QQmlEngine instances with distinct adapters and proves synchronized valid snapshots plus invalid-update rejection/last-valid retention. Global configuration is `~/.local/share/n0metry/global.json`; provider overrides are `~/.local/share/n0metry/<owner>.<pkg_group_name>/<pkg>.json` over immutable package `defaults.json`. The two domains have separate schemas/precedence. Global Color/appearance inputs are N0metry-owned; providers cannot duplicate them in provider settings. SFX user remaps are exact-token local-file overrides; the three channel gains and All sounds/Events/None/Custom enablement model are fixed. Production persistence/file watching is M16.
- M09 is complete and CI-verified: D-145 and `src/content/docs/foundations/provider-packages-and-skin-lifecycle.mdx` define provider-group inventories, the unchanged flat M06 category root, complete eight-category skin maps with exact version/API pins, acyclic dependencies, custom composition saves under `~/.local/share/n0metry/skins/`, system-only trusted package roots, OS package-manager-owned lifecycle, explicit orphan settings cleanup and SFX WAV/PCM/actual-backend MIME policy. Documentation build #52474159471 and QML platform smoke #52474159553 passed on candidate `772f6736f8d5697f33acbc227a5f68f40ad98f25`; the new route and internal targets were checked. Provider QML is trusted executable code, not a sandbox.
- M10 is complete and checkpointed under D-147. M11 is complete: the root CMake/Qt 6.12.1 build creates nine versioned 1.0 public QML modules and CI proves staged public-module imports and flat-provider loading after build/source paths are hidden. Final M11 QML smoke #52534360189 and docs build #52534360217 passed on `f8dcf2aeaac228bdc3f2642d99140d9f7b5788f3`; CTest reported 1/1 passed. M12 is complete after the D-148 correction: `N0metry.Geometry.Shape` accepts only universal Qt Quick Item/layout inputs and exposes readonly computed outputs; the N0ir Geometry provider owns shape parameters, named profiles and all 25 Surface-role assignments. QML smoke #52610517331 and docs build #52610517318 passed on `d4bb38c8d2b68ccb03e8b98c1457cb2fec1974f7` (48 Qt Quick Test cases, CTest 1/1). The test host seam is not a production provider selector or Runtime. M10-OD-07 remains provisional; M13 Color/Material, M14 Typography/Iconography/Motion/SFX and M15 canonical Components/Layouts/Primitives are complete and checkpointed; M16 desktop integration is active. Effects behavior remains unavailable pending its missing approved law. Keep PR #37 draft/open/unmerged; do not touch main.
- Every QML implementation backing a canonical N0metry Component MUST hardcode an immutable internal manifest of its exact Surface-role bindings and SFX-event IDs/triggers/variants, exactly as defined by N0metry's Component semantics. Applications, skins, runtime configuration and selected providers MUST NOT override, replace, add, remove or reassign those bindings. The current V1 manifest is enumerated in Section 3.5.1 of `component-api.mdx`.
- Geometry/Material/Color/visual Effects providers resolve the Surface roles selected by the Component; the SFX provider maps already-dispatched canonical event tokens to audio-file paths/assets. The private Engine dispatcher and shared playback service perform playback. Providers never decide interaction meaning, emit Component events or rewrite Component bindings.
- Each canonical `n0.sfx.*` token is the identity of one distinct event, not a generic sound category. The SFX provider uses the exact token as a mapping key to a package audio-file path (or typed-variant mapping); user overrides change only the path associated with that same token.
- Application developers compose imported Components and set documented content/behavior properties, action handlers, enabled/visible/checked/value/busy state, accessible labels, sizing and layout constraints. Do not expose public `surfaceRole`/`sfxEvent`/provider/style selectors on canonical Components.
- SFX providers ship default audio files in the category package's `data.d/` directory and map immutable canonical event IDs/typed variants to them. Users may remap any canonical event ID to a compatible local SFX file; the user mapping changes only the playback asset and never the Component event binding. Installed package assets/default mappings remain immutable.
- Every canonical event belongs to exactly one N0metry-owned volume channel: Events (button/click/action/verification results), Attentions (notifications, alerts and dialog/popup cues), or Response (keyboard typing, hover/focus, physical input phases and other cosmetic feedback). Providers MUST NOT recategorize events or add channel groups.
- The user-facing presets are All sounds (all three channels), Events (Events + Attentions; no Response), and None (all playback off). N0metry exposes exactly three volume gains—one per channel. Do not add per-event/per-family/per-variant gain controls, per-event enable toggles, or a fourth N0metry master-volume slider; desktop master volume belongs to the host.
- Preview, validate and reset user event-file mappings without exposing file paths through Component APIs. Provider rate limits, coalescing, priority and voice policies remain playback implementation details.
- Keep low-level pointer/keyboard/gamepad phases distinct from semantic Component outcomes. Preserve typed event variants for input source/device, pointer button/type, key class/identity, control family/role, gesture and state transition. Provider-side cue composition may avoid redundant sounds, but user-facing playback selection is through the three fixed channels and presets—not per-event-family controls.
- SFX event context MUST NOT capture typed text, passwords, clipboard contents, raw key text/codepoints or scan codes, document names, URLs, pointer coordinates or accessibility text. Only handled/accepted key events may be classified; N0metry SFX is not a global keystroke logger. Raw typing/repeat/hover/focus cues are assigned to Response and excluded by the Events preset.
- Specialized surface primitives provide visual containers only. Dialog/menu/sidebar/floating-panel lifecycle, focus, dismissal, keyboard navigation, and accessibility behavior belong to canonical semantic Components; reuse the closed Surface-role registry rather than adding role IDs for every component.
- Provider categories are Geometry, Material, Color, Effects, Typography, Iconography, Motion and SFX. SFX is a distinct audio-feedback provider category, not visual Effects or Motion. Surface is not a provider category.
- Provider dependencies must be explicit and acyclic; a provider must not reach into another provider's private implementation.
- Public N0metry components own stable APIs. Provider-specific implementation details must not leak into normal application code.
- Do not invent or silently settle unresolved requirements.
- M12 is checkpointed complete only as one four-corner Geometry proof. Preserve the documented limitations: intermediate profile/smoothing/error parameters remain provisional under M10-OD-07; G2 and general compound/hole/self-intersection offset topology are not claimed; intermediate/smoothed border offsets are rejected; path text is not a canonical ABI; the test context is not production Runtime. M13 must not begin until the owner reviews the proof and these limits.
- Keep package-owned provider defaults immutable; user overrides belong in the correct user-owned configuration domain. Never place canonical Component Surface/SFX binding manifests in an override domain.
- Do not claim arbitrary third-party QML is sandboxed. QML module loading/import paths are a trusted-code boundary.
- Use QML-native implementations for provider/component UI. A small native Qt/C++ host bridge is permitted only for justified host/system operations; it must not become a second visual implementation.
- Reuse existing mathematical laws and semantics. New canonical primitives/contracts require owner review and a durable decision.
- Never describe planned features as implemented.

## Documentation rules

- Put human-facing architecture and design documentation under src/content/docs/.
- Keep comprehensive historical/project context in N0METRY-MASTER-PLAN.md; keep the active migration plan and sequential checkpoint ledger in MIGRATION-PLAN.md.
- Keep operational instructions here, concise project state in PROJECT-STATE.md, durable decision history in DECISIONS.md, and checklists in ROADMAP.md.
- Use MUST, MUST NOT, SHOULD, SHOULD NOT, and MAY precisely.
- Distinguish agreed decisions, agreed directions, drafts, proposals, open questions, deferred work, and superseded ideas.
- Never describe planned features as implemented.
- Prefer generic reusable terminology. Avoid naming a universal property after one visual skin.
- Update the master plan and DECISIONS.md when owner-approved decisions change.
- Update PROJECT-STATE.md and ROADMAP.md when current tasks or status change.
- Keep architecture, design laws, platform implementation guidance, and guides separate.

## QML provider/runtime rules

- Public APIs are versioned QML modules under the canonical N0metry namespace hierarchy, as finalized by the migration plan.
- Provider implementations are QML modules/types/objects/Components, not JavaScript ESM roots returning category JSON.
- Shared provider-contract helper types belong in a framework-owned private QML module (currently `N0metryPrivate.ProviderSupport`); do not copy them into every provider package or add them to the application-facing nine-module API without explicit approval.
- Provider `settingsMetadata` describes setting names/types/descriptions/constraints only; the provider package's `defaults.json` is the sole source of installed default values.
- Do not create a standalone JavaScript Engine, provider `.mjs` entry, `compile(context)` provider API, or full JSON visual-generation envelope.
- QML's built-in JavaScript expression syntax may be used inside QML documents when appropriate, but prefer declarative QML properties, bindings, signals, states and animations. Do not split provider logic into standalone JavaScript files.
- Provider roots expose real QML implementation objects through the finalized provider contract. The N0metry runtime loads/selects them; public facades delegate to the active provider.
- Do not dynamically mutate QML type registration after the public module is in use. Provider switching belongs behind stable public facades.
- Use current Qt 6 QML module tooling and test all APIs against the selected minimum Qt version.
- Use `qmllint` and the configured QML formatting tool in CI.
- Keep Qt/Quickshell-specific implementation details out of mathematical design-law definitions.
- Preserve QML module trust boundaries and document provider execution capabilities honestly.
- Only use native C++ where the host/system boundary genuinely requires it and the owner-approved architecture permits it.

## Contribution workflow

- During active migration, check MIGRATION-PLAN.md first, then N0METRY-MASTER-PLAN.md, PROJECT-STATE.md and ROADMAP.md.
- **General workflow outside an active owner-directed sequential migration:** default to substantial, coherent work batches on a dedicated branch/PR. Do not create unnecessary micro-PRs.
- **Active Migration PR exception:** the exact one-step/checkpoint workflow in MIGRATION-PLAN.md overrides the general batch rule. Complete only one numbered step, verify it, update its checkbox/checkpoint, commit that checkpoint, verify the branch head, and only then begin the next step.
- **Ask consolidated questions once.** Before implementation, identify all genuinely blocking ambiguities across the requested scope and ask them together in one message. Do not ask one question per message or pause after each small step. Do not ask about details already supplied by the owner. Use clearly labelled, non-binding defaults only for non-blocking details; never silently decide a canonical contract.
- Work across every affected specification, decision record, roadmap, project-state, master-plan, and agent-guidance file in the same coherent change. Keep the documents synchronized rather than fixing only the file directly mentioned.
- For the active Migration branch/PR, one-item-at-a-time execution is mandatory even across agent handoffs; do not bundle adjacent migration steps.
- **Never commit directly to `main` or another default/protected branch by default.** Every task MUST start or continue on a dedicated working branch and be delivered through a pull request.
- Direct changes to `main` are permitted only when the project owner explicitly instructs the agent to work directly on `main` for that specific task. A general request to fix, implement, or continue work is NOT permission to bypass the branch-and-PR workflow.
- Before creating a branch, fetch the latest base-branch head and branch from that exact commit. Never assume a previous head is current.
- Keep working on the current PR/branch when the owner asks to continue there. Do not create a replacement PR unnecessarily.
- **Automatic CI merge is the default outside explicit owner holds:** once the latest PR head has all required CI/status checks successful, is mergeable, and has any required approvals, merge it without unnecessary delay.
- **Migration PR exception:** the QML migration PR MUST remain draft and unmerged until all migration steps are complete and the owner reviews it. Do not enable auto-merge for that PR.
- If an ordinary PR is still a draft when its checks pass, mark it ready for review and merge it unless an explicit hold applies. The Migration PR is an explicit hold.
- Prefer squash merge for routine implementation/documentation PRs unless the repository's policy or the owner specifies another method.
- Do not merge while checks are pending or failing, when the PR has conflicts / is not mergeable, or when an explicit owner instruction says to keep it open, draft, or unmerged. Fix failing checks before considering merge.
- For ordinary PRs, a successful CI run authorizes merge when all other requirements pass. The active Migration PR is an explicit exception and remains draft/unmerged until the entire migration is complete and reviewed by the owner.
- Report changes, verification, merge result, and any deployment triggered by the merge.
- Do not claim a build passed unless it was actually run and inspected.

## Documentation-site and branding rules

The documentation site uses Astro, Starlight, and Starlight-N0ct. Its visual theme remains separate from the N0metry product implementation.

- The owner-supplied square N0metry SVG is the canonical artwork for every brand placement.
- The only requested artwork correction is removing the full-artboard background outside the rounded gradient tile. Keep the dark opaque background inside that tile, the gradient frame, construction geometry, and N mark.
- Use the same SVG artwork in the README, Starlight header, documentation homepage, and site favicon.
- Canonical public path: `public/logos/n0metry.svg`; Starlight source: `src/assets/n0metry.svg`; favicon paths: `public/favicons/n0metry.svg` and `public/favicon.svg`.
- Do not create a separate monitor lockup, alternate standalone mark, yellow variant, or alternate logo palette unless the owner explicitly asks for one.
- Keep the N0ctane documentation theme palette in `n0ct.config.mjs` separate from the owner-supplied logo artwork.


- M07 defines one private runtime context per `QQmlEngine`: its provider snapshot, Surface-role resolver, SFX dispatcher and shared-per-engine playback service are engine-local. Shared desktop services distribute validated settings/configuration snapshots; do not share live QML QObjects across engines.
- M07 candidate provider composition MUST be validated off to the side and published atomically; a failed candidate MUST retain the last-known-good provider snapshot/generation. Stable public facades switch internal Component factories without type re-registration or public provider selectors.
- Surface-role resolution matches the selected Geometry and Material factory by the same canonical Surface-role/export key. Material may consume Color values through N0metry Theme; a Component supplies only its immutable `surface_role`.
- The private SFX dispatcher receives the exact distinct `n0.sfx.*` event token and validated context. The selected provider maps that token to a package audio-file path; a user override maps the same token to a local file. The per-engine shared playback service owns playback; Components never create players or call providers.
- The M07 QML runtime and dispatch prototype is test-only. It does not claim the production Engine, full Geometry/Material role coverage, SFX package, Qt Multimedia playback or public Components have shipped; those are implemented and validated in their numbered milestones.


## D-148 Geometry API rule (2026-12-30)

Do not expose provider style choices as application-instance properties. The Geometry facade inherits Qt Quick Item sizing/layout state and exposes read-only computed outputs only. Corner/power/smoothing/border, shape families and profile assignment belong in the selected Geometry provider's recursive `settingsMetadata` and `defaults.json`. The provider must map every fixed canonical Surface role to one of its local profiles; a square-only provider may map all roles to its square profile. The framework supplies role IDs internally. Do not freeze or rewrite provisional M10-OD-07 mathematics as part of this API correction.

M12 is complete: corrected facade/provider package/tests/docs passed CI on the same head. Continue M13 on the existing `Migration` branch/PR. Implement N0ir Color/Material independently of the unresolved Geometry numeric-conformance gap, preserving approved palette snapshots and D-147's tint-pair contract. Effects implementation remains blocked until an Effects Design Law is approved.


## D-148 Geometry API rule (2026-12-30)

Do not expose provider style choices as application-instance properties. The Geometry facade inherits Qt Quick Item sizing/layout state and exposes read-only computed outputs only. Corner/power/smoothing/border, shape families and profile assignment belong in the selected Geometry provider's recursive `settingsMetadata` and `defaults.json`. The provider must map every fixed canonical Surface role to one of its local profiles; a square-only provider may map all roles to its square profile. The framework supplies role IDs internally. Do not freeze or rewrite provisional M10-OD-07 mathematics as part of this API correction.

M12 is reopened until the corrected facade, provider package, tests and docs pass CI on the same head. Only then start M13 on the existing `Migration` branch/PR. M13 may implement N0ir Color/Material independently of the unresolved Geometry numeric-conformance gap, while preserving approved palette snapshots and D-147's tint-pair contract.


## M13 checkpoint and M14 execution pointer — historical handoff (2026-12-30)

M13 is complete on implementation head `db5f0f76f8877db75af0918894db14325c85b977`. The N0ir Color and Material packages are installed-path QML implementations. Qt 6.12.1 QML smoke #52812449350 passed (63/63 Qt Quick Test cases; CTest 1/1), and docs build #52812449313 passed on the same head. All 21 canonical Color token tint pairs and all 25 canonical Surface Material factories are covered. Material supports no-fill, solid, linear-gradient and elliptical radial-gradient paint; N0ir gradients are clipped to the Geometry-owned path. Effects behavior remains unimplemented until an approved Effects Design Law exists. M10-OD-07 remains provisional.

**Historical M14 execution pointer (superseded by the completed M14 checkpoint below):** Continue directly on the existing `Migration` branch / PR #37. Before implementation, read the complete Component API SFX taxonomy and immutable thirteen-Component binding inventory, Global Configuration and Provider Settings, Dimensions/Accessibility law, Provider Package contract, and Skin Lifecycle contract. Implement Typography, Iconography, Motion and SFX against those approved contracts. Use exact canonical event IDs, variants, fallback order, and fixed Events/Attentions/Response channel assignments. Do not add or remap event IDs, Component triggers, channel assignments, or Surface bindings; do not expose per-event/per-variant gains or let provider/settings code change Component semantics. Respect reduced-motion/accessibility behavior. Keep Effects behavior/presets absent until its law is approved. Verify installed package loading and full QML/docs CI before checkpointing M14. PR #37 remains draft/open/unmerged; do not touch `main`.

## M14 checkpoint and M15 execution pointer (2027-01-01)

M14 is complete and checkpointed on the existing `Migration` branch. The installed Typography, Iconography, Motion, Effects and SFX contracts are verified; Geometry, Material and Color remain the completed M12/M13 provider packages. QML platform smoke #53082655613 passed on Qt 6.12.1/Ubuntu 24.04 with 99/99 Qt Quick tests, CTest 1/1, full M14 provider-source qmllint and qmlformat, source-hidden installed-path checks, captured real PulseAudio PCM, and the separate no-output fallback (3/3). Docs build #53082655615 passed. The canonical 13-Component binding manifests were not changed. Effects remains unavailable until its law is approved; system font fallback and the bounded icon registry are intentional in the absence of approved assets.

**M15 is now active.** Audit the complete approved inventory (13 Components, 5 Layouts, 5 Primitives), preserve all existing M15 implementation, and close behavior/accessibility/keyboard/focus/overlay/provider-switching gaps. Fix warnings at their source; do not weaken tests or widen the public API without an owner-approved decision. M16 is gated on completed M14 and M15 checkpoints. PR #37 remains OPEN/DRAFT/UNMERGED; never touch `main`.


## M15 checkpoint and M16 execution pointer (2027-01-02)

M15 is complete on implementation head ea4462323929bee3d64bf029136228227acb4e6a. The canonical thirteen Components, five Layouts and five Primitives are present; behavior/accessibility, keyboard/pointer, focus, overlay and semantic SFX behavior are covered. Provider visuals remain behind public canonical APIs, and the test-only representative app imports no provider modules. Visual tests cover Button/Surface and the seven additional standard control visuals; installed provider composition is checked with source/build-tree paths hidden.

Verification: [Qt 6.12.1 QML platform smoke #53208610175](https://github.com/n0ctanedev/n0metry-ui/actions/runs/53208610175) passed 108 Qt Quick tests and CTest 1/1. QML lint passed; qmlformat parsed 77 files and confirmed formatting for 40 curated sources. PulseAudio capture: 808,278 samples (peak 7,246; RMS 545.69); separate no-output fallback 3/3. [Docs build #53208610173](https://github.com/n0ctanedev/n0metry-ui/actions/runs/53208610173) passed. D-149's shared Surface padding alias is implemented/tested. The original public-control visual regression was a test misuse: waitForRendering waits on the owning window's frameSwapped signal; the test now waits once for its shared scene, then performs each image crop/alpha assertion.

**M16 is active.** Continue with a Quickshell consumer and an independent Qt Quick application using only canonical public modules. Prove shared global configuration/provider behavior, runtime refresh/recovery and provider-failure handling. Keep shell-specific integration out of the core public API. PR #37 remains open/draft/unmerged and under owner control; never enable auto-merge or touch main.
