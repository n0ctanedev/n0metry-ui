if(NOT DEFINED QMLFORMAT_EXECUTABLE OR NOT EXISTS "${QMLFORMAT_EXECUTABLE}")
    message(FATAL_ERROR "QMLFORMAT_EXECUTABLE must point to the Qt-matched qmlformat binary.")
endif()

if(NOT DEFINED QML_FILES OR QML_FILES STREQUAL "")
    message(FATAL_ERROR "QML_FILES must contain the repository QML source list.")
endif()

set(checked_count 0)
foreach(qml_file IN LISTS QML_FILES)
    if(NOT EXISTS "${qml_file}")
        message(FATAL_ERROR "QML source disappeared after configure: ${qml_file}")
    endif()

    execute_process(
        COMMAND "${QMLFORMAT_EXECUTABLE}" "${qml_file}"
        WORKING_DIRECTORY "${CMAKE_SOURCE_DIR}"
        RESULT_VARIABLE formatter_result
        OUTPUT_VARIABLE formatted_content
        ERROR_VARIABLE formatter_error
    )
    if(NOT formatter_result EQUAL 0)
        message(FATAL_ERROR
            "qmlformat failed for ${qml_file}:\n${formatter_error}"
        )
    endif()

    file(READ "${qml_file}" source_content)
    string(REPLACE "\r\n" "\n" source_content "${source_content}")
    string(REPLACE "\r\n" "\n" formatted_content "${formatted_content}")

    if(NOT formatted_content STREQUAL source_content)
        message(FATAL_ERROR
            "QML source is not formatted: ${qml_file}\n"
            "Run qmlformat -i \"${qml_file}\" with the repository .qmlformat.ini."
        )
    endif()

    math(EXPR checked_count "${checked_count} + 1")
endforeach()

message(STATUS "QML formatting check passed for ${checked_count} files.")
