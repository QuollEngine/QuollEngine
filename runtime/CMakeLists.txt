# Quoll runtime (premake: runtime/premake5.lua)

file(GLOB_RECURSE QUOLL_RUNTIME_SOURCES
  "${CMAKE_CURRENT_SOURCE_DIR}/src/*.cpp"
  "${CMAKE_CURRENT_SOURCE_DIR}/src/*.h")

add_executable(QuollRuntime ${QUOLL_RUNTIME_SOURCES})
quoll_target_setup(QuollRuntime)
  quoll_set_output_directory(QuollRuntime)

target_include_directories(QuollRuntime PRIVATE "${CMAKE_CURRENT_SOURCE_DIR}/src")

quoll_link_dependencies(QuollRuntime QuollEngine)
quoll_link_vulkan_rhi(QuollRuntime)
quoll_link_tracy(QuollRuntime)
quoll_link_platform(QuollRuntime)

# Development-only asset copy; the editor copies its own
# assets and reuses this binary
quoll_copy_engine_assets(QuollRuntime)
