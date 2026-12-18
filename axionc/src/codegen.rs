//! Cranelift `--dev` backend (§11/§18): the fast-path JIT. Lowers Core IR to
//! Cranelift IR and runs it in-process, registering the `axion-rt` runtime (the
//! same crate the LLVM `--release` path links) as JIT symbols — one runtime, no
//! reimplementation to drift.
#![allow(unsafe_code)]

use crate::ast;
use crate::core::{
    self, is_bool, is_float, is_int, result_type, Atom, CPat, CoreFn, Op, RecordInfo, Rhs, Term,
};
use crate::fxhash::HashMap;
use cranelift::codegen::ir::UserFuncName;
use cranelift::codegen::Context;
use cranelift::prelude::{
    types, AbiParam, Block, Configurable, EntityRef, FloatCC, FunctionBuilder,
    FunctionBuilderContext, InstBuilder, IntCC, MemFlags, TrapCode, Value, Variable,
};
use cranelift_jit::{JITBuilder, JITModule};
use cranelift_module::{DataDescription, DataId, FuncId, Linkage, Module};
// FFI (§18): resolves a symbol already loaded in the process (libc + axionc's
// runtime) via `dlsym(RTLD_DEFAULT, …)`. Serves the JIT's `symbol_lookup_fn`.
// `RTLD_DEFAULT` is OS-specific (null on glibc, `-2` on FreeBSD), so take it from `libc`.
fn resolve_symbol(name: &str) -> Option<*const u8> {
    let cname = std::ffi::CString::new(name).ok()?;
    // SAFETY: dlsym with RTLD_DEFAULT reads the process symbol table
    // — pointer is valid or null, both safe to inspect.
    let p = unsafe { libc::dlsym(libc::RTLD_DEFAULT, cname.as_ptr()) };
    (!p.is_null()).then_some(p as *const u8)
}

/// Arena `Cell` size in bytes — must equal the runtime's (`axion-rt`, `ARENA`/`CELL_SIZE`).
const CELL_SIZE: i64 = 16;

/// The stack size for the thread the evaluated program runs on (lazily committed — only touched
/// pages cost memory) so deep non-tail recursion doesn't overflow the small default stack. `pub`
/// so `lib.rs`'s interpreter path reuses the identical size.
pub const EVAL_STACK_SIZE: usize = 2 << 30; // 2 GiB

/// The arena runtime's `FuncId`s (§3).
#[derive(Clone, Copy)]
struct Arena {
    new: FuncId,
    alloc: FuncId,
    reset: FuncId,
    mark: FuncId,
    release: FuncId,
    promote: FuncId,
}

/// Compilation environment: JIT + the `FuncId`/arity of the Core functions.
struct Cg {
    module: JITModule,
    ids: HashMap<String, (FuncId, usize)>,
    strings: HashMap<String, DataId>,
    str_counter: u32,
    println_id: FuncId,
    print_id: FuncId,
    show_id: FuncId,
    alloc_id: FuncId,
    free_id: FuncId,
    arena: Arena,
    rt_fns: HashMap<String, (FuncId, bool)>,
    records: RecordInfo,
    /// the program's SIMD vector values (`simd::analyze`); a vector is passed as its lanes
    sigs: crate::simd::Sigs,
    /// `axion_stack_grow<N>` by arity `N` (`axion_rt::segstack`)
    grow_ids: Vec<FuncId>,
    /// the functions that check their stack (`core::with_stack_twins`)
    stack_checked: crate::fxhash::HashSet<String>,
}

impl Cg {
    fn new(records: RecordInfo) -> Result<Cg, String> {
        let mut flags = cranelift::codegen::settings::builder();
        drop(flags.set("opt_level", "none"));
        // a function returning a SIMD vector returns its lanes, more than fit in registers
        drop(flags.set("enable_multi_ret_implicit_sret", "true"));
        let isa = cranelift_native::builder()
            .map_err(|e| e.to_string())?
            .finish(cranelift::codegen::settings::Flags::new(flags))
            .map_err(|e| e.to_string())?;
        let mut builder = JITBuilder::with_isa(isa, cranelift_module::default_libcall_names());
        // FFI (§18): unregistered symbols resolve via dlsym (libc, …).
        builder.symbol_lookup_fn(Box::new(resolve_symbol));
        // Register the ONE runtime (`axion-rt`, the same crate the `--release` path links) — its
        // symbol table is the single source of truth, so `--dev` and `--release` execute identical
        // runtime code and cannot drift (docs/rust-runtime-port.md).
        for (name, ptr) in axion_rt::runtime_symbols() {
            builder.symbol(name, ptr);
        }
        let mut module = JITModule::new(builder);

        let import = |module: &mut JITModule, name: &str, nparams: usize, ret: bool| {
            let mut sig = module.make_signature();
            for _ in 0..nparams {
                sig.params.push(AbiParam::new(types::I64));
            }
            if ret {
                sig.returns.push(AbiParam::new(types::I64));
            }
            module
                .declare_function(name, Linkage::Import, &sig)
                .map_err(|e| e.to_string())
        };
        let println_id = import(&mut module, "axion_puts", 1, false)?;
        let print_id = import(&mut module, "axion_put", 1, false)?;
        let show_id = import(&mut module, "axion_show_int", 1, true)?;
        let alloc_id = import(&mut module, "axion_alloc", 1, true)?;
        let free_id = import(&mut module, "axion_free", 1, false)?;
        let arena = Arena {
            new: import(&mut module, "axion_arena_new", 0, true)?,
            alloc: import(&mut module, "axion_arena_alloc", 2, true)?,
            reset: import(&mut module, "axion_arena_reset", 1, false)?,
            mark: import(&mut module, "axion_arena_mark", 1, true)?,
            release: import(&mut module, "axion_arena_release", 1, false)?,
            promote: import(&mut module, "axion_arena_promote", 3, true)?,
        };
        // named runtime builtins (Buffer/§4): name → (FuncId, returns a value)
        let mut rt_fns: HashMap<String, (FuncId, bool)> = HashMap::default();
        for (name, nparams, ret) in [
            ("axion_buf_new", 1, true),
            ("axion_buf_iota", 1, true),
            ("axion_buf_xor", 2, true),
            ("axion_buf_sum", 1, true),
            ("axion_buf_free", 1, true),
            ("axion_buf_copy", 1, true),
            ("axion_buf_ptr", 1, true),
            ("axion_buf_ptr_n", 2, true),
            ("axion_peek_u8", 2, true),
            ("axion_peek_u16", 2, true),
            ("axion_peek_u32", 2, true),
            ("axion_peek_u64", 2, true),
            ("axion_peek_f64", 2, true),
            ("axion_peek_addr_u8", 2, true),
            ("axion_peek_addr_u16", 2, true),
            ("axion_peek_addr_u32", 2, true),
            ("axion_peek_addr_i32", 2, true),
            ("axion_peek_addr_u64", 2, true),
            ("axion_poke_addr_u8", 3, true),
            ("axion_poke_addr_u16", 3, true),
            ("axion_poke_addr_u32", 3, true),
            ("axion_poke_addr_u64", 3, true),
            ("axion_poke_u8", 3, true),
            ("axion_poke_u16", 3, true),
            ("axion_poke_u64", 3, true),
            ("axion_poke_f64", 3, true),
            ("axion_fold_bytes", 3, true),
            ("axion_array_new", 2, true),
            ("axion_array_get", 2, true),
            ("axion_array_set", 3, true),
            ("axion_array_len", 1, true),
            ("axion_array_free", 1, false),
            ("axion_array_oob", 2, false), // cold OOB abort for the INLINED array access
            ("axion_array_range", 3, true), // SIMD load/store range check (simd.rs)
            ("axion_lane_oob", 2, false),  // out-of-range SIMD lane index
            // TritVec (§10): base-243 packed ternary array
            ("axion_tritvec_new", 2, true),
            ("axion_tritvec_get", 2, true),
            ("axion_tritvec_set", 3, true),
            ("axion_tritvec_len", 1, true),
            ("axion_tritvec_dot", 2, true),
            ("axion_tritvec_matvec_sum", 3, true),
            ("axion_tritvec_from_buffer", 2, true),
            ("axion_tritvec_iota", 1, true),
            ("axion_array_iota", 1, true),
            ("axion_i8_new", 2, true),
            ("axion_i8_iota", 1, true),
            ("axion_i8_get", 2, true),
            ("axion_i8_set", 3, true),
            ("axion_i8_len", 1, true),
            ("axion_i8_matvec_sum", 3, true),
            ("axion_i8_sum", 1, true),
            ("axion_i8_dot", 2, true),
            ("axion_i8_dot_i8", 2, true),
            ("axion_array_sum", 1, true),
            ("axion_array_dot", 2, true),
            ("axion_par_for", 2, true),
            ("axion_div_zero", 0, false), // an `Int` division by zero (inline check)
            ("axion_contract_fail", 1, true),
            ("axion_i32_new", 2, true),
            ("axion_i32_iota", 1, true),
            ("axion_i32_get", 2, true),
            ("axion_i32_set", 3, true),
            ("axion_i32_len", 1, true),
            ("axion_i32_sum", 1, true),
            ("axion_i32_dot", 2, true),
            ("axion_i32_matvec_sum", 3, true),
            // Show/String builtins (§tc): showFloat and strAppend
            ("axion_show_float", 1, true),
            ("axion_strcat", 2, true),
            ("axion_str_join", 2, true),
            // char-level string primitives (§text)
            ("axion_str_len", 1, true),
            ("axion_str_at", 2, true),
            ("axion_poke_u32", 3, true),
            ("axion_str_cmp", 2, true),
            ("axion_substr", 3, true),
            // OS capability layer (§pass)
            ("axion_getenv", 1, true),
            ("axion_run", 1, true),
            ("axion_system", 1, true),
            ("axion_read_file", 1, true),
            // files as linear `File`s + byte Buffers (httpd)
            ("axion_file_open", 1, true),
            ("axion_file_errno", 1, true),
            ("axion_file_size", 1, true),
            ("axion_file_read", 2, true),
            ("axion_file_close", 1, true),
            ("axion_buf_len", 1, true),
            ("axion_write_file", 2, true),
            ("axion_file_exists", 1, true),
            ("axion_mkdir_p", 1, true),
            ("axion_unlink", 1, true),
            ("axion_rename", 2, true),
            ("axion_readdir", 1, true),
            ("axion_readdir_typed", 1, true),
            ("axion_readdir_listing", 3, true),
            ("axion_exec_capture", 2, true),
            ("axion_exec_status", 2, true),
            ("axion_read_line", 1, true),
            ("axion_read_secret", 1, true),
            ("axion_read_key", 1, true),
            ("axion_read_key_timeout", 1, true),
            ("axion_resized", 1, true),
            ("axion_stdin_closed", 1, true),
            ("axion_chr", 1, true),
            // an FFI `String` result: C's NUL-terminated string copied (§18)
            ("axion_str_from_cstr", 1, true),
            ("axion_rand_hex", 1, true),
            ("axion_exit", 1, true),
            ("axion_getargs", 1, true),
            ("axion_getarg", 1, true),
            // drops a String: frees a heap string, skips a static literal (§tc)
            ("axion_str_drop", 1, false),
            // frees a closure cell: its own destructor (owned captures) or a flat free
            ("axion_closure_drop", 1, false),
            // copies a closure cell: its own copier (owned captures) or a block copy
            ("axion_closure_copy", 1, true),
            ("axion_eput", 1, false),
            ("axion_eputs", 1, false),
            ("axion_bignum_from_i64", 1, true),
            ("axion_bignum_from_str", 1, true),
            ("axion_bignum_add", 2, true),
            ("axion_bignum_copy", 1, true),
            ("axion_block_copy", 1, true),
            ("axion_bignum_sub", 2, true),
            ("axion_bignum_mul", 2, true),
            ("axion_bignum_div", 2, true),
            ("axion_bignum_mod", 2, true),
            ("axion_bignum_eq", 2, true),
            ("axion_bignum_lt", 2, true),
            ("axion_bignum_gt", 2, true),
            ("axion_bignum_to_string", 1, true),
            // used by the generated destructors (deep-drop) via RtCall
            ("axion_free", 1, false),
            ("axion_bignum_free", 1, false),
            // cooperative session scheduler (§11)
            ("axion_sess_new", 0, true),
            ("axion_sess_channel", 1, true),
            ("axion_sess_send", 3, false),
            ("axion_sess_pending", 2, true),
            ("axion_sess_recv", 2, true),
            ("axion_sess_alloc", 2, true),
            ("axion_sess_spawn", 3, false),
            ("axion_sess_run", 3, true),
            ("axion_sess_run_par", 3, true),
            ("axion_par_map", 4, true),
            ("axion_connect", 6, true),
            ("axion_pipe3", 10, true),
            ("axion_sess_park_fd", 3, false),
            // async sockets (docs/async-sockets.md): the net ops the session steps call by RtCall.
            ("ax_net_connect", 2, true),
            ("ax_net_listen", 1, true),
            ("ax_net_accept", 1, true),
            ("ax_net_send", 2, true),
            ("ax_net_send_buf", 4, true),
            ("ax_net_recv", 1, true),
            ("ax_net_close", 1, true),
            ("ax_net_wouldblock", 0, true),
            ("ax_net_set_nonblocking", 1, true),
            // unix sockets, fds, poll, mappings (`axion_rt::wire`)
            ("ax_unix_listen", 1, true),
            ("ax_unix_connect", 1, true),
            ("ax_fd_num", 1, true),
            ("ax_net_poll", 2, true),
            ("ax_net_recv_str", 1, true),
            ("ax_net_recv_buf", 2, true),
            ("ax_net_take_fd", 1, true),
            ("ax_net_send_fd", 2, true),
            ("ax_fd_from_buffer", 1, true),
            ("ax_fd_close", 1, true),
            ("ax_map_fd", 2, true),
            ("ax_map_len", 1, true),
            ("ax_map_addr", 1, true),
            ("ax_map_read_u8", 2, true),
            ("ax_map_read_u32", 2, true),
            ("ax_map_resize", 2, true),
            ("ax_map_unmap", 1, true),
            ("ax_fd_memfd", 1, true),
            ("ax_fd_dup", 1, true),
            ("ax_fd_open", 1, true),
            ("ax_map_fd_at", 3, true),
            ("ax_fd_read", 2, true),
            ("ax_map_write_u32", 3, true),
            ("ax_map_fill32", 4, true),
            ("ax_map_copy", 5, true),
        ] {
            rt_fns.insert(name.into(), (import(&mut module, name, nparams, ret)?, ret));
        }
        let grow_ids = (0..=axion_rt::segstack::MAX_ARGS)
            .map(|n| import(&mut module, &format!("axion_stack_grow{n}"), n + 1, true))
            .collect::<Result<Vec<_>, _>>()?;

        Ok(Cg {
            module,
            ids: HashMap::default(),
            strings: HashMap::default(),
            str_counter: 0,
            println_id,
            print_id,
            show_id,
            alloc_id,
            free_id,
            arena,
            rt_fns,
            records,
            sigs: crate::simd::Sigs::default(),
            grow_ids,
            stack_checked: Default::default(),
        })
    }

