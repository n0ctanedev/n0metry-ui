set_source_files_properties(Status.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)

n0metry_add_public_qml_module(Runtime
    NO_GENERATE_PLUGIN_SOURCE
    NO_PLUGIN_OPTIONAL
    CLASS_NAME N0metryRuntimePlugin
    SOURCES
        RuntimePlugin.cpp
    QML_FILES
        Status.qml
)

target_link_libraries(n0metry_runtime
    PRIVATE
        n0metry_host_runtime
)
