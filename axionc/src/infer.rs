#![allow(clippy::pedantic)]
//! Type inference — Hindley-Milner (Algorithm W) for the L0/L1 subset.
//!
//! Runs alongside the linearity analysis (`check.rs`): linearity handles
//! *how many times* a resource is used (multiplicities); inference handles
//! *what type* it has. Emits `AX0200` (type mismatch) and `AX0201`
//! (infinite type / occurs-check).
//!
//! Supports: literals, functions (multi-clause, pattern matching), application,
//! `let`/`where` with generalization, `if`, `case`, records (construction,
//! update, selectors) and the builtins. The arrow multiplicities are
//! ignored here (they are `check.rs`'s job).

use crate::ast::*;
use crate::diag::{Diagnostic, Diagnostics};
use crate::fxhash::{HashMap, HashSet};
/// Per constrained function, one `(constraint var, dispatch)` entry per constraint
/// — the dispatch is `(param index, nested?)` or `None` if no param carries the var.
/// A constraint variable's dispatch: the parameter index and the var's path inside it.
type Dispatch = Option<(usize, Vec<usize>)>;
type ConstraintMeta = HashMap<String, Vec<(String, Dispatch)>>;

#[derive(Clone, Debug, PartialEq)]
enum Ty {
    Var(u32),
    Con(String, Vec<Ty>),
    Fun(Box<Ty>, Box<Ty>),
    Tuple(Vec<Ty>),
}

#[derive(Clone)]
struct Scheme {
    vars: Vec<u32>,
    ty: Ty,
}

/// The typing environment: name → type scheme. The globals (built-ins, constructors, every
/// top-level function) are built once by `setup` and then shared by every scope (`freeze`); a
/// scope only copies its own locals. It used to be one map copied whole at every clause, `where`
/// and `let`, hundreds of global entries each time, which was most of what inference cost.
#[derive(Clone, Default)]
struct Env {
    globals: std::rc::Rc<HashMap<String, Scheme>>,
    /// the global schemes with free type variables (top-level functions without a signature,
    /// typed by their uses): `generalize` must not quantify over those variables
    open_globals: std::rc::Rc<[(String, Scheme)]>,
    locals: HashMap<String, Scheme>,
    /// what each `insert` replaced, newest last: a scope takes a [`Env::mark`] and undoes its
    /// bindings with [`Env::restore`], so entering one costs nothing (copying the locals at every
    /// `case` arm, lambda and `let` made a long `do` block quadratic)
    undo: Vec<(String, Option<Scheme>)>,
    /// the locals bound to a scheme with a type variable it does not quantify, in binding order
    /// (a name may repeat): the only locals that can hold a free variable for `generalize`, which
    /// walked every local in scope at every `let`. A type without such a variable never gains
    /// one (a substitution only replaces variables). Trimmed with `undo`.
    open: Vec<String>,
    /// `open.len()` before each `undo` entry, so [`Env::restore`] trims it in step
    open_marks: Vec<usize>,
}

/// `s` has a type variable it does not quantify (it may still be refined by unification).
fn scheme_open(s: &Scheme) -> bool {
    let mut fv = HashSet::default();
    free_vars(&s.ty, &mut fv);
    fv.iter().any(|v| !s.vars.contains(v))
}

impl Env {
    fn new() -> Self {
        Self::default()
    }

    /// A local shadows a global of the same name.
    fn get(&self, name: &str) -> Option<&Scheme> {
        self.locals.get(name).or_else(|| self.globals.get(name))
    }

    fn insert(&mut self, name: String, scheme: Scheme) {
        self.open_marks.push(self.open.len());
        if scheme_open(&scheme) {
            self.open.push(name.clone());
        }
        let old = self.locals.insert(name.clone(), scheme);
        self.undo.push((name, old));
    }

    /// The point a scope starts at: [`Env::restore`] undoes every binding made after it.
    fn mark(&self) -> usize {
        self.undo.len()
    }

    /// Undo the bindings made since `mark`, newest first (a shadowed one comes back).
    fn restore(&mut self, mark: usize) {
        while self.undo.len() > mark {
            if let Some((name, old)) = self.undo.pop() {
                match old {
                    Some(s) => self.locals.insert(name, s),
                    None => self.locals.remove(&name),
                };
            }
            if let Some(m) = self.open_marks.pop() {
                self.open.truncate(m);
            }
        }
    }

    /// Every binding made so far becomes a shared global (`setup`, once the environment holds
    /// the built-ins, the constructors and the top-level functions).
    fn freeze(self) -> Self {
        let mut globals = (*self.globals).clone();
        globals.extend(self.locals);
        let mut open: Vec<(String, Scheme)> = globals
            .iter()
            .filter(|(_, s)| {
                let mut fv = HashSet::default();
                free_vars(&s.ty, &mut fv);
                s.vars.iter().for_each(|q| {
                    fv.remove(q);
                });
                !fv.is_empty()
            })
            .map(|(n, s)| (n.clone(), s.clone()))
            .collect();
        open.sort_by(|a, b| a.0.cmp(&b.0));
        Self {
            globals: std::rc::Rc::new(globals),
            open_globals: open.into(),
            locals: HashMap::default(),
            undo: Vec::new(),
            open: Vec::new(),
            open_marks: Vec::new(),
        }
    }

    /// The schemes that can hold free type variables: the locals, and the open globals that no
    /// local shadows (the others are closed, so they cannot hold one).
    fn open_schemes(&self) -> impl Iterator<Item = &Scheme> {
        // each open local's CURRENT scheme (once per name); the others are closed
        let mut seen = HashSet::default();
        self.open
            .iter()
            .filter(move |n| seen.insert(n.as_str()))
            .filter_map(|n| self.locals.get(n))
            .chain(
                self.open_globals
                    .iter()
                    .filter(|(n, _)| !self.locals.contains_key(n))
                    .map(|(_, s)| s),
            )
    }
}
/// The arms an or-pattern expanded to: their shared body span and the names they bind.
type OrArmKey = (Span, Vec<String>);

struct Infer<'a> {
    subst: HashMap<u32, Ty>,
    counter: u32,
    diags: &'a mut Diagnostics,
    /// constructor → (record type, typed fields)
    cons: HashMap<String, (String, Vec<(String, Ty)>)>,
    /// record type → typed fields (for update)
    records: HashMap<String, Vec<(String, Ty)>>,
    /// typeclass method → (class, dispatch parameter index). The index
    /// is the position of the 1st parameter whose type is the class variable.
    method_meta: HashMap<String, (String, Option<usize>)>,
    /// instance obligations collected at method uses, discharged at the end.
    obligations: Vec<Obl>,
    /// uses of the polymorphic `++`, with the operand type — resolved at the end:
    /// a `String` use is rewritten to native `strAppend` (`++#str`), otherwise it
    /// stays `++` (the prelude's list `append`).
    concat_uses: Vec<(String, Span, Ty)>,
    /// data type → its constructor names, for exhaustiveness checking.
    data_cons: HashMap<String, Vec<String>>,
    /// `case` sites (scrutinee type, patterns, span), checked for exhaustiveness
    /// at the end (once the scrutinee type is fully resolved).
    case_uses: Vec<(Ty, Vec<Pat>, Span)>,
    /// uses of constrained functions, for monomorphization.
    spec_obligations: Vec<SpecObl>,
    /// Uses of a function with SEVERAL constraints: the type of each constraint's variable at
    /// the use, in the order of the constraints (`describe :: (Eq a, Show a) => …` at `Int` →
    /// `[Int, Int]`), specialized like a single-constraint use (`describe$Int$Int`).
    multi_spec_obligations: Vec<(String, Vec<Ty>, Span, String)>,
    /// constrained function → one entry per constraint `(constraint var, dispatch)`,
    /// in constraint order. The dispatch is the param index carrying the constraint
    /// var and whether the var is NESTED (`Maybe a` → the element is the param's
    /// type argument) vs the param itself. A MULTI-constraint function (a
    /// `(Show a, Show b) =>` instance) specializes on the whole vector, keyed by the
    /// joined mangle (`$Int$Bool`); each method use rewrites via its own cvar (see
    /// `cvar_ivars`). Single-constraint is the length-1 case (unchanged behaviour).
    constrained_meta: ConstraintMeta,
    /// constrained function → the inference var each constraint var was instantiated
    /// to while checking its body (constraint order). Used to tell WHICH constraint a
    /// polymorphic method use dispatches over, so a 2-param instance rewrites each
    /// field at the right type. Only consulted for multi-constraint functions.
    cvar_ivars: HashMap<String, Vec<Ty>>,
    /// functions that reference an unspecializable constrained function (constraint
    /// var not a direct parameter) — they cannot be specialized.
    refs_unspec: HashSet<String>,
    /// generic-owning function → its owned `%1` params (Phase B): (param index,
    /// type var name, positional path of the var inside the param type). Only
    /// UNCONSTRAINED functions (the constrained ones are already specialized
    /// by the typeclass pipeline).
    owned_meta: HashMap<String, OwnedParamMeta>,
    /// uses of generic-owning functions, for monomorphization.
    own_obligations: Vec<OwnObl>,
    /// `(function, param index)` entries of `owned_meta` that are there because the param is a
    /// container BORROWED by the function whose type variable is also in the result (`lookupI ::
    /// Int -> List (Int, v) -> Maybe v`): the generic body returns the table's own element, and
    /// only a clone at the concrete type copies it. Specialized only at heap types.
    interior_params: HashSet<(String, usize)>,
    /// a borrowed-interior function over SEVERAL variables: its borrowed params, in order (its
    /// `owned_meta` entry is at `MULTI_INTERIOR`, over the tuple of these params)
    interior_multi: HashMap<String, Vec<usize>>,
    /// the same shape in a CONSTRAINED function (`lookup :: Eq k => k -> List (k, v) -> Maybe v`):
    /// (param index, paths of its one non-constraint variable). Its class clone (`lookup$String`)
    /// is cloned again at the value type (`lookup$String$String`).
    /// The bool: the param is owned (`%1`), so the clone is made at a scalar type too.
    class_interior: HashMap<String, (usize, VarPaths, bool)>,
    class_interior_obls: Vec<OwnObl>,
    /// for the functions above (`owned_meta`, `class_interior`): each signature variable's
    /// inference type in the body, so a clone's substitution can be carried into the calls it
    /// makes (`firstOf$String` calls `grabHead$String`)
    sig_var_tys: HashMap<String, HashMap<String, Ty>>,
    /// functions whose signature has no type variable (`main`): a type variable left free in
    /// their body stands for no caller's type, so the owning specializer may default it
    mono_fns: HashSet<String>,
    /// classes with a declared constraint in the scope of the function being inferred.
    cur_constraints: Vec<String>,
    /// name of the function being inferred (key of the resolutions, with the span).
    cur_fn: String,
    /// Phase 4: constructor call-site return types (span → concrete Ty).
    /// Recorded at `Expr::Con` / `Expr::App` with a constructor head / `Expr::RecordCon`
    /// and threaded to the lowering so `MakeCon.ty` carries the mangled concrete key
    /// (`List$P`) instead of just the type head (`List`).
    con_ret_tys: HashMap<Span, Ty>,
    /// `newArray` call span → the inferred element type (for monomorphized
    /// array destructor generation, analog to `con_ret_tys`).
    array_ret_tys: HashMap<Span, Ty>,
    /// Every element type put into an `Array` (`newArray`'s initial value, `setArray`'s
    /// value), by the occurrence span: the native backends store elements as raw words with no
    /// ownership, so a HEAP element must be rejected there (AX0914). Resolved in
    /// `heap_array_elems`.
    arr_elems: Vec<(Ty, Span)>,
    /// Each use of a generic binding by name: use span → (name, its instantiated type). An
    /// AX0914 site reached through a generic function at a concrete element type is clonable
    /// there (`array_spec_sites`).
    inst_sites: HashMap<Span, (String, Ty)>,
    /// The use spans `heap_array_elems` found where a generic function is instantiated at a
    /// concrete, copyable element type (a clone at that type would compile natively).
    clonable_array_uses: Vec<Span>,
    /// Each use of a generic binding: (scheme var → the fresh var it was instantiated to, use
    /// span). Traces an element type that is still a type variable at `newArray`/`setArray`
    /// out to the call sites that fix it.
    inst_uses: Vec<(HashMap<u32, u32>, Span)>,
    /// Each use of a generic binding by name: (the function using it, the name, the scheme's
    /// type, its instantiation) — checked for function types at a type variable an arrow ends
    /// in (`Arity::generic_fn`).
    fn_var_sites: Vec<(String, String, Ty, HashMap<u32, u32>)>,
    /// For each signed top-level function, its scheme var → the fresh var its BODY was checked
    /// against (`check_body`).
    body_insts: Vec<HashMap<u32, u32>>,
    /// Phase 4: result type at each application span (for the concrete drop key of
    /// a call/rtcall-bound local of a parametric heap type).
    call_ret_tys: HashMap<Span, Ty>,
    /// Closure-linearity: each USER lambda's param type keyed by the param's `Pat::Var`
    /// span, so the lifted lambda's owned-heap params get a concrete drop key (an eta
    /// lambda instead derives them from the wrapped callable's signature). Merged into
    /// `makecon_tys`; param spans are disjoint from call/con/array spans.
    lam_param_tys: HashMap<Span, Ty>,
    /// each function's lambda parameter spans (`lam_param_tys` keys), so a specialization clone
    /// of it can give its lambdas the clone's types (`SpecPlan::lam_tys`)
    lam_params_of: HashMap<String, Vec<Span>>,
    /// each function's lambda spans (`lam_full_tys` keys), so a specialization clone of it can
    /// give its lambdas the arrows of the clone's types (`SpecPlan::arrows`)
    lams_of: HashMap<String, Vec<Span>>,
    /// each function's constructor/tuple/record and application spans (`con_ret_tys` and
    /// `call_ret_tys` keys), so a specialization clone of it can give the values it builds and
    /// the calls it makes the clone's types (`SpecPlan::con_tys`)
    con_spans_of: HashMap<String, Vec<Span>>,
    /// the user's generic functions holding a lambda (outside local functions): their generic
    /// body is not native (the lambda may own a value of a variable's type), so each call is
    /// cloned, at a scalar type too
    lambda_fns: HashSet<String>,
    /// Closure-argument linearity: each USER lambda's FULL type (`param… -> result`) keyed by
    /// the lambda's own span, so a CAPTURING lambda at a HOF arrow slot can be lifted to a
    /// concretely-signed top-level function (`infer_lambda_site_types`). Distinct from
    /// `lam_param_tys` (individual param types for drop keys); this is the whole arrow chain.
    lam_full_tys: HashMap<Span, Ty>,
    /// Each variable occurrence's type, by span; filled only when `record_var_tys` is set
    /// (`infer_lambda_site_types`).
    var_use_tys: HashMap<Span, Ty>,
    record_var_tys: bool,
    /// Phase 1b: each integer-literal expression's fresh type var (span → var), so a
    /// literal resolved to `Integer` by context is rewritten `fromInt n`, and an
    /// unconstrained one defaults to `Int`.
    int_lit_vars: Vec<(Span, Ty)>,
    /// each signed function's (name, span, signature, instantiated signature): its type
    /// variables are checked to stay general once the literals are resolved
    sig_checks: Vec<(String, Span, Type, Ty)>,
    /// Spans of integer literals in PATTERN position (subset of `int_lit_vars` spans). A
    /// user-numeric literal is overloadable only in EXPRESSION position (rewritten to a
    /// `fromInteger` call); a pattern literal cannot be, so one resolving to a user type is an
    /// error rather than a silent miscompile.
    int_lit_pat_spans: crate::fxhash::HashSet<Span>,
    /// `where`-local RETURN types, keyed by the lifted mangled name (`parent$local`).
    /// A `where`-local has no signature, so it was absent from `fn_ret_ty` at lowering —
    /// a call to one that returns an owned heap value (`where sd = getEnv …`) got no
    /// produce key, so Auto-Drop inserted no drop and the drop-verifier saw no ownership:
    /// a re-materialized copy borrowed-then-abandoned leaked, unseen (an AX0911
    /// false-negative). Recorded here (the full arrow type; the RESULT is reified in
    /// `finish`) so the lowering can key those calls like any signed function's.
    where_ret_tys: HashMap<String, Ty>,
    /// A generic `where`-local's quantified vars (sorted; fresh per generalization, so they
    /// identify it) → its lifted `parent$local` name.
    where_poly: HashMap<Vec<u32>, String>,
    /// Each use of a generic `where`-local: its lifted name and the instantiation. The lowering
    /// needs the local's CONCRETE parameter types (to own, free and copy heap parts); a local
    /// used at one type gets that type (`finish`).
    where_insts: Vec<(String, HashMap<u32, u32>)>,
}

/// An obligation `class C over type T`, collected at a method use and
/// discharged at the end (with the substitution resolved): T concrete → there must be
/// an instance; T variable → must be covered by a constraint in scope.
struct Obl {
    class: String,
    method: String,
    ty: Ty,
    span: Span,
    scope: Vec<String>,
    /// function where the use occurs — part of the resolution key, because the spans
    /// (byte offsets) of the prelude and the user file collide.
    func: String,
}

/// A use of a CONSTRAINED FUNCTION (`f :: C a => …`) — collected for
/// monomorphization: if the constraint var resolves to a concrete type at the
/// call-site, `f` is specialized to that type.
struct SpecObl {
    target: String, // the constrained function called
    ty: Ty,         // the type of the constraint var at this use
    span: Span,
    func: String, // function where the use occurs (caller)
}

/// A use of a GENERIC-OWNING function (`f :: … List a %1 …`, UNCONSTRAINED) —
/// collected for Phase B monomorphization (the generic-owning corner): if the
/// owned parameter's type var resolves to a concrete type at the call-site, `f`
/// is specialized to that type, so the parameter's drop-type key resolves and
/// Per-parameter type-variable info: `(param_index, [(var_name, path)])`.
/// Each type variable of a type with its position path (`var_paths`).
type VarPaths = Vec<(String, Vec<usize>)>;
type OwnedParamMeta = Vec<(usize, VarPaths)>;
/// The `owned_meta` param index of a borrowed-interior function over several variables: the
/// obligation's param is the tuple of its borrowed params (`interior_multi`).
const MULTI_INTERIOR: usize = usize::MAX;
/// A borrowed-interior call inside a generic caller: its span, the callee, the callee variables'
/// types and the elements they sit in (`interior_elems`), all in the caller's body.
type InteriorCall = (Span, String, Vec<Ty>, Vec<Ty>);

/// the body deep-drops through the monomorphized destructor.
struct OwnObl {
    target: String,                  // the generic-owning function called
    vars: Vec<(String, Vec<usize>)>, // (var_name, path) for each type var
    param_ty: Ty,                    // the inferred type of the owned `%1` parameter at this use
    span: Span,
    func: String,   // function where the use occurs (caller)
    interior: bool, // a borrowed-container param (`interior_params`), not an owned one
}

/// The inference result for monomorphization: the direct rewrites
/// (`(function, span) → name`) and the plan of specialized functions to materialize.
pub struct Mono {
    pub resolutions: HashMap<(String, Span), String>,
    pub specs: Vec<SpecPlan>,
    /// Phase 4: constructor call-site return types (span → concrete AST Type)
    pub makecon_tys: HashMap<Span, Type>,
    /// Phase 2c: `newArray` call-site return types (span → Array element type)
    pub array_tys: HashMap<Span, Type>,
    /// The number of arrows of the type at each lambda (its own span) and of the result of each
    /// application whose result is a function: a native closure takes exactly as many arguments
    /// as its type has arrows (`core::eta_expand` makes every lambda and call agree)
    pub arrows: Arity,
    /// Spans where a HEAP value is put into an `Array` (directly, or through a generic function
    /// instantiated at a heap type), with the element type shown: rejected natively (AX0914).
    pub heap_array_elems: Vec<(Span, String)>,
    /// The AX0914 sites a clone removes: a use of the generic function `name` at a span where
    /// its type is fully concrete (`type`) and its array elements are copyable there.
    pub array_spec_sites: Vec<(Span, String, Type)>,
    /// Phase 1b: integer-literal spans that resolved to `Integer` (rewritten `fromInt n`).
    pub integer_lits: crate::fxhash::HashSet<Span>,
    /// Phase 1b: integer-literal (EXPRESSION) spans that resolved to a USER numeric type with a
    /// `Num` instance → rewritten `fromInteger$<T> n` (literal overloading). span → type head.
    pub user_lits: crate::fxhash::HashMap<Span, String>,
    /// Monomorphic `show`/`showArg` functions synthesized for shapes with no
    /// usable nominal instance: TUPLES (`show$(Int,Int)`) and MULTI-PARAM derived
    /// data (`show$Either$Int$Bool`). Injected after inference (see
    /// `analyze_module`). Each component/field is shown at its OWN concrete type,
    /// so the single-`t` monomorphizer never holds two type vars at once — the
    /// reason this sidesteps the 2-param dispatch limit.
    pub synth_shows: Vec<Func>,
    /// `where`-local return types (mangled `parent$local` → concrete RESULT AST Type),
    /// merged into the lowering's `fn_ret_ty` so a call to a heap-returning `where`-local
    /// carries a produce key (Auto-Drop reclaims it; the verifier sees the ownership).
    pub where_ret_tys: HashMap<String, Type>,
    /// `where`-local PARAM types (mangled `parent$local` → per-position `Some(concrete AST Type)`,
    /// `None` where the param is non-ground/unrepresentable). A `where`-local has no written
    /// signature, so the lowering uses THIS (instead of `f.sig`) to decide which of its heap params
    /// it OWNS and must reclaim — without it a move-consumer `where`-local leaks its heap params and
    /// the drop-verifier, seeing no ownership, misses it (an AX0911 false-negative).
    pub where_param_tys: HashMap<String, Vec<Option<Type>>>,
}

/// An owning-generic call inside a generic function: (span, callee, the callee's variables at
/// the caller's types, when they resolve).
type OwningCall = (Span, String, Option<Vec<Ty>>);

/// Instruction to clone `src` into a monomorphic function `name`, substituting
/// the type variable `tyvar` by the concrete type `repl` in the signature, and
/// rewriting the internal uses (span → direct name: methods→`m$T`,
/// self-recursion→`name`, owning-generic calls→`g$T`). Used by the typeclass
/// pipeline (where `repl` is the class type, e.g. `Eq a` resolved to `Int`)
/// and by Phase B's owning-generic pipeline (where `subs` maps each type var to
/// its concrete replacement type, e.g. `[(a, P), (b, Q)]` for multi-var).
pub struct SpecPlan {
    pub src: String,
    pub name: String,
    pub subs: Vec<(String, Type)>,
    pub rewrites: HashMap<Span, String>,
    /// the clone's lambda parameters at its concrete types: (the parameter's `Pat::Var` span in
    /// the source, its type in this clone). `materialize_specs` moves those parameters to spans of
    /// their own and records these types there, so the lambdas the clone lifts own and free
    /// values of the clone's types (the source's spans hold its generic `List a`).
    pub lam_tys: Vec<(Span, Type)>,
    /// the values the clone builds (constructors, tuples, records) at its concrete types: (the
    /// node's span in the source, its type in this clone), moved and recorded like `lam_tys`, so
    /// a `[x]` in `g$String` is a `List$String` its destructor frees, not a `List a` (no key: the
    /// cell and its String leaked)
    pub con_tys: Vec<(Span, Type)>,
    /// the lambdas and function-valued applications whose type has another number of arrows in
    /// the clone than in the source (`konst v = \\x -> v` at `v : Int -> Int`): (the node's span
    /// in the source, its arrows in this clone), moved to spans of their own and recorded in
    /// `Arity::spans` by `materialize_specs`, so the clone's closures take as many arguments as
    /// its callers pass
    pub arrows: Vec<(Span, usize)>,
}

/// Entry point: infers and checks the module's types. Returns the monomorphic
/// method resolutions (`(function, use span) → impl name`), so that
/// monomorphization rewrites the uses as direct calls. The
/// key includes the function because the prelude's and the user's spans collide.
/// Whole-module type inference (§16): the setup + every function body + the
/// post-passes. Unchanged in behavior; the body is now split into [`setup`],
/// [`Infer::check_body`] and [`Infer::finish`] so the salsa engine can run
/// inference for a SUBSET of functions (`crate::db`).
pub fn infer(module: &Module, diags: &mut Diagnostics) -> Mono {
    crate::verify::reset_defaulted();
    let (mut inf, env) = setup(module, diags);
    crate::phase_mark("  inference: setup");
    for f in &module.funcs {
        inf.check_body(&env, f);
    }
    crate::phase_mark("  inference: bodies");
    let m = inf.finish(module);
    crate::phase_mark("  inference: finish");
    m
}

/// Inference over ONLY the functions in `names` (with every callee among them), against the
/// whole module's signature environment: the array-element specialization (`lib.rs`) re-infers
/// what the program reaches, not the whole prelude, in each of its rounds.
pub fn infer_reachable(
    module: &Module,
    names: &crate::fxhash::HashSet<String>,
    diags: &mut Diagnostics,
) -> Mono {
    let (mut inf, env) = setup(module, diags);
    for f in module.funcs.iter().filter(|f| names.contains(&f.name)) {
        inf.check_body(&env, f);
    }
    inf.finish(module)
}

/// Diagnostics from inferring ONLY `funcs`, against `module`'s (body-independent)
/// signature environment. For a function that is ISOLATED — annotated and calling
/// only annotated/builtin/constructor names — this reproduces its whole-module
/// diagnostics exactly, because its inference never touches another function's
/// placeholder type var. The salsa engine memoizes this per declaration; a
/// differential test (`tests/salsa.rs`) guards the "reproduces exactly" claim.
#[cfg_attr(not(feature = "salsa"), allow(dead_code))]
pub fn infer_partial(module: &Module, funcs: &[&Func], diags: &mut Diagnostics) {
    let (mut inf, env) = setup(module, diags);
    for f in funcs {
        inf.check_body(&env, f);
    }
    let _ = inf.finish(module);
}

/// Infer a CONCRETE signature for each UNSIGNED top-level function, so higher-order
/// specialization (`specialize_hofs`) can recover the type of an unsigned or lambda-lifted
/// closure passed to a HOF — the type-directed safety check + the clone's element type both
/// need it. Runs a throwaway inference (its diagnostics are discarded; the real pipeline
/// re-infers and reports). Returns ONLY functions whose principal type is fully concrete
/// (`ty_to_ast` succeeds): a genuinely polymorphic closure (`\x -> x`) stays unsigned and
/// falls back to the generic HOF (Route C + AX0912) — correct. Attaching a concrete sig
/// restricts nothing, since a concrete principal type means the function is already used at
/// exactly that single monomorphic type.
/// The functions whose bodies the specialization's helper inferences ([`infer_unsigned_sigs`],
/// [`infer_lambda_site_types`], [`constrained_lambda_sigs`]) must check: those with a lambda, the
/// unsigned ones, and those that mention an unsigned function (a use is what fixes an unsigned
/// function's type). A signed function without these cannot change what they report — its type is
/// its signature and its body only constrains its own variables — and checking every body (a whole
/// module with the prelude) three more times was most of the specialization phase (axfm: ~100 of
/// 115 ms). `AXION_SPEC_FULL_INFER=1` checks every body, to compare.
fn spec_relevant(module: &Module) -> Vec<&Func> {
    if std::env::var_os("AXION_SPEC_FULL_INFER").is_some() {
        return module.funcs.iter().collect();
    }
    let unsigned: HashSet<&str> = module
        .funcs
        .iter()
        .filter(|f| f.sig.is_none())
        .map(|f| f.name.as_str())
        .collect();
    fn expr(e: &Expr, unsigned: &HashSet<&str>, hit: &mut bool) {
        if *hit {
            return;
        }
        match e {
            Expr::Lam(..) => *hit = true,
            Expr::Var(n, _) if unsigned.contains(n.as_str()) => *hit = true,
            _ => crate::for_each_subexpr(e, &mut |c| expr(c, unsigned, hit)),
        }
    }
    fn func(f: &Func, unsigned: &HashSet<&str>, hit: &mut bool) {
        for c in &f.clauses {
            match &c.body {
                Body::Plain(e) => expr(e, unsigned, hit),
                Body::Guarded(arms) => arms.iter().for_each(|(g, r)| {
                    expr(g, unsigned, hit);
                    expr(r, unsigned, hit);
                }),
            }
            c.wher.iter().for_each(|w| func(w, unsigned, hit));
        }
    }
    module
        .funcs
        .iter()
        .filter(|f| {
            let mut hit = f.sig.is_none();
            func(f, &unsigned, &mut hit);
            hit
        })
        .collect()
}

pub fn infer_unsigned_sigs(module: &Module) -> HashMap<String, Type> {
    let mut diags = Diagnostics::new();
    let (mut inf, env) = setup(module, &mut diags);
    for f in spec_relevant(module) {
        inf.check_body(&env, f);
    }
    // `finish` defaults numeric literals + discharges the instance obligations (e.g. `Ord`
    // on `x > fromInt 2` → `x : Integer`), completing the substitution — without it a
    // closure's element type stays an unresolved var and `ty_to_ast` fails. It borrows
    // `&mut self` (does not consume `inf`), so the resolved substitution is available after.
    let _ = inf.finish(module);
    let mut out = HashMap::default();
    for f in &module.funcs {
        if f.sig.is_some() {
            continue;
        }
        if let Some(scheme) = env.get(&f.name) {
            let resolved = inf.apply(&scheme.ty);
            if let Some(ast) = ty_to_ast_sig(&resolved) {
                out.insert(f.name.clone(), ast);
            }
        }
    }
    out
}

/// Each USER lambda's FULL type (`param… -> result`) resolved in context, keyed by the lambda's
/// span — but only lambdas whose type is fully CONCRETE (no residual type variable). Drives the
/// capturing-lambda lift (`lift_capturing_lambdas`): a lambda that types concretely in its
/// enclosing scope (its captures pinned by that scope) can become a concretely-signed top-level
/// function; a polymorphic one is absent here and stays inline (the conservative floor). A
/// throwaway inference (mirrors `infer_unsigned_sigs`), so it never perturbs the real check.
pub fn infer_lambda_site_types(module: &Module) -> (HashMap<Span, Type>, HashMap<Span, Type>) {
    let mut diags = Diagnostics::new();
    let (mut inf, env) = setup(module, &mut diags);
    inf.record_var_tys = true;
    for f in spec_relevant(module) {
        inf.check_body(&env, f);
    }
    let _ = inf.finish(module);
    let lam_tys = std::mem::take(&mut inf.lam_full_tys);
    let mut out = HashMap::default();
    for (sp, ty) in lam_tys {
        let resolved = inf.apply(&ty);
        if let Some(ast) = ty_to_ast_sig(&resolved) {
            out.insert(sp, ast);
        }
    }
    // the concrete type of each variable occurrence: a lambda's captured local (`k` in
    // `\n -> n > k`, bound by a `let` or a `do` bind) is typed from its use inside the lambda.
    let var_tys = std::mem::take(&mut inf.var_use_tys);
    let mut vars = HashMap::default();
    for (sp, ty) in var_tys {
        if let Some(ast) = ty_to_ast_sig(&inf.apply(&ty)) {
            vars.insert(sp, ast);
        }
    }
    (out, vars)
}

/// A lambda inside a constrained function, typed in that function's constraint variables
/// (see [`constrained_lambda_sigs`]).
pub struct ConstrainedLambda {
    /// the lambda's own type (`a -> a -> Bool`)
    pub sig: Type,
    /// the enclosing constraints (class, variable)
    pub constraints: Vec<(String, String)>,
    /// the type of every variable the lambda's body mentions whose type is built from the
    /// constraint variables alone (its captures are looked up here)
    pub var_tys: HashMap<String, Type>,
}

/// Each lambda inside a CONSTRAINED function whose type is built only from that function's
/// constraint variables (`\p q -> p == q` in `delE :: Eq a => …` is `a -> a -> Bool`), with the
/// enclosing constraints and the types of the variables its body mentions. Lifted to a top-level
/// function with this signature (captures first), the lambda is specialized per type like any
/// constrained function: its `==` dispatches at each instantiation and its heap parameters are
/// owned at their concrete types. A lambda whose type involves anything else is left out.
pub fn constrained_lambda_sigs(module: &Module) -> HashMap<Span, ConstrainedLambda> {
    let mut diags = Diagnostics::new();
    let (mut inf, env) = setup(module, &mut diags);
    let constrained: Vec<&Func> = module
        .funcs
        .iter()
        .filter(|f| !f.constraints.is_empty())
        .collect();
    if constrained.is_empty() {
        return HashMap::default();
    }
    inf.record_var_tys = true;
    for f in spec_relevant(module) {
        inf.check_body(&env, f);
    }
    fn lambdas(e: &Expr, out: &mut Vec<Expr>) {
        if matches!(e, Expr::Lam(..)) {
            out.push(e.clone());
        }
        crate::for_each_subexpr(e, &mut |c| lambdas(c, out));
    }
    fn var_spans(e: &Expr, out: &mut Vec<(String, Span)>) {
        if let Expr::Var(n, sp) = e {
            out.push((n.clone(), *sp));
        }
        crate::for_each_subexpr(e, &mut |c| var_spans(c, out));
    }
    let mut out = HashMap::default();
    for f in constrained {
        let Some(names) = inf.cvar_name_map(&f.name) else {
            continue;
        };
        let mut lams = Vec::new();
        for c in &f.clauses {
            match &c.body {
                Body::Plain(e) => lambdas(e, &mut lams),
                Body::Guarded(arms) => arms.iter().for_each(|(g, r)| {
                    lambdas(g, &mut lams);
                    lambdas(r, &mut lams);
                }),
            }
        }
        for lam in &lams {
            let Expr::Lam(_, body, sp) = lam else {
                continue;
            };
            let Some(sig) = inf
                .lam_full_tys
                .get(sp)
                .and_then(|t| inf.ty_to_cvar_ast_sig(t, &names))
            else {
                continue;
            };
            let mut vs = Vec::new();
            var_spans(body, &mut vs);
            let mut var_tys = HashMap::default();
            for (n, vsp) in vs {
                if let Some(t) = inf
                    .var_use_tys
                    .get(&vsp)
                    .and_then(|t| inf.ty_to_cvar_ast_sig(t, &names))
                {
                    var_tys.entry(n).or_insert(t);
                }
            }
            out.insert(
                *sp,
                ConstrainedLambda {
                    sig,
                    constraints: f.constraints.clone(),
                    var_tys,
                },
            );
        }
    }
    out
}

/// Top-level functions WITHOUT a signature. In inference these get a monomorphic
/// placeholder var shared across the whole module, so any function that references
/// one has its inference tied to that function's body — the reason such callers are
/// NOT isolated. Derived from signatures only (body-independent).
#[cfg_attr(not(feature = "salsa"), allow(dead_code))]
pub fn unannotated_funcs(module: &Module) -> HashSet<String> {
    module
        .funcs
        .iter()
        .filter(|f| f.sig.is_none())
        .map(|f| f.name.clone())
        .collect()
}

/// Whether `f`'s inference is independent of every other function's body: it has a
/// full signature AND references no unannotated top-level function (so it only ever
/// unifies against annotated schemes / builtins / constructors — all body-stable).
/// For such a function, per-declaration inference reproduces its whole-module
/// diagnostics exactly. The name check over-approximates (it counts shadowing local
/// binders too), which only makes MORE functions residual — always safe.
#[cfg_attr(not(feature = "salsa"), allow(dead_code))]
pub fn is_isolated(f: &Func, unannotated: &HashSet<String>) -> bool {
    if f.sig.is_none() || unannotated.is_empty() {
        return f.sig.is_some();
    }
    !f.clauses.iter().any(|c| clause_refs_any(c, unannotated))
}

fn clause_refs_any(c: &Clause, set: &HashSet<String>) -> bool {
    let body_hit = match &c.body {
        Body::Plain(e) => expr_refs_any(e, set),
        Body::Guarded(arms) => arms
            .iter()
            .any(|(g, r)| expr_refs_any(g, set) || expr_refs_any(r, set)),
    };
    body_hit || c.wher.iter().any(|w| func_refs_any(w, set))
}

fn func_refs_any(f: &Func, set: &HashSet<String>) -> bool {
    f.clauses.iter().any(|c| clause_refs_any(c, set))
}

fn expr_refs_any(e: &Expr, set: &HashSet<String>) -> bool {
    match e {
        Expr::Var(n, _) | Expr::Con(n, _) => set.contains(n),
        Expr::Int(..) | Expr::Float(..) | Expr::Str(..) => false,
        Expr::App(a, b, _) | Expr::BinOp(_, a, b, _) => {
            expr_refs_any(a, set) || expr_refs_any(b, set)
        }
        Expr::If(a, b, c, _) => {
            expr_refs_any(a, set) || expr_refs_any(b, set) || expr_refs_any(c, set)
        }
        Expr::Let(funcs, body, _) => {
            funcs.iter().any(|f| func_refs_any(f, set)) || expr_refs_any(body, set)
        }
        Expr::Case(scrut, arms, _) => {
            expr_refs_any(scrut, set) || arms.iter().any(|(_, e)| expr_refs_any(e, set))
        }
        Expr::Tuple(es, _) => es.iter().any(|e| expr_refs_any(e, set)),
        Expr::RecordCon(_, fs, _) => fs.iter().any(|(_, e)| expr_refs_any(e, set)),
        Expr::RecordUpd(b, fs, _) => {
            expr_refs_any(b, set) || fs.iter().any(|(_, e)| expr_refs_any(e, set))
        }
        Expr::Lam(_, b, _) => expr_refs_any(b, set),
    }
}

