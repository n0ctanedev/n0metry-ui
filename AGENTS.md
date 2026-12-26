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
- Keep two independent configuration domains. (1) Global/system configuration is N0metry-specification/Engine-owned (appearance mode, contrast, seed colours, etc.), user-owned under ~/.local/share/n0metry/, and supplied to providers read-only; providers MUST NOT define or override it. (2) Provider-level settings are declared by each category-layer provider. Read its package defaults.json from /usr/share/n0metry/providers/<owner.pkg_name>/<category>/ first, then overlay ~/.local/share/n0metry/<owner.pkg_name>/<category>.json when present. Keep provider settings for active and inactive installed layers. Never write overrides into /usr/share provider packages. Do not use /etc/n0metry or ~/.config/n0metry as the configuration model unless the owner revises D-130.
- Skins are compositions of category-layer providers, not monolithic renderer or component implementations. Distinguish a provider package/group (<owner.pkg_name>, installed under /usr/share/n0metry/providers/) from its category-layer provider roots (category subdirectories), and from a skin pack/composition selection. A package may contain multiple category roots, potentially only a subset of the seven categories. The Engine resolves skin packs into explicit seven-provider compositions and exposes composition/edit operations to the UI; the host performs OS/package-manager installation and module loading. See D-129 and the Skin Packs, Editable Compositions, and Provider Settings foundation page.
- Surface roles are a closed, hard-coded, specification-owned V1 catalogue of 25 identifiers in `src/content/docs/design-laws/surfaces.mdx`, using `n0.surface.<family>.<role>`. Providers MUST use the exact identifiers and meanings; they MUST NOT extend, rename, redefine, omit, or privately alias the canonical registry.
- Color roles are a separate closed, specification-owned V1 catalogue of 21 identifiers in `src/content/docs/design-laws/color.mdx`, using `n0.color.<family>.<role>`. Color providers MUST publish the same canonical identifiers and meanings; provider-private helper values are not canonical tokens.
- Geometry and Material final definition tables MUST be keyed by the same canonical Surface role identifiers and MUST provide identical coverage of all 25 roles. Each map value is the category payload for that role; the role ID is the join key and need not be duplicated inside the payload. Material definitions have exactly two top-level properties: `fill` and `opacity`; Color tokens/literals are inputs inside `fill`, not a third property. The closed V1 paint kinds are none, solid, linear_gradient, and elliptical radial_gradient; gradients use normalized component-local coordinates, pad spread, ordered stops, and duplicate positions for hard transitions. D-115–D-117 define full-transform local/viewport orientation, linear-sRGB premultiplied source-over, and semantics-preserving CPU/GPU fallback. Typed no-fill is valid where appropriate, but a Material record is still required.
- The canonical Surface-to-Color pairings in the Surface Roles law are strong recommendations. Provider authors SHOULD follow them across independent Material/Color combinations; a documented deviation is permitted when it remains semantically appropriate and accessible.
- N0metry retains shared UI interaction/state specifications (hover, pressed, focus-visible, disabled, selected, checked, expanded, invalid, busy/loading, as applicable). State context does not create new Surface role IDs and is not a provider category. Do not add an Interactivity provider or sound-effect/SFX category to N0metry.
- Each category layer has one JavaScript ECMAScript-module root supplied by the host. Roots and helper modules may live anywhere the host can load them; each root owns its explicit imports and composition. Do not invent a fixed provider directory, filename convention, Engine-side directory scan, or package/install procedure unless the owner asks for that separate work.
- JavaScript n0 constructors are typed authoring operations. Each provider root imports and composes its own modules and returns one complete category output. The Engine validates and combines category outputs into one complete, versioned JSON document. The Engine does not render, generate platform styling, or define a renderer adapter ABI. Arbitrary renderer code is never provider output.
- Material and Color V1 category APIs are specified in `src/content/docs/reference/material-color-api-v1.mdx` under D-127. Preserve the 21-token Color output shape (Light/Dark × Expressive/Restrained typed sRGB literals), the 25-key Material map, exact `{ fill, opacity }` records, the four closed paint kinds, and the symbolic Color reference model. Do not add a variant selector: global-versus-component selection remains open.
- The Compiled Generation JSON Envelope page and D-128 remain a proposal until the remaining asset ownership choice is resolved and the complete outer contract is formally accepted. The owner has confirmed the four top-level sections (`schema`, `selection`, `configuration`, `categories`), optional named-skin identity metadata (the full provider composition remains authoritative), renderer-relevant effective global configuration, and provenance covering each provider root plus declared dependency and producing Engine build/API identity. Exact nested dependency, configuration, version/build, and asset schemas remain open where documented. D-129's composition direction and D-130's two-domain configuration and provider package layout are owner-confirmed. The global file is `~/.local/share/n0metry/global.json`; provider overrides use `~/.local/share/n0metry/<owner.pkg_name>/<category>.json`. The global schema, package manifest, Engine management API, provider setting schemas/migrations, and nested merge semantics remain open. Do not implement against the proposals or convert them into accepted complete schemas merely because documentation CI passes. Keep PR #35 in draft while asset representation remains undecided.
- Exactly one category layer is active per provider category in a resolved skin.
- Provider categories: Geometry, Material, Color, Effects, Typography, Iconography, and Motion. Surface is not a provider category: it is the fixed, specification-owned semantic role vocabulary for UI regions. There is no Surface Provider and no Component Style Provider.
- The host loads/evaluates provider ESM modules inside its controlled provider trust/isolation boundary; the provider `compile(context)` entry is invoked only through the Engine. Rendering frameworks do not execute provider roots or helper modules.
- The engine owns canonical API namespaces, output variables, fields, types, units, and semantics. Providers set values and may perform private calculations; they do not redefine canonical output contracts.
- The compiled generation is one complete JSON document containing resolved data and asset references as defined by the eventual schema; it never contains executable JavaScript functions, closures, or provider source.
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

