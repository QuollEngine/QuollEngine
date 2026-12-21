# vcpkg integration:
# dependency discovery for libraries that were previously linked
# with premake (.premake/core/dependencies.lua)

# vcpkg manifest mode installs packages into <build>/vcpkg_installed
# by default; VCPKG_INSTALLED_DIR can override that.
if(NOT DEFINED VCPKG_INSTALLED_DIR)
  set(VCPKG_INSTALLED_DIR "${CMAKE_BINARY_DIR}/vcpkg_installed")
endif()

if(NOT DEFINED VCPKG_TARGET_TRIPLET)
  if(WIN32)
    set(VCPKG_TARGET_TRIPLET "x64-windows-static")
  elseif(APPLE)
    set(VCPKG_TARGET_TRIPLET "x64-osx")
  else()
    set(VCPKG_TARGET_TRIPLET "x64-linux")
  endif()
endif()

set(QUOLL_VCPKG_ROOT "${VCPKG_INSTALLED_DIR}/${VCPKG_TARGET_TRIPLET}")
set(QUOLL_VCPKG_LIB "${QUOLL_VCPKG_ROOT}/lib")
set(QUOLL_VCPKG_DEBUG_LIB "${QUOLL_VCPKG_ROOT}/debug/lib")
set(QUOLL_VCPKG_INCLUDE "${QUOLL_VCPKG_ROOT}/include")

# Create an imported target for a vcpkg library.
#
# quoll_add_vcpkg_library(<target>
#     [DEBUG_NAMES <name...> RELEASE_NAMES <name...>]
#     [NAMES <name...>])  # same name for both configurations
#
# Replicates premake's linkSuffixed: debug configurations link
# libraries with the 'd' suffix from vcpkg's debug/lib directory.
function(quoll_add_vcpkg_library TARGET)
  cmake_parse_arguments(Q "" "" "NAMES;DEBUG_NAMES;RELEASE_NAMES" ${ARGN})

  if(Q_NAMES)
    set(Q_DEBUG_NAMES ${Q_NAMES})
    set(Q_RELEASE_NAMES ${Q_NAMES})
  endif()

  set(QUOLL_LIB_DEBUG_VAR "${TARGET}_DEBUG_LOCATION")
  set(QUOLL_LIB_RELEASE_VAR "${TARGET}_RELEASE_LOCATION")

  find_library(${QUOLL_LIB_DEBUG_VAR}
    NAMES ${Q_DEBUG_NAMES}
    PATHS "${QUOLL_VCPKG_DEBUG_LIB}"
    NO_DEFAULT_PATH
    REQUIRED)

  find_library(${QUOLL_LIB_RELEASE_VAR}
    NAMES ${Q_RELEASE_NAMES}
    PATHS "${QUOLL_VCPKG_LIB}"
    NO_DEFAULT_PATH
    REQUIRED)

  add_library(${TARGET} STATIC IMPORTED GLOBAL)
  set_target_properties(${TARGET} PROPERTIES
    IMPORTED_LOCATION "${${QUOLL_LIB_RELEASE_VAR}}"
    IMPORTED_LOCATION_RELEASE "${${QUOLL_LIB_RELEASE_VAR}}"
    IMPORTED_LOCATION_RELWITHDEBINFO "${${QUOLL_LIB_RELEASE_VAR}}"
    IMPORTED_LOCATION_MINSIZEREL "${${QUOLL_LIB_RELEASE_VAR}}"
    IMPORTED_LOCATION_PROFILE "${${QUOLL_LIB_RELEASE_VAR}}"
    IMPORTED_LOCATION_DEBUG "${${QUOLL_LIB_DEBUG_VAR}}"
    IMPORTED_LOCATION_TEST "${${QUOLL_LIB_DEBUG_VAR}}")

  unset(${QUOLL_LIB_DEBUG_VAR} CACHE)
  unset(${QUOLL_LIB_RELEASE_VAR} CACHE)
endfunction()

