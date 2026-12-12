#!/usr/bin/env bash
# Load test of the socket servers (docs/async-sockets.md): builds examples/echoserver.axi and
# examples/httpd.axi with --release and drives them with bench/netload.c, a closed-loop epoll client
# (each connection keeps one request in flight). For each server and worker count it prints the
# requests per second, the 99th-percentile latency, and the server's CPU per request split into
# user and kernel time (read from /proc, so Linux only), then the server's memory after the run
# (a server must not grow with the connections it has served).
#
#   AXION_CLANG=clang ./scripts/net-load.sh [SECONDS]
#
# The client and the server share the machine, so requests per second are those of the pair; CPU
# per request is the server's own and is the number to compare.
set -uo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib/toolchain.sh"   # cargo on PATH (nix) if missing
cd "$(dirname "$0")/.."
export LC_ALL=C
SECS="${1:-3}"
AXIONC="${AXIONC:-axionc/target/release/axionc}"
CLANG="${AXION_CLANG:-clang}"
[ "$(uname -s)" = Linux ] || { echo "SKIP: reads /proc (Linux only)"; exit 0; }
command -v "$CLANG" >/dev/null || { echo "SKIP: clang not found"; exit 0; }
[ -x "$AXIONC" ] || (cd axionc && cargo build -q --release) || { echo "build failed"; exit 2; }
W="$(mktemp -d)"
trap 'kill "${srv:-}" 2>/dev/null; rm -rf "$W"' EXIT
"$CLANG" -O2 -pthread bench/netload.c -o "$W/netload" || { echo "FAIL: netload build"; exit 1; }
"$AXIONC" -o "$W/echo" --release examples/echoserver.axi >/dev/null || exit 1
"$AXIONC" -o "$W/httpd" --release examples/httpd.axi >/dev/null || exit 1
mkdir -p "$W/site" && printf '<h1>hello</h1>\n' > "$W/site/index.html"
TCK=$(getconf CLK_TCK)

# run NAME MODE PORT CONNS THREADS — the server is already running as $srv
run() {
  local u1 s1 u2 s2 out req
  read -r u1 s1 < <(awk '{print $14, $15}' "/proc/$srv/stat")
  out=$("$W/netload" "$2" 127.0.0.1 "$3" "$4" 2 "$SECS")
  read -r u2 s2 < <(awk '{print $14, $15}' "/proc/$srv/stat")
  req=$(sed 's/.*requests=\([0-9]*\).*/\1/' <<<"$out")
  [ "${req:-0}" -gt 0 ] || { echo "  $1: no requests ($out)"; return; }
  printf '  %-6s workers=%-2s conns=%-4s rps=%-7s p99=%6s us  cpu/req user=%5s ns kernel=%5s ns  errors=%s\n' \
    "$1" "$5" "$4" "$(sed 's/.*rps=\([0-9]*\).*/\1/' <<<"$out")" "$(sed 's/.*p99_us=\([0-9]*\).*/\1/' <<<"$out")" \
    $(( (u2 - u1) * 1000000000 / TCK / req )) $(( (s2 - s1) * 1000000000 / TCK / req )) \
    "$(sed 's/.*errors=\([0-9]*\).*/\1/' <<<"$out")"
}

port=18600
for t in 1 2 4 8; do
  port=$((port + 1))
  AXION_SESS_THREADS=$t "$W/echo" >/dev/null 2>&1 & srv=$!   # echoserver listens on 8080
  sleep 0.4
  for c in 16 256; do run echo echo 8080 "$c" "$t"; done
  kill "$srv"; wait "$srv" 2>/dev/null
  AXION_SESS_THREADS=$t AXHTTPD_ROOT="$W/site" AXHTTPD_PORT=$port "$W/httpd" >/dev/null 2>&1 & srv=$!
  sleep 0.4
  run httpd http "$port" 16 "$t"
  echo "         httpd memory after the run: $(awk '/VmRSS/{print $2}' "/proc/$srv/status") kB"
  kill "$srv"; wait "$srv" 2>/dev/null
done
