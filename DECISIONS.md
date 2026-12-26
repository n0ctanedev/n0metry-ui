# N0metry Decision Record

This file records durable project decisions. It is not a substitute for the detailed rules in the public specification.

Status terms:

- **Accepted** — agreed direction; document and implement accordingly.
- **Deferred** — intentionally postponed.
- **Open** — not yet decided.
- **Provisional** — current working choice that still requires validation before it becomes a compatibility guarantee.

## D-001 — Project identity and governance

**Status:** Accepted

The project is named N0metry. N0ctaneTeam governs the canonical design laws and engine contracts. Anyone may use N0metry and develop compatible skins and providers.

## D-002 — N0metry is an ecosystem

**Status:** Accepted

N0metry includes a design specification, provider ecosystem, skin composition, central engine, global configuration/settings system, and platform renderers. It is not merely a theme or widget library.

## D-003 — Specification before implementation

**Status:** Accepted

The design specification is authoritative and framework-independent. Platform libraries implement the specification and must not redefine its canonical laws. Complete and review the V1 specification before Qt/Quickshell library implementation begins.

## D-004 — V1 platform scope

**Status:** Accepted

V1 focuses on Linux desktop, with Qt / Qt Quick and Quickshell as initial targets. Web support is deferred.

## D-005 — Provider categories

**Status:** Accepted

The provider categories are Geometry, Material, Color, Effects, Typography, Iconography, and Motion. Surface is the fixed, specification-owned semantic role vocabulary, not a provider category. There is no Surface Provider or Component Style Provider. Exactly one category layer per provider category is active in a resolved skin.

## D-006 — Skins are layer compositions

**Status:** Accepted

A skin is a composition of one selected category layer per provider category and their configurations. It is not a separate rendering engine or component library. The canonical Surface role vocabulary is shared and is not selected by the skin. Users may install multiple skins and switch between them.

## D-007 — Provider source language

**Status:** Superseded by D-119 (2026-12-24)

Historical decision: Lua was previously selected as the layer-definition language direction. The owner later selected a TypeScript-authored, portable JavaScript Engine and JavaScript ECMAScript modules for provider roots. No Lua runtime is part of the current provider architecture.

## D-008 — Engine-owned contracts

**Status:** Accepted

The engine defines canonical output fields, types, APIs, and semantics. Providers supply values conforming to those contracts. Providers may perform internal calculations but must not redefine canonical output fields or add incompatible arbitrary fields.

## D-009 — Provider compilation

**Status:** Accepted

The central compiler executes provider compilation functions. Provider code is not executed by Qt or Quickshell applications. The compile function receives the supported engine API and effective provider configuration and returns validated structured output.

Compiled output contains resolved data and assets, not executable functions or closures.

## D-010 — Incremental compilation

**Status:** Accepted

The initial composition compiles every active category layer required by the selected skin. Changes to active layer source, declared modules, dependencies, version, relevant configuration, or contract inputs invalidate affected outputs. Unchanged and inactive layers are not unnecessarily compiled.

Dependency-aware invalidation and content hashing are the intended design direction.

## D-011 — Global configuration precedence

**Status:** Superseded in configuration scope, storage, and precedence semantics by D-130 (2026-12-26); retained for historical context.

The earlier model described one combined chain of provider defaults → administrator-owned `/etc/n0metry/` configuration → user overrides. That interpretation is no longer current. D-130 separates Engine-owned global/system configuration from provider-owned settings, stores both in user scope, and defines independent resolution paths. The principles that configuration is modular and N0metry has no per-application configuration remain accepted.

## D-012 — Settings and live updates

**Status:** Accepted; provider-setting scope clarified by D-130.

Category-layer providers expose machine-readable metadata for their own provider-level settings. The N0metry Settings Application discovers those options and generates suitable controls. The central configuration manager validates changes, handles schema migration, and publishes live updates to compatible applications.

N0metry-wide global/system settings (such as appearance mode, contrast mode, and seed colours) are owned by the N0metry specification/Engine, not by provider metadata. They are presented by the N0metry Settings UI and supplied to providers as authoritative read-only inputs where relevant. Providers MUST NOT define, own, or override these global settings.

## D-013 — Geometry direction

**Status:** Accepted direction; detailed contract expanded by D-043 and D-047–D-057, then extended by D-058–D-066

Geometry is vector-based and expressed through an engine-owned renderer-independent shape/path model with ordered contours and typed path features. Supported patterns include four-corner treatments, opposing-corner pairs, and slanted edges. The canonical chamfer/slant angle is 45 degrees. Notches are not part of this Geometry scope; the separate Frame concept is deferred.

