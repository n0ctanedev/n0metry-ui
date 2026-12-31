n0metry_add_public_qml_module(Components
    DEPENDENCIES
        TARGET n0metry_private_components
        TARGET n0metry_theme
    QML_FILES
        Button.qml
)

target_link_libraries(n0metry_components
    PRIVATE
        Qt6::QuickControls2
)