    /// How many `i64` slots each parameter of `f` takes (a vector: one per lane), and its result.
    fn widths(&self, f: &CoreFn) -> (Vec<usize>, usize) {
        let w = |t: Option<crate::simd::VTy>| t.map_or(1, crate::simd::VTy::n);
        match self.sigs.get(&f.name) {
            Some(s) => (s.params.iter().map(|t| w(*t)).collect(), w(s.ret)),
            None => (vec![1; f.params.len()], 1),
        }
    }

    /// Declares the functions, with the unchecked twins of those that check their stack
    /// (`core::with_stack_twins`), and returns them all.
    fn declare_all(&mut self, fns: Vec<CoreFn>) -> Result<Vec<CoreFn>, String> {
        self.sigs = crate::simd::analyze(&fns, "main").map_err(|(m, _)| format!("AX0915: {m}"))?;
        let sigs = &self.sigs;
        let (fns, checked) = core::with_stack_twins(fns, |f| {
            !sigs.contains_key(&f.name) && f.params.len() <= axion_rt::segstack::MAX_ARGS
        });
        self.stack_checked = checked;
        for f in &fns {
            let mut sig = self.module.make_signature();
            // closures receive the env pointer as the 1st parameter
            let (pw, rw) = self.widths(f);
            let nparams = pw.iter().sum::<usize>() + usize::from(f.is_closure);
            for _ in 0..nparams {
                sig.params.push(AbiParam::new(types::I64));
            }
            for _ in 0..rw {
                sig.returns.push(AbiParam::new(types::I64));
            }
            let id = self
                .module
                .declare_function(&f.name, Linkage::Export, &sig)
                .map_err(|e| e.to_string())?;
            self.ids.insert(f.name.clone(), (id, f.params.len()));
        }
        Ok(fns)
    }

    /// Reclamation-TV symbol maps, keyed by `FuncId` index (the `u0:N` in emitted CLIF, since
    /// `ctx.func.name = UserFuncName::user(0, id)`). `fn_names` maps each DEFINING function's
    /// index → its name (to identify the `function u0:N` a body belongs to); `reclaim_callees`
    /// maps each reclamation CALLEE's index → the token `codegen_tv::expected` uses, so a
    /// `fnK = u0:M` / `call fnK` pair in the CLIF resolves to the same free the Core `Drop` did.
    /// Must be read after `declare_all` (user fns + generated `axion_drop_*` destructors declared).
    fn reclaim_tv_maps(&self) -> (HashMap<u32, String>, HashMap<u32, String>) {
        let mut fn_names = HashMap::default();
        let mut reclaim = HashMap::default();
        for (name, (id, _)) in &self.ids {
            fn_names.insert(id.as_u32(), name.clone());
            // a generated destructor called as reclamation → token `ax_axion_drop_KEY`.
            if name.starts_with("axion_drop_") {
                reclaim.insert(
                    id.as_u32(),
                    format!(
                        "ax_{}",
                        name.strip_suffix(core::UNCHECKED_TWIN).unwrap_or(name)
                    ),
                );
            }
        }
        reclaim.insert(self.free_id.as_u32(), "axion_free".to_string());
        for rt in [
            "axion_str_drop",
            "axion_bignum_free",
            "axion_buf_free",
            "axion_closure_drop",
        ] {
            if let Some((id, _)) = self.rt_fns.get(rt) {
                reclaim.insert(id.as_u32(), rt.to_string());
            }
        }
        (fn_names, reclaim)
    }

    /// Builds the body of a Core function and returns the filled `Context`.
    fn build(&mut self, f: &CoreFn) -> Result<Context, String> {
        let (id, _) = self.ids[&f.name];
        let (pw, rw) = self.widths(f);
        let nparams = pw.iter().sum::<usize>() + usize::from(f.is_closure);
        let mut ctx = self.module.make_context();
        for _ in 0..nparams {
            ctx.func.signature.params.push(AbiParam::new(types::I64));
        }
        for _ in 0..rw {
            ctx.func.signature.returns.push(AbiParam::new(types::I64));
        }
        ctx.func.name = UserFuncName::user(0, id.as_u32());

        let mut fbctx = FunctionBuilderContext::new();
        {
            let mut builder = FunctionBuilder::new(&mut ctx.func, &mut fbctx);
            let entry = builder.create_block();
            builder.append_block_params_for_function_params(entry);
            builder.switch_to_block(entry);
            builder.seal_block(entry);
            let argvals: Vec<Value> = builder.block_params(entry).to_vec();

            // A function that can recurse without bound checks its stack (`core::with_stack_twins`)
            // before the first operation on each path that is not pure (`core::op_is_pure`):
            // within `segstack::RED` of a segment boundary, it calls itself again on a fresh segment.
            let checked = rw == 1
                && nparams <= axion_rt::segstack::MAX_ARGS
                && pw.iter().all(|&w| w == 1)
                && self.stack_checked.contains(&f.name);
            let stk_fns = checked.then(|| {
                (
                    self.module.declare_func_in_func(id, builder.func),
                    self.module
                        .declare_func_in_func(self.grow_ids[nparams], builder.func),
                )
            });

            let mut fx = Fx {
                builder,
                vars: HashMap::default(),
                vals: HashMap::default(),
                next: 0,
                ids: &self.ids,
                module: &mut self.module,
                strings: &mut self.strings,
                str_counter: &mut self.str_counter,
                println_id: self.println_id,
                print_id: self.print_id,
                show_id: self.show_id,
                alloc_id: self.alloc_id,
                free_id: self.free_id,
                arena: self.arena,
                rt_fns: &self.rt_fns,
                records: &self.records,
                tco: None,
                vvars: HashMap::default(),
                fvars: self.sigs.get(&f.name).map(|s| &s.vars),
                want: rw,
                stk: None,
                pending: false,
            };

            if f.is_closure {
                let env = argvals[0];
                for (i, cap) in f.captures.iter().enumerate() {
                    let v =
                        fx.builder
                            .ins()
                            .load(types::I64, MemFlags::new(), env, (i as i32 + 3) * 8);
                    fx.bind_var(cap, v);
                }
            }
            let mut at = usize::from(f.is_closure);
            for (p, w) in f.params.iter().zip(&pw) {
                let vals = argvals[at..at + w].to_vec();
                if vals.len() == 1 && fx.width(p) == 1 {
                    fx.bind_var(p, vals[0]);
                } else {
                    fx.bind_vals(p, vals);
                }
                at += w;
            }
            if let Some((me, grow)) = stk_fns {
                fx.stk = Some(Stk {
                    me,
                    grow,
                    env: f.is_closure.then(|| argvals[0]),
                    params: f.params.iter().map(|p| fx.vars[p]).collect(),
                });
                fx.pending = true;
            }

            // Tail-call optimization: a self-tail-recursive function loops instead
            // of recursing. The params are already bound to (mutable) Variables; we
            // jump into a header block and each tail self-call reassigns the params
            // and jumps back — no call/return, no stack growth.
            if core::has_tail_self_call(f) {
                let header = fx.builder.create_block();
                fx.builder.ins().jump(header, &[]);
                fx.builder.switch_to_block(header);
                fx.tco = Some((header, f.name.clone(), f.params.clone()));
                fx.emit_term_tail(&f.body)?;
                fx.builder.seal_block(header); // all back-edges emitted
            } else if stk_fns.is_some() {
                // in tail position, a path that only returns a pure value needs no check
                fx.emit_term_tail(&f.body)?;
            } else {
                let ret = fx.emit_term(&f.body)?;
                let ret = fx.fit(ret);
                fx.builder.ins().return_(&ret);
            }
            fx.builder.finalize();
        }
        Ok(ctx)
    }
}