# Vulkan headers (premake used $(VULKAN_SDK)/include)
if(NOT TARGET VulkanHeaders)
  find_path(VULKAN_INCLUDE_DIR vulkan/vulkan.h
    HINTS "$ENV{VULKAN_SDK}/include" "$ENV{VULKAN_SDK}/Include")
  if(VULKAN_INCLUDE_DIR)
    add_library(VulkanHeaders INTERFACE IMPORTED GLOBAL)
    target_include_directories(VulkanHeaders INTERFACE "${VULKAN_INCLUDE_DIR}")
  endif()
endif()

# Dependencies without debug suffix
quoll_add_vcpkg_library(quoll::spirv-reflect NAMES spirv-reflect-static)
quoll_add_vcpkg_library(quoll::lua NAMES lua)
quoll_add_vcpkg_library(quoll::glfw3 NAMES glfw3)
quoll_add_vcpkg_library(quoll::cryptopp NAMES cryptopp)
quoll_add_vcpkg_library(quoll::ktx NAMES ktx)
quoll_add_vcpkg_library(quoll::zstd NAMES zstd)
quoll_add_vcpkg_library(quoll::yogacore NAMES yogacore)
quoll_add_vcpkg_library(quoll::flecs NAMES flecs_static)
quoll_add_vcpkg_library(quoll::brotlidec NAMES brotlidec)
quoll_add_vcpkg_library(quoll::brotlicommon NAMES brotlicommon)
quoll_add_vcpkg_library(quoll::imguizmo NAMES imguizmo)
quoll_add_vcpkg_library(quoll::meshoptimizer NAMES meshoptimizer)
quoll_add_vcpkg_library(quoll::gtest NAMES gtest)
quoll_add_vcpkg_library(quoll::gmock NAMES gmock)
quoll_add_vcpkg_library(quoll::volk NAMES volk)
quoll_add_vcpkg_library(quoll::TracyClient NAMES TracyClient)

# PhysX
quoll_add_vcpkg_library(quoll::PhysX NAMES PhysX_static_64)
quoll_add_vcpkg_library(quoll::PhysXPvdSDK NAMES PhysXPvdSDK_static_64)
quoll_add_vcpkg_library(quoll::PhysXExtensions NAMES PhysXExtensions_static_64)
quoll_add_vcpkg_library(quoll::PhysXCommon NAMES PhysXCommon_static_64)
quoll_add_vcpkg_library(quoll::PhysXFoundation NAMES PhysXFoundation_static_64)

# Dependencies with 'd' debug suffix (premake: linkSuffixed)
quoll_add_vcpkg_library(quoll::yaml-cpp DEBUG_NAMES yaml-cppd RELEASE_NAMES yaml-cpp)
quoll_add_vcpkg_library(quoll::imgui DEBUG_NAMES imguid RELEASE_NAMES imgui)
quoll_add_vcpkg_library(quoll::implot DEBUG_NAMES implotd RELEASE_NAMES implot)
quoll_add_vcpkg_library(quoll::freetype DEBUG_NAMES freetyped RELEASE_NAMES freetype)
quoll_add_vcpkg_library(quoll::bz2 DEBUG_NAMES bz2d RELEASE_NAMES bz2)
quoll_add_vcpkg_library(quoll::mikktspace DEBUG_NAMES mikktspaced RELEASE_NAMES mikktspace)

# System dependencies that differ per platform
# (premake: linkSuffixedSystem)
if(UNIX AND NOT APPLE)
  quoll_add_vcpkg_library(quoll::png DEBUG_NAMES png16d RELEASE_NAMES png16)
elseif(WIN32)
  quoll_add_vcpkg_library(quoll::zlib DEBUG_NAMES zlibd RELEASE_NAMES zlib)
  quoll_add_vcpkg_library(quoll::libpng DEBUG_NAMES libpng16d RELEASE_NAMES libpng16)
endif()

