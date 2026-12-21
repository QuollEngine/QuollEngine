#include "quoll/core/Base.h"
#include "quoll/platform/tools/FileOpener.h"

namespace quoll::platform {

void FileOpener::openFile(const Path &path) {
  const String command =
      "xdg-open '" + [&path] {
        String escaped;
        for (char c : path.string()) {
          if (c == '\'') {
            escaped += "'\\''";
          } else {
            escaped += c;
          }
        }
        return escaped;
      }() + "' > /dev/null 2>&1 &";

  std::system(command.c_str());
}

} // namespace quoll::platform