Corner configuration includes power, one shared radius/extent size parameter, and smoothing. The exact cut/round endpoints, continuous morph, linear progression, circular arc, smoothing scope, join continuity, shared defaults, zero-radius behavior, and proportional constraints are recorded in D-043 and D-047–D-054. The canonical renderer-independent path model and custom-profile conformance are recorded in D-055 and D-057. Providers may define custom profiles but cannot redefine canonical geometry semantics.

SVG is supported for import/export; the engine-owned renderer-independent shape/path model is canonical. Oversized geometry is automatically constrained proportionally and must remain valid.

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

Historical direction: V1 was previously explored as two generation modes, N0ir single-seed and Prism dual-seed. Subsequent owner-directed work completed the four-model comparison and selected OKLCH/N0ir as the built-in V1 default. Prism's dual-seed prototype is not a current built-in provider requirement. The durable principles from this early direction remain: Color generation belongs to the active Color provider, source inputs are mathematically transformed into semantic roles, Chroma and Contrast are separate controls, and wallpaper-driven dynamic generation is V2. D-102–D-104 define the current N0ir V1 algorithm and defaults; D-127 defines its engine-facing typed Color category contract.

## D-016 — Accessibility

**Status:** Accepted

Accessibility is mandatory. WCAG 2.2 AA is the baseline for applicable contrast and interaction requirements, supplemented by desktop-specific accessibility requirements.

## D-017 — Performance controls

**Status:** Accepted

Performance settings control rendering restrictions and quality (for example blur passes/quality, shadow quality, glow resolution, and effect limits). N0metry will not define named Lightweight/Balanced/Visual performance presets as the primary model. Users can enable or disable supported effects individually.

## D-018 — Extensibility and canonical changes

**Status:** Accepted

Community creators may develop compatible skins and providers using existing contracts. New canonical primitives, output fields, or design laws must be proposed and reviewed through a pull request. Prefer extending existing abstractions over duplicating them.

## D-019 — Renderer separation

**Status:** Accepted

The N0metry engine resolves and compiles providers into ready-to-consume output. Platform renderers consume that output and perform normal rendering. They do not interpret provider source or execute provider calculations.

## D-020 — Deferred work

**Status:** Deferred

The web implementation and wallpaper-driven color extraction/advanced dynamic color engine are outside V1. They may be addressed in later versions without changing the framework-independent authority of the specification.

## D-021 — Provider compile output uses engine-owned API contracts

**Status:** Accepted base principle; source-language wording superseded by D-119

A provider root receives the Engine-owned N0metry API and effective validated configuration. It performs its own internal calculations and returns values using only Engine-defined category output contracts and supported typed values. D-119–D-123 define the current JavaScript runtime, root-composition, host, and JSON-output direction.

The Engine owns canonical variable names, fields, types, units, and semantics. Providers set values; they do not add or redefine canonical output variables. Exact namespaces, constructors, schemas, and signatures remain to be specified.

## D-022 — Provider invalidation is dependency-aware

**Status:** Accepted

Changes to an active provider's source, declared dependencies, version, relevant effective configuration, or contract inputs invalidate that provider's affected result and downstream outputs. Unchanged or inactive providers are not unnecessarily compiled. Content hashes are preferred to modification timestamps as the basis for cache validity.

## D-023 — Initial ruler-and-compass logo concept

**Status:** Superseded / Rejected

The initial concept used a ruler and compass to form the N. The owner explicitly rejected this design and requested a new, more intentional geometric N while retaining the monitor concept. The ruler-and-compass motif MUST NOT be reintroduced.

## D-024 — High-level design principles

**Status:** Accepted

N0metry is functional-first, system-wide coherent, abstraction-first, modular, framework-independent, globally configured, accessible by design, performance-aware, deterministic, and safely extensible. Detailed visual-domain specifications must follow these principles.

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

The owner approved that every cross-category-layer dependency be declared, versioned, and consumed only through the upstream category layer's published engine-owned output contract. Layers must not import another category layer's private source or hidden state. The composition graph MUST be acyclic. The current initial direction is: specification-owned Surface role vocabulary is available as shared meaning; Geometry defines role regions; Material joins those roles and may consume Color output; Effects may consume declared Geometry, Material, and Color outputs. Additional edges require explicit versioned declarations and review. Surface itself is not a provider category.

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

## D-055 — Engine-owned renderer-independent shape/path model