# All engine dependencies linked after the engine targets
# (premake: linkDependenciesWith)
set(QUOLL_DEPENDENCIES
  quoll::yaml-cpp
  quoll::imgui
  quoll::implot
  quoll::freetype
  quoll::bz2
  quoll::spirv-reflect
  quoll::lua
  quoll::glfw3
  quoll::cryptopp
  quoll::ktx
  quoll::zstd
  quoll::yogacore
  quoll::flecs
  quoll::brotlidec
  quoll::brotlicommon
  quoll::PhysX
  quoll::PhysXPvdSDK
  quoll::PhysXExtensions
  quoll::PhysXCommon
  quoll::PhysXFoundation
  msdf-atlas-gen
  msdfgen::msdfgen-core
  msdfgen::msdfgen-ext)

if(UNIX AND NOT APPLE)
  list(APPEND QUOLL_DEPENDENCIES quoll::png)
elseif(WIN32)
  list(APPEND QUOLL_DEPENDENCIES quoll::zlib quoll::libpng)
endif()

# System libraries that must be linked after everything else
if(UNIX AND NOT APPLE)
  find_package(Threads REQUIRED)
  list(APPEND QUOLL_SYSTEM_LIBRARIES Threads::Threads)
  list(APPEND QUOLL_SYSTEM_LIBRARIES z Xrandr Xi X11 dl)
  list(APPEND QUOLL_SYSTEM_LIBRARIES wayland-client wayland-cursor wayland-egl xkbcommon)
elseif(APPLE)
  find_library(COCOA_FRAMEWORK Cocoa REQUIRED)
  find_library(COREFOUNDATION_FRAMEWORK CoreFoundation REQUIRED)
  find_library(IOKIT_FRAMEWORK IOKit REQUIRED)
  find_library(COREVIDEO_FRAMEWORK CoreVideo REQUIRED)
  find_library(APPKIT_FRAMEWORK AppKit REQUIRED)
  list(APPEND QUOLL_SYSTEM_LIBRARIES
    ${COCOA_FRAMEWORK} ${COREFOUNDATION_FRAMEWORK} ${IOKIT_FRAMEWORK}
    ${COREVIDEO_FRAMEWORK} ${APPKIT_FRAMEWORK})
elseif(WIN32)
  list(APPEND QUOLL_SYSTEM_LIBRARIES dwmapi)
endif()

# Links dependencies of a module
# (premake: linkDependenciesWith)
function(quoll_link_dependencies TARGET)
  target_link_libraries(${TARGET} PRIVATE ${ARGN} ${QUOLL_DEPENDENCIES})
  if(QUOLL_SYSTEM_LIBRARIES)
    target_link_libraries(${TARGET} PRIVATE ${QUOLL_SYSTEM_LIBRARIES})
  endif()
endfunction()

# Links the mock RHI (used by tests)
function(quoll_link_mock_rhi TARGET)
  target_link_libraries(${TARGET} PRIVATE QuollRHIMock QuollRHICore)
endfunction()

# Links the Vulkan RHI (premake: linkVulkanRHI)
function(quoll_link_vulkan_rhi TARGET)
  target_link_libraries(${TARGET} PRIVATE QuollRHIVulkan QuollRHICore quoll::volk)
  target_include_directories(${TARGET} PRIVATE "${CMAKE_SOURCE_DIR}/rhi/vulkan/include")
  target_link_libraries(${TARGET} PRIVATE quoll::spirv-reflect)
endfunction()

# Links the platform library (premake: linkPlatform)
function(quoll_link_platform TARGET)
  if(WIN32)
    target_link_libraries(${TARGET} PRIVATE QuollPlatformWin32)
  elseif(APPLE)
    target_link_libraries(${TARGET} PRIVATE QuollPlatformMacOS)
  else()
    target_link_libraries(${TARGET} PRIVATE QuollPlatformLinux)
  endif()
endfunction()

# Links Google Test (premake: linkGoogleTest)
function(quoll_link_google_test TARGET)
  target_link_libraries(${TARGET} PRIVATE quoll::gtest quoll::gmock)
endfunction()

# Links the Tracy profiler client (premake: linkTracy)
function(quoll_link_tracy TARGET)
  target_link_libraries(${TARGET} PRIVATE
    $<$<CONFIG:Profile>:quoll::TracyClient>)
endfunction()
