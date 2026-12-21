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

        # Pinned to the exact version used in CI (.github/actions/setup-premake)
        premake = pkgs.stdenvNoCC.mkDerivation {
          pname = "premake5";
          version = "5.0.0-beta2";
          src = pkgs.fetchurl {
            url =
              "https://github.com/premake/premake-core/releases/download/v5.0.0-beta2/premake-5.0.0-beta2-linux.tar.gz";
            sha256 =
              "4186b8fd66b55df935280f55663c6e46fd568799d89b7ff6a3cfb20d58ff6224";
          };
          sourceRoot = ".";
          installPhase = ''
            runHook preInstall
            install -Dm755 premake5 $out/bin/premake5
            runHook postInstall
          '';
        };

        # Vulkan SDK layout (include/ + lib/) expected by premake scripts
        # and CMake's FindVulkan, built from individual nixpkgs components.
        vulkanSdk = pkgs.symlinkJoin {
          name = "vulkan-sdk";
          paths = [
            pkgs.vulkan-headers
            pkgs.vulkan-loader
            pkgs.vulkan-validation-layers
          ];
        };
        # Convenience wrapper so `quoll-make config=debug` works from
        # anywhere in the repo (premake generates Makefiles into workspace/)
        quoll-make = pkgs.writeShellScriptBin "quoll-make" ''
          exec make -C "$PRJ_ROOT/workspace" "$@"
        '';
      in {
        devShells.default = pkgs.mkShell {
          # fortify conflicts with unoptimized debug builds (-W#warnings)
          hardeningDisable = [ "fortify" ];
          packages = with pkgs; [
            quoll-make

            # Build tools (same versions of premake/cmake as CI)
            premake
            gcc
            clang
            gnumake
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

          # Overlay triplet needed for clang >= 21 (see custom-triplets/x64-linux)
          # and overlay ktx port patched for clang >= 21 (see overlay-ports/ktx).
          # Resolved at runtime relative to the repo so the store path is not GC'd.
          shellHook = ''
            export PRJ_ROOT="$PWD"
            export VCPKG_OVERLAY_TRIPLETS="$PWD/custom-triplets"
            export VCPKG_OVERLAY_PORTS="$PWD/overlay-ports"
            # msdf-atlas-gen vendor build requires VCPKG_ROOT (project.json)
            export VCPKG_ROOT="$PWD/vcpkg"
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
            echo "  premake5:   $(premake5 --version 2>/dev/null || echo premake)"
            echo ""
            echo "Getting started:"
            echo "  ./vcpkg/vcpkg install --triplet x64-linux   (if not done yet)"
            echo "  python3 project.py            # builds msdf-atlas-gen vendor dep"
            echo "  premake5 gmake2 && quoll-make config=debug -j\$(nproc)"
          '';
        };
      });
}
