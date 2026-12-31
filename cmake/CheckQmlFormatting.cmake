if(NOT DEFINED QMLFORMAT_EXECUTABLE OR NOT EXISTS "${QMLFORMAT_EXECUTABLE}")
    message(FATAL_ERROR "QMLFORMAT_EXECUTABLE must point to the Qt-matched qmlformat binary.")
endif()

if(NOT DEFINED QML_FILES OR QML_FILES STREQUAL "")
    message(FATAL_ERROR "QML_FILES must contain the repository QML source list.")
endif()

set(checked_count 0)
set(format_checked_count 0)
set(formatting_failures "")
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
            "qmlformat could not parse ${qml_file}:\n${formatter_error}"
        )
    endif()

    list(FIND FORMAT_CHECK_FILES "${qml_file}" format_index)
    if(NOT format_index EQUAL -1)
        file(READ "${qml_file}" source_content)
        string(REPLACE "\r\n" "\n" source_content "${source_content}")
        string(REPLACE "\r\n" "\n" formatted_content "${formatted_content}")

        if(NOT "${formatted_content}" STREQUAL "${source_content}")
            string(LENGTH "${source_content}" source_length)
            string(LENGTH "${formatted_content}" formatter_length)
            if(source_length LESS formatter_length)
                set(common_length "${source_length}")
            else()
                set(common_length "${formatter_length}")
            endif()

            set(first_difference 0)
            while(first_difference LESS common_length)
                string(SUBSTRING "${source_content}" ${first_difference} 1 source_character)
                string(SUBSTRING "${formatted_content}" ${first_difference} 1 formatter_character)
                if(NOT source_character STREQUAL formatter_character)
                    break()
                endif()
                math(EXPR first_difference "${first_difference} + 1")
            endwhile()

            set(context_start 0)
            if(first_difference GREATER 30)
                math(EXPR context_start "${first_difference} - 30")
            endif()

            set(source_context "")
            if(source_length GREATER context_start)
                math(EXPR context_length "${source_length} - ${context_start}")
                if(context_length GREATER 80)
                    set(context_length 80)
                endif()
                string(SUBSTRING "${source_content}" ${context_start} ${context_length} source_context)
            endif()

            set(formatter_context "")
            if(formatter_length GREATER context_start)
                math(EXPR context_length "${formatter_length} - ${context_start}")
                if(context_length GREATER 80)
                    set(context_length 80)
                endif()
                string(SUBSTRING "${formatted_content}" ${context_start} ${context_length} formatter_context)
            endif()

            string(APPEND formatting_failures
                "\n--- qmlformat mismatch for ${qml_file} ---"
                "\nsource length: ${source_length}; formatter length: ${formatter_length};"
                " first differing character offset: ${first_difference}"
                "\nsource context: [${source_context}]"
                "\nformatter context: [${formatter_context}]\n"
            )
        else()
            math(EXPR format_checked_count "${format_checked_count} + 1")
        endif()
    endif()

    math(EXPR checked_count "${checked_count} + 1")
endforeach()

message(STATUS
    "qmlformat parsed ${checked_count} QML files and confirmed canonical formatting for ${format_checked_count} curated sources."
)
if(NOT formatting_failures STREQUAL "")
    message(FATAL_ERROR
        "QML sources in FORMAT_CHECK_FILES need canonical formatting. Apply the qmlformat outputs below:\n${formatting_failures}"
    )
endif()
