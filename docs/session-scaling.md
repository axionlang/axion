# Session M:N scaling — when does the global mutex matter?

Objective data for the **work-stealing decision** (Layer 2b-3). The M:N session
scheduler (§11) runs tasks on a thread pool and guards all shared state (channel
buffers + the ready/blocked queues) with **one global mutex**, held for each
channel op. Work-stealing (lock-free deques instead of the mutex) is the standard
next optimization — but it only pays off once a workload can *saturate* that lock.
This note measures whether one can.

Reproduce: `AXION_CLANG=<clang> ./scripts/session-scaling.sh` (8-core box below).

## 1. Compute-bound scales (the thread pool works)

`bench/sess_compute.axi` — four workers each computing `fib 34`, one channel
exchange each. Wall time vs `AXION_SESS_THREADS`:

| threads | wall | speedup |
|--------:|-----:|--------:|
| 1 | 0.062s | 1.0× |
| 2 | 0.031s | 2.0× |
| 4 | 0.017s | 3.6× |
| 8 | 0.026s | (only 4 workers — no more parallelism) |

Near-linear up to the worker count. The scheduler is not in the way when tasks do
real work between channel ops.

## 2. The global-mutex ceiling (`bench/sess_mutex.c`)

N threads hammering the scheduler's critical section (lock; tiny queue push+pop;
unlock) — a channel op with zero compute between ops:

| threads | contended rate | ns/op |
|--------:|---------------:|------:|
| 1 | 62.8 M ops/s | 15.9 |
| 2 | 13.6 M ops/s | 73.4 |
| 4 | 14.0 M ops/s | 71.3 |
| 8 | 9.8 M ops/s | 101.6 |

Two things: the lock tops out around **10–14 M channel-ops/s** under contention,
and going 1→2 threads is a **~4× slowdown** — for a purely channel-bound workload
the current M:N scheduler would be *slower* than single-threaded.

## Conclusion: work-stealing is premature (no workload can reach the ceiling)

To be capped by the mutex a program must **sustain** channel-op rates near
10 M ops/s. No expressible Axion session can, for two structural reasons:

1. **No recursion in session bodies** (server loops are out of the native subset),
   so a task does a *fixed, small* number of channel ops — there is no long-running
   channel loop.
2. **The generator's resume-region duplication was O(N²)** in the suspension count
   (fixed 2026-12-06, see "Update" below).
   A fan-in of N workers needs N `recv`s in `main`, and each resume region
   re-emits the continuation from its suspension onward. Measured IR blow-up:

   | workers (N) | LLVM IR lines |
   |------------:|--------------:|
   | 20 | 52,962 |
   | 40 | 367,832 |
   | 60 | 1,185,502 (compile times out) |

   So a channel-heavy fan-in is capped at N ≈ 20–30 → a few hundred channel ops →
   **microseconds**, six orders of magnitude below the ceiling.

**Decision:** defer work-stealing. It optimizes a bottleneck nothing can hit yet —
the same "build for a real workload" pattern as M:N before the subset was widened,
and as io_uring (no async I/O exists). The real prerequisites, in order, are:

1. **Recursion in session bodies** (`worker d = do { … ; worker d' }`) — lets a
   task loop over channel ops, i.e. a server / pipeline stage. This is what makes
   a *sustained* channel-op rate expressible at all.
2. **Fix the O(N²) resume-region duplication** (share suspension continuations
   instead of re-emitting them) — lets fan-in/fan-out scale.

Only with (1)+(2) can a benchmark actually push the scheduler to the mutex
ceiling; then the numbers above say exactly how much work-stealing would buy
(roughly: turn the 1→2-thread *slowdown* into a speedup, and lift the ~10 M ops/s
cap). Until then the single global mutex is correct, ThreadSanitizer-clean
(`scripts/tsan.sh`), and not on any expressible critical path.

## Update (2026-12-06): the step functions are linear in the suspension count

Prerequisite 2 is done. A resume region now holds only the code from its suspension to the next
one: reaching another suspension saves the locals bound since the region began and calls the
task's step function, which dispatches to that suspension's region (`SessGen::jump` in core.rs; a
loop still goes back through the scheduler). A region loads only the locals it reads. The same
fan-in (fib 20 per worker):

| workers (N) | LLVM IR lines before | after | `--release` build |
|------------:|---------------------:|------:|------------------:|
| 20 | 52,962 | 1,427 | 0.28 s |
| 40 | 367,832 | 2,527 | 0.34 s |
| 160 | — | 9,127 | 0.68 s |
| 320 | — | 17,927 | 1.45 s |