/// Setup shared by whole-module and partial inference: the type environment
/// (constructor/selector/method/function schemes) and inference metadata, all
/// derived from signatures, `data` and class headers — never function bodies.
fn setup<'a>(module: &Module, diags: &'a mut Diagnostics) -> (Infer<'a>, Env) {
    let mut inf = Infer {
        subst: HashMap::default(),
        counter: 0,
        diags,
        cons: HashMap::default(),
        records: HashMap::default(),
        method_meta: HashMap::default(),
        obligations: Vec::new(),
        concat_uses: Vec::new(),
        data_cons: HashMap::default(),
        case_uses: Vec::new(),
        spec_obligations: Vec::new(),
        multi_spec_obligations: Vec::new(),
        constrained_meta: HashMap::default(),
        cvar_ivars: HashMap::default(),
        refs_unspec: HashSet::default(),
        owned_meta: HashMap::default(),
        own_obligations: Vec::new(),
        interior_params: HashSet::default(),
        interior_multi: HashMap::default(),
        class_interior: HashMap::default(),
        class_interior_obls: Vec::new(),
        sig_var_tys: HashMap::default(),
        mono_fns: HashSet::default(),
        cur_constraints: Vec::new(),
        cur_fn: String::new(),
        con_ret_tys: HashMap::default(),
        array_ret_tys: HashMap::default(),
        arr_elems: Vec::new(),
        inst_sites: HashMap::default(),
        clonable_array_uses: Vec::new(),
        inst_uses: Vec::new(),
        fn_var_sites: Vec::new(),
        body_insts: Vec::new(),
        call_ret_tys: HashMap::default(),
        lam_param_tys: HashMap::default(),
        lam_params_of: HashMap::default(),
        lams_of: HashMap::default(),
        con_spans_of: HashMap::default(),
        lambda_fns: HashSet::default(),
        lam_full_tys: HashMap::default(),
        var_use_tys: HashMap::default(),
        record_var_tys: false,
        int_lit_vars: Vec::new(),
        sig_checks: Vec::new(),
        int_lit_pat_spans: crate::fxhash::HashSet::default(),
        where_ret_tys: HashMap::default(),
        where_poly: HashMap::default(),
        where_insts: Vec::new(),
    };
    let mut env: Env = inf.base_env();

    // constructor sets per data type (for exhaustiveness). `Bool` is built in.
    for d in &module.datas {
        inf.data_cons.insert(
            d.name.clone(),
            d.cons.iter().map(|c| c.name.clone()).collect(),
        );
    }
    inf.data_cons
        .insert("Bool".into(), vec!["True".into(), "False".into()]);
    inf.data_cons.insert("()".into(), vec!["()".into()]);

    // types of constructors and selectors from the `data` declarations. A
    // vars map SHARED per decl links the type parameters (`a` in
    // `data List a`) to the same `Ty::Var` in the result (`List a`) and in the fields,
    // e o esquema generaliza-os (`Cons :: forall a. a -> List a -> List a`).
    for d in &module.datas {
        let mut vars: HashMap<String, u32> = HashMap::default();
        let mut next = 2_000_000u32; // band of type parameters
        let param_args: Vec<Ty> = d
            .params
            .iter()
            .map(|p| ast_ty(&Type::Var(p.clone()), &mut vars, &mut next))
            .collect();
        let result = Ty::Con(d.name.clone(), param_args);
        for c in &d.cons {
            let fields: Vec<(String, Ty)> = c
                .fields
                .iter()
                .enumerate()
                .map(|(i, f)| {
                    let name = if f.name.is_empty() {
                        format!("_{i}")
                    } else {
                        f.name.clone()
                    };
                    (name, ast_ty(&f.ty, &mut vars, &mut next))
                })
                .collect();

            // constructor: field1 -> ... -> T params, quantified over the vars
            let mut cty = result.clone();
            for (_, ft) in fields.iter().rev() {
                cty = Ty::Fun(Box::new(ft.clone()), Box::new(cty));
            }
            let mut gvars = Vec::new();
            free_ty_vars(&cty, &mut gvars);
            env.insert(
                c.name.clone(),
                Scheme {
                    vars: gvars,
                    ty: cty,
                },
            );

            // selectores: T params -> tipoDoCampo (quantificado)
            for (fname, ft) in &fields {
                if !fname.starts_with('_') {
                    let sty = Ty::Fun(Box::new(result.clone()), Box::new(ft.clone()));
                    let mut svars = Vec::new();
                    free_ty_vars(&sty, &mut svars);
                    env.insert(
                        fname.clone(),
                        Scheme {
                            vars: svars,
                            ty: sty,
                        },
                    );
                }
            }
            inf.cons
                .insert(c.name.clone(), (d.name.clone(), fields.clone()));
            inf.records.insert(d.name.clone(), fields);
        }
    }

    // typeclass methods: each method is a polymorphic function whose scheme is
    // its signature generalized over the class variable (`eq :: forall a.
    // a -> a -> Bool`). Dispatch to the concrete instance is dynamic (interp);
    // here the method types like any polymorphic function (the
    // `Eq a =>` constraints are parsed and used for discharge).
    for class in &module.classes {
        for (m, ty) in &class.methods {
            let scheme = inf.scheme_of_sig(ty);
            env.insert(m.clone(), scheme);
            // dispatch parameter index = 1st whose type is the class var
            let idx = ty
                .param_types()
                .iter()
                .position(|p| matches!(p, Type::Var(v) if *v == class.tyvar));
            inf.method_meta.insert(m.clone(), (class.name.clone(), idx));
        }
    }
    // Built-in SYNTHETIC class, dispatching on the first operand (idx 0). `Num` (`+ - *`),
    // `Division` (`/`), and `Integral` (`div`/`mod`) are now REAL prelude classes — registered by
    // the class loop above — so only the comparison operators (`Ord`: `== < >`) are seeded here.
    // The synthetic `Ord` class name is distinct from a user's `Eq` (whose methods are
    // identifiers like `eq`), so the operator names never clash with user method names.
    for op in ["==", "<", ">"] {
        inf.method_meta
            .insert(op.to_string(), ("Ord".to_string(), Some(0)));
    }

    // schemes of the top-level functions: from the signature, or a fresh monotype
    let mut placeholders: HashMap<String, Ty> = HashMap::default();
    // FFI imports (§18): typed by their declared signature
    for fo in &module.foreigns {
        // The FFI ownership wrappers (`Own`/`Borrow`) are erased for type-checking —
        // `Own String -> Int` types as `String -> Int`.
        let scheme = inf.scheme_of_sig(&fo.clean_sig());
        env.insert(fo.name.clone(), scheme);
    }
    for f in &module.funcs {
        match &f.sig {
            Some(sig) => {
                let scheme = inf.scheme_of_sig(sig);
                env.insert(f.name.clone(), scheme);
            }
            None => {
                let v = inf.fresh();
                placeholders.insert(f.name.clone(), v.clone());
                env.insert(
                    f.name.clone(),
                    Scheme {
                        vars: vec![],
                        ty: v,
                    },
                );
            }
        }
    }

    // metadata of the constrained functions: for EACH constraint var, the index of
    // the 1st parameter whose type is (or nests) that var — the specialization
    // "dispatch". Multiple entries make a `(Show a, Show b) =>` instance specialize
    // on the whole vector.
    for f in &module.funcs {
        if f.constraints.is_empty() {
            continue;
        }
        let meta: Vec<(String, Dispatch)> = f
            .constraints
            .iter()
            .map(|(_, cvar)| {
                let idx = f.sig.as_ref().and_then(|s| {
                    s.param_types().iter().enumerate().find_map(|(i, p)| {
                        if matches!(p, Type::Var(v) if v == cvar) {
                            Some((i, Vec::new())) // the parameter IS the constraint var
                        } else {
                            // nested (`Maybe a`, `List (k, v)`): where the var sits inside it
                            var_paths(p)
                                .into_iter()
                                .find(|(v, _)| v == cvar)
                                .map(|(_, path)| (i, path))
                        }
                    })
                });
                (cvar.clone(), idx)
            })
            .collect();
        inf.constrained_meta.insert(f.name.clone(), meta);
    }

    // metadata of the GENERIC-OWNING functions (Phase B): an unconstrained
    // function with an owned `%1` parameter whose type carries exactly ONE type
    // variable (`dropList :: List a %1 -> Int`). The param's drop-type key is
    // unresolvable at lowering (the element is a var), so the function is
    // monomorphized per concrete call-site type (`dropList$P`). Multi-var
    // params and constrained functions are excluded (see `owned_meta`).
    // The unconstrained functions whose generic body may hand a borrowed element to a closure: one
    // taking a closure, and (transitively) one calling such a function (`pairUp xs ys = length
    // (zip xs ys)`, where `zip` calls `zipWith` with a lambda). See `hands_to_closure` below.
    let closure_reach: HashSet<String> = {
        let unconstrained = |f: &&Func| f.constraints.is_empty() && f.sig.is_some();
        let mut reach: HashSet<String> = module
            .funcs
            .iter()
            .filter(unconstrained)
            .filter(|f| {
                f.sig.as_ref().is_some_and(|t| {
                    t.param_types()
                        .iter()
                        .any(|p| matches!(p, Type::Arrow { .. }))
                })
            })
            .map(|f| f.name.clone())
            .collect();
        let refs: Vec<(String, HashSet<String>)> = module
            .funcs
            .iter()
            .filter(unconstrained)
            .map(|f| {
                let mut ns = HashSet::default();
                f.clauses.iter().for_each(|c| clause_names(c, &mut ns));
                ns.remove(&f.name);
                (f.name.clone(), ns)
            })
            .collect();
        loop {
            let mut changed = false;
            for (n, ns) in &refs {
                if !reach.contains(n) && ns.iter().any(|m| reach.contains(m)) {
                    reach.insert(n.clone());
                    changed = true;
                }
            }
            if !changed {
                break reach;
            }
        }
    };
    for f in &module.funcs {
        let Some(sig) = &f.sig else { continue };
        let mut sv = HashSet::default();
        type_vars(sig, &mut sv);
        if sv.is_empty() {
            inf.mono_fns.insert(f.name.clone());
        }
        let mults = sig.param_mults();
        let ptypes = sig.param_types();
        // the type variables of the result, for the borrowed-interior params below
        let mut res_vars = HashSet::default();
        type_vars(sig_result(sig), &mut res_vars);
        let has_lambda = f.clauses.iter().any(clause_has_lambda);
        // a function taking a closure (`zipWith`, `any`, `mapMaybe`) whose container params it
        // only borrows: its generic body hands their elements to the closure, which takes what
        // it is given (`\\a b -> (a, b)` keeps both, `\\s -> length (Cons s Nil) > 5` frees
        // it), so the element must be a copy, which only a clone at the element's type can make
        // (`copy_closure_call_params`). Where the call's closure is known the higher-order
        // specialization already compiled it (`any$$hoflam3`); this is for the rest (a lambda in
        // a generic function, a closure keeping its argument, a closure parameter).
        // A function calling one of these on its own containers hands their elements on too, so
        // it is cloned the same way (`closure_reach`). (A constrained function keeps its class
        // clones' rules.)
        let hands_to_closure = std::env::var_os("AXION_NO_HOF_ELEM_CLONES").is_none()
            && closure_reach.contains(&f.name);
        // a param that is a container the function only BORROWS (not `%1`, not a bare var) whose
        // type variable is also in the result: the generic body can return the container's own
        // element (`Just b`), which the caller then frees along with the container
        let interior: OwnedParamMeta = ptypes
            .iter()
            .enumerate()
            .filter(|(i, p)| !matches!(p, Type::Var(_)) && mults.get(*i) != Some(&Mult::One))
            .filter_map(|(i, p)| {
                let vs: Vec<_> = var_paths(p)
                    .into_iter()
                    .filter(|(v, _)| hands_to_closure || res_vars.contains(v))
                    .collect();
                (!vs.is_empty()).then_some((i, vs))
            })
            .collect();
        // …and a variable only the closure's type holds (`b` of `mapMaybe :: (a -> Maybe b) -> List
        // a -> List b`, `c` of `zipWith`): the clone substitutes it too, through the closure
        // parameter (a generic body could not free the `Just` it takes `z` out of)
        let mut interior = interior;
        if hands_to_closure && !interior.is_empty() {
            let held: HashSet<String> = interior
                .iter()
                .flat_map(|(_, vs)| vs.iter().map(|(v, _)| v.clone()))
                .collect();
            for (i, p) in ptypes.iter().enumerate() {
                if !matches!(p, Type::Arrow { .. }) {
                    continue;
                }
                let vs: Vec<_> = var_paths_in(p, true)
                    .into_iter()
                    .filter(|(v, _)| !held.contains(v))
                    .collect();
                if !vs.is_empty() {
                    interior.push((i, vs));
                }
            }
            interior.sort_by_key(|(i, _)| *i);
        }
        if !f.constraints.is_empty() {
            // constrained: its class clone fixes only the constraint variables. When exactly one
            // other variable sits in an owned (`%1`) param (`insertT :: Ord k => … Tree k v %1
            // -> …`, whose clone could not free its `v`s) or in a borrowed container returned
            // from, the class clone is cloned again at that variable's type
            let cvars: HashSet<&String> = f.constraints.iter().map(|(_, v)| v).collect();
            let owned_params: OwnedParamMeta = ptypes
                .iter()
                .enumerate()
                .filter(|(i, p)| !matches!(p, Type::Var(_)) && mults.get(*i) == Some(&Mult::One))
                .map(|(i, p)| (i, var_paths(p)))
                .collect();
            let mut names: Vec<&String> = interior
                .iter()
                .chain(owned_params.iter())
                .flat_map(|(_, vs)| vs.iter().map(|(v, _)| v))
                .filter(|v| !cvars.contains(v))
                .collect();
            names.sort();
            names.dedup();
            if let ([v], false) = (names.as_slice(), has_lambda) {
                let v = (*v).clone();
                let find = |ps: &OwnedParamMeta| {
                    ps.iter().find_map(|(i, vs)| {
                        vs.iter().find(|(x, _)| *x == v).map(|e| (*i, e.clone()))
                    })
                };
                // an owned param first: then even a scalar `v` is cloned (the generic body
                // cannot be native while it owns a `v`)
                if let Some((i, vs)) = find(&owned_params) {
                    inf.class_interior
                        .insert(f.name.clone(), (i, vec![vs], true));
                } else if let Some((i, vs)) = find(&interior) {
                    inf.class_interior
                        .insert(f.name.clone(), (i, vec![vs], false));
                }
            }
            continue;
        }
        let mut owned = Vec::new();
        let mut bare = Vec::new();
        for (i, p) in ptypes.iter().enumerate() {
            // A BARE type-variable param (`pickG b x y`, `x :: a`) has no drop key in the generic
            // body, so a heap argument the body does not return or pass on (the unchosen one)
            // leaks. The callee owns it (the caller moves it in), so specialize the function at
            // each HEAP instantiation (`pickG$String`), whose Auto-Drop frees it. Seeded only for
            // heap instantiations (`discharge_owning`).
            if matches!(p, Type::Var(_)) {
                bare.push((i, var_paths(p)));
                continue;
            }
            if mults.get(i) != Some(&Mult::One) {
                continue;
            }
            let vars = var_paths(p);
            if !vars.is_empty() {
                owned.push((i, vars));
            }
        }
        // the spec substitutes ONE type variable (`SpecPlan.subs` comes from the first entry):
        // add the bare params only when every owned param uses that same single variable
        let mut names: Vec<String> = owned
            .iter()
            .chain(bare.iter())
            .flat_map(|(_, vs)| vs.iter().map(|(v, _)| v.clone()))
            .collect();
        names.sort();
        names.dedup();
        // several variables among the owned and bare params (`maybe :: b -> (a -> b) -> Maybe a
        // -> b` owns its `Maybe a` and its `b`, which it drops when `Just`): one clone substitutes
        // them all (`maybe$Surf$Surf`). With one variable substituted the other kept its generic
        // type, which has no destructor: the unused `b` leaked, unseen by the verifier. The
        // obligation's param is the TUPLE of those params, as for borrowed ones below (but owned:
        // not an `interior_params` entry).
        if names.len() > 1 {
            let mut params: Vec<(usize, VarPaths)> =
                owned.iter().chain(bare.iter()).cloned().collect();
            params.sort_by_key(|(i, _)| *i);
            let mut vars: VarPaths = Vec::new();
            for v in &names {
                let hit = params.iter().enumerate().find_map(|(k, (_, vs))| {
                    vs.iter().find(|(x, _)| x == v).map(|(_, path)| {
                        let mut p = vec![k];
                        p.extend(path.iter().copied());
                        p
                    })
                });
                if let Some(p) = hit {
                    vars.push((v.clone(), p));
                }
            }
            inf.interior_multi
                .insert(f.name.clone(), params.iter().map(|(i, _)| *i).collect());
            owned = vec![(MULTI_INTERIOR, vars)];
            bare.clear();
        }
        // a body holding a lambda is cloned too: the lambdas are lifted per function, and the
        // clone's lambda parameters get spans and types of their own (`SpecPlan::lam_tys`), a
        // lambda inside a local function too (the local borrows a parameter it hands a lambda:
        // core.rs copies it for the closure call)
        // the borrowed-interior params, under the same one-variable rule (counting the owned
        // ones): the clone substitutes that variable
        let mut all: Vec<String> = names.iter().map(|n| (*n).clone()).collect();
        all.extend(
            interior
                .iter()
                .flat_map(|(_, vs)| vs.iter().map(|(v, _)| v.clone())),
        );
        all.sort();
        all.dedup();
        let no_owned = names.is_empty();
        if names.len() == 1 {
            owned.extend(bare);
        }
        if all.len() == 1 {
            for (i, vs) in interior {
                inf.interior_params.insert((f.name.clone(), i));
                owned.push((i, vs));
            }
        } else if all.len() > 1 && no_owned && !interior.is_empty() {
            // several variables, all in borrowed containers (`pairOf :: List a -> List b -> Maybe
            // (a, b)`): one clone substitutes them all (`pairOf$String$Int`). The obligation's
            // param is the TUPLE of the borrowed params (`MULTI_INTERIOR`), each variable's path
            // starting with its param's position in that tuple.
            let mut vars: VarPaths = Vec::new();
            for v in &all {
                let hit = interior.iter().enumerate().find_map(|(k, (_, vs))| {
                    vs.iter().find(|(x, _)| x == v).map(|(_, path)| {
                        let mut p = vec![k];
                        p.extend(path.iter().copied());
                        p
                    })
                });
                if let Some(p) = hit {
                    vars.push((v.clone(), p));
                }
            }
            inf.interior_multi
                .insert(f.name.clone(), interior.iter().map(|(i, _)| *i).collect());
            inf.interior_params.insert((f.name.clone(), MULTI_INTERIOR));
            owned.push((MULTI_INTERIOR, vars));
        }
        // a user function holding a lambda, generic in ONE variable that no rule above clones
        // over (`lens :: List (List a) -> List Int`, `map (\\xs -> length xs) xss`): the lambda
        // may own a `List a`, which the generic body cannot free, so it is cloned at every type
        // it is called at (`lens$Int`), where the lambda's parameters are concrete (`lam_tys`)
        let user = f.span.0 / crate::diag::CLONE_SPAN_STRIDE != crate::diag::PRELUDE_SPAN_BAND;
        if has_lambda && user {
            inf.lambda_fns.insert(f.name.clone());
        }
        if owned.is_empty() && has_lambda && user {
            let mut vs: Vec<String> = Vec::new();
            for p in &ptypes {
                vs.extend(var_paths(p).into_iter().map(|(v, _)| v));
            }
            vs.sort();
            vs.dedup();
            if vs.len() == 1 {
                if let Some((i, p)) = ptypes
                    .iter()
                    .enumerate()
                    .find(|(_, p)| !matches!(p, Type::Var(_)) && !var_paths(p).is_empty())
                {
                    owned.push((i, var_paths(p)));
                }
            }
        }
        // …and one generic in SEVERAL variables the rules above cover only some of (`konst :: a ->
        // List b -> List a`, `map (\\x -> v) xs`, cloned over `a` alone): the clone left `b`
        // generic, and a call on a `List b` in it was mangled at another type (`copy~$String`
        // copying a `List Int`). One clone substitutes them all, over the tuple of the
        // parameters holding them, as an owning obligation.
        if has_lambda && user && std::env::var_os("AXION_NO_LAMBDA_ALL_VARS").is_none() {
            let mut sig_vars: Vec<String> = Vec::new();
            for p in &ptypes {
                sig_vars.extend(var_paths(p).into_iter().map(|(v, _)| v));
            }
            sig_vars.sort();
            sig_vars.dedup();
            let covered: HashSet<&String> = owned
                .iter()
                .flat_map(|(_, vs)| vs.iter().map(|(v, _)| v))
                .collect();
            let any_interior = owned
                .iter()
                .any(|(i, _)| inf.interior_params.contains(&(f.name.clone(), *i)));
            if sig_vars.len() > 1 && sig_vars.iter().any(|v| !covered.contains(v)) && !any_interior
            {
                let holders: Vec<(usize, VarPaths)> = ptypes
                    .iter()
                    .enumerate()
                    .map(|(i, p)| (i, var_paths(p)))
                    .filter(|(_, vs)| !vs.is_empty())
                    .collect();
                let mut vars: VarPaths = Vec::new();
                for v in &sig_vars {
                    let hit = holders.iter().enumerate().find_map(|(k, (_, vs))| {
                        vs.iter().find(|(x, _)| x == v).map(|(_, path)| {
                            let mut p = vec![k];
                            p.extend(path.iter().copied());
                            p
                        })
                    });
                    if let Some(p) = hit {
                        vars.push((v.clone(), p));
                    }
                }
                inf.interior_multi
                    .insert(f.name.clone(), holders.iter().map(|(i, _)| *i).collect());
                owned = vec![(MULTI_INTERIOR, vars)];
            }
        }
        if !owned.is_empty() {
            inf.owned_meta.insert(f.name.clone(), owned);
        }
    }

    let _ = placeholders; // built above for the (now-removed) vestigial use
    (inf, env.freeze())
}

fn empty_module() -> Module {
    Module {
        name: None,
        imports: Vec::new(),
        funcs: Vec::new(),
        datas: Vec::new(),
        foreigns: Vec::new(),
        foreign_structs: Vec::new(),
        foreign_enums: Vec::new(),
        classes: Vec::new(),
        instances: Vec::new(),
        level_ceiling: None,
        refinements: Vec::new(),
        bounds_proven: Vec::new(),
        nowrap_ops: Vec::new(),
        total: Vec::new(),
        pure: Vec::new(),
        contracts: Vec::new(),
        lends: Default::default(),
    }
}

/// Every name the type checker gives a built-in type (`base_env`), for the ownership table's
/// drift test (`builtins::SURFACE`).
#[cfg(test)]
pub fn builtin_names() -> Vec<String> {
    let mut diags = Diagnostics::default();
    let module = empty_module();
    let (mut inf, _) = setup(&module, &mut diags);
    let mut v: Vec<String> = inf.base_env().locals.into_keys().collect();
    v.sort();
    v
}

/// The full type of each built-in as an AST signature (arrows `Many`, type variables kept as
/// `Type::Var`), for the top-level wrapper a built-in passed to a higher-order function gets
/// (`lib::wrap_builtin_closure_args`). `None`-free: a type that cannot be expressed is skipped.
/// the number of parameters of the built-in `name`, if it is one
pub fn builtin_arity(name: &str) -> Option<usize> {
    static ARITY: std::sync::OnceLock<HashMap<String, usize>> = std::sync::OnceLock::new();
    ARITY
        .get_or_init(|| {
            builtin_sigs()
                .into_iter()
                .map(|(n, t)| (n, t.param_types().len()))
                .collect()
        })
        .get(name)
        .copied()
}

pub fn builtin_sigs() -> HashMap<String, Type> {
    fn conv(t: &Ty) -> Option<Type> {
        Some(match t {
            Ty::Var(v) => Type::Var(format!("t{v}")),
            Ty::Con(n, args) => args.iter().try_fold(Type::Con(n.clone()), |acc, a| {
                Some(Type::App(Box::new(acc), Box::new(conv(a)?)))
            })?,
            Ty::Tuple(ts) => Type::Tuple(ts.iter().map(conv).collect::<Option<_>>()?),
            Ty::Fun(a, b) => Type::Arrow {
                mult: Mult::Many,
                from: Box::new(conv(a)?),
                to: Box::new(conv(b)?),
            },
        })
    }
    let mut diags = Diagnostics::default();
    let module = empty_module();
    let (mut inf, _) = setup(&module, &mut diags);
    inf.base_env()
        .locals
        .into_iter()
        .filter_map(|(n, sch)| Some((n, conv(&sch.ty)?)))
        .collect()
}

/// The arity (number of arrows) of every built-in, for eta-expanding one used as a value.
pub fn builtin_arities() -> HashMap<String, usize> {
    let mut diags = Diagnostics::default();
    let module = empty_module();
    let (mut inf, _) = setup(&module, &mut diags);
    inf.base_env()
        .locals
        .into_iter()
        .map(|(name, sch)| {
            let mut n = 0;
            let mut ty = &sch.ty;
            while let Ty::Fun(_, b) = ty {
                n += 1;
                ty = b;
            }
            (name, n)
        })
        .collect()
}

/// The parameter types of the built-ins (type variables kept as `Type::Var`), as AST types: the lowering's `fn_param_types` for a built-in, so an eta lambda wrapping one
/// (`strAppend "x"` passed as a function) knows which of its parameters are heap values it owns.
pub fn builtin_param_types() -> HashMap<String, Vec<Type>> {
    let mut diags = Diagnostics::default();
    let module = empty_module();
    let (mut inf, _) = setup(&module, &mut diags);
    let mut out = HashMap::default();
    for (name, sch) in inf.base_env().locals {
        let mut ty = sch.ty;
        let mut ps = Vec::new();
        while let Ty::Fun(a, b) = ty {
            ps.push(*a);
            ty = *b;
        }
        if ps.is_empty() {
            continue;
        }
        fn conv(t: &Ty) -> Option<Type> {
            Some(match t {
                Ty::Var(v) => Type::Var(format!("t{v}")),
                Ty::Con(n, args) => args.iter().try_fold(Type::Con(n.clone()), |acc, a| {
                    Some(Type::App(Box::new(acc), Box::new(conv(a)?)))
                })?,
                Ty::Tuple(ts) => Type::Tuple(ts.iter().map(conv).collect::<Option<_>>()?),
                Ty::Fun(..) => return None,
            })
        }
        // a param that is a function type (or holds one) stays unknown (`None` skips the whole
        // built-in; such built-ins take closures, which are never keyed anyway)
        if let Some(a) = ps.iter().map(conv).collect::<Option<Vec<Type>>>() {
            out.insert(name, a);
        }
    }
    out
}