/// Context of emitting a function.
struct Fx<'a, 'b> {
    builder: FunctionBuilder<'b>,
    /// the parameters and captures, which a loop (a tail call to itself) assigns again
    vars: HashMap<String, Variable>,
    /// the other names (`let`s, pattern binders), each defined once where it dominates its uses:
    /// plain SSA values. A `Variable` each made Cranelift's SSA builder keep a table over every
    /// block per name, quadratic in a long function (a chain of 4 000 `<-?` binds: 50 MB here)
    vals: HashMap<String, Value>,
    next: u32,
    ids: &'a HashMap<String, (FuncId, usize)>,
    module: &'a mut JITModule,
    strings: &'a mut HashMap<String, DataId>,
    str_counter: &'a mut u32,
    println_id: FuncId,
    print_id: FuncId,
    show_id: FuncId,
    alloc_id: FuncId,
    free_id: FuncId,
    arena: Arena,
    rt_fns: &'a HashMap<String, (FuncId, bool)>,
    records: &'a RecordInfo,
    /// TCO: `(loop header block, this function's name, its parameter names)`. A
    /// tail self-call reassigns the params and jumps to the header instead of
    /// calling+returning. `None` for non-tail-recursive functions.
    tco: Option<(Block, String, Vec<String>)>,
    /// SIMD vector variables: one `Variable` per lane (a `Float` lane as its bit pattern)
    vvars: HashMap<String, Vec<Variable>>,
    /// this function's vector variables (`simd::analyze`)
    fvars: Option<&'a HashMap<String, crate::simd::VTy>>,
    /// how many values the term being emitted yields: the lanes of a vector, else 1
    want: usize,
    /// the stack check of a function that checks its stack
    stk: Option<Stk>,
    /// the check is still to come on the path being emitted: nothing but pure operations so far
    pending: bool,
}

/// What a checked function's slow path calls: `axion_stack_grow<N>(itself, its arguments)`.
#[derive(Clone)]
struct Stk {
    me: cranelift::codegen::ir::FuncRef,
    grow: cranelift::codegen::ir::FuncRef,
    /// a closure's environment, its first argument
    env: Option<Value>,
    /// the parameters' variables (a loop's header reassigns them)
    params: Vec<Variable>,
}

impl Fx<'_, '_> {
    /// How many values variable `name` holds.
    fn width(&self, name: &str) -> usize {
        self.fvars.and_then(|m| m.get(name)).map_or(1, |t| t.n())
    }
    /// Binds `name` to `vals`: one value, or a vector's lanes.
    fn bind_vals(&mut self, name: &str, vals: Vec<Value>) {
        if vals.len() == 1 && self.width(name) == 1 {
            self.bind_val(name, vals[0]);
        } else {
            let vs = vals.into_iter().map(|v| self.fresh_var(v)).collect();
            self.vvars.insert(name.to_string(), vs);
        }
    }
    /// A branch's values, as many as the join expects: an aborting path yields one dummy value.
    fn fit(&mut self, mut vals: Vec<Value>) -> Vec<Value> {
        while vals.len() < self.want {
            vals.push(self.builder.ins().iconst(types::I64, 0));
        }
        vals.truncate(self.want.max(1));
        vals
    }
    /// The values of an atom: a vector's lanes, or the atom itself.
    fn atom_v(&mut self, a: &Atom) -> Result<Vec<Value>, String> {
        if let Atom::Var(x) = a {
            if let Some(vs) = self.vvars.get(x).cloned() {
                return Ok(vs.iter().map(|v| self.builder.use_var(*v)).collect());
            }
        }
        Ok(vec![self.atom(a)?])
    }
    /// An operation's values: several for a vector, else one.
    fn emit_op_v(&mut self, op: &Op) -> Result<Vec<Value>, String> {
        match op {
            Op::Vec(o, t, args) if !o.scalar_result() => self.vec_lanes(*o, *t, args),
            Op::Atom(a) => self.atom_v(a),
            Op::CallDirect(name, args, _) => {
                let (id, arity) = *self
                    .ids
                    .get(name)
                    .ok_or_else(|| format!("function '{name}' is not natively compilable"))?;
                if args.len() != arity {
                    return Err(format!("'{name}' called with wrong arity"));
                }
                let mut vals = Vec::new();
                for a in args {
                    vals.extend(self.atom_v(a)?);
                }
                let callee = self.module.declare_func_in_func(id, self.builder.func);
                let call = self.builder.ins().call(callee, &vals);
                Ok(self.builder.inst_results(call).to_vec())
            }
            _ => Ok(vec![self.emit_op(op)?]),
        }
    }
    /// One lane of a binary SIMD operation (`Float` lanes are bit patterns).
    fn lane_bin(&mut self, o: crate::simd::VOp, float: bool, a: Value, b: Value) -> Value {
        use crate::simd::VOp;
        let ins = self.builder.ins();
        if float {
            let af = self.builder.ins().bitcast(types::F64, MemFlags::new(), a);
            let bf = self.builder.ins().bitcast(types::F64, MemFlags::new(), b);
            let rf = match o {
                VOp::Add => self.builder.ins().fadd(af, bf),
                VOp::Sub => self.builder.ins().fsub(af, bf),
                VOp::Mul => self.builder.ins().fmul(af, bf),
                VOp::Div => self.builder.ins().fdiv(af, bf),
                _ => {
                    let cc = if o == VOp::Min {
                        FloatCC::LessThan
                    } else {
                        FloatCC::GreaterThan
                    };
                    let c = self.builder.ins().fcmp(cc, af, bf);
                    return self.builder.ins().select(c, a, b);
                }
            };
            return self.builder.ins().bitcast(types::I64, MemFlags::new(), rf);
        }
        match o {
            VOp::Add => ins.iadd(a, b),
            VOp::Sub => ins.isub(a, b),
            VOp::Mul => ins.imul(a, b),
            VOp::Min => ins.smin(a, b),
            _ => ins.smax(a, b),
        }
    }
    /// A SIMD operation with a vector result, lane by lane.
    fn vec_lanes(
        &mut self,
        o: crate::simd::VOp,
        t: crate::simd::VTy,
        args: &[Atom],
    ) -> Result<Vec<Value>, String> {
        use crate::simd::VOp;
        let mut ops = Vec::new();
        for a in args {
            ops.push(self.atom_v(a)?);
        }
        let n = t.n();
        Ok(match o {
            VOp::Make => ops.iter().map(|v| v[0]).collect(),
            VOp::Splat => vec![ops[0][0]; n],
            VOp::Fma => (0..n)
                .map(|k| {
                    let f = |me: &mut Self, v: Value| {
                        me.builder.ins().bitcast(types::F64, MemFlags::new(), v)
                    };
                    let (a, b, c) = (f(self, ops[0][k]), f(self, ops[1][k]), f(self, ops[2][k]));
                    let r = self.builder.ins().fma(a, b, c);
                    self.builder.ins().bitcast(types::I64, MemFlags::new(), r)
                })
                .collect(),
            VOp::Sqrt => (0..n)
                .map(|k| {
                    let a = self
                        .builder
                        .ins()
                        .bitcast(types::F64, MemFlags::new(), ops[0][k]);
                    let r = self.builder.ins().sqrt(a);
                    self.builder.ins().bitcast(types::I64, MemFlags::new(), r)
                })
                .collect(),
            VOp::Lane | VOp::Sum => return Err("a SIMD lane is not a vector".into()),
            _ => (0..n)
                .map(|k| self.lane_bin(o, t.float, ops[0][k], ops[1][k]))
                .collect(),
        })
    }
    /// A SIMD operation with a lane result (`laneT`, `sumT`).
    fn vec_scalar(
        &mut self,
        o: crate::simd::VOp,
        t: crate::simd::VTy,
        args: &[Atom],
    ) -> Result<Value, String> {
        use crate::simd::VOp;
        let lanes = self.atom_v(&args[0])?;
        if o == VOp::Sum {
            let mut acc = lanes[0];
            for &x in &lanes[1..] {
                acc = self.lane_bin(VOp::Add, t.float, acc, x);
            }
            return Ok(acc);
        }
        let n = t.n() as i64;
        if let Atom::Int(k) = args[1] {
            if (0..n).contains(&k) {
                return Ok(lanes[k as usize]);
            }
        }
        let idx = self.atom(&args[1])?;
        let bad = self
            .builder
            .ins()
            .icmp_imm(IntCC::UnsignedGreaterThanOrEqual, idx, n);
        let oob_b = self.builder.create_block();
        let ok_b = self.builder.create_block();
        self.builder.ins().brif(bad, oob_b, &[], ok_b, &[]);
        self.builder.switch_to_block(oob_b);
        self.builder.seal_block(oob_b);
        let oob_id = self
            .rt_fns
            .get("axion_lane_oob")
            .map(|&(id, _)| id)
            .ok_or("runtime builtin 'axion_lane_oob' not declared")?;
        let nv = self.builder.ins().iconst(types::I64, n);
        self.rt_call(oob_id, &[idx, nv]);
        self.builder.ins().trap(TrapCode::HEAP_OUT_OF_BOUNDS);
        self.builder.switch_to_block(ok_b);
        self.builder.seal_block(ok_b);
        let mut r = lanes[0];
        for (k, &x) in lanes.iter().enumerate().skip(1) {
            let c = self.builder.ins().icmp_imm(IntCC::Equal, idx, k as i64);
            r = self.builder.ins().select(c, x, r);
        }
        Ok(r)
    }
    /// `Int` `div`/`mod` as the interpreter defines them: a zero divisor aborts
    /// (`axion_div_zero`), and `minBound / -1` wraps (to `minBound`, remainder 0) where `sdiv`
    /// and `srem` would trap.
    fn int_div(&mut self, div: bool, a: Value, b: Value) -> Result<Value, String> {
        // one test for both special divisors (`b + 1 <= 1` unsigned: `b` is 0 or -1), so the
        // common path is the plain `sdiv`/`srem`
        let t = self.builder.ins().iadd_imm(b, 1);
        let special = self
            .builder
            .ins()
            .icmp_imm(IntCC::UnsignedLessThanOrEqual, t, 1);
        let fast = self.builder.create_block();
        let slow = self.builder.create_block();
        let dz = self.builder.create_block();
        let m1 = self.builder.create_block();
        let done = self.builder.create_block();
        self.builder.append_block_param(done, types::I64);
        self.builder.ins().brif(special, slow, &[], fast, &[]);
        self.builder.switch_to_block(slow);
        self.builder.seal_block(slow);
        let zero = self.builder.ins().icmp_imm(IntCC::Equal, b, 0);
        self.builder.ins().brif(zero, dz, &[], m1, &[]);
        self.builder.switch_to_block(dz);
        self.builder.seal_block(dz);
        let id = self
            .rt_fns
            .get("axion_div_zero")
            .map(|&(id, _)| id)
            .ok_or("runtime builtin 'axion_div_zero' not declared")?;
        self.rt_call(id, &[]);
        self.builder.ins().trap(TrapCode::INTEGER_DIVISION_BY_ZERO);
        // `a / -1` wraps (`minBound / -1` is `minBound`), and `a mod -1` is 0
        self.builder.switch_to_block(m1);
        self.builder.seal_block(m1);
        let r1 = if div {
            self.builder.ins().ineg(a)
        } else {
            self.builder.ins().iconst(types::I64, 0)
        };
        self.builder.ins().jump(done, &[r1]);
        self.builder.switch_to_block(fast);
        self.builder.seal_block(fast);
        let r2 = if div {
            self.builder.ins().sdiv(a, b)
        } else {
            self.builder.ins().srem(a, b)
        };
        self.builder.ins().jump(done, &[r2]);
        self.builder.switch_to_block(done);
        self.builder.seal_block(done);
        Ok(self.builder.block_params(done)[0])
    }

