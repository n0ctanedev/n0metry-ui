# M03 — Design Law, QML Runtime, and Linux Host Boundary Map

**Status:** M03 complete and checkpointed. This map records the accepted requirement classification and supersession decisions.  
**Initial audit baseline:** 0b2adcd199300a279273be9d8f40053e0bc0d283  
**Authority:** D-131, D-132, and MIGRATION-PLAN.md  
**Scope:** Classification and documentation boundary only. No runtime/provider implementation is introduced.

## 1. Architecture statement

N0metry's supported runtime is Linux desktop + Qt Quick + QML. Quickshell is an optional integration target for desktop-shell use. There is no Web renderer, browser host, portable JavaScript Engine, JSON-generation/renderer handoff, generic renderer adapter, or requirement for a platform-neutral UI runtime.

Mathematical and semantic Design Laws remain implementation-independent wherever their meaning can be defined without a platform. They define what a shape, semantic color, material paint, dimension, interaction state, or accessibility outcome means. They do not define the QML API, Qt module URI, serialization format, or Linux storage path.

The QML application API and runtime are intentionally technology-dependent. Ordinary applications consume canonical N0metry QML modules and stable public facades; N0metry selects and wires actual QML provider objects, types, and Components behind those facades.

## 2. Requirement classification

| Class | Meaning | Governing documents |
|---|---|---|
| Mathematical / semantic | Equations, canonical values/roles, geometry and paint behavior, dimensional laws, accessibility and interaction meaning. | Design Principles and domain Design Laws. |
| Public component/API | Public QML modules, exported types, component properties, signals, states, layout and instance-override semantics, stable facade contracts. | Architecture and later QML API/provider contract steps. |
| Qt/QML implementation | QQmlEngine/module registration and loading, QML provider object lifetime/selection, Components/Loaders, Qt Quick Controls/Layouts/Shapes, rendering, CMake and QML tooling. | Platform baseline and later runtime/provider implementation steps. |
| Linux host/system integration | Persistence, system/user paths, file watching, shared settings across separate QML engines, installed packages, display/session/input/accessibility integration, Quickshell services. | Platform/runtime/host and configuration contracts. |

A requirement can depend on more than one category, but its authority is assigned once. For example, focus-visible state meaning is a semantic law; the public QML focus property/signal is component API; Qt Quick focus traversal is implementation; Linux assistive technology integration is host/platform integration.

## 3. Domain-by-domain classification