impl Infer<'_> {
    /// Infer one function's body against `env` (checking mode when it has a
    /// signature). Emits that function's type diagnostics and accumulates its
    /// obligations (discharged in [`Infer::finish`]).
    fn check_body(&mut self, env: &Env, f: &Func) {
        let declared = env.get(&f.name).cloned().map(|s| {
            let (ty, map) = self.instantiate_map(&s);
            // the body sees the scheme's vars as these fresh vars: a USE elsewhere instantiates
            // the scheme var, so record the pair for `heap_array_elems`' tracing (fresh ↔ scheme).
            if !map.is_empty() {
                self.body_insts.push(map);
            }
            ty
        });
        // Checking mode (parameters inherit the declared types) ONLY when there is a
        // signature. Without a signature, `declared` is a `Var` placeholder that
        // `peel_fun` cannot split into arrows — infer freely and unify the
        // result with the placeholder (this ties monomorphic recursion and is what
        // instance methods, without a signature, need).
        let expected = if f.sig.is_some() {
            declared.as_ref()
        } else {
            None
        };
        // constraints in scope of this function (to discharge polymorphic uses)
        self.cur_constraints = f.constraints.iter().map(|(c, _)| c.clone()).collect();
        self.cur_fn = f.name.clone();
        // record which inference var each constraint var was instantiated to, by
        // walking the signature alongside the instantiated `declared` type. Lets
        // discharge tell which constraint a polymorphic method use dispatches over
        // (multi-constraint), and spot a method use over a type BUILT from the cvars
        // (`show xs` where `xs : Lst a` — a recursive/parametric-field use).
        if !f.constraints.is_empty() {
            if let (Some(sig), Some(decl)) = (&f.sig, &declared) {
                let mut binding = HashMap::default();
                bind_sig_vars(sig, decl, &mut binding);
                let ivars = f
                    .constraints
                    .iter()
                    .map(|(_, v)| binding.get(v).cloned().unwrap_or_else(|| self.fresh()))
                    .collect();
                self.cvar_ivars.insert(f.name.clone(), ivars);
            }
        }
        if self.owned_meta.contains_key(&f.name) || self.class_interior.contains_key(&f.name) {
            if let (Some(sig), Some(decl)) = (&f.sig, &declared) {
                let mut binding = HashMap::default();
                bind_sig_vars(sig, decl, &mut binding);
                self.sig_var_tys.insert(f.name.clone(), binding);
            }
        }
        let mut local = env.clone();
        let inferred = self.infer_func(&mut local, f, expected);
        if let Some(d) = &declared {
            self.unify(&inferred, d, f.span);
        }
        // (only the program's own functions and its imports': the prelude's and the generated
        // ones — derived instances, clones — are the compiler's, typed by its tests; the
        // prelude's `mapM_` is typed at its use)
        let band = f.span.0 / crate::diag::CLONE_SPAN_STRIDE;
        let in_prelude = band != 0 && band <= crate::diag::PRELUDE_SPAN_BAND;
        if let (Some(sig), Some(d), false) = (&f.sig, &declared, in_prelude) {
            // checked once the integer literals are resolved (`finish`): a literal is a
            // variable until then, and only then becomes the `Int` that fixes a signature var
            self.sig_checks
                .push((f.name.clone(), f.span, sig.clone(), d.clone()));
        }
    }

    /// A signature's type variables are promises: `inc :: a -> a` may be called at ANY type, so
    /// the body must not fix one (`inc x = x + 1` makes `a` an `Int`: Axión has no overloaded
    /// literals) nor make two the same. Specialization clones the body per call type, so an
    /// unchecked promise compiled `inc 2.5` as Int addition on a Float's bits — a wrong answer.
    fn check_sig_general(&mut self, fname: &str, fspan: Span, sig: &Type, declared: &Ty) {
        let mut binding = HashMap::default();
        bind_sig_vars(sig, declared, &mut binding);
        let mut names: Vec<(&String, &Ty)> = binding.iter().collect();
        names.sort_by(|a, b| a.0.cmp(b.0));
        let mut seen: HashMap<u32, String> = HashMap::default();
        for (name, ty) in names {
            match self.apply(ty) {
                Ty::Var(id) => {
                    if let Some(other) = seen.get(&id) {
                        let msg = format!(
                            "`{}`'s signature has two type variables, `{other}` and `{name}`, but its body makes them the same type",
                            fname
                        );
                        self.diags.push(
                            Diagnostic::error("AX0205", msg)
                                .label(
                                    fspan.0,
                                    fspan.1,
                                    format!("`{other}` and `{name}` must be one variable"),
                                )
                                .with_help("write the same variable for both in the signature"),
                        );
                    } else {
                        seen.insert(id, name.clone());
                    }
                }
                t => {
                    let shown = show_ty(&t);
                    let msg = format!(
                        "`{}`'s signature promises any type for `{name}`, but its body needs `{shown}`",
                        fname
                    );
                    self.diags.push(
                        Diagnostic::error("AX0205", msg)
                            .label(fspan.0, fspan.1, format!("`{name}` is `{shown}` here"))
                            .with_help(format!(
                                "write `{shown}` for `{name}` in the signature (a literal like `1` is an `Int`: Axión has no overloaded literals)"
                            )),
                    );
                }
            }
        }
    }

    /// `t` as an AST type with each inference var replaced by its entry in `m`; `None` if a var
    /// has no entry or a function type occurs.
    /// Records a constructor/tuple/record or application span as one of the current function's
    /// (`con_spans_of`).
    fn note_con_span(&mut self, sp: Span) {
        self.con_spans_of
            .entry(self.cur_fn.clone())
            .or_default()
            .push(sp);
    }

    fn subst_to_ast(&self, t: &Ty, m: &HashMap<u32, Type>) -> Option<Type> {
        match self.resolve(t) {
            Ty::Fun(a, b) => Some(Type::Arrow {
                mult: Mult::Many,
                from: Box::new(self.subst_to_ast(&a, m)?),
                to: Box::new(self.subst_to_ast(&b, m)?),
            }),
            Ty::Var(id) => m.get(&id).cloned(),
            Ty::Con(n, args) => {
                let mut x = Type::Con(n);
                for a in &args {
                    x = Type::App(Box::new(x), Box::new(self.subst_to_ast(a, m)?));
                }
                Some(x)
            }
            Ty::Tuple(ts) => Some(Type::Tuple(
                ts.iter()
                    .map(|t| self.subst_to_ast(t, m))
                    .collect::<Option<Vec<_>>>()?,
            )),
        }
    }

    /// The substitution `subs` (signature variable name → type) of a clone of `f`, keyed by the
    /// inference variables of `f`'s body (`sig_var_tys`), for [`Self::subst_to_ast`].
    fn clone_subst(&self, f: &str, subs: &[(String, Type)]) -> HashMap<u32, Type> {
        let mut m = HashMap::default();
        if let Some(b) = self.sig_var_tys.get(f) {
            for (name, t) in subs {
                if let Some(id) = b.get(name).and_then(|ty| var_id(&self.resolve(ty))) {
                    m.insert(id, t.clone());
                }
            }
        }
        // A generic `where`-local (`go xs = b0 xs`) is generalized over its OWN variables, so a
        // call inside it is typed by those, not by `f`'s: map each through the local's
        // instantiation in `f` (`go xs` binds its var to `f`'s `a`), so the clone's `f$T$go`
        // calls `b0$T` instead of the generic borrower. Only a local used at one type (all its
        // instantiations agree); a nested local's instantiation goes through its parent's.
        let prefix = format!("{f}$");
        loop {
            let mut grew = false;
            let mut found: HashMap<u32, Option<Type>> = HashMap::default();
            for (name, inst) in &self.where_insts {
                if !name.starts_with(&prefix) {
                    continue;
                }
                for (q, u) in inst {
                    if m.contains_key(q) {
                        continue;
                    }
                    let t = self.subst_to_ast(&Ty::Var(*u), &m);
                    match found.get(q) {
                        None => {
                            found.insert(*q, t);
                        }
                        Some(prev) if *prev != t => {
                            found.insert(*q, None);
                        }
                        _ => {}
                    }
                }
            }
            for (q, t) in found {
                if let Some(t) = t {
                    m.insert(q, t);
                    grew = true;
                }
            }
            if !grew {
                break;
            }
        }
        m
    }

    /// The substitution of a class spec or clone `plan`, keyed by the inference variables of its
    /// source's body: its signature variables (`sig_var_tys`) and its constraint variables.
    fn plan_ids(&self, plan: &SpecPlan) -> HashMap<u32, Type> {
        let mut m = self.clone_subst(&plan.src, &plan.subs);
        for (id, n) in self.cvar_name_map(&plan.src).unwrap_or_default() {
            if let Some((_, t)) = plan.subs.iter().find(|(v, _)| *v == n) {
                m.entry(id).or_insert_with(|| t.clone());
            }
        }
        m
    }

    /// The type found along `path` inside the obligation's parameter type.
    fn obl_var_ty(&self, o: &OwnObl, path: &[usize]) -> Option<Ty> {
        self.ty_at_path(&o.param_ty, path)
    }

    /// The ELEMENTS a borrowed-interior obligation's variables sit in: the type one level inside
    /// the borrowed container along each variable's path (`(a, b)` of a `List (a, b)`, `v` of a
    /// `Tree k v`). The clone is skipped at scalar types only when these are scalar: a tuple of
    /// `Int`s is still a heap cell the generic body could hand back (`Just p`).
    fn interior_elems(&self, o: &OwnObl) -> Vec<Ty> {
        let depth = if self.interior_multi.contains_key(&o.target) {
            2
        } else {
            1
        };
        let mut out: Vec<Ty> = Vec::new();
        for (_, path) in &o.vars {
            let cut = &path[..path.len().min(depth)];
            // a variable a closure parameter holds (its path goes through a function type): the
            // variable's own type (`b` of `a -> IO b`, not the `IO b` around it)
            let through_fun = (0..path.len())
                .any(|n| matches!(self.ty_at_path(&o.param_ty, &path[..n]), Some(Ty::Fun(..))));
            let at = if through_fun { &path[..] } else { cut };
            out.extend(self.ty_at_path(&o.param_ty, at));
        }
        out
    }

    /// The type found along a `var_paths` path inside `t` (`t` itself for an empty path).
    fn ty_at_path(&self, t: &Ty, path: &[usize]) -> Option<Ty> {
        let mut sub: Option<Ty> = Some(self.apply(t));
        for idx in path {
            sub = match sub {
                Some(Ty::Con(_, args)) => args.get(*idx).cloned(),
                Some(Ty::Tuple(ts)) => ts.get(*idx).cloned(),
                Some(Ty::Fun(a, r)) => fun_side(*a, *r, *idx),
                _ => None,
            };
        }
        sub
    }

    /// For constrained function `f`, the map from each constraint var's inference-var
    /// id to its source NAME (`a`, `b`) — from `constrained_meta` (names, in order)
    /// and `cvar_ivars` (ivars, in order). `None` if `f` isn't constrained.
    fn cvar_name_map(&self, f: &str) -> Option<HashMap<u32, String>> {
        let meta = self.constrained_meta.get(f)?;
        let ivars = self.cvar_ivars.get(f)?;
        let mut m = HashMap::default();
        for ((name, _), iv) in meta.iter().zip(ivars) {
            if let Some(id) = var_id(&self.resolve(iv)) {
                m.insert(id, name.clone());
            }
        }
        Some(m)
    }

    /// Converts an inference type to an AST type, mapping each inference var to its
    /// constraint-var NAME via `names`. Returns `None` if a var isn't a known cvar
    /// (so a use isn't a pure cvar-built type) or the type contains a function.
    fn ty_to_cvar_ast(&self, ty: &Ty, names: &HashMap<u32, String>) -> Option<Type> {
        match self.resolve(ty) {
            Ty::Var(id) => names.get(&id).map(|n| Type::Var(n.clone())),
            Ty::Con(n, args) => {
                let aargs = args
                    .iter()
                    .map(|a| self.ty_to_cvar_ast(a, names))
                    .collect::<Option<Vec<_>>>()?;
                Some(
                    aargs
                        .into_iter()
                        .fold(Type::Con(n), |acc, a| Type::App(Box::new(acc), Box::new(a))),
                )
            }
            Ty::Tuple(ts) => Some(Type::Tuple(
                ts.iter()
                    .map(|t| self.ty_to_cvar_ast(t, names))
                    .collect::<Option<Vec<_>>>()?,
            )),
            Ty::Fun(..) => None,
        }
    }

    /// [`Self::ty_to_cvar_ast`] that also converts function types (a closure's signature).
    fn ty_to_cvar_ast_sig(&self, ty: &Ty, names: &HashMap<u32, String>) -> Option<Type> {
        match self.resolve(ty) {
            Ty::Fun(from, to) => Some(Type::Arrow {
                mult: Mult::Many,
                from: Box::new(self.ty_to_cvar_ast_sig(&from, names)?),
                to: Box::new(self.ty_to_cvar_ast_sig(&to, names)?),
            }),
            t => self.ty_to_cvar_ast(&t, names),
        }
    }

    /// The post-passes: integer-literal defaulting, exhaustiveness, obligation
    /// discharge, and the monomorphization artifacts. Runs over whatever bodies
    /// were checked (all of them for [`infer`], one for a per-decl partial).
    /// The element types put into an `Array` that are (or are instantiated to) HEAP types. An
    /// element still a type variable is traced through every use that instantiates it: a
    /// body var of a signed function maps back to its scheme var (`body_insts`), and each use
    /// of that scheme (`inst_uses`) yields the instantiated type at the use's span, checked in
    /// turn. Conservative: a var shared by several schemes is followed into all of them.
    fn heap_array_elems(&mut self) -> Vec<(Span, String)> {
        // resolved body var id → scheme var ids
        let mut to_scheme: HashMap<u32, Vec<u32>> = HashMap::default();
        for m in &self.body_insts {
            for (sv, fv) in m {
                if let Ty::Var(id) = self.apply(&Ty::Var(*fv)) {
                    to_scheme.entry(id).or_default().push(*sv);
                }
            }
        }
        // scheme var → (instantiated var, use span)
        let mut uses: HashMap<u32, Vec<(u32, Span)>> = HashMap::default();
        for (m, sp) in &self.inst_uses {
            for (sv, fv) in m {
                uses.entry(*sv).or_default().push((*fv, *sp));
            }
        }
        let mut out: Vec<(Span, String)> = Vec::new();
        let mut seen_vars: HashSet<u32> = HashSet::default();
        // `direct`: the type at the array operation itself. A fully concrete heap element there
        // is supported natively (the operation copies elements in and out at that type); one
        // only reached through a generic function's type variable, or one that still contains
        // a variable or a function, has no concrete type to copy or free at the operation.
        let mut work: Vec<(Ty, Span, bool)> = self
            .arr_elems
            .iter()
            .map(|(t, sp)| (t.clone(), *sp, true))
            .collect();
        while let Some((t, sp, direct)) = work.pop() {
            let t = self.apply(&t);
            let mut vars = HashSet::default();
            free_vars(&t, &mut vars);
            if !self.is_scalar_elem(&t) && !matches!(t, Ty::Var(_)) {
                let copyable = vars.is_empty() && self.copyable_elem(&t, &mut HashSet::default());
                if !(direct && copyable) {
                    out.push((sp, show_ty(&t)));
                    if !direct && copyable {
                        self.clonable_array_uses.push(sp);
                    }
                }
                continue;
            }
            // a bare var: follow it to the uses that instantiate it
            for v in vars {
                if !seen_vars.insert(v) {
                    continue;
                }
                let mut svs = vec![v];
                svs.extend(to_scheme.get(&v).cloned().unwrap_or_default());
                for sv in svs {
                    for (fv, usp) in uses.get(&sv).cloned().unwrap_or_default() {
                        work.push((Ty::Var(fv), usp, false));
                    }
                }
            }
        }
        out.sort_by_key(|(sp, _)| *sp);
        out.dedup_by_key(|(sp, _)| *sp);
        out
    }

    /// The resolved ids of the type variables a signed function's body was checked against (its
    /// signature's variables, instantiated): they stand for the caller's types.
    /// Each generic `where`-local variable used at ONE type (all the local's instantiations
    /// agree) → the variable it is instantiated to.
    fn single_where_insts(&self) -> HashMap<u32, u32> {
        let mut seen: HashMap<u32, Option<(u32, Ty)>> = HashMap::default();
        for (_, inst) in &self.where_insts {
            for (q, u) in inst {
                let t = self.apply(&Ty::Var(*u));
                match seen.get(q) {
                    None => {
                        seen.insert(*q, Some((*u, t)));
                    }
                    Some(Some((_, prev))) if *prev != t => {
                        seen.insert(*q, None);
                    }
                    _ => {}
                }
            }
        }
        seen.into_iter()
            .filter_map(|(q, v)| v.map(|(u, _)| (q, u)))
            .collect()
    }

    fn signature_vars(&self) -> HashSet<u32> {
        self.body_insts
            .iter()
            .flat_map(|m| m.values())
            .filter_map(|fv| match self.apply(&Ty::Var(*fv)) {
                Ty::Var(id) => Some(id),
                _ => None,
            })
            .collect()
    }

    /// An `Array` element the native backends store as a raw word with nothing to reclaim: a
    /// primitive scalar, or a `data` type whose constructors are all nullary (an immediate tag).
    /// A heap element type a native `Array` can own: one its generated helpers can copy and free —
    /// `String`, `Integer`, scalars, tuples of those, and `data` types whose fields (and type
    /// arguments) are such types. Not a closure, an `Array`/`Buffer`/handle, or anything holding one.
    fn copyable_elem(&self, t: &Ty, seen: &mut HashSet<String>) -> bool {
        match t {
            Ty::Var(_) | Ty::Fun(..) => false,
            Ty::Tuple(ts) => ts.iter().all(|x| self.copyable_elem(x, seen)),
            Ty::Con(n, args) => {
                if matches!(
                    n.as_str(),
                    "Int" | "Float" | "Bool" | "Char" | "String" | "Integer"
                ) {
                    return true;
                }
                if !self.cons.values().any(|(d, _)| d == n) {
                    return false; // a built-in resource (Array, Buffer, a handle, …)
                }
                if !args.iter().all(|a| self.copyable_elem(a, seen)) {
                    return false;
                }
                if !seen.insert(n.clone()) {
                    return true; // recursive type: its fields are being checked
                }
                self.cons
                    .values()
                    .filter(|(d, _)| d == n)
                    .flat_map(|(_, fs)| fs.iter())
                    .all(|(_, ft)| field_copyable(self, ft, seen))
            }
        }
    }

    fn is_scalar_elem(&self, t: &Ty) -> bool {
        match t {
            Ty::Con(n, args) if args.is_empty() => {
                matches!(n.as_str(), "Int" | "Float" | "Bool" | "Char")
                    || (self.cons.values().any(|(d, _)| d == n)
                        && self
                            .cons
                            .values()
                            .filter(|(d, _)| d == n)
                            .all(|(_, fs)| fs.is_empty()))
            }
            _ => false,
        }
    }

    fn finish(&mut self, module: &Module) -> Mono {
        let inf = self;
        // Phase 1b: resolve each integer literal. If context unified it to `Integer`,
        // mark it for the `fromInt` rewrite; otherwise unify it with `Int` — this both
        // defaults an unconstrained literal and re-raises the original error if a literal
        // was forced to a non-`Int` type (e.g. `Int` vs `Float`).
        let lit_vars = std::mem::take(&mut inf.int_lit_vars);
        let pat_spans = std::mem::take(&mut inf.int_lit_pat_spans);
        // user types with a `Num` instance → a literal over one is overloaded via `fromInteger`.
        let num_insts: crate::fxhash::HashSet<String> = module
            .instances
            .iter()
            .filter(|i| i.class_name == "Num")
            .map(|i| i.ty_head.clone())
            .collect();
        let mut integer_lits: crate::fxhash::HashSet<Span> = crate::fxhash::HashSet::default();
        let mut user_lits: crate::fxhash::HashMap<Span, String> = crate::fxhash::HashMap::default();
        for (span, v) in lit_vars {
            match inf.apply(&v) {
                Ty::Con(ref n, _) if n == "Integer" => {
                    integer_lits.insert(span);
                }
                // an EXPRESSION literal resolved to a user numeric type → `fromInteger$T n`.
                // A PATTERN literal cannot be a call, so it is excluded and falls through to the
                // `unify Int` below, which raises a clean type error at a user type.
                Ty::Con(ref n, _) if num_insts.contains(n) && !pat_spans.contains(&span) => {
                    user_lits.insert(span, n.clone());
                }
                // the zero of a prefix negation (an EMPTY span, `parser::try_neg_expr`) at a
                // `Float`: `-0.0` (`-x` is `-0.0 - x`, so `-(0.0)` is `-0.0`)
                Ty::Con(ref n, _) if n == "Float" && span.0 == span.1 => {
                    user_lits.insert(span, "Float".into());
                }
                _ => {
                    inf.unify(&v, &Ty::Con("Int".into(), vec![]), span);
                }
            }
        }
        for (name, span, sig, declared) in std::mem::take(&mut inf.sig_checks) {
            inf.check_sig_general(&name, span, &sig, &declared);
        }
        inf.check_exhaustiveness();
        let mut mono = inf.discharge_obligations(module);
        mono.integer_lits = integer_lits;
        mono.user_lits = user_lits;
        // Phase B (generic-owning corner): the owning-generic specializations
        // (`dropList$P`), merged with the typeclass ones.
        let owning = inf.discharge_owning(&mut mono.specs, &mono.resolutions);
        mono.resolutions.extend(owning.resolutions);
        mono.specs.extend(owning.specs);
        // Both sources iterate hash maps; a fixed order keeps the emitted clones (and the
        // numbering of the closures inside them) the same from run to run.
        mono.specs.sort_by(|a, b| a.name.cmp(&b.name));
        // Phase 4: resolve + convert constructor return types before passing on. A type
        // variable NOTHING constrains (`Left s :: Either String b` in monomorphic code) has no
        // values anywhere in the program, so it defaults to `Int`: the cell then gets a concrete
        // destructor key (`Either$String$Int`) that frees its real payload — without one it was
        // never freed. A variable of a generic function's own signature (`own_vars`) is NOT
        // defaulted: it stands for whatever the caller passes.
        let own_vars = inf.signature_vars();
        // A generic `where`-local is generalized over its own variables, so a cell its body
        // builds (`go acc (Cons y ys) = go (Cons y acc) ys`) carries them, not the caller's. Used
        // at ONE type, it is lowered at that type (its parameters, below): its cells take it too.
        // Left alone they defaulted to `Int`, and the cell's destructor key (`List$Int`) did not
        // free its Strings (a leak the verifier could not see), or disagreed with the parameters
        // it was built from (AX0910 for an unsigned local).
        let one_inst = inf.single_where_insts();
        let con_tys = std::mem::take(&mut inf.con_ret_tys);
        mono.makecon_tys = con_tys
            .into_iter()
            .filter_map(|(sp, ty)| {
                let resolved = inf.apply(&rename_vars(&inf.apply(&ty), &one_inst));
                let before = resolved.clone();
                let resolved = default_free_vars(&resolved, &own_vars);
                if resolved != before {
                    crate::verify::note_defaulted(sp);
                }
                ty_to_ast(&resolved).map(|ast| (sp, ast))
            })
            .collect();
        // Phase 2c array: resolve + convert `newArray` return types for mono
        // destructor generation (Array$List$P, etc.)
        let array_tys = std::mem::take(&mut inf.array_ret_tys);
        mono.array_tys = array_tys
            .into_iter()
            .filter_map(|(sp, ty)| {
                let resolved = inf.apply(&ty);
                ty_to_ast(&resolved).map(|ast| (sp, ast))
            })
            .collect();
        mono.heap_array_elems = inf.heap_array_elems();
        let mut sites: Vec<(Span, String, Type)> = Vec::new();
        for sp in std::mem::take(&mut inf.clonable_array_uses) {
            let Some((name, ty)) = inf.inst_sites.get(&sp).cloned() else {
                continue;
            };
            let ty = inf.apply(&ty);
            let mut vars = HashSet::default();
            free_vars(&ty, &mut vars);
            if vars.is_empty() {
                if let Some(t) = ty_to_ast_sig(&ty) {
                    sites.push((sp, name, t));
                }
            }
        }
        sites.sort_by_key(|(sp, ..)| *sp);
        sites.dedup_by_key(|(sp, ..)| *sp);
        mono.array_spec_sites = sites;
        // `where`-local return types: reify each to its concrete RESULT type (peel the
        // parameter arrows) so the lowering can key a call to a heap-returning local. Only
        // ground result types survive `ty_to_ast` (a polymorphic local returning a bare
        // type var has no concrete drop key anyway — it stays unkeyed, as before).
        // each clone's (`heads$String$Int`) substitution over its source's inference variables, its
        // own `where`-locals included (`Infer::clone_subst`, which reads `where_insts`, taken
        // below): a local of a clone is lowered at the clone's types (`heads$String$Int$go`), not
        // left untyped
        let plans: Vec<(String, String, HashMap<u32, Type>)> = mono
            .specs
            .iter()
            .map(|p| (format!("{}$", p.src), p.name.clone(), inf.plan_ids(p)))
            .collect();
        let where_tys = std::mem::take(&mut inf.where_ret_tys);
        let mut insts: HashMap<String, Vec<Ty>> = HashMap::default();
        for (name, map) in std::mem::take(&mut inf.where_insts) {
            if let Some(ty) = where_tys.get(&name) {
                let t = inf.apply(&rename_vars(&inf.apply(ty), &map));
                insts.entry(name).or_default().push(t);
            }
        }
        for (name, ty) in &where_tys {
            for (prefix, clone, m) in &plans {
                let Some(local) = name.strip_prefix(prefix.as_str()) else {
                    continue;
                };
                let mut resolved = inf.apply(ty);
                let mut params: Vec<Option<Type>> = Vec::new();
                while let Ty::Fun(p, r) = resolved {
                    params.push(inf.subst_to_ast(&p, m));
                    resolved = inf.apply(&r);
                }
                let cname = format!("{clone}${local}");
                if let Some(ast) = inf.subst_to_ast(&resolved, m) {
                    mono.where_ret_tys.entry(cname.clone()).or_insert(ast);
                }
                mono.where_param_tys.entry(cname).or_insert(params);
            }
        }
        for (name, ty) in where_tys {
            // A generic local used at ONE type is lowered at that type (its uses agree once
            // resolved): `cp ys = … Cons y (cp rest) …` applied to a `List String` owns, frees
            // and copies Strings. Used at several types it keeps its generic type (parameters
            // with a type variable are `None`).
            let ty = match insts.get(&name).map(|v| v.as_slice()) {
                Some([first, rest @ ..]) if rest.iter().all(|t| t == first) => first.clone(),
                _ => ty,
            };
            // Walk the inferred arrow once: collect each PARAM type (position-indexed, `None` when
            // non-ground/unrepresentable → the lowering treats it as not-owned), then the RESULT.
            let mut resolved = inf.apply(&ty);
            let mut params: Vec<Option<Type>> = Vec::new();
            while let Ty::Fun(p, r) = resolved {
                params.push(ty_to_ast(&inf.apply(&p)));
                resolved = inf.apply(&r);
            }
            if let Some(ast) = ty_to_ast(&resolved) {
                mono.where_ret_tys.insert(name.clone(), ast);
            }
            mono.where_param_tys.insert(name, params);
        }
        // Phase 4: merge call-site result types into `makecon_tys` (a shared span→Type
        // map, already threaded to every backend). Call spans are disjoint from
        // constructor spans, and the `MakeCon` lowering only looks up constructor spans,
        // so this is safe and needs no extra plumbing — the lowering reads the same map
        // for a `CallDirect`'s concrete drop key.
        let call_tys = std::mem::take(&mut inf.call_ret_tys);
        for (sp, ty) in &inf.lam_full_tys {
            let k = fun_arrows(&inf.apply(ty));
            if k > 0 {
                mono.arrows.spans.insert(*sp, k);
            }
        }
        for (sp, ty) in call_tys {
            let resolved = inf.apply(&ty);
            let k = fun_arrows(&resolved);
            if k > 0 {
                mono.arrows.spans.insert(sp, k);
            }
            if let Some(ast) = ty_to_ast(&resolved) {
                mono.makecon_tys.entry(sp).or_insert(ast);
            }
        }
        // Closure-linearity: merge USER-lambda param types (keyed by the param's `Pat::Var`
        // span, disjoint from the above). Only CONCRETE types survive `ty_to_ast` — a param
        // that stays a bare type variable is skipped (no static drop key; Phase D residual).
        // A lambda inside a generic `where`-local used at ONE type takes that type, as the
        // local's parameters and cells do (`one_inst`): `go zs = (\\v -> …) zs` in a function
        // on `List String` owns and frees a `List String`.
        // …and each lambda's whole type, by the lambda's own span: what it returns tells the
        // lowering whether handing its caller a capture it borrows can matter (a scalar result
        // is a copied value; `core::copy_consumed_captures`)
        // (read, not taken: the lambda lift reads them afterwards)
        for (sp, ty) in &inf.lam_full_tys {
            let (sp, resolved) = (*sp, inf.apply(ty));
            if let Some(ast) = ty_to_ast_sig(&resolved) {
                mono.makecon_tys.entry(sp).or_insert(ast);
            }
        }
        let lam_tys = std::mem::take(&mut inf.lam_param_tys);
        for (sp, ty) in lam_tys {
            let resolved = inf.apply(&rename_vars(&inf.apply(&ty), &one_inst));
            if let Some(ast) = ty_to_ast(&resolved) {
                mono.makecon_tys.entry(sp).or_insert(ast);
            } else if let Some(ast) = ty_to_ast_vars(&resolved) {
                // a GENERIC heap type (`List a`): recorded with its variables, which no
                // destructor key accepts (`mono_key` declines a variable), so the lowering is
                // unchanged — native candidacy reads it to keep such a lambda out
                // (`core::generic_heap_lambda_param`: the closure would own what it cannot free)
                if !matches!(ast, Type::Var(_)) {
                    mono.makecon_tys.entry(sp).or_insert(ast);
                }
            }
        }
        mono
    }
}

/// What native closures need to agree on how many arguments each takes (`core::eta_expand`).
#[derive(Debug, Clone, Default)]
pub struct Arity {
    /// the arrows of the type at each lambda (its own span) and of the result of each
    /// function-valued application
    pub spans: HashMap<Span, usize>,
    /// a function → a generic function it uses at a type putting a function where the generic
    /// one sees only a type variable as an arrow's result (`map g xs`, `g :: Int -> Int -> Int`
    /// a local: `map` calls `g` with one argument, a closure taking two), with that type shown.
    /// Native code leaves such a function out (AX0916); a higher-order call the specializer
    /// clones (`map max3 xs`) is concrete and is not one of these.
    pub generic_fn: HashMap<String, (String, String)>,
}

/// How many arrows a (resolved) type has at its top: `Int -> Int -> Int` 2, `Int` 0.
fn fun_arrows(t: &Ty) -> usize {
    let mut n = 0;
    let mut t = t;
    while let Ty::Fun(_, r) = t {
        n += 1;
        t = r;
    }
    n
}

/// Built-in overloaded operators — arithmetic `+ - *` (`Num`, `a -> a -> a`)
/// and comparisons `== < >` (`Ord`, `a -> a -> Bool`), both over `Int` and
/// `Float`. At each use inference resolves `a`, and the AST rewrite
/// (`main::resolve_methods`) leaves the `Int` operator as-is and rewrites the
/// `Float` one to its dotted form (`+` → `+.`, `<` → `<.`), which the backends
/// already lower. (`mod` and `/` stay monomorphic: `Int` has no `/`.)
pub fn is_builtin_op_method(op: &str) -> bool {
    matches!(op, "+" | "-" | "*" | "==" | "<" | ">")
}

/// The built-in `Integral` operators (`div`/`mod`) — overloaded over Int/Integer.
pub fn is_integral_method(op: &str) -> bool {
    matches!(op, "div" | "mod")
}

/// The built-in division operator `/` — overloaded over Int/Float/Integer. Unlike the `Num`
/// operators it ALWAYS rewrites (there is no backend `/`): see [`division_resolve`].
pub fn is_division_method(op: &str) -> bool {
    op == "/"
}

/// The operand types that `Num`/`Division` resolve by the fast built-in rewrite (no dict):
/// `Int`/`Float`/`Integer`. Any OTHER operand is a user type that dispatches through the
/// instance it declares (`instance Num Complex` → `+$Complex`).
pub fn is_primitive_num(ty: &str) -> bool {
    matches!(ty, "Int" | "Float" | "Integer")
}

/// The dispatch target for a comparison operator (`== < >`) over a USER type `name`: `==` → the
/// `Eq` method `eq$T`, `<`/`>` → the synthesized strict `Ord` helpers `lt$T`/`gt$T` (see
/// `synth_ord_cmp_helpers`). `None` when the required `Eq`/`Ord` instance is absent — so the
/// resolver falls through to the generic arm and a missing instance surfaces as AX0404.
fn cmp_user_target(
    method: &str,
    name: &str,
    instances: &crate::fxhash::HashSet<(String, String)>,
) -> Option<String> {
    let has = |cls: &str| instances.contains(&(cls.to_string(), name.to_string()));
    match method {
        "==" if has("Eq") => Some(crate::ast::method_impl_name("eq", name)),
        "<" if has("Ord") => Some(crate::ast::method_impl_name("lt", name)),
        ">" if has("Ord") => Some(crate::ast::method_impl_name("gt", name)),
        _ => None,
    }
}

/// The `Eq`/`Ord` method name a comparison operator dispatches to over a user type: `==` →
/// `eq`, `<` → `lt`, `>` → `gt` (the strict helpers `synth_ord_cmp_helpers` builds).
fn cmp_method_name(op: &str) -> &'static str {
    match op {
        "<" => "lt",
        ">" => "gt",
        _ => "eq",
    }
}

/// The mangled target of a built-in operator method (`+ - * == < >`) specialized over a USER type
/// `ti`: the arithmetic ops take the same-named instance method (`+$T`), the comparison ops map to
/// the `Eq`/`Ord` methods (`eq$T` / strict `lt$T`/`gt$T`, synthesized by `synth_ord_cmp_helpers`).
fn builtin_op_user_target(m: &str, ti: &str) -> String {
    crate::ast::method_impl_name(builtin_op_named(m), ti)
}

/// The method a built-in operator names over a user type: the comparisons map to their
/// `Eq`/`Ord` methods (`==` → `eq`, `<` → `lt`, `>` → `gt`); `+ - *` keep their own name.
fn builtin_op_named(m: &str) -> &str {
    match m {
        "==" | "<" | ">" => cmp_method_name(m),
        _ => m,
    }
}

/// The concrete primitive `/` resolves to over the operand type `ty` (`"Int"`/`"Float"`/
/// `"Integer"`; an unconstrained use defaults to `Int`): truncated integer division, float
/// division, or arbitrary-precision division. All three are already lowered by the backends.
pub fn division_resolve(ty: &str) -> &'static str {
    match ty {
        "Float" => "/.",
        "Integer" => "div#I",
        _ => "div", // Int (and the Int default for an unconstrained use)
    }
}

/// The dotted (`Float`) form of a built-in overloaded operator — the rewrite
/// target when a use resolves to `Float`.
pub fn builtin_op_float(op: &str) -> &'static str {
    match op {
        "+" => "+.",
        "-" => "-.",
        "*" => "*.",
        "==" => "==.",
        "<" => "<.",
        ">" => ">.",
        _ => unreachable!("not a built-in overloaded operator: {op}"),
    }
}

/// Integer (§ Listing 1.4) counterparts, resolved like the Float ones — the
/// executors lower `#I` operators to the arbitrary-precision runtime (`axion_bignum_*`).
pub fn builtin_op_integer(op: &str) -> &'static str {
    match op {
        "+" => "+#I",
        "-" => "-#I",
        "*" => "*#I",
        "==" => "==#I",
        "<" => "<#I",
        ">" => ">#I",
        "div" => "div#I",
        "mod" => "mod#I",
        _ => unreachable!("not a built-in overloaded operator: {op}"),
    }
}

/// String (§text) counterparts of the built-in `Ord` comparisons, resolved like
/// the Float/Integer ones — `core`/`interp` lower the `#str` markers to the
/// byte-lexicographic `axion_str_cmp`. Only the comparisons (`== < >`) have a
/// String instance; `+ - *` (Num) do not.
pub fn builtin_op_str(op: &str) -> &'static str {
    match op {
        "==" => "==#str",
        "<" => "<#str",
        ">" => ">#str",
        _ => unreachable!("not a built-in String comparison operator: {op}"),
    }
}

/// The one type every function value is cloned at: a closure cell (`Int -> Int`), since a
/// generic body cannot look inside an `a` and all closures are the same cell at run time.
fn closure_cell_ty() -> Type {
    Type::Arrow {
        mult: Mult::Many,
        from: Box::new(Type::Con("Int".into())),
        to: Box::new(Type::Con("Int".into())),
    }
}

/// A scalar type (`Int`, `Float`, `Bool`, `Char`): a value with nothing to free or copy.
fn is_scalar_ast(t: &Type) -> bool {
    matches!(t, Type::Con(n) if matches!(n.as_str(), "Int" | "Float" | "Bool" | "Char"))
}

/// A built-in comparison (`== < >`) at `String`, which resolves to its `#str` operator.
fn is_str_cmp(m: &str, t: Option<&Type>) -> bool {
    matches!(m, "==" | "<" | ">") && matches!(t, Some(Type::Con(n)) if n == "String")
}

/// The type variables (by name) occurring in the surface type `t`.
pub fn type_vars(t: &Type, out: &mut HashSet<String>) {
    match t {
        Type::Var(v) => {
            out.insert(v.clone());
        }
        Type::App(f, a) => {
            type_vars(f, out);
            type_vars(a, out);
        }
        Type::Arrow { from, to, .. } => {
            type_vars(from, out);
            type_vars(to, out);
        }
        Type::Tuple(ts) => ts.iter().for_each(|x| type_vars(x, out)),
        _ => {}
    }
}

/// All type-variable occurrences in `t`, each with its positional path.
/// Multi-var owning params (e.g. `Tree a b`) return both vars' paths.
/// `t` with every type variable outside `keep` replaced by `Int` (see `finish`).
fn default_free_vars(t: &Ty, keep: &HashSet<u32>) -> Ty {
    match t {
        Ty::Var(v) if !keep.contains(v) => Ty::Con("Int".into(), vec![]),
        Ty::Var(_) => t.clone(),
        Ty::Con(n, args) => Ty::Con(
            n.clone(),
            args.iter().map(|a| default_free_vars(a, keep)).collect(),
        ),
        Ty::Fun(a, b) => Ty::Fun(
            Box::new(default_free_vars(a, keep)),
            Box::new(default_free_vars(b, keep)),
        ),
        Ty::Tuple(ts) => Ty::Tuple(ts.iter().map(|a| default_free_vars(a, keep)).collect()),
    }
}

/// The names a clause refers to (its `where` locals' bodies too)
fn clause_names(c: &Clause, out: &mut HashSet<String>) {
    fn ex(e: &Expr, out: &mut HashSet<String>) {
        match e {
            Expr::Var(n, _) => {
                out.insert(n.clone());
            }
            Expr::Int(..) | Expr::Float(..) | Expr::Str(..) | Expr::Con(..) => {}
            Expr::Lam(_, b, _) => ex(b, out),
            Expr::App(a, b, _) | Expr::BinOp(_, a, b, _) => {
                ex(a, out);
                ex(b, out);
            }
            Expr::If(a, b, c, _) => {
                ex(a, out);
                ex(b, out);
                ex(c, out);
            }
            Expr::Let(fs, b, _) => {
                fs.iter()
                    .flat_map(|f| &f.clauses)
                    .for_each(|c| clause_names(c, out));
                ex(b, out);
            }
            Expr::Case(sc, arms, _) => {
                ex(sc, out);
                arms.iter().for_each(|(_, a)| ex(a, out));
            }
            Expr::Tuple(es, _) => es.iter().for_each(|e| ex(e, out)),
            Expr::RecordCon(_, fs, _) => fs.iter().for_each(|(_, e)| ex(e, out)),
            Expr::RecordUpd(b, fs, _) => {
                ex(b, out);
                fs.iter().for_each(|(_, e)| ex(e, out));
            }
        }
    }
    match &c.body {
        Body::Plain(e) => ex(e, out),
        Body::Guarded(arms) => arms.iter().for_each(|(g, r)| {
            ex(g, out);
            ex(r, out);
        }),
    }
    c.wher
        .iter()
        .flat_map(|w| &w.clauses)
        .for_each(|c| clause_names(c, out));
}

fn clause_has_lambda(c: &Clause) -> bool {
    fn ex(e: &Expr) -> bool {
        match e {
            Expr::Lam(..) => true,
            Expr::Int(..) | Expr::Float(..) | Expr::Str(..) | Expr::Var(..) | Expr::Con(..) => {
                false
            }
            Expr::App(a, b, _) | Expr::BinOp(_, a, b, _) => ex(a) || ex(b),
            Expr::If(a, b, c, _) => ex(a) || ex(b) || ex(c),
            Expr::Let(fs, b, _) => {
                fs.iter().any(|f| f.clauses.iter().any(clause_has_lambda)) || ex(b)
            }
            Expr::Case(s, arms, _) => ex(s) || arms.iter().any(|(_, a)| ex(a)),
            Expr::Tuple(es, _) => es.iter().any(ex),
            Expr::RecordCon(_, fs, _) => fs.iter().any(|(_, e)| ex(e)),
            Expr::RecordUpd(b, fs, _) => ex(b) || fs.iter().any(|(_, e)| ex(e)),
        }
    }
    let body = match &c.body {
        Body::Plain(e) => ex(e),
        Body::Guarded(arms) => arms.iter().any(|(g, r)| ex(g) || ex(r)),
    };
    body || c
        .wher
        .iter()
        .any(|w| w.clauses.iter().any(clause_has_lambda))
}

/// The result type of a signature (past every top-level arrow).
fn sig_result(mut t: &Type) -> &Type {
    while let Type::Arrow { to, .. } = t {
        t = to;
    }
    t
}

fn var_paths(t: &Type) -> Vec<(String, Vec<usize>)> {
    var_paths_in(t, false)
}

/// The argument (`0`) or the result (`1`) of a function type, for a path through a closure
/// parameter's type ([`var_paths_in`])
fn fun_side(a: Ty, r: Ty, idx: usize) -> Option<Ty> {
    match idx {
        0 => Some(a),
        1 => Some(r),
        _ => None,
    }
}

/// [`var_paths`], also through function types when `arrows` (`0` the argument, `1` the result:
/// `c` of `a -> b -> c` at `[1, 1]`): the variables only a closure parameter's type holds
fn var_paths_in(t: &Type, arrows: bool) -> Vec<(String, Vec<usize>)> {
    fn walk(t: &Type, var: &str, acc: &mut Vec<usize>, arrows: bool) -> Option<Vec<usize>> {
        match t {
            Type::Arrow { from, to, .. } if arrows => {
                for (i, x) in [from, to].into_iter().enumerate() {
                    acc.push(i);
                    if let Some(r) = walk(x, var, acc, arrows) {
                        return Some(r);
                    }
                    acc.pop();
                }
                None
            }
            Type::Var(v) if v == var => Some(acc.clone()),
            Type::App(..) => {
                // `T a b` is `App(App(T, a), b)`: flatten the spine so each argument gets its
                // index in the `Ty::Con` argument list (`k` is 0 and `v` is 1 in `Map k v`; both
                // used to be 0, so `v` read `k`'s type)
                let mut args = Vec::new();
                let mut head = t;
                while let Type::App(f, a) = head {
                    args.push(a.as_ref());
                    head = f;
                }
                args.reverse();
                for (i, a) in args.into_iter().enumerate() {
                    acc.push(i);
                    if let Some(r) = walk(a, var, acc, arrows) {
                        acc.pop();
                        return Some(r);
                    }
                    acc.pop();
                }
                None
            }
            Type::Tuple(ts) => {
                for (i, x) in ts.iter().enumerate() {
                    acc.push(i);
                    if let Some(r) = walk(x, var, acc, arrows) {
                        return Some(r);
                    }
                    acc.pop();
                }
                None
            }
            _ => None,
        }
    }
    let mut vars = HashSet::default();
    type_vars(t, &mut vars);
    let mut out = Vec::new();
    for var in &vars {
        if let Some(path) = walk(t, var, &mut Vec::new(), arrows) {
            out.push((var.clone(), path));
        }
    }
    // stable order so mangle is deterministic
    out.sort_by(|a, b| a.0.cmp(&b.0));
    out
}

/// The AST form of a fully-concrete inferred type (the Phase B signature
/// substitution): `Ty::Con("P", [])` → `P`, `Ty::Con("Maybe", [P])` →
/// `Maybe P`. None if any part is unresolved (a var or a function) — the seed
/// then stays generic.
/// A `data` field type for [`Infer::copyable_elem`]: a type parameter stands for a type argument,
/// which is checked separately.
fn field_copyable(inf: &Infer, t: &Ty, seen: &mut HashSet<String>) -> bool {
    match t {
        Ty::Var(_) => true,
        Ty::Tuple(ts) => ts.iter().all(|x| field_copyable(inf, x, seen)),
        Ty::Con(n, args) if args.iter().any(|a| matches!(a, Ty::Var(_))) => {
            // `List a` inside `data Rose a`: the head must be copyable; its args are params
            inf.copyable_elem(&Ty::Con(n.clone(), Vec::new()), seen)
                || (inf.cons.values().any(|(d, _)| d == n)
                    && args.iter().all(|a| field_copyable(inf, a, seen)))
        }
        _ => inf.copyable_elem(t, seen),
    }
}

fn ty_to_ast(t: &Ty) -> Option<Type> {
    // A bare function type at the top is a partial application's (`Cons 3`), whose span the
    // full application may share: never recorded (the full application's type is the one that
    // counts). Nested in a type (`Maybe (Int -> Int)`, a tuple element) it is a closure value.
    match t {
        Ty::Fun(..) => None,
        _ => ty_to_ast_nested(t),
    }
}

/// [`ty_to_ast_nested`] that keeps an unresolved variable as `Type::Var("?N")` (no function types).
fn ty_to_ast_vars(t: &Ty) -> Option<Type> {
    match t {
        Ty::Con(n, args) => {
            let mut x = Type::Con(n.clone());
            for a in args {
                x = Type::App(Box::new(x), Box::new(ty_to_ast_vars(a)?));
            }
            Some(x)
        }
        Ty::Tuple(ts) => Some(Type::Tuple(
            ts.iter().map(ty_to_ast_vars).collect::<Option<Vec<_>>>()?,
        )),
        Ty::Var(v) => Some(Type::Var(format!("?{v}"))),
        Ty::Fun(..) => None,
    }
}

/// [`ty_to_ast`] below the top: a function type is a closure cell (destructor key `Closure`).
fn ty_to_ast_nested(t: &Ty) -> Option<Type> {
    match t {
        Ty::Con(n, args) => {
            let mut x = Type::Con(n.clone());
            for a in args {
                x = Type::App(Box::new(x), Box::new(ty_to_ast_nested(a)?));
            }
            Some(x)
        }
        Ty::Tuple(ts) => Some(Type::Tuple(
            ts.iter()
                .map(ty_to_ast_nested)
                .collect::<Option<Vec<_>>>()?,
        )),
        Ty::Fun(from, to) => Some(Type::Arrow {
            mult: Mult::Many,
            from: Box::new(ty_to_ast_nested(from)?),
            to: Box::new(ty_to_ast_nested(to)?),
        }),
        Ty::Var(_) => None,
    }
}

