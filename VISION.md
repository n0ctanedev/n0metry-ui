# N0metry Vision

## Mission

N0metry aims to provide Linux desktops with a unified, extensible UI design ecosystem: a coherent set of visual laws, reusable abstractions, shared configuration, and installable visual providers.

The ambition is comparable to having a shared desktop design foundation that applications can adopt together, while allowing users and community creators to change the system's appearance without rewriting applications.

## Product identity

N0metry is:

- Owned and governed by N0ctaneTeam.
- Open for anyone to use and extend under the project's eventual licensing and contribution terms.
- A design language and ecosystem, not merely a Qt stylesheet or widget collection.
- Functional-first, with a minimal but recognizably futuristic Sci-Fi character.
- Familiar and readable even when its visual treatment is distinctive.
- Modular enough that independent creators can develop skins and providers.

N0ctaneTeam decides what becomes part of the canonical design laws and contracts. Community creators can build compatible providers and skins without being granted authority to redefine the core specification.

## Long-term experience

A user should be able to install a skin, switch visual providers, adjust system-wide preferences, and have compatible applications update together.

An application should not need its own theme implementation or separate N0metry preference store. It should consume the effective global configuration and the compiled visual output.

A skin is a selectable composition of layers, such as geometry, surface, color, effects, typography, iconography, and motion. Each category has one active provider in the resolved composition.

The settings application should discover each provider's exposed options and generate suitable controls from metadata, rather than requiring provider authors to write a custom settings page.

## Visual direction

The intended identity is Sci-Fi, neon-capable, and geometric, while remaining restrained enough for everyday use.

The system prioritizes:

1. Function, clarity, and information hierarchy.
2. Uniform geometry and component behavior.
3. Readability and accessibility.
4. User-controlled density, typography, and appearance.
5. Performance-aware visual effects.
6. Extensibility without fragmentation.

The signature geometry direction includes 45-degree cuts, directional slants, notches, and controlled smoothing. Geometry is expressed as vector-like shape data rather than being hardcoded independently into each component.

Both light and dark appearances are first-class requirements.

## Ecosystem goals

N0metry is intended to grow into:

- A canonical, framework-independent design specification.
- A central composition and compilation engine.
- A provider and skin ecosystem.
- A global configuration and settings-management system.
- A Qt / Qt Quick implementation usable by independent desktop applications.
- Quickshell integration.
- A future web implementation that follows the same design laws.

## Scope discipline

V1 focuses on the design specification and Linux desktop architecture. Web support is deferred. Wallpaper-driven color extraction and a more advanced dynamic color engine are V2 goals.

The Qt and Quickshell libraries must not be started before the V1 design laws and architecture have been completed and reviewed.
