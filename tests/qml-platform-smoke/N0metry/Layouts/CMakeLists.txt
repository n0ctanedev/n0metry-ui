qt_add_library(n0metry_layouts SHARED)

qt_add_qml_module(n0metry_layouts
    URI N0metry.Layouts
    VERSION 1.0
    NO_PLUGIN
    QML_FILES
        Stack.qml
)

target_link_libraries(n0metry_layouts
    PRIVATE
        Qt6::Qml
        Qt6::Quick
)