    /// Interna um literal de string como objecto de dados (C-string).
    fn intern(&mut self, s: &str) -> Result<DataId, String> {
        if let Some(id) = self.strings.get(s) {
            return Ok(*id);
        }
        let name = format!("str{}", self.str_counter);
        *self.str_counter += 1;
        let id = self
            .module
            .declare_data(&name, Linkage::Local, false, false)
            .map_err(|e| e.to_string())?;
        let mut desc = DataDescription::new();
        // 8-byte ZERO size-header (mirrors `axion_alloc`), then the NUL-terminated
        // bytes. The String VALUE points past the header (see `Atom::Str`), so
        // `axion_str_drop` reads a 0 header and skips the static literal, while heap
        // strings (nonzero header) are freed.
        let mut bytes = vec![0u8; 8];
        bytes.extend_from_slice(s.as_bytes());
        bytes.push(0);
        desc.define(bytes.into_boxed_slice());
        self.module
            .define_data(id, &desc)
            .map_err(|e| e.to_string())?;
        self.strings.insert(s.to_string(), id);
        Ok(id)
    }

    /// The constant closure cell of a lambda that captures nothing: `{0, fn_ptr, 0, 0}`, a ZERO
    /// size-header (as a string literal has, so `axion_closure_drop` / `_copy` leave it alone) and
    /// the cell. One per lambda, kept in `strings` under a key no string literal can have (NUL).
    fn static_closure(&mut self, func: &str, lam_id: FuncId) -> Result<DataId, String> {
        let key = format!("\0clo${func}");
        if let Some(id) = self.strings.get(&key) {
            return Ok(*id);
        }
        let name = format!("clo{}", self.str_counter);
        *self.str_counter += 1;
        let id = self
            .module
            .declare_data(&name, Linkage::Local, false, false)
            .map_err(|e| e.to_string())?;
        let mut desc = DataDescription::new();
        desc.define(vec![0u8; 32].into_boxed_slice());
        desc.set_align(8);
        let fref = self.module.declare_func_in_data(lam_id, &mut desc);
        desc.write_function_addr(8, fref);
        self.module
            .define_data(id, &desc)
            .map_err(|e| e.to_string())?;
        self.strings.insert(key, id);
        Ok(id)
    }

    /// Creates a fresh `Variable` already defined with `val`.
    fn fresh_var(&mut self, val: Value) -> Variable {
        let v = Variable::new(self.next as usize);
        self.next += 1;
        self.builder.declare_var(v, types::I64);
        self.builder.def_var(v, val);
        v
    }

    fn bind_val(&mut self, name: &str, val: Value) {
        if self.vars.contains_key(name) {
            // a name a parameter already has keeps its `Variable`
            return self.bind_var(name, val);
        }
        self.vals.insert(name.to_string(), val);
    }

    /// Binds `name` to a fresh `Variable` (a parameter or capture, see [`Fx::vars`]).
    fn bind_var(&mut self, name: &str, val: Value) {
        let v = self.fresh_var(val);
        self.vals.remove(name);
        self.vars.insert(name.to_string(), v);
    }

    /// The value of a bound name, if any.
    fn var_value(&mut self, name: &str) -> Option<Value> {
        if let Some(v) = self.vals.get(name) {
            return Some(*v);
        }
        self.vars
            .get(name)
            .copied()
            .map(|v| self.builder.use_var(v))
    }

    /// Allocates a block of `nslots` fields (i64 each) and returns the pointer.
    fn alloc(&mut self, nslots: usize) -> Value {
        let size = self.builder.ins().iconst(types::I64, nslots as i64 * 8);
        let callee = self
            .module
            .declare_func_in_func(self.alloc_id, self.builder.func);
        let call = self.builder.ins().call(callee, &[size]);
        self.builder.inst_results(call)[0]
    }

    /// INLINE `getArray`/`setArray`: the dense Array is `[i64 len][elems…]` (axion_array_new), so an
    /// access is a `load`/`store` at `arr + 8 + idx*8`, with no out-of-line runtime call per access. A
    /// single unsigned `idx uge len` (which also catches `idx<0`) branches to a cold block that calls
    /// `axion_array_oob` (noreturn, same abort as the runtime) and traps. For `set`, `val` is stored and
    /// the array handle is returned (matching `axion_array_set`); for `get`, the element.
    fn array_access_inline(
        &mut self,
        arr: Value,
        idx: Value,
        set_val: Option<Value>,
    ) -> Result<Value, String> {
        let n = self.builder.ins().load(types::I64, MemFlags::new(), arr, 0);
        let oob = self
            .builder
            .ins()
            .icmp(IntCC::UnsignedGreaterThanOrEqual, idx, n);
        let oob_b = self.builder.create_block();
        let ok_b = self.builder.create_block();
        self.builder.ins().brif(oob, oob_b, &[], ok_b, &[]);
        self.builder.switch_to_block(oob_b);
        self.builder.seal_block(oob_b);
        let oob_id = self
            .rt_fns
            .get("axion_array_oob")
            .map(|&(id, _)| id)
            .ok_or("runtime builtin 'axion_array_oob' not declared")?;
        self.rt_call(oob_id, &[idx, n]);
        self.builder.ins().trap(TrapCode::HEAP_OUT_OF_BOUNDS); // terminator after the noreturn call
        self.builder.switch_to_block(ok_b);
        self.builder.seal_block(ok_b);
        // element pointer arr + 8 + idx*8
        let eight = self.builder.ins().iconst(types::I64, 8);
        let base = self.builder.ins().iadd(arr, eight);
        let off = self.builder.ins().imul(idx, eight);
        let ep = self.builder.ins().iadd(base, off);
        Ok(match set_val {
            Some(v) => {
                self.builder.ins().store(MemFlags::new(), v, ep, 0);
                arr // setArray returns the (mutated) handle
            }
            None => self.builder.ins().load(types::I64, MemFlags::new(), ep, 0),
        })
    }

    /// Writes the constructor tag at offset 0, if its block has a tag slot (a sum type's
    /// constructor, except a mixed type's only field-carrying one).
    fn store_tag(&mut self, con: &str, ptr: Value) {
        if !self.records.has_tag_slot(con) {
            return;
        }
        if let Some(tag) = self.records.tag(con) {
            let t = self.builder.ins().iconst(types::I64, tag as i64);
            self.builder.ins().store(MemFlags::new(), t, ptr, 0);
        }
    }

    /// Indirect call through a closure: `fn_ptr = clos[0]`, then
    /// `fn_ptr(clos, args…)` (the closure is passed as env).
    fn call_closure(&mut self, clos: Value, args: &[Value]) -> Value {
        let fn_ptr = self
            .builder
            .ins()
            .load(types::I64, MemFlags::new(), clos, 0);
        let mut sig = self.module.make_signature();
        sig.params.push(AbiParam::new(types::I64)); // env
        for _ in args {
            sig.params.push(AbiParam::new(types::I64));
        }
        sig.returns.push(AbiParam::new(types::I64));
        let sigref = self.builder.import_signature(sig);
        let mut call_args = Vec::with_capacity(args.len() + 1);
        call_args.push(clos);
        call_args.extend_from_slice(args);
        let call = self.builder.ins().call_indirect(sigref, fn_ptr, &call_args);
        self.builder.inst_results(call)[0]
    }

    /// Value of an atom (a literal or a bound variable).
    fn atom(&mut self, a: &Atom) -> Result<Value, String> {
        match a {
            Atom::Int(n) => Ok(self.builder.ins().iconst(types::I64, *n)),
            // float literal: carry its f64 bit pattern in the i64 ABI slot.
            Atom::Float(f) => Ok(self.builder.ins().iconst(types::I64, f.to_bits() as i64)),
            Atom::Str(s) => {
                let data = self.intern(s)?;
                let gv = self.module.declare_data_in_func(data, self.builder.func);
                let base = self.builder.ins().global_value(types::I64, gv);
                // point past the 8-byte size-header to the C-string bytes.
                let eight = self.builder.ins().iconst(types::I64, 8);
                Ok(self.builder.ins().iadd(base, eight))
            }
            Atom::Var(name) => self
                .var_value(name)
                .ok_or_else(|| format!("variable '{name}' not bound in the Core")),
        }
    }

    fn atoms(&mut self, xs: &[Atom]) -> Result<Vec<Value>, String> {
        xs.iter().map(|a| self.atom(a)).collect()
    }

    /// The stack check, if this path still owes it (`core::op_is_pure`): near a segment's bottom,
    /// return what the function computes when called again on a fresh segment.
    fn stack_check(&mut self) {
        if !std::mem::take(&mut self.pending) {
            return;
        }
        let Some(stk) = self.stk.clone() else {
            return;
        };
        use axion_rt::segstack::{RED, SEG};
        let sp = self.builder.ins().get_stack_pointer(types::I64);
        let off = self.builder.ins().band_imm(sp, (SEG - 1) as i64);
        let low = self
            .builder
            .ins()
            .icmp_imm(IntCC::UnsignedLessThan, off, RED as i64);
        let grow = self.builder.create_block();
        let cont = self.builder.create_block();
        self.builder.ins().brif(low, grow, &[], cont, &[]);
        self.builder.switch_to_block(grow);
        self.builder.seal_block(grow);
        self.builder.set_cold_block(grow);
        let mut args = vec![self.builder.ins().func_addr(types::I64, stk.me)];
        args.extend(stk.env);
        for var in stk.params {
            args.push(self.builder.use_var(var));
        }
        let call = self.builder.ins().call(stk.grow, &args);
        let r = self.builder.inst_results(call)[0];
        self.builder.ins().return_(&[r]);
        self.builder.switch_to_block(cont);
        self.builder.seal_block(cont);
    }

