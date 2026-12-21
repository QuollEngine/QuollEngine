# Quoll engine core (premake: engine/premake5.lua)

file(GLOB_RECURSE QUOLL_ENGINE_SOURCES
  "${CMAKE_CURRENT_SOURCE_DIR}/lib/*.cpp"
  "${CMAKE_CURRENT_SOURCE_DIR}/lib/*.h")

add_library(QuollEngine STATIC ${QUOLL_ENGINE_SOURCES})
quoll_target_setup(QuollEngine)

# premake: pchheader Base.h
target_precompile_headers(QuollEngine
  PRIVATE "${CMAKE_CURRENT_SOURCE_DIR}/lib/quoll/core/Base.h")

target_include_directories(QuollEngine PRIVATE
  "${CMAKE_SOURCE_DIR}/engine/lib"
  "${QUOLL_VCPKG_INCLUDE}/msdfgen"
  # Headers of msdf-atlas-gen (fetched) without linking it:
  # linking happens in the executables
  $<TARGET_PROPERTY:msdf-atlas-gen,INTERFACE_INCLUDE_DIRECTORIES>)

# QuollEngineTest (premake: engine/premake5.lua)
if(QUOLL_BUILD_TESTS)
  file(GLOB_RECURSE QUOLL_ENGINE_TEST_SOURCES
    "${CMAKE_CURRENT_SOURCE_DIR}/tests/*.cpp"
    "${CMAKE_CURRENT_SOURCE_DIR}/tests/*.h")

  add_executable(QuollEngineTest ${QUOLL_ENGINE_TEST_SOURCES})
  quoll_target_setup(QuollEngineTest)
  quoll_set_output_directory(QuollEngineTest)

  target_include_directories(QuollEngineTest PRIVATE
    "${CMAKE_CURRENT_SOURCE_DIR}/tests"
    "${CMAKE_SOURCE_DIR}/engine/lib"
    "${CMAKE_SOURCE_DIR}/rhi/mock/include")

  quoll_link_dependencies(QuollEngineTest QuollEngine QuollRHIMock QuollRHICore)
  quoll_link_google_test(QuollEngineTest)
  quoll_link_platform(QuollEngineTest)

  quoll_copy_directory(QuollEngineTest
    "${CMAKE_CURRENT_SOURCE_DIR}/tests/fixtures"
    "$<TARGET_FILE_DIR:QuollEngineTest>/fixtures")

  add_test(NAME QuollEngineTest
    COMMAND QuollEngineTest
    WORKING_DIRECTORY "$<TARGET_FILE_DIR:QuollEngineTest>")
endif()
