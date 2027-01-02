qt_add_library(n0metry_host_runtime STATIC
    EngineRuntimeContext.cpp
    EngineRuntimeContext.h
    EngineRuntimeHost.cpp
    EngineRuntimeHost.h
)

target_include_directories(n0metry_host_runtime
    PUBLIC
        "$<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}>"
)

target_link_libraries(n0metry_host_runtime
    PUBLIC
        n0metry_host_configuration
        n0metry_host_provider_composition
        Qt6::Core
        Qt6::Gui
        Qt6::Qml
)

set_target_properties(n0metry_host_runtime PROPERTIES
    FOLDER "N0metry/Linux Host"
)
