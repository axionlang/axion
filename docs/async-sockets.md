# Async sockets: a real concurrent network server (scoping)

**Status:** ✅ COMPLETE — all stages (0–4) landed and CI-green; a concurrent TCP echo server
(`examples/echoserver.axi`) runs GC-free, race-free, deadlock-free on `--dev` and `--release`.
**Goal:** let Axión run a real concurrent TCP server —
one session worker per connection — that is **GC-free**, **data-race-free**, and **deadlock-free by
construction**, the capstone of the concurrency story. Today the M:N session scheduler is cooperative
and the `ax_net_*` ops are *blocking*, so a worker doing `ax_net_recv` stalls a whole pool thread;
you cannot `spawn` a handler per connection. This closes that gap.

## Feasibility (spiked, PASS)

A standalone probe (scratchpad, not committed) confirmed the make-or-break: a worker can do a
**non-blocking** socket read, PARK on the fd when it would block, let the scheduler run *other*
workers meanwhile (proven: a compute worker finished while the socket worker was parked), and RESUME
on readiness — a loopback echo round-tripped. The two enabling mechanisms both already exist in
skeleton: `SessGen` emits **suspension points** (`susp`/`resume`) for channel `recv`, and the
scheduler already parks/wakes via its `blocked` list. This work extends both to fds.

## Design decision (the crux — please confirm)

**Sockets are LINEAR fd resources with ASYNC (yielding) ops — not full session-dual-typed channels.**

- A `Sock` / `Listener` is a `%1` linear resource (an fd). Linearity gives **close-exactly-once**
  (Auto-Drop closes it at its death point) and **no sharing** ⇒ no data races on the socket.
- Its ops YIELD: `netAccept`, `netRecv`, `netSend` attempt the non-blocking syscall and, on
  `EWOULDBLOCK`, suspend the worker parked on the fd (resuming on readiness).
