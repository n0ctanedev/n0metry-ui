set_source_files_properties(Palette.qml Typography.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)

n0metry_add_public_qml_module(Theme
    QML_FILES
        Palette.qml
        Typography.qml
)
