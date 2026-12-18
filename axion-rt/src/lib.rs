//! Axión native runtime (Rust) — docs/rust-runtime-port.md.
//!
//! Stage 1: arbitrary-precision Integer (bignum). REUSES axionc's tested, dependency-free
//! `src/bigint.rs` (its doc-comment already anticipates "the same representation … mirrored in the
//! C runtime"), replacing the hand-written C `bn_divmod` et al. — the one place a real memory bug
//! (double-free / unfreed long-division scratch) ever shipped. `BigInt`'s `Vec`-backed limbs mean
//! that whole bug class (manual `malloc`/`free` of intermediates) cannot occur.
//!
//! An `Integer` value is an OPAQUE boxed `BigInt` passed across the FFI as an i64 handle; only these
//! `axion_bignum_*` functions ever create, inspect, or free it, so the box layout need not match the
//! old C `BigNum` struct. All bignum symbols live here (the C runtime's bignum section is removed),
//! so a handle is never mixed between the two representations.

#![allow(clippy::missing_safety_doc)]

// Share axionc's bignum source verbatim (it is dependency-free — no `crate::` references), so the
// runtime and the interpreter compute Integers with the exact same, already-tested code.
#[path = "../../axionc/src/bigint.rs"]
mod bigint;
use bigint::BigInt;
use std::cmp::Ordering;

// ─── heap-stats counters (feature `heap-stats`) ──────────────────────────────────────────────
// The Cranelift `--dev` JIT enables this feature to power `AXION_HEAP_STATS` accounting (the
// reclamation tests assert allocs == frees on `--dev`). The `--release` staticlib (built
// separately by axionc's build.rs) is built WITHOUT it, so the hot alloc/free path carries zero
// counter overhead there. Relaxed atomics: exact totals, no ordering needed.
#[cfg(feature = "heap-stats")]
mod stats {
    use std::sync::atomic::AtomicU64;
    pub(crate) static HEAP_ALLOCS: AtomicU64 = AtomicU64::new(0);
    pub(crate) static HEAP_FREES: AtomicU64 = AtomicU64::new(0);
    pub(crate) static ARENA_NEWS: AtomicU64 = AtomicU64::new(0);
    pub(crate) static ARENA_RESETS: AtomicU64 = AtomicU64::new(0);
    pub(crate) static CELL_ALLOCS: AtomicU64 = AtomicU64::new(0);
}

/// One heap-stat increment; a no-op unless built with the `heap-stats` feature.
macro_rules! stat_inc {
    ($c:ident) => {{
        #[cfg(feature = "heap-stats")]
        crate::stats::$c.fetch_add(1, std::sync::atomic::Ordering::Relaxed);
    }};
}

/// `(heap_allocs, heap_frees, arena_news, arena_resets, cell_allocs)` since process start.
/// Populated only when built with the `heap-stats` feature (the `--dev` rlib); all zero otherwise.
#[must_use]
pub fn heap_stats() -> (u64, u64, u64, u64, u64) {
    #[cfg(feature = "heap-stats")]
    {
        use std::sync::atomic::Ordering::Relaxed;
        (
            stats::HEAP_ALLOCS.load(Relaxed),
            stats::HEAP_FREES.load(Relaxed),
            stats::ARENA_NEWS.load(Relaxed),
            stats::ARENA_RESETS.load(Relaxed),
            stats::CELL_ALLOCS.load(Relaxed),
        )
    }
    #[cfg(not(feature = "heap-stats"))]
    (0, 0, 0, 0, 0)
}

// ─── heap allocator with a size header (Stage 3a) ────────────────────────────────────────────
// The Axión heap block: `[total: i64 header][payload…]`, `axion_alloc` returns the payload pointer
// (base+8) and `axion_free` reads the header at −8. Backed by `libc::malloc`/`free`. `unsafe` is
// confined here and mirrors the original C layout exactly (so pre-port blocks stay compatible).

fn oom() -> ! {
    eprintln!("axion: out of memory");
    std::process::exit(1);
}

#[no_mangle]
pub unsafe extern "C" fn axion_alloc(size: i64) -> i64 {
    let total = (if size < 1 { 1 } else { size }) + 8;
    let base = libc::malloc(total as usize) as *mut u8;
    if base.is_null() {
        oom();
    }
    *(base as *mut i64) = total; // size header
    stat_inc!(HEAP_ALLOCS);
    base.add(8) as i64
}

#[no_mangle]
pub unsafe extern "C" fn axion_free(ptr: i64) {
    // a tagged immediate (low bit set: a nullary constructor of a mixed sum type) is not a heap
    // allocation — nothing to free.
    if ptr & 1 != 0 {
        return;
    }
    let base = (ptr as *mut u8).sub(8);
    // a constant block in the program's data (a closure over a function that captures nothing,
    // like a string literal) has a zero size-header: never freed. A heap block's header is its
    // size, at least 9. (A closure that borrows its captures is freed with this, not with
    // `axion_closure_drop`, so the check belongs here.)
    if *(base as *const i64) == 0 {
        return;
    }
    libc::free(base as *mut libc::c_void);
    stat_inc!(HEAP_FREES);
}

/// Frees a closure cell `{fn_ptr, dtor, copier, captures…}`. A closure that OWNS heap captures
/// (one that escapes the scope it was made in) carries a generated destructor in its second word,
/// which frees those captures and then the cell; any other closure only borrows its captures, so
/// the cell alone is freed. A closure over a function that captures nothing is a constant cell in
/// the program's data, with a zero size-header (as a string literal has): nothing to free.
#[no_mangle]
pub unsafe extern "C" fn axion_closure_drop(clo: i64) {
    if clo == 0 || clo & 1 != 0 || *((clo - 8) as *const i64) == 0 {
        return;
    }
    let dtor = *((clo + 8) as *const i64);
    if dtor != 0 {
        let f: extern "C" fn(i64) -> i64 = std::mem::transmute(dtor);
        f(clo);
    } else {
        axion_free(clo);
    }
}

/// Copies a closure cell (a structure holding a closure is being copied). A closure that owns
/// heap captures carries a generated copier in its third word, which copies the cell and each
/// owned capture; any other closure only borrows its captures, so a copy of the cell suffices.
#[no_mangle]
pub unsafe extern "C" fn axion_closure_copy(clo: i64) -> i64 {
    // a constant cell (zero size-header) is never written or freed: the copy can be itself
    if clo == 0 || clo & 1 != 0 || *((clo - 8) as *const i64) == 0 {
        return clo;
    }
    let copier = *((clo + 16) as *const i64);
    if copier != 0 {
        let f: extern "C" fn(i64) -> i64 = std::mem::transmute(copier);
        f(clo)
    } else {
        axion_block_copy(clo)
    }
}

/// Shallow byte-copy of an `axion_alloc`'d block, reading its total size from the −8 header (R-5).
/// A tagged immediate (low bit) or null is returned as-is.
#[no_mangle]
pub unsafe extern "C" fn axion_block_copy(ptr: i64) -> i64 {
    if ptr & 1 != 0 || ptr == 0 {
        return ptr;
    }
    let base = (ptr as *mut u8).sub(8);
    let total = *(base as *const i64);
    let nb = libc::malloc(total as usize) as *mut u8;
    if nb.is_null() {
        oom();
    }
    std::ptr::copy_nonoverlapping(base, nb, total as usize);
    stat_inc!(HEAP_ALLOCS);
    nb.add(8) as i64
}

// ─── flat collections (Stage 3c) ─────────────────────────────────────────────────────────────
// Buffers/Arrays are `[len:i64][elems…]` blocks allocated with `libc::malloc` and freed with
// `libc::free` (no −8 header). TritVec/I8/I32 are allocated with `axion_alloc` (header at −8) and
// freed by the generic `axion_free`. Each type keeps its C alloc/free pairing exactly, so blocks
// stay interchangeable during the transition. The reductions are tight slice loops the way the C
// was, so `-O2` autovectorizes them; `unsafe` is confined to the pointer/length reads.

#[inline]
unsafe fn blen(p: i64) -> i64 {
    *(p as *const i64)
}
#[inline]
fn bounds_abort(kind: &str, idx: i64, n: i64) -> ! {
    eprintln!("axion: {kind} bounds — index {idx} out of range [0, {n})");
    run_time_error_exit();
}
#[inline]
fn len_mismatch(kind: &str, n: i64, m: i64) -> ! {
    eprintln!("axion: {kind} — length mismatch {n} vs {m}");
    run_time_error_exit();
}

/// Stops the program after a run-time error (its message already printed): exit status 1, as the
/// interpreter's. `_exit` runs no exit handlers — the program stopped mid-computation, so
/// LeakSanitizer's exit-time check would only list what it still held. Stdout is flushed on every
/// write (`write_out`), so no output is lost.
fn run_time_error_exit() -> ! {
    unsafe { libc::_exit(1) }
}

// Balanced-ternary decode LUT (§10.C): TRIT_LUT[byte][k] = weight (−1/0/+1) of the k-th packed trit.
// Computed at compile time (const), replacing the C `__attribute__((constructor))` init.
const fn build_trit_lut() -> [[i8; 5]; 256] {
    let mut lut = [[0i8; 5]; 256];
    let mut b = 0usize;
    while b < 243 {
        let mut x = b;
        let mut k = 0usize;
        while k < 5 {
            lut[b][k] = (x % 3) as i8 - 1;
            x /= 3;
            k += 1;
        }
        b += 1;
    }
    lut
}
const TRIT_LUT: [[i8; 5]; 256] = build_trit_lut();
const POW3: [i64; 5] = [1, 3, 9, 27, 81];

// --- linear U8 Buffer: [len][bytes…], libc-malloc/free ---
#[no_mangle]
pub unsafe extern "C" fn axion_buf_new(n: i64) -> i64 {
    let bytes = if n < 0 { 0 } else { n } as usize;
    let b = libc::malloc(8 + bytes) as *mut u8;
    if b.is_null() {
        oom();
    }
    *(b as *mut i64) = n;
    std::ptr::write_bytes(b.add(8), 0, bytes);
    b as i64
}
#[no_mangle]
pub unsafe extern "C" fn axion_buf_iota(buf: i64) -> i64 {
    let n = blen(buf);
    let d = (buf as *mut u8).add(8);
    for i in 0..n {
        *d.add(i as usize) = (i & 0xFF) as u8;
    }
    buf
}
#[no_mangle]
pub unsafe extern "C" fn axion_buf_xor(buf: i64, key: i64) -> i64 {
    let n = blen(buf);
    let d = (buf as *mut u8).add(8);
    for i in 0..n as usize {
        *d.add(i) ^= key as u8;
    }
    buf
}
#[no_mangle]
pub unsafe extern "C" fn axion_buf_sum(buf: i64) -> i64 {
    let n = blen(buf) as usize;
    let d = std::slice::from_raw_parts((buf as *const u8).add(8), n);
    d.iter().map(|&x| x as i64).sum()
}
#[no_mangle]
pub unsafe extern "C" fn axion_buf_free(buf: i64) -> i64 {
    libc::free(buf as *mut libc::c_void);
    0
}
/// Deep-copy a Buffer (header + data) into a fresh libc allocation — the by-value duplication used
/// when a `data` holding a `Buffer` field is shell-copied (record-update / escape).
#[no_mangle]
pub unsafe extern "C" fn axion_buf_copy(buf: i64) -> i64 {
    let n = blen(buf);
    let bytes = if n < 0 { 0 } else { n } as usize;
    let dst = libc::malloc(8 + bytes) as *mut u8;
    if dst.is_null() {
        oom();
    }
    std::ptr::copy_nonoverlapping(buf as *const u8, dst, 8 + bytes);
    dst as i64
}

// --- linear dense Array (i64): [len][elem…], libc-malloc/free ---
/// The size of an array of `n >= 0` elements, header included. A size that does not fit a
/// `usize` is out of memory: it never wraps to a small block the elements would overrun. So an
/// array that exists has `len < 2^61` — a bound the refinement checker relies on (`refine.rs`).
fn array_bytes(n: i64) -> usize {
    (n as usize)
        .checked_mul(8)
        .and_then(|b| b.checked_add(8))
        .unwrap_or_else(|| oom())
}
#[no_mangle]
pub unsafe extern "C" fn axion_array_new(len: i64, init: i64) -> i64 {
    let n = if len < 0 { 0 } else { len };
    let b = libc::malloc(array_bytes(n)) as *mut u8;
    if b.is_null() {
        oom();
    }
    *(b as *mut i64) = n;
    let d = b.add(8) as *mut i64;
    for i in 0..n as usize {
        *d.add(i) = init;
    }
    b as i64
}
#[no_mangle]
pub unsafe extern "C" fn axion_array_get(arr: i64, idx: i64) -> i64 {
    let n = blen(arr);
    if idx < 0 || idx >= n {
        bounds_abort("array", idx, n);
    }
    *(arr as *const u8).add(8).cast::<i64>().add(idx as usize)
}
#[no_mangle]
pub unsafe extern "C" fn axion_array_set(arr: i64, idx: i64, val: i64) -> i64 {
    let n = blen(arr);
    if idx < 0 || idx >= n {
        bounds_abort("array", idx, n);
    }
    *(arr as *mut u8).add(8).cast::<i64>().add(idx as usize) = val;
    arr
}
/// `getArray` with the index already proven in bounds (`axionc/src/bce.rs`: a counting loop's
/// entry guard covers every iteration). The native backends inline it; defined for completeness.
#[no_mangle]
pub unsafe extern "C" fn axion_array_get_nobc(arr: i64, idx: i64) -> i64 {
    *(arr as *const u8).add(8).cast::<i64>().add(idx as usize)
}
/// `setArray` with the index already proven in bounds (see `axion_array_get_nobc`).
#[no_mangle]
pub unsafe extern "C" fn axion_array_set_nobc(arr: i64, idx: i64, val: i64) -> i64 {
    *(arr as *mut u8).add(8).cast::<i64>().add(idx as usize) = val;
    arr
}
#[no_mangle]
pub unsafe extern "C" fn axion_array_len(arr: i64) -> i64 {
    blen(arr)
}
/// Out-of-bounds abort for the INLINED `getArray`/`setArray` codegen (the `--release` backend lowers
/// the hot path to a bounds-checked `load`/`store` and calls this only on the cold failure branch,
/// so the abort message stays identical to `axion_array_get`/`set`). Never returns.
#[no_mangle]
pub unsafe extern "C" fn axion_array_oob(idx: i64, n: i64) -> ! {
    bounds_abort("array", idx, n)
}
/// The range check of a SIMD vector load or store (`loadF64x4 a i`): aborts unless every index of
/// `[idx, idx + n)` is in bounds, naming the first one that is not; returns `idx`. The element
/// accesses that follow are unchecked (`axionc/src/simd.rs`).
#[no_mangle]
pub unsafe extern "C" fn axion_array_range(arr: i64, idx: i64, n: i64) -> i64 {
    let len = blen(arr);
    if idx < 0 {
        bounds_abort("array", idx, len);
    }
    if idx > len - n {
        bounds_abort("array", idx.max(len), len);
    }
    idx
}
/// An `Int` `div`/`mod` by zero (the generated code checks the divisor first). Never returns.
#[no_mangle]
pub unsafe extern "C" fn axion_div_zero() -> ! {
    eprintln!("axion: division by zero");
    run_time_error_exit();
}
/// Out-of-range lane index of a SIMD vector (`laneF64x4 v i`, `i` outside `[0, n)`). Never returns.
#[no_mangle]
pub unsafe extern "C" fn axion_lane_oob(idx: i64, n: i64) -> ! {
    bounds_abort("lane", idx, n)
}
#[no_mangle]
pub unsafe extern "C" fn axion_array_free(arr: i64) {
    libc::free(arr as *mut libc::c_void);
}
#[no_mangle]
pub unsafe extern "C" fn axion_array_sum(arr: i64) -> i64 {
    let n = blen(arr) as usize;
    let d = std::slice::from_raw_parts((arr as *const u8).add(8).cast::<i64>(), n);
    d.iter().sum()
}
#[no_mangle]
pub unsafe extern "C" fn axion_array_dot(a: i64, b: i64) -> i64 {
    let (n, m) = (blen(a), blen(b));
    if n != m {
        len_mismatch("array_dot", n, m);
    }
    let da = std::slice::from_raw_parts((a as *const u8).add(8).cast::<i64>(), n as usize);
    let db = std::slice::from_raw_parts((b as *const u8).add(8).cast::<i64>(), n as usize);
    da.iter().zip(db).map(|(&x, &y)| x * y).sum()
}
// ─── parallel loops (`parFor`, docs/parallel.md) ─────────────────────────────────────────────

use std::sync::atomic::{AtomicBool, AtomicI64, AtomicUsize, Ordering as AtOrd};
// `parFor a k` replaces every slot `i` of the array by `k i a[i]`. The indices are handed out in
// blocks from one atomic counter to `par_threads()` threads (the caller is one of them), so each
// slot is read and written by exactly one thread: the blocks are disjoint. The kernel is a closure
// `{fn_ptr, …}` called as `fn_ptr(clo, i, x)`; it only reads what it captured (the compiler
// refuses kernels with effects or in-place writes) and the array itself is not reachable from it
// (the checker consumed it at the call), so nothing else touches the slots while they are written.

thread_local! {
    /// Set on the threads of a running `parFor`: a `parFor` inside a kernel runs sequentially
    /// on its thread instead of starting threads of its own.
    static IN_PAR: std::cell::Cell<bool> = const { std::cell::Cell::new(false) };
}

/// Slots per block a thread takes at a time (a slot is one kernel call).
const PAR_BLOCK_MIN: i64 = 64;
/// A `parFor` estimated to take less than this (ns) runs on the calling thread alone.
const PAR_MIN_NS: i64 = 50_000;

fn par_threads() -> usize {
    for var in ["AXION_PAR_THREADS", "AXION_SESS_THREADS"] {
        if let Ok(env) = std::env::var(var) {
            if let Ok(n) = env.parse::<usize>() {
                if n > 0 {
                    return n;
                }
            }
        }
    }
    std::thread::available_parallelism().map_or(1, |n| n.get())
}

/// Runs the kernel over the slots `[lo, hi)`.
unsafe fn par_run(clo: i64, data: i64, lo: i64, hi: i64) {
    let f = std::mem::transmute::<i64, extern "C" fn(i64, i64, i64) -> i64>(*(clo as *const i64));
    let d = data as *mut i64;
    for i in lo..hi {
        let p = d.add(i as usize);
        *p = f(clo, i, *p);
    }
}

/// One `parFor` handed to the pool: the kernel, the slots, and how they are cut into blocks.
#[derive(Clone, Copy)]
struct ParJob {
    clo: i64,
    data: i64,
    n: i64,
    block: i64,
    nblocks: i64,
}

impl ParJob {
    /// Takes blocks from `next` until none are left.
    unsafe fn work(self, next: &AtomicI64) {
        let was = IN_PAR.with(|c| c.replace(true));
        loop {
            let b = next.fetch_add(1, AtOrd::Relaxed);
            if b >= self.nblocks {
                break;
            }
            let lo = b * self.block;
            par_run(self.clo, self.data, lo, (lo + self.block).min(self.n));
        }
        IN_PAR.with(|c| c.set(was));
    }
}

struct PoolState {
    /// bumped for each job; a worker runs every generation once
    gen: u64,
    job: Option<ParJob>,
    /// workers still on the current job
    active: usize,
}

/// The `parFor` threads, started on first use and kept for the life of the process (starting
/// threads per call would cost far more than a small loop). One job at a time: a `parFor` that
/// finds the pool busy (one started on another thread meanwhile) runs on its own thread.
struct ParPool {
    m: Mutex<PoolState>,
    work: std::sync::Condvar,
    done: std::sync::Condvar,
    next: AtomicI64,
    busy: AtomicBool,
    /// threads actually started
    workers: AtomicUsize,
}

static PAR_POOL: std::sync::OnceLock<&'static ParPool> = std::sync::OnceLock::new();

fn par_lock(p: &ParPool) -> MutexGuard<'_, PoolState> {
    p.m.lock().unwrap_or_else(|e| e.into_inner())
}

fn par_pool() -> &'static ParPool {
    PAR_POOL.get_or_init(|| {
        let pool: &'static ParPool = Box::leak(Box::new(ParPool {
            m: Mutex::new(PoolState {
                gen: 0,
                job: None,
                active: 0,
            }),
            work: std::sync::Condvar::new(),
            done: std::sync::Condvar::new(),
            next: AtomicI64::new(0),
            busy: AtomicBool::new(false),
            workers: AtomicUsize::new(0),
        }));
        for _ in 1..par_threads() {
            let spawned = std::thread::Builder::new()
                .stack_size(1 << 28)
                .spawn(move || {
                    let _guard = stack_guard::enter(1 << 28);
                    par_worker(pool);
                });
            if spawned.is_err() {
                break; // fewer threads: the caller takes their blocks
            }
            pool.workers.fetch_add(1, AtOrd::Relaxed);
        }
        pool
    })
}

fn par_worker(pool: &'static ParPool) {
    let mut seen = 0u64;
    loop {
        let job = {
            let mut g = par_lock(pool);
            while g.gen == seen {
                g = pool.work.wait(g).unwrap_or_else(|e| e.into_inner());
            }
            seen = g.gen;
            g.job
        };
        if let Some(job) = job {
            // SAFETY: the job's array and closure outlive it — `axion_par_for` waits for every
            // worker (`active == 0`) before it returns.
            unsafe { job.work(&pool.next) };
        }
        let mut g = par_lock(pool);
        g.active -= 1;
        if g.active == 0 {
            pool.done.notify_all();
        }
    }
}

#[no_mangle]
pub unsafe extern "C" fn axion_par_for(arr: i64, clo: i64) -> i64 {
    let n = blen(arr);
    let data = (arr as *mut u8).add(8) as i64;
    let threads = if IN_PAR.with(|c| c.get()) {
        1
    } else {
        par_threads()
    };
    // blocks: about 8 per thread (load balance for uneven kernels), never under PAR_BLOCK_MIN
    let block = (n / (threads as i64 * 8)).max(PAR_BLOCK_MIN);
    let nblocks = (n + block - 1) / block;
    if threads <= 1 || nblocks <= 1 {
        par_run(clo, data, 0, n);
        return 0;
    }
    // The first block runs here, timed: a loop whose whole run would take less than waking the
    // pool costs (`PAR_MIN_NS`) finishes on this thread. The compiler cannot know a kernel's cost;
    // this measures it.
    let t0 = std::time::Instant::now();
    par_run(clo, data, 0, block);
    let est = (t0.elapsed().as_nanos() as i64).saturating_mul(nblocks - 1);
    if est < PAR_MIN_NS {
        par_run(clo, data, block, n);
        return 0;
    }
    let pool = par_pool();
    if pool.workers.load(AtOrd::Relaxed) == 0
        || pool
            .busy
            .compare_exchange(false, true, AtOrd::Acquire, AtOrd::Relaxed)
            .is_err()
    {
        par_run(clo, data, block, n);
        return 0;
    }
    let job = ParJob {
        clo,
        data,
        n,
        block,
        nblocks,
    };
    {
        let mut g = par_lock(pool);
        pool.next.store(1, AtOrd::Relaxed); // block 0 is done
        g.job = Some(job);
        g.active = pool.workers.load(AtOrd::Relaxed);
        g.gen += 1;
        pool.work.notify_all();
    }
    job.work(&pool.next);
    {
        let mut g = par_lock(pool);
        while g.active > 0 {
            g = pool.done.wait(g).unwrap_or_else(|e| e.into_inner());
        }
        g.job = None;
    }
    pool.busy.store(false, AtOrd::Release);
    0
}

#[no_mangle]
pub unsafe extern "C" fn axion_array_iota(len: i64) -> i64 {
    let n = if len < 0 { 0 } else { len };
    let b = libc::malloc(array_bytes(n)) as *mut u8;
    if b.is_null() {
        oom();
    }
    *(b as *mut i64) = n;
    let d = b.add(8) as *mut i64;
    for i in 0..n {
        *d.add(i as usize) = i;
    }
    b as i64
}

// --- TritVec: base-243 packed balanced ternary, axion_alloc/axion_free ---
#[no_mangle]
pub unsafe extern "C" fn axion_tritvec_new(len: i64, init_weight: i64) -> i64 {
    let n = if len < 0 { 0 } else { len };
    let d = (init_weight + 1).clamp(0, 2);
    let nbytes = (n + 4) / 5;
    let p = axion_alloc(8 + nbytes);
    *(p as *mut i64) = n;
    let data = (p as *mut u8).add(8);
    let packed = (d * 121) as u8; // 121 = 1+3+9+27+81
    for i in 0..nbytes as usize {
        *data.add(i) = packed;
    }
    p
}
#[no_mangle]
pub unsafe extern "C" fn axion_tritvec_get(tv: i64, idx: i64) -> i64 {
    let n = blen(tv);
    if idx < 0 || idx >= n {
        bounds_abort("tritvec", idx, n);
    }
    let data = (tv as *const u8).add(8);
    i64::from(TRIT_LUT[*data.add((idx / 5) as usize) as usize][(idx % 5) as usize])
}
#[no_mangle]
pub unsafe extern "C" fn axion_tritvec_set(tv: i64, idx: i64, weight: i64) -> i64 {
    let n = blen(tv);
    if idx < 0 || idx >= n {
        bounds_abort("tritvec", idx, n);
    }
    let d = (weight + 1).clamp(0, 2);
    let data = (tv as *mut u8).add(8);
    let place = POW3[(idx % 5) as usize];
    let byte = i64::from(*data.add((idx / 5) as usize));
    let old_digit = i64::from(TRIT_LUT[byte as usize][(idx % 5) as usize]) + 1;
    *data.add((idx / 5) as usize) = (byte + (d - old_digit) * place) as u8;
    tv
}
#[no_mangle]
pub unsafe extern "C" fn axion_tritvec_len(tv: i64) -> i64 {
    blen(tv)
}
#[no_mangle]
pub unsafe extern "C" fn axion_tritvec_iota(len: i64) -> i64 {
    let n = if len < 0 { 0 } else { len };
    let nbytes = (n + 4) / 5;
    let p = axion_alloc(8 + nbytes);
    *(p as *mut i64) = n;
    let data = (p as *mut u8).add(8);
    // full bytes (5 trits) without a per-trit bound test, then the partial tail byte
    let full = n / 5;
    for b in 0..full {
        let base = b * 5;
        let mut byte = 0i64;
        for (k, pw) in POW3.iter().enumerate() {
            byte += ((base + k as i64) % 3) * pw; // (w + 1) with w = (i mod 3) - 1
        }
        *data.add(b as usize) = byte as u8;
    }
    for b in full..nbytes {
        let base = b * 5;
        let mut byte = 0i64;
        let mut k = 0i64;
        while k < 5 && base + k < n {
            let w = ((base + k) % 3) - 1;
            byte += (w + 1) * POW3[k as usize];
            k += 1;
        }
        *data.add(b as usize) = byte as u8;
    }
    p
}

