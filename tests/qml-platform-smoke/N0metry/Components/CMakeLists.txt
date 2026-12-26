qt_add_library(n0metry_components SHARED)

qt_add_qml_module(n0metry_components
    URI N0metry.Components
    VERSION 1.0
    # Use the generated plugin: the importing test executable loads this module
    # through the same file-system qmldir/plugin path used by downstream apps.
    QML_FILES
        Probe.qml
)

target_link_libraries(n0metry_components
    PRIVATE
        Qt6::Qml
        Qt6::Quick
)
