qt_add_library(n0metry_host_provider_composition STATIC
    ProviderCompositionResolver.cpp
    ProviderCompositionResolver.h
)

target_include_directories(n0metry_host_provider_composition
    PUBLIC
        "$<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}>"
)

target_link_libraries(n0metry_host_provider_composition
    PUBLIC
        Qt6::Core
)

set_target_properties(n0metry_host_provider_composition PROPERTIES
    FOLDER "N0metry/Linux Host"
)
