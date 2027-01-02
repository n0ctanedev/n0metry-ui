qt_add_library(n0metry_host_configuration STATIC
    GlobalConfigurationCoordinator.cpp
    GlobalConfigurationCoordinator.h
    ProviderSettingsStore.cpp
    ProviderSettingsStore.h
    EngineGlobalSettingsAdapter.cpp
    EngineGlobalSettingsAdapter.h
)

target_include_directories(n0metry_host_configuration
    PUBLIC
        "$<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}>"
)

target_link_libraries(n0metry_host_configuration
    PUBLIC
        Qt6::Core
        Qt6::Gui
        Qt6::Qml
)

set_target_properties(n0metry_host_configuration PROPERTIES
    FOLDER "N0metry/Linux Host"
)
