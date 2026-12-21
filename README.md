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

The shell provides the compiler, premake, CMake, Python, the Vulkan SDK
(headers, loader, validation layers, `glslc`), and all X11/Wayland
libraries. Then build as usual:

```sh
git clone https://github.com/microsoft/vcpkg
./vcpkg/bootstrap-vcpkg.sh -disableMetrics
./vcpkg/vcpkg install --triplet x64-linux
python3 project.py

premake5 gmake2
make config=debug -j$(nproc)
```

The resulting binaries run on both Wayland and X11 sessions.

## License

Licensed under [MIT](./LICENSE).