/// Like [`ty_to_ast`] but ALSO converts function types to AST `Arrow`s — for recovering a
/// full concrete SIGNATURE (a closure's type) rather than a mono-key element type. Every
/// recovered arrow gets the default `Mult::Many`; consume-inference re-derives `%1` from the
/// body afterward, so the multiplicity here is only a starting point. Still `None` on any
/// residual type variable (a polymorphic closure is left unsigned → the generic HOF).
fn ty_to_ast_sig(t: &Ty) -> Option<Type> {
    match t {
        Ty::Fun(from, to) => Some(Type::Arrow {
            mult: Mult::Many,
            from: Box::new(ty_to_ast_sig(from)?),
            to: Box::new(ty_to_ast_sig(to)?),
        }),
        _ => ty_to_ast(t),
    }
}

/// The spec-name mangle of a substitution type: `P` → `P`, `Maybe P` →
/// `Maybe$P`. Matches the destructor-key mangling (`mono_key`, core.rs) so the
/// names stay readable (`dropList$Maybe$P` ↔ `axion_drop_List$Maybe$P`).
pub fn ty_mangle(t: &Type) -> String {
    match t {
        Type::Arrow { .. } => "Closure".to_string(),
        Type::Con(n) => n.clone(),
        Type::App(f, a) => format!("{}${}", ty_mangle(f), ty_mangle(a)),
        Type::Tuple(ts) => format!(
            "({})",
            ts.iter().map(ty_mangle).collect::<Vec<_>>().join(",")
        ),
        _ => String::new(),
    }
}

// --- monomorphic `Show` synthesis (see `Mono::synth_shows`) ------------------
//
// Two kinds of type have no usable nominal `Show` instance the single-`t`
// monomorphizer can specialize: TUPLES (anonymous — no instance at all) and
// MULTI-PARAM derived data (`Either a b` — the machinery only substitutes the
// FIRST constraint var, so `show (Right True)` mis-dispatches the `b` field).
// For both, we synthesize a monomorphic `show$<mangle>` / `showArg$<mangle>` per
// concrete shape, resolving each component/field at its OWN concrete type. Every
// name keys on `ty_mangle`, so it matches whatever the surrounding specialization
// machinery rewrites an internal `show`/`showArg` to (`show$List$(Int,Int)`'s
// body calls `show$(Int,Int)`), which is what makes composition connect.

/// The `show`/`showArg` impl name for a concrete type: `show$Int`,
/// `showArg$List$Int`, `show$(Int,Int)`, `showArg$Either$Int$Bool` — always
/// `<method>$<ty_mangle>`.
fn show_impl_name(method: &str, t: &Type) -> String {
    format!("{method}${}", ty_mangle(t))
}

/// Head constructor + concrete arguments of an applied type
/// (`App(App(Con Either, Int), Bool)` → `("Either", [Int, Bool])`).
fn flatten_app_ty(t: &Type) -> (Option<&str>, Vec<Type>) {
    match t {
        Type::Con(n) => (Some(n.as_str()), Vec::new()),
        Type::App(f, a) => {
            let (h, mut args) = flatten_app_ty(f);
            args.push((**a).clone());
            (h, args)
        }
        _ => (None, Vec::new()),
    }
}

/// A data type with 2+ parameters that derives `Show` — the case the single-`t`
/// specializer gets wrong, so we synthesize it monomorphically instead.
fn is_multi_derived_show(name: &str, nargs: usize, decls: &HashMap<&str, &DataDecl>) -> bool {
    decls.get(name).is_some_and(|d| {
        d.params.len() == nargs && nargs >= 2 && d.deriving.iter().any(|c| c == "Show")
    })
}

/// Whether `ty` needs monomorphic synthesis anywhere inside it (a tuple, or a
/// multi-param derived-`Show` data type). Keeps ordinary programs off this path.
fn type_needs_synth(t: &Type, decls: &HashMap<&str, &DataDecl>) -> bool {
    match t {
        Type::Tuple(_) => true,
        _ => {
            let (head, args) = flatten_app_ty(t);
            (matches!(head, Some(h) if is_multi_derived_show(h, args.len(), decls)))
                || args.iter().any(|a| type_needs_synth(a, decls))
        }
    }
}

fn subst_type(t: &Type, sub: &HashMap<String, Type>) -> Type {
    match t {
        Type::Var(v) => sub.get(v).cloned().unwrap_or_else(|| t.clone()),
        Type::Con(_) | Type::Unit => t.clone(),
        Type::App(f, a) => Type::App(Box::new(subst_type(f, sub)), Box::new(subst_type(a, sub))),
        Type::Arrow { mult, from, to } => Type::Arrow {
            mult: *mult,
            from: Box::new(subst_type(from, sub)),
            to: Box::new(subst_type(to, sub)),
        },
        Type::Tuple(ts) => Type::Tuple(ts.iter().map(|x| subst_type(x, sub)).collect()),
    }
}

/// The mangle key of a data instantiation (`Either$Int$Bool`).
fn data_show_key(name: &str, args: &[Type]) -> String {
    let parts: Vec<String> = args.iter().map(ty_mangle).collect();
    format!("{name}${}", parts.join("$"))
}

/// The applied AST type of a data instantiation (`Either Int Bool`).
fn applied_ty(name: &str, args: &[Type]) -> Type {
    args.iter().fold(Type::Con(name.into()), |acc, a| {
        Type::App(Box::new(acc), Box::new(a.clone()))
    })
}

/// The method a derived instance calls on each FIELD: `Show`→`showArg` (nesting
/// parens), `Eq`→`eq`, `Ord`→`le`.
fn class_field_method(class: &str) -> &'static str {
    match class {
        "Eq" => "eq",
        "Ord" => "le",
        _ => "showArg",
    }
}

/// Collects the concrete tuple / multi-param-data shapes a program derives
/// `Show`/`Eq`/`Ord` over, plus the extra spec seeds their parametric sub-parts
/// need. Owns its accumulators (merged into the discharge locals afterward) to
/// stay out of the loop's borrows. Tuples are `Show`-only (no tuple Eq/Ord).
#[derive(Default)]
struct SynthNeeds {
    tuples: Vec<Vec<Type>>,                     // tuple shapes → `show$(…)`
    tuple_eqord: Vec<(String, Vec<Type>)>,      // (Eq|Ord, tuple shape) → `eq$(…)` / `le$(…)`…
    datas: Vec<(String, String, Vec<Type>)>,    // (class, data, args) → `<m>$Name$…`
    seeds: Vec<(String, Span, String, String)>, // extra method_seeds (parametric parts)
    key_types: Vec<(String, Type)>,             // extra key_types entries
    missing: Vec<(String, Type, Span)>,         // (class, field type, span) → AX0404
}

impl SynthNeeds {
    // --- Show (tuples + multi-param data; container-composition aware) --------

    /// Ensure `show`/`showArg` for `ty` (and everything it transitively needs)
    /// will exist after synthesis + specialization.
    fn note_show(&mut self, ty: &Type, decls: &HashMap<&str, &DataDecl>) {
        if let Type::Tuple(inner) = ty {
            self.note_tuple(inner, decls);
            return;
        }
        let (head, args) = flatten_app_ty(ty);
        let Some(h) = head else { return };
        if args.is_empty() {
            return; // nullary `Con` (Int/Bool/…): `show$Con` already exists.
        }
        if is_multi_derived_show(h, args.len(), decls) {
            self.note_show_data(h, &args, decls);
            return;
        }
        // 1-param parametric container (`List a`/`Maybe a`): seed its
        // `show`/`showArg` spec at the element key so the existing machinery
        // materializes it, then recurse to catch tuples/multi-data deeper. The
        // bogus caller/span only forces the spec; no real site rewrites to it.
        for arg in &args {
            let ak = ty_mangle(arg);
            if matches!(arg, Type::App(..) | Type::Tuple(_)) {
                self.key_types.push((ak.clone(), arg.clone()));
            }
            for m in ["show", "showArg"] {
                let base = crate::ast::method_impl_name(m, h);
                self.seeds
                    .push(("$show_synth_seed".into(), (0, 0), base, ak.clone()));
            }
            self.note_show(arg, decls);
        }
    }

    fn note_tuple(&mut self, comps: &[Type], decls: &HashMap<&str, &DataDecl>) {
        if self.tuples.iter().any(|c| c == comps) {
            return;
        }
        self.tuples.push(comps.to_vec());
        for c in comps {
            self.note_show(c, decls);
        }
    }

    fn note_show_data(&mut self, name: &str, args: &[Type], decls: &HashMap<&str, &DataDecl>) {
        if self.has_data("Show", name, args) {
            return;
        }
        self.datas
            .push(("Show".into(), name.to_string(), args.to_vec()));
        if let Some(d) = decls.get(name) {
            let sub = data_subst(d, args);
            for con in &d.cons {
                for f in &con.fields {
                    self.note_show(&subst_type(&f.ty, &sub), decls);
                }
            }
        }
    }

    // --- Eq / Ord (multi-param data; every field must have the instance) ------

    /// Ensure `eq`/`le` for a multi-param derived `class` instantiation exists.
    /// Returns whether it is synthesizable (every field has the instance) — a
    /// missing field is recorded for an AX0404, and nothing is synthesized.
    fn note_eqord_data(
        &mut self,
        class: &str,
        name: &str,
        args: &[Type],
        span: Span,
        decls: &HashMap<&str, &DataDecl>,
        instances: &crate::fxhash::HashSet<(String, String)>,
    ) -> bool {
        if self.has_data(class, name, args) {
            return true; // already validated (also breaks recursive-type cycles)
        }
        let Some(d) = decls.get(name) else {
            return false;
        };
        // optimistic insert so a recursive field re-enters as already-known.
        self.datas
            .push((class.into(), name.to_string(), args.to_vec()));
        let sub = data_subst(d, args);
        let mut ok = true;
        for con in &d.cons {
            for f in &con.fields {
                if !self.note_eqord_field(class, &subst_type(&f.ty, &sub), span, decls, instances) {
                    ok = false;
                }
            }
        }
        if !ok {
            self.datas
                .retain(|(c, n, a)| !(c == class && n == name && a == args));
        }
        ok
    }

    /// Whether `class`'s method exists for a field of type `ty`, seeding any
    /// parametric spec it needs. A field with no instance is recorded (AX0404).
    fn note_eqord_field(
        &mut self,
        class: &str,
        ty: &Type,
        span: Span,
        decls: &HashMap<&str, &DataDecl>,
        instances: &crate::fxhash::HashSet<(String, String)>,
    ) -> bool {
        if let Type::Tuple(comps) = ty {
            return self.note_eqord_tuple(class, comps, span, decls, instances);
        }
        let (head, args) = flatten_app_ty(ty);
        let Some(h) = head else {
            // a bare type variable: no Eq/Ord instance can be chosen for it.
            self.missing.push((class.into(), ty.clone(), span));
            return false;
        };
        if !instances.contains(&(class.into(), h.to_string())) {
            self.missing.push((class.into(), ty.clone(), span));
            return false;
        }
        if args.is_empty() {
            return true; // base con with instance (`eq$Int`, `le$Bool`, …).
        }
        if is_multi_derived_show(h, args.len(), decls) {
            return self.note_eqord_data(class, h, &args, span, decls, instances);
        }
        // 1-param parametric WITH the instance (`Opt a` derives Eq): seed its
        // spec at the element key, then validate the element too.
        let m = class_field_method(class);
        let mut ok = true;
        for arg in &args {
            let ak = ty_mangle(arg);
            if matches!(arg, Type::App(..) | Type::Tuple(_)) {
                self.key_types.push((ak.clone(), arg.clone()));
            }
            let base = crate::ast::method_impl_name(m, h);
            self.seeds
                .push(("$eqord_synth_seed".into(), (0, 0), base, ak.clone()));
            if !self.note_eqord_field(class, arg, span, decls, instances) {
                ok = false;
            }
        }
        ok
    }

    /// Ensure `class` (`Eq` or `Ord`) for the tuple of `comps`: `eq$(…)`, or `le$(…)` with the
    /// strict `lt$(…)`/`gt$(…)` that `<`/`>` dispatch to. A tuple compares component by
    /// component (lexicographically for `Ord`), so every component needs the instance; a
    /// component without one is recorded (AX0404) and nothing is synthesized.
    fn note_eqord_tuple(
        &mut self,
        class: &str,
        comps: &[Type],
        span: Span,
        decls: &HashMap<&str, &DataDecl>,
        instances: &crate::fxhash::HashSet<(String, String)>,
    ) -> bool {
        if self
            .tuple_eqord
            .iter()
            .any(|(c, t)| c == class && t == comps)
        {
            return true;
        }
        self.tuple_eqord.push((class.into(), comps.to_vec()));
        let mut ok = true;
        for c in comps {
            if !self.note_eqord_field(class, c, span, decls, instances) {
                ok = false;
            }
        }
        if !ok {
            self.tuple_eqord
                .retain(|(c, t)| !(c == class && t == comps));
        }
        ok
    }

    fn has_data(&self, class: &str, name: &str, args: &[Type]) -> bool {
        self.datas
            .iter()
            .any(|(c, n, a)| c == class && n == name && a == args)
    }

    /// Names every synthesized function will exist under. The spec-validity check
    /// consults these (the functions are injected AFTER inference, so
    /// `func_names` doesn't list them).
    fn names(&self) -> crate::fxhash::HashSet<String> {
        let mut s = crate::fxhash::HashSet::default();
        for c in &self.tuples {
            let k = ty_mangle(&Type::Tuple(c.clone()));
            s.insert(format!("show${k}"));
            s.insert(format!("showArg${k}"));
        }
        for (class, comps) in &self.tuple_eqord {
            let k = ty_mangle(&Type::Tuple(comps.clone()));
            let methods: &[&str] = if class == "Eq" {
                &["eq"]
            } else {
                &["le", "lt", "gt"]
            };
            for m in methods {
                s.insert(format!("{m}${k}"));
            }
        }
        for (class, n, a) in &self.datas {
            let k = data_show_key(n, a);
            if class == "Show" {
                s.insert(format!("show${k}"));
                s.insert(format!("showArg${k}"));
            } else {
                s.insert(format!("{}${k}", class_field_method(class)));
            }
        }
        s
    }
}

fn data_subst(d: &DataDecl, args: &[Type]) -> HashMap<String, Type> {
    d.params.iter().cloned().zip(args.iter().cloned()).collect()
}

/// Builds every synthesized `ast::Func`: `show`/`showArg` per tuple shape and per
/// multi-param `Show` data, and `eq`/`le` per multi-param `Eq`/`Ord` data — each
/// component/field call already resolved to its concrete `<method>$<mangle>` impl.
fn synth_show_funcs(needs: &SynthNeeds, decls: &HashMap<&str, &DataDecl>) -> Vec<Func> {
    const SP: Span = (0, 0);
    let sapp = |f: Expr, a: Expr| Expr::App(Box::new(f), Box::new(a), SP);
    let sapp2 = move |f: &str, a: Expr, b: Expr| sapp(sapp(Expr::Var(f.into(), SP), a), b);
    let strcat = move |a: Expr, b: Expr| sapp2("strAppend", a, b);
    let var = |n: &str| Expr::Var(n.into(), SP);
    let mk = |name: String, params: Vec<&str>, sig: Type, body: Expr| Func {
        name,
        sig: Some(sig),
        clauses: vec![Clause {
            pats: params.iter().map(|p| Pat::Var((*p).into(), SP)).collect(),
            body: Body::Plain(body),
            wher: Vec::new(),
            span: SP,
        }],
        span: SP,
        constraints: Vec::new(),
    };
    let arrow = |from: Type, to: Type| Type::Arrow {
        mult: Mult::Many,
        from: Box::new(from),
        to: Box::new(to),
    };
    let mut out = Vec::new();

    // tuples: `f p = case p of (c0, …) -> "(" ++ show c0 ++ ", " ++ … ++ ")"`.
    for comps in &needs.tuples {
        let vars: Vec<String> = (0..comps.len()).map(|i| format!("c{i}")).collect();
        let mut body = Expr::Str(")".into(), SP);
        for i in (0..comps.len()).rev() {
            // components use `show` (not showArg): no extra parens inside a tuple.
            let comp = sapp(var(&show_impl_name("show", &comps[i])), var(&vars[i]));
            body = strcat(comp, body);
            if i > 0 {
                body = strcat(Expr::Str(", ".into(), SP), body);
            }
        }
        body = strcat(Expr::Str("(".into(), SP), body);
        let tuple_pat = Pat::Tuple(vars.iter().map(|v| Pat::Var(v.clone(), SP)).collect(), SP);
        let case = Expr::Case(Box::new(var("p")), vec![(tuple_pat, body)], SP);
        let from = Type::Tuple(comps.clone());
        let sig = arrow(from.clone(), Type::Con("String".into()));
        let k = ty_mangle(&from);
        // a tuple is always parenthesised → show == showArg (same body).
        out.push(mk(
            format!("show${k}"),
            vec!["p"],
            sig.clone(),
            case.clone(),
        ));
        out.push(mk(format!("showArg${k}"), vec!["p"], sig, case));
    }

    // tuples, `Eq`: `eq$(…) x y = case x of (a0, …) -> case y of (b0, …) -> eq$T0 a0 b0 && …`;
    // `Ord`: `le$(…)`, lexicographic over the components, and the strict `lt$(…) x y` (not
    // `y <= x`) and `gt$(…) x y` (not `x <= y`) that `<`/`>` dispatch to.
    for (class, comps) in &needs.tuple_eqord {
        let from = Type::Tuple(comps.clone());
        let k = ty_mangle(&from);
        let avs: Vec<String> = (0..comps.len()).map(|i| format!("a{i}")).collect();
        let bvs: Vec<String> = (0..comps.len()).map(|i| format!("b{i}")).collect();
        let tpat =
            |vs: &[String]| Pat::Tuple(vs.iter().map(|v| Pat::Var(v.clone(), SP)).collect(), SP);
        let both = |body: Expr| {
            let inner = Expr::Case(Box::new(var("y")), vec![(tpat(&bvs), body)], SP);
            Expr::Case(Box::new(var("x")), vec![(tpat(&avs), inner)], SP)
        };
        let ife = |c: Expr, t: Expr, e: Expr| Expr::If(Box::new(c), Box::new(t), Box::new(e), SP);
        let f_ = || Expr::Con("False".into(), SP);
        let t_ = || Expr::Con("True".into(), SP);
        let sig = arrow(from.clone(), arrow(from.clone(), Type::Con("Bool".into())));
        let n = comps.len();
        if class == "Eq" {
            let mut conj = t_();
            for i in (0..n).rev() {
                let call = sapp2(&show_impl_name("eq", &comps[i]), var(&avs[i]), var(&bvs[i]));
                conj = if i == n - 1 {
                    call
                } else {
                    ife(call, conj, f_())
                };
            }
            out.push(mk(format!("eq${k}"), vec!["x", "y"], sig, both(conj)));
        } else {
            let mut lexi = t_();
            for i in (0..n).rev() {
                let le = |p: &str, q: &str| sapp2(&show_impl_name("le", &comps[i]), var(p), var(q));
                lexi = if i == n - 1 {
                    le(&avs[i], &bvs[i])
                } else {
                    ife(
                        le(&avs[i], &bvs[i]),
                        ife(le(&bvs[i], &avs[i]), lexi, t_()),
                        f_(),
                    )
                };
            }
            let le_k = format!("le${k}");
            out.push(mk(le_k.clone(), vec!["x", "y"], sig.clone(), both(lexi)));
            let not_le = |p: &str, q: &str| ife(sapp2(&le_k, var(p), var(q)), f_(), t_());
            out.push(mk(
                format!("lt${k}"),
                vec!["x", "y"],
                sig.clone(),
                not_le("y", "x"),
            ));
            out.push(mk(format!("gt${k}"), vec!["x", "y"], sig, not_le("x", "y")));
        }
    }

    // multi-param data, re-derived monomorphically from the data decl with each
    // field's method call resolved at its concrete type.
    for (class, name, args) in &needs.datas {
        let Some(d) = decls.get(name.as_str()) else {
            continue;
        };
        let sub = data_subst(d, args);
        let key = data_show_key(name, args);
        let from = applied_ty(name, args);
        // field vars + concrete field types for a constructor, prefixed a/b.
        let con_fields = |con: &ConDecl, prefix: &str| -> (Vec<String>, Vec<Type>) {
            let vs = (0..con.fields.len())
                .map(|i| format!("{prefix}{i}"))
                .collect();
            let ts = con.fields.iter().map(|f| subst_type(&f.ty, &sub)).collect();
            (vs, ts)
        };
        let con_pat = |con: &ConDecl, vs: &[String]| {
            Pat::Con(
                con.name.clone(),
                vs.iter().map(|v| Pat::Var(v.clone(), SP)).collect(),
                SP,
            )
        };
        let wild_pat = |con: &ConDecl| {
            Pat::Con(
                con.name.clone(),
                con.fields.iter().map(|_| Pat::Wild(SP)).collect(),
                SP,
            )
        };

        match class.as_str() {
            "Show" => {
                let arm = |wrap: bool| -> Vec<(Pat, Expr)> {
                    d.cons
                        .iter()
                        .map(|con| {
                            let (vs, ts) = con_fields(con, "a");
                            let mut body = Expr::Str(con.name.clone(), SP);
                            for (v, ft) in vs.iter().zip(&ts) {
                                let call = sapp(var(&show_impl_name("showArg", ft)), var(v));
                                body = strcat(strcat(body, Expr::Str(" ".into(), SP)), call);
                            }
                            if wrap && !con.fields.is_empty() {
                                body = strcat(
                                    strcat(Expr::Str("(".into(), SP), body),
                                    Expr::Str(")".into(), SP),
                                );
                            }
                            (con_pat(con, &vs), body)
                        })
                        .collect()
                };
                let sig = arrow(from.clone(), Type::Con("String".into()));
                let mk_case = |wrap: bool| Expr::Case(Box::new(var("x")), arm(wrap), SP);
                out.push(mk(
                    format!("show${key}"),
                    vec!["x"],
                    sig.clone(),
                    mk_case(false),
                ));
                out.push(mk(format!("showArg${key}"), vec!["x"], sig, mk_case(true)));
            }
            // `eq x y = case x of Con a.. -> case y of Con b.. -> eq a0 b0 && …
            //                                          [_ -> False]`.
            "Eq" => {
                let multi = d.cons.len() > 1;
                let arms: Vec<(Pat, Expr)> = d
                    .cons
                    .iter()
                    .map(|con| {
                        let (avs, ts) = con_fields(con, "a");
                        let (bvs, _) = con_fields(con, "b");
                        let mut conj = Expr::Con("True".into(), SP);
                        for k in (0..con.fields.len()).rev() {
                            let call =
                                sapp2(&show_impl_name("eq", &ts[k]), var(&avs[k]), var(&bvs[k]));
                            conj = if k == con.fields.len() - 1 {
                                call
                            } else {
                                Expr::If(
                                    Box::new(call),
                                    Box::new(conj),
                                    Box::new(Expr::Con("False".into(), SP)),
                                    SP,
                                )
                            };
                        }
                        let mut inner = vec![(con_pat(con, &bvs), conj)];
                        if multi {
                            inner.push((Pat::Wild(SP), Expr::Con("False".into(), SP)));
                        }
                        (
                            con_pat(con, &avs),
                            Expr::Case(Box::new(var("y")), inner, SP),
                        )
                    })
                    .collect();
                let sig = arrow(from.clone(), arrow(from, Type::Con("Bool".into())));
                let body = Expr::Case(Box::new(var("x")), arms, SP);
                out.push(mk(format!("eq${key}"), vec!["x", "y"], sig, body));
            }
            // `le x y` — lexicographic ≤ (constructors by declaration order).
            "Ord" => {
                let arms: Vec<(Pat, Expr)> = d
                    .cons
                    .iter()
                    .enumerate()
                    .map(|(i, con)| {
                        let (avs, ts) = con_fields(con, "a");
                        let (bvs, _) = con_fields(con, "b");
                        let mut inner: Vec<(Pat, Expr)> = d
                            .cons
                            .iter()
                            .take(i)
                            .map(|cj| (wild_pat(cj), Expr::Con("False".into(), SP)))
                            .collect();
                        let mut lexi = Expr::Con("True".into(), SP);
                        for k in (0..con.fields.len()).rev() {
                            let le_ab =
                                sapp2(&show_impl_name("le", &ts[k]), var(&avs[k]), var(&bvs[k]));
                            lexi = if k == con.fields.len() - 1 {
                                le_ab
                            } else {
                                let le_ba = sapp2(
                                    &show_impl_name("le", &ts[k]),
                                    var(&bvs[k]),
                                    var(&avs[k]),
                                );
                                let inner_if = Expr::If(
                                    Box::new(le_ba),
                                    Box::new(lexi),
                                    Box::new(Expr::Con("True".into(), SP)),
                                    SP,
                                );
                                Expr::If(
                                    Box::new(le_ab),
                                    Box::new(inner_if),
                                    Box::new(Expr::Con("False".into(), SP)),
                                    SP,
                                )
                            };
                        }
                        inner.push((con_pat(con, &bvs), lexi));
                        inner.push((Pat::Wild(SP), Expr::Con("True".into(), SP)));
                        (
                            con_pat(con, &avs),
                            Expr::Case(Box::new(var("y")), inner, SP),
                        )
                    })
                    .collect();
                let sig = arrow(from.clone(), arrow(from, Type::Con("Bool".into())));
                let body = Expr::Case(Box::new(var("x")), arms, SP);
                out.push(mk(format!("le${key}"), vec!["x", "y"], sig, body));
            }
            _ => {}
        }
    }
    out
}

/// The specialization key a constrained call inside the spec keyed `t` takes: the same key, or,
/// in a function with several constraints, the type of the constraint the call is at (`ci`).
/// A parametric type's own key gets its type vector (`key_types`) where it is first needed.
fn callee_key(key_types: &HashMap<String, Vec<Type>>, t: &str, ci: Option<usize>) -> String {
    let Some(i) = ci else {
        return t.to_string();
    };
    key_types
        .get(t)
        .and_then(|v| v.get(i))
        .map_or_else(|| t.to_string(), ty_mangle)
}

/// The `idx`-th parameter type of an arrow chain (`a -> b -> c` @ 1 → b).
fn nth_param(ty: &Ty, idx: usize) -> Option<Ty> {
    let mut cur = ty;
    for _ in 0..idx {
        match cur {
            Ty::Fun(_, b) => cur = b,
            _ => return None,
        }
    }
    match cur {
        Ty::Fun(a, _) => Some((**a).clone()),
        _ => None,
    }
}

/// The fixed-width integers (§4) collapse to `Int` in this type system,
/// simplified (arithmetic is all `Int`); e.g. `U8`, `U32` → `Int`.
fn normalize_num(n: &str) -> String {
    match n {
        "U8" | "U16" | "U32" | "U64" | "I8" | "I16" | "I32" | "I64" | "Word" | "Byte" => {
            "Int".to_string()
        }
        _ => n.to_string(),
    }
}

/// Converts an AST `Type` into `Ty`, mapping variables by name via `vars`
/// (shared, so the same name — e.g. the `a` of `data List a` — gives the same
/// `Ty::Var` in the result and in the fields). Fresh vars take ids starting from `next`.
fn ast_ty(t: &Type, vars: &mut HashMap<String, u32>, next: &mut u32) -> Ty {
    match t {
        Type::Con(n) => Ty::Con(normalize_num(n), Vec::new()),
        Type::Var(n) => {
            let id = *vars.entry(n.clone()).or_insert_with(|| {
                let v = *next;
                *next += 1;
                v
            });
            Ty::Var(id)
        }
        Type::App(_, _) => {
            let (head, args) = flatten_app(t);
            Ty::Con(
                normalize_num(&head),
                args.iter().map(|a| ast_ty(a, vars, next)).collect(),
            )
        }
        Type::Arrow { from, to, .. } => Ty::Fun(
            Box::new(ast_ty(from, vars, next)),
            Box::new(ast_ty(to, vars, next)),
        ),
        Type::Tuple(ts) => Ty::Tuple(ts.iter().map(|a| ast_ty(a, vars, next)).collect()),
        Type::Unit => Ty::Con("()".to_string(), Vec::new()),
    }
}

fn ty_of_ast(t: &Type) -> Ty {
    // local namespace; the variables are quantified by `scheme_of_sig`
    let mut vars = HashMap::default();
    let mut next = 1_000_000; // banda separada
    ast_ty(t, &mut vars, &mut next)
}

/// Collects the ids of the type variables occurring in `ty` (to generalize).
fn free_ty_vars(ty: &Ty, out: &mut Vec<u32>) {
    match ty {
        Ty::Var(v) => {
            if !out.contains(v) {
                out.push(*v);
            }
        }
        Ty::Con(_, args) => args.iter().for_each(|a| free_ty_vars(a, out)),
        Ty::Fun(a, b) => {
            free_ty_vars(a, out);
            free_ty_vars(b, out);
        }
        Ty::Tuple(ts) => ts.iter().for_each(|t| free_ty_vars(t, out)),
    }
}

fn flatten_app(t: &Type) -> (String, Vec<Type>) {
    match t {
        Type::App(f, a) => {
            let (head, mut args) = flatten_app(f);
            args.push((**a).clone());
            (head, args)
        }
        Type::Con(n) => (n.clone(), Vec::new()),
        _ => ("?".to_string(), Vec::new()),
    }
}

/// For a cvar-built method use (`show kids : List (Rose a)`) under a specialization
/// whose cvars (`cnames`) take concrete `types`: the impl to call and the spec that
/// must exist — `(base, key, args)` where the full impl is `method_impl_name(base,
/// key)` and `args` is what `key_types[key]` should hold. `None` if the substituted
/// type isn't an applied constructor (e.g. still generic, or a bare/tuple type).
fn con_method_target(
    method: &str,
    tast: &Type,
    cnames: &[String],
    types: &[Type],
) -> Option<(String, String, Vec<Type>)> {
    let subst: HashMap<String, Type> = cnames.iter().cloned().zip(types.iter().cloned()).collect();
    let ct = subst_type(tast, &subst);
    let (cn, cargs) = flatten_app_ty(&ct);
    let cn = cn?;
    if cargs.is_empty() {
        return None;
    }
    let key = cargs.iter().map(ty_mangle).collect::<Vec<_>>().join("$");
    Some((crate::ast::method_impl_name(method, cn), key, cargs))
}

/// The constraint-var names of a constrained function, in order (empty if none).
fn cvar_names(meta: &ConstraintMeta, f: &str) -> Vec<String> {
    meta.get(f)
        .map(|v| v.iter().map(|(n, _)| n.clone()).collect())
        .unwrap_or_default()
}

/// Whether an AST type mentions any type variable.
fn type_has_any_var(t: &Type) -> bool {
    match t {
        Type::Var(_) => true,
        Type::App(f, a) => type_has_any_var(f) || type_has_any_var(a),
        Type::Arrow { from, to, .. } => type_has_any_var(from) || type_has_any_var(to),
        Type::Tuple(ts) => ts.iter().any(type_has_any_var),
        Type::Con(_) | Type::Unit => false,
    }
}

/// The id of an inference variable, if `t` is one (else `None`).
fn var_id(t: &Ty) -> Option<u32> {
    match t {
        Ty::Var(v) => Some(*v),
        _ => None,
    }
}

/// Walks an AST signature alongside its instantiated inference type, recording the
/// inference var each named type var maps to (first occurrence wins). Positions
/// line up because `declared` came from instantiating this same signature.
fn bind_sig_vars(ast: &Type, ty: &Ty, out: &mut HashMap<String, Ty>) {
    match ast {
        Type::Var(n) => {
            out.entry(n.clone()).or_insert_with(|| ty.clone());
        }
        Type::App(..) => {
            let (_, args) = flatten_app(ast);
            if let Ty::Con(_, targs) = ty {
                for (a, t) in args.iter().zip(targs) {
                    bind_sig_vars(a, t, out);
                }
            }
        }
        Type::Arrow { from, to, .. } => {
            if let Ty::Fun(f, t) = ty {
                bind_sig_vars(from, f, out);
                bind_sig_vars(to, t, out);
            }
        }
        Type::Tuple(ts) => {
            if let Ty::Tuple(tts) = ty {
                for (a, t) in ts.iter().zip(tts) {
                    bind_sig_vars(a, t, out);
                }
            }
        }
        Type::Con(_) | Type::Unit => {}
    }
}

impl<'a> Infer<'a> {
    fn fresh(&mut self) -> Ty {
        let v = self.counter;
        self.counter += 1;
        Ty::Var(v)
    }

