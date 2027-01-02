# N0metry Vision

## Mission

N0metry provides Linux desktops with a unified, extensible UI design ecosystem: shared mathematical and semantic Design Laws, stable QML application components, replaceable QML providers, and coherent configuration across compatible desktop applications.

The goal is for independent applications to feel like one coherent Linux desktop ecosystem while allowing users and creators to change the visual language without rewriting applications.

## Product identity

N0metry is:

- Owned and governed by N0ctaneTeam.
- Open for anyone to use and extend under the project's eventual licensing and contribution terms.
- A design language and Linux/QML desktop framework, not merely a Qt stylesheet or widget collection.
- Functional-first, with a minimal but recognizably futuristic Sci-Fi character.
- Familiar and readable even when its visual treatment is distinctive.
- Modular enough for independent creators to develop compatible QML providers and skins.

N0ctaneTeam governs the canonical Design Laws and public QML contracts. Community creators may build compatible providers and skins, but cannot redefine canonical role meanings or component semantics without a reviewed specification change.

## Long-term experience

A user should be able to install a skin, switch provider implementations, adjust global appearance preferences, and have compatible Qt Quick applications update coherently.

An application imports canonical N0metry QML modules and uses stable N0metry components. It does not import N0ir or another provider implementation to construct ordinary UI and does not maintain a separate N0metry appearance store.

A skin selects one QML provider implementation for each of the eight provider categories: Geometry, Material, Color, Effects, Typography, Iconography, Motion, and SFX. SFX supplies customizable interaction sounds through N0metry's semantic event system; it is separate from visual Effects and Motion.

The settings experience exposes global appearance preferences separately from settings owned by individual providers. Changes are coordinated by the Linux host/runtime so independent QML engines can observe consistent configuration.

## Visual direction

The intended identity is Sci-Fi, neon-capable, and geometric while remaining restrained enough for everyday use.

The system prioritizes:

1. Function, clarity, and information hierarchy.
2. Uniform geometry and component behavior.
3. Readability and accessibility.
4. User-controlled density, typography, and appearance.
5. Performance-aware visual effects.
6. Extensibility without fragmentation.

N0ir remains the built-in/default provider skin. Approved Geometry and Color mathematics, palette snapshots and visual semantics remain authoritative regardless of how the QML implementation draws them.

## Supported platform

The supported N0metry runtime is Linux desktop + Qt Quick/QML. Ordinary Qt Quick applications are first-class consumers. Quickshell is an optional integration target for desktop-shell panels, widgets, lock screens and related shell behavior; the general N0metry component API does not depend on it.

N0metry does not define a Web renderer, browser runtime, generic multi-renderer adapter, or platform-neutral UI runtime. Mathematical code may be independently reused outside Qt, but that does not create a supported non-Qt N0metry runtime.

## Scope discipline

The runtime and providers are QML-native. Native Qt/C++ is limited to justified Linux/Qt host services and must not become a second provider UI implementation.

The Astro/Starlight website in this repository is project documentation. It is not a N0metry application renderer.

N0metry must never describe planned runtime functionality as shipped software. The current implementation state and ordered migration steps are tracked in MIGRATION-PLAN.md and PROJECT-STATE.md.