// --- I8Array: compact signed bytes, axion_alloc/axion_free ---
#[no_mangle]
pub unsafe extern "C" fn axion_i8_new(len: i64, init: i64) -> i64 {
    let n = if len < 0 { 0 } else { len };
    let p = axion_alloc(8 + n);
    *(p as *mut i64) = n;
    let d = (p as *mut i8).byte_add(8);
    for i in 0..n as usize {
        *d.add(i) = init as i8;
    }
    p
}
#[no_mangle]
pub unsafe extern "C" fn axion_i8_iota(len: i64) -> i64 {
    let n = if len < 0 { 0 } else { len };
    let p = axion_alloc(8 + n);
    *(p as *mut i64) = n;
    let d = (p as *mut i8).byte_add(8);
    let mut i = 0i64;
    while i + 3 <= n {
        *d.add(i as usize) = -1;
        *d.add(i as usize + 1) = 0;
        *d.add(i as usize + 2) = 1;
        i += 3;
    }
    while i < n {
        *d.add(i as usize) = ((i % 3) - 1) as i8;
        i += 1;
    }
    p
}
#[no_mangle]
pub unsafe extern "C" fn axion_i8_get(arr: i64, idx: i64) -> i64 {
    let n = blen(arr);
    if idx < 0 || idx >= n {
        bounds_abort("i8", idx, n);
    }
    i64::from(*(arr as *const i8).byte_add(8).add(idx as usize))
}
#[no_mangle]
pub unsafe extern "C" fn axion_i8_set(arr: i64, idx: i64, val: i64) -> i64 {
    let n = blen(arr);
    if idx < 0 || idx >= n {
        bounds_abort("i8", idx, n);
    }
    *(arr as *mut i8).byte_add(8).add(idx as usize) = val as i8;
    arr
}
#[no_mangle]
pub unsafe extern "C" fn axion_i8_len(arr: i64) -> i64 {
    blen(arr)
}
#[no_mangle]
pub unsafe extern "C" fn axion_i8_sum(arr: i64) -> i64 {
    let n = blen(arr) as usize;
    let d = std::slice::from_raw_parts((arr as *const i8).byte_add(8), n);
    d.iter().map(|&x| x as i64).sum()
}
#[no_mangle]
pub unsafe extern "C" fn axion_i8_dot(arr: i64, act_arr: i64) -> i64 {
    let (n, m) = (blen(arr), blen(act_arr));
    if n != m {
        len_mismatch("i8_dot", n, m);
    }
    let w = std::slice::from_raw_parts((arr as *const i8).byte_add(8), n as usize);
    let act = std::slice::from_raw_parts((act_arr as *const u8).add(8).cast::<i64>(), n as usize);
    w.iter().zip(act).map(|(&x, &y)| x as i64 * y).sum()
}
#[no_mangle]
pub unsafe extern "C" fn axion_i8_dot_i8(a: i64, b: i64) -> i64 {
    let (n, m) = (blen(a), blen(b));
    if n != m {
        len_mismatch("i8_dot_i8", n, m);
    }
    let wa = std::slice::from_raw_parts((a as *const i8).byte_add(8), n as usize);
    let wb = std::slice::from_raw_parts((b as *const i8).byte_add(8), n as usize);
    // Blocked: accumulate int8×int8 into an i32 partial within safe chunks (so the inner loop
    // vectorizes — it won't into an i64 acc), then flush. BLK*127*127 < i32::MAX.
    const BLK: usize = 32768;
    let mut acc: i64 = 0;
    for chunk in wa.chunks(BLK).zip(wb.chunks(BLK)) {
        let (ca, cb) = chunk;
        let mut part: i32 = 0;
        for (&x, &y) in ca.iter().zip(cb) {
            part += i32::from(x) * i32::from(y);
        }
        acc += i64::from(part);
    }
    acc
}
#[no_mangle]
pub unsafe extern "C" fn axion_i8_matvec_sum(arr: i64, act_arr: i64, k_width: i64) -> i64 {
    let n = blen(arr);
    let alen = blen(act_arr);
    if k_width <= 0 || alen < k_width {
        len_mismatch("i8_matvec_sum", k_width, alen);
    }
    let w = std::slice::from_raw_parts((arr as *const i8).byte_add(8), n as usize);
    let act =
        std::slice::from_raw_parts((act_arr as *const u8).add(8).cast::<i64>(), alen as usize);
    let mut acc = 0i64;
    let mut k = 0usize;
    for &wi in w {
        acc += i64::from(wi) * *act.get_unchecked(k);
        k += 1;
        if k == k_width as usize {
            k = 0;
        }
    }
    acc
}

// --- I32Array: compact signed 32-bit, axion_alloc/axion_free ---
#[no_mangle]
pub unsafe extern "C" fn axion_i32_new(len: i64, init: i64) -> i64 {
    let n = if len < 0 { 0 } else { len };
    let p = axion_alloc(8 + n * 4);
    *(p as *mut i64) = n;
    let d = (p as *mut i32).byte_add(8);
    for i in 0..n as usize {
        *d.add(i) = init as i32;
    }
    p
}
#[no_mangle]
pub unsafe extern "C" fn axion_i32_iota(len: i64) -> i64 {
    let n = if len < 0 { 0 } else { len };
    let p = axion_alloc(8 + n * 4);
    *(p as *mut i64) = n;
    let d = (p as *mut i32).byte_add(8);
    for i in 0..n {
        *d.add(i as usize) = i as i32;
    }
    p
}
#[no_mangle]
pub unsafe extern "C" fn axion_i32_get(arr: i64, idx: i64) -> i64 {
    let n = blen(arr);
    if idx < 0 || idx >= n {
        bounds_abort("i32", idx, n);
    }
    i64::from(*(arr as *const i32).byte_add(8).add(idx as usize))
}
#[no_mangle]
pub unsafe extern "C" fn axion_i32_set(arr: i64, idx: i64, val: i64) -> i64 {
    let n = blen(arr);
    if idx < 0 || idx >= n {
        bounds_abort("i32", idx, n);
    }
    *(arr as *mut i32).byte_add(8).add(idx as usize) = val as i32;
    arr
}
#[no_mangle]
pub unsafe extern "C" fn axion_i32_len(arr: i64) -> i64 {
    blen(arr)
}
#[no_mangle]
pub unsafe extern "C" fn axion_i32_sum(arr: i64) -> i64 {
    let n = blen(arr) as usize;
    let d = std::slice::from_raw_parts((arr as *const i32).byte_add(8), n);
    d.iter().map(|&x| x as i64).sum()
}
#[no_mangle]
pub unsafe extern "C" fn axion_i32_dot(arr: i64, act_arr: i64) -> i64 {
    let (n, m) = (blen(arr), blen(act_arr));
    if n != m {
        len_mismatch("i32_dot", n, m);
    }
    let w = std::slice::from_raw_parts((arr as *const i32).byte_add(8), n as usize);
    let act = std::slice::from_raw_parts((act_arr as *const u8).add(8).cast::<i64>(), n as usize);
    w.iter().zip(act).map(|(&x, &y)| i64::from(x) * y).sum()
}
#[no_mangle]
pub unsafe extern "C" fn axion_i32_matvec_sum(arr: i64, act_arr: i64, k_width: i64) -> i64 {
    let n = blen(arr);
    let alen = blen(act_arr);
    if k_width <= 0 || alen < k_width {
        len_mismatch("i32_matvec_sum", k_width, alen);
    }
    let w = std::slice::from_raw_parts((arr as *const i32).byte_add(8), n as usize);
    let act =
        std::slice::from_raw_parts((act_arr as *const u8).add(8).cast::<i64>(), alen as usize);
    let mut acc = 0i64;
    let mut k = 0usize;
    for &wi in w {
        acc += i64::from(wi) * *act.get_unchecked(k);
        k += 1;
        if k == k_width as usize {
            k = 0;
        }
    }
    acc
}

// --- fused ternary dot / matvec (decode 5 trits/byte via LUT) ---
#[no_mangle]
pub unsafe extern "C" fn axion_tritvec_dot(tv: i64, arr: i64) -> i64 {
    let n = blen(tv);
    let alen = blen(arr);
    if alen < n {
        len_mismatch("tritvec_dot", alen, n);
    }
    let data = std::slice::from_raw_parts((tv as *const u8).add(8), ((n + 4) / 5) as usize);
    let act = std::slice::from_raw_parts((arr as *const u8).add(8).cast::<i64>(), alen as usize);
    let mut acc = 0i64;
    for (b, &byte) in data.iter().enumerate() {
        let w = &TRIT_LUT[byte as usize];
        let base = b * 5;
        if base + 5 <= n as usize {
            acc += i64::from(w[0]) * *act.get_unchecked(base)
                + i64::from(w[1]) * *act.get_unchecked(base + 1)
                + i64::from(w[2]) * *act.get_unchecked(base + 2)
                + i64::from(w[3]) * *act.get_unchecked(base + 3)
                + i64::from(w[4]) * *act.get_unchecked(base + 4);
        } else {
            let mut k = 0;
            while base + k < n as usize {
                acc += i64::from(*w.get_unchecked(k)) * *act.get_unchecked(base + k);
                k += 1;
            }
        }
    }
    acc
}
#[no_mangle]
pub unsafe extern "C" fn axion_tritvec_from_buffer(buf: i64, n: i64) -> i64 {
    let trits = if n < 0 { 0 } else { n };
    let nbytes = (trits + 4) / 5;
    let buflen = blen(buf);
    if buflen < nbytes {
        len_mismatch("tritvec_from_buffer", buflen, nbytes);
    }
    let p = axion_alloc(8 + nbytes);
    *(p as *mut i64) = trits;
    std::ptr::copy_nonoverlapping(
        (buf as *const u8).add(8),
        (p as *mut u8).add(8),
        nbytes as usize,
    );
    p
}
#[no_mangle]
pub unsafe extern "C" fn axion_tritvec_matvec_sum(tv: i64, arr: i64, k_width: i64) -> i64 {
    let n = blen(tv);
    let alen = blen(arr);
    if k_width <= 0 || alen < k_width {
        len_mismatch("tritvec_matvec_sum", k_width, alen);
    }
    let data = std::slice::from_raw_parts((tv as *const u8).add(8), ((n + 4) / 5) as usize);
    let act = std::slice::from_raw_parts((arr as *const u8).add(8).cast::<i64>(), alen as usize);
    let mut acc = 0i64;
    let mut k = 0usize;
    let kw = k_width as usize;
    for (b, &byte) in data.iter().enumerate() {
        let w = &TRIT_LUT[byte as usize];
        let base = b * 5;
        // a full byte whose 5 activations do not wrap: 5 MACs, no per-trit tests
        if base + 5 <= n as usize && k + 5 <= kw {
            acc += i64::from(w[0]) * *act.get_unchecked(k)
                + i64::from(w[1]) * *act.get_unchecked(k + 1)
                + i64::from(w[2]) * *act.get_unchecked(k + 2)
                + i64::from(w[3]) * *act.get_unchecked(k + 3)
                + i64::from(w[4]) * *act.get_unchecked(k + 4);
            k += 5;
            if k == kw {
                k = 0;
            }
            continue;
        }
        let mut j = 0;
        while j < 5 && base + j < n as usize {
            acc += i64::from(*w.get_unchecked(j)) * *act.get_unchecked(k);
            k += 1;
            if k == kw {
                k = 0;
            }
            j += 1;
        }
    }
    acc
}

// --- the `List` cell layout (axionc `RecordInfo`): `Nil` is the tagged immediate `(0<<1)|1`;
// `Cons` is the only field-carrying constructor of a mixed type, so its block has no tag word:
// element at +0, tail at +8. A list ends at the first value with its low bit set.
const CONS_HEAD: i64 = 0;
const CONS_TAIL: i64 = 8;
const CONS_SIZE: i64 = 16;
const NIL: i64 = 1;

/// Is `p` a `Cons` cell (a pointer, not the `Nil` immediate)?
#[inline]
fn is_cons(p: i64) -> bool {
    p != 0 && p & 1 == 0
}

/// A fresh `Cons head tail` cell.
unsafe fn cons_cell(head: i64, tail: i64) -> i64 {
    let cell = axion_alloc(CONS_SIZE);
    *((cell + CONS_HEAD) as *mut i64) = head;
    *((cell + CONS_TAIL) as *mut i64) = tail;
    cell
}

// --- List Int ↔ Buffer, foldBytes ---
#[no_mangle]
pub unsafe extern "C" fn axion_list_to_buf(list: i64) -> i64 {
    let mut len = 0i64;
    let mut p = list;
    while is_cons(p) {
        len += 1;
        p = *((p + CONS_TAIL) as *const i64);
    }
    let buf = axion_buf_new(len);
    let d = (buf as *mut u8).add(8);
    let mut i = 0usize;
    let mut p = list;
    while is_cons(p) {
        *d.add(i) = (*((p + CONS_HEAD) as *const i64) & 0xFF) as u8;
        i += 1;
        p = *((p + CONS_TAIL) as *const i64);
    }
    buf
}
#[no_mangle]
pub unsafe extern "C" fn axion_buf_to_list(buf: i64) -> i64 {
    let n = blen(buf);
    let d = (buf as *const u8).add(8);
    let mut list = NIL;
    let mut i = n - 1;
    while i >= 0 {
        list = cons_cell(i64::from(*d.add(i as usize)), list);
        i -= 1;
    }
    list
}
#[no_mangle]
pub unsafe extern "C" fn axion_fold_bytes(f: i64, init: i64, buf: i64) -> i64 {
    // `f` is a closure {fn_ptr, dtor, copier, captures…}; its first word is fn_ptr(closure, acc, byte).
    let fn_ptr: extern "C" fn(i64, i64, i64) -> i64 = std::mem::transmute(*(f as *const i64));
    let n = blen(buf);
    let d = (buf as *const u8).add(8);
    let mut acc = init;
    for i in 0..n as usize {
        acc = fn_ptr(f, acc, i64::from(*d.add(i)));
    }
    acc
}

// ─── M:N session scheduler (Stage 4b, work-stealing) ────────────────────────────────────────
// A task is a state machine `step(sched, state) -> 1=done / 2=re-run / 0=blocked`. Tasks run on a
// pool of std::threads. There is no global lock on the hot path:
// - each CHANNEL has its own mutex (its two queues and, per end, the task blocked receiving there),
//   so channel ops on different channels never contend; session-type linearity makes every channel
//   SPSC, and deadlock-freedom is guaranteed by types (AX0302);
// - each WORKER has its own run queue plus a `NEXT` slot: a task readied by a send on a worker runs
//   next on that worker (a client and its server stay on one thread instead of waking each other
//   across threads, as in Go and Tokio); an idle worker steals from the others' queues; tasks
//   readied off the pool (the main thread) go through a shared `inject` queue;
// - socket readiness has no thread of its own: a worker out of tasks while sockets wait polls for
//   it (one at a time), and busy workers look every `IO_EVERY`, so a ready socket's task runs
//   on the thread that saw it (no hand-off through another thread);
// - counters are atomics; idle workers sleep on one condvar, signalled only when one is asleep.
// A blocked receiver is recorded as its endpoint's waiter under the channel's lock, after checking
// the queue again there, so a message sent while its step was still running is never missed.
// The `Sched` is shared across threads by raw i64 pointer (like the C); `unsafe` covers that shared
// deref and the raw step-fn / state-pointer calls.

use std::collections::VecDeque;
use std::sync::atomic::fence;
use std::sync::{Mutex, MutexGuard, OnceLock};

type SessStep = extern "C" fn(i64, i64) -> i64;

const NO_WAITER: usize = usize::MAX;

/// One channel: endpoint `2k` is side 0 of channel `k`, endpoint `2k+1` side 1 (generated code
/// relies on a channel's two ends being `a` and `a+1`). `q[s]` holds the values sent TO side `s`;
/// `waiter[s]` is the task blocked receiving on side `s` (an endpoint is linear: at most one).
struct Chan {
    m: Mutex<ChanState>,
}
struct ChanState {
    q: [VecDeque<i64>; 2],
    waiter: [usize; 2],
}
impl Default for Chan {
    fn default() -> Chan {
        Chan {
            m: Mutex::new(ChanState {
                q: [VecDeque::new(), VecDeque::new()],
                waiter: [NO_WAITER; 2],
            }),
        }
    }
}

/// A task: its step function and state block, written once by `spawn` before the task is queued
/// (the queue's mutex publishes them to the worker that takes it).
#[derive(Default)]
struct TaskSlot {
    step: AtomicI64,
    state: AtomicI64,
    /// spawned by a running task: its state block is freed and its slot reused when it finishes
    /// (the others — the root, and the tasks parMap/connect/pipe3 set up — are read after the
    /// run and freed with the scheduler)
    owned: AtomicBool,
}

/// An append-only table with stable addresses and lock-free reads: segment `k` holds
/// `SEG0 << k` entries, made on first use, so growing never moves an entry (a worker may hold a
/// reference while another thread adds one).
const SEG0: usize = 64;
const NSEGS: usize = 40;
struct Table<T> {
    segs: [OnceLock<Box<[T]>>; NSEGS],
}
impl<T: Default> Table<T> {
    fn new() -> Table<T> {
        Table {
            segs: std::array::from_fn(|_| OnceLock::new()),
        }
    }
    fn get(&self, i: usize) -> &T {
        let j = i / SEG0 + 1;
        let k = (usize::BITS - 1 - j.leading_zeros()) as usize;
        let start = SEG0 * ((1 << k) - 1);
        let seg = self.segs[k].get_or_init(|| (0..(SEG0 << k)).map(|_| T::default()).collect());
        &seg[i - start]
    }
}

/// The scheduler's readiness poller (see `poller`: epoll on Linux, kqueue on the BSDs/macOS) plus
/// a wake-up. Polled by the workers themselves (`poll_io`): one out of tasks waits in it, busy ones
/// look every `IO_EVERY`, so readiness is seen even while every worker computes, in O(ready).
type Shard = poller::Poller;

/// Portable one-shot readiness poller. Contract (identical on every backend):
/// - `add(fd, want_write, data)` arms interest; when the fd becomes ready, `wait` yields `data`
///   ONCE and the interest is disarmed (armed again when the task next parks: on Linux the fd
///   stays registered and is re-armed with one `epoll_ctl`, instead of being added and removed
///   at every wait).
/// - `wake()` makes a `wait` in progress (or the next one) return at once with `woken = true`.
/// - `wait` returns `None` on error (EINTR etc.), else `Some(shutdown)` after appending the ready
///   `data` values to `out`.
mod poller {
    #[cfg(target_os = "linux")]
    pub struct Poller {
        epfd: i32,
        evfd: i32,
    }

    #[cfg(target_os = "linux")]
    const SHUTDOWN: u64 = u64::MAX;

    #[cfg(target_os = "linux")]
    impl Poller {
        pub fn new() -> Poller {
            // SAFETY: standard epoll/eventfd setup; fds are closed in `close`. The eventfd is
            // registered with data `SHUTDOWN` so `wake` breaks `epoll_wait` immediately.
            unsafe {
                let epfd = libc::epoll_create1(libc::EPOLL_CLOEXEC);
                let evfd = libc::eventfd(0, libc::EFD_CLOEXEC | libc::EFD_NONBLOCK);
                let mut ev = libc::epoll_event {
                    events: libc::EPOLLIN as u32,
                    u64: SHUTDOWN,
                };
                libc::epoll_ctl(epfd, libc::EPOLL_CTL_ADD, evfd, &mut ev);
                Poller { epfd, evfd }
            }
        }
        pub fn add(&self, fd: i32, want_write: bool, data: u64) {
            let mut ev = libc::epoll_event {
                events: (if want_write {
                    libc::EPOLLOUT
                } else {
                    libc::EPOLLIN
                } | libc::EPOLLONESHOT) as u32,
                u64: data,
            };
            // SAFETY: `ev` is a valid epoll_event for the duration of each call. Re-arm a
            // registered fd; a new one (or a closed fd's number reused) is not registered yet.
            unsafe {
                if libc::epoll_ctl(self.epfd, libc::EPOLL_CTL_MOD, fd, &mut ev) < 0 {
                    libc::epoll_ctl(self.epfd, libc::EPOLL_CTL_ADD, fd, &mut ev);
                }
            }
        }
        /// Waits up to `timeout_ms` (-1: no limit) for ready fds, appending their data to `out`.
        pub fn wait(&self, out: &mut Vec<u64>, timeout_ms: i32) -> Option<bool> {
            // SAFETY: `evs` is a valid buffer of 64 epoll_events.
            let mut evs: [libc::epoll_event; 64] = unsafe { std::mem::zeroed() };
            let n = unsafe { libc::epoll_wait(self.epfd, evs.as_mut_ptr(), 64, timeout_ms) };
            if n < 0 {
                return None;
            }
            let mut woken = false;
            // index access on purpose: `epoll_event` is `#[repr(packed)]`, so the `u64` field must
            // be read by value out of the array element (an iterator ref would be unaligned).
            #[allow(clippy::needless_range_loop)]
            for idx in 0..n as usize {
                let data = evs[idx].u64; // copy out of the packed epoll_event
                if data == SHUTDOWN {
                    // drain the eventfd, so the next wait blocks again
                    let mut v: u64 = 0;
                    // SAFETY: reads 8 bytes into a valid u64 from our own eventfd.
                    unsafe { libc::read(self.evfd, std::ptr::addr_of_mut!(v).cast(), 8) };
                    woken = true;
                    continue;
                }
                // EPOLLONESHOT disarmed the fd; it is re-armed when its task next parks
                out.push(data);
            }
            Some(woken)
        }
        pub fn wake(&self) {
            let one: u64 = 1;
            // SAFETY: writes 8 bytes from a valid u64 to our own eventfd.
            unsafe { libc::write(self.evfd, std::ptr::addr_of!(one).cast(), 8) };
        }
        pub fn close(&self) {
            // SAFETY: closing fds this poller owns, once (at scheduler free).
            unsafe {
                libc::close(self.epfd);
                libc::close(self.evfd);
            }
        }
    }

    #[cfg(any(
        target_os = "freebsd",
        target_os = "openbsd",
        target_os = "netbsd",
        target_os = "dragonfly",
        target_os = "macos",
        target_os = "ios"
    ))]
    pub struct Poller {
        kq: i32,
    }

    /// `EVFILT_USER` ident used for the shutdown wakeup (no fd needed on kqueue).
    #[cfg(any(
        target_os = "freebsd",
        target_os = "openbsd",
        target_os = "netbsd",
        target_os = "dragonfly",
        target_os = "macos",
        target_os = "ios"
    ))]
    const WAKE_IDENT: usize = 0;

    #[cfg(any(
        target_os = "freebsd",
        target_os = "openbsd",
        target_os = "netbsd",
        target_os = "dragonfly",
        target_os = "macos",
        target_os = "ios"
    ))]
    impl Poller {
        fn change(&self, ident: usize, filter: i32, flags: u32, fflags: u32, data: u64) {
            // SAFETY: a zeroed kevent is valid (covers platform-specific trailing fields); the
            // changelist is one valid element and no eventlist is requested.
            unsafe {
                let mut kev: libc::kevent = std::mem::zeroed();
                kev.ident = ident as _;
                kev.filter = filter as _;
                kev.flags = flags as _;
                kev.fflags = fflags as _;
                kev.udata = data as usize as _;
                libc::kevent(self.kq, &kev, 1, std::ptr::null_mut(), 0, std::ptr::null());
            }
        }
        pub fn new() -> Poller {
            // SAFETY: plain kqueue creation; closed in `close`.
            let kq = unsafe { libc::kqueue() };
            if kq >= 0 {
                // SAFETY: setting close-on-exec on our own fd.
                unsafe { libc::fcntl(kq, libc::F_SETFD, libc::FD_CLOEXEC) };
            }
            let p = Poller { kq };
            // The shutdown wakeup: a user event, triggered by `wake` (EV_CLEAR → auto-reset).
            p.change(
                WAKE_IDENT,
                libc::EVFILT_USER.into(),
                (libc::EV_ADD | libc::EV_CLEAR).into(),
                0,
                0,
            );
            p
        }
        pub fn add(&self, fd: i32, want_write: bool, data: u64) {
            let filter = if want_write {
                libc::EVFILT_WRITE
            } else {
                libc::EVFILT_READ
            };
            // EV_ONESHOT: the kernel removes the registration after it fires (one-shot contract).
            self.change(
                fd as usize,
                filter.into(),
                (libc::EV_ADD | libc::EV_ONESHOT).into(),
                0,
                data,
            );
        }
        /// Waits up to `timeout_ms` (-1: no limit) for ready fds, appending their data to `out`.
        pub fn wait(&self, out: &mut Vec<u64>, timeout_ms: i32) -> Option<bool> {
            // SAFETY: `evs` is a valid buffer of 64 kevents; a null timeout blocks indefinitely.
            let mut evs: [libc::kevent; 64] = unsafe { std::mem::zeroed() };
            let ts = libc::timespec {
                tv_sec: (timeout_ms.max(0) / 1000) as _,
                tv_nsec: ((timeout_ms.max(0) % 1000) as i64 * 1_000_000) as _,
            };
            let tsp: *const libc::timespec = if timeout_ms < 0 {
                std::ptr::null()
            } else {
                &ts
            };
            let n =
                unsafe { libc::kevent(self.kq, std::ptr::null(), 0, evs.as_mut_ptr(), 64, tsp) };
            if n < 0 {
                return None;
            }
            let mut shutdown = false;
            for ev in &evs[..n as usize] {
                if ev.filter as i32 == libc::EVFILT_USER as i32 {
                    shutdown = true;
                    continue;
                }
                // An EV_ERROR result (e.g. fd closed under us) still re-readies the task, which
                // then observes the error on its next I/O call — same as epoll's EPOLLERR.
                out.push(ev.udata as usize as u64);
            }
            Some(shutdown)
        }
        pub fn wake(&self) {
            self.change(
                WAKE_IDENT,
                libc::EVFILT_USER.into(),
                0,
                libc::NOTE_TRIGGER,
                0,
            );
        }
        pub fn close(&self) {
            // SAFETY: closing the kqueue this poller owns, once (at scheduler free).
            unsafe { libc::close(self.kq) };
        }
    }
}

