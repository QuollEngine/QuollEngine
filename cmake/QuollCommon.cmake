# Quoll common build configuration:
# configurations, compile flags, and defines that were
# previously set up by premake (.premake/core.lua)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

set(CMAKE_POSITION_INDEPENDENT_CODE ON)

# Static runtime for MSVC (premake: staticruntime "On")
if(MSVC)
  include(${CMAKE_ROOT}/Modules/CMakeInitializeRules.cmake OPTIONAL) # noop guard
  set(CMAKE_MSVC_RUNTIME_LIBRARY "MultiThreaded$<$<CONFIG:Debug,Test>:Debug>" CACHE STRING "" FORCE)
endif()

# All configurations (premake: Debug, Release, Profile, Test)
set(QUOLL_CONFIGURATIONS Debug Release Profile Test)
set(CMAKE_CONFIGURATION_TYPES "${QUOLL_CONFIGURATIONS}" CACHE STRING "" FORCE)
set(CMAKE_BUILD_TYPE "Debug" CACHE STRING "Build configuration")

# Map premake configurations to flags
# Debug  : QUOLL_DEBUG, symbols, no optimize
# Test   : like Debug + QUOLL_TEST (+ clang coverage)
# Release: QUOLL_RELEASE, optimize, no symbols
# Profile: like Release + QUOLL_PROFILER + TRACY_ENABLE

function(quoll_setup_target_flags TARGET)
  target_compile_definitions(${TARGET} PRIVATE
    $<$<CONFIG:Debug,Test>:QUOLL_DEBUG>
    $<$<CONFIG:Test>:QUOLL_TEST>
    $<$<CONFIG:Release,Profile>:QUOLL_RELEASE>
    $<$<CONFIG:Profile>:QUOLL_PROFILER>
    $<$<CONFIG:Profile>:TRACY_ENABLE>
  )

  # Platform define (premake: setupPlatformDefines)
  if(WIN32)
    target_compile_definitions(${TARGET} PRIVATE QUOLL_PLATFORM_WINDOWS)
  elseif(APPLE)
    target_compile_definitions(${TARGET} PRIVATE QUOLL_PLATFORM_MACOS)
  elseif(UNIX)
    target_compile_definitions(${TARGET} PRIVATE QUOLL_PLATFORM_LINUX)
  endif()

  # KTX static linkage (premake: setupLibraryDirectories)
  target_compile_definitions(${TARGET} PRIVATE KHRONOS_STATIC)

  # Coverage for the Test configuration with clang
  # (premake: setupTestingOptions)
  if(CMAKE_CXX_COMPILER_ID MATCHES "Clang")
    target_compile_options(${TARGET} PRIVATE
      $<$<CONFIG:Test>:-fprofile-instr-generate;-fcoverage-mapping>)
    target_link_options(${TARGET} PRIVATE
      $<$<CONFIG:Test>:-fprofile-instr-generate>)
  endif()

  # Windows-specific options (premake: toolset msc-*)
  if(MSVC)
    target_compile_definitions(${TARGET} PRIVATE _CRT_SECURE_NO_WARNINGS)
    target_compile_options(${TARGET} PRIVATE /bigobj)
  endif()
endfunction()

# Binary output directory layout:
# <build>/bin/<config>/<target>/ - each executable gets its own
# directory (mirroring premake's workspace/<app>/bin/<config>), so
# per-target assets and test scratch files never collide
function(quoll_set_output_directory TARGET)
  set_target_properties(${TARGET} PROPERTIES
    RUNTIME_OUTPUT_DIRECTORY
      "${CMAKE_BINARY_DIR}/bin/$<CONFIG>/${TARGET}")
endfunction()

set(CMAKE_RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/bin/$<CONFIG>")
