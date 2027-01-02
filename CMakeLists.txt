cmake_minimum_required(VERSION 3.25)

project(N0metry LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

include(CTest)
include(GNUInstallDirs)

set(N0METRY_QT_COMPONENTS
    Core
    Gui
    Qml
    Quick
    QuickControls2
    QuickLayouts
    QuickShapes
    Multimedia
)
if(BUILD_TESTING)
    list(APPEND N0METRY_QT_COMPONENTS
        QuickTest
        Test
    )
endif()

find_package(Qt6 6.12 REQUIRED COMPONENTS ${N0METRY_QT_COMPONENTS})

qt_standard_project_setup(REQUIRES 6.12)
qt_policy(SET QTP0001 NEW)

# Keep generated QML modules in one predictable import root for IDEs, tests,
# and downstream applications.
set(QT_QML_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/qml")

# Host services are defined first so the public Runtime extension can link
# the production bootstrap used by ordinary Qt Quick applications.
add_subdirectory(src/host)
add_subdirectory(src/qml)
add_subdirectory(apps/quickstart)

# Quickshell is an optional desktop-shell consumer. It is intentionally shipped
# as an ordinary QML config and does not become a dependency of Qt Quick apps.
install(
    FILES
        "${CMAKE_SOURCE_DIR}/quickshell/shell.qml"
        "${CMAKE_SOURCE_DIR}/tests/quickshell-platform/shell.qml"
        "${CMAKE_SOURCE_DIR}/quickshell/README.md"
    DESTINATION "${CMAKE_INSTALL_DATADIR}/n0metry/examples/quickshell"
    COMPONENT Examples
)

# Install the default, complete N0ir provider group and its matching skin pack.
# Provider packages remain flat and retain their own metadata/defaults/assets.
set(N0METRY_DEFAULT_PROVIDER_GROUP "n0ctanedev.n0ir")
install(
    DIRECTORY "${CMAKE_SOURCE_DIR}/providers/${N0METRY_DEFAULT_PROVIDER_GROUP}/"
    DESTINATION "${CMAKE_INSTALL_DATADIR}/n0metry/providers/${N0METRY_DEFAULT_PROVIDER_GROUP}"
    COMPONENT Runtime
)
install(
    FILES "${CMAKE_SOURCE_DIR}/skins/n0ctanedev.n0ir/skin.json"
    DESTINATION "${CMAKE_INSTALL_DATADIR}/n0metry/skins/n0ctanedev.n0ir"
    COMPONENT Runtime
)

if(BUILD_TESTING)
    find_program(QMLFORMAT_EXECUTABLE NAMES qmlformat REQUIRED)

    add_subdirectory(tests/qml-platform-smoke)
    add_subdirectory(tests/host-configuration)

    file(GLOB_RECURSE N0METRY_QML_SOURCES
        CONFIGURE_DEPENDS
        LIST_DIRECTORIES FALSE
        "${CMAKE_SOURCE_DIR}/src/qml/*.qml"
        "${CMAKE_SOURCE_DIR}/providers/*.qml"
        "${CMAKE_SOURCE_DIR}/tests/*.qml"
    )
    set(N0METRY_QML_FORMAT_SOURCES
        "${CMAKE_SOURCE_DIR}/apps/quickstart/Main.qml"
        "${CMAKE_SOURCE_DIR}/quickshell/shell.qml"
        "${CMAKE_SOURCE_DIR}/src/qml/N0metryPrivate/Components/SurfaceRegion.qml"
        "${CMAKE_SOURCE_DIR}/src/qml/N0metryPrivate/Components/ComponentSfx.qml"
        "${CMAKE_SOURCE_DIR}/src/qml/N0metryPrivate/Components/FocusIndicator.qml"
        "${CMAKE_SOURCE_DIR}/src/qml/N0metry/Components/Button.qml"
        "${CMAKE_SOURCE_DIR}/src/qml/N0metry/Layouts/Row.qml"
        "${CMAKE_SOURCE_DIR}/src/qml/N0metry/Layouts/Column.qml"
        "${CMAKE_SOURCE_DIR}/src/qml/N0metry/Layouts/Grid.qml"
        "${CMAKE_SOURCE_DIR}/src/qml/N0metry/Layouts/Flow.qml"
        "${CMAKE_SOURCE_DIR}/src/qml/N0metry/Layouts/ScrollRegion.qml"
        "${CMAKE_SOURCE_DIR}/src/qml/N0metry/Primitives/Surface.qml"
        "${CMAKE_SOURCE_DIR}/src/qml/N0metry/Primitives/Divider.qml"
        "${CMAKE_SOURCE_DIR}/src/qml/N0metry/Primitives/DialogSurface.qml"
        "${CMAKE_SOURCE_DIR}/src/qml/N0metry/Primitives/SidebarSurface.qml"
        "${CMAKE_SOURCE_DIR}/src/qml/N0metry/Primitives/FloatingPanelSurface.qml"
        "${CMAKE_SOURCE_DIR}/tests/qml-platform-smoke/N0metry/Test/Layouts/Stack.qml"
        "${CMAKE_SOURCE_DIR}/tests/qml-platform-smoke/N0metry/Test/Theme/Palette.qml"
        "${CMAKE_SOURCE_DIR}/tests/qml-platform-smoke/qml-tests/tst_public_modules.qml"
        "${CMAKE_SOURCE_DIR}/tests/qml-platform-smoke/qml-tests/tst_runtime_lifecycle.qml"
        "${CMAKE_SOURCE_DIR}/providers/n0ctanedev.n0irAlt/Material/qml/SurfaceRoleMaterial.qml"
        "${CMAKE_SOURCE_DIR}/src/qml/N0metry/Geometry/Shape.qml"
        "${CMAKE_SOURCE_DIR}/providers/n0ctanedev.n0ir/Geometry/Provider.qml"
        "${CMAKE_SOURCE_DIR}/providers/n0ctanedev.n0ir/Geometry/qml/StandardShape.qml"
        "${CMAKE_SOURCE_DIR}/providers/n0ctanedev.n0ir/Geometry/data.d/qml/GeometryMath.qml"
        "${CMAKE_SOURCE_DIR}/providers/n0ctanedev.n0ir/Typography/Provider.qml"
        "${CMAKE_SOURCE_DIR}/providers/n0ctanedev.n0ir/Typography/qml/TextStyle.qml"
        "${CMAKE_SOURCE_DIR}/providers/n0ctanedev.n0ir/Effects/Provider.qml"
        "${CMAKE_SOURCE_DIR}/providers/n0ctanedev.n0ir/Iconography/Provider.qml"
        "${CMAKE_SOURCE_DIR}/providers/n0ctanedev.n0ir/Iconography/qml/IconAsset.qml"
        "${CMAKE_SOURCE_DIR}/providers/n0ctanedev.n0ir/Iconography/qml/IconAsset.qml"
        "${CMAKE_SOURCE_DIR}/providers/n0ctanedev.n0ir/Motion/Provider.qml"
        "${CMAKE_SOURCE_DIR}/providers/n0ctanedev.n0ir/SFX/Provider.qml"
        "${CMAKE_SOURCE_DIR}/providers/n0ctanedev.n0ir/SFX/qml/PlaybackService.qml"
        "${CMAKE_SOURCE_DIR}/providers/n0ctanedev.n0ir/SFX/qml/SfxSettingsPanel.qml"
        "${CMAKE_SOURCE_DIR}/src/qml/N0metry/Theme/Typography.qml"
        "${CMAKE_SOURCE_DIR}/src/qml/N0metry/Primitives/TextBlock.qml"
        "${CMAKE_SOURCE_DIR}/src/qml/N0metry/Icons/Icon.qml"
        "${CMAKE_SOURCE_DIR}/src/qml/N0metry/Motion/Policy.qml"
        "${CMAKE_SOURCE_DIR}/src/qml/N0metry/Motion/MotionBehavior.qml"
        "${CMAKE_SOURCE_DIR}/src/qml/N0metry/Motion/MotionAnimation.qml"
        "${CMAKE_SOURCE_DIR}/src/qml/N0metry/Motion/MotionTransition.qml"
        "${CMAKE_SOURCE_DIR}/tests/qml-platform-smoke/qml-tests/tst_geometry_provider.qml"
    )

    add_custom_target(n0metry_qmlformat_check
        COMMAND
            "${CMAKE_COMMAND}"
            "-DQMLFORMAT_EXECUTABLE=${QMLFORMAT_EXECUTABLE}"
            "-DQML_FILES=${N0METRY_QML_SOURCES}"
            "-DFORMAT_CHECK_FILES=${N0METRY_QML_FORMAT_SOURCES}"
            -P "${CMAKE_SOURCE_DIR}/cmake/CheckQmlFormatting.cmake"
        COMMENT "Checking QML formatting with the selected Qt qmlformat"
        VERBATIM
    )
endif()