/// Pack (fd, task) into the poller's per-registration `u64` (epoll data / kqueue udata) so a
/// ready event carries both the fd and the task (to re-ready) with no side table. `task` fits in
/// 32 bits in practice.
#[inline]
fn pack_fd_task(fd: i32, task: usize) -> u64 {
    ((fd as u32 as u64) << 32) | (task as u64 & 0xffff_ffff)
}

struct Sched {
    chans: Table<Chan>,
    nchans: AtomicUsize, // channels made so far
    tasks: Table<TaskSlot>,
    ntasks: AtomicUsize, // task slots made so far
    /// slots of finished tasks, for the next spawns (a server spawns a task per connection: its
    /// table must not grow with every connection it has ever had)
    free_ids: Mutex<Vec<usize>>,
    /// tasks spawned and not finished: the nursery is done when it reaches 0
    /// ready tasks made ready off the pool's workers (the main thread)
    inject: Mutex<VecDeque<usize>>,
    n_inject: AtomicUsize,
    /// one run queue per worker (set when the pool starts)
    locals: OnceLock<Box<[Mutex<VecDeque<usize>>]>>,
    nworkers: AtomicUsize,
    /// idle workers sleep here; `idle` counts them so a wakeup is signalled only when one sleeps
    sleep: Mutex<()>,
    cv: std::sync::Condvar,
    idle: AtomicUsize,
    n_parked: AtomicUsize, // tasks waiting on socket readiness (armed in `poller`)
    live: AtomicUsize,
    budget: AtomicI64,
    done: AtomicBool,
    result: AtomicI64,
    par: AtomicBool, // parMap / servers: finish when ALL tasks are done (no single root)
    allocs: Mutex<Vec<i64>>, // state blocks of tasks spawned off the pool, freed at run end
    /// socket readiness. No thread of its own: a worker that runs out of tasks while sockets
    /// wait polls it (one at a time, `polling`), so a ready socket's task runs on the thread that
    /// saw it; a busy worker polls it without waiting once `IO_EVERY` has passed since its last look
    poller: Shard,
    polling: AtomicBool,
    /// a wake-up of the poller is pending (at most one `poller.wake` per poll)
    nudged: AtomicBool,
}

/// How long a busy worker goes without looking at socket readiness while sockets wait (by time, not
/// steps: a step may be a long computation). The clock is read only while some socket waits.
const IO_EVERY: std::time::Duration = std::time::Duration::from_micros(500);

// A step runs on a worker thread. When it decides to park on a socket fd it stashes (fd,
// want_write) in PARK_FD; when it finds a channel empty it notes the endpoint in WAIT_EP; the worker
// consumes both right after `step` returns. WORKER names the scheduler and worker index of this
// thread (0 = not a worker), and NEXT is that worker's run-next slot.
thread_local! {
    static PARK_FD: std::cell::Cell<Option<(i32, bool)>> = const { std::cell::Cell::new(None) };
    /// the endpoint the current step found empty last (`axion_sess_pending`), i.e. the one it
    /// blocks on when it returns 0
    static WAIT_EP: std::cell::Cell<Option<usize>> = const { std::cell::Cell::new(None) };
    static WORKER: std::cell::Cell<(i64, usize)> = const { std::cell::Cell::new((0, 0)) };
    static NEXT: std::cell::Cell<Option<usize>> = const { std::cell::Cell::new(None) };
    /// run-next turns taken in a row (see `find_task`)
    static NEXT_RUN: std::cell::Cell<u32> = const { std::cell::Cell::new(0) };
    /// tasks this worker has taken (see `INJECT_EVERY`)
    static TAKEN: std::cell::Cell<u32> = const { std::cell::Cell::new(0) };
}

/// Run-next turns a worker takes in a row before its queue goes first: two tasks messaging each
/// other hand the slot back and forth, and must not starve the queue (Go and Tokio cap it too).
const NEXT_LIMIT: u32 = 32;

/// Every this many tasks a worker takes, it looks at the shared queue first: a worker whose own
/// queue never empties (a task that loops) would otherwise never reach the tasks readied off the
/// pool (Go checks its global queue every 61 rounds too).
const INJECT_EVERY: u32 = 61;

// panic=abort in this crate ⇒ a mutex can never be poisoned; recover the guard regardless.
#[inline]
fn lock<T>(m: &Mutex<T>) -> MutexGuard<'_, T> {
    m.lock().unwrap_or_else(|e| e.into_inner())
}
#[inline]
unsafe fn sched<'a>(p: i64) -> &'a Sched {
    &*(p as *const Sched)
}

#[no_mangle]
pub extern "C" fn axion_sess_new() -> i64 {
    // One epoll instance + eventfd (registered, so `wake` breaks a worker's `epoll_wait` at once).
    let s = Box::new(Sched {
        chans: Table::new(),
        nchans: AtomicUsize::new(0),
        tasks: Table::new(),
        ntasks: AtomicUsize::new(0),
        free_ids: Mutex::new(Vec::new()),
        inject: Mutex::new(VecDeque::new()),
        n_inject: AtomicUsize::new(0),
        locals: OnceLock::new(),
        nworkers: AtomicUsize::new(0),
        sleep: Mutex::new(()),
        cv: std::sync::Condvar::new(),
        idle: AtomicUsize::new(0),
        n_parked: AtomicUsize::new(0),
        live: AtomicUsize::new(0),
        budget: AtomicI64::new(2_000_000_000),
        done: AtomicBool::new(false),
        result: AtomicI64::new(0),
        par: AtomicBool::new(false),
        allocs: Mutex::new(Vec::new()),
        poller: Shard::new(),
        polling: AtomicBool::new(false),
        nudged: AtomicBool::new(false),
    });
    Box::into_raw(s) as i64
}

/// The channel of endpoint `ep`, and `ep`'s side of it.
#[inline]
fn chan_of(s: &Sched, ep: usize) -> (&Chan, usize) {
    (s.chans.get(ep / 2), ep % 2)
}

/// This thread's worker index in scheduler `sp`, if it is one of its workers.
#[inline]
fn my_worker(sp: i64) -> Option<usize> {
    let (p, i) = WORKER.with(|w| w.get());
    (p == sp).then_some(i)
}

/// Tasks a worker's own queue must hold before it wakes a sleeping worker to help. A worker that
/// readies one task (a send, a ready socket) runs it itself right after its step; waking another
/// worker for every such task, with more workers than work, made each request a sleep and a
/// wake-up (a futex call and a thread switch each): an echo server at 8 workers cost 9.5 µs of
/// CPU per request, 2.6 at 1. A backlog that grows brings in help.
const WAKE_BACKLOG: usize = 2;

/// Wake one sleeping worker if any sleeps. The fence pairs with the one in `park`: either the
/// sleeper sees the work just queued, or this sees the sleeper's `idle` and signals it (under the
/// sleep lock, so the signal cannot fall between its last check and its wait).
fn wake_one(s: &Sched) {
    fence(AtOrd::SeqCst);
    if s.idle.load(AtOrd::SeqCst) > 0 {
        let _g = lock(&s.sleep);
        s.cv.notify_one();
    } else if s.polling.load(AtOrd::SeqCst) && !s.nudged.swap(true, AtOrd::SeqCst) {
        // no worker asleep, but one waits for sockets: let it come back for the queued task
        s.poller.wake();
    }
}

/// Make task `t` runnable. On one of this scheduler's workers: into its run-next slot when `next`
/// (a task woken by a message runs right after the sender's step, on the same thread; the task it
/// displaces goes to the worker's queue, where others can steal it), else onto its queue.
/// Anywhere else: onto the shared `inject` queue.
fn make_ready(s: &Sched, sp: i64, t: usize, next: bool) {
    match (my_worker(sp), s.locals.get()) {
        (Some(w), Some(locals)) => {
            let spill = if next {
                NEXT.with(|n| n.replace(Some(t)))
            } else {
                Some(t)
            };
            if let Some(u) = spill {
                let backlog = {
                    let mut q = lock(&locals[w]);
                    q.push_back(u);
                    q.len()
                };
                if backlog >= WAKE_BACKLOG {
                    wake_one(s);
                }
            }
        }
        _ => {
            lock(&s.inject).push_back(t);
            s.n_inject.fetch_add(1, AtOrd::SeqCst);
            wake_one(s);
        }
    }
}

#[no_mangle]
pub unsafe extern "C" fn axion_sess_channel(sched_p: i64) -> i64 {
    let s = sched(sched_p);
    let k = s.nchans.fetch_add(1, AtOrd::Relaxed);
    (2 * k) as i64 // ends 2k and 2k+1
}

#[no_mangle]
pub unsafe extern "C" fn axion_sess_send(sched_p: i64, ep: i64, v: i64) {
    let s = sched(sched_p);
    let (c, side) = chan_of(s, ep as usize);
    let peer = 1 - side;
    let w = {
        let mut g = lock(&c.m);
        g.q[peer].push_back(v);
        std::mem::replace(&mut g.waiter[peer], NO_WAITER)
    };
    // ready the task blocked receiving at the other end, if any (it runs next on this thread)
    if w != NO_WAITER {
        make_ready(s, sched_p, w, true);
    }
}

#[no_mangle]
pub unsafe extern "C" fn axion_sess_pending(sched_p: i64, ep: i64) -> i64 {
    let s = sched(sched_p);
    let (c, side) = chan_of(s, ep as usize);
    let has = !lock(&c.m).q[side].is_empty();
    if !has {
        // the step blocks on `ep` next (a `recv`/`offer` with nothing queued returns 0 at once):
        // the worker records it as the endpoint's waiter (see `sess_worker`)
        WAIT_EP.with(|w| w.set(Some(ep as usize)));
    }
    i64::from(has)
}

#[no_mangle]
pub unsafe extern "C" fn axion_sess_recv(sched_p: i64, ep: i64) -> i64 {
    let s = sched(sched_p);
    let (c, side) = chan_of(s, ep as usize);
    let v = lock(&c.m).q[side].pop_front();
    v.unwrap_or(0)
}

/// Register that the CURRENT step is parking on a socket fd (async sockets, Stage 1): after a
/// non-blocking net op returned [`AX_NET_WOULDBLOCK`], the step calls this and then returns 0
/// (blocked). The scheduler routes it to the fd-poll wakeup path instead of the channel path.
/// `want_write != 0` polls for writability (a would-block `send`); otherwise readability.
/// `sched_p` is unused (the record is stashed thread-locally until the worker re-locks) but kept
/// in the signature so the compiler lowers it like the other `axion_sess_*` ops.
#[no_mangle]
pub extern "C" fn axion_sess_park_fd(_sched_p: i64, fd: i64, want_write: i64) {
    PARK_FD.with(|p| p.set(Some((fd as i32, want_write != 0))));
}

/// A zeroed task-state block, handed to `axion_sess_spawn` (which decides when it is freed).
#[no_mangle]
pub unsafe extern "C" fn axion_sess_alloc(_sched_p: i64, nbytes: i64) -> i64 {
    let p = libc::calloc(1, if nbytes < 8 { 8 } else { nbytes } as usize) as i64;
    if p == 0 {
        oom();
    }
    p
}

/// Start a task. One spawned by a running task (on a worker) gets a recycled slot if one is free,
/// and its state block is freed when it finishes; one spawned off the pool keeps its block until
/// the scheduler is freed, as its result may be read after the run.
#[no_mangle]
pub unsafe extern "C" fn axion_sess_spawn(sched_p: i64, step: i64, state: i64) {
    let s = sched(sched_p);
    let owned = my_worker(sched_p).is_some();
    let i = if owned {
        lock(&s.free_ids).pop()
    } else {
        lock(&s.allocs).push(state);
        None
    }
    .unwrap_or_else(|| s.ntasks.fetch_add(1, AtOrd::SeqCst));
    s.live.fetch_add(1, AtOrd::SeqCst);
    let t = s.tasks.get(i);
    t.step.store(step, AtOrd::Relaxed);
    t.state.store(state, AtOrd::Relaxed);
    t.owned.store(owned, AtOrd::Relaxed);
    make_ready(s, sched_p, i, false);
}

/// Poll socket readiness for up to `timeout_ms` (0: just look) on worker `w`: the first ready task
/// runs next on this worker, the others go on its queue (a sleeping worker is woken to steal them
/// only if they make a backlog, `WAKE_BACKLOG`).
fn poll_io(s: &Sched, w: usize, timeout_ms: i32, buf: &mut Vec<u64>) {
    buf.clear();
    let woke = s.poller.wait(buf, timeout_ms);
    if woke == Some(true) {
        s.nudged.store(false, AtOrd::SeqCst);
    }
    if buf.is_empty() {
        return;
    }
    s.n_parked.fetch_sub(buf.len(), AtOrd::SeqCst);
    let Some(locals) = s.locals.get() else { return };
    for d in buf.iter() {
        let t = (d & 0xffff_ffff) as usize;
        let spill = NEXT.with(|n| {
            if n.get().is_none() {
                n.set(Some(t));
                None
            } else {
                Some(t)
            }
        });
        if let Some(u) = spill {
            lock(&locals[w]).push_back(u);
        }
    }
    if lock(&locals[w]).len() >= WAKE_BACKLOG {
        wake_one(s);
    }
}

/// Wake every idle worker and a polling one — used when `done` is set so all pool threads observe
/// it and exit promptly (the eventfd write breaks an `epoll_wait` at once).
unsafe fn wake_all(s: &Sched) {
    {
        let _g = lock(&s.sleep);
        s.cv.notify_all();
    }
    s.poller.wake();
}

/// The next task for worker `w`: its run-next slot, its own queue, the shared queue, then one
/// stolen from the back of another worker's queue. After `NEXT_LIMIT` run-next turns in a row the
/// slot's task goes to the back of the queue, and the queue's first task runs.
fn find_task(s: &Sched, w: usize) -> Option<usize> {
    let locals = s.locals.get()?;
    let taken = TAKEN.with(|c| {
        c.set(c.get().wrapping_add(1));
        c.get()
    });
    if taken.is_multiple_of(INJECT_EVERY) && s.n_inject.load(AtOrd::SeqCst) > 0 {
        if let Some(t) = lock(&s.inject).pop_front() {
            s.n_inject.fetch_sub(1, AtOrd::SeqCst);
            if let Some(u) = NEXT.with(|n| n.take()) {
                lock(&locals[w]).push_front(u);
            }
            return Some(t);
        }
    }
    if let Some(t) = NEXT.with(|n| n.take()) {
        let turns = NEXT_RUN.with(|c| c.get());
        if turns < NEXT_LIMIT {
            NEXT_RUN.with(|c| c.set(turns + 1));
            return Some(t);
        }
        let mut q = lock(&locals[w]);
        q.push_back(t);
        NEXT_RUN.with(|c| c.set(0));
        return q.pop_front();
    }
    NEXT_RUN.with(|c| c.set(0));
    if let Some(t) = lock(&locals[w]).pop_front() {
        return Some(t);
    }
    if s.n_inject.load(AtOrd::SeqCst) > 0 {
        if let Some(t) = lock(&s.inject).pop_front() {
            s.n_inject.fetch_sub(1, AtOrd::SeqCst);
            return Some(t);
        }
    }
    let n = locals.len();
    (1..n).find_map(|d| lock(&locals[(w + d) % n]).pop_back())
}

/// Is any task queued anywhere (a sleeping worker's last check)?
fn has_work(s: &Sched) -> bool {
    s.n_inject.load(AtOrd::SeqCst) > 0
        || s.locals
            .get()
            .is_some_and(|ls| ls.iter().any(|q| !lock(q).is_empty()))
}

/// Sleep until work may be there (or 50 ms, a safety net against a missed signal). A timeout with
/// every worker asleep (so no step running), nothing queued, no socket wait and the nursery not
/// done is a deadlock: the unfinished tasks are blocked on channels whose sends will never come
/// (types forbid this). Counting running or blocked tasks instead would put a counter shared by
/// every worker on every step.
fn park(s: &Sched) {
    let g = lock(&s.sleep);
    s.idle.fetch_add(1, AtOrd::SeqCst);
    fence(AtOrd::SeqCst);
    if has_work(s) || s.done.load(AtOrd::SeqCst) {
        s.idle.fetch_sub(1, AtOrd::SeqCst);
        return;
    }
    let (g, to) =
        s.cv.wait_timeout(g, std::time::Duration::from_millis(50))
            .unwrap_or_else(|e| e.into_inner());
    let all_idle = s.idle.load(AtOrd::SeqCst) == s.nworkers.load(AtOrd::SeqCst);
    s.idle.fetch_sub(1, AtOrd::SeqCst);
    drop(g);
    if to.timed_out()
        && all_idle
        && s.n_parked.load(AtOrd::SeqCst) == 0
        && !has_work(s)
        && !s.done.load(AtOrd::SeqCst)
    {
        eprintln!("session scheduler: no progress (deadlock)");
        std::process::exit(1);
    }
}

/// One worker: take a task, run its step, then finish it, re-queue it, or record what it waits on.
unsafe fn sess_worker(sched_p: i64, w: usize) {
    let s = sched(sched_p);
    WORKER.with(|c| c.set((sched_p, w)));
    let locals = s
        .locals
        .get()
        .expect("run queues are set before the workers start");
    let mut steps: i64 = 0;
    let mut last_io = std::time::Instant::now();
    let mut io_buf: Vec<u64> = Vec::new();
    loop {
        if s.done.load(AtOrd::SeqCst) {
            break;
        }
        // a busy worker looks for ready sockets now and then, so compute cannot starve them
        if s.n_parked.load(AtOrd::Relaxed) > 0 && last_io.elapsed() >= IO_EVERY {
            last_io = std::time::Instant::now();
            if !s.polling.swap(true, AtOrd::SeqCst) {
                poll_io(s, w, 0, &mut io_buf);
                s.polling.store(false, AtOrd::SeqCst);
            }
        }
        let Some(i) = find_task(s, w) else {
            // out of tasks: wait for sockets if some wait and no other worker does, else sleep
            // (the 50 ms limit lets the poller notice `done` and the deadlock check run)
            if s.n_parked.load(AtOrd::SeqCst) > 0 && !s.polling.swap(true, AtOrd::SeqCst) {
                if !has_work(s) {
                    poll_io(s, w, 50, &mut io_buf);
                    last_io = std::time::Instant::now();
                }
                s.polling.store(false, AtOrd::SeqCst);
            } else {
                park(s);
            }
            continue;
        };
        // the step budget (a runaway safety net), charged in batches to keep its counter cold
        steps += 1;
        if steps == 1024 {
            steps = 0;
            if s.budget.fetch_sub(1024, AtOrd::Relaxed) <= 1024 {
                eprintln!("session scheduler: budget exhausted");
                std::process::exit(1);
            }
        }
        let t = s.tasks.get(i);
        let step = std::mem::transmute::<i64, SessStep>(t.step.load(AtOrd::Relaxed));
        let st = t.state.load(AtOrd::Relaxed);
        WAIT_EP.with(|c| c.set(None));
        let fin = step(sched_p, st); // runs in parallel with the other workers
        let park_fd = PARK_FD.with(|p| p.take()); // consume any fd-park the step registered
        let wait_ep = WAIT_EP.with(|c| c.take());

        if fin == 1 {
            // A `bound` nursery's value is its root task's result, but the nursery ends only once
            // EVERY task has finished: a child still running when the root returns completes its
            // protocol (session typing guarantees it can) and frees what it holds, instead of being
            // abandoned with its queued messages. parMap (`par`) has no root. A task's children
            // are counted when spawned, during its steps, so the count reaches 0 only at the last.
            // (The root, slot 0, is spawned off the pool, so its slot is never reused.)
            if !s.par.load(AtOrd::Relaxed) && i == 0 {
                s.result.store(*(st as *const i64), AtOrd::SeqCst);
            }
            if t.owned.load(AtOrd::Relaxed) {
                libc::free(st as *mut libc::c_void);
                lock(&s.free_ids).push(i);
            }
            if s.live.fetch_sub(1, AtOrd::SeqCst) == 1 {
                s.done.store(true, AtOrd::SeqCst);
                wake_all(s);
                break;
            }
        } else if fin == 2 {
            // the task looped (a recursive tail call): run it again, after the queued ones
            lock(&locals[w]).push_back(i);
        } else if let Some((fd, want_write)) = park_fd {
            // Blocked on a socket: arm the fd; a polling worker readies the task when it is ready.
            s.n_parked.fetch_add(1, AtOrd::SeqCst);
            // (a worker already in `epoll_wait` sees it: epoll reports fds armed during a wait)
            s.poller.add(fd, want_write, pack_fd_task(fd, i));
        } else if let Some(ep) = wait_ep {
            // Blocked receiving on `ep`: become its waiter, unless a message arrived while the
            // step ran (checked under the channel's lock, which every send to it takes) — then
            // run again at once.
            let (c, side) = chan_of(s, ep);
            let mut g = lock(&c.m);
            if g.q[side].is_empty() {
                g.waiter[side] = i;
            } else {
                drop(g);
                NEXT.with(|n| {
                    if let Some(u) = n.replace(Some(i)) {
                        lock(&locals[w]).push_back(u);
                    }
                });
            }
        } else {
            // blocked on nothing known (no step does this): run it again rather than lose it
            lock(&locals[w]).push_back(i);
        }
    }
    WORKER.with(|c| c.set((0, 0)));
    NEXT.with(|n| n.set(None));
}

fn sess_nthreads() -> usize {
    if let Ok(env) = std::env::var("AXION_SESS_THREADS") {
        if let Ok(n) = env.parse::<usize>() {
            if n > 0 {
                return n;
            }
        }
    }
    std::thread::available_parallelism().map_or(1, |n| n.get().min(8))
}

/// Run the pool until `done`, then join: `nthreads` workers, which also poll socket readiness. On
/// `done` a worker calls `wake_all`, which wakes the sleeping workers and a polling one.
unsafe fn run_pool(sched_p: i64) {
    let s = sched(sched_p);
    let n = sess_nthreads();
    let _ = s
        .locals
        .set((0..n).map(|_| Mutex::new(VecDeque::new())).collect());
    s.nworkers.store(n, AtOrd::SeqCst);
    let mut handles = Vec::new();
    for w in 0..n {
        let p = sched_p; // i64 is Send; each thread derefs it.
                         // a worker runs task code, which may recurse: a stack as large as the pool's, so its
                         // recursion meets a segment boundary (`segstack`) before the end of the stack
        let h = std::thread::Builder::new()
            .stack_size(1 << 28)
            .spawn(move || unsafe {
                let _guard = stack_guard::enter(1 << 28);
                sess_worker(p, w)
            });
        handles
            .push(h.unwrap_or_else(|_| std::thread::spawn(move || unsafe { sess_worker(p, w) })));
    }
    for h in handles {
        let _ = h.join();
    }
}

/// Free the task-state blocks and the poller's fds, then the Sched box (its tables and queues free
/// themselves).
unsafe fn sess_free(sched_p: i64) -> i64 {
    let boxed = Box::from_raw(sched_p as *mut Sched);
    boxed.poller.close();
    for &a in lock(&boxed.allocs).iter() {
        libc::free(a as *mut libc::c_void);
    }
    let result = boxed.result.load(AtOrd::SeqCst);
    drop(boxed);
    result
}

/// Run the root task (task 0) and every task it spawns on the pool until all have finished;
/// return the root's result (state[0]).
#[no_mangle]
pub unsafe extern "C" fn axion_sess_run(sched_p: i64, step: i64, state: i64) -> i64 {
    axion_sess_spawn(sched_p, step, state); // root = task 0
    run_pool(sched_p);
    sess_free(sched_p)
}

/// Like `axion_sess_run`, but runs the nursery in PAR mode: it finishes only when EVERY task has
/// completed (not just the root). Used by a socket server (async sockets, docs/async-sockets.md) so
/// the `bound` nursery waits for every spawned per-connection handler — a fire-and-forget `spawn
/// (handler s)` has no channel back to the acceptor, so root-completion is not the right join point.
/// A never-terminating acceptor keeps the pool alive until the process is killed.
#[no_mangle]
pub unsafe extern "C" fn axion_sess_run_par(sched_p: i64, step: i64, state: i64) -> i64 {
    sched(sched_p).par.store(true, AtOrd::SeqCst);
    axion_sess_spawn(sched_p, step, state); // root = task 0
    run_pool(sched_p);
    sess_free(sched_p)
}

/// Structured fork-join (parMap): one worker per input, preload each input, run all to completion,
/// then collect replies into a List (Cons/Nil, in input order).
#[no_mangle]
pub unsafe extern "C" fn axion_par_map(
    step: i64,
    state_size: i64,
    ep_slot: i64,
    inputs: i64,
) -> i64 {
    let sp = axion_sess_new();
    sched(sp).par.store(true, AtOrd::SeqCst);

    // count inputs (a Cons chain, see `CONS_HEAD`)
    let mut n = 0i64;
    let mut p = inputs;
    while is_cons(p) {
        n += 1;
        p = *((p + CONS_TAIL) as *const i64);
    }
    let mut pep: Vec<i64> = Vec::with_capacity(n.max(1) as usize);

    let mut p = inputs;
    while is_cons(p) {
        let v = *((p + CONS_HEAD) as *const i64);
        let next = *((p + CONS_TAIL) as *const i64);
        let a = axion_sess_channel(sp); // a = parent end, a+1 = child end
        let st = axion_sess_alloc(sp, state_size);
        *((st + ep_slot) as *mut i64) = a + 1; // the worker's endpoint parameter
        axion_sess_send(sp, a, v); // preload the input → worker's first recv
        axion_sess_spawn(sp, step, st);
        pep.push(a);
        axion_free(p); // parMap owns the input list — free each cons cell
        p = next;
    }

    if n > 0 {
        run_pool(sp);
    }

    // collect replies in input order into a Cons list.
    let mut list = NIL;
    let mut j = n - 1;
    while j >= 0 {
        let r = axion_sess_recv(sp, pep[j as usize]);
        list = cons_cell(r, list);
        j -= 1;
    }
    sess_free(sp);
    list
}