**Status:** Accepted direction (owner approval: 2026-12-17); schema and primitive catalogue open

The canonical Geometry representation is a renderer-independent, engine-owned shape/path model. It represents a shape as one closed, ordered outline of typed edges, corners, and supported path features. Providers submit values through this contract and MUST NOT redefine its primitives or publish renderer-specific path data. SVG is a supported import/export interchange format, not the canonical internal representation. Exact schema, coordinate convention, path primitives, and serialization remain open.

## D-056 — Notches as Geometry edge features

**Status:** Superseded (owner clarification: 2026-12-17)

The earlier proposal to define notches as standardized Geometry edge features is withdrawn. Notch behavior MUST NOT be specified as part of the Geometry path model. The owner has reserved Frame as a separate future design concept; its scope and behavior are not yet defined.

## D-057 — Custom Geometry Provider profiles conform to canonical laws

**Status:** Accepted (owner approval: 2026-12-17)

Geometry Providers MAY define custom shape profiles and edge arrangements. Custom profiles MUST use the engine-owned renderer-independent shape/path model and conform to canonical coordinates, dimensions, corner interpolation, circular endpoints, smoothing semantics, join continuity, contour validity, proportional constraints, and output contracts. Providers MUST NOT redefine canonical geometry laws or publish renderer-specific geometry contracts.

## D-058 — Frame is separate from Geometry; notch proposal withdrawn

**Status:** Accepted clarification (2026-12-17); Frame design deferred

The owner withdrew the earlier notch-feature direction. Notches are not part of the current Geometry path/edge model and MUST NOT be designed into this Geometry specification. Frame is a separate concept that will receive its own future design discussion. Its purpose, structure, provider/domain ownership, and relationship to Geometry remain intentionally undefined until that discussion. D-056 is superseded.

## D-059 — Shape-local coordinate units

**Status:** Accepted (owner approval: 2026-12-17)

All canonical Geometry path coordinates, points, control points, radii, and dimensional path parameters MUST use shape-local N0metry Units (nu). They are not device pixels or arbitrary renderer-native units. Fractional nu values remain permitted under the shared dimensional precision rules.

## D-060 — Canonical shape coordinate orientation

**Status:** Accepted (owner approval: 2026-12-17)

The canonical shape-local coordinate origin is at the top-left. The positive X axis points right, and the positive Y axis points downward. Every Geometry Provider and renderer adapter MUST use this orientation consistently. The exact local-bounds normalization and serialization fields remain open.

## D-061 — SVG-like canonical path command coverage

**Status:** Accepted direction (owner approval: 2026-12-17); exact schema/serialization open

The engine-owned renderer-independent path model MUST support a broad SVG-like command set, including move-to, line-to, horizontal/vertical line-to, cubic and quadratic Bezier curves, smooth cubic and quadratic curves, elliptical arcs, and close-path. Both absolute and relative command forms MUST be supported. SVG path strings remain an interchange format; the canonical internal representation is a typed engine-owned model with equivalent command semantics.

## D-062 — Closed contours, stroke-only open paths, and winding

**Status:** Accepted (owner approval: 2026-12-17)

Filled shapes MUST use closed contours. Open paths MAY be used only for explicitly defined stroke-only semantic roles. Compound shapes MAY contain multiple contours and internal holes. Outer contours MUST wind clockwise and internal hole contours counter-clockwise in the canonical top-left-origin, positive-Y-down coordinate system. The exact fill-rule field and serialization remain schema details.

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

Invalid custom shape/path geometry MUST cause the candidate resolved generation to fail validation. This includes malformed or unsupported command data, impossible contour topology, invalid compound-contour winding/fill results, and an offset that cannot be resolved into valid geometry after the approved constraints are applied. The system MUST NOT skip the invalid shape and publish the remaining provider output, nor publish a partial generation. The last-known-good generation MUST remain active, following the atomic publication rule in D-042. Diagnostics SHOULD identify the invalid shape/contour and the violated contract without altering the published generation.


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

The canonical Geometry model MUST support renderer-independent affine transforms for translation, scaling, rotation, and shear. Transform meaning MUST be owned by the Geometry contract and MUST NOT be delegated to renderer-specific matrix conventions. Transform data remains attached to the relevant shape/path groups. The canonical convention uses column vectors and parent × local composition, so local transforms apply first. Negative scaling/reflection is permitted, followed by contour-winding normalization. Final bounds are normalized only after the complete transform stack, using a final shape-root translation. Exact typed fields, matrix serialization, and degenerate-transform validation remain open.

