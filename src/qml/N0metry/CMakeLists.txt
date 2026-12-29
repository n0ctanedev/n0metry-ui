set(N0METRY_PUBLIC_MODULE_NAMES
    Components
    Layouts
    Primitives
    Geometry
    Theme
    Icons
    Effects
    Motion
    Runtime
)

foreach(module_name IN LISTS N0METRY_PUBLIC_MODULE_NAMES)
    add_subdirectory("${module_name}")
endforeach()

set(N0METRY_PUBLIC_QML_TARGETS
    n0metry_components
    n0metry_layouts
    n0metry_primitives
    n0metry_geometry
    n0metry_theme
    n0metry_icons
    n0metry_effects
    n0metry_motion
    n0metry_runtime
    PARENT_SCOPE
)
