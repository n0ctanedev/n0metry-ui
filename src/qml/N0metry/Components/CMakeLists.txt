n0metry_add_public_qml_module(Components
    DEPENDENCIES
        TARGET n0metry_private_components
        TARGET n0metry_theme
    QML_FILES
        Button.qml
        CheckBox.qml
        RadioButton.qml
        Switch.qml
        TextField.qml
        TextArea.qml
        Slider.qml
        ProgressBar.qml
        Dialog.qml
        Sidebar.qml
        FloatingPanel.qml
        Menu.qml
        MenuItem.qml
)

target_link_libraries(n0metry_components
    PRIVATE
        Qt6::QuickControls2
)
