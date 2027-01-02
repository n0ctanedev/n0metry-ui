n0metry_add_public_qml_module(Layouts
    DEPENDENCIES
        TARGET n0metry_private_components
    QML_FILES
        Row.qml
        Column.qml
        Grid.qml
        Flow.qml
        ScrollRegion.qml
)

target_link_libraries(n0metry_layouts
    PRIVATE
        Qt6::QuickLayouts
)
