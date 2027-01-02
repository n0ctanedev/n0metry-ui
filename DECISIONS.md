# N0metry Decision Record

This file records durable project decisions. It is not a substitute for the detailed rules in the public specification.

Status terms:

- **Accepted** — agreed direction; document and implement accordingly.
- **Deferred** — intentionally postponed.
- **Open** — not yet decided.
- **Provisional** — current working choice that still requires validation before it becomes a compatibility guarantee.

## D-001 — Project identity and governance

**Status:** Accepted

The project is named N0metry. N0ctaneTeam governs the canonical mathematical/semantic Design Laws and public QML API/provider contracts. Anyone may use N0metry and develop compatible skins and QML providers.

## D-002 — N0metry is an ecosystem

**Status:** Accepted

N0metry includes mathematical and semantic Design Laws, a Linux/Qt Quick/QML runtime, canonical public QML modules, QML provider implementations, skin composition, and global/provider configuration. Quickshell is an optional desktop-shell integration target. It is not merely a theme or widget library.

## D-003 — Specification before implementation

**Status:** Accepted; clarified by D-132 (2026-12-26)

Mathematical and semantic Design Laws are authoritative and remain implementation-independent wherever their meaning can be stated without a platform. This does not make the full N0metry runtime, public component API, provider API, or application ABI framework-independent. Those are intentionally Linux/Qt Quick/QML-dependent. QML APIs and Qt implementations must preserve the canonical laws and must not redefine them.

## D-004 — V1 platform scope

**Status:** Accepted; clarified by D-131/D-132 (2026-12-26)

The supported V1 runtime target is Linux desktop + Qt Quick/QML. Ordinary Qt Quick applications are first-class consumers. Quickshell is an optional integration target for desktop-shell components and is not a dependency of the general N0metry public API. N0metry does not define a Web renderer, browser host, or cross-framework runtime target. Reopening that platform scope requires an explicit owner-directed architecture revision; it is not implied by general design-law independence.

## D-005 — Provider categories

**Status:** Accepted

The provider categories are Geometry, Material, Color, Effects, Typography, Iconography, and Motion. Surface is the fixed, specification-owned semantic role vocabulary, not a provider category. There is no Surface Provider or Component Style Provider. Exactly one category layer per provider category is active in a resolved skin.

## D-006 — Skins are layer compositions

**Status:** Accepted

A skin is a composition of one selected category layer per provider category and their configurations. It is not a separate rendering engine or component library. The canonical Surface role vocabulary is shared and is not selected by the skin. Users may install multiple skins and switch between them.

## D-007 — Provider source language

**Status:** Superseded by D-131/D-132 (2026-12-26); retained as historical context

Historical proposals considered Lua and later a TypeScript-authored portable JavaScript Engine with ESM provider roots. Neither is the active provider implementation model. Providers are QML modules/types/objects/Components selected and wired behind stable N0metry facades. QML's built-in JavaScript expression syntax may be used inside QML files, but it does not create a standalone JavaScript provider module or separate Engine.

## D-008 — N0metry-owned public contracts

**Status:** Accepted

N0metry defines canonical Design Laws and stable public QML component/provider contracts. Provider implementations supply actual QML types, objects, and Components that conform to those contracts. Providers MUST NOT redefine canonical role meanings, public component properties, or category ownership. Internal QML object structure is an implementation detail; no universal serialized provider-output schema is required.

## D-009 — Provider compilation

**Status:** Superseded as an active runtime contract by D-131/D-132 (2026-12-26); retained as historical context

Historical direction: a central compiler executed provider compilation functions and published structured output. The active architecture instead uses actual QML provider types, objects, and Components selected/wired behind stable N0metry facades. There is no provider compile function, portable Engine compile interface, or compiled JSON visual handoff.

## D-010 — Incremental compilation

**Status:** Superseded as a JavaScript Engine compilation contract by D-131/D-132 (2026-12-26); retained as historical context

The former incremental compilation/invalidation model described cached category JSON outputs. It is not an active N0metry runtime contract. Any future QML provider reload, object replacement, or configuration invalidation behavior must be specified for actual QML object lifetimes and facade activation; it must not reintroduce the retired JSON compiler model.

## D-011 — Global configuration precedence

**Status:** Superseded as an active configuration path/precedence contract by the owner-directed two-domain model (2026-12-25/26); retained as historical context

Historical direction used provider defaults, /etc/n0metry/, and ~/.config/n0metry/ in one precedence chain. The active migration keeps two independent domains:

- Global configuration: `~/.local/share/n0metry/global.json`.
- Provider defaults: `/usr/share/n0metry/providers/<owner>.<pkg_group_name>/<pkg>/defaults.json`.
- Provider user overrides: `~/.local/share/n0metry/<owner>.<pkg_group_name>/<pkg>.json`.

Global settings are shared across compatible applications; provider settings remain scoped to one provider/category. Do not restore the old single precedence chain.

## D-012 — Settings and live updates

**Status:** Accepted

QML provider implementations expose their supported settings metadata through the agreed provider contract. The N0metry settings application discovers those options and generates suitable controls. The Linux host/configuration service validates changes, handles schema migration, and propagates live updates to compatible application engines.

## D-013 — Geometry direction

**Status:** Accepted mathematical direction; serialized implementation boundary clarified by D-132 (2026-12-26)

Geometry is vector-based and defined through mathematical shape/contour, curve, transform, topology, and offset semantics. Supported patterns include four-corner treatments, opposing-corner pairs, and slanted edges. The canonical chamfer/slant angle is 45 degrees. Notches are not part of this Geometry scope; the separate Frame concept is deferred.

Corner configuration includes power, one shared radius/extent size parameter, and smoothing. The exact cut/round endpoints, continuous morph, linear progression, circular arc, smoothing scope, join continuity, shared defaults, zero-radius behavior, and proportional constraints are recorded in the approved Geometry decisions. SVG remains a geometry interchange option where equivalence can be established. The old engine-owned serialized path/output model is not a public application/provider ABI; QML provider representation and its internal construction strategy are implementation contracts to be established later. Oversized geometry is automatically constrained proportionally and must remain valid.

The owner-approved padding-aware inner-corner-radius rule is:

~~~text
innerRadius = clamp(outerRadius - padding, outerRadius / 2, outerRadius)
~~~

Detailed vector syntax, curve mathematics, scaling, and path/edge contracts remain to be specified.

## D-014 — Visual direction

**Status:** Accepted

Functional-first, minimal but recognizably Sci-Fi, familiar, readable, and customizable. Both light and dark appearances are first-class. Geometry and appearance must remain uniform across compatible applications.

## D-015 — Color engine scope

**Status:** Superseded as an active V1 provider direction by D-098, D-100, and D-102–D-104 (2026-12-20); retained as historical context

Historical direction: V1 was previously explored as two generation modes, N0ir single-seed and Prism dual-seed. Subsequent owner-directed work selected OKLCH/N0ir as the built-in V1 default. Prism's dual-seed prototype is not a current built-in provider requirement. The durable mathematical principles remain: Color generation belongs to the active Color provider, source inputs are transformed into semantic roles, Chroma and Contrast are separate controls, and wallpaper-driven dynamic generation is V2. D-102–D-104 define the current N0ir V1 algorithm and defaults. D-127's JavaScript/JSON provider API is a superseded historical interface; the QML Theme/Color facade and provider object contract are established in the current migration.

## D-016 — Accessibility

**Status:** Accepted

Accessibility is mandatory. WCAG 2.2 AA is the baseline for applicable contrast and interaction requirements, supplemented by desktop-specific accessibility requirements.

## D-017 — Performance controls

**Status:** Accepted

Performance settings control rendering restrictions and quality (for example blur passes/quality, shadow quality, glow resolution, and effect limits). N0metry will not define named Lightweight/Balanced/Visual performance presets as the primary model. Users can enable or disable supported effects individually.

## D-018 — Extensibility and canonical changes

**Status:** Accepted

Community creators may develop compatible skins and providers using existing contracts. New canonical primitives, public QML API/provider properties, or Design Laws must be proposed and reviewed through a pull request. Prefer extending existing abstractions over duplicating them.

## D-019 — Renderer separation

**Status:** Superseded as an active architecture by D-131/D-132 (2026-12-26); retained as historical context

Historical direction separated a provider compiler from platform renderers consuming a serialized output. The active V1 runtime is Linux desktop + Qt Quick/QML: N0metry selects and wires QML provider objects/types/Components behind stable facades, and Qt Quick performs rendering. There is no generic renderer adapter or Web renderer contract.

## D-020 — Deferred work

**Status:** Superseded as a Web-runtime roadmap item by D-131/D-132 (2026-12-26); wallpaper-driven Color extraction remains deferred

A Web implementation is not a planned N0metry runtime target. The project does not define a browser host or Web renderer. Wallpaper-driven Color extraction/advanced dynamic Color remains separately deferred as future Color work; that deferral does not imply a Web runtime.

## D-021 — Canonical provider responsibility and N0metry-owned contracts

**Status:** Superseded as a JavaScript/JSON output contract by D-131/D-132; underlying ownership principle retained

The old decision required provider roots to return typed Engine-owned category values through a JavaScript API. That execution/output mechanism is superseded. Its durable principle remains: N0metry owns canonical meanings, public component/provider contracts and category responsibilities; providers implement their category through actual QML types, objects and Components and MUST NOT redefine canonical roles, component semantics, or cross-category ownership. The public QML object/property contracts are defined in the numbered migration steps.

## D-022 — Provider dependency changes and QML runtime lifecycle

**Status:** Superseded as an incremental compilation/cache contract by D-131/D-132; dependency principle retained

The former rule described invalidating compiled category JSON outputs. That mechanism is not part of the active runtime. The dependency principle remains: provider dependencies MUST be explicit and acyclic, and a change to an active provider, declared dependency, version, or relevant provider setting MUST be considered by the QML runtime when determining whether its loaded object composition remains valid. Exact reload/replacement/invalidation behavior and cache policy are defined in the QML runtime/provider lifecycle step.

## D-023 — Initial ruler-and-compass logo concept

**Status:** Superseded / Rejected

The initial concept used a ruler and compass to form the N. The owner explicitly rejected this design and requested a new, more intentional geometric N while retaining the monitor concept. The ruler-and-compass motif MUST NOT be reintroduced.

## D-024 — High-level design principles

**Status:** Accepted; framework-independence scope clarified by D-132 (2026-12-26)

N0metry is functional-first, system-wide coherent, abstraction-first, modular, accessible by design, performance-aware, deterministic, and safely extensible. Mathematical/semantic Design Laws remain implementation-independent wherever meaningful; the runtime and public component API are intentionally Linux/Qt Quick/QML-dependent. Global configuration is shared across compatible applications, with provider settings kept separate. Detailed visual-domain specifications must follow these principles.

## D-025 — N0metry brand palette

**Status:** Accepted

Use the exact N0ctane theme color values from n0ct.config.mjs in the Starlight-N0ct project. The dark brand gradient uses #00E5FF, #8C42FF, and #F25CFF; dark surfaces use #0B0D17 and #131626. The corresponding light palette is recorded in N0METRY-MASTER-PLAN.md. Do not invent a competing brand palette.

## D-026 — Interlocking-rail logo proposal

**Status:** Superseded / Rejected

The proposal using three interlocking rails and a central convergence node was not approved. It must not be treated as the current logo direction.

## D-027 — Master plan as comprehensive handover source

**Status:** Accepted

N0METRY-MASTER-PLAN.md is the comprehensive project-context and handover document. Future agents MUST read it before starting work. Human-friendly normative documents will be refined from this master plan after the owner reviews the consolidated vision and planning.


## D-028 — Yellow minimal-tech engineering logo direction

**Status:** Agreed direction; exact artwork and palette open

The owner requests a logo inspired by the Starlight-N0ct favicon/logo, with a minimal-tech, engineering-oriented construction. The letterform must read as a conventional upright capital N: two vertical stems connected by a diagonal descending from upper-left to lower-right. Mirrored, reversed, M-like, ribbon-like, or ambiguous N forms are rejected. Geometric construction may use circles, grids, alignment guides, and precise intersections. The direction is yellow-forward and intended to speak to **FELLOW ENGINEERS**.

Retain two SVG variants: a full monitor lockup and a matching standalone N for the favicon. The favicon must have an opaque background. Exact yellow token(s), background treatment, final construction details, and whether “FELLOW ENGINEERS” is a tagline or supporting descriptor remain open for owner input. Existing rejected marks must not be presented as approved.

## D-029 — Branch-and-PR workflow is mandatory by default

**Status:** Accepted

All routine repository work must happen on a dedicated working branch and be delivered through a pull request. Agents must never commit directly to `main` or another default/protected branch unless the owner explicitly authorizes direct work on that branch for the specific task. Before creating a branch, agents must fetch the latest base-branch head and use that exact commit. When the owner asks to continue an existing PR, work must continue on that PR's branch; agents must not open a replacement PR unnecessarily. Agents must not merge or close a PR without explicit owner authorization.

PR #3 recorded this workflow in `AGENTS.md` and was merged into `main` at `c0bc316f1f78fc18837a3e191d461bd97a421690` on 2026-12-16.

## D-030 — Design Principles baseline approved

**Status:** Accepted

The owner approved the framework-independent Design Principles baseline on 2026-12-16. The principles document is an approved foundation for the detailed V1 design-law domains; it is not a draft awaiting approval.

## D-031 — N0metry Unit (`nu`) as the canonical dimensional reference

**Status:** Accepted (owner approval: 2026-12-16)

The canonical renderer-independent dimensional unit is the N0metry Unit (`nu`). One `nu` has the nominal magnitude of one screen reference pixel. It is a visual-angle reference and is not a physical device pixel or a promise of fixed physical size on every display.

V1 Qt Quick and Quickshell renderers map `nu` to their baseline device-independent logical coordinate space. A future web renderer may map it to a CSS reference pixel. Each renderer remains responsible for translating the shared logical dimension into its own display/device coordinate system exactly once.

Fractional `nu` values are permitted. Layout and vector calculations should preserve fractional values until a renderer requires pixel alignment.

This decision selects the unit only. It does not approve the spacing scale, density multipliers, token assignments, global UI-scale range, text-scale range, or layout rules; those are separate proposals below.