    fn emit_term(&mut self, t: &Term) -> Result<Vec<Value>, String> {
        match t {
            Term::Let(name, rhs, _, body) => {
                let w = self.width(name);
                let saved = std::mem::replace(&mut self.want, w);
                let v = self.emit_rhs(rhs);
                self.want = saved;
                self.bind_vals(name, v?);
                self.emit_term(body)
            }
            Term::Drop(name, ty, skip, _, body) => {
                self.stack_check();
                self.emit_drop(name, ty.as_deref(), skip)?;
                self.emit_term(body)
            }
            Term::Ret(rhs, _) => self.emit_rhs(rhs),
        }
    }

    /// Auto-Drop: frees the heap object at its death point (deep-drop destructor
    /// if the type owns heap fields, else a flat `free`).
    fn emit_drop(&mut self, name: &str, ty: Option<&str>, skip: &[usize]) -> Result<(), String> {
        let ptr = self
            .var_value(name)
            .ok_or_else(|| format!("drop of unbound variable '{name}'"))?;
        // a String is reclaimed by the tagged runtime drop (frees a heap string,
        // skips a static literal via its zero size-header) — never the plain
        // `axion_free`, which would free a literal's rodata.
        if ty == Some("String") {
            let (id, _) = self.rt_fns["axion_str_drop"];
            let callee = self.module.declare_func_in_func(id, self.builder.func);
            self.builder.ins().call(callee, &[ptr]);
            return Ok(());
        }
        // an Integer is a boxed BigNum → `axion_bignum_free` (frees struct + limbs);
        // never the plain `axion_free`, which would leak the limb allocation.
        if ty == Some("Integer") {
            let (id, _) = self.rt_fns["axion_bignum_free"];
            let callee = self.module.declare_func_in_func(id, self.builder.func);
            self.builder.ins().call(callee, &[ptr]);
            return Ok(());
        }
        // a Buffer is a libc-malloc'd header pointer → `axion_buf_free` (frees the header
        // directly); never `axion_free`, which assumes an axion_alloc data pointer (header at
        // -8) and would free the wrong address.
        if ty == Some("Buffer") {
            let (id, _) = self.rt_fns["axion_buf_free"];
            let callee = self.module.declare_func_in_func(id, self.builder.func);
            self.builder.ins().call(callee, &[ptr]);
            return Ok(());
        }
        // a closure cell → `axion_closure_drop` (its own destructor, or a flat free)
        if ty == Some("Closure") {
            let (id, _) = self.rt_fns["axion_closure_drop"];
            let callee = self.module.declare_func_in_func(id, self.builder.func);
            self.builder.ins().call(callee, &[ptr]);
            return Ok(());
        }
        let deep = if skip.is_empty() {
            ty.map(|t| format!("axion_drop_{t}"))
        } else {
            // (numerically sorted and deduplicated, as `gen_skip_destructors` names them)
            let mut sorted = skip.to_vec();
            sorted.sort_unstable();
            sorted.dedup();
            let skip_name: Vec<String> = sorted.iter().map(|i| i.to_string()).collect();
            ty.map(|t| format!("axion_drop_{t}_skip_{}", skip_name.join("_")))
        };
        let id = match deep.and_then(|n| self.ids.get(&n).copied()) {
            Some((id, _)) => id,
            None => self.free_id,
        };
        let callee = self.module.declare_func_in_func(id, self.builder.func);
        self.builder.ins().call(callee, &[ptr]);
        Ok(())
    }

    /// Tail-position emission (TCO): every path ends in a terminator — a `return`,
    /// or a `jump` back to the loop header for a tail self-call. Never produces a
    /// value (unlike `emit_term`), so no phi/merge is needed on tail branches.
    fn emit_term_tail(&mut self, t: &Term) -> Result<(), String> {
        match t {
            Term::Let(name, rhs, _, body) => {
                let w = self.width(name);
                let saved = std::mem::replace(&mut self.want, w);
                let v = self.emit_rhs(rhs);
                self.want = saved;
                self.bind_vals(name, v?);
                self.emit_term_tail(body)
            }
            Term::Drop(name, ty, skip, _, body) => {
                self.stack_check();
                self.emit_drop(name, ty.as_deref(), skip)?;
                self.emit_term_tail(body)
            }
            Term::Ret(rhs, _) => self.emit_rhs_tail(rhs),
        }
    }

    fn emit_rhs_tail(&mut self, rhs: &Rhs) -> Result<(), String> {
        match rhs {
            // tail self-call → reassign the params, jump to the header (the loop).
            Rhs::Op(Op::CallDirect(g, args, _))
                if self.tco.as_ref().is_some_and(|(_, name, _)| name == g) =>
            {
                let mut vals: Vec<Vec<Value>> = Vec::new();
                for a in args {
                    vals.push(self.atom_v(a)?);
                }
                let (header, _, params) = self.tco.clone().ok_or("TCO state")?;
                for (p, vs) in params.iter().zip(vals) {
                    match self.vvars.get(p).cloned() {
                        Some(lanes) => {
                            for (var, v) in lanes.into_iter().zip(vs) {
                                self.builder.def_var(var, v);
                            }
                        }
                        None => {
                            let var = self.vars[p];
                            self.builder.def_var(var, vs[0]);
                        }
                    }
                }
                self.builder.ins().jump(header, &[]);
                Ok(())
            }
            Rhs::Op(op) => {
                if !core::op_is_pure(op) {
                    self.stack_check();
                }
                let v = self.emit_op_v(op)?;
                let v = self.fit(v);
                self.builder.ins().return_(&v);
                Ok(())
            }
            Rhs::If(cond, t, e) => {
                let c = self.atom(cond)?;
                let then_b = self.builder.create_block();
                let else_b = self.builder.create_block();
                self.builder.ins().brif(c, then_b, &[], else_b, &[]);
                let pending = self.pending;
                self.builder.switch_to_block(then_b);
                self.builder.seal_block(then_b);
                self.emit_term_tail(t)?;
                self.pending = pending;
                self.builder.switch_to_block(else_b);
                self.builder.seal_block(else_b);
                self.emit_term_tail(e)
            }
            Rhs::Case(scrut, arms) => {
                let s = self.atom(scrut)?;
                self.emit_case_tail(s, arms, 0)
            }
        }
    }

    fn emit_rhs(&mut self, rhs: &Rhs) -> Result<Vec<Value>, String> {
        match rhs {
            Rhs::Op(op) => {
                if !core::op_is_pure(op) {
                    self.stack_check();
                }
                self.emit_op_v(op)
            }
            Rhs::If(cond, t, e) => {
                let c = self.atom(cond)?;
                let then_b = self.builder.create_block();
                let else_b = self.builder.create_block();
                let merge_b = self.builder.create_block();
                for _ in 0..self.want.max(1) {
                    self.builder.append_block_param(merge_b, types::I64);
                }
                self.builder.ins().brif(c, then_b, &[], else_b, &[]);

                // what follows the join may not be pure: a path that still owes its stack check
                // makes it at the end of its branch
                let pending = self.pending;
                self.builder.switch_to_block(then_b);
                self.builder.seal_block(then_b);
                let tv = self.emit_term(t)?;
                self.stack_check();
                let tv = self.fit(tv);
                self.builder.ins().jump(merge_b, &tv);

                self.pending = pending;
                self.builder.switch_to_block(else_b);
                self.builder.seal_block(else_b);
                let ev = self.emit_term(e)?;
                self.stack_check();
                let ev = self.fit(ev);
                self.builder.ins().jump(merge_b, &ev);

                self.builder.switch_to_block(merge_b);
                self.builder.seal_block(merge_b);
                Ok(self.builder.block_params(merge_b).to_vec())
            }
            Rhs::Case(scrut, arms) => {
                let s = self.atom(scrut)?;
                self.emit_case(s, arms, 0)
            }
        }
    }

