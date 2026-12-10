{
  description = "axrwl-core — the Wayland/Smithay half of axrwl (the window manager written in Axion)";

  # as axionc/flake.nix: Rust 1.99 (the locked Smithay needs >= 1.88)
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
      # linked (xkbcommon; and for the session on a TTY libseat, libudev, libdrm, libgbm,
      # libinput) or dlopen'd at run time (wayland, EGL/GL through libglvnd, X11 for winit's
      # fallback): on the library path of whatever loads libaxrwl_core.so
      libs = pkgs: with pkgs; [
        wayland
        libxkbcommon
        libglvnd
        libx11
        libxcursor
        libxrandr
        libxi
        libxcb
        seatd
        udev
        libdrm
        libgbm
        libinput
        # rwl's bar: text through fcft (fonts found by fontconfig), drawn with pixman
        fcft
        pixman
        fontconfig
        # rwl's screen locker: the password checked through PAM (libpam has no .pc file)
        pam
      ];
      ldPath = pkgs: pkgs.lib.makeLibraryPath (libs pkgs);
    in {
      # `nix build` (from examples/axrwl/core) → result/lib/libaxrwl_core.so
      packages = forAllSystems (pkgs: rec {
        axrwl-core = pkgs.rustPlatform.buildRustPackage {
          pname = "axrwl-core";
          version = "0.1.0";
          src = ./.;
          cargoLock.lockFile = ./Cargo.lock;
          cargoLock.outputHashes = { "smithay-0.7.0" = "sha256-B6TM5KGVdZCNeYBNRskzHJKFUYaCD3cKpfV91paFmk0="; };
          buildInputs = libs pkgs;
          # the dlopen'd libraries (winit loads libwayland-client, EGL/GL, X11 at run time), found
          # without a wrapper (a library cannot be wrapped): added to the runpath AFTER the fixup
          # phase, whose shrink-rpath drops every directory no DT_NEEDED entry uses
          nativeBuildInputs = [ pkgs.pkg-config pkgs.patchelf ];
          postFixup = ''
            patchelf --add-rpath "${ldPath pkgs}" $out/lib/libaxrwl_core.so
          '';
          doCheck = false;
          # the X server the core starts for X11 programs (rwl's XWayland), found there rather
          # than on PATH
          AXRWL_XWAYLAND = "${pkgs.xwayland}/bin/Xwayland";
        };
        default = axrwl-core;
      });

      # `nix develop` (from examples/axrwl/core) → cargo build --release, and LD_LIBRARY_PATH for
      # running examples/axrwl/axrwl.axi against the build
      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          name = "axrwl-core";
          packages = [ pkgs.cargo pkgs.rustc pkgs.pkg-config ] ++ libs pkgs;
          AXRWL_XWAYLAND = "${pkgs.xwayland}/bin/Xwayland";
          shellHook = ''
            export LD_LIBRARY_PATH="${ldPath pkgs}:''${LD_LIBRARY_PATH:-}"
          '';
        };
      });
    };
}
