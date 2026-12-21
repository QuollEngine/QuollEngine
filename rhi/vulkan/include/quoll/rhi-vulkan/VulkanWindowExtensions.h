#pragma once

#include <vector>

#include "quoll/core/Base.h"

namespace quoll::rhi {

extern const std::vector<String> vulkanWindowExtensions;

// Returns Vulkan instance extensions required by the active window
// system. Queries GLFW at runtime so that both Wayland and X11
// sessions work. Falls back to a static platform list when GLFW is
// not initialized.
std::vector<String> getWindowVulkanInstanceExtensions();

} // namespace quoll::rhi
