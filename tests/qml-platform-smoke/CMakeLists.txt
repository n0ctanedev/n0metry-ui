cmake_minimum_required(VERSION 3.25)

project(n0metry_qml_platform_smoke LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 6.12 REQUIRED COMPONENTS Quick QuickControls2 QuickTest)

qt_standard_project_setup(REQUIRES 6.12)

# These isolated modules prove the proposed public URI hierarchy with real Qt
# QML modules. Their Probe/Stack/Palette types are test fixtures, not product API.
include(CTest)

if(BUILD_TESTING)
    # Keep generated qmldir files and plugin binaries under one build-tree
    # import root so QML and qmllint resolve the same isolated test modules.
    set(QT_QML_OUTPUT_DIRECTORY "${CMAKE_CURRENT_BINARY_DIR}/qml")

    add_subdirectory(N0metry/Components)
    add_subdirectory(N0metry/Layouts)
    add_subdirectory(N0metry/Theme)
    qt_add_executable(tst_qml_platform
        tst_qml_platform.cpp
    )

    # The imports are declared as module dependencies so Qt's build tools,
    # qmllint and the generated QML metadata all see the same module graph.
    set_source_files_properties(qml-tests/tst_namespace.qml
        PROPERTIES
            QT_QML_SKIP_QMLDIR_ENTRY TRUE
    )

    qt_add_qml_module(tst_qml_platform
        URI N0metry.PlatformSmoke
        VERSION 1.0
        DEPENDENCIES
            TARGET n0metry_components
            TARGET n0metry_layouts
            TARGET n0metry_theme
        QML_FILES
            qml/PlatformSurface.qml
            qml-tests/tst_namespace.qml
    )

    target_link_libraries(tst_qml_platform
        PRIVATE
            Qt6::Quick
            Qt6::QuickControls2
            Qt6::QuickTest
    )

    add_dependencies(tst_qml_platform
        n0metry_componentsplugin
        n0metry_layoutsplugin
        n0metry_themeplugin
    )

    add_test(
        NAME qml-platform-smoke
        COMMAND tst_qml_platform
            -input ${CMAKE_CURRENT_SOURCE_DIR}/qml-tests
            -platform offscreen
    )

    set_tests_properties(qml-platform-smoke PROPERTIES
        ENVIRONMENT "QT_QUICK_BACKEND=software;QML_IMPORT_PATH=${QT_QML_OUTPUT_DIRECTORY}"
    )
endif()