## D-072 — Full SVG-like elliptical arcs and geometry-only SVG interchange

**Status:** Accepted (owner approval: 2026-12-17); exact serialization/mapping open

Elliptical-arc path commands MUST expose X and Y radii, axis rotation, large-arc flag, sweep flag, and endpoint. SVG import/export MUST cover path geometry and compound contours only. SVG paint, styling, gradients, filters, masks, and material semantics are outside the Geometry interchange contract. SVG path strings remain an interchange format, not the canonical internal representation.

## D-073 — Geometry and Material stroke responsibility split

**Status:** Accepted and refined by D-088–D-090 (owner approval: 2026-12-17); stroke-width token and role catalogue open

Geometry owns the canonical shape boundary/path, cap and join geometry, frame/border/stroke-like regions, and stroke-alignment contract. Centered alignment is the default, with inside/outside alignment available only through explicit semantic roles. Material supplies paint for the Geometry coverage associated with the same canonical Surface role; Geometry MUST NOT define Color values, fills, gradients, textures, or other Material properties.

## D-074 — Shared proportional constraints use one common reduction factor

**Status:** Accepted (owner approval: 2026-12-17); exact bound calculation open

When geometry features exceed valid local bounds, the system MUST apply one common reduction factor to the smallest affected shared geometry group. All features in that group MUST be reduced together so relative proportions and shared values are preserved. The group MUST be no broader than necessary to preserve the affected shared relationship. This rule also applies when constraining an oversized inward inset to the largest valid value.


## D-075 — Typed canonical path-segment records

**Status:** Accepted (owner approval: 2026-12-17); exact field schema/serialization open

Canonical compiled paths MUST use typed segment records with explicit Move, Line, Bezier, Arc, and Close record kinds. Bezier records represent quadratic or cubic curves with their required control points and endpoint. Arc records carry X/Y radii, axis rotation, large-arc flag, sweep flag, and endpoint. Smooth Bezier and horizontal/vertical line input commands normalize into ordinary Bezier and Line records.

## D-076 — Normalize compiled paths to absolute coordinates

**Status:** Accepted (owner approval: 2026-12-17)

Geometry input MAY use absolute or relative path commands. Before canonical compilation, relative coordinates MUST be resolved so all path points, Bezier control points, and Arc endpoints are absolute in the applicable shape-local coordinate frame. Canonical compiled path records MUST NOT retain relative command forms.

## D-077 — Preserve affine transforms on shape/path groups

**Status:** Accepted (owner approval: 2026-12-17)

Canonical affine transform data MUST remain attached to its relevant shape/path group. Transforms MUST NOT be flattened prematurely into child path coordinates. The model supports translation, scaling, rotation, and shear independently of renderer APIs.

## D-078 — Parent/local affine-transform composition

**Status:** Accepted (owner approval: 2026-12-17)

The canonical affine convention uses column vectors. A composed transform is M_total = M_parent × M_local; the local transform is applied first, followed by its parent transform.

## D-079 — Reflection and transformed contour winding

**Status:** Accepted (owner approval: 2026-12-17)

Negative scaling MAY reflect Geometry. After the complete transform stack, contour winding MUST be normalized to the canonical direction while preserving each contour's outer, hole, or nested-island role. The transform hierarchy MUST remain represented; child paths MUST NOT be flattened solely to correct winding.

## D-080 — Normalize bounds after the complete transform stack

**Status:** Accepted (owner approval: 2026-12-17)

The final bounds of the entire transformed compound shape MUST be calculated after its complete transform stack. The top-left of those final outer bounds MUST be placed at (0,0) using a final shape-root translation. Child path data and group transforms remain retained rather than being flattened to perform normalization.

## D-081 — Explicit closure for filled contours

**Status:** Accepted (owner approval: 2026-12-17)

Every filled contour MUST include an explicit Close path-segment record. Missing closure is invalid and MUST NOT be silently inferred. Open paths MAY be used only for explicitly designated stroke-only roles.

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

Geometry-only SVG import MUST ignore paint, material, and styling attributes. The importer MUST emit structured diagnostics identifying ignored non-geometry data. Such attributes MUST NOT become opaque Geometry metadata or be imported as Material paint or Surface-role values through the Geometry contract.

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

## D-105 — Material provider output is typed and renderer-independent

**Status:** Accepted; rendering-boundary wording clarified by D-122 (2026-12-24)

One active Material category layer publishes one typed, declarative, renderer-independent output through the Engine-owned Material contract. The Engine accepts only known, versioned fields and typed paint expressions; unknown or arbitrary source/style strings are rejected rather than passed through as generated renderer code.