    fn emit_op(&mut self, op: &Op) -> Result<Value, String> {
        match op {
            Op::Atom(a) => self.atom(a),
            Op::Vec(o, t, args) if o.scalar_result() => self.vec_scalar(*o, *t, args),
            Op::Vec(..) => Err("a SIMD vector used as a scalar".into()),
            Op::Prim(o, l, r) => {
                let a = self.atom(l)?;
                let b = self.atom(r)?;
                // comparisons return I8; extended to I64 so every Core value
                // is uniformly i64 (bindable to an I64 Variable).
                let cmp = |me: &mut Self, cc| {
                    let c = me.builder.ins().icmp(cc, a, b);
                    me.builder.ins().uextend(types::I64, c)
                };
                Ok(match o.as_str() {
                    "+" => self.builder.ins().iadd(a, b),
                    "-" => self.builder.ins().isub(a, b),
                    "*" => self.builder.ins().imul(a, b),
                    "div" | "mod" => self.int_div(o == "div", a, b)?,
                    "band" | ".&." => self.builder.ins().band(a, b),
                    ".|." => self.builder.ins().bor(a, b),
                    "xor" => self.builder.ins().bxor(a, b),
                    // Cranelift masks the shift amount to the type width: mod 64, as the others
                    "shiftL" => self.builder.ins().ishl(a, b),
                    "shiftR" => self.builder.ins().sshr(a, b),
                    "==" => cmp(self, IntCC::Equal),
                    "<" => cmp(self, IntCC::SignedLessThan),
                    ">" => cmp(self, IntCC::SignedGreaterThan),
                    other => return Err(format!("operator '{other}' does not compile natively")),
                })
            }
            // float op: bitcast the i64 bit-pattern operands to f64, compute, and
            // bitcast the f64 result back into the i64 ABI slot.
            Op::PrimF(o, l, r) => {
                let a = self.atom(l)?;
                let b = self.atom(r)?;
                let af = self.builder.ins().bitcast(types::F64, MemFlags::new(), a);
                let bf = self.builder.ins().bitcast(types::F64, MemFlags::new(), b);
                // comparisons yield a Bool (i64 0/1); arithmetic yields an f64
                // that is bitcast back into the i64 ABI slot.
                let fcmp = |me: &mut Self, cc| {
                    let c = me.builder.ins().fcmp(cc, af, bf);
                    me.builder.ins().uextend(types::I64, c)
                };
                Ok(match o.as_str() {
                    "+." => {
                        let rf = self.builder.ins().fadd(af, bf);
                        self.builder.ins().bitcast(types::I64, MemFlags::new(), rf)
                    }
                    "-." => {
                        let rf = self.builder.ins().fsub(af, bf);
                        self.builder.ins().bitcast(types::I64, MemFlags::new(), rf)
                    }
                    "*." => {
                        let rf = self.builder.ins().fmul(af, bf);
                        self.builder.ins().bitcast(types::I64, MemFlags::new(), rf)
                    }
                    "/." => {
                        let rf = self.builder.ins().fdiv(af, bf);
                        self.builder.ins().bitcast(types::I64, MemFlags::new(), rf)
                    }
                    "==." => fcmp(self, FloatCC::Equal),
                    "<." => fcmp(self, FloatCC::LessThan),
                    ">." => fcmp(self, FloatCC::GreaterThan),
                    other => {
                        return Err(format!(
                            "float operator '{other}' does not compile natively"
                        ))
                    }
                })
            }
            // Int → Float (signed) and Float → Int (truncating). The f64 is
            // carried as its i64 bit-pattern, so bitcast at the boundaries.
            Op::IntToFloat(a) => {
                let x = self.atom(a)?;
                let f = self.builder.ins().fcvt_from_sint(types::F64, x);
                Ok(self.builder.ins().bitcast(types::I64, MemFlags::new(), f))
            }
            Op::FloatToInt(a) => {
                let x = self.atom(a)?;
                let f = self.builder.ins().bitcast(types::F64, MemFlags::new(), x);
                // saturating, like the interpreter (Rust `as`): NaN is 0 and a value out of range
                // the nearest `Int` (`fcvt_to_sint` traps on both)
                Ok(self.builder.ins().fcvt_to_sint_sat(types::I64, f))
            }
            // unary Float math via native Cranelift IEEE instructions.
            Op::FloatUnary(o, a) => {
                let x = self.atom(a)?;
                let f = self.builder.ins().bitcast(types::F64, MemFlags::new(), x);
                let r = match o.as_str() {
                    "sqrt" => self.builder.ins().sqrt(f),
                    "floor" => self.builder.ins().floor(f),
                    "abs" => self.builder.ins().fabs(f),
                    other => {
                        return Err(format!("float builtin '{other}' does not compile natively"))
                    }
                };
                Ok(self.builder.ins().bitcast(types::I64, MemFlags::new(), r))
            }
            Op::CallDirect(name, args, _) => {
                let (id, arity) = *self
                    .ids
                    .get(name)
                    .ok_or_else(|| format!("function '{name}' is not natively compilable"))?;
                if args.len() != arity {
                    return Err(format!("'{name}' called with wrong arity"));
                }
                let vals = self.atoms(args)?;
                let callee = self.module.declare_func_in_func(id, self.builder.func);
                let call = self.builder.ins().call(callee, &vals);
                Ok(self.builder.inst_results(call)[0])
            }
            Op::CallClosure(clos, args, _) => {
                let c = self.atom(clos)?;
                let vals = self.atoms(args)?;
                Ok(self.call_closure(c, &vals))
            }
            Op::MakeClosure { func, captures, .. } => {
                let (lam_id, _) = *self
                    .ids
                    .get(func)
                    .ok_or_else(|| format!("lambda '{func}' not declared"))?;
                // `{fn_ptr, dtor, copier, captures…}`: `dtor`/`copier` are the closure's generated
                // destructor and copier when it owns its heap captures, else 0. One with no
                // captures is the function's constant cell (`static_closure`), past its header.
                // (an owning closure with nothing captured has a destructor that only frees the
                // cell: a constant cell is never freed, so it needs none)
                if captures.is_empty() {
                    let data = self.static_closure(func, lam_id)?;
                    let gv = self.module.declare_data_in_func(data, self.builder.func);
                    let base = self.builder.ins().global_value(types::I64, gv);
                    let eight = self.builder.ins().iconst(types::I64, 8);
                    return Ok(self.builder.ins().iadd(base, eight));
                }
                let env = self.alloc(3 + captures.len());
                let fref = self.module.declare_func_in_func(lam_id, self.builder.func);
                let faddr = self.builder.ins().func_addr(types::I64, fref);
                self.builder.ins().store(MemFlags::new(), faddr, env, 0);
                let dtor = match self.ids.get(&format!("axion_drop_clo${func}")) {
                    Some(&(did, _)) => {
                        let dref = self.module.declare_func_in_func(did, self.builder.func);
                        self.builder.ins().func_addr(types::I64, dref)
                    }
                    None => self.builder.ins().iconst(types::I64, 0),
                };
                self.builder.ins().store(MemFlags::new(), dtor, env, 8);
                let copier = match self.ids.get(&format!("axion_copy_clo${func}")) {
                    Some(&(cid, _)) => {
                        let cref = self.module.declare_func_in_func(cid, self.builder.func);
                        self.builder.ins().func_addr(types::I64, cref)
                    }
                    None => self.builder.ins().iconst(types::I64, 0),
                };
                self.builder.ins().store(MemFlags::new(), copier, env, 16);
                for (i, cap) in captures.iter().enumerate() {
                    let cv = self.atom(cap)?;
                    self.builder
                        .ins()
                        .store(MemFlags::new(), cv, env, (i as i32 + 3) * 8);
                }
                Ok(env)
            }
            Op::MakeTuple(xs) => {
                let ptr = self.alloc(xs.len());
                for (i, a) in xs.iter().enumerate() {
                    let v = self.atom(a)?;
                    self.builder
                        .ins()
                        .store(MemFlags::new(), v, ptr, i as i32 * 8);
                }
                Ok(ptr)
            }
            Op::MakeRecord { con, fields, .. } => {
                let slots = self
                    .records
                    .con_slots(con)
                    .ok_or_else(|| format!("unknown constructor '{con}'"))?;
                let ptr = self.alloc(slots);
                self.store_tag(con, ptr);
                for (fname, a) in fields {
                    let off = self
                        .records
                        .field(fname)
                        .map(|(o, _)| o)
                        .ok_or_else(|| format!("unknown field '{fname}'"))?;
                    let v = self.atom(a)?;
                    self.builder.ins().store(MemFlags::new(), v, ptr, off);
                }
                Ok(ptr)
            }
            Op::MakeCon { con, args, .. } => {
                // unboxed enum constructor (all-nullary type): an immediate tag,
                // no allocation.
                if self.records.is_enum_con(con) {
                    let idx = self.records.con_index(con);
                    return Ok(self.builder.ins().iconst(types::I64, idx as i64));
                }
                // nullary constructor of a mixed type: tagged immediate
                // `(index<<1)|1` — distinguishable from an (aligned) heap pointer.
                if self.records.is_tagged_nullary(con) {
                    let imm = ((self.records.con_index(con) as i64) << 1) | 1;
                    return Ok(self.builder.ins().iconst(types::I64, imm));
                }
                // positional `data` value (with a tag if it is a sum type)
                let slots = self
                    .records
                    .con_slots(con)
                    .ok_or_else(|| format!("unknown constructor '{con}'"))?;
                let ptr = self.alloc(slots);
                self.store_tag(con, ptr);
                for (i, a) in args.iter().enumerate() {
                    let off = self.records.field_offset(con, i);
                    let v = self.atom(a)?;
                    self.builder.ins().store(MemFlags::new(), v, ptr, off);
                }
                Ok(ptr)
            }
            Op::UpdateRecord {
                base,
                fields,
                inplace,
                ..
            } => {
                let base_ptr = self.atom(base)?;
                // Linear Elision (§2): in-place mutates the base's block and returns it;
                // otherwise allocates a new one and copies the non-updated fields.
                let target = if *inplace {
                    base_ptr
                } else {
                    let first = &fields
                        .first()
                        .ok_or_else(|| "empty record update".to_string())?
                        .0;
                    let nfields = self
                        .records
                        .field(first)
                        .map(|(_, fs)| fs.len())
                        .ok_or_else(|| format!("unknown field '{first}'"))?;
                    let newptr = self.alloc(nfields);
                    for i in 0..nfields {
                        let off = i as i32 * 8;
                        let v = self
                            .builder
                            .ins()
                            .load(types::I64, MemFlags::new(), base_ptr, off);
                        self.builder.ins().store(MemFlags::new(), v, newptr, off);
                    }
                    newptr
                };
                for (fname, a) in fields {
                    let off = self
                        .records
                        .field(fname)
                        .map(|(o, _)| o)
                        .ok_or_else(|| format!("unknown field '{fname}'"))?;
                    let v = self.atom(a)?;
                    self.builder.ins().store(MemFlags::new(), v, target, off);
                }
                Ok(target)
            }
            Op::Field { name, rec } => {
                let off = self
                    .records
                    .field(name)
                    .map(|(o, _)| o)
                    .ok_or_else(|| format!("unknown field '{name}'"))?;
                let r = self.atom(rec)?;
                Ok(self.builder.ins().load(types::I64, MemFlags::new(), r, off))
            }
            Op::LoadRaw(a, off) => {
                let r = self.atom(a)?;
                Ok(self
                    .builder
                    .ins()
                    .load(types::I64, MemFlags::new(), r, *off))
            }
            Op::StoreRaw(ptr, off, val) => {
                let p = self.atom(ptr)?;
                let v = self.atom(val)?;
                self.builder.ins().store(MemFlags::new(), v, p, *off);
                Ok(v)
            }
            Op::FuncAddr(name) => {
                let (id, _) = *self
                    .ids
                    .get(name)
                    .ok_or_else(|| format!("FuncAddr of undeclared function '{name}'"))?;
                let fref = self.module.declare_func_in_func(id, self.builder.func);
                Ok(self.builder.ins().func_addr(types::I64, fref))
            }
            Op::PutStrLn(a) => {
                let v = self.atom(a)?;
                let callee = self
                    .module
                    .declare_func_in_func(self.println_id, self.builder.func);
                self.builder.ins().call(callee, &[v]);
                Ok(self.builder.ins().iconst(types::I64, 0)) // IO () → token
            }
            Op::PutStr(a) => {
                let v = self.atom(a)?;
                let callee = self
                    .module
                    .declare_func_in_func(self.print_id, self.builder.func);
                self.builder.ins().call(callee, &[v]);
                Ok(self.builder.ins().iconst(types::I64, 0)) // IO () → token
            }
            Op::ShowInt(a) => {
                let v = self.atom(a)?;
                let callee = self
                    .module
                    .declare_func_in_func(self.show_id, self.builder.func);
                let call = self.builder.ins().call(callee, &[v]);
                Ok(self.builder.inst_results(call)[0])
            }
            // --- arenas (§3) ---
            Op::WithArena { clos, .. } => {
                // creates the (sub-)arena, runs the closure with it, resets it at the end.
                let cv = self.atom(clos)?;
                let arena = self.rt_call(self.arena.new, &[]).ok_or("arena new")?;
                let r = self.call_closure(cv, &[arena]);
                self.rt_call(self.arena.reset, &[arena]);
                Ok(r)
            }
            Op::ArenaAlloc(a) => {
                let av = self.atom(a)?;
                let sz = self.builder.ins().iconst(types::I64, CELL_SIZE);
                Ok(self
                    .rt_call(self.arena.alloc, &[av, sz])
                    .ok_or("arena call")?)
            }
            Op::Promote(t, c) => {
                let tv = self.atom(t)?;
                let cv = self.atom(c)?;
                let sz = self.builder.ins().iconst(types::I64, CELL_SIZE);
                Ok(self
                    .rt_call(self.arena.promote, &[tv, cv, sz])
                    .ok_or("arena call")?)
            }
            Op::ArenaMark(a) => {
                let av = self.atom(a)?;
                Ok(self.rt_call(self.arena.mark, &[av]).ok_or("arena call")?)
            }
            Op::ArenaRelease(m) => {
                let mv = self.atom(m)?;
                self.rt_call(self.arena.release, &[mv]);
                Ok(self.builder.ins().iconst(types::I64, 0)) // () → token
            }
            // INLINE array access: emit the load/store directly instead of an opaque runtime call.
            // (the `_nobc` forms, proven in bounds by `bce.rs`, keep the check here: the Cranelift
            // `--dev` backend does not optimize around it, so dropping it would gain little)
            Op::RtCall { func, args, .. }
                if func == "axion_array_get"
                    || func == "axion_array_set"
                    || func == crate::bce::GET_NOBC
                    || func == crate::bce::SET_NOBC =>
            {
                let vals = self.atoms(args)?;
                let set_val =
                    (func == "axion_array_set" || func == crate::bce::SET_NOBC).then(|| vals[2]);
                self.array_access_inline(vals[0], vals[1], set_val)
            }
            Op::RtCall {
                func,
                args,
                returns,
            } => {
                let (id, _) = *self
                    .rt_fns
                    .get(func)
                    .ok_or_else(|| format!("unknown runtime builtin '{func}'"))?;
                let vals = self.atoms(args)?;
                let r = self.rt_call(id, &vals);
                Ok(r.unwrap_or_else(|| {
                    debug_assert!(!returns);
                    self.builder.ins().iconst(types::I64, 0)
                }))
            }
            Op::Ffi {
                name,
                args,
                arg_kinds,
                ret,
            } => {
                // FFI (§18): declare the C function with the right ABI and call it (symbol
                // resolved via dlsym). A `Float` arg/result is an F64 in an FP register; Axión's
                // Float is the f64 bit-pattern in an i64, so bitcast at the boundary. A narrow C
                // integer (`I32` = int, `U8`, …) is passed truncated to its width, extended as the
                // C ABI expects, and a narrow result is sign- or zero-extended back to 64 bits (the
                // callee leaves the upper bits undefined). A `()` result is a C `void`: nothing is
                // returned, and the value Axión sees is 0.
                use crate::ast::CTy;
                fn abi(t: CTy) -> AbiParam {
                    let p = AbiParam::new(match t {
                        CTy::F64 => types::F64,
                        CTy::I8 | CTy::U8 => types::I8,
                        CTy::I16 | CTy::U16 => types::I16,
                        CTy::I32 | CTy::U32 => types::I32,
                        CTy::I64 | CTy::Void | CTy::CStr => types::I64,
                    });
                    if t.narrow_bits().is_none() {
                        p
                    } else if t.is_signed() {
                        p.sext()
                    } else {
                        p.uext()
                    }
                }
                let kind = |i: usize| arg_kinds.get(i).map_or(CTy::I64, |k| k.ty);
                let mut sig = self.module.make_signature();
                for (i, _) in args.iter().enumerate() {
                    sig.params.push(abi(kind(i)));
                }
                if *ret != CTy::Void {
                    sig.returns.push(abi(*ret));
                }
                // Two imports may bind one C symbol at different C types (`write` with a String and
                // with an address argument): the symbol is declared once, and a call at another
                // signature goes through its address with its own signature.
                let (id, indirect) = match self.module.declare_function(name, Linkage::Import, &sig)
                {
                    Ok(id) => (id, false),
                    Err(e) => match self.module.get_name(name) {
                        Some(cranelift_module::FuncOrDataId::Func(id)) => (id, true),
                        _ => return Err(e.to_string()),
                    },
                };
                let vals = self.atoms(args)?;
                let vals: Vec<Value> = vals
                    .iter()
                    .enumerate()
                    .map(|(i, &v)| {
                        let p = abi(kind(i));
                        if kind(i).is_float() {
                            self.builder.ins().bitcast(types::F64, MemFlags::new(), v)
                        } else if kind(i).narrow_bits().is_some() {
                            self.builder.ins().ireduce(p.value_type, v)
                        } else {
                            v
                        }
                    })
                    .collect();
                let callee = self.module.declare_func_in_func(id, self.builder.func);
                let call = if indirect {
                    let addr = self.builder.ins().func_addr(types::I64, callee);
                    let sref = self.builder.import_signature(sig);
                    self.builder.ins().call_indirect(sref, addr, &vals)
                } else {
                    self.builder.ins().call(callee, &vals)
                };
                if *ret == CTy::Void {
                    return Ok(self.builder.ins().iconst(types::I64, 0));
                }
                let r = self.builder.inst_results(call)[0];
                if *ret == CTy::CStr {
                    // C keeps its string: the value is a fresh Axión copy
                    let (id, _) = *self
                        .rt_fns
                        .get("axion_str_from_cstr")
                        .ok_or("unknown runtime builtin 'axion_str_from_cstr'")?;
                    return self
                        .rt_call(id, &[r])
                        .ok_or_else(|| "axion_str_from_cstr returned nothing".to_string());
                }
                Ok(if ret.is_float() {
                    self.builder.ins().bitcast(types::I64, MemFlags::new(), r)
                } else if ret.narrow_bits().is_none() {
                    r
                } else if ret.is_signed() {
                    self.builder.ins().sextend(types::I64, r)
                } else {
                    self.builder.ins().uextend(types::I64, r)
                })
            }
            Op::ArrayNew { len, init, .. } => {
                let vals = self.atoms(&[len.clone(), init.clone()])?;
                let (id, _) = *self
                    .rt_fns
                    .get("axion_array_new")
                    .ok_or_else(|| "unknown runtime builtin 'axion_array_new'".to_string())?;
                let r = self.rt_call(id, &vals);
                Ok(r.unwrap_or_else(|| self.builder.ins().iconst(types::I64, 0)))
            }
            Op::Unsupported(m) => Err(format!("{m} does not compile natively (yet)")),
        }
    }

