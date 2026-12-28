qt_add_library(n0metry_components SHARED)

qt_add_qml_module(n0metry_components
    URI N0metry.Components
    VERSION 1.0
    IMPORT_PATH
        "${N0METRY_PROVIDER_TEST_BUILD_IMPORT_ROOT}"
        "${N0METRY_PROVIDER_SUPPORT_BUILD_IMPORT_ROOT}"
    DEPENDENCIES
        TARGET n0metry_provider_material
        TARGET n0metry_provider_support
    QML_FILES
        Probe.qml
)

target_link_libraries(n0metry_components
    PRIVATE
        Qt6::Qml
        Qt6::Quick
)