The Engine combines the validated Material category output with other active category outputs in one complete JSON generation. Rendering frameworks consume that JSON and implement native styling/drawing themselves. The Engine does not generate QSS/QML/CSS, shaders, or platform drawing operations and does not define a renderer adapter ABI. Material remains a data contract; the renderer owns evaluation and drawing.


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

## D-117 — Linear-sRGB V1 compositing and renderer-owned semantics

**Status:** Accepted (owner approval: 2026-12-24); execution ownership clarified by D-122

The canonical V1 Material working/compositing space is linear-light sRGB. The only V1 compositing operator is premultiplied Porter-Duff source-over.

Every conforming renderer MUST preserve the same Geometry coverage, Color resolution, paint sampling, orientation, alpha construction, and source-over semantics. A renderer without a GPU implementation MUST provide a conforming CPU/raster path. If neither path can satisfy the required semantics, the rendering framework reports that the behavior is unsupported and MUST NOT silently force opacity, replace the paint, substitute a Color token, or alter orientation. GPU/CPU numeric tolerances are renderer-conformance details. The Engine does not negotiate graphics capabilities or emit renderer capability diagnostics.


## D-118 — Provider-selected Material module composition (historical; superseded by D-120)

**Status:** Superseded by D-120 (2026-12-24)

Historical decision: the Material root could either compose its modules or declare them for Engine-managed composition. D-120 makes root-owned composition mandatory. A provider root explicitly imports and composes all of its modules, then returns one complete Material map. The Engine never scans folders, chooses module lists, or merges partial module contributions.

The final Material map still has one { fill, opacity } definition for every canonical Surface ID, and final validation remains Engine-owned.


## D-119 — TypeScript-authored Engine and JavaScript provider runtime

**Status:** Accepted (explicit owner direction: 2026-12-24); compatibility target specified by D-126

The N0metry Engine is authored in TypeScript and distributed as one portable JavaScript ECMAScript-module bundle. The runtime artifact is ordinary JavaScript. Browser, QML, and other JavaScript hosts do not execute TypeScript source directly. Provider roots use JavaScript ECMAScript modules; provider authors MAY use TypeScript if it is transpiled to supported JavaScript before the host loads it.

The Engine MUST remain host-neutral: it MUST NOT depend on browser globals/DOM, Node.js APIs, or Qt/QML-specific globals. D-126 specifies ECMAScript 2016 syntax/built-ins as the V1 baseline; the minimum Qt/Quickshell release and integration matrix remain open. This decision supersedes D-007's Lua selection and the language portions of D-021/D-038.

## D-120 — Provider roots own module loading and composition

**Status:** Accepted (explicit owner direction: 2026-12-24)

Each category layer has one root JavaScript ECMAScript module. The host loads the root and its standard ECMAScript import graph from any host-supported location, then supplies the root module to the Engine. A root may live in a local file, application resource, URL, or other location supported by the host; N0metry imposes no fixed folder, filename, sibling-module directory, or provider-group layout.

The root owns its explicit imports, helper modules, module composition, order, internal calculations, and complete category output. D-124 specifies one default-exported descriptor with metadata and a synchronous compile(context) entry. The Engine invokes that entry with the canonical n0 API, validated provider settings, and declared category dependencies, then validates the complete result. The Engine MUST NOT scan directories, infer module membership, pick module order, or merge partial module contributions.

This decision supersedes D-110's fixed .lua/.d source layout and D-118's Engine-managed assembly option. It retains the root-entry principle, canonical category outputs, explicit cross-category dependencies, and Engine-owned final validation. Provider packaging, installation, discovery, and distribution remain separate.

## D-121 — Direct host API and host-owned source loading

**Status:** Accepted; V1 API shape specified by D-125 (2026-12-24)

Web, QML/Qt, Quickshell, CLI tools, and other supported hosts communicate directly with the portable Engine module through its public JavaScript API. The host supplies selected provider roots and effective global configuration, requests compilation when relevant inputs change, reads actionable diagnostics, and retrieves the compiled JSON.

The host owns platform-specific source loading/module resolution, file watching or update scheduling, and persistence of the returned JSON. The Engine MUST NOT require filesystem or network access, a background daemon, or a mandatory IPC protocol. D-125 fixes the V1 surface as `createEngine()` plus synchronous `engine.compile(request)`; root loading remains host-owned, and host background scheduling remains outside the API.

## D-122 — One complete renderer-independent JSON generation

