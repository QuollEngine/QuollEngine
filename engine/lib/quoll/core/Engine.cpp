#include "quoll/core/Base.h"
#include "quoll/logger/StreamTransport.h"
#include "Engine.h"

namespace quoll {

// NOLINTNEXTLINE(cppcoreguidelines-avoid-non-const-global-variables)
Engine Engine::engine;

Engine::Engine() { resetLoggers(); }

void Engine::setEnginePath(const Path &path) {
  engine.mEnginePath = path;
  engine.mAssetsPath = engine.mEnginePath / "assets";
}

void Engine::setExecutablePath(const Path &path) {
  engine.mExecutablePath = path;
}

const Path Engine::getExecutablePath() { return engine.mExecutablePath; }

const Path Engine::getShadersPath() { return engine.mAssetsPath / "shaders"; }

const Path Engine::getFontsPath() { return engine.mAssetsPath / "fonts"; }

const Path Engine::getEnginePath() { return engine.mEnginePath; }

Logger &Engine::getLogger() { return engine.mSystemLogger; }

Logger &Engine::getUserLogger() { return engine.mUserLogger; }

void Engine::resetLoggers() {
  engine.mSystemLogger.setTransport(createStreamTransport(std::cout));
  engine.mUserLogger.setTransport(createStreamTransport(std::cout));
}

} // namespace quoll
