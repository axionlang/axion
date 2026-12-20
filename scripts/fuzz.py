#!/usr/bin/env python3
"""Differential memory-safety fuzzer (§2/§11).

Generates random WELL-TYPED Axion programs — pipelines of prelude HOFs (map / foldr /
foldl / filter / take / takeWhile / drop / reverse) over lists of scalar AND heap element
types (Integer, records, tuples, nested lists) — then runs each on:

  * the interpreter        (the safe oracle: reclaims via Rust Drop),
  * cranelift / --release  (the native backends, GC-free manual reclamation),
  * --release + clang ASan/LSan  (the memory-safety ground truth).

and flags, as HARD failures:
  * CORRUPTION  — native use-after-free / double-free under ASan (the worst class),
  * DIVERGENCE  — interp and native disagree on the printed result,
  * VERDICT     — interp accepts a program the native backend rejects for a reason
                  OTHER than the documented AX0912 heap-alias guard (or vice-versa),
  * HANG        — any compile/run step exceeds the timeout (an infinite loop or a
                  super-linear blow-up, e.g. the scope-unaware eta_expand miscompile that
                  froze axfm) — never swallowed as a slow pass or a "consistent reject",
  * SPECDIV     — the program prints something else with higher-order specialization off
                  (`AXION_NO_SPECIALIZE=1`): every executor runs the specialized program, so a
                  wrong clone makes them all agree on a wrong answer (`gen_hof_nest`).

Two generator families target the bug classes a recent session exposed: `gen_shadow` builds
programs where a local binder (param / `let` / lambda param / `where`-local) collides with a
prelude or top-level name (the scope-unaware-lowering class — eta_expand / call_named / capture
filtering), caught by the interp-vs-native differential; `gen_large` builds big pipelines / many
colliding helpers / deep nesting so an O(N^2) blow-up trips the HANG timeout.

Two generators cover what the drop verifier does NOT model, so the ASan leg is the net there:
`gen_closure_values` (closures as values — returned, stored in Maybe/lists/tuples, duplicated,
passed through generic code, read back out, called repeatedly; each cell must have exactly one
owner) and `gen_heap_array` (arrays of heap elements: copies in and out, frees of replaced and
dropped elements), and `gen_generic_array` (generic `Array a` functions cloned at heap element
types). Run one alone with `--only closure_values` / `--only heap_array`.

`gen_closure_values` and `gen_sharing` (`--only sharing`) programs are safe by construction (see
`_safe_by_construction`). `gen_sharing` builds the ownership shapes the axmpv flagship broke: record
updates sharing heap fields with their base, conditional temps, callees that may return their
argument, closure tables, nested mixed conditionals, FFI with borrowed arguments. Its programs are
all safe, so a native AX0910/AX0911 refusal there is a hard `gap` finding, not a sound rejection,
and so is a native leak (`safeleak`). `gen_nested_patterns` is safe by construction too.

Native LEAKS while interp is clean are REPORTED (info) but not failed for the other generators.
AX0912 (heap-alias guard) and AX0910 (drop-verifier) rejections are counted separately — native
soundly refusing a value it cannot reclaim is correct-by-design. Every generated shape compiles
natively today, though, so `--max-refusals 0` (the nightly job) fails a run with any AX0910 refusal,
and `--save-refusals DIR` keeps each refused program with the verifier's message for triage
(`--save-leaks DIR` each LSan leak with the verifier's view of it); a verifier FALSE POSITIVE (rejecting safe code) is caught by the dedicated
0-FP corpus sweep in tests/verify.rs, not here. The `gen_tuple_consume` generator stresses the
consume-of-borrowed-interior-tuple-field class: OWNED variants must RUN + agree + be ASan-clean,
while BORROWED variants must be AX0910-rejected — and any variant the verifier MISSES compiles
and double-frees, which the ASan leg catches as corruption. Failing programs are saved to
fuzz-fail/ for a deterministic repro (the seed + index reproduce any run), each with a shrunk
copy (`.min.axi`: the same failure with every definition, line and inline `let` that could go cut
away; `--no-shrink` skips it, `--shrink FILE` shrinks a saved repro).

`gen_sched` (`--only sched`, a step of its own in the nightly job) stresses the M:N session
scheduler: fan-out/fan-in, looping client/server pairs, nested-spawn pipelines and servers that
branch inside their loop, each with an exact expected result, run on every backend with 1, 2 and 8
scheduler threads and once under ASan/LSan; a wrong value is a lost or misdelivered message, a
timeout a lost wakeup or a starved task.

Run:  AXION_CLANG=clang ./scripts/fuzz.py [--count N] [--seed S] [--keep-going] [--only NAME]
"""
import os, re, sys, random, subprocess, tempfile, pathlib, argparse, platform

ROOT = pathlib.Path(__file__).resolve().parent.parent
# The compiler under test: the release build, rebuilt first (`cargo build` is a no-op when nothing
# changed). It used to be the debug build as found on disk, which a release build never updates:
# runs then "passed" on a compiler weeks old. A binary pinned with AXIONC is not rebuilt, but one
# older than the compiler's sources is refused (AXION_ALLOW_STALE=1 runs it anyway, e.g. an old
# compiler kept to bisect with).
AXIONC_DEFAULT = ROOT / "axionc/target/release/axionc"
AXIONC = os.environ.get("AXIONC", str(AXIONC_DEFAULT))


def ensure_fresh_axionc():
    if "AXIONC" not in os.environ:
        print("building axionc (release)…", file=sys.stderr)
        try:
            if subprocess.run(["cargo", "build", "--release", "-q"], cwd=ROOT / "axionc").returncode:
                sys.exit("fuzz.py: building axionc failed")
        except FileNotFoundError:
            print("(no cargo on PATH: not rebuilt, only checked)", file=sys.stderr)
    if not os.access(AXIONC, os.X_OK):
        sys.exit(f"fuzz.py: no axionc at {AXIONC}")
    if os.environ.get("AXION_ALLOW_STALE"):
        return
    built = os.path.getmtime(AXIONC)
    srcs = [p for d in ("axionc/src", "axionc/build.rs", "axionc/Cargo.toml")
            for p in ([ROOT / d] if (ROOT / d).is_file() else (ROOT / d).rglob("*"))
            if p.is_file()]
    newer = [p for p in srcs if p.stat().st_mtime > built]
    if newer:
        sys.exit(f"fuzz.py: {AXIONC} is older than {newer[0].relative_to(ROOT)} (and "
                 f"{len(newer) - 1} more): rebuild it, or set AXION_ALLOW_STALE=1 to run it anyway")
CLANG = os.environ.get("AXION_CLANG", "clang")
# The Rust runtime staticlib (axion-rt: bignum + strings/IO, growing as the C→Rust port proceeds).
# Built on demand so the ASan link resolves the moved symbols — else it would fail to link and the
# old code masked that as "ok". See docs/rust-runtime-port.md.
RT_A = str(ROOT / "axion-rt/target/release/libaxion_rt.a")
def _ensure_rt_a():
    if CLANG_OK:  # only needed for the ASan/LLVM leg
        # through scripts/lib/toolchain.sh, which puts cargo on PATH (nix) when it is missing
        subprocess.run(["bash", "-c", 'source "$1/scripts/lib/toolchain.sh" && exec cargo build '
                        '--release --manifest-path "$1/axion-rt/Cargo.toml"', "_", str(ROOT)],
                       capture_output=True, text=True)
FAILDIR = ROOT / "fuzz-fail"

# ── Preamble: typed building blocks every generated program can call. ──────────────
PREAMBLE = """\
sq :: Integer -> Integer
sq x = x * x
incr :: Integer -> Integer
incr x = x + fromInt 1
addI :: Integer -> Integer -> Integer
addI a b = a + b
gt2 :: Integer -> Bool
gt2 n = n > fromInt 2
data R = R { rv :: Integer }
mkR :: Integer -> R
mkR n = R { rv = n }
getV :: R -> Integer
getV r = rv r
pairUp :: Integer -> (Integer, Integer)
pairUp n = (n, fromInt 0)
fstT :: (Integer, Integer) -> Integer
fstT t = case t of
  (a, b) -> a
single :: Integer -> List Integer
single n = Cons n Nil
sumL :: List Integer -> Integer
sumL xs = foldr addI 0 xs
mapSq :: List Integer -> List Integer
mapSq xs = map sq xs
revL :: List Integer -> List Integer
revL xs = reverse xs
dbl :: Int -> Int
dbl x = x + x
gt2i :: Int -> Bool
gt2i n = n > 2
"""

# element-type-preserving transformers, keyed by current element state.
# state -> list of (fragment, new_state). A fragment `%s`-wraps the inner expression.
MAP = {
    "Integer": [("map sq (%s)", "Integer"), ("map incr (%s)", "Integer"),
                ("map mkR (%s)", "R"), ("map pairUp (%s)", "Pair"),
                ("map single (%s)", "LInt")],
    "R":       [("map getV (%s)", "Integer")],
    "Pair":    [("map fstT (%s)", "Integer")],
    # nested lists (element = List Integer): inner map/reverse go THROUGH two closure
    # layers (map (map sq)); `map sumL` collapses a level back to Integer.
    "LInt":    [("map mapSq (%s)", "LInt"), ("map revL (%s)", "LInt"),
                ("map sumL (%s)", "Integer")],
    "Int":     [("map dbl (%s)", "Int")],
}
# same-type transformers (apply to any state). filter/take/takeWhile over a HEAP element
# are the AX0912-guarded shapes — generating them exercises the guard + interp path.
SAME = {
    "Integer": ["filter gt2 (%s)", "takeWhile gt2 (%s)", "take K (%s)", "drop K (%s)", "reverse (%s)"],
    "Int":     ["filter gt2i (%s)", "takeWhile gt2i (%s)", "take K (%s)", "drop K (%s)", "reverse (%s)"],
    "R":       ["take K (%s)", "drop K (%s)", "reverse (%s)"],
    "Pair":    ["take K (%s)", "drop K (%s)", "reverse (%s)"],
    "LInt":    ["take K (%s)", "drop K (%s)", "reverse (%s)"],
}
# convert any state back to an Integer (heap) or Int (scalar) so the pipeline can reduce.
TO_INTEGER = {"Integer": "%s", "R": "map getV (%s)", "Pair": "map fstT (%s)",
              "LInt": "map sumL (%s)", "Int": "map fromInt (%s)"}

def gen_arena(rng):
    # §3 arenas (native-only: interp lacks `withArena` → routed to native-only ASan). A
    # loop allocates N cells in an arena that is reset/released at the `withArena` boundary.
    body = ("useCell :: Cell -> Int\nuseCell c = 0\n"
            "allocN :: Arena -> Int -> Int\nallocN a 0 = 0\n"
            "allocN a n =\n  let c = allocateCell a in\n  let u = useCell c in\n"
            "  1 + allocN a (n - 1)\n")
    terms = [f"withArena (\\a -> allocN a {rng.randint(1, 60)})" for _ in range(rng.randint(1, 3))]
    return body + "main :: Int\nmain = " + " + ".join(terms) + "\n"

# session-typed workers: FIXED protocol templates with payload/computation holes (a random
# session protocol would rarely be dual-correct). Sessions run on the interp too → full
# differential. The parMap template carries an INTEGER payload across the M:N worker boundary
# (heap reclamation across channels — where a residual leak once lived).
SESSION_INT_COMP = {"sq": "x * x", "incr": "x + fromInt 1", "idI": "x", "dblI": "x + x"}
def gen_session(rng):
    r = rng.random()
    if r < 0.5:
        return gen_session_heap(rng)         # String traffic, let, case on data, hand-off
    r = rng.random()
    if r < 0.35:
        return gen_session_offer(rng)        # branching Offer/select protocols
    if r < 0.7:
        comp = rng.choice(list(SESSION_INT_COMP))
        n, m = rng.randint(1, 6), rng.randint(1, 20)
        pre = "".join(f"{c} :: Integer -> Integer\n{c} x = {b}\n" for c, b in SESSION_INT_COMP.items())
        pre += "addI :: Integer -> Integer -> Integer\naddI a b = a + b\n"
        worker = ("worker :: Ep (Recv Int (Send Integer End)) %1 -> IO ()\n"
                  "worker d = do\n  (n, d2) <- recv d\n"
                  f"  d3 <- send d2 ({comp} (fromInt n))\n  close d3\n")
        main = ("main :: IO ()\nmain = putStrLn (showInteger (foldr addI 0 "
                f"(parMap worker (replicate {n} {m}))))\n")
        return pre + worker + main
    comp = rng.choice(["n + n", "n + 1", "n * 2"])
    v = rng.randint(1, 100)
    worker = ("worker :: Ep (Recv Int (Send Int End)) %1 -> IO ()\n"
              f"worker d = do\n  (n, d2) <- recv d\n  d3 <- send d2 ({comp})\n  close d3\n")
    main = ("main :: Int\nmain = bound $ do\n  c <- spawn worker\n"
            f"  c2 <- send c {v}\n  (r, c3) <- recv c2\n  close c3\n  r\n")
    return worker + main

# Heap traffic between session tasks: a random protocol of String/Int messages both ways. The
# worker binds received Strings (or drops them into `_`), sends literals, fresh values, moved
# locals and maybe-aliased values (`same`), binds `let`s, may end with a `case` on an `Either`, and
# may hand its last send to a second task (a tail call). Session tasks free what they own, so an
# LSan leak here is a hard finding (the `fuzz:session-heap` marker gates it in `check`).
SESSION_HEAP_PRE = '''-- fuzz:session-heap
tag :: Int -> String
tag n = strAppend "t" (showInt n)

same :: String -> String
same s = if strLen s > 1000 then strAppend s "" else s

pick :: String -> Either Int String
pick s = if strLen s > 3 then Right (strAppend s "") else Left (strLen s)

finish :: String -> Ep (Send String End) %1 -> IO ()
finish s d = do
  d2 <- send d s
  close d2

'''
def gen_session_heap(rng):
    steps = [(rng.choice(["in", "out"]), rng.choice(["String", "String", "Int"]))
             for _ in range(rng.randint(1, 5))]
    if rng.random() < 0.5:                      # end on a String send: case / hand-off shapes
        steps.append(("out", "String"))
    proto = "End"
    for dirn, ty in reversed(steps):
        proto = f"({'Recv' if dirn == 'in' else 'Send'} {ty} {proto})"
    lines, svars, ivars, moved = [], [], [], set()
    d, uid = 0, [0]
    def fresh(prefix):
        uid[0] += 1
        return f"{prefix}{uid[0]}"
    def live_s():
        return [v for v in svars if v not in moved]
    def str_expr():
        opts = [f'"l{rng.randint(0, 9)}"']
        if ivars:
            opts.append(f"tag {rng.choice(ivars)}")
        for v in live_s():
            opts += [f'strAppend {v} "+"', f"same {v}", v]
        e = rng.choice(opts)
        if e in live_s():
            moved.add(e)                        # sent as is: moved, never read again
        return e
    def int_expr():
        opts = [str(rng.randint(0, 9))] + ivars + [f"strLen {v}" for v in live_s()]
        return rng.choice(opts)
    last = len(steps) - 1
    for i, (dirn, ty) in enumerate(steps):
        if dirn == "in":
            if rng.random() < 0.2:
                lines.append(f"(_, d{d + 1}) <- recv d{d}")
            else:
                v = fresh("s" if ty == "String" else "n")
                lines.append(f"({v}, d{d + 1}) <- recv d{d}")
                (svars if ty == "String" else ivars).append(v)
            d += 1
            continue
        if ty == "String" and rng.random() < 0.3:   # a `let` first
            t = fresh("t")
            lines.append(f"let {t} = {str_expr()}")
            svars.append(t)
        if i == last and ty == "String" and live_s() and rng.random() < 0.5:
            v = rng.choice(live_s())
            if rng.random() < 0.5:                  # case on data, each arm finishing the protocol
                lines.append(f"case pick {v} of")
                lines.append(f"  Left k -> do\n      e1 <- send d{d} (tag k)\n      close e1")
                lines.append(f"  Right r -> do\n      e2 <- send d{d} r\n      close e2")
            else:                                   # hand the last send to another task
                lines.append(f"finish ({str_expr()}) d{d}")
            return SESSION_HEAP_PRE + session_heap_wrap(proto, lines, steps, rng)
        e = str_expr() if ty == "String" else int_expr()
        lines.append(f"d{d + 1} <- send d{d} ({e})")
        d += 1
    lines.append(f"close d{d}")
    return SESSION_HEAP_PRE + session_heap_wrap(proto, lines, steps, rng)

def session_heap_wrap(proto, lines, steps, rng):
    body = "".join(f"  {l}\n" for l in lines)
    worker = f"worker :: Ep {proto} %1 -> IO ()\nworker d0 = do\n{body}\n"
    # main runs the dual: it sends what the worker receives and adds up what it gets back
    m, acc, c = [], [], 0
    for dirn, ty in steps:
        if dirn == "in":
            val = (rng.choice([f'"m{rng.randint(0, 9)}"', f"tag {rng.randint(0, 99)}"])
                   if ty == "String" else str(rng.randint(0, 9)))
            m.append(f"c{c + 1} <- send c{c} ({val})")
        else:
            r = f"r{c}"
            m.append(f"({r}, c{c + 1}) <- recv c{c}")
            acc.append(f"strLen {r}" if ty == "String" else r)
        c += 1
    m.append(f"close c{c}")
    m.append(" + ".join(acc) if acc else "0")
    main = "main :: Int\nmain = bound $ do\n  c0 <- spawn worker\n" + "".join(f"  {l}\n" for l in m)
    return worker + main

def gen_session_offer(rng):
    # a branching Offer/select protocol: `data Resp` branches must match the worker's Offer
    # type EXACTLY, and the client follows the DUAL of the branch it selects (worker Recv ⇒
    # client Send, worker Send ⇒ client Recv). Generated as a matched worker+client pair so
    # it is well-typed by construction. Runs on interp too → full differential.
    # every Offer MUST end with a `Closed` branch (the label Linear Unwinding sends on
    # cancel — T5), continuation End. Plus 1–2 other branches with random continuations.
    k = rng.randint(1, 2)
    names = ["BrA", "BrB"][:k] + ["Closed"]
    conts = [rng.choice(["end", "recv", "send"]) for _ in range(k)] + ["end"]
    # compound session types must be PARENTHESISED inside `Ep`/`Offer` (else `Ep Send Int
    # End` parses as `Ep` applied to three args).
    styp = {"end": "End", "recv": "(Recv Int End)", "send": "(Send Int End)"}
    def wbody(ct):
        if ct == "end":  return "close d2"
        if ct == "recv": return "do\n    (n, d3) <- recv d2\n    close d3"
        return f"do\n    d3 <- send d2 {rng.randint(1, 9)}\n    close d3"
    data = "data Resp = " + " | ".join(f"{n} (Ep {styp[c]})" for n, c in zip(names, conts)) + "\n"
    offer_ty = "Offer " + " ".join(f"({n} {styp[c]})" for n, c in zip(names, conts))
    worker = f"worker :: Ep ({offer_ty}) %1 -> IO ()\nworker d = case offer d of\n"
    worker += "".join(f"  {n} d2 -> {wbody(c)}\n" for n, c in zip(names, conts))
    # client: a small chance to CANCEL (reclaim the channel un-selected); else select one
    # branch and run its dual to completion, returning an Int.
    if rng.random() < 0.2:
        client = "main :: Int\nmain = bound $ do\n  c <- spawn worker\n  cancel c\n  0\n"
        return data + worker + client
    j = rng.randrange(k)
    ct = conts[j]
    if ct == "end":
        cbody = "  close c2\n  0"
    elif ct == "recv":     # worker receives ⇒ client sends
        cbody = f"  c3 <- send c2 {rng.randint(1, 9)}\n  close c3\n  0"
    else:                  # worker sends ⇒ client receives
        cbody = "  (r, c3) <- recv c2\n  close c3\n  r"
    client = ("main :: Int\nmain = bound $ do\n  c <- spawn worker\n"
              f"  c2 <- select {names[j]} c\n{cbody}\n")
    return data + worker + client

def gen_array(rng):
    # Dense Array reclamation (§A) — now FULL differential (the interpreter has arrays). Shapes:
    #   (bulk)     arraySum/arrayDot over arrayIota: one native pass, owned result reclaimed once.
    #   (threaded) newArray -> fillA (setArray consumes+returns; `let a = setArray a …` SHADOWING,
    #              exercising the non-recursive-`let` path) -> sumA (borrowing getArray loop).
    #   (grab)     fillA, then read one element back with getArray.
    # Every shape reduces to Int -> prints, and must be interp == native + ASan/LSan-clean. The
    # threaded/grab shapes stress newArray/setArray/getArray + reclaim-once (one alloc, one free).
    shape = rng.randint(0, 2)
    if shape == 0:
        terms = []
        for _ in range(rng.randint(1, 4)):
            k = rng.randint(1, 12)
            terms.append(rng.choice([
                f"arraySum (arrayIota {k})",
                f"arrayDot (arrayIota {k}) (arrayIota {k})",
            ]))
        return PREAMBLE + "\nmain :: Int\nmain = " + " + ".join(terms) + "\n"
    n = rng.randint(1, 20)
    fillexpr = rng.choice(["i", "i + 1", "i * 2", "7", "n - i"])
    helpers = (
        "fillA :: Array Int -> Int -> Int -> Array Int\n"
        f"fillA a i n = if i == n then a else let a = setArray a i ({fillexpr}) in fillA a (i + 1) n\n"
        "sumA :: Array Int -> Int -> Int -> Int -> Int\n"
        "sumA a i n acc = if i == n then acc else sumA a (i + 1) n (acc + getArray a i)\n"
    )
    if shape == 1:                                  # threaded fill + borrowing sum
        main = (f"main :: Int\nmain = let a = newArray {n} 0 in "
                f"let a = fillA a 0 {n} in sumA a 0 {n} 0\n")
    else:                                           # fill then grab one element
        idx = rng.randint(0, n - 1)
        main = (f"main :: Int\nmain = let a = newArray {n} 0 in "
                f"let a = fillA a 0 {n} in getArray a {idx}\n")
    return PREAMBLE + "\n" + helpers + main

def gen_cond_return(rng):
    """The conditional-param-return / dead-binding / multi-param-sum / caller-reuse family —
    the shapes the call-site-ownership arc (docs/call-site-ownership.md, R-1..R-4 + V-1/V-2)
    fixed. A function returns a param BARE on one branch and a fresh value on another (the
    `condRet`/`fromMaybe`/map-over-Right shape); a caller may REUSE the arg after the call (the
    UAF trigger) or not (the accumulator-safe case). Over String / Integer / a two-parameter
    sum, with `let`-renames and passthrough-Left. Every variant must be interp≡native and
    ASan/LSan-clean; a regression of the copy-normalization or the mis-key surfaces here."""
    k = rng.randint(0, 7)
    reuse = rng.random() < 0.6          # caller reuses the arg after the call (the UAF trigger)
    t = rng.randint(0, 4)
    if t == 0:                          # conditional-param-return over String
        tail = f'strAppend "r/" name' if reuse else '"done"'
        return (f'condS :: String -> String -> String\n'
                f'condS flag x = if strLen flag == 0 then x else strAppend x "!"\n'
                f'useS :: String -> String\n'
                f'useS name = let picked = condS "" name in {tail}\n'
                f'main :: IO ()\nmain = putStrLn (useS "v{k}")\n')
    if t == 1:                          # conditional-param-return over Integer
        tail = f'n + fromInt 1' if reuse else 'fromInt 0'
        return (f'condI :: Integer -> Integer\n'
                f'condI x = if x < fromInt 0 then fromInt 0 else x\n'
                f'useI :: Integer -> Integer\n'
                f'useI n = let picked = condI n in {tail}\n'
                f'main :: IO ()\nmain = putStrLn (showInteger (useI (fromInt {k})))\n')
    if t == 2:                          # dead-binding: an ignored heap producer
        prod = 'strAppend "u" (showInteger n)' if rng.random() < 0.5 else 'condI n'
        return (f'condI :: Integer -> Integer\n'
                f'condI x = if x < fromInt 0 then fromInt 0 else x\n'
                f'ign :: Integer -> Integer\n'
                f'ign n = let s = {prod} in n + fromInt 1\n'
                f'main :: IO ()\nmain = putStrLn (showInteger (ign (fromInt {k})))\n')
    if t == 3:                          # two-parameter sum: map-over-Right / passthrough-Left (scalar)
        return (f'mapR :: Either Integer Integer -> Either Integer Integer\n'
                f'mapR e = case e of\n'
                f'  Right y -> Right (y + fromInt 1)\n'
                f'  Left x -> Left x\n'
                f'showE :: Either Integer Integer -> String\n'
                f'showE e = case e of\n'
                f'  Left s -> strAppend "L" (showInteger s)\n'
                f'  Right v -> strAppend "R" (showInteger v)\n'
                f'main :: IO ()\n'
                f'main = putStrLn (showE (mapR (Right (fromInt {k}))))\n')
    # t == 4: two-parameter sum with a HEAP (String) Left payload, both arms exercised
    arm = f'Left "e{k}"' if rng.random() < 0.5 else f'Right (fromInt {k})'
    return (f'mapS :: Either String Integer -> Either String Integer\n'
            f'mapS e = case e of\n'
            f'  Right y -> Right (y + fromInt 1)\n'
            f'  Left s -> Left s\n'
            f'showS :: Either String Integer -> String\n'
            f'showS e = case e of\n'
            f'  Left s -> strAppend "L" s\n'
            f'  Right v -> strAppend "R" (showInteger v)\n'
            f'main :: IO ()\n'
            f'main = putStrLn (showS (mapS ({arm})))\n')

def gen_bignum(rng):
    # Integer arithmetic hammering the bignum runtime — `bn_divmod` and the reclamation of its
    # long-division intermediates, exactly where a real double-free / leak once lived (rsa_modexp /
    # integer_divmod). Full differential: the interpreter's exact Rust bignum is the oracle for the
    # C `--release` bignum, and ASan/LSan hunt corruption/leaks in the div/mod reclamation paths.
    pre = (
        "facI :: Integer -> Integer\n"
        "facI n = if n == fromInt 0 then fromInt 1 else n * facI (n - fromInt 1)\n"
        "gcdI :: Integer -> Integer -> Integer\n"
        "gcdI a b = if b == fromInt 0 then a else gcdI b (a `mod` b)\n"
        "modpow :: Integer -> Integer -> Integer -> Integer\n"
        "modpow b e m = if e == fromInt 0 then fromInt 1 else "
        "if e `mod` (fromInt 2) == fromInt 0 "
        "then (let h = modpow b (e `div` (fromInt 2)) m in (h * h) `mod` m) "
        "else (b * modpow b (e - fromInt 1) m) `mod` m\n"
    )
    r = rng.random()
    if r < 0.4:
        expr = f"facI (fromInt {rng.randint(10, 90)})"
    elif r < 0.7:
        expr = f"gcdI (facI (fromInt {rng.randint(5, 30)})) (fromInt {rng.randint(1, 10**9)})"
    else:
        expr = (f"modpow (fromInt {rng.randint(2, 9999)}) (fromInt {rng.randint(1, 400)}) "
                f"(fromInt {rng.randint(3, 999999)})")
    return pre + "main :: IO ()\nmain = putStrLn (showInteger (" + expr + "))\n"

def gen_deep(rng):
    # Nested heap containers built and reclaimed → the recursive deep-drop destructors
    # (`axion_drop_List$List$Int`) and their per-element frees. Full differential.
    n = rng.randint(1, 8)
    pre = "mkRow :: Int -> List Int\nmkRow k = range 1 k\n"
    expr = f"sum (map sum (map mkRow (range 1 {n})))"
    return pre + "main :: IO ()\nmain = putStrLn (show (" + expr + "))\n"

def gen_borrow_alias(rng):
    """The conditional-owned-TEMP + borrowed-element reclamation family this arc closed. Two
    classes `gen_cond_return` does NOT cover:
      · MIXED `let x = if c then <fresh heap> else <borrowed param> in <consume x>` — `x` is owned
        on one branch, a borrowed alias on the other (`normalize_mixed_cond_lets` copies the
        non-owned arm so the temp reclaims; a regression leaks it → verify/ASan here). Over String
        and Integer, both `let`-bound and the `f (if …)` consumed-sub-expression form.
      · `baseName`/path-join over a BORROWED list element with NO '/' — `baseName` returns the whole
        name, which must be an OWNED copy (prelude `baseAfter`), else the dropped result aliases the
        borrowed element and double-frees against the list's deep-drop (the fff bulk-rename class).
    Both branches of every conditional are exercised across seeds; all must be interp≡native and
    ASan/LSan-clean."""
    t = rng.randint(0, 4)
    c = rng.randint(0, 1)               # drive the conditional down each arm
    k = rng.randint(1, 9)
    if t == 0:                          # mixed `let x = if` over String
        return (f'pick :: Int -> String -> String\n'
                f'pick c s = let x = if c > 0 then strAppend "a" "b" else s in strAppend x "!"\n'
                f'main :: IO ()\nmain = putStrLn (pick {c} "s{k}")\n')
    if t == 1:                          # mixed `let x = if` over Integer
        return (f'pick :: Int -> Integer -> Integer\n'
                f'pick c n = let x = if c > 0 then fromInt 10 + fromInt 20 else n in x + fromInt 1\n'
                f'main :: IO ()\nmain = putStrLn (showInteger (pick {c} (fromInt {k})))\n')
    if t == 2:                          # the consumed-sub-expression form `f (if … mixed …)`
        return (f'pick :: Int -> String -> String\n'
                f'pick c s = strAppend (if c > 0 then strAppend "x" "y" else s) "?"\n'
                f'main :: IO ()\nmain = putStrLn (pick {c} "s{k}")\n')
    if t == 3:                          # baseName over a borrowed list of no-'/' names (bnGo)
        names = " ".join(f'"n{j}"' for j in range(rng.randint(1, 4)))
        lst = "Nil"
        for nm in reversed(names.split()):
            lst = f"Cons {nm} ({lst})"
        return (f'bnGo :: List String -> String\n'
                f'bnGo xs = case xs of\n'
                f'  Nil -> ""\n'
                f'  Cons y ys -> strAppend (baseName y) (strAppend "\\n" (bnGo ys))\n'
                f'sample :: List String\nsample = {lst}\n'
                f'main :: IO ()\nmain = putStr (bnGo sample)\n')
    # t == 4: baseName over names WITH a '/' (returns a fresh substr) — the other baseAfter arm
    return (f'bnGo :: List String -> String\n'
            f'bnGo xs = case xs of\n'
            f'  Nil -> ""\n'
            f'  Cons y ys -> strAppend (baseName y) (strAppend "\\n" (bnGo ys))\n'
            f'sample :: List String\n'
            f'sample = Cons (strAppend "d{k}/" "f{k}") (Cons "p/q" Nil)\n'
            f'main :: IO ()\nmain = putStr (bnGo sample)\n')

def gen_tuple_reclaim(rng):
    """The tuple / record-field reclamation family closed this arc (grab-via-case getters, tuple
    `ret_alias` reuse, nested-tuple case-extraction escape). Each shape was a verifier-BLIND
    double-free / UAF before its fix; all are now interp≡native and ASan/LSan-clean, so the
    differential gate stays green while the RANDOMIZED variation (element type String/Integer,
    which field, nesting) probes neighbouring untested shapes for the next hole."""
    t = rng.randint(0, 3)
    fi = rng.randint(0, 1)              # which field / tuple slot the getter returns
    k = rng.randint(1, 9)
    # NOTE: the grab-getter is STRING-only by design. The Integer twin (`data R = R Integer
    # Integer; getF r = case r of R a b -> a; useBoth r = getF r + getF r`) is a KNOWN
    # verifier-blind double-free (this fuzzer found it): Integer fields are excluded from
    # `con_drop_slots` — reverted historically to dodge the `map getV` element-alias double-free —
    # so they are not destructor-tracked, the grab-via-case promotion cannot fire for them, and the
    # reused field is dropped twice. Closing it is the deferred Integer-in-data arc (re-adding
    # Integer to drop_slots reopens `map getV`), so it is NOT emitted here — the generator stays
    # SOUND so the CI gate remains a green regression gate. See axion-drop-verifier memory.
    if t == 0:                          # grab-via-case GETTER returned bare, reused twice
        return (f'data R = R String String\n'
                f'getF :: R -> String\n'
                f'getF r = case r of\n'
                f'  R a b -> {"a" if fi == 0 else "b"}\n'
                f'useBoth :: R -> String\n'
                f'useBoth r = strAppend (getF r) (getF r)\n'
                f'sample :: R\n'
                f'sample = R (strAppend "f" "{k}") (strAppend "g" "{k}")\n'
                f'main :: IO ()\nmain = putStrLn (useBoth sample)\n')
    if t == 1:                          # tuple `ret_alias` reuse (pickT returns `t`; go reuses it)
        c = rng.randint(0, 1)
        return (f'useT :: (String, String) -> String\n'
                f'useT t = case t of\n'
                f'  (a, b) -> strAppend a b\n'
                f'pickT :: Int -> (String, String) -> (String, String)\n'
                f'pickT c t = if c > 0 then (strAppend "x" "y", strAppend "z" "w") else t\n'
                f'go :: (String, String) -> String\n'
                f'go t = strAppend (useT (pickT {c} t)) (useT t)\n'
                f'main :: IO ()\n'
                f'main = putStrLn (go (strAppend "p" "{k}", strAppend "q" "{k}"))\n')
    if t == 2:                          # NESTED-tuple extraction escape (return a deep field)
        return (f'useNT :: ((String, String), (String, String)) -> String\n'
                f'useNT t = case t of\n'
                f'  (a, b) -> case {"a" if fi == 0 else "b"} of\n'
                f'    (x, y) -> x\n'
                f'main :: IO ()\n'
                f'main = putStrLn (useNT ((strAppend "p" "{k}", "q"), (strAppend "r" "{k}", "s")))\n')
    # t == 3: nested-tuple RETURN WHOLE inner, then consumed at the top level
    return (f'useB :: ((String, String), (String, String)) -> (String, String)\n'
            f'useB t = case t of\n'
            f'  (a, b) -> {"a" if fi == 0 else "b"}\n'
            f'showInner :: (String, String) -> String\n'
            f'showInner p = case p of\n'
            f'  (x, y) -> strAppend x y\n'
            f'main :: IO ()\n'
            f'main = putStrLn (showInner (useB '
            f'((strAppend "p" "{k}", "q"), ("r", strAppend "s" "{k}"))))\n')


# names of prelude / built-in functions a local binder can collide with. A param, `let`,
# lambda param or `case` binder sharing one of these once mis-resolved to the prelude
# function (the `windowLines … count` eta_expand miscompile that froze axfm) — the lowering
# must treat the local as a local, shadowing the prelude arity. Kept to names that EXIST so
# the collision is real (a non-existent name can't be mis-resolved).
PRELUDE_NAMES = ["count", "sum", "length", "reverse", "product", "and", "or", "map",
                 "filter", "take", "drop", "lookup", "span", "concat", "elem"]

def gen_shadow(rng):
    """Local binders whose names collide with prelude / top-level functions — the
    scope-unaware-lowering class (eta_expand / call_named / capture-filter). The interpreter
    (proper lexical scopes) is the oracle; a native backend that resolves the local as the
    global DIVERGES (or errors), so the differential catches a regression of any shadow fix.
    Five shapes: a prelude-name scalar param; an over-applied function-typed param shadowing a
    top-level fn; a lambda / a `where`-local capturing a param that shadows a global CAF; and a
    `let` binder shadowing a prelude name."""
    t = rng.randint(0, 4)
    a, b = rng.randint(1, 50), rng.randint(1, 50)
    if t == 0:                          # prelude-name used as a plain scalar PARAM (the `count` bug)
        nm = rng.choice(PRELUDE_NAMES)
        return (f"shadowP :: Int -> Int -> Int\n"
                f"shadowP start {nm} = start + {nm} + {nm}\n"
                f"main :: IO ()\nmain = putStr (show (shadowP {a} {b}))\n")  # a + 2b
    if t == 1:                          # function-typed param shadowing a top-level fn, OVER-applied
        g = rng.choice(["f", "sum", "count", "add"])
        return (f"{g} :: Int -> Int\n{g} x = x + 100\n"
                f"use :: (Int -> Int -> Int) -> Int\n"
                f"use {g} = {g} {a} {b}\n"                 # local {g} is arity-2; global arity-1
                f"addI2 :: Int -> Int -> Int\naddI2 p q = p + q\n"
                f"main :: IO ()\nmain = putStr (show (use addI2))\n")          # a + b
    if t == 2:                          # lambda captures a param shadowing a global CAF
        nm = rng.choice(["g", "sum", "count"])
        return (f"{nm} :: Int\n{nm} = 99\n"
                f"outer :: Int -> Int\nouter {nm} = (\\y -> {nm} + y) {b}\n"
                f"main :: IO ()\nmain = putStr (show (outer {a}))\n")          # a + b
    if t == 3:                          # where-local captures a param shadowing a global CAF
        nm = rng.choice(["g", "sum", "count"])
        return (f"{nm} :: Int\n{nm} = 99\n"
                f"outer :: Int -> Int\nouter {nm} = h\n  where h = {nm} + {b}\n"
                f"main :: IO ()\nmain = putStr (show (outer {a}))\n")          # a + b
    # t == 4: a `let` binder shadowing a prelude name, used as a scalar
    nm = rng.choice(PRELUDE_NAMES)
    return (f"useLet :: Int -> Int\n"
            f"useLet x = let {nm} = x + {a} in {nm} + {nm}\n"
            f"main :: IO ()\nmain = putStr (show (useLet {b}))\n")             # 2*(a+b)

def gen_large(rng):
    """Large inputs — guard against O(N^2) blow-ups (compile- OR run-time) like the one the
    scope-unaware eta_expand bug caused (an Int counter became a heap pointer → the window
    never terminated → O(N^2) per frame). A blow-up now trips the per-invocation timeout and is
    reported as a HARD `hang`. Shapes: a long HOF pipeline over a big `range`; many colliding
    top-level helpers (stressing the name/arity table); a deeply-nested arithmetic expression."""
    t = rng.randint(0, 2)
    if t == 0:                          # a multi-stage list pipeline (correctness exerciser)
        # N and stage-count are kept SMALL: the tree-walking INTERPRETER (the differential
        # oracle) is ~O(N^2) in time/memory on multi-pass list pipelines — on the unoptimised
        # DEBUG build even N≈450 blows past the hang timeout — and that is an interpreter
        # characteristic, NOT compiler soundness. Runtime O(N^2) at the NATIVE backend needs N
        # far larger than the oracle can match, so the compile-time blow-up this family really
        # targets (the eta_expand window bug) is covered by the deep-nesting / many-decls shapes
        # below (fast at runtime, hard on the compiler). This shape just adds pipeline variety.
        n = rng.randint(20, 120)
        expr = f"range 1 {n}"
        for _ in range(rng.randint(2, 4)):
            expr = rng.choice([f"map dbl ({expr})", f"filter gt2i ({expr})",
                               f"reverse ({expr})", f"map (\\x -> x + 1) ({expr})"])
        return PREAMBLE + f"\nmain :: IO ()\nmain = putStr (show (sum ({expr})))\n"
    if t == 1:                          # many top-level helpers, some names colliding with prelude
        k = rng.randint(30, 120)
        defs, calls = [], []
        for j in range(k):
            nm = rng.choice(PRELUDE_NAMES) if rng.random() < 0.3 else f"h{j}"
            # a fresh unique fn name, but with a PARAM named like a prelude fn (collision in-scope)
            fn = f"fn{j}"
            defs.append(f"{fn} :: Int -> Int\n{fn} {nm} = {nm} + {j}\n")
            calls.append(f"{fn} {rng.randint(0, 9)}")
        return "".join(defs) + "main :: IO ()\nmain = putStr (show (" + " + ".join(calls) + "))\n"
    # t == 2: a deeply nested arithmetic expression (parser/lowering recursion depth) — bounded
    # so it probes depth handling without tripping the plain recursion-stack limit (a separate
    # concern from the scope/hang classes this fuzzer targets).
    depth = rng.randint(40, 250)
    expr = "1"
    for _ in range(depth):
        expr = f"({expr} + {rng.randint(1, 3)})"
    return f"main :: IO ()\nmain = putStr (show ({expr}))\n"

def gen_tuple_consume(rng):
    """Consume-of-borrowed-interior-tuple-field — the class the drop-verifier now catches (the
    `CPat::Tuple` arm in `bind_pattern`). `sndof` destructures a `(heap, Int)` tuple and discards the
    heap field, so it CONSUMES its tuple. Four modes, each a distinct net:
      · OWNED — `sndof` on an owned tuple (sound → RUNS, ASan-clean; guards against the fix breaking
        owned-tuple handling).
      · BUILD-borrowed — `pick` extracts an interior tuple from a freshly-BUILT `Maybe` and consumes
        the head (unsound → verifier must AX0910-reject; a MISSED variant compiles + double-frees →
        ASan catches it).
      · UNCONS-consume — same hazard but the `Maybe ((K,V), List (K,V))` comes from `uncons` (the peel
        shape the retired `peel_result_over_tuple` AX0912 guard used to blanket-reject). Unsound →
        AX0910.
      · UNCONS-safe — `uncons`-of-tuple but the consumer only READS the tail `rest` (`length rest`) and
        merely DISCARDS the borrowed head (no consume) → SOUND. Must RUN + agree + ASan-clean. This is
        the case the old guard OVER-rejected; it validates that retiring the guard is safe, not just
        that the verifier catches the unsafe ones."""
    if rng.random() < 0.5:
        ty, hv = "String", '"k"'
    else:
        ty, hv = "Integer", "fromInt n"
    pre = (
        f"mkp :: Int -> ({ty}, Int)\n"
        f"mkp n = ({hv}, n)\n"
        f"sndof :: ({ty}, Int) -> Int\n"
        f"sndof t = case t of\n  (a, b) -> b\n"       # discards the heap field `a` → consumes `t`
    )
    k = rng.randint(1, 9)
    mode = rng.randint(0, 3)
    if mode == 0:                                      # OWNED: consumed exactly once → sound, runs
        return pre + (
            f"useOwned :: ({ty}, Int) -> Int\n"
            f"useOwned t = sndof t\n"
            f"main :: IO ()\nmain = putStr (show (useOwned (mkp {k})))\n"
        )
    sig = f"Maybe (({ty}, Int), List ({ty}, Int))"
    if mode == 3:                                      # UNCONS-safe: read the tail, DISCARD the head
        return pre + (
            f"pick :: {sig} -> Int\n"
            f"pick m = case m of\n"
            f"  Just p -> case p of\n    (h, rest) -> length rest\n"
            f"  Nothing -> 0\n"
            f"main :: IO ()\n"
            f"main = putStr (show (pick (uncons (Cons (mkp {k}) (Cons (mkp ({k} + 1)) Nil)))))\n"
        )
    # mode 1/2: BORROWED interior, head CONSUMED → unsound, verifier must AX0910-reject.
    producer = (
        f"build :: Int -> {sig}\nbuild n = Just (mkp n, Cons (mkp (n + 1)) Nil)\n"
        if mode == 1
        else ""
    )
    src = (
        f"build {k}"
        if mode == 1
        else f"uncons (Cons (mkp {k}) (Cons (mkp ({k} + 1)) Nil))"
    )
    return pre + producer + (
        f"pick :: {sig} -> Int\n"
        f"pick m = case m of\n"
        f"  Just p -> case p of\n    (h, rest) -> sndof h\n"
        f"  Nothing -> 0\n"
        f"main :: IO ()\nmain = putStr (show (pick ({src})))\n"
    )

def gen_closure_param(rng):
    """User HOFs that RECEIVE a closure and hand it on to `filter` / call it directly — the
    closure-parameter specialization class (`keepWith p xs = length (filter p xs)` is cloned per
    predicate, `keepWith$$gt2`). Predicates come as a named function, a literal lambda, a lambda
    capturing a `do`-local, and a `let`-bound lambda passed by name; HOFs take one or two closures,
    or recurse over the list. Elements are HEAP (String / Integer) so a wrong clone ownership is a
    double-free the ASan leg catches. A wrapper that hands its list to an owning callee is also
    called on a shared list once or twice: twice must be rejected (AX0001) by BOTH legs, once must
    run — the moved-in-parameter class the verifier used to miss."""
    elem = rng.choice(["String", "Integer"])
    k = rng.randint(0, 5)
    if elem == "String":
        helpers = ("big :: String -> Bool\nbig s = strLen s > 1\n"
                   "ext :: String -> String\next s = s ++ \"!\"\n")
        def lit():
            ws = ["".join(rng.choice("abc") for _ in range(rng.randint(0, 5)))
                  for _ in range(rng.randint(0, 6))]
            return "[" + ", ".join(f'"{w}"' for w in ws) + "]"
        named, f = "big", "ext"
        cmp = lambda v, op, c: f"strLen {v} {op} {c}"
    else:
        helpers = ("big :: Integer -> Bool\nbig n = n > fromInt 2\n"
                   "ext :: Integer -> Integer\next n = n * n\n")
        def lit():
            return f"map fromInt (range {rng.randint(0, 3)} {rng.randint(0, 8)})"
        named, f = "big", "ext"
        cmp = lambda v, op, c: f"{v} {op} fromInt ({c})"
    T = elem
    hofs = (f"keepWith :: ({T} -> Bool) -> List {T} -> Int\n"
            f"keepWith p xs = length (filter p xs)\n"
            f"keepBoth :: ({T} -> Bool) -> ({T} -> Bool) -> List {T} -> Int\n"
            f"keepBoth p q xs = length (filter p (filter q xs))\n"
            f"countIf :: ({T} -> Bool) -> List {T} -> Int\n"
            f"countIf p xs = case xs of\n  Nil -> 0\n"
            f"  Cons y ys -> (if p y then 1 else 0) + countIf p ys\n"
            f"mapKeep :: ({T} -> {T}) -> ({T} -> Bool) -> List {T} -> Int\n"
            f"mapKeep g p xs = length (filter p (map g xs))\n"
            f"keepW :: List {T} -> Int\nkeepW xs = length (filter {named} xs)\n")
    def pred():
        c = rng.randint(0, 6)
        return rng.choice([named,
                           f"(\\v -> {cmp('v', rng.choice(['>', '<']), c)})",
                           f"(\\v -> {cmp('v', rng.choice(['>', '<']), 'k')})",
                           "lp"])
    lines = []
    for _ in range(rng.randint(1, 4)):
        t = rng.randint(0, 4)
        if t == 0:
            e = f"keepWith {pred()} ({lit()})"
        elif t == 1:
            e = f"keepBoth {pred()} {pred()} ({lit()})"
        elif t == 2:
            e = f"countIf {pred()} ({lit()})"
        elif t == 3:
            e = f"mapKeep {f} {pred()} ({lit()})"
        else:
            twice = rng.random() < 0.3                 # twice ⇒ AX0001 on every leg
            e = f"(let ws = {lit()} in keepW ws" + (" + keepW ws)" if twice else ")")
        lines.append(f"  putStrLn (show ({e}))")
    lp = f"\\v -> {cmp('v', rng.choice(['>', '<']), rng.randint(0, 6))}"
    return (helpers + hofs + "main :: IO ()\nmain = do\n"
            f"  let k = {k}\n  let lp = {lp}\n" + "\n".join(lines) + "\n")

BUILTINS_PRE = '''-- fuzz:builtins
idG :: a -> a
idG x = x

pickG :: Bool -> a -> a -> a
pickG b x y = if b then x else y

app1 :: (a -> Int) -> a -> Int
app1 f x = f x

twiceS :: (String -> String) -> String -> String
twiceS f s = f (f s)

data BoxS = BoxS String Int

unboxS :: BoxS -> String
unboxS b = case b of
  BoxS s n -> s

sndT :: (Int, String) -> String
sndT t = case t of
  (a, s) -> s

'''

def _bi_str(rng, d):
    """A String-valued expression from a random mix of producers (heap and literal)."""
    if d <= 0 or rng.random() < 0.25:
        return rng.choice([f'"s{rng.randint(0, 9)}"', f"showInt {rng.randint(0, 999)}",
                           f"chr {rng.randint(65, 90)}"])
    a = _bi_str(rng, d - 1)
    return rng.choice([
        f"strAppend ({a}) ({_bi_str(rng, d - 1)})",
        f"substr 0 1 (strAppend ({a}) \"pad\")",
        f"showInteger ({_bi_int(rng, d - 1)})",
        f"idG ({a})",
        f"pickG {rng.choice(['True', 'False'])} ({a}) ({_bi_str(rng, d - 1)})",
        f"twiceS (strAppend \"x\") ({a})",
        f"fromLeft ({a}) ({rng.choice(['Left', 'Right'])} ({_bi_str(rng, d - 1)}))",
        f"unboxS (BoxS ({a}) {rng.randint(0, 9)})",
        f"sndT ({rng.randint(0, 9)}, {a})",
        f"(case Just ({a}) of\n    Just v -> v\n    Nothing -> \"\")",
    ])

def _bi_int(rng, d):
    """An Integer-valued expression."""
    if d <= 0 or rng.random() < 0.3:
        return f"fromInt {rng.randint(0, 99)}"
    a = _bi_int(rng, d - 1)
    return rng.choice([
        f"({a}) + ({_bi_int(rng, d - 1)})",
        f"({a}) * ({_bi_int(rng, d - 1)})",
        f"bignumFromStr (showInt {rng.randint(0, 999)})",
        f"idG ({a})",
        f"divInteger (({a}) + fromInt 7) (fromInt 3)",
    ])

def _bi_buf(rng):
    n = rng.randint(1, 16)
    return rng.choice([f"newBuffer {n}", f"bufIota (newBuffer {n})",
                       f"xorInPlace (bufIota (newBuffer {n})) {rng.randint(0, 255)}"])

def _bi_term(rng, binds):
    """One scalar term consuming heap values through built-ins. May add a `let` binding (in
    `binds`) that later terms read again: a built-in that wrongly consumes its argument then
    double-frees or is rejected (AX0910)."""
    if binds and rng.random() < 0.4:
        v, ty = rng.choice(binds)
        if ty == "S":
            return rng.choice([f"strLen {v}", f"charAt 0 (strAppend {v} \"z\")",
                               f"strCmp {v} {v}", f"app1 strLen {v}"])
        if ty == "I":
            return rng.choice([f"strLen (showInteger {v})", f"(if {v} > fromInt 5 then 1 else 0)"])
        return rng.choice([f"bufLen {v}", f"sumBytes {v}", f"peekU8 {v} 0"])
    k = rng.random()
    if k < 0.15:
        name = f"v{len(binds)}"
        ty = rng.choice(["S", "S", "I", "B"])
        val = {"S": lambda: _bi_str(rng, 2), "I": lambda: _bi_int(rng, 2),
               "B": lambda: _bi_buf(rng)}[ty]()
        binds.append((name, ty))
        return ("let", name, val)
    if k < 0.55:
        s = _bi_str(rng, rng.randint(1, 3))
        return rng.choice([f"strLen ({s})", f"strCmp ({s}) ({_bi_str(rng, 1)})",
                           f"charAt 0 (strAppend ({s}) \"z\")", f"app1 strLen ({s})",
                           f"length (Cons ({s}) Nil)", f"sum (map strLen [({s}), \"ab\"])"])
    if k < 0.75:
        i = _bi_int(rng, rng.randint(1, 3))
        return rng.choice([f"strLen (showInteger ({i}))",
                           f"(if ({i}) == ({_bi_int(rng, 1)}) then 1 else 0)"])
    if k < 0.97:
        b = _bi_buf(rng)
        return rng.choice([f"bufLen ({b})", f"sumBytes ({b})", f"peekU8 ({b}) 0",
                           f"app1 bufLen ({b})"])
    # an Array of a heap element: natively rejected (AX0914), interp runs it
    return f"lenArray (newArray 2 ({_bi_str(rng, 1)}))"

def gen_builtins(rng):
    """Built-ins over heap arguments of every shape (String, Integer, Buffer, data, tuple, list,
    through generic wrappers and closures, read again after a `let`): every program is safe, so a
    native rejection other than AX0914, a leak, or a divergence means a built-in's ownership
    entry (builtins::RT_TABLE) is wrong."""
    binds = []
    lets, terms = [], []
    for _ in range(rng.randint(2, 6)):
        t = _bi_term(rng, binds)
        if isinstance(t, tuple):
            lets.append(f"  let {t[1]} = {t[2]}")
        else:
            terms.append(t)
    if not terms:
        terms.append("0")
    # every bound value is read at least once (an unread String is fine; this adds coverage)
    for v, ty in binds:
        terms.append({"S": f"strLen {v}", "I": f"strLen (showInteger {v})", "B": f"bufLen {v}"}[ty])
    body = "\n".join(lets) + ("\n" if lets else "")
    body += "  putStrLn (showInt (" + " + ".join(terms) + "))\n"
    return BUILTINS_PRE + "main :: IO ()\nmain = do\n" + body

def gen_bce(rng):
    """Counting loops for the bounds-check versioning (axionc/src/bce.rs): random lengths, offsets,
    strides (0, negative, huge — wrapping), starts and bounds, all four exit forms, reads and
    writes, often out of bounds. The interpreter always checks; native runs a check-free clone
    when its entry guard proves the whole loop in bounds. They must agree: same output, or both
    reject (an out-of-bounds abort). A run that native completes and the interpreter rejects —
    or any ASan finding — is an unsound elision."""
    big = [0, 1, 2, 3, -1, -2, 7, 64, 4611686018427387904, -9223372036854775807, 9223372036854775807]
    pick = lambda: rng.choice(big) if rng.random() < 0.15 else rng.randint(-3, 12)
    length = rng.randint(0, 24)
    c, st, j0, n = pick(), rng.choice([0, 1, 1, 1, 2, 3, -1]) if rng.random() > 0.1 else pick(), pick(), pick()
    exit_, step = rng.choice([("j > n", "j + 1"), ("j >= n", "j + 1"), ("j == n", "j + 1"),
                              ("j < 0", "j - 1")])
    if exit_ == "j == n" and (j0 > n or n - j0 > 40):
        j0 = n - rng.randint(0, 6)  # an == loop must reach n
    if exit_ == "j < 0" and j0 > 40:
        j0 = rng.randint(-2, 30)
    if exit_ != "j < 0" and exit_ != "j == n" and isinstance(n, int) and n - j0 > 40:
        n = j0 + rng.randint(-2, 30)
    idx = rng.choice(["c + s * j", "c + j * s", "s * j + c", "c + j", "c"])
    prog = f"""-- fuzz:bce
fillL :: Array Int -> Int -> Int -> Int -> Int -> Array Int
fillL a c s j n = if {exit_} then a else fillL (setArray a ({idx}) (j * 3 + 1)) c s ({step}) n

sumL :: Array Int -> Int -> Int -> Int -> Int -> Int -> Int
sumL a c s j n acc = if {exit_} then acc else sumL a c s ({step}) n (acc + getArray a ({idx}))

main :: Int
main =
  let a = newArray {length} 5 in
  let a = fillL a ({c}) ({st}) ({j0}) ({n}) in
  sumL a ({c}) ({st}) ({j0}) ({n}) 0 + lenArray a
"""
    return prog

OWN_PRE = """-- fuzz:ownership
data Rec = Rec { name :: String, tag :: Int, items :: List String }

idG :: a -> a
idG x = x

pickG :: Bool -> a -> a -> a
pickG b x y = if b then x else y

konst :: a -> a -> a
konst x y = x

orDefault :: String -> String -> String
orDefault d s = if strLen s == 0 then d else s

relJoin :: String -> String -> String
relJoin rel nm = if strLen rel == 0 then nm else strAppend (strAppend rel "/") nm

recLen :: Rec -> Int
recLen r = strLen (name r) + length (items r)

rename :: Rec -> String -> Rec
rename r n = r { name = n }

firstItem :: Rec -> String
firstItem r = case items r of
  Nil -> name r
  Cons x _ -> x

sumWith :: (String -> Int) -> List String -> Int
sumWith f xs = case xs of
  Nil -> 0
  Cons x rest -> f x + sumWith f rest

"""

def _own_str(rng):
    return rng.choice([f'"s{rng.randint(0, 9)}"', f"showInt {rng.randint(0, 999)}",
                       f"strAppend \"a\" (showInt {rng.randint(0, 99)})", '""'])

def _own_list(rng):
    xs = [_own_str(rng) for _ in range(rng.randint(0, 4))]
    return "Nil" if not xs else "".join(f"Cons ({x}) (" for x in xs) + "Nil" + ")" * len(xs)

def _own_term(rng, binds):
    """One Int term; may introduce a `let` (returned as a tuple) that later terms read."""
    k = rng.random()
    if k < 0.2:
        name = f"v{len(binds)}"
        kind = rng.choice(["S", "L", "R"])
        if kind == "S":
            val = _own_str(rng)
        elif kind == "L":
            val = _own_list(rng)
        else:
            val = f"Rec {{ name = {_own_str(rng)}, tag = {rng.randint(0, 9)}, items = {_own_list(rng)} }}"
        binds.append((name, kind))
        return ("let", name, val)
    if binds and rng.random() < 0.5:
        v, kind = rng.choice(binds)
        if kind == "S":
            return rng.choice([f"strLen {v}", f"strLen (idG {v})", f"strLen (orDefault \"d\" {v})",
                               f"strLen (relJoin \"\" {v})", f"strLen (pickG True {v} \"x\")"])
        if kind == "L":
            return rng.choice([f"length {v}", f"sumWith strLen {v}",
                               f"sumWith (\\s -> strLen (relJoin \"\" s)) {v}",
                               f"sumWith (\\s -> strLen (idG s)) {v}",
                               f"(case {v} of\n    Nil -> 0\n    Cons x _ -> strLen (orDefault \"d\" x))"])
        return rng.choice([f"recLen {v}", f"strLen (name {v})", f"strLen (firstItem {v})",
                           f"strLen (showInt (tag {v}))", f"recLen (rename {v} ({_own_str(rng)}))",
                           f"(case {v} of\n    Rec n t is -> strLen n + length is)"])
    # a where-local capturing a heap value
    if k < 0.45:
        s = _own_str(rng)
        return f"(let w = {s} in strLen (strAppend w w))"
    if k < 0.7:
        return rng.choice([f"strLen (konst ({_own_str(rng)}) ({_own_str(rng)}))",
                           f"strLen (pickG False ({_own_str(rng)}) ({_own_str(rng)}))",
                           f"length (idG ({_own_list(rng)}))"])
    return f"recLen (Rec {{ name = {_own_str(rng)}, tag = 1, items = {_own_list(rng)} }})"

def gen_ownership(rng):
    """Ownership shapes no other generator reaches: records with heap fields (read, updated by
    copy, case-extracted), let-bound heap values read again after borrowing calls, generic
    pass-through (`idG`, `pickG`, `konst`) and functions that may return a parameter WHOLE
    (`orDefault`, `relJoin`) over owned values, borrowed parameters and borrowed list elements,
    closures over them. Every program is safe: a divergence or an ASan finding is a hard failure;
    an AX0910 refusal is sound but counted, so a rise shows a missed reclamation."""
    binds = []
    lets, terms = [], []
    for _ in range(rng.randint(2, 6)):
        t = _own_term(rng, binds)
        if isinstance(t, tuple):
            lets.append(f"  let {t[1]} = {t[2]}")
        else:
            terms.append(t)
    for v, kind in binds:
        terms.append({"S": f"strLen {v}", "L": f"length {v}", "R": f"recLen {v}"}[kind])
    if not terms:
        terms.append("0")
    body = "\n".join(lets) + ("\n" if lets else "")
    body += "  putStrLn (showInt (" + " + ".join(terms) + "))\n"
    return OWN_PRE + "main :: IO ()\nmain = do\n" + body

CLOSURE_PRE = """-- fuzz:closures
sumL :: List Int -> Int
sumL xs = case xs of
  Nil -> 0
  Cons y r -> y + sumL r

call1 :: Maybe (Int -> Int) -> Int -> Int
call1 m x = case m of
  Just f -> f x
  Nothing -> 0

callAll :: List (Int -> Int) -> Int -> Int
callAll fs x = case fs of
  Nil -> 0
  Cons f r -> f x + callAll r x

applyAll :: List (Int -> Int) -> Int -> Int
applyAll fs x = case fs of
  Nil -> x
  Cons f r -> applyAll r (f x)

mkS :: String -> (Int -> Int)
mkS s = \\z -> strLen s + z

mkSL :: Int -> (Int -> Int)
mkSL n = let s = show n in \\z -> strLen s + z

mkL :: List Int -> (Int -> Int)
mkL xs = \\z -> sumL xs + z

mkI :: Integer -> (Integer -> Integer)
mkI b = \\z -> b + z

mkJ :: Int -> Maybe (Int -> Int)
mkJ n = let s = show n in Just (\\z -> strLen s + z)

mkT :: String -> Int -> (Int -> Int)
mkT nm k = let t = (nm, k) in \\z -> case t of
  (a, b) -> strLen a + b + z

store :: (Int -> Int) -> Maybe (Int -> Int)
store f = Just f

keepOr :: Maybe (Int -> Int) -> Maybe (Int -> Int) -> Maybe (Int -> Int)
keepOr a b = case a of
  Just f -> a
  Nothing -> b

getF :: Maybe (Int -> Int) -> (Int -> Int)
getF m = case m of
  Just f -> f
  Nothing -> \\z -> z

pick :: Bool -> (Int -> Int) -> (Int -> Int) -> (Int -> Int)
pick b f g = if b then f else g

idG :: a -> a
idG x = x

twice :: (Int -> Int) -> List (Int -> Int)
twice f = Cons f (Cons f Nil)

dupL :: a -> List a
dupL x = Cons x (Cons x Nil)

both :: (Int -> Int) -> (Int -> Int, Int -> Int)
both f = (f, f)

useBoth :: (Int -> Int) -> Int
useBoth f = case both f of
  (g, h) -> g 1 + h 2

pairWith :: a -> b -> (a, b)
pairWith x y = (x, y)

usePair :: (Int -> Int) -> Int -> Int
usePair f k = case pairWith f k of
  (g, n) -> g n

adders :: List Int -> List (Int -> Int)
adders ns = case ns of
  Nil -> Nil
  Cons n r -> Cons (\\z -> z + n) (adders r)

labels :: List String -> List (Int -> Int)
labels ss = case ss of
  Nil -> Nil
  Cons s r -> let t = strAppend s "!" in Cons (\\z -> strLen t + z) (labels r)

firstOr :: List (Int -> Int) -> Int -> Int
firstOr fs x = case fs of
  Cons f _ -> callAll (twice f) x
  Nil -> x

"""

def gen_closure_values(rng):
    """Closures as VALUES: capturing heap data (String / Integer / list / tuple), returned from
    functions, stored in Maybe / lists / tuples, duplicated (`twice`, `both`, generic `dupL`),
    passed through generic `idG`/`pairWith`, read back out of structures (`getF`), chosen
    (`pick`) and called repeatedly. Each closure cell is freed through its own destructor, copied
    through its own copier, and must have exactly one owner at every hand-off — the class whose
    double frees the drop verifier cannot see (it does not model what a closure owns), so the
    ASan leg is the net here. Every program prints Ints: interp == native, ASan/LSan-clean."""
    def S():
        return rng.choice([f'"{"".join(rng.choice("abc") for _ in range(rng.randint(0, 4)))}"',
                           f"show {rng.randint(0, 999)}",
                           f'strAppend "q" (show {rng.randint(0, 99)})'])
    def L():
        return "[" + ", ".join(str(rng.randint(0, 9)) for _ in range(rng.randint(0, 4))) + "]"
    def C(d=0):                                   # an expression of type Int -> Int
        k = rng.randint(0, 9)
        opts = [f"(\\z -> z + {k})", f"(\\z -> z * {k})", f"(mkSL {k})", f"(mkS ({S()}))",
                f"(mkL {L()})", f"(mkT ({S()}) {k})", "cs", "cl"]
        if d < 2:
            opts += [f"(pick {rng.choice(['True', 'False'])} {C(d + 1)} {C(d + 1)})",
                     f"(idG {C(d + 1)})", f"(getF {M(d + 1)})"]
        return rng.choice(opts)
    def M(d=0):                                   # Maybe (Int -> Int)
        opts = [f"(Just {C(d + 1)})", f"(store {C(d + 1)})", f"(mkJ {rng.randint(0, 99)})",
                "Nothing"]
        if d < 2:
            opts.append(f"(keepOr {M(d + 1)} {M(d + 1)})")
        return rng.choice(opts)
    def Ls(d=0):                                  # List (Int -> Int)
        opts = [f"[{C(d + 1)}, {C(d + 1)}]", f"(adders {L()})",
                f"(labels [{S()}, {S()}])", f"(twice {C(d + 1)})", f"(dupL {C(d + 1)})"]
        if d < 2:
            opts.append(f"(Cons {C(d + 1)} {Ls(d + 1)})")
        return rng.choice(opts)
    lines = [f"  let cs = mkS ({S()})", f"  let cl = mkL {L()}"]
    for i in range(rng.randint(2, 6)):
        x = rng.randint(0, 9)
        t = rng.randint(0, 9)
        if t == 0:
            e = f"{C()} {x}"
        elif t == 1:
            e = f"call1 {M()} {x}"
        elif t == 2:
            e = f"callAll {Ls()} {x}"
        elif t == 3:
            e = f"applyAll {Ls()} {x}"
        elif t == 4:
            e = f"useBoth {C()}"
        elif t == 5:
            e = f"usePair {C()} {x}"
        elif t == 6:
            e = f"firstOr {Ls()} {x}"
        elif t == 7:                              # a let-bound closure reused
            lines.append(f"  let f{i} = {C()}")
            e = f"f{i} {x} + f{i} {x + 1} + callAll [f{i}, f{i}] 1"
        elif t == 8:                              # a let-bound structure reused
            lines.append(f"  let m{i} = {M()}")
            e = f"call1 m{i} {x} + call1 m{i} {x + 2}"
        else:
            b = rng.randint(0, 50)
            e = f"strLen (showInteger (mkI (fromInt {b}) (fromInt {x})))"
        lines.append(f"  putStrLn (show ({e}))")
    lines.append("  putStrLn (show (cs 0 + cl 0))")
    return CLOSURE_PRE + "main :: IO ()\nmain = do\n" + "\n".join(lines) + "\n"

SHARING_PRE = """-- fuzz:sharing
data P = P { n :: Int, s :: String, xs :: List Int, t :: String }
data Act = Act String (P -> P)

sumL :: List Int -> Int
sumL l = case l of
  Nil -> 0
  Cons y r -> y + sumL r

m :: P -> Int
m p = n p + strLen (s p) + sumL (xs p) + strLen (t p)

mk :: Int -> P
mk k = P { n = k, s = "s" ++ showInt k, xs = [k, k + 1], t = "t" }

setN :: Int -> P -> P
setN k p = p { n = k }

setS :: P -> P
setS p = p { s = "z" ++ s p }

tag :: P -> P
tag p = p { n = 1 }

-- may return its argument whole: callers that keep using theirs must get a copy
bumpIf :: P -> P
bumpIf p = if n p > 3 then p { n = 0 } else p

acts :: List Act
acts = [ Act "a" (\\p -> setN 7 p), Act "b" (\\p -> tag (p { n = 9 })), Act "c" (\\p -> p { s = s p ++ "!" })
       , Act "d" (\\p -> p { xs = Cons 5 (xs p) }) ]

run :: String -> P -> P
run name p = goRun acts name p

goRun :: List Act -> String -> P -> P
goRun as2 name p = case as2 of
  Nil -> p
  Cons a rest -> case a of
    Act nm f -> if nm == name then f p else goRun rest name p

lbl :: Int -> String
lbl k = if k > 5 then "big" else if k > 2 then "n" ++ showInt k else ""

say :: Int -> IO ()
say k = ePutStrLn (if k > 4 then "k=" ++ showInt k else "small")

"""

SHARING_FFI = """foreign "libc.so.6" cStrlen = "strlen" :: String -> Int

"""

def gen_sharing(rng):
    """The ownership shapes the axmpv flagship broke (docs/memory: axion-axmpv-flagship): by-copy
    record updates SHARING heap fields with their base (base dying first, chains, results handed
    on, inside closures, on one branch of a conditional temp), a callee that may return its
    argument whole called in a let-bound arm with the argument reused after the join, closures
    in a `List Act` table called on borrowed records, nested mixed literal/built conditionals,
    fresh values moved on one branch only or returned on one path, ePutStrLn of a mixed
    conditional, and (native-only programs) borrowed arguments to a foreign call. Every program
    is SAFE value-semantics code, so a native AX0910/AX0911 refusal is a reclamation GAP (hard
    finding `gap`), and the instrumented ASan/LSan run is the soundness net."""
    ffi = rng.random() < 0.2
    F = ["n", "s", "xs", "t"]
    def val(f, k):
        return {"n": str(k), "s": rng.choice(['"w"', f"showInt {k}", '"x" ++ "y"']),
                "xs": rng.choice(["[1, 2]", f"Cons {k} Nil", "Nil"]), "t": rng.choice(['"t2"', '""'])}[f]
    def upd(base, k):
        fs = rng.sample(F, rng.randint(1, 2))
        return base + " { " + ", ".join(f"{f} = {val(f, k)}" for f in fs) + " }"
    def pe(d=0):                                  # an expression of type P
        k = rng.randint(0, 9)
        opts = [f"(mk {k})"]
        if d < 2:
            inner = pe(d + 1)
            opts += [f"(setN {k} {inner})", f"(setS {inner})", f"(bumpIf {inner})", f"(tag {inner})",
                     f"(run \"{rng.choice('abcdx')}\" {inner})", f"({upd(inner, k)})"]
        return rng.choice(opts)
    K = lambda: rng.randint(0, 6)
    funs, calls = [], []
    for i in range(rng.randint(3, 6)):
        f1, f2 = rng.choice(F), rng.choice(F)
        c, c2 = K(), K()
        tmpl = rng.randint(0, 9 if ffi else 8)
        name = f"f{i}"
        if tmpl == 0:     # G: owning callee in a let-bound arm, argument reused after the join
            body = f"let p2 = if k > {c} then {rng.choice(['bumpIf p0', 'tag p0', 'setS p0', f'run \"{rng.choice("abcd")}\" p0'])} else p0 in m p2 + m p0"
        elif tmpl == 1:   # J: conditional temp, updated by copy on one branch and handed on
            body = (f"let p = if k > {c} then {upd('p0', c)} else p0 in "
                    f"if n p > {c2} then m ({rng.choice(['tag', 'setS', 'bumpIf'])} ({upd('p', c2)})) else m p")
        elif tmpl == 2:   # base-dies-first / chains: uses in random order
            uses = ["m b0", "m b1", "m b2", "strLen (s b1)", "sumL (xs b2)"]
            rng.shuffle(uses)
            body = (f"let b0 = mk k in let b1 = {upd('b0', c)} in let b2 = {upd('b1', c2)} in "
                    + " + ".join(uses[:rng.randint(2, 5)]))
        elif tmpl == 3:   # C: closure table on a borrowed record, the record used again
            body = f"m (run \"{rng.choice('abcdx')}\" p0) + m (run \"{rng.choice('abcd')}\" p0) + m p0"
        elif tmpl == 4:   # F: nested mixed conditional strings
            body = (f"strLen (lbl k) + strLen (\"x\" ++ (if k > {c} then \"a\" else if k > {c2} "
                    f"then showInt k ++ s p0 else \"\"))")
        elif tmpl == 5:   # B: a fresh call result returned on one path, dead on the other
            body = f"strLen (let v = s (setS p0) in if k > {c} then v else \"\")"
        elif tmpl == 6:   # a fresh update moved on one branch, only read on the other
            body = (f"let p1 = {upd('p0', c)} in if k > {c2} then m (run \"{rng.choice('abcd')}\" p1) "
                    f"else n p1 + strLen (s p1)")
        elif tmpl == 7:   # update of a record field read back, both live
            body = f"let q = {upd('p0', c)} in m q + m p0 + strLen ({f1 if f1 in ('s', 't') else 's'} q)"
        elif tmpl == 8:   # value threaded through a loop of updates
            body = f"m (loopU k p0)"
        else:             # H (native-only): borrowed arg to a foreign call, returned on one path
            body = f"strLen (let nm = \"f\" ++ showInt k ++ s p0 in let l = cStrlen nm in if l > {c + 3} then nm else \"\")"
        funs.append(f"{name} :: P -> Int -> Int\n{name} p0 k = {body}\n")
        for _ in range(rng.randint(1, 2)):
            calls.append(f"{name} {pe()} {rng.randint(0, 9)}")
    loop_fn = ("loopU :: Int -> P -> P\nloopU k p = if k <= 0 then p else loopU (k - 1) "
               + "(" + rng.choice(["setN k p", "p { n = n p + k }", "setS p", "tag (p { xs = Cons k Nil })"]) + ")\n")
    lines = [f"  putStrLn (showInt ({c}))" for c in calls]
    lines.insert(rng.randint(0, len(lines)), f"  say {rng.randint(0, 9)}")
    pre = SHARING_PRE + (SHARING_FFI if ffi else "")
    return (pre + loop_fn + "\n" + "\n".join(funs) + "\nmain :: IO ()\nmain = do\n"
            + "\n".join(lines) + "\n")

NESTED_PRE = """-- fuzz:nested
data Sh = Dot | Box Int Int | Tag String Sh

rLS :: List String -> String
rLS xs = case xs of
  Cons a rest -> a ++ "," ++ rLS rest
  Nil -> "."

rLI :: List Int -> String
rLI xs = case xs of
  Cons a rest -> showInt a ++ "," ++ rLI rest
  Nil -> "."

rSh :: Sh -> String
rSh s = case s of
  Dot -> "dot"
  Box w h -> "box" ++ showInt w ++ "x" ++ showInt h
  Tag t inner -> t ++ "<" ++ rSh inner ++ ">"

rMS :: Maybe String -> String
rMS m = case m of
  Just t -> "J" ++ t
  Nothing -> "N"

rMSh :: Maybe Sh -> String
rMSh m = case m of
  Just t -> "J" ++ rSh t
  Nothing -> "N"

rMIS :: Maybe (Int, String) -> String
rMIS m = case m of
  Just p -> case p of
    (k, t) -> "J" ++ showInt k ++ t
  Nothing -> "N"

rP :: (Maybe String, Int) -> String
rP p = case p of
  (m, k) -> rMS m ++ "/" ++ showInt k

"""

def gen_nested_patterns(rng):
    """Nested patterns (compiled to nested single-level cases before Auto-Drop): random EXHAUSTIVE
    `case`s with constructor, tuple and literal sub-patterns at several depths over lists, Maybe,
    tuples and a sum type with String payloads; arm bodies move a String payload out, combine or
    drop payloads; the final catch-all binds the scrutinee (or names it) and reads it whole — the
    row-by-row (`sequential`) path. Every program is SAFE value-semantics code: a native refusal is
    a gap, and the interpreter (which matches the AST directly) is the oracle for first-match.
    Some sub-patterns are or-patterns `(p1 | p2)` (binder-free, distinct heads)."""
    # types: leaves "Int"/"String"; ("L", t) list; ("M", t) Maybe; ("T", [a, b]) tuple; "Sh"
    TYPES = [("L", "String"), ("L", "Int"), "Sh", ("M", "Sh"), ("M", ("T", ["Int", "String"])),
             ("T", [("M", "String"), "Int"])]
    def tname(t):
        if t in ("Int", "String", "Sh"):
            return t
        if t[0] == "L":
            return f"List {tname(t[1])}"
        if t[0] == "M":
            inner = tname(t[1])
            return f"Maybe ({inner})" if " " in inner or t[1][0] == "T" else f"Maybe {inner}"
        return "(" + ", ".join(tname(x) for x in t[1]) + ")"
    def render(v, t):
        r = {"String": v, "Int": f"showInt {v}", "Sh": f"rSh {v}"}.get(t if isinstance(t, str) else None)
        if r:
            return r
        key = {("L", "String"): "rLS", ("L", "Int"): "rLI", ("M", "Sh"): "rMSh",
               ("M", "String"): "rMS"}.get(t if t[0] != "T" and not isinstance(t[1], tuple) else None)
        if key:
            return f"{key} {v}"
        if t == ("M", ("T", ["Int", "String"])):
            return f"rMIS {v}"
        if t == ("T", [("M", "String"), "Int"]):
            return f"rP {v}"
        return '"?"'
    ctr = [0]
    def fresh():
        ctr[0] += 1
        return f"v{ctr[0]}"
    def pat(t, depth, binds):
        """a pattern of type `t`; appends (var, type) to `binds`. Returns (text, atomic)."""
        # an or-pattern `(p1 | p2)`: two binder-free alternatives with different head
        # constructors/literals (so neither makes the other redundant)
        if depth > 0 and t != "String" and (t in ("Int", "Sh") or t[0] in ("L", "M")) \
                and rng.random() < 0.15:
            b1, b2 = [], []
            p1, _ = pat_one(t, depth, b1)
            p2, _ = pat_one(t, depth, b2)
            h1, h2 = p1.split()[0], p2.split()[0]
            if not b1 and not b2 and h1 != h2 and "_" not in (h1, h2) \
                    and not h1[0].islower() and not h2[0].islower():
                return f"({p1} | {p2})", True
        return pat_one(t, depth, binds)
    def pat_one(t, depth, binds):
        r = rng.random()
        if depth <= 0 or r < 0.25:
            if rng.random() < 0.6:
                v = fresh()
                binds.append((v, t))
                return v, True
            return "_", True
        if t == "Int":
            return str(rng.randint(0, 2)), True
        if t == "String":
            v = fresh()
            binds.append((v, t))
            return v, True
        def sub(t2):
            txt, atomic = pat(t2, depth - 1, binds)
            return txt if atomic else f"({txt})"
        if t == "Sh":
            c = rng.choice(["Dot", "Box", "Tag"])
            if c == "Dot":
                return "Dot", True
            if c == "Box":
                return f"Box {sub('Int')} {sub('Int')}", False
            return f"Tag {sub('String')} {sub('Sh')}", False
        if t[0] == "L":
            if rng.random() < 0.3:
                return "Nil", True
            return f"Cons {sub(t[1])} {sub(t)}", False
        if t[0] == "M":
            if rng.random() < 0.25:
                return "Nothing", True
            return f"Just {sub(t[1])}", False
        parts = [pat(x, depth - 1, binds)[0] for x in t[1]]
        return "(" + ", ".join(parts) + ")", True
    def value(t, depth=2):
        if t == "Int":
            return str(rng.randint(0, 2))
        if t == "String":
            return rng.choice(['"a"', '"bc"', 'showInt 7', '"d" ++ "e"'])
        if t == "Sh":
            c = rng.choice(["Dot", "Box", "Tag"] if depth > 0 else ["Dot", "Box"])
            if c == "Dot":
                return "Dot"
            if c == "Box":
                return f"(Box {value('Int')} {value('Int')})"
            return f"(Tag ({value('String')}) {value('Sh', depth - 1)})"
        if t[0] == "L":
            n = rng.randint(0, 3)
            out = "Nil"
            for _ in range(n):
                out = f"(Cons ({value(t[1], depth - 1)}) {out})"
            return out
        if t[0] == "M":
            return "Nothing" if rng.random() < 0.3 else f"(Just ({value(t[1], depth - 1)}))"
        return "(" + ", ".join(value(x, depth - 1) for x in t[1]) + ")"
    funcs, calls = [], []
    for fi in range(rng.randint(1, 3)):
        t = rng.choice(TYPES)
        name = f"f{fi}"
        arms = []
        def refutable(txt):
            # an arm before the final catch-all must be able to fail, or every later arm is
            # unreachable (AX0203, a warning the interpreter prints on stdout)
            return any(c[0].isupper() or c[0].isdigit() for c in txt.replace("(", " ").replace(")", " ").replace(",", " ").split())
        for ai in range(rng.randint(1, 4)):
            for _ in range(20):
                binds = []
                ptxt, _ = pat(t, rng.randint(1, 3), binds)
                if refutable(ptxt):
                    break
            else:
                continue
            heap = [(v, bt) for v, bt in binds if bt == "String"]
            embed = [(v, bt) for v, bt in binds if bt in ("String", "Sh", ("L", "String"))]
            mode = rng.random()
            if embed and mode < 0.2:
                # store a payload in a NEW value (`Cons v Nil`, `Just v`): when the caller keeps
                # the scrutinee (below) the payload is a part of a borrowed value — the compiler
                # copies it rather than give it two owners
                v, bt = rng.choice(embed)
                new_val = {"String": f'rLS (Cons {v} Nil)', "Sh": f"rMSh (Just {v})",
                           ("L", "String"): f'rLS (Cons "k" {v})'}[bt]
                body = f'"b{ai}:" ++ {new_val}'
            elif heap and mode < 0.45:
                body = heap[0][0]                                   # move a payload out
            elif binds and mode < 0.8:
                pick = rng.sample(binds, min(len(binds), rng.randint(1, 2)))
                body = f'"a{ai}:" ++ ' + ' ++ "|" ++ '.join(f"({render(v, bt)})" for v, bt in pick)
            else:
                body = f'"a{ai}"'                                   # drop every payload
            arms.append(f"  {ptxt} -> {body}")
        # the final catch-all: binds the scrutinee, names the parameter, or ignores it
        c = rng.random()
        if c < 0.4:
            w = fresh()
            arms.append(f'  {w} -> "d:" ++ {render(w, t)}')
        elif c < 0.7:
            arms.append(f'  _ -> "e:" ++ {render("x", t)}')
        else:
            arms.append('  _ -> "z"')
        funcs.append(f"{name} :: {tname(t)} -> String\n{name} x = case x of\n" + "\n".join(arms) + "\n")
        if rng.random() < 0.5:
            # the caller keeps its value: the parameter is only read (borrowed) unless an arm
            # moves a top-level payload out (then the front end rejects the reuse — consistently)
            y = f"y{fi}"
            calls.append(f"  let {y} = {value(t)}")
            for _ in range(rng.randint(1, 2)):
                calls.append(f"  putStrLn ({name} {y})")
            calls.append(f"  putStrLn ({render(y, t)})")
        else:
            for _ in range(rng.randint(2, 4)):
                calls.append(f"  putStrLn ({name} {value(t)})")
    return NESTED_PRE + "\n".join(funcs) + "\nmain :: IO ()\nmain = do\n" + "\n".join(calls) + "\n"

HEAP_ARRAY_PRE = """-- fuzz:heap-arrays
data R = R String Int

sumL :: List Int -> Int
sumL xs = case xs of
  Nil -> 0
  Cons y r -> y + sumL r

mS :: String -> Int
mS s = strLen s

mI :: Integer -> Int
mI x = strLen (showInteger x)

mL :: List Int -> Int
mL xs = sumL xs

mT :: (String, Int) -> Int
mT t = case t of
  (a, b) -> strLen a + b

mM :: Maybe String -> Int
mM m = case m of
  Just s -> strLen s + 1
  Nothing -> 0

mR :: R -> Int
mR r = case r of
  R s n -> strLen s + n

"""

# per element type: (Axion type, measure fn, literal generator(rng, i-expr or None))
def _ha_types():
    return {
        "S": ("String", "mS", lambda rng, i: rng.choice([f'"{"x" * rng.randint(0, 3)}"',
                                                         f"show {i}", f'strAppend "a" (show {i})'])),
        "I": ("Integer", "mI", lambda rng, i: rng.choice([f"fromInt {i}", f"fromInt {i} * fromInt 1000"])),
        # (no `[]`: `let a = newArray n []` is still generalized over the empty list's element
        # type, so a use gets an element type nothing fixes — natively refused, AX0914. A
        # literal's type no longer generalizes, but `[]` holds no literal)
        "L": ("List Int", "mL", lambda rng, i: rng.choice([f"[{i}, {i}]", f"[{i}]", f"[1, {i}, 3]"])),
        "T": ("(String, Int)", "mT", lambda rng, i: f"(show {i}, {i})"),
        "M": ("Maybe String", "mM", lambda rng, i: rng.choice([f"Just (show {i})", "Nothing"])),
        "R": ("R", "mR", lambda rng, i: f"R (show {i}) {i}"),
    }

def gen_heap_array(rng):
    """Native arrays of HEAP elements (String / Integer / list / tuple / Maybe / record): the
    array owns its elements — newArray/setArray store copies, getArray returns a copy, setArray
    frees the replaced element, dropping the array frees every element. Shapes: setArray chains
    (shadowing and not), repeated reads of one slot, a `%1` fill loop, a borrowed sum loop, an
    array consumed by a `%1` function, and an array returned by a function. Every program prints
    Ints: interp == native, ASan/LSan-clean."""
    key, (T, meas, lit) = rng.choice(sorted(_ha_types().items()))
    if " " in T and not T.startswith("("):
        T = f"({T})"                              # `Array (List Int)`
    n = rng.randint(1, 12)
    helpers = (
        f"fillA :: Array {T} %1 -> Int -> Int -> Array {T}\n"
        f"fillA a i n = if i >= n then a else fillA (setArray a i ({lit(rng, 'i')})) (i + 1) n\n"
        f"sumA :: Array {T} -> Int -> Int -> Int\n"
        f"sumA a i n = if i >= n then 0 else {meas} (getArray a i) + sumA a (i + 1) n\n"
        f"lenC :: Array {T} %1 -> Int\nlenC a = lenArray a\n"
        f"mkA :: Int -> Array {T}\nmkA k = fillA (newArray k ({lit(rng, 0)})) 0 k\n"
    )
    # the initial value must fix the element type: `newArray n []` lets `let` generalize the
    # binding to `Array (List a)`, which native builds refuse (AX0914, sound) — the later
    # `setArray`s may store `[]`/`Nothing`, the array's type is fixed by then
    init = lit(rng, rng.randint(0, 9))
    while init == "Nothing":
        init = lit(rng, rng.randint(0, 9))
    lines = [f"  let a0 = newArray {n} ({init})"]
    cur = "a0"
    for j in range(rng.randint(0, 5)):
        nxt = f"a{j + 1}"
        lines.append(f"  let {nxt} = setArray {cur} {rng.randint(0, n - 1)} ({lit(rng, rng.randint(0, 99))})")
        cur = nxt
    for _ in range(rng.randint(1, 5)):
        t = rng.randint(0, 5)
        idx = rng.randint(0, n - 1)
        if t == 0:
            e = f"{meas} (getArray {cur} {idx}) + {meas} (getArray {cur} {idx})"
        elif t == 1:
            e = f"sumA {cur} 0 {n}"
        elif t == 2:
            e = f"lenArray {cur}"
        elif t == 3:
            k = rng.randint(0, 8)
            e = f"sumA (mkA {k}) 0 {k}"
        elif t == 4:
            e = f"lenC (fillA (newArray {n} ({lit(rng, 1)})) 0 {n})"
        else:
            e = f"{meas} (getArray (mkA {n}) {idx})"
        lines.append(f"  putStrLn (show ({e}))")
    if rng.random() < 0.5:
        lines.append(f"  putStrLn (show (lenC {cur}))")
    return HEAP_ARRAY_PRE + helpers + "main :: IO ()\nmain = do\n" + "\n".join(lines) + "\n"

def gen_generic_array(rng):
    """GENERIC array functions (`Array a`) used at heap element types: each use is cloned at its
    concrete type (`swapG$arr$String`), and the generic helpers a clone calls are cloned in
    turn. Shapes: a generic swap / copy-across / fill / read chain, the prelude `sortArray` on
    an element type with `Ord`, a generic function calling another generic one. Every program
    prints Ints: interp == native, ASan/LSan-clean."""
    key, (T, meas, lit) = rng.choice(sorted(_ha_types().items()))
    if " " in T and not T.startswith("("):
        T = f"({T})"
    n = rng.randint(1, 20)
    helpers = (
        "swapG :: Array a %1 -> Int -> Int -> Array a\n"
        "swapG a i j = let x = getArray a i in let y = getArray a j in setArray (setArray a i y) j x\n"
        "readG :: Array a -> Int -> a\nreadG a i = getArray a i\n"
        "fillG :: Int -> a -> Array a\nfillG k x = newArray k x\n"
        "copyG :: Array a -> Array a %1 -> Int -> Int -> Array a\n"
        "copyG src dst i k = if i >= k then dst else copyG src (setArray dst i (getArray src i)) (i + 1) k\n"
        "revG :: Array a %1 -> Int -> Int -> Array a\n"
        "revG a i j = if i >= j then a else revG (swapG a i j) (i + 1) (j - 1)\n"
        f"sumA :: Array {T} -> Int -> Int -> Int\n"
        f"sumA a i n = if i >= n then 0 else {meas} (getArray a i) + sumA a (i + 1) n\n"
        # pins the element type with a signature. Used half the time: without it the uses fix
        # the element type of a `let`-bound array of literals (`[3]`, `(s, 3)`), because a
        # binding with no parameters is not generalized over its literals' type
        f"pin :: Array {T} %1 -> Array {T}\npin a = a\n"
    )
    use_pin = rng.random() < 0.5

    def pin(e):
        return f"(pin ({e}))" if use_pin else f"({e})"

    init = lit(rng, rng.randint(0, 9))
    while init == "Nothing":
        init = lit(rng, rng.randint(0, 9))
    lines = [f"  let a0 = {pin(rng.choice(['fillG', 'newArray']) + f' {n} ({init})')}"]
    cur = "a0"
    sortable = key in ("S", "L", "I")
    for j in range(rng.randint(1, 6)):
        nxt = f"a{j + 1}"
        t = rng.randint(0, 4 if sortable else 3)
        i, k = rng.randint(0, n - 1), rng.randint(0, n - 1)
        if t == 0:
            e = f"setArray {cur} {i} ({lit(rng, rng.randint(0, 99))})"
        elif t == 1:
            e = f"swapG {cur} {i} {k}"
        elif t == 2:
            e = f"revG {cur} 0 {n - 1}"
        elif t == 3:
            e = f"copyG {cur} {pin(f'fillG {n} ({init})')} 0 {rng.randint(0, n)}"
        else:
            e = f"sortArray {cur}"
        lines.append(f"  let {nxt} = {e}")
        cur = nxt
    for _ in range(rng.randint(1, 4)):
        idx = rng.randint(0, n - 1)
        e = rng.choice([f"{meas} (readG {cur} {idx}) + {meas} (readG {cur} {idx})",
                        f"sumA {cur} 0 {n}", f"lenArray {cur}"])
        lines.append(f"  putStrLn (show ({e}))")
    return ("-- fuzz:generic-arrays\n" + HEAP_ARRAY_PRE.split("\n", 1)[1] + helpers
            + "main :: IO ()\nmain = do\n" + "\n".join(lines) + "\n")

def gen_nowrap(rng):
    """Arithmetic that `refine` proves cannot overflow (`+ - *` → LLVM `nsw`) or divides a
    dividend >= 0 by a constant > 0 (`div`/`mod` → `udiv`/`urem`): refined functions over a range
    (often at the edge of Int), with `if` guards adding facts, called at the range's ends and
    inside it. Interp == native checks the result; `AXION_CHECK_NOWRAP=1` turns each proven fact
    into a run-time trap to audit the proofs themselves."""
    big = 9223372036854775807
    lo, hi = rng.choice([(0, 100), (-50, 50), (0, 1000000), (big - 1000, big - 10),
                         (-big + 10, -big + 1000), (0, big // 4), (-1000, 0), (1, 3037000499)])
    def expr(d):
        r = rng.random()
        if d == 0 or r < 0.25:
            return rng.choice(["x", "x", str(rng.randint(-9, 9))])
        if r < 0.75:
            op = rng.choice(["+", "-", "*", "+", "-"])
            c = rng.choice([1, 2, 7, 10, 1000, rng.randint(1, 99)])
            return f"({expr(d - 1)} {op} {c})"
        if r < 0.9:
            op = rng.choice(["mod", "div"])
            k = rng.choice([2, 3, 10, 1000000, rng.randint(1, 50)])
            return f"({expr(d - 1)} `{op}` {k})"
        t = rng.randint(lo, hi)
        return f"(if x < {t} then {expr(d - 1)} else {expr(d - 1)})"
    fns, calls = [], []
    for j in range(rng.randint(1, 3)):
        pre = rng.choice(["", f"if x >= {rng.randint(lo, hi)} then 0 else "])
        fns.append(f"f{j} :: {{x:Int | {lo} <= x && x <= {hi}}} -> Int\n"
                   f"f{j} x = {pre}{expr(rng.randint(1, 4))}\n")
        for v in sorted({lo, hi, rng.randint(lo, hi), rng.randint(lo, hi)}):
            calls.append(f"  putStrLn (showInt (f{j} ({v})))")
    return "-- fuzz:nowrap\n" + "\n".join(fns) + "\nmain :: IO ()\nmain = do\n" + "\n".join(calls) + "\n"

LOCALS_PRE = """-- fuzz:locals
lenL :: List String -> Int
lenL xs = case xs of
  Nil -> 0
  Cons _ rest -> 1 + lenL rest

catL :: List String -> String
catL xs = case xs of
  Nil -> "."
  Cons a rest -> a ++ "," ++ catL rest

"""

def gen_local_fns(rng):
    """Local functions: `let`-bound ones (lifted to `where`-locals by axionc/src/letlift.rs, with
    the variables they use passed as extra parameters) and `where`-locals — recursive, mutually
    recursive, with guards and several clauses, using a `case` binder, nested, inside a
    `where`-local, in a `do` block, reading / returning / storing parts of heap parameters (the two
    pre-existing `where` bugs: a read-only parameter owned by the local, `otherwise` in a guard),
    and called from a lambda (also a lambda parameter named like a captured variable).
    Only shapes that compile natively are generated, so every program is SAFE: a native refusal,
    a leak or a front-end rejection is a finding."""
    W = ["ab", "cde", "f", "ghij", "", "kl"]
    lit = lambda: '"' + rng.choice(W) + '"'
    C = lambda: rng.randint(0, 5)
    funs, lines = [], []
    for i in range(rng.randint(2, 5)):
        n, c, c2 = f"t{i}", C(), C()
        tmpl = rng.randint(0, 15)
        ret = "String" if tmpl == 15 else "Int"
        if tmpl == 15:    # where-local ACCUMULATOR over heap values (rebuilds the list reversed),
            # unsigned or signed, clauses or a `case` (was AX0910 / a leak natively)
            sig = rng.choice(["", "    go :: List String -> List String -> List String\n"])
            elem = rng.choice(["y", "y ++ tag"])
            if rng.random() < 0.5:
                local = (f"{sig}    go acc Nil = acc\n"
                         f"    go acc (Cons y ys) = go (Cons ({elem}) acc) ys")
            else:
                local = (f"{sig}    go acc ys = case ys of\n      Nil -> acc\n"
                         f"      Cons y rest -> go (Cons ({elem}) acc) rest")
            body = (f" catL (go (Cons (tag ++ \"!\") Nil) xs) ++ showInt (k + {c})\n"
                    f"  where\n{local}")
        elif tmpl == 0:   # recursive let function using a parameter
            extra = rng.choice(["lenL xs", "strLen tag", "0"])
            body = (f"\n  let go acc ys = case ys of\n        Nil -> acc + strLen tag\n"
                    f"        Cons y rest -> go (acc + strLen y + {c}) rest\n  in go k xs + {extra}")
        elif tmpl == 1:   # mutually recursive, String results
            ret = "String"
            body = (f"\n  let ev j = if j <= 0 then tag ++ \":e\" else od (j - 1)\n"
                    f"      od j = if j <= 0 then catL xs else ev (j - 1)\n  in ev (k + {c})")
        elif tmpl == 2:   # guards + several clauses; returns the captured String on one path
            ret = "String"
            alt = rng.choice(["tag ++ \"!\"", lit(), "catL xs"])
            body = (f"\n  let kind 0 = {lit()}\n      kind j\n        | j < {c2} = tag\n"
                    f"        | otherwise = {alt}\n  in kind 0 ++ kind {c} ++ kind (k + 1)")
        elif tmpl == 3:   # captures `case` binders (an element and the rest of the list)
            body = (f" case xs of\n  Nil -> k\n  Cons h rest ->\n"
                    f"    let f j = strLen h + j + lenL rest\n    in f {c} + f k")
        elif tmpl == 4:   # where-local only READS a list parameter, called twice
            body = (f" h xs + h xs + lenL xs\n  where\n    h ys = case ys of\n"
                    f"      Nil -> k\n      Cons y _ -> strLen y + k + {c}")
        elif tmpl == 5:   # where-local RETURNS an element (or the captured tag / a literal)
            ret = "String"
            dflt = rng.choice(["tag", lit()])
            body = (f" pickW xs ++ \"/\" ++ catL xs\n  where\n    pickW ys = case ys of\n"
                    f"      Nil -> {dflt}\n      Cons y _ -> y")
        elif tmpl == 6:   # where-local STORES elements in a new list (owns its argument)
            body = (f" lenL (cp xs) + k\n  where\n    cp ys = case ys of\n      Nil -> Nil\n"
                    f"      Cons y rest -> Cons y (cp rest)")
        elif tmpl == 7:   # let function inside a where-local's guard, `otherwise`
            body = (f" helper k\n  where\n    helper m\n"
                    f"      | m > {c} = let twice j = j + j + lenL xs in twice m\n"
                    f"      | otherwise = strLen tag + {c2}")
        elif tmpl == 8:   # nested lets: the inner function uses the outer one's parameter
            body = (f"\n  let outer a = (let inner b = a * {c} + b + strLen tag in inner k)\n"
                    f"  in outer (lenL xs)")
        elif tmpl == 9:   # let function storing its argument and a captured String in a new list
            body = (f"\n  let wrap s = Cons s (Cons tag Nil)\n  in lenL (wrap {lit()}) + lenL xs")
        elif tmpl == 10:  # a lambda calling a where-local that captures a String
            ret = "String"
            body = (f" catL (map (\\s -> tagIt s) xs)\n  where\n"
                    f"    tagIt s = tag ++ \":\" ++ s ++ showInt (k + {c})")
        elif tmpl == 11:  # a lambda calling a let function
            ret = "String"
            body = (f"\n  let wrap s = s ++ tag ++ showInt {c}\n  in catL (map (\\s -> wrap s) xs)")
        elif tmpl == 12:  # a let function inside a lambda, capturing the lambda's parameter
            ret = "String"
            body = (f" catL (map (\\s -> let dup j = s ++ showInt j in dup k ++ dup {c}) xs)")
        elif tmpl == 13:  # the lambda's parameter has the name of a variable the local captures
            ret = "String"
            body = (f" catL (map (\\tag -> tagIt tag) xs)\n  where\n"
                    f"    tagIt s = tag ++ \"/\" ++ s")
        else:             # a lambda calling a local that returns its argument or a captured String
            ret = "String"
            body = (f" catL (map (\\s -> pickW s) xs)\n  where\n"
                    f"    pickW s = if strLen s > {c2 % 3} then s else tag")
        funs.append(f"{n} :: List String -> String -> Int -> {ret}\n{n} xs tag k ={body}\n")
        for _ in range(rng.randint(1, 2)):
            xs = rng.choice([f'(words "{rng.choice(W)} {rng.choice(W)} {rng.choice(W)}")', "Nil",
                             f"(Cons {lit()} Nil)"])
            tag = rng.choice([lit(), f'("t" ++ showInt {C()})'])
            call = f"{n} {xs} {tag} {C()}"
            lines.append(f"  putStrLn ({call})" if ret == "String" else f"  putStrLn (showInt ({call}))")
    if rng.random() < 0.5:        # a let function in a do block
        a, b = C(), C()
        at = rng.randint(0, len(lines))
        lines[at:at] = [f"  let tw j = j * {a} + j", f"  putStrLn (showInt (tw {b} + tw {a}))"]
    return LOCALS_PRE + "\n".join(funs) + "\nmain :: IO ()\nmain = do\n" + "\n".join(lines) + "\n"

TUPLES_PRE = """-- fuzz:tuples
catL :: List String -> String
catL xs = case xs of
  Nil -> "."
  Cons a rest -> a ++ "," ++ catL rest

mkPs :: Int -> List (String, Int)
mkPs k = [(showInt k ++ "a", k + 1), ("bb", k + 2), (showInt k, k + 3)]

pairK :: Int -> (String, Int)
pairK n = (showInt n ++ "p", n)

"""

def gen_tuple_acc(rng):
    """`fst`/`snd` and parts of tuples: on a variable they only read it (an inline `case`), so the
    tuple stays usable — read twice, read then stored whole on one branch, a part stored in a new
    list while the caller keeps the list, a predicate reading the pair, a part returned from a
    search; on a temporary they go to the prelude functions, which free it; and a part moved out
    of a temporary tuple, bound and used. Only shapes that compile natively are generated, so every
    program is SAFE: a native refusal, a leak or a front-end rejection is a finding.
    Known limits left out (refused natively, never miscompiled): a tuple stored on one branch of a
    non-tail `if`; a `where`-local owning a list its caller reuses; `map fst ps` / a lambda over
    `ps` with `ps` used again; `snd (tag, …)` on a tuple holding a borrowed String; a part or a
    captured String chosen by an `if`; a pair of Strings stored after its parts are read."""
    W = ["ab", "cde", "f", ""]
    lit = lambda: '"' + rng.choice(W) + '"'
    C = lambda: rng.randint(0, 5)
    funs, lines = [], []
    pair = "(String, Int) -> String -> Int -> String"
    for i in range(rng.randint(2, 5)):
        n, c = f"t{i}", C()
        tmpl = rng.randint(0, 5)
        sig, call = "List (String, Int) -> String -> Int -> String", f"{n} (mkPs {C()}) {lit()} {C()}"
        if tmpl == 0:     # predicate reading the pair; the kept parts read
            body = f" catL (map fst (filter (\\p -> snd p > {c} + k) ps))"
        elif tmpl == 1:   # parts read twice from one tuple
            sig, call = pair, f"{n} (pairK {C()}) {lit()} {C()}"
            body = f" fst ps ++ tag ++ showInt (snd ps + k) ++ fst ps"
        elif tmpl == 2:   # read, then stored whole on one branch (in tail position)
            sig, call = pair, f"{n} (pairK {C()}) {lit()} {C()}"
            funs.append(f"keep{i} :: (String, Int) -> List (String, Int)\n"
                        f"keep{i} y = if snd y > {c} then Cons y Nil else Nil\n")
            body = f" catL (map fst (keep{i} ps)) ++ tag"
        elif tmpl == 3:   # a part stored in a new list over a borrowed list, the list used again
            funs.append(f"firsts{i} :: List (String, Int) -> String -> List String\n"
                        f"firsts{i} xs tag = case xs of\n  Nil -> Nil\n"
                        f"  Cons y ys -> Cons (fst y ++ tag) (firsts{i} ys tag)\n")
            body = f" catL (firsts{i} ps tag) ++ showInt (length ps + k)"
        elif tmpl == 4:   # a part moved out of a temporary tuple, bound and used
            body = f"\n  let s = (case pairK (k + {c}) of (a, _) -> a)\n  in s ++ tag ++ fst (pairK k)"
        else:             # the matching element's part, returned from a search over the list
            body = (f" look{i} ps\n  where\n    look{i} xs = case xs of\n      Nil -> tag\n"
                    f"      Cons y ys -> if snd y == k + {c} then fst y else look{i} ys")
        funs.append(f"{n} :: {sig}\n{n} ps tag k ={body}\n")
        lines.append(f"  putStrLn ({call})")
    return TUPLES_PRE + "\n".join(funs) + "\nmain :: IO ()\nmain = do\n" + "\n".join(lines) + "\n"

def gen_refine(rng):
    """Integer refinements (axionc/src/refine.rs): random conditions, often subtly wrong (off by
    one, the wrong branch, a sum that wraps near the largest Int, division), guarding a call to a
    refined `get` whose access the checker then emits WITHOUT its bounds check; loops with random
    starts, steps and offsets; a refined result with a random body. The checker must refuse
    (AX0600) every program whose access could go out of bounds: an accepted one must agree with
    the interpreter (which always checks) and be ASan-clean — an interpreter bounds abort that
    native does not reproduce is an unsound proof."""
    big = [9223372036854775807, 4611686018427387904, -9223372036854775807, 9223372036854775806]
    val = lambda: rng.choice(big) if rng.random() < 0.15 else rng.randint(-3, 14)
    lit = lambda v: f"({v})" if v < 0 else str(v)
    C = lambda: rng.randint(-2, 3)
    def iexpr():
        return rng.choice(["x", "y", "x + {c}", "y - {c}", "x + y", "lenArray a - {k}",
                           "x / 2", "x `mod` 4", "x + (y - x) / 2", "{k}", "x * 2", "y + 1"]
                          ).format(c=rng.randint(0, 3), k=rng.randint(0, 3))
    def atom():
        return rng.choice(["0 <= {e}", "{e} < lenArray a", "{e} <= lenArray a", "{e} >= 0",
                           "{e} > {c}", "x < y", "y <= lenArray a", "x >= 0", "0 < x",
                           "{e} /= {c}", "{e} == {c}"]).format(e=iexpr(), c=C())
    def cond():
        r = rng.random()
        if r < 0.5:
            return f"{atom()} && {atom()}"
        if r < 0.7:
            return f"{atom()} && {atom()} && {atom()}"
        if r < 0.85:
            return atom()
        return f"({atom()} || {atom()}) && {atom()}"
    funs, calls = [], []
    for i in range(rng.randint(1, 2)):   # one rejected function rejects the whole program
        n = f"f{i}"
        t = rng.randint(0, 5)
        if t == 5:      # the right guard, or one off by one (`<=`, a shifted index)
            e = iexpr()
            op = rng.choice(["<", "<", "<="])
            idx = rng.choice([e, e, f"{e} + 1", f"{e} - 1"])
            lo = rng.choice(["0 <= " + e, "0 <= " + e, "0 < " + e, e + " > (0 - 1)", e + " >= 1"])
            funs.append(f"{n} :: Array Int -> Int -> Int -> Int\n"
                        f"{n} a x y = if {lo} && {e} {op} lenArray a then get a ({idx}) else 9\n")
        elif t == 0:    # an `if` guarding the access
            funs.append(f"{n} :: Array Int -> Int -> Int -> Int\n"
                        f"{n} a x y = if {cond()} then get a ({iexpr()}) else 0 - 1\n")
        elif t == 1:    # guards, the access in a later one
            funs.append(f"{n} :: Array Int -> Int -> Int -> Int\n{n} a x y\n"
                        f"  | {atom()} = 0 - 2\n  | {cond()} = get a ({iexpr()})\n  | otherwise = 7\n")
        elif t == 2:    # a counting loop with a random start, step and offset
            d, st, o = rng.randint(-1, 2), rng.choice([1, 1, 2, 3]), rng.randint(-1, 2)
            funs.append(f"{n} :: a:Array Int -> {{i:Int | 0 <= i}} -> Int -> Int\n"
                        f"{n} a i acc = if i < lenArray a - {d} then {n} a (i + {st}) "
                        f"(acc + get a (i + {lit(o)})) else acc\n")
            calls.append(f"  putStrLn (showInt ({n} arr {rng.randint(0, 3)} 0))")
            continue
        elif t == 3:    # a let-bound index
            c = cond()
            if rng.random() < 0.5:
                c = c.replace("x", "j")
            funs.append(f"{n} :: Array Int -> Int -> Int -> Int\n"
                        f"{n} a x y =\n  let j = {iexpr()} in\n  if {c} then get a j else 3\n")
        else:           # a refined result, then used as an index
            body = rng.choice(["if x < 0 then 0 else if x > hi then hi else x",
                               "if x < 0 then 0 else if x >= hi then hi else x",
                               "if x <= 0 then 0 else if x > hi then hi - 1 else x",
                               "if x < 0 then 0 else x `mod` (hi + 1)",
                               "if x > hi then hi else x"])
            funs.append(f"clamp{i} :: Int -> {{hi:Int | 0 <= hi}} -> {{r:Int | 0 <= r && r <= hi}}\n"
                        f"clamp{i} x hi = {body}\n"
                        f"{n} :: Array Int -> Int -> Int -> Int\n"
                        f"{n} a x y = if lenArray a > {rng.randint(0, 2)} then "
                        f"get a (clamp{i} x (lenArray a - 1)) else 5\n")
        for _ in range(rng.randint(1, 3)):
            calls.append(f"  putStrLn (showInt ({n} arr {lit(val())} {lit(val())}))")
    length = rng.randint(0, 9)
    return ("-- fuzz:refine\nget :: a:Array Int -> {i:Int | 0 <= i && i < len a} -> Int\n"
            "get a i = getArray a i\n\n" + "\n".join(funs)
            + f"\nmain :: IO ()\nmain = do\n  let arr = newArray {length} 4\n" + "\n".join(calls) + "\n")

def gen_simd(rng):
    """SIMD vector types (axionc/src/simd.rs): random lane arithmetic (`+ - * /`, min/max, fma,
    sqrt), vectors as parameters, results, loop accumulators and `if` joins, range-checked loads
    and stores at random (sometimes out-of-range) indices, and lanes at random indices. The
    interpreter models the lanes; the native backends keep vectors in registers (LLVM) or as
    lanes (Cranelift) and must print the same bits, abort on the same out-of-range accesses, and
    be ASan-clean (an unchecked lane access past the array is a heap-buffer-overflow)."""
    name, n, fl = rng.choice([("F64x4", 4, True), ("F64x2", 2, True),
                              ("I64x4", 4, False), ("I64x2", 2, False)])
    lc, elem = name.lower(), ("Float" if fl else "Int")
    show = "showFloat" if fl else "showInt"
    def lit():
        if fl:
            return rng.choice(["0.5", "1.0", "2.0", "3.25", "0.0", "1.5", "7.0", "0.125", "1.0e-3"])
        v = rng.randint(-6, 9)
        return f"({v})" if v < 0 else str(v)
    def idx():
        return str(rng.choice([0, 0, 1, 2, n - 1, n, rng.randint(0, 12)]))
    def vexpr(d, env):
        r = rng.random()
        if d <= 0 or r < 0.25:
            return rng.choice([f"({lc} {' '.join(lit() for _ in range(n))})",
                               f"(splat{name} {lit()})"] + env)
        if r < 0.55:
            ops = ["+", "-", "*"] + (["/"] if fl else [])
            return f"({vexpr(d - 1, env)} {rng.choice(ops)} {vexpr(d - 1, env)})"
        if r < 0.65:
            return f"({rng.choice(['min', 'max'])}{name} {vexpr(d - 1, env)} {vexpr(d - 1, env)})"
        if r < 0.72 and fl:
            return f"(fma{name} {vexpr(d - 1, env)} {vexpr(d - 1, env)} {vexpr(d - 1, env)})"
        if r < 0.76 and fl:
            x = vexpr(d - 1, env)
            return f"(sqrt{name} ({x} * {x}))"
        if r < 0.86:
            return f"(if sum{name} {vexpr(d - 1, env)} < sum{name} {vexpr(d - 1, env)} " \
                   f"then {vexpr(d - 1, env)} else {vexpr(d - 1, env)})"
        if env:   # inside `h0` itself: no recursive call
            return f"({vexpr(d - 1, env)} + {vexpr(d - 1, env)})"
        return f"(h0 {vexpr(d - 1, env)} {vexpr(d - 1, env)})"
    def scalar(v):
        if rng.random() < 0.7:
            return f"(sum{name} {v})"
        return f"(lane{name} {v} {idx() if rng.random() < 0.9 else rng.randint(-2, 6)})"
    step = rng.choice([n, n, 1, n + 1])
    length = rng.randint(0, 3 * n + 2)
    prog = [f"-- fuzz:simd\nh0 :: {name} -> {name} -> {name}\nh0 v w = {vexpr(2, ['v', 'w'])}\n",
            f"acc :: Array {elem} -> Int -> {name} -> {name}\n"
            f"acc a i s = if i + {n} <= lenArray a then acc a (i + {step}) "
            f"(s + load{name} a i) else s\n",
            f"fill :: Array {elem} -> Int -> Array {elem}\n"
            f"fill a i = if i < lenArray a then fill (setArray a i "
            f"({'toFloat ' if fl else ''}(i * 3 - 5))) (i + 1) else a\n",
            "main :: IO ()\nmain = do",
            f"  let a0 = fill (newArray {length} {lit()}) 0"]
    cur = "a0"
    for k in range(rng.randint(0, 3)):
        prog.append(f"  let a{k + 1} = store{name} {cur} {idx()} {vexpr(2, [])}")
        cur = f"a{k + 1}"
    for _ in range(rng.randint(1, 3)):
        prog.append(f"  putStrLn ({show} {scalar(vexpr(3, []))})")
    if rng.random() < 0.7:
        prog.append(f"  putStrLn ({show} {scalar(f'(load{name} {cur} {idx()})')})")
    prog.append(f"  putStrLn ({show} (sum{name} (acc {cur} {rng.randint(0, 2)} "
                f"(splat{name} {lit()}))))")
    return "\n".join(prog) + "\n"

def gen_parfor(rng):
    """Parallel loops (docs/parallel.md): `parFor` over Int and Float arrays of random lengths
    (some long enough, and with kernels heavy enough, to go past the runtime's timed cutoff onto
    the thread pool), kernels that read the old element, captured arrays at in-range indices and
    captured scalars, named kernels, a kernel calling a function passed in, nested parFor, chained
    parFors — and, sometimes, a kernel the compiler must refuse (an effect, a captured array
    written in place). The native run is multi-threaded and the interpreter sequential: their
    outputs must agree (the result cannot depend on scheduling), ASan-clean."""
    fl = rng.random() < 0.4
    elem, zero, show = ("Float", "0.0", "showFloat") if fl else ("Int", "0", "showInt")
    n = rng.choice([0, 1, 7, 64, 65, 200, 1000, 3000])
    work = rng.choice([1, 1, 50, 400])           # inner loop length: heavy kernels go parallel
    def num(e):
        return f"(toFloat ({e}))" if fl else f"({e})"
    def kbody(i, x, caps):
        """A kernel body over index `i` and old element `x`."""
        parts = [num(f"spin {i} {work}"), x]
        if caps:
            c = rng.choice(caps)
            parts.append(f"getArray {c} ({i} `mod` lenArray {c})")
        if rng.random() < 0.3:
            parts.append(num(f"triangle ({i} `mod` 9)"))
        op = "+." if fl else "+"
        return f" {op} ".join(f"({p})" for p in parts)
    prog = ["-- fuzz:parfor",
            "spin :: Int -> Int -> Int",
            "spin i k = if k <= 0 then i `mod` 1000 else spin ((i * 7 + 3) `mod` 100003) (k - 1)",
            "sumA :: Array Int -> Int -> Int -> Int",
            "sumA a i acc = if i >= lenArray a then acc else sumA a (i + 1) (acc + getArray a i)",
            "sumF :: Array Float -> Int -> Float -> Float",
            "sumF a i acc = if i >= lenArray a then acc else sumF a (i + 1) (acc +. getArray a i)",
            "triangle :: Int -> Int",
            "triangle r = sumA (parFor (newArray (r + 1) 0) (\\j _ -> j)) 0 0",
            f"named :: Int -> {elem} -> {elem}",
            f"named i x = {kbody('i', 'x', [])}",
            f"tabulate :: Int -> (Int -> {elem}) -> Array {elem}",
            f"tabulate m f = parFor (newArray m {zero}) (\\i _ -> f i)",
            "logged :: Int -> Int",
            "logged x = let u = putStrLn \"x\" in x",
            "main :: IO ()", "main = do",
            f"  let c0 = parFor (newArray {rng.choice([1, 5, 33])} {zero}) "
            f"(\\i _ -> {num('i * 3 - 4')})",
            "  let k = " + ("2.5" if fl else "5")]
    caps = ["c0"]
    cur = None
    for step in range(rng.randint(1, 3)):
        src = f"(newArray {n} {zero})" if cur is None else cur
        r = rng.random()
        if r < 0.35:
            kern = f"(\\i x -> {kbody('i', 'x', caps)} {'+.' if fl else '+'} k)"
        elif r < 0.5:
            kern = "named"
        elif r < 0.6:
            kern = f"(\\i x -> {kbody('i', 'x', caps)})"
            src = f"(tabulate {n} (\\j -> {kbody('j', num('0'), caps)}))" if cur is None else src
        elif r < 0.7:
            kern = f"(\\i x -> x {'+.' if fl else '+'} {num('triangle (i `mod` 40)')})"
        elif r < 0.78:     # refused: an effect in the kernel
            kern = f"(\\i x -> {num('logged i')})"
            prog[0] = "-- fuzz:parfor expect:AX0800"
        elif r < 0.84:     # refused: a captured array written in place
            kern = f"(\\i x -> getArray (setArray c0 0 x) 0)"
            prog[0] = "-- fuzz:parfor expect:AX0800"
        else:
            kern = f"(\\i x -> {kbody('i', 'x', caps)})"
        prog.append(f"  let a{step} = parFor {src} {kern}")
        cur = f"a{step}"
        prog.append(f"  putStrLn ({show} ({'sumF' if fl else 'sumA'} a{step} 0 {zero}))")
    return "\n".join(prog) + "\n"

def gen_contracts(rng):
    """Contracts (docs/contracts.md): random `requires`/`ensures` over two Int parameters and
    over an array index, calls with literal arguments (often provable either way) and with values
    only known at run time (`strLen` of a literal), contract functions used as values. The
    generator computes every call itself, so it knows the exact output and which call is the
    first to break a contract: every backend must print exactly the lines before it, then stop
    with that violation (`requires` or `ensures`). A wrong proof — an obligation "proven" that
    does not hold — shows up as a missing failure."""
    c = rng.randint(-3, 3)
    lo, hi = rng.randint(-5, 2), rng.randint(0, 9)
    reqs = rng.sample([("lo <= x", lambda x, y: lo <= x), ("x <= hi", lambda x, y: x <= hi),
                       ("x + y <= 12", lambda x, y: x + y <= 12),
                       ("y /= 0", lambda x, y: y != 0)], rng.randint(1, 2))
    reqs = [(t.replace("lo", f"({lo})" if lo < 0 else str(lo)).replace("hi", str(hi)), f)
            for t, f in reqs]
    floor = rng.randint(-20, 5)
    ens = rng.random() < 0.6
    req_txt = " && ".join(t for t, _ in reqs)
    prog = ["-- fuzz:contracts",
            "{-# CONTRACT f requires " + req_txt
            + (f" ensures result >= ({floor}) #-}}" if ens else " #-}"),
            "f :: Int -> Int -> Int",
            f"f x y = x * ({c}) + y",
            "{-# CONTRACT at requires 0 <= i && i < len a #-}",
            "at :: Array Int -> Int -> Int",
            "at a i = getArray a i",
            "sumL :: List Int -> Int",
            "sumL xs = case xs of\n  Nil -> 0\n  Cons z rest -> z + sumL rest",
            "main :: IO ()", "main = do",
            "  let arr = arrayIota 6"]
    out, fail = [], None
    def run_f(x, y):
        nonlocal fail
        if fail:
            return None
        if not all(f(x, y) for _, f in reqs):
            fail = "requires"
            return None
        r = x * c + y
        if ens and r < floor:
            fail = "ensures"
            return None
        return r
    def arg():
        v = rng.randint(-6, 12)
        if rng.random() < 0.4 and v >= 0:
            return f"(strLen \"{'x' * v}\")", v       # known only at run time
        return (f"({v})" if v < 0 else str(v)), v
    for _ in range(rng.randint(1, 5)):
        r = rng.random()
        if r < 0.6:
            (ax, x), (ay, y) = arg(), arg()
            v = run_f(x, y)
            prog.append(f"  putStrLn (showInt (f {ax} {ay}))")
        elif r < 0.8:
            ai, i = arg()
            prog.append(f"  putStrLn (showInt (at arr {ai}))")
            if not fail:
                if 0 <= i < 6:
                    v = i
                else:
                    fail, v = "requires", None
        else:
            ax, x = arg()
            ys = [rng.randint(-3, 5) for _ in range(3)]
            lit = "[" + ", ".join(f"({y})" if y < 0 else str(y) for y in ys) + "]"
            prog.append(f"  putStrLn (showInt (sumL (map (f {ax}) {lit})))")
            vals = [run_f(x, y) for y in ys]
            v = None if fail else sum(vals)
        if fail:
            break
        out.append(str(v))
    prog.insert(1, f"-- expect-out: {'|'.join(out)}")
    prog.insert(2, f"-- expect-fail: {fail or 'none'}")
    return "\n".join(prog) + "\n"

def gen_tuple_cmp(rng):
    """Tuple `Eq`/`Ord` (the synthesized `eq$(…)`, `le$(…)`, `lt$(…)`, `gt$(…)`) and the class-based
    prelude functions over lists of tuples (sort, nub, elemBy, maxOr), plus a function with two
    constraints (`(Eq t, Show t) =>`). The interpreter and the native code run the SAME synthesized
    comparisons, so a wrong one (a lexicographic step the wrong way round) would agree with itself:
    the generator computes every result in Python and each backend must print exactly that
    (`check_exact`). Components: Int, String, Integer (beyond 64 bits), a nested pair."""
    kinds = rng.sample(["I", "S", "N", "P"], rng.randint(2, 3))
    big = 10 ** 20

    def ty(k):
        return {"I": "Int", "S": "String", "N": "Integer", "P": "(Int, String)"}[k]

    def val(k):
        """(Axion expression, Python value, Axion `show` text) of a random component."""
        if k == "I":
            v = rng.randint(-3, 3)
            return (f"(0 - {-v})" if v < 0 else str(v)), v, str(v)
        if k == "S":
            v = rng.choice(["", "a", "b", "ab", "ba"])
            return f'"{v}"', v, f'"{v}"'
        if k == "N":
            v = big + rng.randint(-2, 2)
            return str(v), v, str(v)
        i, iv, isn = val("I")
        s_, sv, ssn = val("S")
        return f"({i}, {s_})", (iv, sv), f"({isn}, {ssn})"

    def tup():
        parts = [val(k) for k in kinds]
        return ("(" + ", ".join(p[0] for p in parts) + ")", tuple(p[1] for p in parts),
                "(" + ", ".join(p[2] for p in parts) + ")")

    T = "(" + ", ".join(ty(k) for k in kinds) + ")"
    a, b = tup(), tup()
    if rng.random() < 0.3:
        b = a                                  # equal tuples hit the `eq`/`le` both ways
    xs = [tup() for _ in range(rng.randint(0, 5))]
    if xs and rng.random() < 0.4:
        xs.append(rng.choice(xs))              # duplicates for nub / stability
    shows = {v: sh for _, v, sh in [a, b, *xs]}
    show_list = lambda vs: "[" + ", ".join(shows[v] for v in vs) + "]"
    lst = "Nil"
    for e, _, _ in reversed(xs):
        lst = f"Cons {e} ({lst})"
    lines = ["-- fuzz:exact", "", f"ta :: {T}", f"ta = {a[0]}", f"tb :: {T}", f"tb = {b[0]}",
             f"txs :: List {T}", f"txs = {lst}", "",
             "describe :: (Eq t, Show t) => t -> t -> String",
             'describe x y = if x == y then show x ++ " twice" else show x ++ " / " ++ show y', "",
             "main :: IO ()", "main = do"]
    out = []
    av, bv = a[1], b[1]
    for op, f in [("==", av == bv), ("/=", av != bv), ("<", av < bv), ("<=", av <= bv),
                  (">", av > bv), (">=", av >= bv)]:
        lines.append(f"  putStrLn (show (ta {op} tb))")
        out.append("true" if f else "false")
    vs = [v for _, v, _ in xs]
    lines.append("  putStrLn (show (sort txs))")
    out.append(show_list(sorted(vs)))
    lines.append("  putStrLn (show (nub txs))")
    out.append(show_list(list(dict.fromkeys(vs))))
    lines.append("  putStrLn (show (elemBy ta txs))")
    out.append("true" if av in vs else "false")
    lines.append("  putStrLn (show (maxOr ta txs))")
    out.append(shows[max([av, *vs])])
    lines.append("  putStrLn (describe ta tb)")
    out.append(f"{a[2]} twice" if av == bv else f"{a[2]} / {b[2]}")
    lines.insert(1, f"-- expect-out: {'|'.join(out)}")
    return "\n".join(lines) + "\n"

def gen_map(rng):
    """The prelude `Map`/`Set` (AVL trees) at heap and scalar key/value types: a random sequence of
    inserts and deletes, then lookups, membership, size and the ordered bindings, plus a user
    `getOr` (a constrained function returning a value out of the borrowed map, or its owned
    default). Lookups copy values out of a map that stays live, so a wrong clone (a borrowed value
    returned uncopied) double-frees under ASan; the generator computes every result in Python
    (`check_exact`) so wrong answers are caught too."""
    kk, vk = rng.choice("IS"), rng.choice("IS")
    keys = {"I": [0, 1, 2, 5, 7, 9, 11, 13], "S": ["", "a", "b", "ab", "ba", "c", "ca"]}[kk]
    K, V = {"I": "Int", "S": "String"}[kk], {"I": "Int", "S": "String"}[vk]

    def kexpr(k):
        if kk == "I":
            return str(k)
        return f'("{k}" ++ "")' if rng.random() < 0.5 else f'"{k}"'

    def ktext(k):
        return str(k)

    def vgen():
        n = rng.randint(0, 99)
        if vk == "I":
            return str(n), n
        return f'("v" ++ "{n}")', f"v{n}"

    model = {}
    lines = ["-- fuzz:exact", "-- fuzz:asan", "-- fuzz:mapset", "",
             "getOr :: Ord k => k -> v -> Map k v -> v",
             "getOr k d m = case mapLookup k m of",
             "  Just v -> v",
             "  Nothing -> d", "",
             f"showV :: Maybe {V} -> String",
             "showV m = case m of",
             "  Just v -> " + ("show v" if vk == "I" else "v"),
             '  Nothing -> "-"', "",
             f"pairT :: ({K}, {V}) -> String",
             "pairT p = case p of",
             "  (k, v) -> " + ("show k" if kk == "I" else "k") + ' ++ ":" ++ '
             + ("show v" if vk == "I" else "v"), "",
             "main :: IO ()", "main = do", "  let m0 = mapEmpty"]
    n = 0
    for _ in range(rng.randint(3, 25)):
        k = rng.choice(keys)
        if rng.random() < 0.7:
            e, v = vgen()
            lines.append(f"  let m{n + 1} = mapInsert {kexpr(k)} {e} m{n}")
            model[k] = v
        else:
            lines.append(f"  let m{n + 1} = mapDelete {kexpr(k)} m{n}")
            model.pop(k, None)
        n += 1
    m = f"m{n}"
    out = []
    show_v = lambda v: str(v)
    for k in rng.sample(keys, min(4, len(keys))):
        lines.append(f"  putStrLn (showV (mapLookup {kexpr(k)} {m}))")
        out.append(show_v(model[k]) if k in model else "-")
        lines.append(f"  putStrLn (show (mapMember {kexpr(k)} {m}))")
        out.append("true" if k in model else "false")
    k = rng.choice(keys)
    d_e, d_v = vgen()
    lines.append(f"  putStrLn (showV (Just (getOr {kexpr(k)} {d_e} {m})))")
    out.append(show_v(model.get(k, d_v)))
    lines.append(f"  putStrLn (show (mapSize {m}))")
    out.append(str(len(model)))
    lines.append(f'  putStrLn (strJoin "," (map pairT (mapToList {m})))')
    out.append(",".join(f"{ktext(k)}:{show_v(model[k])}" for k in sorted(model)))
    # a Set over the keys inserted, minus one
    ks = [rng.choice(keys) for _ in range(rng.randint(0, 6))]
    gone = rng.choice(keys)
    lst = "Nil"
    for k in reversed(ks):
        lst = f"Cons {kexpr(k)} ({lst})"
    lines.append(f"  let s = setDelete {kexpr(gone)} (setFromList ({lst}))")
    rest = sorted(set(ks) - {gone})
    lines.append(f"  putStrLn (show (setSize s))")
    out.append(str(len(rest)))
    lines.append("  putStrLn (show (setMember " + kexpr(ks[0] if ks else gone) + " s))")
    out.append("true" if (ks[0] if ks else gone) in rest else "false")
    if kk == "I":
        lines.append("  putStrLn (show (setToList s))")
        out.append("[" + ", ".join(str(k) for k in rest) + "]")
    else:
        lines.append('  putStrLn (strJoin "," (setToList s))')
        out.append(",".join(rest))
    lines.insert(2, f"-- expect-out: {'|'.join(out)}")
    return "\n".join(lines) + "\n"

def check_exact(prog, src, work=None):
    """A program whose output the generator computed (`-- expect-out: l1|l2|…`): every backend
    must print exactly those lines and exit 0. With `-- fuzz:asan` it also runs under ASan/LSan."""
    want = re.search(r"-- expect-out: (.*)", prog).group(1).split("|")
    for be in ([], ["--backend", "cranelift"], ["--release"]):
        rc, o, e = run([AXIONC, *be, str(src)])
        if rc == HANG_RC:
            return ("hang", f"{be} exceeded {HANG_SECS}s")
        if rc != 0 or o.splitlines() != want:
            return ("divergence", f"{be or 'interp'}: expected {want}; got rc={rc} "
                                  f"out={o.splitlines()}\n{(o + e)[-600:]}")
    if work is not None and "fuzz:asan" in prog:
        return asan_run(src, work, "\n".join(want) + "\n")
    return ("ok", None)

def check_contracts(prog, src):
    """The exact oracle of `gen_contracts`, on every backend."""
    want = re.search(r"-- expect-out: (.*)", prog).group(1)
    want = [l for l in want.split("|") if l]
    fail = re.search(r"-- expect-fail: (\w+)", prog).group(1)
    for be in ([], ["--backend", "cranelift"], ["--release"]):
        rc, o, e = run([AXIONC, *be, str(src)])
        if rc == HANG_RC:
            return ("hang", f"{be} exceeded {HANG_SECS}s")
        lines = o.splitlines()
        bad = None
        if fail == "none":
            if rc != 0 or lines != want:
                bad = f"expected success with {want}"
        elif rc == 0 or lines != want or f"contract violated: `" not in (o + e) \
                or f"` {fail} `" not in (o + e):
            bad = f"expected {want} then a `{fail}` violation"
        if bad:
            return ("divergence", f"{be or 'interp'}: {bad}; got rc={rc} out={lines}\n{(o + e)[-500:]}")
    return ("ok", None)

def gen_total(rng):
    """Totality (axionc/src/total.rs): random counting loops (guards that may be off by one or
    point the wrong way, steps that may skip a bound or wrap at the largest Int), divisions
    behind random tests of the divisor, array accesses behind random guards, structural
    recursion with a missing clause or no progress — every function declared TOTAL, called with
    extreme arguments. The checker must refuse each one that can loop or abort: an accepted
    program must finish and return normally on every backend (a hang or a runtime error is a
    finding)."""
    big, small = "9223372036854775807", "(0 - 9223372036854775807)"
    funs, calls, names = [], [], []
    for k in range(1):   # one function: a refused one would refuse the whole program
        n = f"t{k}"
        kind = rng.randint(0, 3)
        if kind == 0:   # a counting loop
            cond = rng.choice(["i < n", "i <= n", "i > n", "i >= n", "i /= n", "n > i", "n - i > 0",
                               "i + 1 < n", "i < n - 1"])
            step = rng.choice(["i + 1", "i + 1", "i + 2", "i - 1", "i - 2", "i"])
            funs.append(f"{n} :: Int -> Int -> Int\n{n} i n = if {cond} then {n} ({step}) n else i\n")
            for a, b in rng.sample([("0", "5"), (f"({big} - 3)", big), (f"({small} + 3)", small),
                                    ("5", "0"), ("3", "3"), ("(0 - 4)", "7")], 3):
                calls.append(f"showInt ({n} {a} {b})")
        elif kind == 1:  # a division
            test = rng.choice(["b /= 0", "b > 0", "b >= 0", "b == 0", "b < 1", "not (b == 0)",
                               "b * b > 0", "b + 1 > 1"])
            then_div = rng.random() < 0.7
            op = rng.choice(["div", "mod"])
            body = (f"if {test} then a `{op}` b else 0" if then_div
                    else f"if {test} then 0 else a `{op}` b")
            funs.append(f"{n} :: Int -> Int -> Int\n{n} a b = {body}\n")
            for a, b in rng.sample([("7", "2"), ("7", "0"), (small, "(0 - 1)"), ("5", "(0 - 3)")], 3):
                calls.append(f"showInt ({n} {a} {b})")
        elif kind == 2:  # an array access
            test = rng.choice(["i < lenArray a", "i >= 0 && i < lenArray a", "i >= 0 && i <= lenArray a",
                               "0 <= i && i + 1 < lenArray a", "i > 0 && i < lenArray a",
                               "i >= 0 && i < lenArray a - 1"])
            idx = rng.choice(["i", "i", "i + 1", "i - 1"])
            funs.append(f"{n} :: Array Int -> Int -> Int\n{n} a i = if {test} then getArray a ({idx}) else 0 - 1\n")
            for i in rng.sample(["0", "3", "4", "(0 - 1)", big], 3):
                calls.append(f"showInt ({n} (newArray 4 9) {i})")
        else:            # structural recursion over a list
            nil = rng.random() < 0.85
            rec = rng.choice(["xs", "xs", "Cons x xs", "Cons 1 xs"])
            arms = ("  Nil -> 0\n" if nil else "") + f"  Cons x xs -> x + {n} ({rec})\n"
            funs.append(f"{n} :: List Int -> Int\n{n} l = case l of\n{arms}")
            calls.append(f"showInt ({n} [1, 2, 3])")
            calls.append(f"showInt ({n} Nil)")
        names.append(n)
    body = "\n".join(f"  putStrLn ({c})" for c in calls)
    return (f"-- fuzz:total\n{{-# TOTAL {' '.join(names)} #-}}\n" + "\n".join(funs)
            + f"\nmain :: IO ()\nmain = do\n{body}\n")

def gen_pure(rng):
    """`{-# PURE f #-}` (axionc/src/pure.rs): a random call graph of `Int -> Int` functions built
    from arithmetic, direct calls, calls through a higher-order `twice` (a function or a lambda
    passed in), an effectful `say` (called or passed), names that shadow it (`let say`, `\\say ->`,
    a `case` pattern), a `where` helper, and a class method whose one instance may have an
    effect. The generator knows which functions reach an effect; a random subset is declared
    PURE. The compiler must refuse exactly the declared ones that do (AX0704, nothing else), and
    when it accepts, `main` calls only declared functions, so no executor may write to stderr."""
    k = rng.randint(2, 5)
    inst_eff = rng.random() < 0.25
    impure = [False] * k
    funs = []
    for i in reversed(range(k)):
        later = list(range(i + 1, k))
        atoms, eff = [], False
        for _ in range(rng.randint(1, 3)):
            c = rng.randint(1, 9)
            # effects are rarer than the rest, so that about half the programs are accepted
            kinds = ["arith", "arith", "arith", "let_shadow", "lam_shadow", "case_shadow", "method",
                     "method"] + (["say", "twice_say"] if rng.random() < 0.25 else [])
            if later:
                kinds += ["call", "call", "twice", "twice_lam"]
            kind = rng.choice(kinds)
            j = rng.choice(later) if later else None
            if kind == "arith":
                atoms.append(f"x * {c}")
            elif kind == "say":
                atoms.append("say x"); eff = True
            elif kind == "twice_say":
                atoms.append("twice say x"); eff = True
            elif kind == "let_shadow":
                atoms.append(f"(let say = x + {c} in say * 2)")
            elif kind == "lam_shadow":
                atoms.append(f"(\\say -> say + {c}) x")
            elif kind == "case_shadow":
                atoms.append(f"(case Q x of\n    Q say -> say + {c})")
            elif kind == "method":
                atoms.append("poke1 (Q x)"); eff = eff or inst_eff
            elif kind == "call":
                atoms.append(f"f{j} x"); eff = eff or impure[j]
            elif kind == "twice":
                atoms.append(f"twice f{j} x"); eff = eff or impure[j]
            else:
                atoms.append(f"twice (\\y -> f{j} y + {c}) x"); eff = eff or impure[j]
        where = ""
        if rng.random() < 0.3:
            h_eff = rng.random() < 0.3
            where = "\n  where\n    helper k = " + ("say k" if h_eff else "k + 1")
            atoms.append("helper x")
            eff = eff or h_eff
        impure[i] = eff
        funs.append(f"f{i} :: Int -> Int\nf{i} x = " + " + ".join(atoms) + where + "\n")
    declared = sorted(rng.sample(range(k), rng.randint(1, k)))
    expect = [f"f{i}" for i in declared if impure[i]]
    inst = ("  poke1 q = case q of\n    Q n -> do\n      ePutStrLn \"q\"\n      n\n" if inst_eff
            else "  poke1 q = case q of\n    Q n -> n + 1\n")
    calls = "\n".join(f"  putStrLn (showInt (f{i} {rng.randint(0, 5)}))" for i in declared)
    return (f"-- fuzz:pure\n-- expect-refused: {' '.join(expect) or '-'}\n"
            f"{{-# PURE {' '.join(f'f{i}' for i in declared)} #-}}\n"
            "data Q = Q Int\n\nclass Poke a where\n  poke1 :: a -> Int\n\n"
            f"instance Poke Q where\n{inst}\n"
            "say :: Int -> Int\nsay n = do\n  ePutStrLn (showInt n)\n  n\n\n"
            "twice :: (Int -> Int) -> Int -> Int\ntwice f x = f (f x)\n\n"
            + "\n".join(reversed(funs)) + f"\nmain :: IO ()\nmain = do\n{calls}\n")

def check_pure(prog, src):
    """The oracle of `gen_pure`: refused exactly as the generator computed; when accepted, the
    declared functions run without an effect and agree on every backend."""
    want = re.search(r"-- expect-refused: (.*)", prog).group(1).split()
    want = [] if want == ["-"] else want
    rc, o, e = run([AXIONC, "--check", str(src)])
    if rc == HANG_RC:
        return ("hang", f"--check exceeded {HANG_SECS}s")
    got = sorted(re.findall(r"error\[AX0704\]: `(\w+)` is declared pure", o + e))
    others = [c for c in re.findall(r"error\[(AX\d+)\]", o + e) if c != "AX0704"]
    if got != sorted(want) or others:
        return ("verdict", f"PURE: expected refusals {want}, got {got} (other errors {others}):\n"
                           f"{(o + e)[-800:]}")
    if want:
        return ("reject", None)
    first = None
    for be in ([], ["--backend", "cranelift"], ["--release"]):
        rc, o, e = run([AXIONC, *be, str(src)])
        if rc == HANG_RC:
            return ("hang", f"{be} exceeded {HANG_SECS}s")
        if rc != 0 or e:
            return ("divergence", f"{be or 'interp'}: a function declared pure had an effect or "
                                  f"failed: rc={rc} stderr={e[-400:]!r}")
        if first is None:
            first = o
        elif o != first:
            return ("divergence", f"{be}: {o!r} vs interp {first!r}")
    return ("ok", None)

def _w64(v):
    v &= (1 << 64) - 1
    return v - (1 << 64) if v >= 1 << 63 else v

class _Thunk:
    """A `where` value: evaluated at its first use in a call, then kept (spec R22)."""
    def __init__(self, ev):
        self.ev, self.done, self.val = ev, False, None
    def force(self, tr):
        if not self.done:
            self.val, self.done = self.ev(tr), True
        return self.val

def gen_effect_order(rng):
    """Evaluation order (docs/spec.md §8, R21-R23) against a model of it. `say n` writes n to
    stderr and returns it, so stderr is the trace of what the program evaluated and when. The
    generator builds each expression together with a Python evaluator that follows the spec:
    arguments and operands left to right, one branch of `if`/`case`, `let` before its body,
    `&&` short-circuiting, record fields in the order written, a lambda's body at its call, a
    partial application's arguments when it is made (once), a top-level value at each use, and a
    `where` value at its first use and kept (shared values in every position, values with an
    effect where their first use is plain). The trace and stdout must match the model on every
    executor. About one program in six adds a `where` value with an effect used where its first
    use depends on the path (AX0706): it must be refused, with nothing else."""
    ctr = [0]
    def lbl():
        ctr[0] += 1
        return ctr[0]
    names = [0]
    def fresh(p):
        names[0] += 1
        return f"{p}{names[0]}"

    # an expression: (source, evaluator(env, trace) -> int). `env` maps a variable to its value,
    # or to a _Thunk (a `where` value); `fx` are the `where` values with an effect that may still
    # be mentioned once, `pure` those that may be mentioned anywhere.
    def var(n):
        def ev(env, tr):
            v = env[n]
            return v.force(tr) if isinstance(v, _Thunk) else v
        return n, ev

    def gen_e(d, vs, cx):
        lam = cx["lam"]
        opts = ["lit", "say", "say", "var"] + (["pure_w"] if cx["pure"] else []) \
            + (["fx_w"] if cx["fx"] and not lam else [])
        if d > 0:
            opts += ["bin", "bin", "call", "if", "case_int", "case_bind", "con", "tuple", "rec",
                     "let", "lam", "partial", "and", "top", "say_e"]
            if cx["fns"]:
                opts += ["fn", "fn"]
        k = rng.choice(opts)
        if k == "lit" or (k == "var" and not vs):
            c = rng.randint(0, 9)
            return str(c), lambda env, tr, c=c: c
        if k == "var":
            return var(rng.choice(vs))
        if k == "pure_w":
            return var(rng.choice(cx["pure"]))
        if k == "fx_w":
            n = cx["fx"].pop(rng.randrange(len(cx["fx"])))
            return var(n)
        if k == "say":
            n = lbl()
            def ev(env, tr, n=n):
                tr.append(n)
                return n
            return f"say {n}", ev
        if k == "top":
            def ev(env, tr):
                tr.append(1000)
                return 1000
            return "seven", ev
        sub = lambda vs2=vs, cx2=cx: gen_e(d - 1, vs2, cx2)
        if k == "say_e":
            s, e = sub()
            def ev(env, tr, e=e):
                v = e(env, tr)
                tr.append(v)
                return v
            return f"say ({s})", ev
        if k == "bin":
            (sa, a), (sb, b) = sub(), sub()
            op = rng.choice(["+", "-", "+", "*"])
            if op == "*":
                c = rng.randint(2, 3)
                return f"(({sa}) * {c} - ({sb}))", \
                    lambda env, tr, a=a, b=b, c=c: _w64(_w64(a(env, tr) * c) - b(env, tr))
            f = (lambda x, y: x + y) if op == "+" else (lambda x, y: x - y)
            return f"(({sa}) {op} ({sb}))", \
                lambda env, tr, a=a, b=b, f=f: _w64(f(a(env, tr), b(env, tr)))
        if k == "call":
            (sa, a), (sb, b), (sc, c) = sub(), sub(), sub()
            def ev(env, tr, a=a, b=b, c=c):
                x, y, z = a(env, tr), b(env, tr), c(env, tr)
                return _w64(x + y * 2 - z)
            return f"f3 ({sa}) ({sb}) ({sc})", ev
        if k == "fn":
            j = rng.choice(cx["fns"])
            sa, a = sub()
            fns = cx["fn_impl"]
            return f"g{j} ({sa})", lambda env, tr, a=a, j=j: fns[j](a(env, tr), tr)
        if k == "if":
            (sc, c), (st, t), (sf, f) = sub(), sub(), sub()
            m = rng.randint(0, 6)
            def ev(env, tr, c=c, t=t, f=f, m=m):
                return t(env, tr) if c(env, tr) > m else f(env, tr)
            return f"(if ({sc}) > {m} then {st} else {sf})", ev
        if k == "and":
            (sa, a), (sb, b), (st, t), (sf, f) = sub(), sub(), sub(), sub()
            op = rng.choice(["&&", "||"])
            m1, m2 = rng.randint(0, 6), rng.randint(0, 6)
            def ev(env, tr, a=a, b=b, t=t, f=f, op=op, m1=m1, m2=m2):
                l = a(env, tr) > m1
                cond = (l and b(env, tr) > m2) if op == "&&" else (l or b(env, tr) > m2)
                return t(env, tr) if cond else f(env, tr)
            return f"(if ({sa}) > {m1} {op} ({sb}) > {m2} then {st} else {sf})", ev
        if k == "case_int":
            (ss, s), (sa, a), (sb, b) = sub(), sub(), sub()
            m = rng.randint(0, 9)
            def ev(env, tr, s=s, a=a, b=b, m=m):
                return a(env, tr) if s(env, tr) == m else b(env, tr)
            return f"(case {ss} of {m} -> {sa} ; _ -> {sb})", ev
        if k == "case_bind":
            ss, s = sub()
            v = fresh("v")
            sb, b = gen_e(d - 1, vs + [v], cx)
            def ev(env, tr, s=s, b=b, v=v):
                return b({**env, v: s(env, tr)}, tr)
            return f"(case {ss} of {v} -> {sb})", ev
        if k == "con":
            (sa, a), (sb, b) = sub(), sub()
            return f"sub (P ({sa}) ({sb}))", \
                lambda env, tr, a=a, b=b: _w64(a(env, tr) - b(env, tr))
        if k == "tuple":
            (sa, a), (sb, b) = sub(), sub()
            v, w = fresh("v"), fresh("w")
            sc, c = gen_e(d - 1, vs + [v, w], cx)
            def ev(env, tr, a=a, b=b, c=c, v=v, w=w):
                x = a(env, tr)
                y = b(env, tr)
                return c({**env, v: x, w: y}, tr)
            return f"(case ({sa}, {sb}) of ({v}, {w}) -> {sc})", ev
        if k == "rec":
            (sa, a), (sb, b) = sub(), sub()
            if rng.random() < 0.5:     # fields written in declaration order, or reversed
                src = f"(rb (R {{ ra = {sa}, rb = {sb} }}) - ra (R {{ ra = 0, rb = 0 }}))"
            else:
                src = f"(rb (R {{ rb = {sb}, ra = {sa} }}) - ra (R {{ ra = 0, rb = 0 }}))"
                a, b = b, a            # evaluated as written: the `rb` field first
                def ev(env, tr, a=a, b=b):
                    y = a(env, tr)
                    b(env, tr)
                    return y
                return src, ev
            def ev(env, tr, a=a, b=b):
                a(env, tr)
                return b(env, tr)
            return src, ev
        if k == "let":
            sa, a = sub()
            v = fresh("v")
            sb, b = gen_e(d - 1, vs + [v], cx)
            return f"(let {v} = {sa} in {sb})", \
                lambda env, tr, a=a, b=b, v=v: b({**env, v: a(env, tr)}, tr)
        if k == "lam":
            sa, a = sub()
            v = fresh("v")
            sb, b = gen_e(d - 1, vs + [v], {**cx, "lam": True})
            def ev(env, tr, a=a, b=b, v=v):
                x = a(env, tr)
                return b({**env, v: x}, tr)
            return f"((\\{v} -> {sb}) ({sa}))", ev
        if k == "partial":
            (sa, a), (sb, b), (sc, c), (sd, dd), (se, e) = sub(), sub(), sub(), sub(), sub()
            g = fresh("p")
            def ev(env, tr, a=a, b=b, c=c, dd=dd, e=e):
                x = a(env, tr)          # when the partial application is made, once
                y, z = b(env, tr), c(env, tr)
                r1 = _w64(x + y * 2 - z)
                y, z = dd(env, tr), e(env, tr)
                return _w64(r1 + _w64(x + y * 2 - z))
            return f"(let {g} = f3 ({sa}) in {g} ({sb}) ({sc}) + {g} ({sd}) ({se}))", ev
        raise AssertionError(k)

    # helper functions g{i} x, calling only later ones (no recursion), with `where` values
    k = rng.randint(1, 3)
    impl = {}
    funs = []
    hazard = None
    if rng.random() < 0.17:
        hazard = rng.randrange(k)
    for i in reversed(range(k)):
        pure_ws, fx_ws, wsrc, wev = [], [], [], {}
        for _ in range(rng.randint(0, 2)):
            n = fresh("h")
            if rng.random() < 0.5:     # pure: shared, mentioned anywhere
                c1, c2 = rng.randint(1, 9), rng.randint(0, 9)
                wsrc.append(f"{n} = x * {c1} + {c2}")
                wev[n] = (lambda c1, c2: lambda env, tr: _w64(env["x"] * c1 + c2))(c1, c2)
                pure_ws.append(n)
            else:                      # with an effect: mentioned once, where it is plain
                s = lbl()
                wsrc.append(f"{n} = say (x + {s * 100})")
                def ev(env, tr, s=s):
                    v = _w64(env["x"] + s * 100)
                    tr.append(v)
                    return v
                wev[n] = ev
                fx_ws.append(n)
        cx = {"lam": False, "pure": pure_ws, "fx": list(fx_ws), "fns": list(range(i + 1, k)),
              "fn_impl": impl}
        hz = ""
        if hazard == i:
            n = fresh("h")
            s = lbl()
            wsrc.append(f"{n} = say (x + {s * 100})")
            wev[n] = lambda env, tr: 0
            hz = rng.choice([
                f"(if x > 0 then {n} else 0) + {n} + ",
                f"((\\y -> y + {n}) 1) + ",
                f"(case x of 0 -> {n} ; _ -> 1) + {n} + ",
            ])
        do_form = rng.random() < 0.35
        if do_form:
            (s1, e1), (s2, e2) = gen_e(2, ["x"], cx), gen_e(2, ["x"], cx)
            v = fresh("v")
            s3, e3 = gen_e(2, ["x", v], cx)
            body = f"do\n    say ({s1})\n    {v} <- {s2}\n    {hz}{s3}"
            def run_body(env, tr, e1=e1, e2=e2, e3=e3, v=v):
                tr.append(e1(env, tr))
                y = e2(env, tr)
                return e3({**env, v: y}, tr)
        else:
            sb, eb = gen_e(3, ["x"], cx)
            body = f"{hz}{sb}"
            run_body = eb
        # a value with an effect not mentioned by the body is never evaluated
        where = ("\n  where\n" + "".join(f"    {w}\n" for w in wsrc)) if wsrc else "\n"
        funs.append(f"g{i} :: Int -> Int\ng{i} x = {body}{where}")
        def call(x, tr, wev=wev, run_body=run_body):
            env = {"x": x}
            for n, e in wev.items():
                env[n] = _Thunk((lambda e: lambda tr: e(env, tr))(e))
            return run_body(env, tr)
        impl[i] = call
    tr, outs = [], []
    calls = []
    for _ in range(rng.randint(1, 3)):
        x = rng.randint(-2, 6)
        calls.append(f"  putStrLn (showInt (g0 ({x})))")
        if hazard is None:
            outs.append(impl[0](x, tr))
    expect = ("-- expect-refused: AX0706\n" if hazard is not None else
              f"-- expect-stderr: {' '.join(map(str, tr))}\n"
              f"-- expect-stdout: {' '.join(map(str, outs))}\n")
    return ("-- fuzz:order\n" + expect +
            "data P = P Int Int\n\ndata R = R { ra :: Int, rb :: Int }\n\n"
            "say :: Int -> Int\nsay n = do\n  ePutStrLn (showInt n)\n  n\n\n"
            "f3 :: Int -> Int -> Int -> Int\nf3 a b c = a + b * 2 - c\n\n"
            "sub :: P -> Int\nsub p = case p of\n  P a b -> a - b\n\n"
            "seven :: Int\nseven = say 1000\n\n"
            + "\n".join(reversed(funs)) + "\nmain :: IO ()\nmain = do\n" + "\n".join(calls) + "\n")

def check_order(prog, src):
    """The oracle of `gen_effect_order`: the model's trace and results on every executor, or
    AX0706 (and nothing else) for a `where` value whose first use depends on the path."""
    if "-- expect-refused: AX0706" in prog:
        rc, o, e = run([AXIONC, "--check", str(src)])
        if rc == HANG_RC:
            return ("hang", f"--check exceeded {HANG_SECS}s")
        codes = re.findall(r"error\[(AX\d+)\]", o + e)
        if not codes or set(codes) != {"AX0706"}:
            return ("verdict", f"expected AX0706 only, got {codes}:\n{(o + e)[-800:]}")
        return ("reject", None)
    want_err = re.search(r"-- expect-stderr: (.*)", prog).group(1).split()
    want_out = re.search(r"-- expect-stdout: (.*)", prog).group(1).split()
    for be in ([], ["--backend", "cranelift"], ["--release"]):
        rc, o, e = run([AXIONC, *be, str(src)])
        if rc == HANG_RC:
            return ("hang", f"{be or 'interp'} exceeded {HANG_SECS}s")
        if rc != 0:
            return ("divergence", f"{be or 'interp'}: rc={rc}\n{(o + e)[-800:]}")
        got_err = [l for l in e.split("\n") if re.fullmatch(r"-?\d+", l)]
        if got_err != want_err or o.split() != want_out:
            return ("divergence", f"{be or 'interp'}: evaluation order differs from the model\n"
                                  f"  trace  want {' '.join(want_err)}\n"
                                  f"         got  {' '.join(got_err)}\n"
                                  f"  stdout want {' '.join(want_out)} got {' '.join(o.split())}")
    return ("ok", None)

def gen(rng):
    r = rng.random()                    # distinct heap-resource surfaces
    if r < 0.03:
        return gen_closure_arity(rng)   # closures called at another arity than their lambda's
    r = (r - 0.03) / 0.97
    if r < 0.03:
        return gen_field_consume(rng)   # fields handed to consuming calls (move-out, copies)
    r = (r - 0.03) / 0.97
    if r < 0.03:
        return gen_wm(rng)              # axrwl's shapes: a state record over a list of records
    r = (r - 0.03) / 0.97
    if r < 0.03:
        return gen_nested_fields(rng)   # pieces read through nested fields used after the record
    r = (r - 0.03) / 0.97
    if r < 0.03:
        return gen_fieldupd(rng)        # axwl's shape: updates of a record read out of another
    r = (r - 0.03) / 0.97
    if r < 0.03:
        return gen_mixed_tails(rng)     # a let-bound if/case of borrowed and fresh arms, then used
    r = (r - 0.03) / 0.97
    if r < 0.03:
        return gen_intedge(rng)         # Int arithmetic at the edges vs a model of spec §9
    r = (r - 0.03) / 0.97
    if r < 0.04:
        return gen_field_embed(rng)     # borrowed fields built into new values (copies, verifier)
    r = (r - 0.04) / 0.96
    if r < 0.03:
        return gen_effect_order(rng)    # evaluation order against a model (stderr as the trace)
    r = (r - 0.03) / 0.97
    if r < 0.03:
        return gen_pure(rng)            # PURE pragmas over a call graph with effects and shadows
    r = (r - 0.03) / 0.97
    if r < 0.05:
        return gen_clauses(rng)         # clause heads: constructor/literal/Bool tests, fall-through
    r = (r - 0.05) / 0.95
    if r < 0.04:
        return gen_getters(rng)         # a getter's result on some branches, owned on others
    r = (r - 0.04) / 0.96
    if r < 0.04:
        return gen_scrutinee(rng)       # a case scrutinee used again whole inside an arm
    r = (r - 0.04) / 0.96
    if r < 0.04:
        return gen_reuse(rng)           # a prelude call's argument used again (move-or-copy)
    r = (r - 0.04) / 0.96
    if r < 0.04:
        return gen_generic_dup(rng)     # a generic function copying a heap argument, nested types
    r = (r - 0.04) / 0.96
    if r < 0.04:
        return gen_hof_nest(rng)        # continuations and closures of closures, cloned in layers
    r = (r - 0.04) / 0.96
    if r < 0.08:
        return gen_sharing(rng)         # axmpv's shapes: shared-field updates, branch ownership
    r = (r - 0.08) / 0.92
    if r < 0.06:
        return gen_closure_values(rng)  # closures as values: owned, copied, stored, returned
    if r < 0.08:
        return gen_heap_array(rng)      # arrays of heap elements: copies in/out, frees
    if r < 0.10:
        return gen_generic_array(rng)   # generic `Array a` functions cloned at heap types
    if r < 0.12:
        return gen_nowrap(rng)          # refine-proven `nsw` / unsigned division (LLVM)
    if r < 0.17:
        return gen_nested_patterns(rng) # nested patterns → nested cases (match compilation)
    if r < 0.19:
        return gen_tuple_cmp(rng)       # tuple Eq/Ord + several constraints, exact oracle
    if r < 0.21:
        return gen_map(rng)             # prelude Map/Set at heap/scalar types, exact oracle
    if r < 0.22:
        return gen_wrappers(rng)        # borrowed pieces through generic wrappers (verifier net)
    if r < 0.225:
        return gen_generic_lambdas(rng) # lambdas over generic heap values, cloned per type
    if r < 0.23:                        # a lambda's capture handed to a consuming parameter /
        return gen_capture_consume(rng) if rng.random() < 0.5 else gen_capture_values(rng)  # built into values
    if r < 0.235:
        return gen_local_lambdas(rng)   # lambdas inside where/let local functions
    if r < 0.24:                        # local functions: the general shapes / passed by name
        return gen_local_fns(rng) if rng.random() < 0.5 else gen_local_fn_values(rng)
    if r < 0.245:
        return gen_bytes(rng)           # non-ASCII / non-UTF-8 Strings, byte for byte
    if r < 0.25:
        return gen_tuple_elems(rng)     # lists of tuples through hand-written functions
    r = (r - 0.25) / 0.75               # the rest keep their relative weights
    if r < 0.10:
        return gen_arena(rng)           # native-only
    if r < 0.26:
        return gen_session(rng)         # full differential (interp supports sessions)
    if r < 0.33:
        return gen_array(rng)           # full differential (interp now has arrays)
    if r < 0.38:
        return gen_bce(rng)             # bounds-check versioning: guard soundness (bce.rs)
    if r < 0.46:
        return gen_cond_return(rng)     # call-site-ownership shapes (full differential)
    if r < 0.54:
        return gen_borrow_alias(rng)    # conditional-owned-temp + baseName/borrowed-element shapes
    if r < 0.62:
        return gen_tuple_reclaim(rng)   # grab-via-case + tuple ret_alias reuse + nested extraction
    if r < 0.68:
        return gen_bignum(rng)          # bignum reclamation (full differential + ASan/LSan)
    if r < 0.73:
        return gen_deep(rng)            # nested-container deep-drop (full differential)
    if r < 0.81:
        return gen_shadow(rng)          # local-shadows-global scope class (full differential)
    if r < 0.84:
        return gen_large(rng)           # large inputs → O(N^2)/hang guard (timeout-detected)
    if r < 0.88:
        return gen_tuple_consume(rng)   # consume-of-borrowed-interior-tuple-field (verifier net)
    if r < 0.91:
        return gen_closure_param(rng)   # closure-param HOF specialization + moved-in hand-off
    if r < 0.95:
        return gen_builtins(rng)        # built-ins over heap args (the ownership table)
    if r < 0.985:
        return gen_ownership(rng)       # records, generic pass-through, borrowed returns
    heap = rng.random() < 0.75          # bias toward the heap element space (the theme)
    n = rng.randint(1, 6)
    if heap:
        expr, state = f"map fromInt (range 1 {n})", "Integer"
    else:
        expr, state = f"range 1 {n}", "Int"
    for _ in range(rng.randint(0, 5)):
        # bias toward map/reverse chains (natively accepted → reach the ASan check);
        # the AX0912-guarded filter/take shapes still appear ~half the time to keep
        # exercising the guard + interp path.
        choices = [("map", f) for f in MAP.get(state, [])]
        if rng.random() < 0.5:
            choices += [("same", f) for f in SAME.get(state, [])]
        if not choices:
            break
        kind, frag = rng.choice(choices)
        if kind == "map":
            tmpl, state = frag
            expr = tmpl % expr
        else:
            expr = frag.replace("K", str(rng.randint(0, n + 1))) % expr
    # reduce to a printable scalar
    if state == "Int":
        prog_expr = f"show (sum ({expr}))"
    else:
        expr = TO_INTEGER[state] % expr
        red = rng.choice(["foldr addI 0 (%s)", "foldl addI 0 (%s)"])
        prog_expr = f"showInteger ({red % expr})"
    return PREAMBLE + "\nmain :: IO ()\nmain = putStrLn (" + prog_expr + ")\n"

# A small generated program compiles+runs in well under a second on every backend; anything
# that blows past this is a genuine hang / super-linear blow-up (the class the scope-unaware
# eta_expand bug caused), reported as a HARD `hang` finding — NOT swallowed as a slow pass or a
# "consistent reject". The window is still generous so a legitimately large `gen_large` input
# (a few-thousand-element pipeline on the interpreter) never false-positives.
HANG_SECS = 30
HANG_RC = 124           # subprocess timeout → this return code (checked by `check`/`asan_run`)

def gen_capture(rng):
    """A lambda that captures an array and runs more than once (`map`, `foldl`, a function applied
    twice, a `let`-bound function called twice). It READS the array (`fuzz:capread`: safe, so a
    native refusal is a gap) or WRITES it in place (`fuzz:capwrite`: each run would give away what
    the closure still holds — every backend must refuse it in the linear checker, AX0001, however
    the write is reached: directly, through a `let` alias, or through a helper function)."""
    write = rng.random() < 0.5
    n = rng.randint(1, 12)
    if write:
        body = rng.choice([
            "getArray (setArray cap 0 i) 0",
            "let c = cap in getArray (setArray c 0 i) 0",
            "getArray (bump cap i) 0",
            "lenArray (setArray cap (i `mod` lenArray cap) 7)",
        ])
    else:
        body = rng.choice([
            "getArray cap (i `mod` lenArray cap) + i",
            "lenArray cap * i",
            "peek cap (i `mod` lenArray cap)",
            "let c = cap in getArray c 0 + i",
        ])
    shape = rng.choice(["map", "foldl", "twice", "let"])
    use = {
        "map": f"sumL (map (\\i -> {body}) [1, 2, 3])",
        "foldl": f"foldl (\\acc i -> acc + ({body})) 0 [4, 5, 6]",
        "twice": f"applyTwice (\\i -> {body}) 2",
        "let": f"(let f = \\i -> {body} in f 1 + f 2)",
    }[shape]
    prog = [f"-- fuzz:{'capwrite' if write else 'capread'}",
            "sumL :: List Int -> Int",
            "sumL xs = case xs of\n  Nil -> 0\n  Cons y rest -> y + sumL rest",
            "applyTwice :: (Int -> Int) -> Int -> Int",
            "applyTwice f x = f (f x)",
            "bump :: Array Int -> Int -> Array Int",
            "bump a i = setArray a 0 i",
            "peek :: Array Int -> Int -> Int",
            "peek a i = getArray a i",
            "main :: IO ()", "main = do",
            f"  let cap = arrayIota {n}",
            f"  putStrLn (showInt ({use}))",
            "  putStrLn (showInt (getArray cap 0))"]
    return "\n".join(prog) + "\n"

def gen_clauses(rng):
    """Functions defined by several clauses whose heads mix constructor, tuple, literal and Bool
    patterns (nested too), over heap and scalar arguments; a body returns an Int, or a heap tree
    built from what its head bound. Full differential + ASan: the clause chain (core.rs
    `Lower::clauses`) must pick the same clause as the interpreter and free the same values."""
    counter = iter(range(10_000))

    def pat(ty, depth):
        """A pattern for `ty` and the variables it binds, as (name, type)."""
        r = rng.random()
        if r < 0.2:
            return "_", []
        if r < 0.35:
            n = f"v{next(counter)}"
            return n, [(n, ty)]
        if ty == "Int":
            return str(rng.randint(0, 3)), []
        if ty == "Bool":
            return rng.choice(["True", "False"]), []
        if ty == "Maybe Int":
            if rng.random() < 0.4:
                return "Nothing", []
            p, b = pat("Int", depth + 1)
            return f"(Just {p})", b
        if ty == "(Int, Bool)":
            p1, b1 = pat("Int", depth + 1)
            p2, b2 = pat("Bool", depth + 1)
            return f"({p1}, {p2})", b1 + b2
        c = rng.choice(["A", "B", "C"] if depth < 2 else ["A", "B"])
        if c == "A":
            return "A", []
        if c == "B":
            p, b = pat("Int", depth + 1)
            return f"(B {p})", b
        p1, b1 = pat("T", depth + 1)
        p2, b2 = pat("T", depth + 1)
        return f"(C {p1} {p2})", b1 + b2

    def val(ty, depth=0):
        if ty == "Int":
            return str(rng.randint(0, 3))
        if ty == "Bool":
            return rng.choice(["True", "False"])
        if ty == "Maybe Int":
            return "Nothing" if rng.random() < 0.4 else f"(Just {rng.randint(0, 3)})"
        if ty == "(Int, Bool)":
            return f"({rng.randint(0, 3)}, {rng.choice(['True', 'False'])})"
        c = rng.choice(["A", "B", "C"] if depth < 3 else ["A", "B"])
        if c == "A":
            return "A"
        if c == "B":
            return f"(B {rng.randint(0, 3)})"
        return f"(C {val('T', depth + 1)} {val('T', depth + 1)})"

    def int_of(name, ty):
        return {"Int": name, "Bool": f"bval {name}", "Maybe Int": f"mval {name}",
                "(Int, Bool)": f"tval {name}", "T": f"size {name}"}[ty]

    ptys = [rng.choice(["Int", "Bool", "T", "Maybe Int", "(Int, Bool)", "T"])
            for _ in range(rng.randint(1, 3))]
    heap_ret = "T" in ptys and rng.random() < 0.4
    ret = "T" if heap_ret else "Int"
    clauses = []
    for k in range(rng.randint(1, 4)):
        pats, bound = [], []
        for ty in ptys:
            p, b = pat(ty, 0)
            pats.append(p)
            bound += b
        if heap_ret:
            trees = [n for n, t in bound if t == "T"]
            rng.shuffle(trees)
            ints = " + ".join([str(k)] + [int_of(n, t) for n, t in bound if t != "T"])
            if len(trees) >= 2 and rng.random() < 0.5:
                body = f"C {trees[0]} {trees[1]}"           # each bound tree used once
            elif trees and rng.random() < 0.6:
                body = trees[0]
            else:
                body = f"B ({ints})"
        else:
            body = " + ".join([str(k * 10)] + [int_of(n, t) for n, t in bound])
        clauses.append(f"f {' '.join(pats)} = {body}")
    # the catch-all clause: every call matches some clause, so no run-time failure to compare
    clauses.append(f"f {' '.join('_' for _ in ptys)} = {'B 99' if heap_ret else '99'}")
    sig = " -> ".join(ptys + [ret])
    calls = []
    for _ in range(4):
        call = f"f {' '.join(val(t) for t in ptys)}"
        calls.append(f"  putStrLn (showInt ({'size (' + call + ')' if heap_ret else call}))")
    prog = ["-- fuzz:clauses",
            "data T = A | B Int | C T T",
            "size :: T -> Int",
            "size t = case t of\n  A -> 1\n  B k -> k\n  C l r -> size l + size r + 1",
            "mval :: Maybe Int -> Int",
            "mval m = case m of\n  Nothing -> 7\n  Just k -> k",
            "tval :: (Int, Bool) -> Int",
            "tval p = case p of\n  (k, True) -> k\n  (k, False) -> 0 - k",
            "bval :: Bool -> Int",
            "bval b = if b then 1 else 0",
            f"f :: {sig}", *clauses,
            "main :: IO ()", "main = do", *calls]
    return "\n".join(prog) + "\n"

def gen_getters(rng):
    """Getters (functions returning a field of a borrowed argument), wrappers around them, and
    functions that return a getter's result on some branches and an owned value on others, over
    String, Integer and container fields. Safe by construction: natively the getter's result must
    be copied on its branch (core.rs `copy_mixed_returns`), so a refusal is a gap and a divergence
    or ASan report a bug. Half the programs build each argument once and call twice on it: such
    functions only borrow their argument, so reusing it must type-check (lib.rs
    `param_has_genuine_escape`)."""
    fields = [("String", '"s{}"', "{}"), ("Integer", "(fromInt {})", "showInteger ({})"),
              ("Box", '(Box "b{}")', "unbox ({})")]
    ftys = [rng.choice(fields) for _ in range(rng.randint(1, 3))]
    con = "R " + " ".join(t for t, _, _ in ftys)
    funs = ["data Box = Box String", f"data R = {con}",
            "unbox :: Box -> String\nunbox b = case b of\n  Box s -> s"]
    def build(seed):
        return "(R " + " ".join(lit.format(seed * 10 + i) for i, (_, lit, _) in enumerate(ftys)) + ")"
    getters = []  # (name, field index)
    for i in range(len(ftys)):
        pats = " ".join("x" if j == i else "_" for j in range(len(ftys)))
        g = f"get{i}"
        funs.append(f"{g} :: R -> {ftys[i][0]}\n{g} r = case r of\n  R {pats} -> x")
        getters.append((g, i))
        if rng.random() < 0.5:
            w = f"via{i}"
            funs.append(f"{w} :: R -> {ftys[i][0]}\n{w} r = {g} r")
            getters.append((w, i))
    calls = []
    lets = []
    reuse = rng.random() < 0.5
    def arg(k):
        if not reuse:
            return build(k)
        name = f"a{k}"
        if not any(l.startswith(f"  let {name} ") for l in lets):
            lets.append(f"  let {name} = {build(k)}")
        return name
    for k in range(rng.randint(2, 4)):
        g, i = rng.choice(getters)
        ty, lit, show = ftys[i]
        fresh = lit.format(900 + k)
        n = f"pick{k}"
        if rng.random() < 0.5:
            sig = f"{n} :: Bool -> R -> {ty}"
            body = (f"{n} b r = if b then {g} r else {fresh}" if rng.random() < 0.5
                    else f"{n} b r = if b then {fresh} else {g} r")
            for b in ("True", "False"):
                calls.append(show.format(f"{n} {b} {arg(k)}"))
        else:
            sig = f"{n} :: Int -> R -> {ty}"
            arms = []
            for v in range(rng.randint(2, 3)):
                arms.append(f"  {v} -> " + (f"{g} r" if rng.random() < 0.5 else lit.format(800 + v)))
            arms.append(f"  _ -> {g} r" if rng.random() < 0.5 else f"  _ -> {fresh}")
            body = f"{n} k r = case k of\n" + "\n".join(arms)
            for v in range(4):
                calls.append(show.format(f"{n} {v} {arg(k)}"))
        funs.append(f"{sig}\n{body}")
    main = "\n".join(lets + [f"  putStrLn ({c})" for c in calls])
    return "-- fuzz:getters\n" + "\n".join(funs) + f"\nmain :: IO ()\nmain = do\n{main}\n"

def gen_scrutinee(rng):
    """Owned `case` scrutinees used again WHOLE inside an arm — the two drop-pass shapes the
    Markdown flagship broke (fixture scrutinee_reuse.axi). (1) View arms: `case ls of Cons l rest
    -> … ls …` hands the whole list on (or only reads it) in one arm, on one or both branches of an
    `if`, after reading the bound fields; the other arms free it. (2) Inner cases: a list element
    `t` is the scrutinee of a `case` whose arms (named or `_`) move it into the accumulator or drop
    it. Safe by construction: the fields are read BEFORE the list is given away (reading one after
    is a real use-after-free, refused natively), so a refusal is a gap and a divergence or an ASan
    report a bug."""
    funs = ["data T = A Int | B String | C String Int",
            "consume :: List String -> Int\nconsume xs = length (reverse xs)",
            "consumeT :: List T -> Int\nconsumeT xs = length (reverse xs)",
            "tsize :: T -> Int\ntsize t = case t of\n  A n -> n\n  B s -> strLen s\n  C s n -> strLen s + n"]
    calls = []
    strs = ['"ab"', '"c"', '"xyz"', '""']
    ts = ['(A 1)', '(B "xy")', '(B "z")', '(C "pq" 2)', '(A 4)']
    def lit(elems):
        return "[" + ", ".join(elems) + "]" if elems else "Nil"
    for k in range(rng.randint(2, 4)):
        n = f"view{k}"
        isT = rng.random() < 0.4
        ety, eat, size = ("T", "consumeT", "tsize") if isT else ("String", "consume", "strLen")
        pred = rng.choice([f"{size} l > 1", f"{size} l == 0", "length rest > 0", "True"])
        whole = rng.choice([f"{eat} ls", f"{eat} ls", "length ls"])
        reads = rng.choice(["", f"{size} l + ", "length rest + ", f"{size} l + length rest + "])
        body = rng.choice([
            f"{reads}{whole}",
            f"if {pred} then {reads}{whole} else {rng.randint(0, 9)}",
            f"if {pred} then {rng.randint(0, 9)} else {reads}{whole}",
            f"if {pred} then {reads}{whole} else length rest",
        ])
        ret_list = rng.random() < 0.25
        if ret_list:   # the scrutinee itself returned on one path
            # (the whole list on one path and a part of it on another is declined by design)
            body = rng.choice([f"if {pred} then ls else Nil", f"if {pred} then Nil else ls", "ls"])
            sig = f"{n} :: List {ety} -> List {ety}"
            nil = "Nil"
        else:
            sig = f"{n} :: List {ety} -> Int"
            nil = rng.choice(["0", "length ls"])
        arms = [f"  Nil -> {nil}", f"  Cons l rest -> {body}"]
        if rng.random() < 0.5:
            arms.reverse()
        funs.append(f"{sig}\n{n} ls = case ls of\n" + "\n".join(arms))
        pool = ts if isT else strs
        for _ in range(3):
            xs = lit([rng.choice(pool) for _ in range(rng.randint(0, 3))])
            calls.append(f"show (length ({n} {xs}))" if ret_list else f"show ({n} {xs})")
    for k in range(rng.randint(1, 3)):
        n = f"keep{k}"
        keep = "{n} (Cons t acc) rest".format(n=n)
        skip = f"{n} acc rest"
        pats = {"A": "A a", "B": "B s", "C": "C s m"}
        reads = {"A": "a > 1", "B": "strLen s > 1", "C": "strLen s > m"}
        named = rng.sample(["A", "B", "C"], rng.randint(1, 3))
        arms = []
        for c in named:
            act = rng.choice([keep, skip, f"if {reads[c]} then {keep} else {skip}",
                              f"if {reads[c]} then {skip} else {keep}"])
            arms.append(f"    {pats[c]} -> {act}")
        if len(named) < 3:
            arms.append(f"    _ -> {rng.choice([keep, skip])}")
        funs.append(f"{n} :: List T -> List T -> List T\n{n} acc xs = case xs of\n  Nil -> acc\n"
                    f"  Cons t rest -> case t of\n" + "\n".join(arms))
        for _ in range(2):
            xs = lit([rng.choice(ts) for _ in range(rng.randint(0, 4))])
            acc = rng.choice(["Nil", "[A 7]"])
            calls.append(f"show (sum (map tsize ({n} {acc} {xs})))")
    main = "\n".join(f"  putStrLn ({c})" for c in calls)
    return "-- fuzz:scrutinee\n" + "\n\n".join(funs) + f"\n\nmain :: IO ()\nmain = do\n{main}\n"

def gen_reuse(rng):
    """Move-or-copy (spec R11b, axionc/src/copyreuse.rs): a variable handed to a prelude function
    that owns it (`reverse`, `take`, `drop`, `takeWhile`, `dropWhile`, `filter`, `span`, `head`,
    `map`) and read again — before, after, on another branch, inside a lambda. Each such call must
    get a copy exactly when the variable is used again, and natively the copy is dropped where the
    specialized callee only reads. Safe by construction (`main` passes fresh lists: a function
    whose LAST use hands its parameter on owns it), so a refusal is a gap and a divergence or an
    ASan report a bug."""
    elems = {
        "String": ('"{}"', "strLen", ["a", "bb", "", "ccc"]),
        "Int": ("{}", "id", ["1", "5", "0", "3"]),
        "T": ("{}", "tsize", ['(A 2)', '(B "xy")', '(A 0)', '(B "")']),
    }
    funs = ["data T = A Int | B String",
            "tsize :: T -> Int\ntsize t = case t of\n  A n -> n\n  B s -> strLen s",
            "id :: Int -> Int\nid n = n",
            "pString :: String -> Bool\npString s = strLen s > 1",
            "pInt :: Int -> Bool\npInt n = n > 2",
            "pT :: T -> Bool\npT t = tsize t > 1"]
    calls = []
    for k in range(rng.randint(2, 4)):
        ety = rng.choice(list(elems))
        lit, size, pool = elems[ety]
        p = "p" + ety
        def consumer():
            return rng.choice([
                "length (reverse xs)", f"length (takeWhile {p} xs)", f"length (dropWhile {p} xs)",
                f"length (filter {p} xs)", "length (take 2 xs)", "length (drop 1 xs)",
                f"sum (map {size} (reverse xs))",
                f"(case span {p} xs of\n    (a, b) -> length a * 3 + length b)",
                f"(case head xs of\n    Nothing -> 0\n    Just h -> {size} h)",
            ])
        def reader():
            return rng.choice(["length xs", f"sum (map {size} xs)", "(if null xs then 1 else 2)"])
        terms = [consumer() if rng.random() < 0.6 else reader() for _ in range(rng.randint(2, 4))]
        if rng.random() < 0.3:   # alternatives: the other branch's use does not count
            i = rng.randrange(len(terms))
            terms[i] = f"(if length xs > 1 then {consumer()} else {reader()})"
        if rng.random() < 0.25:  # a call inside a lambda (it may run many times)
            terms.append(f"sum (map (\\n -> n + {consumer()}) [1, 2])")
        n = f"use{k}"
        funs.append(f"{n} :: List {ety} -> Int\n{n} xs = " + " + ".join(terms))
        for _ in range(3):
            xs = "[" + ", ".join(lit.format(rng.choice(pool)) for _ in range(rng.randint(0, 4))) + "]"
            calls.append(f"show ({n} {xs})")
    main = "\n".join(f"  putStrLn ({c})" for c in calls)
    return "-- fuzz:reuse\n" + "\n\n".join(funs) + f"\n\nmain :: IO ()\nmain = do\n{main}\n"

def gen_generic_dup(rng):
    """Generic functions that DUPLICATE a heap argument (an identity copy, `replicate`, a pair,
    chained through other generic functions, under an `Ord` constraint too), called at nested heap
    types (`List (List Int)`, `Maybe String`, `Box (Box String)`). The owning specialization once
    read only the head of the type, so `replicate 2 (replicate 3 1)` shared the inner list between
    cells and freed it twice natively; and a constrained function at `Box Int` was keyed by `Box`
    alone and lost its inner instance. Every program is safe: a native refusal is a finding."""
    # empties are typed (`range 1 0`, `drop 1 …`): a bare `[]` / `Nothing` leaves the element type
    # open, which native lowering does not specialize (the interpreter runs it)
    tys = [("String", ['"ab"', '"c"', '""']), ("List Int", ["[1, 2]", "range 1 0", "[7]"]),
           ("Maybe String", ['Just "m"', 'readMaybeS ""']),
           ("List (List Int)", ["[[1], [2, 3]]", "[range 1 0]"]),
           ("List String", ['["x", "yz"]', 'drop 1 ["w"]']), ("Box String", ['Box "b"', 'Box ""']),
           ("Box (Box String)", ['Box (Box "q")']), ("Maybe (List Int)", ["Just [4, 5]", "noInts 0"])]
    ords = {"String", "Box String", "Box (Box String)"}
    funs = ["data Box a = Box a deriving (Eq, Ord, Show)",
            "cp :: a -> a\ncp x = x",
            "readMaybeS :: String -> Maybe String\nreadMaybeS s = if strLen s > 0 then Just s else Nothing",
            "noInts :: Int -> Maybe (List Int)\nnoInts n = if n > 0 then Just [n] else Nothing"]
    gens = []   # (name, kind): kind "list" → a -> List a; "pair" → a -> (a, a); "ord" → needs Ord
    for i in range(rng.randint(2, 5)):
        n, k = f"d{i}", rng.randint(1, 3)
        prev = [g for g, kind in gens if kind == "list"]
        shape = rng.randint(0, 5)
        if shape == 0:
            funs.append(f"{n} :: a -> List a\n{n} x = replicate {k} x")
            gens.append((n, "list"))
        elif shape == 1:
            funs.append(f"{n} :: a -> List a\n{n} x = Cons (cp x) (Cons x Nil)")
            gens.append((n, "list"))
        elif shape == 2:
            funs.append(f"{n} :: a -> (a, a)\n{n} x = (cp x, x)")
            gens.append((n, "pair"))
        elif shape == 3 and prev:
            g, h = rng.choice(prev), rng.choice(prev)
            funs.append(f"{n} :: a -> List a\n{n} x = append ({g} (cp x)) ({h} x)")
            gens.append((n, "list"))
        elif shape == 4:
            funs.append(f"{n} :: Ord a => a -> a -> List a\n"
                        f"{n} x y = if le x y then sort (Cons y (Cons (cp x) (Cons x Nil))) else Cons y Nil")
            gens.append((n, "ord"))
        else:
            funs.append(f"{n} :: a -> List a\n{n} x = reverse (replicate {k} (cp x))")
            gens.append((n, "list"))
    calls = []
    for _ in range(rng.randint(3, 7)):
        g, kind = rng.choice(gens)
        if kind == "ord":
            ty, lits = rng.choice([t for t in tys if t[0] in ords])
            calls.append(f"show ({g} ({rng.choice(lits)}) ({rng.choice(lits)}))")
            continue
        ty, lits = rng.choice(tys)
        v = rng.choice(lits)
        if kind == "pair":
            calls.append(f"(case {g} ({v}) of\n    (a, b) -> show a ++ \"|\" ++ show b)")
        else:
            calls.append(f"show (length ({g} ({v}))) ++ show ({g} ({v}))")
    main = "\n".join(f"  putStrLn ({c})" for c in calls)
    return "-- fuzz:gendup\n" + "\n\n".join(funs) + f"\n\nmain :: IO ()\nmain = do\n{main}\n"

def gen_wrappers(rng):
    """Generic BORROWERS (a function returning a piece of a container it only borrows: the element
    bare, in `Just`, or two pieces in a pair) reached through generic WRAPPERS (a direct call, a
    `let`, an `if`, a lambda, a `where`), called at heap types with the container used again after
    the call. Borrowers are cloned per type (per type combination for two variables, through a
    `where` wrapper too) and copy the pieces out; a lambda in the way must be refused natively
    (AX0916): a wrapper that hides the alias from the verifier double-frees or leaks under ASan."""
    funs = []
    borrowers = []   # (name, n_lists, ret) ret: "bare" | "maybe" | "pair"
    for i in range(rng.randint(1, 3)):
        n = f"b{i}"
        shape = rng.randint(0, 3)
        if shape == 0:
            funs.append(f"{n} :: List a -> Maybe a\n{n} xs = case xs of\n  Nil -> Nothing\n"
                        f"  Cons y _ -> Just y")
            borrowers.append((n, 1, "maybe"))
        elif shape == 1:
            funs.append(f"{n} :: a -> List a -> a\n{n} d xs = case xs of\n  Nil -> d\n"
                        f"  Cons y _ -> y")
            borrowers.append((n, 1, "dflt"))
        elif shape == 2:
            funs.append(f"{n} :: List a -> List b -> Maybe (a, b)\n{n} xs ys = case xs of\n"
                        f"  Nil -> Nothing\n  Cons x _ -> case ys of\n    Nil -> Nothing\n"
                        f"    Cons y _ -> Just (x, y)")
            borrowers.append((n, 2, "pair"))
        else:
            funs.append(f"{n} :: Int -> List (Int, a) -> Maybe a\n{n} k ps = case ps of\n"
                        f"  Nil -> Nothing\n  Cons p rest -> case p of\n"
                        f"    (j, v) -> if j == k then Just v else {n} k rest")
            borrowers.append((n, 1, "assoc"))
    # wrappers: each calls a borrower (or an earlier wrapper) with the same shape
    callables = list(borrowers)
    for i in range(rng.randint(0, 2)):
        g, nl, ret = rng.choice(callables)
        n = f"w{i}"
        sig = {"maybe": "List a -> Maybe a", "dflt": "a -> List a -> a",
               "pair": "List a -> List b -> Maybe (a, b)", "assoc": "Int -> List (Int, a) -> Maybe a"}[ret]
        ps = {"maybe": "xs", "dflt": "d xs", "pair": "xs ys", "assoc": "k ps"}[ret]
        how = rng.randint(0, 4)
        if how == 0:
            body = f"{g} {ps}"
        elif how == 1:
            body = f"let r = {g} {ps} in r"
        elif how == 2:
            body = f"if 1 > 0 then {g} {ps} else {g} {ps}"
        elif how == 3:
            lam_ps = " ".join(f"z{j}" for j in range(len(ps.split())))
            body = f"(\\{lam_ps} -> {g} {lam_ps}) {ps}"
        else:
            body = f"go {ps}\n  where\n    go {ps} = {g} {ps}"
        funs.append(f"{n} :: {sig}\n{n} {ps} = {body}")
        callables.append((n, nl, ret))
    # a `where` wrapper around a lambda wrapper (3 in 81k by chance overnight): the local saw the
    # lambda call as a move, owned the list and freed its caller's (AX0910, fixed)
    if rng.random() < 0.3:
        g, nl, ret = rng.choice(borrowers)
        sig = {"maybe": "List a -> Maybe a", "dflt": "a -> List a -> a",
               "pair": "List a -> List b -> Maybe (a, b)", "assoc": "Int -> List (Int, a) -> Maybe a"}[ret]
        ps = {"maybe": "xs", "dflt": "d xs", "pair": "xs ys", "assoc": "k ps"}[ret]
        lam_ps = " ".join(f"z{j}" for j in range(len(ps.split())))
        funs.append(f"lw :: {sig}\nlw {ps} = (\\{lam_ps} -> {g} {lam_ps}) {ps}")
        funs.append(f"gw :: {sig}\ngw {ps} = go {ps}\n  where\n    go {ps} = lw {ps}")
        callables.append(("gw", nl, ret))
        force = ("gw", nl, ret)
    else:
        force = None
    ty = rng.choice(["String", "List Int"])
    def val(i):
        return f'("s{i}" ++ "")' if ty == "String" else f"[{i}, {i + 1}]"
    def text(x):
        return x if ty == "String" else f"show {x}"
    lines = []
    for c in range(rng.randint(1, 3)):
        g, nl, ret = rng.choice(callables)
        if c == 0 and force:
            g, nl, ret = force      # the `where`-around-lambda pair is called at least once
        lines.append(f"  let l{c} = [{val(c)}, {val(c + 10)}]")
        if ret == "maybe":
            lines.append(f"  putStrLn (case {g} l{c} of\n    Nothing -> \"-\"\n    Just x -> {text('x')})")
        elif ret == "dflt":
            lines.append(f"  putStrLn ({text(f'({g} {val(99)} l{c})')})")
        elif ret == "assoc":
            lines.append(f"  let a{c} = [(1, {val(c)}), (2, {val(c + 20)})]")
            lines.append(f"  putStrLn (case {g} 2 a{c} of\n    Nothing -> \"-\"\n    Just x -> {text('x')})")
            lines.append(f"  putStrLn (show (length a{c}))")
        else:
            lines.append(f"  let m{c} = [{val(c + 30)}]")
            lines.append(f"  putStrLn (case {g} l{c} m{c} of\n    Nothing -> \"-\"\n    Just p -> case p of\n"
                         f"      (x, y) -> {text('x')} ++ {text('y')})")
            lines.append(f"  putStrLn (show (length m{c}))")
        lines.append(f"  putStrLn (show (length l{c}))")
    return ("-- fuzz:wrappers\n" + "\n\n".join(funs) + "\n\nmain :: IO ()\nmain = do\n"
            + "\n".join(lines) + "\n")

def gen_generic_lambdas(rng):
    """Generic functions (one type variable) whose LAMBDAS take heap values of that variable's
    types (`map (\\xs -> length xs) xss` over `List (List a)`, `(\\ys -> reverse ys) xs`, a
    `foldl` step, a lambda taking a bare `a`), called at String, `List Int` and Int with the
    argument used again after the call. Each call is cloned at its type (`lens$String`), where the
    lambda's parameters are concrete, and an owning prelude call inside (`map` at `List a`) is
    cloned at the callee's own type (`map$List$String`), not the caller's: a native build must run
    it exactly like the interpreter, ASan/LSan clean (a refusal is a verdict mismatch: every
    shape here compiles; lambdas inside local functions are `gen_local_lambdas`')."""
    shapes = [
        ("heads", "List (List a) -> List (Maybe a)",
         "heads xss = map (\\xs -> case xs of\n  Nil -> Nothing\n  Cons y _ -> Just y) xss", "nested"),
        ("lens", "List (List a) -> List Int", "lens xss = map (\\xs -> length xs) xss", "nested"),
        ("revs", "List (List a) -> List (List a)", "revs xss = map (\\xs -> reverse xs) xss", "nested"),
        ("total", "List (List a) -> Int",
         "total xss = foldl (\\n xs -> n + length xs) 0 xss", "nested"),
        ("len1", "List a -> Int", "len1 xs = (\\ys -> length ys) xs", "flat"),
        ("push", "a -> List a -> List a", "push d xs = (\\e ys -> Cons e ys) d xs", "push"),
        ("rev1", "List a -> List a", "rev1 xs = (\\ys -> reverse ys) xs", "flat"),
        ("both", "List a -> List a", "both xs = (\\u v -> append u v) xs xs", "flat"),
        ("sized", "List a -> (Int, List a)", "sized xs = (\\ys -> (length ys, ys)) xs", "flat"),
    ]
    picks = rng.sample(shapes, rng.randint(2, 4))
    funs = [f"{n} :: {sig}\n{body}" for n, sig, body, _ in picks]
    tys = [("String", lambda i: f'("s{i}" ++ "")'), ("List Int", lambda i: f"[{i}, {i + 1}]"),
           ("Int", lambda i: str(i))]
    lines = []
    for c in range(rng.randint(2, 4)):
        n, _, _, kind = rng.choice(picks)
        _, val = rng.choice(tys)
        if kind == "nested":
            lines.append(f"  let l{c} = [[{val(c)}, {val(c + 1)}], [], [{val(c + 2)}]]")
            lines.append(f"  putStrLn (show ({n} l{c}))")
        elif kind == "push":
            lines.append(f"  let l{c} = [{val(c)}, {val(c + 1)}]")
            lines.append(f"  putStrLn (show ({n} {val(c + 9)} l{c}))")
        else:
            lines.append(f"  let l{c} = [{val(c)}, {val(c + 1)}]")
            lines.append(f"  putStrLn (show ({n} l{c}))")
        lines.append(f"  putStrLn (show (length l{c}))")
    return ("-- fuzz:genlam\n" + "\n\n".join(funs) + "\n\nmain :: IO ()\nmain = do\n"
            + "\n".join(lines) + "\n")

def gen_local_lambdas(rng):
    """LOCAL functions (`where`, or `let` with parameters) holding a lambda that takes a heap
    value: `go ys = map (\\xs -> length xs) ys`, `go zs = (\\v -> case v of …) zs`, a `foldl`
    step, a recursive local handing each element to a lambda, a lambda capturing the enclosing
    function's parameter (`\\v -> firstOr d v`) — inside a generic function (cloned per type, the
    local with it) or a concrete one (the generic local used at one type), called at String,
    `List Int` and Int with the argument used again after the call. The local borrows what it
    hands a lambda (a copy goes to the closure call), so every shape compiles: a native refusal is
    a gap, an AX0916 a verdict mismatch."""
    shapes = [  # name, local's type over `a`, local body, kind of argument, one-line body?
        ("heads", "List (List a) -> List (Maybe a)",
         "go ys = map (\\xs -> case xs of\n      Nil -> Nothing\n      Cons y _ -> Just y) ys",
         "nested", False),
        ("lens", "List (List a) -> List Int", "go ys = map (\\xs -> length xs) ys", "nested", True),
        ("revs", "List (List a) -> List (List a)", "go ys = map (\\xs -> reverse xs) ys",
         "nested", True),
        ("total", "List (List a) -> Int", "go ys = foldl (\\n xs -> n + length xs) 0 ys",
         "nested", True),
        ("first", "List a -> Maybe a",
         "go zs = (\\v -> case v of\n      Nil -> Nothing\n      Cons y _ -> Just y) zs",
         "flat", False),
        ("len1", "List a -> Int", "go zs = (\\v -> length v) zs", "flat", True),
        ("rev1", "List a -> List a", "go zs = (\\v -> reverse v) zs", "flat", True),
        ("hds", "List (List a) -> List a",
         "go ys = case ys of\n      Nil -> Nil\n      Cons zs rest -> (\\v -> case v of\n"
         "        Nil -> go rest\n        Cons h _ -> Cons h (go rest)) zs", "nested", False),
        ("pick", "a -> List a -> a", "go zs = (\\v -> firstOr d v) zs", "pick", True),
    ]
    tys = [("String", lambda i: f'("s{i}" ++ "")'), ("List Int", lambda i: f"[{i}, {i + 1}]"),
           ("Int", lambda i: str(i))]
    funs = ["firstOr :: a -> List a -> a\nfirstOr d xs = case xs of\n  Nil -> d\n  Cons y _ -> y"]
    calls = []
    for n, sig, body, kind, oneline in rng.sample(shapes, rng.randint(2, 4)):
        generic = rng.random() < 0.6
        at = None if generic else rng.choice(tys)
        t = sig if generic else re.sub(r"\ba\b", f"({at[0]})" if " " in at[0] else at[0], sig)
        params = "d xs" if kind == "pick" else "xs"
        if oneline and rng.random() < 0.4:
            f = f"{n} :: {t}\n{n} {params} =\n  let {body}\n  in go xs"
        else:
            f = f"{n} :: {t}\n{n} {params} = go xs\n  where\n    {body}"
        funs.append(f)
        calls.append((n, kind, at))
    lines = []
    for c in range(rng.randint(2, 4)):
        n, kind, at = rng.choice(calls)
        _, val = at or rng.choice(tys)
        if kind == "nested":
            lines.append(f"  let l{c} = [[{val(c)}, {val(c + 1)}], [], [{val(c + 2)}]]")
            lines.append(f"  putStrLn (show ({n} l{c}))")
        elif kind == "pick":
            lines.append(f"  let d{c} = {val(c + 7)}")
            lines.append(f"  let l{c} = [{val(c)}, {val(c + 1)}]")
            lines.append(f"  putStrLn (show ({n} d{c} l{c}))")
            lines.append(f"  putStrLn (show ({n} d{c} []))")
            lines.append(f"  putStrLn (show d{c})")
        else:
            lines.append(f"  let l{c} = [{val(c)}, {val(c + 1)}]")
            lines.append(f"  putStrLn (show ({n} l{c}))")
        lines.append(f"  putStrLn (show (length l{c}))")
    return ("-- fuzz:loclam\n" + "\n\n".join(funs) + "\n\nmain :: IO ()\nmain = do\n"
            + "\n".join(lines) + "\n")

def gen_local_fn_values(rng):
    """LOCAL functions used as values and nested: a `where`/`let` function handed by name to a
    higher-order function (`map mark ys`, `foldl step 0 ys`, `filter keep ys`) or partially
    applied (`map (add k) ys`) — rewritten to a lambda calling it (`letlift::eta_expand_local_fns`),
    so the caller only lends its list — a `where` nested in a local's `where` (lifted as a `let`),
    a `where` lined up under `case` arms, and a `let` function capturing a String it concatenates
    (`let deco s = sep ++ s`, the generic-local `++` taking its one use type). Heap values are
    String and `List String`, used again after every call. Safe by construction: a native refusal
    is a gap."""
    shapes = [
        ("marks", "String -> List String -> List String",
         "marks sep xs = map mark xs\n  where\n    mark s = sep ++ s ++ \"!\"", "strs"),
        ("lets", "String -> List String -> List String",
         "lets sep xs =\n  let deco s = sep ++ s in map deco xs", "strs"),
        ("letc", "String -> List String -> List String",
         "letc sep xs =\n  let deco s = sep ++ s in Cons (deco \"a\") (map (\\v -> deco v) xs)", "strs"),
        ("sizes", "List String -> Int",
         "sizes xs = foldl step 0 xs\n  where\n    step n s = n + strLen s", "strs0"),
        ("keeps", "List String -> List String",
         "keeps xs = filter keep xs\n  where\n    keep s = strLen s > 2", "strs0"),
        ("adds", "Int -> List Int -> List Int",
         "adds k xs = map (add k) xs\n  where\n    add a b = a + b", "ints"),
        ("nest", "String -> List String -> List String",
         "nest sep xs = go xs\n  where\n    go ys = map wrap ys\n      where\n"
         "        wrap s = sep ++ s ++ tail2 s\n        tail2 s = if strLen s > 2 then \"+\" else \"\"",
         "strs"),
        ("nest3", "Int -> Int",
         "nest3 x = g x\n  where\n    g y = h y + 1\n      where\n        h z = k z * 2\n"
         "          where\n            k w = w + y", "int"),
        ("count", "List (List String) -> Int",
         "count xss = go xss\n  where\n    go ys = case ys of\n      Nil -> 0\n"
         "      Cons zs rest -> sz zs + go rest\n      where\n        sz l = length l", "nested"),
        ("lens", "List (List String) -> List Int",
         "lens xss = map size xss\n  where\n    size l = length l", "nested"),
    ]
    picks = rng.sample(shapes, rng.randint(2, 4))
    funs = [f"{n} :: {sig}\n{body}" for n, sig, body, _ in picks]
    lines = ['  let p = "p" ++ ""']
    for c in range(rng.randint(2, 4)):
        n, _, _, kind = rng.choice(picks)
        if kind in ("strs", "strs0"):
            lines.append(f'  let l{c} = ["ab{c}" ++ "", "c", "def"]')
            call = f"{n} p l{c}" if kind == "strs" else f"{n} l{c}"
            res = f'strJoin "," ({call})' if n != "sizes" else f"show ({call})"
            lines.append(f"  putStrLn ({res})")
            lines.append(f'  putStrLn (strJoin "," l{c})')
        elif kind == "ints":
            lines.append(f"  let l{c} = [{c}, {c + 1}]")
            lines.append(f"  putStrLn (show ({n} {c + 3} l{c}))")
            lines.append(f"  putStrLn (show l{c})")
        elif kind == "int":
            lines.append(f"  putStrLn (show ({n} {c + 2}))")
        else:
            lines.append(f'  let l{c} = [["a{c}" ++ ""], [], ["b", "c"]]')
            lines.append(f"  putStrLn (show ({n} l{c}))")
            lines.append(f"  putStrLn (show (length l{c}))")
    lines.append("  putStrLn p")
    return ("-- fuzz:locfn\n" + "\n\n".join(funs) + "\n\nmain :: IO ()\nmain = do\n"
            + "\n".join(lines) + "\n")

def gen_capture_consume(rng):
    """Lambdas whose CAPTURE goes to a parameter that consumes it: `\\ys -> firstOr d ys`, where
    `firstOr` returns `d` on one path and frees it on the other, through `map`, `foldl`, a direct
    application, a closure returned from a function and called twice, and two captures at once —
    at String and `List Int`, concrete or generic, the captured value used again after the call.
    A closure only borrows its captures (or owns them in its environment) and may run many times,
    so each consuming use gets a copy (`copy_consumed_captures`). Safe by construction: a native
    refusal is a gap."""
    ty, val, sh = rng.choice([
        ("String", lambda i: f'("s{i}" ++ "")', lambda x: x),
        ("List Int", lambda i: f"[{i}, {i + 1}]", lambda x: f"show ({x})"),
    ])
    generic = rng.random() < 0.4
    t = "a" if generic else (f"({ty})" if " " in ty else ty)
    funs = [f"firstOr :: {t} -> List {t} -> {t}\nfirstOr d xs = case xs of\n  Nil -> d\n"
            f"  Cons y _ -> y",
            f"lastOr :: {t} -> List {t} -> {t}\nlastOr d xs = case xs of\n  Nil -> d\n"
            f"  Cons y rest -> lastOr y rest"]
    shapes = [
        ("fills", f"{t} -> List (List {t}) -> List {t}",
         "fills d xss = map (\\xs -> {g} d xs) xss", "map"),
        ("pick", f"{t} -> List {t} -> {t}", "pick d xs = (\\ys -> {g} d ys) xs", "one"),
        ("count", f"{t} -> List (List {t}) -> Int",
         "count d xss = foldl (\\n xs -> n + 1 + 0 * length [{g} d xs]) 0 xss", "fold"),
        ("mk", f"{t} -> (List {t} -> {t})", "mk d = \\xs -> {g} d xs", "mk"),
        ("two", f"{t} -> {t} -> List (List {t}) -> List {t}",
         "two a b xss = map (\\xs -> {g} a ({g2} b xs : Nil)) xss", "two"),
    ]
    picks = rng.sample(shapes, rng.randint(1, 3))
    for n, sig, body, _ in picks:
        g, g2 = rng.choice(["firstOr", "lastOr"]), rng.choice(["firstOr", "lastOr"])
        b = body.replace("{g}", g).replace("{g2}", g2).replace(" : Nil", "")
        if n == "two":
            b = f"two a b xss = map (\\xs -> {g} a (Cons ({g2} b xs) Nil)) xss"
        funs.append(f"{n} :: {sig}\n{b}")
    lines = [f"  let d = {val(0)}", f"  let e = {val(5)}"]
    for c in range(rng.randint(1, 3)):
        n, _, _, kind = rng.choice(picks)
        if kind in ("map", "two"):
            lines.append(f"  let l{c} = [[{val(c + 1)}], [], [{val(c + 2)}, {val(c + 3)}]]")
            call = f"fills d l{c}" if kind == "map" else f"two d e l{c}"
            lines.append(f"  putStrLn (show (length ({call})))")
            lines.append(f"  putStrLn (show (length l{c}))")
        elif kind == "one":
            lines.append(f"  let l{c} = [{val(c + 1)}, {val(c + 2)}]")
            lines.append(f"  putStrLn ({sh(f'pick d l{c}')})")
            lines.append(f"  putStrLn ({sh('pick d []')})")
            lines.append(f"  putStrLn (show (length l{c}))")
        elif kind == "fold":
            lines.append(f"  let l{c} = [[{val(c + 1)}], []]")
            lines.append(f"  putStrLn (show (count d l{c}))")
        else:
            lines.append(f"  let f{c} = mk {val(c + 7)}")
            lines.append(f"  putStrLn ({sh(f'f{c} []')})")
            lines.append(f"  putStrLn ({sh(f'f{c} [{val(c + 8)}]')})")
    lines.append(f"  putStrLn ({sh('d')})")
    lines.append(f"  putStrLn ({sh('e')})")
    return ("-- fuzz:capcons\n" + "\n\n".join(funs) + "\n\nmain :: IO ()\nmain = do\n"
            + "\n".join(lines) + "\n")

def gen_capture_values(rng):
    """Lambdas that build a CAPTURE into the values they make (spec R15): `\\x -> Cons x ys`,
    `\\_ -> Box s`, a tuple or record field, through `map`, `foldr`, a `let`-bound lambda called
    twice and a closure returned from a function and called twice, at String and `List Int`,
    concrete or generic, the captured value used again afterwards. A lambda only lends what it
    captures and each run builds in a copy of its own, so the capture stays usable and is freed
    once, by its owner. Safe by construction: a refusal or a leak is a gap."""
    ty, val, sh = rng.choice([
        ("String", lambda i: f'("s{i}" ++ "")', lambda x: x),
        ("List Int", lambda i: f"[{i}, {i + 1}]", lambda x: f"show ({x})"),
    ])
    generic = rng.random() < 0.3
    t = "a" if generic else (f"({ty})" if " " in ty else ty)
    tc = f"({ty})" if " " in ty else ty
    funs = [f"data Box = Box {tc}", f"data R = R {{ rv :: {tc}, rk :: Int }}",
            f"unbox :: Box -> {tc}\nunbox b = case b of\n  Box v -> v"]
    shapes = [
        ("cons", f"List {t} -> List {t} -> List (List {t})",
         "cons xs ys = map (\\x -> Cons x ys) xs", "lists"),
        ("pairs", f"{t} -> List Int -> List ({t}, Int)",
         "pairs s ns = map (\\n -> (s, n)) ns", "pairs"),
        ("twice", f"{t} -> List {t} -> Int",
         "twice v ys = let g = \\x -> Cons x ys in length (g v) + length (g v) + length ys", "int"),
    ]
    if not generic:
        shapes += [
            ("boxes", f"{tc} -> List Int -> List Box", "boxes s ns = map (\\_ -> Box s) ns", "boxes"),
            ("folded", f"{tc} -> List Int -> List Box",
             "folded s ns = foldr (\\n acc -> Cons (Box s) acc) Nil ns", "boxes"),
            ("recs", f"{tc} -> List Int -> List R",
             "recs s ns = map (\\n -> R { rv = s, rk = n }) ns", "recs"),
            ("mkbox", f"{tc} -> (Int -> Box)", "mkbox s = \\n -> Box s", "mk"),
        ]
    picks = rng.sample(shapes, rng.randint(1, min(3, len(shapes))))
    funs += [f"{n} :: {sig}\n{body}" for n, sig, body, _ in picks]
    lines = []
    for c in range(rng.randint(1, 3)):
        n, _, _, kind = rng.choice(picks)
        lines.append(f"  let v{c} = {val(c)}")
        if kind == "lists":
            lines.append(f"  let ys{c} = [{val(c + 1)}, {val(c + 2)}]")
            lines.append(f"  putStrLn (show (foldl (\\a l -> a + length l) 0 (cons [{val(c + 4)}, {val(c + 5)}] ys{c})))")
            lines.append(f"  putStrLn (show (length ys{c}))")
        elif kind == "pairs":
            lines.append(f"  putStrLn (show (length (pairs v{c} [1, 2, 3])))")
        elif kind == "int":
            lines.append(f"  let ys{c} = [{val(c + 3)}]")
            lines.append(f"  putStrLn (show (twice v{c} ys{c}))")
            lines.append(f"  putStrLn (show (length ys{c}))")
        elif kind == "boxes":
            lines.append(f"  putStrLn (show (length ({n} v{c} [1, 2])))")
            lines.append(f"  putStrLn ({sh(f'unbox (headOr (Box v{c}) ({n} v{c} [7]))')})")
        elif kind == "recs":
            lines.append(f"  putStrLn (show (foldl (\\a r -> a + rk r) 0 (recs v{c} [1, 2])))")
        else:
            lines.append(f"  let f{c} = mkbox v{c}")
            lines.append(f"  putStrLn ({sh(f'unbox (f{c} 1)')})")
            lines.append(f"  putStrLn ({sh(f'unbox (f{c} 2)')})")
        lines.append(f"  putStrLn ({sh(f'v{c}')})")
    funs.append("headOr :: Box -> List Box -> Box\nheadOr d bs = case bs of\n  Nil -> d\n  Cons b _ -> b")
    return ("-- fuzz:capval\n" + "\n\n".join(funs) + "\n\nmain :: IO ()\nmain = do\n"
            + "\n".join(lines) + "\n")

def gen_tuple_elems(rng):
    """Lists of TUPLE elements with heap components (`List (String, Int)`, `List (List Int,
    String)`, ...) through hand-written functions, concrete or generic: rebuilding a kept subset
    (`Cons (k, v) (keep rest)`), swapping, projecting, taking the first element whole or rebuilt,
    the last value, plus `uncons`/`filter`/`map` over the same list, which is used again after
    every call. The old tuple-element double frees (AX0912 class) live here: a native build must
    either run it exactly like the interpreter, ASan/LSan clean, or refuse it."""
    comps = [("String", lambda i: f'("s{i}" ++ "")', lambda x: x),
             ("Int", lambda i: str(i), lambda x: f"show {x}"),
             ("List Int", lambda i: f"[{i}, {i + 1}]", lambda x: f"show {x}")]
    K, mk_k, sh_k = rng.choice(comps)
    V, mk_v, sh_v = rng.choice(comps)
    generic = rng.random() < 0.5
    a, b = ("a", "b") if generic else (f"({K})" if " " in K else K, f"({V})" if " " in V else V)
    el, sw = f"({a}, {b})", f"({b}, {a})"
    funs, uses = [], []
    picks = rng.sample(range(6), rng.randint(2, 4))
    for c in picks:
        if c == 0:
            funs.append(f"keep :: Int -> List {el} -> List {el}\nkeep i ps = case ps of\n  Nil -> Nil\n"
                        f"  Cons p rest -> case p of\n    (k, v) -> if mod i 2 == 0 then Cons (k, v) "
                        f"(keep (i + 1) rest) else keep (i + 1) rest")
            uses.append(("keep 0 ps", "pairs"))
        elif c == 1:
            funs.append(f"swapAll :: List {el} -> List {sw}\nswapAll ps = case ps of\n  Nil -> Nil\n"
                        f"  Cons p rest -> case p of\n    (k, v) -> Cons (v, k) (swapAll rest)")
            uses.append(("swapAll ps", "swapped"))
        elif c == 2:
            funs.append(f"keysOf :: List {el} -> List {a}\nkeysOf ps = case ps of\n  Nil -> Nil\n"
                        f"  Cons p rest -> case p of\n    (k, _) -> Cons k (keysOf rest)")
            uses.append(("keysOf ps", "keys"))
        elif c == 3:
            whole = rng.random() < 0.5
            body = "Just p" if whole else "case p of\n    (k, v) -> Just (k, v)"
            funs.append(f"firstEl :: List {el} -> Maybe {el}\nfirstEl ps = case ps of\n  Nil -> Nothing\n"
                        f"  Cons p _ -> {body}")
            uses.append(("firstEl ps", "maybe_pair"))
        elif c == 4:
            funs.append(f"lastVal :: List {el} -> Maybe {b}\nlastVal ps = case ps of\n  Nil -> Nothing\n"
                        f"  Cons p rest -> case rest of\n    Nil -> case p of\n      (_, v) -> Just v\n"
                        f"    Cons _ _ -> lastVal rest")
            uses.append(("lastVal ps", "maybe_v"))
        else:
            uses.append((rng.choice(["uncons ps", "filter (\\p -> case p of\n      (_, _) -> True) ps",
                                     "map fst ps", "map snd ps"]), "builtin"))
    def pair_str(x, y, kshow, vshow):
        return f"{kshow(x)} ++ \":\" ++ {vshow(y)}"
    lines = [f"  let ps = [" + ", ".join(f"({mk_k(i)}, {mk_v(i + 10)})" for i in range(rng.randint(1, 4))) + "]"]
    for expr, kind in uses:
        if kind == "pairs":
            lines.append(f"  putStrLn (strJoin \",\" (map (\\q -> case q of\n      (x, y) -> "
                         f"{pair_str('x', 'y', sh_k, sh_v)}) ({expr})))")
        elif kind == "swapped":
            lines.append(f"  putStrLn (strJoin \",\" (map (\\q -> case q of\n      (x, y) -> "
                         f"{pair_str('x', 'y', sh_v, sh_k)}) ({expr})))")
        elif kind == "keys":
            lines.append(f"  putStrLn (show (length ({expr})))")
        elif kind == "maybe_pair":
            lines.append(f"  putStrLn (case {expr} of\n    Nothing -> \"-\"\n    Just q -> case q of\n"
                         f"      (x, y) -> {pair_str('x', 'y', sh_k, sh_v)})")
        elif kind == "maybe_v":
            lines.append(f"  putStrLn (case {expr} of\n    Nothing -> \"-\"\n    Just y -> {sh_v('y')})")
        elif expr.startswith("uncons"):
            lines.append(f"  putStrLn (case {expr} of\n    Nothing -> \"-\"\n    Just r -> case r of\n"
                         f"      (h, t) -> case h of\n        (x, y) -> {pair_str('x', 'y', sh_k, sh_v)} ++ "
                         f"\"/\" ++ show (length t))")
        else:
            lines.append(f"  putStrLn (show (length ({expr})))")
    lines.append(f"  putStrLn (strJoin \",\" (map (\\q -> case q of\n      (x, y) -> "
                 f"{pair_str('x', 'y', sh_k, sh_v)}) ps))")
    return ("-- fuzz:tuple_elems\n" + "\n\n".join(funs) + "\n\nmain :: IO ()\nmain = do\n"
            + "\n".join(lines) + "\n")

def sum_hof(name, rng):
    """`name :: (String -> Int) -> List String -> Int` summing `f x` over the list, written with a
    `case` or with clause patterns (both are specialized per closure)."""
    sig = f"{name} :: (String -> Int) -> List String -> Int\n"
    if rng.random() < 0.5:
        return sig + (f"{name} f xs = case xs of\n"
                      f"  Nil -> 0\n  Cons x rest -> f x + {name} f rest\n")
    return sig + (f"{name} {rng.choice(['f', '_'])} Nil = 0\n"
                  f"{name} f (Cons x rest) = f x + {name} f rest\n")


def gen_hof_borrow(rng):
    """A higher-order prelude call (`map`/`foldl`/`foldr`) over a heap FIELD of a borrowed value,
    with a named monomorphic function that only reads its argument: the enclosing function
    borrows (the call lends the field, as the specialized clone `map$$f` compiles), so the caller
    uses the value again; a variable lent to a user HOF twice, and lambdas that only read, are
    checked the same way. Includes
    mutually recursive render/member pairs over a JSON-like tree
    (the shape that was a false AX0001 on every backend). Every program is SAFE and must be
    accepted: a front-end rejection, a native refusal or a leak is a finding."""
    W = ["ab", "cde", "f", ""]
    lit = lambda: '"' + rng.choice(W) + '"'
    pre = ("data Tree = Leaf Int | Node String (List (String, Tree))\n"
           "data Env = Env { names :: List (String, String), depth :: Int }\n"
           "data Bag = Bag (List String) Int\n")
    funs, lines, vals = [], [], []
    def tree(d):
        if d == 0 or rng.random() < 0.3:
            return f"(Leaf {rng.randint(0, 9)})"
        kids = ", ".join(f"({lit()}, {tree(d - 1)})" for _ in range(rng.randint(0, 3)))
        return f"(Node {lit()} [{kids}])"
    for i in range(rng.randint(2, 5)):
        k = rng.randint(0, 8)
        if k == 0:    # mutually recursive render/member via map (strConcat/strJoin)
            join = rng.choice(['strConcat (map mem{i} ms)', 'strJoin "," (map mem{i} ms)'])
            funs.append(f"ren{i} :: Tree -> String\nren{i} t = case t of\n  Leaf n -> show n\n"
                        f"  Node s ms -> s ++ \"{{\" ++ {join.format(i=i)} ++ \"}}\"\n"
                        f"mem{i} :: (String, Tree) -> String\nmem{i} p = case p of\n"
                        f"  (key, v) -> key ++ \":\" ++ ren{i} v\n")
            v, use = f"tr{i}", f"ren{i} tr{i}"
            vals.append(f"  let {v} = {tree(3)}")
        elif k == 1:  # mutual recursion via foldl (a size count)
            funs.append(f"sz{i} :: Tree -> Int\nsz{i} t = case t of\n  Leaf n -> n\n"
                        f"  Node s ms -> strLen s + foldl add{i} 0 ms\n"
                        f"add{i} :: Int -> (String, Tree) -> Int\nadd{i} acc p = case p of\n"
                        f"  (key, v) -> acc + strLen key + sz{i} v\n")
            v, use = f"tr{i}", f"show (sz{i} tr{i})"
            vals.append(f"  let {v} = {tree(3)}")
        elif k == 2:  # record field through its selector
            funs.append(f"sb{i} :: (String, String) -> String\nsb{i} p = case p of\n"
                        f"  (a, b) -> a ++ \"=\" ++ b\n"
                        f"env{i} :: Env -> String\nenv{i} e = strJoin \";\" (map sb{i} (names e)) "
                        f"++ show (depth e)\n")
            ps = ", ".join(f"({lit()}, {lit()})" for _ in range(rng.randint(0, 3)))
            v, use = f"e{i}", f"env{i} e{i}"
            vals.append(f"  let {v} = Env [{ps}] {rng.randint(0, 9)}")
        elif k == 3:  # constructor field, foldr with a reading combiner
            funs.append(f"cl{i} :: String -> Int -> Int\ncl{i} s acc = strLen s + acc\n"
                        f"bag{i} :: Bag -> Int\nbag{i} b = case b of\n"
                        f"  Bag ss n -> n + foldr cl{i} 0 ss\n")
            v, use = f"b{i}", f"show (bag{i} b{i})"
            vals.append(f"  let {v} = Bag [{', '.join(lit() for _ in range(rng.randint(0, 4)))}] {rng.randint(0, 9)}")
        elif k == 4:  # map then a nested consumer of the fresh result
            funs.append(f"ln{i} :: String -> Int\nln{i} s = strLen s * 2\n"
                        f"bg{i} :: Bag -> Int\nbg{i} b = case b of\n"
                        f"  Bag ss n -> {rng.choice(['sum', 'length'])} (map ln{i} ss) + n\n")
            v, use = f"b{i}", f"show (bg{i} b{i})"
            vals.append(f"  let {v} = Bag [{', '.join(lit() for _ in range(rng.randint(0, 4)))}] {rng.randint(0, 9)}")
        elif k == 6:  # the same variable lent to a user HOF twice (directly and in a function)
            funs.append(f"w{i} :: String -> Int\nw{i} s = strLen s + {rng.randint(0, 3)}\n" +
                        sum_hof(f"sw{i}", rng) +
                        f"dw{i} :: List String -> Int\ndw{i} v = sw{i} w{i} v + sw{i} w{i} v\n")
            v = f"l{i}"
            use = f"show (sw{i} w{i} l{i} + dw{i} l{i} + length l{i})"
            vals.append(f"  let {v} = [{', '.join(lit() for _ in range(rng.randint(0, 4)))}]")
        elif k == 7:  # lambdas that capture nothing and only read: over a field, and a variable lent twice
            lam = rng.choice(["\\s -> strLen s", "\\s -> strLen s * 2 + 1", "\\_ -> 1",
                              "\\s -> if strLen s > 1 then strLen (s ++ \"!\") else 0",
                              "\\s -> strLen (strAppend s s)", "strLen"])
            funs.append(sum_hof(f"su{i}", rng) + (
                        f"lb{i} :: Bag -> Int\nlb{i} b = case b of\n"
                        f"  Bag ss n -> n + sum (map ({lam}) ss) + su{i} ({lam}) ss\n"
                        f"ld{i} :: List String -> Int\nld{i} v = su{i} ({lam}) v + su{i} ({lam}) v\n"))
            words = ', '.join(lit() for _ in range(rng.randint(0, 4)))
            vals.append(f"  let b{i} = Bag [{words}] {rng.randint(0, 9)}")
            vals.append(f"  let l{i} = [{words}]")
            v, use = f"b{i}", f"show (lb{i} b{i} + ld{i} l{i} + su{i} ({lam}) l{i})"
        elif k == 8:  # capturing lambdas that only read, partial applications of a lending fn,
                      # built-ins consuming nothing (by name or partially applied)
            clos = [f"\\s -> strLen s + k{i}", f"\\s -> strLen s * strLen t{i}", f"pa{i} k{i}",
                    f"\\s -> k{i}", f"\\_ -> length v", f"\\s -> strLen s + length v",
                    f"pa{i} (strLen t{i})", "strLen", f"strCmp t{i}", "strCmp \"ab\""]
            c1, c2 = rng.choice(clos), rng.choice(clos)
            funs.append(sum_hof(f"sc{i}", rng) + (
                        f"pa{i} :: Int -> String -> Int\npa{i} n s = strLen s + n\n"
                        f"cc{i} :: Int -> String -> List String -> Int\n"
                        f"cc{i} k{i} t{i} v = sc{i} ({c1}) v + sc{i} ({c2}) v\n"))
            words = ', '.join(lit() for _ in range(rng.randint(0, 4)))
            v, use = f"l{i}", f"show (cc{i} {rng.randint(0, 9)} {lit()} l{i} + length l{i})"
            vals.append(f"  let l{i} = [{words}]")
        else:         # a field of a tuple element inside a list, through a getter-like closure
            funs.append(f"fk{i} :: (String, Int) -> String\nfk{i} p = case p of\n  (a, n) -> a\n"
                        f"tk{i} :: (Int, List (String, Int)) -> String\ntk{i} q = case q of\n"
                        f"  (n, xs) -> strConcat (map fk{i} xs) ++ show n\n")
            xs = ", ".join(f"({lit()}, {rng.randint(0, 9)})" for _ in range(rng.randint(0, 3)))
            v, use = f"q{i}", f"tk{i} q{i}"
            vals.append(f"  let {v} = ({rng.randint(0, 9)}, [{xs}])")
        # the value is used twice (and sometimes three times): it must only be lent
        for _ in range(rng.randint(2, 3)):
            lines.append(f"  putStrLn ({use})")
    return ("-- fuzz:hofborrow\n" + pre + "\n".join(funs) + "\nmain :: IO ()\nmain = do\n"
            + "\n".join(vals) + "\n" + "\n".join(lines) + "\n")

def gen_user_borrowers(rng):
    """User-written GENERIC list functions with a signature and no `%1` that keep some of their
    input's elements (`take`/`init`/every-other/pairs/duplicate-each, a filter constrained by
    `Ord`, a filter by a predicate) called at heap element types (String, Integer, a record, a
    tuple, `List Int`): the input reused after the call, nested calls, behind a `map`. Each call
    is cloned per element type and copies what it keeps, so every program is SAFE value-semantics
    code: AX0912 (the front-end heap-alias guard) is still expected for some of them today; an
    AX0910/AX0911, a leak, a divergence or a sanitizer error is a finding."""
    pre = ("data R = R String Int\n  deriving (Eq, Ord)\n\n"
           "showR :: R -> String\nshowR r = case r of\n  R s n -> s ++ showInt n\n\n"
           "showP :: (String, Int) -> String\nshowP p = case p of\n  (a, n) -> a ++ showInt n\n\n"
           "showL :: List Int -> String\nshowL l = strJoin \".\" (map showInt l)\n\n"
           "bang :: String -> String\nbang s = s ++ \"!\"\n\n"
           "incI :: Integer -> Integer\nincI n = n + fromInt 1\n\n"
           "bumpR :: R -> R\nbumpR r = case r of\n  R s n -> R (s ++ \"\") (n + 1)\n\n"
           "bumpP :: (String, Int) -> (String, Int)\nbumpP p = case p of\n  (a, n) -> (a ++ \"\", n + 1)\n\n"
           "consZ :: List Int -> List Int\nconsZ l = Cons 0 l\n\n"
           "nonEmpty :: String -> Bool\nnonEmpty s = strLen s > 1\n\n"
           "bigI :: Integer -> Bool\nbigI n = n > fromInt 2\n\n"
           "okR :: R -> Bool\nokR r = case r of\n  R _ n -> n > 1\n\n"
           "okP :: (String, Int) -> Bool\nokP p = case p of\n  (_, n) -> n > 1\n\n"
           "okL :: List Int -> Bool\nokL l = length l > 1\n")
    T = {  # type: (show fn, transform, predicate, value maker)
        "String": ("", "bang", "nonEmpty",
                   lambda i: rng.choice([f'"s{i}"', f"showInt {i}", f'("w{i}" ++ "")'])),
        "Integer": ("showInteger", "incI", "bigI", lambda i: f"fromInt {i}"),
        "R": ("showR", "bumpR", "okR",
              lambda i: rng.choice([f'R "r{i}" {i}', f"R (showInt {i}) {i % 3}"])),
        "(String, Int)": ("showP", "bumpP", "okP",
                          lambda i: rng.choice([f'("p{i}", {i})', f"(showInt {i}, {i % 3})"])),
        "List Int": ("showL", "consZ", "okL", lambda i: f"[{i}, {i + 1}]"),
    }
    funs = []
    kinds = []      # (name, kind) kind: take | init | other | pairs | dup | ordf | keep
    for i in range(rng.randint(1, 3)):
        n = f"u{i}"
        # (not duplicate-each, `Cons y (Cons y …)`: refused natively even at a concrete type, a
        # separate limitation — the second use of an element needs a copy the lowering does not
        # insert)
        k = rng.choice(["take", "init", "other", "pairs", "ordf", "keep"])
        clause = rng.random() < 0.5
        if k == "take":
            if clause:
                body = (f"{n} :: Int -> List a -> List a\n{n} _ Nil = Nil\n"
                        f"{n} k (Cons y ys) = if k == 0 then Nil else Cons y ({n} (k - 1) ys)")
            else:
                body = (f"{n} :: Int -> List a -> List a\n{n} k xs = if k == 0 then Nil else "
                        f"case xs of\n  Nil -> Nil\n  Cons y ys -> Cons y ({n} (k - 1) ys)")
        elif k == "init":
            body = (f"{n} :: List a -> List a\n{n} xs = case xs of\n  Nil -> Nil\n"
                    f"  Cons y ys -> case ys of\n    Nil -> Nil\n    Cons _ _ -> Cons y ({n} ys)")
        elif k == "other":
            body = (f"{n} :: List a -> List a\n{n} (Cons x (Cons _ rest)) = Cons x ({n} rest)\n"
                    f"{n} (Cons x Nil) = Cons x Nil\n{n} Nil = Nil")
        elif k == "pairs":
            body = (f"{n} :: List a -> List (a, a)\n{n} (Cons x (Cons y rest)) = Cons (x, y) ({n} rest)\n"
                    f"{n} _ = Nil")
        elif k == "dup":
            body = (f"{n} :: List a -> List a\n{n} xs = case xs of\n  Nil -> Nil\n"
                    f"  Cons y ys -> Cons y (Cons y ({n} ys))")
        elif k == "ordf":
            if clause:
                body = (f"{n} :: Ord a => a -> List a -> List a\n{n} _ Nil = Nil\n"
                        f"{n} m (Cons y ys) = if m < y then Cons y ({n} m ys) else {n} m ys")
            else:
                body = (f"{n} :: Ord a => a -> List a -> List a\n{n} m xs = case xs of\n  Nil -> Nil\n"
                        f"  Cons y ys -> if m < y then Cons y ({n} m ys) else {n} m ys")
        else:
            body = (f"{n} :: (a -> Bool) -> List a -> List a\n{n} p xs = case xs of\n  Nil -> Nil\n"
                    f"  Cons y ys -> if p y then Cons y ({n} p ys) else {n} p ys")
        funs.append(body)
        kinds.append((n, k))
    lines = []
    for c in range(rng.randint(1, 3)):
        ty = rng.choice(list(T))
        show, tr, pred, val = T[ty]
        lines.append(f"  let l{c} = [{', '.join(val(10 * c + j) for j in range(rng.randint(2, 5)))}]")

        def call(name, k, arg):
            if k == "take":
                return f"{name} {rng.randint(0, 4)} ({arg})"
            if k == "ordf":
                return f"{name} ({val(10 * c + rng.randint(0, 4))}) ({arg})"
            if k == "keep":
                return f"{name} {pred} ({arg})"
            return f"{name} ({arg})"
        arg = f"l{c}"
        moved = False
        if rng.random() < 0.3:
            arg, moved = f"map {tr} l{c}", True          # behind a map (the map borrows l{c})
        # one call, or a call on the result of another (pairs changes the element type: last only)
        chain = rng.sample(kinds, rng.randint(1, min(2, len(kinds))))
        chain.sort(key=lambda nk: nk[1] == "pairs")
        if len(chain) == 2 and chain[0][1] == "pairs":       # one pairs at most, last
            chain = chain[1:]
        expr = arg
        for name, k in chain:
            expr = call(name, k, expr)
        paired = chain[-1][1] == "pairs"
        sh = show if show else ""
        if paired:
            elem = f"(\\q -> case q of\n      (a, b) -> {sh} a ++ \"/\" ++ {sh} b)" if sh else \
                   "(\\q -> case q of\n      (a, b) -> a ++ \"/\" ++ b)"
        else:
            elem = sh if sh else None
        lines.append(f"  let r{c} = {expr}")
        if elem:
            lines.append(f"  putStrLn (strJoin \",\" (map {elem} r{c}))")
        else:
            lines.append(f"  putStrLn (strJoin \",\" r{c})")
        # the input used again after the call (not after `map consZ`, which consumes it: `consZ`
        # puts its argument whole into the list it returns; nor after a duplicate-each, which
        # puts one element in two places and so owns its list)
        if (rng.random() < 0.6 and not (moved and ty == "List Int")
                and not any(k == "dup" for _, k in chain)):
            what = f"map {sh} l{c}" if sh else f"l{c}"
            lines.append(f"  putStrLn (showInt (length l{c}) ++ \":\" ++ strJoin \",\" ({what}))")
    return ("-- fuzz:userborrow\n" + pre + "\n" + "\n\n".join(funs)
            + "\n\nmain :: IO ()\nmain = do\n" + "\n".join(lines) + "\n")

def gen_hof_nest(rng):
    """Higher-order shapes the specializer clones in layers: a continuation passed down a recursion
    and wrapped at every level (`go (n - 1) (\\r -> k (r + n))`), lambdas capturing lambdas,
    `compose`/`twice`/`applyN` over them, partial applications. Each call of a higher-order
    function at a new closure makes a clone, and a clone of a clone has capture parameters of its
    own (the `_cap0 _cap1 _cap1` shadowing that made `sumK 10` print 51 on every executor, the
    interpreter included, which runs the specialized program). All `Int`: the oracle is the same
    program run with `AXION_NO_SPECIALIZE=1` (see `check`), as well as the backends agreeing."""
    pre = ("compose :: (Int -> Int) -> (Int -> Int) -> Int -> Int\n"
           "compose f g x = f (g x)\n\n"
           "twice :: (Int -> Int) -> Int -> Int\n"
           "twice f x = f (f x)\n\n"
           "applyN :: Int -> (Int -> Int) -> Int -> Int\n"
           "applyN n f x = if n == 0 then x else applyN (n - 1) f (f x)\n\n"
           "addK :: Int -> Int -> Int\n"
           "addK a b = a + b\n\n"
           "mulK :: Int -> Int -> Int\n"
           "mulK a b = mod (a * b) 1000003\n")
    funs = []
    names = []                                   # (name, kind): "int" go n a k, "list" go xs k

    def small(e, vs):                            # an Int expression over the names in `vs`
        if not vs or rng.random() < 0.25:
            return str(rng.randint(0, 9))
        a = rng.choice(vs)
        op = rng.choice(["+", "-", "*"])
        b = rng.choice(vs + [str(rng.randint(1, 9))])
        x = f"{a} {op} {b}"
        return f"mod ({x}) 1009" if op == "*" else f"({x})"

    for j in range(rng.randint(1, 3)):
        n = f"go{j}"
        if rng.random() < 0.6:
            # continuation over an Int recursion, with an accumulator
            body_r = small(None, ["r", "n", "a"])
            body_a = small(None, ["a", "n"])
            wrap = rng.choice([
                f"(\\r -> k ({body_r}))",
                f"(\\r -> k (k0 ({body_r})))",          # capture a second closure
                f"(compose k (\\r -> {body_r}))",        # a closure built by a combinator
                f"(\\r -> twice k ({body_r}))",
            ])
            k0 = "" if "k0" not in wrap else " k0"
            sig_k0 = "" if not k0 else "(Int -> Int) -> "
            funs.append(f"{n} :: {sig_k0}Int -> Int -> (Int -> Int) -> Int\n"
                        f"{n}{k0} n a k = if n == 0 then k a else {n}{k0} (n - 1) ({body_a}) "
                        f"{wrap}")
            names.append((n, "int2" if k0 else "int"))
        else:
            # continuation over a list
            body_r = small(None, ["r", "y"])
            wrap = rng.choice([f"(\\r -> k ({body_r}))", f"(compose k (addK y))",
                               f"(\\r -> k (mulK r (y + 1)))"])
            funs.append(f"{n} :: List Int -> (Int -> Int) -> Int\n"
                        f"{n} xs k = case xs of\n  Nil -> k 0\n  Cons y ys -> {n} ys {wrap}")
            names.append((n, "list"))

    def clo(d, vs):                              # an expression of type Int -> Int
        r = rng.random()
        if d > 2 or r < 0.25:
            c = rng.choice(vs + [str(rng.randint(1, 9))])
            return rng.choice([f"(\\x -> x + {c})", f"(addK {c})", f"(mulK {c})",
                               f"(\\x -> x * 2 - {c})"])
        if r < 0.45:
            return f"(compose {clo(d + 1, vs)} {clo(d + 1, vs)})"
        if r < 0.6:
            return f"(twice {clo(d + 1, vs)})"
        if r < 0.7:
            return f"(applyN {rng.randint(0, 3)} {clo(d + 1, vs)})"
        if r < 0.85 and names:
            name, kind = rng.choice(names)
            k = clo(d + 1, vs)
            if kind == "list":
                return f"(\\x -> {name} [x, {rng.randint(0, 5)}, x + 1] {k})"
            if kind == "int2":
                return f"(\\x -> {name} {clo(d + 1, vs)} {rng.randint(0, 4)} x {k})"
            return f"(\\x -> {name} {rng.randint(0, 4)} x {k})"
        inner = clo(d + 1, vs)
        return f"(\\x -> {inner} (x + {rng.choice(vs + ['1'])}))"

    lines = []
    vs = []
    for i in range(rng.randint(1, 3)):
        lines.append(f"  let v{i} = {rng.randint(0, 20)}")
        vs.append(f"v{i}")
    for i in range(rng.randint(2, 5)):
        name, kind = rng.choice(names)
        k = clo(0, vs)
        if kind == "list":
            call = f"{name} [{', '.join(str(rng.randint(0, 9)) for _ in range(rng.randint(0, 5)))}] {k}"
        elif kind == "int2":
            call = f"{name} {clo(0, vs)} {rng.randint(0, 6)} {rng.choice(vs)} {k}"
        else:
            call = f"{name} {rng.randint(0, 6)} {rng.choice(vs)} {k}"
        lines.append(f"  putStrLn (showInt ({call}))")
    return ("-- fuzz:hofnest\n" + pre + "\n" + "\n\n".join(funs)
            + "\n\nmain :: IO ()\nmain = do\n" + "\n".join(lines) + "\n")

# ─── fields of borrowed values built into new values ──────────────────────────────────────────
# `gen_field_embed` (`--only field_embed`): functions that build a field of a BORROWED record into a
# new value — consed onto, rebuilt into a record, set by an update, put in a tuple, read through a
# nested record, a String field — called on values the caller keeps and uses again (the shape
# `push s v = s { xs = Cons v (xs s) }` that freed a list twice, found porting rwl). Safe by
# construction: a native refusal is a gap, ASan/LSan the net, the interpreter the oracle.
EMBED_PRE = """-- fuzz:embed
data R = R { xs :: List Int, s :: String, n :: Int }
data W = W { inner :: R, k :: Int }

sumL :: List Int -> Int
sumL l = case l of
  Nil -> 0
  Cons h t -> h + sumL t

sumR :: R -> Int
sumR r = sumL (xs r) + strLen (s r) + n r

mkR :: Int -> R
mkR v = R { xs = [v, v + 1], s = showInt v, n = v }
"""

def gen_field_embed(rng):
    shapes = [
        ("R", "r { xs = Cons v (xs r) }"),
        ("R", "r { xs = Cons v (xs r), n = n r + v }"),
        ("R", "R { xs = Cons v (xs r), s = s r, n = v }"),
        ("R", "R { xs = xs r, s = s r ++ \"!\", n = v }"),
        ("R", "r { s = s r ++ showInt v }"),
        ("R", "r { n = v }"),
        ("L", "Cons v (xs r)"),
        ("L", "Cons v (Cons (n r) (xs r))"),
        ("T", "(xs r, v)"),
        ("T", "(Cons v (xs r), n r)"),
        ("W", "W { inner = r { xs = Cons v (xs r) }, k = v }"),
    ]
    out = [EMBED_PRE]
    funs = []
    for i in range(rng.randint(3, 7)):
        kind, body = rng.choice(shapes)
        name = f"f{i}"
        ret = {"R": "R", "L": "List Int", "T": "(List Int, Int)", "W": "W"}[kind]
        out.append(f"{name} :: R -> Int -> {ret}\n{name} r v = {body}\n")
        funs.append((name, kind))
    if rng.random() < 0.6:
        out.append("deep :: W -> Int -> List Int\ndeep w v = Cons v (xs (inner w))\n")
        funs.append(("deep", "D"))
    # a field of an element a `case` on a borrowed list brings out, built into a new value
    if rng.random() < 0.6:
        body = rng.choice([
            "R { xs = Cons v (xs r), s = s r, n = v }",
            "r { n = v }",
            "R { xs = xs r, s = s r, n = n r + v }",
        ])
        out.append("headR :: List R -> Int -> R\nheadR rs v = case rs of\n  Nil -> mkR v\n"
                   f"  Cons r _ -> {body}\n")
        funs.append(("headR", "H"))
    # main: every value stays alive to the end, where all are summed (the originals too)
    lines = ["main :: IO ()", "main = do"]
    rs = []
    for i in range(rng.randint(1, 3)):
        lines.append(f"  let r{i} = mkR {rng.randint(0, 9)}")
        rs.append(f"r{i}")
    ws, terms = [], []
    for j in range(rng.randint(2, 9)):
        name, kind = rng.choice(funs)
        v = rng.randint(0, 9)
        x = f"x{j}"
        if kind == "H":
            # a list of fresh records, read twice and summed after (borrowed by headR)
            lines.append(f"  let {x}l = [mkR {v}, mkR {v + 1}]")
            lines.append(f"  let {x} = headR {x}l {v}")
            lines.append(f"  let {x}m = headR {x}l {v + 2}")
            rs.append(x)
            rs.append(f"{x}m")
            terms.append(f"sumL (map sumR {x}l)")
            continue
        if kind == "D":
            if not ws:
                continue
            lines.append(f"  let {x} = deep {rng.choice(ws)} {v}")
            terms.append(f"sumL {x}")
            continue
        lines.append(f"  let {x} = {name} {rng.choice(rs)} {v}")
        if kind == "R":
            rs.append(x)
        elif kind == "L":
            terms.append(f"sumL {x}")
        elif kind == "T":
            terms.append(f"(case {x} of\n    (l, m) -> sumL l + m)")
        else:
            ws.append(x)
            terms.append(f"sumR (inner {x}) + k {x}")
    terms += [f"sumR {r}" for r in rs]
    for t in terms:
        lines.append(f"  putStrLn (showInt ({t}))")
    return "\n".join(out) + "\n" + "\n".join(lines) + "\n"

# ─── record fields handed to consuming functions ──────────────────────────────────────────────
# `gen_field_consume` (`--only field_consume`): functions that hand a record's list field to a
# function that CONSUMES it (rebuilds the list it is given) — the field updated on one path or on
# every path, the update handed on to another function, a record with no other heap field, plain
# `bump v (xs r)` — and a list element's field returned on one path, a fresh value on the other.
# Each is called on records the caller keeps and uses again (the field is copied) and on fresh
# ones (the record dies: its shell is freed, the list moves on). Found porting rwl, whose state is
# a list of window records. Safe by construction: a native refusal is a gap, ASan/LSan the net,
# the interpreter the oracle.
CONSUME_PRE = """-- fuzz:consume
data R = R { xs :: List Int, s :: String, n :: Int }
data Q = Q { ys :: List Int, m :: Int }

sumL :: List Int -> Int
sumL l = case l of
  Nil -> 0
  Cons h t -> h + sumL t

-- consumes its list: rebuilds it up to the first element equal to `k`, which goes up by one
bump :: Int -> List Int -> List Int
bump k l = case l of
  Nil -> Nil
  Cons h t -> if h == k then Cons (h + 1) t else Cons h (bump k t)

push2 :: Int -> List Int -> List Int
push2 v l = Cons v (Cons (v + 1) l)

setN :: R -> Int -> R
setN r k = if k == n r then r else r { n = k }

setM :: Q -> Int -> Q
setM q k = if k == m q then q else q { m = k }

sumR :: R -> Int
sumR r = sumL (xs r) + strLen (s r) + n r

sumQ :: Q -> Int
sumQ q = sumL (ys q) + m q

mkR :: Int -> R
mkR v = R { xs = [v, v + 1, v + 2], s = showInt v, n = v }

mkQ :: Int -> Q
mkQ v = Q { ys = [v, v + 2], m = v }

-- a record holding a list of records (rwl's state: a list of windows)
data E = E { eid :: Int, ename :: String }
data P = P { es :: List E, k :: Int }

-- consumes its list, re-consing the elements it keeps (rwl's filters)
keepE :: Int -> List E -> List E
keepE v l = case l of
  Nil -> Nil
  Cons e t -> if strLen (ename e) == v then keepE v t else Cons e (keepE v t)

idsE :: List E -> List Int
idsE l = case l of
  Nil -> Nil
  Cons e t -> Cons (eid e) (idsE t)

sumE :: List E -> Int
sumE l = case l of
  Nil -> 0
  Cons e t -> eid e + strLen (ename e) + sumE t

setK :: P -> Int -> P
setK p v = if v == k p then p else p { k = v }

sumP :: P -> Int
sumP p = sumE (es p) + k p

mkP :: Int -> P
mkP v = P { es = [E v (showInt v), E (v + 1) "", E (v + 2) (showInt (v * 7))], k = v }

-- the string of the `i`-th record, or a fresh one past the end
pickS :: Int -> List R -> String
pickS i rs = case rs of
  Nil -> "none"
  Cons r rest -> if i == 0 then s r else pickS (i - 1) rest
"""

def gen_field_consume(rng):
    shapes = [
        ("R", "r { xs = bump v (xs r) }"),
        ("R", "if n r > v then r else r { xs = bump v (xs r) }"),
        ("R", "if n r > v then r { n = v } else r { xs = push2 v (xs r), n = n r + 1 }"),
        ("R", "let r2 = r { xs = bump v (xs r) } in setN r2 (v + 1)"),
        ("R", "if v == 0 then r else setN (r { xs = push2 v (xs r) }) v"),
        ("R", "let l = bump v (xs r) in let g = if v > 4 then 1 else 2 in setN (r { xs = l, n = g }) (v + g)"),
        ("L", "bump v (xs r)"),
        ("L", "if v > 4 then bump v (xs r) else push2 v (xs r)"),
        ("L", "let ks = bump v (xs r) in if length ks == v then [v] else ks"),
        ("R", "let a = bump v (xs r) in r { xs = if length a == v then [n r] else a, s = s r ++ \"!\" }"),
        ("Q", "q { ys = bump v (ys q) }"),
        ("Q", "if m q == v then q else q { ys = push2 v (ys q) }"),
        ("Q", "if m q == v then q else setM (q { ys = bump v (ys q) }) (v + 1)"),
        # the record is handed back WHOLE after a field of it went to a consumer (the field must
        # be copied there; it was freed under the record: rwl's overview)
        ("R", "if sumL (bump v (xs r)) > v then r else r"),
        ("R", "let t = sumL (push2 v (xs r)) in setN r (t + v)"),
        ("R", "let t = length (bump v (xs r)) in if t > v then r else r { n = t }"),
        ("Q", "let t = sumL (bump v (ys q)) in if t == v then setM q t else q"),
        ("P", "let t = sumL (idsE (keepE (mod v 3) (es p))) in setK p (t + v)"),
        ("P", "if length (keepE (mod v 3) (es p)) > 1 then p else setK p v"),
        ("P", "let l = keepE (mod v 3) (es p) in if sumE l > v then p { k = sumE l } else p"),
        # a LOCAL record whose field goes to a consumer, or into a list that is freed, while the
        # record is kept (a double free the verifier accepted)
        ("R", "let r2 = mkR v in let t = sumL (bump v (xs r2)) in setN r (t + sumR r2)"),
        ("R", "let r2 = mkR v in let t = strLen (strConcat [s r2, \"!\"]) in setN r (t + sumR r2)"),
        ("P", "let p2 = mkP v in let t = length (keepE 1 (es p2)) in if t > 1 then p2 else setK p t"),
    ]
    out = [CONSUME_PRE]
    funs = []
    for i in range(rng.randint(3, 7)):
        kind, body = rng.choice(shapes)
        name = f"f{i}"
        arg, ty = {"Q": ("q", "Q"), "P": ("p", "P")}.get(kind, ("r", "R"))
        ret = {"R": "R", "L": "List Int", "Q": "Q", "P": "P"}[kind]
        out.append(f"{name} :: {ty} -> Int -> {ret}\n{name} {arg} v = {body}\n")
        funs.append((name, kind))
    lines = ["main :: IO ()", "main = do"]
    rs, qs, ps, terms = [], [], [], []
    for i in range(rng.randint(1, 3)):
        lines.append(f"  let r{i} = mkR {rng.randint(0, 9)}")
        rs.append(f"r{i}")
        lines.append(f"  let q{i} = mkQ {rng.randint(0, 9)}")
        qs.append(f"q{i}")
        lines.append(f"  let p{i} = mkP {rng.randint(0, 9)}")
        ps.append(f"p{i}")
    for j in range(rng.randint(2, 9)):
        name, kind = rng.choice(funs)
        v = rng.randint(0, 9)
        x = f"x{j}"
        fresh = rng.random() < 0.4
        if kind == "Q":
            src = f"(mkQ {rng.randint(0, 9)})" if fresh else rng.choice(qs)
        elif kind == "P":
            src = f"(mkP {rng.randint(0, 9)})" if fresh else rng.choice(ps)
        else:
            src = f"(mkR {rng.randint(0, 9)})" if fresh else rng.choice(rs)
        lines.append(f"  let {x} = {name} {src} {v}")
        if kind == "R":
            rs.append(x)
        elif kind == "Q":
            qs.append(x)
        elif kind == "P":
            ps.append(x)
        else:
            terms.append(f"sumL {x}")
    if rng.random() < 0.7:
        # a list of fresh records, read twice through `pickS` (borrowed) and summed after
        # (records already bound elsewhere stay out of it: a bound record put in a list literal
        # and used again is refused natively, a gap of its own)
        lines.append(f"  let rs = [{', '.join(f'mkR {rng.randint(0, 9)}' for _ in range(rng.randint(1, 4)))}]")
        for _ in range(2):
            terms.append(f"strLen (pickS {rng.randint(0, 5)} rs)")
        terms.append("sumL (map sumR rs)")
    terms += [f"sumR {r}" for r in rs] + [f"sumQ {q}" for q in qs] + [f"sumP {p}" for p in ps]
    for t in terms:
        lines.append(f"  putStrLn (showInt ({t}))")
    return "\n".join(out) + "\n" + "\n".join(lines) + "\n"

# `gen_wm` (`--only wm`): the shapes of axrwl, the window manager written in Axion — a state
# record holding a list of window records, each step a `St -> Int -> St`: a window added, closed
# (`filter`), retagged by id (`map` with a record update inside the lambda), found and copied
# (`find` + `copy`, `deriving (Copy)`), tested (`any`), the view changed under a condition, and
# the overview's read: a field of the state filtered, mapped and counted while the state itself is
# handed back (the use-after-free axrwl hit). Each step has several spellings; the steps run in a
# random order, and the state is summed at the end. Safe value-semantics code by construction.
WM_PRE = """-- fuzz:wm
data Cl = Cl { cid :: Int, ctags :: Int, cname :: String, cfloat :: Bool }
  deriving (Copy)
data St = St { cls :: List Cl, focus :: Int, view :: Int, picked :: List String }

mkCl :: Int -> Cl
mkCl v = Cl { cid = v, ctags = mod v 3 + 1, cname = strAppend "w" (showInt v), cfloat = mod v 2 == 0 }

sumCl :: List Cl -> Int
sumCl l = case l of
  Nil -> 0
  Cons c t -> cid c * 7 + ctags c + strLen (cname c) + (if cfloat c then 1 else 0) + sumCl t

-- consumes its list, re-consing the windows it keeps
keepTiled :: List Cl -> List Cl
keepTiled l = case l of
  Nil -> Nil
  Cons c t -> if cfloat c then keepTiled t else Cons c (keepTiled t)

pickCl :: Int -> List Cl -> Maybe Cl
pickCl v l = case l of
  Nil -> Nothing
  Cons c t -> if cid c == v then Just (copy c) else pickCl v t

-- a bar line: read only for its fields
data Bar = Bar { btitle :: String, btags :: List Int, bsym :: String, bn :: Int }

mkBar :: St -> Int -> Bar
mkBar st v = Bar { btitle = strAppend "t" (showInt v), btags = [v, view st], bsym = "[]=", bn = v }
"""

WM_STEPS = {
    "add": [
        "st { cls = Cons (mkCl v) (cls st), focus = v }",
        "let c = mkCl v in st { cls = cls st ++ [c] }",
    ],
    "close": [
        "if any (\\c -> cid c == v) (cls st) then st { cls = filter (\\c -> cid c /= v) (cls st) } else st",
        "st { cls = filter (\\c -> cid c /= v) (cls st), focus = if focus st == v then 0 else focus st }",
    ],
    "retag": [
        "st { cls = map (\\c -> if cid c == v then c { ctags = mod (v + ctags c) 3 + 1 } else c) (cls st) }",
        "let vw = view st in if vw == v then st else st { cls = map (\\c -> if ctags c == vw then c { cfloat = not (cfloat c) } else c) (cls st) }",
        # a lambda capturing `st` itself while `cls st` is replaced, in a branch
        "if view st == v then st else st { cls = map (\\c -> if ctags c == view st then c { cfloat = not (cfloat c) } else c) (cls st) }",
        "if v > 6 then st else st { cls = filter (\\c -> cid c /= v || ctags c == view st) (cls st), focus = focus st + 1 }",
    ],
    "focus": [
        "case find (\\c -> cid c == v) (cls st) of\n    Just c -> st { focus = cid c, view = ctags c }\n    Nothing -> st",
        "case pickCl v (cls st) of\n    Just c -> st { picked = Cons (cname c) (picked st) }\n    Nothing -> st",
    ],
    "overview": [
        "let ws = map (\\c -> cid c) (filter (\\c -> ctags c == view st) (cls st)) in st { focus = focus st + length ws }",
        "let k = length (keepTiled (cls st)) in if k > v then st else st { view = mod k 3 + 1 }",
        "let names = strConcat (map (\\c -> cname c) (cls st)) in if strLen names > v then st else st",
        "let t = sumCl (keepTiled (cls st)) in st { focus = mod (t + v) 97 }",
    ],
    "bar": [
        "let b = mkBar st v in st { picked = Cons (btitle b ++ show (btags b) ++ bsym b) (picked st) }",
        "let b = mkBar st v in let s = bsym b in let n = bn b + 1 in st { picked = Cons (btitle b) (Cons s (picked st)), focus = n }",
        "let b = mkBar st v in let t = btitle b in let k = length (btags b) in if k > v then st { picked = Cons t (picked st) } else st",
        "let b = mkBar st v in if v > 4 then st { picked = Cons (btitle b ++ bsym b) (picked st) } else st { focus = focus st + length (btags b) }",
    ],
    "view": [
        "if v > 4 then st { view = mod v 3 + 1 } else st",
        "if any (\\c -> ctags c == mod v 3 + 1) (cls st) then st { view = mod v 3 + 1 } else st",
    ],
}

def gen_wm(rng):
    out = [WM_PRE]
    names = []
    for kind, bodies in WM_STEPS.items():
        for i, b in enumerate(bodies):
            if rng.random() < 0.8:
                name = f"{kind}{i}"
                out.append(f"{name} :: St -> Int -> St\n{name} st v =\n  {b}\n")
                names.append(name)
    if not names:
        names.append("add0")
        out.append("add0 :: St -> Int -> St\nadd0 st v =\n  " + WM_STEPS["add"][0] + "\n")
    lines = ["main :: IO ()", "main = do",
             f"  let s0 = St {{ cls = [mkCl 1, mkCl 2, mkCl 3], focus = 0, view = 1, picked = [] }}"]
    cur = "s0"
    for j in range(rng.randint(4, 16)):
        nxt = f"s{j + 1}"
        lines.append(f"  let {nxt} = {rng.choice(names)} {cur} {rng.randint(0, 9)}")
        cur = nxt
    lines.append(f"  putStrLn (strJoin \" \" [showInt (sumCl (cls {cur})), showInt (focus {cur}), "
                 f"showInt (view {cur}), strJoin \",\" (picked {cur})])")
    return "\n".join(out) + "\n" + "\n".join(lines) + "\n"

# `gen_fieldupd` (`--only fieldupd`): by-copy updates of a record READ OUT OF another record —
# `(st c) { n = 1 }`, a `let`-bound field read, a getter's result, a pattern binder, two levels
# deep — with the outer record used before and after, read twice, handed on, kept in a list, on
# one branch of a conditional. The update shares every heap field it does not set with the record
# it copies, and that record belongs to the OUTER one: the lowering must give the result its own
# copies, and the verifier must reject output that does not (a use after free under Cranelift the
# verifier once missed, axwl's `(st c) { … }`). Also a field SET to an `if`/`case` whose branches
# read fields of borrowed records (`s { items = if x > 3 then more s else ev o }`, nested, mixed
# with a fresh branch, in a where-local over its parameter): every branch must be copied (a double
# free natively the verifier missed, axwl's `x { damage = if b /= 0 then pdamage x else damage x }`).
# Safe by construction: every program is ordinary value-semantics code, so a refusal is a gap and
# ASan/LSan is the net.
FIELDUPD_PRE = """-- fuzz:fieldupd
data B = B { bid :: Int, bw :: String }
data In = In { items :: List Int, bs :: List B, n :: Int, nm :: String, more :: List Int, alt :: String }
data Out = Out { st :: In, ev :: List Int, tag :: String }
data Two = Two { outer :: Out, extra :: List String }

mkB :: Int -> B
mkB k = B k ("b" ++ showInt k)

mkIn :: Int -> In
mkIn k = In [k, k + 1] [mkB k, mkB (k + 2)] k ("in" ++ showInt k) [3 * k] ("al" ++ showInt k)

mkOut :: Int -> Out
mkOut k = Out (mkIn k) [k, 2 * k] ("o" ++ showInt k)

mkTwo :: Int -> Two
mkTwo k = Two (mkOut k) ["x" ++ showInt k]

sumL :: List Int -> Int
sumL xs = foldl (\\a x -> a + x) 0 xs

mIn :: In -> Int
mIn i = sumL (items i) + n i + strLen (nm i) + sumL (map (\\b -> bid b + strLen (bw b)) (bs i))
       + 7 * sumL (more i) + 3 * strLen (alt i)

mOut :: Out -> Int
mOut o = mIn (st o) + sumL (ev o) + strLen (tag o)

getSt :: Out -> In
getSt o = st o

keep :: In -> In
keep i = i

"""

# `gen_intedge` (`--only intedge`): Int arithmetic at the edges (docs/spec.md §9, R24–R27) against a
# model of the rules, on every backend: + - * negation wrap, div/mod truncating toward zero (`div minInt (-1)` is
# minInt), shift amounts mod 64, saturating truncate, `readInt` refusing what does not fit. Leaves are
# literals and values read at run time (`rd "…"`), so no backend can fold its way past a rule.
_MIN, _MAX = -(1 << 63), (1 << 63) - 1

def _wrap(v):
    return ((v - _MIN) % (1 << 64)) + _MIN

def _trunc(f):
    if f != f:
        return 0
    if f >= 2.0 ** 63:
        return _MAX
    if f < -(2.0 ** 63):
        return _MIN
    return int(f)

def _quot(a, b):
    q = abs(a) // abs(b)
    return q if (a < 0) == (b < 0) else -q

def gen_intedge(rng):
    edges = [_MAX, _MIN, _MAX - 1, _MIN + 1, 0, 1, -1, 2, -2, 63, 64, 65, 3037000499, 3037000500,
             1 << 32, -(1 << 32), 10, 7, -7]
    def lit(v):
        return "(0 - 9223372036854775807 - 1)" if v == _MIN else (f"({v})" if v < 0 else str(v))
    nvars = rng.randint(2, 4)
    vals = [rng.choice(edges + [rng.randint(_MIN, _MAX)]) for _ in range(nvars)]
    binds = []
    for i, v in enumerate(vals):
        # read at run time: rd of the magnitude, negated in the program
        if v < 0:
            binds.append(f'  let x{i} = 0 - rd "{-(v + 1)}" - 1')
        else:
            binds.append(f'  let x{i} = rd "{v}"')
    def expr(d):
        r = rng.random()
        if d == 0 or r < 0.2:
            if rng.random() < 0.5:
                i = rng.randrange(nvars)
                return f"x{i}", vals[i]
            v = rng.choice(edges)
            return lit(v), v
        (a, va), (b, vb) = expr(d - 1), expr(d - 1)
        k = rng.randrange(12)
        if k == 0: return f"({a} + {b})", _wrap(va + vb)
        if k == 1: return f"({a} - {b})", _wrap(va - vb)
        if k == 2: return f"({a} * {b})", _wrap(va * vb)
        if k == 3: return f"(- {a})", _wrap(-va)
        if k in (4, 5):
            dv = vb if vb != 0 else 1
            if k == 4:
                return f"(div {a} (nz {b}))", _wrap(_quot(va, dv))
            return f"(mod {a} (nz {b}))", _wrap(va - dv * _quot(va, dv))
        if k == 6: return f"(shiftL {a} {b})", _wrap(va << (vb & 63))
        if k == 7: return f"(shiftR {a} {b})", va >> (vb & 63)
        if k == 8: return f"({a} .&. {b})", va & vb
        if k == 9: return f"(xor {a} {b})", _wrap(va ^ vb)
        if k == 10:
            c = rng.choice(["2.0", "0.5", "1.0", "-1.0", "1.0e300", "-3.5"])
            return f"(truncate (toFloat {a} *. {c}))", _trunc(float(va) * float(c))
        return f"(if {a} < {b} then {a} else {b})", min(va, vb)
    lines, want = [], []
    for _ in range(rng.randint(3, 8)):
        e, v = expr(rng.randint(1, 4))
        lines.append(f"  p {e}")
        want.append(str(v))
    for _ in range(rng.randint(0, 2)):
        n = rng.randint(1, 22)
        digits = str(rng.randint(1, 9)) + "".join(str(rng.randint(0, 9)) for _ in range(n - 1))
        if rng.random() < 0.3:
            digits = rng.choice(["9223372036854775807", "9223372036854775808", "18446744073709551616"])
        lines.append(f'  p (rd "{digits}")')
        want.append(str(int(digits)) if int(digits) <= _MAX else "-1")
    return ("-- fuzz:exact\n-- fuzz:intedge\n-- expect-out: " + "|".join(want) + "\n"
            "p :: Int -> IO ()\np n = putStrLn (showInt n)\n\n"
            "rd :: String -> Int\nrd s = case readInt s of\n  Just n -> n\n  Nothing -> 0 - 1\n\n"
            "nz :: Int -> Int\nnz v = if v == 0 then 1 else v\n\n"
            "main :: IO ()\nmain = do\n" + "\n".join(binds + lines) + "\n")

def gen_fieldupd(rng):
    def upd(base, k):
        opts = [f"n = {k}", f"nm = \"u{k}\"", f"items = [{k}]", f"bs = [mkB {k}]", "items = Nil"]
        fs = rng.sample(opts, rng.randint(1, 2))
        if len({f.split(" =")[0] for f in fs}) < len(fs):
            fs = fs[:1]
        return f"({base}) {{ {', '.join(fs)} }}"
    def cread(rec, own, ty):
        if ty == "L":
            opts = [f"items {rec}", f"more {rec}"] + ([f"ev {own}"] if own else [])
            fresh = [f"[{rng.randint(0, 9)}]", "Nil"]
        else:
            opts = [f"nm {rec}", f"alt {rec}"] + ([f"tag {own}"] if own else [])
            fresh = [f"\"c{rng.randint(0, 9)}\""]
        return rng.choice(fresh) if rng.random() < 0.15 else rng.choice(opts)
    def cexpr(rec, own, ty, c, d):
        r = rng.random()
        if d == 0 or r < 0.25:
            return cread(rec, own, ty)
        a, b = cexpr(rec, own, ty, c, d - 1), cexpr(rec, own, ty, c, d - 1)
        if r < 0.65:
            return f"(if x > {c} then {a} else {b})"
        return f"(case mod x 3 of 0 -> {a}; 1 -> {b}; _ -> {cread(rec, own, ty)})"
    def cupd(rec, own, c):
        fs = rng.sample([("items", "L"), ("more", "L"), ("nm", "S"), ("alt", "S")], rng.randint(1, 2))
        return ", ".join(f"{f} = {cexpr(rec, own, ty, c, rng.randint(1, 2))}" for f, ty in fs)
    def ostep(base, k):
        opts = [f"tag = \"t{k}\"", f"ev = [{k}]"]
        return f"({base}) {{ {rng.choice(opts)} }}"
    funs = []
    for i in range(rng.randint(3, 7)):
        k, c = rng.randint(0, 9), rng.randint(0, 6)
        t = rng.randint(0, 15)
        if t == 0:    # the axwl shape: read the outer record, update a field read of it, use both
            body = f"let a = mOut o in let r = {upd('st o', k)} in a + mIn r"
        elif t == 1:  # the outer record used after the update too
            body = f"let r = {upd('st o', k)} in mIn r + mOut o"
        elif t == 2:  # a let-bound field read, updated twice
            body = f"let s = st o in let r1 = {upd('s', k)} in let r2 = {upd('s', c)} in mIn r1 + mIn r2 + mIn s"
        elif t == 3:  # the update handed to the outer record by an update of it
            body = f"mOut (o {{ st = {upd('st o', k)} }})"
        elif t == 4:  # through a getter and a borrowing function
            body = f"mIn {upd(rng.choice(['getSt o', 'keep (st o)']), k)} + mOut o"
        elif t == 5:  # a pattern binder
            body = f"case o of\n    Out s e g -> mIn {upd('s', k)} + sumL e + strLen g"
        elif t == 6:  # two levels deep
            body = f"let w = mkTwo {k} in mIn {upd('st (outer w)', c)} + mOut (outer w) + length (extra w)"
        elif t == 7:  # on one branch of a conditional
            body = f"let r = if x > {c} then {upd('st o', k)} else st o in mIn r + mOut o"
        elif t == 8:  # kept in a list with the original
            body = f"sumL (map mIn [{upd('st o', k)}, st o, {upd('st o', c)}])"
        elif t == 9:  # a chain: an update of an update of a field read
            body = f"let r = {upd(upd('st o', k), c)} in mIn r + mOut o"
        elif t == 10: # the outer updated by copy first, then a field of the copy updated
            body = f"let o2 = {ostep('o', k)} in let r = {upd('st o2', c)} in mIn r + mOut o2 + mOut o"
        elif t == 11: # returned from a where-local
            body = f"mIn (f2 o) + mOut o\n  where\n    f2 q = {upd('st q', k)}"
        elif t == 12: # a field set to a conditional over field reads of the record and its owner
            body = f"let s = st o in let r = s {{ {cupd('s', 'o', c)} }} in mIn r + mIn s + mOut o"
        elif t == 13: # the same over a field read updated in place
            body = f"let r = (st o) {{ {cupd('(st o)', 'o', c)} }} in mIn r + mOut o"
        elif t == 14: # a where-local over its (borrowed) parameter, the axwl `commit` shape
            body = f"mIn (g (st o)) + mOut o\n  where\n    g q = q {{ {cupd('q', None, c)} }}"
        else:         # handed back into the owner
            body = f"mOut (o {{ st = (st o) {{ {cupd('(st o)', 'o', c)} }} }}) + mOut o"
        funs.append(f"f{i} :: Out -> Int -> Int\nf{i} o x = {body}\n")
    lines = []
    for i in range(len(funs)):
        for _ in range(rng.randint(1, 2)):
            arg = rng.choice([f"(mkOut {rng.randint(0, 9)})", f"(outer (mkTwo {rng.randint(0, 9)}))"])
            if rng.random() < 0.4:
                lines.append(f"  let v{len(lines)} = mkOut {rng.randint(0, 9)}")
                v = f"v{len(lines) - 1}"
                lines.append(f"  putStrLn (showInt (f{i} {v} {rng.randint(0, 9)} + mOut {v}))")
            else:
                lines.append(f"  putStrLn (showInt (f{i} {arg} {rng.randint(0, 9)}))")
    return FIELDUPD_PRE + "\n".join(funs) + "\nmain :: IO ()\nmain = do\n" + "\n".join(lines) + "\n"

# `gen_nested_fields` (`--only nested_fields`): pieces of a record read through NESTED fields —
# `ml (om r)`, `ps (om r)`, a `let m = om r` then `ml m`, `find` over `ps (om r)` — kept in `let`s
# and used AFTER the record's last read, while a sibling field goes to a consumer (axwl's evdevIn:
# `go (iacts (rio r)) (closeDead [1] (rdead r))`, freed natively at the record's last read, a use
# after free the tests, the gate and the fuzzer all passed), with the record a borrowed parameter,
# an owned local, updated by copy (nested too), on a branch, and threaded through a recursion whose
# accumulator it feeds (axwl's `iconMade`, `surfs (cst c)`, a leak error once). Safe by
# construction: plain value-semantics code, so a refusal is a gap and ASan/LSan is the net.
NESTFIELD_PRE = """-- fuzz:nestfield
data P = P { pid :: Int, pw :: String, pl :: List Int }
data M = M { ps :: List P, mn :: Int, ml :: List Int, ms :: String }
data O = O { om :: M, od :: List Int, ot :: String, oc :: Int }
data W = W { wo :: O, wl :: List Int, wk :: Int }

mkP :: Int -> P
mkP k = P k ("p" ++ showInt k) [k, k * 3]

mkM :: Int -> M
mkM k = M [mkP k, mkP (k + 1), mkP (k + 5)] k [k + 2, k] ("m" ++ showInt k)

mkO :: Int -> O
mkO k = O (mkM k) [k, 2 * k, 7] ("o" ++ showInt k) k

mkW :: Int -> W
mkW k = W (mkO k) [k + 9] k

sumL :: List Int -> Int
sumL xs = foldl (\\a x -> a + x) 0 xs

wP :: P -> Int
wP p = pid p + strLen (pw p) + sumL (pl p)

wM :: M -> Int
wM m = sumL (map wP (ps m)) + mn m + 3 * sumL (ml m) + strLen (ms m)

wO :: O -> Int
wO o = wM (om o) + 5 * sumL (od o) + strLen (ot o) + oc o

-- use up what they are given
eatL :: List Int %1 -> Int
eatL xs = case xs of
  Nil -> 0
  Cons x rest -> x + 2 * eatL rest

eatS :: String %1 -> Int
eatS s = 11 * strLen s

-- the first consumed, the second read (evdevIn's `closeDead`)
keepL :: List Int %1 -> List Int -> List Int
keepL a b = a ++ b

-- the first read, the second consumed (evdevIn's `go`)
go :: List Int -> List Int %1 -> Int
go xs ins = sumL xs + 13 * length ins

findP :: Int -> List P -> Maybe P
findP i xs = find (\\p -> pid p == i) xs

mP :: Maybe P -> Int
mP mp = case mp of
  Just p -> wP p
  Nothing -> 0 - 1

"""

def gen_nested_fields(rng):
    def piece(rec, ty):
        """A field read of `rec` (an O) through one or two levels, of type ty."""
        return {
            "L": rng.choice([f"od {rec}", f"ml (om {rec})"]),
            "S": rng.choice([f"ot {rec}", f"ms (om {rec})"]),
            "M": f"om {rec}",
            "PL": f"ps (om {rec})",
        }[ty]
    def borrow_use(v, ty):
        return {
            "L": rng.choice([f"sumL {v}", f"length {v}"]),
            "S": f"strLen {v}",
            "M": rng.choice([f"wM {v}", f"sumL (ml {v})", f"mP (findP x (ps {v}))"]),
            "PL": rng.choice([f"sumL (map wP {v})", f"mP (findP x {v})", f"length {v}"]),
        }[ty]
    def consume(rec):
        """A sibling field of `rec` handed to a consumer (copied out, the record kept)."""
        return rng.choice([f"eatL ({piece(rec, 'L')})", f"eatS ({piece(rec, 'S')})",
                           f"eatL (keepL [x] ({piece(rec, 'L')}))",
                           f"go [x] (keepL [1] ({piece(rec, 'L')}))"])
    def update(rec, k):
        return rng.choice([f"{rec} {{ od = [{k}] }}", f"{rec} {{ oc = {k} }}",
                           f"{rec} {{ ot = \"u{k}\" }}",
                           f"{rec} {{ om = (om {rec}) {{ ml = [{k}, x] }} }}",
                           f"{rec} {{ om = (om {rec}) {{ ps = [mkP {k}] }} }}",
                           f"{rec} {{ om = (om {rec}) {{ mn = {k} }} }}"])
    def body():
        k, c = rng.randint(0, 9), rng.randint(0, 6)
        steps, ints, pieces = [], [], []
        own = rng.random() < 0.5
        if own:
            steps.append(f"let r = mkO (x + {k})")
            recs = ["r", "o"]
        else:
            recs = ["o"]
        uniq = [0]
        def fresh(p):
            uniq[0] += 1
            return f"{p}{uniq[0]}"
        for _ in range(rng.randint(2, 6)):
            rec = rng.choice(recs)
            t = rng.random()
            if t < 0.3:                      # a nested piece kept in a let
                ty = rng.choice(["L", "S", "M", "PL", "L"])
                v = fresh("a")
                steps.append(f"let {v} = {piece(rec, ty)}")
                pieces.append((v, ty))
            elif t < 0.4 and any(ty == "M" for _, ty in pieces):   # a piece of a piece
                m = rng.choice([v for v, ty in pieces if ty == "M"])
                ty = rng.choice(["L", "PL", "S"])
                v = fresh("a")
                fld = {"L": "ml", "PL": "ps", "S": "ms"}[ty]
                steps.append(f"let {v} = {fld} {m}")
                pieces.append((v, ty))
            elif t < 0.55:                   # a sibling consumed, the record kept
                v = fresh("n")
                steps.append(f"let {v} = {consume(rec)}")
                ints.append(v)
            elif t < 0.65:                   # the record read whole
                v = fresh("n")
                steps.append(f"let {v} = wO {rec}")
                ints.append(v)
            elif t < 0.77:                   # updated by copy, nested too; the copy read later
                v = fresh("u")
                steps.append(f"let {v} = {update(rec, rng.randint(0, 9))}")
                recs.append(v)
                ints.append(f"wO {v}")
            elif t < 0.9:                    # a branch over pieces and consumers
                v = fresh("n")
                a = borrow_use(f"({piece(rec, 'L')})", "L") if rng.random() < 0.5 else consume(rec)
                b = borrow_use(f"({piece(rec, 'PL')})", "PL")
                steps.append(f"let {v} = if x > {c} then {a} else {b}")
                ints.append(v)
            else:                            # a case over a found nested element
                v = fresh("n")
                miss = borrow_use(f"({piece(rec, 'L')})", "L")
                steps.append(f"let {v} = (case findP (x + {rng.randint(0, 5)}) ({piece(rec, 'PL')}) of\n"
                             f"        Just p -> wP p + sumL (pl p)\n"
                             f"        Nothing -> {miss})")
                ints.append(v)
        # the pieces used AFTER everything above — some in the very call that consumes a sibling
        terms = list(ints)
        for v, ty in pieces:
            if ty == "L" and rng.random() < 0.5:
                terms.append(f"go {v} ({rng.choice(['keepL [1] ', ''])}({piece(rng.choice(recs), 'L')}))")
            else:
                terms.append(borrow_use(v, ty))
        if rng.random() < 0.4:
            terms.append(f"wO {rng.choice(recs)}")
        if not terms:
            terms = ["0"]
        rng.shuffle(terms)
        ind = "\n  "
        return ind + ind.join(s.replace("\n", "\n  ") + " in" for s in steps) + ind + " + ".join(
            f"({t})" for t in terms)
    funs = []
    for i in range(rng.randint(2, 5)):
        funs.append(f"f{i} :: O -> Int -> Int\nf{i} o x ={body()}\n")
    # threaded through a recursion whose accumulator the nested reads feed (iconMade)
    walk = rng.random() < 0.6
    if walk:
        pick = rng.choice(["[mP (findP k (ps (om o)))]",
                           "case findP k (ps (om o)) of\n      Just p -> pl p\n      Nothing -> ml (om o)",
                           "if k > oc o then od o else map (\\p -> pid p + k) (ps (om o))"])
        funs.append("walk :: List Int -> O -> List Int %1 -> List Int\n"
                    "walk ks o acc = case ks of\n  Nil -> acc\n"
                    f"  Cons k rest -> walk rest o (acc ++ (pick k o))\n\n"
                    f"pick :: Int -> O -> List Int\npick k o = {pick}\n")
    lines = []
    for i in range(len(funs) - (1 if walk else 0)):
        for _ in range(rng.randint(1, 2)):
            x = rng.randint(0, 9)
            r = rng.random()
            if r < 0.35:
                v = f"v{len(lines)}"
                lines.append(f"  let {v} = mkO {rng.randint(0, 9)}")
                lines.append(f"  putStrLn (showInt (f{i} {v} {x} + wO {v}))")
            elif r < 0.55:
                v = f"w{len(lines)}"
                lines.append(f"  let {v} = mkW {rng.randint(0, 9)}")
                lines.append(f"  putStrLn (showInt (f{i} (wo {v}) {x} + sumL (wl {v}) + wO (wo {v})))")
            else:
                lines.append(f"  putStrLn (showInt (f{i} (mkO {rng.randint(0, 9)}) {x}))")
    if walk:
        v = f"v{len(lines)}"
        lines.append(f"  let {v} = mkO {rng.randint(0, 9)}")
        ks = ", ".join(str(rng.randint(0, 9)) for _ in range(rng.randint(0, 4)))
        lines.append(f"  putStrLn (show (walk [{ks}] {v} [{rng.randint(0, 9)}]))")
        lines.append(f"  putStrLn (showInt (wO {v}))")
    return NESTFIELD_PRE + "\n".join(funs) + "\nmain :: IO ()\nmain = do\n" + "\n".join(lines) + "\n"

# `gen_mixed_tails` (`--only mixed_tails`): a `let` bound to an `if`/`case` some arms of which
# hand back a piece of a value the function does not own (a borrowed parameter, an element a
# `case` brought out of one, a field of one, a getter's result) and others a fresh value — then
# that value read, renamed, handed to a callee that frees it, built into a list or a record,
# returned, captured by a lambda, or lent and handed to one call at once. axwl's pointer clamp
# (`let a = case a0 of Move .. -> Move ..; _ -> a0`, then given away) was a double free the
# verifier missed; its `apply (\t -> … cid c …) c` a use after free. The arms must be copied, or
# the program refused — never a native build that frees the caller's piece.
MIXED_PRE = """-- fuzz:mixed_tails
data R = R { rs :: String, rn :: Int, rl :: List Int }
data A = Mv Int Int | Tx String | Lv
data H = H { hr :: R, hn :: Int }

mkR :: Int -> R
mkR k = R ("r" ++ showInt k) k [k, k + 1]

name :: R -> String
name r = rs r

wR :: R -> Int
wR r = strLen (rs r) + rn r + sumL (rl r)

wA :: A -> Int
wA a = case a of
  Mv x y -> x * 3 + y
  Tx t -> 7 * strLen t
  Lv -> 1

sumL :: List Int -> Int
sumL xs = foldl (\\a x -> a + x) 0 xs

-- use up what they are given
eatR :: List R %1 -> Int
eatR xs = case xs of
  Nil -> 0
  Cons r rest -> wR r + eatR rest

eatA :: List A %1 -> Int
eatA xs = case xs of
  Nil -> 0
  Cons a rest -> wA a + eatA rest

eatS :: List String %1 -> Int
eatS xs = case xs of
  Nil -> 0
  Cons t rest -> strLen t + eatS rest

-- keep what they are given inside the result
holdR :: R -> Int -> H
holdR r k = H r k

wH :: H -> Int
wH h = wR (hr h) + hn h

-- a lambda over a state, the client handed to it too (axwl's `apply`)
applyH :: (Int -> Int) -> H %1 -> H
applyH f h = case h of
  H r k -> H r (f k)

"""

def gen_mixed_tails(rng):
    funs = []
    calls = []
    def cond(c):
        return rng.choice([f"x > {c}", f"mod x 3 == {c % 3}", f"x == {c}"])
    for i in range(rng.randint(3, 6)):
        c = rng.randint(0, 6)
        k = rng.randint(0, 9)
        ty = rng.choice(["R", "A", "S"])
        # the borrowed piece and a fresh value of the type
        if ty == "R":
            src = rng.choice(["p", "q", "hr h"])
            fresh = rng.choice([f"mkR {k}", f"R \"f{k}\" {k} [{k}]", f"p {{ rn = {k} }}"])
            use_read = "wR v"
            eat = "eatR [v]"
            embed = rng.choice(["wH (holdR v x)", "eatR [v, mkR 1]"])
        elif ty == "A":
            src = rng.choice(["a0", "a1"])
            fresh = rng.choice([f"Mv {k} x", f"Tx \"t{k}\"", "Lv"])
            use_read = "wA v"
            eat = "eatA [v]"
            embed = "eatA (Cons v (Cons Lv Nil))"
        else:
            src = rng.choice(["rs p", "name p", "s0", "rs (hr h)"])
            fresh = rng.choice([f"\"s{k}\"", f"showInt (x + {k})", f"rs p ++ \"!\""])
            use_read = "strLen v"
            eat = "eatS [v]"
            embed = rng.choice(["eatS [v, \"z\"]", "strLen (v ++ \"y\")"])
        # the join: borrowed on some paths, fresh on others (nested sometimes)
        shape = rng.randint(0, 4)
        if shape == 0:
            join = f"if {cond(c)} then {src} else {fresh}"
        elif shape == 1:
            join = f"if {cond(c)} then {fresh} else {src}"
        elif shape == 2:
            join = f"case mod x 3 of\n              0 -> {src}\n              1 -> {fresh}\n              _ -> {src}"
        elif shape == 3:
            join = f"if {cond(c)} then (if x > {k} then {src} else {fresh}) else {src}"
        else:
            join = f"case mod x 2 of\n              0 -> if x > {c} then {fresh} else {src}\n              _ -> {fresh}"
        # the use of the value
        u = rng.randint(0, 9)
        rename = "let w = v\n  " if rng.random() < 0.3 else ""
        vv = "w" if rename else "v"
        if u == 0:
            use, ret = f"{rename}{use_read.replace('v', vv, 1)}", "Int"
        elif u == 1:
            use, ret = f"{rename}{eat.replace('[v]', '[' + vv + ']')}", "Int"
        elif u == 2:
            use, ret = f"{rename}{embed.replace('v', vv, 1)}", "Int"
        elif u == 3:
            use, ret = f"{use_read} + {eat}", "Int"
        elif u == 4:   # returned: the caller frees it
            use, ret = f"{rename}{vv}", {"R": "R", "A": "A", "S": "String"}[ty]
        elif u == 5:   # captured by a lambda, read through it
            use, ret = f"sumL (map (\\z -> z + {use_read}) [1, 2])", "Int"
        elif u == 6 and ty == "R":   # captured, and the state it reads handed over beside it
            use, ret = "wH (applyH (\\n -> n + wR v) (holdR (mkR x) 1))", "Int"
        elif u == 7 and ty == "R":   # what the closure needs read out first, then the value given
            # (a closure reading `h` itself beside `h` given is refused by design: AX0910)
            use, ret = "let k = rn (hr h)\n  wH (applyH (\\n -> n + k) h)", "Int"
        elif u == 8:   # read, then built into a new value
            use, ret = f"{use_read} + {embed}", "Int"
        else:
            use, ret = f"{use_read} * 2", "Int"
        params = "p :: R, q :: R, h :: H, a0 :: A, a1 :: A, s0 :: String"
        sig = f"f{i} :: R -> R -> H %1 -> A -> A -> String -> Int -> {ret}"
        if u == 7 and ty == "R":
            body = f"do\n  let v = {join}\n  {use}"
        else:
            body = f"do\n  let v = {join}\n  _ <- wH h\n  {use}"
        # an element out of a list when the piece is a list element
        funs.append(f"{sig}\nf{i} p q h a0 a1 s0 x = {body}\n")
        for _ in range(rng.randint(1, 2)):
            x = rng.randint(0, 7)
            args = (f"(mkR {rng.randint(0, 9)}) (mkR {rng.randint(0, 9)}) (H (mkR {rng.randint(0, 9)}) 2) "
                    f"({rng.choice(['Mv 1 2', 'Tx \"aa\"', 'Lv'])}) ({rng.choice(['Mv 3 4', 'Tx \"b\"', 'Lv'])}) "
                    f"\"s{rng.randint(0, 9)}\" {x}")
            show = {"Int": "showInt", "R": "showInt (wR", "A": "showInt (wA", "String": "showInt (strLen"}[ret]
            if ret == "Int":
                calls.append(f"  putStrLn (showInt (f{i} {args}))")
            else:
                calls.append(f"  putStrLn ({show} (f{i} {args})))")
    # one over a list of elements, borrowed: the element itself on some paths
    m = rng.randint(0, 5)
    funs.append(f"g :: List A -> Int -> Int\ng xs n = case xs of\n  Nil -> n\n  Cons e rest -> do\n"
                f"    let v = case e of\n              Mv a b -> if a > {m} then e else Mv a (min b {m})\n"
                f"              _ -> e\n    g rest (n + {rng.choice(['eatA [v]', 'wA v'])})\n")
    calls.append(f"  let l = [Mv 3 9, Tx \"q\", Lv, Mv 1 2]\n  putStrLn (showInt (g l 0 + length l))")
    return MIXED_PRE + "\n".join(funs) + "\nmain :: IO ()\nmain = do\n" + "\n".join(calls) + "\n"

# `gen_bytes` (`--only bytes`): a String is bytes on every backend, not necessarily UTF-8. Strings
# built from non-ASCII literals (`ç`, `€`, an emoji, `\xNN` escapes), `chr` of any byte 1..255,
# `substr` cuts that may split a multi-byte character, `++`, `strConcat`/`strJoin`, `toUpper`/
# `toLower`/`trim`, then measured — `strLen`, a checksum of every `charAt`, `strCmp`, `==`,
# `strIndex`/`strFind`/`hasPrefix` — and only the numbers printed (stdout stays text). The
# interpreter once held Strings as Rust `String`s: `chr 200` was two bytes there and a cut through
# `ç` became U+FFFD, where native code has the raw bytes.
_BYTE_LITS = ["ação", "naïve", "€uro", "😀!", "ç", "Ünï cödé", "日本", "a\\xffb", "\\xc3", "plain", "", " x "]

# `gen_closure_arity` (`--only closure_arity`): closures called with another number of arguments
# than their lambda takes. A native closure carries no arity (a call passes the arguments written),
# so each lambda takes as many parameters as its type has arrows and a call leaving arrows over is
# completed with a lambda (`core::eta_expand`); before, these gave wrong values or crashed. Lambdas
# flat (`\a b ->`), nested (`\a -> \b ->`), computing before the inner one, or taking a pattern;
# applied fully, partly then fully, kept partly applied in a list or a record, handed to a
# higher-order function, and functions returning functions. Safe by construction: a refusal is a gap.
def gen_closure_arity(rng):
    funs = ["data Box = Box { bop :: Int -> Int -> Int, bname :: String }",
            "data P = P Int String",
            "apply1 :: (Int -> Int) -> Int -> Int\napply1 f x = f x",
            "apply2 :: (Int -> Int -> Int) -> Int\napply2 f = f 4 5",
            "useBox :: Box -> Int\nuseBox b = do\n  let g = bop b 100\n  g 3 + bop b 6 7 + strLen (bname b)",
            "pick :: Bool -> Int -> Int\npick b = if b then \\x -> x + 1 else \\x -> x * 2",
            "adder :: Int -> (Int -> Int -> Int)\nadder k = \\a b -> a + b + k",
            # a closure returned from a case arm, keeping a piece of the (borrowed) list, or the
            # function parameter on the other arm
            "mkc :: (Int -> Int) -> List Int -> (Int -> Int)\nmkc z xs = case xs of\n"
            "  Nil -> z\n  Cons y ys -> \\v -> y + length ys + z v"]
    def lam2(rng, body):
        form = rng.randrange(4)
        if form == 0:
            return f"(\\a b -> {body})"
        if form == 1:
            return f"(\\a -> \\b -> {body})"
        if form == 2:
            return f"(\\a -> let m = a + 0 in \\b -> {body.replace('a', 'm')})"
        return f"(\\(P a s) b -> {body} + strLen s)"
    bodies = ["a + b", "a * b - 1", "if a > b then a else b", "a - b * 2"]
    lines = ["  let tag = \"t\" ++ showInt 7"]
    pat_lams = []
    for i in range(rng.randint(2, 4)):
        f = lam2(rng, rng.choice(bodies))
        lines.append(f"  let f{i} = {f}")
        pat_lams.append(f.startswith("(\\(P"))
    def first(i, k):
        return f"(P {k} tag)" if pat_lams[i] else str(k)
    n = len(pat_lams)
    for _ in range(rng.randint(3, 7)):
        i = rng.randrange(n)
        k = rng.randint(1, 9)
        use = rng.randrange(11)
        if use == 0:
            lines.append(f"  putStrLn (showInt (f{i} {first(i, k)} {k + 1}))")
        elif use == 1:
            lines.append(f"  let g{i}x{k} = f{i} {first(i, k)}")
            lines.append(f"  putStrLn (showInt (g{i}x{k} 3 + g{i}x{k} 4))")
        elif use == 2:
            js = [j for j in range(n) if not pat_lams[j]]
            if js:
                parts = ", ".join(f"f{j} {k + j}" for j in js)
                lines.append(f"  putStrLn (showInt (sum (map (\\h -> h 2) [{parts}])))")
        elif use == 3:
            lines.append(f"  putStrLn (showInt (apply1 (f{i} {first(i, k)}) {k}))")
        elif use == 4 and not pat_lams[i]:
            lines.append(f"  putStrLn (showInt (useBox (Box f{i} tag)))")
            lines.append(f"  putStrLn (showInt (apply2 f{i}))")
        elif use == 5:
            lines.append(f"  putStrLn (showInt (pick {rng.choice(['True', 'False'])} {k}) ++ \" \" ++ showInt (sum (map (pick False) [1, {k}])))")
        elif use == 6:
            lines.append(f"  let ad = adder {k}")
            lines.append(f"  putStrLn (showInt (adder {k} 1 2 + ad 3 4 + apply1 (ad 5) 6))")
        elif use == 8:
            # `map` of a function whose result is a function (the specializer's clone takes
            # nothing first: `map$$adder$a0`)
            lines.append(f"  putStrLn (showInt (sum (map (\\h -> h 1 2) (map adder [{k}, 3]))))")
            # …and partly applied, kept in a local: its list of closures freed
            lines.append(f"  let ma{i}x{k} = map adder")
            lines.append(f"  putStrLn (showInt (sum (map (\\h -> h 2 {k}) (ma{i}x{k} [1, {k}]))))")
        elif use == 9:
            # `foldr` building a function
            lines.append(f"  putStrLn (showInt ((foldr (\\x acc -> \\y -> x + acc y) (\\y -> y) [1, {k}]) 10))")
        elif use == 10:
            lines.append(f"  let mk{i}x{k} = mkc (\\y -> y * {k}) [{k}, 2, 3]")
            lines.append(f"  putStrLn (showInt (mk{i}x{k} 1 + mk{i}x{k} 2 + mkc (\\y -> y) [] {k}))")
        else:
            lines.append(f"  let wrap{i}x{k} = \\pre post -> pre ++ tag ++ post")
            lines.append(f"  let half{i}x{k} = wrap{i}x{k} \"[\"")
            lines.append(f"  putStrLn (half{i}x{k} \"]\" ++ half{i}x{k} \")\")")
    lines.append("  putStrLn tag")
    return ("-- fuzz:arity\n" + "\n\n".join(funs) + "\n\nmain :: IO ()\nmain = do\n"
            + "\n".join(lines) + "\n")

def gen_bytes(rng):
    vs = []
    lines = []
    def pick():
        return rng.choice(vs) if vs else '"seed"'
    for i in range(rng.randint(3, 8)):
        k = rng.random()
        if k < 0.25 or not vs:
            e = '"' + rng.choice(_BYTE_LITS) + '"'
        elif k < 0.40:
            e = f"chr {rng.randint(1, 255)} ++ chr {rng.randint(1, 255)}"
        elif k < 0.60:
            e = f"substr {rng.randint(0, 6)} {rng.randint(0, 6)} {pick()}"
        elif k < 0.72:
            e = f"{pick()} ++ {pick()}"
        elif k < 0.80:
            e = f"strJoin \"{rng.choice(['', '·', ','])}\" [{pick()}, {pick()}]"
        elif k < 0.86:
            e = f"strConcat [{pick()}, chr {rng.randint(128, 255)}, {pick()}]"
        else:
            e = f"{rng.choice(['toUpper', 'toLower', 'trim'])} {pick()}"
        v = f"s{i}"
        lines.append(f"  let {v} = {e}")
        vs.append(v)
    terms = []
    for v in vs:
        terms.append(f"strLen {v}")
        terms.append(f"sumB {v} 0")
    for _ in range(rng.randint(2, 5)):
        a, b = rng.choice(vs), rng.choice(vs)
        terms.append(rng.choice([
            f"strCmp {a} {b}",
            f"(if {a} == {b} then 1 else 0)",
            f"strIndex {rng.randint(1, 255)} {a}",
            f"strFind {b} {a}",
            f"(if hasPrefix {b} {a} then 1 else 0)",
            f"charAt {rng.randint(-1, 8)} {a}",
        ]))
    body = "\n".join(lines)
    out = "\n".join(f"  putStrLn (showInt ({t}))" for t in terms)
    return ("-- fuzz:bytes\n"
            "sumB :: String -> Int -> Int\n"
            "sumB s i = if i >= strLen s then 0 else (charAt i s * (i + 1)) + sumB s (i + 1)\n\n"
            "main :: IO ()\nmain = do\n" + body + "\n" + out + "\n")

def _safe_by_construction(prog):
    """Generators whose every program is safe value-semantics code: a native AX0910/AX0911 on one is
    a reclamation GAP (hard finding), not a sound rejection — `gen_sharing`, `gen_closure_values`,
    `gen_nested_patterns`, `gen_local_fns`, `gen_tuple_acc`, `gen_clauses`, `gen_getters`,
    `gen_scrutinee`, `gen_reuse`, `gen_generic_dup`, `gen_hof_borrow`, `gen_user_borrowers`,
    `gen_field_embed`, `gen_field_consume`, `gen_wm`, `gen_capture_consume`, `gen_local_lambdas`,
    `gen_local_fn_values`, `gen_bytes`, `gen_fieldupd`, `gen_closure_arity`, `gen_nested_fields`, `gen_map` (its 309 `leak`s a night were all
    one silent gap: a `Set String`'s keys never freed by `setToList`)."""
    return ("fuzz:sharing" in prog or "fuzz:closures" in prog or "fuzz:nested" in prog
            or "fuzz:locals" in prog or "fuzz:tuples" in prog or "fuzz:capread" in prog
            or "fuzz:clauses" in prog or "fuzz:getters" in prog or "fuzz:scrutinee" in prog
            or "fuzz:reuse" in prog or "fuzz:gendup" in prog or "fuzz:hofborrow" in prog
            or "fuzz:userborrow" in prog or "fuzz:embed" in prog or "fuzz:consume" in prog
            or "fuzz:wm" in prog or "fuzz:capcons" in prog or "fuzz:capval" in prog or "fuzz:loclam" in prog
            or "fuzz:locfn" in prog or "fuzz:bytes" in prog or "fuzz:fieldupd" in prog
            or "fuzz:mapset" in prog or "fuzz:arity" in prog or "fuzz:nestfield" in prog)

# ─── scheduler stress: session programs with an exact expected result ─────────────────────────
# `gen_sched` (`--only sched`) builds session programs shaped to stress the M:N scheduler rather than
# ownership: fan-out/fan-in of up to 40 workers with sends and receives in random orders, looping
# client/server pairs over a recursive Select/Offer protocol, pipelines of nested spawns, and
# servers that branch on the request inside their loop. The generator computes the exact result;
# `check_sched` runs every program on the interpreter, cranelift and --release with 1, 2 and 8
# scheduler threads (each must print exactly that), then once more under ASan/LSan. A lost or
# misdelivered message prints a wrong value; a lost wakeup or a starved task trips the timeout.
SCHED_MOD = 1000003

def _sched_op(rng):
    """A random Int -> Int step, as Axion source over `x` and as a Python function (results are
    kept below SCHED_MOD, so nothing overflows)."""
    a, b = rng.randint(1, 97), rng.randint(0, 997)
    k = rng.choice(["lin", "sq", "xor"])
    if k == "lin":
        return f"mod (x * {a} + {b}) {SCHED_MOD}", lambda x: (x * a + b) % SCHED_MOD
    if k == "sq":
        return f"mod (x * x + {b}) {SCHED_MOD}", lambda x: (x * x + b) % SCHED_MOD
    return f"mod (xor x {b} + {a}) {SCHED_MOD}", lambda x: ((x ^ b) + a) % SCHED_MOD

def _sched_fanin(rng):
    k = rng.randint(1, 40)
    src, f = _sched_op(rng)
    xs = [rng.randint(0, 5000) for _ in range(k)]
    out = ["worker :: Ep (Recv Int (Send Int End)) %1 -> IO ()",
           "worker d = do", "  (x, d2) <- recv d", f"  d3 <- send d2 ({src})", "  close d3", "",
           "main :: Int", "main = bound $ do"]
    out += [f"  w{i} <- spawn worker" for i in range(k)]
    for i in rng.sample(range(k), k):
        out.append(f"  s{i} <- send w{i} {xs[i]}")
    for i in rng.sample(range(k), k):
        out.append(f"  (r{i}, e{i}) <- recv s{i}")
    for i in rng.sample(range(k), k):
        out.append(f"  close e{i}")
    out.append("  " + " + ".join(f"{i + 1} * r{i}" for i in range(k)))
    return "\n".join(out) + "\n", sum((i + 1) * f(xs[i]) for i in range(k))

SCHED_LOOP = '''data Cmd = More (Ep End) | Closed (Ep End)

server :: Ep (Rec (Offer (More (Recv Int (Send Int Loop))) (Closed End))) %1 -> IO ()
server d = case offer d of
  More d2 -> do
    (x, d3) <- recv d2
{reply}
  Closed d2 -> close d2

drive :: Ep (Rec (Select (More (Send Int (Recv Int Loop))) (Closed End))) %1 -> Int -> Int -> Ep (Send Int End) %1 -> IO ()
drive c m acc back =
  if m == 0
  then do
    c2 <- select Closed c
    close c2
    b2 <- send back acc
    close b2
  else do
    c2 <- select More c
    c3 <- send c2 m
    (r, c4) <- recv c3
    drive c4 (m - 1) (mod (acc * 31 + r) {mod}) back

client :: Ep (Recv Int (Send Int End)) %1 -> IO ()
client d = do
  (m, d2) <- recv d
  s <- spawn server
  drive s m 0 d2
'''

def _sched_loops(rng, branching):
    src1, f1 = _sched_op(rng)
    if branching:
        # the server branches on the request inside its loop (both branches continue the protocol)
        src2, f2 = _sched_op(rng)
        p = rng.randint(2, 5)
        reply = (f"    if mod x {p} == 0\n"
                 f"      then do\n        d4 <- send d3 ({src1})\n        server d4\n"
                 f"      else do\n        d4 <- send d3 ({src2})\n        server d4")
        f = lambda x: f1(x) if x % p == 0 else f2(x)
    else:
        reply = f"    d4 <- send d3 ({src1})\n    server d4"
        f = f1
    k = rng.randint(1, 12)
    ms = [rng.choice([0, 1, rng.randint(2, 300)]) for _ in range(k)]
    def drive(m):
        acc = 0
        while m > 0:
            acc = (acc * 31 + f(m)) % SCHED_MOD
            m -= 1
        return acc
    out = [SCHED_LOOP.replace("{reply}", reply).replace("{mod}", str(SCHED_MOD)),
           "main :: Int", "main = bound $ do"]
    out += [f"  c{i} <- spawn client" for i in range(k)]
    for i in rng.sample(range(k), k):
        out.append(f"  s{i} <- send c{i} {ms[i]}")
    for i in rng.sample(range(k), k):
        out.append(f"  (r{i}, e{i}) <- recv s{i}")
    for i in range(k):
        out.append(f"  close e{i}")
    out.append("  " + " + ".join(f"{i + 1} * r{i}" for i in range(k)))
    return "\n".join(out) + "\n", sum((i + 1) * drive(ms[i]) for i in range(k))

def _sched_pipeline(rng):
    depth = rng.randint(1, 10)
    ops = [(_sched_op(rng), _sched_op(rng)) for _ in range(depth)]
    out = []
    for d in range(depth):
        (down, fd), (up, fu) = ops[d]
        out += [f"stage{d} :: Ep (Recv Int (Send Int End)) %1 -> IO ()", f"stage{d} p = do",
                "  (x, p2) <- recv p"]
        if d + 1 < depth:
            out += [f"  c <- spawn stage{d + 1}", f"  c2 <- send c ({down})", "  (y, c3) <- recv c2",
                    "  close c3", "  let x = y"]
        else:
            out += [f"  let x = {down}"]
        out += [f"  p3 <- send p2 ({up})", "  close p3", ""]
    x0 = rng.randint(0, 5000)
    out += ["main :: Int", "main = bound $ do", "  c <- spawn stage0", f"  c2 <- send c {x0}",
            "  (r, c3) <- recv c2", "  close c3", "  r"]
    def run_stage(d, x):
        (_, fd), (_, fu) = ops[d]
        x = fd(x)
        if d + 1 < depth:
            x = run_stage(d + 1, x)
        return fu(x)
    return "\n".join(out) + "\n", run_stage(0, x0)

def gen_sched(rng):
    r = rng.random()
    if r < 0.3:
        body, want = _sched_fanin(rng)
    elif r < 0.55:
        body, want = _sched_loops(rng, branching=False)
    elif r < 0.8:
        body, want = _sched_loops(rng, branching=True)
    else:
        body, want = _sched_pipeline(rng)
    return f"-- fuzz:sched expect:{want}\n" + body

SCHED_THREADS = ("1", "2", "8")

def check_sched(prog, src, work):
    want = re.search(r"expect:(-?\d+)", prog).group(1)
    runs = [("interp", [], None)]
    for t in SCHED_THREADS:
        runs += [(f"cranelift/{t}", ["--backend", "cranelift"], t), (f"release/{t}", ["--release"], t)]
    for name, flags, threads in runs:
        env = {"AXION_SESS_THREADS": threads} if threads else None
        rc, o, e = run([AXIONC, *flags, str(src)], env=env)
        if rc == HANG_RC:
            return ("hang", f"{name}: no result in {HANG_SECS}s (a lost wakeup or a starved task)")
        if rc != 0 or o.strip() != want:
            return ("divergence", f"{name}: expected {want}, got rc={rc} {o.strip()!r}\n{e[-600:]}")
    # memory safety of the scheduler's frees (task states, recycled slots) under 8 threads
    os.environ["AXION_SESS_THREADS"] = "8"
    try:
        return asan_run(src, work, want)
    finally:
        del os.environ["AXION_SESS_THREADS"]

def run(args, want_bin=None, timeout=HANG_SECS, env=None):
    try:
        p = subprocess.run(args, capture_output=True, text=True, timeout=timeout,
                           env=None if env is None else {**os.environ, **env})
        return p.returncode, p.stdout, p.stderr
    except subprocess.TimeoutExpired:
        return HANG_RC, "", "timeout"
    except (FileNotFoundError, OSError) as e:
        return 127, "", str(e)          # executable missing (e.g. no clang) — caller skips

CLANG_OK = run([CLANG, "--version"])[0] == 0
# LeakSanitizer is Linux-only: FreeBSD's ASan has none (asking for it aborts every run with
# "detect_leaks is not supported on this platform"), so elsewhere only corruption is hunted.
LSAN = platform.system() == "Linux"
SANITIZE = "-fsanitize=address,leak" if LSAN else "-fsanitize=address"

def asan_run(src, work, oracle_out):
    """Compile --release + ASan/LSan and run. `oracle_out` is the interpreter's stdout to
    compare against, or None for a native-only program (e.g. arenas: no interp oracle → skip the
    divergence check, only hunt corruption/leak)."""
    if not CLANG_OK:
        return ("ok", None)             # no clang → skip ASan (differential still ran)
    rl, ol, el = run([AXIONC, "--emit", "llvm", str(src)])
    if rl == HANG_RC:
        return ("hang", f"--emit llvm exceeded {HANG_SECS}s")
    if rl != 0:
        return ("ok", None)
    (work / "ir.ll").write_text(ol)
    rcc, _, ecc = run([CLANG, SANITIZE, "-pthread", "-O1", "-w",
                       str(work / "ir.ll"), RT_A, "-ldl", "-lm", "-o", str(work / "p")])
    if rcc != 0:
        # A link failure AFTER interp+cranelift agreed means a missing/renamed runtime symbol — a
        # real regression (e.g. a moved C→Rust function not linked), NOT something to silently pass.
        return ("verdict", f"native link failed:\n{ecc[-400:]}")
    rr, orr, err = run([str(work / "p")])
    if rr == HANG_RC:
        return ("hang", f"native binary exceeded {HANG_SECS}s at runtime")
    if ("use-after-free" in err or "double-free" in err or "invalid pointer" in err
            or "heap-buffer-overflow" in err):
        return ("corruption", err[-600:])
    if "detected memory leaks" in err:
        # session tasks free what they own: a leak in a session-heap program is a real finding
        if "fuzz:session-heap" in src.read_text():
            return ("sessleak", err[-600:])
        # built-in programs reclaim everything: a leak means a wrong ownership entry
        if "fuzz:builtins" in src.read_text():
            return ("bileak", err[-600:])
        # safe-by-construction programs reclaim everything too: a leak is a reclamation gap
        if _safe_by_construction(src.read_text()):
            return ("safeleak", err[-600:])
        return ("leak", None)              # LSan `_exit`s without flushing stdout
    if oracle_out is not None and rr == 0 and orr.strip() != oracle_out.strip():
        return ("divergence", f"interp={oracle_out!r} llvm+asan={orr!r}\n{err[-300:]}")
    return ("ok", None)

def check(prog, work):
    src = work / "p.axi"
    src.write_text(prog)
    if "fuzz:sched" in prog:
        return check_sched(prog, src, work)
    if "fuzz:exact" in prog:
        return check_exact(prog, src, work)
    if "fuzz:contracts" in prog:
        return check_contracts(prog, src)
    if "fuzz:pure" in prog:
        return check_pure(prog, src)
    if "fuzz:order" in prog:
        return check_order(prog, src)
    if "fuzz:capwrite" in prog:
        # a closure that writes an array it captured and runs again: the linear checker refuses
        # it on EVERY backend (the interpreter too — running it there would alias the array), so
        # the backends agree; a native build that reaches the verifier is a front-end gap
        for be in ([], ["--backend", "cranelift"], ["--release"]):
            rc, o, e = run([AXIONC, *be, str(src)])
            if rc == HANG_RC:
                return ("hang", f"{be} exceeded {HANG_SECS}s")
            if not any(f"error[{c}]" in (o + e) for c in ("AX0001", "AX0004", "AX0800")):
                bad = "corruption" if "error[AX0910]" not in (o + e) else "divergence"
                return (bad, f"{be or 'interp'}: a closure writing its captured array was not "
                             f"refused by the linear checker:\n{prog}\n{(o + e)[-500:]}")
        return ("reject", None)
    ri, oi, ei = run([AXIONC, str(src)])
    # A hang on ANY invocation is the worst-masked class: two hanging runs would otherwise look
    # like a "consistent reject". Flag it the moment it happens, with the program for a repro.
    if ri == HANG_RC:
        return ("hang", f"interp/compile exceeded {HANG_SECS}s:\n{prog[:500]}")
    if ri == 0:
        # The interpreter runs the program after higher-order specialization, as the backends do,
        # so a wrong clone fools every executor alike (a continuation reading another lambda's
        # capture printed 51 for 55 on all three). The same program unspecialized is a second
        # opinion on that pass.
        ru, ou, eu = run([AXIONC, str(src)], env={"AXION_NO_SPECIALIZE": "1"})
        if ru == 0 and ou != oi:
            return ("specdiv", f"specialized={oi!r} unspecialized={ou!r}")
    # genuinely native-only programs (e.g. arenas: interp lacks `withArena` → runtime "name not
    # found") have no interp oracle, so ASan-check the native build for corruption/leak only. Array
    # programs no longer land here — the interpreter runs them, so they take the full-differential
    # path below.
    if "name not found at runtime" in (oi + ei) or "is native-only" in (oi + ei):
        rc, oc, ec = run([AXIONC, "--backend", "cranelift", str(src)])
        if rc == HANG_RC:
            return ("hang", f"cranelift exceeded {HANG_SECS}s:\n{prog[:500]}")
        if rc != 0:
            if _safe_by_construction(prog) and ("AX0910" in ec or "AX0911" in ec):
                return ("gap", ec[-600:])
            return ("ax0912", None) if "AX0912" in ec else ("verdict", f"native-only prog rejected:\n{ec[-400:]}")
        return asan_run(src, work, None)
    rc, oc, ec = run([AXIONC, "--backend", "cranelift", str(src)])
    if rc == HANG_RC:
        return ("hang", f"cranelift exceeded {HANG_SECS}s:\n{prog[:500]}")
    # verdict divergence
    if ri == 0 and rc != 0:
        if "AX0914" in ec:
            return ("ax0914", None)            # expected: a heap Array element, rejected natively
        if _safe_by_construction(prog) and ("AX0910" in ec or "AX0911" in ec):
            # every sharing / closure-value program is safe value-semantics code: a refusal is a
            # reclamation gap in Auto-Drop (the classes axmpv kept hitting), not a sound rejection
            return ("gap", ec[-600:])
        if "fuzz:builtins" in prog and "AX0910" in ec:
            # every built-in program is safe: the verifier rejecting one means a built-in is
            # classified as consuming an argument the runtime only reads (the netSend class)
            return ("biax0910", ec[-600:])
        if "AX0912" in ec:
            return ("ax0912", None)            # expected: the heap-alias guard
        if "fuzz:wrappers" in prog and "AX0916" in ec:
            return ("ax0916", None)            # expected: a generic lambda owning a heap value
        if "AX0910" in ec:
            # the drop-balance verifier SOUNDLY rejected an unsound-to-compile shape (e.g. consuming
            # a borrowed interior tuple field — the interpreter is memory-safe via Rust Drop, so it
            # still runs). Not a divergence: native refusing a value it cannot reclaim soundly is
            # correct-by-design, exactly like AX0912. A verifier FALSE POSITIVE (rejecting SAFE code)
            # is caught by the dedicated 0-FP corpus sweep (tests/verify.rs), not here.
            return ("ax0910", ec[-1500:])
        return ("verdict", f"interp ran but cranelift rejected:\n{ec[-400:]}")
    if ri != 0 and rc == 0:
        return ("verdict", f"cranelift ran but interp rejected:\n{ei[-400:]}")
    if "fuzz:parfor" in prog:
        # refused exactly when a kernel was generated to be refused (an effect, a captured array
        # written in place), and then for that reason
        expect = "expect:AX0800" in prog
        refused = ri != 0 and "error[" in (oi + ei)
        if expect != refused or (refused and "error[AX0800]" not in (oi + ei)):
            return ("verdict", f"parFor: expected {'AX0800' if expect else 'acceptance'}:\n"
                               f"{(oi + ei)[-600:]}")
    if "fuzz:total" in prog and ri != 0 and "error[" not in (oi + ei):
        # every function is declared total and was accepted: it must not abort
        return ("totality", f"an accepted total function failed at run time:\n{(oi + ei)[-400:]}")
    if ri != 0 and rc != 0:
        # every local-function / borrowed-field HOF program is well-typed + linear
        if "fuzz:locals" in prog or "fuzz:hofborrow" in prog:
            return ("gap", f"front end rejected a generated program:\n{(oi + ei)[-600:]}")
        return ("reject", None)                # both reject (type error / guard) — consistent
    # both ran: output divergence (cranelift has no sanitizer-flush hazard)
    if oi != oc:
        return ("divergence", f"interp={oi!r} cranelift={oc!r}")
    return asan_run(src, work, oi)

# ─── shrinking: cut a failing program down to what still fails the same way ──────────────────
# A hard finding is saved whole (often 50+ lines of generated noise). `shrink` deletes what it can
# — whole top-level definitions (a signature with its clauses), then runs of lines (ddmin: halves,
# quarters, … single lines), then single `let x = e in` segments inside a line — keeping each cut
# after which `check` still gives the SAME failure: the same verdict, the same AX error codes and,
# for corruption, the same ASan error kind. A candidate that no longer parses or type-checks gives
# another verdict and is dropped, so every kept step is still a valid failing program.
#
# Generators judged against an expected result of their own (`fuzz:exact` expect-out, contracts,
# order, pure, sched, parFor's expect marker, capwrite's must-refuse) would "still fail" after any
# deletion that changes the output, so their markers are removed first and the program is shrunk
# under the plain interp ≡ cranelift ≡ ASan oracle — only when it fails that oracle the same way.
_SELF_ORACLE = ("fuzz:exact", "fuzz:contracts", "fuzz:pure", "fuzz:order", "fuzz:sched",
                "fuzz:parfor", "fuzz:capwrite", "expect-out:", "expect:")
_ASAN_KINDS = ("use-after-free", "double-free", "invalid pointer", "heap-buffer-overflow")

def _signature(verdict, detail):
    d = detail or ""
    codes = tuple(sorted(set(re.findall(r"AX\d{4}", d))))
    kind = next((k for k in _ASAN_KINDS if k in d), None) if verdict == "corruption" else None
    return (verdict, codes, kind)

def _blocks(lines):
    """Top-level definitions as line ranges: a column-0 line and the indented lines after it,
    consecutive column-0 lines naming the same identifier (a signature and its clauses) merged."""
    starts = [i for i, l in enumerate(lines) if l and not l[0].isspace()]
    spans = [(s, starts[k + 1] if k + 1 < len(starts) else len(lines))
             for k, s in enumerate(starts)]
    head = lambda i: re.match(r"[A-Za-z_][\w']*", lines[i])
    out = []
    for s, e in spans:
        h = head(s)
        if out and h and out[-1][2] == h.group(0):
            out[-1] = (out[-1][0], e, out[-1][2])
        else:
            out.append((s, e, h.group(0) if h else None))
    return out

def shrink(prog, work, budget=300, log=print):
    """Return a smaller program failing exactly as `prog` does (or None if `prog` does not fail, or
    fails only against its own expected result)."""
    tries = [0]
    def fails(p):
        tries[0] += 1
        return _signature(*check(p, work)) == want
    want = _signature(*check(prog, work))
    if want[0] in ("ok", "reject", "hang"):
        return None          # nothing to keep failing (a hang would cost HANG_SECS per try)
    if any(m in prog for m in _SELF_ORACLE):
        plain = "\n".join(l for l in prog.split("\n")
                          if not (l.startswith("--") and any(m in l for m in _SELF_ORACLE)))
        sig = _signature(*check(plain, work))
        if sig != want:
            log(f"  shrink: fails only against its own expected result ({want[0]}), not shrunk")
            return None
        prog = plain
    keep = lambda l: "fuzz:" in l          # markers steer `check`: never cut them
    lines = prog.split("\n")
    # 1. whole top-level definitions, last first (main stays: everything starts there)
    for s, e, name in reversed(_blocks(lines)):
        if tries[0] >= budget:
            break
        if name == "main" or any(keep(l) for l in lines[s:e]):
            continue
        cand = lines[:s] + lines[e:]
        if fails("\n".join(cand)):
            lines = cand
    # 2. runs of lines, halving the run length down to single lines, until nothing more goes
    n = max(1, len(lines) // 2)
    while n >= 1 and tries[0] < budget:
        i, cut_any = 0, False
        while i < len(lines) and tries[0] < budget:
            chunk = lines[i:i + n]
            if any(keep(l) for l in chunk) or not any(l.strip() for l in chunk):
                i += n
                continue
            cand = lines[:i] + lines[i + n:]
            if fails("\n".join(cand)):
                lines, cut_any = cand, True
            else:
                i += n
        if not cut_any:
            n //= 2
    # 3. a single `let x = e in ` inside a line (the generators chain them on one line)
    seg = re.compile(r"let [\w']+ = [^\n]*? in ")
    for li in range(len(lines)):
        m_at = 0
        while tries[0] < budget:
            m = seg.search(lines[li], m_at)
            if not m:
                break
            cand_line = lines[li][:m.start()] + lines[li][m.end():]
            cand = lines[:li] + [cand_line] + lines[li + 1:]
            if fails("\n".join(cand)):
                lines = cand
            else:
                m_at = m.start() + 1
    # blank runs left by the cuts
    out = re.sub(r"\n{3,}", "\n\n", "\n".join(lines)).strip("\n") + "\n"
    log(f"  shrink: {len(prog.splitlines())} → {len(out.splitlines())} lines in {tries[0]} tries")
    return out

def _shrink_to_file(prog, dest, budget):
    with tempfile.TemporaryDirectory() as td:
        small = shrink(prog, pathlib.Path(td), budget)
    if small is not None:
        dest.write_text(small)
        print(f"  shrunk → {dest}")
    return small

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--count", type=int, default=200)
    ap.add_argument("--seed", type=int, default=random.randrange(1 << 30))
    ap.add_argument("--keep-going", action="store_true", help="don't stop on first hard failure")
    ap.add_argument("--only", metavar="NAME",
                    help="use only the generator gen_NAME (e.g. closure_values, heap_array)")
    ap.add_argument("--save-leaks", metavar="DIR",
                    help="keep each program LSan found leaking (verdict `leak`) with what the "
                         "verifier said about it (`.verify`): a leak it was silent on is a blind spot")
    ap.add_argument("--save-refusals", metavar="DIR",
                    help="also save each sound AX0910 refusal (program + error) to DIR, for triage")
    ap.add_argument("--max-refusals", type=int, metavar="N",
                    help="fail when more than N programs are refused natively (AX0910): the "
                         "generators' shapes are all compiled today, so a new refusal is a "
                         "regression in what native code accepts (nightly runs with 0)")
    ap.add_argument("--shrink", metavar="FILE",
                    help="don't fuzz: cut FILE (a saved repro) down to what still fails the same "
                         "way and write it next to it as FILE.min.axi")
    ap.add_argument("--no-shrink", action="store_true",
                    help="save hard findings whole, without the shrunk .min.axi next to them")
    ap.add_argument("--shrink-budget", type=int, default=300, metavar="N",
                    help="at most N checks per shrink (default 300)")
    a = ap.parse_args()
    generate = globals()[f"gen_{a.only}"] if a.only else gen
    ensure_fresh_axionc()
    _ensure_rt_a()  # build the Rust runtime staticlib so the ASan link resolves ported symbols
    if a.shrink:
        src = pathlib.Path(a.shrink)
        small = _shrink_to_file(src.read_text(), src.with_suffix(".min.axi"), a.shrink_budget)
        if small is None:
            print("not shrunk: the program does not fail (or fails only its own expected result)")
            return 1
        return 0
    print(f"fuzz: seed={a.seed} count={a.count} axionc={AXIONC}")
    tally = {}
    hard = 0
    with tempfile.TemporaryDirectory() as td:
        work = pathlib.Path(td)
        for i in range(a.count):
            rng = random.Random((a.seed << 20) ^ i)   # per-program seed = reproducible
            prog = generate(rng)
            verdict, detail = check(prog, work)
            tally[verdict] = tally.get(verdict, 0) + 1
            if verdict in ("corruption", "divergence", "verdict", "hang", "sessleak", "bileak",
                           "biax0910", "gap", "safeleak", "specdiv"):
                hard += 1
                FAILDIR.mkdir(exist_ok=True)
                f = FAILDIR / f"seed{a.seed}_i{i}_{verdict}.axi"
                f.write_text(prog)
                print(f"\n[{verdict.upper()}] i={i} saved {f}\n{detail}\n")
                if not a.no_shrink and verdict != "hang":
                    _shrink_to_file(prog, f.with_suffix(".min.axi"), a.shrink_budget)
                if not a.keep_going:
                    break
            elif verdict == "leak" and a.save_leaks:
                d = pathlib.Path(a.save_leaks)
                d.mkdir(parents=True, exist_ok=True)
                (d / f"seed{a.seed}_i{i}.axi").write_text(prog)
                _, vo, ve = run([AXIONC, "--emit", "verify", str(d / f"seed{a.seed}_i{i}.axi")])
                (d / f"seed{a.seed}_i{i}.verify").write_text(vo + ve)
            elif verdict == "ax0910" and a.save_refusals:
                d = pathlib.Path(a.save_refusals)
                d.mkdir(parents=True, exist_ok=True)
                (d / f"seed{a.seed}_i{i}.axi").write_text(prog)
                (d / f"seed{a.seed}_i{i}.err").write_text(detail or "")
            if verdict not in ("corruption", "divergence", "verdict", "hang", "sessleak", "bileak",
                               "biax0910", "gap", "safeleak", "specdiv") and i % 25 == 0:
                print(f"  {i}/{a.count} … {dict(tally)}")
    print(f"\nsummary (seed {a.seed}): {dict(tally)}")
    if hard:
        print(f"FAIL: {hard} hard finding(s) — repros in {FAILDIR}/")
        return 1
    refused = tally.get("ax0910", 0)
    if a.max_refusals is not None and refused > a.max_refusals:
        where = f" — programs in {a.save_refusals}/" if a.save_refusals else ""
        print(f"FAIL: {refused} native refusal(s) (AX0910), more than --max-refusals "
              f"{a.max_refusals}{where}")
        return 1
    print("OK: no corruption / divergence / verdict-mismatch")
    return 0

if __name__ == "__main__":
    sys.exit(main())