`tests/run.rs::session_step_code_is_linear_in_suspensions` bounds the IR of the 64-worker
fixture `session_run_fanin64.axi`. Found along the way: a task binding a name still in scope
(`(x, w4) <- recv …` after `(x, v4) <- …`) never compiled natively; step functions are now
alpha-renamed like every other function (`session_run_shadow.axi`).

## Measured (2026-12-06): a channel-bound workload, and what it says about work-stealing

With fan-in fixed, a sustained channel workload can be written: `bench/sess_channels.axi`, 64
client/server pairs, each client driving 20 000 request/response rounds with its own server (a
recursive `Select`/`Offer` protocol; select + send + recv per round, no compute between). Writing
it needed one checker fix: a tail call holding two endpoints (the server, and the one back to
`main`) was compared against the wrong parameter (AX0300); each endpoint argument is now checked
at its own position (`session_run_twoep_loop.axi`, `session_twoep_mismatch.axi`).

**Two scheduler costs, fixed first** (axion-rt `axion_sess_send` / `sess_worker`):

1. Every `send` readied *every* blocked task: the runtime did not know which endpoint a task
   waited on, so each message re-ran every parked task, which found nothing and parked again.
   Now `axion_sess_pending` notes the endpoint a step finds empty, a blocked task is recorded as
   that endpoint's waiter, and a send readies only it (an unknown wait keeps the old path).
2. Every readied task woke every idle worker (`notify_all`), a `futex` syscall per message even
   with no worker asleep. Now a worker is woken only when one is idle, one per readied task.

| threads | rounds/s before | after |
|--------:|----------------:|------:|
| 1 | 938 k | 3.64 M |
| 2 | 660 k | 766 k |
| 4 | 451 k | 570 k |
| 8 | 363 k | 411 k |

**Conclusion: work-stealing is now justified.** One thread is 4× faster than before, but a
channel-bound program still gets *slower* with every thread added — 64 independent pairs on 8
threads run at 11% of the 1-thread rate. The scheduler takes its single lock for every channel
op, and a client and its server, readied through one global queue, keep waking each other on
different threads. Since a program uses up to 8 threads by default, this is the speed it gets.
The fix is per-worker run queues (a task readied by a send runs next on the sending worker's
thread, as in Go and Tokio, with idle workers stealing) and per-endpoint state outside the
global lock. The target: rounds/s at 8 threads at least the 1-thread rate on this benchmark,
and compute-bound `sess_compute.axi` still scaling.

## Work-stealing (2026-12-06): channel-bound work now scales

The scheduler no longer has a global lock on its hot path (axion-rt, `// M:N session scheduler`):

- **A lock per channel.** Channels live in an append-only table with stable addresses (segments of
  64·2^k entries made on first use, lock-free reads); endpoint `2k`/`2k+1` are the two sides of
  channel `k`. A channel's mutex guards its two queues and, per side, the task blocked receiving
  there; a blocked receiver is recorded under that lock after checking the queue again, so a
  message sent while its step ran is never missed (this replaces the global generation counter).
- **A run queue per worker, and a run-next slot.** A task readied by a send runs next on the
  sending worker, so a client and its server stay on one thread; a displaced task goes to the
  worker's queue, idle workers steal from the back of the others' queues, and tasks readied off
  the pool (the main thread, the epoll shards) go through a shared queue. After 32 run-next turns
  in a row the queue goes first, so two tasks messaging each other cannot starve it.
- **No counter shared by every step.** `running` and the blocked count are gone: the deadlock check
  (on a 50 ms sleep timeout) is "every worker asleep, nothing queued, no socket wait, not done".
  The step budget is charged in batches of 1024. A worker is signalled only when one sleeps.

`bench/sess_channels.axi` (64 client/server pairs × 20 000 rounds), rounds/s:

| threads | global lock (d34d0b2) | work-stealing |
|--------:|----------------------:|--------------:|
| 1 | 3.64 M | 3.80 M |
| 2 | 766 k | 3.65 M |
| 4 | 570 k | 6.01 M |
| 8 | 411 k | 7.95 M |

8 threads are now 2.1× one thread (the machine has 4 cores, 8 hardware threads) and 19× the
global-lock scheduler; the compute-bound `sess_compute.axi` scales as before (4 threads: 3.7×).