**Status:** Accepted (explicit owner direction: 2026-12-24)

Every successful Engine compilation produces one complete, versioned JSON document for the active N0metry generation. It combines all active category outputs and resolved data, including canonical Color values, Surface-to-Color pairings, Geometry, Material, Effects enablement and parameters, Typography, Iconography references/metadata, Motion, and required configuration/compatibility information.

The compiled document is a full snapshot, not a directory tree of category outputs. Values MUST be declarative and JSON-compatible. The output MUST NOT contain provider source, functions, closures, executable callbacks, shader source, QSS/QML/CSS/HTML, renderer-native objects, or framework-specific drawing instructions.

The Engine does not render, lower values into platform APIs, choose GPU/CPU paths, or negotiate renderer capabilities. Qt/QML, Quickshell, web, and other renderers consume the JSON and implement rendering themselves while preserving the canonical design semantics. The exact JSON schema/versioning, asset representation, and host persistence mechanism remain open.

## D-123 — Basic actionable provider failure logs

**Status:** Accepted (explicit owner direction: 2026-12-24); exact format open

Engine failures should be reported as basic, understandable, actionable logs. Where available, a log identifies where the error occurred (provider root/module, line/expression, setting, role, or output field), what failed and why, and what the provider author should inspect or change.

A large structured renderer-capability protocol is not required. Renderer implementation/capability failures belong to the rendering framework, not to the Engine. The exact log formatting, severity, and optional machine-readable fields remain open.


## D-124 — Default-exported provider descriptor and synchronous root entry

**Status:** Accepted V1 provider-root contract (2026-12-24)

Each category-layer root MUST expose one default-exported descriptor object. The descriptor contains:
- `metadata`: stable provider ID, category, provider version, `apiVersion`, declared dependencies, and settings metadata.
- `compile(context)`: the synchronous entry function that returns the complete category output.

The Engine reads the default export only. Named exports MAY exist for internal helpers/tests, but are not additional provider entry points. The compile context contains the Engine-owned `n0` typed API, validated effective provider `settings`, and a read-only `dependencies` map containing only declared dependency outputs.

Provider roots and their static ESM import graphs MUST be deterministic and side-effect-free at module initialization. The root MUST NOT use dynamic imports, top-level await, external I/O, wall-clock time, uncontrolled randomness, mutable module-global state, or host-specific globals. The compile entry MUST return synchronously; Promises/thenables are invalid provider output. Module loading and top-level evaluation remain host responsibilities and are inside the provider trust boundary.

This decision fixes the root export and invocation shape, not the full settings schema, provider ID grammar, semantic-versioning policy, dependency-range syntax, category-specific output schemas, or the exact n0 constructor declarations.

## D-125 — Direct synchronous Engine compilation API

**Status:** Accepted V1 host-facing API (2026-12-24)

The Engine bundle exposes `createEngine()`, which creates an independent Engine instance. The instance exposes `compile(request)`, a synchronous operation that accepts:
- `providers`: exactly one loaded default-exported provider descriptor for each canonical provider category.
- `configuration`: the effective global configuration after the approved layer-defaults → system → user precedence.

The Engine validates root descriptors, resolves the declared acyclic category dependency graph, invokes roots in deterministic dependency order, supplies each root only the outputs it declared, validates complete category outputs, and returns one `CompileResult`.

A successful result contains `ok: true` and one complete serialized JSON document. A failed result contains `ok: false` and actionable diagnostics, with no partial JSON document. The host publishes/persists only successful JSON and retains its last-known-good generation on failure. The host remains responsible for loading modules, observing changes, scheduling/background execution, persistence, and notifying renderers. The Engine does not expose file-watch, network, storage, daemon, or IPC APIs.

Provider execution is synchronous to keep one invocation model across supported hosts. Browser hosts may load ESM modules asynchronously before compilation; that loading is outside `engine.compile()`. Hosts that need non-blocking UI behavior own the worker/thread/runtime scheduling.

## D-126 — ECMAScript 2016 V1 compatibility baseline

**Status:** Accepted V1 language baseline (2026-12-24)

The Engine's single ESM bundle and transpiled provider roots target ECMAScript 2016 (ECMA-262 7th edition) syntax and standard built-ins. The Engine and provider roots MUST use ESM and MUST NOT rely on browser, Node.js, Qt/QML, or Quickshell globals.

