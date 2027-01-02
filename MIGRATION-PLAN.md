# N0metry Desktop/QML Architecture Migration Plan

> **Status:** Owner-directed architecture rewrite plan; M01–M15 are complete and checkpointed. M16 is active on the existing Migration branch/PR.
> **Owner direction date:** 2026-12-26
> **Execution branch:** `Migration`
> **Target:** Linux desktop, Qt Quick, QML, and Quickshell integration.
> **This document is the controlling migration and handover instruction.** During this migration it overrides conflicting legacy architecture statements in older documents. It does not silently erase reusable design-law mathematics or unrelated project history.

---

## 0. Start here: authority and current checkpoint

This plan governs the complete N0metry architecture migration from the previous TypeScript/JavaScript/JSON provider-and-renderer model to a QML-native desktop UI system.

**Current execution checkpoint**

| Field | Value |
|---|---|
| Migration status | In progress; M01–M15 complete; M16 active |
| Active step | **M16 — Integrate Quickshell and an independent Qt Quick application** |
| Last completed step | **M15 — Implement the canonical Components, Layouts and Primitives modules** |
| Current blocker | No unresolved owner decision is currently known to block M16. The Effects category remains intentionally unavailable because no approved Effects Design Law exists; do not invent effect algorithms or presets. M10-OD-07 remains a separate provisional Geometry numerical-conformance gap; multi-instance and physical GPU/window-system performance remain M17 hardening. |
| Working branch | `Migration` |
| Working PR | [PR #37 — QML-native architecture migration](https://github.com/n0ctanedev/n0metry-ui/pull/37); keep draft throughout execution |
| Step policy | Exactly one numbered step at a time; checkpoint commit required before the next step |
| M01 audit source | Migration at 361cad7d5ef64e3c8783c67c2c6c41e44d324b70 (tree f558b5b66d2facf2ebb1f9a9a08aa14a4c3f0618) |
| M01 deliverable | MIGRATION-SUPERSESSION-MAP.md — 49-file disposition matrix, branch/PR inventory, retained laws, conflicts and link findings |

The initial migration PR establishes this plan and its execution rules. It is intentionally not an implementation PR and MUST NOT be merged while migration steps remain. Continue on the existing `Migration` branch and PR; do not create a replacement branch or parallel migration PR.

### 0.1 Document precedence during migration

Use this order when statements conflict:

1. The latest explicit owner instruction in the current conversation.
2. This `MIGRATION-PLAN.md` for migration scope, sequencing, checkpoint workflow, and target architecture.
3. The latest owner-approved decision that remains compatible with this migration.
4. The updated `DECISIONS.md`, `AGENTS.md`, `PROJECT-STATE.md`, and `ROADMAP.md`.
5. Existing public design-law pages, after checking whether each law is mathematical/design authority or a retired implementation contract.
6. Older architecture pages and historical handover notes.

Do not let a legacy document silently pull the project back to JavaScript provider roots, a portable JavaScript Engine, serialized category JSON, or a web renderer.

### 0.2 What this PR is and is not

This PR:

- Establishes the complete migration plan.
- Establishes a strict sequential execution and checkpoint process for the next agent.
- Identifies the architectural decisions that must be translated, replaced, retained, or revisited.
- Updates top-level contributor instructions and project-state pointers so the handover agent starts in the correct place.

This PR does **not**:

- Implement the QML runtime or any provider.
- Delete old documents or historical design work.
- Port existing JavaScript color calculations yet.
- Finalize every QML type signature, module URI, minimum Qt release, package manifest, or C++ bridge detail.
- Merge or close other open pull requests.

---

# Part I — Owner-directed architecture

## 1. Product and platform boundary

### 1.1 N0metry itself is Linux/QML-dependent

N0metry V1 is a **Linux desktop UI framework and ecosystem built primarily with Qt Quick and QML**.

The supported implementation target is:

- Linux desktop.
- Qt 6 / Qt Quick / QML.
- Quickshell as an integration target for desktop-shell components.
- Native Linux/Qt integration where required.

There is no Web renderer target, browser runtime, CSS renderer, or cross-platform UI-runtime requirement in this migration. Do not design compatibility layers for the web or preserve runtime abstraction solely to make web possible.

The exact minimum supported Qt, Qt Quick, Quickshell, compiler, and distribution versions MUST be established in the platform-baseline step from current compatibility evidence. Do not guess a minimum version.

### 1.2 Keep the design laws mathematically independent

The implementation and the laws are separate concerns:

- **N0metry System / Runtime:** Linux- and Qt/QML-dependent.
- **N0metry public UI API:** QML module and component contracts.
- **Design Laws:** mathematical, visual, semantic, and behavioral rules that do not depend on QML syntax.
- **N0ir:** the built-in/default provider skin. Its palette-generation, geometry, proportions, contrast and other visual calculations remain mathematical design work, not rules that only make sense in Qt.

A mathematical law MAY be implemented in QML, but its meaning MUST remain defined independently of QML wherever that is meaningful. QML implementation details belong in runtime/provider specifications, not in the mathematical definition itself.

Do not describe the complete N0metry runtime as platform-independent. Do not make the design laws Qt-specific merely because their first implementation is QML.

### 1.3 QML-first does not mean that the operating-system host must be QML-only

Provider implementations and the visible component system MUST be QML-first. Providers MUST supply real QML types, QML components, or QML objects rather than JavaScript functions returning generic data records.

A small native Qt/C++ host layer MAY be used for operations that genuinely belong at the host/system boundary, such as:

- Creating and configuring `QQmlEngine` instances.
- Adding trusted QML import paths and loading installed modules.
- Reading/writing configuration files and watching for changes.
- Coordinating shared configuration across separate application engines.
- Linux desktop integration that QML does not expose appropriately.

Native C++ MUST NOT become a second UI implementation or the default location for provider visual logic. A provider's visual/component implementation remains QML. A native helper for a specific operation requires a demonstrated QML limitation, a clear boundary, tests, and documentation.

QML property bindings and inline QML functions may use the JavaScript expression syntax built into QML. That does **not** authorize standalone JavaScript provider modules, ESM provider roots, or a separate JavaScript Engine. Prefer declarative QML properties, bindings, signals, states, and animations.

---

## 2. Core architecture

The intended dependency direction is:

```mermaid
flowchart TD
    APP["Applications and desktop shell"]
    PUBLIC["N0metry public QML modules"]
    FACADE["Stable canonical component facades"]
    RUNTIME["N0metry QML runtime"]
    PROVIDERS["Selected provider QML modules"]
    CONFIG["Global configuration + provider settings"]
    QT["Qt Quick / QML engine"]
    LINUX["Linux desktop integration"]

    APP --> PUBLIC
    PUBLIC --> FACADE
    FACADE --> RUNTIME
    RUNTIME --> PROVIDERS
    CONFIG --> RUNTIME
    RUNTIME --> QT
    QT --> LINUX
```

The core rule is:

**Applications consume canonical N0metry APIs. N0metry resolves and wires the selected provider implementations internally.**

An application MUST NOT need to import N0ir or another provider directly, know which provider supplies a visual component, or reproduce provider selection logic.

The public facade and the selected provider implementation are different layers:

- The **public facade** owns stable names, public properties, documented signals, accessibility-facing behavior, and compatibility.
- The **provider** supplies the actual QML implementation for the relevant visual/category contract.
- The **runtime** selects, loads, validates at the available QML/module boundary, and exposes the active provider implementation to the facade.
- The **renderer** is Qt Quick itself. There is no separate renderer adapter contract or JSON-renderer handoff.

The final architecture MUST avoid a giant global component that owns all provider behavior. Reusable components and provider categories remain modular.

---

## 3. Public N0metry namespace hierarchy

N0metry MUST expose a hierarchical public QML API. The namespace hierarchy is organized around what application developers consume, not a one-to-one mirror of the eight provider categories.

The following is the initial proposed public module map. The dedicated namespace/API step MUST verify actual Qt QML module/import mechanics and finalize the exact URIs and exported names before implementation depends on them.

| Proposed QML module URI | Responsibility | Example exported types/API |
|---|---|---|
| `N0metry.Components` | Semantic interactive and content components | `Button`, `TextField`, `Checkbox`, `Switch`, `Slider`, `Dialog`, `Tooltip`, `Menu` |
| `N0metry.Layouts` | Reusable layout/composition components | `Row`, `Column`, `Grid`, `Stack`, `Flow`, `ScrollArea` |
| `N0metry.Primitives` | Low-level reusable visual primitives | `Surface`, `Divider`, `FocusIndicator`, `IconFrame`, `TextBlock` |
| `N0metry.Geometry` | Public geometry components/types where direct geometry use is appropriate | `Shape`, `Border`, `Path`, canonical geometry utilities/types |
| `N0metry.Theme` | Resolved theme context and read-only tokens | Appearance, palette, typography, dimensions, density, theme settings |
| `N0metry.Icons` | Public icon component and semantic icon identifiers | `Icon`, icon names and sizing |
| `N0metry.Effects` | Reusable effect components where direct use is appropriate | Shadow, glow, blur/effect containers |
| `N0metry.Motion` | Public motion presets/behaviors where direct use is appropriate | Motion preferences, transition/behavior types |
| `N0metry.Runtime` | Public read-only runtime status and supported control surface | Active skin, readiness, diagnostics/status surfaces |

This is a **module hierarchy**, not a promise that QML supports arbitrary JavaScript-style nested properties. QML clients import the required module URI with an alias and use the types exported by that module.

Illustrative usage:

```qml
import N0metry.Components as Components
import N0metry.Layouts as Layouts
import N0metry.Theme as Theme

Components.Button {
    text: "Launch"
}

Layouts.Row {
    spacing: Theme.Dimensions.controlGap
}
```

QML type names MUST follow normal QML type naming conventions (normally PascalCase). Module identifiers are case-sensitive. The final module URIs, alias style, singleton registration, versioning, type exports, and package boundaries MUST be proven in a minimal Qt project before the public API is frozen.

### 3.1 Public/private boundary

- Applications import canonical `N0metry.*` modules only.
- Provider-specific implementation modules live behind the runtime boundary.
- Provider modules MUST NOT redefine or shadow canonical public type names.
- Public component properties MUST NOT expose provider-private implementation types unless explicitly included in a stable public contract.
- Provider selection MUST NOT require a different import line or source-level application change.
- Do not expose `N0metry.Providers.N0ir.*` as the normal application API.
- An explicitly documented provider-author/developer API MAY exist separately from the consumer API, but must not become an application dependency.

### 3.2 Stable facades

The public component type remains stable while the active provider can change. A public facade may delegate its implementation to a selected provider component through an appropriate QML composition mechanism.

The implementation MUST NOT attempt to mutate QML type registration after consumers have imported the public module. Do not use global Qt Quick style selection as the runtime skin switch. The stable N0metry facade owns provider delegation.

The facade/provider contract MUST preserve:

- Stable public properties and sensible defaults.
- Stable signals and documented state semantics.
- Content/child handling and sizing behavior.
- Keyboard, pointer, focus, accessibility and disabled behavior.
- Provider-specific visuals without changing application-facing API.
- Graceful diagnostics or fallback when a provider implementation is unavailable or incompatible.

---

## 4. Provider architecture: real QML objects

The provider model contains **eight** conceptual categories:

1. Geometry
2. Material
3. Color
4. Effects
5. Typography
6. Iconography
7. Motion
8. SFX

Their implementation model changes completely.

A provider is a QML module/package that exposes actual QML-defined types, objects, and/or `Component` values through a declared provider entry object. It is not a JavaScript ESM root that executes a `compile()` function and returns serialized output.

A provider entry object/module may conceptually expose:

- Its identity and compatibility metadata.
- Its provider category.
- Its declared dependencies.
- Its provider settings interface/defaults.
- QML component/type references that fulfil the category contract.
- Any supported QML-native resources/assets needed by those components.

The exact QML provider entry object/type, registration, manifest metadata, component property schema, and dynamic-load approach are open implementation contracts for the provider/runtime design steps. Do not freeze an arbitrary `Provider.qml` property schema before a runnable module experiment demonstrates it.

### 4.1 Provider output means instantiated QML implementations

Examples of category output:

| Provider category | QML-native contribution |
|---|---|
| Geometry | Actual responsive shape/border/region QML components or component types |
| Material | Actual QML visual/paint components and properties that render a Geometry-defined region |
| Color | QML-accessible palette/theme objects and the provider's mathematical palette calculation |
| Effects | Effect QML components and parameters supported by the chosen Qt runtime |
| Typography | QML objects/components exposing text roles, font choices and text styling |
| Iconography | QML icon components, semantic icon mapping and assets |
| Motion | QML animations, Behaviors, Transitions and reduced-motion-aware presets |
| SFX | QML-native sound-event mapping, sound-bank assets, playback objects and provider settings |

Not every provider must return a visual `Item`. Color and other non-visual categories may expose `QtObject`/singleton-style APIs or QML component properties. The category contract defines the correct shape.

### 4.2 Provider composition remains modular

- One active provider implementation is selected for each canonical provider category in a resolved skin unless a future owner-approved design explicitly changes this rule.
- Providers MUST declare category dependencies.
- A provider MUST consume another provider through its documented public provider contract, not by reaching into private files or hidden state.
- Dependencies MUST remain acyclic.
- The runtime selects and wires modules; it does not interpret provider JavaScript or merge arbitrary provider JSON.
- A package/group MAY include one or more category providers; a skin is a composition of the selected category providers.
- Provider packages and active skin selection are distinct concepts. Selecting a skin must not mutate installed provider package contents.

### 4.3 QML module loading is a design task, not an assumed solved detail

The migration agent MUST validate:

- How trusted installed provider package roots are discovered from the host's package/manifest catalogue.
- How `metadata.json` is validated and the fixed `Provider.qml` root is loaded by installed file URL.
- How relative `qml/` and `data.d/qml/` directory imports resolve without a provider-specific module URI/plugin.
- How typed QML `Component` references from the active provider snapshot are supplied to stable public facades.
- How provider release/API versions and acyclic category dependencies are checked.
- How root, import, factory and object-creation errors are diagnosed.
- How a category provider can be replaced without re-registering an already-used public QML type.
- How candidate provider snapshots are validated/published atomically and how the last-known-good set is retained on failure.

Do not use filesystem scanning inside each Component. Provider discovery/activation happens at the host/runtime boundary and produces a stable per-engine provider snapshot for QML facades.

### 4.4 SFX provider and semantic sound feedback

SFX is a distinct eighth provider category. It is not part of visual Effects, does not define Motion, and does not own interaction semantics. It provides QML-native token-to-audio-file mapping objects behind the stable N0metry runtime boundary; the Engine's shared per-engine playback service owns actual playback.

The complete event catalogue, control-family coverage, typed variant selectors, and routing precedence are documented in [Public Component and Primitive API — Sound-feedback event contract](/foundations/component-api/). The framework/N0metry-owned Component implementation hardcodes the canonical event IDs and dispatch conditions required by N0metry's Component specification. Provider packages supply sound assets and map each exact event token to an audio-file path/variant; the Engine dispatcher and playback service perform playback. Providers never decide whether an interaction is semantically valid or rewrite the Component's event bindings.

**Ownership and event families**

- N0metry Design Laws and the Component specification define canonical semantics; each QML implementation backing the Component hardcodes the exact SFX event IDs, event triggers, and eligible variants it dispatches. These bindings are not runtime configuration.
- The catalogue contains **device-level events** for pointer hover/button down/up/cancel/single/double/multiple/context click/long-press/drag/scroll; keyboard key down/up/auto-repeat/shortcut/navigation/confirm/cancel; and supported gamepad button/navigation/confirm/cancel events. Key location (main/keypad) and tap-count variants are typed selectors.
- It contains **component-level events** for hover/focus enter/leave, press begin/end/cancel/hold/repeat, single/double/context click, accepted activation, toggle activate/deactivate, check/uncheck, select/deselect, value-change begin/step/commit/cancel, edit begin/commit/cancel/clear, expand/collapse, open/close, validation accept/reject, and disabled-attempt.
- Component-specific families cover Button (and future ToolButton only if added by reviewed API), CheckBox, RadioButton, Switch, Slider/value controls, TextField/TextArea, future approved ComboBox/chooser types, Menu/MenuItem, Dialog, Sidebar, FloatingPanel, ScrollRegion and draggable surfaces.
- Outcome events cover informational/success/warning/error feedback, user-visible asynchronous operation start/complete/fail/cancel, and notification arrival/dismissal.
- A physical input phase and its semantic control result are separate fixed event types by design. The Component implementation determines which eligible phases it dispatches. The provider's gesture-composition and playback policy may choose which received cues are audible, but MUST NOT change event identity, trigger phase, or Component semantics.
- A Menu uses menu-specific open/close events instead of also emitting generic FloatingPanel open/close cues. Single/double/multiple click recognition emits one terminal click classification per gesture; a single-click cue is deferred or replaced when a double/multiple sequence is recognized, so one gesture cannot produce both semantic click cues. A canceled press never becomes a successful click/activation. A release is not silently rewritten as cancellation. The runtime correlates low-level and semantic events internally and dispatches each phase once.

**Typed event context and variants**

Events may carry only bounded, typed variant selectors from the approved vocabulary: input source (pointer/keyboard/gamepad/accessibility/programmatic/unknown); pointer device (mouse/touchpad/touchscreen/stylus/airbrush/puck); pointer type (generic/finger/pen/eraser/cursor); pointer button (primary/secondary/middle/back/forward/barrel/eraser/none/other); keyboard kind (physical/on-screen/accessibility/remote); key class (printable/whitespace/modifier/navigation/editing/confirm/cancel/function/system/keypad/media/unknown); semantic key identity (Enter/Return/Space/Escape/Tab/Backspace/Delete/arrows/Home/End/Page/modifier/function/keypad/other); key location (main/keypad/unknown); tap count (1/2/3/4plus); auto-repeat; gamepad button class; gesture type; canonical control kind/role; typed state transition; and value direction.

Variant selectors are closed, validated, and extensible only through a reviewed schema evolution. A provider may match the same event differently by component family, input source/device, physical button/key class, gesture, or state transition. Variant context never carries arbitrary application strings or visual provider class names.

**Privacy and input scope**

- Keyboard events are considered only when a focused N0metry component handles/accepts the event; the SFX service is not a global keystroke listener or keylogger.
- Event context MUST NOT contain typed text, password content, clipboard data, arbitrary key text/code points, raw native scan codes, entered values, document names, URLs, pointer coordinates, or accessibility text.
- Printable typing can be coarsely classified as `keyClass=printable` without recording which character was typed.
- Programmatic/accessibility invocations remain distinguishable from physical input and are silent by default unless the user opts in.
- Hover, focus, raw key-down/up/repeat, pointer press/release, disabled-attempt, scroll-step, and other high-frequency cues are assigned to the Response channel. The Events preset excludes Response; All sounds includes it. Channel selection never disables Component event dispatch.

**Routing and fallback**

- Resolve the most specific event+variant mapping first: exact event/control/input-device/button-or-key/gesture/state; then event+control+input source/device; then event+control; then event+input source/device; then event default; then event-family default; finally silence.
- Missing, unsupported, or failed assets resolve to the next valid fallback or silence. Input processing never waits for asset loading.
- The provider may apply deterministic playback-side cue composition (for example, preferring one semantic cue over redundant physical-phase cues). This is provider/backend behavior, not a per-event-family user control, and it never suppresses or changes canonical Component event dispatch.
- Repeat, scroll-step, and burst-prone events support per-event cooldown, maximum rate, and coalescing. Event priority, maximum simultaneous voices, and overlap/restart/ignore behavior are provider playback settings.
- M07 defines one runtime/dispatcher/playback-service instance per `QQmlEngine`, shared by that engine's Components; shared desktop services distribute validated settings/configuration snapshots but do not share live QML QObjects across engines. M14 implements the full SFX token-to-file provider map and the Qt Multimedia playback backend.

**Provider assets, local overrides and playback controls**

- The installed SFX category package ships its default sound-effect files in its `data.d/` directory and declares mappings from canonical event IDs/typed variants to those files. Installed assets and mappings remain immutable.
- A user may override any canonical event ID with a compatible local SFX file. The selected event override takes precedence for that event without changing its dispatch or typed context; reset restores the provider mapping and fallback behavior.
- The event taxonomy assigns every canonical event to exactly one channel: **Events** (button/click/action/state/verification results), **Attentions** (notifications, alerts, Dialog/pop-up/Menu/FloatingPanel cues), or **Response** (keyboard typing, hover/focus, physical input phases and other cosmetic feedback). Providers cannot recategorize events.
- Presets are **All sounds** (all three channels), **Events** (Events + Attentions, excluding Response), and **None** (all playback disabled). Presets affect playback eligibility only and preserve channel gains and asset mappings.
- The only N0metry volume controls are three independent channel gains—Events, Attentions and Response. There are no per-event, per-family or per-variant gain controls or enable toggles. Desktop master output volume stays with the host desktop.
- Settings may preview a resolved provider/user mapping, validate a selected local file, reset one event mapping or reset all SFX overrides to the provider defaults. User file references and channel gains live in the provider's user-owned SFX settings; they never mutate installed package data.
- Cooldown/rate limiting, repeat coalescing, event priority, maximum simultaneous voices and overlap/restart/ignore behavior remain provider/backend playback policies, not a detailed user-facing per-event settings matrix.

Every event's fixed channel assignment is specified with the SFX taxonomy in [Public Component and Primitive API — channel assignments](src/content/docs/foundations/component-api/). These controls customize only the audio response to already-dispatched canonical events. They MUST NOT change event IDs, Component triggers, event-channel assignments, or semantic meaning.

**QML/audio implementation boundary**

- Providers expose real QML objects/types/Components, not JavaScript callbacks or JSON sound descriptions.
- Qt 6.12 `QtMultimedia.SoundEffect` is the researched low-latency candidate for short feedback sounds. It supports source, loops, muted, playing/status, and volume and is intended for uncompressed audio (typically WAV). Its documentation recommends mono/stereo and 48 kHz where possible. The provider MUST validate imported replacement audio against the actually selected backend.
- Do not promise pitch or playback-rate shifting unless a selected backend explicitly supports it. Qt Multimedia is a feature dependency of SFX, not an unconditional dependency of every N0metry application.
- Preload/prepare commonly used cues so input handling never performs blocking file I/O or waits for audio decode/load.

Sound playback is non-blocking and best-effort. Missing providers/assets, muted preferences, unavailable audio output, unsupported formats, or backend errors never cancel interactions or remove visual/accessibility feedback. Sound MUST NOT be the only channel for state or outcome. No new `N0metry.Audio` public module is introduced; applications consume canonical Components and the runtime dispatches to the selected SFX provider.

### 4.5 Canonical Component-owned role and SFX bindings

Every public semantic Component has an immutable internal binding manifest in its conforming QML implementation (which MAY be supplied through an active provider/package), or in immutable implementation data generated from the reviewed N0metry specification. The manifest fixes:

- Every internal visual region's exact canonical `n0.surface.*` role.
- Every SFX event ID the Component emits, the exact semantic/interaction phase that triggers it, and its allowed typed context variants.
- The Component-family identity used for variant matching and diagnostics.

The binding manifest is not a public property, attached property, mutable QML object, runtime mapping file, provider setting, skin setting, or entry in `global.json`. Applications may set documented Component properties and connect action handlers, but cannot assign Surface/SFX identifiers or replace dispatch conditions. No active provider/package implementation, visual category provider, skin, runtime override, or host configuration may rewrite the binding manifest. When a provider/package supplies the public Component implementation, that implementation must hardcode the normative bindings.

The ownership split is strict: the provider-supplied QML Component implements the canonical Surface and SFX IDs required by N0metry's semantic specification; Geometry/Material/Color/Effects resolve the visual result for those Surface IDs; SFX resolves audio output for the dispatched event IDs; the runtime coordinates providers without changing either binding. A provider may customize presentation for a canonical role/event, but may not silently substitute a different role/event, add or suppress a required semantic dispatch, or change its trigger.

The developer-facing model is composition of imported Components plus documented behavior/content, action handlers, enabled/visible/checked/value state, dimensions, accessibility labels, and layout constraints. A Button internally supplies its primary Surface role and press/release/click/activation/toggle event bindings; the application does not pass those identifiers. If different canonical semantics are needed, they require a separately specified Component type or a reviewed specification/API revision, not a runtime override.

The initial proposal explicitly binds Button's primary action region to `n0.surface.interactive.primary` and its visible focus indicator to `n0.surface.frame.focus`. D-135's Dialog, Sidebar, FloatingPanel and Menu role assignments remain fixed. The complete binding inventory for every V1 Component is recorded in Section 3.5.1 of `component-api.mdx` and was verified as part of M05 closure; future gaps remain specification work, not permission to inject mappings at runtime.

## 5. Runtime and engine replacement

The portable TypeScript Engine, synchronous JavaScript provider compile path, and complete JSON category-generation pipeline are retired as the target architecture.

The replacement is a **N0metry QML Runtime** that lives at the Qt/QML boundary.

Its responsibilities are:

- Initialize/configure each application's QML engine integration.
- Resolve the selected skin and active provider package/category mapping.
- Load and validate the trusted active provider QML modules.
- Expose stable N0metry facade components and read-only runtime/theme context.
- Resolve the two configuration domains described later in this plan.
- Coordinate refresh when provider selection or relevant configuration changes.
- Preserve a usable active configuration if a new provider/configuration fails to load.
- Provide actionable diagnostics identifying the provider/module/type/property and failure cause.
- Integrate with Linux desktop facilities where appropriate.

The runtime MUST NOT recreate a JavaScript-to-JSON compiler merely under a different name. It MUST NOT produce one generic JSON document that QML must interpret to construct every visual component.

QML Components and QML objects are the implementation surface.

### 5.1 Runtime per QML engine

A QML singleton is scoped to a QML engine, not automatically shared globally across all applications. Therefore:

- `N0metry.Theme` and `N0metry.Runtime` APIs may expose per-engine singleton context.
- The authoritative user/system configuration source MUST be shared across separate applications.
- The runtime design MUST explain how each QML engine observes configuration changes and provider/skin changes.
- Do not assume one singleton object is shared across the shell and every app.
- A native shared service, file-backed state with reliable change notification, or another Linux mechanism may be evaluated. Do not add a daemon or IPC protocol without proving it is needed.

### 5.2 Component updates and atomicity

Provider/configuration replacement MUST avoid exposing a partially updated component set.

The runtime should prepare and validate a candidate provider composition, then activate it coherently. When loading or validation fails, keep the last-known-good active composition where technically possible and report an actionable diagnostic.

This preserves the intent of the earlier atomic-publication law without retaining the old JSON-generation implementation.

### 5.3 QML style selection

Do not depend on changing Qt Quick Controls' global style as a way to hot-switch N0metry skins. The N0metry runtime owns provider selection through its own public facades and implementation delegation.

Qt Quick Templates may be used selectively to obtain reusable control behavior while QML/provider components supply the visual implementation. The migration agent MUST verify the exact Qt version's template API and choose a stable strategy; do not make experimental Qt Labs modules a required foundation.

---

## 6. Configuration architecture

Keep the two configuration domains separate. Do not restore the older, single precedence chain that treated all configuration as provider defaults followed by `/etc` and `~/.config`.

### 6.1 Global N0metry configuration

The global configuration controls N0metry-wide user preferences and policy, such as:

- Light/Dark appearance.
- Contrast/accessibility mode.
- Global seed or palette inputs where applicable.
- Global UI scale.
- Density.
- Other genuinely global design-system preferences.

The current owner-directed storage path is:

`~/.local/share/n0metry/global.json`

This is a user-scope N0metry configuration file, not an app-specific configuration. Its exact schema, validation, migration, and optional system-administration policy are to be finalized in the configuration step.

Applications MUST NOT each maintain an independent N0metry appearance configuration. They consume the same global configuration source.

### 6.2 Provider-level settings

Provider-level settings are defined by each installed provider/category package and are distinct from global N0metry configuration.

The current owner-directed layout is:

- Installed provider defaults under `/usr/share/n0metry/providers/<owner>.<pkg_group_name>/<pkg>/defaults.json`.
- User overrides under `~/.local/share/n0metry/<owner>.<pkg_group_name>/<pkg>.json`.

The exact package identifier, category directory, metadata, settings schema, merge semantics, and migration rules must be finalized during the provider/configuration steps.

Rules:

- Provider defaults are package-owned and MUST NOT be modified by the settings application.
- User overrides are user-owned and must survive provider package upgrades where schema compatibility permits.
- Settings are retained for installed providers whether currently active or inactive.
- The same installed provider uses its saved category settings wherever selected, unless a separately approved per-skin override contract is introduced.
- Provider settings MUST NOT override N0metry-owned global policy or rename canonical public properties/tokens.
- There is no application-specific N0metry configuration.

These are two domains, not one defaults → system → user merge chain.

### 6.3 Configuration manager responsibilities

The configuration manager MUST:

- Validate global values and provider settings against their respective schemas.
- Keep global and provider-level settings separate.
- Apply defaults/overrides only within the correct domain.
- Migrate user settings when a provider/schema version changes.
- Avoid writing into package-owned provider files.
- Notify active QML engines when effective values change.
- Expose typed, read-only values to normal components.
- Keep diagnostics actionable and retain the last valid configuration when an update is invalid.

Exact JSON schema and native implementation are step deliverables.

---

## 7. Geometry: QML components backed by mathematical laws

Geometry is the first provider implementation and the required architecture proof-of-concept.

### 7.1 Runtime shape model

A Geometry provider supplies actual QML shape components. A public component instance supplies runtime dimensions through ordinary QML layout properties.

Illustrative application usage:

```qml
import N0metry.Geometry as Geometry

Geometry.Shape {
    width: parent.width
    height: 48

    cornerRadius: 14
    borderWidth: 1.5
}
```

A semantic component may use the same shape internally without requiring the application to import Geometry directly.

The shape/profile must resolve properties using the agreed source hierarchy:

1. Explicit instance override.
2. Applicable canonical component/semantic-role override.
3. User-configured value for the selected provider.
4. Global/system values that are explicitly allowed to affect that geometry property.
5. Provider defaults.
6. Canonical fallback only where the specification defines one.

Explicit zero is a real value and MUST NOT be treated as "unset". Property inheritance/fallback must distinguish undefined/unset from zero, false, empty string, and other valid explicit values.

Width and height are per-instance QML layout properties, not provider settings.

### 7.2 Responsive shape construction

For standard N0metry shape profiles, use parametric QML geometry regeneration rather than bitmap scaling or naive non-uniform SVG scaling.

The target behavior:

- Width/height changes update the path.
- Corner radius/extent remains a dimensional value rather than being stretched with the full shape.
- Corner power and smoothing retain their mathematical meaning.
- Border width and stroke alignment remain well-defined.
- Straight segments adapt to the instance's dimensions.
- Slanted-edge proportions follow the relevant canonical profile.
- Oversized features are constrained using the approved proportional-constraint law.
- The geometry does not become self-intersecting or invalid at small dimensions.

Nine-slice-inspired protected/stretch regions MAY later support arbitrary provider paths, but are not required for the initial standard shape-profile implementation. Do not turn the whole system into a nine-slice engine.

### 7.3 Preserve approved geometry mathematics

The existing Geometry laws remain the mathematical source unless explicitly superseded by a later owner decision. In particular, retain and implement as applicable:

- 45-degree canonical chamfer/slanted edge law.
- Corner power \(t=P_c\), with the approved cut-to-round endpoints.
- Radius/extent as the single size parameter across the morph.
- Join-only smoothing.
- G2 continuity where feasible and at least G1 otherwise.
- True inward parallel offsets for inner geometry; do not restore the historical scalar inner-radius shortcut.
- Canonical contour/fill semantics where a custom path requires them.
- Proportional constraints and valid-small-size behavior.
- Geometry-owned border/region coverage and Material-owned appearance.

The exact mathematical laws may remain platform-independent. The first implementation is QML-native.

### 7.4 Qt Quick Shapes is a candidate, not a universal guarantee

Qt Quick Shapes and its QML path elements are the preferred initial investigation for provider-authored vector components. However, the agent MUST verify actual availability, limitations, backend behavior, shape-path mutation costs, and performance on the chosen supported Qt version.

Do not assume Qt Quick Shapes is a complete computational-geometry engine. Advanced parallel offsets, Boolean operations, self-intersection splitting/reconstruction, and arbitrary contour topology may require a different implementation strategy. The agent must identify the feasible pure-QML subset, document any gap against the mathematical laws, and stop for owner review when a required law cannot be implemented faithfully.

QML provider code remains QML. A native geometry helper is not authorized merely for convenience; it needs a demonstrated limitation and owner review before becoming a provider implementation dependency.

---

## 8. Remaining provider responsibilities

The eight provider domains remain distinct, but their contracts are QML object/component contracts rather than JSON schemas.

### Geometry
Actual QML geometry components and profiles: shape outlines, borders, regions, component-resolved sizing, corner/edge behavior, and mathematically valid inner geometry.

### Material
Actual QML visual/paint implementations for Geometry-defined regions: fill, opacity, gradients, surface treatments, and state appearance. Geometry and Material remain separate responsibilities. Color calculations do not move into Material.

### Color
QML-accessible palette/theme objects plus the N0ir mathematical palette generator. Preserve the current approved Color mathematics and semantic role intent unless separately revised. The current JavaScript implementation/tests must be audited and ported to QML-native provider code; do not silently change generated values or formulas during migration.

### Effects
Reusable QML effects/visual components and parameters. Distinguish Color/Neon mathematics from glow or other visual effects. Honor performance and reduced-capability constraints of the chosen Qt version.

### Typography
QML text-role objects/components, font families, sizes, weights, line metrics and hierarchy. Keep text-scale/accessibility behavior distinct from UI geometry scale.

### Iconography
QML icon components, semantic icon identifiers, provider assets and sizing/optical alignment rules.

### Motion
QML animations, Behaviors, Transitions, timing/easing presets, state transitions and reduced-motion behavior.

### SFX
QML-native event-to-audio mapping, provider-packaged `data.d/` sound assets, and low-latency playback objects. SFX consumes specification-owned semantic event IDs; it MUST NOT own control activation/toggle/selection semantics. Users may remap an event to a compatible local file; playback settings expose exactly three N0metry gains (Events, Attentions, Response) and All sounds/Events/None presets. There are no per-event/per-variant gains or enable toggles. Playback is best-effort, non-blocking, and supplementary to visual/accessibility feedback.

No category may redefine canonical component properties or another category's responsibilities. The QML provider contracts must be typed/documented and version-compatible.

---

## 9. Skin, package and provider lifecycle

The system continues to support installable provider packages and skin compositions, adapted to native QML modules.

The migration must specify:

- Provider package identity and ownership.
- Which category implementations each package contains.
- QML module URI and exported provider entry type.
- Provider/API compatibility versions.
- Category dependencies and compatibility rules.
- Package installation/uninstallation/update behavior.
- Trusted module/import paths.
- Active skin composition and provider selection.
- Validation before activation.
- Safe fallback/last-known-good behavior.
- How user provider settings survive updates.
- How an editable custom skin composition is saved without mutating installed package contents.

A skin is a selection/composition of category provider packages/implementations, not an application-specific stylesheet and not a provider itself.

Use the owner-directed package base path from the configuration context as the starting point, but do not assume an old `.mjs` directory layout survives. The category module folder must contain QML modules/resources and the final agreed package metadata.

Provider installation is a Linux/package-management concern. Do not attempt to make arbitrary downloaded QML import locations implicitly trusted.

---

## 10. Security and trust model

QML providers are executable code loaded into a QML engine. A restricted-looking provider object or a private QML namespace is not a sandbox.

The migration MUST document:

- Trusted provider source and install locations.
- Who can install/replace providers.
- Package integrity/signature expectations, if required.
- What filesystem, process, network, QObject and other host capabilities are visible to provider code.
- Whether provider code executes inside the consumer process and QML engine.
- Failure behavior when a module/type fails to load or initializes badly.
- How the runtime avoids unintentionally exposing privileged host objects.

Treat provider packages as trusted desktop software unless a real, tested process/runtime isolation boundary is built. Never claim arbitrary third-party QML is sandboxed.

---

## 11. Build system, tooling and test strategy

The implementation target is a modern Qt 6 QML module/build workflow. The migration agent should evaluate and use current Qt CMake integration (including `qt_add_qml_module` where appropriate), module versioning and generated QML metadata. Do not adopt an old handwritten module layout without a reason.

Expected toolchain candidates:

- CMake.
- Qt 6 Core / Qml / Quick and only the additional modules actually required.
- Qt Quick Shapes where verified.
- Quickshell for shell integration, not as a dependency of the general N0metry component API.
- `qmllint` in CI.
- `qmlformat` with a repository-owned consistent configuration.
- Qt Quick Test / Qt Test as appropriate for QML behavior.
- Screenshot/visual regression checks on a controlled Linux environment where feasible.

Every step must state which tools and supported versions were actually tested. A package existing in a developer's environment is not a compatibility guarantee.

### 11.1 Required quality gates

- All affected QML modules import and instantiate.
- No QML type/module registration conflicts.
- `qmllint` passes under the agreed warning policy.
- QML formatting is stable and repeatable.
- Runtime configuration/provider tests cover default, override, invalid, missing and update cases.
- Geometry tests cover exact corner endpoints, intermediate power, size changes, border offsets, small dimensions and invalid profiles.
- Color tests preserve exact approved N0ir palette outputs unless an explicit design-law decision changes them.
- Component interaction tests cover hover, press, focus-visible, disabled, checked/selected, loading and accessibility semantics where applicable.
- Multi-engine tests verify shared configuration behavior between a regular app and a Quickshell consumer.
- Performance tests cover frequent resize/animation, path update cost and representative low-powered desktop hardware.
- No old JavaScript Engine or JSON-renderer architecture is reintroduced as a hidden fallback.

---

# Part II — Strict sequential migration plan

## 12. Execution rules — mandatory for every agent

The agent MUST follow these rules throughout the migration. They override the repository's older default preference for large, multi-step implementation batches.

### 12.1 One numbered step at a time

1. Read this entire file before doing migration work.
2. Read `AGENTS.md`, `N0METRY-MASTER-PLAN.md`, `PROJECT-STATE.md`, `DECISIONS.md`, `ROADMAP.md`, and the relevant existing specifications.
3. Confirm the current branch is `Migration` and the existing migration PR is still the active PR.
4. Identify the first numbered step that is not marked complete. That is the **only** step the agent may work on.
5. Work only on that step's scope and deliverables.
6. Do not start, partially implement, pre-build, or silently bundle work from a later step.
7. Do not mark a step complete because its documentation was drafted; satisfy every acceptance criterion and verification requirement.
8. If a step needs additional owner decisions, record the exact blocker in the checkpoint, stop, and request the decision. Do not guess or jump ahead.

### 12.2 Mandatory checkpoint before advancing

At the end of each step, the agent MUST:

1. Run the verification required by that step.
2. Inspect the complete diff for accidental scope spillover and contradictions.
3. Update this file: change that step's checkbox to `[x]` only when all acceptance criteria pass.
4. Update the **Current execution checkpoint** at the top:
   - last completed step,
   - next step,
   - current blocker (or none),
   - concise result/verification.
5. Append one entry to the checkpoint log with the step ID, summary, changed paths, tests/tools and result.
6. Update `PROJECT-STATE.md` and `ROADMAP.md` if the current phase/status changed.
7. Commit the completed step and checkpoint update to the same `Migration` branch.
8. Verify that the branch head contains the checkpoint commit and that the PR reflects it.

**Only after the checkpoint commit is on the branch may the agent begin the next numbered step.**

A checkbox update left only in an uncommitted working tree is not a saved checkpoint. A chat summary without a repository commit is not a saved checkpoint.

### 12.3 Blocked and incomplete steps

- If any acceptance criterion fails, leave the step unchecked.
- Set the step status to **BLOCKED** or **IN PROGRESS**, explain exactly what remains, and commit the checkpoint/status update when appropriate.
- Do not mark a blocked step complete.
- Do not move to the next step while blocked.
- Do not silently lower acceptance criteria to make progress.
- If the scope is materially too large or a dependency is missing, stop and ask the owner to authorize a revised sequence. Do not split/reorder the step on your own.

### 12.4 Branch and PR rules

- Continue on branch `Migration` and its existing PR.
- Do not commit to `main`.
- Do not open a second migration PR for an individual step.
- Keep the migration PR in draft state and unmerged throughout execution.
- Do not enable auto-merge. This is an explicit exception to the repository's normal auto-merge-after-CI policy.
- Each completed step MUST have a durable commit/checkpoint on the migration branch.
- Keep commits coherent and identify the step in the commit subject (for example, `migration(M04): define public QML module hierarchy`).
- Preserve useful history; do not force-push or rewrite prior checkpoints without owner approval.
- A later agent MUST resume from the last committed checkpoint, not repeat completed steps from scratch.

### 12.5 Owner communication

- Give one concise report after each completed checkpoint: step ID, outcome, verification, commit, next step.
- Do not ask the owner to approve every routine subtask.
- Ask only when the step explicitly reaches an owner review gate, a required design decision is unresolved, a mathematical law cannot be implemented faithfully, or scope must change.
- Do not continue into a later step while waiting for a required owner decision.
- Never claim tests, builds, visual checks, or hardware measurements passed unless they were actually executed and inspected.

---

## 13. Ordered migration steps

All steps begin **NOT STARTED**. The order is intentional; dependencies MUST NOT be bypassed.

### M01 — Audit the existing architecture and create a supersession map

**Goal:** Understand the complete current repository and identify exactly what must be kept, rewritten, retired, or reviewed.

**Required work:**
- Read all root guidance/planning files and the complete architecture/provider/Engine/configuration/component/design-law documentation.
- Inspect the existing open architecture PRs and their branches before deciding what to carry forward.
- Specifically review the open draft legacy proposals:
  - PR #35: compiled-generation JSON envelope, skin/package composition and the two-domain configuration model.
  - PR #36: typed Geometry JavaScript/JSON provider API.
- Preserve relevant owner-approved configuration and package concepts from PR #35 where compatible with QML. Do not carry forward its JSON generation contract.
- Preserve the mathematical Geometry requirements proposed/approved in existing work. Do not carry forward the JavaScript constructor/JSON serialization implementation contract from PR #36.
- Identify current source code/tests such as the N0ir Color calculation library and its exact regression snapshots.
- Build a file-by-file table: keep, update, split, archive as historical, or supersede.
- Identify conflicts, duplicate decisions, stale examples and broken links.

**Acceptance criteria:**
- A complete supersession matrix exists.
- Every root instruction and major public architecture page has an assigned migration treatment.
- Every open PR/branch affecting the old architecture is listed with a recommended disposition and rationale; do not close/merge it without the required owner/PR policy.
- Reusable mathematics, token/role meanings, visual requirements and user-approved configuration requirements are distinguished from retired runtime serialization.
- No implementation changes are made in this step.

**Checkpoint:** update this step and record the supersession matrix before moving to M02.

- [x] M01 complete

### M02 — Freeze the supported Linux/Qt/QML platform baseline

**Goal:** Establish the actual supported desktop platform rather than designing around hypothetical hosts.

**Required work:**
- Research the currently supported Qt 6, Qt Quick, QML module and Quickshell versions available for the intended Linux environments.
- Select and document the minimum supported versions only after verifying module/API availability and packaging compatibility.
- Define supported desktop/session assumptions and what is a Quickshell-specific integration versus a general Qt Quick application.
- Choose the CMake/tooling baseline.
- Record any required modules and optional modules.
- Define a CI environment that can build and run the selected QML tests.

**Acceptance criteria:**
- A versioned support matrix exists with sources and tested package/tool versions.
- No web/browser support appears in the V1 target.
- A normal Qt Quick application can be distinguished from a Quickshell shell consumer.
- Any unresolved distribution/compositor gaps are explicit.
- No provider implementation is started.

- [x] M02 complete

### M03 — Reconcile platform-independent design laws and platform-dependent runtime

**Goal:** Remove the old false requirement that the complete system/runtime be platform-independent, while preserving the mathematical authority of the design laws.

**Required work:**
- Define the boundary between design laws, QML implementation contracts and Linux host/runtime contracts.
- Classify each existing requirement as mathematical/semantic, component/API, Qt/QML implementation, or Linux integration.
- Preserve N0ir's mathematical Color and Geometry laws where approved.
- Separate visual identity rules from renderer-specific implementation details.
- Explicitly remove web renderer/future-web assumptions and generic cross-platform renderer requirements.
- Define how future non-Qt reuse of pure mathematics may happen without making it a supported N0metry runtime.

**Acceptance criteria:**
- The architecture specification clearly states: N0metry Runtime is Linux/QML-dependent; mathematical Design Laws remain implementation-independent where meaningful.
- No design law is weakened merely because the implementation is QML.
- No QML API detail is presented as a universal mathematical law.
- Old conflicting statements are marked superseded rather than left active.

- [x] M03 complete

### M04 — Define and verify the hierarchical public QML namespace

**Goal:** Freeze the developer-facing module URI hierarchy before provider wiring depends on it.

**Approved baseline:** [Public QML Namespace](/foundations/qml-namespace/). The owner approved the nine-module URI hierarchy and responsibility boundaries as proposed on 2026-12-26. Decision D-133 records the exact list and exclusions.

**Required work:**
- [x] Evaluate the proposed modules: Components, Layouts, Primitives, Geometry, Theme, Icons, Effects, Motion and Runtime.
- [x] Define module responsibilities and prevent duplicate/ambiguous ownership.
- [x] Classify exported QML types, attached properties, enums, value objects, singletons and private utility types.
- [x] Define type naming, import aliases, module versions, deprecation/compatibility rules and public/private boundaries.
- [x] Build a minimal Qt proof that imports multiple `N0metry.*` modules using aliases.
- [x] Confirm that the hierarchy behaves as real QML module namespaces and not invented nested JavaScript objects.
- [x] Decide whether any module should be split or merged based on actual responsibility; owner approved the nine-module map without changes.

**Acceptance criteria:**
- [x] Public namespace table and examples are finalized as the owner-approved baseline.
- [x] Minimal QML module import/type registration proof builds.
- [x] Public type families have one canonical owning module; detailed product type inventory and exact signatures continue in M05.
- [x] Apps use canonical N0metry modules; provider modules remain private.
- [x] The module URI/versioning strategy is documented.

**Owner review outcome (2026-12-26):** The user replied “continue” directly to the explicit approve/revise question. This is recorded as approval of the nine-module hierarchy, exclusions, responsibility boundaries and QML module namespace baseline as written. The proof fixture remains test-only; no product type inventory or runtime implementation is claimed.

- [x] M04 complete

### M05 — Define canonical component and primitive contracts

**Goal:** Decide what application developers can rely on when instantiating N0metry components.

**Approved API baseline:** [Public Component and Primitive API](/foundations/component-api/), approved by the owner on 2026-12-27 (D-139). It defines the property-level public Component, Layout and Primitive contract. It is an approved specification baseline, not a shipped implementation or evidence that product QML types/providers exist.

**Required work:**
- [x] Inventory initial component families and primitive vs semantic component boundaries.
- [x] Specify public properties, signals, aliases/default-child behavior, defaults and implicit sizing.
- [x] Specify interaction/state behavior, keyboard handling, focus-visible, accessibility and reduced-motion integration boundaries.
- [x] Add owner-requested Dialog, Sidebar, FloatingPanel, Menu and MenuItem contracts plus their visual-only specialized surface primitives.
- [x] Define the detailed SFX event catalogue for pointer, keyboard, gamepad, component phases, toggles, selection, overlays, operations and feedback.
- [x] Define closed event-context variants, device/key/button/control roles, deterministic mapping fallback, and gesture-level event deduplication/composition.
- [x] Define privacy boundaries for keyboard/input events and no raw user-content or coordinate collection.
- [x] Define provider-owned SFX assets/mappings in the package `data.d/` directory, user remapping of any canonical event to a compatible local file, the fixed Events/Attentions/Response channel taxonomy, All sounds/Events/None presets, exactly three channel-level volume controls, and preview/validation/reset without per-event or per-variant volume controls.
- [x] Define immutable per-Component Surface-role and SFX-event bindings as internal QML implementation data; prohibit application/runtime/provider overrides of those bindings.
- [x] Define the requirement for an exhaustive role/event binding inventory for every V1 Component; record incomplete mappings as specification gaps, not runtime extension points.
- [x] Complete and verify the actual per-Component inventory: all thirteen V1 Components have every internal visual region's exact Surface role, each Component-owned SFX event ID and dispatch trigger/phase, eligible typed context selectors, and the fixed Events/Attentions/Response channel; host input, host outcome, and intentionally unused catalogue events are separately owned.
- [x] Define width/height, implicit sizing, attached layout constraints and responsive priority.
- [x] Define application-overridable versus immutable Component semantics and runtime/provider-controlled resolution.
- [x] Decide where Qt Quick Templates are useful and where N0metry uses QML-native composition.
- [x] Define public API compatibility and deprecation rules.
- [x] Keep provider implementations and product component code out of this step.
- [x] Obtain explicit owner review of the property-level public ABI proposal — approved by the owner on 2026-12-27 (D-139).

**Acceptance assessment:**
- [x] A component/API catalogue exists with property-level contracts for the initial V1 component inventory.
- [x] Public APIs do not expose provider-specific fields or style/backend selectors.
- [x] State/interaction meaning remains N0metry-owned and is not delegated to a visual provider.
- [x] Layout, sizing, keyboard, accessibility and focus behavior are accounted for; unresolved numeric/accessibility law details are explicitly deferred.
- [x] Specialized overlay surfaces are separated from semantic Component lifecycle/focus/dismissal behavior.
- [x] Surface-role and SFX-event identities/triggers/component-specific dispatch are hard-bound by each canonical QML Component; Geometry/Material/Color and SFX providers resolve presentation only.
- [x] The actual binding inventory covers every V1 Component with no missing role/event/channel assignments; host-level and deliberately unused catalogue events are explicitly identified and still have one fixed channel.
- [x] SFX playback presentation remains provider-owned and user-customizable through provider `data.d/` mappings, user local-file overrides per canonical event, three channel gains, and All sounds/Events/None presets; no per-event/per-variant gain or dispatch override exists.
- [x] The SFX catalogue distinguishes device phases from semantic control outcomes and offers deterministic fallback plus duplicate-suppression policies.
- [x] Event context is typed/closed and excludes typed content, password data, raw key text/scan codes, pointer coordinates and arbitrary application strings.
- [x] No provider implementations are ported.
- [x] Owner review accepts the proposed public type/property/signal contract as the M05 baseline (2026-12-27, D-139).

**Important scope decisions in the approved baseline:** the original control and layout sets remain unchanged. The Components inventory also includes Dialog, Sidebar, FloatingPanel, Menu and MenuItem; Primitives also include DialogSurface, SidebarSurface and FloatingPanelSurface. Specialized surfaces provide visual containers only; semantic Components own lifecycle, focus, dismissal, placement, navigation and accessibility. Every QML implementation of a canonical N0metry Component hardcodes its Surface-role and SFX-event bindings as required by N0metry's specification, whether framework-bundled or provider/package-supplied; applications and runtime/provider overrides cannot replace them. The SFX provider's package `data.d/` assets and event mappings establish defaults; user local-file overrides apply per canonical event. The three fixed volume channels are Events, Attentions and Response; All sounds enables all three, Events enables Events+Attentions but excludes Response, and None disables all playback. No per-event/per-variant volume controls are exposed. The test-only M04 type named Stack is not a product type and remains excluded. Tooltip, Menu submenus/type-ahead, advanced selection and window-level shell components remain deferred.

**Owner review outcome (2026-12-27, D-139):** The owner explicitly approved the revised M05 Component/Primitive API proposal as the baseline, including the overlay Components/primitives, immutable Component-owned Surface/SFX bindings, and D-138's provider `data.d/` assets, local-file event remapping, Events/Attentions/Response channels, three channel gains, and All sounds/Events/None presets. This approval clears the M05 owner-review gate; it does not waive the remaining technical acceptance work.

**M05 closure gate — PASSED:** The exhaustive thirteen-Component binding inventory in Section 3.5.1 of `component-api.mdx` was audited against every V1 Component contract, the closed 25-role Surface catalogue, the canonical SFX event catalogue and fixed channel table, and D-137/D-138. It records all internal Surface regions and their exact roles; all Component-owned event IDs, trigger/phase and typed context; and the single fixed channel per event. Fourteen canonical Surface roles are used by the V1 Components. Host-dispatched input and host/application outcomes are separately owned; V1-unbound catalogue relationships (including TextArea edit-commit, Slider value-cancel, and Docked Sidebar expand/collapse) are explicit and retain their canonical channel assignments. No runtime override, new role, event, provider category, or public module was introduced. The inventory checkpoint `9d285b7d678b4053c14fffacd27bc533b9dc3abe` is on PR #37; documentation run #372 and Qt 6.12.1 QML platform smoke run #103 passed on that exact commit. The generated documentation artifact was inspected. D-139 already clears the owner-review gate; do not request duplicate approval.

**Current checkpoint:** M06 is complete. The owner approved the flat `providers/<owner>.<pkg_group_name>/<pkg>/` package and fixed `Provider.qml` root (D-141), and the Component-owned immutable Surface/SFX manifest plus Engine-owned SFX dispatcher boundary (D-142). The installed-path Material proof now loads `Provider.qml` by file URL, imports flat `qml/` exports and a private `data.d/qml/` helper, and instantiates the implementation through a stable `N0metry.Components` test facade without a provider URI import. The QML workflow hid the source package during CTest and removed the build-tree shared support module; QML smoke #52364716810 passed with CTest 1/1 and the docs build #52364716803 passed on implementation head `b1f0e5b332b2c0c6f31c85adb4362c40207253c2`. The fixture is test-only; no production provider loader, Engine, or product Component has shipped. M07 is now active.

- [x] M05 complete

### M06 — Define the QML provider package and entry-object contract

**Goal:** Specify and verify how an installed category-provider package exposes actual QML implementations through the approved flat package layout and fixed `Provider.qml` root.

**Completed work:**
- [x] Define the `providers/<owner>.<pkg_group_name>/<pkg>/` package identity and install layout.
- [x] Load the fixed package-root `Provider.qml` by installed file URL; do not use a provider URI-derived module tree.
- [x] Expose an actual category implementation through a typed QML `Component` factory in the root entry.
- [x] Keep provider exports flat in `qml/`; keep private QML helpers and assets under `data.d/`.
- [x] Use relative QML directory imports for `qml/` and `data.d/qml/`, with directory-listing `qmldir` files and no provider module URI.
- [x] Test a stable N0metry facade instantiating the implementation from the installed package without a provider import in application-facing QML.
- [x] Define metadata identity/API/dependencies, settings discovery, assets and validation without repeated identity/dependency/default fields in `Provider.qml`.
- [x] Keep `metadata.json` as the sole identity/dependency source, `Provider.qml` as the implementation/factory root, and immutable `defaults.json` as the sole installed default-values source.
- [x] Keep shared provider-contract value types once in the framework-owned private `N0metryPrivate.ProviderSupport` module; the shared dependency type represents host-validated metadata rather than a duplicate provider declaration.
- [x] Define load-time validation and useful failure diagnostics.
- [x] Define QML-only package work and the minimum host assistance required.

**Acceptance criteria:**
- [x] A runnable installed-package proof loads the root `Provider.qml` from its staged installed path by file URL.
- [x] The proof resolves flat public exports and private `data.d/qml/` helpers.
- [x] A stable N0metry facade instantiates the real provider implementation without application code importing provider internals.
- [x] Metadata, API compatibility, dependencies, settings/default ownership and failure behavior are documented and tested.
- [x] The test passes after the provider source directory is hidden and the build-tree shared support module is removed.
- [x] No dynamic type registration mutation or provider URI-derived module tree is required.
- [x] The exact provider entry-object/component contract is recorded and testable.

**Owner review outcome (2026-12-29):** The owner approved D-141's flat package/root-file/directory-export contract and D-142's Component/Engine responsibility boundary, then instructed that they be finalized and implemented. The revised one-category installed-path proof passed Qt 6.12.1 QML platform smoke #52364716810 and documentation build #52364716803 on `b1f0e5b332b2c0c6f31c85adb4362c40207253c2`. The QML workflow completed configure/build, staged install, QML lint, hidden-source installed-only runtime testing, and CTest 1/1. The proof remains test infrastructure; it does not claim a production provider selector or product runtime.

- [x] M06 complete

### M07 — Design the QML runtime, facade delegation and activation lifecycle

**Goal:** Replace the JavaScript Engine/JSON generation model with the QML-native runtime lifecycle and define the private Component-to-Engine event dispatch path.

**Completed work:**
- [x] Specify per-`QQmlEngine` initialization, private runtime context, and engine-affine object lifetime.
- [x] Define trusted provider discovery, candidate category composition, and one-provider-per-category activation.
- [x] Define stable facade delegation to selected provider QML Components without public provider selection or type re-registration.
- [x] Define the N0metry-owned Surface-role resolver: each Component region supplies one canonical `n0.surface.*` role, and the resolver binds Geometry and Material implementations by the same role/export key, with Material consuming selected Color values where required.
- [x] Prove `Loader`/`sourceComponent` composition behind the same stable test facade while switching between two installed Material providers.
- [x] Define candidate load, validation, activation, failure diagnostics, and last-known-good behavior.
- [x] Verify rejected candidate composition does not replace the active provider snapshot or increment its generation.
- [x] Define Engine readiness/diagnostics and QML-engine recreation/destruction boundaries.
- [x] Separate per-engine provider/dispatcher/playback objects from shared Linux host configuration and settings services; live QML QObjects are not shared between engines.
- [x] Define one private Engine-owned SFX dispatcher called from the N0metry Component implementation; Components pass event tokens/context and never call providers or own audio-player objects.
- [x] Define each canonical `n0.sfx.*` token as one distinct event identity, including separate hover-enter and hover-leave tokens; define exact-token provider audio-file mappings and same-token user overrides.
- [x] Define canonical channel/preset/gain filtering, provider/user file resolution, shared per-engine playback service, and best-effort non-blocking failure behavior.
- [x] Keep host-owned pointer/keyboard/gamepad events distinct from Component-owned semantic events and prevent duplicate dispatch.
- [x] Add QML test fixtures for provider switching/last-known-good, same-role Geometry/Material factory resolution, Component-originated dispatch, exact token-to-file mapping, user remapping, presets, and unknown/missing event handling.

**Acceptance criteria:**
- [x] Runtime lifecycle diagram and state model exist.
- [x] A provider switches through runtime composition without changing application imports.
- [x] A rejected candidate does not publish a partial component/provider set.
- [x] No generic compiled JSON generation remains as the visual runtime's core.
- [x] Per-engine responsibilities are separated from shared desktop responsibilities.
- [x] A test fixture proves provider switching/last-known-good retention, same-role Geometry/Material factory pairing, and exact-token SFX file mapping/dispatch without adding a public provider or audio API.

**Verification (2026-12-29):** The current-head Qt 6.12.1 QML platform smoke workflow #52367798089 and documentation build #52367798147 both passed on `0e79012a4e4c9e2b29cb18a54789bdbecbb1b51c`. The QML job configured and built the test modules, staged both installed Material candidates, linted QML, removed the build-tree ProviderSupport module, hid both source package directories, and ran CTest 1/1 successfully. The SFX test invokes the private dispatcher through the test Component and uses a mock playback service; it does not claim actual audio output.

**Implementation boundary:** M07 completes the runtime/facade/dispatch architecture contract and its test-only proof. It does not ship a production Engine/provider selector, full 25-role Geometry/Material providers, SFX provider assets or Qt Multimedia backend. Those remain in the numbered implementation milestones M11–M15 (with real SFX playback in M14).

- [x] M07 complete

### M08 — Finalize global configuration and provider settings for QML

**Goal:** Finalize the two independent configuration domains and their QML/host integration contract without implementing the production host service ahead of M16.

**Completed work:**
- [x] Preserve and document the global file `~/.local/share/n0metry/global.json` and its N0metry-owned defaults/schema.
- [x] Preserve provider defaults at `/usr/share/n0metry/providers/<owner>.<pkg_group_name>/<pkg>/defaults.json`.
- [x] Finalize provider user overrides at `~/.local/share/n0metry/<owner>.<pkg_group_name>/<pkg>.json`, keyed by exact provider group identity and category package name/casing.
- [x] Define independent global/provider schemas, schema-version ownership, strict JSON types, constraints, partial override semantics, object merge and array/scalar replacement.
- [x] Keep global appearance inputs N0metry-owned: appearance mode and canonical Color seed/Chroma/Contrast/Neon values; providers receive read-only global values and cannot duplicate them in provider settings.
- [x] Define Provider.qml `settingsMetadata` as setting names/types/descriptions/constraints/apply behavior only; immutable installed values remain solely in `defaults.json`.
- [x] Define inactive-provider settings retention and defer package-removal/orphan cleanup to M09.
- [x] Define SFX Events/Attentions/Response channel enablement and exactly three normalized gains; derive All sounds/Events/None/Custom from channel enablement without storing duplicate preset state.
- [x] Define same-token SFX user local-file remaps, path validation, precedence, reset behavior and fallback to provider mapping/silence; installed provider assets/mappings remain immutable in `data.d/`.
- [x] Define strict validation, schema migration, corruption handling, last-valid retention and actionable diagnostics.
- [x] Define owner-only file/directory permissions, inter-process writer locks, atomic same-directory writes and no lost updates.
- [x] Define process-local publication, cross-process file-change observation and distinct engine-affine immutable QML snapshots; no shared QML QObjects or mandatory daemon.
- [x] Add a test-only cross-engine fixture: two independent `QQmlEngine` instances receive distinct adapters, observe the same valid global snapshot update, and retain the last-valid snapshot after an invalid update with an actionable diagnostic.

**Acceptance criteria:**
- [x] Both configuration domains and their independent precedence/ownership rules are documented.
- [x] A test-only QML proof verifies two independent engines observe consistent global values through distinct adapters.
- [x] Provider settings remain separate and scoped to installed provider/category identity.
- [x] Package-owned defaults are never overwritten; defaults and settings metadata remain single-source.
- [x] Invalid updates preserve the last-valid state and produce actionable diagnostics.
- [x] Production implementation boundaries are assigned to M14/M16/M17 without prematurely shipping a host service.

**Verification (2026-12-29):** The test-only cross-engine snapshot proof is included in `tests/qml-platform-smoke/tst_qml_platform.cpp` and `qml-tests/tst_configuration_snapshots.qml`. It validates independent engine adapters, synchronized global snapshot replacement and invalid-update rejection/diagnostics. A first run exposed a component-loading issue in the observer fixture; the fixture was corrected to use local resource URLs. Qt 6.12.1 QML platform smoke #52472991084 and documentation build #52472991112 both passed on final implementation head `315963a37c96411a26b3557b9d4d57b862301e36`. The QML workflow completed configure/build, staged provider installation, provider/public QML lint and source-hidden installed-path CTest successfully (1/1).

**Implementation boundary:** M08 is the settings/schema/host contract plus a test-only propagation proof. It does not ship a production persistence service, file watcher, Settings UI, provider manager, skin selection or audio backend. Production configuration host integration belongs to M16; SFX asset/backend implementation belongs to M14; hardening belongs to M17.

- [x] M08 complete

### M09 — Define skin packages, dependencies, trust and lifecycle

**Goal:** Specify how Linux desktop users install providers and select a skin composition safely.

**Completed contract work:**
- [x] Define the provider-group inventory manifest at `provider-group.json` without duplicating category-package metadata/defaults.
- [x] Preserve the M06 category package structure under `/usr/share/n0metry/providers/<owner>.<pkg_group_name>/<pkg>/`.
- [x] Define the separate system skin root and exact eight-category `skin.json` map.
- [x] Define category API-major compatibility, exact skin provider-version pins and acyclic category dependency resolution.
- [x] Define deconstruction, category replacement, custom composition saves and source-skin provenance under the user-owned N0metry data directory.
- [x] Define system trust roots, OS package-manager ownership, root-owned/non-writable path requirements, path/symlink validation and fixed Provider.qml loading.
- [x] Explicitly state that provider QML is trusted executable code and is not sandboxed.
- [x] Define candidate validation/activation, last-known-good behavior, package-manager rollback ownership, removal/unresolved-selection behavior and explicit-only orphan settings cleanup.
- [x] Define SFX exact-token package-relative data.d mappings, user override behavior, baseline WAV/PCM media profile, runtime MIME validation and silence fallback.
- [x] Reconcile the owner-confirmed D-129/D-130 provider-group/editable-composition direction with the eight-category QML system; do not adopt the superseded JavaScript/JSON provider runtime.

**Normative draft:** [Provider Packages, Skin Compositions and Lifecycle](src/content/docs/foundations/provider-packages-and-skin-lifecycle.mdx), recorded as proposed migration contract D-145. The draft intentionally leaves cryptographic package signing, per-user provider roots, a N0metry downloader/archive installer, per-skin provider-settings overrides and backend-independent compressed audio formats out of V1. The OS package manager owns package authentication and filesystem transactions; QML trust is not described as a sandbox.

**Acceptance criteria:**
- [x] Provider group, category package, skin pack and custom composition terminology and ownership are unambiguous.
- [x] Install paths, group/skin manifest shapes, Provider.qml entry locations and compatibility rules are defined.
- [x] A selectable skin resolves to exactly one compatible provider for each of the eight canonical categories.
- [x] Provider trust roots, executable-QML boundary and invalid-package failure behavior are documented.
- [x] The user can edit/save a composition without changing installed package contents.
- [x] Documentation build and route/link checks pass on the final M09 head.

**Verification (2026-12-29):** Documentation build #52474159471 passed on head `772f6736f8d5697f33acbc227a5f68f40ad98f25` and generated `foundations/provider-packages-and-skin-lifecycle/index.html`. The four internal foundation targets (M06 provider package, M07 runtime/dispatch, M08 configuration and Qt platform baseline) were fetched and verified to exist. The Qt 6.12.1 QML platform smoke #52474159553 also passed the complete configure/build/staged-install/lint/source-hidden CTest sequence. M09 is complete at the specification/verification level; it does not claim production package-manager/runtime implementation.

**Implementation boundary:** M09 defines manifests, trust and lifecycle. It does not ship a package manager, provider downloader, production provider catalogue, skin selector/editor, package signature system, QML sandbox or SFX playback backend. Production package discovery/activation is implemented in the assigned runtime milestones; SFX backend is M14 and hardening is M17.

- [x] M09 complete

### M10 — Reconcile every design law with the QML-native implementation

**Goal:** Retain the project's valuable mathematical/semantic work while removing incompatible implementation contracts.

**Working audit:** [M10 Design-Law / QML Reconciliation Matrix](M10-DESIGN-LAW-RECONCILIATION.md). It classifies all thirteen requested domains and cross-cutting provider/performance boundaries, records Qt 6.12 Geometry/Material/Effects constraints, and records the five owner outcomes in D-147 plus two downstream implementation/conformance gaps in [D-146](DECISIONS.md#d-146--m10-design-law-and-qt-quick-reconciliation-register). The Color/Material laws now use provider-computed `tint1`/`tint2` pairs; source corrections also align SFX, skin/settings ownership, N0ir provider identity, Geometry Frame/notch deferrals and the QML API boundary.

**Required work:**
- [x] Audit Geometry, Dimensions and Spacing, Color, Surface Roles, Material, Effects, Typography, Iconography, Motion, SFX, Components, Interaction and Accessibility; record each domain's retain/revise/supersede/defer disposition.
- [x] Keep mathematical laws independent from QML where meaningful.
- [x] Replace active provider-output JSON schemas with QML component/object contracts; retain M08 settings and M09 package/skin JSON only for their explicit persistence/manifest roles.
- [x] Replace renderer-owned visual implementation language with Qt Quick/QML implementation language where appropriate.
- [x] Retain canonical role/token meaning and map mandatory Geometry/Material role coverage to exact-key QML provider/runtime contracts.
- [x] Preserve the exact N0ir formulas/default values and regression snapshot; map the existing first/second outputs to Tint 1/Tint 2 without changing formulas or expected values.
- [x] Identify Qt fidelity gaps and record them in the matrix and D-146; record D-147 owner outcomes and keep the two downstream QML/Geometry conformance tasks separate from semantic decisions.
- [x] Reconcile Geometry Frame/notch deferrals; Frame remains deferred and notches remain withdrawn.

**Final-head verification (2026-12-29):** Documentation build [#52485640714](https://github.com/n0ctanedev/n0metry-ui/actions/runs/52485640714) and Qt 6.12.1 QML platform smoke [#52485640762](https://github.com/n0ctanedev/n0metry-ui/actions/runs/52485640762) both passed on candidate head `5a4b60c516e30d3380b7e9ac8b9870a10c758970`. The documentation workflow passed the Color regression tests, built the full Astro site and uploaded the Pages artifact. The QML workflow passed Qt 6.12.1 configure/build, staged provider installation, public/flat-provider QML lint and source-hidden installed-path testing. M10-OD-06/07 remain downstream implementation/conformance work.

**Acceptance criteria:**
- [x] A domain-by-domain compatibility matrix exists.
- [x] Every audited rule is retained, revised, superseded or deferred with rationale.
- [x] No stale JSON-only category payload or renderer-independent path serialization is presented as the new provider API.
- [x] No approved mathematical law is silently dropped.
- [x] Public design laws and runtime implementation specifications are separated.

- [x] Owner reviews and accepts or explicitly defers the five owner choices M10-OD-01 through M10-OD-05 in D-146/D-147; OD-06/07 remain downstream QML API and Geometry conformance work.
- [x] Documentation build and route/link checks pass on the updated M10 head.
- [x] Qt 6.12.1 QML platform smoke passes on the same updated M10 head.
- [x] M10 complete

### M11 — Establish the native QML build, module and CI foundation

**Goal:** Create the actual build/test foundation after the architecture contracts are accepted and the updated M10 documentation/QML verification gates pass.

**Required work:**
- Add the selected CMake/Qt module structure.
- Set up canonical N0metry public QML modules.
- Set up the flat provider package-root and directory-export loading test fixture.
- Configure public N0metry QML modules, provider file-root loading, directory imports and compatibility versioning.
- Add `qmllint` and `qmlformat` validation.
- Add Qt Quick Test/Qt Test as appropriate.
- Add a reproducible Linux CI build for the chosen Qt matrix.
- Keep the Astro documentation site workflow separate and working.
- Add no provider implementation beyond tiny contract fixtures required for tests.

**Acceptance criteria:**
- Clean checkout builds the minimal QML modules.
- Public module import test passes.
- Installed provider package root discovery/load/instantiation test passes.
- QML lint and formatting checks run in CI.
- Existing documentation CI/build remains healthy.
- Tested Qt version is recorded.

- [x] M11 complete

**M11 checkpoint (2026-12-29):** The root CMake project and `linux-qt-6.12` Ninja preset now build the nine approved public QML URI packages at version 1.0. The packages are plugin-only module shells with no placeholder product APIs. The old smoke-only Probe/Stack/Palette modules are isolated under `N0metry.Test.*`; the private Runtime test target no longer collides with public `N0metry.Runtime`. CI installs the public modules to a staging prefix, removes their build-tree copies, hides both provider source packages, removes the build-tree ProviderSupport module, and then imports all nine public modules and loads the staged flat provider packages through the existing test facade. `qmllint` runs on public/test modules and provider files. Qt 6.12.1 `qmlformat` parses all 20 repository QML files and enforces canonical formatting on the three minimal new fixture files; the carried-forward Probe facade remains parser-checked without unrelated style churn.

**Final-head verification:** QML platform workflow [#52534360189](https://github.com/n0ctanedev/n0metry-ui/actions/runs/52534360189) and documentation workflow [#52534360217](https://github.com/n0ctanedev/n0metry-ui/actions/runs/52534360217) both passed on `f8dcf2aeaac228bdc3f2642d99140d9f7b5788f3`. Root configure/build, staged installation, lint, formatting validation and source-hidden installed-path tests passed; CTest reported **1/1 passed, 0 failed**. The documentation site built and its artifact uploaded. This proves the M11 build/module/import foundation only; it does not claim production Components, a production provider selector, or the production Runtime have shipped.


### M12 — Implement the Geometry provider proof-of-concept

**Goal:** Prove the most demanding provider model with a real responsive QML component.

**Required work:**
- Implement one standard canonical shape profile as an actual provider QML component.
- Expose per-instance width/height, corner radius/extent, power, smoothing, border width and alignment as documented.
- Implement provider defaults and correct explicit override precedence.
- Implement dynamic shape regeneration and small-size proportional constraints.
- Validate corner endpoints and intermediate values against the mathematical law.
- Verify inner border geometry uses the approved offset model where supported.
- Benchmark static, frequent resize and animated property changes.
- Compare the chosen QML path API against the design-law requirements and document the remaining gap.

**Acceptance criteria:**
- The public facade instantiates the Geometry provider component.
- Resizing changes the shape without provider recompilation or application knowledge of the active provider.
- Provider-owned settings preserve explicit zero values and reject invalid values; applications cannot override provider style parameters.
- Mathematical geometry tests pass.
- No visible self-intersection, tangent kink or distorted corner in supported profiles.
- Performance is measured on the hardware/software class documented by the platform baseline; results and unsupported physical GPU/window-system claims are recorded explicitly.
- Any advanced geometry law not yet supported is clearly listed; do not claim complete conformance prematurely.

**M12 owner-direction gate satisfied:** the corrected public Geometry API and provider-owned settings contract are implemented and CI-verified. M10-OD-07 remains open and must not be silently frozen.

- [x] M12 complete

**M12 corrected implementation (checkpoint 2026-12-30):** One symmetric four-corner rectangle profile is implemented as the installed `providers/n0ctanedev.n0ir/Geometry/` QML package. Under D-148 the app-facing facade is corrected to expose only universal Qt Quick Item sizing/layout inputs and read-only computed outputs. Shape parameters, named profiles and the complete mapping from canonical Surface roles to provider-local profiles now live in the Geometry provider's recursive settings schema and installed `defaults.json`. N0ir includes rounded and square profiles; a square-only provider may map every role to square. The test host validates the installed profile map and supplies the effective settings snapshot to the provider root. The source-hidden tests cover all 25 canonical role mappings, provider-owned profile changes, dimension changes, provisional corner construction and offsets, invalid provider values, rendering, animation and repeated regeneration.

**Verification:** Qt 6.12.1 QML platform smoke [#52610517331](https://github.com/n0ctanedev/n0metry-ui/actions/runs/52610517331) and documentation build [#52610517318](https://github.com/n0ctanedev/n0metry-ui/actions/runs/52610517318) both passed on corrected commit `d4bb38c8d2b68ccb03e8b98c1457cb2fec1974f7`. Configure/build, staged install, generated/provider `qmllint`, repository `qmlformat`, build-tree removal and source-hidden installed-path tests all passed. Qt Quick Test reported **48 passed, 0 failed, 0 skipped**; CTest reported **1/1 passed**. The runner used Ubuntu 24.04 x86_64, Qt 6.12.1, CMake 3.31.6, Ninja 1.13.2 and GCC 13.3.0. Software/offscreen measurements recorded 10 ms for the intermediate static render, 10 ms for the circular-border render, and 84–85 ms for 256 width/height regenerations per round (three rounds; approximately 0.33 ms per regeneration). These are single-shape software/offscreen measurements, not GPU or multi-shape certification.

**Known limits / owner review:** The superellipse-like intermediate profile, smoothing range/construction, G1 tolerance, sampled cubic deviation threshold and six-decimal path formatting are implementation proposals, not frozen canonical law. G2 is not claimed. The reported curve deviation is sampled, not a certified global/Hausdorff bound. Positive-width borders for intermediate-power or smoothed corners are rejected; analytic parallel offsets are limited to unsmoothed circle and non-degenerate chamfer endpoints. Full compound/hole/self-intersection offset reconstruction and disconnected components remain unsupported. The production provider selector/Runtime and system smoothing resolver are not implemented by this test harness. The observed regeneration cost is non-trivial; multiple simultaneous shapes and physical GPU/window-system paths remain M17 performance work.

**M12 result:** D-148's application/provider boundary correction is implemented and checkpointed. M10-OD-07 remains an independent Geometry numerical-conformance gap and must not be silently frozen.

### M13 — Port N0ir Color and implement Material/Effects providers

**Goal:** Bring the default skin's palette and surface appearance into the new provider model.

**Required work:**
- Port N0ir's existing approved OKLCH calculations into QML-native provider code.
- Reuse existing mathematical constants, semantic roles and snapshots.
- Preserve the exact default palette unless an owner-approved design change is made.
- Create QML palette/theme objects consumable through the public Theme API.
- Implement Material visuals that consume Geometry and Color through documented contracts.
- Keep Effects a separate provider category. No concrete Effects behavior/presets are implemented until an Effects Design Law is written and approved; the repository currently has no such law.
- Verify contrast, opacity, gradient, compositing and state appearance in the actual Qt Quick renderer.
- Keep Neon/vibrance mathematics distinct from glow/effects.

**Effects boundary:** the Effects category remains independent from Geometry, Material and Color. There is no approved Effects Design Law page in the current specification set; implement no shadows, glow, blur, lighting or fallback presets until that contract is authored and approved.

**Acceptance criteria:**
- N0ir's default palette matches approved baseline snapshots.
- QML applications consume semantic theme values via canonical N0metry modules.
- Material does not own Geometry mathematics or Color generation.
- Effects do not redefine Color/Material responsibilities.
- Visual and numeric regressions are tested.

- [x] M13 complete

### M14 — Port Typography, Iconography, Motion and SFX providers

**Goal:** Complete the eight-category QML provider set.

**Required work:**
- Implement typography role/theme objects and text components.
- Port or define icon provider modules and asset handling.
- Implement animation/transition/Behavior providers and reduced-motion behavior.
- Implement the full SFX event/variant registry and QML playback objects against the immutable event bindings emitted by canonical Components; package default audio files in `data.d/`, map them to canonical events/variants, and implement user-overridable local-file mappings per event.
- Implement exact and fallback provider audio-variant resolution, deterministic gesture playback composition/deduplication, the fixed Events/Attentions/Response event-channel map, All sounds/Events/None presets, three channel gains, local-file event remapping, audition/validation/reset UX, rate limiting, coalescing, priority and voice/overlap policies. Do not expose per-event/per-variant gain controls or a route for runtime settings to alter Component event IDs, event triggers, event-channel assignments, or Surface-role bindings.
- Validate Qt Multimedia/backend capabilities, imported formats, preloading, failure recovery and bounded audio resource use.
- Connect UI scale, density, text scale and accessibility requirements correctly.
- Verify category dependency/ownership boundaries.

**Acceptance criteria:**
- All eight provider categories have a working QML provider contract, including SFX `data.d/` assets and event mappings, typed variants, local-file overrides, fixed three-channel playback presets/gains, and graceful fallback.
- Every canonical Component has an exhaustive immutable Surface-role/SFX-event binding manifest, with no runtime or provider override path.
- Their APIs are consumed through canonical N0metry facades.
- Assets and font/icon loading are validated in an installed module.
- Motion preferences and accessibility states are respected.
- No provider-private type leaks into normal application APIs.

- [x] M14 complete

### M15 — Implement the canonical Components, Layouts and Primitives modules

**Goal:** Provide a useful application-facing UI library above provider components.

**Required work:**
- Implement the approved public component inventory.
- Implement layout helpers and primitives.
- Connect provider visuals to stable component behavior.
- Validate content, implicit sizing, focus, accessibility, keyboard/pointer state, overlay placement/dismissal, and semantic SFX event dispatch.
- Add component examples and documentation.
- Verify applications do not need provider imports or provider conditionals.

**Acceptance criteria:**
- A representative application can be built using only canonical N0metry modules.
- Components remain stable when provider selection changes.
- All implemented components pass behavior/accessibility and visual tests.
- There are no per-component hardcoded copies of provider-specific geometry or theme logic.

- [x] M15 complete

**M15 checkpoint (2027-01-02; implementation head ea4462323929bee3d64bf029136228227acb4e6a):** All thirteen canonical Components, five Layouts and five Primitives are implemented behind the public QML modules. The application-facing guide is corrected and built. The installed-path test fixture imports public N0metry modules without provider imports; runtime tests preserve Button semantics during a Material provider replacement. Behavior/accessibility coverage includes keyboard and pointer activation, disabled and busy state, radio exclusivity, text-input semantics, focus restoration, overlay placement/dismissal, menu navigation and semantic SFX dispatch. Visual tests verify provider-backed Button/Surface rendering and all seven additional standard control visuals; the complete provider-backed surface manifest is checked through installed providers. The per-control visual test now waits for one shared window frame before taking each cropped control image, because Qt Quick Test's wait helper observes the parent window's frame-swapped signal rather than a frame per item.

**Verification:** https://github.com/n0ctanedev/n0metry-ui/actions/runs/53208610175 and https://github.com/n0ctanedev/n0metry-ui/actions/runs/53208610173 both passed on implementation head ea4462323929bee3d64bf029136228227acb4e6a. QML: 108 passed, 0 failed, 0 skipped; CTest 1/1. Provider sources and build-tree module copies were hidden before installed-path verification. The separate no-output fallback reported 3 passed, 0 failed, 0 skipped. D-149 resolves the shared n0.dimension.padding.surface alias to n0.dimension.space.16; its implementation and regression test pass. No M15 owner decision remains open.

### M16 — Integrate Quickshell and an independent Qt Quick application

**Goal:** Prove N0metry is a shared desktop ecosystem, not only a library that works in one shell.

**Required work:**
- Build one Quickshell consumer using canonical N0metry modules.
- Build one independent Qt Quick app using the same public API and configuration.
- Verify both observe the same global configuration and compatible active skin.
- Verify user overrides, runtime refresh and recovery behavior, including consistent SFX provider settings and audio-feedback preferences.
- Check common desktop interactions and multi-screen/window behavior where applicable.
- Keep Quickshell-specific integrations outside the general public N0metry component API unless they are intentionally shell-specific modules.

**Acceptance criteria:**
- Both consumers instantiate canonical components.
- No app contains a private N0ir-specific import or duplicate theme setup.
- Global configuration is consistent between consumers.
- Provider changes/failures are handled coherently.
- The Quickshell integration is not a hidden runtime requirement for ordinary Qt Quick apps.

- [x] M16 complete

### M17 — Performance, compatibility, packaging and security hardening

**Goal:** Validate the real desktop deployment model.

**Required work:**
- Profile scene creation, shape updates, animations, effects, provider switching and multi-engine operation.
- Validate on the intended low-powered and typical hardware classes.
- Test supported Qt/Quickshell versions and distribution packaging.
- Validate package installation, update, rollback and removal.
- Verify QML import path trust rules and provider trust policy.
- Test malformed/missing/incompatible providers and corrupt config.
- Review memory/resource lifetime for Components, Loaders, images, fonts, audio assets/playback voices and module roots.
- Test absent audio devices/backends, corrupt or unsupported sound assets, provider disablement, mute/volume settings, concurrent event bursts, duplicate input-phase events, key auto-repeat, press cancellation, and per-engine playback lifetime.
- Remove avoidable per-instance provider discovery/registry work.
- Produce documented performance budgets and compatibility results.

**Acceptance criteria:**
- Supported platform matrix is tested, not just declared.
- No critical QML warnings/errors or unacceptable performance regressions remain.
- Package lifecycle and failure paths are tested.
- Trust limitations are honestly documented.
- Last-known-good/fallback behavior works.

- [ ] M17 complete

### M18 — Final documentation reconciliation and migration completion

**Goal:** Remove active references to the old architecture and finalize the QML-native system.

**Required work:**
- Update README, VISION, AGENTS, master plan, project state, roadmap, decisions and all public docs.
- Mark superseded TypeScript/JavaScript Engine and JSON provider contracts as historical/superseded.
- Remove obsolete examples and links only after replacement references exist.
- Document the final QML module namespace and provider contracts.
- Document N0metry Runtime vs Design Laws vs N0ir responsibilities.
- Verify all planned steps and checkpoint entries.
- Review open legacy PRs and close/relabel as superseded only according to owner/maintainer direction.
- Run the complete QML, test, documentation and CI matrix.
- Request owner review of the final migration before changing PR out of draft.

**Acceptance criteria:**
- All active project documentation consistently describes the Linux/QML-native architecture.
- Legacy material is explicitly historical, not contradictory active guidance.
- Every migration step M01–M17 is complete and checkpointed.
- No undocumented blockers remain.
- The migration PR is presented for owner review; do not merge without the owner's explicit completion/review instruction.

- [ ] M18 complete

---

## 14. Checkpoint log

Append one record after every completed migration step. Do not overwrite earlier records.

| Step | Status | Checkpoint commit | Changed paths | Verification | Notes |
|---|---|---|---|---|---|
| Handover plan | Complete | Created with this migration PR | `MIGRATION-PLAN.md`, contributor/state guidance | Repository architecture and Qt/QML source audit | Execution begins at M01 |
| M01 | Complete | e6f8a2407730979ab855e95cd1690422a61bbec7 | MIGRATION-SUPERSESSION-MAP.md, MIGRATION-PLAN.md, PROJECT-STATE.md, ROADMAP.md | Remote GitHub tree/PR/branch review; 49-file inventory; source/test and public-doc review; 22-page internal-route audit | No implementation changes; one probable stale docs route recorded for later cleanup. |
| M02 | Complete | d90d891b2bc750e1e2c003bb7f18397f501a3386 | .github/workflows/qml-platform-smoke.yml, tests/qml-platform-smoke/, src/content/docs/foundations/platform-baseline.mdx, src/content/docs/foundations/index.mdx, MIGRATION-PLAN.md, PROJECT-STATE.md, ROADMAP.md | Qt 6.12.1 on Ubuntu 24.04; CMake 3.31.6; Ninja 1.13.2; GCC 13.3.0; qmllint/qmlformat 6.12.1; QML module build and generated lint target passed; CTest 1/1 passed; Astro docs build passed | Product runtime/provider implementation not started; actual Wayland/X11, GPU and Quickshell integration remain future verification. |
| M03 | Complete | 6bb328e83f98350e85505c920907c3b613572d7c | `MIGRATION-PLAN.md`, `MIGRATION-BOUNDARY-MAP.md`, `src/content/docs/foundations/architecture-boundaries.mdx`, public design laws, master/decision/governance docs | Qt 6.12.1 QML build + qmllint + QML tests passed; Astro docs build passed; initial 24-page MDX route scan, with final 25-page rescan/route correction in M04 | No N0metry runtime/provider implementation; exact QML public types/module URIs remain M04/M05 work. |
| M04 | Complete | `91e745244b33a16d29b78f7da43301bce6be40df` | `MIGRATION-PLAN.md`, `PROJECT-STATE.md`, `ROADMAP.md`, `DECISIONS.md`, `src/content/docs/foundations/qml-namespace.mdx`, `tests/qml-platform-smoke/` | Qt 6.12.1 QML module build, qmllint and CTest 1/1 passed on implementation head `ffe631e5d9534134569fcf127016263e284d22e3` (QML/CMake/test inputs are unchanged in the documentation checkpoint); documentation build passed on `fbd569cc504175d5005cf1b84181339e73eb3b17` (run #51892680729); 25-page/102-link public MDX route audit (0 broken) | Owner approved the nine-module URI baseline; no product runtime/provider implementation. |
| M05 | COMPLETE — D-139 baseline and exhaustive immutable binding inventory verified | Inventory checkpoint: `9d285b7d678b4053c14fffacd27bc533b9dc3abe`; closure/status checkpoint: this synchronized M05 completion commit | `src/content/docs/foundations/component-api.mdx` Section 3.5.1, `src/content/docs/design-laws/surfaces.mdx`, `MIGRATION-PLAN.md`, `PROJECT-STATE.md`, `ROADMAP.md`, `AGENTS.md`, `N0METRY-MASTER-PLAN.md` | Official Qt 6.12 Slider, TextInput/TextField, TextArea, AbstractButton, Popup and MenuItem contracts reviewed; source-level role/event/channel audit; generated Astro documentation artifact inspected; documentation run #372 and Qt 6.12.1 QML smoke run #103 passed on inventory checkpoint; no product QML Components/providers introduced | The D-139 approved API baseline is exhaustively inventoried for all thirteen V1 Components: every internal visual region and exact canonical Surface role; every bound SFX event and dispatch trigger/phase; typed context selectors; and one fixed channel per event. Fourteen of the 25 canonical Surface roles are used. Host input and outcome events are separate; TextArea edit-commit, Slider value-cancel, and Docked Sidebar expand/collapse are explicitly unbound where the approved V1 API has no corresponding action/finish/rollback semantics. Layout/Primitive boundaries are audited. No new role/event/category/module or runtime override was added. M05 is closed; M06 is the next step. |
| M06 | COMPLETE — D-141 flat package/root contract owner-approved and installed-path proof CI-verified | Implementation checkpoint: `b1f0e5b332b2c0c6f31c85adb4362c40207253c2`; synchronized closeout checkpoint: current M06 closeout commit | `providers/n0ctanedev.n0ir/Material/`; `tests/qml-platform-smoke/`; `src/content/docs/foundations/provider-module-contract.mdx`; `MIGRATION-PLAN.md`, `DECISIONS.md`, `AGENTS.md`, `PROJECT-STATE.md`, `ROADMAP.md`, `N0METRY-MASTER-PLAN.md` | QML platform smoke #52364716810 passed Qt 6.12.1 configure/build, staged install, QML/package lint, shared-support build-tree removal, source-directory-hidden installed-path CTest (1/1); docs build #52364716803 passed on implementation head `b1f0e5b332b2c0c6f31c85adb4362c40207253c2`. Earlier URI-based smoke evidence is historical only. | One real Material category fixture uses the approved flat package root with file-loaded `Provider.qml`, public `qml/` exports, private `data.d/qml/` helper, metadata-only identity/dependencies, and defaults-only `defaults.json`. A test-only stable facade receives the typed factory from the host composition and does not import a provider module. This is a tested package/facade contract, not a production provider loader/runtime. |
| M07 | COMPLETE — runtime/facade/Surface-resolution/SFX-dispatch contract and test-only proof CI-verified | Implementation/test head: `0e79012a4e4c9e2b29cb18a54789bdbecbb1b51c` | `tests/qml-platform-smoke/N0metryPrivate/Runtime/`; alternate installed Material provider fixture; Component dispatch seam; `src/content/docs/foundations/qml-runtime-and-dispatch.mdx`; synchronized plan/roadmap/state/master/governance docs | Qt 6.12.1 QML platform smoke #52367798089 and docs build #52367798147 passed on current head. The QML workflow staged both Material candidates, linted, removed build-tree ProviderSupport, hid both source package directories, and passed CTest 1/1. | Test-only per-engine provider composition switches installed providers behind the stable facade, retains last-known-good on failure, pairs Geometry/Material factories by Surface role, and routes distinct SFX event tokens through Component → private dispatcher → exact provider/user file mapping → mock shared playback service. Production Engine, complete 25-role providers, SFX package and actual playback remain later implementation milestones. |
| M08 | COMPLETE — configuration contract and cross-engine proof CI-verified | Checkpoint implementation head: `315963a37c96411a26b3557b9d4d57b862301e36` | `src/content/docs/foundations/configuration-and-settings.mdx`; provider/runtime contract links; `tests/qml-platform-smoke/tst_qml_platform.cpp`; `tests/qml-platform-smoke/qml-tests/tst_configuration_snapshots.qml`; M08 governance docs | Qt 6.12.1 QML platform smoke #52472991084 passed, including configure/build, staged install, QML lint and source-hidden installed-path CTest 1/1; documentation build #52472991112 passed. | D-144 and the test-only two-engine fixture are verified. Production persistence/file watching is M16; SFX backend M14; hardening M17. |
| M09 | COMPLETE — provider groups, skin composition, trust and lifecycle contract verified | Candidate head: `772f6736f8d5697f33acbc227a5f68f40ad98f25` | `src/content/docs/foundations/provider-packages-and-skin-lifecycle.mdx`; foundations index; terminology; D-145; M09 governance updates | Documentation build #52474159471 passed and generated the new route; all four referenced foundation targets exist. Qt 6.12.1 QML platform smoke #52474159553 also passed its full job. | Provider manifests, complete eight-category skins, custom composition path, version/API pins, dependency graph, system trust boundary, package lifecycle and SFX asset policy are specified. No production manager/sandbox/audio backend is claimed. |
| M10 | COMPLETE — design-law/QML reconciliation and D-147 owner decisions checkpointed | Implementation head: `5a4b60c516e30d3380b7e9ac8b9870a10c758970` | `M10-DESIGN-LAW-RECONCILIATION.md`; Geometry/Dimensions/Color/Material/Effects/Interaction/Accessibility design-law updates; D-147; synchronized architecture and governance docs | Qt 6.12.1 QML platform smoke #52485640762 and documentation build #52485640714 passed on the implementation candidate. | The cross-domain reconciliation is closed. M10-OD-07 remains an explicit downstream Geometry conformance gap; M12 proposes and measures implementation values without freezing them. |
| M11 | COMPLETE — native Qt/QML CMake and public-module foundation checkpointed | `f8dcf2aeaac228bdc3f2642d99140d9f7b5788f3` | Root CMake/preset, nine public QML module shells, `N0metry.Test.*` fixtures, QML platform workflow, platform baseline and M11 state/checkpoint docs | QML platform smoke [#52534360189](https://github.com/n0ctanedev/n0metry-ui/actions/runs/52534360189) and docs build [#52534360217](https://github.com/n0ctanedev/n0metry-ui/actions/runs/52534360217) passed on this head; CTest 1/1 passed. | Build-tree public modules and ProviderSupport are removed and provider sources hidden before installed-path tests. This is build/module foundation, not production Components, provider selector or Runtime. |
| M12 | COMPLETE — bounded QML Geometry provider proof-of-concept checkpointed | Implementation commit: `0bf8d56cf04ab73763d3aceb0f94d9cb52851398`; synchronized M12 closeout documentation is this checkpoint | `providers/n0ctanedev.n0ir/Geometry/`; `src/qml/N0metry/Geometry/Shape.qml`; Geometry module/CMake integration; staged provider host/tests/workflow; Geometry law, provider/runtime, namespace, platform, migration/state/roadmap/agent/master documentation | Qt 6.12.1 QML platform smoke [#52584899913](https://github.com/n0ctanedev/n0metry-ui/actions/runs/52584899913) passed: 46 Qt Quick Test cases, CTest 1/1, QML lint and formatter. Benchmark: 10 ms static intermediate, 10 ms circular-border render, 202 ms animation, 2,299 ms median / 2,319 ms max for 256 regenerations per round. | One four-corner rectangle only. Exact endpoints and restricted analytic offsets are demonstrated; intermediate profile/smoothing/tolerances are provisional under M10-OD-07. No G2/full topology/production Runtime/provider selector/GPU sign-off. M13 waits for owner review. |
| M13 | COMPLETE — N0ir Color and Material provider implementation checkpointed | `db5f0f76f8877db75af0918894db14325c85b977` | `providers/n0ctanedev.n0ir/Color/`, `providers/n0ctanedev.n0ir/Material/`, Color/Material public facades, tests and M13 design/state docs | Qt 6.12.1 QML platform smoke #52812449350 passed 63/63 Qt Quick tests and CTest 1/1; docs build #52812449313 passed on the same implementation head. | Color publishes all 21 canonical tokens and tint pairs; Material provides all 25 canonical Surface factories, four paint types and Geometry-clipped gradients. Effects remains gated on its approved law. M10-OD-07 remains provisional. |
| M14 | COMPLETE — Typography, Iconography, Motion and SFX providers implemented and installed-path verified | this M14 documentation checkpoint | Typography/Iconography/Motion/Effects/SFX packages; public Theme/Icons/Motion facades; root CMake, provider-install/validation CMake, Qt workflow, M14 Qt tests, runtime/provider contract docs and migration state/roadmap/agent/master guidance | On implementation head `df6f7a8a1cb9653f3d023c1c4578c7de1c050b5e`: QML platform smoke #53082655613 passed Qt 6.12.1/Ubuntu 24.04 configure/build, provider installation, full M14 provider qmllint, qmlformat (76 parsed; 38 curated canonical), build-tree cleanup and source-hidden installed-path tests; 99 Qt Quick tests and CTest 1/1 passed. Docs build #53082655615 passed. Virtual PulseAudio monitor captured 727,292 PCM samples (peak 6,165; RMS 466.55); separate no-device test passed 3/3. | All 89 canonical SFX IDs were checked against fixed channel assignments (34 Events / 20 Attentions / 35 Response). SFX validates and plays with SoundEffect, tests ordered typed/event/family fallback, 8 bounded voices, priority, dedupe/coalescing, channel-gain-preserving presets, override/audition/reset and safe no-device behavior. Typography uses system font fallbacks; Iconography is a bounded installed vector registry; reduced-motion is driven by the runtime accessibility context. Effects remains installed but unavailable pending an approved Effects law. No production persistence/cross-engine host integration is claimed; that is M16. |
| M15 | COMPLETE — canonical Components, Layouts and Primitives implemented and CI-verified | Implementation head ea4462323929bee3d64bf029136228227acb4e6a; synchronized checkpoint commit follows | src/qml/N0metry/Components/, src/qml/N0metry/Layouts/, src/qml/N0metry/Primitives/, component API guide, public-module QML tests, migration/state/roadmap/agent docs | [Qt 6.12.1 QML platform smoke #53208610175](https://github.com/n0ctanedev/n0metry-ui/actions/runs/53208610175): 108 Qt Quick tests passed, CTest 1/1 passed; public modules and providers staged/installed, qmllint passed, qmlformat parsed 77 files and confirmed canonical formatting for 40 curated sources, build-tree/source providers hidden before installed-path tests; real PulseAudio output captured 808,278 PCM samples (peak 7,246; RMS 545.69), separate no-output fallback 3/3 passed. [Documentation build #53208610173](https://github.com/n0ctanedev/n0metry-ui/actions/runs/53208610173) passed. | D-149's shared Surface padding alias is implemented and tested; public guide example's missing page id is fixed. M15 acceptance criteria are met; M16 is the next active step. |
| M16 | COMPLETE — Quickshell and independent Qt Quick consumers share production host configuration/provider state | Implementation head `3a2c5d039ba20091d2d5aa17bd5b3eb525db37b3`; synchronized docs checkpoint follows | `src/host/runtime/EngineRuntimeContext.*`, `src/host/runtime/EngineRuntimeHost.*`, `src/host/configuration/ProviderSettingsStore.cpp`, SFX provider/settings panel, Quickstart and Quickshell consumers, two-engine/provider-store tests, configuration/runtime/provider contracts, migration/state/roadmap/master docs | [Qt 6.12.1 QML platform smoke #53231463856](https://github.com/n0ctanedev/n0metry-ui/actions/runs/53231463856) and [docs build #53231463989](https://github.com/n0ctanedev/n0metry-ui/actions/runs/53231463989) passed on the implementation head; 108 Qt Quick tests; CTest 5/5; real PulseAudio capture 807,076 samples (peak 12,183; RMS 659.04); no-output fallback 3/3 | Production host persistence, validated Live updates, debounced cross-engine provider-settings propagation/recovery, shared global snapshot/skin and both consumer boundaries are verified. Physical compositor/multi-display, distribution-package and hardware/performance coverage remain M17. |
Use this template for each new record:

```text
Step: Mxx
Status: COMPLETE / BLOCKED
Commit: <checkpoint commit SHA>
Scope completed:
Changed paths:
Verification commands/tools:
Verification result:
Known limitations:
Next step: Mxx
```

If a step is blocked, use `Status: BLOCKED`, leave its checkbox unchecked, explain the blocker, and stop.

---

## 15. Explicitly superseded architecture

The following old implementation contracts are superseded as the target architecture:

- Portable TypeScript-authored JavaScript Engine bundle.
- JavaScript ESM provider roots and `compile(context)` as the provider entry contract.
- ES2016 ESM as the provider/runtime compatibility contract.
- Generic category JSON outputs and a complete compiled-generation JSON document as the central visual handoff.
- Renderer-independent provider path records as the application rendering contract.
- A renderer consuming JSON and independently implementing all provider visuals.
- Web/browser renderer support and host-neutral multi-renderer runtime.
- Old JavaScript `n0` Color/Material/Geometry constructors and their JSON serialization/validation model.
- Old requirement that all provider logic be free of Qt/QML-specific behavior.

Existing decision records D-119–D-127 and any unmerged drafts extending those contracts MUST be marked superseded or translated during the documentation reconciliation step. Do not delete their history.

The following ideas remain valuable and MUST be reconsidered for retention rather than discarded wholesale:

- Eight provider responsibility domains, including the SFX category.
- Skins as compositions of modular providers.
- Stable canonical Surface roles and Color token semantics, subject to QML API reconciliation.
- Global configuration separate from provider-level settings.
- User-owned editable skin composition separate from installed package data.
- Acyclic provider dependencies.
- N0metry-owned canonical component/property semantics.
- Atomic activation/last-known-good behavior.
- Mathematical Geometry laws, N0ir color calculations, contrast/accessibility and dimensional relationships.
- N0ir as the default provider skin.

---

## 16. Technical references for the migration agent

Use current official documentation for the exact selected Qt release; do not rely on outdated blog posts or APIs from an unverified version.

- Qt QML Modules: https://doc.qt.io/qt-6/qtqml-modules-topic.html
- Qt CMake QML module integration: https://doc.qt.io/qt-6/qtqml-modules-cmake-integration.html
- `qt_add_qml_module`: https://doc.qt.io/qt-6/qt-add-qml-module.html
- QML import statements and import paths: https://doc.qt.io/qt-6/qtqml-syntax-imports.html
- QML singletons: https://doc.qt.io/qt-6/qml-singleton.html
- Qt Quick Shapes: https://doc.qt.io/qt-6/qtquick-shapes-qmlmodule.html
- Qt Quick Shape performance considerations: https://doc.qt.io/qt-6/qml-qtquick-shapes-shape.html
- Qt Quick Controls customization: https://doc.qt.io/qt-6/qtquickcontrols-customize.html
- Qt Quick Templates: https://doc.qt.io/qt-6/qtquicktemplates2-index.html
- Qt Quick PointerDevice: https://doc.qt.io/qt-6.12/qml-qtquick-pointerdevice.html
- Qt Quick HoverHandler: https://doc.qt.io/qt-6.12/qml-qtquick-hoverhandler.html
- Qt Quick TapHandler: https://doc.qt.io/qt-6.12/qml-qtquick-taphandler.html
- Qt Quick Keys: https://doc.qt.io/qt-6.12/qml-qtquick-keys.html
- Qt Quick KeyEvent: https://doc.qt.io/qt-6.12/qml-qtquick-keyevent.html
- Qt Quick Controls AbstractButton: https://doc.qt.io/qt-6.12/qml-qtquick-controls-abstractbutton.html
- Qt Multimedia SoundEffect: https://doc.qt.io/qt-6.12/qml-qtmultimedia-soundeffect.html
- QML linting: https://doc.qt.io/qt-6/qtqml-tooling-qmllint.html
- QML formatting: https://doc.qt.io/qt-6/qtqml-tooling-qmlformat.html
- Quickshell: https://quickshell.org/docs/

Important verified architectural caveats:

- QML modules provide versioned types in import namespaces and are naturally suited to reusable QML libraries.
- QML singletons are scoped to one QML engine; they do not automatically create a machine-wide shared object.
- Qt Quick Shapes is declarative and useful for vector UI, but changing path geometry can trigger CPU-side geometry regeneration/retriangulation. Profile dynamic shape changes and the number of Shape items on the target hardware.
- Qt import paths are trusted code locations. Loading a QML module is not a sandbox boundary.
- Qt Quick Controls templates separate non-visual control behavior from visual implementation and may be useful, but the chosen Qt version/API must be verified.
- Global Qt Quick Controls style selection is not the N0metry skin-switch mechanism. N0metry facade/provider wiring owns its own dynamic selection.
- Quickshell is built around Qt Quick and QML, but the general N0metry component API must not require Quickshell to be present.

---

## 17. Final migration completion definition

The migration is complete only when:

1. The public hierarchical N0metry QML API is stable and documented.
2. The runtime loads and composes QML providers without application/provider coupling.
3. All eight provider categories have working QML-native contracts, including the user-customizable SFX provider.
4. The N0ir default skin is ported with approved mathematical/color outputs preserved.
5. Geometry components respond to instance dimensions and overrides while preserving the mathematical design laws within the documented supported profile set.
6. Global configuration and provider-level settings are separate, validated and shared consistently across independent application engines.
7. At least one Quickshell consumer and one normal Qt Quick application use the canonical APIs.
8. Tests, lint, build, performance, provider failure and package lifecycle checks pass for the documented platform matrix.
9. All active project guidance and public documentation agree with the new architecture.
10. Every numbered step has a durable checkpoint commit and a completed acceptance checklist.
11. The owner has reviewed the final migration PR.

Until all criteria are met, the migration remains in progress and the PR remains draft/unmerged.


## M13 implementation checkpoint — 2026-12-30

## M14 implementation checkpoint — 2027-01-01

**Status: complete.** The Typography, Iconography, Motion and SFX provider packages are implemented and verified from their staged installed roots on the existing `Migration` branch. The Effects category has a valid installed provider contract but intentionally reports unavailable while its Design Law is unapproved.

- **Typography:** Ten semantic roles resolve through the installed provider and public `N0metry.Theme.Typography` facade. UI scale and text scale compose exactly once; density does not scale text. The installed TextStyle renders glyphs. No unapproved brand font was introduced: generic system sans-serif and monospace fallback families remain the baseline.
- **Iconography:** The installed Iconography provider exposes a bounded vector asset registry through the public Icons facade, with missing-name diagnostics/fallback. This does not claim an owner-approved complete icon pack.
- **Motion:** Duration/easing roles and public Motion facade consume the per-engine accessibility context; reduced motion disables movement and resolves zero duration.
- **SFX:** The installed package contains eight WAV/PCM assets and maps all 89 immutable canonical event IDs and typed variants. The normative channel map is fixed (34 Events, 20 Attentions, 35 Response). Presets are All sounds, Events and None, with exactly three independent channel gains. Local WAV remaps preserve event identity and channel; validation, audition, per-event reset and reset-all are covered. Resolver/playback failure advances through typed/event/family fallback order. Dispatch history is hard-bounded at 256, coalescing/rate windows are channel-specific, and the fixed eight-voice pool applies priority/pre-emption rules. SoundEffect preloading, failure recovery, audible output and safe no-device behavior are exercised.
- **Ownership and limits:** The canonical thirteen-Component Surface/SFX manifests were not changed. Providers/settings do not alter event identity, triggers, channels or Surface bindings. Provider implementations remain behind canonical facades. Effects behavior/presets remain absent without an approved Effects Design Law. Production persistence, file watching and cross-process integration remain M16; hardware/performance hardening remains M17.

**Verification:** On implementation head `df6f7a8a1cb9653f3d023c1c4578c7de1c050b5e`, [Qt 6.12.1 QML platform smoke #53082655613](https://github.com/n0ctanedev/n0metry-ui/actions/runs/53082655613) and [documentation build #53082655615](https://github.com/n0ctanedev/n0metry-ui/actions/runs/53082655615) passed. The Qt job passed configure, full build, staged package installation, expanded provider-source qmllint, qmlformat, build-tree module removal and source-hidden installed-path verification. Qt Quick Test: **99 passed, 0 failed, 0 skipped**; CTest: **1/1 passed**. The virtual PulseAudio monitor captured **727,292 PCM samples** (peak 6,165; RMS 466.55), and the separate no-output run reported **3 passed, 0 failed, 0 skipped**. Expected negative-test diagnostics and existing M15 dynamic-QObject/unqualified-access warnings remain visible for their owning cleanup; no M14 provider-source lint/format failures remain.

M14 is checkpointed complete. M15 was subsequently completed; M16 desktop integration is recorded below.


**Status: complete.** N0ir Color and Material are implemented as installed QML provider packages on the existing `Migration` branch.

- **Color:** The QML-native provider ports the approved OKLCH/gamut/contrast calculations, preserves the Light/Dark snapshots, and publishes all 21 canonical Color tokens with provider-computed `tint1` and `tint2`. The immutable public `N0metry.Theme.Palette` exposes typed Qt Colors. Global Color inputs remain N0metry-owned runtime inputs; the Color package's installed `defaults.json` stays empty.
- **Material:** The provider exposes exactly one `{ fill, opacity }` definition and QML factory for each of the 25 canonical Surface roles. It covers no-fill, solid, linear-gradient and elliptical radial-gradient paint, consumes canonical Color tint values or typed sRGB literals, and supplies provider-owned state presentations and opacity settings.
- **Ownership:** Material and Geometry are paired by the exact same canonical Surface ID. Solid paint uses Qt Quick Shapes with the Geometry-owned path. Gradient paint uses the approved linear-sRGB/OKLab interpolation and alpha math, rasterized through Canvas and clipped to the Geometry path. The private clip adapter supports the N0ir Geometry path commands M/L/C/A/Z; circular unrotated arcs are supported, while unsupported path commands or non-circular/rotated arcs fail with an explicit diagnostic rather than silently changing the fill.
- **Effects:** Effects remains a separate provider category. No shadows, glow, blur, lighting, or Effects presets were implemented because no approved Effects Design Law exists.

**Verification on implementation head `db5f0f76f8877db75af0918894db14325c85b977`:** Qt 6.12.1 QML platform smoke [#52812449350](https://github.com/n0ctanedev/n0metry-ui/actions/runs/52812449350) passed on Ubuntu 24.04. Qt Quick Test reported **63 passed, 0 failed, 0 skipped**; CTest reported **1/1 passed**. Documentation build [#52812449313](https://github.com/n0ctanedev/n0metry-ui/actions/runs/52812449313) passed on the same head. Configure/build, staged package installation, QML lint, repository QML formatting, build-tree cleanup, and source-hidden installed-path tests all passed.

M10-OD-07 remains provisional and is not resolved by M13. M14 is now active on the same branch/PR; keep PR #37 draft and unmerged.

## M16 production integration checkpoint — complete (2027-01-02)

The production desktop host now supplies the same canonical N0metry runtime to an independent Qt Quick consumer and the optional Quickshell consumer. Both use public N0metry modules; provider implementation imports remain private. The standalone Qt Quick application has no Quickshell dependency, while Quickshell-only screen/panel integration remains within the shell consumer.

The host owns one runtime context per `QQmlEngine`, the global configuration coordinator, active provider composition, provider-settings persistence and filesystem observation. Provider updates are checked against the active package's recursive `settingsMetadata` and `Live` apply behavior, validated against its defaults/schema, written through the locked atomic settings store, then applied to the live provider. A debounced watcher propagates compatible updates to other active engines. Invalid external files keep each engine's last-valid snapshot and expose a diagnostic; recovery is observed without replacing the provider entry. SFX presets, channel gains and WAV remaps now use this host path rather than in-memory-only assignments.

**Verification on implementation head `3a2c5d039ba20091d2d5aa17bd5b3eb525db37b3`:** [Qt 6.12.1 QML platform smoke #53231463856](https://github.com/n0ctanedev/n0metry-ui/actions/runs/53231463856) and [documentation build #53231463989](https://github.com/n0ctanedev/n0metry-ui/actions/runs/53231463989) passed. The QML suite reported 108/108 passing; CTest passed 5/5 targets (including 10 global-configuration, 6 provider-composition, 6 EngineRuntime and 9 provider-settings-store cases). The two-engine tests verified shared global snapshots/skin and separate engine-owned provider objects, followed by provider-settings write, cross-engine propagation, rejected-update preservation, reset, corrupt-file last-known-good retention and recovery. Qt Multimedia produced 807,076 PCM samples (peak 12,183; RMS 659.04); the no-output fallback passed 3/3. Native build, staged installation, qmllint, qmlformat and source-hidden installed-path checks passed.

**Boundary:** CI used the supported Ubuntu 24.04/Qt 6.12.1 offscreen environment. It does not claim a physical Wayland/X11 compositor session, multiple physical displays, a distribution package matrix or low-powered hardware benchmark. Those are M17 hardening tasks. M16's consumer/runtime/configuration/provider integration acceptance criteria are satisfied; M17 is next. PR #37 remains open, draft and unmerged for owner review.

