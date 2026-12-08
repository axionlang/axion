#!/usr/bin/env bash
# Run axrwl, the window manager written in Axion (axrwl.axi) on its Smithay core (core/).
#   examples/axrwl/run.sh                 on a TTY: the session itself (DRM, libinput, Ctrl+Alt+Fn);
#                                         inside a desktop: in a window (winit). Mod is Super
#                                         (AXRWL_MOD=alt: Alt)
#   AXRWL_HEADLESS=1 AXRWL_TEST=3 examples/axrwl/run.sh   headless test (see axrwl.axi)
# The core is built with Nix (core/flake.nix) into core/result — on every run, which takes a moment
# only when core/ changed.
set -euo pipefail
cd "$(dirname "$0")"
AXIONC="${AXIONC:-../../axionc/target/release/axionc}"
(cd core && nix build -o result) || { echo "axrwl: the core did not build" >&2; exit 1; }
LIB="$(cd core/result/lib && pwd)"
export LD_LIBRARY_PATH="$LIB${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
export LIBRARY_PATH="$LIB${LIBRARY_PATH:+:$LIBRARY_PATH}"
exec "$AXIONC" --release axrwl.axi "$@"
