cmake_minimum_required(VERSION 3.25)

project(n0metry_qml_platform_smoke LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 6.12 REQUIRED COMPONENTS Qml Quick QuickControls2 QuickTest)

qt_standard_project_setup(REQUIRES 6.12)

include(CTest)

if(BUILD_TESTING)
    set(QT_QML_OUTPUT_DIRECTORY "${CMAKE_CURRENT_BINARY_DIR}/qml")

    # One installed package/category fixture is staged under the same layout
    # used by /usr/share/n0metry/providers/<owner.pkg_name>/<category>/.
    set(N0METRY_PROVIDER_TEST_PACKAGE_ID "n0ctanedev.n0ir")
    set(N0METRY_PROVIDER_TEST_CATEGORY_SLUG "material")
    set(N0METRY_PROVIDER_SUPPORT_BUILD_IMPORT_ROOT
        "${CMAKE_CURRENT_BINARY_DIR}/provider-support-build"
    )
    set(N0METRY_PROVIDER_SUPPORT_MODULE_BUILD_DIRECTORY
        "${N0METRY_PROVIDER_SUPPORT_BUILD_IMPORT_ROOT}/N0metryPrivate/ProviderSupport"
    )
    set(N0METRY_PROVIDER_TEST_BUILD_IMPORT_ROOT
        "${CMAKE_CURRENT_BINARY_DIR}/provider-build"
    )
    set(N0METRY_PROVIDER_TEST_MODULE_BUILD_DIRECTORY
        "${N0METRY_PROVIDER_TEST_BUILD_IMPORT_ROOT}/N0metryProvider/n0ctanedev/n0ir/Material"
    )
    set(N0METRY_PROVIDER_TEST_INSTALL_PREFIX
        "${CMAKE_CURRENT_BINARY_DIR}/provider-install"
    )
    set(N0METRY_PROVIDER_SUPPORT_MODULE_INSTALL_RELATIVE
        "share/n0metry/qml/N0metryPrivate/ProviderSupport"
    )
    set(N0METRY_PROVIDER_SUPPORT_IMPORT_ROOT
        "${N0METRY_PROVIDER_TEST_INSTALL_PREFIX}/share/n0metry/qml"
    )
    set(N0METRY_PROVIDER_TEST_CATEGORY_INSTALL_RELATIVE
        "share/n0metry/providers/${N0METRY_PROVIDER_TEST_PACKAGE_ID}/${N0METRY_PROVIDER_TEST_CATEGORY_SLUG}"
    )
    set(N0METRY_PROVIDER_TEST_QML_IMPORT_ROOT
        "${N0METRY_PROVIDER_TEST_INSTALL_PREFIX}/${N0METRY_PROVIDER_TEST_CATEGORY_INSTALL_RELATIVE}/qml"
    )
    set(N0METRY_PROVIDER_TEST_MODULE_INSTALL_RELATIVE
        "${N0METRY_PROVIDER_TEST_CATEGORY_INSTALL_RELATIVE}/qml/N0metryProvider/n0ctanedev/n0ir/Material"
    )
    set(N0METRY_PROVIDER_TEST_METADATA_FILE
        "${N0METRY_PROVIDER_TEST_INSTALL_PREFIX}/${N0METRY_PROVIDER_TEST_CATEGORY_INSTALL_RELATIVE}/metadata.json"
    )

    add_subdirectory(N0metryPrivate/ProviderSupport)
    add_subdirectory(N0metryProvider/n0ctanedev/n0ir/Material)

    add_subdirectory(N0metry/Components)
    add_subdirectory(N0metry/Layouts)
    add_subdirectory(N0metry/Theme)

    qt_add_executable(tst_qml_platform
        tst_qml_platform.cpp
    )

    set_source_files_properties(
        qml-tests/tst_namespace.qml
        qml-tests/tst_provider_entry.qml
        PROPERTIES
            QT_QML_SKIP_QMLDIR_ENTRY TRUE
    )

    qt_add_qml_module(tst_qml_platform
        URI N0metry.PlatformSmoke
        VERSION 1.0
        IMPORT_PATH
            "${N0METRY_PROVIDER_TEST_BUILD_IMPORT_ROOT}"
            "${N0METRY_PROVIDER_SUPPORT_BUILD_IMPORT_ROOT}"
        DEPENDENCIES
            TARGET n0metry_provider_support
            TARGET n0metry_components
            TARGET n0metry_layouts
            TARGET n0metry_theme
            TARGET n0metry_provider_material
        QML_FILES
            qml/PlatformSurface.qml
            qml-tests/tst_namespace.qml
            qml-tests/tst_provider_entry.qml
    )

    target_link_libraries(tst_qml_platform
        PRIVATE
            Qt6::Qml
            Qt6::Quick
            Qt6::QuickControls2
            Qt6::QuickTest
    )

    target_compile_definitions(tst_qml_platform
        PRIVATE
            N0METRY_PROVIDER_IMPORT_ROOT="${N0METRY_PROVIDER_TEST_QML_IMPORT_ROOT}"
            N0METRY_PROVIDER_METADATA_FILE="${N0METRY_PROVIDER_TEST_METADATA_FILE}"
            N0METRY_PROVIDER_SUPPORT_IMPORT_ROOT="${N0METRY_PROVIDER_SUPPORT_IMPORT_ROOT}"
    )

    add_dependencies(tst_qml_platform
        n0metry_componentsplugin
        n0metry_layoutsplugin
        n0metry_themeplugin
        n0metry_provider_materialplugin
        n0metry_provider_supportplugin
    )

    add_test(
        NAME qml-platform-smoke
        COMMAND tst_qml_platform
            -input "${CMAKE_CURRENT_SOURCE_DIR}/qml-tests"
            -platform offscreen
    )

    set_tests_properties(qml-platform-smoke PROPERTIES
        ENVIRONMENT "QT_QUICK_BACKEND=software;QML_IMPORT_PATH=${QT_QML_OUTPUT_DIRECTORY}"
    )
endif()