/// Worker↔worker `connect` (docs/async-sockets.md sibling — the concurrency-topology milestone):
/// create ONE channel, spawn the PRODUCER on one end and the CONSUMER on the other, run BOTH to
/// completion (PAR mode), and return the consumer's result (its state[0]). The producer sends
/// DIRECTLY to the consumer — a peer-to-peer edge, not routed through the parent. Deadlock-free by
/// construction: a 2-node chain is trivially rank-ordered. Like `axion_par_map`, the channel lives
/// inside this combinator's own nursery and never enters the linear/`bound` checker.
#[no_mangle]
pub unsafe extern "C" fn axion_connect(
    prod_step: i64,
    prod_size: i64,
    prod_ep: i64,
    cons_step: i64,
    cons_size: i64,
    cons_ep: i64,
) -> i64 {
    let sp = axion_sess_new();
    sched(sp).par.store(true, AtOrd::SeqCst);
    let a = axion_sess_channel(sp); // a ↔ a+1
    let ps = axion_sess_alloc(sp, prod_size);
    *((ps + prod_ep) as *mut i64) = a; // producer's endpoint = send-end `a`
    let cs = axion_sess_alloc(sp, cons_size);
    *((cs + cons_ep) as *mut i64) = a + 1; // consumer's endpoint = recv-end `a+1`
    axion_sess_spawn(sp, prod_step, ps);
    axion_sess_spawn(sp, cons_step, cs);
    run_pool(sp);
    let result = *(cs as *const i64); // consumer's result slot (state[0]) — read before sess_free
    sess_free(sp);
    result
}

/// Worker↔worker CHAIN `pipe3` — the N=3 generalization of `axion_connect`: a PRODUCER (`s1`), a
/// RELAY (`s2`), and a CONSUMER (`s3`) wired by TWO internal channels (`c1`: s1→s2, `c2`: s2→s3).
/// `s1` sends on its down-end, `s2` recvs on its up-end + sends on its down-end, `s3` recvs on its
/// up-end and returns the final value (its state[0], as connect's consumer does). Data flows
/// worker→worker→worker — never through the parent. Deadlock-free by construction: the waits-for
/// graph is the chain (s3 waits s2 waits s1), rank = position, so it is acyclic. Like the other
/// combinators the channels live inside this nursery and never enter the linear/`bound` checker.
#[allow(clippy::too_many_arguments)]
#[no_mangle]
pub unsafe extern "C" fn axion_pipe3(
    s1_step: i64,
    s1_size: i64,
    s1_down: i64,
    s2_step: i64,
    s2_size: i64,
    s2_up: i64,
    s2_down: i64,
    s3_step: i64,
    s3_size: i64,
    s3_up: i64,
) -> i64 {
    let sp = axion_sess_new();
    sched(sp).par.store(true, AtOrd::SeqCst);
    let c1 = axion_sess_channel(sp); // s1 send-end c1 ↔ s2 recv-end c1+1
    let c2 = axion_sess_channel(sp); // s2 send-end c2 ↔ s3 recv-end c2+1
    let st1 = axion_sess_alloc(sp, s1_size);
    *((st1 + s1_down) as *mut i64) = c1;
    let st2 = axion_sess_alloc(sp, s2_size);
    *((st2 + s2_up) as *mut i64) = c1 + 1;
    *((st2 + s2_down) as *mut i64) = c2;
    let st3 = axion_sess_alloc(sp, s3_size);
    *((st3 + s3_up) as *mut i64) = c2 + 1;
    axion_sess_spawn(sp, s1_step, st1);
    axion_sess_spawn(sp, s2_step, st2);
    axion_sess_spawn(sp, s3_step, st3);
    run_pool(sp);
    let result = *(st3 as *const i64); // consumer's result slot (state[0]) — read before sess_free
    sess_free(sp);
    result
}

/// The size of the stack `main` runs on (`axion_run_main`).
pub const MAIN_STACK: usize = 1 << 30;

/// Run `main` (an i64()-returning fn pointer) on a large (1 GiB) stack, so deep non-tail
/// recursion grows toward RAM instead of overflowing the default stack. Running out of it ends
/// the program with `axion: stack exhausted …` ([`stack_guard`]), never a bare crash.
///
/// On glibc the main thread switches to that stack ([`big_stack`]) rather than starting a second
/// thread: once a process has two threads, glibc's `malloc`/`free` leave their single-thread fast
/// path for good, which made an allocation-heavy program (bench/trees) 40 % slower.
#[no_mangle]
pub unsafe extern "C" fn axion_run_main(fnptr: i64) -> i64 {
    let f = std::mem::transmute::<i64, extern "C" fn() -> i64>(fnptr);
    #[cfg(all(
        target_os = "linux",
        target_env = "gnu",
        any(target_arch = "x86_64", target_arch = "aarch64")
    ))]
    if !sanitized() {
        if let Some(r) = big_stack::run(f, MAIN_STACK) {
            return r;
        }
    }
    match std::thread::Builder::new()
        .stack_size(MAIN_STACK)
        .spawn(move || {
            let _guard = stack_guard::enter(MAIN_STACK);
            f()
        }) {
        Ok(h) => h.join().unwrap_or(0),
        Err(_) => f(), // fallback: run on the current stack
    }
}

/// Is a sanitizer runtime linked in (an ASan or LSan build)? LeakSanitizer does not see the
/// allocations made while the main thread runs on a `swapcontext` stack (a leak there went
/// unreported, though ASan counted it live at exit), so such a build runs `main` on a thread,
/// as before [`big_stack`]: the single-thread `malloc` fast path is a speed matter only.
#[cfg(all(
    target_os = "linux",
    target_env = "gnu",
    any(target_arch = "x86_64", target_arch = "aarch64")
))]
fn sanitized() -> bool {
    // the sanitizer runtimes export their interface; a plain build has no such symbol
    unsafe { !libc::dlsym(libc::RTLD_DEFAULT, c"__lsan_do_leak_check".as_ptr()).is_null() }
}

/// Running a function on a fresh stack in the CURRENT thread (`makecontext`/`swapcontext`), so
/// the process stays single-threaded. The stack is an `mmap` committed only as used, with a guard
/// page below it, like a thread's.
#[cfg(all(
    target_os = "linux",
    target_env = "gnu",
    any(target_arch = "x86_64", target_arch = "aarch64")
))]
mod big_stack {
    use std::cell::Cell;

    thread_local! {
        /// the function to run and its result, handed across the context switch
        static JOB: Cell<(Option<extern "C" fn() -> i64>, i64, usize)> =
            const { Cell::new((None, 0, 0)) };
    }

    extern "C" fn trampoline() {
        let (f, _, size) = JOB.with(Cell::get);
        if let Some(f) = f {
            let r = {
                let _guard = super::stack_guard::enter(size);
                f()
            };
            JOB.with(|j| j.set((None, r, size)));
        }
        // returning resumes `uc_link`, the context `run` saved
    }

    /// `f()` on a stack of `size` bytes, or `None` when the stack cannot be made (the caller
    /// then falls back to a thread).
    pub(super) unsafe fn run(f: extern "C" fn() -> i64, size: usize) -> Option<i64> {
        let page = usize::try_from(libc::sysconf(libc::_SC_PAGESIZE))
            .ok()
            .filter(|&p| p > 0)?;
        let total = size + page;
        let base = libc::mmap(
            std::ptr::null_mut(),
            total,
            libc::PROT_READ | libc::PROT_WRITE,
            libc::MAP_PRIVATE | libc::MAP_ANONYMOUS | libc::MAP_NORESERVE | libc::MAP_STACK,
            -1,
            0,
        );
        if base == libc::MAP_FAILED {
            return None;
        }
        // guard page at the low end: running off the stack faults instead of corrupting memory
        if libc::mprotect(base, page, libc::PROT_NONE) != 0 {
            libc::munmap(base, total);
            return None;
        }
        let mut back: libc::ucontext_t = std::mem::zeroed();
        let mut big: libc::ucontext_t = std::mem::zeroed();
        if libc::getcontext(&mut big) != 0 {
            libc::munmap(base, total);
            return None;
        }
        big.uc_stack.ss_sp = base.cast::<u8>().add(page).cast();
        big.uc_stack.ss_size = size;
        big.uc_link = &mut back;
        libc::makecontext(&mut big, trampoline, 0);
        JOB.with(|j| j.set((Some(f), 0, size)));
        let switched = libc::swapcontext(&mut back, &big) == 0;
        let (_, r, _) = JOB.with(Cell::get);
        libc::munmap(base, total);
        switched.then_some(r)
    }
}

/// Stack exhaustion as a clean abort. A thread that runs Axion code registers its stack
/// ([`enter`]); a fault just below that stack (its guard page) prints `axion: stack exhausted
/// (recursion too deep)` and exits with status 1, like the out-of-memory abort, instead of
/// dying of SIGSEGV with no message (a C-started program has no Rust overflow handler). Any
/// other fault goes to the handler that was installed before (Rust's, inside `axionc`), or to
/// the default action. The handler runs on its own signal stack, as the faulting one is full.
pub mod stack_guard {
    use std::cell::Cell;
    use std::sync::Once;

    thread_local! {
        /// this thread's registered stack: (lowest usable address, highest), or (0, 0)
        static BOUNDS: Cell<(usize, usize)> = const { Cell::new((0, 0)) };
    }
    static INSTALL: Once = Once::new();
    static mut PREV_SEGV: Option<libc::sigaction> = None;
    static mut PREV_BUS: Option<libc::sigaction> = None;
    const ALT_STACK: usize = 64 * 1024;
    /// how far past the registered bottom a fault still counts as an overflow (a large frame
    /// can skip the guard page) and how much the estimate of the top may be off
    const SLACK: usize = 1 << 20;

    /// The machine's physical memory in bytes, when the system reports it.
    pub fn physical_memory() -> Option<usize> {
        let (pages, page) = unsafe {
            (
                libc::sysconf(libc::_SC_PHYS_PAGES),
                libc::sysconf(libc::_SC_PAGESIZE),
            )
        };
        let pages = usize::try_from(pages).ok().filter(|&p| p > 0)?;
        let page = usize::try_from(page).ok().filter(|&p| p > 0)?;
        Some(pages.saturating_mul(page))
    }

    /// Marks the current thread's stack (`size` bytes, the thread was created with it) as an Axion
    /// stack until the returned value is dropped.
    pub fn enter(size: usize) -> Entered {
        INSTALL.call_once(install);
        // the current frame is near the top of a fresh thread's stack
        let marker = 0u8;
        let top = std::ptr::addr_of!(marker) as usize;
        BOUNDS.with(|b| b.set((top.saturating_sub(size), top)));
        let alt = unsafe { alt_stack() };
        Entered { alt }
    }

    /// Registers `(lowest usable address, highest)` as the stack this thread now runs on and
    /// returns the previous one: [`super::segstack`] moves the thread onto a new segment and
    /// back.
    pub(crate) fn swap_bounds(new: (usize, usize)) -> (usize, usize) {
        INSTALL.call_once(install);
        BOUNDS.with(|b| b.replace(new))
    }

    /// Restores the thread's state on drop (the stack is no longer an Axion one).
    pub struct Entered {
        alt: *mut libc::c_void,
    }

    impl Drop for Entered {
        fn drop(&mut self) {
            BOUNDS.with(|b| b.set((0, 0)));
            if !self.alt.is_null() {
                unsafe {
                    let ss = libc::stack_t {
                        ss_sp: std::ptr::null_mut(),
                        ss_flags: libc::SS_DISABLE,
                        ss_size: ALT_STACK,
                    };
                    libc::sigaltstack(&ss, std::ptr::null_mut());
                    libc::munmap(self.alt, ALT_STACK);
                }
            }
        }
    }

    /// A signal stack for this thread, unless it has one already (then null: nothing to free).
    unsafe fn alt_stack() -> *mut libc::c_void {
        let mut cur: libc::stack_t = std::mem::zeroed();
        if libc::sigaltstack(std::ptr::null(), &mut cur) == 0
            && cur.ss_flags & libc::SS_DISABLE == 0
        {
            return std::ptr::null_mut();
        }
        let p = libc::mmap(
            std::ptr::null_mut(),
            ALT_STACK,
            libc::PROT_READ | libc::PROT_WRITE,
            libc::MAP_PRIVATE | libc::MAP_ANON,
            -1,
            0,
        );
        if p == libc::MAP_FAILED {
            return std::ptr::null_mut();
        }
        let ss = libc::stack_t {
            ss_sp: p,
            ss_flags: 0,
            ss_size: ALT_STACK,
        };
        libc::sigaltstack(&ss, std::ptr::null_mut());
        p
    }

    fn install() {
        unsafe {
            for (sig, prev) in [
                (libc::SIGSEGV, std::ptr::addr_of_mut!(PREV_SEGV)),
                (libc::SIGBUS, std::ptr::addr_of_mut!(PREV_BUS)),
            ] {
                let mut sa: libc::sigaction = std::mem::zeroed();
                sa.sa_sigaction = handler as *const () as usize;
                sa.sa_flags = libc::SA_SIGINFO | libc::SA_ONSTACK;
                libc::sigemptyset(&mut sa.sa_mask);
                let mut old: libc::sigaction = std::mem::zeroed();
                if libc::sigaction(sig, &sa, &mut old) == 0 {
                    *prev = Some(old);
                }
            }
        }
    }

    /// `true` if a fault at `addr` is this thread's Axion stack running out.
    fn is_overflow(addr: usize) -> bool {
        let (lo, hi) = BOUNDS.with(Cell::get);
        hi != 0 && addr < lo.saturating_add(SLACK) && addr >= lo.saturating_sub(SLACK)
    }

    extern "C" fn handler(sig: i32, info: *mut libc::siginfo_t, ctx: *mut libc::c_void) {
        let addr = unsafe { (*info).si_addr() } as usize;
        if is_overflow(addr) {
            let msg = b"axion: stack exhausted (recursion too deep)\n";
            unsafe {
                libc::write(2, msg.as_ptr().cast(), msg.len());
                libc::_exit(1);
            }
        }
        // not ours: hand it to the previous handler, or let the default action happen
        unsafe {
            let prev = if sig == libc::SIGBUS {
                *std::ptr::addr_of!(PREV_BUS)
            } else {
                *std::ptr::addr_of!(PREV_SEGV)
            };
            match prev {
                Some(p)
                    if p.sa_sigaction != libc::SIG_DFL
                        && p.sa_sigaction != libc::SIG_IGN
                        && p.sa_flags & libc::SA_SIGINFO != 0 =>
                {
                    let f: extern "C" fn(i32, *mut libc::siginfo_t, *mut libc::c_void) =
                        std::mem::transmute(p.sa_sigaction);
                    f(sig, info, ctx);
                }
                Some(p) => {
                    libc::sigaction(sig, &p, std::ptr::null_mut());
                }
                None => {
                    let mut sa: libc::sigaction = std::mem::zeroed();
                    sa.sa_sigaction = libc::SIG_DFL;
                    libc::sigaction(sig, &sa, std::ptr::null_mut());
                }
            }
        }
    }
}

/// Recursion bounded by memory, not by a stack: a function that can recurse without bound (on a
/// cycle of calls, other than a loop) starts by testing whether its stack pointer is within
/// [`RED`] bytes above a multiple of [`SEG`]. If it is, it calls itself through
/// `axion_stack_grow<N>`, which runs that call on a fresh `SEG`-aligned segment and returns to the
/// old stack when it returns, so the frames already on the old stack never move. A stack that is
/// at least `SEG + RED` long always meets such a boundary before its end, so `main`'s and the
/// worker threads' stacks need no alignment; a segment's top is aligned, its check fires only
/// at its own bottom.
///
/// The segments a process holds are bounded like the interpreter's (a quarter of physical memory,
/// or `AXION_STACK_LIMIT` bytes); past that, `axion: stack exhausted (recursion too deep)`. Each
/// thread keeps one freed segment for the next, so recursion that goes back and forth across a
/// boundary does not map and unmap a segment per call.
pub mod segstack {
    use std::cell::Cell;
    use std::sync::atomic::{AtomicUsize, Ordering};
    use std::sync::OnceLock;

    /// The size and alignment of a segment (address space; pages are committed as used).
    pub const SEG: usize = 64 << 20;
    /// How close to a segment's bottom a checked function switches: room for its own frame and
    /// for the non-recursive code it calls before the next check.
    pub const RED: usize = 1 << 20;
    /// The most `i64` arguments `axion_stack_grow<N>` passes (a function with more is not checked).
    pub const MAX_ARGS: usize = 8;

    /// bytes of segments in use, across threads
    static IN_USE: AtomicUsize = AtomicUsize::new(0);

    /// a thread's freed segment, kept for its next switch
    struct Spare(Cell<usize>);
    impl Drop for Spare {
        fn drop(&mut self) {
            let base = self.0.get();
            if base != 0 {
                unsafe {
                    libc::munmap(base as *mut libc::c_void, SEG);
                }
            }
        }
    }
    thread_local! {
        static SPARE: Spare = const { Spare(Cell::new(0)) };
    }

    fn limit() -> usize {
        static LIMIT: OnceLock<usize> = OnceLock::new();
        *LIMIT.get_or_init(|| {
            if let Some(n) = std::env::var("AXION_STACK_LIMIT")
                .ok()
                .and_then(|v| v.parse::<usize>().ok())
            {
                return n;
            }
            super::stack_guard::physical_memory().map_or(usize::MAX, |m| m / 4)
        })
    }

    fn page() -> usize {
        static PAGE: OnceLock<usize> = OnceLock::new();
        *PAGE.get_or_init(|| {
            usize::try_from(unsafe { libc::sysconf(libc::_SC_PAGESIZE) })
                .ok()
                .filter(|&p| p > 0)
                .unwrap_or(4096)
        })
    }

    fn exhausted() -> ! {
        let msg = b"axion: stack exhausted (recursion too deep)\n";
        unsafe {
            libc::write(2, msg.as_ptr().cast(), msg.len());
            libc::_exit(1);
        }
    }

    /// A new segment: `SEG` bytes at a multiple of `SEG`, its lowest page a guard.
    unsafe fn map_segment() -> usize {
        let p = libc::mmap(
            std::ptr::null_mut(),
            2 * SEG,
            libc::PROT_READ | libc::PROT_WRITE,
            libc::MAP_PRIVATE | libc::MAP_ANONYMOUS | libc::MAP_NORESERVE | libc::MAP_STACK,
            -1,
            0,
        );
        if p == libc::MAP_FAILED {
            exhausted();
        }
        let start = p as usize;
        let base = (start + SEG - 1) & !(SEG - 1);
        if base > start {
            libc::munmap(start as *mut libc::c_void, base - start);
        }
        let end = start + 2 * SEG;
        if end > base + SEG {
            libc::munmap((base + SEG) as *mut libc::c_void, end - base - SEG);
        }
        libc::mprotect(base as *mut libc::c_void, page(), libc::PROT_NONE);
        base
    }

    fn take() -> usize {
        if IN_USE.fetch_add(SEG, Ordering::Relaxed) + SEG > limit() {
            exhausted();
        }
        let spare = SPARE.with(|s| s.0.replace(0));
        if spare != 0 {
            spare
        } else {
            unsafe { map_segment() }
        }
    }

    fn give_back(base: usize) {
        IN_USE.fetch_sub(SEG, Ordering::Relaxed);
        let kept = SPARE.with(|s| {
            if s.0.get() == 0 {
                s.0.set(base);
                true
            } else {
                false
            }
        });
        if !kept {
            unsafe {
                libc::munmap(base as *mut libc::c_void, SEG);
            }
        }
    }

    extern "C" fn run<F: FnOnce() -> i64>(job: *mut u8) {
        // SAFETY: `grow` passes a live `(Option<F>, i64)` it waits on
        let job = unsafe { &mut *job.cast::<(Option<F>, i64)>() };
        if let Some(f) = job.0.take() {
            job.1 = f();
        }
    }

    /// Calls `f(job)` with the stack pointer at `top`, and restores it after.
    #[cfg(target_arch = "x86_64")]
    unsafe fn call_on(top: usize, f: extern "C" fn(*mut u8), job: *mut u8) {
        std::arch::asm!(
            "mov r12, rsp",
            "mov rsp, {top}",
            "call {f}",
            "mov rsp, r12",
            top = in(reg) top,
            f = in(reg) f,
            in("rdi") job,
            out("r12") _,
            clobber_abi("C"),
        );
    }

    #[cfg(target_arch = "aarch64")]
    unsafe fn call_on(top: usize, f: extern "C" fn(*mut u8), job: *mut u8) {
        std::arch::asm!(
            "mov x20, sp",
            "mov sp, {top}",
            "blr {f}",
            "mov sp, x20",
            top = in(reg) top,
            f = in(reg) f,
            in("x0") job,
            out("x20") _,
            clobber_abi("C"),
        );
    }

    /// Elsewhere the call stays on the current stack (bounded by it, as before).
    #[cfg(not(any(target_arch = "x86_64", target_arch = "aarch64")))]
    unsafe fn call_on(_top: usize, f: extern "C" fn(*mut u8), job: *mut u8) {
        f(job);
    }

    /// `f()` on a fresh segment.
    pub fn grow<F: FnOnce() -> i64>(f: F) -> i64 {
        let base = take();
        let old = super::stack_guard::swap_bounds((base + page(), base + SEG));
        let mut job: (Option<F>, i64) = (Some(f), 0);
        unsafe {
            call_on(
                base + SEG,
                run::<F>,
                std::ptr::addr_of_mut!(job).cast::<u8>(),
            );
        }
        super::stack_guard::swap_bounds(old);
        give_back(base);
        job.1
    }
}

/// `axion_stack_grow<N>(f, a1 … aN)`: `f(a1 … aN)` on a fresh stack segment ([`segstack`]) —
/// what a recursive function's prologue calls when its stack is nearly used up.
macro_rules! stack_grow {
    ($($name:ident($($a:ident),*);)*) => {$(
        #[no_mangle]
        pub unsafe extern "C" fn $name(f: i64 $(, $a: i64)*) -> i64 {
            let f = std::mem::transmute::<i64, extern "C" fn($(stack_grow!(@i64 $a)),*) -> i64>(f);
            segstack::grow(move || f($($a),*))
        }
    )*};
    (@i64 $a:ident) => { i64 };
}
stack_grow! {
    axion_stack_grow0();
    axion_stack_grow1(a1);
    axion_stack_grow2(a1, a2);
    axion_stack_grow3(a1, a2, a3);
    axion_stack_grow4(a1, a2, a3, a4);
    axion_stack_grow5(a1, a2, a3, a4, a5);
    axion_stack_grow6(a1, a2, a3, a4, a5, a6);
    axion_stack_grow7(a1, a2, a3, a4, a5, a6, a7);
    axion_stack_grow8(a1, a2, a3, a4, a5, a6, a7, a8);
}

// ─── networking (Stage 4a) ───────────────────────────────────────────────────────────────────
// Thin TCP syscall wrappers over an fd-based ABI (functions take/return raw fds as i64), so `libc`
// is the faithful backing (std::net's owned-fd model fights the raw-fd contract). `ax_net_recv`
// returns an `axion_alloc`'d, `axion_free`-compatible String.

/// The would-block sentinel returned by the non-blocking net ops (`ax_net_accept`/`recv`/`send`)
/// when the underlying socket is `O_NONBLOCK` and the syscall returned `EAGAIN`/`EWOULDBLOCK`. It is
/// `i64::MIN` so it can never collide with a valid fd (≥0), a byte count (≥0), a real `−errno`
/// (small, `≥ −4095`), or a heap String pointer (a positive address). The scheduler treats it as
/// "park this worker on the fd"; the compiler (Stage 3) compares against `ax_net_wouldblock()`.
pub const AX_NET_WOULDBLOCK: i64 = i64::MIN;

/// Runtime-queryable value of [`AX_NET_WOULDBLOCK`] (single source of truth for the JIT + tests).
#[no_mangle]
pub extern "C" fn ax_net_wouldblock() -> i64 {
    AX_NET_WOULDBLOCK
}

#[inline]
unsafe fn errno_is_wouldblock() -> bool {
    let e = errno();
    e == libc::EAGAIN || e == libc::EWOULDBLOCK
}

/// `ax_net_set_nonblocking(fd)` → 0 on success, `−errno` on failure. Sets `O_NONBLOCK` so the
/// accept/recv/send ops surface [`AX_NET_WOULDBLOCK`] instead of blocking the scheduler thread.
#[no_mangle]
pub unsafe extern "C" fn ax_net_set_nonblocking(fd: i64) -> i64 {
    let flags = libc::fcntl(fd as libc::c_int, libc::F_GETFL, 0);
    if flags < 0 {
        return -i64::from(errno());
    }
    if libc::fcntl(fd as libc::c_int, libc::F_SETFL, flags | libc::O_NONBLOCK) < 0 {
        return -i64::from(errno());
    }
    0
}

/// `ax_net_connect(host, port)` → fd (≥0), or −errno on failure.
#[no_mangle]
pub unsafe extern "C" fn ax_net_connect(host_ptr: i64, port: i64) -> i64 {
    let mut hints: libc::addrinfo = std::mem::zeroed();
    hints.ai_family = libc::AF_UNSPEC;
    hints.ai_socktype = libc::SOCK_STREAM;
    let mut res: *mut libc::addrinfo = std::ptr::null_mut();
    let r = libc::getaddrinfo(
        host_ptr as *const libc::c_char,
        std::ptr::null(),
        &hints,
        &mut res,
    );
    if r != 0 || res.is_null() {
        return -i64::from(if r != 0 { r } else { libc::EAI_FAIL });
    }
    let mut fd = -1i32;
    let mut rp = res;
    while !rp.is_null() {
        fd = libc::socket((*rp).ai_family, (*rp).ai_socktype, (*rp).ai_protocol);
        if fd >= 0 {
            // patch the port into the resolved sockaddr (getaddrinfo left it 0).
            if (*rp).ai_family == libc::AF_INET {
                (*((*rp).ai_addr as *mut libc::sockaddr_in)).sin_port = (port as u16).to_be();
            } else {
                (*((*rp).ai_addr as *mut libc::sockaddr_in6)).sin6_port = (port as u16).to_be();
            }
            if libc::connect(fd, (*rp).ai_addr, (*rp).ai_addrlen) == 0 {
                break;
            }
            libc::close(fd);
            fd = -1;
        }
        rp = (*rp).ai_next;
    }
    libc::freeaddrinfo(res);
    if fd >= 0 {
        i64::from(fd)
    } else {
        -i64::from(errno())
    }
}

/// `ax_net_listen(port)` → listening fd (≥0), or −errno.
#[no_mangle]
pub unsafe extern "C" fn ax_net_listen(port: i64) -> i64 {
    let fd = libc::socket(libc::AF_INET, libc::SOCK_STREAM, 0);
    if fd < 0 {
        return -i64::from(errno());
    }
    let opt: libc::c_int = 1;
    libc::setsockopt(
        fd,
        libc::SOL_SOCKET,
        libc::SO_REUSEADDR,
        std::ptr::addr_of!(opt).cast(),
        std::mem::size_of::<libc::c_int>() as libc::socklen_t,
    );
    let mut addr: libc::sockaddr_in = std::mem::zeroed();
    addr.sin_family = libc::AF_INET as libc::sa_family_t;
    addr.sin_addr.s_addr = libc::INADDR_ANY.to_be();
    addr.sin_port = (port as u16).to_be();
    if libc::bind(
        fd,
        std::ptr::addr_of!(addr).cast(),
        std::mem::size_of::<libc::sockaddr_in>() as libc::socklen_t,
    ) < 0
        || libc::listen(fd, 128) < 0
    {
        let e = errno();
        libc::close(fd);
        return -i64::from(e);
    }
    i64::from(fd)
}

