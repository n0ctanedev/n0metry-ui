qt_add_library(n0metry_private_runtime SHARED)

qt_add_qml_module(n0metry_private_runtime
    URI N0metryPrivate.Runtime
    VERSION 1.0
    QML_FILES
        ProviderComposition.qml
        SurfaceRoleResolver.qml
        SfxDispatcher.qml
)

target_link_libraries(n0metry_private_runtime
    PRIVATE
        Qt6::Qml
        Qt6::Quick
)