    fn base_env(&mut self) -> Env {
        let io_unit = Ty::Con("IO".into(), vec![Ty::Con("()".into(), vec![])]);
        let int = || Ty::Con("Int".into(), vec![]);
        let string = || Ty::Con("String".into(), vec![]);
        let bool = || Ty::Con("Bool".into(), vec![]);
        let bin = |t: Ty| {
            Ty::Fun(
                Box::new(t.clone()),
                Box::new(Ty::Fun(Box::new(t.clone()), Box::new(t))),
            )
        };
        let mut env = Env::new();
        // putStrLn / putStr :: String -> IO ()
        env.insert(
            "putStrLn".into(),
            mono(Ty::Fun(Box::new(string()), Box::new(io_unit.clone()))),
        );
        env.insert(
            "putStr".into(),
            mono(Ty::Fun(Box::new(string()), Box::new(io_unit.clone()))),
        );
        // ePutStrLn / ePutStr :: String -> IO () — the stderr counterparts (§CLI).
        env.insert(
            "ePutStrLn".into(),
            mono(Ty::Fun(Box::new(string()), Box::new(io_unit.clone()))),
        );
        env.insert(
            "ePutStr".into(),
            mono(Ty::Fun(Box::new(string()), Box::new(io_unit))),
        );
        // Show primitives (the `class Show` base instances live in the prelude):
        // showInt :: Int -> String, showFloat :: Float -> String.
        env.insert(
            "showInt".into(),
            mono(Ty::Fun(Box::new(int()), Box::new(string()))),
        );
        env.insert(
            "showFloat".into(),
            mono(Ty::Fun(
                Box::new(Ty::Con("Float".into(), vec![])),
                Box::new(string()),
            )),
        );
        // Integer (§ Listing 1.4): fromInt :: Int -> Integer, showInteger :: Integer -> String.
        let integer = || Ty::Con("Integer".into(), vec![]);
        env.insert(
            "fromInt".into(),
            mono(Ty::Fun(Box::new(int()), Box::new(integer()))),
        );
        // bignumFromStr :: String -> Integer — the desugaring of a literal > i64.
        env.insert(
            "bignumFromStr".into(),
            mono(Ty::Fun(Box::new(string()), Box::new(integer()))),
        );
        env.insert(
            "showInteger".into(),
            mono(Ty::Fun(Box::new(integer()), Box::new(string()))),
        );
        // Integer truncated division / remainder :: Integer -> Integer -> Integer.
        let int_binop = || {
            mono(Ty::Fun(
                Box::new(integer()),
                Box::new(Ty::Fun(Box::new(integer()), Box::new(integer()))),
            ))
        };
        env.insert("divInteger".into(), int_binop());
        env.insert("modInteger".into(), int_binop());
        // strAppend :: String -> String -> String (native string concatenation)
        env.insert(
            "strAppend".into(),
            mono(Ty::Fun(
                Box::new(string()),
                Box::new(Ty::Fun(Box::new(string()), Box::new(string()))),
            )),
        );
        // strJoin :: String -> List String -> String (the pieces with the separator between
        // them, in one allocation: linear where a chain of `++` is quadratic)
        env.insert(
            "strJoin".into(),
            mono(Ty::Fun(
                Box::new(string()),
                Box::new(Ty::Fun(
                    Box::new(Ty::Con("List".into(), vec![string()])),
                    Box::new(string()),
                )),
            )),
        );
        // char-level string primitives (§text). Indices/chars are byte offsets and
        // byte codepoints (Int); ASCII-oriented. `charAt` returns -1 out of bounds.
        //   strLen :: String -> Int
        //   charAt :: Int -> String -> Int
        //   substr :: Int -> Int -> String -> String   (start, len)
        env.insert(
            "strLen".into(),
            mono(Ty::Fun(Box::new(string()), Box::new(int()))),
        );
        env.insert(
            "charAt".into(),
            mono(Ty::Fun(
                Box::new(int()),
                Box::new(Ty::Fun(Box::new(string()), Box::new(int()))),
            )),
        );
        // pokeU32 and the rest of the Buffer peek/poke family are registered near `newBuffer`
        // (they need `Buffer a`, so they live with the other Buffer builtins below).
        // strCmp :: String -> String -> Int (byte-lexicographic compare, -1/0/1);
        // backs the Eq/Ord instances for String.
        env.insert(
            "strCmp".into(),
            mono(Ty::Fun(
                Box::new(string()),
                Box::new(Ty::Fun(Box::new(string()), Box::new(int()))),
            )),
        );
        // OS capability layer (§pass): effectful primitives for CLI work. String
        // results are fresh reclaimable heap Strings; String args are read (borrowed).
        let s_to_s = || mono(Ty::Fun(Box::new(string()), Box::new(string())));
        let s_to_i = || mono(Ty::Fun(Box::new(string()), Box::new(int())));
        let ss_to_i = || {
            mono(Ty::Fun(
                Box::new(string()),
                Box::new(Ty::Fun(Box::new(string()), Box::new(int()))),
            ))
        };
        let ss_to_s = || {
            mono(Ty::Fun(
                Box::new(string()),
                Box::new(Ty::Fun(Box::new(string()), Box::new(string()))),
            ))
        };
        env.insert("getEnv".into(), s_to_s()); // env var value, "" if unset
        env.insert("runCapture".into(), s_to_s()); // shell cmd → stdout
        env.insert("runStatus".into(), s_to_i()); // shell cmd → exit status
        env.insert("execCapture".into(), ss_to_s()); // argv(\n-joined) + stdin → stdout
        env.insert("execStatus".into(), ss_to_i()); // argv(\n-joined) + stdin → status
        env.insert("readFile".into(), s_to_s()); // path → contents
        env.insert("readDirTyped".into(), s_to_s()); // path → `<code><name>` lines (native typed listing)
        env.insert(
            "readDirListing".into(),
            mono(Ty::Fun(
                Box::new(string()),
                Box::new(Ty::Fun(
                    Box::new(int()),
                    Box::new(Ty::Fun(Box::new(string()), Box::new(string()))),
                )),
            )),
        ); // cwd, hidden, filter → "<raw>\n\n<codes>" (native dirs-first listing, O(n))
        env.insert("writeFile".into(), ss_to_i()); // path, content → 0/-1
        env.insert("fileExists".into(), s_to_i()); // path → 1/0
        env.insert("makeDir".into(), s_to_i()); // mkdir -p → 0/-1
        env.insert("removeFile".into(), s_to_i()); // unlink → 0/-1
        env.insert("renameFile".into(), ss_to_i()); // from, to → 0/-1
        env.insert("readDir".into(), s_to_s()); // dir → newline-joined entries
        env.insert(
            "readLine".into(),
            mono(Ty::Fun(Box::new(int()), Box::new(string()))), // dummy Int → a stdin line
        );
        env.insert(
            "readSecret".into(),
            mono(Ty::Fun(Box::new(int()), Box::new(string()))), // dummy Int → an echo-off line
        );
        env.insert(
            "readKey".into(),
            mono(Ty::Fun(Box::new(int()), Box::new(string()))), // dummy Int → one raw keypress ("" at EOF)
        );
        env.insert(
            "readKeyTimeout".into(),
            mono(Ty::Fun(Box::new(int()), Box::new(string()))), // timeout ms → one keypress ("" on timeout/EOF)
        );
        env.insert(
            "resized".into(),
            mono(Ty::Fun(Box::new(int()), Box::new(int()))), // dummy Int → 1 if a SIGWINCH arrived since last call, else 0
        );
        env.insert(
            "stdinClosed".into(),
            mono(Ty::Fun(Box::new(int()), Box::new(int()))), // dummy Int → 1 once a key read found stdin ended
        );
        env.insert(
            "chr".into(),
            mono(Ty::Fun(Box::new(int()), Box::new(string()))), // byte → 1-char String (inverse of charAt)
        );
        env.insert(
            "randHex".into(),
            mono(Ty::Fun(Box::new(int()), Box::new(string()))), // n bytes → 2n hex chars
        );
        // contractFailed :: forall a. String -> a — a contract checked at run time failed
        // (`contracts.rs`): aborts with the message, like a failed bounds check
        env.insert(
            "contractFailed".into(),
            Scheme {
                vars: vec![0],
                ty: Ty::Fun(Box::new(string()), Box::new(Ty::Var(0))),
            },
        );
        env.insert(
            "exitWith".into(),
            // `forall a. Int -> a` — it never returns, so it fits any position (e.g. a
            // `do` block of type `IO ()`). The stored bound var is instantiated per use.
            Scheme {
                vars: vec![0],
                ty: Ty::Fun(Box::new(int()), Box::new(Ty::Var(0))),
            },
        );
        env.insert(
            "getArgs".into(),
            mono(Ty::Fun(Box::new(int()), Box::new(string()))), // argv[1..] joined by '\n'
        );
        env.insert(
            "getArg".into(),
            mono(Ty::Fun(Box::new(int()), Box::new(string()))), // i-th arg, fresh copy, "" if OOB
        );
        env.insert(
            "substr".into(),
            mono(Ty::Fun(
                Box::new(int()),
                Box::new(Ty::Fun(
                    Box::new(int()),
                    Box::new(Ty::Fun(Box::new(string()), Box::new(string()))),
                )),
            )),
        );
        env.insert("True".into(), mono(bool()));
        env.insert("False".into(), mono(bool()));
        env.insert("otherwise".into(), mono(bool()));
        // `()`, the unit value (what an effect with nothing to return gives)
        env.insert("()".into(), mono(Ty::Con("()".to_string(), Vec::new())));
        // `+ - *` (Num) and `div`/`mod` (Integral) are built-in overloaded operators
        // (`a -> a -> a`), resolved per use over Int/Integer — see `discharge_obligations`.
        for op in ["+", "-", "*", "/", "div", "mod"] {
            env.insert(
                op.into(),
                Scheme {
                    vars: vec![0],
                    ty: bin(Ty::Var(0)),
                },
            );
        }
        // bitwise (`Data.Bits`): `.&. .|. xor shiftL shiftR` :: Int -> Int -> Int
        for op in [".&.", ".|.", "xor", "shiftL", "shiftR"] {
            env.insert(op.into(), mono(bin(int())));
        }
        // float arithmetic (§4): `+. -. *. /.` :: Float -> Float -> Float
        let float = || Ty::Con("Float".into(), vec![]);
        for op in ["+.", "-.", "*.", "/."] {
            env.insert(op.into(), mono(bin(float())));
        }
        // float comparisons (§4): `<. >. ==.` :: Float -> Float -> Bool
        let bin_pred = |t: Ty| {
            Ty::Fun(
                Box::new(t.clone()),
                Box::new(Ty::Fun(Box::new(t), Box::new(bool()))),
            )
        };
        for op in ["<.", ">.", "==."] {
            env.insert(op.into(), mono(bin_pred(float())));
        }
        // conversions (§4): toFloat :: Int -> Float, truncate :: Float -> Int
        env.insert(
            "toFloat".into(),
            mono(Ty::Fun(Box::new(int()), Box::new(float()))),
        );
        env.insert(
            "truncate".into(),
            mono(Ty::Fun(Box::new(float()), Box::new(int()))),
        );
        // unary Float math (§4): sqrt / floor / abs :: Float -> Float
        for f in ["sqrt", "floor", "abs"] {
            env.insert(
                f.into(),
                mono(Ty::Fun(Box::new(float()), Box::new(float()))),
            );
        }
        // ++ :: forall a. a -> a -> a  (polymorphic concatenation; without typeclasses
        // yet, the Semigroup-ish type only forces both sides to match —
        // lists and strings both pass, `"x" ++ [1]` does not).
        env.insert(
            "++".into(),
            Scheme {
                vars: vec![0],
                ty: bin(Ty::Var(0)),
            },
        );
        // `== < >` are `Ord a => a -> a -> Bool` (built-in Ord, resolved per use;
        // Float uses rewrite to `==. <. >.`). Unconstrained uses default to Int.
        for op in ["==", "<", ">"] {
            env.insert(
                op.into(),
                Scheme {
                    vars: vec![0],
                    ty: Ty::Fun(
                        Box::new(Ty::Var(0)),
                        Box::new(Ty::Fun(Box::new(Ty::Var(0)), Box::new(bool()))),
                    ),
                },
            );
        }
        // arenas (§3). The arena arg is borrowed (not %1): allocateCell and
        // promote read the arena to bump-allocate, many times.
        let arena = || Ty::Con("Arena".into(), vec![]);
        let cell = || Ty::Con("Cell".into(), vec![]);
        // allocateCell :: Arena -> Cell
        env.insert(
            "allocateCell".into(),
            mono(Ty::Fun(Box::new(arena()), Box::new(cell()))),
        );
        // promote :: Arena -> Cell -> Cell
        env.insert(
            "promote".into(),
            mono(Ty::Fun(
                Box::new(arena()),
                Box::new(Ty::Fun(Box::new(cell()), Box::new(cell()))),
            )),
        );
        // withSubArena :: forall a. Arena -> (Arena -> a) -> a
        env.insert(
            "withSubArena".into(),
            Scheme {
                vars: vec![0],
                ty: Ty::Fun(
                    Box::new(arena()),
                    Box::new(Ty::Fun(
                        Box::new(Ty::Fun(Box::new(arena()), Box::new(Ty::Var(0)))),
                        Box::new(Ty::Var(0)),
                    )),
                ),
            },
        );
        // channels / session types (§6). HM does not express session progress — protocol
        // fidelity is checked in the `check_sessions` pass; here the
        // types are permissive (the endpoint is `Ep S`, the session advances `a`→`c`).
        let ep = |v: u32| Ty::Con("Ep".into(), vec![Ty::Var(v)]);
        // send :: forall a b c. Ep a -> b -> Ep c
        env.insert(
            "send".into(),
            Scheme {
                vars: vec![0, 1, 2],
                ty: Ty::Fun(
                    Box::new(ep(0)),
                    Box::new(Ty::Fun(Box::new(Ty::Var(1)), Box::new(ep(2)))),
                ),
            },
        );
        // recv :: forall a b c. Ep a -> (b, Ep c)
        env.insert(
            "recv".into(),
            Scheme {
                vars: vec![0, 1, 2],
                ty: Ty::Fun(
                    Box::new(ep(0)),
                    Box::new(Ty::Tuple(vec![Ty::Var(1), ep(2)])),
                ),
            },
        );
        // close :: forall a. Ep a -> IO ()  (closing is an effect → fits with `do`)
        env.insert(
            "close".into(),
            Scheme {
                vars: vec![0],
                ty: Ty::Fun(
                    Box::new(ep(0)),
                    Box::new(Ty::Con("IO".into(), vec![Ty::Con("()".into(), vec![])])),
                ),
            },
        );
        // Async sockets (docs/async-sockets.md): `Sock`/`Listener` are LINEAR fd resources
        // (must-use, no Drop — like `Ep`; the checker's MUST_USE_PRIMS + consumers enforce
        // close-exactly-once). recv/send BORROW the socket (repeatable), close CONSUMES it.
        // HM types are monomorphic here; linearity/borrow is `check.rs`'s job.
        let sock = || Ty::Con("Sock".into(), vec![]);
        let listener = || Ty::Con("Listener".into(), vec![]);
        let io_u = || Ty::Con("IO".into(), vec![Ty::Con("()".into(), vec![])]);
        let mono = |t: Ty| Scheme {
            vars: vec![],
            ty: t,
        };
        // netConnect :: String -> Int -> Sock
        env.insert(
            "netConnect".into(),
            mono(Ty::Fun(
                Box::new(string()),
                Box::new(Ty::Fun(Box::new(int()), Box::new(sock()))),
            )),
        );
        // netListen :: Int -> Listener
        env.insert(
            "netListen".into(),
            mono(Ty::Fun(Box::new(int()), Box::new(listener()))),
        );
        // netAccept :: Listener -> Sock
        env.insert(
            "netAccept".into(),
            mono(Ty::Fun(Box::new(listener()), Box::new(sock()))),
        );
        // netRecv :: Sock -> String
        env.insert(
            "netRecv".into(),
            mono(Ty::Fun(Box::new(sock()), Box::new(string()))),
        );
        // netSend :: Sock -> String -> Int
        env.insert(
            "netSend".into(),
            mono(Ty::Fun(
                Box::new(sock()),
                Box::new(Ty::Fun(Box::new(string()), Box::new(int()))),
            )),
        );
        // netClose :: Sock -> IO ()
        env.insert(
            "netClose".into(),
            mono(Ty::Fun(Box::new(sock()), Box::new(io_u()))),
        );
        // netCloseL :: Listener -> IO ()
        env.insert(
            "netCloseL".into(),
            mono(Ty::Fun(Box::new(listener()), Box::new(io_u()))),
        );
        // netSendBuf :: forall a. Sock -> Buffer a -> Int -> Int -> Int  (bytes from an offset)
        env.insert(
            "netSendBuf".into(),
            Scheme {
                vars: vec![0],
                ty: Ty::Fun(
                    Box::new(sock()),
                    Box::new(Ty::Fun(
                        Box::new(Ty::Con("Buffer".into(), vec![Ty::Var(0)])),
                        Box::new(Ty::Fun(
                            Box::new(int()),
                            Box::new(Ty::Fun(Box::new(int()), Box::new(int()))),
                        )),
                    )),
                ),
            },
        );
        // Unix sockets, messages carrying fds, poll and shared memory (docs/wire.md): a linear
        // `Fd` (a descriptor, -1 for none, or -errno) and a linear `Mapping` (memory mapped
        // from one). Every op borrows the resource but `fdClose`/`netSendFd`/`fdMap` (consume the
        // `Fd`) and `mapResize`/`mapUnmap` (consume the `Mapping`).
        let fd = || Ty::Con("Fd".into(), vec![]);
        let mapping = || Ty::Con("Mapping".into(), vec![]);
        let fun = |a: Ty, b: Ty| Ty::Fun(Box::new(a), Box::new(b));
        let list_int = || Ty::Con("List".into(), vec![int()]);
        let any_buf = || Ty::Con("Buffer".into(), vec![Ty::Var(0)]);
        for (name, ty) in [
            ("unixListen", fun(string(), listener())),
            ("unixConnect", fun(string(), sock())),
            ("sockFd", fun(sock(), int())),
            ("listenerFd", fun(listener(), int())),
            ("netPoll", fun(list_int(), fun(int(), list_int()))),
            (
                "netRecvBuf",
                fun(sock(), fun(int(), Ty::Con("Buffer".into(), vec![int()]))),
            ),
            ("netTakeFd", fun(sock(), fd())),
            ("netSendFd", fun(sock(), fun(fd(), int()))),
            ("fdNum", fun(fd(), int())),
            ("fdClose", fun(fd(), io_u())),
            ("fdMap", fun(fd(), fun(int(), mapping()))),
            ("mapLen", fun(mapping(), int())),
            ("mapAddr", fun(mapping(), int())),
            ("mapReadU8", fun(mapping(), fun(int(), int()))),
            ("mapReadU32", fun(mapping(), fun(int(), int()))),
            ("mapResize", fun(mapping(), fun(int(), mapping()))),
            ("mapUnmap", fun(mapping(), io_u())),
            ("fdMemfd", fun(int(), fd())),
            ("fdDup", fun(fd(), fd())),
            ("fdOpen", fun(string(), fd())),
            (
                "fdRead",
                fun(fd(), fun(int(), Ty::Con("Buffer".into(), vec![int()]))),
            ),
            ("fdMapAt", fun(fd(), fun(int(), fun(int(), mapping())))),
            ("mapWriteU32", fun(mapping(), fun(int(), fun(int(), int())))),
            (
                "mapFill32",
                fun(mapping(), fun(int(), fun(int(), fun(int(), int())))),
            ),
            (
                "mapCopy",
                fun(
                    mapping(),
                    fun(int(), fun(mapping(), fun(int(), fun(int(), int())))),
                ),
            ),
        ] {
            env.insert(name.into(), mono(ty));
        }
        // fdFromBuffer :: forall a. Buffer a -> Fd  (a sealed memfd holding the bytes)
        env.insert(
            "fdFromBuffer".into(),
            Scheme {
                vars: vec![0],
                ty: fun(any_buf(), fd()),
            },
        );
        // Files: a linear `File` (an fd, or the errno of a failed open) and byte Buffers.
        //   fileOpenRaw :: String -> File        fileErrno :: File -> Int (0 = open)
        //   fileSize :: File -> Int (-EISDIR…)   fileRead :: File -> Int -> Buffer U8
        //   fileClose :: File -> IO ()           bufLen :: forall a. Buffer a -> Int
        let file = || Ty::Con("File".into(), vec![]);
        // `U8` collapses to `Int` (normalize_num), so `Buffer U8` is `Buffer Int` here
        let u8buf = || Ty::Con("Buffer".into(), vec![int()]);
        env.insert(
            "fileOpenRaw".into(),
            mono(Ty::Fun(Box::new(string()), Box::new(file()))),
        );
        env.insert(
            "fileErrno".into(),
            mono(Ty::Fun(Box::new(file()), Box::new(int()))),
        );
        env.insert(
            "fileSize".into(),
            mono(Ty::Fun(Box::new(file()), Box::new(int()))),
        );
        env.insert(
            "fileRead".into(),
            mono(Ty::Fun(
                Box::new(file()),
                Box::new(Ty::Fun(Box::new(int()), Box::new(u8buf()))),
            )),
        );
        env.insert(
            "fileClose".into(),
            mono(Ty::Fun(Box::new(file()), Box::new(io_u()))),
        );
        env.insert(
            "bufLen".into(),
            Scheme {
                vars: vec![0],
                ty: Ty::Fun(
                    Box::new(Ty::Con("Buffer".into(), vec![Ty::Var(0)])),
                    Box::new(int()),
                ),
            },
        );
        // structured-concurrency nursery (§9). `bound` opens a nursery whose
        // body is confined (endpoints don't escape — `check_bound_escapes`);
        // `newChannel` creates a dual endpoint pair; `spawn` forks a child that
        // consumes an endpoint and returns the dual to the parent. Permissive types (HM does not
        // exprime a dualidade nem o confinamento).
        // bound :: forall a. a -> a
        env.insert(
            "bound".into(),
            Scheme {
                vars: vec![0],
                ty: Ty::Fun(Box::new(Ty::Var(0)), Box::new(Ty::Var(0))),
            },
        );
        // newChannel :: forall a b. (Ep a, Ep b)
        env.insert(
            "newChannel".into(),
            Scheme {
                vars: vec![0, 1],
                ty: Ty::Tuple(vec![ep(0), ep(1)]),
            },
        );
        // spawn :: forall a b. a -> b  (permissive HM — session fidelity is checked structurally in
        // check_sessions, and the socket-vs-session spawn shape is resolved at lowering, gen_spawn).
        // A session spawn passes a PARTIALLY-applied worker `(Ep a -> b)` and binds an `Ep c` back;
        // a socket spawn (Stage 4) passes a FULLY-applied `handler s :: IO ()` and binds unit — both
        // fit `a -> b`, which the old `(Ep a -> b) -> Ep c` could not express.
        env.insert(
            "spawn".into(),
            Scheme {
                vars: vec![0, 1],
                ty: Ty::Fun(Box::new(Ty::Var(0)), Box::new(Ty::Var(1))),
            },
        );
        // parMap :: forall a b c d. (Ep a -> b) -> List c -> List d
        // structured fork-join (§9): spawns one worker per input, sends inputs[i]
        // to worker i, recvs result[i], returns the results as a List — its own
        // self-contained nursery (no `bound` needed). HM is permissive like
        // `spawn`: the payloads are erased at the endpoint, so inputs/outputs are
        // not tied to the worker's protocol here (that is `check_sessions`'s job).
        let list = |v: u32| Ty::Con("List".into(), vec![Ty::Var(v)]);
        env.insert(
            "parMap".into(),
            Scheme {
                vars: vec![0, 1, 2, 3],
                ty: Ty::Fun(
                    Box::new(Ty::Fun(Box::new(ep(0)), Box::new(Ty::Var(1)))),
                    Box::new(Ty::Fun(Box::new(list(2)), Box::new(list(3)))),
                ),
            },
        );
        // connect :: forall a b c d. (Ep a -> b) -> (Ep c -> d) -> d
        // worker↔worker (§9): spawns a PRODUCER and a CONSUMER on the two ends of ONE channel — the
        // producer sends directly to the consumer (peer-to-peer, not via the parent) — runs both,
        // and returns the consumer's result. Its own self-contained nursery, deadlock-free by
        // construction (2-node chain). Permissive HM like `parMap`; fidelity is `check_sessions`'s job.
        env.insert(
            "connect".into(),
            Scheme {
                vars: vec![0, 1, 2, 3],
                ty: Ty::Fun(
                    Box::new(Ty::Fun(Box::new(ep(0)), Box::new(Ty::Var(1)))),
                    Box::new(Ty::Fun(
                        Box::new(Ty::Fun(Box::new(ep(2)), Box::new(Ty::Var(3)))),
                        Box::new(Ty::Var(3)),
                    )),
                ),
            },
        );
        // pipe3 :: forall a b c d e f g. (Ep a -> b) -> (Ep c -> Ep d -> e) -> (Ep f -> g) -> g
        // worker↔worker chain (§9): the N=3 generalization of `connect` — a PRODUCER (`s1`), a RELAY
        // (`s2`, TWO endpoints: recv-from-`s1`, send-to-`s3`), and a CONSUMER (`s3`). Data flows
        // worker→worker→worker; returns the consumer's result. Deadlock-free by construction (a
        // linear 3-node chain, rank = position). Permissive HM like `connect`; fidelity is
        // `check_sessions`'s job.
        env.insert(
            "pipe3".into(),
            Scheme {
                vars: vec![0, 1, 2, 3, 4, 5, 6],
                ty: Ty::Fun(
                    Box::new(Ty::Fun(Box::new(ep(0)), Box::new(Ty::Var(1)))),
                    Box::new(Ty::Fun(
                        Box::new(Ty::Fun(
                            Box::new(ep(2)),
                            Box::new(Ty::Fun(Box::new(ep(3)), Box::new(Ty::Var(4)))),
                        )),
                        Box::new(Ty::Fun(
                            Box::new(Ty::Fun(Box::new(ep(5)), Box::new(Ty::Var(6)))),
                            Box::new(Ty::Var(6)),
                        )),
                    )),
                ),
            },
        );
        // session choice (§6/§9): `select L c` chooses the label `L` (⊕) and
        // advances; `offer c` receives the choice (&) and consumes the endpoint. Permissive
        // types — fidelity/exhaustiveness is `check_sessions`'s job.
        // select :: forall a b c. b -> Ep a -> Ep c
        env.insert(
            "select".into(),
            Scheme {
                vars: vec![0, 1, 2],
                ty: Ty::Fun(
                    Box::new(Ty::Var(1)),
                    Box::new(Ty::Fun(Box::new(ep(0)), Box::new(ep(2)))),
                ),
            },
        );
        // offer :: forall a b. Ep a -> b  (receives the external choice; the result is
        // um valor-soma etiquetado — `L (Ep Cont)` — sobre o qual se faz `case`;
        // a generic return because the labels/continuations are the program's)
        env.insert(
            "offer".into(),
            Scheme {
                vars: vec![0, 1],
                ty: Ty::Fun(Box::new(ep(0)), Box::new(Ty::Var(1))),
            },
        );
        // cancel :: forall a. Ep a -> IO ()  (§7: descarta o endpoint, avisa o par)
        env.insert(
            "cancel".into(),
            Scheme {
                vars: vec![0],
                ty: Ty::Fun(
                    Box::new(ep(0)),
                    Box::new(Ty::Con("IO".into(), vec![Ty::Con("()".into(), vec![])])),
                ),
            },
        );
        // `mapM_` is no longer a builtin — it is a prelude function (pure Axion
        // over `case`), to compile natively like any HOF (native IO).
        // withArena :: forall a. (Arena -> a) -> a — creates the root arena, runs the
        // body and reclaims everything at the end (the entry point to run arena programs).
        env.insert(
            "withArena".into(),
            Scheme {
                vars: vec![0],
                ty: Ty::Fun(
                    Box::new(Ty::Fun(Box::new(arena()), Box::new(Ty::Var(0)))),
                    Box::new(Ty::Var(0)),
                ),
            },
        );
        // arena marks (Listing 3.6): intra-scope reclamation
        let mark = || Ty::Con("Mark".into(), vec![]);
        let unit = || Ty::Con("()".into(), vec![]);
        // arena_mark :: Arena -> Mark
        env.insert(
            "arena_mark".into(),
            mono(Ty::Fun(Box::new(arena()), Box::new(mark()))),
        );
        // arena_release :: Mark -> ()
        env.insert(
            "arena_release".into(),
            mono(Ty::Fun(Box::new(mark()), Box::new(unit()))),
        );
        // Buffer polymorphic in the element (`Buffer a`, e.g. `Buffer U8`). The
        // linearity (%1) is enforced by check.rs (`consumers` map + must-use);
        // here it's just the HM types. `a`=var 0, `b`=var 1 (result of withBuffer).
        let bufa = || Ty::Con("Buffer".into(), vec![Ty::Var(0)]);
        let int = || Ty::Con("Int".into(), vec![]);
        let flt = || Ty::Con("Float".into(), vec![]);
        let io_unit = || Ty::Con("IO".into(), vec![unit()]);
        // newBuffer :: forall a. Int -> Buffer a
        env.insert(
            "newBuffer".into(),
            Scheme {
                vars: vec![0],
                ty: Ty::Fun(Box::new(int()), Box::new(bufa())),
            },
        );
        // Buffer peek/poke family + the FFI data-pointer accessor, all `forall a`:
        //   peekU8/16/32/64 :: Buffer a -> Int -> Int       (read a LE unsigned word)
        //   pokeU8/16/32/64 :: Buffer a -> Int -> Int -> Int (write, return 0)
        //   peekF64 :: Buffer a -> Int -> Float / pokeF64 :: Buffer a -> Int -> Float -> Int
        //   bufPtr  :: Buffer a -> Int   (address of the data region, for passing to C)
        let peek = |r: Ty| Scheme {
            vars: vec![0],
            ty: Ty::Fun(
                Box::new(bufa()),
                Box::new(Ty::Fun(Box::new(int()), Box::new(r))),
            ),
        };
        let poke = |v: Ty| Scheme {
            vars: vec![0],
            ty: Ty::Fun(
                Box::new(bufa()),
                Box::new(Ty::Fun(
                    Box::new(int()),
                    Box::new(Ty::Fun(Box::new(v), Box::new(int()))),
                )),
            ),
        };
        for n in ["peekU8", "peekU16", "peekU32", "peekU64"] {
            env.insert(n.into(), peek(int()));
        }
        env.insert("peekF64".into(), peek(flt()));
        for n in ["pokeU8", "pokeU16", "pokeU32", "pokeU64"] {
            env.insert(n.into(), poke(int()));
        }
        env.insert("pokeF64".into(), poke(flt()));
        env.insert(
            "bufPtr".into(),
            Scheme {
                vars: vec![0],
                ty: Ty::Fun(Box::new(bufa()), Box::new(int())),
            },
        );
        // bufPtrN :: forall a. Buffer a -> Int -> Int  (bounds-checked data pointer: aborts if the
        // buffer holds fewer than the given min bytes, else the data address — §18 FFI hardening)
        env.insert(
            "bufPtrN".into(),
            Scheme {
                vars: vec![0],
                ty: Ty::Fun(
                    Box::new(bufa()),
                    Box::new(Ty::Fun(Box::new(int()), Box::new(int()))),
                ),
            },
        );
        // raw C memory (§18): peekAddr* :: Int -> Int -> Int (address, byte offset), pokeAddr* ::
        // Int -> Int -> Int -> Int (address, offset, value; 0)
        let i3 = || {
            Ty::Fun(
                Box::new(int()),
                Box::new(Ty::Fun(Box::new(int()), Box::new(int()))),
            )
        };
        env.insert(
            "peekAddrU8".into(),
            Scheme {
                vars: vec![],
                ty: i3(),
            },
        );
        env.insert(
            "peekAddrU16".into(),
            Scheme {
                vars: vec![],
                ty: i3(),
            },
        );
        env.insert(
            "peekAddrU32".into(),
            Scheme {
                vars: vec![],
                ty: i3(),
            },
        );
        env.insert(
            "peekAddrI32".into(),
            Scheme {
                vars: vec![],
                ty: i3(),
            },
        );
        env.insert(
            "peekAddrU64".into(),
            Scheme {
                vars: vec![],
                ty: i3(),
            },
        );
        env.insert(
            "pokeAddrU8".into(),
            Scheme {
                vars: vec![],
                ty: Ty::Fun(Box::new(int()), Box::new(i3())),
            },
        );
        env.insert(
            "pokeAddrU16".into(),
            Scheme {
                vars: vec![],
                ty: Ty::Fun(Box::new(int()), Box::new(i3())),
            },
        );
        env.insert(
            "pokeAddrU32".into(),
            Scheme {
                vars: vec![],
                ty: Ty::Fun(Box::new(int()), Box::new(i3())),
            },
        );
        env.insert(
            "pokeAddrU64".into(),
            Scheme {
                vars: vec![],
                ty: Ty::Fun(Box::new(int()), Box::new(i3())),
            },
        );
        // withBuffer :: forall a b. Int -> (Buffer a -> b) -> b
        env.insert(
            "withBuffer".into(),
            Scheme {
                vars: vec![0, 1],
                ty: Ty::Fun(
                    Box::new(int()),
                    Box::new(Ty::Fun(
                        Box::new(Ty::Fun(Box::new(bufa()), Box::new(Ty::Var(1)))),
                        Box::new(Ty::Var(1)),
                    )),
                ),
            },
        );
        // bufIota/xorInPlace :: forall a. Buffer a -> … -> Buffer a (in-place)
        env.insert(
            "bufIota".into(),
            Scheme {
                vars: vec![0],
                ty: Ty::Fun(Box::new(bufa()), Box::new(bufa())),
            },
        );
        env.insert(
            "xorInPlace".into(),
            Scheme {
                vars: vec![0],
                ty: Ty::Fun(
                    Box::new(bufa()),
                    Box::new(Ty::Fun(Box::new(int()), Box::new(bufa()))),
                ),
            },
        );
        // sumBytes :: forall a. Buffer a -> Int; free :: forall a. Buffer a -> IO ()
        env.insert(
            "sumBytes".into(),
            Scheme {
                vars: vec![0],
                ty: Ty::Fun(Box::new(bufa()), Box::new(int())),
            },
        );
        env.insert(
            "free".into(),
            Scheme {
                vars: vec![0],
                ty: Ty::Fun(Box::new(bufa()), Box::new(io_unit())),
            },
        );
        // foldBytes :: forall a e. (a -> Int -> a) -> a -> Buffer e -> a
        // — folds over the bytes (borrows the buffer). The byte is `Int`.
        env.insert(
            "foldBytes".into(),
            Scheme {
                vars: vec![0, 1],
                ty: Ty::Fun(
                    Box::new(Ty::Fun(
                        Box::new(Ty::Var(0)),
                        Box::new(Ty::Fun(Box::new(int()), Box::new(Ty::Var(0)))),
                    )),
                    Box::new(Ty::Fun(
                        Box::new(Ty::Var(0)),
                        Box::new(Ty::Fun(Box::new(bufa()), Box::new(Ty::Var(0)))),
                    )),
                ),
            },
        );
        // linear dense Array (§A): all ops on raw i64 Array pointers.
        let arra_ty = || Ty::Con("Array".into(), vec![Ty::Var(0)]);
        // newArray :: Int -> a -> Array a  (element is `a`: Int or Float — flat scalars share the
        // uniform i64 ABI, Float as its f64 bit pattern. A HEAP element would alias on `getArray`;
        // that is the existing element-alias floor's concern, not a new hole — see the Array String
        // guard fixture.)
        env.insert(
            "newArray".into(),
            Scheme {
                vars: vec![0],
                ty: Ty::Fun(
                    Box::new(int()),
                    Box::new(Ty::Fun(Box::new(Ty::Var(0)), Box::new(arra_ty()))),
                ),
            },
        );
        // parFor :: Array a -> (Int -> a -> a) -> Array a — every element `i` replaced by
        // `k i x`, the indices split among threads (`docs/parallel.md`)
        env.insert(
            "parFor".into(),
            Scheme {
                vars: vec![0],
                ty: Ty::Fun(
                    Box::new(arra_ty()),
                    Box::new(Ty::Fun(
                        Box::new(Ty::Fun(
                            Box::new(int()),
                            Box::new(Ty::Fun(Box::new(Ty::Var(0)), Box::new(Ty::Var(0)))),
                        )),
                        Box::new(arra_ty()),
                    )),
                ),
            },
        );
        // getArray :: Array a -> Int -> a
        env.insert(
            "getArray".into(),
            Scheme {
                vars: vec![0],
                ty: Ty::Fun(
                    Box::new(arra_ty()),
                    Box::new(Ty::Fun(Box::new(int()), Box::new(Ty::Var(0)))),
                ),
            },
        );
        // setArray :: Array a -> Int -> a -> Array a
        env.insert(
            "setArray".into(),
            Scheme {
                vars: vec![0],
                ty: Ty::Fun(
                    Box::new(arra_ty()),
                    Box::new(Ty::Fun(
                        Box::new(int()),
                        Box::new(Ty::Fun(Box::new(Ty::Var(0)), Box::new(arra_ty()))),
                    )),
                ),
            },
        );
        // lenArray :: Array a -> Int
        env.insert(
            "lenArray".into(),
            Scheme {
                vars: vec![0],
                ty: Ty::Fun(Box::new(arra_ty()), Box::new(int())),
            },
        );
        // TritVec (§10): base-243 packed balanced-ternary array. Monomorphic (the
        // element is a ternary WEIGHT -1/0/+1 carried as Int); `newTritVec` takes
        // (len, initWeight).  A linear resource like Array (setTritVec is in-place).
        let tvec_ty = || Ty::Con("TritVec".into(), vec![]);
        // newTritVec :: Int -> Int -> TritVec
        env.insert(
            "newTritVec".into(),
            Scheme {
                vars: vec![],
                ty: Ty::Fun(
                    Box::new(int()),
                    Box::new(Ty::Fun(Box::new(int()), Box::new(tvec_ty()))),
                ),
            },
        );
        // getTritVec :: TritVec -> Int -> Int
        env.insert(
            "getTritVec".into(),
            Scheme {
                vars: vec![],
                ty: Ty::Fun(
                    Box::new(tvec_ty()),
                    Box::new(Ty::Fun(Box::new(int()), Box::new(int()))),
                ),
            },
        );
        // setTritVec :: TritVec -> Int -> Int -> TritVec
        env.insert(
            "setTritVec".into(),
            Scheme {
                vars: vec![],
                ty: Ty::Fun(
                    Box::new(tvec_ty()),
                    Box::new(Ty::Fun(
                        Box::new(int()),
                        Box::new(Ty::Fun(Box::new(int()), Box::new(tvec_ty()))),
                    )),
                ),
            },
        );
        // lenTritVec :: TritVec -> Int
        env.insert(
            "lenTritVec".into(),
            Scheme {
                vars: vec![],
                ty: Ty::Fun(Box::new(tvec_ty()), Box::new(int())),
            },
        );
        // tritMatVecSum :: TritVec -> Array Int -> Int -> Int — ternary matvec (§10),
        // borrows both; the 3rd arg is the row width K (a small reused activation).
        env.insert(
            "tritMatVecSum".into(),
            Scheme {
                vars: vec![],
                ty: Ty::Fun(
                    Box::new(tvec_ty()),
                    Box::new(Ty::Fun(
                        Box::new(Ty::Con("Array".into(), vec![int()])),
                        Box::new(Ty::Fun(Box::new(int()), Box::new(int()))),
                    )),
                ),
            },
        );
        // tritVecIota :: Int -> TritVec — bulk builder, weight(i)=(i mod 3)-1.
        env.insert(
            "tritVecIota".into(),
            Scheme {
                vars: vec![],
                ty: Ty::Fun(Box::new(int()), Box::new(tvec_ty())),
            },
        );
        // arrayIota :: Int -> Array Int — bulk builder, a[i]=i.
        env.insert(
            "arrayIota".into(),
            Scheme {
                vars: vec![],
                ty: Ty::Fun(
                    Box::new(int()),
                    Box::new(Ty::Con("Array".into(), vec![int()])),
                ),
            },
        );
        // I8Array (Phase B): compact signed-byte array. Monomorphic (elements are
        // signed bytes carried as Int).
        let i8a_ty = || Ty::Con("I8Array".into(), vec![]);
        // newI8Array :: Int -> Int -> I8Array
        env.insert(
            "newI8Array".into(),
            Scheme {
                vars: vec![],
                ty: Ty::Fun(
                    Box::new(int()),
                    Box::new(Ty::Fun(Box::new(int()), Box::new(i8a_ty()))),
                ),
            },
        );
        // i8Iota :: Int -> I8Array  (bulk builder, a[i]=(i mod 3)-1)
        env.insert(
            "i8Iota".into(),
            Scheme {
                vars: vec![],
                ty: Ty::Fun(Box::new(int()), Box::new(i8a_ty())),
            },
        );
        // getI8 :: I8Array -> Int -> Int
        env.insert(
            "getI8".into(),
            Scheme {
                vars: vec![],
                ty: Ty::Fun(
                    Box::new(i8a_ty()),
                    Box::new(Ty::Fun(Box::new(int()), Box::new(int()))),
                ),
            },
        );
        // setI8 :: I8Array -> Int -> Int -> I8Array
        env.insert(
            "setI8".into(),
            Scheme {
                vars: vec![],
                ty: Ty::Fun(
                    Box::new(i8a_ty()),
                    Box::new(Ty::Fun(
                        Box::new(int()),
                        Box::new(Ty::Fun(Box::new(int()), Box::new(i8a_ty()))),
                    )),
                ),
            },
        );
        // lenI8 :: I8Array -> Int
        env.insert(
            "lenI8".into(),
            Scheme {
                vars: vec![],
                ty: Ty::Fun(Box::new(i8a_ty()), Box::new(int())),
            },
        );
        // i8MatVecSum :: I8Array -> Array Int -> Int -> Int — int8 matvec, borrows both.
        env.insert(
            "i8MatVecSum".into(),
            Scheme {
                vars: vec![],
                ty: Ty::Fun(
                    Box::new(i8a_ty()),
                    Box::new(Ty::Fun(
                        Box::new(Ty::Con("Array".into(), vec![int()])),
                        Box::new(Ty::Fun(Box::new(int()), Box::new(int()))),
                    )),
                ),
            },
        );
        // --- general dense-array primitives ---
        let arr_int = || Ty::Con("Array".into(), vec![int()]);
        let fun2 =
            |a: Ty, b: Ty, c: Ty| Ty::Fun(Box::new(a), Box::new(Ty::Fun(Box::new(b), Box::new(c))));
        let fun3 = |a: Ty, b: Ty, c: Ty, d: Ty| {
            Ty::Fun(
                Box::new(a),
                Box::new(Ty::Fun(
                    Box::new(b),
                    Box::new(Ty::Fun(Box::new(c), Box::new(d))),
                )),
            )
        };
        let mono = |ty: Ty| Scheme { vars: vec![], ty };
        // Array Int fused reductions
        env.insert(
            "arraySum".into(),
            mono(Ty::Fun(Box::new(arr_int()), Box::new(int()))),
        );
        env.insert("arrayDot".into(), mono(fun2(arr_int(), arr_int(), int())));
        // I8Array reductions
        env.insert(
            "i8Sum".into(),
            mono(Ty::Fun(Box::new(i8a_ty()), Box::new(int()))),
        );
        env.insert("i8Dot".into(), mono(fun2(i8a_ty(), arr_int(), int())));
        env.insert("i8DotI8".into(), mono(fun2(i8a_ty(), i8a_ty(), int())));
        // I32Array: compact int32 array
        let i32a_ty = || Ty::Con("I32Array".into(), vec![]);
        env.insert("newI32Array".into(), mono(fun2(int(), int(), i32a_ty())));
        env.insert(
            "i32Iota".into(),
            mono(Ty::Fun(Box::new(int()), Box::new(i32a_ty()))),
        );
        env.insert("getI32".into(), mono(fun2(i32a_ty(), int(), int())));
        env.insert(
            "setI32".into(),
            mono(fun3(i32a_ty(), int(), int(), i32a_ty())),
        );
        env.insert(
            "lenI32".into(),
            mono(Ty::Fun(Box::new(i32a_ty()), Box::new(int()))),
        );
        env.insert(
            "i32Sum".into(),
            mono(Ty::Fun(Box::new(i32a_ty()), Box::new(int()))),
        );
        env.insert("i32Dot".into(), mono(fun2(i32a_ty(), arr_int(), int())));
        env.insert(
            "i32MatVecSum".into(),
            mono(fun3(i32a_ty(), arr_int(), int(), int())),
        );
        // tritDot :: TritVec -> Array Int -> Int — fused ternary dot product (§10),
        // borrows both, returns the scalar sum_i weight(i) * acts[i].
        env.insert(
            "tritDot".into(),
            Scheme {
                vars: vec![],
                ty: Ty::Fun(
                    Box::new(tvec_ty()),
                    Box::new(Ty::Fun(
                        Box::new(Ty::Con("Array".into(), vec![int()])),
                        Box::new(int()),
                    )),
                ),
            },
        );
        // tritVecFromBuffer :: forall a. Buffer a -> Int -> TritVec — wrap pre-packed
        // base-243 bytes; borrows the buffer, produces an owned TritVec.
        env.insert(
            "tritVecFromBuffer".into(),
            Scheme {
                vars: vec![0],
                ty: Ty::Fun(
                    Box::new(Ty::Con("Buffer".into(), vec![Ty::Var(0)])),
                    Box::new(Ty::Fun(Box::new(int()), Box::new(tvec_ty()))),
                ),
            },
        );
        // imperative :: forall a. a -> a — the imperative block (§5) is identity.
        env.insert(
            "imperative".into(),
            Scheme {
                vars: vec![0],
                ty: Ty::Fun(Box::new(Ty::Var(0)), Box::new(Ty::Var(0))),
            },
        );
        // FFI pointer casts (§18): `Ptr a` is an opaque, type-safe handle (a reinterpreted i64).
        //   intToPtr :: forall a. Int -> Ptr a   ptrToInt :: forall a. Ptr a -> Int
        let ptr_a = || Ty::Con("Ptr".into(), vec![Ty::Var(0)]);
        // nullPtr :: forall a. Ptr a — the null opaque handle (C NULL), a constant.
        env.insert(
            "nullPtr".into(),
            Scheme {
                vars: vec![0],
                ty: ptr_a(),
            },
        );
        env.insert(
            "intToPtr".into(),
            Scheme {
                vars: vec![0],
                ty: Ty::Fun(Box::new(Ty::Con("Int".into(), vec![])), Box::new(ptr_a())),
            },
        );
        env.insert(
            "ptrToInt".into(),
            Scheme {
                vars: vec![0],
                ty: Ty::Fun(Box::new(ptr_a()), Box::new(Ty::Con("Int".into(), vec![]))),
            },
        );
        // handleAddr :: forall a. Handle a -> Int — READS a linear handle's address (a borrow: the
        // handle stays owned), so a nullable creating FFI can be NULL-checked without consuming it.
        env.insert(
            "handleAddr".into(),
            Scheme {
                vars: vec![0],
                ty: Ty::Fun(
                    Box::new(Ty::Con("Handle".into(), vec![Ty::Var(0)])),
                    Box::new(Ty::Con("Int".into(), vec![])),
                ),
            },
        );
        // fractional permissions (§2). split :: forall a. a -> (a, a);
        // join :: forall a. a -> a -> a. The multiplicities (%1/%0.5) are
        // tracked separately, by the analysis in check.rs.
        env.insert(
            "split".into(),
            Scheme {
                vars: vec![0],
                ty: Ty::Fun(
                    Box::new(Ty::Var(0)),
                    Box::new(Ty::Tuple(vec![Ty::Var(0), Ty::Var(0)])),
                ),
            },
        );
        env.insert(
            "join".into(),
            Scheme {
                vars: vec![0],
                ty: Ty::Fun(
                    Box::new(Ty::Var(0)),
                    Box::new(Ty::Fun(Box::new(Ty::Var(0)), Box::new(Ty::Var(0)))),
                ),
            },
        );
        // SIMD vector types (`simd.rs`): `F64x4`, … — constructors, lanes, loads/stores
        for name in crate::simd::names() {
            if let Some(b) = crate::simd::builtin(name) {
                let t = crate::simd::builtin_ty(b);
                let slot = |s: crate::simd::Slot| match s {
                    crate::simd::Slot::Vec => Ty::Con(t.name().into(), vec![]),
                    crate::simd::Slot::Elem => Ty::Con(t.elem().into(), vec![]),
                    crate::simd::Slot::Int => int(),
                    crate::simd::Slot::ArrayOfElem => {
                        Ty::Con("Array".into(), vec![Ty::Con(t.elem().into(), vec![])])
                    }
                };
                let (params, ret) = crate::simd::signature(b);
                let ty = params.into_iter().rev().fold(slot(ret), |acc, p| {
                    Ty::Fun(Box::new(slot(p)), Box::new(acc))
                });
                env.insert(name.into(), mono(ty));
            }
        }
        env
    }

