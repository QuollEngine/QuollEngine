#include "quoll/core/Base.h"
#include "quoll/platform/tools/FileDialog.h"

#include <array>
#include <cstdio>

namespace quoll::platform {

namespace {

// Wraps an argument in single quotes so that it is passed
// to the shell as a single argument
String escapeArgument(StringView argument) {
  String escaped = "'";
  for (char c : argument) {
    if (c == '\'') {
      escaped += "'\\''";
    } else {
      escaped += c;
    }
  }
  escaped += "'";

  return escaped;
}

// Returns the first line printed by a command.
// Returns an empty string when the command cannot be
// executed or exits with a non-zero code (e.g. the user
// cancels the dialog)
String readFirstLineOfCommandOutput(const String &command) {
  std::array<char, 512> buffer{};
  String result;

  FILE *pipe = popen(command.c_str(), "r");
  if (pipe == nullptr) {
    return "";
  }

  if (fgets(buffer.data(), static_cast<int>(buffer.size()), pipe) != nullptr) {
    result = buffer.data();
  }

  const int status = pclose(pipe);
  if (status == -1 || status == 127) {
    // Command was not found
    return "";
  }

  while (!result.empty() &&
         (result.back() == '\n' || result.back() == '\r')) {
    result.pop_back();
  }

  return result;
}

bool isCommandAvailable(const String &command) {
  return !readFirstLineOfCommandOutput("which " + escapeArgument(command) +
                                       " 2> /dev/null")
              .empty();
}

String buildZenityFileFilters(const std::vector<FileDialog::FileTypeEntry> &fileTypes) {
  String filters;
  for (const auto &fileType : fileTypes) {
    String patterns;
    for (const auto &extension : fileType.extensions) {
      if (!patterns.empty()) {
        patterns += " ";
      }
      patterns += "*." + String(extension);
    }

    filters += " --file-filter=" +
               escapeArgument(String(fileType.label) + " | " + patterns);
  }

  return filters;
}

String buildKDialogFileFilter(const std::vector<FileDialog::FileTypeEntry> &fileTypes) {
  String filter;
  for (const auto &fileType : fileTypes) {
    String patterns;
    for (const auto &extension : fileType.extensions) {
      if (!patterns.empty()) {
        patterns += " ";
      }
      patterns += "*." + String(extension);
    }

    if (!filter.empty()) {
      filter += "\n";
    }
    filter += patterns + "|" + String(fileType.label);
  }

  return filter;
}

} // namespace

Path FileDialog::getFilePathFromDialog(
    const std::vector<FileTypeEntry> &fileTypes) {
  const String title = "Open file";

  if (isCommandAvailable("zenity")) {
    const auto path = readFirstLineOfCommandOutput(
        "zenity --file-selection --title=" + escapeArgument(title) +
        buildZenityFileFilters(fileTypes));

    return path;
  }

  if (isCommandAvailable("kdialog")) {
    const auto path = readFirstLineOfCommandOutput(
        "kdialog --title " + escapeArgument(title) +
        " --getopenfilename $HOME " + escapeArgument(
                                         buildKDialogFileFilter(fileTypes)));

    return path;
  }

  QuollAssert(false, "No file dialog tool found. Install zenity or kdialog");
  return "";
}

Path FileDialog::getFilePathFromCreateDialog(
    const std::vector<FileTypeEntry> &fileTypes) {
  const String title = "Create file";

  if (isCommandAvailable("zenity")) {
    const auto path = readFirstLineOfCommandOutput(
        "zenity --file-selection --save --confirm-overwrite --title=" +
        escapeArgument(title) + buildZenityFileFilters(fileTypes));

    return path;
  }

  if (isCommandAvailable("kdialog")) {
    const auto path = readFirstLineOfCommandOutput(
        "kdialog --title " + escapeArgument(title) +
        " --getsavefilename $HOME " + escapeArgument(
                                         buildKDialogFileFilter(fileTypes)));

    return path;
  }

  QuollAssert(false, "No file dialog tool found. Install zenity or kdialog");
  return "";
}

} // namespace quoll::platform