/// `ax_net_accept(listen_fd)` → client fd (≥0), [`AX_NET_WOULDBLOCK`] if the listen fd is
/// non-blocking and no connection is pending, or −errno. The accepted client fd is left in the
/// listen fd's blocking mode; the caller sets it non-blocking via `ax_net_set_nonblocking`.
#[no_mangle]
pub unsafe extern "C" fn ax_net_accept(listen_fd: i64) -> i64 {
    let c = libc::accept(
        listen_fd as libc::c_int,
        std::ptr::null_mut(),
        std::ptr::null_mut(),
    );
    if c >= 0 {
        i64::from(c)
    } else if errno_is_wouldblock() {
        AX_NET_WOULDBLOCK
    } else {
        -i64::from(errno())
    }
}

/// A [`wire::send`] result in the net ops' convention: `-EAGAIN` is the would-block sentinel.
fn send_result(r: i64) -> i64 {
    if r == -i64::from(libc::EAGAIN) || r == -i64::from(libc::EWOULDBLOCK) {
        AX_NET_WOULDBLOCK
    } else {
        r
    }
}

/// `ax_net_send(fd, data)` → bytes sent (uses strlen), or −errno.
#[no_mangle]
pub unsafe extern "C" fn ax_net_send(fd: i64, data_ptr: i64) -> i64 {
    let bytes = str_bytes(data_ptr);
    if wire::ANY_OUTGOING.load(AtOrd::Acquire) {
        return send_result(wire::send(fd, bytes));
    }
    let n = libc::send(
        fd as libc::c_int,
        data_ptr as *const libc::c_void,
        bytes.len(),
        libc::MSG_NOSIGNAL,
    );
    if n >= 0 {
        n as i64
    } else if errno_is_wouldblock() {
        AX_NET_WOULDBLOCK
    } else {
        -i64::from(errno())
    }
}

/// `ax_net_send_buf(fd, buf, off, len)` → bytes sent from `buf[off..off+len]`, [`AX_NET_WOULDBLOCK`],
/// or −errno. Aborts if the range is not inside the buffer.
#[no_mangle]
pub unsafe extern "C" fn ax_net_send_buf(fd: i64, buf: i64, off: i64, len: i64) -> i64 {
    let n = blen(buf);
    if off < 0 || len < 0 || off > n || len > n - off {
        bounds_abort("netSendBuf", off.saturating_add(len), n + 1);
    }
    if wire::ANY_OUTGOING.load(AtOrd::Acquire) {
        let bytes =
            std::slice::from_raw_parts((buf as *const u8).add(8 + off as usize), len as usize);
        return send_result(wire::send(fd, bytes));
    }
    let r = libc::send(
        fd as libc::c_int,
        (buf as *const u8).add(8 + off as usize) as *const libc::c_void,
        len as usize,
        libc::MSG_NOSIGNAL,
    );
    if r >= 0 {
        r as i64
    } else if errno_is_wouldblock() {
        AX_NET_WOULDBLOCK
    } else {
        -i64::from(errno())
    }
}

/// `ax_net_recv(fd)` → a fresh `axion_free`-compatible String ("" on orderly close/error), or
/// [`AX_NET_WOULDBLOCK`] if the fd is non-blocking and no data is ready. Note "" (orderly close,
/// `recv` == 0) is DISTINCT from the would-block sentinel, so the caller can tell "peer closed"
/// (stop) from "not ready yet" (park).
#[no_mangle]
pub unsafe extern "C" fn ax_net_recv(fd: i64) -> i64 {
    // not zeroed: `recv` writes the first `n` bytes and only those are read (zeroing 4 KiB per
    // call was most of a request's instructions in the echo server)
    let mut buf = std::mem::MaybeUninit::<[u8; 4096]>::uninit();
    let n = libc::recv(fd as libc::c_int, buf.as_mut_ptr().cast(), 4095, 0);
    if n > 0 {
        alloc_str(std::slice::from_raw_parts(
            buf.as_ptr().cast::<u8>(),
            n as usize,
        ))
    } else if n < 0 && errno_is_wouldblock() {
        AX_NET_WOULDBLOCK
    } else {
        alloc_str(b"")
    }
}

/// `ax_net_close(fd)` → 0. Returns an i64 (not void) so the session codegen can treat every socket
/// op as a value-returning `RtCall` uniformly (the result is discarded).
#[no_mangle]
pub unsafe extern "C" fn ax_net_close(fd: i64) -> i64 {
    wire::forget(fd);
    libc::close(fd as libc::c_int);
    0
}

// ─── unix sockets, binary messages with file descriptors, poll, memory maps ─────────────────────
// What a Wayland server needs from the OS: a listening unix socket, `poll` over every client,
// messages that carry fds (`SCM_RIGHTS`), memfds for the data it hands out, and shared memory
// mapped from the fds clients send. The logic lives in `wire` (plain Rust the interpreter calls
// too); the `ax_*` symbols are the native ABI over it. A received fd waits in its socket's queue
// until `netTakeFd` takes it; an fd given to `netSendFd` waits until the next send carries it.

pub mod wire {
    use std::collections::{HashMap, VecDeque};
    use std::sync::Mutex;

    /// The most fds one message carries (libwayland's limit).
    pub const MAX_FDS: usize = 28;

    #[derive(Default)]
    struct Queues {
        /// fds received on a socket, oldest first
        incoming: HashMap<i32, VecDeque<i32>>,
        /// fds to go out with a socket's next send
        outgoing: HashMap<i32, VecDeque<i32>>,
    }
    static QUEUES: Mutex<Option<Queues>> = Mutex::new(None);
    /// Set once any fd is queued to be sent: until then a send needs no look at the queues (the
    /// socket servers' hot path stays a plain `send`).
    pub static ANY_OUTGOING: std::sync::atomic::AtomicBool =
        std::sync::atomic::AtomicBool::new(false);

    fn with_queues<R>(f: impl FnOnce(&mut Queues) -> R) -> R {
        let mut g = QUEUES.lock().unwrap_or_else(|e| e.into_inner());
        f(g.get_or_insert_with(Queues::default))
    }

    fn errno() -> i64 {
        i64::from(std::io::Error::last_os_error().raw_os_error().unwrap_or(5))
    }

    fn sockaddr(path: &[u8]) -> Option<(libc::sockaddr_un, libc::socklen_t)> {
        // SAFETY: a zeroed sockaddr_un is a valid value
        let mut a: libc::sockaddr_un = unsafe { std::mem::zeroed() };
        if path.is_empty() || path.len() >= a.sun_path.len() || path.contains(&0) {
            return None;
        }
        a.sun_family = libc::AF_UNIX as libc::sa_family_t;
        for (d, s) in a.sun_path.iter_mut().zip(path) {
            *d = *s as libc::c_char;
        }
        let len = std::mem::size_of::<libc::sa_family_t>() + path.len() + 1;
        Some((a, len as libc::socklen_t))
    }

    /// A listening unix socket at `path` → its fd, or -errno. A socket file left by a server
    /// that is gone is replaced; one a live server answers on is `-EADDRINUSE`.
    pub fn unix_listen(path: &[u8]) -> i64 {
        let Some((addr, len)) = sockaddr(path) else {
            return -i64::from(libc::EINVAL);
        };
        // SAFETY: plain socket syscalls on fds this function owns
        unsafe {
            let probe = libc::socket(libc::AF_UNIX, libc::SOCK_STREAM | libc::SOCK_CLOEXEC, 0);
            if probe >= 0 {
                let live = libc::connect(probe, std::ptr::addr_of!(addr).cast(), len) == 0;
                libc::close(probe);
                if live {
                    return -i64::from(libc::EADDRINUSE);
                }
            }
            let cpath = std::ffi::CString::new(path).unwrap_or_default();
            libc::unlink(cpath.as_ptr());
            let fd = libc::socket(libc::AF_UNIX, libc::SOCK_STREAM | libc::SOCK_CLOEXEC, 0);
            if fd < 0 {
                return -errno();
            }
            if libc::bind(fd, std::ptr::addr_of!(addr).cast(), len) < 0 || libc::listen(fd, 128) < 0
            {
                let e = errno();
                libc::close(fd);
                return -e;
            }
            i64::from(fd)
        }
    }

    /// A connection to the unix socket at `path` → its fd, or -errno.
    pub fn unix_connect(path: &[u8]) -> i64 {
        let Some((addr, len)) = sockaddr(path) else {
            return -i64::from(libc::EINVAL);
        };
        // SAFETY: plain socket syscalls on an fd this function owns
        unsafe {
            let fd = libc::socket(libc::AF_UNIX, libc::SOCK_STREAM | libc::SOCK_CLOEXEC, 0);
            if fd < 0 {
                return -errno();
            }
            if libc::connect(fd, std::ptr::addr_of!(addr).cast(), len) < 0 {
                let e = errno();
                libc::close(fd);
                return -e;
            }
            i64::from(fd)
        }
    }

    /// The fds of `fds` that are readable, hung up or in error after waiting at most `timeout`
    /// ms (-1: until one is), in the order given. Negative fds are skipped; `[]` on an error.
    pub fn poll(fds: &[i64], timeout: i64) -> Vec<i64> {
        let mut p: Vec<libc::pollfd> = fds
            .iter()
            .map(|&fd| libc::pollfd {
                fd: if fd >= 0 { fd as i32 } else { -1 },
                events: libc::POLLIN,
                revents: 0,
            })
            .collect();
        let t = timeout.clamp(-1, i64::from(i32::MAX)) as libc::c_int;
        let n = loop {
            // SAFETY: `p` is a live array of `p.len()` pollfds
            let n = unsafe { libc::poll(p.as_mut_ptr(), p.len() as libc::nfds_t, t) };
            if n >= 0 || errno() != i64::from(libc::EINTR) {
                break n;
            }
        };
        if n <= 0 {
            return Vec::new();
        }
        p.iter()
            .filter(|q| q.fd >= 0 && q.revents != 0)
            .map(|q| i64::from(q.fd))
            .collect()
    }

    /// At most `n` bytes from socket `fd` (empty when the peer closed, or on an error); the fds
    /// that came with them join the socket's queue.
    pub fn recv(fd: i64, n: i64, out: &mut Vec<u8>) {
        out.clear();
        if fd < 0 || n <= 0 {
            return;
        }
        out.resize(n as usize, 0);
        let space = unsafe { libc::CMSG_SPACE((MAX_FDS * 4) as u32) } as usize;
        let mut cbuf = vec![0u64; space.div_ceil(8)];
        let mut iov = libc::iovec {
            iov_base: out.as_mut_ptr().cast(),
            iov_len: out.len(),
        };
        // SAFETY: a zeroed msghdr is valid; every pointer set below outlives the call
        let mut msg: libc::msghdr = unsafe { std::mem::zeroed() };
        msg.msg_iov = &mut iov;
        msg.msg_iovlen = 1;
        msg.msg_control = cbuf.as_mut_ptr().cast();
        msg.msg_controllen = space as _;
        let got = loop {
            // SAFETY: `msg` describes live buffers
            let r = unsafe { libc::recvmsg(fd as i32, &mut msg, libc::MSG_CMSG_CLOEXEC) };
            if r >= 0 || errno() != i64::from(libc::EINTR) {
                break r;
            }
        };
        out.truncate(got.max(0) as usize);
        if got <= 0 {
            return;
        }
        let mut fds = Vec::new();
        // SAFETY: walking the control messages the kernel wrote into `cbuf`
        unsafe {
            let mut c = libc::CMSG_FIRSTHDR(&msg);
            while !c.is_null() {
                if (*c).cmsg_level == libc::SOL_SOCKET && (*c).cmsg_type == libc::SCM_RIGHTS {
                    let data = libc::CMSG_DATA(c) as *const i32;
                    let k = ((*c).cmsg_len as usize - libc::CMSG_LEN(0) as usize) / 4;
                    for i in 0..k {
                        fds.push(data.add(i).read_unaligned());
                    }
                }
                c = libc::CMSG_NXTHDR(&msg, c);
            }
        }
        if !fds.is_empty() {
            with_queues(|q| q.incoming.entry(fd as i32).or_default().extend(fds));
        }
    }

    /// The oldest fd received on socket `sock` not yet taken, or -1.
    pub fn take_fd(sock: i64) -> i64 {
        with_queues(|q| {
            q.incoming
                .get_mut(&(sock as i32))
                .and_then(VecDeque::pop_front)
                .map_or(-1, i64::from)
        })
    }

    /// `fd` goes out with the next send on `sock` (and is closed here once sent). A negative `fd`
    /// (nothing to send) is ignored.
    pub fn queue_fd(sock: i64, fd: i64) {
        if fd >= 0 {
            with_queues(|q| {
                q.outgoing
                    .entry(sock as i32)
                    .or_default()
                    .push_back(fd as i32)
            });
            ANY_OUTGOING.store(true, std::sync::atomic::Ordering::Release);
        }
    }

    /// `bytes` sent on `fd` with the fds queued for it (at most [`MAX_FDS`] per send; those sent
    /// are closed) → bytes sent, or -errno (`-EAGAIN` when a non-blocking socket is full).
    pub fn send(fd: i64, bytes: &[u8]) -> i64 {
        let fds: Vec<i32> = with_queues(|q| {
            q.outgoing.get_mut(&(fd as i32)).map_or_else(Vec::new, |v| {
                let k = v.len().min(MAX_FDS);
                v.drain(..k).collect()
            })
        });
        let space = if fds.is_empty() {
            0
        } else {
            unsafe { libc::CMSG_SPACE((fds.len() * 4) as u32) as usize }
        };
        let mut cbuf = vec![0u64; space.div_ceil(8).max(1)];
        let mut iov = libc::iovec {
            iov_base: bytes.as_ptr() as *mut libc::c_void,
            iov_len: bytes.len(),
        };
        // SAFETY: a zeroed msghdr is valid; every pointer set below outlives the call
        let mut msg: libc::msghdr = unsafe { std::mem::zeroed() };
        msg.msg_iov = &mut iov;
        msg.msg_iovlen = 1;
        if !fds.is_empty() {
            msg.msg_control = cbuf.as_mut_ptr().cast();
            msg.msg_controllen = space as _;
            // SAFETY: the control buffer holds one SCM_RIGHTS message of `fds.len()` fds
            unsafe {
                let c = libc::CMSG_FIRSTHDR(&msg);
                (*c).cmsg_level = libc::SOL_SOCKET;
                (*c).cmsg_type = libc::SCM_RIGHTS;
                (*c).cmsg_len = libc::CMSG_LEN((fds.len() * 4) as u32) as _;
                let data = libc::CMSG_DATA(c) as *mut i32;
                for (i, f) in fds.iter().enumerate() {
                    data.add(i).write_unaligned(*f);
                }
            }
        }
        let r = loop {
            // SAFETY: `msg` describes live buffers
            let r = unsafe { libc::sendmsg(fd as i32, &msg, libc::MSG_NOSIGNAL) };
            if r >= 0 || errno() != i64::from(libc::EINTR) {
                break r;
            }
        };
        if r >= 0 {
            for f in fds {
                // SAFETY: the fds were handed over to be sent; the peer has its own copies now
                unsafe { libc::close(f) };
            }
            r as i64
        } else {
            let e = errno();
            // not sent: they wait for the next send, first in line again
            if !fds.is_empty() {
                with_queues(|q| {
                    let v = q.outgoing.entry(fd as i32).or_default();
                    for f in fds.into_iter().rev() {
                        v.push_front(f);
                    }
                });
            }
            -e
        }
    }

    /// Socket `fd` is closing: the fds still waiting in its queues are closed too.
    pub fn forget(fd: i64) {
        let left: Vec<i32> = with_queues(|q| {
            let mut v: Vec<i32> = q.incoming.remove(&(fd as i32)).unwrap_or_default().into();
            v.extend(q.outgoing.remove(&(fd as i32)).unwrap_or_default());
            v
        });
        for f in left {
            // SAFETY: queued fds belong to the runtime until taken
            unsafe { libc::close(f) };
        }
    }

    /// A sealed memfd holding `bytes` → its fd, or -errno.
    pub fn memfd(bytes: &[u8]) -> i64 {
        // SAFETY: memfd syscalls on an fd this function owns
        unsafe {
            let fd = libc::memfd_create(
                c"axion".as_ptr(),
                libc::MFD_CLOEXEC | libc::MFD_ALLOW_SEALING,
            );
            if fd < 0 {
                return -errno();
            }
            let mut off = 0usize;
            while off < bytes.len() {
                let r = libc::write(fd, bytes[off..].as_ptr().cast(), bytes.len() - off);
                if r < 0 {
                    if errno() == i64::from(libc::EINTR) {
                        continue;
                    }
                    let e = errno();
                    libc::close(fd);
                    return -e;
                }
                off += r as usize;
            }
            libc::fcntl(
                fd,
                libc::F_ADD_SEALS,
                libc::F_SEAL_SHRINK | libc::F_SEAL_GROW | libc::F_SEAL_WRITE | libc::F_SEAL_SEAL,
            );
            i64::from(fd)
        }
    }

    /// A memfd of `len` zero bytes, not sealed: memory to write into and share → the fd, or -errno.
    pub fn memfd_rw(len: i64) -> i64 {
        if len < 0 {
            return -i64::from(libc::EINVAL);
        }
        // SAFETY: memfd syscalls on an fd this function owns
        unsafe {
            let fd = libc::memfd_create(c"axion".as_ptr(), libc::MFD_CLOEXEC);
            if fd < 0 {
                return -errno();
            }
            if libc::ftruncate(fd, len) < 0 {
                let e = errno();
                libc::close(fd);
                return -e;
            }
            i64::from(fd)
        }
    }

    /// `path` opened read-write, non-blocking and close-on-exec (a device: a DRM card, an evdev
    /// node) → the fd, or -errno.
    pub fn open_dev(path: &[u8]) -> i64 {
        let Ok(c) = std::ffi::CString::new(path) else {
            return -i64::from(libc::EINVAL);
        };
        // SAFETY: open of a NUL-terminated path; the result is checked
        let r = unsafe {
            libc::open(
                c.as_ptr(),
                libc::O_RDWR | libc::O_NONBLOCK | libc::O_CLOEXEC,
            )
        };
        if r < 0 {
            -errno()
        } else {
            i64::from(r)
        }
    }

    /// `len` bytes of `fd` from byte `off`, mapped shared read-write → (address, len, true), or
    /// (0, -errno, false). `fd` stays open (a DRM card maps each buffer at its own offset).
    pub fn map_at(fd: i64, len: i64, off: i64) -> (i64, i64, bool) {
        if fd < 0 {
            return (
                0,
                if fd == -1 {
                    -i64::from(libc::EBADF)
                } else {
                    fd
                },
                false,
            );
        }
        if len <= 0 || off < 0 {
            return (0, -i64::from(libc::EINVAL), false);
        }
        // SAFETY: mmap of a caller-owned fd; the result is checked
        let a = unsafe {
            libc::mmap(
                std::ptr::null_mut(),
                len as usize,
                libc::PROT_READ | libc::PROT_WRITE,
                libc::MAP_SHARED,
                fd as i32,
                off as libc::off_t,
            )
        };
        if a == libc::MAP_FAILED {
            (0, -errno(), false)
        } else {
            (a as i64, len, true)
        }
    }

    /// At most `n` bytes read from `fd` (non-blocking: none when nothing is ready, at its end, or
    /// on an error) into `out`.
    pub fn read(fd: i64, n: i64, out: &mut Vec<u8>) {
        out.clear();
        if fd < 0 || n <= 0 {
            return;
        }
        out.resize(n as usize, 0);
        let got = loop {
            // SAFETY: `out` holds `n` writable bytes
            let r = unsafe { libc::read(fd as i32, out.as_mut_ptr().cast(), out.len()) };
            if r >= 0 || errno() != i64::from(libc::EINTR) {
                break r;
            }
        };
        out.truncate(got.max(0) as usize);
    }

    /// A second descriptor for what `fd` refers to → it, or `fd` itself when that is no fd (-1 or
    /// -errno), or -errno.
    pub fn dup(fd: i64) -> i64 {
        if fd < 0 {
            return fd;
        }
        // SAFETY: duplicating a caller-owned fd; the result is checked
        let r = unsafe { libc::fcntl(fd as i32, libc::F_DUPFD_CLOEXEC, 0) };
        if r < 0 {
            -errno()
        } else {
            i64::from(r)
        }
    }

    /// Closes `fd` when it is one (a missing fd, -1 or -errno, has nothing to close).
    pub fn close(fd: i64) {
        if fd >= 0 {
            // SAFETY: the program's one close of an fd it owns (the checker sees to that)
            unsafe { libc::close(fd as i32) };
        }
    }

    /// `len` bytes of `fd` mapped shared (read-write, else read-only) → (address, len, writable),
    /// or (0, -errno, false). `fd` is closed either way (the mapping does not need it).
    pub fn map(fd: i64, len: i64) -> (i64, i64, bool) {
        if fd < 0 {
            return (
                0,
                if fd == -1 {
                    -i64::from(libc::EBADF)
                } else {
                    fd
                },
                false,
            );
        }
        if len <= 0 {
            close(fd);
            return (0, -i64::from(libc::EINVAL), false);
        }
        // SAFETY: mmap of a caller-owned fd; the result is checked
        let r = unsafe {
            let mut a = libc::mmap(
                std::ptr::null_mut(),
                len as usize,
                libc::PROT_READ | libc::PROT_WRITE,
                libc::MAP_SHARED,
                fd as i32,
                0,
            );
            let mut writable = true;
            if a == libc::MAP_FAILED && matches!(errno() as i32, libc::EACCES | libc::EPERM) {
                writable = false;
                a = libc::mmap(
                    std::ptr::null_mut(),
                    len as usize,
                    libc::PROT_READ,
                    libc::MAP_SHARED,
                    fd as i32,
                    0,
                );
            }
            if a == libc::MAP_FAILED {
                (0, -errno(), false)
            } else {
                (a as i64, len, writable)
            }
        };
        close(fd);
        r
    }

    /// The mapping at `addr` (`len` bytes) grown or shrunk to `new_len` (it may move) → the new
    /// (address, len); on a failure the old mapping is unmapped and (0, -errno) is returned.
    pub fn remap(addr: i64, len: i64, new_len: i64) -> (i64, i64) {
        if addr == 0 || len <= 0 {
            return (0, len.min(-i64::from(libc::EINVAL)));
        }
        if new_len <= 0 {
            unmap(addr, len);
            return (0, -i64::from(libc::EINVAL));
        }
        // SAFETY: remapping a mapping this runtime made
        unsafe {
            let a = libc::mremap(
                addr as *mut libc::c_void,
                len as usize,
                new_len as usize,
                libc::MREMAP_MAYMOVE,
            );
            if a == libc::MAP_FAILED {
                let e = errno();
                unmap(addr, len);
                (0, -e)
            } else {
                (a as i64, new_len)
            }
        }
    }

    /// Unmaps a mapping this runtime made (nothing for a failed one).
    pub fn unmap(addr: i64, len: i64) {
        if addr != 0 && len > 0 {
            // SAFETY: the program's one unmap of its mapping (the checker sees to that)
            unsafe { libc::munmap(addr as *mut libc::c_void, len as usize) };
        }
    }
}

/// `unixListen path` → a listening fd, or -errno (see [`wire::unix_listen`]).
#[no_mangle]
pub unsafe extern "C" fn ax_unix_listen(path: i64) -> i64 {
    wire::unix_listen(str_bytes(path))
}

/// `unixConnect path` → a connected fd, or -errno.
#[no_mangle]
pub unsafe extern "C" fn ax_unix_connect(path: i64) -> i64 {
    wire::unix_connect(str_bytes(path))
}

/// `sockFd`/`listenerFd`/`fdNum`: the descriptor a resource holds (-1 none, -errno failed). The
/// resource is an fd at runtime, so this is the identity.
#[no_mangle]
pub extern "C" fn ax_fd_num(fd: i64) -> i64 {
    fd
}

/// `netPoll fds timeout` → the ready fds as a fresh `List Int` (see [`wire::poll`]).
#[no_mangle]
pub unsafe extern "C" fn ax_net_poll(list: i64, timeout: i64) -> i64 {
    let mut fds = Vec::new();
    let mut p = list;
    while is_cons(p) {
        fds.push(*((p + CONS_HEAD) as *const i64));
        p = *((p + CONS_TAIL) as *const i64);
    }
    let ready = wire::poll(&fds, timeout);
    let mut out = NIL;
    for fd in ready.into_iter().rev() {
        out = cons_cell(fd, out);
    }
    out
}

/// `netRecv` outside a session task: a fresh String ("" when the peer closed or on an error).
#[no_mangle]
pub unsafe extern "C" fn ax_net_recv_str(fd: i64) -> i64 {
    let mut v = Vec::new();
    wire::recv(fd, 4095, &mut v);
    alloc_str(&v)
}

/// `netRecvBuf sock n` → a fresh Buffer of at most `n` bytes (empty when the peer closed or on an
/// error); fds that came with them wait for `netTakeFd`.
#[no_mangle]
pub unsafe extern "C" fn ax_net_recv_buf(fd: i64, n: i64) -> i64 {
    let mut v = Vec::new();
    wire::recv(fd, n, &mut v);
    let buf = libc::malloc(8 + v.len()) as i64;
    if buf == 0 {
        oom();
    }
    *(buf as *mut i64) = v.len() as i64;
    std::ptr::copy_nonoverlapping(v.as_ptr(), (buf as *mut u8).add(8), v.len());
    buf
}

/// `netTakeFd sock` → the oldest fd received on `sock` not yet taken, or -1.
#[no_mangle]
pub extern "C" fn ax_net_take_fd(sock: i64) -> i64 {
    wire::take_fd(sock)
}

/// `netSendFd sock fd` → 0: `fd` goes out (and is closed) with the next send on `sock`.
#[no_mangle]
pub extern "C" fn ax_net_send_fd(sock: i64, fd: i64) -> i64 {
    wire::queue_fd(sock, fd);
    0
}

/// `fdFromBuffer buf` → a sealed memfd holding the buffer's bytes, or -errno.
#[no_mangle]
pub unsafe extern "C" fn ax_fd_from_buffer(buf: i64) -> i64 {
    wire::memfd(std::slice::from_raw_parts(
        (buf as *const u8).add(8),
        blen(buf) as usize,
    ))
}