    fn scheme_of_sig(&mut self, sig: &Type) -> Scheme {
        let ty = ty_of_ast(sig);
        // the signature variables (band 1_000_000+) become quantified
        let mut vars = Vec::new();
        collect_sig_vars(&ty, &mut vars);
        // renumbers to normal fresh variables and quantifies them
        let mut map = HashMap::default();
        for v in &vars {
            if let Ty::Var(f) = self.fresh() {
                map.insert(*v, f);
            }
        }
        let ty = rename_vars(&ty, &map);
        Scheme {
            vars: map.values().copied().collect(),
            ty,
        }
    }

    // --- substitution / unification ---
    fn resolve(&self, t: &Ty) -> Ty {
        match t {
            Ty::Var(v) => match self.subst.get(v) {
                Some(u) => self.resolve(u),
                None => t.clone(),
            },
            _ => t.clone(),
        }
    }

    /// Discharges the collected instance obligations. For each method
    /// use: if the dispatch type resolved to a CONCRETE type without an
    /// instance → **AX0404**; if it stayed POLYMORPHIC and the class is not covered
    /// by a constraint in the function's scope → **AX0405**. (Fun/Tuple: conservative,
    /// does not report.)
    /// AX0406: a class method used at a type with a part nothing determines (`show []`: a list
    /// of what?). No instance can be chosen for that part, so the program cannot be compiled.
    fn ambiguous_type(&mut self, o: &Obl, head: &str) {
        self.diags.push(
            Diagnostic::error(
                "AX0406",
                format!(
                    "ambiguous type: `{}` used at `{head} …` with an element type nothing fixes",
                    o.method
                ),
            )
            .label(
                o.span.0,
                o.span.1,
                "the type of this argument is not fully known",
            )
            .with_help(format!(
                "give the value a type: a signature on the binding, a typed helper \
                 (`emptyInts :: List Int`), or an element that fixes it, so `{}` can pick \
                 the `{}` instance of the element.",
                o.method, o.class
            )),
        );
    }

    /// The functions using a generic function at a type that puts a FUNCTION where the generic
    /// one has a type variable an arrow ends in (`map :: (a -> b) -> …` with `b = Int -> Int`):
    /// the generic code calls the closure with fewer arguments than it takes (`Arity::generic_fn`).
    /// The generic function's own result counts only past its clause arity (`konst v = \x -> v`
    /// builds a lambda of one parameter; `id x = x` hands back what it was given, as it was).
    /// A constrained function's clones fix only its class variables (never a function type), so
    /// it is checked like any other.
    fn functions_at_generic_arrows(&self, module: &Module) -> HashMap<String, (String, String)> {
        let mut out: HashMap<String, (String, String)> = HashMap::default();
        if std::env::var_os("AXION_NO_GENERIC_FN_REFUSAL").is_some() {
            return out;
        }
        let arity: HashMap<&str, usize> = module
            .funcs
            .iter()
            .map(|f| {
                (
                    f.name.as_str(),
                    f.clauses.first().map_or(0, |c| c.pats.len()),
                )
            })
            .collect();
        for (func, name, g, map) in &self.fn_var_sites {
            // (a generic function holding a lambda is cloned at every call's types, concrete then:
            // its closures take the clone's arrows, `SpecPlan::arrows`)
            if out.contains_key(func) || self.lambda_fns.contains(name) {
                continue;
            }
            let Some(&k) = arity.get(name.as_str()) else {
                continue;
            };
            let at = |v: u32| -> Option<Ty> {
                let t = self.apply(&Ty::Var(*map.get(&v)?));
                matches!(t, Ty::Fun(..)).then_some(t)
            };
            fn inner(t: &Ty, at: &dyn Fn(u32) -> Option<Ty>) -> Option<Ty> {
                match t {
                    Ty::Fun(a, b) => inner(a, at).or_else(|| match &**b {
                        Ty::Var(v) => at(*v),
                        _ => inner(b, at),
                    }),
                    Ty::Con(_, args) => args.iter().find_map(|a| inner(a, at)),
                    Ty::Tuple(ts) => ts.iter().find_map(|a| inner(a, at)),
                    Ty::Var(_) => None,
                }
            }
            let mut cur = g;
            let mut depth = 0;
            let mut found = None;
            while let Ty::Fun(a, b) = cur {
                found = found.or_else(|| inner(a, &at));
                cur = b;
                depth += 1;
            }
            if found.is_none() {
                found = match cur {
                    Ty::Var(v) if depth > k => at(*v),
                    _ => inner(cur, &at),
                };
            }
            if let Some(t) = found {
                out.insert(func.clone(), (name.clone(), show_ty(&t)));
            }
        }
        out
    }

    fn discharge_obligations(&mut self, module: &Module) -> Mono {
        use crate::fxhash::{HashMap as Map, HashSet as Set};
        // Note: built-in Num/Ord instances are NOT added here on purpose — they are
        // handled by `is_builtin_op_method` over the Int/Float operand type (see the
        // match below). Adding them would pollute non-operator methods of a
        // user/prelude class of the same name (e.g. the prelude's `Ord`'s `le`,
        // which has no Float instance).
        let instances: Set<(String, String)> = module
            .instances
            .iter()
            .map(|i| (i.class_name.clone(), i.ty_head.clone()))
            .collect();
        let func_names: Set<&str> = module.funcs.iter().map(|f| f.name.as_str()).collect();
        // parametric instances (`instance Eq a => Eq (Maybe a)`): their impl is a
        // constrained function that must be specialized on the element type.
        let parametric_inst: Set<(String, String)> = module
            .instances
            .iter()
            .filter(|i| !i.constraints.is_empty())
            .map(|i| (i.class_name.clone(), i.ty_head.clone()))
            .collect();

        let mut resolutions: Map<(String, Span), String> = Map::default();
        // method uses that resolve to a parametric instance: (caller, span,
        // impl_base, element_type). Appended to `seeds` so the specialized
        // `impl$Elem` is materialized and the use rewritten to it.
        let mut method_seeds: Vec<(String, Span, String, String)> = Vec::new();
        // mangle-key → the substitution type(s) for that key, one per constraint
        // var (a length-1 vector for the single-constraint case; `[Int, Bool]` for a
        // `(Show a, Show b) =>` instance keyed `$Int$Bool`). A key absent here (a
        // bare concrete type name) falls back to a single nullary `Type::Con`.
        let mut key_types: HashMap<String, Vec<Type>> = HashMap::default();
        // per constrained function: polymorphic method uses (span, method, cvar
        // index — WHICH constraint the use dispatches over, 0 unless multi) and
        // polymorphic calls to constrained functions (span → function, including
        // self-recursion) — the points specialization rewrites to `$T`.
        let mut poly_methods: Map<String, Vec<(Span, String, usize)>> = Map::default();
        // per constrained function: method uses over a type BUILT from its cvars,
        // stored as `(span, method, dispatch type in cvar-NAME form)`. `show xs`
        // where `xs : Lst a` records `(_, "show", Lst a)`; `show kids : List (Rose a)`
        // records `List (Rose a)`. Under specialization the cvar names are
        // substituted → a concrete type → `m$<mangle>` (often the self / a sibling
        // spec). This is what makes a RECURSIVE hand-written instance — including
        // recursion THROUGH a container — specialize natively.
        let mut poly_con_methods: Map<String, Vec<(Span, String, Type)>> = Map::default();
        // per constrained function: its calls to constrained functions at its constraint vars
        // (span, callee, and — in a function with several constraints — which constraint's var
        // the call is at, so the callee is specialized at that constraint's type)
        let mut poly_calls: Map<String, Vec<(Span, String, Option<usize>)>> = Map::default();
        // data decls by name, and the accumulator of concrete tuple / multi-param
        // shapes the program shows (each synthesized monomorphically post-inference).
        let decls: HashMap<&str, &DataDecl> =
            module.datas.iter().map(|d| (d.name.as_str(), d)).collect();
        let mut show_needs = SynthNeeds::default();

        // functions whose signature names no type variable: a type left open inside them is
        // generalized over nothing, so it is ambiguous (`show (d0 [])`), not polymorphic
        let mono_sig_fns: Set<&str> = module
            .funcs
            .iter()
            .filter(|f| f.sig.as_ref().is_some_and(|t| !type_has_any_var(t)))
            .map(|f| f.name.as_str())
            .collect();
        let obls = std::mem::take(&mut self.obligations);
        for o in obls {
            match self.resolve(&o.ty) {
                // `/` (division) over a PRIMITIVE → the per-type primitive (`Int`→`div`,
                // `Float`→`/.`, `Integer`→`div#I`); see `division_resolve`. A user type falls
                // through to the generic instance arm below (`/$Complex`).
                Ty::Con(name, _) if is_division_method(&o.method) && is_primitive_num(&name) => {
                    resolutions.insert((o.func.clone(), o.span), division_resolve(&name).into());
                }
                // `+ - *` (and `/` over `Float` lanes) over a SIMD vector type → the lane-wise
                // vector operator (`+#F64x4`, `simd.rs`). Comparisons have no vector instance.
                Ty::Con(name, _)
                    if (is_builtin_op_method(&o.method) || is_division_method(&o.method))
                        && crate::simd::VTy::from_name(&name)
                            .and_then(|t| crate::simd::op_name(&o.method, t))
                            .is_some() =>
                {
                    if let Some(op) = crate::simd::VTy::from_name(&name)
                        .and_then(|t| crate::simd::op_name(&o.method, t))
                    {
                        resolutions.insert((o.func.clone(), o.span), op);
                    }
                }
                // built-in Num/Ord operator over Float → rewrite to the dotted form
                // the backends already lower.
                Ty::Con(name, _) if is_builtin_op_method(&o.method) && name == "Float" => {
                    resolutions
                        .insert((o.func.clone(), o.span), builtin_op_float(&o.method).into());
                }
                // built-in Num/Ord operator over Integer → resolve to the `#I`
                // operator, lowered to the arbitrary-precision runtime (§Listing 1.4).
                Ty::Con(name, _) if is_builtin_op_method(&o.method) && name == "Integer" => {
                    resolutions.insert(
                        (o.func.clone(), o.span),
                        builtin_op_integer(&o.method).into(),
                    );
                }
                // built-in Ord comparison over String → rewrite to the `#str`
                // marker, lowered to the byte-lexicographic `axion_str_cmp`. Only
                // the comparisons have a String instance (class `Ord`); `+ - *`
                // (`Num`) fall through and are rejected below.
                Ty::Con(name, _)
                    if o.class == "Ord" && is_builtin_op_method(&o.method) && name == "String" =>
                {
                    resolutions.insert((o.func.clone(), o.span), builtin_op_str(&o.method).into());
                }
                // built-in Num/Ord operator over Int → keep the operator (native
                // iadd/imul; the interpreter's Int path).
                Ty::Con(name, _) if is_builtin_op_method(&o.method) && name == "Int" => {}
                // Comparison operators (`== < >`) over a USER type → the Eq/Ord class methods
                // (`eq$T` / strict `lt$T`/`gt$T`). Primitives were handled above; `<=`/`>=` are
                // polymorphic prelude functions over `le`. A missing Eq/Ord instance yields `None`
                // → falls through to the generic arm → AX0404.
                Ty::Con(name, args)
                    if o.class == "Ord"
                        && is_builtin_op_method(&o.method)
                        && name != "String"
                        && cmp_user_target(&o.method, &name, &instances).is_some() =>
                {
                    // guard ensured `Some`; the `if let` keeps it panic-free (no `expect`).
                    if let Some(target) = cmp_user_target(&o.method, &name, &instances) {
                        resolutions.insert((o.func.clone(), o.span), target.clone());
                        // A parametric type (`Box Int`, `List Int`): `eq$Box` alone compares the
                        // fields with an `eq` nothing fixes, so specialize it at the arguments,
                        // exactly as a named method use there is (`eq$Box$Int`); over a type
                        // built from the caller's constraint vars, per caller specialization.
                        // (Multi-param derived types keep their own synthesized path.)
                        if !args.is_empty() && !is_multi_derived_show(&name, args.len(), &decls) {
                            let named = cmp_method_name(&o.method);
                            let cvar_ast = self.cvar_name_map(&o.func).and_then(|names| {
                                let t = self
                                    .ty_to_cvar_ast(&Ty::Con(name.clone(), args.clone()), &names)?;
                                type_has_any_var(&t).then_some(t)
                            });
                            if let Some(tast) = cvar_ast {
                                poly_con_methods.entry(o.func.clone()).or_default().push((
                                    o.span,
                                    named.to_string(),
                                    tast,
                                ));
                            } else {
                                let comps: Option<Vec<Type>> =
                                    args.iter().map(|a| ty_to_ast(&self.apply(a))).collect();
                                if comps.is_none() && mono_sig_fns.contains(o.func.as_str()) {
                                    self.ambiguous_type(&o, &name);
                                }
                                if let Some(comps) = comps {
                                    let key =
                                        comps.iter().map(ty_mangle).collect::<Vec<_>>().join("$");
                                    key_types.insert(key.clone(), comps);
                                    method_seeds.push((o.func.clone(), o.span, target, key));
                                }
                            }
                        }
                    }
                }
                // built-in Integral `div`/`mod` over Integer → the `#I` runtime op;
                // over Int → keep (native sdiv/srem). (No Float instance → AX0404.)
                Ty::Con(name, _) if is_integral_method(&o.method) && name == "Integer" => {
                    resolutions.insert(
                        (o.func.clone(), o.span),
                        builtin_op_integer(&o.method).into(),
                    );
                }
                Ty::Con(name, _) if is_integral_method(&o.method) && name == "Int" => {}
                // MULTI-PARAM derived `Show`/`Eq`/`Ord` (`Either Int Bool`): the
                // single-`t` machinery only substitutes the FIRST constraint var,
                // so it mis-dispatches the rest (`show (Right True)` → showInt on a
                // Bool; `eq` compares list pointers with `==`). Synthesize a
                // monomorphic `<method>$Either$Int$Bool` from the data decl instead,
                // each field at its concrete type.
                Ty::Con(name, args)
                    if matches!(o.class.as_str(), "Show" | "Eq" | "Ord")
                        && is_multi_derived_show(&name, args.len(), &decls)
                        && instances.contains(&(o.class.clone(), name.clone())) =>
                {
                    let comps: Option<Vec<Type>> =
                        args.iter().map(|a| ty_to_ast(&self.apply(a))).collect();
                    if let Some(comps) = comps {
                        // Show composes into containers unconditionally; Eq/Ord need
                        // every field to have the instance (else AX0404, no synth).
                        let ok = if o.class == "Show" {
                            show_needs.note_show_data(&name, &comps, &decls);
                            true
                        } else {
                            show_needs.note_eqord_data(
                                &o.class, &name, &comps, o.span, &decls, &instances,
                            )
                        };
                        if ok {
                            let key = data_show_key(&name, &comps);
                            resolutions
                                .insert((o.func.clone(), o.span), format!("{}${key}", o.method));
                        }
                    }
                }
                // concrete type WITH instance → resolves to the direct impl.
                Ty::Con(name, args) if instances.contains(&(o.class.clone(), name.clone())) => {
                    let base = crate::ast::method_impl_name(&o.method, &name);
                    // a use over a type built from the enclosing function's
                    // constraint vars (`show xs` : Lst a; `show kids` : List (Rose a)):
                    // can't resolve to a concrete impl now, but under `f`'s
                    // specialization the cvars become concrete → record the dispatch
                    // type in cvar-NAME form to rewrite per-spec. The recursive /
                    // parametric-field case a hand-written instance needs.
                    let cvar_ast = self.cvar_name_map(&o.func).and_then(|names| {
                        let t =
                            self.ty_to_cvar_ast(&Ty::Con(name.clone(), args.clone()), &names)?;
                        type_has_any_var(&t).then_some(t)
                    });
                    if let Some(tast) = cvar_ast {
                        poly_con_methods.entry(o.func.clone()).or_default().push((
                            o.span,
                            o.method.clone(),
                            tast,
                        ));
                        // interp uses the generic parametric impl (dynamic dispatch
                        // inside); native gets the per-spec rewrite.
                        resolutions.insert((o.func.clone(), o.span), base);
                    } else if parametric_inst.contains(&(o.class.clone(), name.clone())) {
                        resolutions.insert((o.func.clone(), o.span), base.clone());
                        // seed the impl's specialization over the type's arguments,
                        // one per constraint var (`Option Int` → `[Int]`; a
                        // hand-written `Pair a b` instance → `[Int, Bool]`, keyed
                        // `$Int$Bool`). An arg may itself be parametric (`Option Int`
                        // in `show (Some (Some 3))`) — its mangle keys the OUTER spec
                        // and remembers the real type for the substitution.
                        let comps: Option<Vec<Type>> =
                            args.iter().map(|a| ty_to_ast(&self.apply(a))).collect();
                        if comps.is_none() && mono_sig_fns.contains(o.func.as_str()) {
                            self.ambiguous_type(&o, &name);
                        }
                        if let Some(comps) = comps {
                            // a TUPLE or multi-param-derived arg (`show [(1,2)]`,
                            // `show [Left 1]`) has no directly-usable instance:
                            // synthesize it so the specialized impl's internal
                            // `show` resolves. Guarded so ordinary programs are
                            // completely unaffected.
                            for c in &comps {
                                if o.class == "Show" && type_needs_synth(c, &decls) {
                                    show_needs.note_show(c, &decls);
                                }
                            }
                            let key = comps.iter().map(ty_mangle).collect::<Vec<_>>().join("$");
                            key_types.insert(key.clone(), comps);
                            method_seeds.push((o.func.clone(), o.span, base, key));
                        }
                    } else {
                        resolutions.insert((o.func.clone(), o.span), base);
                    }
                }
                Ty::Con(name, _) => {
                    self.diags.push(
                        Diagnostic::error(
                            "AX0404",
                            format!("no instance of `{}` for `{name}`", o.class),
                        )
                        .label(o.span.0, o.span.1, "method used here, over this type")
                        .with_help(format!(
                            "declare `instance {} {name} where …`, or use a type \
                             that has an instance of this class.",
                            o.class
                        )),
                    );
                }
                // polymorphic covered by a constraint → specializable use. Record
                // WHICH constraint it dispatches over (0 unless the enclosing
                // function is multi-constraint), by matching the dispatch var to the
                // function's captured `cvar_ivars`.
                // (`==` is filed under the synthetic `Ord`, but `Eq a` alone provides it.)
                Ty::Var(_)
                    if o.scope.contains(&o.class)
                        || (o.method == "==" && o.scope.iter().any(|c| c == "Eq")) =>
                {
                    let ivars = self
                        .cvar_ivars
                        .get(&o.func)
                        .filter(|v| v.len() > 1)
                        .cloned();
                    let cvar_idx = match ivars {
                        Some(ivars) => {
                            let d = var_id(&self.resolve(&o.ty));
                            ivars
                                .iter()
                                .position(|iv| d.is_some() && var_id(&self.resolve(iv)) == d)
                                .unwrap_or(0)
                        }
                        None => 0,
                    };
                    poly_methods.entry(o.func.clone()).or_default().push((
                        o.span,
                        o.method.clone(),
                        cvar_idx,
                    ));
                }
                // built-in Num over an unconstrained (monomorphic) type variable:
                // default to Int (à la Haskell), so `g x = x + x` is `Int -> Int`.
                // The var is monomorphic (unsignatured function), so binding it is
                // safe — nothing has been generalized over it. No rewrite needed:
                // the operator keeps its Int form.
                Ty::Var(v) if is_builtin_op_method(&o.method) || is_integral_method(&o.method) => {
                    self.unify(&Ty::Var(v), &Ty::Con("Int".into(), vec![]), o.span);
                }
                // `/` over an unconstrained var defaults to Int → the `div` primitive (it must
                // rewrite, since there is no backend `/`).
                Ty::Var(v) if is_division_method(&o.method) => {
                    self.unify(&Ty::Var(v), &Ty::Con("Int".into(), vec![]), o.span);
                    resolutions.insert((o.func.clone(), o.span), division_resolve("Int").into());
                }
                Ty::Var(_) => {
                    self.diags.push(
                        Diagnostic::error(
                            "AX0405",
                            format!(
                                "class `{}` method used over a polymorphic type \
                                 without a constraint",
                                o.class
                            ),
                        )
                        .label(o.span.0, o.span.1, "generic type here")
                        .with_help(format!(
                            "add `{} a =>` to the function signature to allow \
                             the method over a generic type.",
                            o.class
                        )),
                    );
                }
                // `show`/`showArg` over a TUPLE → synthesize a monomorphic
                // `show$(…)` for the concrete component types (both names — a tuple
                // is always parenthesised, so `show` == `showArg`).
                Ty::Tuple(ts) if o.class == "Show" => {
                    let comps: Option<Vec<Type>> =
                        ts.iter().map(|t| ty_to_ast(&self.apply(t))).collect();
                    if let Some(comps) = comps {
                        resolutions.insert(
                            (o.func.clone(), o.span),
                            show_impl_name(&o.method, &Type::Tuple(comps.clone())),
                        );
                        show_needs.note_tuple(&comps, &decls);
                    }
                }
                // `==`/`eq` and `<`/`>`/`le` over a TUPLE → the synthesized `eq$(…)` and
                // `lt$(…)`/`gt$(…)`/`le$(…)`, when every component has the instance (else AX0404
                // for that component). Unresolved, the interpreter stopped ("does not apply to
                // tuple and tuple") and native code compared the two tuples' addresses.
                Ty::Tuple(ts)
                    if matches!(
                        (o.class.as_str(), o.method.as_str()),
                        ("Ord", "==" | "<" | ">") | ("Eq", "eq") | ("Ord", "le")
                    ) =>
                {
                    let class = if matches!(o.method.as_str(), "==" | "eq") {
                        "Eq"
                    } else {
                        "Ord"
                    };
                    let comps: Option<Vec<Type>> =
                        ts.iter().map(|t| ty_to_ast(&self.apply(t))).collect();
                    if let Some(comps) = comps {
                        if show_needs.note_eqord_tuple(class, &comps, o.span, &decls, &instances) {
                            let m = match o.method.as_str() {
                                "==" | "eq" => "eq",
                                "<" => "lt",
                                ">" => "gt",
                                _ => "le",
                            };
                            resolutions.insert(
                                (o.func.clone(), o.span),
                                show_impl_name(m, &Type::Tuple(comps)),
                            );
                        }
                    }
                }
                _ => {}
            }
        }

        // a constrained function called at a TUPLE type (`elemBy (1, "a") ps`, `sort` over pairs)
        // is specialized at that tuple like at any other type (below); here, before the merge,
        // the tuple's instance of the constraint's class is noted (`eq$(…)`, `le$(…)`, `show$(…)`)
        // so it is synthesized, or a component without it is reported (AX0404)
        let constraint_class: Map<String, String> = module
            .funcs
            .iter()
            .filter(|f| f.constraints.len() == 1)
            .map(|f| (f.name.clone(), f.constraints[0].0.clone()))
            .collect();
        let mut tuple_spec_ok: Set<Span> = Set::default();
        for so in &self.spec_obligations {
            let Ty::Tuple(ts) = self.resolve(&so.ty) else {
                continue;
            };
            let Some(class) = constraint_class.get(&so.target) else {
                continue;
            };
            let Some(comps) = ts
                .iter()
                .map(|t| ty_to_ast(&self.apply(t)))
                .collect::<Option<Vec<Type>>>()
            else {
                continue;
            };
            let ok = match class.as_str() {
                "Eq" | "Ord" => {
                    show_needs.note_eqord_tuple(class, &comps, so.span, &decls, &instances)
                }
                "Show" => {
                    show_needs.note_tuple(&comps, &decls);
                    true
                }
                _ => false,
            };
            if ok {
                tuple_spec_ok.insert(so.span);
            }
        }
        // the same for a function with several constraints called with a tuple for one of them
        let mut multi_tuple_ok: Set<Span> = Set::default();
        for (target, tys, span, _) in &self.multi_spec_obligations {
            let Some(callee) = module.funcs.iter().find(|f| &f.name == target) else {
                continue;
            };
            let (mut any_tuple, mut ok) = (false, true);
            for ((class, _), t) in callee.constraints.iter().zip(tys) {
                let Ty::Tuple(ts) = self.resolve(t) else {
                    continue;
                };
                any_tuple = true;
                let Some(comps) = ts
                    .iter()
                    .map(|t| ty_to_ast(&self.apply(t)))
                    .collect::<Option<Vec<Type>>>()
                else {
                    ok = false;
                    continue;
                };
                ok &= match class.as_str() {
                    "Eq" | "Ord" => {
                        show_needs.note_eqord_tuple(class, &comps, *span, &decls, &instances)
                    }
                    "Show" => {
                        show_needs.note_tuple(&comps, &decls);
                        true
                    }
                    _ => false,
                };
            }
            if any_tuple && ok {
                multi_tuple_ok.insert(*span);
            }
        }

        // merge the synthesis accumulators into the discharge locals: the parametric
        // sub-part seeds/key_types join the worklist, and the synthesized names feed
        // the validity check (the functions are injected post-inference, so
        // `func_names` doesn't list them — a `show$List$(Int,Int)` spec must not be
        // rejected for a not-yet-existing `show$(…)`).
        method_seeds.extend(show_needs.seeds.iter().cloned());
        for (k, t) in &show_needs.key_types {
            key_types
                .entry(k.clone())
                .or_insert_with(|| vec![t.clone()]);
        }
        // a multi-param `Eq`/`Ord` field whose type has no instance of that class:
        // report it (instead of silently mis-dispatching to `==`/`<`).
        for (class, ty, span) in std::mem::take(&mut show_needs.missing) {
            let name = flatten_app_ty(&ty)
                .0
                .map_or_else(|| crate::ffi_audit::fmt_type(&ty), str::to_string);
            self.diags.push(
                Diagnostic::error("AX0404", format!("no instance of `{class}` for `{name}`"))
                    .label(
                        span.0,
                        span.1,
                        "compared here, through a field or tuple component of this type",
                    )
                    .with_help(format!(
                        "a tuple, or a `deriving ({class})` type, compares its components or \
                         fields, so each needs `{class} {name}` — declare it (or derive it), or \
                         drop `{class}` from the deriving clause.",
                    )),
            );
        }
        let synth_tuple_names: Set<String> = show_needs.names();

        // uses of constrained functions → specialization seeds (concrete)
        // and polymorphic calls (transitive, for the constraint var).
        let mut seeds: Vec<(String, Span, String, String)> = Vec::new(); // caller,span,fn,T
        let specs_obls = std::mem::take(&mut self.spec_obligations);
        for s in specs_obls {
            // a constrained function called at a concrete type without the instance it needs
            // (`elemBy` at a `data T` with no `Eq`) is AX0404, as a direct method use is. It used
            // to type-check and then fail at run time ("no instance of method 'eq'"). `Show` and
            // the numeric classes are left out: tuples and multi-parameter data get a synthesized
            // `show`, and primitives get the numeric operations without a declared instance.
            if let (Ty::Con(head, _), Some(class)) =
                (self.resolve(&s.ty), constraint_class.get(s.target.as_str()))
            {
                let class = class.as_str();
                let builtin = matches!(class, "Show" | "Num" | "Division" | "Integral");
                if !builtin && !instances.contains(&(class.to_string(), head.clone())) {
                    self.diags.push(
                        Diagnostic::error(
                            "AX0404",
                            format!("no instance of `{class}` for `{head}`"),
                        )
                        .label(
                            s.span.0,
                            s.span.1,
                            format!("`{}` needs `{class}` here", s.target),
                        )
                        .with_help(format!(
                            "`{}` requires `{class}` of its argument's type: declare \
                             `instance {class} {head}`, or add `deriving ({class})` to `{head}`.",
                            s.target
                        )),
                    );
                    continue;
                }
            }
            match self.resolve(&s.ty) {
                // called at a concrete type → seed `(fn, T)` + call-site.
                // A parametric type (`Box Int`) is keyed in full (`Box$Int`, type vector
                // `[Box Int]`), so the methods inside dispatch to the argument's own instance;
                // keyed by the head alone, `m$Box` could not resolve the inner `le` at `Int`.
                Ty::Con(t, args) => {
                    let full = if args.is_empty() {
                        None
                    } else {
                        ty_to_ast(&self.apply(&s.ty))
                    };
                    let key = match full {
                        Some(full) => {
                            let k = ty_mangle(&full);
                            key_types.entry(k.clone()).or_insert_with(|| vec![full]);
                            k
                        }
                        None => t,
                    };
                    seeds.push((s.func.clone(), s.span, s.target.clone(), key))
                }
                // called at a tuple whose instance was noted above → seed `(fn, (T0,T1))`,
                // keyed by the tuple's mangle, the key the synthesized `eq$(…)`/`le$(…)` use
                Ty::Tuple(_) if tuple_spec_ok.contains(&s.span) => {
                    if let Some(full) = ty_to_ast(&self.apply(&s.ty)) {
                        let k = ty_mangle(&full);
                        key_types.entry(k.clone()).or_insert_with(|| vec![full]);
                        seeds.push((s.func.clone(), s.span, s.target.clone(), k));
                    }
                }
                // call over the generic var → rewritten to `$T` when the
                // caller is specialized (self-recursion is the `g == f` case). In a caller with
                // several constraints, record which constraint's var the call is at.
                Ty::Var(_) => {
                    let ci = self
                        .cvar_ivars
                        .get(&s.func)
                        .filter(|v| v.len() > 1)
                        .and_then(|ivars| {
                            let d = var_id(&self.resolve(&s.ty))?;
                            ivars
                                .iter()
                                .position(|iv| var_id(&self.resolve(iv)) == Some(d))
                        });
                    poly_calls.entry(s.func.clone()).or_default().push((
                        s.span,
                        s.target.clone(),
                        ci,
                    ));
                }
                _ => {}
            }
        }
        // uses of functions with several constraints, at concrete named types: seeded like a
        // single-constraint use, keyed by every constraint's type (`describe$Int$Int`), once
        // each constraint has its instance (else AX0404, as for a single constraint). A use at
        // a type variable or a tuple stays generic.
        for (target, tys, span, func) in std::mem::take(&mut self.multi_spec_obligations) {
            let Some(callee) = module.funcs.iter().find(|f| f.name == target) else {
                continue;
            };
            let Some(tys) = tys
                .iter()
                .map(|t| match self.resolve(t) {
                    Ty::Con(..) => ty_to_ast(&self.apply(t)),
                    Ty::Tuple(_) if multi_tuple_ok.contains(&span) => ty_to_ast(&self.apply(t)),
                    _ => None,
                })
                .collect::<Option<Vec<Type>>>()
            else {
                continue;
            };
            let mut ok = tys.len() == callee.constraints.len();
            for ((class, _), t) in callee.constraints.iter().zip(&tys) {
                if matches!(t, Type::Tuple(_)) {
                    continue; // its instance was noted (and synthesized) above
                }
                let builtin = matches!(class.as_str(), "Show" | "Num" | "Division" | "Integral");
                let head = flatten_app_ty(t).0.unwrap_or_default().to_string();
                if !builtin && !instances.contains(&(class.clone(), head.clone())) {
                    self.diags.push(
                        Diagnostic::error("AX0404", format!("no instance of `{class}` for `{head}`"))
                            .label(span.0, span.1, format!("`{target}` needs `{class}` here"))
                            .with_help(format!(
                                "`{target}` requires `{class}` of this argument's type: declare \
                                 `instance {class} {head}`, or add `deriving ({class})` to `{head}`."
                            )),
                    );
                    ok = false;
                }
            }
            if ok {
                let key = tys.iter().map(ty_mangle).collect::<Vec<_>>().join("$");
                key_types.entry(key.clone()).or_insert_with(|| tys.clone());
                seeds.push((func, span, target, key));
            }
        }
        // method uses over a parametric instance seed the impl's specialization.
        seeds.extend(method_seeds);

        // expands the set of required specializations by worklist: a
        // `(f, T)` pulls `(g, T)` for each polymorphic constrained call in `f`
        // (`g`'s constraint var is the same as `f`'s, hence the same `T`). Closes
        // TRANSITIVE specialization.
        let mut cands: Set<(String, String)> = Set::default();
        let mut queue: Vec<(String, String)> = Vec::new();
        for (_, _, f, t) in &seeds {
            if cands.insert((f.clone(), t.clone())) {
                queue.push((f.clone(), t.clone()));
            }
        }
        while let Some((f, t)) = queue.pop() {
            // transitive: `(f, T)` pulls `(g, T)` for each constrained call in `f`
            // (single-constraint / self-recursion → same key; a multi-constraint
            // function's non-self calls are rejected as unspecializable in validity).
            for (_, g, ci) in poly_calls.get(&f).into_iter().flatten() {
                // the callee's key is that constraint's whole type: keep its vector
                if let Some(ty) = ci.and_then(|i| key_types.get(&t)?.get(i).cloned()) {
                    key_types.entry(ty_mangle(&ty)).or_insert_with(|| vec![ty]);
                }
                let node = (g.clone(), callee_key(&key_types, &t, *ci));
                if cands.insert(node.clone()) {
                    queue.push(node);
                }
            }
            // a parametric ARG type (`Option Int` in `show$Option$Option$Int`, or a
            // field of a hand-written multi-param instance): each method use at that
            // constraint var dispatches to the arg's OWN parametric instance
            // (`showArg$Option` at `Int`), so seed that nested spec too.
            // (a plain key with no recorded vector, `Int`, is its own type — as validity and
            // materialization read it; an empty vector would substitute nothing and seed the
            // cvar-built uses below at a bogus empty key)
            let types = key_types
                .get(&t)
                .cloned()
                .unwrap_or_else(|| vec![Type::Con(t.clone())]);
            let uses: Vec<(String, usize)> = poly_methods
                .get(&f)
                .into_iter()
                .flatten()
                .map(|(_, m, ci)| (m.clone(), *ci))
                .collect();
            for (m, ci) in uses {
                if is_division_method(&m) {
                    continue;
                }
                if let Some(Type::App(head, arg)) = types.get(ci) {
                    if let Type::Con(hname) = head.as_ref() {
                        let ak = ty_mangle(arg);
                        key_types
                            .entry(ak.clone())
                            .or_insert_with(|| vec![(**arg).clone()]);
                        // a built-in operator over a parametric user type (`x > y` at
                        // `List Int`) dispatches to its named method (`gt$List` at `Int`)
                        let named = if is_builtin_op_method(&m) {
                            builtin_op_named(&m)
                        } else {
                            &m
                        };
                        let node = (crate::ast::method_impl_name(named, hname), ak);
                        if cands.insert(node.clone()) {
                            queue.push(node);
                        }
                    }
                }
            }
            // method uses over a cvar-built type (`show xs` : Lst a, `show kids` :
            // List (Rose a)): each maps to `m$<substituted type>` — the recursive /
            // through-container spec. Seed it (the self case dedups against `(f, t)`).
            let cnames = cvar_names(&self.constrained_meta, &f);
            let con_uses: Vec<(String, Type)> = poly_con_methods
                .get(&f)
                .into_iter()
                .flatten()
                .map(|(_, m, ta)| (m.clone(), ta.clone()))
                .collect();
            for (m, ta) in con_uses {
                if let Some((base, key, args)) = con_method_target(&m, &ta, &cnames, &types) {
                    key_types.entry(key.clone()).or_insert(args);
                    let node = (base, key);
                    if cands.insert(node.clone()) {
                        queue.push(node);
                    }
                }
            }
        }

        // fixpoint validity: `(f, T)` is valid unless `f` is
        // unspecializable, the dispatch var is missing, some method impl
        // `m$T` is missing, or some dependency `(g, T)` is invalid.
        let mut invalid: Set<(String, String)> = Set::default();
        loop {
            let mut changed = false;
            for (f, t) in &cands {
                if invalid.contains(&(f.clone(), t.clone())) {
                    continue;
                }
                let ncvars = self.constrained_meta.get(f).map_or(0, |v| v.len());
                let types = key_types
                    .get(t)
                    .cloned()
                    .unwrap_or_else(|| vec![Type::Con(t.clone())]);
                // can't specialize: no constraint vars, or the key's type vector
                // doesn't match the arity (a multi-constraint fn we couldn't seed a
                // full vector for), or a multi-constraint fn makes a non-self
                // constrained call (whose cvar mapping we don't track).
                let cannot = ncvars == 0 || ncvars != types.len();
                let multi_bad_call = ncvars > 1
                    && poly_calls
                        .get(f)
                        .into_iter()
                        .flatten()
                        .any(|(_, g, ci)| g != f && ci.is_none());
                let bad = self.refs_unspec.contains(f)
                    || cannot
                    || multi_bad_call
                    || poly_methods.get(f).into_iter().flatten().any(|(_, m, ci)| {
                        // built-in Num operators and `/` over a PRIMITIVE are always available
                        // (Int/Float/Integer, resolved by the fast rewrite). Over a USER type
                        // they dispatch through its instance method, so fall through to the
                        // normal availability check (`+$Complex` must exist).
                        // `== < >` over String are the byte-wise `#str` comparisons (there is no
                        // `lt$String` impl to find: without this the spec was invalid and the
                        // generic body compared the two string POINTERS natively)
                        if is_str_cmp(m, types.get(*ci)) {
                            return false;
                        }
                        if is_builtin_op_method(m) || is_division_method(m) {
                            match types.get(*ci) {
                                Some(Type::Con(n)) if !is_primitive_num(n) => {}
                                Some(Type::App(..)) if is_builtin_op_method(m) => {}
                                _ => return false,
                            }
                        }
                        let cty = types.get(*ci);
                        // parametric arg (`Option Int`): the method dispatches to the
                        // arg's own parametric instance spec (`showArg$Option` at
                        // `Int`, a cand) — available unless that nested spec is invalid.
                        if let Some(Type::App(head, arg)) = cty {
                            if let Type::Con(hname) = head.as_ref() {
                                let named =
                                    if is_builtin_op_method(m) { builtin_op_named(m) } else { m };
                                let base = crate::ast::method_impl_name(named, hname);
                                let ak = ty_mangle(arg);
                                let full = crate::ast::method_impl_name(&base, &ak);
                                let cand_ok = cands.contains(&(base.clone(), ak.clone()))
                                    && !invalid.contains(&(base, ak));
                                return !(func_names.contains(full.as_str())
                                    || synth_tuple_names.contains(&full)
                                    || cand_ok);
                            }
                        }
                        let ti = cty.map(ty_mangle).unwrap_or_else(|| t.clone());
                        let impl_name = if is_builtin_op_method(m) {
                            builtin_op_user_target(m, &ti)
                        } else {
                            crate::ast::method_impl_name(m, &ti)
                        };
                        !(func_names.contains(impl_name.as_str())
                            || synth_tuple_names.contains(&impl_name))
                    })
                    || poly_calls
                        .get(f)
                        .into_iter()
                        .flatten()
                        .any(|(_, g, ci)| {
                            invalid.contains(&(g.clone(), callee_key(&key_types, t, *ci)))
                        })
                    // a cvar-built method use (`show xs` : Lst a) needs its
                    // `m$<substituted type>` spec available (a cand — often the self
                    // spec — a real func, or a synthesized one).
                    || {
                        let cnames = cvar_names(&self.constrained_meta, f);
                        poly_con_methods.get(f).into_iter().flatten().any(|(_, m, ta)| {
                            let Some((base, key, _)) =
                                con_method_target(m, ta, &cnames, &types)
                            else {
                                return false; // still generic — not required here
                            };
                            let full = crate::ast::method_impl_name(&base, &key);
                            let cand_ok = cands.contains(&(base.clone(), key.clone()))
                                && !invalid.contains(&(base, key));
                            !(func_names.contains(full.as_str())
                                || synth_tuple_names.contains(&full)
                                || cand_ok)
                        })
                    };
                if bad {
                    invalid.insert((f.clone(), t.clone()));
                    changed = true;
                }
            }
            if !changed {
                break;
            }
        }

        // materializes each valid specialization.
        let mut specs: Vec<SpecPlan> = Vec::new();
        for (f, t) in &cands {
            if invalid.contains(&(f.clone(), t.clone())) {
                continue;
            }
            let name = crate::ast::method_impl_name(f, t);
            let types = key_types
                .get(t)
                .cloned()
                .unwrap_or_else(|| vec![Type::Con(t.clone())]);
            let mut rewrites: HashMap<Span, String> = HashMap::default();
            for (sp, m, ci) in poly_methods.get(f).into_iter().flatten() {
                // each use rewrites at ITS constraint var's concrete type.
                let ti = types.get(*ci).map(ty_mangle).unwrap_or_else(|| t.clone());
                if is_builtin_op_method(m) {
                    // built-in Num/comparison over a primitive: Float and Integer rewrite to their
                    // own ops (`+.`, `==#I` — an Integer is a boxed bignum, so the Int operator
                    // would compare pointers); Int keeps the operator. A USER type dispatches to
                    // its instance method (`+$Complex`, `eq$P`).
                    if is_str_cmp(m, types.get(*ci)) {
                        rewrites.insert(*sp, builtin_op_str(m).into());
                    } else if ti == "Float" {
                        rewrites.insert(*sp, builtin_op_float(m).into());
                    } else if ti == "Integer" {
                        rewrites.insert(*sp, builtin_op_integer(m).into());
                    } else if !is_primitive_num(&ti) {
                        rewrites.insert(*sp, builtin_op_user_target(m, &ti));
                    }
                } else if is_division_method(m) {
                    // `/` over a primitive rewrites to its per-type op; a user type to `/$T`.
                    if is_primitive_num(&ti) {
                        rewrites.insert(*sp, division_resolve(&ti).into());
                    } else {
                        rewrites.insert(*sp, crate::ast::method_impl_name(m, &ti));
                    }
                } else {
                    rewrites.insert(*sp, crate::ast::method_impl_name(m, &ti));
                }
            }
            for (sp, g, ci) in poly_calls.get(f).into_iter().flatten() {
                // self-recursion / same-cvar calls take the same key; in a function with
                // several constraints, the key of the constraint the call is at
                rewrites.insert(
                    *sp,
                    crate::ast::method_impl_name(g, &callee_key(&key_types, t, *ci)),
                );
            }
            let cnames = cvar_names(&self.constrained_meta, f);
            for (sp, m, ta) in poly_con_methods.get(f).into_iter().flatten() {
                // `show xs` : Lst a → `show$Lst$Int`; `show kids` : List (Rose a) →
                // `show$List$Rose$Int`.
                if let Some((base, key, _)) = con_method_target(m, ta, &cnames, &types) {
                    rewrites.insert(*sp, crate::ast::method_impl_name(&base, &key));
                }
            }
            let cvars: Vec<String> = self
                .constrained_meta
                .get(f)
                .map(|v| v.iter().map(|(cv, _)| cv.clone()).collect())
                .unwrap_or_default();
            specs.push(SpecPlan {
                src: f.clone(),
                name,
                subs: cvars.into_iter().zip(types).collect(),
                rewrites,
                lam_tys: Vec::new(),
                con_tys: Vec::new(),
                arrows: Vec::new(),
            });
        }
        // rewrites the seed call-sites whose specializations are valid.
        for (caller, span, f, t) in seeds {
            if cands.contains(&(f.clone(), t.clone())) && !invalid.contains(&(f.clone(), t.clone()))
            {
                resolutions.insert((caller, span), crate::ast::method_impl_name(&f, &t));
            }
        }

        // polymorphic `++`: a `String` operand → native `strAppend` (marker
        // `++#str`, which `core`/`interp` lower to `axion_strcat`). Other operand
        // types keep `++` (the prelude's list `append`).
        // A generic local function used at one type (`let decorate s = sep ++ s`, lifted with
        // `sep` as a parameter) takes that type here, as its lambdas do (`single_where_insts`):
        // left generic, a `String` `++` in it lowered to the list `append`.
        let one_inst = self.single_where_insts();
        let concat_uses = std::mem::take(&mut self.concat_uses);
        for (func, span, ty) in concat_uses {
            let ty = rename_vars(&self.apply(&ty), &one_inst);
            match self.resolve(&ty) {
                Ty::Con(n, _) if n == "String" => {
                    resolutions.insert((func, span), "++#str".into());
                }
                // still a type variable (`cat :: a -> a -> a; cat x y = x ++ y`, or a local used
                // at two types): no single lowering is right — the list `append` on a `String`
                // reads past it. Marked, so native code leaves the function out (AX0916,
                // `core::top_candidate`); the interpreter concatenates either.
                Ty::Var(_) => {
                    resolutions.insert((func, span), "++#poly".into());
                }
                _ => {}
            }
        }

        let generic_fn = self.functions_at_generic_arrows(module);
        Mono {
            resolutions,
            specs,
            makecon_tys: HashMap::default(),
            array_tys: HashMap::default(),
            heap_array_elems: Vec::new(),
            array_spec_sites: Vec::new(),
            integer_lits: crate::fxhash::HashSet::default(),
            user_lits: crate::fxhash::HashMap::default(),
            synth_shows: synth_show_funcs(&show_needs, &decls),
            where_ret_tys: HashMap::default(),
            where_param_tys: HashMap::default(),
            arrows: Arity {
                spans: HashMap::default(),
                generic_fn,
            },
        }
    }

