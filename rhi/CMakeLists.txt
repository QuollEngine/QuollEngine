# Render hardware interface (premake: rhi/premake5.lua)

file(GLOB_RECURSE QUOLL_RHI_CORE_SOURCES
  "${CMAKE_CURRENT_SOURCE_DIR}/core/src/*.cpp"
  "${CMAKE_CURRENT_SOURCE_DIR}/core/include/*.h")

add_library(QuollRHICore STATIC ${QUOLL_RHI_CORE_SOURCES})
quoll_target_setup(QuollRHICore)
target_include_directories(QuollRHICore PRIVATE
  "${CMAKE_CURRENT_SOURCE_DIR}/core/include"
  "${CMAKE_CURRENT_SOURCE_DIR}/core/include/quoll/rhi")

file(GLOB_RECURSE QUOLL_RHI_MOCK_SOURCES
  "${CMAKE_CURRENT_SOURCE_DIR}/mock/src/*.cpp"
  "${CMAKE_CURRENT_SOURCE_DIR}/mock/include/*.h")

add_library(QuollRHIMock STATIC ${QUOLL_RHI_MOCK_SOURCES})
quoll_target_setup(QuollRHIMock)
target_include_directories(QuollRHIMock PRIVATE
  "${CMAKE_CURRENT_SOURCE_DIR}/mock/include"
  "${CMAKE_CURRENT_SOURCE_DIR}/mock/include/quoll/rhi-mock"
  "${CMAKE_SOURCE_DIR}/platform/base/include")

if(QUOLL_BUILD_VULKAN_RHI)
  file(GLOB_RECURSE QUOLL_RHI_VULKAN_SOURCES
    "${CMAKE_CURRENT_SOURCE_DIR}/vulkan/src/*.cpp"
    "${CMAKE_CURRENT_SOURCE_DIR}/vulkan/include/*.h")

  add_library(QuollRHIVulkan STATIC ${QUOLL_RHI_VULKAN_SOURCES})
  quoll_target_setup(QuollRHIVulkan)
  target_include_directories(QuollRHIVulkan PRIVATE
    "${CMAKE_CURRENT_SOURCE_DIR}/vulkan/include"
    "${CMAKE_CURRENT_SOURCE_DIR}/vulkan/include/quoll/rhi-vulkan"
    "${CMAKE_SOURCE_DIR}/platform/base/include"
    "${QUOLL_VCPKG_INCLUDE}/msdfgen")
  target_link_libraries(QuollRHIVulkan PRIVATE quoll::volk VulkanHeaders)
endif()
