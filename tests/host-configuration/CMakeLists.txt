execute_process(
    COMMAND id -u
    OUTPUT_VARIABLE N0METRY_TEST_TRUSTED_UID
    OUTPUT_STRIP_TRAILING_WHITESPACE
    COMMAND_ERROR_IS_FATAL ANY
)

set(N0METRY_TEST_PROVIDER_ROOT
    "${CMAKE_BINARY_DIR}/tests/qml-platform-smoke/provider-install/share/n0metry/providers"
)
set(N0METRY_TEST_SKIN_ROOT
    "${CMAKE_BINARY_DIR}/tests/qml-platform-smoke/provider-install/share/n0metry/skins"
)
set(N0METRY_TEST_QML_IMPORT_ROOT
    "${CMAKE_BINARY_DIR}/tests/qml-platform-smoke/provider-install/${CMAKE_INSTALL_LIBDIR}/qt6/qml"
)

qt_add_executable(tst_global_configuration
    tst_global_configuration.cpp
)

target_link_libraries(tst_global_configuration
    PRIVATE
        n0metry_host_configuration
        Qt6::Core
        Qt6::Qml
        Qt6::Test
)

add_test(NAME host-global-configuration COMMAND tst_global_configuration)
set_tests_properties(host-global-configuration PROPERTIES
    TIMEOUT 30
    ENVIRONMENT "QT_QPA_PLATFORM=offscreen"
)

qt_add_executable(tst_provider_composition
    tst_provider_composition.cpp
)

target_compile_definitions(tst_provider_composition
    PRIVATE
        N0METRY_TEST_PROVIDER_ROOT="${N0METRY_TEST_PROVIDER_ROOT}"
        N0METRY_TEST_SKIN_ROOT="${N0METRY_TEST_SKIN_ROOT}"
        N0METRY_TEST_TRUSTED_UID=${N0METRY_TEST_TRUSTED_UID}
)

target_link_libraries(tst_provider_composition
    PRIVATE
        n0metry_host_provider_composition
        Qt6::Core
        Qt6::Test
)

add_test(NAME host-provider-composition COMMAND tst_provider_composition)
set_tests_properties(host-provider-composition PROPERTIES
    TIMEOUT 30
)

qt_add_executable(tst_engine_runtime
    tst_engine_runtime.cpp
)

target_compile_definitions(tst_engine_runtime
    PRIVATE
        N0METRY_TEST_PROVIDER_ROOT="${N0METRY_TEST_PROVIDER_ROOT}"
        N0METRY_TEST_SKIN_ROOT="${N0METRY_TEST_SKIN_ROOT}"
        N0METRY_TEST_QML_IMPORT_ROOT="${N0METRY_TEST_QML_IMPORT_ROOT}"
        N0METRY_PUBLIC_QML_INSTALL_IMPORT_ROOT="${N0METRY_TEST_QML_IMPORT_ROOT}"
        N0METRY_PROVIDER_SUPPORT_IMPORT_ROOT="${CMAKE_BINARY_DIR}/tests/qml-platform-smoke/provider-install/share/n0metry/qml"
)

target_link_libraries(tst_engine_runtime
    PRIVATE
        n0metry_host_runtime
        Qt6::Core
        Qt6::Gui
        Qt6::Qml
        Qt6::Quick
        Qt6::Test
)

add_test(NAME host-engine-runtime COMMAND tst_engine_runtime)
set_tests_properties(host-engine-runtime PROPERTIES
    TIMEOUT 45
    ENVIRONMENT "QT_QPA_PLATFORM=offscreen"
)

qt_add_executable(tst_provider_settings_store
    tst_provider_settings_store.cpp
)

target_link_libraries(tst_provider_settings_store
    PRIVATE
        n0metry_host_configuration
        Qt6::Core
        Qt6::Test
)

add_test(NAME host-provider-settings-store COMMAND tst_provider_settings_store)
set_tests_properties(host-provider-settings-store PROPERTIES
    TIMEOUT 30
)
