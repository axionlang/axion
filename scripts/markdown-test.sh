#!/usr/bin/env bash
# Behavioral test for the Markdown → HTML converter (examples/markdown.axi). Every case in
# examples/markdown/cases/*.md must convert to exactly its stored .html — cmark's output, the
# CommonMark reference implementation — on every available backend (interp always; cranelift;
# llvm if clang is present), so interp == dev == release stays true. One case is also fed on
# stdin (the converter's other input path).
#
#   ./scripts/markdown-test.sh            # check against the stored .html files
#   ./scripts/markdown-test.sh --regen    # rewrite the .html files with cmark (needs nix)
#   ./scripts/markdown-test.sh --cmark    # also compare README.md, CONTRIBUTING.md and docs/*.md
#                                         # with a live cmark (needs nix; not in CI: docs change)
set -uo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib/toolchain.sh"   # cargo on PATH (nix) if missing
cd "$(dirname "$0")/.."

AXIONC="${AXIONC:-axionc/target/debug/axionc}"
. "$(dirname "${BASH_SOURCE[0]}")/lib/fresh-axionc.sh"
MD="examples/markdown.axi"
CASES="examples/markdown/cases"
CMARK=(nix shell github:NixOS/nixpkgs/b6018f87da91d19d0ab4cf979885689b469cdd41#cmark --command cmark)
if [ ! -x "$AXIONC" ]; then
  echo "building axionc…"
  (cd axionc && cargo build -q) || { echo "build failed"; exit 2; }
fi

if [ "${1:-}" = "--regen" ]; then
  for f in "$CASES"/*.md; do "${CMARK[@]}" "$f" >"${f%.md}.html" || exit 2; done
  echo "regenerated $(ls "$CASES"/*.md | wc -l) expected outputs with cmark"
  exit 0
fi

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

backends=(interp cranelift)
command -v clang >/dev/null 2>&1 && backends+=(llvm)
if command -v clang >/dev/null 2>&1; then
  "$AXIONC" --release "$MD" -o "$WORK/axmd" >/dev/null 2>&1 || { echo "FAIL: --release build"; exit 1; }
fi

run() { # backend file → converts one file ("-" = stdin)
  local be="$1" f="$2"
  local arg=()
  [ "$f" != "-" ] && arg=("$f")
  case "$be" in
    interp) "$AXIONC" "$MD" -- "${arg[@]}" ;;
    cranelift) "$AXIONC" --backend cranelift "$MD" -- "${arg[@]}" ;;
    llvm) "$WORK/axmd" "${arg[@]}" ;;
  esac
}

fail=0; n=0
for be in "${backends[@]}"; do
  for f in "$CASES"/*.md; do
    n=$((n + 1))
    if ! run "$be" "$f" >"$WORK/got" 2>&1 || ! cmp -s "$WORK/got" "${f%.md}.html"; then
      echo "✗ $be: $(basename "$f")"
      diff "${f%.md}.html" "$WORK/got" | head -8
      fail=1
    fi
  done
  n=$((n + 1))
  if ! run "$be" - <"$CASES/mixed.md" | cmp -s - "$CASES/mixed.html"; then
    echo "✗ $be: mixed.md on stdin"; fail=1
  fi
done

if [ "${1:-}" = "--cmark" ]; then
  for f in README.md CONTRIBUTING.md docs/*.md; do
    n=$((n + 1))
    "${CMARK[@]}" "$f" >"$WORK/exp"
    if ! run "${backends[-1]}" "$f" | cmp -s - "$WORK/exp"; then
      echo "✗ $f differs from cmark"; fail=1
    fi
  done
fi

if [ "$fail" -eq 0 ]; then
  echo "OK: $n conversions match cmark (backends: ${backends[*]})"
else
  echo "FAILURE: the converter's output differs from cmark"
fi
exit $fail
