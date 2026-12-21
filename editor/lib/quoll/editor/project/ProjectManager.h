#pragma once

#include "quoll/editor/project/Project.h"

namespace quoll::editor {

class ProjectManager {
public:
  bool createProjectInPath();

  bool openProjectInPath();

  /**
   * @brief Open project from a project file path
   *
   * @param projectFilePath Path to the .quoll project file
   * @return Whether the project was opened successfully
   */
  bool openProject(const Path &projectFilePath);

  inline Project getProject() const { return mProject; }

private:
  Project mProject;
};

} // namespace quoll::editor
