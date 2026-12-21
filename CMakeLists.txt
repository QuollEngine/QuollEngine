cmake_minimum_required(VERSION 3.24)

project(QuollEngine
  VERSION 0.12.0
  DESCRIPTION "Quoll open source game engine"
  LANGUAGES CXX)

# Build options
option(QUOLL_BUILD_EDITOR "Build the editor" ON)
option(QUOLL_BUILD_RUNTIME "Build the runtime" ON)
option(QUOLL_BUILD_TESTS "Build tests" ON)
option(QUOLL_BUILD_VULKAN_RHI "Build the Vulkan RHI backend" ON)

include(build-support/cmake/QuollCommon.cmake)

enable_testing()

if(WIN32)
  if(CMAKE_CXX_COMPILER_ID STREQUAL "MSVC")
    set(CMAKE_MSVC_RUNTIME_LIBRARY "MultiThreaded$<$<CONFIG:Debug,Test>:Debug>")
  endif()
endif()

# ---------------------------------------------------------------------------
# Dependencies (vcpkg manifest mode is driven by the vcpkg toolchain file)
# ---------------------------------------------------------------------------
include(build-support/cmake/QuollDependencies.cmake)
include(build-support/cmake/QuollAssets.cmake)

# msdf-atlas-gen (previously fetched and built by project.py):
# uses msdfgen from vcpkg
include(FetchContent)
FetchContent_Declare(msdf-atlas-gen
  URL https://github.com/Chlumsky/msdf-atlas-gen/archive/refs/tags/v1.3.zip
  URL_HASH SHA512=fbbb2c1fad50bd6fd1205ac4345f4588a31dd5a9ca413cdf4acd0d2ee38db5800a5b05883f80600f3b6377b8ac2306a3a3004a7abcff71db1eba32ed84f794bb)
set(MSDF_ATLAS_MSDFGEN_EXTERNAL ON CACHE BOOL "" FORCE)
set(MSDF_ATLAS_BUILD_STANDALONE OFF CACHE BOOL "" FORCE)
set(MSDF_ATLAS_USE_VCPKG OFF CACHE BOOL "" FORCE)
set(MSDF_ATLAS_USE_SKIA OFF CACHE BOOL "" FORCE)
set(MSDF_ATLAS_INSTALL OFF CACHE BOOL "" FORCE)
set(MSDF_ATLAS_NO_ARTERY_FONT ON CACHE BOOL "" FORCE)
FetchContent_MakeAvailable(msdf-atlas-gen)

find_package(msdfgen CONFIG REQUIRED)

# ---------------------------------------------------------------------------
# Engine modules
# ---------------------------------------------------------------------------
add_subdirectory(platform)
add_subdirectory(rhi)
add_subdirectory(engine)
add_subdirectory(runtime)
add_subdirectory(editor)
