{
  description = "Quoll Engine development environment (Linux)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-25.11";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs { inherit system; };

        # Vulkan SDK layout (include/ + lib/) expected by the build,
        # assembled from individual nixpkgs components.
        vulkanSdk = pkgs.symlinkJoin {
          name = "vulkan-sdk";
          paths = [
            pkgs.vulkan-headers
            pkgs.vulkan-loader
            pkgs.vulkan-validation-layers
          ];
        };

        # Convenience wrappers so the whole project can be built
        # with cmake alone (vcpkg manifest mode is driven by CMake)
        quoll-configure = pkgs.writeShellScriptBin "quoll-configure" ''
          buildDir="''${1:-build}"
          exec cmake -S "$PRJ_ROOT" -B "$buildDir" \
            -DCMAKE_TOOLCHAIN_FILE="$VCPKG_ROOT/scripts/buildsystems/vcpkg.cmake" \
            -DVCPKG_OVERLAY_PORTS="$PRJ_ROOT/overlay-ports" \
            -DVCPKG_OVERLAY_TRIPLETS="$PRJ_ROOT/custom-triplets" \
            -DCMAKE_BUILD_TYPE="''${QUOLL_CONFIG:-Debug}"
        '';

        quoll-build = pkgs.writeShellScriptBin "quoll-build" ''
          buildDir="''${1:-build}"
          exec cmake --build "$buildDir" --parallel "$(nproc)"
        '';
      in {
        devShells.default = pkgs.mkShell {
          # fortify conflicts with unoptimized debug builds (-W#warnings)
          hardeningDisable = [ "fortify" ];

          packages = with pkgs; [
            # Build tools
            quoll-configure
            quoll-build
            gcc
            clang
            cmake
            ninja
            pkg-config
            python3

            # vcpkg needs these to bootstrap and build packages
            git
            curl
            unzip
            zip
            which
            file

            # Optional: nuget binary cache for vcpkg (used by CI as well)
            mono

            # Vulkan
            vulkanSdk
            vulkan-tools
            shaderc # provides glslc used by the editor build

            # X11 (GLFW builds with both X11 and Wayland support)
            xorg.libX11
            xorg.libXrandr
            xorg.libXi
            xorg.libXinerama
            xorg.libXcursor
            xorg.libxcb
            libGL
            libGLU

            # Wayland
            wayland
            wayland-protocols
            wayland-scanner # required by GLFW to generate protocol code
            libxkbcommon
            libdecor # optional client-side decorations, dlopen'ed by GLFW

            # Used by the editor for file dialogs and opening files
            zenity
            xdg-utils
          ];

          VULKAN_SDK = "${vulkanSdk}";
          VK_LAYER_PATH = "${pkgs.vulkan-validation-layers}/share/vulkan/explicit_layer.d";

          shellHook = ''
            export PRJ_ROOT="$PWD"

            # vcpkg root (cloned repository inside the project)
            export VCPKG_ROOT="$PRJ_ROOT/vcpkg"

            # Overlay triplet needed for clang >= 21 (see custom-triplets/x64-linux)
            # and overlay ports patched for clang >= 21 (see overlay-ports)
            export VCPKG_OVERLAY_TRIPLETS="$PRJ_ROOT/custom-triplets"
            export VCPKG_OVERLAY_PORTS="$PRJ_ROOT/overlay-ports"

            # Allow runtime dlopen of libvulkan (volk), libdecor (GLFW/Wayland
            # decorations), and Wayland libraries
            export LD_LIBRARY_PATH="${
              pkgs.lib.makeLibraryPath [
                pkgs.vulkan-loader
                pkgs.libdecor
                pkgs.wayland
                pkgs.libxkbcommon
                pkgs.libGL
              ]
            }''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"

            echo "Quoll Engine dev environment"
            echo "  VULKAN_SDK: $VULKAN_SDK"
            echo "  glslc:      $(command -v glslc)"
            echo ""
            echo "Getting started:"
            echo "  git clone https://github.com/microsoft/vcpkg vcpkg && ./vcpkg/bootstrap-vcpkg.sh -disableMetrics"
            echo "  quoll-configure   # configures with vcpkg toolchain (builds vcpkg deps)"
            echo "  quoll-build       # builds everything"
            echo "  ./build/bin/Debug/QuollEditor"
          '';
        };
      });
}
