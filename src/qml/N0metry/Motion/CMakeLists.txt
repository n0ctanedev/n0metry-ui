set_source_files_properties(Policy.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)

n0metry_add_public_qml_module(Motion
    QML_FILES
        Policy.qml
        MotionBehavior.qml
        MotionAnimation.qml
        MotionTransition.qml
)
