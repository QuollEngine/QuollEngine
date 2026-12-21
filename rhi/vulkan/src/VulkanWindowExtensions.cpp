#include "quoll/core/Base.h"
#include "VulkanWindowExtensions.h"
#include <GLFW/glfw3.h>

namespace quoll::rhi {

#if defined(QUOLL_PLATFORM_WINDOWS)
const std::vector<String> vulkanWindowExtensions{"VK_KHR_surface",
                                                 "VK_KHR_win32_surface"};
#elif defined(QUOLL_PLATFORM_MACOS)
const std::vector<String> vulkanWindowExtensions{
    "VK_EXT_metal_surface", "VK_MVK_macos_surface", "VK_KHR_surface"};
#elif defined(QUOLL_PLATFORM_LINUX)
// Fallback list used only when GLFW is not initialized (e.g. in tests).
// On Linux the window system (Wayland or X11) is decided by GLFW
// at runtime; so, all surface extensions are listed here.
const std::vector<String> vulkanWindowExtensions{
    "VK_KHR_surface", "VK_KHR_wayland_surface", "VK_KHR_xcb_surface",
    "VK_KHR_xlib_surface"};
#else
const std::vector<String> vulkanWindowExtensions{};
#endif

std::vector<String> getWindowVulkanInstanceExtensions() {
  // GLFW knows which window system was selected at runtime and
  // returns the required surface extensions for it (Wayland, X11,
  // Win32, or Metal)
  uint32_t count = 0;
  const char **extensions = glfwGetRequiredInstanceExtensions(&count);

  if (extensions != nullptr) {
    return {extensions, extensions + count};
  }

  return vulkanWindowExtensions;
}

} // namespace quoll::rhi
