# Quoll Engine

![MIT License](https://img.shields.io/badge/license-MIT-blue.svg?style=flat) ![C++](https://img.shields.io/badge/language-C++-orange.svg?style=flat) ![Clang Format](https://img.shields.io/badge/formatter-Clang--Format-red.svg?style=flat)

Quoll is an open source game engine that is built with simplicity and ease of use in mind.

## Features

- Built-in editor
- Lua scripting

## Documentation

You can find the documentation in https://quollengine.com. The documentation source code can be found at https://github.com/Quoll/Docs.

## Linux

Linux is supported with both **Wayland** and **X11**. The window system is
selected at runtime by GLFW (Wayland is preferred when available).

The easiest way to set up a development environment is with
[Nix](https://nixos.org/download):

```sh
nix develop
```

The shell provides the compiler, CMake, Python, the Vulkan SDK
(headers, loader, validation layers, `glslc`), and all X11/Wayland
libraries. The whole project is built with CMake, which drives
[vcpkg](https://vcpkg.io) in manifest mode automatically:

```sh
git clone https://github.com/microsoft/vcpkg vcpkg
./vcpkg/bootstrap-vcpkg.sh -disableMetrics

quoll-configure   # configures the build (installs vcpkg dependencies)
quoll-build       # builds everything

./build/bin/Debug/QuollEditor
```

Or with plain CMake:

```sh
cmake -S . -B build \
  -DCMAKE_TOOLCHAIN_FILE=vcpkg/scripts/buildsystems/vcpkg.cmake \
  -DVCPKG_OVERLAY_PORTS=overlay-ports \
  -DVCPKG_OVERLAY_TRIPLETS=custom-triplets
cmake --build build --parallel

ctest --test-dir build -C Debug --output-on-failure   # run tests
```

Configurations: `Debug`, `Release`, `Profile` (with Tracy profiler), and
`Test` (with coverage instrumentation on clang). The resulting binaries
run on both Wayland and X11 sessions.

## License

Licensed under [MIT](./LICENSE).
