set(N0METRY_PRIVATE_COMPONENTS_OUTPUT
    "${QT_QML_OUTPUT_DIRECTORY}/N0metryPrivate/Components"
)

set_source_files_properties(
    DimensionScale.qml
    RadioGroupContext.qml
    PROPERTIES QT_QML_SINGLETON_TYPE TRUE
)

qt_add_qml_module(n0metry_private_components
    PLUGIN_TARGET n0metry_private_components
    URI N0metryPrivate.Components
    VERSION 1.0
    OUTPUT_DIRECTORY "${N0METRY_PRIVATE_COMPONENTS_OUTPUT}"
    QML_FILES
        DimensionScale.qml
        SurfaceRegion.qml
        ComponentSfx.qml
        ComponentBindings.js
        RadioGroupContext.qml
        FocusIndicator.qml
)

set_target_properties(n0metry_private_components PROPERTIES
    FOLDER "N0metry/Private QML Modules"
)

install(
    DIRECTORY "${N0METRY_PRIVATE_COMPONENTS_OUTPUT}/"
    DESTINATION "${CMAKE_INSTALL_LIBDIR}/qt6/qml/N0metryPrivate/Components"
    COMPONENT Runtime
)
