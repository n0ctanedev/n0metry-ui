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
