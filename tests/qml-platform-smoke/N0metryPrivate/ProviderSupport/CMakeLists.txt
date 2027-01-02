qt_add_library(n0metry_provider_support SHARED)

qt_add_qml_module(n0metry_provider_support
    URI N0metryPrivate.ProviderSupport
    VERSION 1.0
    OUTPUT_DIRECTORY "${N0METRY_PROVIDER_SUPPORT_MODULE_BUILD_DIRECTORY}"
    QML_FILES
        ProviderDependency.qml
)

target_link_libraries(n0metry_provider_support
    PRIVATE
        Qt6::Qml
)

# Keep the plugin and backing module library relocatable inside the shared
# framework QML module directory.
set_target_properties(n0metry_provider_supportplugin PROPERTIES
    INSTALL_RPATH "$ORIGIN"
)

install(
    TARGETS
        n0metry_provider_support
        n0metry_provider_supportplugin
    LIBRARY DESTINATION
        "${N0METRY_PROVIDER_SUPPORT_MODULE_INSTALL_RELATIVE}"
    RUNTIME DESTINATION
        "${N0METRY_PROVIDER_SUPPORT_MODULE_INSTALL_RELATIVE}"
)

install(
    FILES
        "${N0METRY_PROVIDER_SUPPORT_MODULE_BUILD_DIRECTORY}/qmldir"
        "${N0METRY_PROVIDER_SUPPORT_MODULE_BUILD_DIRECTORY}/n0metry_provider_support.qmltypes"
    DESTINATION
        "${N0METRY_PROVIDER_SUPPORT_MODULE_INSTALL_RELATIVE}"
)