/// `fdClose fd` → 0.
#[no_mangle]
pub extern "C" fn ax_fd_close(fd: i64) -> i64 {
    wire::close(fd);
    0
}

/// `fdMemfd len` → a memfd of `len` zero bytes, not sealed (to map read-write and share), or
/// -errno.
#[no_mangle]
pub extern "C" fn ax_fd_memfd(len: i64) -> i64 {
    wire::memfd_rw(len)
}

/// `fdDup fd` → a second descriptor for the same file (or what `fd` holds when it is none).
#[no_mangle]
pub extern "C" fn ax_fd_dup(fd: i64) -> i64 {
    wire::dup(fd)
}

// A `Mapping` is a 24-byte block `[address, length, writable]` (address 0 and length -errno when
// the map failed), made by `fdMap` and freed by `mapUnmap`.
unsafe fn mapping(addr: i64, len: i64, writable: bool) -> i64 {
    let m = axion_alloc(24);
    *(m as *mut i64) = addr;
    *((m + 8) as *mut i64) = len;
    *((m + 16) as *mut i64) = i64::from(writable);
    m
}

/// `fdOpen path` → the device at `path` opened read-write and non-blocking, or -errno.
#[no_mangle]
pub unsafe extern "C" fn ax_fd_open(path: i64) -> i64 {
    wire::open_dev(str_bytes(path))
}

/// `fdMapAt fd len off` → a Mapping of `len` bytes of `fd` from `off` (`fd` stays open).
#[no_mangle]
pub unsafe extern "C" fn ax_map_fd_at(fd: i64, len: i64, off: i64) -> i64 {
    let (a, l, w) = wire::map_at(fd, len, off);
    mapping(a, l, w)
}

/// `fdRead fd n` → a Buffer of at most `n` bytes read from `fd` (empty when none are ready).
#[no_mangle]
pub unsafe extern "C" fn ax_fd_read(fd: i64, n: i64) -> i64 {
    let mut v = Vec::new();
    wire::read(fd, n, &mut v);
    let buf = libc::malloc(8 + v.len()) as i64;
    if buf == 0 {
        oom();
    }
    *(buf as *mut i64) = v.len() as i64;
    std::ptr::copy_nonoverlapping(v.as_ptr(), (buf as *mut u8).add(8), v.len());
    buf
}

/// `fdMap fd len` → a Mapping of `len` bytes of `fd` (which it closes).
#[no_mangle]
pub unsafe extern "C" fn ax_map_fd(fd: i64, len: i64) -> i64 {
    let (a, l, w) = wire::map(fd, len);
    mapping(a, l, w)
}

/// `mapLen m` → its length, or -errno when the map failed.
#[no_mangle]
pub unsafe extern "C" fn ax_map_len(m: i64) -> i64 {
    *((m + 8) as *const i64)
}

/// `mapAddr m` → its address (for FFI), 0 when the map failed.
#[no_mangle]
pub unsafe extern "C" fn ax_map_addr(m: i64) -> i64 {
    *(m as *const i64)
}

#[inline]
unsafe fn map_at(m: i64, off: i64, width: i64, kind: &str) -> *const u8 {
    let len = ax_map_len(m);
    if off < 0 || width > len || off > len - width {
        bounds_abort(kind, off, len.max(0));
    }
    (ax_map_addr(m) as *const u8).add(off as usize)
}

/// `mapReadU8 m off` → the byte at `off` (bounds-checked).
#[no_mangle]
pub unsafe extern "C" fn ax_map_read_u8(m: i64, off: i64) -> i64 {
    i64::from(map_at(m, off, 1, "mapReadU8").read_volatile())
}

/// `mapReadU32 m off` → the little-endian u32 at byte `off` (bounds-checked).
#[no_mangle]
pub unsafe extern "C" fn ax_map_read_u32(m: i64, off: i64) -> i64 {
    i64::from((map_at(m, off, 4, "mapReadU32") as *const u32).read_unaligned())
}

/// `1` when mapping `m` is writable (its fd was mapped read-write), else `0`.
#[no_mangle]
pub unsafe extern "C" fn ax_map_writable(m: i64) -> i64 {
    *((m + 16) as *const i64)
}

/// The writable bytes `[off, off + width)` of mapping `m`; out of range, or a read-only mapping,
/// stops the program.
#[inline]
unsafe fn map_at_mut(m: i64, off: i64, width: i64, kind: &str) -> *mut u8 {
    if ax_map_writable(m) == 0 && ax_map_len(m) > 0 {
        eprintln!("axion: {kind}: the mapping is read-only");
        std::process::exit(1);
    }
    map_at(m, off, width, kind).cast_mut()
}

/// `mapWriteU32 m off v` → 0: the little-endian u32 `v` written at byte `off` (bounds-checked).
#[no_mangle]
pub unsafe extern "C" fn ax_map_write_u32(m: i64, off: i64, v: i64) -> i64 {
    (map_at_mut(m, off, 4, "mapWriteU32") as *mut u32).write_unaligned(v as u32);
    0
}

/// `mapFill32 m off count v` → 0: `count` u32 words `v` written from byte `off`.
#[no_mangle]
pub unsafe extern "C" fn ax_map_fill32(m: i64, off: i64, count: i64, v: i64) -> i64 {
    if count <= 0 {
        return 0;
    }
    let p = map_at_mut(m, off, count.saturating_mul(4), "mapFill32");
    for i in 0..count as usize {
        (p.add(4 * i) as *mut u32).write_unaligned(v as u32);
    }
    0
}

/// `mapCopy dst doff src soff n` → 0: `n` bytes of `src` from `soff` copied into `dst` at `doff`
/// (both bounds-checked; the two may be the same mapping, the ranges may overlap).
#[no_mangle]
pub unsafe extern "C" fn ax_map_copy(dst: i64, doff: i64, src: i64, soff: i64, n: i64) -> i64 {
    if n <= 0 {
        return 0;
    }
    let from = map_at(src, soff, n, "mapCopy");
    let to = map_at_mut(dst, doff, n, "mapCopy");
    std::ptr::copy(from, to, n as usize);
    0
}

/// `mapResize m len` → the mapping resized to `len` bytes (the same block, updated).
#[no_mangle]
pub unsafe extern "C" fn ax_map_resize(m: i64, len: i64) -> i64 {
    let (a, l) = wire::remap(ax_map_addr(m), ax_map_len(m), len);
    *(m as *mut i64) = a;
    *((m + 8) as *mut i64) = l;
    m
}

/// `mapUnmap m` → 0: unmaps it and frees its block.
#[no_mangle]
pub unsafe extern "C" fn ax_map_unmap(m: i64) -> i64 {
    wire::unmap(ax_map_addr(m), ax_map_len(m));
    axion_free(m);
    0
}

#[inline]
fn errno() -> i32 {
    // Portable (`__errno_location` on Linux, `__error` on the BSDs/macOS).
    std::io::Error::last_os_error().raw_os_error().unwrap_or(0)
}

// ─── arenas (Stage 3b) ───────────────────────────────────────────────────────────────────────
// Bump allocator over fixed 64 KiB chunks (stable pointers), bulk-reset. `unsafe` mirrors the exact
// C layout: a `Chunk` is `[prev: *mut Chunk][cap: i64][off: i64]` (24-byte header) followed by
// `cap` bytes of `data`; libc-backed so it interoperates with the remaining C heap.

const ARENA_CHUNK: i64 = 64 * 1024;

#[repr(C)]
struct ChunkHdr {
    prev: *mut ChunkHdr,
    cap: i64,
    off: i64,
    // `data[cap]` follows the header (flexible array member in the C).
}
#[repr(C)]
struct Arena {
    cur: *mut ChunkHdr,
}
// The --release backend bumps a cell inline with these offsets (axionc `llvm.rs`,
// `arena_alloc_inline`): a layout change must change it too.
const _: () = assert!(std::mem::offset_of!(Arena, cur) == 0);
const _: () = assert!(std::mem::offset_of!(ChunkHdr, cap) == 8);
const _: () = assert!(std::mem::offset_of!(ChunkHdr, off) == 16);
const _: () = assert!(std::mem::size_of::<ChunkHdr>() == 24);
#[repr(C)]
struct Mark {
    arena: *mut Arena,
    chunk: *mut ChunkHdr,
    off: i64,
}

/// Freed standard-size chunks kept for reuse, per thread (at most [`SPARE_CHUNKS`]). Handing a
/// chunk back to `malloc` at every arena reset made a loop of short-lived arenas shrink and regrow
/// the main heap each time (`brk`), about 10 % of `bench/alloc` once `main` stopped running on a
/// second thread, whose heap was not trimmed.
struct SpareChunks(Vec<*mut ChunkHdr>);

impl Drop for SpareChunks {
    fn drop(&mut self) {
        for c in self.0.drain(..) {
            unsafe { libc::free(c.cast()) };
        }
    }
}

const SPARE_CHUNKS: usize = 8;

thread_local! {
    static SPARE: std::cell::RefCell<SpareChunks> =
        const { std::cell::RefCell::new(SpareChunks(Vec::new())) };
}

/// Frees a chunk, or keeps it for reuse when it has the standard size and the cache has room.
unsafe fn chunk_free(c: *mut ChunkHdr) {
    if (*c).cap == ARENA_CHUNK {
        let kept = SPARE
            .try_with(|s| {
                let mut s = s.borrow_mut();
                (s.0.len() < SPARE_CHUNKS).then(|| s.0.push(c)).is_some()
            })
            .unwrap_or(false);
        if kept {
            return;
        }
    }
    libc::free(c.cast());
}

unsafe fn chunk_new(cap: i64, prev: *mut ChunkHdr) -> *mut ChunkHdr {
    let spare = if cap == ARENA_CHUNK {
        SPARE.try_with(|s| s.borrow_mut().0.pop()).ok().flatten()
    } else {
        None
    };
    let c = match spare {
        Some(c) => c,
        None => libc::malloc(std::mem::size_of::<ChunkHdr>() + cap as usize) as *mut ChunkHdr,
    };
    if c.is_null() {
        oom();
    }
    (*c).prev = prev;
    (*c).cap = cap;
    (*c).off = 0;
    c
}
#[inline]
unsafe fn chunk_data(c: *mut ChunkHdr) -> *mut u8 {
    (c as *mut u8).add(std::mem::size_of::<ChunkHdr>())
}

#[no_mangle]
pub unsafe extern "C" fn axion_arena_new() -> i64 {
    let a = libc::malloc(std::mem::size_of::<Arena>()) as *mut Arena;
    if a.is_null() {
        oom();
    }
    (*a).cur = chunk_new(ARENA_CHUNK, std::ptr::null_mut());
    stat_inc!(ARENA_NEWS);
    a as i64
}

#[no_mangle]
pub unsafe extern "C" fn axion_arena_alloc(arena: i64, size: i64) -> i64 {
    let a = arena as *mut Arena;
    let mut size = (size + 7) & !7i64;
    if size < 1 {
        size = 8;
    }
    let mut c = (*a).cur;
    if (*c).off + size > (*c).cap {
        let cap = if size > ARENA_CHUNK {
            size
        } else {
            ARENA_CHUNK
        };
        c = chunk_new(cap, (*a).cur);
        (*a).cur = c;
    }
    let p = chunk_data(c).add((*c).off as usize);
    (*c).off += size;
    stat_inc!(CELL_ALLOCS);
    p as i64
}

/// Bulk reset: free every chunk and the arena itself.
#[no_mangle]
pub unsafe extern "C" fn axion_arena_reset(arena: i64) {
    let a = arena as *mut Arena;
    let mut c = (*a).cur;
    while !c.is_null() {
        let prev = (*c).prev;
        chunk_free(c);
        c = prev;
    }
    libc::free(a as *mut libc::c_void);
    stat_inc!(ARENA_RESETS);
}

#[no_mangle]
pub unsafe extern "C" fn axion_arena_mark(arena: i64) -> i64 {
    let a = arena as *mut Arena;
    let m = libc::malloc(std::mem::size_of::<Mark>()) as *mut Mark;
    if m.is_null() {
        oom();
    }
    (*m).arena = a;
    (*m).chunk = (*a).cur;
    (*m).off = (*(*a).cur).off;
    m as i64
}

/// Restore the bump pointer to the mark (freeing chunks allocated since).
#[no_mangle]
pub unsafe extern "C" fn axion_arena_release(mark: i64) {
    let m = mark as *mut Mark;
    let a = (*m).arena;
    while (*a).cur != (*m).chunk {
        let prev = (*(*a).cur).prev;
        chunk_free((*a).cur);
        (*a).cur = prev;
    }
    (*(*a).cur).off = (*m).off;
    libc::free(m as *mut libc::c_void);
}

#[no_mangle]
pub unsafe extern "C" fn axion_arena_promote(target: i64, cell: i64, size: i64) -> i64 {
    let dst = axion_arena_alloc(target, size);
    std::ptr::copy_nonoverlapping(cell as *const u8, dst as *mut u8, size as usize);
    dst
}

// ─── strings / IO (Stage 2a) ─────────────────────────────────────────────────────────────────
// A `String` is a NUL-terminated byte buffer passed as an i64 pointer; heap ones carry the
// `axion_alloc` size header at offset −8 (so `axion_str_drop` reclaims them and skips `.rodata`
// literals, which have a zero header). All stdout goes through this one path (flushed to match the
// old C `fflush`), so there is no C/Rust buffer interleaving.

/// The bytes of a runtime `String` (excluding the NUL). SAFETY: `s` is a live NUL-terminated String.
///
/// O(1): a heap String carries the `axion_alloc` total-size header at −8, and `alloc_str` stores
/// exactly `len+1` bytes (payload = NUL-truncated content + the NUL), so `len = total − 9` — read
/// directly instead of an O(n) `strlen` scan on every access (which made string loops quadratic).
/// Literals (`.rodata`) have a zero header (and are short) and fall back to `strlen`, matching the
/// `axion_str_drop` heap-vs-literal discriminator exactly.
#[inline]
unsafe fn str_bytes<'a>(s: i64) -> &'a [u8] {
    let h = ((s - 8) as *const i64).read_unaligned();
    if h != 0 {
        std::slice::from_raw_parts(s as *const u8, (h - 9) as usize)
    } else {
        std::ffi::CStr::from_ptr(s as *const std::os::raw::c_char).to_bytes()
    }
}

/// Copy `bytes` into a fresh header-carrying (reclaimable) heap String (NUL-terminated).
///
/// The String model is NUL-terminated — embedded NULs truncate the text — so we truncate HERE, at
/// construction, rather than on every read. This keeps a heap String's STORED length equal to its
/// logical length (`capacity − 1`), which is what lets `str_bytes` read the length from the header
/// in O(1). Observationally identical to the old read-time `strlen` truncation.
unsafe fn alloc_str(bytes: &[u8]) -> i64 {
    let n = bytes.iter().position(|&b| b == 0).unwrap_or(bytes.len());
    let p = axion_alloc(n as i64 + 1);
    let dst = p as *mut u8;
    std::ptr::copy_nonoverlapping(bytes.as_ptr(), dst, n);
    *dst.add(n) = 0;
    p
}

/// A fresh heap String holding `parts` one after another, copied once into one allocation. Like
/// [`alloc_str`], the text stops at the first NUL byte (the String model is NUL-terminated).
unsafe fn alloc_str_parts(parts: &[&[u8]]) -> i64 {
    let mut n = 0usize;
    for part in parts {
        let z = libc::memchr(part.as_ptr().cast(), 0, part.len());
        match (!z.is_null()).then(|| z as usize - part.as_ptr() as usize) {
            Some(k) => {
                n += k;
                break;
            }
            None => n += part.len(),
        }
    }
    let p = axion_alloc(n as i64 + 1);
    let dst = p as *mut u8;
    let mut at = 0usize;
    for part in parts {
        let k = part.len().min(n - at);
        std::ptr::copy_nonoverlapping(part.as_ptr(), dst.add(at), k);
        at += k;
        if at == n {
            break;
        }
    }
    *dst.add(n) = 0;
    p
}

fn write_out(bytes: &[u8], newline: bool) {
    use std::io::Write;
    let mut o = std::io::stdout().lock();
    let _ = o.write_all(bytes);
    if newline {
        let _ = o.write_all(b"\n");
    }
    let _ = o.flush(); // match the old C `fflush(stdout)` — keeps ordering with any remaining output
}
fn write_err(bytes: &[u8], newline: bool) {
    use std::io::Write;
    let mut e = std::io::stderr().lock();
    let _ = e.write_all(bytes);
    if newline {
        let _ = e.write_all(b"\n");
    }
}

#[no_mangle]
pub unsafe extern "C" fn axion_puts(s: i64) {
    write_out(str_bytes(s), true);
}
#[no_mangle]
pub unsafe extern "C" fn axion_put(s: i64) {
    write_out(str_bytes(s), false);
}
/// A contract checked at run time failed (`contractFailed`, axionc `contracts.rs`), or a call
/// matched no clause (the message says which): print the message and stop, like a failed bounds
/// check.
#[no_mangle]
pub unsafe extern "C" fn axion_contract_fail(s: i64) -> i64 {
    write_err(str_bytes(s), true);
    run_time_error_exit();
}
#[no_mangle]
pub unsafe extern "C" fn axion_eput(s: i64) {
    write_err(str_bytes(s), false);
}
#[no_mangle]
pub unsafe extern "C" fn axion_eputs(s: i64) {
    write_err(str_bytes(s), true);
}

/// Drop a `String`: heap strings have a nonzero `axion_alloc` header at −8; literals have a zero
/// header (static `.rodata`) and are skipped.
#[no_mangle]
pub unsafe extern "C" fn axion_str_drop(s: i64) {
    // A string LITERAL points into `.rodata` at an arbitrary (unaligned) byte offset, so the −8
    // header read must be unaligned; only heap strings (from `axion_alloc`) are 8-aligned there.
    if s != 0 && ((s - 8) as *const i64).read_unaligned() != 0 {
        axion_free(s);
    }
}

#[no_mangle]
pub unsafe extern "C" fn axion_show_int(n: i64) -> i64 {
    alloc_str(n.to_string().as_bytes())
}

/// `main :: Float` printer — the shortest round-tripping decimal (Rust's `{}`), matching interp.
#[no_mangle]
pub extern "C" fn axion_print_float(d: f64) {
    write_out(fmt_float(d).as_bytes(), true);
}

/// `show :: Float -> String` — the arg is the f64 bit-pattern in an i64.
#[no_mangle]
pub unsafe extern "C" fn axion_show_float(bits: i64) -> i64 {
    alloc_str(fmt_float(f64::from_bits(bits as u64)).as_bytes())
}

/// Shortest round-tripping decimal, exactly as the interpreter shows a `Float` (Rust's `{}`): a
/// whole float shows without a fractional part (`2`), and negative zero keeps its sign (`-0`; going
/// through an `i64`, as this once did, printed `0`).
fn fmt_float(d: f64) -> String {
    format!("{d}")
}

/// `a ++ b` — concatenate two NUL-terminated Strings into a fresh heap String.
#[no_mangle]
pub unsafe extern "C" fn axion_strcat(a: i64, b: i64) -> i64 {
    alloc_str_parts(&[str_bytes(a), str_bytes(b)])
}

/// `strJoin sep xs` — the strings of `xs` with `sep` between them, in ONE allocation: it reads
/// the list twice (lengths, then bytes), so joining n pieces costs their total length, where a
/// chain of `++` copies the growing result at every step. Borrows `sep` and the list (and its
/// strings). The list is a chain of `Cons` cells (see `CONS_HEAD`).
#[no_mangle]
pub unsafe extern "C" fn axion_str_join(sep: i64, list: i64) -> i64 {
    let sep = str_bytes(sep);
    let mut parts: Vec<&[u8]> = Vec::new();
    let mut p = list;
    while is_cons(p) {
        if !parts.is_empty() {
            parts.push(sep);
        }
        parts.push(str_bytes(*((p + CONS_HEAD) as *const i64)));
        p = *((p + CONS_TAIL) as *const i64);
    }
    alloc_str_parts(&parts)
}

#[no_mangle]
pub unsafe extern "C" fn axion_str_len(s: i64) -> i64 {
    str_bytes(s).len() as i64
}

// --- Buffer peek/poke: little-endian, bounds-checked access to a `Buffer` (the axion_buf_new
// header-pointer layout: len at [0], `width` data bytes at [8+off..]). These are the first-class
// replacement for the NUL-terminated-String-as-buffer hack; a `Buffer a` is reclaimed by
// axion_buf_free, so these BORROW it. `off` is a byte offset into the data region. --------------

#[inline]
unsafe fn buf_data(buf: i64, off: i64, width: i64) -> *mut u8 {
    let n = blen(buf);
    if off < 0 || off + width > n {
        bounds_abort("buffer", off, n);
    }
    (buf as *mut u8).add(8 + off as usize)
}

/// `bufPtr buf` — the address of the buffer's DATA region (`buf+8`), as an Int, for passing to C
/// (SDL writes an event/size struct there; a rect we poke is read there).
#[no_mangle]
pub unsafe extern "C" fn axion_buf_ptr(buf: i64) -> i64 {
    buf + 8
}

/// `bufPtrN buf minLen` — like `bufPtr`, but ABORTS first if the buffer holds fewer than `minLen`
/// bytes. C writes/reads through the raw pointer unchecked, so when it expects a struct of a known
/// size (an SDL event = 128 B, an SDL_Rect = 16 B), this converts an under-sized buffer from a
/// silent out-of-bounds C access (heap corruption) into a clean, immediate abort. The floor is
/// caller-asserted (you state the size C needs); a wrong floor is still wrong, but the common
/// under-sizing mistake is caught.
#[no_mangle]
pub unsafe extern "C" fn axion_buf_ptr_n(buf: i64, min_len: i64) -> i64 {
    let n = blen(buf);
    if n < min_len {
        eprintln!(
            "axion: buffer too small for FFI — {n} bytes, need {min_len} (bufPtrN); \
             size the buffer with `newBuffer {min_len}`"
        );
        run_time_error_exit();
    }
    buf + 8
}

#[no_mangle]
pub unsafe extern "C" fn axion_peek_u8(buf: i64, off: i64) -> i64 {
    i64::from(*buf_data(buf, off, 1))
}
#[no_mangle]
pub unsafe extern "C" fn axion_peek_u16(buf: i64, off: i64) -> i64 {
    let p = buf_data(buf, off, 2);
    i64::from(u16::from_le_bytes([*p, *p.add(1)]))
}
#[no_mangle]
pub unsafe extern "C" fn axion_peek_u32(buf: i64, off: i64) -> i64 {
    let p = buf_data(buf, off, 4);
    i64::from(u32::from_le_bytes([*p, *p.add(1), *p.add(2), *p.add(3)]))
}
#[no_mangle]
pub unsafe extern "C" fn axion_peek_u64(buf: i64, off: i64) -> i64 {
    let p = buf_data(buf, off, 8);
    let mut b = [0u8; 8];
    for (i, slot) in b.iter_mut().enumerate() {
        *slot = *p.add(i);
    }
    u64::from_le_bytes(b) as i64
}
// Raw C memory (§18, docs/ffi-trust-boundary.md §3): read or write a little-endian value at the
// address `addr + off` — a pointer C handed back (a struct field, an array element). UNCHECKED:
// the program asserts the address is valid for that many bytes. Unaligned accesses are allowed.
#[no_mangle]
pub unsafe extern "C" fn axion_peek_addr_u8(addr: i64, off: i64) -> i64 {
    i64::from(((addr + off) as *const u8).read_unaligned())
}
#[no_mangle]
pub unsafe extern "C" fn axion_peek_addr_u16(addr: i64, off: i64) -> i64 {
    i64::from(((addr + off) as *const u16).read_unaligned())
}
#[no_mangle]
pub unsafe extern "C" fn axion_peek_addr_u32(addr: i64, off: i64) -> i64 {
    i64::from(((addr + off) as *const u32).read_unaligned())
}
#[no_mangle]
pub unsafe extern "C" fn axion_peek_addr_i32(addr: i64, off: i64) -> i64 {
    i64::from(((addr + off) as *const i32).read_unaligned())
}
#[no_mangle]
pub unsafe extern "C" fn axion_peek_addr_u64(addr: i64, off: i64) -> i64 {
    ((addr + off) as *const u64).read_unaligned() as i64
}
#[no_mangle]
pub unsafe extern "C" fn axion_poke_addr_u8(addr: i64, off: i64, v: i64) -> i64 {
    ((addr + off) as *mut u8).write_unaligned(v as u8);
    0
}
#[no_mangle]
pub unsafe extern "C" fn axion_poke_addr_u16(addr: i64, off: i64, v: i64) -> i64 {
    ((addr + off) as *mut u16).write_unaligned(v as u16);
    0
}
#[no_mangle]
pub unsafe extern "C" fn axion_poke_addr_u32(addr: i64, off: i64, v: i64) -> i64 {
    ((addr + off) as *mut u32).write_unaligned(v as u32);
    0
}
#[no_mangle]
pub unsafe extern "C" fn axion_poke_addr_u64(addr: i64, off: i64, v: i64) -> i64 {
    ((addr + off) as *mut u64).write_unaligned(v as u64);
    0
}

/// read 8 bytes as an f64 and return its i64 bit-pattern (Axión `Float`).
#[no_mangle]
pub unsafe extern "C" fn axion_peek_f64(buf: i64, off: i64) -> i64 {
    axion_peek_u64(buf, off)
}

#[no_mangle]
pub unsafe extern "C" fn axion_poke_u8(buf: i64, off: i64, val: i64) -> i64 {
    *buf_data(buf, off, 1) = val as u8;
    0
}
#[no_mangle]
pub unsafe extern "C" fn axion_poke_u16(buf: i64, off: i64, val: i64) -> i64 {
    let p = buf_data(buf, off, 2);
    let b = (val as u16).to_le_bytes();
    *p = b[0];
    *p.add(1) = b[1];
    0
}
#[no_mangle]
pub unsafe extern "C" fn axion_poke_u32(buf: i64, off: i64, val: i64) -> i64 {
    let p = buf_data(buf, off, 4);
    let b = (val as u32).to_le_bytes();
    for (i, &byte) in b.iter().enumerate() {
        *p.add(i) = byte;
    }
    0
}
#[no_mangle]
pub unsafe extern "C" fn axion_poke_u64(buf: i64, off: i64, val: i64) -> i64 {
    let p = buf_data(buf, off, 8);
    let b = (val as u64).to_le_bytes();
    for (i, &byte) in b.iter().enumerate() {
        *p.add(i) = byte;
    }
    0
}
/// write an Axión `Float` (i64 bit-pattern) as 8 raw bytes.
#[no_mangle]
pub unsafe extern "C" fn axion_poke_f64(buf: i64, off: i64, val: i64) -> i64 {
    axion_poke_u64(buf, off, val)
}

