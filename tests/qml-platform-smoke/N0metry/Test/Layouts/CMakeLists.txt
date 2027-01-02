qt_add_library(n0metry_test_layouts SHARED)

qt_add_qml_module(n0metry_test_layouts
    URI N0metry.Test.Layouts
    VERSION 1.0
    QML_FILES
        Stack.qml
)

target_link_libraries(n0metry_test_layouts
    PRIVATE
        Qt6::Qml
        Qt6::Quick
)
