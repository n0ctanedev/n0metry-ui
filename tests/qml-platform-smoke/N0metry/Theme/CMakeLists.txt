set_source_files_properties(Palette.qml
    PROPERTIES
        QT_QML_SINGLETON_TYPE TRUE
)

qt_add_library(n0metry_theme SHARED)

qt_add_qml_module(n0metry_theme
    URI N0metry.Theme
    VERSION 1.0
    NO_PLUGIN
    QML_FILES
        Palette.qml
)

target_link_libraries(n0metry_theme
    PRIVATE
        Qt6::Qml
        Qt6::Quick
)