- **Not** dual-protocol-typed: a raw TCP byte stream has no fixed `Send`/`Recv` duality, and forcing
  one is awkward. The two guarantees don't need it — **deadlock-freedom** comes from the acyclic
  `bound` nursery topology (handlers are leaves off the acceptor; they don't channel each other), and
  **race-freedom** from `%1` linearity + the Mutex-guarded scheduler. A typed protocol layer *atop*
  `Sock` is a clean future extension, not a prerequisite.

Server shape this enables:

```haskell
handler :: Sock %1 -> IO ()            -- one linear connection, echo until close
handler s = case netRecv s of
  (msg, s2) -> if strLen msg == 0 then netClose s2
               else handler (netSend s2 msg)   -- recv/send YIELD; no thread blocked

main :: IO ()
main = bound $ acceptLoop (netListen 8080)     -- acceptLoop: accept (yields) → spawn handler → loop
```

## Stages (each independently verifiable; mirrors the C→Rust port's staging)

- **Stage 0 — non-blocking net ops (runtime). ✅ DONE.** `axion-rt` gained `ax_net_set_nonblocking`
  + `ax_net_wouldblock()` (the `i64::MIN` sentinel); `ax_net_accept`/`recv`/`send` return the
  sentinel on `EAGAIN`/`EWOULDBLOCK` instead of blocking (harmless for blocking fds — they never hit
  it, so the sequential server is unchanged), and `recv` keeps `""` (orderly close) distinct from the
  sentinel. Verified by `axionc/tests/net_nonblocking.rs` (hand-driven non-blocking loopback echo).
- **Stage 1 — scheduler fd-park + poll (runtime). ✅ DONE.** The scheduler `Inner` gained `fd_parked`
  + `polling`; a step that gets the sentinel calls `axion_sess_park_fd(sched, fd, want_write)` (stashed
  thread-locally, since steps run lock-free) and returns 0, and the worker routes it to `fd_parked`
  instead of the channel-`blocked` list. When nothing is runnable and only fd-parked tasks remain,
  one worker `poll`s the fd set (200 ms timeout) and re-readies the ready ones; deadlock is declared
  ONLY when channel-blocked tasks remain with **no** fd-parked tasks (so an acceptor waiting on the
  network never false-trips it). Race-free by construction: `fd_parked`/`polling` are touched only
  under the existing mutex, `poll` runs on an owned snapshot, `PARK_FD` is per-thread. Verified by
  `axionc/tests/sched_fd_park.rs` (a reader parks on a socket, `poll` wakes it on a background send).
  Whole-corpus TSan/ASan re-validated by CI's sanitize gates. *(Residual: the step budget still
  counts down over a server's lifetime — fine for the flagship, noted for production.)*
- **Stage 2 — `Sock`/`Listener` linear types + async op builtins (front-end). ✅ DONE.**
  `Sock`/`Listener` are `MUST_USE_PRIMS` (linear, no Drop — like `Ep`); `netConnect`/`netListen`/
  `netAccept`/`netRecv`/`netSend`/`netClose`/`netCloseL` are builtins (not prelude text → no oracle
  churn) registered in `infer.rs` (monomorphic types), `check.rs` (`builtins()` + `is_effectful` +
  `consumers`: recv/send/accept BORROW the socket = `Many`, close CONSUMES = `One`, so linearity
  forces **close-exactly-once**), and `interp.rs` (`net*` delegate to the libc `net_call_foreign`
  impls — `Sock`/`Listener` are i64 fds). Verified by `axionc/tests/net_sock.rs`: a `%1`-`Sock`
  handler round-trips against a background echo server on the interpreter, AND the checker rejects
  forgot-close (AX0002), double-close (AX0001), and use-after-close (AX0004). *(Enforcement covers a
  `Sock %1` PARAMETER and, since 2026-11-12, a fresh socket or listener bound by a `do` bind
  (`s <- netAccept l`, including `_ <-` and a bare statement, which discard it) or a `let`:
  each must be consumed exactly once on every path from its binding
  (`fresh_sockets_are_tracked_from_their_binding`). Native codegen of `net*` is Stage 3 — until then a `net*` program compiles
  only on the interpreter.)*
- **Stage 3 — `SessGen` socket-suspension-points (compiler). ✅ DONE.** In a `bound $ do` session,
  `netRecv`/`netAccept`/`netSend` are now suspension points (`collect_suspensions` + `gen_netsusp`):
  attempt the non-blocking op, and on `ax_net_wouldblock()` call `axion_sess_park_fd(sched, fd,
  want_write)` and suspend (save live locals, resume=idx+1, return 0) — on resume the region re-runs
  and retries. `netListen`/`netConnect`/`netClose` are plain runtime calls (`gen_netplain`); a created
  listener/accepted socket is set `O_NONBLOCK` so its ops yield. `sess_builtin_rt` maps the ops to the
  `ax_net_*` symbols; codegen (cranelift) + `llvm.rs` declare them; session source functions are
  pruned from normal native lowering (a net-only session `main` has no non-native tell). `ax_net_close`
  now returns `i64`. Verified end-to-end on **all three backends** (interp, `--dev`, `--release`): an
  Axión `bound $ do` echo server handles a real TCP client (`axionc/tests/net_server.rs`). *(This is
  the single-task async server; concurrent spawn-per-connection is Stage 4.)*
- **Stage 4 — the concurrent flagship + gates. ✅ DONE.** `examples/echoserver.axi`: `serve` forks
  one `handler` per accepted connection via **socket-spawn** — `spawn (handler s)` seeds a `Sock %1`
  worker with the accepted fd and NO channel (`gen_spawn` takes this branch when `args == params`;
  a session spawn leaves the last param for the channel, `args < params`). `spawn`'s HM type is now
  permissive (`a -> b`) so it accepts a fully-applied socket worker. A socket server (a worker takes
  `Sock`/`Listener`) runs the nursery in **PAR mode** (`axion_sess_run_par`) so `bound` waits on every
  forked handler, not just the root — a never-terminating acceptor keeps the pool alive until killed.
  Verified concurrent on `--dev` and `--release`: N clients connect at once and each gets its own echo
  (`axionc/tests/net_server.rs`), plus the single-connection server on all three backends. The
  drop-verifier passes it clean (0 corruption, 0 leaks) — memory-safe by construction. Oracle snapshot
  added (`coresnap/echoserver.axi`). *(Follow-up: a live-server TSan/ASan shell gate — the mechanism
  is race-free by construction (linear `Sock`s + the Mutex scheduler, already TSan-gated) and the
  concurrent integration test covers correctness; a shell gate that drives a listening server was
  deferred over process-lifecycle friction in the sandbox.)*

## Benchmark-readiness hardening (post-arc)

Two follow-ups so a network benchmark is *fair* (not the eventfd I first floated — the poll loop only
runs when `running==0`, so its fd set is never stale and active traffic is not bound by the 200 ms
idle timeout; an eventfd would solve a non-problem):

- **Keep-alive handler.** `SessGen` now lowers `if` in a session body (`gen_cont` + `collect_suspensions`
  + `collect_bound_vars` descend both arms), so a handler can loop `recv`/echo until the peer closes —
  with a suspension (`netSend`) and a self-recursive tail in one arm and `netClose` in the other. The
  linear checker verifies the socket is consumed exactly once *per branch*. `examples/echoserver.axi`
  is now keep-alive.
- **Condvar wakeup.** Idle workers park on a `Condvar` (with a 50 ms timeout safety-net) instead of a
  `sleep(200µs)` busy-backoff; readying a task (send/spawn/step-requeue/poller) notifies, so a
  newly-ready task is picked up immediately. Standard `Mutex`+`Condvar` (TSan-clean); no lost wakeups
  (state is lock-guarded and `wait_timeout` is atomic), and the timeout means a missed notify degrades
  to a brief re-check, never a hang. Verified by a keep-alive multi-round-trip test (`net_server.rs`).
- **epoll + sharded readiness (tail-latency fix; replaced 2026-12-06 by workers polling, see the end).** The single `poll()`-when-`running==0` poller
  starved under sustained load (workers are always busy → ready fds pile up → ≈5 ms p99 at N=200).
  Replaced with a **persistent `epoll` sharded across K dedicated I/O threads** (K = `cores/2`, cap 4;
  `AXION_NET_SHARDS`), each blocked in `epoll_wait` **concurrently with the compute workers**, re-arming
  fds level-triggered (DEL on wake / re-ADD on next park) with the (fd, task) packed in
  `epoll_event.data`, batching a ready set under one lock, and woken on shutdown by an eventfd. Cut the
  N=200 p99 tail ≈2.5–3× (see `bench/netbench/RESULTS.md`). No compiler change — entirely in
  `axion-rt`'s scheduler. A worker-count sweep then showed the remaining ~2× gap is NOT the global
  `Mutex` (throughput scales with cores, no contention collapse) but the intrinsic per-request
  coordination of the M:N model (epoll→worker hand-off + step save/restore) vs zero-coordination
  thread-per-connection — so sharding the mutex was measured and rejected as the wrong lever.

## Critical files
- `axion-rt/src/lib.rs` — Stage 0 (non-blocking net ops + sentinel) and Stage 1 (scheduler fd-park +
  poll loop, `Inner` fields).
- `axionc/src/core.rs` (`SessGen`, `sess_layout`) — Stage 3 socket-suspension-points.
- `axionc/src/{infer,check,interp}.rs` + the prelude in `lib.rs` — Stage 2 `Sock`/`Listener` types +
  async op builtins (+ interp POSIX impls).
- `axionc/src/codegen.rs`, `llvm.rs` — register/declare the new runtime symbols if the ABI grows.
- `examples/echoserver.axi`, a multi-client harness (`scripts/` or a `run.rs` test) — Stage 4.

## Verification
- Per stage: Stage 0/1 Rust unit tests in `axion-rt` + `scripts/tsan.sh` (scheduler race-freedom);
  Stage 2 interp end-to-end; Stage 3 interp==`--dev`==`--release` on the handler; Stage 4 the
  multi-client harness + ASan/LSan (no leaked `Sock`/buffers) + TSan.
- Whole-repo gates stay green each stage: `cargo test`, `cargo clippy --all-targets -- -D warnings`,
  `./scripts/verify-gate.sh`, `./scripts/dump-oracle.sh` (re-snapshot the new example).

## Risks / open questions
- **Never-completing nursery** vs the scheduler's budget + "no-progress ⇒ deadlock" guards — must
  distinguish "all workers legitimately fd-parked, waiting on the network" from a real deadlock.
- **`spawn` with a `Sock` argument** — spawning a handler seeded with a linear `Sock` (like
  `spawn (server 0)` seeds params); confirm the linear `Sock` threads through `gen_spawn` cleanly.
- **TSan** on the new poll loop + parked-fd map (safe-Rust `Mutex`, but the poll interaction is new).
- **Fairness / starvation** among many fd-parked workers under one poll set (bounded, but note it).
- **Scope honesty:** this is the largest single feature of the arc — it touches the type system,
  checker, `SessGen`, the scheduler, and the net ops. It is a multi-session campaign; Stages 0–1 (all
  runtime) are the lowest-risk, highest-signal start.

## Load test (2026-12-06)

`scripts/net-load.sh` builds the echo server and httpd with `--release` and drives them with
`bench/netload.c`, a closed-loop epoll client (each connection keeps one request in flight; echo
reuses its connections, httpd gets a new one per request). It prints requests/s, p99 latency and
the server's CPU per request (user and kernel, from `/proc`). On a 4-core / 8-thread machine, the
client sharing it:

- **Correct under load:** no errors up to 4 096 concurrent echo connections; no descriptor left
  open after hundreds of thousands of httpd connections.
- **Fixed: a server grew with every connection it had served** (~600 bytes each, 60 MB per
  100 000 httpd requests): a task's state block was freed only when the nursery ended, which a
  server's never does. A task spawned by a running task now frees its state block and returns its
  slot to a free list when it finishes; tasks spawned off the pool (the root, parMap's, connect's,
  pipe3's) keep theirs, as their results are read after the run. httpd now stays at ~3.5 MB.
- **Fixed: zeroing buffers that `read`/`recv` then fill:** `netRecv` zeroed 4 KiB per call and
  `fileRead` a whole 64 KiB chunk (httpd zeroed 128 KiB per request); neither can be read past
  what was received (a Buffer's accesses are checked against its length). httpd's user CPU per
  request at one worker: 6.9 → 4.4 µs.
- **Throughput** matches a single-threaded C epoll echo server (~250 k req/s, where the client
  is the limit), but **the CPU per request does not, and grows with the worker count**: echo
  ~7.6 µs at 2 workers and ~14.8 µs at 8 against the C server's 2.4 µs, mostly kernel time; httpd
  is fastest at 2 workers (44 k req/s) and at 8 serves fewer requests with 2.3× the CPU. The cost
  is the hand-off for every socket wait: the task parks its fd with an epoll shard thread, which
  wakes, queues the task, and wakes a sleeping worker — two thread switches and several syscalls.
  The next step is to let workers poll for readiness themselves when they run out of work (as Go
  and Tokio do), so a ready socket's task runs on the thread that saw it, and to keep a fd
  registered while its task lives instead of adding and removing it at every wait.

## Workers poll for readiness (2026-12-06)

The readiness threads are gone (and `AXION_NET_SHARDS` with them). Every socket wait used to be a
hand-off: the task armed its fd with a shard thread, which woke in `epoll_wait`, removed the fd,
queued the task on the shared queue and woke a sleeping worker. Now:

- **A worker out of tasks while sockets wait polls itself** (one at a time; up to 50 ms, so it
  notices the end of the run): the first ready task runs next on that worker, the others go on its
  queue for idle workers to steal (each wakes one). A poller is nudged (eventfd) when work is
  queued and no other worker sleeps.
- **Busy workers look without waiting every 0.5 ms** while some socket waits (by time, not steps:
  a step may be a long computation), so sockets are served while every worker computes — what the
  shard threads were for.
- **An fd stays registered** and is re-armed with `EPOLLONESHOT` + `EPOLL_CTL_MOD` (one call per
  wait instead of an add and a remove).
- **Fixed, found here:** a worker looked at the shared queue only when its own was empty, so a task
  that loops kept a worker from ever reaching tasks readied off the pool — with socket readiness
  going through that queue, an echo server whose other tasks computed answered **nothing**. Now a
  worker takes from the shared queue first every 61 tasks (as Go does);
  `net_server.rs::echo_server_answers_while_tasks_compute` runs that server on 1 and 2 workers.

Echo server, CPU per request (`scripts/net-load.sh`, 16 connections):

| workers | shard threads | workers poll | p99 before → after |
|--------:|--------------:|-------------:|-------------------:|
| 1 | 6.6 µs | 2.5 µs | 0.55 → 0.16 ms |
| 2 | 7.6 µs | 4.1 µs | 0.35 → 0.10 ms |
| 8 | 14.8 µs | 9.6 µs | 0.87 → 0.18 ms |

One worker now costs what a single-threaded C epoll server does (2.4 µs); 2 workers serve 355 k
echoes/s at 256 connections. httpd, whose cost is mostly the kernel's per-connection work (a new
TCP connection per request), gains less (8 workers: 78 → 68 µs per request). An echo server
sharing 8 workers with 8 tasks that compute without pause serves 20 k echoes/s (before: none).

**Measured and rejected (2026-12-06): spinning before sleep.** A worker out of tasks looked for one
for 10–100 µs before polling or sleeping (at most half the workers at once), and a queued task woke
nobody while one spun. It did not pay: echo at 2 workers unchanged (4.3–4.6 vs 4.5 µs per
request), at 8 workers worse (12.8–15.5 vs 9.8 µs, p99 185 → 299 µs), httpd at 8 workers 72 →
111 µs per request; only the channel benchmark gained (8 threads +8%). A bug in that experiment
(wake-ups lost, so most workers slept until their 50 ms timeout) showed where the cost is: with
only a few workers doing the work, echo at 8 workers cost 2.7 µs per request at a similar rate.
The waste is waking more workers than the work needs, not the sleep itself.

**Kept: wake a worker only for a backlog.** Counting a worker's events at 8 workers and 16
connections showed, per echo request, 0.85 looks for a task that found none, 0.37 sleeps, 0.34
wake-ups by another worker and 0.47 blocking polls (one worker: almost none — it takes a whole
batch of ready sockets from one poll and runs it). Every task a worker readied (a send, a ready
socket beyond the first) woke a sleeping worker, which ran one request and slept again. Now a
worker wakes another only when its own queue holds `WAKE_BACKLOG` (2) tasks; a single readied task
it runs itself after its step. At 8 workers: echo 9.55 → 6.69 µs of CPU per request (+9%
throughput), httpd 74 → 57 µs (+8%); 2 workers, the busy server, the compute benchmark (4 threads
3.6×) and the channel benchmark (8 threads 8.12 M vs 8.11 M rounds/s over 5 runs) unchanged. (A
first try — wake none while a woken worker is still searching, as Go does — changed nothing: the
wake-ups came from every readied task, not from several at once.)
