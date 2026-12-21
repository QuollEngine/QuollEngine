# Quoll editor (premake: editor/premake5.lua)

file(GLOB_RECURSE QUOLL_EDITOR_SOURCES
  "${CMAKE_CURRENT_SOURCE_DIR}/lib/*.cpp"
  "${CMAKE_CURRENT_SOURCE_DIR}/lib/*.h")

add_library(QuollEditorLib STATIC ${QUOLL_EDITOR_SOURCES})
quoll_target_setup(QuollEditorLib)
target_include_directories(QuollEditorLib PRIVATE "${CMAKE_CURRENT_SOURCE_DIR}/lib")

if(QUOLL_BUILD_EDITOR)
  add_executable(QuollEditorApp "${CMAKE_CURRENT_SOURCE_DIR}/app/main.cpp")
  quoll_target_setup(QuollEditorApp)
  set_target_properties(QuollEditorApp PROPERTIES OUTPUT_NAME QuollEditor)
  quoll_set_output_directory(QuollEditorApp)
  target_include_directories(QuollEditorApp PRIVATE "${CMAKE_CURRENT_SOURCE_DIR}/lib")

  quoll_link_dependencies(QuollEditorApp QuollEditorLib QuollEngine
    quoll::imguizmo quoll::meshoptimizer quoll::mikktspace)
  quoll_link_vulkan_rhi(QuollEditorApp)
  quoll_link_tracy(QuollEditorApp)
  quoll_link_platform(QuollEditorApp)

  # Copy the runtime binary next to the editor (premake: copyRuntime)
  add_dependencies(QuollEditorApp QuollRuntime)
  quoll_copy_file(QuollEditorApp
    "$<TARGET_FILE:QuollRuntime>"
    "$<TARGET_FILE_DIR:QuollEditorApp>/QuollRuntime")

  quoll_copy_editor_assets(QuollEditorApp)
  quoll_copy_engine_assets(QuollEditorApp)
endif()

if(QUOLL_BUILD_TESTS)
  file(GLOB_RECURSE QUOLL_EDITOR_TEST_SOURCES
    "${CMAKE_CURRENT_SOURCE_DIR}/tests/*.cpp"
    "${CMAKE_CURRENT_SOURCE_DIR}/tests/*.h")

  add_executable(QuollEditorTest ${QUOLL_EDITOR_TEST_SOURCES})
  quoll_target_setup(QuollEditorTest)
  quoll_set_output_directory(QuollEditorTest)

  target_include_directories(QuollEditorTest PRIVATE
    "${CMAKE_CURRENT_SOURCE_DIR}/tests"
    "${CMAKE_SOURCE_DIR}/engine/tests"
    "${CMAKE_SOURCE_DIR}/editor/lib"
    "${CMAKE_SOURCE_DIR}/engine/lib"
    "${CMAKE_SOURCE_DIR}/rhi/mock/include")

  quoll_link_dependencies(QuollEditorTest QuollEditorLib QuollEngine
    QuollRHIMock QuollRHICore quoll::imguizmo quoll::meshoptimizer
    quoll::mikktspace)
  quoll_link_google_test(QuollEditorTest)
  quoll_link_platform(QuollEditorTest)

  quoll_copy_engine_assets(QuollEditorTest)
  quoll_copy_directory(QuollEditorTest
    "${CMAKE_CURRENT_SOURCE_DIR}/tests/fixtures"
    "$<TARGET_FILE_DIR:QuollEditorTest>/fixtures")

  add_test(NAME QuollEditorTest
    COMMAND QuollEditorTest
    WORKING_DIRECTORY "$<TARGET_FILE_DIR:QuollEditorTest>")
endif()