    /// Phase B — closes the generic-owning corner. An UNCONSTRAINED generic
    /// function with an owned `%1` parameter whose type carries a type variable
    /// (`dropList :: List a %1 -> Int`) cannot deep-drop that parameter: its
    /// drop-type key is unresolvable at lowering (the element is a var), so the
    /// parameter is flat-freed and the payloads leak. Fix: monomorphize the
    /// function per concrete call-site type (Rust-style, mirroring the
    /// constrained-function pipeline): `dropList$P` has the concrete parameter
    /// `List P %1`, whose key resolves to the specialized destructor
    /// `axion_drop_List$P`.
    fn discharge_owning(
        &mut self,
        class_specs: &mut [SpecPlan],
        class_res: &HashMap<(String, Span), String>,
    ) -> Mono {
        use crate::fxhash::{HashMap as Map, HashSet as Set};
        // per caller: polymorphic owning calls (span → target) — rewritten to
        // `$T` when the caller is specialized.
        let mut poly_owns: Map<String, Vec<OwningCall>> = Map::default();
        // seeds: (caller, span, fn, replacement types) — one seed per concrete
        // call site.  The combined mangle of all repl types is the spec name.
        let mut seeds: Vec<(String, Span, String, Vec<Type>)> = Vec::new();
        let obls = std::mem::take(&mut self.own_obligations);
        // A variable left free at a call in a monomorphic function (`let m0 = mapEmpty`, which
        // `let` generalizes, then `mapDelete "a" m0`) has no value of its type anywhere (by
        // parametricity), so it defaults to `Int`, as constructor types do; without it the call
        // stayed generic and `main` was not native.
        let own_vars = self.signature_vars();
        let one_inst = self.single_where_insts();
        let mut poly_raw: Vec<OwnObl> = Vec::new();
        // per caller: borrowed-interior calls at a type of the caller's variables (span, callee,
        // the callee variable's type in the caller's body)
        let mut poly_interior: Map<String, Vec<InteriorCall>> = Map::default();
        let mut scalar_interior: Vec<(String, Span, String, Vec<Type>)> = Vec::new();
        for o in obls {
            // resolve each type var along its positional path → concrete Ty
            let mut concrete = true;
            let mut repls: Vec<Type> = Vec::new();
            let mut mangle_parts: Vec<String> = Vec::new();
            let mut all_scalar = true;
            for (_var, path) in &o.vars {
                let mut sub: Option<Ty> = Some(self.apply(&o.param_ty));
                for idx in path {
                    sub = match sub {
                        Some(Ty::Con(_, args)) => args.get(*idx).cloned(),
                        Some(Ty::Tuple(ts)) => ts.get(*idx).cloned(),
                        Some(Ty::Fun(a, r)) => fun_side(*a, *r, *idx),
                        _ => None,
                    };
                }
                let Some(mut sub) = sub else {
                    concrete = false;
                    break;
                };
                if self.mono_fns.contains(&o.func) {
                    // a call inside a generic `where`-local is typed by the local's own variables:
                    // where the local is used at one type, that type (`go ys = map (\\zs -> …) ys`
                    // in a function on `List (List String)` calls `map$List$String`, not the
                    // `map$List$Int` a defaulted variable gave, on a list of lists of Strings)
                    let before = self.apply(&rename_vars(&self.apply(&sub), &one_inst));
                    sub = default_free_vars(&before, &own_vars);
                    if sub != before {
                        crate::verify::note_defaulted(o.span);
                    }
                }
                // `apply`, not `resolve`: the arguments of a constructor must be substituted too
                // (`Maybe String` resolved only at its head read `Maybe ?`, so the call stayed on the
                // generic body, which neither frees nor copies a heap element it duplicates)
                all_scalar &= self.is_scalar_elem(&self.apply(&sub));
                match self.apply(&sub) {
                    // A concrete nominal type (`List$Integer`, `String`, user `data`) OR a TUPLE
                    // element (`(String, Int)`): both monomorphize. Tuples were previously dropped
                    // (the old `_` arm bailed), so a `%1` generic-owning consumer (`take`/`drop`/…)
                    // over `List (K, V)` never materialized its clone → stayed a non-native template
                    // → `main` was pruned ("must be a native function"). `ty_to_ast` builds the tuple
                    // AST; `mono_key` (core.rs) encodes its arity (`tuple2$K$V`) so the specialized
                    // destructor reclaims the element payloads. `ty_to_ast` still returns `None` on a
                    // residual var/function anywhere inside (e.g. `(a, Int)`) → not fully concrete.
                    // …and a FUNCTION value: a closure cell the clone owns (`dupL$Closure`). Every
                    // function type is the same cell at run time and a generic body cannot look
                    // inside an `a`, so one clone serves them all (mangle and key `Closure`).
                    // (its argument/result types need not be resolved: they do not matter to
                    // ownership, so any function type stands for the canonical closure cell)
                    Ty::Fun(..) => {
                        // (`Int -> Int`: every component stays a native type)
                        let cell = Type::Arrow {
                            mult: Mult::Many,
                            from: Box::new(Type::Con("Int".into())),
                            to: Box::new(Type::Con("Int".into())),
                        };
                        mangle_parts.push(ty_mangle(&cell));
                        repls.push(cell);
                    }
                    resolved @ (Ty::Con(..) | Ty::Tuple(_)) => {
                        if let Some(ast) = ty_to_ast(&resolved) {
                            mangle_parts.push(ty_mangle(&ast));
                            repls.push(ast);
                        } else {
                            concrete = false;
                            break;
                        }
                    }
                    Ty::Var(_) => {
                        concrete = false;
                        break;
                    }
                }
            }
            // a bare type-variable param instantiated at a SCALAR (`pickG True 1 2`) needs no
            // specialization: nothing to free
            let bare = o.vars.len() == 1 && o.vars[0].1.is_empty();
            if bare && concrete {
                let r = self.resolve(&o.param_ty);
                if self.is_scalar_elem(&r) {
                    continue;
                }
            }
            // a borrowed-interior param at a scalar returns a plain value: the generic body is right,
            // unless it calls owning generics (decided once every call is known, below)
            let elems_scalar = o.interior
                && self.interior_elems(&o).iter().all(|t| {
                    let t = self.apply(t);
                    let t = if self.mono_fns.contains(&o.func) {
                        default_free_vars(&t, &own_vars)
                    } else {
                        t
                    };
                    self.is_scalar_elem(&self.apply(&t))
                });
            if o.interior && concrete && all_scalar && elems_scalar {
                scalar_interior.push((o.func.clone(), o.span, o.target.clone(), repls));
                continue;
            }
            if concrete && !repls.is_empty() {
                seeds.push((o.func.clone(), o.span, o.target.clone(), repls));
            } else if o.interior && o.func != o.target {
                // a borrowed-interior call at a type built from ANOTHER generic function's
                // variables (`firstOf xs = grabHead xs`): each clone of the caller maps it through
                // its own substitution (`firstOf$String` calls `grabHead$String`). Left generic,
                // the clone would return the list's own element.
                let ts: Option<Vec<Ty>> =
                    o.vars.iter().map(|(_, p)| self.obl_var_ty(&o, p)).collect();
                if let Some(ts) = ts.filter(|ts| !ts.is_empty()) {
                    let es = self.interior_elems(&o);
                    poly_interior.entry(o.func.clone()).or_default().push((
                        o.span,
                        o.target.clone(),
                        ts,
                        es,
                    ));
                }
                poly_raw.push(o);
            } else {
                // the callee's variables at the caller's types (`map` called at `List a` inside
                // `lens`): each clone of the caller maps them through its own substitution
                let ts: Option<Vec<Ty>> =
                    o.vars.iter().map(|(_, p)| self.obl_var_ty(&o, p)).collect();
                poly_owns.entry(o.func.clone()).or_default().push((
                    o.span,
                    o.target.clone(),
                    ts.filter(|ts| !ts.is_empty()),
                ));
                poly_raw.push(o);
            }
        }
        // A borrowed-interior call at a scalar still needs the clone when the callee reaches an
        // owning generic (`mapKeys` at `Int` calls `mapKeysAcc`, which owns a `List k`): the
        // generic body of such a callee is not native. Computed as a fixpoint over the calls.
        let mut needs: Set<String> = self
            .owned_meta
            .iter()
            .filter(|(f, es)| {
                poly_owns.contains_key(*f)
                    || self.lambda_fns.contains(*f)
                    || es
                        .iter()
                        .any(|(i, _)| !self.interior_params.contains(&((*f).clone(), *i)))
            })
            .map(|(f, _)| f.clone())
            .collect();
        loop {
            let more: Vec<String> = poly_interior
                .iter()
                .filter(|(f, calls)| {
                    !needs.contains(*f) && calls.iter().any(|(_, g, _, _)| needs.contains(g))
                })
                .map(|(f, _)| f.clone())
                .collect();
            if more.is_empty() {
                break;
            }
            needs.extend(more);
        }
        for (caller, span, target, repls) in scalar_interior {
            if needs.contains(&target) {
                seeds.push((caller, span, target, repls));
            }
        }
        // A CLASS specialization (`delE$Int`, from `discharge_obligations`) of a function that
        // calls a generic-owning function over its constraint var (`dropOne x ys`, `ys : List a`)
        // makes that call concrete: seed the owning clone at the substituted type and rewrite the
        // call inside the class clone. Without it the class clone kept calling the generic owning
        // function, which is not native, so every caller was pruned.
        let mut class_seeds: Vec<(usize, Span, String, Vec<Type>)> = Vec::new();
        for (pi, plan) in class_specs.iter().enumerate() {
            let Some(names) = self.cvar_name_map(&plan.src) else {
                continue;
            };
            let by_id: Map<u32, Type> = names
                .into_iter()
                .filter_map(|(id, n)| {
                    let t = plan.subs.iter().find(|(v, _)| *v == n)?.1.clone();
                    Some((id, t))
                })
                .collect();
            for o in poly_raw.iter().filter(|o| o.func == plan.src) {
                let mut repls = Vec::new();
                for (_var, path) in &o.vars {
                    let mut sub: Option<Ty> = Some(self.apply(&o.param_ty));
                    for idx in path {
                        sub = match sub {
                            Some(Ty::Con(_, args)) => args.get(*idx).cloned(),
                            Some(Ty::Tuple(ts)) => ts.get(*idx).cloned(),
                            Some(Ty::Fun(a, r)) => fun_side(*a, *r, *idx),
                            _ => None,
                        };
                    }
                    match sub.and_then(|t| self.subst_to_ast(&t, &by_id)) {
                        Some(t) => repls.push(t),
                        None => {
                            repls.clear();
                            break;
                        }
                    }
                }
                // a bare var (or a borrowed interior) at a scalar needs no clone
                let bare = o.vars.len() == 1 && o.vars[0].1.is_empty();
                let scalar = (bare || (o.interior && !needs.contains(&o.target)))
                    && repls.iter().all(is_scalar_ast);
                if !repls.is_empty() && !scalar {
                    class_seeds.push((pi, o.span, o.target.clone(), repls.clone()));
                    seeds.push((plan.name.clone(), o.span, o.target.clone(), repls));
                }
            }
        }
        // A constrained function returning a borrowed container's element (`lookup :: Eq k => k
        // -> List (k, v) -> Maybe v`), or owning a `%1` value holding a non-constraint variable
        // (`insertT :: Ord k => k -> v -> Tree k v %1 -> …`): its class clone (`lookup$String`)
        // still has `v` generic, so it returns the table's own value (or cannot free its `v`s).
        // At a call whose `v` is known, clone the class clone again with `v` substituted
        // (`lookup$String$String`), whose Auto-Drop copies the value out; its self-calls follow,
        // and so do its calls to generic-owning functions (seeded here, rewritten below).
        let mut class_clones: Vec<SpecPlan> = Vec::new();
        let mut clone_res: Vec<((String, Span), String)> = Vec::new();
        let mut clone_seeds: Vec<(usize, Span, String, Vec<Type>)> = Vec::new();
        // the call sites: in a concrete caller (rewritten through `resolutions`), or inside a
        // class spec / clone of a generic caller (`mapFromListAcc$String` calling `mapInsert`,
        // rewritten in that plan) — the latter grow as clones are made, so iterate to a fixpoint
        #[derive(Clone, Copy, PartialEq)]
        enum Site {
            Direct,
            Spec(usize),
            Clone(usize),
        }
        let obls = std::mem::take(&mut self.class_interior_obls);
        let mut done: Set<(usize, String)> = Set::default(); // (obligation, plan name or "")
        loop {
            type Work = (usize, Site, String, Option<Map<u32, Type>>);
            let mut work: Vec<Work> = Vec::new();
            for (oi, o) in obls.iter().enumerate() {
                if let Some(base) = class_res.get(&(o.func.clone(), o.span)) {
                    if done.insert((oi, String::new())) {
                        work.push((oi, Site::Direct, base.clone(), None));
                    }
                }
                let plans = class_specs
                    .iter()
                    .enumerate()
                    .map(|(i, p)| (Site::Spec(i), p))
                    .chain(
                        class_clones
                            .iter()
                            .enumerate()
                            .map(|(i, p)| (Site::Clone(i), p)),
                    );
                for (site, plan) in plans {
                    if plan.src != o.func {
                        continue;
                    }
                    let Some(base) = plan.rewrites.get(&o.span) else {
                        continue;
                    };
                    if done.insert((oi, plan.name.clone())) {
                        work.push((oi, site, base.clone(), Some(self.plan_ids(plan))));
                    }
                }
            }
            if work.is_empty() {
                break;
            }
            for (oi, site, base, ids) in work {
                let o = &obls[oi];
                // the class spec of the callee at its constraint types (a call already at a
                // clone, like a clone's own self-call, needs nothing)
                let Some(plan) = class_specs.iter().find(|p| p.name == base) else {
                    continue;
                };
                let Some((var, path)) = o.vars.first() else {
                    continue;
                };
                let Some(t) = self.obl_var_ty(o, path) else {
                    continue;
                };
                let t = if ids.is_none() && self.mono_fns.contains(&o.func) {
                    let before = self.apply(&t);
                    let d = default_free_vars(&before, &own_vars);
                    if d != before {
                        crate::verify::note_defaulted(o.span);
                    }
                    d
                } else {
                    t
                };
                let repl = match &ids {
                    None => match self.apply(&t) {
                        Ty::Fun(..) => Some(closure_cell_ty()),
                        other => ty_to_ast(&other),
                    },
                    Some(ids) => self.subst_to_ast(&t, ids).map(|a| {
                        if matches!(a, Type::Arrow { .. }) {
                            closure_cell_ty()
                        } else {
                            a
                        }
                    }),
                };
                let Some(repl) = repl else {
                    continue;
                };
                if o.interior && is_scalar_ast(&repl) {
                    continue;
                }
                let name = format!("{base}${}", ty_mangle(&repl));
                if !class_clones.iter().any(|c| c.name == name) {
                    let mut subs = plan.subs.clone();
                    subs.push((var.clone(), repl));
                    let rewrites = plan
                        .rewrites
                        .iter()
                        .map(|(sp, g)| (*sp, if *g == base { name.clone() } else { g.clone() }))
                        .collect();
                    let ids = self.clone_subst(&plan.src, &subs);
                    let ci = class_clones.len();
                    for c in poly_raw.iter().filter(|c| c.func == plan.src) {
                        let repls: Option<Vec<Type>> = c
                            .vars
                            .iter()
                            .map(|(_, p)| {
                                self.obl_var_ty(c, p)
                                    .and_then(|t| self.subst_to_ast(&t, &ids))
                            })
                            .collect();
                        let Some(repls) = repls.filter(|r| !r.is_empty()) else {
                            continue;
                        };
                        let bare = c.vars.len() == 1 && c.vars[0].1.is_empty();
                        if (bare || (c.interior && !needs.contains(&c.target)))
                            && repls.iter().all(is_scalar_ast)
                        {
                            continue;
                        }
                        clone_seeds.push((ci, c.span, c.target.clone(), repls.clone()));
                        seeds.push((name.clone(), c.span, c.target.clone(), repls));
                    }
                    class_clones.push(SpecPlan {
                        src: plan.src.clone(),
                        name: name.clone(),
                        subs,
                        rewrites,
                        lam_tys: Vec::new(),
                        con_tys: Vec::new(),
                        arrows: Vec::new(),
                    });
                }
                match site {
                    Site::Direct => clone_res.push(((o.func.clone(), o.span), name)),
                    Site::Spec(i) => {
                        if let Some(p) = class_specs.get_mut(i) {
                            p.rewrites.insert(o.span, name);
                        }
                    }
                    Site::Clone(i) => {
                        if let Some(p) = class_clones.get_mut(i) {
                            p.rewrites.insert(o.span, name);
                        }
                    }
                }
            }
        }

        // combined mangle for a Vec of replacement types
        let mangled = |repls: &[Type]| -> String {
            repls.iter().map(ty_mangle).collect::<Vec<_>>().join("$")
        };

        // expands the set of required specializations by worklist: a `(f, [T₀,T₁])`
        // pulls `(g, [T₀,T₁])` for each polymorphic owning call in `f`.
        let mut cands: Set<(String, String)> = Set::default();
        let mut all_repls: Map<String, Vec<Type>> = Map::default();
        let mut queue: Vec<(String, Vec<Type>)> = Vec::new();
        for (_, _, f, repls) in &seeds {
            let m = mangled(repls);
            if cands.insert((f.clone(), m.clone())) {
                all_repls.insert(m, repls.clone());
                queue.push((f.clone(), repls.clone()));
            }
        }
        // the substitution of the clone of `f` at `repls` (its owned/interior variable)
        let subs_for = |f: &str, repls: &[Type]| -> Vec<(String, Type)> {
            self.owned_meta
                .get(f)
                .and_then(|v| v.first())
                .map(|(_, vars)| vars.as_slice())
                .unwrap_or(&[])
                .iter()
                .zip(repls.iter())
                .map(|((var, _), repl)| (var.clone(), repl.clone()))
                .collect()
        };
        // a borrowed-interior call in the clone of `f` at `repls`: the callee's type there, when
        // it is a heap type (a scalar needs no clone)
        let interior_target =
            |f: &str, repls: &[Type], g: &str, ts: &[Ty], es: &[Ty]| -> Option<Vec<Type>> {
                let ids = self.clone_subst(f, &subs_for(f, repls));
                let scalar = es.iter().all(|t| {
                    self.subst_to_ast(t, &ids)
                        .is_some_and(|t| is_scalar_ast(&t))
                });
                ts.iter()
                    .map(|t| self.subst_to_ast(t, &ids))
                    .collect::<Option<Vec<_>>>()
                    .filter(|_| !scalar || needs.contains(g))
            };
        // an owning call in the clone of `f` at `repls`: the callee's types there (its variables
        // as typed in `f`, substituted; one no signature fixes defaults to `Int`, as the
        // constructors built at it do: `probe Nil` inside `wipe$P` calls `probe$Int`), or the
        // clone's own when they still do not resolve
        // (and whether a variable was defaulted: the call's result then holds no such element)
        let owning_target = |f: &str, repls: &[Type], ts: &Option<Vec<Ty>>| -> (Vec<Type>, bool) {
            let ids = self.clone_subst(f, &subs_for(f, repls));
            let mut defaulted = false;
            // the variables the clone substitutes are kept: a `where`-local's own (generalized)
            // variables reach the clone's types only through `clone_subst`, so defaulting them
            // first made `lens$String$go` call `map$List$Int` on a `List (List String)`
            let mut keep = own_vars.clone();
            keep.extend(ids.keys().copied());
            let got = ts.as_ref().and_then(|ts| {
                ts.iter()
                    .map(|t| {
                        let before = self.apply(t);
                        let t = default_free_vars(&before, &keep);
                        defaulted |= t != before;
                        self.subst_to_ast(&t, &ids)
                    })
                    .collect::<Option<Vec<_>>>()
            });
            match got {
                Some(g) => (g, defaulted),
                None => (repls.to_vec(), false),
            }
        };
        while let Some((f, repls)) = queue.pop() {
            for (_, g, ts) in poly_owns.get(&f).into_iter().flatten() {
                let (gr, _) = owning_target(&f, &repls, ts);
                let m = mangled(&gr);
                if cands.insert((g.clone(), m.clone())) {
                    all_repls.insert(m, gr.clone());
                    queue.push((g.clone(), gr));
                }
            }
            for (_, g, t, es) in poly_interior.get(&f).into_iter().flatten() {
                if let Some(gr) = interior_target(&f, &repls, g, t, es) {
                    let m = mangled(&gr);
                    if cands.insert((g.clone(), m.clone())) {
                        all_repls.insert(m, gr.clone());
                        queue.push((g.clone(), gr));
                    }
                }
            }
        }

        // materializes each specialization.
        let mut resolutions: Map<(String, Span), String> = Map::default();
        let mut specs: Vec<SpecPlan> = Vec::new();
        for (f, m) in &cands {
            let mut rewrites: Map<Span, String> = Map::default();
            let repls = all_repls.get(m).cloned().unwrap_or_default();
            for (sp, g, ts) in poly_owns.get(f).into_iter().flatten() {
                let (gt, defaulted) = owning_target(f, &repls, ts);
                if defaulted {
                    crate::verify::note_defaulted(*sp);
                }
                let gm = mangled(&gt);
                rewrites.insert(*sp, format!("{g}${gm}"));
            }
            for (sp, g, t, es) in poly_interior.get(f).into_iter().flatten() {
                if let Some(gt) = interior_target(f, &repls, g, t, es) {
                    let gm = mangled(&gt);
                    if cands.contains(&(g.clone(), gm.clone())) {
                        rewrites.insert(*sp, format!("{g}${gm}"));
                    }
                }
            }
            let subs = subs_for(f, &repls);
            // the lambdas in the clone take the clone's types (a parameter still generic there
            // keeps the source's span and type)
            let ids = self.clone_subst(f, &subs);
            let lam_tys = self
                .lam_params_of
                .get(f)
                .into_iter()
                .flatten()
                .filter_map(|sp| {
                    let t = self.apply(self.lam_param_tys.get(sp)?);
                    Some((*sp, self.subst_to_ast(&t, &ids)?))
                })
                .collect();
            // …and so do the values it builds (only those whose type the clone changes)
            let con_tys = self
                .con_spans_of
                .get(f)
                .into_iter()
                .flatten()
                .filter_map(|sp| {
                    let t = self
                        .con_ret_tys
                        .get(sp)
                        .or_else(|| self.call_ret_tys.get(sp))?;
                    let t = self.apply(t);
                    let mut vars = HashSet::default();
                    free_vars(&t, &mut vars);
                    if vars.is_empty() {
                        return None;
                    }
                    Some((*sp, self.subst_to_ast(&t, &ids)?))
                })
                .collect();
            // …and its closures take the clone's arrows
            let arrows = if std::env::var_os("AXION_NO_SPEC_ARROWS").is_some() {
                Vec::new()
            } else {
                let lams = self
                    .lams_of
                    .get(f)
                    .into_iter()
                    .flatten()
                    .filter_map(|sp| Some((*sp, self.lam_full_tys.get(sp)?)));
                let apps = self
                    .con_spans_of
                    .get(f)
                    .into_iter()
                    .flatten()
                    .filter_map(|sp| Some((*sp, self.call_ret_tys.get(sp)?)));
                lams.chain(apps)
                    .filter_map(|(sp, t)| {
                        let t = self.apply(t);
                        let k = self.subst_to_ast(&t, &ids)?.param_types().len();
                        (k != fun_arrows(&t)).then_some((sp, k))
                    })
                    .collect()
            };
            specs.push(SpecPlan {
                src: f.clone(),
                name: format!("{f}${m}"),
                subs,
                rewrites,
                lam_tys,
                con_tys,
                arrows,
            });
        }
        for (pi, span, f, repls) in class_seeds {
            let m = mangled(&repls);
            if cands.contains(&(f.clone(), m.clone())) {
                if let Some(plan) = class_specs.get_mut(pi) {
                    plan.rewrites.insert(span, format!("{f}${m}"));
                }
            }
        }
        // rewrites the seed call-sites whose specializations exist.
        for (caller, span, f, repls) in seeds {
            let m = mangled(&repls);
            if cands.contains(&(f.clone(), m.clone())) {
                resolutions.insert((caller, span), format!("{f}${m}"));
            }
        }
        for (ci, span, f, repls) in clone_seeds {
            let m = mangled(&repls);
            if cands.contains(&(f.clone(), m.clone())) {
                if let Some(plan) = class_clones.get_mut(ci) {
                    plan.rewrites.insert(span, format!("{f}${m}"));
                }
            }
        }
        specs.extend(class_clones);
        resolutions.extend(clone_res);

        Mono {
            resolutions,
            specs,
            makecon_tys: HashMap::default(),
            array_tys: HashMap::default(),
            heap_array_elems: Vec::new(),
            array_spec_sites: Vec::new(),
            integer_lits: crate::fxhash::HashSet::default(),
            user_lits: crate::fxhash::HashMap::default(),
            synth_shows: Vec::new(),
            where_ret_tys: HashMap::default(),
            where_param_tys: HashMap::default(),
            arrows: Arity::default(),
        }
    }

