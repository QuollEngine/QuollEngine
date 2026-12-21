#include "quoll/core/Base.h"
#include "quoll/core/Engine.h"
#include "quoll/rhi-vulkan/VulkanRenderBackend.h"
#include "quoll/editor/windows/EditorWindow.h"
#include "quoll/editor/windows/ProjectSelectorWindow.h"

#if defined(QUOLL_PLATFORM_WINDOWS)
#include <windows.h>
#elif defined(QUOLL_PLATFORM_MACOS)
#include <mach-o/dyld.h>
#endif

#include <array>

namespace {
// Returns the directory containing the executable so that
// assets are found regardless of the invocation directory
quoll::Path getExecutableDirectory() {
#if defined(QUOLL_PLATFORM_LINUX)
  return std::filesystem::canonical("/proc/self/exe").parent_path();
#elif defined(QUOLL_PLATFORM_WINDOWS)
  std::array<wchar_t, MAX_PATH> buffer{};
  GetModuleFileNameW(nullptr, buffer.data(), MAX_PATH);
  return std::filesystem::path(buffer.data()).parent_path();
#elif defined(QUOLL_PLATFORM_MACOS)
  uint32_t size = 0;
  _NSGetExecutablePath(nullptr, &size);
  std::vector<char> buffer(size);
  _NSGetExecutablePath(buffer.data(), &size);
  return std::filesystem::canonical(buffer.data()).parent_path();
#endif
}
} // namespace

int main() {
  static constexpr u32 InitialWidth = 1024;
  static constexpr u32 InitialHeight = 768;

  const auto executableDirectory = getExecutableDirectory();
  quoll::Engine::setExecutablePath(executableDirectory);
  quoll::Engine::setEnginePath(executableDirectory / "engine");

  quoll::InputDeviceManager deviceManager;
  quoll::Window window("Quoll Engine", InitialWidth, InitialHeight,
                       deviceManager);

  quoll::rhi::VulkanRenderBackend backend(window);
  auto *device = backend.createDefaultDevice();

  quoll::editor::ProjectSelectorWindow projectSelector(window, device);

  auto project = projectSelector.start();

  device->destroyResources();
  if (project.has_value()) {
    quoll::Engine::getLogger().info()
        << "Project selected: " << project.value().name;

    quoll::editor::EditorWindow editor(window, deviceManager, device);
    editor.start(project.value());
  }

  return 0;
}
