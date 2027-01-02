if(BUILD_TESTING)

    # M06 proves one real category package using the owner-approved flat
    # source/install layout. Providers are file-loaded, not imported as
    # URI-derived QML modules.
    set(N0METRY_PROVIDER_TEST_PACKAGE_GROUP "n0ctanedev.n0ir")
    set(N0METRY_PROVIDER_TEST_CATEGORY "Material")
    set(N0METRY_PROVIDER_TEST_PACKAGE_SOURCE_DIR
        "${CMAKE_CURRENT_SOURCE_DIR}/../../providers/${N0METRY_PROVIDER_TEST_PACKAGE_GROUP}/${N0METRY_PROVIDER_TEST_CATEGORY}"
    )
    set(N0METRY_PROVIDER_TEST_INSTALL_PREFIX
        "${CMAKE_CURRENT_BINARY_DIR}/provider-install"
    )
    set(N0METRY_PUBLIC_QML_INSTALL_IMPORT_ROOT
        "${N0METRY_PROVIDER_TEST_INSTALL_PREFIX}/${CMAKE_INSTALL_LIBDIR}/qt6/qml"
    )
    set(N0METRY_PROVIDER_TEST_PACKAGE_INSTALL_RELATIVE
        "share/n0metry/providers/${N0METRY_PROVIDER_TEST_PACKAGE_GROUP}/${N0METRY_PROVIDER_TEST_CATEGORY}"
    )
    set(N0METRY_PROVIDER_TEST_PACKAGE_INSTALL_DIR
        "${N0METRY_PROVIDER_TEST_INSTALL_PREFIX}/${N0METRY_PROVIDER_TEST_PACKAGE_INSTALL_RELATIVE}"
    )
    set(N0METRY_PROVIDER_TEST_ROOT_FILE
        "${N0METRY_PROVIDER_TEST_PACKAGE_INSTALL_DIR}/Provider.qml"
    )
    set(N0METRY_PROVIDER_TEST_METADATA_FILE
        "${N0METRY_PROVIDER_TEST_PACKAGE_INSTALL_DIR}/metadata.json"
    )

    set(N0METRY_GEOMETRY_PROVIDER_PACKAGE_GROUP "n0ctanedev.n0ir")
    set(N0METRY_COLOR_PROVIDER_PACKAGE_GROUP "n0ctanedev.n0ir")
    set(N0METRY_COLOR_PROVIDER_SOURCE_DIR
        "${CMAKE_CURRENT_SOURCE_DIR}/../../providers/${N0METRY_COLOR_PROVIDER_PACKAGE_GROUP}/Color"
    )
    set(N0METRY_COLOR_PROVIDER_INSTALL_RELATIVE
        "share/n0metry/providers/${N0METRY_COLOR_PROVIDER_PACKAGE_GROUP}/Color"
    )
    set(N0METRY_COLOR_PROVIDER_INSTALL_DIR
        "${N0METRY_PROVIDER_TEST_INSTALL_PREFIX}/${N0METRY_COLOR_PROVIDER_INSTALL_RELATIVE}"
    )
    set(N0METRY_COLOR_PROVIDER_ROOT_FILE
        "${N0METRY_COLOR_PROVIDER_INSTALL_DIR}/Provider.qml"
    )
    set(N0METRY_COLOR_PROVIDER_METADATA_FILE
        "${N0METRY_COLOR_PROVIDER_INSTALL_DIR}/metadata.json"
    )

    set(N0METRY_GEOMETRY_PROVIDER_SOURCE_DIR
        "${CMAKE_CURRENT_SOURCE_DIR}/../../providers/${N0METRY_GEOMETRY_PROVIDER_PACKAGE_GROUP}/Geometry"
    )
    set(N0METRY_GEOMETRY_PROVIDER_INSTALL_RELATIVE
        "share/n0metry/providers/${N0METRY_GEOMETRY_PROVIDER_PACKAGE_GROUP}/Geometry"
    )
    set(N0METRY_GEOMETRY_PROVIDER_INSTALL_DIR
        "${N0METRY_PROVIDER_TEST_INSTALL_PREFIX}/${N0METRY_GEOMETRY_PROVIDER_INSTALL_RELATIVE}"
    )
    set(N0METRY_GEOMETRY_PROVIDER_ROOT_FILE
        "${N0METRY_GEOMETRY_PROVIDER_INSTALL_DIR}/Provider.qml"
    )
    set(N0METRY_GEOMETRY_PROVIDER_METADATA_FILE
        "${N0METRY_GEOMETRY_PROVIDER_INSTALL_DIR}/metadata.json"
    )

    # A second installed Material candidate proves provider switching behind
    # the same application-facing Component facade.
    set(N0METRY_PROVIDER_ALT_PACKAGE_GROUP "n0ctanedev.n0irAlt")
    set(N0METRY_PROVIDER_ALT_PACKAGE_SOURCE_DIR
        "${CMAKE_CURRENT_SOURCE_DIR}/../../providers/${N0METRY_PROVIDER_ALT_PACKAGE_GROUP}/Material"
    )
    set(N0METRY_PROVIDER_ALT_PACKAGE_INSTALL_RELATIVE
        "share/n0metry/providers/${N0METRY_PROVIDER_ALT_PACKAGE_GROUP}/Material"
    )
    set(N0METRY_PROVIDER_ALT_PACKAGE_INSTALL_DIR
        "${N0METRY_PROVIDER_TEST_INSTALL_PREFIX}/${N0METRY_PROVIDER_ALT_PACKAGE_INSTALL_RELATIVE}"
    )
    set(N0METRY_PROVIDER_ALT_ROOT_FILE
        "${N0METRY_PROVIDER_ALT_PACKAGE_INSTALL_DIR}/Provider.qml"
    )
    set(N0METRY_PROVIDER_ALT_METADATA_FILE
        "${N0METRY_PROVIDER_ALT_PACKAGE_INSTALL_DIR}/metadata.json"
    )

    set(N0METRY_PROVIDER_SUPPORT_BUILD_IMPORT_ROOT
        "${CMAKE_CURRENT_BINARY_DIR}/provider-support-build"
    )
    set(N0METRY_PROVIDER_SUPPORT_MODULE_BUILD_DIRECTORY
        "${N0METRY_PROVIDER_SUPPORT_BUILD_IMPORT_ROOT}/N0metryPrivate/ProviderSupport"
    )
    set(N0METRY_PROVIDER_SUPPORT_MODULE_INSTALL_RELATIVE
        "share/n0metry/qml/N0metryPrivate/ProviderSupport"
    )
    set(N0METRY_PROVIDER_SUPPORT_IMPORT_ROOT
        "${N0METRY_PROVIDER_TEST_INSTALL_PREFIX}/share/n0metry/qml"
    )

    add_subdirectory(N0metryPrivate/ProviderSupport)
    add_subdirectory(N0metryPrivate/Runtime)
    add_subdirectory(N0metry/Test/Components)
    add_subdirectory(N0metry/Test/Layouts)
    add_subdirectory(N0metry/Test/Theme)

    # The fixture package is installed as ordinary files. No provider QML
    # plugin, URI-derived module directory, or build-tree provider import path
    # is created.
    install(
        FILES
            "${N0METRY_PROVIDER_TEST_PACKAGE_SOURCE_DIR}/Provider.qml"
            "${N0METRY_PROVIDER_TEST_PACKAGE_SOURCE_DIR}/metadata.json"
            "${N0METRY_PROVIDER_TEST_PACKAGE_SOURCE_DIR}/defaults.json"
        DESTINATION
            "${N0METRY_PROVIDER_TEST_PACKAGE_INSTALL_RELATIVE}"
    )
    install(
        DIRECTORY
            "${N0METRY_PROVIDER_TEST_PACKAGE_SOURCE_DIR}/qml/"
        DESTINATION
            "${N0METRY_PROVIDER_TEST_PACKAGE_INSTALL_RELATIVE}/qml"
    )
    install(
        DIRECTORY
            "${N0METRY_PROVIDER_TEST_PACKAGE_SOURCE_DIR}/data.d/"
        DESTINATION
            "${N0METRY_PROVIDER_TEST_PACKAGE_INSTALL_RELATIVE}/data.d"
    )
    install(
        FILES
            "${N0METRY_PROVIDER_ALT_PACKAGE_SOURCE_DIR}/Provider.qml"
            "${N0METRY_PROVIDER_ALT_PACKAGE_SOURCE_DIR}/metadata.json"
            "${N0METRY_PROVIDER_ALT_PACKAGE_SOURCE_DIR}/defaults.json"
        DESTINATION
            "${N0METRY_PROVIDER_ALT_PACKAGE_INSTALL_RELATIVE}"
    )
    install(
        DIRECTORY
            "${N0METRY_PROVIDER_ALT_PACKAGE_SOURCE_DIR}/qml/"
        DESTINATION
            "${N0METRY_PROVIDER_ALT_PACKAGE_INSTALL_RELATIVE}/qml"
    )
    install(
        DIRECTORY
            "${N0METRY_PROVIDER_ALT_PACKAGE_SOURCE_DIR}/data.d/"
        DESTINATION
            "${N0METRY_PROVIDER_ALT_PACKAGE_INSTALL_RELATIVE}/data.d"
    )

    install(
        FILES
            "${N0METRY_COLOR_PROVIDER_SOURCE_DIR}/Provider.qml"
            "${CMAKE_CURRENT_SOURCE_DIR}/../../providers/n0ctanedev.n0ir/Effects/Provider.qml"
            "${CMAKE_CURRENT_SOURCE_DIR}/../../providers/n0ctanedev.n0ir/Typography/Provider.qml"
            "${CMAKE_CURRENT_SOURCE_DIR}/../../providers/n0ctanedev.n0ir/Typography/qml/TextStyle.qml"
            "${CMAKE_CURRENT_SOURCE_DIR}/../../providers/n0ctanedev.n0ir/Iconography/Provider.qml"
            "${CMAKE_CURRENT_SOURCE_DIR}/../../providers/n0ctanedev.n0ir/Iconography/qml/IconAsset.qml"
            "${CMAKE_CURRENT_SOURCE_DIR}/../../providers/n0ctanedev.n0ir/Iconography/data.d/qml/IconRegistry.js"
            "${CMAKE_CURRENT_SOURCE_DIR}/../../providers/n0ctanedev.n0ir/Motion/Provider.qml"
            "${CMAKE_CURRENT_SOURCE_DIR}/../../providers/n0ctanedev.n0ir/SFX/Provider.qml"
            "${CMAKE_CURRENT_SOURCE_DIR}/../../providers/n0ctanedev.n0ir/SFX/qml/PlaybackService.qml"
            "${CMAKE_CURRENT_SOURCE_DIR}/../../providers/n0ctanedev.n0ir/SFX/qml/SfxSettingsPanel.qml"
            "${CMAKE_CURRENT_SOURCE_DIR}/../../providers/n0ctanedev.n0ir/SFX/data.d/qml/EventRegistry.js"
            "${CMAKE_CURRENT_SOURCE_DIR}/../../providers/n0ctanedev.n0ir/SFX/data.d/qml/AudioMappings.js"
            "${N0METRY_COLOR_PROVIDER_SOURCE_DIR}/metadata.json"
            "${N0METRY_COLOR_PROVIDER_SOURCE_DIR}/defaults.json"
        DESTINATION
            "${N0METRY_COLOR_PROVIDER_INSTALL_RELATIVE}"
    )

    install(
        DIRECTORY
            "${N0METRY_COLOR_PROVIDER_SOURCE_DIR}/qml/"
        DESTINATION
            "${N0METRY_COLOR_PROVIDER_INSTALL_RELATIVE}/qml"
    )
    install(
        DIRECTORY
            "${N0METRY_COLOR_PROVIDER_SOURCE_DIR}/data.d/"
        DESTINATION
            "${N0METRY_COLOR_PROVIDER_INSTALL_RELATIVE}/data.d"
    )

    install(
        FILES
            "${N0METRY_GEOMETRY_PROVIDER_SOURCE_DIR}/Provider.qml"
            "${N0METRY_GEOMETRY_PROVIDER_SOURCE_DIR}/metadata.json"
            "${N0METRY_GEOMETRY_PROVIDER_SOURCE_DIR}/defaults.json"
        DESTINATION
            "${N0METRY_GEOMETRY_PROVIDER_INSTALL_RELATIVE}"
    )
    install(
        DIRECTORY
            "${N0METRY_GEOMETRY_PROVIDER_SOURCE_DIR}/qml/"
        DESTINATION
            "${N0METRY_GEOMETRY_PROVIDER_INSTALL_RELATIVE}/qml"
    )
    install(
        DIRECTORY
            "${N0METRY_GEOMETRY_PROVIDER_SOURCE_DIR}/data.d/"
        DESTINATION
            "${N0METRY_GEOMETRY_PROVIDER_INSTALL_RELATIVE}/data.d"
    )

    install(
        FILES
            "${CMAKE_CURRENT_SOURCE_DIR}/../../providers/n0ctanedev.n0ir/provider-group.json"
        DESTINATION
            "share/n0metry/providers/n0ctanedev.n0ir"
    )
    install(
        FILES
            "${CMAKE_CURRENT_SOURCE_DIR}/../../skins/n0ctanedev.n0ir/skin.json"
        DESTINATION
            "share/n0metry/skins/n0ctanedev.n0ir"
    )

    # M14 provider categories are verified from the staged installation tree.
    set(N0METRY_M14_PROVIDER_ROOT
        "${N0METRY_PROVIDER_TEST_INSTALL_PREFIX}/share/n0metry/providers/n0ctanedev.n0ir"
    )
    foreach(N0METRY_M14_CATEGORY Effects Typography Iconography Motion SFX)
        set(N0METRY_M14_SOURCE_DIR
            "${CMAKE_CURRENT_SOURCE_DIR}/../../providers/n0ctanedev.n0ir/${N0METRY_M14_CATEGORY}"
        )
        set(N0METRY_M14_INSTALL_DIR
            "share/n0metry/providers/n0ctanedev.n0ir/${N0METRY_M14_CATEGORY}"
        )
        install(
            FILES
                "${N0METRY_M14_SOURCE_DIR}/Provider.qml"
                "${N0METRY_M14_SOURCE_DIR}/metadata.json"
                "${N0METRY_M14_SOURCE_DIR}/defaults.json"
            DESTINATION "${N0METRY_M14_INSTALL_DIR}"
        )
        if(EXISTS "${N0METRY_M14_SOURCE_DIR}/qml")
            install(DIRECTORY "${N0METRY_M14_SOURCE_DIR}/qml/"
                DESTINATION "${N0METRY_M14_INSTALL_DIR}/qml")
        endif()
        if(EXISTS "${N0METRY_M14_SOURCE_DIR}/data.d")
            install(DIRECTORY "${N0METRY_M14_SOURCE_DIR}/data.d/"
                DESTINATION "${N0METRY_M14_INSTALL_DIR}/data.d")
        endif()
    endforeach()

    qt_add_executable(tst_qml_platform
        tst_qml_platform.cpp
    )

    set_source_files_properties(
        qml-tests/tst_namespace.qml
        qml-tests/tst_public_modules.qml
        qml-tests/tst_provider_entry.qml
        qml-tests/tst_runtime_lifecycle.qml
        qml-tests/tst_sfx_dispatch.qml
        qml-tests/tst_configuration_snapshots.qml
        qml-tests/tst_geometry_provider.qml
        qml-tests/tst_color_provider.qml
        qml-tests/tst_material_provider.qml
        qml-tests/tst_m14_providers.qml
        qml-tests/tst_dimensions.qml
        PROPERTIES
            QT_QML_SKIP_QMLDIR_ENTRY TRUE
    )

    qt_add_qml_module(tst_qml_platform
        URI N0metry.PlatformSmoke
        VERSION 1.0
        IMPORT_PATH
            "${QT_QML_OUTPUT_DIRECTORY}"
            "${N0METRY_PROVIDER_SUPPORT_BUILD_IMPORT_ROOT}"
        DEPENDENCIES
            TARGET n0metry_provider_support
            TARGET n0metry_private_runtime
            TARGET n0metry_private_components
            TARGET n0metry_test_components
            TARGET n0metry_test_layouts
            TARGET n0metry_test_theme
            TARGET n0metry_components
            TARGET n0metry_layouts
            TARGET n0metry_primitives
            TARGET n0metry_geometry
            TARGET n0metry_theme
            TARGET n0metry_icons
            TARGET n0metry_effects
            TARGET n0metry_motion
            TARGET n0metry_runtime
        QML_FILES
            qml/PlatformSurface.qml
            qml-tests/tst_namespace.qml
            qml-tests/tst_public_modules.qml
            qml-tests/tst_provider_entry.qml
            qml-tests/tst_runtime_lifecycle.qml
            qml-tests/tst_sfx_dispatch.qml
            qml-tests/tst_configuration_snapshots.qml
            qml-tests/tst_geometry_provider.qml
            qml-tests/tst_color_provider.qml
            qml-tests/tst_material_provider.qml
            qml-tests/tst_m14_providers.qml
        qml-tests/tst_dimensions.qml
    )

    target_link_libraries(tst_qml_platform
        PRIVATE
            Qt6::Qml
            Qt6::Quick
            Qt6::QuickControls2
            Qt6::QuickTest
            Qt6::QuickShapes
            Qt6::Multimedia
    )

    target_compile_definitions(tst_qml_platform
        PRIVATE
            N0METRY_PROVIDER_TEST_PACKAGE_GROUP="${N0METRY_PROVIDER_TEST_PACKAGE_GROUP}"
            N0METRY_PROVIDER_TEST_PACKAGE_DIR="${N0METRY_PROVIDER_TEST_PACKAGE_INSTALL_DIR}"
            N0METRY_PROVIDER_TEST_ROOT_FILE="${N0METRY_PROVIDER_TEST_ROOT_FILE}"
            N0METRY_PROVIDER_TEST_METADATA_FILE="${N0METRY_PROVIDER_TEST_METADATA_FILE}"
            N0METRY_PROVIDER_SUPPORT_IMPORT_ROOT="${N0METRY_PROVIDER_SUPPORT_IMPORT_ROOT}"
            N0METRY_PUBLIC_QML_INSTALL_IMPORT_ROOT="${N0METRY_PUBLIC_QML_INSTALL_IMPORT_ROOT}"
            N0METRY_PROVIDER_ALT_PACKAGE_GROUP="${N0METRY_PROVIDER_ALT_PACKAGE_GROUP}"
            N0METRY_PROVIDER_ALT_PACKAGE_DIR="${N0METRY_PROVIDER_ALT_PACKAGE_INSTALL_DIR}"
            N0METRY_PROVIDER_ALT_ROOT_FILE="${N0METRY_PROVIDER_ALT_ROOT_FILE}"
            N0METRY_PROVIDER_ALT_METADATA_FILE="${N0METRY_PROVIDER_ALT_METADATA_FILE}"
            N0METRY_GEOMETRY_PROVIDER_PACKAGE_GROUP="${N0METRY_GEOMETRY_PROVIDER_PACKAGE_GROUP}"
            N0METRY_GEOMETRY_PROVIDER_PACKAGE_DIR="${N0METRY_GEOMETRY_PROVIDER_INSTALL_DIR}"
            N0METRY_GEOMETRY_PROVIDER_ROOT_FILE="${N0METRY_GEOMETRY_PROVIDER_ROOT_FILE}"
            N0METRY_GEOMETRY_PROVIDER_METADATA_FILE="${N0METRY_GEOMETRY_PROVIDER_METADATA_FILE}"
            N0METRY_COLOR_PROVIDER_PACKAGE_GROUP="${N0METRY_COLOR_PROVIDER_PACKAGE_GROUP}"
            N0METRY_COLOR_PROVIDER_PACKAGE_DIR="${N0METRY_COLOR_PROVIDER_INSTALL_DIR}"
            N0METRY_COLOR_PROVIDER_ROOT_FILE="${N0METRY_COLOR_PROVIDER_ROOT_FILE}"
            N0METRY_COLOR_PROVIDER_METADATA_FILE="${N0METRY_COLOR_PROVIDER_METADATA_FILE}"
            N0METRY_M14_PROVIDER_ROOT="${N0METRY_M14_PROVIDER_ROOT}"
    )

    add_dependencies(tst_qml_platform
        n0metry_private_components
        n0metry_components
        n0metry_layouts
        n0metry_primitives
        n0metry_geometry
        n0metry_theme
        n0metry_icons
        n0metry_effects
        n0metry_motion
        n0metry_runtime
        n0metry_test_componentsplugin
        n0metry_test_layoutsplugin
        n0metry_test_themeplugin
        n0metry_provider_supportplugin
        n0metry_private_runtimeplugin
    )

    # Provider files are deliberately outside qt_add_qml_module(): lint them
    # as local-directory-import QML sources, not as a QML module.
    find_program(QMLLINT_EXECUTABLE NAMES qmllint REQUIRED)
    add_custom_target(tst_provider_package_qmllint
        COMMAND
            "${QMLLINT_EXECUTABLE}"
            -I "${QT_QML_OUTPUT_DIRECTORY}"
            -I "${N0METRY_PROVIDER_SUPPORT_BUILD_IMPORT_ROOT}"
            "${N0METRY_PROVIDER_TEST_PACKAGE_SOURCE_DIR}/Provider.qml"
            "${N0METRY_PROVIDER_TEST_PACKAGE_SOURCE_DIR}/qml/SurfaceBackgroundCanvas.qml"
            "${N0METRY_PROVIDER_TEST_PACKAGE_SOURCE_DIR}/qml/SurfaceMaterial.qml"
            "${N0METRY_PROVIDER_TEST_PACKAGE_SOURCE_DIR}/data.d/qml/MaterialHelpers.js"
            "${N0METRY_PROVIDER_ALT_PACKAGE_SOURCE_DIR}/Provider.qml"
            "${N0METRY_PROVIDER_ALT_PACKAGE_SOURCE_DIR}/qml/SurfaceBackgroundCanvas.qml"
            "${N0METRY_PROVIDER_ALT_PACKAGE_SOURCE_DIR}/qml/SurfaceRoleMaterial.qml"
            "${N0METRY_GEOMETRY_PROVIDER_SOURCE_DIR}/Provider.qml"
            "${N0METRY_GEOMETRY_PROVIDER_SOURCE_DIR}/qml/StandardShape.qml"
            "${N0METRY_GEOMETRY_PROVIDER_SOURCE_DIR}/data.d/qml/GeometryMath.qml"
            "${N0METRY_COLOR_PROVIDER_SOURCE_DIR}/Provider.qml"
        WORKING_DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}"
        VERBATIM
    )
    add_dependencies(tst_qml_platform_qmllint
        tst_provider_package_qmllint
        n0metry_test_components_qmllint
        n0metry_test_layouts_qmllint
        n0metry_test_theme_qmllint
        n0metry_private_runtime_qmllint
        n0metry_geometry_qmllint
    )

    add_test(
        NAME qml-platform-smoke
        COMMAND tst_qml_platform
            -input "${CMAKE_CURRENT_SOURCE_DIR}/qml-tests"
            -platform offscreen
    )

    set_tests_properties(qml-platform-smoke PROPERTIES
        ENVIRONMENT "QT_QUICK_BACKEND=software;QML_IMPORT_PATH=${N0METRY_PUBLIC_QML_INSTALL_IMPORT_ROOT}:${QT_QML_OUTPUT_DIRECTORY}:${N0METRY_PROVIDER_SUPPORT_IMPORT_ROOT}"
    )
endif()

if(TARGET tst_qml_platform AND TARGET n0metry_theme)
    add_dependencies(tst_qml_platform n0metry_theme)
endif()
