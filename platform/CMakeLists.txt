# Platform abstraction (premake: platform/premake5.lua)

# Common include directories for every project
# (premake: workspace.lua includedirs)
function(quoll_target_setup TARGET)
  quoll_setup_target_flags(${TARGET})

  target_include_directories(${TARGET} PRIVATE
    "${CMAKE_SOURCE_DIR}/engine/lib"
    "${CMAKE_SOURCE_DIR}/rhi/core/include"
    "${CMAKE_SOURCE_DIR}/platform/base/include"
    "${QUOLL_VCPKG_INCLUDE}")
endfunction()

file(GLOB_RECURSE QUOLL_PLATFORM_LINUX_SOURCES
  "${CMAKE_CURRENT_SOURCE_DIR}/linux/src/*.cpp")

add_library(QuollPlatformLinux STATIC ${QUOLL_PLATFORM_LINUX_SOURCES})
quoll_target_setup(QuollPlatformLinux)
quoll_link_dependencies(QuollPlatformLinux)

if(WIN32)
  file(GLOB_RECURSE QUOLL_PLATFORM_WIN32_SOURCES
    "${CMAKE_CURRENT_SOURCE_DIR}/win32/src/*.cpp")

  add_library(QuollPlatformWin32 STATIC ${QUOLL_PLATFORM_WIN32_SOURCES})
  quoll_target_setup(QuollPlatformWin32)
  quoll_link_dependencies(QuollPlatformWin32)
endif()

if(APPLE)
  file(GLOB_RECURSE QUOLL_PLATFORM_MACOS_SOURCES
    "${CMAKE_CURRENT_SOURCE_DIR}/macos/src/*.mm")

  add_library(QuollPlatformMacOS STATIC ${QUOLL_PLATFORM_MACOS_SOURCES})
  quoll_target_setup(QuollPlatformMacOS)
  quoll_link_dependencies(QuollPlatformMacOS)
endif()
