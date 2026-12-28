qt_add_library(n0metry_provider_material SHARED)

qt_add_qml_module(n0metry_provider_material
    URI N0metryProvider.n0ctanedev.n0ir.Material
    VERSION 1.0
    OUTPUT_DIRECTORY "${N0METRY_PROVIDER_TEST_MODULE_BUILD_DIRECTORY}"
    IMPORT_PATH
        "${N0METRY_PROVIDER_SUPPORT_BUILD_IMPORT_ROOT}"
    DEPENDENCIES
        TARGET n0metry_provider_support
    QML_FILES
        Provider.qml
        MaterialImplementation.qml
    RESOURCES
        data.d/provider-marker.txt
)

target_link_libraries(n0metry_provider_material
    PRIVATE
        Qt6::Qml
        Qt6::Quick
)

# The provider package uses a dynamically discovered QML plugin. Its backing
# library is installed beside the plugin so the plugin can resolve it via
# its origin-relative runtime path.
set_target_properties(n0metry_provider_materialplugin PROPERTIES
    INSTALL_RPATH "$ORIGIN"
)

install(
    TARGETS
        n0metry_provider_material
        n0metry_provider_materialplugin
    LIBRARY DESTINATION
        "${N0METRY_PROVIDER_TEST_MODULE_INSTALL_RELATIVE}"
    RUNTIME DESTINATION
        "${N0METRY_PROVIDER_TEST_MODULE_INSTALL_RELATIVE}"
)

install(
    FILES
        "${N0METRY_PROVIDER_TEST_MODULE_BUILD_DIRECTORY}/qmldir"
        "${N0METRY_PROVIDER_TEST_MODULE_BUILD_DIRECTORY}/n0metry_provider_material.qmltypes"
    DESTINATION
        "${N0METRY_PROVIDER_TEST_MODULE_INSTALL_RELATIVE}"
)

install(
    FILES
        metadata.json
        defaults.json
    DESTINATION
        "${N0METRY_PROVIDER_TEST_CATEGORY_INSTALL_RELATIVE}"
)

install(
    FILES
        data.d/provider-marker.txt
    DESTINATION
        "${N0METRY_PROVIDER_TEST_CATEGORY_INSTALL_RELATIVE}/data.d"
)