/// `charAt i s` — the byte at index `i`, or −1 out of bounds.
#[no_mangle]
pub unsafe extern "C" fn axion_str_at(i: i64, s: i64) -> i64 {
    let x = str_bytes(s);
    if i < 0 || i as usize >= x.len() {
        -1
    } else {
        i64::from(x[i as usize])
    }
}

/// Byte-lexicographic compare, normalised to −1/0/1 (`Eq`/`Ord String`).
#[no_mangle]
pub unsafe extern "C" fn axion_str_cmp(a: i64, b: i64) -> i64 {
    match str_bytes(a).cmp(str_bytes(b)) {
        Ordering::Less => -1,
        Ordering::Equal => 0,
        Ordering::Greater => 1,
    }
}

/// `substr start len s` — `len` bytes from `start`, both clamped to the string's bounds.
#[no_mangle]
pub unsafe extern "C" fn axion_substr(start: i64, len: i64, s: i64) -> i64 {
    let x = str_bytes(s);
    let n = x.len() as i64;
    let start = start.clamp(0, n);
    let avail = n - start;
    let take = len.clamp(0, avail);
    alloc_str(&x[start as usize..(start + take) as usize])
}

// ─── OS capability layer (Stage 2b) ──────────────────────────────────────────────────────────
// Effectful CLI primitives, now on `std::fs`/`std::process`/`std::io` instead of hand-written
// fork/exec/pipe/dirent C. String results are fresh reclaimable heap Strings; args are READ.

use std::ffi::OsStr;
use std::os::unix::ffi::OsStrExt;

/// A runtime `String` (i64) as an `&OsStr` path/command (bytes, not necessarily UTF-8).
#[inline]
unsafe fn os<'a>(s: i64) -> &'a OsStr {
    OsStr::from_bytes(str_bytes(s))
}

/// `getEnv name` — the env var's value, or "".
#[no_mangle]
pub unsafe extern "C" fn axion_getenv(name: i64) -> i64 {
    match std::env::var_os(os(name)) {
        Some(v) => alloc_str(v.as_bytes()),
        None => alloc_str(b""),
    }
}

/// `runCapture cmd` — run via the shell, capture stdout as a String ("" on failure). Inherits both
/// stdin and stderr (matching the interp oracle and the C runtime's `popen(cmd, "r")`) so a captured
/// pipeline can read the PROGRAM's own stdin — `runCapture "cat"` drains it to EOF (pass's
/// `insert -m`). `.output()` gives the child a CLOSED stdin, which diverges from interp (backends
/// must agree).
#[no_mangle]
pub unsafe extern "C" fn axion_run(cmd: i64) -> i64 {
    use std::process::Stdio;
    let out = std::process::Command::new("sh")
        .arg("-c")
        .arg(os(cmd))
        .stdin(Stdio::inherit())
        .stderr(Stdio::inherit())
        .stdout(Stdio::piped())
        .output();
    match out {
        Ok(o) => alloc_str(&o.stdout),
        Err(_) => alloc_str(b""),
    }
}

/// `runStatus cmd` — run via the shell, return the exit status (-1 if it could not run).
#[no_mangle]
pub unsafe extern "C" fn axion_system(cmd: i64) -> i64 {
    match std::process::Command::new("sh")
        .arg("-c")
        .arg(os(cmd))
        .status()
    {
        Ok(st) => st.code().map_or(-1, i64::from),
        Err(_) => -1,
    }
}

/// `readFile path` — the file's bytes as a String ("" if unreadable). NUL-terminated, so embedded
/// NULs truncate the text (the String model), matching the old C.
#[no_mangle]
pub unsafe extern "C" fn axion_read_file(path: i64) -> i64 {
    match std::fs::read(os(path)) {
        Ok(bytes) => alloc_str(&bytes),
        Err(_) => alloc_str(b""),
    }
}

/// `fileOpenRaw path` — open for reading. A `File` is the fd (>= 0), or `-errno` when the open
/// failed; every other `file*` op accepts either, so a failed open is still closed exactly once.
#[no_mangle]
pub unsafe extern "C" fn axion_file_open(path: i64) -> i64 {
    let Ok(c) = std::ffi::CString::new(str_bytes(path)) else {
        return -i64::from(libc::EINVAL); // an embedded NUL names no file
    };
    let fd = libc::open(c.as_ptr(), libc::O_RDONLY | libc::O_CLOEXEC);
    if fd >= 0 {
        i64::from(fd)
    } else {
        -i64::from(errno())
    }
}

/// `fileErrno f` — 0 for an open file, else the errno its open failed with.
#[no_mangle]
pub extern "C" fn axion_file_errno(f: i64) -> i64 {
    if f < 0 {
        -f
    } else {
        0
    }
}

/// `fileSize f` — the size in bytes of a regular file; `-EISDIR` for a directory, `-EINVAL` for
/// anything else that is not a regular file, `-errno` for a failed open or `fstat`.
#[no_mangle]
pub unsafe extern "C" fn axion_file_size(f: i64) -> i64 {
    if f < 0 {
        return f;
    }
    let mut st: libc::stat = std::mem::zeroed();
    if libc::fstat(f as libc::c_int, &mut st) != 0 {
        return -i64::from(errno());
    }
    match st.st_mode & libc::S_IFMT {
        libc::S_IFREG => st.st_size,
        libc::S_IFDIR => -i64::from(libc::EISDIR),
        _ => -i64::from(libc::EINVAL),
    }
}

/// `fileRead f n` — a fresh `Buffer` of the next (at most `n`) bytes; its length is the count
/// read, so an empty buffer means end of file (or an error, or a file that failed to open).
#[no_mangle]
pub unsafe extern "C" fn axion_file_read(f: i64, n: i64) -> i64 {
    // not zeroed: the length is set to the bytes `read` wrote, and every access to a Buffer is
    // checked against its length, so the rest cannot be reached (zeroing a 64 KiB chunk to read a
    // small file was most of httpd's own work per request)
    let bytes = n.max(0) as usize;
    let buf = libc::malloc(8 + bytes) as i64;
    if buf == 0 {
        oom();
    }
    if f < 0 || n <= 0 {
        *(buf as *mut i64) = 0;
        return buf;
    }
    let got = loop {
        let r = libc::read(
            f as libc::c_int,
            (buf as *mut u8).add(8) as *mut libc::c_void,
            n as usize,
        );
        if r >= 0 {
            break r as i64;
        }
        if errno() != libc::EINTR {
            break 0;
        }
    };
    *(buf as *mut i64) = got;
    buf
}

/// `fileClose f` — closes an open file (a failed open has nothing to close). Returns 0.
#[no_mangle]
pub unsafe extern "C" fn axion_file_close(f: i64) -> i64 {
    if f >= 0 {
        libc::close(f as libc::c_int);
    }
    0
}

/// `bufLen b` — the buffer's length in bytes.
#[no_mangle]
pub unsafe extern "C" fn axion_buf_len(buf: i64) -> i64 {
    blen(buf)
}

/// `writeFile path content` — write `content` (mode 0600), truncating. 0 / -1.
#[no_mangle]
pub unsafe extern "C" fn axion_write_file(path: i64, content: i64) -> i64 {
    use std::io::Write;
    use std::os::unix::fs::OpenOptionsExt;
    let r = std::fs::OpenOptions::new()
        .write(true)
        .create(true)
        .truncate(true)
        .mode(0o600)
        .open(os(path))
        .and_then(|mut f| f.write_all(str_bytes(content)));
    if r.is_err() {
        -1
    } else {
        0
    }
}

/// `fileExists path` — 1 if it exists, else 0.
#[no_mangle]
pub unsafe extern "C" fn axion_file_exists(path: i64) -> i64 {
    i64::from(std::path::Path::new(os(path)).exists())
}

/// `makeDir path` — create `path` and any missing parents (mode 0700). Always 0 (matches the C).
#[no_mangle]
pub unsafe extern "C" fn axion_mkdir_p(path: i64) -> i64 {
    use std::os::unix::fs::DirBuilderExt;
    let _ = std::fs::DirBuilder::new()
        .recursive(true)
        .mode(0o700)
        .create(os(path));
    0
}

/// `removeFile path` — unlink. 0 / -1.
#[no_mangle]
pub unsafe extern "C" fn axion_unlink(path: i64) -> i64 {
    if std::fs::remove_file(os(path)).is_err() {
        -1
    } else {
        0
    }
}

/// `renameFile from to` — rename. 0 / -1.
#[no_mangle]
pub unsafe extern "C" fn axion_rename(from: i64, to: i64) -> i64 {
    if std::fs::rename(os(from), os(to)).is_err() {
        -1
    } else {
        0
    }
}

/// `readDir path` — entries (excluding `.`/`..`, which `read_dir` already omits) joined by '\n',
/// or "" if it can't be opened. Uses the same Rust `read_dir` as the interpreter oracle.
#[no_mangle]
pub unsafe extern "C" fn axion_readdir(path: i64) -> i64 {
    let rd = match std::fs::read_dir(os(path)) {
        Ok(rd) => rd,
        Err(_) => return alloc_str(b""),
    };
    let mut buf: Vec<u8> = Vec::new();
    for ent in rd.flatten() {
        if !buf.is_empty() {
            buf.push(b'\n');
        }
        buf.extend_from_slice(ent.file_name().as_bytes());
    }
    alloc_str(&buf)
}

/// `readDirTyped path` — like `readDir`, but each entry is `<code><name>` where `code` is the entry's
/// TYPE: `d`(ir) `l`(ive symlink) `b`(roken symlink) `x`(executable regular) `f`(other regular/special).
/// Types come from readdir's `d_type` (`file_type`, no stat for dir/symlink) plus one native metadata
/// read for the exec bit / broken-link check — NO `ls`/`stat` subprocess. Entries are SORTED BY NAME
/// (bytes), so the caller only needs a cheap dirs-first partition; `.`/`..` are already excluded. "" if
/// the dir can't be opened.
/// Symlinks are classified as `l`/`b` BEFORE dir/exec (mirrors axfm's `[ -L ]`-first shell classifier),
/// so a symlink-to-a-directory is `l`, not `d`.
#[no_mangle]
pub unsafe extern "C" fn axion_readdir_typed(path: i64) -> i64 {
    let ents = match readdir_sorted(path) {
        Some(e) => e,
        None => return alloc_str(b""),
    };
    let mut buf: Vec<u8> = Vec::new();
    for (code, name) in &ents {
        if !buf.is_empty() {
            buf.push(b'\n');
        }
        buf.push(*code);
        buf.extend_from_slice(name);
    }
    alloc_str(&buf)
}

/// readdir + per-entry TYPE classify (`d`ir `l`ive-symlink `b`roken-symlink e`x`ec other-`f`), sorted by
/// name CASE-INSENSITIVELY (ASCII fold; raw-byte tiebreak) — the shared core of `readDirTyped`/
/// `readDirListing`. `.`/`..` are excluded by `read_dir`. `None` if the dir can't be opened.
unsafe fn readdir_sorted(path: i64) -> Option<Vec<(u8, Vec<u8>)>> {
    use std::os::unix::fs::PermissionsExt;
    let rd = std::fs::read_dir(os(path)).ok()?;
    let mut ents: Vec<(u8, Vec<u8>)> = Vec::new();
    for ent in rd.flatten() {
        let code: u8 = match ent.file_type() {
            Ok(ft) if ft.is_symlink() => {
                if std::fs::metadata(ent.path()).is_ok() {
                    b'l'
                } else {
                    b'b'
                }
            }
            Ok(ft) if ft.is_dir() => b'd',
            _ => match ent.metadata() {
                Ok(m) if m.permissions().mode() & 0o111 != 0 => b'x',
                _ => b'f',
            },
        };
        ents.push((code, ent.file_name().as_bytes().to_vec()));
    }
    ents.sort_by(|a, b| {
        a.1.to_ascii_lowercase()
            .cmp(&b.1.to_ascii_lowercase())
            .then_with(|| a.1.cmp(&b.1))
    });
    Some(ents)
}

/// Keep rule for a directory entry, matching axfm's `rdtVisible`: `hidden != 1` drops dotfiles; a
/// non-empty `fq` keeps only names CONTAINING it (case-insensitive substring).
fn dir_kept(name: &[u8], hidden: i64, fq_lower: &[u8]) -> bool {
    if hidden != 1 && name.first() == Some(&b'.') {
        return false;
    }
    if fq_lower.is_empty() {
        return true;
    }
    let nl = name.to_ascii_lowercase();
    nl.windows(fq_lower.len()).any(|w| w == fq_lower)
}

/// `readDirListing cwd hidden fq` — the WHOLE directory listing axfm's frame needs, built NATIVELY in
/// O(n) (no in-language `unlines` rebuild, which is O(n²) and would freeze on /nix/store). Returns two
/// newline-joined blocks separated by a BLANK line (`\n\n`, which cannot occur inside either block since
/// no entry is empty): the `raw` names (dirs-first, filtered, trailing `/` on dirs — axfm's `rdtRaw`),
/// then the matching 1-char type codes (same order — axfm's `rdtTypes` body). Leak-free by construction:
/// ONE result allocation, reclaimed by the standard `str_drop`; no intermediate heap lists.
#[no_mangle]
pub unsafe extern "C" fn axion_readdir_listing(cwd: i64, hidden: i64, fq: i64) -> i64 {
    let ents = match readdir_sorted(cwd) {
        Some(e) => e,
        None => return alloc_str(b"\n\n"), // empty raw, blank-line separator, empty codes
    };
    let fq_lower = str_bytes(fq).to_ascii_lowercase();
    let mut raw: Vec<u8> = Vec::new();
    let mut codes: Vec<u8> = Vec::new();
    // Two stable passes over the sorted list: directories (`d`) first, then the rest — preserving the
    // case-insensitive name order within each group (= axfm's `rdtPartGo`).
    for want_dir in [true, false] {
        for (code, name) in &ents {
            if (*code == b'd') != want_dir || !dir_kept(name, hidden, &fq_lower) {
                continue;
            }
            if !raw.is_empty() {
                raw.push(b'\n');
                codes.push(b'\n');
            }
            raw.extend_from_slice(name);
            if *code == b'd' {
                raw.push(b'/');
            }
            codes.push(*code);
        }
    }
    let mut buf = raw;
    buf.extend_from_slice(b"\n\n");
    buf.extend_from_slice(&codes);
    alloc_str(&buf)
}

/// `randHex n` — `n` cryptographically-random bytes from /dev/urandom as 2n lowercase hex chars
/// (empty if n<=0 or the source is unavailable).
#[no_mangle]
pub unsafe extern "C" fn axion_rand_hex(n: i64) -> i64 {
    use std::io::Read;
    if n <= 0 {
        return alloc_str(b"");
    }
    let mut raw = vec![0u8; n as usize];
    match std::fs::File::open("/dev/urandom").and_then(|mut f| f.read_exact(&mut raw)) {
        Ok(()) => {}
        Err(_) => return alloc_str(b""),
    }
    const HX: &[u8; 16] = b"0123456789abcdef";
    let mut hex = Vec::with_capacity(2 * raw.len());
    for b in raw {
        hex.push(HX[(b >> 4) as usize]);
        hex.push(HX[(b & 15) as usize]);
    }
    alloc_str(&hex)
}

/// Read one stdin line (newline stripped, "" at EOF). With `hide` and a tty, echo is disabled for
/// the read (passphrase entry) and a newline is emitted to stderr afterward; on a pipe it degrades
/// to a plain read (so it stays testable).
unsafe fn read_line_impl(hide: bool) -> i64 {
    use std::io::BufRead;
    let mut saved: libc::termios = std::mem::zeroed();
    let is_tty = hide && libc::tcgetattr(0, &mut saved) == 0;
    if is_tty {
        let mut raw = saved;
        raw.c_lflag &= !libc::ECHO;
        libc::tcsetattr(0, libc::TCSAFLUSH, &raw);
    }
    let mut buf: Vec<u8> = Vec::new();
    {
        let mut h = std::io::stdin().lock();
        let _ = h.read_until(b'\n', &mut buf);
    }
    if buf.last() == Some(&b'\n') {
        buf.pop();
    }
    if is_tty {
        libc::tcsetattr(0, libc::TCSAFLUSH, &saved);
        write_err(b"", true); // the user's Enter wasn't echoed — emit a newline
    }
    alloc_str(&buf)
}

/// `readLine _` — one echoed stdin line. The Int arg is an ignored placeholder (forces re-read).
#[no_mangle]
pub unsafe extern "C" fn axion_read_line(_unused: i64) -> i64 {
    read_line_impl(false)
}
/// `readSecret _` — one stdin line with terminal echo OFF (passphrase entry).
#[no_mangle]
pub unsafe extern "C" fn axion_read_secret(_unused: i64) -> i64 {
    read_line_impl(true)
}

/// Read ONE keypress in raw mode — a single byte, no Enter — returned as a 1-char String (`""` at
/// EOF). On a tty, `ICANON|ECHO` are cleared (with `VMIN=1/VTIME=0`) for a blocking single-byte read
/// and restored after; on a pipe (`tcgetattr` fails) it degrades to a plain 1-byte read, so a
/// scripted key stream (`printf 'jkq' | …`) stays testable. Powers the TUI event loop (`readKey`).
/// Set by the `SIGWINCH` handler; drained by `axion_resized`. A terminal resize raises `SIGWINCH`;
/// with the handler installed WITHOUT `SA_RESTART`, it interrupts the blocking key-read (`EINTR` →
/// `read` returns `""`), so a TUI's idle key-wait wakes IMMEDIATELY on resize instead of after its
/// poll timeout — and `axion_resized` lets it distinguish a resize from a plain timeout (so it only
/// probes the new size when actually resized, not every idle tick).
static WINCH: std::sync::atomic::AtomicBool = std::sync::atomic::AtomicBool::new(false);
// Self-pipe write/read fds (-1 until `install_winch`). The handler may run on ANY thread (a resized
// signal is delivered to an arbitrary thread, and axion-rt may have scheduler threads), so it can't
// be relied on to interrupt the specific thread blocked in `poll`. Instead the handler WRITES a byte
// to this pipe, and the key-wait `poll`s the read end alongside stdin — so the waiting thread wakes
// no matter which thread took the signal (the classic self-pipe trick).
static WINCH_WFD: std::sync::atomic::AtomicI32 = std::sync::atomic::AtomicI32::new(-1);
static WINCH_RFD: std::sync::atomic::AtomicI32 = std::sync::atomic::AtomicI32::new(-1);
extern "C" fn winch_handler(_sig: libc::c_int) {
    // async-signal-safe: a relaxed atomic store + a single nonblocking 1-byte `write`.
    WINCH.store(true, std::sync::atomic::Ordering::Relaxed);
    let w = WINCH_WFD.load(std::sync::atomic::Ordering::Relaxed);
    if w >= 0 {
        let byte = [0u8; 1];
        unsafe {
            libc::write(w, byte.as_ptr() as *const libc::c_void, 1);
        }
    }
}
/// Install the `SIGWINCH` handler + its self-pipe ONCE. `sa_flags = 0` (no `SA_RESTART`); the wakeup
/// does NOT depend on interrupting a specific thread — it comes through the pipe.
unsafe fn install_winch() {
    static ONCE: std::sync::Once = std::sync::Once::new();
    ONCE.call_once(|| {
        let mut fds = [0i32; 2];
        if libc::pipe2(fds.as_mut_ptr(), libc::O_NONBLOCK | libc::O_CLOEXEC) == 0 {
            WINCH_RFD.store(fds[0], std::sync::atomic::Ordering::Relaxed);
            WINCH_WFD.store(fds[1], std::sync::atomic::Ordering::Relaxed);
        }
        let mut sa: libc::sigaction = std::mem::zeroed();
        sa.sa_sigaction = winch_handler as *const () as usize;
        sa.sa_flags = 0;
        libc::sigemptyset(&mut sa.sa_mask);
        libc::sigaction(libc::SIGWINCH, &sa, std::ptr::null_mut());
    });
}

/// `resized _` — 1 if a `SIGWINCH` (terminal resize) has arrived since the last call, else 0 (and
/// clears the flag). A TUI calls it after its key-wait returns `""`: 1 → re-list at the new size,
/// 0 → a plain timeout, keep waiting (no size probe). The flag is set by `winch_handler`.
#[no_mangle]
pub unsafe extern "C" fn axion_resized(_unused: i64) -> i64 {
    if WINCH.swap(false, std::sync::atomic::Ordering::Relaxed) {
        1
    } else {
        0
    }
}

/// Set once stdin has ENDED: EOF on a pipe or file, or the terminal hung up (`POLLHUP`/`POLLERR`, a
/// `read` of 0 or `EIO`). Sticky: input never comes back. Read by `axion_stdin_closed`.
static STDIN_EOF: std::sync::atomic::AtomicBool = std::sync::atomic::AtomicBool::new(false);

/// `stdinClosed _` — 1 once a key read has found stdin ended (EOF, or the terminal gone), else 0. A
/// TUI's idle loop checks it after `readKeyTimeout` returns `""`, since then `""` will never turn
/// into a key: without it the loop polled a dead terminal forever.
#[no_mangle]
pub unsafe extern "C" fn axion_stdin_closed(_unused: i64) -> i64 {
    i64::from(STDIN_EOF.load(std::sync::atomic::Ordering::Relaxed))
}

/// Was the last syscall interrupted by a signal (`EINTR`)? Used so a `SIGWINCH` (terminal resize)
/// interrupts the key-read instead of being swallowed — `std`'s buffered `Stdin` hides `EINTR`, so the
/// key reads go through raw `libc::read` on fd 0 (and thus keep NO userspace buffer: every byte comes
/// straight from the kernel tty buffer, so blocking `readKey` and timed `readKeyTimeout` never disagree
/// about a buffered byte — the hazard the old shared-`Stdin` path had to reason about).
unsafe fn eintr() -> bool {
    std::io::Error::last_os_error().kind() == std::io::ErrorKind::Interrupted
}

unsafe fn read_key_impl() -> i64 {
    install_winch();
    let mut saved: libc::termios = std::mem::zeroed();
    let is_tty = libc::tcgetattr(0, &mut saved) == 0;
    if is_tty {
        let mut raw = saved;
        raw.c_lflag &= !(libc::ICANON | libc::ECHO);
        raw.c_cc[libc::VMIN] = 1;
        raw.c_cc[libc::VTIME] = 0;
        libc::tcsetattr(0, libc::TCSANOW, &raw);
    }
    // Blocking read (VMIN=1): a SIGWINCH interrupt (EINTR) is not a key — just retry the read.
    let mut b = [0u8; 1];
    let n = loop {
        let r = libc::read(0, b.as_mut_ptr() as *mut libc::c_void, 1);
        if r < 0 && eintr() {
            continue;
        }
        break r;
    };
    if is_tty {
        libc::tcsetattr(0, libc::TCSANOW, &saved);
    }
    if n == 1 {
        alloc_str(&b)
    } else {
        STDIN_EOF.store(true, std::sync::atomic::Ordering::Relaxed);
        alloc_str(b"") // EOF
    }
}

/// `readKey _` — one raw keypress as a 1-char String (`""` at EOF). The Int arg is an ignored
/// placeholder (forces re-read per occurrence, like `readLine`).
#[no_mangle]
pub unsafe extern "C" fn axion_read_key(_unused: i64) -> i64 {
    read_key_impl()
}

/// Like `read_key_impl`, but wait at most `ms` milliseconds for a byte, else return `""`. A negative
/// `ms` blocks indefinitely (defers to `read_key_impl`). The timeout is a termios `VMIN=0/VTIME=<ds>`
/// timer on a RAW `libc::read` (not `poll`): a byte already in the kernel tty buffer (a burst — an arrow
/// `ESC [ A`, a paste) returns at once, and the timer fires only when the kernel is genuinely empty (a
/// lone `Esc`). No userspace buffer is kept (unlike `std::io::stdin`), so a burst is never hidden from a
/// later read. `VTIME` is deciseconds (100 ms granularity); `ms` rounds UP so a nonzero timeout never
/// truncates to 0. On a pipe (`tcgetattr` fails) it degrades to a plain read (bytes available / EOF).
/// `""` on timeout/EOF/`EINTR` is deliberately "no key available" (the resize case checks `resized`).
unsafe fn read_key_timeout_impl(ms: i64) -> i64 {
    install_winch();
    if ms < 0 {
        return read_key_impl();
    }
    let mut saved: libc::termios = std::mem::zeroed();
    let is_tty = libc::tcgetattr(0, &mut saved) == 0;
    if is_tty {
        let mut raw = saved;
        raw.c_lflag &= !(libc::ICANON | libc::ECHO);
        raw.c_cc[libc::VMIN] = 1;
        raw.c_cc[libc::VTIME] = 0;
        libc::tcsetattr(0, libc::TCSANOW, &raw);
    }
    // Do the TIMING with `poll` (not a VTIME terminal timer): the kernel RESTARTS an interrupted terminal
    // read even without SA_RESTART, but `poll` reliably fails with EINTR when a signal arrives — so a
    // SIGWINCH (resize) returns "" at once and a TUI's idle key-wait wakes IMMEDIATELY (then checks
    // `resized`), not after the timeout. `poll` sees the kernel fd directly, which is correct now that no
    // userspace buffer is kept. On POLLIN, read the one ready byte; timeout/EINTR/EOF → "".
    let to = if ms > i64::from(i32::MAX) {
        i32::MAX
    } else {
        ms as i32
    };
    let wfd = WINCH_RFD.load(std::sync::atomic::Ordering::Relaxed);
    let mut pfds = [
        libc::pollfd {
            fd: 0,
            events: libc::POLLIN,
            revents: 0,
        },
        libc::pollfd {
            fd: wfd,
            events: libc::POLLIN,
            revents: 0,
        },
    ];
    // Poll stdin AND the SIGWINCH self-pipe (if open). A resize writes the pipe → `poll` wakes here
    // (then the caller checks `resized`); a key makes stdin readable; neither → the timeout fires.
    let n = if wfd >= 0 { 2 } else { 1 };
    let start = std::time::Instant::now();
    libc::poll(pfds.as_mut_ptr(), n, to);
    // Drain any resize bytes so the next wait doesn't fire on a stale one (the `resized` flag carries it).
    if wfd >= 0 && (pfds[1].revents & libc::POLLIN) != 0 {
        let mut drain = [0u8; 64];
        while libc::read(wfd, drain.as_mut_ptr() as *mut libc::c_void, drain.len()) > 0 {}
    }
    // a broken self-pipe would make every later `poll` return at once: stop watching it
    if wfd >= 0 && (pfds[1].revents & (libc::POLLHUP | libc::POLLERR | libc::POLLNVAL)) != 0 {
        WINCH_RFD.store(-1, std::sync::atomic::Ordering::Relaxed);
    }
    let gone = libc::POLLHUP | libc::POLLERR | libc::POLLNVAL;
    let mut b = [0u8; 1];
    let (got, ended) = if (pfds[0].revents & libc::POLLIN) != 0 {
        let r = libc::read(0, b.as_mut_ptr() as *mut libc::c_void, 1);
        // 0 bytes from a readable fd is EOF; an error other than EINTR/EAGAIN is a dead terminal (EIO)
        (r, r == 0 || (r < 0 && !eintr() && !eagain()))
    } else {
        // timeout or resize wake ("no key"), or a hung-up terminal
        (0, (pfds[0].revents & gone) != 0)
    };
    if is_tty {
        libc::tcsetattr(0, libc::TCSANOW, &saved);
    }
    if got == 1 {
        return alloc_str(&b);
    }
    if ended {
        // Input is gone for good, so `poll` will return at once from now on. Mark it (`stdinClosed`)
        // and still take the full timeout: `readKeyTimeout ms` never reports "no key" sooner than
        // `ms`, so a loop that only waits for keys idles instead of spinning a core at 100%.
        STDIN_EOF.store(true, std::sync::atomic::Ordering::Relaxed);
        let left = std::time::Duration::from_millis(ms as u64).saturating_sub(start.elapsed());
        std::thread::sleep(left);
    }
    alloc_str(b"") // timeout, EOF, or resize wake
}