| Domain | Mathematical / semantic requirements retained | QML API/runtime work | Linux integration work |
|---|---|---|---|
| Geometry | Corner-power morph/endpoints, shared radius/extent, join smoothing, continuity, contours, transform meaning, true inward offsets, holes/disconnected components, valid-size constraints, stroke region/cap/join meaning. | Responsive Geometry Components and properties; provider QML objects; internal shape construction and Qt Quick drawing. | Resource/import paths and display/session environment only. |
| Dimensions and Spacing | nu, approved spacing rhythm, density eligibility, UI/text scale composition, preferred/intrinsic sizing, constrained-content priority. | Layout/Primitive QML properties and binding/composition rules; Qt Quick Layouts behavior. | Environmental display scaling and OS accessibility preferences; never a second density/UI-scale transform. |
| Color / N0ir | 21 semantic Color roles; OKLCH calculations, tone maps, weights, Contrast, Chroma, Neon, gamut mapping, status hues, accessibility guard, golden palette snapshot. | Canonical Theme/Color QML surface and actual N0ir QML provider implementation. | Persist global seed/appearance/accessibility settings and propagate updates across engines. |
| Surface / Tokens | Closed 25-role Surface and 21-role Color catalogues, identifiers, meaning, ownership, aliases, recommended pairings. | Typed QML properties/references and stable facade consumption. | Effective global settings persistence and multi-engine sharing. |
| Material | Four V1 paint meanings, gradient sampling/interpolation, alpha/opacity, Geometry coverage, linear-light premultiplied source-over. | QML Material provider objects/components and component-facing properties. | Graphics/session availability may constrain implementation; it cannot redefine paint meaning. |
| Effects | Shadow/glow/blur semantics, quality meaning, accessibility-preserving degradation. | QML properties and implementation using supported Qt Quick paths. | GPU/driver/session constraints and system integration. |
| Typography | Semantic font roles, hierarchy, metrics, scale/readability behavior. | QML text/component properties and default styles. | Installed fonts/fontconfig and desktop text/accessibility services. |
| Iconography | Icon meaning, style, proportion, size/alignment and asset semantics. | Canonical QML icon types/components and asset references. | Installed resource/package paths. |
| Motion | Easing/timing/state-transition semantics and reduced-motion meaning. | QML states, transitions and animation API. | System motion/accessibility preferences and runtime scheduling. |
| SFX | Canonical sound-event IDs, emission eligibility, optionality and non-substitution for visual/accessibility feedback. | Components dispatch semantic events; the selected provider maps them to sound assets/playback. | User-owned asset import/resolution, audio-device/backend integration, provider settings and cross-engine preference propagation. |
| Interaction | Shared hover/pressed/focus-visible/disabled/selected/checked/expanded/invalid/busy semantics, precedence and keyboard outcomes. | QML properties, signals, focus and component state API. | Input devices, input methods, Linux accessibility services. |
| Components / Primitives | Semantic component purpose, composition, shared behavior and state rules. | Stable hierarchical public QML modules, exported component types, properties/signals and facade behavior. | Window/session integration when required by a host application. |
| Providers / Skins | Eight responsibility domains (including SFX), one selected provider per category, canonical ownership and dependency rules. | Actual provider QML types, Components/objects and facade-owned selection/wiring. | Provider installation paths, trust/lifecycle, user skin selection and package handling. |
| Configuration | Meaning and ownership of global vs provider settings; value types/ranges and override semantics. | QML-observable values and settings components defined in later steps. | global.json, provider defaults/user overrides, atomic persistence, file watching, and state sharing across independent QQmlEngine instances. |

## 4. Existing document disposition for M03

| Existing source | M03 treatment |
|---|---|
| Geometry design law | Retain approved mathematical geometry rules. Separate shape semantics from the retired renderer-neutral serialized path-record/provider-output API. |
| Color design law | Retain locked N0ir OKLCH calculation and palette snapshot. Mark D-127 JavaScript/JSON interface superseded; QML Color API belongs to later public-API/provider steps. |
| Material design law | Retain paint, interpolation, orientation, opacity, alpha and compositing semantics. Reframe implementation conformance around Qt Quick, not renderer plugins or JSON handoff. |
| Design Token System | Retain token meaning/types/ownership and closed registries. Serialized JSON, JS constructors, and QML singleton/storage representations are implementation choices, not the token law. |
| Dimensions and Spacing | Retain nu/spacing/density/scale laws. Qt Quick logical-coordinate mapping is implementation; CSS/web reference-pixel mappings are no longer an N0metry target. |
| Surface Roles | Retain fixed Surface role identifiers and meanings. Remove generic multi-renderer framing. |
| Design Principles | Reword framework-independent specification as implementation-independent Design Laws where meaningful; make QML-dependent runtime explicit. |
| Architecture overview | Replace active JS/JSON/renderer pipeline with Linux/QML architecture and four ownership layers. |
| Architecture risk register | Replace portable-JS/renderer risks with QML trust/lifetime/import, Geometry performance and Linux shared-configuration risks. |
| Core terminology | Replace provider-root/compile/renderer glossary with QML Engine, QML module, facade, provider QML object, Qt Quick runtime and Linux host terminology. |
| Layers and Scripting | Mark ESM root/compile model superseded historical reference. |
| Engine and Host Integration | Mark portable JavaScript Engine/JSON host model superseded historical reference. |
| Provider Root and Engine API | Mark default-export/compile(context) contract superseded historical reference. |
| Material/Color Provider API V1 | Mark D-127 JS/JSON category API as superseded historical API; retain traceability for paint/Color semantics. |
| Vision and Master Plan | Make Linux/QML active product target. Keep older JS/JSON/Web proposals only as clearly historical context. |
| Decisions | Clarify D-003/D-004/D-019/D-020/D-024 and add D-132. Preserve full historical records. |

