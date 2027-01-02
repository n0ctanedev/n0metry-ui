qt_add_executable(n0metry_quickstart
    main.cpp
)

qt_add_resources(n0metry_quickstart quickstart_qml
    PREFIX "/n0metry-quickstart"
    FILES
        Main.qml
)

target_compile_definitions(n0metry_quickstart
    PRIVATE
        N0METRY_QML_IMPORT_ROOT="${QT_QML_OUTPUT_DIRECTORY}"
)

target_link_libraries(n0metry_quickstart
    PRIVATE
        Qt6::Core
        Qt6::Gui
        Qt6::Qml
        Qt6::Quick
        Qt6::QuickControls2
)

set_target_properties(n0metry_quickstart PROPERTIES
    FOLDER "N0metry/Applications"
)

install(
    TARGETS n0metry_quickstart
    RUNTIME DESTINATION "${CMAKE_INSTALL_BINDIR}"
    COMPONENT Runtime
)
