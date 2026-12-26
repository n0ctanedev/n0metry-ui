cmake_minimum_required(VERSION 3.25)

project(n0metry_qml_platform_smoke LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 6.12 REQUIRED COMPONENTS Quick QuickControls2 QuickTest)

qt_standard_project_setup(REQUIRES 6.12)

include(CTest)

if(BUILD_TESTING)
    qt_add_executable(tst_qml_platform
        tst_qml_platform.cpp
    )

    qt_add_qml_module(tst_qml_platform
        URI N0metry.PlatformSmoke
        VERSION 1.0
        QML_FILES
            qml/PlatformSurface.qml
    )

    target_link_libraries(tst_qml_platform
        PRIVATE
            Qt6::Quick
            Qt6::QuickControls2
            Qt6::QuickTest
    )

    add_test(
        NAME qml-platform-smoke
        COMMAND tst_qml_platform
            -input ${CMAKE_CURRENT_SOURCE_DIR}/qml-tests
            -platform offscreen
    )

    set_tests_properties(qml-platform-smoke PROPERTIES
        ENVIRONMENT "QT_QUICK_BACKEND=software"
    )
endif()
