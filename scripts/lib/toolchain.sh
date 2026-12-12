# Sourced by the scripts that build or test with cargo: puts cargo, rustc, clippy and rustfmt on PATH
# when cargo is not there already, from the flake's locked nixpkgs (the same nixpkgs `nix build`
# uses for examples/axrwl/core), so a gate does not fail for want of a toolchain in the shell.
# Without nix, or with cargo already on PATH, it does nothing.
if ! command -v cargo >/dev/null 2>&1 && command -v nix >/dev/null 2>&1; then
  _axion_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
  for _axion_d in $(nix build --no-link --print-out-paths --inputs-from "$_axion_root" \
                      nixpkgs#cargo nixpkgs#rustc nixpkgs#clippy nixpkgs#rustfmt 2>/dev/null); do
    [ -d "$_axion_d/bin" ] && PATH="$_axion_d/bin:$PATH"
  done
  export PATH
  unset _axion_root _axion_d
  command -v cargo >/dev/null 2>&1 || echo "warning: no cargo on PATH and nix could not provide one" >&2
fi