## 5. Retained mathematical/semantic laws

M03 does not change approved design mathematics. In particular:

- Geometry: exact chamfer/circle endpoints; continuous linear corner-power progression; shared radius/extent; join-only smoothing; G2 continuity where feasible and at least G1 otherwise; true inward parallel offsets; compound-contour winding/topology; valid holes/disconnected components; proportional small-size constraints; correct stroke-region construction.
- N0ir: seed conversion to OKLCH; locked role maps/weights; Contrast, Chroma and Neon curves; baseline Neon 100 output and 0–300 overdrive behavior; hue-preserving sRGB gamut mapping; fixed status hues; WCAG guard; exact generated 21-role Light/Dark × Expressive/Restrained regression snapshot including action-primary #FF0905.
- Material: none/solid/linear/radial paint semantics; normalized gradient fields/stops; linear-light sRGB default and explicit OKLab interpolation; component-supplied orientation semantics; separate Geometry coverage, paint alpha and Material opacity; premultiplied linear-sRGB source-over.
- Surface/Color: closed 25 Surface roles and 21 Color tokens; canonical IDs/meanings; recommended pairings.
- Dimensions: N0metry Unit, 4-nu rhythm/2-nu half-step, approved density factors, separate UI/text scales, content-preserving constraint priority.
- Shared interaction/accessibility: state meaning and non-color cues remain N0metry-owned; WCAG 2.2 AA applies where relevant; desktop accessibility remains mandatory.

The mathematical laws may be implemented using QML code, but their equations and meanings are not rewritten into QML syntax.

## 6. Pure-math reuse boundary

Pure Geometry, Color, dimensional, or other mathematical calculations may be isolated into testable helper units or reused by unrelated software. Such reuse is not a supported non-Qt N0metry runtime, is not a public cross-platform provider API, and does not authorize a Web renderer or a second N0metry Engine. Reuse must preserve relevant canonical laws if it claims to calculate N0metry-defined values.

## 7. Completion and verification

M03 was completed without introducing N0metry runtime/provider implementation. The current architecture and Design Law/implementation ownership split are synchronized across this map, the public boundary page, `MIGRATION-PLAN.md`, `PROJECT-STATE.md`, `ROADMAP.md`, `N0METRY-MASTER-PLAN.md`, `DECISIONS.md`, `AGENTS.md`, `README.md`, `VISION.md`, and the affected public domain pages.

- All active JavaScript ESM/provider-root/Engine/compiled-JSON contracts D-119–D-127 are marked superseded; retained mathematical and semantic rules are described in the applicable Design Laws.
- The historical provider-root, portable Engine/host and Material/Color API pages are explicitly marked historical and direct readers to the active QML architecture.
- M03 audited the 24 public MDX pages present at that checkpoint. The stale Effects link was normalized to the existing `/design-laws/` index route. M04 then repeated the audit after adding the namespace page; all 25 public MDX pages have zero broken internal routes.
- Current-head CI passed: QML platform smoke run [#51889256223](https://github.com/n0ctanedev/n0metry-ui/actions/runs/51889256223) and documentation build run [#51889256196](https://github.com/n0ctanedev/n0metry-ui/actions/runs/51889256196).

## 8. M03 exclusions

M03 does not finalize exact QML module URIs, type exports, property signatures, provider selection/lifetime APIs, C++ bridge implementation, Qt Quick Shapes suitability, public package format, global-config process coordination implementation, or provider runtime behavior. Those remain assigned to later ordered migration steps. M03 introduces no QML provider or production runtime code.