Provider roots use static imports only. Dynamic imports and top-level await are outside the V1 provider contract. The host resolves and loads the full import graph before handing the default-exported root descriptor to the Engine. The Engine remains authored in TypeScript; its release build explicitly targets ES2016 and emits one ESM bundle. Provider TypeScript, when used, MUST be transpiled to JavaScript compatible with this same baseline.

This is a JavaScript language/module target, not a declaration of the minimum supported Qt/Quickshell release. The minimum host version and end-to-end compatibility matrix remain open and MUST be tested before implementation release.


## D-127 — V1 typed Material and Color authoring APIs and category output schemas

**Status:** Accepted as the category-level V1 contract under the owner-directed API-design workstream (2026-12-25). The contract is specified in [Material and Color Provider API V1](/reference/material-color-api-v1/). It extends D-105, D-108, D-111, D-112–D-117, and D-124–D-126 without changing the Engine/host API or renderer responsibility split.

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


## D-128 — Compiled-generation JSON envelope proposal

**Status:** Proposed; outer-envelope direction confirmed by the owner (2026-12-26). D-128 is not yet an accepted or implementation-ready complete-document schema. The review draft is [Compiled Generation JSON Envelope V1 — Proposal](/reference/compiled-generation-json-v1/).

The owner confirmed one versioned, renderer-independent JSON document with exactly four top-level sections:

- `schema`: stable format identifier and document schema version, distinct from provider API versions.
- `selection`: optional named-skin identity metadata, producing Engine identity, and complete provenance for all seven selected provider roots.
- `configuration`: only effective global configuration relevant to the generated visual output, after defaults → system → user precedence.
- `categories`: one complete validated output for Geometry, Material, Color, Effects, Typography, Iconography, and Motion.

The owner also confirmed these composition/provenance rules:

- A skin remains a composition of provider layers and their configurations (D-006). A named-skin identity may be serialized when one exists; an unnamed custom composition uses no skin identity. The seven-provider map is always the authoritative composition and MUST NOT be inferred from a skin name.
- Each provider root is identified by provider ID, version, and API version. Its declared dependency provenance is included, and the compiled document identifies the producing Engine by its identity/build and API identity. The exact dependency-edge and version/build record shapes remain governed by the later provider metadata/compatibility contracts.
- The configuration section is not a dump of all user preferences or raw source files. It contains only effective global settings relevant to the generated visual output. Its exact fields and the compile-time versus renderer-runtime split remain open.

The envelope keeps category payloads nested and category-owned. It reuses D-127's Material and Color payloads without copying Color values or introducing a second resolved-color table. It adds no Surface provider, renderer-specific fields, provider source/module paths, timestamps, random generation IDs, or partial outputs.

The proposal does not freeze category payload schemas beyond D-127. Geometry's exact typed shape/path/transform records remain open; Effects, Typography, Iconography, and Motion require their design laws before their APIs can be defined. Asset representation, JSON canonicalization, numeric representation, and migration policy also remain open.

**Remaining owner decision:** whether the eventual document should reserve a top-level asset manifest or keep asset references entirely inside category-owned payloads. D-128 MUST remain proposed until this is decided and the decision register is updated.


## D-129 — Skin packs, editable compositions, and provider settings

**Status:** Owner-confirmed architecture direction; detailed package/configuration/API contracts remain open (2026-12-26).

The owner clarified that users must be able to install and apply a complete skin as one selectable package (for example, N0ir), while also being able to deconstruct that selection into its individual category-layer providers and customize those providers through the UI.

- Keep exactly the seven canonical provider categories from D-005. A **category-layer provider** implements one category. A **skin pack** is a higher-level installable bundle/preset whose manifest groups or references category-layer providers; it is not an eighth category and does not bypass the seven category-root contracts.
- A skin pack is applied as one choice. The Engine resolves its manifest into the explicit mapping of one selected category-layer provider per category. That mapping is the actual composition and remains authoritative even when it originated from a named pack.
- The Engine MUST expose N0metry-specific composition operations to the UI: resolve/apply a skin pack, inspect/deconstruct the resolved provider mapping, validate provider replacements/settings, and compile the resulting composition. Exact API names and custom-composition persistence format remain open.
- Deconstruction exposes the package's provider mapping for edits; it does not mutate or fork the installed source package. A customized composition may be saved separately and may retain source-pack provenance. The effective provider mapping records every replacement.
- Preserve the portable Engine boundary: the host/package mechanism installs, updates, removes, locates, and loads files/modules, and reads/writes persistent configuration. The Engine consumes supplied manifests/descriptors and owns portable resolution, validation, composition, and compilation; it MUST NOT gain filesystem, network, or package-manager dependencies.
- Provider-level settings belong to installed category-layer provider identities and MUST be retained for all installed providers, active or inactive. Provider packages ship per-layer defaults and settings metadata. The storage and resolution model for these settings is clarified and superseded by D-130: package `defaults.json` first, then the user-owned per-package/category override. This is separate from global/system configuration.
- Do not write user overrides into package-owned provider directories; package directories may be read-only and package-manager-owned. D-130 confirms the global filename and per-category provider override path convention. Path encoding, settings schemas, migrations, and any future per-skin overrides remain open.
- A provider uses its stored settings wherever it is selected. Per-skin overrides are not implied and would require a separately approved precedence rule.
- Skin-pack manifest format, install/distribution lifecycle, bundled-versus-external provider references, partial-pack behavior, and asset ownership/representation remain open.