    /// Exhaustiveness/redundancy for `case`, on the resolved scrutinee type:
    /// a data/`Bool` scrutinee must cover every constructor (or have a
    /// wildcard/variable); `Int`/`Float`/`String` need a wildcard. An arm after a
    /// catch-all (or a repeated constructor) is redundant (warning).
    fn check_exhaustiveness(&mut self) {
        let cases = std::mem::take(&mut self.case_uses);
        for (ts, pats, span) in cases {
            let ty = self.apply(&ts);
            let head = match &ty {
                Ty::Con(n, _) => n.as_str(),
                // a tuple has a single "constructor": a tuple pattern (or a
                // wildcard) is exhaustive — nothing to check at the top level.
                _ => continue,
            };
            let finite = self.data_cons.get(head).cloned();
            let infinite = matches!(
                head,
                "Int"
                    | "Float"
                    | "String"
                    | "U8"
                    | "U16"
                    | "U32"
                    | "U64"
                    | "I8"
                    | "I16"
                    | "I32"
                    | "I64"
                    | "Word"
                    | "Byte"
                    | "Char"
            );
            if finite.is_none() && !infinite {
                continue; // not a matchable scrutinee we reason about (IO, Arena, …)
            }

            let mut covered: HashSet<String> = HashSet::default();
            let mut catch_all = false;
            for pat in &pats {
                if catch_all {
                    self.diags.push(
                        Diagnostic::warning("AX0203", "unreachable pattern after a catch-all")
                            .label(span.0, span.1, "this arm can never match")
                            .with_help("remove the redundant arm, or the earlier wildcard."),
                    );
                    break;
                }
                match pat {
                    Pat::Wild(_) | Pat::Var(_, _) | Pat::Tuple(_, _) => catch_all = true,
                    Pat::Con(cn, _, _) => {
                        covered.insert(cn.clone());
                    }
                    Pat::Int(_, _) | Pat::Str(_, _) => {}
                }
            }
            if catch_all {
                continue;
            }
            if let Some(all) = finite {
                let missing: Vec<String> = all
                    .iter()
                    .filter(|c| !covered.contains(*c))
                    .cloned()
                    .collect();
                if !missing.is_empty() {
                    self.diags.push(
                        Diagnostic::error(
                            "AX0202",
                            format!(
                                "non-exhaustive patterns: {} not covered",
                                missing.join(", ")
                            ),
                        )
                        .label(
                            span.0,
                            span.1,
                            "this `case` does not cover every constructor",
                        )
                        .with_help(
                            "add the missing constructor arm(s), or a `_` wildcard catch-all.",
                        ),
                    );
                }
            } else {
                // infinite type without a catch-all → cannot be exhaustive.
                self.diags.push(
                    Diagnostic::error(
                        "AX0202",
                        format!("non-exhaustive patterns: `{head}` needs a wildcard"),
                    )
                    .label(span.0, span.1, "this `case` has no catch-all")
                    .with_help("add a `_` wildcard arm to cover the remaining values."),
                );
            }
        }
    }

    fn apply(&self, t: &Ty) -> Ty {
        match self.resolve(t) {
            Ty::Con(n, args) => Ty::Con(n, args.iter().map(|a| self.apply(a)).collect()),
            Ty::Fun(a, b) => Ty::Fun(Box::new(self.apply(&a)), Box::new(self.apply(&b))),
            Ty::Tuple(ts) => Ty::Tuple(ts.iter().map(|a| self.apply(a)).collect()),
            other => other,
        }
    }

    fn occurs(&self, v: u32, t: &Ty) -> bool {
        match self.resolve(t) {
            Ty::Var(u) => u == v,
            Ty::Con(_, args) => args.iter().any(|a| self.occurs(v, a)),
            Ty::Fun(a, b) => self.occurs(v, &a) || self.occurs(v, &b),
            Ty::Tuple(ts) => ts.iter().any(|a| self.occurs(v, a)),
        }
    }

    fn unify(&mut self, a: &Ty, b: &Ty, span: Span) -> bool {
        let a = self.resolve(a);
        let b = self.resolve(b);
        match (&a, &b) {
            (Ty::Var(x), Ty::Var(y)) if x == y => true,
            (Ty::Var(x), _) => self.bind(*x, &b, span),
            (_, Ty::Var(y)) => self.bind(*y, &a, span),
            (Ty::Con(n1, a1), Ty::Con(n2, a2)) if n1 == n2 && a1.len() == a2.len() => {
                let mut ok = true;
                for (x, y) in a1.iter().zip(a2) {
                    ok &= self.unify(x, y, span);
                }
                ok
            }
            (Ty::Fun(l1, r1), Ty::Fun(l2, r2)) => {
                let ok1 = self.unify(l1, l2, span);
                let ok2 = self.unify(r1, r2, span);
                ok1 && ok2
            }
            (Ty::Tuple(t1), Ty::Tuple(t2)) if t1.len() == t2.len() => {
                let mut ok = true;
                for (x, y) in t1.iter().zip(t2) {
                    ok &= self.unify(x, y, span);
                }
                ok
            }
            _ => {
                self.err_mismatch(&a, &b, span);
                false
            }
        }
    }

    fn bind(&mut self, v: u32, t: &Ty, span: Span) -> bool {
        if let Ty::Var(u) = t {
            if *u == v {
                return true;
            }
        }
        if self.occurs(v, t) {
            self.diags.push(
                Diagnostic::error("AX0201", "infinite type (occurs-check failed)").label(
                    span.0,
                    span.1,
                    "inference would form a recursive type here",
                ),
            );
            return false;
        }
        self.subst.insert(v, t.clone());
        true
    }

    /// AX0206: a record construction or update names a field the record does not have.
    fn err_no_field(&mut self, field: &str, ty: &str, span: Span) {
        let owners: Vec<String> = self
            .records
            .iter()
            .filter(|(_, fs)| fs.iter().any(|(n, _)| n == field))
            .map(|(t, _)| format!("`{t}`"))
            .collect();
        let help = if owners.is_empty() {
            format!("no record has a field `{field}`")
        } else {
            let mut owners = owners;
            owners.sort();
            format!("`{field}` is a field of {}", owners.join(", "))
        };
        self.diags.push(
            Diagnostic::error("AX0206", format!("`{ty}` has no field `{field}`"))
                .label(
                    span.0,
                    span.1,
                    format!("`{field}` is not a field of `{ty}`"),
                )
                .with_help(help),
        );
    }

    fn err_mismatch(&mut self, a: &Ty, b: &Ty, span: Span) {
        let sa = show_ty(&self.apply(a));
        let sb = show_ty(&self.apply(b));
        self.diags.push(
            Diagnostic::error("AX0200", format!("type mismatch: {sa} vs {sb}"))
                .label(span.0, span.1, format!("expected {sa}, found {sb}"))
                .with_help(
                    "inference required these two types to be equal; check the signature and the \
                 arguments of the application.",
                ),
        );
    }

    fn instantiate(&mut self, s: &Scheme) -> Ty {
        self.instantiate_map(s).0
    }

    /// `instantiate`, also returning the scheme var → fresh var map.
    fn instantiate_map(&mut self, s: &Scheme) -> (Ty, HashMap<u32, u32>) {
        let mut map = HashMap::default();
        for v in &s.vars {
            if let Ty::Var(f) = self.fresh() {
                map.insert(*v, f);
            }
        }
        (rename_vars(&s.ty, &map), map)
    }

    fn generalize(&self, env: &Env, ty: &Ty) -> Scheme {
        let ty = self.apply(ty);
        let mut env_vars = HashSet::default();
        for s in env.open_schemes() {
            let applied = self.apply(&s.ty);
            let mut fv = HashSet::default();
            free_vars(&applied, &mut fv);
            for q in &s.vars {
                fv.remove(q);
            }
            env_vars.extend(fv);
        }
        let mut fv = HashSet::default();
        free_vars(&ty, &mut fv);
        let vars: Vec<u32> = fv.difference(&env_vars).copied().collect();
        Scheme { vars, ty }
    }

    // --- inference ---
    fn peel_fun(&self, ty: &Ty, n: usize) -> (Vec<Ty>, Ty) {
        let mut params = Vec::new();
        let mut cur = self.resolve(ty);
        for _ in 0..n {
            match cur {
                Ty::Fun(a, b) => {
                    params.push(*a);
                    cur = self.resolve(&b);
                }
                other => {
                    cur = other;
                    break;
                }
            }
        }
        (params, cur)
    }

    fn infer_func(&mut self, env: &mut Env, f: &Func, expected: Option<&Ty>) -> Ty {
        let mut result: Option<Ty> = None;
        for clause in &f.clauses {
            let t = self.infer_clause(env, clause, expected);
            match &result {
                None => result = Some(t),
                Some(r) => {
                    self.unify(r, &t, clause.span);
                }
            }
        }
        result.unwrap_or_else(|| self.fresh())
    }

    fn infer_clause(&mut self, env: &mut Env, clause: &Clause, expected: Option<&Ty>) -> Ty {
        let mark = env.mark();
        let local = env;
        let n = clause.pats.len();
        let (exp_params, exp_result) = match expected {
            Some(t) => {
                let (p, r) = self.peel_fun(t, n);
                (p, Some(r))
            }
            None => (Vec::new(), None),
        };
        let mut params = Vec::new();
        for (i, p) in clause.pats.iter().enumerate() {
            let pt = self.infer_pat(local, p);
            if let Some(ep) = exp_params.get(i) {
                self.unify(&pt, ep, clause.span);
            }
            params.push(pt);
        }
        // where: a group of bindings with generalization
        self.infer_group(local, &clause.wher, true);
        let body_ty = match &clause.body {
            Body::Plain(e) => self.infer_expr(local, e),
            Body::Guarded(arms) => {
                let mut rty: Option<Ty> = None;
                for (g, r) in arms {
                    let gt = self.infer_expr(local, g);
                    self.unify(&gt, &Ty::Con("Bool".into(), vec![]), g.span());
                    let rt = self.infer_expr(local, r);
                    match &rty {
                        None => rty = Some(rt),
                        Some(x) => {
                            self.unify(x, &rt, r.span());
                        }
                    }
                }
                rty.unwrap_or_else(|| self.fresh())
            }
        };
        local.restore(mark);
        if let Some(er) = &exp_result {
            self.unify(&body_ty, er, clause.span);
        }
        let mut ty = body_ty;
        for p in params.into_iter().rev() {
            ty = Ty::Fun(Box::new(p), Box::new(ty));
        }
        ty
    }

    fn infer_pat(&mut self, env: &mut Env, p: &Pat) -> Ty {
        match p {
            Pat::Wild(_) => self.fresh(),
            // Num-polymorphic literal pattern — like an `Expr::Int`, a fresh var
            // resolved at the end of inference to `Integer` (matched by bignum `==`)
            // or defaulted to `Int`. Lets `factorial 0 = 1` type at `Integer`.
            Pat::Int(_, span) => {
                let v = self.fresh();
                self.int_lit_vars.push((*span, v.clone()));
                self.int_lit_pat_spans.insert(*span);
                v
            }
            // Normally desugared to an `if`-chain before inference; typed here for
            // robustness (a string pattern constrains the scrutinee to String).
            Pat::Str(_, _) => Ty::Con("String".into(), vec![]),
            Pat::Var(n, _) => {
                let t = self.fresh();
                env.insert(n.clone(), mono(t.clone()));
                t
            }
            Pat::Con(name, args, span) => {
                // applied constructor: instantiates the constructor's type
                let cty = match env.get(name) {
                    Some(s) => self.instantiate(s),
                    None => return self.fresh(),
                };
                let mut result = cty;
                for a in args {
                    let at = self.infer_pat(env, a);
                    let r = self.fresh();
                    self.unify(&result, &Ty::Fun(Box::new(at), Box::new(r.clone())), *span);
                    result = r;
                }
                result
            }
            Pat::Tuple(ps, _) => Ty::Tuple(ps.iter().map(|p| self.infer_pat(env, p)).collect()),
        }
    }

    /// Infers a group of bindings (`let`/`where`) with generalization and adds them to `env`
    /// (the caller's scope undoes them).
    fn infer_group(&mut self, env: &mut Env, funcs: &[Func], is_where: bool) {
        if funcs.is_empty() {
            return;
        }
        // the number literals of this group's bodies are the entries pushed from here on
        let lit_mark = self.int_lit_vars.len();
        // monomorphic phase: each name gets a fresh var
        let mono_mark = env.mark();
        let mut vars = HashMap::default();
        for f in funcs {
            let v = self.fresh();
            vars.insert(f.name.clone(), v.clone());
            env.insert(f.name.clone(), mono(v));
        }
        for f in funcs {
            let t = self.infer_func(env, f, None);
            let v = vars[&f.name].clone();
            self.unify(&v, &t, f.span);
        }
        env.restore(mono_mark);
        // generalization phase: rebind with schemes closed over the outer env (every scheme is
        // computed before any is added, so each closes over the outer env alone)
        let mut out = Vec::new();
        for f in funcs {
            let t = self.apply(&vars[&f.name]);
            // `where`-group only: record the local's (monomorphic) type under its lifted
            // `parent$local` name (the same mangling the lowering uses), so a heap-returning
            // local gets a produce key in `fn_ret_ty`. `cur_fn` is the enclosing TOP-LEVEL
            // function throughout where-inference (only set per top-level decl), matching the
            // lowering's single-level `f.name${w.name}` key. `let`-groups (`is_where=false`)
            // are not lifted this way, so they are skipped.
            let mut scheme = self.generalize(env, &t);
            // Monomorphism restriction for number literals: a binding with no parameters
            // (`let n = 5`, `let a = newArray 3 [1]`) is a value computed once, so it has one
            // type. Generalizing it over its literal's type variable would let each use pick a
            // different numeric type for the same value (`n` as `Int` here, `Integer` there,
            // which ran with the wrong representation) or leave every use's type unfixed. The
            // uses decide its type instead, and a literal nothing fixes defaults to `Int`.
            if f.clauses.iter().all(|c| c.pats.is_empty()) && !scheme.vars.is_empty() {
                let mut lit_fv = HashSet::default();
                for (_, v) in &self.int_lit_vars[lit_mark..] {
                    free_vars(&self.apply(v), &mut lit_fv);
                }
                scheme.vars.retain(|q| !lit_fv.contains(q));
            }
            if is_where {
                let mangled = format!("{}${}", self.cur_fn, f.name);
                self.where_ret_tys.insert(mangled.clone(), t.clone());
                if !scheme.vars.is_empty() {
                    let mut key = scheme.vars.clone();
                    key.sort_unstable();
                    self.where_poly.insert(key, mangled);
                }
            }
            out.push((f.name.clone(), scheme));
        }
        for (n, scheme) in out {
            env.insert(n, scheme);
        }
    }

    fn infer_expr(&mut self, env: &mut Env, e: &Expr) -> Ty {
        match e {
            // Phase 1b: Num-polymorphic literal — a fresh var resolved at the end of
            // inference to `Integer` (→ rewritten `fromInt n`) or defaulted to `Int`.
            Expr::Int(_, span) => {
                let v = self.fresh();
                self.int_lit_vars.push((*span, v.clone()));
                v
            }
            Expr::Float(_, _) => Ty::Con("Float".into(), vec![]),
            Expr::Str(_, _) => Ty::Con("String".into(), vec![]),
            Expr::Var(n, span) => {
                let ty = match env.get(n) {
                    Some(s) => {
                        let (ty, map) = self.instantiate_map(s);
                        if !map.is_empty() {
                            let mut key = s.vars.clone();
                            key.sort_unstable();
                            if let Some(w) = self.where_poly.get(&key) {
                                self.where_insts.push((w.clone(), map.clone()));
                            }
                            self.fn_var_sites.push((
                                self.cur_fn.clone(),
                                n.clone(),
                                s.ty.clone(),
                                map.clone(),
                            ));
                            self.inst_uses.push((map, *span));
                            self.inst_sites.insert(*span, (n.clone(), ty.clone()));
                        }
                        ty
                    }
                    None => self.fresh(), // name not found: reported by check.rs
                };
                // an element put into an `Array` (AX0914, `heap_array_elems`)
                let elem_arg = match n.as_str() {
                    "newArray" => Some(1),
                    "setArray" => Some(2),
                    _ => None,
                };
                if let Some(i) = elem_arg {
                    if let Some(t) = nth_param(&ty, i) {
                        self.arr_elems.push((t, *span));
                    }
                }
                // …and one read out of it: a copy is made at the element's concrete type
                if n == "getArray" || n == "parFor" {
                    if let Some(Ty::Con(_, args)) = nth_param(&ty, 0) {
                        if let Some(t) = args.first() {
                            self.arr_elems.push((t.clone(), *span));
                        }
                    }
                }
                if self.record_var_tys {
                    self.var_use_tys.insert(*span, ty.clone());
                }
                // method use: collects the instance obligation over the type of the
                // dispatch parameter (resolved at the end).
                if let Some((class, Some(idx))) = self.method_meta.get(n).cloned() {
                    if let Some(dispatch) = nth_param(&ty, idx) {
                        self.obligations.push(Obl {
                            class,
                            method: n.clone(),
                            ty: dispatch,
                            span: *span,
                            scope: self.cur_constraints.clone(),
                            func: self.cur_fn.clone(),
                        });
                    }
                }
                // use of a constrained function: collects the specialization
                // obligation over the type of the constraint var. Only for
                // SINGLE-constraint functions — a multi-constraint one is
                // specialized only as an instance method (via the parametric-instance
                // arm over its whole type-arg vector), so a bare call here can't
                // determine the vector; leave it generic (interp handles it).
                if let Some(disp) = self
                    .constrained_meta
                    .get(n)
                    .filter(|m| m.len() == 1)
                    .map(|m| m[0].1.clone())
                {
                    match disp {
                        Some((i, path)) => {
                            // the dispatch type is the param (`a`) or, when nested, the type
                            // at the var's place inside it (`Maybe a`, `List (k, v)` → `k`)
                            let dispatch =
                                nth_param(&ty, i).and_then(|p| self.ty_at_path(&p, &path));
                            if let Some(d) = dispatch {
                                self.spec_obligations.push(SpecObl {
                                    target: n.clone(),
                                    ty: d,
                                    span: *span,
                                    func: self.cur_fn.clone(),
                                });
                            }
                        }
                        // constrained without a dispatch parameter → not capturable:
                        // the function that uses it cannot be specialized.
                        None => {
                            self.refs_unspec.insert(self.cur_fn.clone());
                        }
                    }
                }
                // a use of a function with several constraints: the type of each constraint's
                // variable here, specialized together once they are all concrete (discharge)
                if let Some(meta) = self
                    .constrained_meta
                    .get(n)
                    .filter(|m| m.len() > 1)
                    .cloned()
                {
                    let tys: Option<Vec<Ty>> = meta
                        .iter()
                        .map(|(_, d)| {
                            let (i, path) = d.as_ref()?;
                            let p = nth_param(&ty, *i)?;
                            self.ty_at_path(&p, path)
                        })
                        .collect();
                    if let Some(tys) = tys {
                        self.multi_spec_obligations.push((
                            n.clone(),
                            tys,
                            *span,
                            self.cur_fn.clone(),
                        ));
                    }
                }
                // use of a GENERIC-OWNING function (Phase B): collect the owning
                // specialization obligation over its owned `%1` parameter type.
                if let Some(owned) = self.owned_meta.get(n).cloned() {
                    for (i, vars) in owned {
                        let pt = if i == MULTI_INTERIOR {
                            self.interior_multi.get(n).and_then(|is| {
                                is.iter()
                                    .map(|j| nth_param(&ty, *j))
                                    .collect::<Option<Vec<_>>>()
                                    .map(Ty::Tuple)
                            })
                        } else {
                            nth_param(&ty, i)
                        };
                        if let Some(pt) = pt {
                            let interior = self.interior_params.contains(&(n.clone(), i));
                            self.own_obligations.push(OwnObl {
                                target: n.clone(),
                                vars,
                                param_ty: pt,
                                span: *span,
                                func: self.cur_fn.clone(),
                                interior,
                            });
                        }
                    }
                }
                if let Some((i, vars, owned)) = self.class_interior.get(n).cloned() {
                    if let Some(pt) = nth_param(&ty, i) {
                        self.class_interior_obls.push(OwnObl {
                            target: n.clone(),
                            vars,
                            param_ty: pt,
                            span: *span,
                            func: self.cur_fn.clone(),
                            interior: !owned,
                        });
                    }
                }
                ty
            }
            Expr::Con(n, s) => match env.get(n) {
                Some(sch) => {
                    let ty = self.instantiate(sch);
                    // Phase 4: record the constructor's return type.
                    // Walk the Fun chain to the final result type.
                    let mut ret = ty.clone();
                    while let Ty::Fun(_, body) = &ret {
                        ret = body.as_ref().clone();
                    }
                    self.con_ret_tys.insert(*s, ret);
                    self.note_con_span(*s);
                    ty
                }
                None => self.fresh(),
            },
            Expr::App(f, x, span) => {
                let tf = self.infer_expr(env, f);
                let tx = self.infer_expr(env, x);
                // Session payloads: a native session task frees a received heap value and copies
                // an unowned one it sends, so both ends need the value's type. `send c v` records
                // it at `v`'s span (an App span there already holds the same type), `recv c` at the
                // `recv` name's span — spans no other entry of this map uses.
                if let Expr::App(g, _, _) = &**f {
                    if matches!(&**g, Expr::Var(n, _) if n == "send") {
                        self.call_ret_tys.insert(x.span(), tx.clone());
                    }
                }
                let r = self.fresh();
                if let Expr::Var(n, vs) = &**f {
                    if n == "recv" {
                        let (p, q) = (self.fresh(), self.fresh());
                        self.unify(&r, &Ty::Tuple(vec![p.clone(), q]), *span);
                        self.call_ret_tys.insert(*vs, p);
                    }
                }
                self.unify(&tf, &Ty::Fun(Box::new(tx), Box::new(r.clone())), *span);
                // Phase 4: record constructor return types for MakeCon lowering
                if let Expr::Con(n, _s) = &**f {
                    if self.cons.contains_key(n) {
                        self.con_ret_tys.insert(*span, r.clone());
                        self.note_con_span(*span);
                    }
                }
                // The `Array T` of each saturated `newArray`/`getArray`/`setArray` call, by the
                // WHOLE call's span (the one the lowering sees): at a heap element type `T` the
                // operation copies elements in and out and frees the ones it replaces.
                {
                    let mut head: &Expr = f;
                    let mut n_args = 1;
                    while let Expr::App(g, _, _) = head {
                        head = g;
                        n_args += 1;
                    }
                    if let Expr::Var(n, _) = head {
                        match (n.as_str(), n_args) {
                            ("newArray", 2) | ("setArray", 3) | ("parFor", 2) => {
                                self.array_ret_tys.insert(*span, r.clone());
                            }
                            ("getArray", 2) => {
                                self.array_ret_tys
                                    .insert(*span, Ty::Con("Array".into(), vec![r.clone()]));
                            }
                            _ => {}
                        }
                    }
                }
                // Phase 4: record every application's result type; at resolution the
                // ones that are concrete parametric heap types become the drop key of
                // a call/rtcall-bound local (partial-application arrows resolve to a
                // function type and are dropped by `ty_to_ast`/`mono_key`).
                self.call_ret_tys.insert(*span, r.clone());
                // (a clone moves it to give it its own type; not an array builtin's, whose span
                // also keys its `Array T`)
                if !self.array_ret_tys.contains_key(span) {
                    self.note_con_span(*span);
                }
                r
            }
            Expr::BinOp(op, l, r, span) => {
                // in the prelude a bitwise operator is the built-in one, whatever the program
                // defines under that name (`desugar_user_operators` leaves it a `BinOp` there)
                let in_prelude =
                    span.0 / crate::diag::CLONE_SPAN_STRIDE == crate::diag::PRELUDE_SPAN_BAND;
                let top = if in_prelude && crate::core::is_bitwise_op(op) {
                    let int = || Ty::Con("Int".into(), vec![]);
                    Ty::Fun(
                        Box::new(int()),
                        Box::new(Ty::Fun(Box::new(int()), Box::new(int()))),
                    )
                } else {
                    match env.get(op) {
                        Some(s) => self.instantiate(s),
                        None => self.fresh(),
                    }
                };
                // method use (built-in `Num` operator, or a user infix method):
                // collect the instance obligation over the dispatch operand type,
                // resolved at the end (`discharge_obligations`).
                if let Some((class, Some(idx))) = self.method_meta.get(op).cloned() {
                    if let Some(dispatch) = nth_param(&top, idx) {
                        self.obligations.push(Obl {
                            class,
                            method: op.clone(),
                            ty: dispatch,
                            span: *span,
                            scope: self.cur_constraints.clone(),
                            func: self.cur_fn.clone(),
                        });
                    }
                }
                let tl = self.infer_expr(env, l);
                let tr = self.infer_expr(env, r);
                let res = self.fresh();
                let want = Ty::Fun(
                    Box::new(tl),
                    Box::new(Ty::Fun(Box::new(tr), Box::new(res.clone()))),
                );
                self.unify(&top, &want, *span);
                // polymorphic `++`: record the operand type so a `String` use is
                // later rewritten to native `strAppend` (see `discharge`).
                if op == "++" {
                    self.concat_uses
                        .push((self.cur_fn.clone(), *span, res.clone()));
                    // …and its result type, as an application's: a list `++` lowers to a call
                    // of `append`, whose own result type (`List a`) cannot free the elements
                    self.call_ret_tys.insert(*span, res.clone());
                    self.note_con_span(*span);
                }
                res
            }
            Expr::If(c, t, el, span) => {
                let tc = self.infer_expr(env, c);
                self.unify(&tc, &Ty::Con("Bool".into(), vec![]), c.span());
                let tt = self.infer_expr(env, t);
                let te = self.infer_expr(env, el);
                self.unify(&tt, &te, *span);
                tt
            }
            Expr::Let(binds, body, _) => {
                let mark = env.mark();
                self.infer_group(env, binds, false);
                let t = self.infer_expr(env, body);
                env.restore(mark);
                t
            }
            Expr::Case(scrut, arms, span) => {
                let ts = self.infer_expr(env, scrut);
                let mut rty: Option<Ty> = None;
                // the arms an or-pattern expanded to share one body (the same span) and bind the
                // same names: a variable has ONE type across them, or the body's span-keyed types
                // would disagree. (Desugared code reuses a span too — `<-!`'s `Right x -> rest` and
                // `Left $bindErr -> Left $bindErr` — but never with the same variables.)
                let mut or_binders: HashMap<OrArmKey, Vec<(String, Ty)>> = HashMap::default();
                for (pat, body) in arms {
                    let mark = env.mark();
                    let local = &mut *env;
                    let tp = self.infer_pat(local, pat);
                    self.unify(&tp, &ts, *span);
                    let mut names = std::collections::BTreeSet::new();
                    crate::ast::pat_vars(pat, &mut names);
                    let bound: Vec<(String, Ty)> = names
                        .into_iter()
                        .filter_map(|n| local.get(&n).map(|sc| (n, sc.ty.clone())))
                        .collect();
                    let key = (body.span(), bound.iter().map(|(n, _)| n.clone()).collect());
                    match or_binders.get(&key) {
                        // (both lists are sorted by name: `pat_vars` collects into a BTreeSet)
                        Some(first) => {
                            for ((_, a), (_, b)) in first.clone().iter().zip(&bound) {
                                self.unify(a, b, pat.span());
                            }
                        }
                        None if !bound.is_empty() => {
                            or_binders.insert(key, bound);
                        }
                        None => {}
                    }
                    let tb = self.infer_expr(local, body);
                    local.restore(mark);
                    match &rty {
                        None => rty = Some(tb),
                        Some(x) => {
                            self.unify(x, &tb, body.span());
                        }
                    }
                }
                // deferred exhaustiveness check (needs the resolved scrutinee type).
                self.case_uses
                    .push((ts, arms.iter().map(|(p, _)| p.clone()).collect(), *span));
                rty.unwrap_or_else(|| self.fresh())
            }
            Expr::Tuple(es, span) => {
                let t = Ty::Tuple(es.iter().map(|e| self.infer_expr(env, e)).collect());
                // Recorded like a constructor's result: the lowering keys a tuple temporary's
                // drop by it, so a caller that owns the tuple deep-drops its heap components. A
                // component variable nothing constrains (`let y = (Nothing, 1)`, generalized to
                // `(Maybe a, Int)`) has no values, so it defaults like a constructor's: without
                // a concrete key the tuple was freed as a bare shell and refused as a leak.
                self.con_ret_tys.insert(*span, t.clone());
                self.note_con_span(*span);
                t
            }
            Expr::RecordCon(con, assigns, span) => {
                let (tyname, fields) = match self.cons.get(con) {
                    Some(x) => x.clone(),
                    None => return self.fresh(),
                };
                for (fname, fexpr) in assigns {
                    let fe = self.infer_expr(env, fexpr);
                    if let Some((_, ft)) = fields.iter().find(|(n, _)| n == fname) {
                        self.unify(&fe, ft, *span);
                    } else {
                        self.err_no_field(fname, &tyname, *span);
                    }
                }
                let ty = Ty::Con(tyname, vec![]);
                // Phase 4: record record-constructor return type
                self.con_ret_tys.insert(*span, ty.clone());
                self.note_con_span(*span);
                ty
            }
            Expr::RecordUpd(base, assigns, span) => {
                let tb = self.infer_expr(env, base);
                let mut resolved = self.apply(&tb);
                // a base whose type is not known yet (a lambda's parameter, a field read of one)
                // is the record that has the first field updated — when that is a record with no
                // type parameters, so its field types are concrete
                if let (Ty::Var(_), Some((first, _))) = (&resolved, assigns.first()) {
                    let owner = self
                        .records
                        .iter()
                        .filter(|(_, fs)| fs.iter().any(|(n, _)| n == first))
                        .map(|(t, fs)| (t.clone(), fs.clone()))
                        .collect::<Vec<_>>();
                    if let [(t, fs)] = owner.as_slice() {
                        let mut vs = Vec::new();
                        for (_, ft) in fs {
                            free_ty_vars(ft, &mut vs);
                        }
                        if vs.is_empty() {
                            let rt = Ty::Con(t.clone(), vec![]);
                            self.unify(&tb, &rt, *span);
                            resolved = self.apply(&tb);
                        }
                    }
                }
                if let Ty::Con(tyname, _) = &resolved {
                    if let Some(fields) = self.records.get(tyname).cloned() {
                        for (fname, fexpr) in assigns {
                            let fe = self.infer_expr(env, fexpr);
                            if let Some((_, ft)) = fields.iter().find(|(n, _)| n == fname) {
                                self.unify(&fe, ft, *span);
                            } else {
                                // `c { x = 5 }` with `x` a field of another record wrote `5` into
                                // whatever slot `x` has there
                                self.err_no_field(fname, tyname, *span);
                            }
                        }
                    } else {
                        let tyname = tyname.clone();
                        for (fname, fexpr) in assigns {
                            self.infer_expr(env, fexpr);
                            self.err_no_field(fname, &tyname, *span);
                        }
                    }
                } else if !matches!(resolved, Ty::Var(_)) {
                    let shown = show_ty(&resolved);
                    for (fname, fexpr) in assigns {
                        self.infer_expr(env, fexpr);
                        self.err_no_field(fname, &shown, *span);
                    }
                } else {
                    // base still unknown: only infers the fields
                    for (_, fexpr) in assigns {
                        self.infer_expr(env, fexpr);
                    }
                }
                tb
            }
            Expr::Lam(pats, body, lspan) => {
                self.lams_of
                    .entry(self.cur_fn.clone())
                    .or_default()
                    .push(*lspan);
                let mark = env.mark();
                let params: Vec<Ty> = pats.iter().map(|p| self.infer_pat(env, p)).collect();
                // closure-linearity: record each param's type by its `Pat::Var` span so
                // the lifted lambda can key its owned heap params for reclamation.
                // (a constructor or tuple pattern by its own span: the native lowering takes it
                // apart in the body, from a parameter of that span — `core::eta_expand`)
                for (p, t) in pats.iter().zip(&params) {
                    if let Pat::Var(_, sp) | Pat::Con(_, _, sp) | Pat::Tuple(_, sp) = p {
                        self.lam_param_tys.insert(*sp, t.clone());
                        self.lam_params_of
                            .entry(self.cur_fn.clone())
                            .or_default()
                            .push(*sp);
                    }
                }
                let mut ty = self.infer_expr(env, body);
                env.restore(mark);
                for p in params.into_iter().rev() {
                    ty = Ty::Fun(Box::new(p), Box::new(ty));
                }
                // closure-argument linearity: record the whole lambda type by its own span, so a
                // capturing lambda can be lifted to a concretely-signed top-level function.
                self.lam_full_tys.insert(*lspan, ty.clone());
                ty
            }
        }
    }
}

fn mono(ty: Ty) -> Scheme {
    Scheme { vars: vec![], ty }
}

fn collect_sig_vars(t: &Ty, out: &mut Vec<u32>) {
    match t {
        Ty::Var(v) => {
            if *v >= 1_000_000 && !out.contains(v) {
                out.push(*v);
            }
        }
        Ty::Con(_, args) => args.iter().for_each(|a| collect_sig_vars(a, out)),
        Ty::Fun(a, b) => {
            collect_sig_vars(a, out);
            collect_sig_vars(b, out);
        }
        Ty::Tuple(ts) => ts.iter().for_each(|a| collect_sig_vars(a, out)),
    }
}

fn rename_vars(t: &Ty, map: &HashMap<u32, u32>) -> Ty {
    match t {
        Ty::Var(v) => Ty::Var(*map.get(v).unwrap_or(v)),
        Ty::Con(n, args) => Ty::Con(
            n.clone(),
            args.iter().map(|a| rename_vars(a, map)).collect(),
        ),
        Ty::Fun(a, b) => Ty::Fun(Box::new(rename_vars(a, map)), Box::new(rename_vars(b, map))),
        Ty::Tuple(ts) => Ty::Tuple(ts.iter().map(|a| rename_vars(a, map)).collect()),
    }
}

fn free_vars(t: &Ty, out: &mut HashSet<u32>) {
    match t {
        Ty::Var(v) => {
            out.insert(*v);
        }
        Ty::Con(_, args) => args.iter().for_each(|a| free_vars(a, out)),
        Ty::Fun(a, b) => {
            free_vars(a, out);
            free_vars(b, out);
        }
        Ty::Tuple(ts) => ts.iter().for_each(|a| free_vars(a, out)),
    }
}

fn show_ty(t: &Ty) -> String {
    match t {
        Ty::Var(v) => format!("?{v}"),
        Ty::Con(n, args) if args.is_empty() => n.clone(),
        Ty::Con(n, args) => {
            let inner: Vec<String> = args.iter().map(show_ty).collect();
            format!("{n} {}", inner.join(" "))
        }
        Ty::Fun(a, b) => format!("{} -> {}", show_ty_atom(a), show_ty(b)),
        Ty::Tuple(ts) => {
            let inner: Vec<String> = ts.iter().map(show_ty).collect();
            format!("({})", inner.join(", "))
        }
    }
}

fn show_ty_atom(t: &Ty) -> String {
    match t {
        Ty::Fun(_, _) => format!("({})", show_ty(t)),
        _ => show_ty(t),
    }
}
