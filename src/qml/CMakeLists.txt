function(n0metry_add_public_qml_module module_name)
    string(TOLOWER "${module_name}" module_slug)
    set(module_target "n0metry_${module_slug}")
    set(module_output_directory
        "${QT_QML_OUTPUT_DIRECTORY}/N0metry/${module_name}"
    )

    # M11 establishes the real, versioned public module package only. It does
    # not introduce placeholder product types; exported APIs arrive in their
    # assigned implementation milestones.
    qt_add_qml_module(${module_target}
        PLUGIN_TARGET ${module_target}
        URI "N0metry.${module_name}"
        VERSION 1.0
        OUTPUT_DIRECTORY "${module_output_directory}"
    )

    set_target_properties(${module_target} PROPERTIES
        FOLDER "N0metry/Public QML Modules"
    )

    install(
        DIRECTORY "${module_output_directory}/"
        DESTINATION "${CMAKE_INSTALL_LIBDIR}/qt6/qml/N0metry/${module_name}"
        COMPONENT Runtime
    )
endfunction()

add_subdirectory(N0metry)