D-129 clarifies the logical model and responsibility boundary. It does not finalize package archives, installation mechanics, Engine method signatures, provider settings schemas/migrations, or asset serialization. D-130 confirms the global and provider-override file paths.


## D-130 — Separate global/system configuration from provider settings

**Status:** Owner-confirmed architecture direction (2026-12-26); global filename confirmed as `global.json`. Global schema, provider settings schema, and merge details remain open.

The owner clarified that N0metry has two independent configuration domains. The term **system configuration** means N0metry-wide settings that all providers follow; it does NOT mean administrator-owned files or a configuration directory under `/etc`.

### A. Global/system configuration

- Contains N0metry-wide values such as Light/Dark appearance, contrast mode, seed colours, and other specification/Engine-owned visual policy.
- Is owned by the N0metry specification and Engine. Providers MUST NOT define these settings in their metadata, provide competing defaults for them, or override them.
- Is user-configurable through the N0metry Settings UI and stored in the user-owned file `~/.local/share/n0metry/global.json`. The global schema remains open.
- Is resolved by the Engine/configuration manager and supplied to provider roots as a separate, read-only global/system input where relevant. It MUST NOT be merged into a provider's own `settings` object.

### B. Provider-level settings

- Each category-layer provider owns only the settings it exposes through its machine-readable metadata/schema.
- Provider packages are installed beneath `/usr/share/n0metry/providers/<owner.pkg_name>/`. A package/group may contain one or more category-layer directories; it need not implement all seven categories.
- Each category-layer directory contains its own root and package-owned defaults/metadata. The owner-approved example structure is:

~~~text
/usr/share/n0metry/
  providers/
    n0ctanedev.n0ir/
      geometry/
        provider.mjs
        defaults.json
        metadata.json
        data.d/
          <provider-owned definitions and data>
      color/
        provider.mjs
        defaults.json
        metadata.json
        data.d/
          <provider-owned definitions and data>
    namanDev.sexy/
      effects/
        provider.mjs
        defaults.json
        metadata.json
        data.d/
          <provider-owned definitions and data>
~~~

- Mutable provider-level settings are user-owned and stored per package/category under `~/.local/share/n0metry/<owner.pkg_name>/<category>.json`. For example: `~/.local/share/n0metry/n0ctanedev.n0ir/geometry.json` and `color.json`.
- The configuration manager MUST first read the selected category layer's `defaults.json`, then overlay the corresponding user configuration file when present. Missing user files leave the package defaults effective. Only explicitly configured values override defaults; exact nested merge semantics and schema migrations remain open.
- Provider configuration is retained for all installed category layers, active or inactive. Switching skin packs or replacing a category selection MUST NOT discard another provider's saved settings.
- The same category-layer provider uses its saved settings wherever selected. Per-skin overrides are not implied.

### Separation and responsibilities

The global/system configuration and provider-level settings are independent inputs, not one precedence chain. Global/system configuration is N0metry-owned and authoritative; provider-level settings are provider-owned within their category contract. A provider may consume relevant global values but cannot redefine or override them.

The host performs package installation and filesystem reads/writes. The portable Engine/configuration manager resolves the two configuration domains, validates their schemas, and supplies distinct read-only global inputs and validated provider settings to the appropriate provider roots. Exact Engine context field names remain part of the API contract.

There is no administrator configuration layer under `/etc/n0metry/` in this model. The global/system settings and mutable provider overrides live in user scope. The package installation root remains `/usr/share/n0metry/providers/`.

D-130 supersedes D-011's single three-stage configuration chain and clarifies the provider-settings portion of D-129. It does not freeze provider settings schemas/migrations, nested merge rules, package lifecycle, or per-skin overrides.
