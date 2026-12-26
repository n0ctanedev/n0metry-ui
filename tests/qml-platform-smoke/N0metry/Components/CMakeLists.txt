qt_add_library(n0metry_components SHARED)

qt_add_qml_module(n0metry_components
    URI N0metry.Components
    VERSION 1.0
    NO_PLUGIN
    QML_FILES
        Probe.qml
)

target_link_libraries(n0metry_components
    PRIVATE
        Qt6::Qml
        Qt6::Quick
)
