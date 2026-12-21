# Asset pipeline that was previously set up with
# premake post-build commands (engine/premake5.lua, editor/premake5.lua)

find_program(GLSLC_PROGRAM glslc REQUIRED)

# Compiles shader files with glslc into the current binary
# directory, copies them to the target's output directory on
# every build, and makes the target depend on them.
#
# quoll_compile_shaders(<target> <relative-output-dir> <shader...>)
function(quoll_compile_shaders TARGET SUBDEST)
  set(OUTPUTS "")
  set(COPIES "")

  foreach(SHADER ${ARGN})
    get_filename_component(SHADER_NAME "${SHADER}" NAME)
    set(OUTPUT "${CMAKE_CURRENT_BINARY_DIR}/quoll-shaders/${SUBDEST}/${SHADER_NAME}.spv")

    file(MAKE_DIRECTORY "${CMAKE_CURRENT_BINARY_DIR}/quoll-shaders/${SUBDEST}")

    add_custom_command(
      OUTPUT "${OUTPUT}"
      COMMAND "${GLSLC_PROGRAM}" "${SHADER}" -o "${OUTPUT}"
      DEPENDS "${SHADER}"
      COMMENT "Compiling shader ${SHADER_NAME}")

    add_custom_command(TARGET ${TARGET} POST_BUILD
      COMMAND "${CMAKE_COMMAND}" -E copy_if_different
              "${OUTPUT}"
              "$<TARGET_FILE_DIR:${TARGET}>/${SUBDEST}/${SHADER_NAME}.spv")

    list(APPEND OUTPUTS "${OUTPUT}")
  endforeach()

  string(REPLACE "/" "_" SHADER_TARGET_SUFFIX "${SUBDEST}")
  add_custom_target(${TARGET}_shaders_${SHADER_TARGET_SUFFIX} DEPENDS ${OUTPUTS})
  add_dependencies(${TARGET} ${TARGET}_shaders_${SHADER_TARGET_SUFFIX})
endfunction()

# Copies a directory into the target's output directory
function(quoll_copy_directory TARGET SOURCE DESTINATION)
  add_custom_command(TARGET ${TARGET} POST_BUILD
    COMMAND "${CMAKE_COMMAND}" -E copy_directory_if_different
            "${SOURCE}" "${DESTINATION}"
    COMMENT "Copying ${SOURCE} to ${DESTINATION}")
endfunction()

# Copies a file into the target's output directory
function(quoll_copy_file TARGET SOURCE DESTINATION)
  add_custom_command(TARGET ${TARGET} POST_BUILD
    COMMAND "${CMAKE_COMMAND}" -E copy_if_different
            "${SOURCE}" "${DESTINATION}"
    COMMENT "Copying ${SOURCE} to ${DESTINATION}")
endfunction()

# Compiles engine shaders and copies engine assets
# into the target's output directory (premake: copyEngineAssets)
function(quoll_copy_engine_assets TARGET)
  set(ASSETS_PATH "${CMAKE_SOURCE_DIR}/engine/assets")

  file(GLOB QUOLL_ENGINE_SHADERS
    "${ASSETS_PATH}/shaders/*.vert"
    "${ASSETS_PATH}/shaders/*.frag"
    "${ASSETS_PATH}/shaders/*.comp")

  quoll_compile_shaders(${TARGET} "engine/assets/shaders"
    ${QUOLL_ENGINE_SHADERS})

  quoll_copy_file(${TARGET}
    "${ASSETS_PATH}/fonts/Roboto-Regular.ttf"
    "$<TARGET_FILE_DIR:${TARGET}>/engine/assets/fonts/Roboto-Regular.ttf")
endfunction()

# Compiles the editor's shaders and copies its icons
# and fonts (part of premake's QuollEditorApp post-build)
function(quoll_copy_editor_assets TARGET)
  set(ASSETS_PATH "${CMAKE_SOURCE_DIR}/editor/assets")

  file(GLOB QUOLL_EDITOR_SHADERS
    "${ASSETS_PATH}/shaders/*.vert"
    "${ASSETS_PATH}/shaders/*.frag"
    "${ASSETS_PATH}/shaders/*.comp")

  quoll_compile_shaders(${TARGET} "assets/shaders"
    ${QUOLL_EDITOR_SHADERS})

  quoll_copy_directory(${TARGET} "${ASSETS_PATH}/icons"
    "$<TARGET_FILE_DIR:${TARGET}>/assets/icons")
  quoll_copy_directory(${TARGET} "${ASSETS_PATH}/fonts"
    "$<TARGET_FILE_DIR:${TARGET}>/assets/fonts")
endfunction()