    /// Calls a runtime function by `FuncId`; returns the result if any.
    fn rt_call(&mut self, id: FuncId, args: &[Value]) -> Option<Value> {
        let callee = self.module.declare_func_in_func(id, self.builder.func);
        let call = self.builder.ins().call(callee, args);
        self.builder.inst_results(call).first().copied()
    }

    /// `case s of arms` — an `if` chain over the scrutinee. Patterns: `Int`
    /// (compare), variable/`_` (catch-all), tuple `(a, b)` (destructure by
    /// offset). Requires a catch-all at the end.
    /// The effective constructor tag of a scrutinee, by its type's category:
    /// unboxed enum → the value itself; boxed sum → the tag at offset 0; mixed →
    /// `(v & 1) ? (v >> 1) : load[v]` (immediate nullary vs heap pointer).
    fn case_eff_tag(&mut self, sval: Value, con: &str) -> Value {
        if self.records.is_enum_con(con) {
            return sval;
        }
        if !self.records.is_mixed_con(con) {
            return self
                .builder
                .ins()
                .load(types::I64, MemFlags::new(), sval, 0);
        }
        let bit = self.builder.ins().band_imm(sval, 1);
        let imm_b = self.builder.create_block();
        let ptr_b = self.builder.create_block();
        let merge = self.builder.create_block();
        self.builder.append_block_param(merge, types::I64);
        self.builder.ins().brif(bit, imm_b, &[], ptr_b, &[]);

        self.builder.switch_to_block(imm_b);
        self.builder.seal_block(imm_b);
        let ei = self.builder.ins().ushr_imm(sval, 1);
        self.builder.ins().jump(merge, &[ei]);

        self.builder.switch_to_block(ptr_b);
        self.builder.seal_block(ptr_b);
        // a mixed type with one field-carrying constructor stores no tag: a pointer IS it
        let ep = match self.records.pointer_tag(con) {
            Some(t) => self.builder.ins().iconst(types::I64, i64::from(t)),
            None => self
                .builder
                .ins()
                .load(types::I64, MemFlags::new(), sval, 0),
        };
        self.builder.ins().jump(merge, &[ep]);

        self.builder.switch_to_block(merge);
        self.builder.seal_block(merge);
        self.builder.block_params(merge)[0]
    }

    /// Tail-position `case`: same tag dispatch as `emit_case`, but each arm body is
    /// emitted in tail position (terminates directly) instead of producing a value
    /// merged by a phi — so a tail self-call inside an arm becomes a loop jump.
    fn emit_case_tail(
        &mut self,
        sval: Value,
        arms: &[(CPat, Term)],
        i: usize,
    ) -> Result<(), String> {
        let (pat, body) = &arms[i];
        match pat {
            CPat::Wild => self.emit_term_tail(body),
            CPat::Var(n) => {
                self.bind_val(n, sval);
                self.emit_term_tail(body)
            }
            CPat::Tuple(ps) => {
                for (j, p) in ps.iter().enumerate() {
                    if let CPat::Var(n) = p {
                        let v = self.builder.ins().load(
                            types::I64,
                            MemFlags::new(),
                            sval,
                            j as i32 * 8,
                        );
                        self.bind_val(n, v);
                    } else if !matches!(p, CPat::Wild) {
                        return Err("nested tuple pattern does not compile natively".into());
                    }
                }
                self.emit_term_tail(body)
            }
            CPat::Int(lit) => {
                if i + 1 >= arms.len() {
                    return Err("case without catch-all does not compile natively (yet)".into());
                }
                let k = self.builder.ins().iconst(types::I64, *lit);
                let cond = self.builder.ins().icmp(IntCC::Equal, sval, k);
                self.branch_arm_tail(cond, |s| s.emit_term_tail(body), sval, arms, i)
            }
            CPat::Con(con, subpats) => match self.records.tag(con) {
                None => {
                    self.destructure_con(con, subpats, sval)?;
                    self.emit_term_tail(body)
                }
                Some(_) if i + 1 >= arms.len() => {
                    self.destructure_con(con, subpats, sval)?;
                    self.emit_term_tail(body)
                }
                Some(tag) => {
                    let ktag = self.case_eff_tag(sval, con);
                    let kt = self.builder.ins().iconst(types::I64, tag as i64);
                    let cond = self.builder.ins().icmp(IntCC::Equal, ktag, kt);
                    self.branch_arm_tail(
                        cond,
                        |s| {
                            s.destructure_con(con, subpats, sval)?;
                            s.emit_term_tail(body)
                        },
                        sval,
                        arms,
                        i,
                    )
                }
            },
        }
    }

    /// A tail-position arm test: `then` (the matched arm) and `else` (the rest of
    /// the chain) each terminate — no merge block.
    fn branch_arm_tail(
        &mut self,
        cond: Value,
        then: impl FnOnce(&mut Self) -> Result<(), String>,
        sval: Value,
        arms: &[(CPat, Term)],
        i: usize,
    ) -> Result<(), String> {
        let then_b = self.builder.create_block();
        let else_b = self.builder.create_block();
        self.builder.ins().brif(cond, then_b, &[], else_b, &[]);
        let pending = self.pending;
        self.builder.switch_to_block(then_b);
        self.builder.seal_block(then_b);
        then(self)?;
        self.pending = pending;
        self.builder.switch_to_block(else_b);
        self.builder.seal_block(else_b);
        self.emit_case_tail(sval, arms, i + 1)
    }

