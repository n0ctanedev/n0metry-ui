execute_process(
    COMMAND id -u
    OUTPUT_VARIABLE N0METRY_TEST_TRUSTED_UID
    OUTPUT_STRIP_TRAILING_WHITESPACE
    COMMAND_ERROR_IS_FATAL ANY
)

set(N0METRY_TEST_PROVIDER_ROOT
    "\${CMAKE_BINARY_DIR}/tests/qml-platform-smoke/provider-install/share/n0metry/providers"
)
set(N0METRY_TEST_SKIN_ROOT
    "\${CMAKE_BINARY_DIR}/tests/qml-platform-smoke/provider-install/share/n0metry/skins"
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
        N0METRY_TEST_PROVIDER_ROOT="\${N0METRY_TEST_PROVIDER_ROOT}"
        N0METRY_TEST_SKIN_ROOT="\${N0METRY_TEST_SKIN_ROOT}"
        N0METRY_TEST_TRUSTED_UID=\${N0METRY_TEST_TRUSTED_UID}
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