/// Was the last syscall's error `EAGAIN` (no data on a non-blocking fd — not an end of input)?
unsafe fn eagain() -> bool {
    std::io::Error::last_os_error().kind() == std::io::ErrorKind::WouldBlock
}

/// `readKeyTimeout ms` — one raw keypress as a 1-char String, or `""` if none arrives within `ms`
/// milliseconds (also `""` at EOF, after the same wait; `stdinClosed` tells the two apart). Unlike `readKey`'s ignored placeholder, `ms` is a real value —
/// it lets a TUI disambiguate a lone `Esc` from an arrow sequence without blocking.
#[no_mangle]
pub unsafe extern "C" fn axion_read_key_timeout(ms: i64) -> i64 {
    read_key_timeout_impl(ms)
}

/// `chr n` — the byte `n` as a 1-char String (the inverse of `charAt`). Pure. Intended for the
/// ASCII/control range (0-127) — e.g. `chr 27` is ESC, so ANSI escape sequences can be built
/// in-language (`chr 27 ++ "[2J"`) despite the lexer having no `\e`/`\xNN` escape.
#[no_mangle]
pub unsafe extern "C" fn axion_chr(n: i64) -> i64 {
    alloc_str(&[n as u8])
}

/// A `foreign` import's `String` result (§18): the NUL-terminated string C returned, copied into
/// a fresh Axión `String` (C keeps its own; NULL → ""). C's buffer must stay valid until the call
/// returns, no longer.
#[no_mangle]
pub unsafe extern "C" fn axion_str_from_cstr(p: i64) -> i64 {
    if p == 0 {
        return alloc_str(b"");
    }
    alloc_str(std::ffi::CStr::from_ptr(p as *const std::ffi::c_char).to_bytes())
}

/// Shell-free exec (§pass): run `argv_joined` (argv elements '\n'-separated; argv[0] = program) with
/// NO shell — nothing word-split/glob-expanded/injection-prone — feeding `stdin_str` on stdin only
/// when non-empty (else inherit the tty, so a child's pinentry works). `want_stdout` captures the
/// child's stdout as a String; otherwise returns the exit status. "" / -1 if it can't be spawned.
unsafe fn exec_impl(argv_joined: i64, stdin_str: i64, want_stdout: bool) -> i64 {
    use std::io::{Read, Write};
    use std::process::{Command, Stdio};
    let joined = str_bytes(argv_joined);
    let fail = || {
        if want_stdout {
            unsafe { alloc_str(b"") }
        } else {
            -1
        }
    };
    if joined.is_empty() || joined[0] == b'\n' {
        return fail();
    }
    let mut parts = joined.split(|&b| b == b'\n');
    let prog = parts.next().unwrap_or(b"");
    let mut cmd = Command::new(OsStr::from_bytes(prog));
    for a in parts {
        cmd.arg(OsStr::from_bytes(a));
    }
    let input = str_bytes(stdin_str);
    let feed = !input.is_empty();
    cmd.stdin(if feed {
        Stdio::piped()
    } else {
        Stdio::inherit()
    });
    cmd.stdout(if want_stdout {
        Stdio::piped()
    } else {
        Stdio::inherit()
    });
    let mut child = match cmd.spawn() {
        Ok(c) => c,
        Err(_) => return fail(),
    };
    if feed {
        if let Some(mut si) = child.stdin.take() {
            let _ = si.write_all(input); // dropped here → child sees EOF
        }
    }
    if want_stdout {
        let mut out = Vec::new();
        if let Some(mut so) = child.stdout.take() {
            let _ = so.read_to_end(&mut out);
        }
        let _ = child.wait();
        alloc_str(&out)
    } else {
        match child.wait() {
            Ok(st) => st.code().map_or(-1, i64::from),
            Err(_) => -1,
        }
    }
}

#[no_mangle]
pub unsafe extern "C" fn axion_exec_capture(argv_joined: i64, stdin_str: i64) -> i64 {
    exec_impl(argv_joined, stdin_str, true)
}
#[no_mangle]
pub unsafe extern "C" fn axion_exec_status(argv_joined: i64, stdin_str: i64) -> i64 {
    exec_impl(argv_joined, stdin_str, false)
}

/// `exitWith code` — terminate the process (never returns; the Int return sits in expr position).
#[no_mangle]
pub extern "C" fn axion_exit(code: i64) -> i64 {
    use std::io::Write;
    let _ = std::io::stdout().flush();
    std::process::exit(code as i32);
}

// Command-line arguments: a standalone `--release` binary's `main(argc, argv)` hands them here.
static ARGS: std::sync::OnceLock<Vec<Vec<u8>>> = std::sync::OnceLock::new();

#[no_mangle]
pub unsafe extern "C" fn axion_set_args(argc: i64, argv: i64) {
    let p = argv as *const *const std::os::raw::c_char;
    let mut v = Vec::with_capacity(argc.max(0) as usize);
    for i in 0..argc.max(0) {
        let s = *p.add(i as usize);
        v.push(if s.is_null() {
            Vec::new()
        } else {
            std::ffi::CStr::from_ptr(s).to_bytes().to_vec()
        });
    }
    let _ = ARGS.set(v);
}

/// Set the program arguments from Rust — for the Cranelift `--dev` JIT, whose in-process `main`
/// receives no C `argv` (the `--release` path instead calls `axion_set_args` from C `main`).
/// `args` is argv[1..] (the real arguments, no program name — matching axionc's `PROG_ARGS`); a
/// placeholder argv[0] is prepended so `axion_getarg`/`axion_getargs` index identically on both
/// native backends.
pub fn set_args_rs(args: &[String]) {
    let mut v: Vec<Vec<u8>> = Vec::with_capacity(args.len() + 1);
    v.push(b"axion".to_vec()); // placeholder for the program name (argv[0])
    for a in args {
        v.push(a.as_bytes().to_vec());
    }
    let _ = ARGS.set(v);
}

/// `getArg i` — the i-th program argument (0-based over argv[1..], excluding argv[0]), a FRESH
/// String ("" if out of range).
#[no_mangle]
pub unsafe extern "C" fn axion_getarg(i: i64) -> i64 {
    let args = ARGS.get();
    let idx = i + 1; // skip the program name
    match args {
        Some(a) if i >= 0 && (idx as usize) < a.len() => alloc_str(&a[idx as usize]),
        _ => alloc_str(b""),
    }
}

/// `getArgs _` — argv[1..] joined by '\n', a fresh String.
#[no_mangle]
pub unsafe extern "C" fn axion_getargs(_ignored: i64) -> i64 {
    let mut buf: Vec<u8> = Vec::new();
    if let Some(a) = ARGS.get() {
        for arg in a.iter().skip(1) {
            if !buf.is_empty() {
                buf.push(b'\n');
            }
            buf.extend_from_slice(arg);
        }
    }
    alloc_str(&buf)
}

#[inline]
fn box_bn(b: BigInt) -> i64 {
    Box::into_raw(Box::new(b)) as i64
}

/// SAFETY: `p` is a handle previously returned by an `axion_bignum_*` producer and not yet freed.
#[inline]
unsafe fn bn<'a>(p: i64) -> &'a BigInt {
    &*(p as *const BigInt)
}

fn div_by_zero() -> ! {
    eprintln!("Integer: divide by zero");
    std::process::exit(1);
}

#[no_mangle]
pub extern "C" fn axion_bignum_from_i64(n: i64) -> i64 {
    box_bn(BigInt::from_i64(n))
}

#[no_mangle]
pub unsafe extern "C" fn axion_bignum_from_str(sp: i64) -> i64 {
    let cs = std::ffi::CStr::from_ptr(sp as *const std::os::raw::c_char);
    box_bn(BigInt::from_str(cs.to_str().unwrap_or("0")))
}

/// Reclaim a boxed Integer (a no-op on a null handle, matching the C).
#[no_mangle]
pub unsafe extern "C" fn axion_bignum_free(p: i64) {
    if p != 0 {
        drop(Box::from_raw(p as *mut BigInt));
    }
}

#[no_mangle]
pub unsafe extern "C" fn axion_bignum_copy(a: i64) -> i64 {
    box_bn(bn(a).clone())
}

#[no_mangle]
pub unsafe extern "C" fn axion_bignum_add(a: i64, b: i64) -> i64 {
    box_bn(bn(a).add(bn(b)))
}
#[no_mangle]
pub unsafe extern "C" fn axion_bignum_sub(a: i64, b: i64) -> i64 {
    box_bn(bn(a).sub(bn(b)))
}
#[no_mangle]
pub unsafe extern "C" fn axion_bignum_mul(a: i64, b: i64) -> i64 {
    box_bn(bn(a).mul(bn(b)))
}

/// Truncated division (quotient toward zero) — `divmod` returns `None` only on a zero divisor.
#[no_mangle]
pub unsafe extern "C" fn axion_bignum_div(a: i64, b: i64) -> i64 {
    match bn(a).divmod(bn(b)) {
        Some((q, _)) => box_bn(q),
        None => div_by_zero(),
    }
}
#[no_mangle]
pub unsafe extern "C" fn axion_bignum_mod(a: i64, b: i64) -> i64 {
    match bn(a).divmod(bn(b)) {
        Some((_, r)) => box_bn(r),
        None => div_by_zero(),
    }
}

#[no_mangle]
pub unsafe extern "C" fn axion_bignum_eq(a: i64, b: i64) -> i64 {
    i64::from(bn(a).cmp(bn(b)) == Ordering::Equal)
}
#[no_mangle]
pub unsafe extern "C" fn axion_bignum_lt(a: i64, b: i64) -> i64 {
    i64::from(bn(a).cmp(bn(b)) == Ordering::Less)
}
#[no_mangle]
pub unsafe extern "C" fn axion_bignum_gt(a: i64, b: i64) -> i64 {
    i64::from(bn(a).cmp(bn(b)) == Ordering::Greater)
}

/// `showInteger` — the shortest decimal, into a fresh header-carrying (reclaimable) heap String.
#[no_mangle]
pub unsafe extern "C" fn axion_bignum_to_string(p: i64) -> i64 {
    let s = bn(p).to_string(); // Display: optional leading '-', then digits, no leading zeros
    let bytes = s.as_bytes();
    let buf = axion_alloc(bytes.len() as i64 + 1) as *mut u8;
    std::ptr::copy_nonoverlapping(bytes.as_ptr(), buf, bytes.len());
    *buf.add(bytes.len()) = 0; // NUL terminator
    buf as i64
}

/// The runtime symbols the Cranelift `--dev` JIT registers, as (name, address).
///
/// SINGLE SOURCE OF TRUTH for the runtime ABI surface: the LLVM `--release` path links these
/// same `#[no_mangle]` symbols from the staticlib, and `--dev` registers these pointers directly
/// with its JIT — so BOTH native backends now execute this one runtime (there is no second,
/// hand-maintained reimplementation to drift out of sync).
#[must_use]
pub fn runtime_symbols() -> Vec<(&'static str, *const u8)> {
    vec![
        (
            "axion_bignum_to_string",
            axion_bignum_to_string as *const u8,
        ),
        (
            "axion_tritvec_from_buffer",
            axion_tritvec_from_buffer as *const u8,
        ),
        (
            "axion_tritvec_matvec_sum",
            axion_tritvec_matvec_sum as *const u8,
        ),
        ("axion_alloc", axion_alloc as *const u8),
        ("axion_stack_grow0", axion_stack_grow0 as *const u8),
        ("axion_stack_grow1", axion_stack_grow1 as *const u8),
        ("axion_stack_grow2", axion_stack_grow2 as *const u8),
        ("axion_stack_grow3", axion_stack_grow3 as *const u8),
        ("axion_stack_grow4", axion_stack_grow4 as *const u8),
        ("axion_stack_grow5", axion_stack_grow5 as *const u8),
        ("axion_stack_grow6", axion_stack_grow6 as *const u8),
        ("axion_stack_grow7", axion_stack_grow7 as *const u8),
        ("axion_stack_grow8", axion_stack_grow8 as *const u8),
        ("axion_arena_alloc", axion_arena_alloc as *const u8),
        ("axion_arena_mark", axion_arena_mark as *const u8),
        ("axion_arena_new", axion_arena_new as *const u8),
        ("axion_arena_promote", axion_arena_promote as *const u8),
        ("axion_arena_release", axion_arena_release as *const u8),
        ("axion_arena_reset", axion_arena_reset as *const u8),
        ("axion_array_dot", axion_array_dot as *const u8),
        ("axion_array_free", axion_array_free as *const u8),
        ("axion_array_get", axion_array_get as *const u8),
        ("axion_array_iota", axion_array_iota as *const u8),
        ("axion_array_len", axion_array_len as *const u8),
        ("axion_array_new", axion_array_new as *const u8),
        ("axion_array_oob", axion_array_oob as *const u8),
        ("axion_array_range", axion_array_range as *const u8),
        ("axion_lane_oob", axion_lane_oob as *const u8),
        ("axion_par_for", axion_par_for as *const u8),
        ("axion_div_zero", axion_div_zero as *const u8),
        ("axion_contract_fail", axion_contract_fail as *const u8),
        ("axion_array_set", axion_array_set as *const u8),
        ("axion_array_sum", axion_array_sum as *const u8),
        ("axion_bignum_add", axion_bignum_add as *const u8),
        ("axion_bignum_copy", axion_bignum_copy as *const u8),
        ("axion_bignum_div", axion_bignum_div as *const u8),
        ("axion_bignum_eq", axion_bignum_eq as *const u8),
        ("axion_bignum_free", axion_bignum_free as *const u8),
        ("axion_bignum_from_i64", axion_bignum_from_i64 as *const u8),
        ("axion_bignum_from_str", axion_bignum_from_str as *const u8),
        ("axion_bignum_gt", axion_bignum_gt as *const u8),
        ("axion_bignum_lt", axion_bignum_lt as *const u8),
        ("axion_bignum_mod", axion_bignum_mod as *const u8),
        ("axion_bignum_mul", axion_bignum_mul as *const u8),
        ("axion_bignum_sub", axion_bignum_sub as *const u8),
        ("axion_block_copy", axion_block_copy as *const u8),
        ("axion_buf_copy", axion_buf_copy as *const u8),
        ("axion_buf_free", axion_buf_free as *const u8),
        ("axion_buf_iota", axion_buf_iota as *const u8),
        ("axion_buf_new", axion_buf_new as *const u8),
        ("axion_buf_ptr", axion_buf_ptr as *const u8),
        ("axion_buf_ptr_n", axion_buf_ptr_n as *const u8),
        ("axion_buf_sum", axion_buf_sum as *const u8),
        ("axion_buf_xor", axion_buf_xor as *const u8),
        ("axion_peek_f64", axion_peek_f64 as *const u8),
        ("axion_peek_addr_u8", axion_peek_addr_u8 as *const u8),
        ("axion_peek_addr_u16", axion_peek_addr_u16 as *const u8),
        ("axion_peek_addr_u32", axion_peek_addr_u32 as *const u8),
        ("axion_peek_addr_i32", axion_peek_addr_i32 as *const u8),
        ("axion_peek_addr_u64", axion_peek_addr_u64 as *const u8),
        ("axion_poke_addr_u8", axion_poke_addr_u8 as *const u8),
        ("axion_poke_addr_u16", axion_poke_addr_u16 as *const u8),
        ("axion_poke_addr_u32", axion_poke_addr_u32 as *const u8),
        ("axion_poke_addr_u64", axion_poke_addr_u64 as *const u8),
        ("axion_peek_u16", axion_peek_u16 as *const u8),
        ("axion_peek_u32", axion_peek_u32 as *const u8),
        ("axion_peek_u64", axion_peek_u64 as *const u8),
        ("axion_peek_u8", axion_peek_u8 as *const u8),
        ("axion_poke_f64", axion_poke_f64 as *const u8),
        ("axion_poke_u16", axion_poke_u16 as *const u8),
        ("axion_poke_u64", axion_poke_u64 as *const u8),
        ("axion_poke_u8", axion_poke_u8 as *const u8),
        ("axion_eput", axion_eput as *const u8),
        ("axion_eputs", axion_eputs as *const u8),
        ("axion_exec_capture", axion_exec_capture as *const u8),
        ("axion_exec_status", axion_exec_status as *const u8),
        ("axion_exit", axion_exit as *const u8),
        ("axion_file_exists", axion_file_exists as *const u8),
        ("axion_fold_bytes", axion_fold_bytes as *const u8),
        ("axion_free", axion_free as *const u8),
        ("axion_getarg", axion_getarg as *const u8),
        ("axion_getargs", axion_getargs as *const u8),
        ("axion_getenv", axion_getenv as *const u8),
        ("axion_i32_dot", axion_i32_dot as *const u8),
        ("axion_i32_get", axion_i32_get as *const u8),
        ("axion_i32_iota", axion_i32_iota as *const u8),
        ("axion_i32_len", axion_i32_len as *const u8),
        ("axion_i32_matvec_sum", axion_i32_matvec_sum as *const u8),
        ("axion_i32_new", axion_i32_new as *const u8),
        ("axion_i32_set", axion_i32_set as *const u8),
        ("axion_i32_sum", axion_i32_sum as *const u8),
        ("axion_i8_dot", axion_i8_dot as *const u8),
        ("axion_i8_dot_i8", axion_i8_dot_i8 as *const u8),
        ("axion_i8_get", axion_i8_get as *const u8),
        ("axion_i8_iota", axion_i8_iota as *const u8),
        ("axion_i8_len", axion_i8_len as *const u8),
        ("axion_i8_matvec_sum", axion_i8_matvec_sum as *const u8),
        ("axion_i8_new", axion_i8_new as *const u8),
        ("axion_i8_set", axion_i8_set as *const u8),
        ("axion_i8_sum", axion_i8_sum as *const u8),
        ("axion_mkdir_p", axion_mkdir_p as *const u8),
        ("axion_par_map", axion_par_map as *const u8),
        ("axion_connect", axion_connect as *const u8),
        ("axion_pipe3", axion_pipe3 as *const u8),
        ("axion_put", axion_put as *const u8),
        ("axion_puts", axion_puts as *const u8),
        ("axion_rand_hex", axion_rand_hex as *const u8),
        ("axion_readdir", axion_readdir as *const u8),
        ("axion_readdir_typed", axion_readdir_typed as *const u8),
        ("axion_readdir_listing", axion_readdir_listing as *const u8),
        ("axion_read_file", axion_read_file as *const u8),
        ("axion_read_line", axion_read_line as *const u8),
        ("axion_read_secret", axion_read_secret as *const u8),
        ("axion_read_key", axion_read_key as *const u8),
        ("axion_resized", axion_resized as *const u8),
        ("axion_stdin_closed", axion_stdin_closed as *const u8),
        ("axion_chr", axion_chr as *const u8),
        ("axion_str_from_cstr", axion_str_from_cstr as *const u8),
        ("axion_rename", axion_rename as *const u8),
        ("axion_run", axion_run as *const u8),
        ("axion_sess_alloc", axion_sess_alloc as *const u8),
        ("axion_sess_channel", axion_sess_channel as *const u8),
        ("axion_sess_new", axion_sess_new as *const u8),
        ("axion_sess_park_fd", axion_sess_park_fd as *const u8),
        ("axion_sess_pending", axion_sess_pending as *const u8),
        ("axion_sess_recv", axion_sess_recv as *const u8),
        ("axion_sess_run", axion_sess_run as *const u8),
        ("axion_sess_run_par", axion_sess_run_par as *const u8),
        ("axion_sess_send", axion_sess_send as *const u8),
        ("axion_sess_spawn", axion_sess_spawn as *const u8),
        ("axion_show_float", axion_show_float as *const u8),
        ("axion_show_int", axion_show_int as *const u8),
        ("axion_poke_u32", axion_poke_u32 as *const u8),
        ("axion_str_at", axion_str_at as *const u8),
        ("axion_strcat", axion_strcat as *const u8),
        ("axion_str_join", axion_str_join as *const u8),
        ("axion_str_cmp", axion_str_cmp as *const u8),
        ("axion_str_drop", axion_str_drop as *const u8),
        ("axion_closure_drop", axion_closure_drop as *const u8),
        ("axion_closure_copy", axion_closure_copy as *const u8),
        ("axion_str_len", axion_str_len as *const u8),
        ("axion_substr", axion_substr as *const u8),
        ("axion_system", axion_system as *const u8),
        ("axion_tritvec_dot", axion_tritvec_dot as *const u8),
        ("axion_tritvec_get", axion_tritvec_get as *const u8),
        ("axion_tritvec_iota", axion_tritvec_iota as *const u8),
        ("axion_tritvec_len", axion_tritvec_len as *const u8),
        ("axion_tritvec_new", axion_tritvec_new as *const u8),
        ("axion_tritvec_set", axion_tritvec_set as *const u8),
        ("axion_unlink", axion_unlink as *const u8),
        ("axion_write_file", axion_write_file as *const u8),
        ("ax_net_accept", ax_net_accept as *const u8),
        ("ax_net_close", ax_net_close as *const u8),
        ("ax_net_connect", ax_net_connect as *const u8),
        ("ax_net_listen", ax_net_listen as *const u8),
        ("ax_net_recv", ax_net_recv as *const u8),
        ("ax_net_send", ax_net_send as *const u8),
        ("ax_net_send_buf", ax_net_send_buf as *const u8),
        ("ax_unix_listen", ax_unix_listen as *const u8),
        ("ax_unix_connect", ax_unix_connect as *const u8),
        ("ax_fd_num", ax_fd_num as *const u8),
        ("ax_net_poll", ax_net_poll as *const u8),
        ("ax_net_recv_str", ax_net_recv_str as *const u8),
        ("ax_net_recv_buf", ax_net_recv_buf as *const u8),
        ("ax_net_take_fd", ax_net_take_fd as *const u8),
        ("ax_net_send_fd", ax_net_send_fd as *const u8),
        ("ax_fd_from_buffer", ax_fd_from_buffer as *const u8),
        ("ax_fd_close", ax_fd_close as *const u8),
        ("ax_map_fd", ax_map_fd as *const u8),
        ("ax_map_len", ax_map_len as *const u8),
        ("ax_map_addr", ax_map_addr as *const u8),
        ("ax_map_read_u8", ax_map_read_u8 as *const u8),
        ("ax_map_read_u32", ax_map_read_u32 as *const u8),
        ("ax_map_write_u32", ax_map_write_u32 as *const u8),
        ("ax_map_fill32", ax_map_fill32 as *const u8),
        ("ax_map_copy", ax_map_copy as *const u8),
        ("ax_fd_memfd", ax_fd_memfd as *const u8),
        ("ax_fd_dup", ax_fd_dup as *const u8),
        ("ax_fd_open", ax_fd_open as *const u8),
        ("ax_map_fd_at", ax_map_fd_at as *const u8),
        ("ax_fd_read", ax_fd_read as *const u8),
        ("ax_map_resize", ax_map_resize as *const u8),
        ("ax_map_unmap", ax_map_unmap as *const u8),
        ("axion_file_open", axion_file_open as *const u8),
        ("axion_file_errno", axion_file_errno as *const u8),
        ("axion_file_size", axion_file_size as *const u8),
        ("axion_file_read", axion_file_read as *const u8),
        ("axion_file_close", axion_file_close as *const u8),
        ("axion_buf_len", axion_buf_len as *const u8),
        (
            "ax_net_set_nonblocking",
            ax_net_set_nonblocking as *const u8,
        ),
        ("ax_net_wouldblock", ax_net_wouldblock as *const u8),
        (
            "axion_read_key_timeout",
            axion_read_key_timeout as *const u8,
        ),
    ]
}

#[cfg(test)]
mod tritvec_tests {
    use super::*;

    /// The weight `tritVecIota` packs at position `i`, and the naive (per-trit) matvec sum.
    fn naive_matvec(n: i64, k_width: i64) -> i64 {
        (0..n).map(|i| ((i % 3) - 1) * (i % k_width)).sum()
    }

    /// The fast paths (full bytes, unrolled MACs) agree with the naive definition on every size,
    /// including partial tail bytes and activation widths below / not dividing 5.
    #[test]
    fn iota_and_matvec_match_the_naive_definition() {
        unsafe {
            for n in [0i64, 1, 4, 5, 6, 9, 10, 11, 24, 25, 26, 99, 1000, 1003] {
                let tv = axion_tritvec_iota(n);
                for i in 0..n {
                    assert_eq!(axion_tritvec_get(tv, i), (i % 3) - 1, "iota n={n} i={i}");
                }
                for kw in [1i64, 2, 3, 4, 5, 6, 7, 10, 13, 64] {
                    let act = axion_array_iota(kw);
                    assert_eq!(
                        axion_tritvec_matvec_sum(tv, act, kw),
                        naive_matvec(n, kw),
                        "matvec n={n} k_width={kw}"
                    );
                    axion_array_free(act);
                }
                axion_free(tv);
            }
        }
    }
}