    fn emit_case(
        &mut self,
        sval: Value,
        arms: &[(CPat, Term)],
        i: usize,
    ) -> Result<Vec<Value>, String> {
        let (pat, body) = &arms[i];
        match pat {
            CPat::Wild => self.emit_term(body),
            CPat::Var(n) => {
                self.bind_val(n, sval);
                self.emit_term(body)
            }
            CPat::Tuple(ps) => {
                for (j, p) in ps.iter().enumerate() {
                    match p {
                        CPat::Wild => {}
                        CPat::Var(n) => {
                            let v = self.builder.ins().load(
                                types::I64,
                                MemFlags::new(),
                                sval,
                                j as i32 * 8,
                            );
                            self.bind_val(n, v);
                        }
                        _ => return Err("nested tuple pattern does not compile natively".into()),
                    }
                }
                self.emit_term(body)
            }
            CPat::Int(lit) => {
                if i + 1 >= arms.len() {
                    return Err("case without catch-all does not compile natively (yet)".into());
                }
                let k = self.builder.ins().iconst(types::I64, *lit);
                let cond = self.builder.ins().icmp(IntCC::Equal, sval, k);
                let then_b = self.builder.create_block();
                let else_b = self.builder.create_block();
                let merge_b = self.builder.create_block();
                for _ in 0..self.want.max(1) {
                    self.builder.append_block_param(merge_b, types::I64);
                }
                self.builder.ins().brif(cond, then_b, &[], else_b, &[]);

                let pending = self.pending;
                self.builder.switch_to_block(then_b);
                self.builder.seal_block(then_b);
                let tv = self.emit_term(body)?;
                self.stack_check();
                let tv = self.fit(tv);
                self.builder.ins().jump(merge_b, &tv);

                self.pending = pending;
                self.builder.switch_to_block(else_b);
                self.builder.seal_block(else_b);
                let ev = self.emit_case(sval, arms, i + 1)?;
                self.stack_check();
                let ev = self.fit(ev);
                self.builder.ins().jump(merge_b, &ev);

                self.builder.switch_to_block(merge_b);
                self.builder.seal_block(merge_b);
                Ok(self.builder.block_params(merge_b).to_vec())
            }
            CPat::Con(con, subpats) => {
                // 1-constructor type (no tag) or last arm: destructure without
                // testing the tag (assumed exhaustive). Otherwise, compare the tag.
                match self.records.tag(con) {
                    None => {
                        self.destructure_con(con, subpats, sval)?;
                        self.emit_term(body)
                    }
                    Some(_) if i + 1 >= arms.len() => {
                        self.destructure_con(con, subpats, sval)?;
                        self.emit_term(body)
                    }
                    Some(tag) => {
                        let ktag = self.case_eff_tag(sval, con);
                        let kt = self.builder.ins().iconst(types::I64, tag as i64);
                        let cond = self.builder.ins().icmp(IntCC::Equal, ktag, kt);
                        let then_b = self.builder.create_block();
                        let else_b = self.builder.create_block();
                        let merge_b = self.builder.create_block();
                        for _ in 0..self.want.max(1) {
                            self.builder.append_block_param(merge_b, types::I64);
                        }
                        self.builder.ins().brif(cond, then_b, &[], else_b, &[]);

                        let pending = self.pending;
                        self.builder.switch_to_block(then_b);
                        self.builder.seal_block(then_b);
                        self.destructure_con(con, subpats, sval)?;
                        let tv = self.emit_term(body)?;
                        self.stack_check();
                        let tv = self.fit(tv);
                        self.builder.ins().jump(merge_b, &tv);

                        self.pending = pending;
                        self.builder.switch_to_block(else_b);
                        self.builder.seal_block(else_b);
                        let ev = self.emit_case(sval, arms, i + 1)?;
                        self.stack_check();
                        let ev = self.fit(ev);
                        self.builder.ins().jump(merge_b, &ev);

                        self.builder.switch_to_block(merge_b);
                        self.builder.seal_block(merge_b);
                        Ok(self.builder.block_params(merge_b).to_vec())
                    }
                }
            }
        }
    }

    /// Binds the sub-patterns (variables) of a constructor to its fields.
    fn destructure_con(&mut self, con: &str, subpats: &[CPat], sval: Value) -> Result<(), String> {
        for (j, p) in subpats.iter().enumerate() {
            match p {
                CPat::Wild => {}
                CPat::Var(n) => {
                    let off = self.records.field_offset(con, j);
                    let v = self
                        .builder
                        .ins()
                        .load(types::I64, MemFlags::new(), sval, off);
                    self.bind_val(n, v);
                }
                _ => return Err("nested pattern in a constructor does not compile natively".into()),
            }
        }
        Ok(())
    }
}

/// JIT-compiles the Core and runs `entry` (a parameterless function). Returns `Some(n)`
/// if `entry :: Int` (the caller prints `n`); `None` if `:: IO ()` (the effects
/// have already been executed during the run).
#[allow(clippy::too_many_arguments)]
pub fn run(module: &ast::Module, entry: &str, fns: Vec<CoreFn>) -> Result<Option<i64>, String> {
    let entry_ok = fns
        .iter()
        .find(|f| f.name == entry)
        .map(|f| f.params.is_empty())
        .unwrap_or(false);
    if !entry_ok {
        return Err(format!(
            "'{entry}' must be a native function (Int/IO) with no parameters"
        ));
    }

    // FFI (§18): carrega as bibliotecas do utilizador (RTLD_GLOBAL) antes de o
    // JIT to resolve symbols via `dlsym` (`symbol_lookup_fn`).
    crate::ffi::load_libs(&module.foreign_libs())?;

    let mut cg = Cg::new(RecordInfo::build(module))?;
    let fns = cg.declare_all(fns)?;
    for f in &fns {
        let mut ctx = cg.build(f)?;
        let id = cg.ids[&f.name].0;
        cg.module
            .define_function(id, &mut ctx)
            .map_err(|e| e.to_string())?;
        cg.module.clear_context(&mut ctx);
    }
    cg.module
        .finalize_definitions()
        .map_err(|e| e.to_string())?;

    // Bridge the program arguments into the runtime (`axion-rt`'s ARGS). The `--release` path gets
    // them from C `main` via `axion_set_args`; the JIT's `main` takes none, so feed PROG_ARGS here.
    if let Some(args) = crate::PROG_ARGS.get() {
        axion_rt::set_args_rs(args);
    }

    let code = cg.module.get_finalized_function(cg.ids[entry].0);
    // SAFETY: `code` is a finalized JIT function pointer with the declared
    // ABI (extern "C" fn() -> i64); Cranelift guarantees the signature.
    let f: extern "C" fn() -> i64 = unsafe { std::mem::transmute(code) };
    // Run on a thread with a large stack (lazily committed — only touched pages
    // cost memory) so deep NON-tail recursion doesn't overflow the small default
    // stack; it grows toward RAM and, at worst, hits the clean OOM abort.
    let val = std::thread::scope(|s| {
        std::thread::Builder::new()
            .stack_size(EVAL_STACK_SIZE)
            .spawn_scoped(s, || {
                // running out of it ends with `axion: stack exhausted …`, as a native binary does
                let _guard = axion_rt::stack_guard::enter(EVAL_STACK_SIZE);
                f()
            })
            .map_err(|e| format!("spawn eval thread: {e}"))?
            .join()
            .map_err(|_| "eval thread panicked".to_string())
    });
    let val = val?;

    if std::env::var("AXION_HEAP_STATS").is_ok() {
        // Counters live in the one runtime (`axion-rt`, `heap-stats` feature); reading them here
        // reports the SAME allocator both native backends use.
        let (allocs, frees, news, resets, cells) = axion_rt::heap_stats();
        eprintln!("heap: {allocs} allocs, {frees} frees");
        if news > 0 || cells > 0 {
            eprintln!("arena: {news} news, {resets} resets, {cells} cells");
        }
    }

    let result = module
        .funcs
        .iter()
        .find(|f| f.name == entry)
        .and_then(|f| f.sig.as_ref())
        .map(result_type);
    // `main :: Float` carries its f64 bit-pattern in the i64 ABI: reinterpret
    // and print here (the caller only knows how to print an Int).
    if result.is_some_and(is_float) {
        println!("{}", f64::from_bits(val as u64));
        return Ok(None);
    }
    // `main :: Bool` is an i64 0/1: print like the interpreter (`true`/`false`).
    if result.is_some_and(is_bool) {
        println!("{}", val != 0);
        return Ok(None);
    }
    let returns_int = result.map(is_int).unwrap_or(true);
    Ok(returns_int.then_some(val))
}

/// Emits the Cranelift IR (text) of the Core functions, without JIT
/// (`--emit clif`). The stream-fusion pass runs inside `core::lower`; the
/// `--fuse` flag is threaded through so the dump matches the JIT's code.
#[allow(clippy::too_many_arguments)]
pub fn emit_ir(module: &ast::Module, fns: Vec<CoreFn>) -> Result<String, String> {
    if fns.is_empty() {
        return Ok("; no natively compilable function (Int core).\n".into());
    }
    let mut cg = Cg::new(RecordInfo::build(module))?;
    let fns = cg.declare_all(fns)?;
    let mut out = String::new();
    for f in &fns {
        let ctx = cg.build(f)?;
        out.push_str(&format!("{}\n", ctx.func.display()));
    }
    Ok(out)
}

/// Emit the `--dev`/Cranelift CLIF for `lowered` AND the reclamation-TV symbol maps (§6). The CLIF
/// text names functions/callees by `FuncId` index (`u0:N`), not symbol; the maps let
/// `codegen_tv::observed_clif` resolve those indices back to the reclamation tokens
/// `codegen_tv::expected` produces — so the Cranelift backend's emitted frees can be checked 1:1
/// against the Core `Drop` sites, exactly as the LLVM path is. Lowering is done by the caller so
/// EXPECTED and OBSERVED share identical Core.
/// CLIF text + the reclamation-TV symbol maps: `(clif, fn_names, reclaim_callees)`, all keyed by
/// `FuncId` index (see [`Cg::reclaim_tv_maps`]).
pub type TvClif = (String, HashMap<u32, String>, HashMap<u32, String>);

pub fn emit_ir_tv(lowered: &core::Lowered, records: RecordInfo) -> Result<TvClif, String> {
    let mut cg = Cg::new(records)?;
    let fns = cg.declare_all(lowered.fns.clone())?;
    let mut out = String::new();
    for f in &fns {
        let ctx = cg.build(f)?;
        out.push_str(&format!("{}\n", ctx.func.display()));
    }
    let (fn_names, reclaim) = cg.reclaim_tv_maps();
    Ok((out, fn_names, reclaim))
}