## JavaScript/provider rules

- The Engine is authored in TypeScript and distributed as one portable JavaScript ECMAScript-module bundle.
- Provider roots use JavaScript ECMAScript modules. Provider TypeScript is permitted only when transpiled to supported JavaScript before loading.
- Each category layer has one root module. The host supplies the root and resolves its imported module graph.
- A root owns its own imports, helpers, module composition, calculations, and complete category output.
- The Engine MUST NOT scan provider directories, infer modules, choose module order, or merge partial module contributions.
- The Engine supplies the canonical n0 API, validated configuration, and declared dependency outputs; it validates the complete root result.
- Provider roots default-export one descriptor with metadata and a synchronous `compile({ n0, settings, dependencies })` entry. Provider module initialization and imports must be deterministic and side-effect-free.
- The host loads provider ESM graphs before calling `createEngine().compile(request)`; the Engine compile API and provider compile entry are synchronous. The host owns background scheduling, module loading, persistence, and publication.
- Engine and provider modules target ECMAScript 2016 ESM for V1. Do not use dynamic imports or top-level await in provider roots.
- Provider module evaluation is executable code and belongs inside the host's provider trust/isolation boundary.
- The Engine combines active category outputs and publishes one complete, versioned JSON document.
- The Engine MUST NOT render or emit QSS, QML, CSS, HTML, shader code, or renderer-native objects. Renderers consume JSON and implement rendering themselves.
- The Engine must not depend on browser, Node.js, or Qt/QML-specific globals. Host integrations supply source loading, scheduling, and persistence.
- Provider loading/evaluation and compile execution are untrusted code. The host isolation boundary must cover static imports and module top-level code as well as the Engine-invoked entry. Do not claim a restricted API is a complete sandbox; keep isolation and resource-limit decisions explicit.
- Failure logs should explain where a provider failed, what/why it failed, and how its author can fix it.
- Do not freeze signatures or output schemas for categories other than Material/Color until a further owner-approved contract records them. D-127 now owns the Material/Color constructor, category payload, validation, and JSON representation; it does not freeze the whole-generation JSON document or rendering implementation.
- Do not freeze exact root exports, remaining category JSON fields, runtime baseline, or diagnostic schema unless an owner-approved decision records them.

## Contribution workflow

- Check N0METRY-MASTER-PLAN.md and ROADMAP.md before selecting work.
- **Default to substantial, coherent work batches.** When the owner gives a goal or broader task, inspect all related requirements and dependencies, collect the necessary decisions together, and complete the full coherent scope in one working branch/PR. Do not turn the task into a sequence of micro-PRs, tiny commits, one-checklist-item checkpoints, or repeated approval requests.
- **Ask consolidated questions once.** Before implementation, identify all genuinely blocking ambiguities across the requested scope and ask them together in one message. Do not ask one question per message or pause after each small step. Do not ask about details already supplied by the owner. Use clearly labelled, non-binding defaults only for non-blocking details; never silently decide a canonical contract.
- Work across every affected specification, decision record, roadmap, project-state, master-plan, and agent-guidance file in the same coherent change. Keep the documents synchronized rather than fixing only the file directly mentioned.
- Use one-item-at-a-time execution only when the owner explicitly requests that workflow for the current task.
- **Never commit directly to `main` or another default/protected branch by default.** Every task MUST start or continue on a dedicated working branch and be delivered through a pull request.
- Direct changes to `main` are permitted only when the project owner explicitly instructs the agent to work directly on `main` for that specific task. A general request to fix, implement, or continue work is NOT permission to bypass the branch-and-PR workflow.
- Before creating a branch, fetch the latest base-branch head and branch from that exact commit. Never assume a previous head is current.
- Keep working on the current PR/branch when the owner asks to continue there. Do not create a replacement PR unnecessarily.
- **Automatic CI merge is the default owner-authorized policy:** once the latest PR head has all required CI/status checks successful, is mergeable, and has any repository-required approvals, the contributor MUST merge it immediately without asking the owner for another confirmation.
- If the PR is still a draft when its checks pass, mark it ready for review and merge it; draft status alone is not a reason to wait.
- Prefer squash merge for routine implementation/documentation PRs unless the repository's policy or the owner specifies another method.
- Do not merge while checks are pending or failing, when the PR has conflicts / is not mergeable, or when an explicit owner instruction says to keep it open, draft, or unmerged. Fix failing checks before considering merge.
- A successful CI run authorizes the merge; do not leave a passing, mergeable PR waiting for a separate "merge?" prompt.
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
