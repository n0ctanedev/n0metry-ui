qt_add_library(n0metry_test_components SHARED)

qt_add_qml_module(n0metry_test_components
    URI N0metry.Test.Components
    VERSION 1.0
    QML_FILES
        Probe.qml
)

target_link_libraries(n0metry_test_components
    PRIVATE
        Qt6::Qml
        Qt6::Quick
)
