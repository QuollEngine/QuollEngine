#include "quoll/core/Base.h"
#include "quoll/core/Engine.h"
#include "quoll/core/Version.h"
#include "quoll/yaml/Yaml.h"
#include "runtime/Runtime.h"

namespace {
// Resolve the working directory to the location of the executable
// so that assets are found regardless of the invocation directory
void resolveWorkingDirectory() {
#ifdef QUOLL_PLATFORM_LINUX
  std::filesystem::current_path(
      std::filesystem::canonical("/proc/self/exe").parent_path());
#endif
}
} // namespace

int main() {
  resolveWorkingDirectory();

  auto gamePath = std::filesystem::current_path();

  quoll::Engine::setEnginePath(gamePath / "engine");

  auto launchPath = gamePath / "launch.yml";

  std::ifstream stream(launchPath);

  if (stream.bad()) {
    std::cerr << "Failed to load the launch" << std::endl;

    return 1;
  }

  auto node = YAML::Load(stream);

  quoll::runtime::LaunchConfig launchConfig{};

  launchConfig.name = node["name"].as<quoll::String>();
  launchConfig.startingScene = node["startingScene"].as<quoll::Uuid>();

  quoll::runtime::Runtime runtime(launchConfig);

  runtime.start();

  return 0;
}
