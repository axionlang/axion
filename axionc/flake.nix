{
  description = "axionc — the Axion compiler (Rust)";

  # The locked dependencies need rustc >= 1.88 (nixos-25.05 had 1.86); 26.11 has 1.99.
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin" ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in {
      # `nix build` (from axionc/) → result/bin/axionc and result/bin/axion-lsp.
      packages = forAllSystems (pkgs: rec {
        axionc = pkgs.rustPlatform.buildRustPackage {
          pname = "axionc";
          version = "0.0.0";
          # axionc and ../axion-rt (the native runtime, built by axionc's build.rs) only, so a
          # change elsewhere in the repository does not rebuild the compiler.
          src = pkgs.lib.fileset.toSource {
            root = ../.;
            fileset = pkgs.lib.fileset.unions [ ../axionc ../axion-rt ];
          };
          sourceRoot = "source/axionc";
          cargoLock.lockFile = ./Cargo.lock;
          nativeBuildInputs = [ pkgs.makeWrapper ];
          # The test suite runs every fixture on three backends with ASan; run it with
          # `cargo nextest run` in the dev shell instead.
          doCheck = false;
          # `--release` compiles the generated LLVM IR with clang.
          # lib/libaxionc.so is the cdylib built for the wasm playground; nothing uses it here.
          postInstall = ''
            rm -rf $out/lib
            wrapProgram $out/bin/axionc --prefix PATH : ${pkgs.lib.makeBinPath [ pkgs.clang ]}
          '';
        };
        default = axionc;
      });

      # `nix develop` (from axionc/) → cargo build / cargo nextest run / scripts/gate.sh.
      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          name = "axionc";
          packages = [
            pkgs.cargo
            pkgs.rustc
            pkgs.clippy
            pkgs.rustfmt
            pkgs.cargo-nextest
            pkgs.rust-analyzer
            pkgs.clang # axionc --release
            pkgs.python3 # scripts/fuzz.py
          ];
          RUST_SRC_PATH = "${pkgs.rustPlatform.rustLibSrc}";
        };
      });
    };
}