Rationale references:
- W3C, [CSS Values and Units — Absolute Lengths](https://www.w3.org/TR/css-values-4/#absolute-lengths).
- Qt, [High DPI](https://doc.qt.io/qt-6/highdpi.html).

## D-032 — 4-`nu` spacing rhythm with 2-`nu` half-step

**Status:** Accepted (owner approval: 2026-12-17)

The owner approved a primary spacing increment of 4 `nu` with a 2 `nu` half-step. The approved shared spacing values are 0, 2, 4, 6, 8, 12, 16, 20, 24, 32, 40, 48, 64, 80, 96, and 128 `nu`. Numeric token suffixes represent their nominal `nu` value (for example, `space-16`), while semantic aliases map component roles to those base values.

A 1-`nu` or fractional correction remains permitted for optical alignment or a measured geometric requirement but is not a second general-purpose spacing grid. This approved spacing scale applies to ordinary layout spacing, not every geometry, stroke, icon, or effect dimension.

## D-033 — Role-scoped density mapping

**Status:** Accepted (owner approval: 2026-12-17)

The owner approved three global density modes with these factors: Compact = 0.875, Comfortable = 1.000, Spacious = 1.125. Comfortable is the approved default.

Density applies only to explicitly designated roles such as gaps, padding, insets, list/menu/table row spacing, and preferred control extents. It does not scale typography, minimum accessible interaction targets, focus-indicator minima, stroke widths, corner radii/extents, icon glyph proportions, or effect quality. Hard accessibility minima remain in force regardless of density.

## D-034 — Separate global UI scale and text scale

**Status:** Accepted (owner approval: 2026-12-17)

The owner approved a global UI-scale control with a 100% default, a range of 75%–200%, and 5-percentage-point steps. It scales N0metry-authored dimensional values and baseline typography metrics across all compatible applications.

The owner approved a separate text-scale control with a 100% default, a range of 100%–200%, and 5-percentage-point steps. It enlarges resolved text metrics without replacing font-family or role-size customization.

The approved composition applies global UI scale once, then role-scoped density to eligible non-text dimensions or text scale to text metrics, then resolves intrinsic/preferred dimensions and hard constraints, and finally converts the logical result through the renderer/display adapter. Display conversion is not another N0metry UI-scale multiplier. Platform-specific integration details remain open.

## D-035 — Content-first constrained layout behavior

**Status:** Accepted (owner approval: 2026-12-17)

The owner approved the following response to insufficient layout space: reflow/wrap content; use an explicitly designed alternate composition; scroll the relevant region; and collapse only secondary non-essential content through a discoverable control. Essential content and actions must not be silently clipped, removed, or reduced below applicable text/interaction minima merely to fit.

Responsive transitions should follow content-fit and component constraints rather than a universal set of device breakpoints. Exact algorithms and thresholds remain open.


## D-036 — Typed design-token architecture

**Status:** Accepted (owner approval: 2026-12-17)

The owner approved one specification-owned, typed token vocabulary across all N0metry-compatible applications. The model distinguishes foundation tokens, semantic tokens, component-role aliases, and resolved values. Token contracts own stable identifiers, meanings, types, units, constraints, provenance, and derivation/deprecation rules. Providers supply values only through their category contracts; they do not mint or redefine canonical meanings. Alias and derived-token references must be acyclic. Exact identifier grammar, catalogue, serialization, and metadata remain open.

## D-037 — Token naming and resolution model

**Status:** Accepted (owner approval: 2026-12-17)

The owner approved stable, semantic, domain-namespaced token identifiers, with explicit types and units. The identifier form is n0.<domain>.<family>.<role>[.<state>]; numeric scale entries may retain concise forms such as space-16. The approved resolution chain is layer defaults → system configuration → user configuration, followed by typed validation, alias/derived-value resolution, domain-owned transforms, cross-token/accessibility validation, and publication of one immutable resolved generation. The exact spelling, serialization, and provenance fields remain open.

## D-038 — Provider package and source boundary

**Status:** Source-language and file-layout portions superseded by D-119–D-120; packaging remains deferred

The owner approved treating each category-layer implementation as an inspectable source unit that may use helper modules, machine-readable settings metadata, assets, and declared category dependencies. The current provider source language is JavaScript ECMAScript modules; provider TypeScript may be transpiled before loading. Source is executed only within the central compilation boundary. Category-layer output is typed, declarative, and category-scoped; renderers never execute provider roots. Archive/manifest, provider grouping, installation/distribution, and lifecycle procedures remain deliberately deferred.


## D-039 — Explicit acyclic provider dependencies

**Status:** Accepted (owner approval: 2026-12-17)

The owner approved that every cross-category provider dependency be explicit, declared through N0metry's public provider contract, and version-compatible. A provider MUST NOT import another provider category's private source or hidden state. The dependency graph MUST be acyclic. The current semantic responsibility direction remains: the specification-owned Surface role vocabulary is shared meaning; Geometry defines role regions; Material paints those regions and may consume Color values; Effects may consume declared Geometry, Material, and Color capabilities. Exact QML metadata/object references and compatibility fields are finalized in the provider contract step. Additional dependency edges require explicit review. Surface itself is not a provider category.

## D-040 — V1 semantic color derivation model

**Status:** Accepted direction (owner approval: 2026-12-17); exact formulas open

The owner approved a small source-input surface and derived semantic palettes for both light and dark modes. The V1 generation modes are N0ir (one saturated accent seed) and Prism (two saturated seeds), with chroma-black neutral/surface families and deterministic component variation/gradients. The semantic role families include background, surface, text, icon, border, action, focus, selection, status, and overlay. The owner-established target remains approximately 10–15 user-facing color inputs/calculation controls at most. Exact seeds, roles, formulas, and defaults remain open. Wallpaper-driven palette extraction remains V2.

## D-041 — Perceptual color processing and contrast validation

**Status:** Accepted direction (owner approval: 2026-12-17); exact algorithms open

The owner approved a perceptually oriented color-processing direction such as OKLab/OKLCH for palette derivation, an sRGB minimum interoperability baseline, and deliberate output gamut mapping. Applicable WCAG 2.2 AA text and non-text contrast requirements must be validated for semantic pairings and relevant states, including the final composed result where transparency applies. Color must not be the sole means of conveying essential state. Exact color-space, interpolation, contrast-correction, alpha, and gamut algorithms remain open. References: W3C CSS Color Module Level 4 and WCAG 2.2.

## D-042 — Atomic resolved-generation publication

**Status:** Accepted (owner approval: 2026-12-17); Engine recovery mechanics open

Provider or configuration failure MUST never publish a partially validated visual generation. A new generation becomes visible only after all required active-provider outputs and cross-domain constraints pass validation. The previous known-good generation MUST remain usable when composition fails. Exact rollback, notification, and recovery mechanics are deferred to Engine design.

## D-043 — Corner power and radius semantics

**Status:** Superseded for active Geometry construction (historical context retained; D-067, 2026-12-17)

A corner uses one shared corner radius/extent size parameter. Corner power selects the form: 0 = cut/chamfered, 1 = rounded/circular, and intermediate values produce forms between those endpoints. The same radius/extent controls the cut's chamfer span or the rounded corner's radius. Power selects character; radius selects size. The padding-aware inner-corner rule is:

~~~text
innerRadius = clamp(outerRadius - padding, outerRadius / 2, outerRadius)
~~~

Exact interpolation and curve/smoothing mathematics remain open.

## D-044 — V1 palette-generation modes: N0ir and Prism

**Status:** Historical direction; superseded for the current Visualizer experiment by D-100 (2026-12-19)

The earlier V1 proposal named two independent Color layers, N0ir and Prism. The owner later requested four experimental layers that each accept a single seed. This historical proposal is retained for traceability but is no longer the active four-layer Visualizer lineup.

## D-045 — Fully saturated source seeds and mathematical palette derivation

**Status:** Accepted (owner approval: 2026-12-17)

All user-supplied palette seeds MUST be 100%-saturation source colors. The seeds are chromatic anchors, not final component colors. The Color Provider mathematically derives all remaining semantic colors, neutral/chroma-black values, component variations, gradients, foregrounds, and interaction states. The exact seed-picker representation and in-gamut normalization remain technical details.

## D-046 — Separate chroma strength from contrast

**Status:** Accepted direction (owner approval: 2026-12-17); exact control ranges open

Contrast establishes the semantic role's neutral/base lightness first. Chroma then interpolates from that shade toward the layer's normal seed-hued saturation target without changing role-base lightness. These stages MUST remain independent; neither may be used as a substitute for the other. Neon is separately defined by D-097. Applicable accessibility contrast requirements remain mandatory.

## D-047 — Continuous corner-power morph from cut to round

**Status:** Accepted (owner approval: 2026-12-17)

Corner power is a normalized continuous control in the interval \([0,1]\). It morphs one corner profile progressively from the exact cut/chamfered endpoint at 0 to the exact rounded/circular endpoint at 1. Intermediate values MUST produce intermediate geometry along that same morph. Changing power MUST NOT switch between discrete presets or introduce abrupt/discontinuous jumps in the corner outline.

Corner radius/extent remains the single size parameter at every power value. It MUST NOT be reinterpreted as a separate cut-depth input or replaced with another size input as the profile changes. Smoothing remains a separate parameter governing the transition between the corner and adjoining segments.

The continuous behavior and endpoint requirements were approved in D-047. D-048 and D-049 subsequently fixed the linear progression parameter (t = power) and exact circular endpoint. Intermediate path/control-point construction and detailed join-continuity validation remain open.

## D-048 — Canonical linear corner-power progression

**Status:** Accepted (owner approval: 2026-12-17)

Corner power is governed by one canonical N0metry rule shared identically by every Geometry Provider. The morph parameter is the power value itself, \(t=P_c\). Progression is linear: equal power changes represent equal changes in the canonical morph parameter. No easing, nonlinear remapping, or provider-specific response curve is permitted. The exact construction of intermediate path geometry must preserve this parameterization and the approved endpoint shapes.

## D-049 — Exact circular rounded-corner endpoint

**Status:** Accepted (owner approval: 2026-12-17)

At corner power 1, the rounded endpoint is an exact circular arc. For a 90-degree corner, it MUST be an exact quarter-circle whose radius is the shared corner radius/extent. A polygonal approximation or a merely circular-looking Bezier is not the canonical endpoint. The intermediate profile construction remains subject to D-048.

## D-050 — Smoothing scope and global configuration

**Status:** Accepted (owner approval: 2026-12-17); exact range/curve open

Smoothing controls only the join/blend between a corner treatment and its adjoining edges. It MUST NOT alter corner power, remap the corner morph, or change the meaning of radius/extent. One system-wide smoothing default applies across compatible applications, with explicit canonical semantic-role overrides where required. Providers consume the resolved value and MUST NOT silently substitute a provider-local default. The exact value range, response curve, and geometric construction remain open.

## D-051 — Corner-join continuity requirement

**Status:** Accepted direction (owner approval: 2026-12-17)

Corner-to-edge joins MUST be curvature-continuous (G2) wherever geometrically feasible. Where a valid G2 construction cannot be achieved without violating the canonical profile or producing invalid geometry, at least tangent continuity (G1) is required. A conforming provider MUST NOT produce a visible tangent kink. Exact feasibility tests and validation tolerances remain open.

## D-052 — Shared corner settings within a shape pattern

**Status:** Accepted (owner approval: 2026-12-17)

By default, all corners belonging to the same selected shape pattern share the same radius/extent, corner power, and smoothing value. This preserves the selected pattern's visual symmetry. Any exception must be an explicit, standardized shape-role or profile rule; providers MUST NOT introduce incidental per-corner variation. The exact override mechanism remains part of the canonical profile contract.

## D-053 — Automatic proportional constraints for oversized geometry

**Status:** Accepted direction (owner approval: 2026-12-17); exact bound calculation open

Requested corner radii/extents and custom profile features MUST be automatically constrained when they exceed the valid local bounds of their shape. Constraint resolution MUST preserve relative proportions, preserve shared pattern values, prevent self-intersections and feature collisions, and MUST NOT independently clip or distort one side. The exact maximum-bound calculation and proportional reduction factor remain open.

## D-054 — Zero radius/extent means an exact sharp corner

**Status:** Accepted (owner approval: 2026-12-17)

A corner radius/extent of zero produces an exact sharp 90-degree corner with no chamfer, rounding, or smoothed corner treatment. A provider MUST NOT silently substitute a non-zero minimum. Corner power has no visible effect while radius/extent is zero.

## D-055 — Canonical Geometry shape and path semantics

**Status:** Superseded as an engine-owned serialized shape/path API by D-131/D-132; approved mathematical shape/path meanings retained in the Geometry Design Law

The earlier direction proposed a renderer-independent, Engine-owned serialized shape/path model with typed edge/corner records. That representation is not a public provider or application ABI. The durable rule remains that a shape has well-defined contour, path-segment, coordinate, transform and topology semantics; implementations MUST preserve those meanings and MUST NOT redefine canonical primitives. SVG may be used as an interchange format only where mathematical equivalence is established. The QML Geometry provider's internal representation, property schema, and Qt Quick rendering strategy are finalized in later migration steps.

## D-056 — Notches as Geometry edge features

**Status:** Superseded (owner clarification: 2026-12-17)

The earlier proposal to define notches as standardized Geometry edge features is withdrawn. Notch behavior MUST NOT be specified as part of the Geometry path model. The owner has reserved Frame as a separate future design concept; its scope and behavior are not yet defined.

## D-057 — Custom Geometry profiles conform to canonical laws

**Status:** Accepted mathematical/provider-conformance rule; serialized representation clarified by D-131/D-132

Geometry providers MAY define custom shape profiles and edge arrangements. Custom profiles MUST preserve canonical coordinates, dimensions, corner interpolation, circular endpoints, smoothing semantics, join continuity, contour validity, proportional constraints, and all applicable Geometry Design Laws. The internal QML representation is not prescribed. Providers MUST NOT redefine canonical geometry laws or expose provider-private path conventions through the public QML API.

## D-058 — Frame is separate from Geometry; notch proposal withdrawn

**Status:** Accepted clarification (2026-12-17); Frame design deferred

The owner withdrew the earlier notch-feature direction. Notches are not part of the current Geometry path/edge model and MUST NOT be designed into this Geometry specification. Frame is a separate concept that will receive its own future design discussion. Its purpose, structure, provider/domain ownership, and relationship to Geometry remain intentionally undefined until that discussion. D-056 is superseded.

## D-059 — Shape-local coordinate units

**Status:** Accepted (owner approval: 2026-12-17)

All canonical Geometry path coordinates, points, control points, radii, and dimensional path parameters MUST use shape-local N0metry Units (nu). They are not device pixels or arbitrary renderer-native units. Fractional nu values remain permitted under the shared dimensional precision rules.

## D-060 — Canonical shape coordinate orientation

**Status:** Accepted (owner approval: 2026-12-17)

The canonical shape-local coordinate origin is at the top-left. The positive X axis points right, and the positive Y axis points downward. Every QML Geometry implementation MUST preserve this orientation. The exact QML property and internal storage representation are defined in the provider/API steps.

## D-061 — Canonical path-segment mathematical vocabulary

**Status:** Accepted semantic path vocabulary; serialized command/record model superseded by D-131/D-132

The Geometry laws define the mathematical meaning of move, line, quadratic/cubic Bezier, elliptical-arc, and close operations. QML-facing input MAY provide shorthand such as horizontal/vertical lines or smooth Bezier commands where useful, but equivalent inputs MUST produce the same mathematical geometry. SVG path strings MAY be used for interchange only where equivalence is reliable. No typed Engine-owned command array or serialized canonical path model is required.

## D-062 — Closed contours, stroke-only open paths, and winding

**Status:** Accepted (owner approval: 2026-12-17)

Filled shapes MUST be mathematically closed. Open paths MAY be used only for explicitly defined stroke-only semantic roles. Compound shapes MAY contain multiple contours and internal holes. Outer contours MUST wind clockwise and internal hole contours counter-clockwise in the canonical top-left-origin, positive-Y-down coordinate system. The canonical fill rule is non-zero winding; QML representation/serialization is an implementation detail.

## D-063 — Multiple contours and internal holes

**Status:** Accepted (owner approval: 2026-12-17)

The canonical shape/path model MUST support multiple contours within one shape, including internal holes/cutouts. Hole contours are part of the same compound shape result, not detached overlay shapes. Their winding follows D-062. Exact limits on contour count and nesting depth remain open.

## D-064 — True inward normal offsets for inner paths

**Status:** Accepted and refined by D-067–D-069 (owner approval: 2026-12-17)

Inner paths MUST be derived using true inward parallel offsets of their source boundaries. The offset direction at each regular boundary point is perpendicular to the local tangent, along the inward normal, rather than an axis-aligned coordinate subtraction. Corner intersections MUST be resolved by trimming the actual offset curves, not by adding an unrelated join treatment. Concave self-intersections MUST be resolved into valid contour topology where mathematically possible; otherwise the candidate geometry is rejected. An oversized inset is proportionally constrained to the largest valid value. A hole contour is removed only when the mathematical offset closes it. D-043's earlier scalar clamp is historical only and is not active in Geometry construction.

## D-065 — Default stroke alignment

**Status:** Accepted (owner approval: 2026-12-17)

Strokes/borders are centered on the shape boundary by default. An explicitly defined canonical semantic role MAY request inside or outside alignment. The exact role catalogue and renderer mapping remain open.

## D-066 — Reject invalid Geometry output atomically

**Status:** Accepted (owner approval: 2026-12-17)

Invalid custom shape/path geometry MUST be rejected before it is exposed as a valid QML component result. This includes malformed or unsupported geometry input, impossible contour topology, invalid compound-contour winding/fill results, and an offset that cannot be resolved into valid geometry after the approved constraints are applied. An implementation MUST NOT silently skip an invalid contour or expose a partially constructed shape as valid. Provider activation, facade replacement, and last-known-good object lifetime are defined by the later QML runtime lifecycle step. Diagnostics SHOULD identify the invalid shape/contour and the violated mathematical or public QML contract.


## D-067 — Retire the scalar inner-radius clamp from active Geometry

**Status:** Accepted; supersedes active use of the D-043 scalar clamp (owner approval: 2026-12-17)

The earlier relationship innerRadius = clamp(outerRadius - padding, outerRadius / 2, outerRadius) is retained in D-043 as historical decision context only. It MUST NOT be used as an active Geometry rule, as a calculation for an inner corner, or as a clamp over the result of a true offset. Actual inner geometry, including any local corner curvature, MUST come from the true inward offset path.

## D-068 — True parallel-offset curves and corner intersections

**Status:** Accepted direction (owner approval: 2026-12-17); exact numerical construction/tolerances open

An inward offset MUST preserve the mathematically true parallel-offset relationship to its source boundary. At corner intersections, the offset curves MUST be resolved by intersection handling and trimming; Geometry MUST NOT add an unrelated round, bevel, miter, or corner treatment to make offset curves meet.

## D-069 — Inward-offset topology, inset bounds, and collapsing holes

**Status:** Accepted (owner approval: 2026-12-17); exact numerical algorithms open

If an inward offset creates self-intersections in concave regions, the resulting topology MUST be resolved into valid contours wherever mathematically possible. If no valid result remains, the candidate geometry MUST be rejected. If a requested inset exceeds valid local bounds, the effective inset MUST be proportionally reduced to the largest valid value and then validated. An internal hole contour MUST be removed only when the mathematical offset closes that hole; all other valid contours MUST be preserved.

## D-070 — Non-zero compound fill, nested contours, and local-bounds normalization

**Status:** Accepted (owner approval: 2026-12-17)

Compound filled shapes MUST use the non-zero winding fill rule. Each top-level outer contour MUST wind clockwise, immediate hole contours counter-clockwise, and nested islands clockwise, alternating direction at every nesting level. Any valid nesting depth is supported. The top-left of the complete outer shape bounds MUST be normalized to \((0,0)\), with geometry translated into that shape-local coordinate frame.

## D-071 — Canonical affine geometry transforms

**Status:** Accepted and refined by D-075–D-080 (owner approval: 2026-12-17); exact matrix/record schema open

The Geometry laws define affine-transform semantics for translation, scaling, rotation, and shear independently of Qt matrix APIs. The canonical convention uses column vectors and parent × local composition, so local transforms apply first. Negative scaling/reflection is permitted, followed by contour-winding normalization. Final bounds are normalized only after the complete transform stack, with the complete outer-bounds top-left at (0,0). Implementations MAY retain hierarchical transforms or flatten them internally only when the resulting geometry is mathematically equivalent. No transform-record or matrix-serialization schema is prescribed.

## D-072 — Full SVG-like elliptical arcs and geometry-only SVG interchange

**Status:** Accepted (owner approval: 2026-12-17); exact serialization/mapping open

An elliptical arc is mathematically defined by X/Y radii, axis rotation, large-arc selection, sweep direction, and endpoint. A QML-facing path input MAY expose these values directly or through an equivalent representation. SVG import/export MUST cover path geometry and compound contours only. SVG paint, styling, gradients, filters, masks, and Material semantics are outside the Geometry interchange contract. SVG path strings remain an interchange format, not the Design Law's canonical authority.

## D-073 — Geometry and Material stroke responsibility split

**Status:** Accepted and refined by D-088–D-090 (owner approval: 2026-12-17); stroke-width token and role catalogue open

Geometry owns the canonical shape boundary/path, cap and join geometry, frame/border/stroke-like regions, and stroke-alignment contract. Centered alignment is the default, with inside/outside alignment available only through explicit semantic roles. Material supplies paint for the Geometry coverage associated with the same canonical Surface role; Geometry MUST NOT define Color values, fills, gradients, textures, or other Material properties.

## D-074 — Shared proportional constraints use one common reduction factor

**Status:** Accepted (owner approval: 2026-12-17); exact bound calculation open

When geometry features exceed valid local bounds, the system MUST apply one common reduction factor to the smallest affected shared geometry group. All features in that group MUST be reduced together so relative proportions and shared values are preserved. The group MUST be no broader than necessary to preserve the affected shared relationship. This rule also applies when constraining an oversized inward inset to the largest valid value.


## D-075 — Preserve canonical path-segment meaning

**Status:** Superseded as a typed serialized path-record API by D-131/D-132; the mathematical segment meanings remain part of Geometry

The former proposal required typed serialized Move, Line, Bezier, Arc, and Close records. That data structure is not an application/provider ABI. The Geometry law retains the corresponding mathematical operation meanings and requires shorthand input to resolve equivalently. A QML implementation chooses its internal representation and MUST preserve curve geometry, endpoints, and closure semantics.

## D-076 — Preserve equivalent absolute and relative Geometry input

**Status:** Accepted mathematical input rule; compiled-record wording superseded by D-131/D-132

Geometry input MAY use absolute or relative path commands. Relative coordinates MUST be interpreted against the current point and produce the same mathematical shape as equivalent absolute coordinates, including Bezier control points and Arc endpoints in the applicable shape-local coordinate frame. A QML implementation MAY normalize its internal representation, but no serialized canonical command record or compilation boundary is prescribed.

## D-077 — Preserve affine transforms on shape/path groups

**Status:** Accepted (owner approval: 2026-12-17)

Canonical affine transforms MAY be represented hierarchically or flattened internally. Any representation MUST preserve the complete translation, scaling, rotation, and shear result and the approved parent/local composition order. Implementations MUST NOT flatten or approximate transforms in a way that changes the resulting geometry.

## D-078 — Parent/local affine-transform composition

**Status:** Accepted (owner approval: 2026-12-17)

The canonical affine convention uses column vectors. A composed transform is M_total = M_parent × M_local; the local transform is applied first, followed by its parent transform.

## D-079 — Reflection and transformed contour winding

**Status:** Accepted (owner approval: 2026-12-17)

Negative scaling MAY reflect Geometry. After the complete transform stack, contour winding MUST be normalized to the canonical direction while preserving each contour's outer, hole, or nested-island role. The chosen implementation representation MUST NOT change topology or orientation semantics.

## D-080 — Normalize bounds after the complete transform stack

**Status:** Accepted (owner approval: 2026-12-17)

The final bounds of the entire transformed compound shape MUST be calculated after the complete transform stack. The top-left of those final outer bounds MUST be placed at (0,0). This is a mathematical result requirement; whether an implementation performs the translation as a parent transform or applies it to internal coordinates is not prescribed.

## D-081 — Explicit closure for filled contours

**Status:** Accepted (owner approval: 2026-12-17)

Every filled contour MUST be mathematically closed. An implementation MUST NOT silently interpret an open contour as a valid filled closed region. Open paths MAY be used only for explicitly designated stroke-only roles. No specific Close record representation is prescribed.

## D-082 — Elliptical-arc zero and negative radii

**Status:** Accepted (owner approval: 2026-12-17)

An elliptical arc with either radius exactly zero MUST resolve to a straight Line segment to its endpoint. Negative radii are invalid and MUST be rejected; they MUST NOT be silently converted to positive values or clamped.

## D-083 — Exact and adaptive representations for offset curves

**Status:** Accepted direction (owner approval: 2026-12-17); numeric tolerance values open

True offset curves MUST retain exact analytic representations wherever they can be expressed by the canonical geometry model. Otherwise, they MUST be represented with adaptive curve approximation constrained by a geometric maximum-deviation error bound measured in N0metry Units (nu).

## D-084 — Absolute and scale-relative offset approximation bounds

**Status:** Accepted direction (owner approval: 2026-12-17); numeric values and combination rule open

The maximum-deviation bound for adaptive offset approximation MUST contain both an absolute error component and a scale-relative component, measured in nu. Exact numeric values, reference scale, and the rule combining the two components remain open.

## D-085 — Inward offsets move every boundary toward filled space

**Status:** Accepted (owner approval: 2026-12-17)

The inward offset direction is always toward the filled region of a compound shape. Outer boundaries contract into the filled shape; hole boundaries expand into their holes. This rule applies consistently to every boundary in the compound shape.

## D-086 — Resolve self-intersecting offsets by region classification

**Status:** Accepted (owner approval: 2026-12-17)

Self-intersections created by offsetting MUST be split into regions. The resulting regions MUST be classified using the canonical non-zero winding fill rule, and valid resulting boundaries MUST be reconstructed from that classification. Reject the candidate only when no valid region remains.

## D-087 — Preserve disconnected offset components

**Status:** Accepted (owner approval: 2026-12-17)

If a valid inset produces multiple disconnected, non-empty filled components, every component MUST be preserved as an additional outer contour in the same compound shape. No valid component may be discarded merely because it is smaller than another.

## D-088 — Geometry owns stroke caps and joins

**Status:** Accepted (owner approval: 2026-12-17)

Geometry owns stroke cap and join shape construction, alignment, and the path/region boundary to which paint applies. Material supplies paint for the corresponding Geometry region associated with its canonical Surface role.

## D-089 — V1 line-cap styles

**Status:** Accepted (owner approval: 2026-12-17)

V1 Geometry MUST support butt, square, and round line caps.

## D-090 — V1 stroke-join styles and bounded miter

**Status:** Accepted (owner approval: 2026-12-17); numeric miter-limit and over-limit fallback details open

V1 Geometry MUST support miter, bevel, and round stroke joins. Miter joins MUST use a finite bounded miter limit and MUST NOT generate unbounded spikes. The numeric limit, its range, and exact over-limit fallback behavior remain open. These are stroke-join semantics only; they MUST NOT alter true offset-curve intersection behavior.

## D-091 — Diagnose ignored SVG styling during geometry import

**Status:** Accepted (owner approval: 2026-12-17); diagnostic schema open

Geometry-only SVG import MUST ignore paint, Material, and styling attributes. An importer SHOULD emit actionable diagnostics identifying ignored non-geometry data. Such attributes MUST NOT become opaque Geometry metadata or be imported as Material paint or Surface-role values through the Geometry contract.

## D-092 — Reject SVG imports with unsupported geometry when conversion is not equivalent

**Status:** Accepted (owner approval: 2026-12-17); equivalence criteria and diagnostic schema open

An unsupported SVG geometry element or command MAY be converted only when equivalence to the canonical Geometry model is reliable. Otherwise, the import MUST be rejected with a clear diagnostic. Unsupported geometry MUST NOT be silently skipped or approximated without an approved equivalence-preserving conversion, and a partial import MUST NOT be published.

## D-093 — V1 Material paint scope

**Status:** Accepted (owner approval: 2026-12-17); category terminology updated by D-109

The V1 Material category MUST support solid paint, transparent/no-fill, translucent paint, and gradient paint. Glass/frosted materials are deferred and MUST NOT be treated as a V1 requirement.

This decision approves the required Material paint capabilities only. It does not approve a particular Material record schema, gradient subtype, interpolation color space, opacity ownership, compositing operator, paint-expression composition model, shader implementation, capability record, or numeric precision/tolerance. Surface is the separate, fixed semantic role vocabulary defined by D-109; it is not a provider category.

## D-094 — Owner-supplied N0metry logo artwork and transparent outer canvas

**Status:** Accepted (explicit owner direction: 2026-12-18)

The owner-supplied square N0metry SVG is the canonical logo artwork for all repository brand placements, including the README, Starlight header, documentation homepage, and favicon. The full-canvas background outside the rounded gradient frame MUST be removed so the outer canvas is transparent. The dark background inside the rounded gradient tile MUST remain opaque. The supplied gradient frame, construction grid, geometric N, and other artwork MUST be preserved. The same SVG artwork is used for all placements; no separate monitor lockup or alternate standalone logo is required unless the owner explicitly requests one.

## D-095 — Color calculations belong to the active Color layer

**Status:** Accepted (explicit owner direction: 2026-12-19)

Color calculation algorithms MUST belong to the selected Color provider/layer, not be hard-coded into the N0metry Engine. N0metry supplies **N0ir** as its built-in default Color provider; N0ir implements the locked OKLCH calculation defined by D-102–D-104. Developers MAY replace N0ir with their own Color provider. The Engine owns the semantic Color output contract, validation, dependency handling, and publication; it MUST NOT own or silently substitute the provider's palette-generation mathematics.

## D-096 — Shared two-variant Color output contract

**Status:** Accepted for the built-in N0ir provider (D-104, 2026-12-20); output serialization details remain open

Every active Color layer MUST publish two calculated variants for every semantic color role so compatible components and surfaces can alternate between them deterministically.

- N0ir accepts one source seed. Variant 01 is **Expressive** (scale 1.00); Variant 02 is **Restrained** (scale 0.62). Both derive from the same seed using the locked N0ir role weights and response curves.
- The frozen N0ir V1 output contains 21 semantic roles, each with the same two-variant shape in both Light and Dark appearances.
- Third-party Color providers publish the same role meanings and two-variant output shape while retaining their own calculation identity and input contract.

The earlier N0ir/Prism and four-model experiments are historical. N0ir's exact role catalogue, tone maps, Chroma/Contrast weights, Neon curve, and sRGB gamut mapping are locked by D-102–D-104; token serialization/versioning and engine-owned catalogue evolution remain open.

## D-097 — Neon is a vibrance and luminosity control

**Status:** Accepted for canonical OKLCH V1 (owner direction: 2026-12-20); revised by D-103 for the 300% overdrive range.

The Color control surface distinguishes three independent stages:

- **Contrast** establishes the semantic role's base shade and tonal separation before seed chroma is introduced.
- **Chroma** interpolates from the neutral/grey role-base shade toward its normal saturated, seed-hued target at the same lightness.
- **Neon** advances toward the final tone's maximum usable sRGB chroma and adds a positive lightness lift weighted by chroma already present. The existing 100% Neon response is the canonical baseline. D-103 extends the control above 100 without changing that baseline.

Neon MUST NOT be treated as a lightness contrast curve where dark colors become darker and light colors become lighter. It MUST preserve hue as far as gamut mapping permits. It MUST NOT itself add halo, blur, bloom, or glow; those effects belong to the Effects layer. Near-neutral outputs SHOULD receive little or no Neon lift.

## D-098 — N0ir and Prism are independent Color layers

**Status:** Superseded for the active Visualizer lineup by D-100 (owner clarification: 2026-12-19)

N0ir and Prism were previously defined as two independent Color providers. They remain part of the historical design record, but the current experiment replaces that two-layer lineup with four independent single-seed algorithms. The shared-contract/independent-entry-point principle remains valid and is generalized in D-100.

## D-099 — Ordered Color rendering pipeline

**Status:** Locked V1 calculation order; coefficients and role values are frozen by D-102–D-104

The default N0metry Color-layer rendering pipeline is:

1. Resolve the semantic role's neutral/base shade for the selected light/dark appearance.
2. Apply **Contrast** to establish the role's lightness and tonal separation.
3. Apply **Chroma** by interpolating from the neutral role-base shade toward its seed-hued saturation target while preserving the role-base lightness.
4. Apply **Neon** by moving the chromatic output beyond Chroma's normal target toward its usable gamut limit and adding a positive chroma-weighted lightness lift.
5. Evaluate final semantic pairings and apply a minimal accessibility lightness correction only when a required contrast relationship would otherwise fail.

For the canonical OKLCH layer, a pure sRGB red seed resolves to approximately 29.23° OKLCH hue. The seed's HSL angle MUST NOT be reused as an OKLCH hue angle.

The final accessibility correction is a guard, not a second Contrast-generation stage. N0ir V1 uses the fixed OKLCH/Neon curves, sRGB gamut mapping, and WCAG targets specified in D-102–D-104.


## D-100 — Four independent single-seed Color experiments

**Status:** Historical comparison completed in PR #13; superseded as the active default by D-102 (owner selection: 2026-12-20)

The Visualizer comparison iteration implemented four single-seed experiments—OKLCH, HCT, HSLuv, and CIELAB—with separate calculation entry points and a shared semantic output contract. It was used to compare perceptual models, tone behavior, gamut mapping, and accessibility across representative hues.

The experiment is complete. Its HCT, HSLuv, and CIELAB modules and the four-option Visualizer control have been retired. OKLCH was selected as the canonical N0metry V1 default by D-102. The comparison's historical implementation and research remain recorded in Git history and the Color Perception & Readability page; they MUST NOT be represented as active default algorithms.

## D-101 — Fixed contrast thresholds and appearance-specific role tone maps

**Status:** Locked for N0ir V1 (D-104, 2026-12-20); exact role maps and WCAG validation are now specified.

Light and Dark appearances MUST use independently designed semantic role tone maps, not simple inversions. Contrast expands role tones away from the midpoint of the active layer's tone coordinate so light roles move lighter and dark roles move darker. Contrast MUST NOT change accessibility thresholds.

N0ir's fixed accessibility baseline is WCAG 2.2 AA: 4.5:1 for normal text and 3:1 for meaningful non-text UI information where the corresponding success criteria apply. Final pairings MUST be measured using sRGB relative luminance after the generated foreground and background colors have been resolved. A final layer-independent guard MAY make a minimal tone correction to meet a declared pairing. Failed/unreachable pairings MUST be reported, not silently passed.



## D-102 — OKLCH is the canonical N0metry V1 Color calculation space

**Status:** Accepted (explicit owner selection: 2026-12-20)

The owner selected **OKLCH** as the canonical default Color calculation space for N0metry V1. D-104 names **N0ir** as the built-in provider that implements it. The four-model comparison experiment is complete; the active Visualizer and built-in N0ir provider MUST use this locked OKLCH calculation. HCT, HSLuv, and CIELAB are no longer active bundled implementations. Custom third-party Color providers MAY use other models while satisfying the engine-owned semantic output contract.

The built-in N0ir provider MUST:

- Accept one sRGB seed and resolve its hue by converting that seed to OKLab/OKLCH. HSL/HSV hue angles MUST NOT be reused as OKLCH hue angles. Pure sRGB red `#FF0000` resolves to approximately 29.23° OKLCH hue.
- Publish two variants per semantic role: Expressive (variant scale 1.00) and Restrained (0.62).
- Resolve independent Light/Dark role-tone maps and apply role-weighted Contrast before introducing seed chroma.
- Use the canonical Chroma target: `C_normal = C_max × 0.78 × q^1.05`, where `q = Chroma × role weight × variant scale` in normalized 0–1 units.
- Use the canonical Neon headroom: `p = Neon × q`, interpolating from normal Chroma toward the final-tone maximum sRGB chroma. At Chroma 100 and Neon 100, the expressive primary action reaches that final in-gamut chroma boundary.
- Preserve the original Neon 100 output exactly. The control's baseline lift remains at most 0.012 OKLCH L; D-103 defines additional 100–300% overdrive with up to another 0.024 L, weighted by existing chroma. Neon MUST NOT behave like a global exposure/contrast curve or create glow/bloom.
- Apply role-specific Contrast influence. Neutral surfaces and text retain full Contrast response; chromatic identity roles use reduced influence so the global Contrast setting cannot wash saturated accents into pastel tones.
- Use hue-preserving OKLCH chroma reduction when mapping to sRGB, then validate declared foreground/background pairings against fixed WCAG targets.

The canonical action-primary base tone is L=0.607 in both Light and Dark, with Contrast influence 0.08; this preserves a high-chroma red's brightness while leaving most of the global Contrast response to neutrals and text. The Chroma factor (0.78), Contrast expansion coefficient (0.42), role weights/influences, and Neon lift cap (0.012) are the canonical V1 defaults. Any change to these published response curves requires an explicit Color-law revision, tests, and documentation update.



## D-103 — Neon 100 is the baseline; Neon overdrive extends to 300

**Status:** Accepted (explicit owner request: 2026-12-20)

The existing canonical Neon 100% effect MUST remain the exact baseline and MUST become the default Visualizer value. The Neon control range is extended from 0–100% to 0–300%:

- 0–100% scales the existing baseline response. At exactly 100%, the generated palette MUST remain byte-for-byte identical to the pre-D-103 output, including the red regression `#FF0905`.
- 100–300% introduces a separate, nonlinear overdrive. Define `n_overdrive = clamp((Neon − 100) / 200, 0, 1)^1.25`.
- The baseline chroma headroom and lightness response remain unchanged at 100%. Above 100%, additional progress fills more of the remaining role-specific sRGB chroma headroom.
- The existing baseline lightness term remains `0.012 × n_base × r`. Overdrive adds `0.024 × n_overdrive × r`, where `r = C_normal / C_max`. Thus the total coefficient can reach 0.036 OKLCH L at 300%, weighted by existing chroma.
- Neutral roles MUST receive no additional color or lightness merely because Neon is high. Role chroma weights still determine how visible overdrive is.
- The layer MUST continue preserving hue as far as the sRGB gamut permits. Neon remains a color/vibrance/luminosity parameter; it MUST NOT add blur, glow, bloom, or halo.
- The inspector and JSON export MUST distinguish baseline progress from overdrive progress and show the total lightness lift.

The 0–300 range and coefficients are canonical V1 defaults. Tests MUST verify exact backwards compatibility at 100%, increasing response above 100%, the 300% ceiling, neutral-role protection, and fixed accessibility pairings.

## D-104 — N0ir is the built-in default Color provider

**Status:** Accepted (explicit owner direction: 2026-12-20)

N0ir MUST be the built-in default Color provider supplied by N0metry V1. **N0ir is the provider identity; OKLCH is its internal calculation space.** The engine remains provider-agnostic and MUST NOT hard-code N0ir's generation mathematics.

N0ir V1 is locked to the following defaults and output contract:

- One fully saturated sRGB seed, default `#FF0000`.
- Dark appearance by default; both independently designed Light and Dark role maps MUST be generated.
- Chroma default 100%, valid input range 0–100%.
- Contrast default 100%, valid input range 0–100%.
- Neon default 100%, valid input range 0–300%; exactly 100% MUST preserve the existing baseline output.
- 21 frozen semantic roles: background.canvas; surface.base/raised/sunken/overlay; text.primary/secondary/muted; icon.primary/secondary/muted; border.subtle/strong; selection.background/foreground; action.primary; focus.ring; status.success/warning/danger/info.
- Two variants per role: Expressive scale 1.00 and Restrained scale 0.62.
- Exact role base tones, Chroma weights, Contrast influences, fixed status hues, Chroma/Neon formulas, gamut mapping, and WCAG guard are documented in `src/content/docs/design-laws/color.mdx`. The default palette snapshot in that document is a regression-tested build output, not a hand-authored palette.

The canonical default palette snapshot MUST remain deterministic for the same N0ir version, seed, appearance, Chroma, Contrast, Neon, and dependency inputs. Any change to its formulas, coefficients, role maps, role weights, default settings, or expected palette snapshot requires an explicit Color-law revision, updated regression tests, updated docs, and a provider version change.

Third-party Color providers MAY replace N0ir, but must preserve the engine-owned semantic output contract and applicable accessibility/failure reporting.

## D-105 — Typed and declarative Material semantics

**Status:** Accepted semantic/validation principle; JavaScript/JSON provider-output boundary superseded by D-131/D-132

Material paint is a typed, declarative semantic value with the approved fill kinds and a separate opacity meaning. The active QML Material provider and public QML API MUST use explicit supported value types and reject unknown or malformed paint values; arbitrary source/style strings or executable drawing code MUST NOT become public Material values.

The previous Engine-owned Material record and JSON-category output are superseded. The QML Material provider supplies actual QML properties/objects behind N0metry's stable facades; Qt Quick evaluates and draws them. The mathematical paint and validation requirements remain governed by the Materials Design Law.


## D-106 — Material paint orientation is selected by the owning component

**Status:** Accepted direction (explicit owner selection: 2026-12-20; component-ownership clarification: 2026-12-21); terminology aligned by D-109

The owning visual component associates a canonical Surface role's Geometry region with its Material definition and supplies the Material paint-orientation context. The component abstraction's final name and the exact field carrying this context are intentionally open.

- **Local orientation is the default.** Spatial Material paint orientation follows the owning component's local orientation. Rotating the component rotates its Geometry region and the orientation of spatially varying Material paint together.
- **Viewport-aligned orientation is explicitly selectable.** When selected, rotating the Geometry region MUST NOT rotate the Material paint orientation relative to the shared viewport axes. Geometry still rotates and acts as the shape/mask that clips the Material paint.
- **Material remains associated with the Surface role and component.** It is not an independently positioned object or a stationary viewport-sized field. The component's movement carries the Material association with it; the selected mode changes orientation behavior, not role identity or shape coverage.
- **This is a component-level policy, not a per-gradient setting.** There is no separate Gradient layer/provider/object. A linear gradient is one Material paint mode. Under the current baseline, orientation policy is observable for linear-gradient direction; solid paint and transparent/no-fill have no visible orientation difference.
- For linear-gradient paint, its start anchor, sample coordinates, sampling domain, and normalized interpolation parameter remain component-relative in both modes. Viewport alignment changes only the direction's orientation reference; the renderer resolves that direction into the component-local sampling basis for evaluation.
- D-116 later settles the complete-transform rule: Local orientation follows the component's full affine transform, including scale, shear, and reflection; viewport-aligned orientation preserves viewport-referenced field direction/axes while retaining component-relative anchoring. A singular transform that prevents the required inverse conversion produces a diagnostic. Exact typed context fields and serialization remain open.

The renderer handoff must receive the component-supplied Material orientation context and Geometry transform context without Material independently applying or mutating the Geometry transform stack. D-116 now fixes the full-affine semantics and singular-transform behavior; only the exact typed field/serialization remains open. Renderers MUST NOT silently substitute one orientation mode for the other.

## D-107 — V1 linear gradients support linear-light RGB and OKLab interpolation

**Status:** Accepted (explicit owner selection: 2026-12-20); terminology aligned by D-109

V1 linear-gradient paint MUST support both linear-light RGB and OKLab stop-color interpolation.

- **Linear-light RGB is the default.** A linear gradient with no explicit interpolation-space selection MUST interpolate its resolved stop colors in linear-light RGB.
- **OKLab is an explicit option.** A linear gradient MAY select OKLab interpolation when a perceptually oriented transition is desired. The selection applies to that gradient and MUST be explicit in its declared behavior.
- Stop Color inputs MUST be resolved and validated before interpolation. The inputs may be semantic Color token references or typed literal Color values as allowed by D-108.
- Alpha MUST be interpolated consistently with the chosen color space. For premultiplied interpolation, premultiplication and unpremultiplication MUST occur in the selected interpolation space. The unassociated result MUST then be converted to the compositor's linear-light working RGB before compositing.
- Renderers MUST NOT silently select different interpolation spaces. Supported renderer paths MUST produce equivalent results within the declared conformance tolerance.

OKLab interpolation here is a Material gradient operation only. It does not replace or modify N0ir's locked OKLCH palette-generation calculation. Exact conversion precision and numerical conformance tolerance remain open. This decision does not limit the Material authoring DSL to linear gradients; D-115 later fixes the V1 paint catalogue, including elliptical radial gradients.

## D-108 — Material paints use semantic Color tokens by preference and support typed literals

**Status:** Accepted (explicit owner clarification: 2026-12-20); terminology aligned by D-109

Material definitions MUST support both canonical semantic Color token references and explicit typed literal Color values inside their `fill` paint expression.

- **Token references are preferred.** Material definitions SHOULD reference an existing semantic Color token whenever that token expresses the intended meaning. This is the normal path for shared UI paint and preserves uniformity across compatible applications, skins, and renderers.
- A token reference MUST resolve through the canonical Color token system and the active Color provider. It MUST use the applicable appearance and Color-variant resolution context. Material MUST consume the resolved value; it MUST NOT copy provider-specific hex values into a competing local palette, recalculate the palette, or redefine token meaning.
- **Typed literals are permitted.** A provider MAY specify an explicit literal Color value when a bespoke color is intentional or no suitable semantic token exists. The literal MUST declare its color-space and alpha interpretation and pass the canonical Color type validation/conversion rules.
- A literal value is a paint input, not a semantic token. It MUST NOT create, override, shadow, or redefine a canonical token. Repeated values with shared semantic meaning SHOULD use a token rather than duplicated literals.
- Both input forms MUST be accepted by solid paint and by supported gradient stops. Color references and literal values are nested inside the `fill` expression; they are not additional top-level Material properties.

This decision preserves intentional provider creativity while keeping semantic UI colors tokenized and replaceable through the active Color layer.



## D-109 — Surface is a fixed, specification-owned semantic role vocabulary

**Status:** Accepted (explicit owner clarification: 2026-12-21)

Surface is the canonical, fixed, tokenized nomenclature system for the semantic roles of UI regions in N0metry. It is part of the design specification and is shared uniformly across compatible applications, skins, providers, and renderers.

Surface is NOT a provider category, provider, layer, package, paint model, or renderer feature. There is no Surface Provider. Surface roles describe the semantic purpose of a region (for example backgrounds, overlays, interactive surfaces, and frames); they do not define geometry, paint, Color values, opacity, or effects.

The canonical Surface role registry owns stable identifiers and semantic meanings. Providers MUST reference those identifiers and MUST NOT redefine their meaning, create private aliases for canonical roles, or mutate the shared registry. Canonical role additions, changes, and deprecations require specification review and compatibility handling.

Geometry and Material category layers MUST associate their respective definitions with the same canonical Surface role identifier. The Engine joins those independent category outputs by the identifier, not by file/module name, array position, or provider-private convention. At the time D-109 was accepted, the initial role catalogue, identifier grammar, and required coverage were still open; D-112 and D-113 subsequently settle them.

## D-110 — Category-layer root source boundary (historical path convention superseded)

**Status:** Source-layout details superseded by D-120; root-entry principle retained

Historical decision: this record originally fixed each root to a <group>/<layer>.lua file and modules to a sibling <layer>.d/ folder. D-120 supersedes that physical layout. The retained principle is one independently addressable root entry per category layer.

Under the current decision, a provider root is one JavaScript ECMAScript module supplied by its host. It may reside anywhere the host's module loader can access. The root uses explicit standard ECMAScript imports, owns its module graph and composition order, and returns one complete category output. There is no required folder, filename, repository, or packaging layout.

The host resolves and loads the root's imports. The Engine MUST NOT scan directories, infer modules, choose import order, or merge partial module contributions. Provider archive/package formats, installation, discovery, signatures, updates/removal, and distribution remain separate.


## D-111 — Material definitions use a two-property object and typed paint DSL

**Status:** Accepted (explicit owner instruction: 2026-12-21); exact category API details specified by D-127 (2026-12-25)

Every Material definition associated with a Surface role MUST expose exactly two top-level properties:

1. `fill` — one typed paint expression.
2. `opacity` — one scalar in the closed interval `[0, 1]`.

The fill expression may represent a solid paint, a supported gradient, or another paint operation introduced through a versioned Material contract. Its internal typed arguments may include canonical Color token references, explicit typed literal Color values, gradient stops, coordinates, and other supported parameters. Color values are part of the fill expression, not a third Material property.

The JavaScript authoring surface uses Engine-provided typed constructors under the n0 namespace. D-127 specifies the exact V1 Material and Color constructor signatures and the JSON-compatible data values they produce. Constructors create typed declarative values/expressions; they MUST NOT return style strings, arbitrary QSS/QML/CSS, shaders, executable callbacks, closures, or renderer-specific instructions.

The host loads the root and its explicitly imported modules. The root composes its complete category output. The Engine invokes the root, validates the complete typed result, combines active category outputs, and publishes one complete JSON document. Renderers consume that JSON and implement platform-native styling/drawing themselves.

The owning visual component supplies any Material orientation context outside the two-property Material object. Geometry defines the region to be painted. D-115 fixes the V1 paint catalogue and D-116 fixes orientation semantics. D-127 subsequently specifies the Material constructor names/signatures, typed paint-expression structures, Color values/references, and category-level JSON serialization. The component orientation-context serialization and whole-generation JSON schema remain open.

## D-112 — Canonical Surface role IDs and closed V1 catalogue

**Status:** Accepted (explicit owner approval: 2026-12-24)

Every canonical Surface role identifier uses the exact grammar `n0.surface.<family>.<role>`. The canonical V1 registry is a closed, specification-owned catalogue of 25 roles across six families:

- **background:** `canvas`, `content`, `panel`, `raised`, `sunken`
- **overlay:** `scrim`, `modal`, `popover`, `tooltip`, `notification`
- **interactive:** `primary`, `secondary`, `quiet`, `destructive`
- **frame:** `subtle`, `default`, `strong`, `focus`
- **feedback:** `success`, `warning`, `danger`, `information`
- **selection:** `selected`, `highlighted`, `range`

The complete identifiers and semantic definitions are in `src/content/docs/design-laws/surfaces.mdx`. This is the complete V1 catalogue, not an extension point. Providers MUST NOT add, rename, redefine, omit, or privately alias canonical `n0.surface.*` roles. A change requires an explicit specification revision, compatibility review, and a new accepted decision.

## D-113 — Complete role coverage, shared UI state context, and Geometry Frame boundary

**Status:** Accepted (explicit owner approval: 2026-12-24)

Every one of the 25 canonical Surface roles represents a visual region and MUST have exactly one compatible Geometry definition and one Material definition in every conforming active composition. Geometry and Material definition tables MUST have identical key coverage across the canonical Surface registry and MUST use the exact canonical IDs as their join keys. A Material record remains exactly `fill` and `opacity`; typed transparent/no-fill is valid but does not waive the record or Geometry coverage.

N0metry retains internal UI state specifications. Hover, pressed/active, focus-visible, disabled, selected, checked, expanded, invalid, and busy/loading are examples of component state contexts; their applicability, combinations, precedence, keyboard behavior, and non-color cues belong to shared Interaction and component laws. State does not create a new Surface role ID. Interaction remains a specification domain, not a provider category. This decision does not introduce an Interactivity provider or sound-effect/SFX behavior into N0metry.

The `frame.*` Surface family is included in the canonical registry now. It names semantic structural/focus regions only and does not finalize Geometry's separately deferred Frame concept. Existing approved Geometry region/stroke capabilities remain in use; no notch semantics are introduced.

## D-114 — Closed V1 Color-token registry and recommended Surface pairings

**Status:** Accepted (explicit owner approval: 2026-12-24)

The canonical V1 Color registry is closed at the existing 21 semantic roles, using `n0.color.<family>.<role>`: `background.canvas`; `surface.base`, `surface.raised`, `surface.sunken`, `surface.overlay`; `text.primary`, `text.secondary`, `text.muted`; `icon.primary`, `icon.secondary`, `icon.muted`; `border.subtle`, `border.strong`; `selection.background`, `selection.foreground`; `action.primary`; `focus.ring`; and `status.success`, `status.warning`, `status.danger`, `status.info`.

Color providers MUST publish the same canonical identifiers and meanings. They may calculate different values, but MUST NOT add, remove, rename, redefine, or privately alias canonical `n0.color.*` tokens. New tokens require an explicit Color-law specification change, compatibility review, and an accepted decision.

The Surface Roles law publishes a recommended Color pairing for every canonical Surface role. Those pairings are **SHOULD** guidance rather than an inflexible implementation map: independent Material providers MAY make a documented semantically appropriate deviation, but SHOULD follow the recommendation to preserve a uniform result across different provider combinations. Such deviations do not create new canonical Color tokens. Typed literal Color values remain permitted under D-108 where the controlled catalogue has no suitable semantic token.

## D-115 — Closed V1 Material paint catalogue and gradient semantics

**Status:** Accepted (owner clarification: 2026-12-24)

The canonical V1 Material paint-expression catalogue contains none, solid, linear_gradient, and radial_gradient. None is a typed no-fill expression; solid consumes one Color value; linear gradient defines a linear field in the component-associated normalized sampling frame; radial gradient defines an elliptical radial field in that same frame. Unknown or unapproved paint kinds MUST fail closed-world validation. Conic/sweep gradients, image/texture paints, procedural/noise paints, arbitrary layered paint stacks, alternative blend-mode paints, and glass/frosted Material are outside V1.

V1 gradient fields use normalized component-local coordinates. Linear gradients use a start anchor and non-zero direction (or equivalent endpoints). Radial gradients use a center and positive X/Y radii defining an ellipse; focal-point and advanced radial modes are deferred. Both gradient types use the same ordered Color-stop model and the two D-107 interpolation spaces: linear-light sRGB by default and explicitly selected OKLab.

The only V1 spread mode is pad: samples before/after the stop domain extend the first/last stop color. Repeat and reflect are deferred. A gradient MUST have at least two stops with finite positions in [0,1]. Stop positions are non-decreasing; equal positions are permitted, retain authored order, and represent a hard transition. Exact-boundary ownership for a duplicated position is a shared versioned Engine conformance rule, not a renderer-local choice.

Each Material record retains exactly the two D-111 top-level properties fill and opacity. D-127 subsequently specifies the Material constructor names/signatures, TypeScript-facing paint union, argument shapes, validation, and category-level JSON representation. The endpoint-side tie rule at a duplicate stop position and its numeric comparison tolerance remain open.

## D-116 — Complete-transform local and viewport-aligned Material orientation

**Status:** Accepted (owner clarification: 2026-12-24)

The owning visual component supplies one Material paint-orientation policy; orientation is not a Material record property or per-gradient option. Local orientation is the default and spatial paint follows the complete component affine transform with Geometry, including rotation, scale, reflection, and shear. Translation moves the component, Geometry, and associated paint anchor together.

Viewport-aligned orientation keeps the spatial paint direction/axes aligned to viewport axes while Geometry continues to transform and clip the paint. The paint anchor and sample domain remain component-associated and component-relative. The rendering framework resolves the viewport-referenced direction/axes into the component-local sampling frame through the inverse linear component transform. A singular transform that prevents this conversion MUST produce a diagnostic; the renderer MUST NOT invent a direction or silently fall back to local orientation. The exact serialized context field remains open.

## D-117 — Linear-sRGB V1 compositing and Qt Quick execution

**Status:** Accepted mathematical/semantic law; cross-renderer and renderer-adapter framing superseded by D-131/D-132

The canonical V1 Material working/compositing space is linear-light sRGB. The only V1 compositing operator is premultiplied Porter-Duff source-over.

The supported Qt Quick implementation MUST preserve Geometry coverage, Color resolution, paint sampling, component-supplied orientation, alpha construction, and source-over semantics. GPU and CPU/raster paths are implementation choices and MUST be semantically equivalent within the declared Qt Quick conformance tolerance. If Qt Quick cannot satisfy a requested expression, it MUST report unsupported behavior and MUST NOT silently force opacity, replace paint, substitute a Color token, or alter orientation. Graphics capability handling belongs to Qt Quick/Linux implementation, not to a generic renderer adapter or provider API.


## D-118 — Provider-selected Material module composition (historical; superseded by D-120)

**Status:** Superseded by D-120 (2026-12-24)

Historical decision: the Material root could either compose its modules or declare them for Engine-managed composition. D-120 makes root-owned composition mandatory. A provider root explicitly imports and composes all of its modules, then returns one complete Material map. The Engine never scans folders, chooses module lists, or merges partial module contributions.

The final Material map still has one { fill, opacity } definition for every canonical Surface ID, and final validation remains Engine-owned.


## D-119 — TypeScript-authored Engine and JavaScript provider runtime

**Status:** Superseded as an active V1 runtime/provider-language contract by D-131/D-132 (2026-12-26); retained as historical context

The N0metry Engine is authored in TypeScript and distributed as one portable JavaScript ECMAScript-module bundle. The runtime artifact is ordinary JavaScript. Browser, QML, and other JavaScript hosts do not execute TypeScript source directly. Provider roots use JavaScript ECMAScript modules; provider authors MAY use TypeScript if it is transpiled to supported JavaScript before the host loads it.

The Engine MUST remain host-neutral: it MUST NOT depend on browser globals/DOM, Node.js APIs, or Qt/QML-specific globals. D-126 specifies ECMAScript 2016 syntax/built-ins as the V1 baseline; the minimum Qt/Quickshell release and integration matrix remain open. This decision supersedes D-007's Lua selection and the language portions of D-021/D-038.

## D-120 — Provider roots own module loading and composition

**Status:** Superseded as an active provider-root/module-composition API by D-131/D-132 (2026-12-26); retained as historical context

Each category layer has one root JavaScript ECMAScript module. The host loads the root and its standard ECMAScript import graph from any host-supported location, then supplies the root module to the Engine. A root may live in a local file, application resource, URL, or other location supported by the host; N0metry imposes no fixed folder, filename, sibling-module directory, or provider-group layout.

The root owns its explicit imports, helper modules, module composition, order, internal calculations, and complete category output. D-124 specifies one default-exported descriptor with metadata and a synchronous compile(context) entry. The Engine invokes that entry with the canonical n0 API, validated provider settings, and declared category dependencies, then validates the complete result. The Engine MUST NOT scan directories, infer module membership, pick module order, or merge partial module contributions.

This decision supersedes D-110's fixed .lua/.d source layout and D-118's Engine-managed assembly option. It retains the root-entry principle, canonical category outputs, explicit cross-category dependencies, and Engine-owned final validation. Provider packaging, installation, discovery, and distribution remain separate.

## D-121 — Direct host API and host-owned source loading

**Status:** Superseded as an active portable-Engine host API by D-131/D-132 (2026-12-26); retained as historical context

Web, QML/Qt, Quickshell, CLI tools, and other supported hosts communicate directly with the portable Engine module through its public JavaScript API. The host supplies selected provider roots and effective global configuration, requests compilation when relevant inputs change, reads actionable diagnostics, and retrieves the compiled JSON.

The host owns platform-specific source loading/module resolution, file watching or update scheduling, and persistence of the returned JSON. The Engine MUST NOT require filesystem or network access, a background daemon, or a mandatory IPC protocol. D-125 fixes the V1 surface as `createEngine()` plus synchronous `engine.compile(request)`; root loading remains host-owned, and host background scheduling remains outside the API.

## D-122 — One complete renderer-independent JSON generation

**Status:** Superseded as the active compiled-JSON/renderer-handoff contract by D-131/D-132 (2026-12-26); retained as historical context

Every successful Engine compilation produces one complete, versioned JSON document for the active N0metry generation. It combines all active category outputs and resolved data, including canonical Color values, Surface-to-Color pairings, Geometry, Material, Effects enablement and parameters, Typography, Iconography references/metadata, Motion, and required configuration/compatibility information.

The compiled document is a full snapshot, not a directory tree of category outputs. Values MUST be declarative and JSON-compatible. The output MUST NOT contain provider source, functions, closures, executable callbacks, shader source, QSS/QML/CSS/HTML, renderer-native objects, or framework-specific drawing instructions.

The Engine does not render, lower values into platform APIs, choose GPU/CPU paths, or negotiate renderer capabilities. Qt/QML, Quickshell, web, and other renderers consume the JSON and implement rendering themselves while preserving the canonical design semantics. The exact JSON schema/versioning, asset representation, and host persistence mechanism remain open.

## D-123 — Basic actionable provider failure logs

**Status:** Superseded as a JavaScript Engine diagnostic contract by D-131/D-132 (2026-12-26); the principle of actionable failure diagnostics remains applicable to the QML runtime and host

Engine failures should be reported as basic, understandable, actionable logs. Where available, a log identifies where the error occurred (provider root/module, line/expression, setting, role, or output field), what failed and why, and what the provider author should inspect or change.

A large structured renderer-capability protocol is not required. Renderer implementation/capability failures belong to the rendering framework, not to the Engine. The exact log formatting, severity, and optional machine-readable fields remain open.


## D-124 — Default-exported provider descriptor and synchronous root entry

**Status:** Superseded as an active JavaScript ESM provider-root contract by D-131/D-132 (2026-12-26); retained as historical context

Each category-layer root MUST expose one default-exported descriptor object. The descriptor contains:
- `metadata`: stable provider ID, category, provider version, `apiVersion`, declared dependencies, and settings metadata.
- `compile(context)`: the synchronous entry function that returns the complete category output.

The Engine reads the default export only. Named exports MAY exist for internal helpers/tests, but are not additional provider entry points. The compile context contains the Engine-owned `n0` typed API, validated effective provider `settings`, and a read-only `dependencies` map containing only declared dependency outputs.

Provider roots and their static ESM import graphs MUST be deterministic and side-effect-free at module initialization. The root MUST NOT use dynamic imports, top-level await, external I/O, wall-clock time, uncontrolled randomness, mutable module-global state, or host-specific globals. The compile entry MUST return synchronously; Promises/thenables are invalid provider output. Module loading and top-level evaluation remain host responsibilities and are inside the provider trust boundary.

This decision fixes the root export and invocation shape, not the full settings schema, provider ID grammar, semantic-versioning policy, dependency-range syntax, category-specific output schemas, or the exact n0 constructor declarations.

## D-125 — Direct synchronous Engine compilation API

**Status:** Superseded as an active portable JavaScript Engine host API by D-131/D-132 (2026-12-26); retained as historical context

The Engine bundle exposes `createEngine()`, which creates an independent Engine instance. The instance exposes `compile(request)`, a synchronous operation that accepts:
- `providers`: exactly one loaded default-exported provider descriptor for each canonical provider category.
- `configuration`: the effective global configuration after the approved layer-defaults → system → user precedence.

The Engine validates root descriptors, resolves the declared acyclic category dependency graph, invokes roots in deterministic dependency order, supplies each root only the outputs it declared, validates complete category outputs, and returns one `CompileResult`.

A successful result contains `ok: true` and one complete serialized JSON document. A failed result contains `ok: false` and actionable diagnostics, with no partial JSON document. The host publishes/persists only successful JSON and retains its last-known-good generation on failure. The host remains responsible for loading modules, observing changes, scheduling/background execution, persistence, and notifying renderers. The Engine does not expose file-watch, network, storage, daemon, or IPC APIs.

Provider execution is synchronous to keep one invocation model across supported hosts. Browser hosts may load ESM modules asynchronously before compilation; that loading is outside `engine.compile()`. Hosts that need non-blocking UI behavior own the worker/thread/runtime scheduling.

## D-126 — ECMAScript 2016 V1 compatibility baseline

**Status:** Superseded as an active provider/runtime language compatibility contract by D-131/D-132 (2026-12-26); retained as historical context

The Engine's single ESM bundle and transpiled provider roots target ECMAScript 2016 (ECMA-262 7th edition) syntax and standard built-ins. The Engine and provider roots MUST use ESM and MUST NOT rely on browser, Node.js, Qt/QML, or Quickshell globals.

Provider roots use static imports only. Dynamic imports and top-level await are outside the V1 provider contract. The host resolves and loads the full import graph before handing the default-exported root descriptor to the Engine. The Engine remains authored in TypeScript; its release build explicitly targets ES2016 and emits one ESM bundle. Provider TypeScript, when used, MUST be transpiled to JavaScript compatible with this same baseline.

This is a JavaScript language/module target, not a declaration of the minimum supported Qt/Quickshell release. The minimum host version and end-to-end compatibility matrix remain open and MUST be tested before implementation release.


## D-127 — V1 typed Material and Color authoring APIs and category output schemas

**Status:** Superseded as a JavaScript/TypeScript constructor and JSON category-output API by D-131/D-132 (2026-12-26); retained for traceability of approved Material/Color semantic value rules, which must be expressed through the later QML API

### Canonical Color authoring and output

The Engine-provided Color namespace exposes:

- n0.color.ref(tokenId) for one of the exact 21 canonical ColorTokenId values. It returns a symbolic, JSON-compatible token reference; it does not choose Light/Dark or Expressive/Restrained.
- n0.color.literal(input) for an explicitly typed sRGB literal with normalized encoded RGB channels and straight alpha. V1 literal inputs use space "srgb", alphaMode "straight", finite red, green, and blue channels in [0,1], and optional alpha in [0,1] defaulting to 1. The serialized literal contains an explicit alpha.

The Color provider returns a direct object with exactly the 21 canonical token IDs as own keys. Each role contains both light and dark; each appearance contains both expressive and restrained; each leaf is a typed sRGB/straight-alpha Color literal. Provider output MUST NOT include token references, aliases, additional canonical roles, wrappers, or calculation diagnostics. N0ir publishes its locked Expressive 1.00 and Restrained 0.62 variants. The Color algorithm remains provider-owned.

The global-versus-component selection policy for Expressive/Restrained remains open. Both variants MUST be preserved in the compiled category output; the Color reference constructor accepts no variant selector.

### Canonical Material authoring and output

The Engine-provided Material namespace exposes the closed V1 operations:

- n0.material.none()
- n0.material.solid(color)
- n0.material.linear_gradient(options)
- n0.material.radial_gradient(options)

The operations return a Material paint discriminated union. Color inputs are either canonical token references or typed sRGB literals. Gradient options contain normalized component-local anchors/center, ordered stop arrays, optional interpolation (linear_srgb by default or explicit oklab), and the relevant radii/direction endpoints. The only spread value is serialized as pad; callers cannot select another spread mode. A gradient stop has a finite normalized position, a Color input, and an optional alphaMultiplier defaulting to 1.

Each Material role record MUST contain exactly the two properties fill and opacity; the provider output is a direct map with exactly all 25 canonical Surface role IDs. Geometry and Material continue to share that exact Surface key set. Orientation remains component-supplied and is not added to Material or gradient data.

### Validation, failure, and serialization

Constructors validate synchronously and return plain JSON-compatible tagged data. They reject wrong arity/types, unknown fields/IDs/enums, non-finite numbers, invalid ranges, malformed or unordered stops, degenerate linear directions, and non-positive radial radii. Type/shape errors throw TypeError; numeric/range/geometry errors throw RangeError. Constructors copy input records/arrays into returned data rather than retaining caller-owned objects.

The Engine repeats closed-world validation against the complete category output, including manually constructed or mutated JavaScript values. A Material token reference requires a declared Color dependency and is validated against the active Color provider's complete 21-token, four-value table. The compiled category data retains the symbolic reference and Color table; it does not copy a provider-specific hex value or recalculate Color. Invalid output follows the D-123 diagnostic path and D-125 failure result; no partial JSON is produced and the host retains last-known-good output.

Serialized category values contain only JSON objects, arrays, strings, finite numbers, booleans, and null where defined. TypeScript annotations and constructors do not appear in JSON. Validation MUST reject non-JSON values instead of relying on JSON.stringify coercion. Gradient stop array order is semantic and MUST be preserved.

### Rationale and preserved open questions

Discriminated tagged records make the four allowed paint kinds and the two Color-input forms explicit to TypeScript authors while remaining ordinary JavaScript values at runtime. A closed token-ID union and complete role-keyed maps prevent provider-specific vocabulary drift. Explicit sRGB encoding/straight-alpha semantics make literal values independently interpretable by renderers; Material converts them under the existing D-107/D-117 interpolation/compositing laws. Category-level JSON forms do not imply a particular outer compiled-document schema.

This decision does **not** settle the Expressive/Restrained selection context, whole-generation JSON schema/versioning/asset strategy, component orientation-context field serialization, duplicate-position gradient-stop endpoint/tie rule, numeric conformance tolerances, other category APIs, provider metadata/settings schemas, provider identity/dependency compatibility, minimum Qt/Quickshell versions, provider isolation/resource limits/cancellation, or provider packaging/distribution.


---

## D-131 — Linux/QML-native N0metry runtime and architecture migration

**Status:** Owner-approved architecture direction (2026-12-26); detailed module/provider/runtime contracts are delivered through the sequential migration plan.

The owner directs a full rewrite of the N0metry runtime and provider architecture around Linux desktop, Qt Quick and QML.

- The supported N0metry runtime target is Linux desktop + Qt Quick/QML, with Quickshell as an integration target. A Web renderer and host-neutral multi-renderer runtime are not V1 goals.
- Providers supply actual QML modules, QML types, objects and Components. The former portable TypeScript/JavaScript Engine, JavaScript ESM provider roots, `compile(context)` provider API and JSON visual-generation pipeline are superseded.
- Applications consume a hierarchical canonical N0metry QML module API (including logical submodules such as `N0metry.Components`, `N0metry.Layouts`, `N0metry.Primitives`, `N0metry.Geometry`, `N0metry.Theme`, `N0metry.Icons`, `N0metry.Effects`, `N0metry.Motion`, and `N0metry.Runtime`). The exact URIs/types are finalized and verified in the migration's public-API step.
- Stable public facades own application-facing names and delegate to the selected provider's QML implementation. Applications do not import provider-specific modules.
- N0metry's implementation/runtime is Linux/QML-dependent. The mathematical and semantic design laws remain independent of QML wherever meaningful. N0ir remains the default provider skin and its approved mathematical/color behavior is to be preserved unless explicitly revised.
- The seven provider responsibility domains remain the working model: Geometry, Material, Color, Effects, Typography, Iconography and Motion. Their contracts become QML module/object/component contracts.
- A limited native Qt/C++ host layer is permitted for justified system integration, configuration and QML-engine management. Provider/UI implementation remains QML-first; C++ is not a second provider UI language.
- Global N0metry configuration and provider-level settings remain separate domains; the owner-directed `global.json` and provider default/user-override model is preserved for migration and formalized in the configuration step.
- Migration MUST follow the one-step-at-a-time checkpoint process in `MIGRATION-PLAN.md`. A completed step is not complete until its acceptance criteria pass, its checkbox/checkpoint state is updated, and the checkpoint is committed to the `Migration` branch. The migration PR remains draft/unmerged until owner review of the completed migration.

This decision supersedes D-119–D-127 as active Engine/provider implementation contracts. It does not automatically discard their reusable mathematical rules, visual semantics, token/role meanings, or accessibility requirements; these must be reconciled domain by domain in migration step M10. The open draft PR #35 and PR #36 contain proposals built on the previous architecture and must be audited/reconciled; they are not authorization to continue the old JSON/JavaScript runtime.

The ordered work, technical acceptance criteria, owner-review gates, platform research, and migration checkpoint log are maintained in `MIGRATION-PLAN.md`.


---

## D-132 — Design Law, QML API, Qt runtime and Linux host boundary

**Status:** Accepted owner-directed architecture boundary (2026-12-26).

N0metry V1 has four distinct authority/implementation layers:

1. **Mathematical and semantic Design Laws** own canonical meaning and required outcomes: equations, geometry topology/offset semantics, Color calculations/roles, Material paint/compositing, dimensions, interaction states, accessibility and the semantics of other visual domains. These laws remain independent of QML syntax wherever their meaning can be stated without a platform.
2. **Public N0metry QML API** owns the application-facing module hierarchy, exported QML types, properties, signals, states, layouts, instance overrides, and stable facade contracts. This API is intentionally Qt/QML-dependent.
3. **Qt/QML runtime and provider implementations** own QML module loading/registration, provider object selection/wiring/lifetime, QML Components/objects, Qt Quick rendering and event/animation execution. Providers MUST expose actual QML types, objects, and Components rather than JavaScript functions that return serialized descriptions.
4. **Linux host/system integration** owns operating-system services, persistence, file watching, trusted QML import paths, installed package locations, process/session integration, and coordination across independent QML engines.

The active runtime target is Linux desktop + Qt Quick/QML. Quickshell is optional and belongs to desktop-shell integration; ordinary Qt Quick applications MUST NOT require Quickshell. There is no Web renderer, browser host, portable JavaScript N0metry Engine, generic JSON visual-generation document, generic renderer adapter ABI, or cross-framework runtime target.

Design Laws MUST NOT be weakened merely because a selected Qt Quick API is incomplete or inconvenient. A Qt implementation facility such as Qt Quick Shapes is an implementation option, not the authority that defines Geometry or other laws.

Pure mathematical calculations MAY be tested, isolated, or reused by unrelated software. This does not create a supported non-Qt N0metry runtime, a public cross-platform provider ABI, a Web renderer, or framework-independent QML components. Any implementation claiming to produce N0metry-defined mathematical results MUST preserve the applicable canonical laws and tolerances.

The detailed four-layer boundary and requirement ownership matrix is maintained in [Design Law and Runtime Boundaries](/foundations/architecture-boundaries/) and [MIGRATION-BOUNDARY-MAP.md](MIGRATION-BOUNDARY-MAP.md). This decision clarifies D-003, D-004, D-019, D-020, and D-024; it supersedes conflicting portable-runtime, multi-renderer, and Web assumptions while preserving reusable mathematical/semantic decisions and historical records.


---

## D-133 — Approved public hierarchical QML namespace

**Status:** Owner-approved public module URI baseline (2026-12-26).

The owner approved the nine-module public QML namespace baseline as proposed. N0metry V1 application-facing modules are:

1. `N0metry.Components` — semantic controls and higher-level UI compositions.
2. `N0metry.Layouts` — spatial composition and responsive layout containers.
3. `N0metry.Primitives` — reusable low-level visual/semantic building blocks.
4. `N0metry.Geometry` — application-facing shape and region abstractions.
5. `N0metry.Theme` — read-only shared appearance context and semantic tokens.
6. `N0metry.Icons` — icon rendering and canonical semantic icon identifiers.
7. `N0metry.Effects` — public visual effect components or attached behaviors where justified.
8. `N0metry.Motion` — reusable animation/transition behavior and motion presets.
9. `N0metry.Runtime` — read-only runtime readiness and diagnostics.

The following are not separate top-level public modules in this baseline: `N0metry.Color`, `N0metry.Material`, `N0metry.Typography`, `N0metry.Surface`, `N0metry.Providers.*`, and `N0metry.Utils`. Their stable application-facing semantics remain exposed through the approved modules; provider-specific implementation modules remain private.

The URI hierarchy and its responsibility boundaries are approved. The type inventory, property/signal contracts, interaction/accessibility behavior, layout semantics, and exact singleton contents are **not** frozen by this decision; they are defined in M05 and subsequent steps. Each exported public type has exactly one canonical owning module. The initial QML import-version baseline is documented as `1.0`; framework/package release versioning remains separate.

The QML smoke proof validates real dotted module imports, local aliases, exported QML types, and a QML singleton. It is a test fixture only and does not claim that product modules or components have shipped.

This decision completes the owner-review gate in M04 of `MIGRATION-PLAN.md`. It refines D-131's anticipated namespace list and does not change the four-layer boundary in D-132.

---

## D-134 — Owner-directed SFX provider and semantic sound feedback

**Status:** Accepted owner-directed architecture requirement (2026-12-26); exact QML provider entry, asset ABI, and audio backend remain future migration contracts.

The provider model expands from seven to **eight** distinct responsibility domains by adding **SFX**. SFX is separate from visual **Effects** and from **Motion**. It is a QML-native provider category selected and customized like the other category providers; normal application code does not import the SFX provider directly.

- N0metry owns the canonical semantic sound-event vocabulary and decides when a committed interaction emits an event. The SFX provider maps those event IDs to optional audio assets and performs playback.
- Initial event families cover completed control activation, committed toggles, committed value adjustments, completed text/value commits, committed selection changes, overlay/menu open and close, MenuItem activation, and semantic success/warning/error feedback. Continuous drag frames, raw keystrokes, hover, pointer movement, and focus acquisition are silent by default. Disabled controls, canceled actions, and uncommitted changes do not emit activation/success sounds. A Menu uses its specific menu open/close event instead of also emitting the generic overlay open/close event.
- Interactive Components dispatch through one runtime-owned event path. No public component exposes provider IDs, raw audio backends, filesystem paths, or provider-specific sound names.
- The active provider supplies default sound mappings and QML-native playback objects. **Historical setting proposal, superseded by D-138:** the initial draft listed master and per-event enable/volume controls alongside per-event sound replacement. The current owner-directed model is three channel-level gains/presets and per-event local-file remapping only; there are no per-event enable or gain controls. Installed package defaults remain immutable.
- User overrides use the selected SFX category provider's canonical settings path `~/.local/share/n0metry/<owner>.<pkg_group_name>/SFX.json`; provider defaults remain at `/usr/share/n0metry/providers/<owner>.<pkg_group_name>/SFX/defaults.json`. User-imported replacement sounds are user-owned and resolved by the Linux host asset service. Concrete asset IDs, storage paths, supported formats, validation, preview, and import UX are not frozen by this decision.
- Sound feedback is supplementary. A missing provider, muted preference, unavailable asset/audio device, or playback error must never block an action or remove its visual/accessibility feedback. Sound must not be the sole way to communicate state or results.
- Qt 6.12's `QtMultimedia.SoundEffect` is the initial low-latency QML implementation candidate for short feedback sounds. Its use, Qt Multimedia dependency boundary, supported formats, concurrency/voice limits, and Linux backend behavior must be verified in later provider/build/performance steps rather than assumed complete.

This decision updates the provider-domain count and supersedes D-131's initial seven-domain list. It does not add a public `N0metry.Audio` module or change the approved nine-module namespace. The exact QML provider ABI and sound-asset contract are deliberately left to the provider/runtime/settings steps. The detailed device/component event vocabulary, typed variants, privacy boundaries, fallback routing and provider behavior are specified in D-136; D-138 supersedes earlier user-facing customization proposals with the three-channel preset/gain and local-file remapping model.

---

## D-135 — Owner-directed specialized surface primitives and overlay components

**Status:** Accepted owner-directed public API requirement (2026-12-26); detailed property/signal proposal remains subject to the M05 owner-review gate.

The public API proposal expands its reusable surface/container inventory:

- `N0metry.Primitives.DialogSurface` — modal-dialog visual body.
- `N0metry.Primitives.SidebarSurface` — docked/overlay side-panel visual body.
- `N0metry.Primitives.FloatingPanelSurface` — transient popover/context-panel visual body.
- `N0metry.Components.Dialog`, `Sidebar`, and `FloatingPanel` — semantic overlay/container components that own lifecycle, placement, focus, dismissal, and accessibility behavior.
- `N0metry.Components.Menu` and `MenuItem` — semantic popup/context-menu components; a context menu is a Menu anchored to the invoking item or pointer position.

Specialized surface primitives own only their visual body, content composition, and relevant padding/insets. They MUST NOT own focus trapping, open/close lifecycle, anchor placement, keyboard navigation, dismissal, or accessibility announcement; those behaviors belong to the semantic Components and N0metry interaction laws.

The new primitives reuse existing canonical Surface IDs: Dialog uses `n0.surface.overlay.modal` with `n0.surface.overlay.scrim`; Sidebar uses existing `n0.surface.background.panel` / `background.raised` roles, with `n0.surface.overlay.scrim` when an Overlay Sidebar is modal; FloatingPanel and Menu use `n0.surface.overlay.popover`. No new Surface role IDs are introduced, and the fixed 25-role registry remains closed.

This requirement does not add a public module URI or change D-133's nine-module hierarchy. The exact public properties/signals and implementation strategy remain in the revised M05 proposal for owner review; this decision does not claim product components have shipped.


---

## D-136 — Detailed SFX event taxonomy, variants and user control

**Status:** Owner-directed expansion of the M05 SFX specification (2026-12-26); the exact provider QML entry/playback service remains a later migration contract.

The SFX event catalogue is not limited to a small set of generic clicks. N0metry MUST define and route both **low-level device interaction phases** and **high-level semantic Component outcomes**. Every canonical QML Component hard-binds its event IDs, dispatch triggers, and eligible variants; per-event/per-variant customization applies only to the SFX provider's audio response. The complete event table is in [Public Component and Primitive API — Sound-feedback event contract](src/content/docs/foundations/component-api.mdx); the controlling migration requirements are in `MIGRATION-PLAN.md`.

### Event families

1. **Pointer:** hover enter/leave; physical button down/up/cancel; single/double/multiple/context click (with tap-count variants); long-press; drag begin/end/cancel; scroll begin/step/end.
2. **Keyboard:** handled key down/up/auto-repeat; shortcut invocation; navigation move; confirm/cancel. Key events support printable, whitespace, modifier, navigation, editing, confirmation, cancellation, function, system, keypad and media classes.
3. **Gamepad:** button down/up/repeat, navigation, confirm and cancel where a supported host/input integration exposes these events.
4. **Control lifecycle:** hover/focus enter/leave; press begin/end/cancel/hold/repeat; click single/double/context; accepted activation.
5. **State and value semantics:** toggle activate/deactivate; check/uncheck; select/deselect; value-change begin/step/commit/cancel; edit begin/commit/cancel/clear; expand/collapse/open/close; validation accept/reject; optional disabled-attempt.
6. **Specific controls and overlays:** Button (and any later reviewed ToolButton), CheckBox, RadioButton, Switch, Slider/value controls, text editors, future approved chooser controls, Menu/MenuItem, Dialog, Sidebar, FloatingPanel, ScrollRegion and draggable surfaces each map to relevant event families. Dialog has explicit open/close/accept/reject events; Sidebar has expand/collapse/open/close; FloatingPanel has open/close; Menu has menu-specific open/close; MenuItem has activate/check/uncheck. Menu does not also emit generic FloatingPanel open/close cues.
7. **Outcome and notification:** informational/success/warning/error feedback; asynchronous operation start/complete/fail/cancel; notification arrival/dismissal.

Physical phases and semantic outcomes are separate events. A Button press, release, click, accepted activation and subsequent toggle can each have a different sound. When double/multiple-click recognition is active, exactly one terminal single/double/multiple semantic click classification is emitted for a gesture; a single cue is deferred or replaced rather than played alongside a later double/multiple cue. Physical down/up cues may still be independently selected by the gesture composition policy. A Menu uses menu-specific open/close events and MUST NOT also emit generic FloatingPanel open/close cues for the same transition. Canceled input MUST NOT become a successful click or activation.

### Typed variants

The runtime MUST support bounded context selectors including:

- Input source: pointer, keyboard, gamepad, accessibility, programmatic or unknown.
- Pointer device: mouse, touchpad, touchscreen, stylus, airbrush, puck; pointer type: generic, finger, pen, eraser, cursor.
- Pointer button: primary, secondary, middle, back, forward, barrel, eraser, none or other.
- Keyboard kind: physical, on-screen, accessibility, remote; key action down/up/repeat; key class; semantic key identity for keys such as Enter, Return, Space, Escape, Tab, Backspace, Delete, arrows, Home/End/Page and modifier/function/keypad classes; main versus keypad location.
- Gamepad semantic button class; gesture type; canonical control kind/role; state-transition class; and increase/decrease value direction.

Variant matching MUST be deterministic and may select different sounds for a generic Button click, a mouse-primary Button click, a stylus press, an Enter/Space activation, a destructive action, a toggle-on transition, or a double click. Variant vocabulary is closed and typed; arbitrary style/provider names and user-supplied strings are not selectors.

### Privacy and eligibility

- SFX is not a global keystroke or pointer logger. Keyboard events are considered only when the focused N0metry component handles/accepts them.
- Never send typed text, password/clipboard contents, arbitrary key text/codepoints, raw native scan codes, user-entered values, file/document names, URLs, pointer coordinates or accessibility text in an SFX event.
- Printable typing is represented only by a coarse `keyClass=printable`, never by the entered character.
- Raw key-repeat, hover, focus, pointer phases, disabled-attempt and scroll-step cues belong to the Response channel. They are omitted by the Events preset and remain available through All sounds or a custom channel selection; no per-event enable toggle is exposed.
- Accessibility/programmatic invocations are distinguishable from physical input and remain silent by default unless the user opts in.

### Routing, fallback and composition

The provider resolves exact event+component+input-device+key/button+gesture+state mappings before progressively less-specific event/control/source mappings, the event default, family default and finally silence. A valid user local-file override for an exact canonical event ID takes precedence over provider mappings for that event. Missing/unsupported assets fall back or remain silent; they never block input.

The provider uses a deterministic gesture-cue composition policy to avoid duplicate feedback where appropriate. This is playback implementation behavior, not a per-event-family user control. Every canonical event remains dispatched exactly as required by the Component contract. Repeat and scroll-step events support provider-side cooldown, maximum rate and coalescing.

### Provider controls

D-138 defines the current user-facing playback model and supersedes any conflicting control detail in this decision: provider audio assets/mappings in `data.d/`; user remapping of any canonical event ID to a compatible local SFX file; three N0metry volume channels (Events, Attentions, Response); and the All sounds, Events, and None presets. The user receives exactly one gain control per channel and no per-event/per-variant gain or enable matrix. Provider package mappings and backend policies remain provider-owned. Preview, validation and reset of event asset overrides remain available.

### Backend limitation

Qt 6.12 `QtMultimedia.SoundEffect` is a researched implementation candidate for short low-latency cues. It exposes source, loops, mute, playing/status, and volume and is intended for uncompressed audio (typically WAV); mono/stereo and 48 kHz are the documented preferred constraints. Do not promise pitch/rate shifting without a backend that explicitly supports it. Common sounds should be prepared/preloaded so playback does not perform blocking asset I/O on the interaction path. The exact playback object/voice-pool contract remains a future provider/runtime step.

This decision expands D-134's initial event families and does not add a public `N0metry.Audio` module or change the eight provider categories/nine public QML modules. It does not authorize product implementation before the M05 owner-review gate is resolved.


---

## D-137 — Immutable Component-owned Surface and SFX bindings

**Status:** Owner-directed architecture clarification for the M05 public Component contract (2026-12-27); must be incorporated before M05 can pass owner review.

Every canonical N0metry Component MUST define its canonical semantic bindings internally. In particular, the QML implementation backing that Component hardcodes its exact Surface-role bindings and SFX-event bindings as required by the N0metry-owned Component specification. This implementation may be framework-bundled or supplied through an active provider/package. They are not runtime configuration, provider overrides, skin data, app-authored properties, or user-configurable component metadata.

### Component-owned binding manifest

Each public Component definition MUST include a reviewed, immutable internal manifest that specifies:

- The exact canonical `n0.surface.*` role for every internal visual region.
- The exact canonical `n0.sfx.*` event IDs emitted by the Component.
- The interaction/state transition that triggers each event, plus the permitted typed input/context variants.
- The Component family identity used for matching, diagnostics, and conformance tests.

The manifest lives in the QML Component implementation (which may be provider/package-supplied), or in immutable implementation data generated from N0metry's reviewed specification. It MUST NOT be loaded from `global.json`, provider settings, skin configuration, user files, or runtime override maps. It MUST NOT be publicly writable or replaceable through a property, attached property, style selector, provider setting, or application callback.

### Strict responsibility split

- **N0metry Component specification:** owns canonical component semantics and dictates each Component's exact Surface-role and SFX-event bindings.
- **QML Component implementation:** supplies the actual public Component, either framework-bundled or through an active provider/package, and hardcodes the specified bindings; it MUST conform and cannot redefine them.
- **Geometry, Material, Color and visual Effects providers:** resolve the visual result for the exact Surface roles supplied by the Component. They MUST NOT choose a different role or change the region's semantic identity.
- **SFX provider:** resolves an event ID and typed context already dispatched by the Component to an audio asset and playback behavior. It MUST NOT add, remove, rename, retime, or redirect the Component's event bindings. It may suppress sound playback under the selected playback policy without modifying the semantic event.
- **Runtime:** coordinates QML Components and selected providers while preserving the immutable binding manifest.

Provider-owned event/variant audio mappings and user remapping of an event to a compatible local sound file customize playback only. The user-facing volume model is limited to the Events, Attentions and Response channels; per-event/per-variant gain controls and per-event enable toggles are not part of the V1 settings surface. Presets may silence one or more channels without erasing dispatched events or changing interaction outcomes. Provider-side cooldown and voice policies remain implementation details.

### Application authoring boundary

Application developers compose imported N0metry Components and set only documented Component properties, action/signal handlers, enabled/visible/checked/value/busy state, accessible labels, sizing and layout constraints. They do not assign Surface roles, SFX event IDs, event triggers, Material/Color/Geometry values, sound assets, provider identities, or skin selectors to a canonical Component.

The standalone `Primitives.Surface.role` property may remain for explicitly authored low-level Surface composition; it MUST NOT provide a path to override a semantic Component's internal regions. Specialized surface primitives retain their already-fixed roles.

### Explicit examples and completion rule

The current M05 proposal binds Button's primary action region to `n0.surface.interactive.primary` and its visible focus indicator to `n0.surface.frame.focus`. D-135's Dialog, Sidebar, FloatingPanel and Menu Surface assignments remain canonical and immutable. The complete binding inventory for every V1 Component MUST be documented and reviewed before M05 is approved; missing assignments are specification gaps, not runtime extension points.

A different semantic role/event set requires a separately specified canonical Component or an explicit Design Law/public API revision with compatibility review. No runtime override is permitted.

This decision clarifies D-134/D-135/D-136 without adding a provider category, public QML module, or new Surface-role identifier. It does not authorize product implementation before M05 owner review is completed.

---

## D-138 — SFX asset mappings, playback presets and three-channel volume model

**Status:** Owner-directed SFX configuration decision (2026-12-27); supersedes conflicting user-control details in D-136 and D-137.

The SFX provider's installed package supplies its default audio assets in the SFX category's `data.d/` directory and declares mappings from canonical `n0.sfx.*` event IDs and typed variants to those assets. Installed assets and default mappings are package-owned and remain immutable. The SFX provider resolves the event already dispatched by the canonical Component; it cannot add, remove, retime, rename, or redirect the event.

Users may remap any canonical event ID to any compatible SFX file already present on the local system. The user-owned mapping takes precedence over the provider's mappings for that event and is stored in the selected provider's user-owned settings. It does not mutate installed package data. Resetting the override restores the provider's full event/variant mapping and fallback chain. File compatibility is determined by the active audio backend; unsupported or missing user files fall back to provider mappings or silence.

### Fixed volume channels

Every canonical SFX event ID belongs to exactly one N0metry-defined channel:

1. **Events** — direct interaction and semantic action results, including button clicks/activation, accepted actions, toggles, checks, selections, committed value changes, and verification/validation acceptance or rejection.
2. **Attentions** — cues that request the user's attention, including notifications, alerts, informational/success/warning/error feedback, and Dialog, popup, Menu, or FloatingPanel presentation/dismissal.
3. **Response** — cosmetic, low-level interaction feedback, including keyboard typing/key sounds, hover/focus, physical press/release phases, navigation ticks, and cosmetic scroll/gesture cues.

The channel assignment is part of N0metry's canonical event taxonomy. Providers cannot recategorize an event or add a new user-facing volume channel. A Dialog's appearance/dismissal is Attentions; an action performed inside it is Events. A physical key/hover/press cue is Response; an accepted keyboard activation is Events.

The complete normative event-family-to-channel table is maintained in [Public Component and Primitive API — SFX channel assignments](src/content/docs/foundations/component-api/). In particular, raw input phases and hover/focus are Response; recognized clicks and accepted activations are Events; overlay/notification presentation is Attentions; and explicit acceptance/rejection or committed action results use Events. Channel membership is fixed by event ID, not by provider, asset, or input variant.

### Playback presets

The settings surface exposes exactly these presets:

- **All sounds:** enables Events, Attentions and Response.
- **Events:** enables Events and Attentions but excludes Response. This includes notification/attention cues while omitting cosmetic typing, hover and similar Response sounds.
- **None:** disables playback on all three channels.

Presets only control channel playback eligibility. They never alter Component event dispatch, event identity, asset mapping, or the stored gain values. Switching presets preserves all three channel volumes. A manually customized combination that matches none of the named presets is shown as a custom selection.

### Volume controls and boundary

N0metry exposes exactly three independent volume controls—one gain each for Events, Attentions and Response. A channel gain applies uniformly to every event assigned to that channel. There are no per-event, per-event-family or per-variant gain controls, and no per-event playback-enable matrix. Per-event asset remapping remains allowed and is separate from volume. The desktop/system master volume remains a host desktop responsibility; N0metry does not add a fourth master-gain slider.

Provider-side asset preparation, rate limiting, repeat coalescing, priority, voice concurrency and overlap policy remain implementation behavior. The settings surface may preview a provider mapping or user override, validate a selected local file, reset one event mapping, or reset all user SFX overrides. None of these operations may change Component-owned event IDs, triggers, eligibility, ordering or semantic meaning.

This decision does not add a provider category or public QML module and does not alter D-137's immutable Component-binding rule. It refines only the audio-asset and playback-preference boundary for the M05 SFX proposal and later M08/M09/M14 implementation work.

---

## D-139 — Owner approval of the M05 Component and Primitive API baseline

**Status:** Owner-approved API baseline (2026-12-27).

The owner explicitly approved the revised M05 [Public Component and Primitive API](src/content/docs/foundations/component-api.mdx) proposal as the baseline for the public QML Component/Primitive contract. Approval includes the proposed Component and Layout/Primitive API inventory and property/signal model, the Dialog/Sidebar/FloatingPanel/Menu/MenuItem additions and their visual-only specialized Surface primitives, the rule that QML implementations hardcode immutable canonical Surface-role and SFX-event bindings, and the D-138 SFX asset/remapping/three-channel/preset model.

This decision clears the M05 owner-review gate for the proposal as it stands. It does **not** claim that product QML Components or providers are implemented, and it does **not** waive the M05 technical closure requirements.

Before M05 can be marked complete or M06 can begin, the migration MUST document and verify the actual exhaustive V1 Component binding inventory. For every canonical Component, it must list every internal visual region and exact canonical Surface role; every SFX event ID, dispatch trigger/phase and eligible typed variants; and the one fixed Events/Attentions/Response channel assigned to each event. Any missing assignment is a specification gap to resolve in the approved contract, not an invitation for runtime/provider/application overrides. The completed matrix must be checked against the interaction, state, accessibility and channel taxonomy contracts.

This decision approves the M05 public API baseline and authorizes completion of the remaining M05 acceptance work. It does not authorize skipping M05, starting M06 early, implementing product runtime/providers ahead of their numbered migration steps, merging PR #37, or changing the owner-directed sequential checkpoint workflow.

---

## D-140 — Provider settings/default ownership and shared dependency type

**Status:** Owner-directed M06 architecture decision (2026-12-28).

Provider metadata and configuration have distinct owners:

- `metadata.json` owns provider identity, category, release/API compatibility, dependency declarations and package asset-directory identity.
- The provider entry's `settingsMetadata` describes setting names, data types, human-readable descriptions and applicable constraints. It MUST NOT repeat default values.
- The category package's immutable `defaults.json` is the sole source of installed default values. The host/configuration service reads it separately, validates values against the settings metadata, and later resolves user-owned overrides. Full schema, merge and migration behavior remains M08.
- A duplicated default in both `settingsMetadata` and `defaults.json` is a contract error; packaging/tests SHOULD detect drift rather than picking one silently.

The typed `ProviderDependency` QML helper is framework-owned shared infrastructure, not a category-provider implementation. It is defined once and exported from the private `N0metryPrivate.ProviderSupport` QML module. Provider modules import that shared type and expose `list<ProviderDependency>`; individual provider packages MUST NOT carry private copies of the helper. The shared module is installed with N0metry's QML runtime and is not an additional application-facing `N0metry.*` module.

This decision does not change the nine approved public QML module URIs, the eight provider categories, the provider package identity, or the M06/M07 scope boundary. The private shared module is a framework implementation dependency, not a sandbox or security boundary.


---

## D-141 — Flat provider package root and directory-export layout

**Status:** Owner-approved M06 provider package layout (2026-12-29).

Every category provider package MUST use one predictable, flat package shape:

```text
providers/
└── <owner>.<pkg_group_name>/
    └── <pkg>/
        ├── Provider.qml
        ├── metadata.json
        ├── defaults.json
        ├── qml/
        │   ├── qmldir
        │   └── <provider-export QML files>
        └── data.d/
            ├── qml/
            │   └── <private helper QML files>
            └── <private assets and data>
```

The installed equivalent is `/usr/share/n0metry/providers/<owner>.<pkg_group_name>/<pkg>/`. One `<pkg>` directory is one category-provider package (for example, `Material/`, `Geometry/`, `Color/`, or `SFX/`).

### File ownership

- **`Provider.qml`** is the fixed root entry object. It exposes the provider's actual category-specific QML `Component` factories and non-default settings descriptions where required. It MUST NOT repeat package identity, category, release/API version, dependency declarations, or default values.
- **`metadata.json`** is the sole package metadata source for package identity, category, provider release/API compatibility, and cross-category dependency declarations. The package path locates the metadata; metadata is validated against that path.
- **`defaults.json`** is the sole source of immutable installed default setting values. `settingsMetadata` describes names, types, descriptions and constraints only.
- **`qml/`** contains the provider's QML exports, flat at this level. Each Geometry/Material export file implements one provider role implementation; for a Material or Geometry role implementation, one file defines one thing. These exports are available to the provider entry/runtime, not directly to application imports.
- **`data.d/`** contains private package-owned implementation data and assets. Private helper QML, where needed, lives in `data.d/qml/`; audio, textures, gradients and other assets live under this directory. Private helpers MUST NOT be re-exported as public provider exports.

The category/provider directory names and fixed entry filename are conventions, not duplicated fields in `Provider.qml`. The metadata schema MUST NOT add `moduleUri`, `entryType`, or `dataDirectory` merely to repeat these fixed conventions.

### QML loading

The runtime reads and validates `metadata.json`, locates the package, and loads the fixed root `Provider.qml` from its installed file URL using `QQmlComponent`. The root imports its public export directory by a relative directory import (for example, `import "./qml" as Exports`). Provider implementation files may import private helpers from `../data.d/qml` by relative directory import. A directory-listing `qmldir` MAY restrict which types are exported from either directory; it is not an identified QML module definition.

This approved layout has no URI-derived `N0metryProvider/<owner>/<package>/<Category>/` nesting, no provider-specific module URI, and no requirement for a provider plugin or generated `.qmltypes` file. The fixed root entry is file-loaded; the directories are imported locally from that entry and its implementation files. Qt documents local QML directory imports and loading a `QQmlComponent` from a file URL: [Directory imports](https://doc.qt.io/qt-6/qtqml-syntax-directoryimports.html) and [QQmlComponent](https://doc.qt.io/qt-6.12/qqmlcomponent.html).

A directory import does not create an application-facing module namespace or versioned public API. The word "public" for `qml/` means exported from the provider package to the N0metry provider/runtime contract only. Applications continue to import stable `N0metry.*` facades. Provider QML remains trusted executable code; this layout is not a sandbox.

### No duplicated declarations

The provider's dependency list appears only in `metadata.json`. The shared framework-owned `N0metryPrivate.ProviderSupport.ProviderDependency` value type remains a single shared runtime representation for validated dependency records; providers do not repeat the declarations in a `Provider.qml` list. Provider identity and implementation exports are likewise not repeated as root properties plus metadata. The category root exposes factories; N0metry's canonical role/event registries own semantic token meaning and resolution.

This decision supersedes the M06 module-URI, URI-derived installation path, root-identity-property, and duplicated entry-dependency-list portions of the earlier M06 prototype and D-140 implementation proposal. D-140's separation of metadata, settings descriptions and defaults remains in force. The earlier module-based proof is not proof of this revised layout; M06 must replace/realign the fixture, test the installed file-loaded root and relative directory imports, and pass CI before its technical acceptance gate can close.

---

## D-142 — Component-owned Surface/SFX bindings and Engine SFX dispatch

**Status:** Owner-directed architecture decision (2026-12-29); runtime implementation belongs to M07 and later SFX implementation steps.

Every canonical public Component MUST own an immutable internal binding manifest as part of its N0metry-defined implementation. For every internal visual region, the Component declares exactly one canonical `n0.surface.*` role. A Component may contain multiple visual regions and therefore multiple Surface-role bindings. For each semantic SFX event it may emit, the same Component definition records the canonical `n0.sfx.*` event ID, the exact state transition/interaction phase that triggers it, and the permitted bounded context selectors.

The binding manifest is N0metry-owned component implementation data. It MUST NOT be application-writable, provider-replaceable, skin-configurable, user-overridable, or loaded from runtime settings. Category providers do not supply or redefine Component semantics, state machines, Surface-role assignments or SFX-event timing. The Component implementation is framework/N0metry-owned; selected providers implement the category capabilities resolved behind its bindings.

### Surface-role resolution

A Component's internal Surface region binds only its canonical role ID. N0metry's Surface-role resolver automatically composes the selected Geometry implementation and selected Material implementation for that role. Material may consume semantic Color values from the selected Color provider; visual Effects participate only where the canonical role/runtime composition requires them. The Component does not select providers, provide raw geometry/paint/color data, or manually wire category implementations. The provider cannot substitute a different role. The public standalone `Primitives.Surface.role` remains available for explicitly authored low-level surfaces, but cannot override a semantic Component's internal regions.

Canonical role meanings and the role-to-category capability mapping belong to N0metry's Surface specification/runtime registry. Provider QML files export actual implementations; they do not mint new Surface roles.

### Canonical SFX token identity

Each canonical `n0.sfx.*` token is the identity of one distinct event, not a generic sound category or a sound-file identifier. For example, `n0.sfx.pointer.hover.enter` means the pointer entered a hoverable target, while `n0.sfx.pointer.hover.leave` means it left; they are separate event tokens and may map to different clips. The selected SFX provider uses the exact event token as a mapping key to a relative audio-file path inside its package `data.d/` tree (and may refine the selected file using the allowed typed context variants). A user override associates that same canonical token with a compatible local audio-file path. The token and Component binding never change when the file path is remapped.

### Engine-owned SFX dispatch

A canonical Component requests a semantic SFX event through one private, Engine-owned SFX dispatch service. The service is callable from the trusted N0metry Component implementation but is not an application-facing audio API or a public `N0metry.Audio` module. A conceptual call is `SfxDispatcher.dispatch(eventId, context)`; the exact QML/C++ object exposure and signature are implementation details for M07.

The runtime path is:

1. The Component completes the canonical state/interaction phase and dispatches its bound event ID plus bounded context exactly once.
2. The Engine SFX dispatcher validates the event and applies the canonical channel, preset, gain and playback-eligibility policy.
3. The resolver applies a valid user event-to-local-file override where present; otherwise it asks the selected SFX provider's mapping to resolve the event ID and typed context to a package asset reference, using the canonical fallback order.
4. A shared non-blocking audio playback backend receives the resolved asset reference and gain/channel parameters and performs playback through the host audio system. Provider/backend playback policy—such as cooldown, maximum rate, coalescing, priority, voice concurrency and overlap—is implementation behavior under D-138; it may affect audible playback only and MUST NOT change the Component's event dispatch.

Components MUST NOT load audio assets, create per-component audio players, call the SFX provider directly, or instantiate/use an audio backend. The SFX provider resolves event mappings; the shared Engine/audio service performs playback. A canonical event is dispatched even when its channel is muted or its event has no playable mapping; policy may result in silence without changing Component semantics. Missing/invalid assets, unavailable devices and playback failures MUST NOT block or fail the originating interaction.

Host input integration may dispatch the separate device-level input event catalogue through the same Engine dispatcher. It MUST NOT duplicate those events in semantic Components. Component-owned `control.*` events and host-owned `pointer.*`, `keyboard.*`, and `gamepad.*` events remain distinct.

This decision clarifies D-137/D-138 without changing the canonical event vocabulary, three fixed channels, All sounds/Events/None presets, provider categories, or public QML modules. It explicitly supersedes D-137's allowance that the Component implementation itself may be provider/package-supplied: the canonical Component state machine and its binding manifest are framework/N0metry-owned, while category providers supply only the resolved category capabilities. It does not select a final audio backend or public API; those remain implementation details for their numbered migration steps.


---

## D-143 — Per-engine provider composition and Engine SFX dispatch lifecycle

**Status:** M07 design contract finalized and its test-only proof CI-verified (2026-12-29); production runtime implementation remains in the ordered migration steps.

### Per-engine runtime ownership

Each `QQmlEngine` receives one N0metry Engine runtime context before any application QML that can instantiate N0metry Components is loaded. The context owns that engine's active provider snapshot, Surface-role resolver, private SFX dispatcher and one playback-service instance shared by all N0metry Components in that engine. A live QML QObject/Component/provider-entry object MUST NOT be shared across different `QQmlEngine` instances.

The Linux desktop host owns trusted package discovery roots, persistence, file watching and shared settings/configuration coordination. It distributes validated immutable snapshots or change notifications to live engines; it does not share engine-affine QML objects. The public `N0metry.Runtime` module remains diagnostics/status only and is not a provider registry, service locator or audio API.

### Atomic provider composition

The host discovers and validates installed flat category packages, loads their `Provider.qml` roots by file URL, resolves declared acyclic dependencies, and creates a candidate category-keyed provider snapshot. Exactly one entry may be active for each category. The candidate remains unpublished until required provider roots, API/dependency constraints, category uniqueness and required Surface coverage validate.

A successful activation publishes one new snapshot/generation for the target engine. Any failure preserves the previous valid snapshot and generation; initial failure leaves the engine unavailable for Components requiring missing capabilities. Stable public QML facade types are not re-registered: internal `Loader`/Component bindings change behind the existing facade. Component state machines and the immutable binding manifest remain N0metry-owned.

### Surface-role resolution

The N0metry-owned Surface-role registry maps a canonical `n0.surface.*` role to one category export key. The resolver obtains the Geometry and Material `Component` factories for that same key and rejects missing/mismatched coverage. A conforming composition covers all 25 closed Surface roles in both categories. Material consumes Color values through the N0metry Theme/Color capability. The exact geometry-object/paint-object interface is finalized with M12/M13 implementation contracts; this decision freezes role identity, matching and category ownership only.

### SFX dispatch and event-token identity

Each `n0.sfx.*` token identifies one distinct event. The private per-engine dispatcher accepts the exact token plus validated typed context from the N0metry Component, records the event once, derives its fixed Events/Attentions/Response channel from N0metry-owned data, applies the All sounds/Events/None preset and channel gain, then resolves the audio file. A valid user override keyed by that same event token takes precedence; otherwise the selected SFX provider maps the exact token and permitted variants to a package audio-file path under `data.d/`.

The dispatcher submits the resolved file path and gain to the one playback service shared by Components in that engine. Components never load audio, call the SFX provider or create player instances. Muted channels, unknown/missing mappings, unsupported assets or playback failures cannot cancel the semantic event or block the originating interaction. SFX provider mappings do not change token identity or trigger timing.

### Proof and implementation boundaries

The M07 test proof covers candidate switching, last-known-good retention, one canonical role resolving matching Geometry/Material factories, distinct hover-enter/hover-leave token mappings, local-file override priority, preset gating and missing/unknown event handling. It uses a mock playback service and does not claim actual audio output. Full SFX mappings/assets and the Qt Multimedia playback backend remain M14 work; production runtime/Component implementation remains on the designated M11–M15 path.


---

## D-144 — Independent global/provider settings schemas and propagation

**Status:** M08 complete; configuration contract and cross-engine test-only snapshot fixture CI-verified on 2026-12-29 (Qt 6.12.1 QML smoke #52472991084 and documentation build #52472991112). Production persistence/service implementation remains in M16 and later hardening milestones.

N0metry has exactly two independent persistent configuration domains:

1. Global N0metry settings at `~/.local/share/n0metry/global.json`, resolved from N0metry-owned schema defaults plus user overrides.
2. Provider-specific settings at `~/.local/share/n0metry/<owner>.<pkg_group_name>/<pkg>.json`, resolved from the installed category package's immutable `defaults.json` plus that file's user overrides.

The provider default path is `/usr/share/n0metry/providers/<owner>.<pkg_group_name>/<pkg>/defaults.json`. The exact category package directory name and casing are used in the user filename. Global and provider values are not merged into one precedence chain. There is no `/etc/n0metry` or `~/.config/n0metry` layer and no per-application N0metry appearance configuration.

### Schema and sole-source ownership

- Global setting IDs, meanings, defaults, types and validation are N0metry-owned. Providers cannot add or redefine global keys.
- The V1 global appearance inputs include `appearance.mode` (light/dark, default dark), `color.seed` (fully saturated sRGB `#RRGGBB`, default `#FF0000`), `color.chroma` (0–100, default 100), `color.contrast` (0–100, default 100), and `color.neon` (0–300, default 100). These preserve the locked N0ir V1 defaults; the selected Color provider receives them as read-only global context and cannot redeclare them as provider settings. Expressive/Restrained variant selection remains open for M10.
- `global.json` is a versioned partial override document with root keys `schemaVersion` and `settings`; absent keys resolve to N0metry defaults.
- Provider `settingsMetadata` describes setting names, types, descriptions, constraints, enum members and apply behavior, and carries its own settings-schema version. It MUST NOT contain default values.
- The package's `defaults.json` is the sole source of installed default setting values. It is a values-only object; provider identity and category remain in `metadata.json`.
- A provider user file is a versioned partial override document with `schemaVersion` and `settings`. Its version is the provider root's settings-schema version, not the package metadata version.
- Unknown keys, wrong types, invalid ranges/enums, malformed structured values and unsupported schema versions are rejected, not coerced or partially applied. Object settings merge by declared property; arrays and scalar values replace atomically. Reset removes an override key so the applicable default is restored.

### SFX settings

The selected SFX provider's settings contain exactly three channel records—Events, Attentions and Response—with one channel-enabled boolean and one normalized 0–1 gain each. The All sounds, Events and None presets are represented by their channel-enable combinations; a nonmatching combination is Custom. Presets preserve all three gains. There is no fourth/master N0metry gain and no per-event/per-variant gain or enable matrix.

User event remaps are stored as an `eventOverrides` map keyed by canonical `n0.sfx.*` token, with an absolute local file path as its value. An override applies to that event across permitted variants. It changes only the file path, never the Component event token or trigger. Provider-owned default event/variant mappings and audio assets remain in the installed SFX provider implementation under `data.d/`; user remaps never mutate them.

### Validation, persistence and propagation

The host validates a complete candidate before publishing it. Invalid updates retain the last-valid snapshot and generation. Invalid installed defaults reject the provider candidate; invalid user files are preserved and fall back to last-valid state or validated defaults with actionable diagnostics. Global and provider schema migrations are independent, explicit and deterministic; provider-supplied executable migration code is not run.

The host writes user settings with owner-only directory/file permissions, an inter-process per-document writer lock, and atomic same-directory replacement (`QSaveFile`, with direct-write fallback disabled). It rereads the latest document under the lock before applying a patch, preventing concurrent writers from losing unrelated settings. A failed durable write does not publish a new in-memory snapshot.

A process-local host coordinator publishes validated snapshots to every engine in that process. Other processes watch the configuration parent directory for atomic replacement, reread and validate the complete document, and publish their own snapshots. Every `QQmlEngine` receives a distinct engine-affine read-only adapter; QML/provider QObjects are never shared between engines. There is no mandatory N0metry daemon.

The M08 test-only fixture creates two independent QML engines, gives each a distinct adapter, updates the shared global snapshot, and verifies both engines observe the same revision. It also rejects an invalid appearance update while retaining the previous valid snapshot. This is an architecture proof, not the production file watcher/persistence implementation.



---

## D-145 — QML provider packages, skin composition and lifecycle

**Status:** M09 package/skin lifecycle specification complete and CI-verified in PR #37 on 2026-12-29 (documentation build #52474159471 and Qt 6.12.1 QML platform smoke #52474159553, candidate head `772f6736f8d5697f33acbc227a5f68f40ad98f25`). Final owner review remains part of migration closure.

The active QML migration uses an installable provider-group containing one or more of the eight category-provider packages. A category package retains the M06 flat root and is the independently versioned/API-compatible unit. A skin pack is a separate named manifest that resolves to one explicitly selected provider package for each of Geometry, Material, Color, Effects, Typography, Iconography, Motion and SFX. A package group may provide only a subset; a complete skin composition may combine more than one group.

### Package identity and manifests

- The system provider root is `/usr/share/n0metry/providers/<owner>.<pkg_group_name>/`. Each group contains a strict `provider-group.json` inventory and canonical category-named child directories.
- `provider-group.json` records only the exact category directory inventory. It MUST NOT duplicate provider identity, release/API compatibility, dependencies, settings metadata or installed defaults already owned by the child category package.
- Each category directory retains the M06 files: `Provider.qml`, `metadata.json`, values-only `defaults.json`, flat public `qml/` exports and private `data.d/`.
- Category `metadata.json` remains the sole source for group/package identity, category, provider implementation version, category API major and category dependencies. Dependencies name another canonical category and the exact required API major; cycles, duplicate/self dependencies and unresolved/mismatched dependencies reject the whole composition.
- The system skin root is `/usr/share/n0metry/skins/<owner>.<skin_name>/skin.json`. Its complete eight-key provider map pins the exact category package identity, provider version and API major. Missing/extra keys, missing packages or version/API mismatch make the pack unselectable.
- Provider implementation version, category API major, settings schema version, manifest schema version and OS distribution package version are independent version domains.

### Editable composition and settings ownership

The user-owned composition store is `~/.local/share/n0metry/skins/<owner>.<composition_name>.json`. A saved composition contains the same complete eight-category provider map and may retain an optional source-skin identity for provenance. Its provider map is authoritative. Editing replaces category references without changing installed provider/skin files. Provider settings remain at the M08 package/category paths; M09 introduces no per-skin settings overrides. If a referenced package disappears or becomes incompatible, the saved composition remains on disk as unresolved/dormant rather than being silently rewritten or partially activated.

### Trust and lifecycle

- V1 provider and skin package discovery is limited to the system roots under `/usr/share/n0metry/`. The OS package manager/administrator owns installation, repository authentication, update, filesystem transaction and removal. N0metry does not add a parallel downloader, archive installer or package-signature scheme.
- System package trees must be root-owned and not group/world writable. The host canonicalizes paths, rejects escaping symlinks/traversal, validates strict manifests, loads only the fixed `Provider.qml` root by local file URL, and does not add package-controlled global QML import paths.
- Provider QML is trusted executable code running with the N0metry process permissions. QML is not a sandbox; no generic isolation guarantee is made.
- Candidate updates validate fully before atomic runtime activation. M07 last-known-good remains active on candidate failure. Filesystem rollback belongs to the OS package manager; N0metry does not promise cross-distribution rollback.
- Package removal leaves provider settings and custom compositions intact. Missing references are reported unresolved; orphan settings are deleted only through explicit user cleanup.

### SFX assets

The selected SFX provider maps exact N0metry-owned event IDs and approved typed variants to package-relative media paths contained within its own `data.d/`. User overrides remain same-token local-file paths governed by M08 and never alter event meaning or trigger. The low-latency packaged baseline is uncompressed WAV/PCM, mono or stereo, with 48 kHz recommended. The actual Qt Multimedia backend must verify supported MIME types and prepare/load status; unsupported mappings fall through the event fallback chain to silence. Linux playback requires an available PipeWire or PulseAudio backend. Actual playback, backend negotiation and resource limits remain M14/M17 work.

The complete proposed contract, manifest examples, resolution and failure behavior are documented in [Provider Packages, Skin Compositions and Lifecycle](/foundations/provider-packages-and-skin-lifecycle/). It adapts D-129/D-130's package-group and editable-composition direction to QML and the eight-category provider model; it does not adopt the superseded JavaScript ESM provider root or compiled-generation JSON envelope.


---

## D-146 — M10 design-law and Qt Quick reconciliation register

**Status:** Owner-reviewed; the five owner choices are resolved or explicitly deferred by D-147 (2026-12-29). D-146 records the M10 reconciliation and remaining downstream implementation/conformance gaps.

The audit matrix is `M10-DESIGN-LAW-RECONCILIATION.md`. It classifies Geometry, Dimensions/Spacing, Color, Surface/Tokens, Material, Effects, Typography, Iconography, Motion, SFX, Components, Interaction and Accessibility, plus cross-cutting provider/runtime/performance boundaries.

### Reconciliation outcome

- The canonical provider model contains eight categories: Geometry, Material, Color, Effects, Typography, Iconography, Motion and SFX. Surface remains a specification-owned role registry; Interaction and Accessibility remain cross-cutting specification domains, not provider categories.
- Provider implementations are QML types, objects, properties and Components behind stable N0metry facades. No provider publishes a generic JSON render tree, JSON category-output map, JavaScript constructor API, renderer-neutral path record or compiled-generation envelope.
- M08 global/provider JSON and M09 package/skin JSON remain valid for their limited purposes: persistent user configuration and trusted installed-package/composition manifests. Neither is a visual-render payload.
- The approved Geometry, Dimensions, Color/N0ir, Surface and Material equations/semantic requirements are retained. The N0ir formulas, coefficients, default inputs and exact 21-role palette regression are not modified.
- Effects, Typography, Iconography and Motion remain planned laws; Interaction and Accessibility remain partially specified. M10 does not invent their missing parameters or behavior.
- Active-source contradictions corrected during M10 include the SFX eighth-category listing, provider settings paths/skin ownership, N0ir's identity as the default Color provider rather than a complete skin, withdrawn Geometry notch examples, and the obsolete request for a canonical serialized Geometry path schema. The public QML namespace, Architecture overview and Architecture-Risks register now reflect the eight-category model and accepted D-139/D-141 contracts, including the flat/file-loaded root rather than a provider-specific URI. Canonical Components are N0metry-owned framework implementations, not a provider category or “Components provider”. The Architecture overview uses M08 settings paths and identifies N0ir as the default Color provider; the Component API SFX example uses `/usr/share/n0metry/providers/<owner>.<pkg_group_name>/SFX/data.d/` with canonical package casing.

### Qt 6.12 fidelity findings

Qt Quick Shapes offers an RHI triangulation path and a documented software-backend QPainter path; changing path data can retriangulate and curves are flattened. QQuickPaintedItem normally renders into a QImage before texture upload, with an OpenGL-only framebuffer-object option from Qt 6.9. Qt Quick gradients expose stops, spread and spatial parameters but do not document a selectable linear-light-sRGB/OKLab interpolation space equivalent to the accepted Material law. MultiEffect combines common effects in a shader; blur and shadow are costly. ShaderEffect effects are not rendered by the software scene-graph backend.

Stock Qt facilities are implementation candidates, not the authority for Design Law semantics. Material/Geometry implementations must prove conformance. The software-backend limitation of shader effects must not be misreported as a lack of all Shape support.

### Owner decision outcomes (D-147)

1. **M10-OD-01 — Production backend profile: B accepted.** The Qt Quick software scene-graph backend is a reduced/basic compatibility fallback, not a full-fidelity production rendering target. Core application operation and already-approved Design Law semantics remain requirements where the backend can support them; backend-limited optional effects follow OD-02.
2. **M10-OD-02 — Missing-effect behavior: C accepted.** Optional effects may use an approved lower-cost equivalent that preserves the specified meaning, or be omitted with an actionable diagnostic. If a composition requires an unavailable effect, reject that candidate and retain the last-known-good composition. No semantically different effect is silently substituted; input, state, focus, accessibility and core content remain functional.
3. **M10-OD-03 — Color output redesign accepted.** The former Expressive/Restrained selection model is retired. Each of the 21 canonical `n0.color.*` tokens supplies `tint1` and `tint2` in both Light and Dark appearances. The selected Color provider computes both; Material chooses one or both to form paints/gradients. No universal tonal relationship is imposed on the slots, and no global/component tint selector exists.
4. **M10-OD-04 — Accessibility ownership direction accepted.** N0metry Runtime exposes read-only accessibility context/properties to provider layers. The selected Color provider owns its color contrast/accessibility controls and decides how to adapt its tint pair from that context. Detailed platform-mode precedence is not specified here and remains for the applicable platform-independent Color/Accessibility laws; Runtime does not independently replace the Color provider's semantic palette.
5. **M10-OD-05 — Numeric accessibility targets explicitly deferred.** Target size/separation, focus-indicator thickness/offset and related numeric accessibility geometry are assigned to the platform-independent Dimensions/Accessibility Design Laws. M10 selects no new numeric values. Existing approved WCAG Color contrast requirements remain unchanged.

### Downstream implementation/conformance gaps (not new semantic decisions)

- **M10-OD-06 — QML value/property signatures:** D-106 and D-116 settle Material orientation semantics (local versus viewport-aligned, full-affine behavior and singular-transform diagnostics). The exact typed QML access to `tint1`/`tint2` and Runtime accessibility context remains public API/runtime work; it does not reopen the approved semantic direction or revive D-127's superseded JavaScript/JSON API.
- **M10-OD-07 — Geometry numerical conformance:** D-051, D-083 and D-084 already make G2/G1 feasibility and adaptive-offset error bounds mandatory while leaving numeric tolerances and their combination rule open. Geometry implementation/conformance work must measure and propose the numeric profile; it must not change the accepted topology/offset laws without owner approval.

### Verification

The previous M10 documentation build #52477564604 and Qt 6.12.1 QML platform smoke #52477564745 passed on head `835a74dac4c8ff127015b23e03170d160aedad44`. They are prior-head evidence only. D-147's updates to the Color/Material laws, M10 owner ledger and the named-tint Visualizer require fresh docs/route and Qt 6.12.1 platform verification on the resulting Migration head. These workflows verify documentation and the existing provider fixture, not production Color/Material providers or a production accessibility bridge.

### Disposition

M10 is a specification reconciliation milestone. Its five owner choices are resolved or explicitly deferred under D-147. The two downstream implementation gaps remain assigned to later QML API/runtime and Geometry conformance work. M10 may be checkpointed complete only after the updated documentation build and Qt 6.12.1 QML platform smoke pass on the same Migration head. M11 must not start before that verification and the checkpoint commit.

The decision does not change PR #37's draft/open/unmerged governance or the sequential migration checkpoint process.

---

## D-147 — Owner decisions: Color tint pairs, accessibility ownership and QML fallback policy

**Status:** Owner-approved (2026-12-29). This decision resolves or explicitly defers M10-OD-01 through M10-OD-05 in D-146. It does not alter the closed 21-token Color registry, the 25-role Surface registry, the approved Material paint/compositing laws, or the Linux/QML-native architecture.

### D-147.1 — Software-rendering backend profile (M10-OD-01)

The Qt Quick software scene-graph backend is supported as a **reduced/basic compatibility fallback**, not as a full-fidelity production rendering target. The application must remain usable, and already-approved Design Law semantics remain mandatory where the backend supports them. Backend-dependent Effects that cannot be provided follow D-147.2. This does not remove D-117's requirement for a conforming CPU/raster Material path; software-backend Effects limitations are a separate capability boundary.

### D-147.2 — Effect degradation (M10-OD-02)

Use the hybrid policy:

- An optional effect MAY use an explicitly approved lower-cost equivalent that preserves its specified meaning; otherwise it MAY be omitted with an actionable diagnostic.
- If an active composition marks an effect as required and the current backend/device cannot provide it within supported resource limits, reject that candidate composition and retain the last-known-good composition.
- Effect failure MUST NOT disable or alter input, state, focus, accessibility, or core content. A semantically different effect MUST NOT be substituted silently.

The future Effects law must define optional/required semantics and approved degradation tiers before a production Effects provider can claim conformance.

### D-147.3 — Color tint-pair output contract (M10-OD-03)

The former Expressive/Restrained selection model is superseded. Every one of the 21 canonical `n0.color.*` tokens MUST publish two values in each supported appearance: `tint1` and `tint2`. Both values are computed and supplied by the active Color provider; the consumer does not select between two separately activated palette variants.

The tint slot names are semantic identifiers only. They do not prescribe that Tint 1 is lighter, darker, more saturated, less saturated, primary, secondary, or more prominent than Tint 2. A Color provider MAY produce a light/dark tonal pair, two coordinated accents, or another provider-defined pair that conforms to the semantic token's meaning and applicable Color/accessibility laws. The relationship is owned by the Color provider.

Material owns paint composition. A Material provider MAY use either tint for a solid paint or both as stops/inputs for a themed gradient or another approved paint expression. Material MUST NOT recalculate, normalize, or redefine the Color provider's tint values. The exact public QML value/property shape for addressing a token's two tint slots is downstream API work.

The built-in N0ir provider retains its current mathematical snapshot for this checkpoint: the existing first output is exposed as Tint 1 and the existing second output as Tint 2. Its current calculation scales (1.00 and 0.62) remain N0ir-specific implementation parameters, not universal semantics for other Color providers. No N0ir formula or expected numeric value is changed by this decision. A future change to N0ir's tint-generation relationship requires a separate Color-law revision and regression update.

Light and Dark remain first-class, independently designed appearances. Tint 1 and Tint 2 are both available in each appearance. There is no global, skin-level, or component-level Tint 1/Tint 2 selection setting. Users configure the supported Color-layer inputs (for N0ir: seed, Chroma, Contrast and Neon); they do not directly edit the derived token tint values.

### D-147.4 — Accessibility context and Color-provider ownership (M10-OD-04)

N0metry Runtime MUST expose read-only accessibility context/properties to provider layers. The active Color provider owns its color contrast/accessibility controls and MAY use the runtime-provided context to produce an adapted tint pair. Runtime MUST NOT independently override or replace the Color provider's semantic palette as a second Color engine. The exact Runtime QML property names/value shape and provider-consumption contract are downstream API/runtime work.

This decision does not specify detailed platform-mode precedence or claim that a production Linux accessibility bridge is already implemented. Those semantics belong in the applicable platform-independent Color/Accessibility Design Laws.

### D-147.5 — Numeric accessibility geometry deferred (M10-OD-05)

Numeric target size, target separation, focus-indicator thickness/offset, and related accessibility geometry are explicitly deferred to the platform-independent Dimensions and Accessibility Design Laws. M10 selects no new numeric values. Already-approved WCAG Color contrast requirements remain in force.

### Migration consequences

- Update the Color, Material, Design Token and configuration specifications to use tint-pair semantics and Color-provider ownership consistently.
- Keep M10-OD-06 (typed QML tint/accessibility-context properties) and M10-OD-07 (Geometry numeric conformance) as later implementation/conformance tasks.
- Complete M10 only after the updated documentation build and Qt 6.12.1 QML platform smoke pass on the same `Migration` branch head.
- Keep migration PR #37 draft and unmerged; do not modify `main`.


---

## D-148 — Geometry visual configuration belongs to providers, not application instances

**Status:** Owner-directed (2026-12-30).

Application-facing Geometry primitives expose only universal Qt Quick Item/layout inputs, including ordinary sizing dimensions and implicit dimensions. They do not expose writable corner, smoothing, border, shape-family, profile, or canonical Surface-role selectors. Public Geometry facades may expose read-only computed geometry/path, validity, and diagnostic outputs.

The active Geometry provider owns its complete profile vocabulary, all shape-specific parameters, and the mapping from the fixed N0metry-owned 25 canonical Surface roles to provider-local profile IDs. The provider root declares the recursive settings schema; installed values live only in its `defaults.json`, with user changes represented only by the provider's M08 partial override document. A provider may map every role to a square/no-corner profile without changing the application API.

The trusted N0metry Component/runtime supplies its immutable Surface role to the role-aware provider factory. Provider configuration may choose the visual geometry for that role but MUST NOT create, rename, redefine, omit, or remap the semantic identity of the role. Unknown or missing role mappings fail closed. This decision changes the public input/ownership boundary only; it does not approve or alter the provisional M12 intermediate profile, G1/G2 claims, tolerance values, parallel-offset laws, or general topology requirements.


---

## D-148 — Geometry visual configuration belongs to providers, not application instances

**Status:** Owner-directed (2026-12-30).

Application-facing Geometry primitives expose only universal Qt Quick Item/layout inputs, including ordinary sizing dimensions and implicit dimensions. They do not expose writable corner, smoothing, border, shape-family, profile, or canonical Surface-role selectors. Public Geometry facades may expose read-only computed geometry/path, validity, and diagnostic outputs.

The active Geometry provider owns its complete profile vocabulary, all shape-specific parameters, and the mapping from the fixed N0metry-owned 25 canonical Surface roles to provider-local profile IDs. The provider root declares the recursive settings schema; installed values live only in its `defaults.json`, with user changes represented only by the provider's M08 partial override document. A provider may map every role to a square/no-corner profile without changing the application API.

The trusted N0metry Component/runtime supplies its immutable Surface role to the role-aware provider factory. Provider configuration may choose the visual geometry for that role but MUST NOT create, rename, redefine, omit, or remap the semantic identity of the role. Unknown or missing role mappings fail closed. This decision changes the public input/ownership boundary only; it does not approve or alter the provisional M12 intermediate profile, G1/G2 claims, tolerance values, parallel-offset laws, or general topology requirements.


## D-149 — Shared default padding for Surface containers

**Status:** Accepted under owner-delegated implementation discretion (2027-01-02).

The owner delegated the unresolved M15 default-padding choice to the implementation agent. This decision selects one initial V1 semantic spacing alias, using only the already-approved D-032 foundation scale:

- The semantic alias is `n0.dimension.padding.surface`.
- It resolves to the foundation token `n0.dimension.space.16`, whose value is **16 nu**.
- The alias is the shared default content padding for `Primitives.Surface`, `DialogSurface`, `SidebarSurface`, and `FloatingPanelSurface`.
- The default is independent of the Surface role. Role identity names the visual meaning of a region; it does not choose its content padding.
- The property value remains the unscaled base value in `nu`. The QML implementation applies global UI scale once and the approved density factor once when calculating effective content insets. Padding is density-adjustable under D-033.
- Explicit per-instance `padding` and per-edge overrides remain supported. They are expressed in base `nu` and pass through the same resolver exactly once.

The 16-`nu` selection is the initial shared container-padding role, not a claim that every component, panel, gap, or inset uses 16 `nu`, and not completion of the remaining semantic spacing-token catalogue. Any additional role/value mapping requires its own specification decision. This decision closes the specific M15 mismatch between the Surface API contract and its implementation.
