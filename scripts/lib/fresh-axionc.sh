# Sourced after a script sets AXIONC: refuse a compiler binary older than the compiler's sources.
# `cargo build --release` never updates the debug binary (nor the other way round), so a script
# defaulting to one quietly tested a compiler weeks old — and "passed". AXION_ALLOW_STALE=1 runs it
# anyway (an old compiler kept on purpose, e.g. to bisect with).
if [ -z "${AXION_ALLOW_STALE:-}" ] && [ -x "$AXIONC" ]; then
  _ax_root=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)
  _ax_newer=$(find "$_ax_root/axionc/src" "$_ax_root/axionc/build.rs" "$_ax_root/axionc/Cargo.toml" \
    -type f -newer "$AXIONC" -print -quit 2>/dev/null)
  if [ -n "$_ax_newer" ]; then
    echo "$AXIONC is older than ${_ax_newer#"$_ax_root"/}: rebuild it (cargo build in axionc/), or set AXION_ALLOW_STALE=1" >&2
    exit 2
  fi
  unset _ax_root _ax_newer
fi
