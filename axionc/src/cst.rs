//! Lossless concrete syntax tree (§8), built on [`rowan`] — **Stage 2**.
//!
//! A *lossless* green tree (every byte of source, including whitespace and
//! comments, is a leaf — it round-trips exactly) that is now **grammar-structured**:
//! top-level declaration nodes (split at column-1 boundaries, the layout rule) with
//! nested expression and pattern nodes, plus ERROR nodes over regions the parser
//! could not parse (from declaration-level recovery). Regions the current parser
//! keeps opaque — type signatures, `data`/`class` internals — stay as flat token
//! runs inside their declaration; structuring those (and intra-declaration error
//! recovery) is a later refinement.
//!
//! To avoid a second, divergent parser, the structure is derived from the AST that
//! the proven recursive-descent parser already produces: the AST's spans
//! (`Expr`/`Pat`/`Clause`) drive where nodes open and close, while every source
//! token is still emitted as a leaf, so losslessness holds by construction.
//!
//! Still additive: the analysis pipeline runs on `ast::Module`; the CST does not
//! drive checking yet (that flip is Stage 3).

use rowan::{GreenNodeBuilder, Language};

use crate::ast::{desugar_bind, BindKind, Body, Clause, Expr, Func, Pat, Span};
use crate::layout::{self, LSpanned, LTok};
use crate::lexer::{lex, LineMap, Spanned, Tok};

/// Node and token kinds of the Axión CST.
#[derive(Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash)]
#[repr(u16)]
#[allow(non_camel_case_types, missing_docs)] // the variant names are self-documenting
pub enum SyntaxKind {
    // --- trivia + tokens ---
    WHITESPACE = 0,
    COMMENT,
    IDENT,
    CONID,
    KEYWORD,
    LITERAL,
    PUNCT,
    // --- nodes ---
    MODULE,
    DECL,
    ERROR,
    // expression nodes
    LITERAL_EXPR,
    NAME_EXPR,
    APP_EXPR,
    BINOP_EXPR,
    IF_EXPR,
    LET_EXPR,
    CASE_EXPR,
    LAMBDA_EXPR,
    TUPLE_EXPR,
    RECORD_EXPR,
    PAREN_EXPR,
    LIST_EXPR,
    SECTION_EXPR,
    DO_EXPR,
    BIND_STMT,
    EXPR_STMT,
    LET_STMT,
    // pattern nodes
    WILD_PAT,
    VAR_PAT,
    LIT_PAT,
    CON_PAT,
    TUPLE_PAT,
    // type nodes
    TYPE_CON,
    TYPE_VAR,
    TYPE_APP,
    TYPE_ARROW,
    TYPE_TUPLE,
    TYPE_UNIT,
    // declaration nodes
    SIG,
    FUN_CLAUSE,
    GUARD,
    WHERE,
    CONSTRAINT,
    DATA_DECL,
    CON_DECL,
    FIELD,
    CLASS_DECL,
    METHOD_SIG,
    INSTANCE_DECL,
    FOREIGN_DECL,
    IMPORT_DECL,
    MODULE_HEADER,
    // a user-defined symbolic operator token (`<+>`, `|>`, …) — distinct from PUNCT so
    // it can name a function in a `(<+>) x y = …` definition head. Appended last to keep
    // the `repr(u16)` discriminants (and the `KINDS` table) stable.
    OPER,
    // a fixity declaration node (`infixl 6 <+>`) — structurally represented but dropped by
    // `lower_module` (fixities are pre-scanned into the fixity table). Appended last.
    FIXITY_DECL,
    // a `borrow <buf> as <p> in <body>` FFI scope (§18) — lowered to `let`/`case` via
    // `ast::desugar_borrow`. Appended last to keep the `repr(u16)` discriminants / `KINDS` stable.
    BORROW_EXPR,
    // a `foreign struct Name { f :: T, … }` declaration (§18). Appended last (stable discriminants).
    FOREIGN_STRUCT,
    // a `foreign enum Name { M = v, … }` declaration (§18). Appended last (stable discriminants).
    FOREIGN_ENUM,
    // one alternative of a `case` block (`pat -> body`), wrapping its pattern + body so the formatter
    // sees alternative boundaries (the layout tokens that delimited them are consumed during the
    // parse). Lowered inside the `CASE_EXPR` arm, never on its own. Appended last (stable discriminants).
    CASE_ALT,
    // an or-pattern `p1 | p2 | …` (a `case` arm, or inside parentheses there): expanded by the
    // lowering into one arm per alternative. Appended last (stable discriminants).
    OR_PAT,
    // a named parameter `a:Array Int` in a top-level signature (`refine.rs`). Appended last.
    TYPE_NAMED,
    // a refined type `{i:Int | 0 <= i}` in a top-level signature (`refine.rs`). Appended last.
    TYPE_REFINE,
}

use SyntaxKind::{
    APP_EXPR, BIND_STMT, BINOP_EXPR, BORROW_EXPR, CASE_ALT, CASE_EXPR, CLASS_DECL, COMMENT, CONID,
    CONSTRAINT, CON_DECL, CON_PAT, DATA_DECL, DECL, DO_EXPR, ERROR, EXPR_STMT, FIELD, FIXITY_DECL,
    FOREIGN_DECL, FOREIGN_ENUM, FOREIGN_STRUCT, FUN_CLAUSE, GUARD, IDENT, IF_EXPR, IMPORT_DECL,
    INSTANCE_DECL, KEYWORD, LAMBDA_EXPR, LET_EXPR, LET_STMT, LIST_EXPR, LITERAL, LITERAL_EXPR,
    LIT_PAT, METHOD_SIG, MODULE, MODULE_HEADER, NAME_EXPR, OPER, OR_PAT, PAREN_EXPR, PUNCT,
    RECORD_EXPR, SECTION_EXPR, SIG, TUPLE_EXPR, TUPLE_PAT, TYPE_APP, TYPE_ARROW, TYPE_CON,
    TYPE_NAMED, TYPE_REFINE, TYPE_TUPLE, TYPE_UNIT, TYPE_VAR, VAR_PAT, WHERE, WHITESPACE, WILD_PAT,
};

impl From<SyntaxKind> for rowan::SyntaxKind {
    fn from(k: SyntaxKind) -> Self {
        rowan::SyntaxKind(k as u16)
    }
}

/// The rowan [`Language`] binding for Axión.
#[derive(Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub enum AxionLang {}

impl Language for AxionLang {
    type Kind = SyntaxKind;

    fn kind_from_raw(raw: rowan::SyntaxKind) -> SyntaxKind {
        // Safe: kinds are a small contiguous `repr(u16)` enum and every tree we
        // build uses `kind_to_raw`, so the raw value is always in range.
        const KINDS: &[SyntaxKind] = &[
            WHITESPACE,
            COMMENT,
            IDENT,
            CONID,
            KEYWORD,
            LITERAL,
            PUNCT,
            MODULE,
            DECL,
            ERROR,
            LITERAL_EXPR,
            NAME_EXPR,
            APP_EXPR,
            BINOP_EXPR,
            IF_EXPR,
            LET_EXPR,
            CASE_EXPR,
            LAMBDA_EXPR,
            TUPLE_EXPR,
            RECORD_EXPR,
            PAREN_EXPR,
            LIST_EXPR,
            SECTION_EXPR,
            DO_EXPR,
            BIND_STMT,
            EXPR_STMT,
            LET_STMT,
            WILD_PAT,
            VAR_PAT,
            LIT_PAT,
            CON_PAT,
            TUPLE_PAT,
            TYPE_CON,
            TYPE_VAR,
            TYPE_APP,
            TYPE_ARROW,
            TYPE_TUPLE,
            TYPE_UNIT,
            SIG,
            FUN_CLAUSE,
            GUARD,
            WHERE,
            CONSTRAINT,
            DATA_DECL,
            CON_DECL,
            FIELD,
            CLASS_DECL,
            METHOD_SIG,
            INSTANCE_DECL,
            FOREIGN_DECL,
            IMPORT_DECL,
            MODULE_HEADER,
            OPER,
            FIXITY_DECL,
            BORROW_EXPR,
            FOREIGN_STRUCT,
            FOREIGN_ENUM,
            CASE_ALT,
            OR_PAT,
            TYPE_NAMED,
            TYPE_REFINE,
        ];
        KINDS.get(raw.0 as usize).copied().unwrap_or(ERROR)
    }

    fn kind_to_raw(kind: SyntaxKind) -> rowan::SyntaxKind {
        kind.into()
    }
}

/// A typed syntax node over the Axión CST.
pub type SyntaxNode = rowan::SyntaxNode<AxionLang>;

/// Is the token a `do`-bind arrow — `<-` (IO), `<-?` (Maybe), or `<-!` (Either)?
/// `<-?`/`<-!` are single `Op` tokens (the lexer's maximal munch).
fn is_bind_arrow(t: Option<&Tok>) -> bool {
    matches!(t, Some(Tok::LArrow)) || matches!(t, Some(Tok::Op(s)) if s == "<-?" || s == "<-!")
}

/// The `BindKind` of a `BIND_STMT` node, read off its bind-arrow token.
fn bind_kind_of(node: &SyntaxNode) -> BindKind {
    for el in node.children_with_tokens() {
        if let Some(t) = el.as_token() {
            match t.text() {
                "<-?" => return BindKind::Maybe,
                "<-!" => return BindKind::Either,
                "<-" => return BindKind::Io,
                _ => {}
            }
        }
    }
    BindKind::Io
}

/// The CST token kind of a lexer token.
fn token_kind(t: &Tok) -> SyntaxKind {
    match t {
        Tok::VarId(_) => IDENT,
        Tok::ConId(_) => CONID,
        // Symbolic operators, plus the arithmetic built-ins that are overloadable method names
        // (`(+)`/`(-)`/`(*)`; `/` is already an `Op`). OPER so the clause/sig name-finders pick a
        // parenthesized operator as the declared name — e.g. `instance Num T where (+) a b = …`.
        Tok::Op(_) | Tok::Plus | Tok::Minus | Tok::Star => OPER,
        Tok::Int(_) | Tok::Float(_) | Tok::Str(_) => LITERAL,
        Tok::Where
        | Tok::Let
        | Tok::In
        | Tok::Of
        | Tok::If
        | Tok::Then
        | Tok::Else
        | Tok::Case
        | Tok::Data
        | Tok::Do
        | Tok::Foreign
        | Tok::Class
        | Tok::Instance
        | Tok::Module
        | Tok::Import
        | Tok::Qualified
        | Tok::As
        | Tok::Borrow => KEYWORD,
        _ => PUNCT,
    }
}

// --- outline: the structure to overlay on the token stream, from the AST ---

struct Outline {
    kind: SyntaxKind,
    span: Span,
    children: Vec<Outline>,
}

fn pat_span(p: &Pat) -> Span {
    match p {
        Pat::Wild(s)
        | Pat::Var(_, s)
        | Pat::Int(_, s)
        | Pat::Str(_, s)
        | Pat::Con(_, _, s)
        | Pat::Tuple(_, s) => *s,
    }
}

fn pat_outline(p: &Pat) -> Outline {
    let (kind, children) = match p {
        Pat::Wild(_) => (WILD_PAT, vec![]),
        Pat::Var(_, _) => (VAR_PAT, vec![]),
        Pat::Int(_, _) | Pat::Str(_, _) => (LIT_PAT, vec![]),
        // `()` is a childless tuple in the tree
        Pat::Con(c, ps, _) if c == "()" && ps.is_empty() => (TUPLE_PAT, vec![]),
        Pat::Con(_, ps, _) => (CON_PAT, ps.iter().map(pat_outline).collect()),
        Pat::Tuple(ps, _) => (TUPLE_PAT, ps.iter().map(pat_outline).collect()),
    };
    Outline {
        kind,
        span: pat_span(p),
        children,
    }
}

fn expr_outline(e: &Expr) -> Outline {
    let (kind, children) = match e {
        Expr::Int(..) | Expr::Float(..) | Expr::Str(..) => (LITERAL_EXPR, vec![]),
        // `()` is a childless tuple in the tree
        Expr::Con(c, _) if c == "()" => (TUPLE_EXPR, vec![]),
        Expr::Var(..) | Expr::Con(..) => (NAME_EXPR, vec![]),
        Expr::App(f, a, _) => (APP_EXPR, vec![expr_outline(f), expr_outline(a)]),
        Expr::BinOp(_, l, r, _) => (BINOP_EXPR, vec![expr_outline(l), expr_outline(r)]),
        Expr::If(c, t, e, _) => (
            IF_EXPR,
            vec![expr_outline(c), expr_outline(t), expr_outline(e)],
        ),
        Expr::Let(funcs, body, _) => {
            let mut kids: Vec<Outline> = funcs.iter().flat_map(clause_outlines).collect();
            kids.push(expr_outline(body));
            (LET_EXPR, kids)
        }
        Expr::Case(scrut, arms, _) => {
            let mut kids = vec![expr_outline(scrut)];
            let mut prev: Option<Span> = None;
            for (p, e) in arms {
                // the arms an or-pattern expanded to share one body (same span): outline it once
                if prev == Some(e.span()) {
                    continue;
                }
                prev = Some(e.span());
                kids.push(pat_outline(p));
                kids.push(expr_outline(e));
            }
            (CASE_EXPR, kids)
        }
        Expr::Tuple(es, _) => (TUPLE_EXPR, es.iter().map(expr_outline).collect()),
        Expr::RecordCon(_, fields, _) => (
            RECORD_EXPR,
            fields.iter().map(|(_, e)| expr_outline(e)).collect(),
        ),
        Expr::RecordUpd(base, fields, _) => {
            let mut kids = vec![expr_outline(base)];
            kids.extend(fields.iter().map(|(_, e)| expr_outline(e)));
            (RECORD_EXPR, kids)
        }
        Expr::Lam(pats, body, _) => {
            let mut kids: Vec<Outline> = pats.iter().map(pat_outline).collect();
            kids.push(expr_outline(body));
            (LAMBDA_EXPR, kids)
        }
    };
    Outline {
        kind,
        span: e.span(),
        children,
    }
}

/// The structured children a clause contributes (its parameter patterns, its body
/// expressions, and its `where` bindings), sorted by start offset.
fn clause_children(c: &Clause) -> Vec<Outline> {
    let mut kids: Vec<Outline> = c.pats.iter().map(pat_outline).collect();
    match &c.body {
        Body::Plain(e) => kids.push(expr_outline(e)),
        Body::Guarded(arms) => {
            for (g, r) in arms {
                kids.push(expr_outline(g));
                kids.push(expr_outline(r));
            }
        }
    }
    for w in &c.wher {
        kids.extend(clause_outlines(w));
    }
    kids.sort_by_key(|o| o.span.0);
    kids
}

/// One outline per clause of `f` (a `where`/`let` binding may have several).
fn clause_outlines(f: &Func) -> Vec<Outline> {
    f.clauses
        .iter()
        .map(|c| Outline {
            kind: DECL,
            span: c.span,
            children: clause_children(c),
        })
        .collect()
}

// --- emitter: walk tokens, weaving trivia, applying the outline ---

struct Emitter<'a> {
    src: &'a str,
    toks: &'a [Spanned],
    ti: usize,
    cursor: usize,
    b: GreenNodeBuilder<'static>,
}

impl Emitter<'_> {
    /// Emit tokens (and the trivia before them) until the cursor reaches `target`.
    /// Node boundaries come from token spans, so `target` always lands on a token
    /// edge — no token is ever split.
    fn emit_up_to(&mut self, target: usize) {
        if target <= self.cursor {
            return;
        }
        while self.ti < self.toks.len() && self.toks[self.ti].start < target {
            let t = &self.toks[self.ti];
            if t.start > self.cursor {
                self.trivia(t.start);
            }
            let text = self.src.get(t.start..t.end).unwrap_or("");
            self.b.token(token_kind(&t.tok).into(), text);
            self.cursor = t.end;
            self.ti += 1;
        }
        if self.cursor < target {
            self.trivia(target);
        }
    }

    /// Emit the inter-token run `[cursor, to)` as a single trivia leaf.
    fn trivia(&mut self, to: usize) {
        let text = self.src.get(self.cursor..to).unwrap_or("");
        if !text.is_empty() {
            let kind = if text.contains("--") {
                COMMENT
            } else {
                WHITESPACE
            };
            self.b.token(kind.into(), text);
        }
        self.cursor = to;
    }

    fn build_outline(&mut self, o: &Outline) {
        self.emit_up_to(o.span.0);
        self.b.start_node(o.kind.into());
        for c in &o.children {
            self.build_outline(c);
        }
        self.emit_up_to(o.span.1);
        self.b.finish_node();
    }
}

/// Build the grammar-structured, lossless CST of `src`.
pub fn build_cst(src: &str) -> SyntaxNode {
    // Recovering lex: a stray illegal character is skipped (it lands in trivia) rather
    // than clearing the whole token stream, so editor features survive it.
    let (toks, _lex_errs) = crate::lexer::lex_recover(src);
    let lines = LineMap::new(src);

    // Parse (with declaration-level recovery) to drive the structure.
    let ltokens = crate::layout::layout(&toks, &lines);
    let (module, errors) = crate::parser::parse_module_resilient(&ltokens);

    // Top-level nodes: one DECL per column-1 declaration, ordered by source. Each
    // gets the clause outlines whose span falls inside it, plus an ERROR wrap for a
    // declaration the parser could not parse (a recovered error span).
    let ranges = decl_ranges(&toks, &lines, src.len());
    let mut top: Vec<Outline> = ranges
        .iter()
        .map(|&(lo, hi)| Outline {
            kind: DECL,
            span: (lo, hi),
            children: Vec::new(),
        })
        .collect();

    // Attach each clause's structured children to the DECL that contains it.
    for f in &module.funcs {
        for c in &f.clauses {
            if let Some(o) = top.iter_mut().find(|o| contains(o.span, c.span.0)) {
                o.children.extend(clause_children(c));
            }
        }
    }
    for o in &mut top {
        o.children.sort_by_key(|c| c.span.0);
    }
    // Mark recovered-error regions: the DECL a parse-error span points into becomes
    // an ERROR node (the parser skipped it, so it has no structured children).
    for e in &errors {
        if let Some(span) = e.labels.first().map(|l| (l.start, l.end)) {
            if let Some(o) = top.iter_mut().find(|o| contains(o.span, span.0)) {
                o.kind = ERROR;
            }
        }
    }

    let mut em = Emitter {
        src,
        toks: &toks,
        ti: 0,
        cursor: 0,
        b: GreenNodeBuilder::new(),
    };
    em.b.start_node(MODULE.into());
    for o in &top {
        em.build_outline(o);
    }
    em.emit_up_to(src.len());
    em.b.finish_node();
    SyntaxNode::new_root(em.b.finish())
}

fn contains(range: Span, point: usize) -> bool {
    range.0 <= point && point < range.1
}

/// Column-1 top-level declaration ranges: `[start_i, start_{i+1})`, last to EOF.
/// Leading trivia before the first declaration is left under `MODULE`.
fn decl_ranges(toks: &[Spanned], lines: &LineMap, end: usize) -> Vec<(usize, usize)> {
    let starts: Vec<usize> = toks
        .iter()
        .filter(|t| lines.pos(t.start).1 == 1)
        .map(|t| t.start)
        .collect();
    let mut ranges = Vec::with_capacity(starts.len());
    for (i, &lo) in starts.iter().enumerate() {
        let hi = starts.get(i + 1).copied().unwrap_or(end);
        ranges.push((lo, hi));
    }
    ranges
}

/// Top-level declarations as `(name, text-range)` — the first identifier of each
/// declaration node names it. Powers editor document symbols / outline.
pub fn document_symbols(root: &SyntaxNode) -> Vec<(String, rowan::TextRange)> {
    root.children()
        .filter(|n| matches!(n.kind(), DECL | ERROR))
        .filter_map(|decl| {
            let name = decl
                .children_with_tokens()
                .filter_map(|el| el.into_token())
                .find(|t| matches!(t.kind(), IDENT | CONID))
                .map(|t| t.text().to_string())?;
            Some((name, decl.text_range()))
        })
        .collect()
}

/// Every occurrence of the identifier/constructor `name` in the tree, as text ranges
/// — the candidate set for find-references / rename (filtered to one binding by the
/// caller's scope resolution).
pub fn name_occurrences(root: &SyntaxNode, name: &str) -> Vec<rowan::TextRange> {
    root.descendants_with_tokens()
        .filter_map(|el| el.into_token())
        .filter(|t| matches!(t.kind(), IDENT | CONID) && t.text() == name)
        .map(|t| t.text_range())
        .collect()
}

/// The token-driven CST of `src`, WITH intra-declaration recovery — malformed regions
/// become ERROR nodes and the surrounding declarations survive. Unlike [`build_cst`]
/// (AST-derived, so a broken clause loses its nested structure), this keeps a half-typed
/// declaration's binders as `VAR_PAT` nodes, so the editor can still see the locals in
/// scope while you type. Recovering lex means even a stray illegal character keeps the
/// buffer's structure (the bad byte survives in trivia).
pub fn parse_recover(src: &str) -> SyntaxNode {
    parse_module_cst(src).0
}

/// The names bound within the top-level declaration containing `offset`: every `VAR_PAT`
/// binder (parameters, lambda/`case`/`let` pattern variables) plus each clause name (the
/// function itself and its `let`/`where` bindings). An over-approximation of the locals
/// in scope — robust to a half-typed body, which the AST scope walker would drop — for
/// mid-edit completion (the client filters by the typed prefix). Walk over the recovered
/// token-driven CST ([`parse_recover`]).
pub fn binders_in_decl(root: &SyntaxNode, offset: usize) -> Vec<String> {
    let probe = |off: usize| -> Option<SyntaxNode> {
        let ts = rowan::TextSize::new(u32::try_from(off).unwrap_or(0));
        root.children()
            .find(|n| n.text_range().start() <= ts && ts <= n.text_range().end())
    };
    // Probe the cursor AND the character before it: after typing a hole, the cursor sits
    // in the following declaration's leading trivia, but the binders you want belong to
    // the one you were just editing — `offset - 1` still points into it.
    let mut decls: Vec<SyntaxNode> = Vec::new();
    for off in [Some(offset), offset.checked_sub(1)].into_iter().flatten() {
        if let Some(d) = probe(off) {
            if !decls.iter().any(|x| x.text_range() == d.text_range()) {
                decls.push(d);
            }
        }
    }
    let leading_ident = |n: &SyntaxNode| {
        n.children_with_tokens()
            .filter_map(|el| el.into_token())
            .find(|t| t.kind() == IDENT)
            .map(|t| t.text().to_string())
    };
    let mut out = Vec::new();
    for decl in &decls {
        for node in decl.descendants() {
            if matches!(node.kind(), VAR_PAT | FUN_CLAUSE) {
                if let Some(name) = leading_ident(&node) {
                    if !out.contains(&name) {
                        out.push(name);
                    }
                }
            }
        }
    }
    out
}

/// The name (identifier/constructor) token at `offset`, if any — the target of a
/// go-to-definition or hover request.
pub fn name_at(root: &SyntaxNode, offset: usize) -> Option<String> {
    let ts = rowan::TextSize::new(u32::try_from(offset).unwrap_or(0));
    root.token_at_offset(ts)
        .find(|t| matches!(t.kind(), IDENT | CONID))
        .map(|t| t.text().to_string())
}

/// The defining occurrence of `name` among the top-level declarations: a function
/// name, a `data` type or constructor, a `class` name or method, or a `foreign`
/// name. Powers `textDocument/definition`.
pub fn definition_site(root: &SyntaxNode, name: &str) -> Option<rowan::TextRange> {
    root.children()
        .filter(|n| matches!(n.kind(), DECL | ERROR))
        .find_map(|decl| decl_defines(&decl, name))
}

fn decl_defines(decl: &SyntaxNode, name: &str) -> Option<rowan::TextRange> {
    let toks: Vec<_> = decl
        .children_with_tokens()
        .filter_map(|el| el.into_token())
        .filter(|t| !is_trivia(t.kind()))
        .collect();
    let first = toks.first()?;
    let kw = (first.kind() == KEYWORD).then(|| first.text());
    match kw {
        // `data T p* = C1 f* | C2 f* …`: the type name (after `data`) and each
        // constructor (after `=`/`|`) are defining CONIDs; field-type CONIDs are not.
        Some("data") => {
            let mut defining = false;
            for t in &toks {
                let text = t.text();
                if (t.kind() == KEYWORD && text == "data") || text == "=" || text == "|" {
                    defining = true;
                    continue;
                }
                if defining && t.kind() == CONID {
                    defining = false;
                    if text == name {
                        return Some(t.text_range());
                    }
                    continue;
                }
                defining = false;
            }
            None
        }
        // `class C a where { m :: … ; … }`: the class name, and each method (an
        // identifier immediately before `::`).
        Some("class") => {
            for w in toks.windows(2) {
                if w[0].kind() == IDENT && w[1].text() == "::" && w[0].text() == name {
                    return Some(w[0].text_range());
                }
            }
            toks.iter()
                .find(|t| t.kind() == CONID && t.text() == name)
                .map(rowan::SyntaxToken::<AxionLang>::text_range)
        }
        // instance/import/module headers don't *introduce* a queried name.
        Some("instance" | "import" | "module") => None,
        // function / signature / `foreign`: the declared name is the first identifier.
        _ => {
            let nt = toks.iter().find(|t| matches!(t.kind(), IDENT | CONID))?;
            (nt.text() == name).then(|| nt.text_range())
        }
    }
}

// === Stage 3a: token-driven CST-emitting parser (a subset) + CST→AST lowering ===
//
// The first real slice of the pipeline flip: instead of deriving the CST from the
// AST, this parses TOKENS DIRECTLY into a lossless, grammar-structured CST, then
// LOWERS that CST back to `ast::Expr`. It covers a subset of the expression grammar
// — atoms (literals, names, parenthesised), application, and the `* + - == < >`
// operators — and is proven equivalent to the existing recursive-descent parser by
// `expr_matches_parser` (used in the differential test). Later slices extend the
// grammar; once it covers everything and provably agrees, the default pipeline flips
// onto it. Excluded here (fall through to `None`): `:`/`++`/`.`/`$`/backtick/dotted
// operators, sections, records, lists, and `if`/`let`/`case`/`\`/`do`.

use crate::lexer::IntLit;

fn is_trivia(k: SyntaxKind) -> bool {
    matches!(k, WHITESPACE | COMMENT)
}

struct ExprParser<'a> {
    src: &'a str,
    toks: &'a [LSpanned],
    pos: usize,
    cursor: usize,
    b: GreenNodeBuilder<'static>,
    ok: bool,
    /// Module-wide operator fixities (from `infix*` declarations), pre-scanned — shared
    /// with the recursive-descent parser via [`crate::parser::op_fixity`].
    fixities: crate::parser::FixityTable,
    /// in a signature's type: named parameters and refined types are allowed (`refine.rs`)
    sig_on: bool,
}

impl ExprParser<'_> {
    /// The current REAL token (`None` at a layout-virtual token or end of input), so
    /// the whole operator ladder can match `Tok` variants unchanged.
    fn cur(&self) -> Option<&Tok> {
        match self.toks.get(self.pos).map(|s| &s.tok) {
            Some(LTok::Tok(t)) => Some(t),
            _ => None,
        }
    }

    fn peek_tok(&self, n: usize) -> Option<&Tok> {
        match self.toks.get(self.pos + n).map(|s| &s.tok) {
            Some(LTok::Tok(t)) => Some(t),
            _ => None,
        }
    }

    fn at_v(&self, v: &LTok) -> bool {
        self.toks.get(self.pos).map(|s| &s.tok) == Some(v)
    }

    /// Consume a layout-virtual token (`VLBrace`/`VSemi`/`VRBrace`): advance without
    /// emitting a leaf and without moving the trivia cursor (virtuals carry no text).
    fn eat_v(&mut self, v: &LTok) -> bool {
        if self.at_v(v) {
            self.pos += 1;
            true
        } else {
            false
        }
    }

    fn trivia(&mut self, to: usize) {
        let text = self.src.get(self.cursor..to).unwrap_or("");
        if !text.is_empty() {
            let kind = if text.contains("--") {
                COMMENT
            } else {
                WHITESPACE
            };
            self.b.token(kind.into(), text);
        }
        self.cursor = to;
    }

    /// Emit the current REAL token (with its leading trivia) as a leaf and advance.
    fn bump(&mut self) {
        if let Some(s) = self.toks.get(self.pos) {
            if let LTok::Tok(t) = &s.tok {
                if s.start > self.cursor {
                    self.trivia(s.start);
                }
                let text = self.src.get(s.start..s.end).unwrap_or("");
                self.b.token(token_kind(t).into(), text);
                self.cursor = s.end;
            }
            self.pos += 1;
        }
    }

    /// A layout block: `{ item (; item)* }`, mirroring `parser::block`.
    fn block(&mut self, mut item: impl FnMut(&mut Self)) {
        self.eat_v(&LTok::VLBrace);
        loop {
            while self.eat_v(&LTok::VSemi) {}
            if self.at_v(&LTok::VRBrace) || self.pos >= self.toks.len() {
                break;
            }
            let before = self.pos;
            item(self);
            // Intra-declaration recovery: an item that cannot even start (malformed
            // input) is wrapped in an ERROR node and the block CONTINUES, so a
            // half-typed declaration no longer kills its siblings. `recover_item`
            // guarantees progress, so the loop still terminates.
            if self.pos == before {
                self.recover_item();
            }
            while self.eat_v(&LTok::VSemi) {}
            if self.at_v(&LTok::VRBrace) || self.pos >= self.toks.len() {
                break;
            }
        }
        self.eat_v(&LTok::VRBrace);
    }

    /// Recover from an item the block parser could not start: wrap the un-parseable
    /// tokens — up to the next item boundary (`VSemi`/`VRBrace`) at this block's depth —
    /// in an ERROR node, so the surrounding declarations survive. Nested layout blocks
    /// are skipped whole (depth-tracked). Marks the parse non-`full`; guarantees the
    /// position advances so the enclosing `block` loop always terminates.
    fn recover_item(&mut self) {
        self.ok = false;
        self.b.start_node(ERROR.into());
        let start = self.pos;
        let mut depth = 0i32;
        while let Some(s) = self.toks.get(self.pos) {
            match &s.tok {
                LTok::VLBrace => {
                    depth += 1;
                    self.pos += 1;
                }
                LTok::VRBrace => {
                    if depth == 0 {
                        break;
                    }
                    depth -= 1;
                    self.pos += 1;
                }
                LTok::VSemi => {
                    if depth == 0 {
                        break;
                    }
                    self.pos += 1;
                }
                LTok::Tok(_) => self.bump(),
            }
        }
        // Defensive: the call site never enters on a depth-0 delimiter, but never spin.
        if self.pos == start {
            self.pos += 1;
        }
        self.b.finish_node();
    }

    /// Mirrors `parser::parse_expr`: `if`/`\` prefix forms, else the operator ladder.
    /// (`let`/`case`/`do` need layout blocks — a later slice; here they fall out of
    /// the subset.)
    fn expr(&mut self) {
        match self.cur() {
            Some(Tok::If) => self.if_expr(),
            Some(Tok::Backslash) => self.lam_expr(),
            Some(Tok::Case) => self.case_expr(),
            Some(Tok::Let) => self.let_expr(),
            Some(Tok::Do) => self.do_expr(),
            Some(Tok::Borrow) => self.borrow_expr(),
            _ => self.dollar(),
        }
    }

    /// `borrow <buf> as <p> in <body>` (§18 FFI scope). Children: the buffer expr, the `p` IDENT,
    /// and the body expr; lowered to `let`/`case` via `ast::desugar_borrow`.
    fn borrow_expr(&mut self) {
        self.b.start_node(BORROW_EXPR.into());
        self.bump(); // borrow
        self.dollar(); // the buffer expression (stops at `as`)
        self.expect(&Tok::As);
        if matches!(self.cur(), Some(Tok::VarId(_))) {
            self.bump(); // the pointer name (a bare IDENT token child)
        } else {
            self.ok = false;
        }
        self.expect(&Tok::In);
        self.expr(); // body
        self.b.finish_node();
    }

    /// `do { stmt ; … }` — statements desugared to nested `Case` in lowering.
    fn do_expr(&mut self) {
        self.b.start_node(DO_EXPR.into());
        self.bump(); // do
        self.block(Self::stmt);
        self.b.finish_node();
    }

    /// A `do` statement: `pat <- expr` (bind) or `expr`. `<-` is bind-only syntax, so
    /// a lookahead for it at statement depth 0 avoids the reference's backtracking.
    fn stmt(&mut self) {
        if matches!(self.cur(), Some(Tok::Let)) && self.stmt_is_do_let() {
            // do-`let`: `let <binds>` with no `in` — binds for the rest of the block.
            self.b.start_node(LET_STMT.into());
            self.bump(); // let
            self.block(Self::top_decl);
            self.b.finish_node();
        } else if self.stmt_is_bind() {
            self.b.start_node(BIND_STMT.into());
            self.apat();
            // the bind arrow — `<-` (IO), `<-?` (Maybe), `<-!` (Either); stmt_is_bind
            // already confirmed one is present at statement depth 0.
            if is_bind_arrow(self.cur()) {
                self.bump();
            } else {
                self.ok = false;
            }
            self.expr();
            self.b.finish_node();
        } else {
            self.b.start_node(EXPR_STMT.into());
            self.expr();
            self.b.finish_node();
        }
    }

    // `let` at the start of a do-statement: a do-`let` (binds the rest) iff no `in` follows the
    // binding block at statement depth — else it is an ordinary `let … in …` expression statement.
    fn stmt_is_do_let(&self) -> bool {
        let mut depth = 0i32;
        let mut i = self.pos + 1; // after `let`
        while let Some(s) = self.toks.get(i) {
            match &s.tok {
                LTok::VLBrace => depth += 1,
                LTok::VRBrace => {
                    if depth == 0 {
                        return true;
                    }
                    depth -= 1;
                }
                LTok::VSemi if depth == 0 => return true,
                LTok::Tok(Tok::In) if depth == 0 => return false,
                _ => {}
            }
            i += 1;
        }
        true
    }

    fn stmt_is_bind(&self) -> bool {
        let mut depth = 0i32;
        let mut i = self.pos;
        while let Some(s) = self.toks.get(i) {
            match &s.tok {
                LTok::VLBrace => depth += 1,
                LTok::VRBrace => {
                    if depth == 0 {
                        break;
                    }
                    depth -= 1;
                }
                LTok::VSemi if depth == 0 => break,
                LTok::Tok(Tok::LArrow) if depth == 0 => return true,
                LTok::Tok(Tok::Op(s)) if depth == 0 && (s == "<-?" || s == "<-!") => return true,
                _ => {}
            }
            i += 1;
        }
        false
    }

    /// `case scrut of { pat -> body ; … }`.
    fn case_expr(&mut self) {
        self.b.start_node(CASE_EXPR.into());
        self.bump(); // case
        self.expr(); // scrutinee
        self.expect(&Tok::Of);
        self.block(|p| {
            p.b.start_node(CASE_ALT.into());
            p.or_pat();
            p.expect(&Tok::Arrow);
            p.expr();
            p.b.finish_node();
        });
        self.b.finish_node();
    }

    /// `let { binding ; … } in body`. Bindings are simple clauses `name apat* = e`
    /// (signatures / guards / `where` fall out of the subset).
    fn let_expr(&mut self) {
        self.b.start_node(LET_EXPR.into());
        self.bump(); // let
        self.block(Self::top_decl);
        self.expect(&Tok::In);
        self.expr(); // body
        self.b.finish_node();
    }

    /// `f $ x` (right-assoc, lowest precedence).
    fn dollar(&mut self) {
        let cp = self.b.checkpoint();
        self.ops(0);
        if matches!(self.cur(), Some(Tok::Dollar)) {
            self.b.start_node_at(cp, BINOP_EXPR.into());
            self.bump();
            self.expr(); // rhs is a full expression
            self.b.finish_node();
        }
    }

    /// The whole binary-operator layer, resolved by precedence climbing over
    /// [`crate::parser::op_fixity`] — the same table the recursive-descent parser uses, so
    /// the two stay byte-exact. Application is the tightest primary; `$` is handled by
    /// `dollar`. Built-in operators keep the historical ladder; user operators use the
    /// module's `infix*` declarations. Left/right associativity falls out of the
    /// checkpoint-at-start plus `next_min` recursion.
    /// A prefix `-` directly before a numeric literal → a negative `LITERAL_EXPR`
    /// (`-3`, `-3.0`, `-<big>`), mirroring `parser::try_neg_literal`. Prefix/nud position
    /// only (start of `ops`), so binary `a - 3` and `f -3` are unaffected (`Minus` is not in
    /// `starts_atom`). The two tokens are grouped in one node; `lower_expr` negates it.
    fn neg_literal(&mut self) -> bool {
        if !matches!(self.cur(), Some(Tok::Minus))
            || !matches!(self.peek_tok(1), Some(Tok::Int(_) | Tok::Float(_)))
        {
            return false;
        }
        self.b.start_node(LITERAL_EXPR.into());
        self.bump(); // '-'
        self.bump(); // the numeric literal
        self.b.finish_node();
        true
    }

    fn ops(&mut self, min_prec: u8) {
        let cp = self.b.checkpoint();
        if !self.neg_literal() {
            if matches!(self.cur(), Some(Tok::Minus)) {
                // prefix negation `-e` (mirrors `parser::try_neg_expr`): a BINOP_EXPR whose left
                // operand is an EMPTY literal (the zero, no tokens), then `-`, then the operand
                self.b.start_node(BINOP_EXPR.into());
                self.b.start_node(LITERAL_EXPR.into());
                self.b.finish_node();
                self.bump(); // '-'
                let (prec, _) = crate::parser::op_fixity("-", &self.fixities);
                self.ops(prec + 1);
                self.b.finish_node();
            } else {
                self.app();
            }
        }
        while let Some((name, width)) = self.peek_infix_op() {
            let (prec, assoc) = crate::parser::op_fixity(&name, &self.fixities);
            if prec < min_prec {
                break;
            }
            self.b.start_node_at(cp, BINOP_EXPR.into());
            for _ in 0..width {
                self.bump(); // the operator (a symbolic token, or ` name ` = 3 tokens)
            }
            let next_min = if assoc == crate::parser::Assoc::Right {
                prec
            } else {
                prec + 1
            };
            self.ops(next_min);
            self.b.finish_node();
        }
    }

    /// The infix operator at the cursor and its token width (`` ` name ` `` = 3), without
    /// consuming. Mirrors `parser::peek_infix_op`; `$` is excluded (handled by `dollar`).
    fn peek_infix_op(&self) -> Option<(String, usize)> {
        let name = match self.cur()? {
            Tok::Dot => ".",
            Tok::Star => "*",
            Tok::StarDot => "*.",
            Tok::SlashDot => "/.",
            Tok::Plus => "+",
            Tok::Minus => "-",
            Tok::PlusDot => "+.",
            Tok::MinusDot => "-.",
            Tok::Colon => ":",
            Tok::PlusPlus => "++",
            Tok::EqEq => "==",
            Tok::Lt => "<",
            Tok::Gt => ">",
            Tok::EqEqDot => "==.",
            Tok::LtDot => "<.",
            Tok::GtDot => ">.",
            Tok::Op(s) => return Some((s.clone(), 1)),
            Tok::Backtick => {
                // ` name ` — require the CLOSING backtick; a missing close is malformed, so
                // return `None` and leave the stray ` unconsumed (the old `mul()` flagged
                // it via `ok = false`) rather than blindly bumping the operand as width-3.
                return match (self.peek_tok(1), self.peek_tok(2)) {
                    (Some(Tok::VarId(n)), Some(Tok::Backtick)) => Some((n.clone(), 3)),
                    _ => None,
                };
            }
            _ => return None,
        };
        Some((name.to_string(), 1))
    }

    /// Consume a fixity declaration `infix[l|r] <prec> <op>[, <op>]*` into a `FIXITY_DECL`
    /// node (dropped by `lower_module`; the table is pre-scanned).
    fn fixity_decl(&mut self) {
        self.b.start_node(FIXITY_DECL.into());
        self.bump(); // infixl / infixr / infix
        self.bump(); // precedence integer
        loop {
            match self.cur() {
                Some(Tok::Op(_)) => self.bump(),
                Some(Tok::Backtick) if matches!(self.peek_tok(1), Some(Tok::VarId(_))) => {
                    self.bump(); // `
                    self.bump(); // name
                    if matches!(self.cur(), Some(Tok::Backtick)) {
                        self.bump(); // `
                    } else {
                        self.ok = false;
                    }
                }
                _ => break,
            }
            if matches!(self.cur(), Some(Tok::Comma)) {
                self.bump();
            } else {
                break;
            }
        }
        self.b.finish_node();
    }

    fn app(&mut self) {
        let cp = self.b.checkpoint();
        self.atom_post();
        while self.starts_atom() {
            self.b.start_node_at(cp, APP_EXPR.into());
            self.atom_post();
            self.b.finish_node();
        }
    }

    /// An atom with any trailing record `{ … }` (`Con { f = e }` constructs,
    /// `e { f = e }` updates — records bind tighter than application).
    fn atom_post(&mut self) {
        let cp = self.b.checkpoint();
        self.atom();
        while matches!(self.cur(), Some(Tok::LBrace)) {
            self.b.start_node_at(cp, RECORD_EXPR.into());
            self.record_fields();
            self.b.finish_node();
        }
    }

    fn record_fields(&mut self) {
        self.bump(); // '{'
        if !matches!(self.cur(), Some(Tok::RBrace)) {
            self.field_assign();
            while matches!(self.cur(), Some(Tok::Comma)) {
                self.bump();
                self.field_assign();
            }
        }
        self.expect(&Tok::RBrace);
    }

    fn field_assign(&mut self) {
        if matches!(self.cur(), Some(Tok::VarId(_))) {
            self.bump(); // field name
        } else {
            self.ok = false;
        }
        self.expect(&Tok::Equals);
        self.expr();
    }

    fn starts_atom(&self) -> bool {
        matches!(
            self.cur(),
            Some(
                Tok::Int(_)
                    | Tok::Float(_)
                    | Tok::Str(_)
                    | Tok::VarId(_)
                    | Tok::ConId(_)
                    | Tok::LParen
                    | Tok::LBracket
            )
        )
    }

    /// The operator of a section `(op)` — an operator token immediately followed by
    /// `)` at the current position.
    fn section_op(&self) -> bool {
        let is_op = matches!(
            self.cur(),
            Some(Tok::Plus | Tok::Minus | Tok::Star | Tok::EqEq | Tok::Lt | Tok::Gt | Tok::Op(_))
        );
        is_op && matches!(self.peek_tok(1), Some(Tok::RParen))
    }

    fn atom(&mut self) {
        match self.cur() {
            Some(Tok::Int(_) | Tok::Float(_) | Tok::Str(_)) => {
                self.b.start_node(LITERAL_EXPR.into());
                self.bump();
                self.b.finish_node();
            }
            Some(Tok::VarId(_) | Tok::ConId(_)) => {
                self.b.start_node(NAME_EXPR.into());
                self.bump();
                self.b.finish_node();
            }
            Some(Tok::LParen) => {
                let cp = self.b.checkpoint();
                self.bump(); // '('
                if self.section_op() {
                    self.bump(); // operator
                    self.bump(); // ')'
                    self.b.start_node_at(cp, SECTION_EXPR.into());
                    self.b.finish_node();
                    return;
                }
                // `()` is the unit value: a tuple of nothing in the tree
                if matches!(self.cur(), Some(Tok::RParen)) {
                    self.bump(); // ')'
                    self.b.start_node_at(cp, TUPLE_EXPR.into());
                    self.b.finish_node();
                    return;
                }
                // `( e )` is transparent; `( e , e , … )` is a tuple.
                self.expr();
                let mut tuple = false;
                while matches!(self.cur(), Some(Tok::Comma)) {
                    tuple = true;
                    self.bump();
                    self.expr();
                }
                if matches!(self.cur(), Some(Tok::RParen)) {
                    self.bump(); // ')'
                } else {
                    self.ok = false;
                }
                let kind = if tuple { TUPLE_EXPR } else { PAREN_EXPR };
                self.b.start_node_at(cp, kind.into());
                self.b.finish_node();
            }
            Some(Tok::LBracket) => {
                self.b.start_node(LIST_EXPR.into());
                self.bump(); // '['
                if matches!(self.cur(), Some(Tok::RBracket)) {
                    self.bump(); // ']' — empty list
                } else {
                    self.expr();
                    if matches!(self.cur(), Some(Tok::DotDot)) {
                        self.bump(); // '..'
                        self.expr(); // range end
                    } else {
                        while matches!(self.cur(), Some(Tok::Comma)) {
                            self.bump();
                            self.expr();
                        }
                    }
                    self.expect(&Tok::RBracket);
                }
                self.b.finish_node();
            }
            _ => self.ok = false,
        }
    }

    fn if_expr(&mut self) {
        self.b.start_node(IF_EXPR.into());
        self.bump(); // if
        self.expr();
        self.expect(&Tok::Then);
        self.expr();
        self.expect(&Tok::Else);
        self.expr();
        self.b.finish_node();
    }

    fn lam_expr(&mut self) {
        self.b.start_node(LAMBDA_EXPR.into());
        self.bump(); // '\'
                     // Consume parameter patterns while one actually STARTS here — not "until `->`/EOF". The old
                     // condition spun forever on a malformed lambda like `(\x)`: at `)` neither `->`/EOF held, but
                     // `apat()` could not consume `)` either, so the loop never advanced. `starts_apat` stops at the
                     // first non-pattern token (e.g. `)`), and `expect(&Arrow)` then reports a clean syntax error.
        while self.starts_apat() {
            self.apat();
        }
        self.expect(&Tok::Arrow);
        self.expr();
        self.b.finish_node();
    }

    fn expect(&mut self, t: &Tok) {
        if self.cur() == Some(t) {
            self.bump();
        } else {
            self.ok = false;
        }
    }

    fn starts_apat(&self) -> bool {
        matches!(
            self.cur(),
            Some(Tok::Int(_) | Tok::VarId(_) | Tok::ConId(_) | Tok::LParen)
        )
    }

    /// A pattern with or-pattern alternatives: `pat (| pat)*`.
    fn or_pat(&mut self) {
        let cp = self.b.checkpoint();
        self.pat();
        if matches!(self.cur(), Some(Tok::Bar)) {
            self.b.start_node_at(cp, OR_PAT.into());
            while matches!(self.cur(), Some(Tok::Bar)) {
                self.bump(); // '|'
                self.pat();
            }
            self.b.finish_node();
        }
    }

    /// Pattern: applied constructor `Con apat*`, else an atomic pattern.
    fn pat(&mut self) {
        if matches!(self.cur(), Some(Tok::ConId(_))) {
            self.b.start_node(CON_PAT.into());
            self.bump(); // ConId
            while self.starts_apat() {
                self.apat();
            }
            self.b.finish_node();
        } else {
            self.apat();
        }
    }

    fn apat(&mut self) {
        // a negative integer pattern (`-1`): group `-` + `Int` in one LIT_PAT, mirroring
        // `parser::parse_apat`. No `Pat::Float`, so negative-float patterns are not offered.
        if matches!(self.cur(), Some(Tok::Minus))
            && matches!(self.peek_tok(1), Some(Tok::Int(IntLit::Small(_))))
        {
            self.b.start_node(LIT_PAT.into());
            self.bump(); // '-'
            self.bump(); // the integer
            self.b.finish_node();
            return;
        }
        match self.cur() {
            Some(Tok::Int(IntLit::Small(_)) | Tok::Str(_)) => {
                self.b.start_node(LIT_PAT.into());
                self.bump();
                self.b.finish_node();
            }
            Some(Tok::VarId(name)) => {
                let kind = if name == "_" { WILD_PAT } else { VAR_PAT };
                self.b.start_node(kind.into());
                self.bump();
                self.b.finish_node();
            }
            Some(Tok::ConId(_)) => {
                self.b.start_node(CON_PAT.into()); // nullary
                self.bump();
                self.b.finish_node();
            }
            Some(Tok::LParen) => {
                let cp = self.b.checkpoint();
                self.bump(); // '('
                             // `()`: the unit pattern, a tuple of nothing in the tree
                if matches!(self.cur(), Some(Tok::RParen)) {
                    self.bump();
                    self.b.start_node_at(cp, TUPLE_PAT.into());
                    self.b.finish_node();
                    return;
                }
                self.or_pat();
                while matches!(self.cur(), Some(Tok::Comma)) {
                    self.bump();
                    self.or_pat();
                }
                if matches!(self.cur(), Some(Tok::RParen)) {
                    self.bump();
                } else {
                    self.ok = false;
                }
                self.b.start_node_at(cp, TUPLE_PAT.into());
                self.b.finish_node();
            }
            _ => self.ok = false,
        }
    }

    // --- declarations, signatures and types (Stage 3f) ---

    fn expect_tok(&mut self, t: &Tok) {
        self.expect(t);
    }

    /// A top-level declaration: a signature `name :: [ctx =>] type` or a function
    /// clause `name apat* rhs [where …]`. Non-function declarations (data/class/
    /// instance/foreign/module/import) fall out of the subset (Stage 3g).
    fn top_decl(&mut self) {
        match self.cur() {
            Some(Tok::Data) => return self.data_decl(),
            Some(Tok::Class) => return self.class_decl(),
            Some(Tok::Instance) => return self.instance_decl(),
            Some(Tok::Foreign) => return self.foreign_decl(),
            Some(Tok::Module) => return self.module_header(),
            Some(Tok::Import) => return self.import_decl(),
            _ => {}
        }
        // fixity declaration `infixl 6 <+>` — a keyword-like VarId then an integer prec
        // (guards against a user function actually named `infixl`).
        if matches!(self.cur(), Some(Tok::VarId(kw)) if matches!(kw.as_str(), "infixl" | "infixr" | "infix"))
            && matches!(self.peek_tok(1), Some(Tok::Int(IntLit::Small(_))))
        {
            return self.fixity_decl();
        }
        let cp = self.b.checkpoint();
        if matches!(self.cur(), Some(Tok::VarId(_))) {
            self.bump(); // name
        } else if matches!(self.cur(), Some(Tok::LParen))
            && matches!(
                self.peek_tok(1),
                Some(Tok::Op(_) | Tok::Plus | Tok::Minus | Tok::Star)
            )
            && matches!(self.peek_tok(2), Some(Tok::RParen))
        {
            // a parenthesized operator names the function: `(<+>) x y = …`, and the
            // overloadable arithmetic built-ins `(+)`/`(-)`/`(*)` (`(/)` lexes as `Op`).
            self.bump(); // (
            self.bump(); // operator
            self.bump(); // )
        } else {
            self.ok = false;
            return;
        }
        if matches!(self.cur(), Some(Tok::ColonColon)) {
            self.bump(); // ::
                         // refinements are lowered only from a top-level signature (`lower_module`)
            self.sig_on = true;
            self.qualified_type();
            self.sig_on = false;
            self.b.start_node_at(cp, SIG.into());
            self.b.finish_node();
        } else {
            while !matches!(self.cur(), Some(Tok::Equals | Tok::Bar)) && self.cur().is_some() {
                self.apat();
                if !self.ok {
                    break;
                }
            }
            self.rhs();
            if matches!(self.cur(), Some(Tok::Where)) {
                self.where_block();
            }
            self.b.start_node_at(cp, FUN_CLAUSE.into());
            self.b.finish_node();
        }
    }

    /// The right-hand side: `= expr` (plain) or `(| guard = expr)+` (guarded).
    fn rhs(&mut self) {
        if matches!(self.cur(), Some(Tok::Bar)) {
            while matches!(self.cur(), Some(Tok::Bar)) {
                self.b.start_node(GUARD.into());
                self.bump(); // |
                self.expr(); // guard
                self.expect_tok(&Tok::Equals);
                self.expr(); // result
                self.b.finish_node();
            }
        } else {
            self.expect_tok(&Tok::Equals);
            self.expr(); // plain body
        }
    }

    fn where_block(&mut self) {
        self.b.start_node(WHERE.into());
        self.bump(); // where
        self.block(Self::top_decl);
        self.b.finish_node();
    }

    /// `[context =>] type`. A `=>` at type depth 0 (found by lookahead, avoiding the
    /// reference's backtracking) marks a constraint context.
    fn qualified_type(&mut self) {
        if self.has_fat_arrow() {
            self.b.start_node(CONSTRAINT.into());
            self.btype();
            self.b.finish_node();
            self.expect_tok(&Tok::FatArrow);
        }
        self.type_();
    }

    fn has_fat_arrow(&self) -> bool {
        let mut depth = 0i32;
        let mut i = self.pos;
        while let Some(s) = self.toks.get(i) {
            match &s.tok {
                LTok::Tok(Tok::LParen) => depth += 1,
                LTok::Tok(Tok::RParen) => depth -= 1,
                LTok::Tok(Tok::FatArrow) if depth == 0 => return true,
                LTok::Tok(Tok::Arrow) if depth == 0 => return false, // `->` before any `=>`
                LTok::VSemi | LTok::VRBrace if depth == 0 => return false,
                _ => {}
            }
            i += 1;
        }
        false
    }

    /// A type: `btype` optionally followed by `%mult ->` or `->` (right-assoc).
    fn type_(&mut self) {
        let cp = self.b.checkpoint();
        if self.sig_on {
            self.sig_param();
        } else {
            self.btype();
        }
        if matches!(self.cur(), Some(Tok::Mult(_))) {
            if matches!(self.peek_tok(1), Some(Tok::Arrow)) {
                self.b.start_node_at(cp, TYPE_ARROW.into());
                self.bump(); // %mult
                self.bump(); // ->
                self.type_();
                self.b.finish_node();
            } else {
                self.bump(); // `%mult` on a result type: consumed, no arrow (inert)
            }
        } else if matches!(self.cur(), Some(Tok::Arrow)) {
            self.b.start_node_at(cp, TYPE_ARROW.into());
            self.bump(); // ->
            self.type_();
            self.b.finish_node();
        }
    }

    /// One position of a signature: `T`, `x:T` or `{x:T | pred}`.
    fn sig_param(&mut self) {
        let cp = self.b.checkpoint();
        if matches!(self.cur(), Some(Tok::VarId(_))) && matches!(self.peek_tok(1), Some(Tok::Colon))
        {
            self.bump(); // name
            self.bump(); // :
            self.sig_on = false;
            self.btype();
            self.sig_on = true;
            self.b.start_node_at(cp, TYPE_NAMED.into());
            self.b.finish_node();
        } else if matches!(self.cur(), Some(Tok::LBrace)) {
            self.bump(); // {
            self.var_id();
            self.expect_tok(&Tok::Colon);
            self.sig_on = false;
            self.type_();
            self.expect_tok(&Tok::Bar);
            self.expr();
            self.sig_on = true;
            self.expect_tok(&Tok::RBrace);
            self.b.start_node_at(cp, TYPE_REFINE.into());
            self.b.finish_node();
        } else {
            self.btype();
        }
    }

    /// Applied type `atype atype*` (left-assoc).
    fn btype(&mut self) {
        let cp = self.b.checkpoint();
        self.atype();
        while self.starts_atype() {
            self.b.start_node_at(cp, TYPE_APP.into());
            self.atype();
            self.b.finish_node();
        }
    }

    fn starts_atype(&self) -> bool {
        matches!(
            self.cur(),
            Some(Tok::ConId(_) | Tok::VarId(_) | Tok::LParen)
        )
    }

    fn atype(&mut self) {
        match self.cur() {
            Some(Tok::ConId(_)) => {
                self.b.start_node(TYPE_CON.into());
                self.bump();
                self.b.finish_node();
            }
            Some(Tok::VarId(_)) => {
                self.b.start_node(TYPE_VAR.into());
                self.bump();
                self.b.finish_node();
            }
            Some(Tok::LParen) => {
                let cp = self.b.checkpoint();
                self.bump(); // '('
                if matches!(self.cur(), Some(Tok::RParen)) {
                    self.bump(); // ')' — unit
                    self.b.start_node_at(cp, TYPE_UNIT.into());
                    self.b.finish_node();
                    return;
                }
                let on = std::mem::replace(&mut self.sig_on, false);
                self.type_();
                let mut tuple = false;
                while matches!(self.cur(), Some(Tok::Comma)) {
                    tuple = true;
                    self.bump();
                    self.type_();
                }
                self.sig_on = on;
                self.expect_tok(&Tok::RParen);
                if tuple {
                    self.b.start_node_at(cp, TYPE_TUPLE.into());
                    self.b.finish_node();
                }
                // single: transparent (the inner type node stands on its own)
            }
            _ => self.ok = false,
        }
    }

    fn at_kw(&self, kw: &str) -> bool {
        matches!(self.cur(), Some(Tok::VarId(k)) if k == kw)
    }

    fn con_id(&mut self) {
        if matches!(self.cur(), Some(Tok::ConId(_))) {
            self.bump();
        } else {
            self.ok = false;
        }
    }

    fn var_id(&mut self) {
        if matches!(self.cur(), Some(Tok::VarId(_))) {
            self.bump();
        } else {
            self.ok = false;
        }
    }

    /// `data Name p* = Con | … [deriving (C, …)]`.
    fn data_decl(&mut self) {
        self.b.start_node(DATA_DECL.into());
        self.bump(); // data
        self.con_id(); // type name
        while matches!(self.cur(), Some(Tok::VarId(_))) {
            self.bump(); // type parameter
        }
        self.expect_tok(&Tok::Equals);
        self.con_decl();
        while matches!(self.cur(), Some(Tok::Bar)) {
            self.bump();
            self.con_decl();
        }
        if self.at_kw("deriving") {
            self.bump(); // deriving
            self.expect_tok(&Tok::LParen);
            loop {
                self.con_id();
                if !matches!(self.cur(), Some(Tok::Comma)) {
                    break;
                }
                self.bump();
            }
            self.expect_tok(&Tok::RParen);
        }
        self.b.finish_node();
    }

    fn con_decl(&mut self) {
        self.b.start_node(CON_DECL.into());
        self.con_id(); // constructor name
        if matches!(self.cur(), Some(Tok::LBrace)) {
            self.bump(); // {
            if !matches!(self.cur(), Some(Tok::RBrace)) {
                self.record_field();
                while matches!(self.cur(), Some(Tok::Comma)) {
                    self.bump();
                    self.record_field();
                }
            }
            self.expect_tok(&Tok::RBrace);
        } else {
            while self.starts_atype() && !self.at_kw("deriving") {
                self.positional_field();
            }
        }
        self.b.finish_node();
    }

    /// `name :: btype [%mult]`.
    /// A field's type: `btype`, continued by `-> type` for a function-typed field (`Int -> Int`,
    /// `a %1 -> b`). A `%mult` right before `->` belongs to the arrow; one after the type is
    /// the field's own multiplicity (read by the caller).
    fn field_type(&mut self) {
        let cp = self.b.checkpoint();
        self.btype();
        let arrow = matches!(self.cur(), Some(Tok::Arrow))
            || (matches!(self.cur(), Some(Tok::Mult(_)))
                && matches!(self.peek_tok(1), Some(Tok::Arrow)));
        if arrow {
            self.b.start_node_at(cp, TYPE_ARROW.into());
            if matches!(self.cur(), Some(Tok::Mult(_))) {
                self.bump(); // %mult
            }
            self.bump(); // ->
            self.type_();
            self.b.finish_node();
        }
    }

    fn record_field(&mut self) {
        self.b.start_node(FIELD.into());
        self.var_id(); // field name
        self.expect_tok(&Tok::ColonColon);
        self.field_type();
        if matches!(self.cur(), Some(Tok::Mult(_))) {
            self.bump();
        }
        self.b.finish_node();
    }

    /// `atype [%mult]`, `( btype [%mult] )` or a tuple `( type , type … )`.
    fn positional_field(&mut self) {
        self.b.start_node(FIELD.into());
        if matches!(self.cur(), Some(Tok::LParen)) {
            let cp = self.b.checkpoint();
            self.bump(); // (
            self.field_type();
            if matches!(self.cur(), Some(Tok::Mult(_))) {
                self.bump();
            }
            // a tuple field `(String, Int)`: its components, wrapped as a tuple type
            let mut tuple = false;
            while matches!(self.cur(), Some(Tok::Comma)) {
                tuple = true;
                self.bump();
                self.type_();
            }
            self.expect_tok(&Tok::RParen);
            if tuple {
                self.b.start_node_at(cp, TYPE_TUPLE.into());
                self.b.finish_node();
            }
        } else {
            self.atype();
            if matches!(self.cur(), Some(Tok::Mult(_))) {
                self.bump();
            }
        }
        self.b.finish_node();
    }

    /// `class Name tyvar where { method :: type ; … }`.
    fn class_decl(&mut self) {
        self.b.start_node(CLASS_DECL.into());
        self.bump(); // class
        self.con_id(); // class name
        self.var_id(); // type variable
        self.expect_tok(&Tok::Where);
        self.block(ExprParser::method_sig);
        self.b.finish_node();
    }

    fn method_sig(&mut self) {
        self.b.start_node(METHOD_SIG.into());
        // method name: a bare identifier, or a parenthesized operator (`(+) :: …`)
        if matches!(self.cur(), Some(Tok::LParen))
            && matches!(
                self.peek_tok(1),
                Some(Tok::Op(_) | Tok::Plus | Tok::Minus | Tok::Star)
            )
            && matches!(self.peek_tok(2), Some(Tok::RParen))
        {
            self.bump(); // (
            self.bump(); // operator
            self.bump(); // )
        } else {
            self.var_id(); // method name
        }
        self.expect_tok(&Tok::ColonColon);
        self.type_();
        self.b.finish_node();
    }

    /// `instance [ctx =>] Class head where { methods }`.
    fn instance_decl(&mut self) {
        self.b.start_node(INSTANCE_DECL.into());
        self.bump(); // instance
        if self.has_fat_arrow() {
            self.b.start_node(CONSTRAINT.into());
            self.btype();
            self.b.finish_node();
            self.expect_tok(&Tok::FatArrow);
        }
        self.con_id(); // class name
        self.atype(); // head type
        self.expect_tok(&Tok::Where);
        self.block(ExprParser::top_decl);
        self.b.finish_node();
    }

    /// `foreign ["lib.so"] name :: type`.
    /// `foreign struct Name { f :: T, … }` (§18) — `foreign` already consumed, cursor at `struct`.
    fn foreign_struct_decl(&mut self) {
        self.b.start_node(FOREIGN_STRUCT.into());
        self.bump(); // `struct` (a VarId)
        self.con_id(); // name
        self.expect_tok(&Tok::LBrace);
        if !matches!(self.cur(), Some(Tok::RBrace)) {
            self.record_field();
            while matches!(self.cur(), Some(Tok::Comma)) {
                self.bump();
                self.record_field();
            }
        }
        self.expect_tok(&Tok::RBrace);
        self.b.finish_node();
    }

    /// `foreign enum Name { M [= int], … }` (§18) — `foreign` already consumed, cursor at `enum`.
    fn foreign_enum_decl(&mut self) {
        self.b.start_node(FOREIGN_ENUM.into());
        self.bump(); // `enum` (a VarId)
        self.con_id(); // name
        self.expect_tok(&Tok::LBrace);
        while !matches!(self.cur(), Some(Tok::RBrace) | None) {
            self.con_id(); // member name
            if matches!(self.cur(), Some(Tok::Equals)) {
                self.bump(); // '='
                if matches!(self.cur(), Some(Tok::Int(_))) {
                    self.bump(); // the value
                } else {
                    self.ok = false;
                }
            }
            if !matches!(self.cur(), Some(Tok::Comma)) {
                break;
            }
            self.bump(); // ','
        }
        self.expect_tok(&Tok::RBrace);
        self.b.finish_node();
    }

    fn foreign_decl(&mut self) {
        if matches!(self.peek_tok(1), Some(Tok::VarId(k)) if k == "struct") {
            self.bump(); // foreign
            return self.foreign_struct_decl();
        }
        if matches!(self.peek_tok(1), Some(Tok::VarId(k)) if k == "enum") {
            self.bump(); // foreign
            return self.foreign_enum_decl();
        }
        self.b.start_node(FOREIGN_DECL.into());
        self.bump(); // foreign
                     // `foreign pure …` marker (only when a library path or the name follows)
        if matches!(self.cur(), Some(Tok::VarId(k)) if k == "pure")
            && matches!(self.peek_tok(1), Some(Tok::Str(_) | Tok::VarId(_)))
        {
            self.bump(); // pure
        }
        if matches!(self.cur(), Some(Tok::Str(_))) {
            self.bump(); // library path
        }
        self.var_id(); // name
                       // optional C-symbol alias: `= "SDL_Init"`
        if matches!(self.cur(), Some(Tok::Equals)) {
            self.bump(); // '='
            if matches!(self.cur(), Some(Tok::Str(_))) {
                self.bump(); // the "C symbol"
            } else {
                self.ok = false;
            }
        }
        self.expect_tok(&Tok::ColonColon);
        self.type_();
        self.b.finish_node();
    }

    /// `import [qualified] A.B [as C]`.
    fn import_decl(&mut self) {
        self.b.start_node(IMPORT_DECL.into());
        self.bump(); // import
        if matches!(self.cur(), Some(Tok::Qualified)) {
            self.bump();
        }
        self.module_path();
        if matches!(self.cur(), Some(Tok::As)) {
            self.bump(); // as
            self.name_ref(); // alias
        }
        self.b.finish_node();
    }

    /// `module A.B where` — consumes the extra `VLBrace` the layout inserts for the
    /// module body, so the outer block then sees the first real declaration.
    fn module_header(&mut self) {
        self.b.start_node(MODULE_HEADER.into());
        self.bump(); // module
        self.module_path();
        self.expect_tok(&Tok::Where);
        self.eat_v(&LTok::VLBrace);
        self.b.finish_node();
    }

    fn module_path(&mut self) {
        self.name_ref();
        while matches!(self.cur(), Some(Tok::Dot)) {
            self.bump();
            self.name_ref();
        }
    }

    fn name_ref(&mut self) {
        if matches!(self.cur(), Some(Tok::ConId(_) | Tok::VarId(_))) {
            self.bump();
        } else {
            self.ok = false;
        }
    }
}

/// Parse `src` as an expression, token-driven, into a CST. `src` is wrapped as
/// `main = src` and run through the real layout algorithm — identical to the
/// reference — so block forms (`case`/`let`) get their virtual braces. Returns the
/// module root and whether the supported subset consumed all REAL tokens (i.e. the
/// only leftovers are layout-virtual closers).
fn parse_expr_cst(wrapped: &str) -> Option<(SyntaxNode, bool)> {
    let raw = lex(wrapped).ok()?;
    let lines = LineMap::new(wrapped);
    let toks = layout::layout(&raw, &lines);
    let mut p = ExprParser {
        src: wrapped,
        toks: &toks,
        pos: 0,
        cursor: 0,
        b: GreenNodeBuilder::new(),
        ok: true,
        fixities: crate::parser::scan_fixities(&toks),
        sig_on: false,
    };
    p.b.start_node(MODULE.into());
    p.eat_v(&LTok::VLBrace); // outer module block
                             // `main =` — leaves, not nodes, so the body expression is MODULE's only node child.
    if matches!(p.cur(), Some(Tok::VarId(n)) if n == "main") {
        p.bump();
    } else {
        p.ok = false;
    }
    p.expect(&Tok::Equals);
    p.expr(); // the body expression
              // Any remaining REAL token means the subset didn't cover the whole expression.
    let leftover_real = p.toks[p.pos..]
        .iter()
        .any(|s| matches!(s.tok, LTok::Tok(_)));
    let full = p.ok && !leftover_real;
    let end = p.src.len();
    p.trivia(end);
    p.b.finish_node();
    Some((SyntaxNode::new_root(p.b.finish()), full))
}

/// Parse a WHOLE MODULE token-driven into a lossless CST (every source byte is a token or trivia, so
/// node offsets are real source offsets), or `None` if the file isn't fully covered by the
/// token-driven subset (any REAL token left over, a recovery ERROR, or a lex failure). Unlike
/// [`build_cst`] — which reconstructs an outline from the DESUGARED AST, flattening `do`/`case`/`let`
/// into their lowered shapes — this preserves the real block structure (`DO_EXPR` with
/// BIND/EXPR/LET_STMT items, `CASE_EXPR` with `CASE_ALT`s, `LET_EXPR` bindings), which is what a
/// structural formatter needs to see block-item boundaries. Used only by `axionc fmt`.
pub fn build_lossless_cst(src: &str) -> Option<SyntaxNode> {
    let raw = lex(src).ok()?;
    let lines = LineMap::new(src);
    let toks = layout::layout(&raw, &lines);
    let mut p = ExprParser {
        src,
        toks: &toks,
        pos: 0,
        cursor: 0,
        b: GreenNodeBuilder::new(),
        ok: true,
        fixities: crate::parser::scan_fixities(&toks),
        sig_on: false,
    };
    p.b.start_node(MODULE.into());
    p.block(ExprParser::top_decl); // the module's top level is itself a layout block
    let leftover_real = p.toks[p.pos..]
        .iter()
        .any(|s| matches!(s.tok, LTok::Tok(_)));
    p.trivia(p.src.len());
    p.b.finish_node();
    if !p.ok || leftover_real {
        return None;
    }
    Some(SyntaxNode::new_root(p.b.finish()))
}

/// The span of a node measured from its first to its last NON-trivia token — so
/// leading/trailing whitespace woven into the node doesn't shift the offsets. This
/// matches the recursive-descent parser, whose spans start/end on real tokens.
/// Like [`node_span`] but the END is the start of the next non-trivia token in the source
/// (or the node's last-token end at end-of-input) — matching `parser.rs`'s
/// `span_here().0` convention, where a node's span runs up to the *next* token and so
/// includes the trailing whitespace/newlines. Used for productions whose recursive-descent
/// span ends that way (clauses, applied-constructor and tuple patterns).
fn span_to_next_token(node: &SyntaxNode) -> Span {
    if let Ok(b) = solid_bounds(node) {
        return match b {
            Some((first, last)) => (first.0, solid_start_from(last.1).unwrap_or(last.1)),
            None => {
                let r = node.text_range();
                (usize::from(r.start()), usize::from(r.end()))
            }
        };
    }
    let (start, last_end) = node_span(node);
    let last_tok = last_solid_token(node);
    let end = match last_tok {
        Some(t) => {
            let mut next = t.next_token();
            while let Some(tok) = &next {
                if !is_trivia(tok.kind()) {
                    break;
                }
                next = tok.next_token();
            }
            next.map_or(last_end, |tok| usize::from(tok.text_range().start()))
        }
        None => last_end,
    };
    (start, end)
}

/// The first non-trivia token inside `node`. Reached from its first token, not by walking its
/// whole subtree: spans are taken for every expression, so a walk per node was quadratic in a
/// nested chain (`let … in let … in …`).
fn first_solid_token(node: &SyntaxNode) -> Option<rowan::SyntaxToken<AxionLang>> {
    let range = node.text_range();
    let mut t = node.first_token();
    while let Some(tok) = t {
        if !range.contains_range(tok.text_range()) {
            return None;
        }
        if !is_trivia(tok.kind()) {
            return Some(tok);
        }
        t = tok.next_token();
    }
    None
}

/// The last non-trivia token inside `node` (see [`first_solid_token`]).
fn last_solid_token(node: &SyntaxNode) -> Option<rowan::SyntaxToken<AxionLang>> {
    let range = node.text_range();
    let mut t = node.last_token();
    while let Some(tok) = t {
        if !range.contains_range(tok.text_range()) {
            return None;
        }
        if !is_trivia(tok.kind()) {
            return Some(tok);
        }
        t = tok.prev_token();
    }
    None
}

fn node_span(node: &SyntaxNode) -> Span {
    if let Ok(b) = solid_bounds(node) {
        return match b {
            Some((first, last)) => (first.0, last.1),
            None => {
                let r = node.text_range();
                (usize::from(r.start()), usize::from(r.end()))
            }
        };
    }
    match first_solid_token(node) {
        Some(first) => {
            let last = last_solid_token(node).unwrap_or_else(|| first.clone());
            (
                usize::from(first.text_range().start()),
                usize::from(last.text_range().end()),
            )
        }
        None => {
            let r = node.text_range();
            (usize::from(r.start()), usize::from(r.end()))
        }
    }
}

/// The first non-trivia token directly under `node`.
fn head_token(node: &SyntaxNode) -> Option<rowan::SyntaxToken<AxionLang>> {
    node.children_with_tokens()
        .filter_map(|e| e.into_token())
        .find(|t| !is_trivia(t.kind()))
}

fn is_expr_kind(k: SyntaxKind) -> bool {
    matches!(
        k,
        LITERAL_EXPR
            | NAME_EXPR
            | APP_EXPR
            | BINOP_EXPR
            | IF_EXPR
            | LAMBDA_EXPR
            | TUPLE_EXPR
            | PAREN_EXPR
            | LET_EXPR
            | CASE_EXPR
            | RECORD_EXPR
            | LIST_EXPR
            | SECTION_EXPR
            | DO_EXPR
            | BORROW_EXPR
    )
}

/// A lowered `do` statement (mirrors the parser's internal `Stmt`).
enum DoStmt {
    Bind(BindKind, Pat, Expr),
    Expr(Expr),
    Let(Vec<crate::ast::Func>),
}

/// `App(App(head, a), b)` — the shared desugaring shape (`:`, `.`, applied cons…).
fn app2(head: Expr, a: Expr, b: Expr, sp: Span) -> Expr {
    Expr::App(
        Box::new(Expr::App(Box::new(head), Box::new(a), sp)),
        Box::new(b),
        sp,
    )
}

/// The operator NAME of a `BINOP_EXPR` node — the single operator token, or the
/// identifier between backticks for `` x `op` y ``.
fn binop_operator(node: &SyntaxNode) -> Option<String> {
    let toks: Vec<_> = node
        .children_with_tokens()
        .filter_map(|e| e.into_token())
        .filter(|t| !is_trivia(t.kind()))
        .collect();
    if toks.first()?.text() == "`" {
        toks.get(1).map(|t| t.text().to_string())
    } else {
        Some(toks.first()?.text().to_string())
    }
}

/// Lower a CST expression node to `ast::Expr`, re-lexing literal/name leaves for
/// their values and applying the same desugarings as the recursive-descent parser.
/// A token's text as the name it stands for: a qualified use (`S.double`, one token since
/// `lexer::merge_qualified`) becomes the prefixed name the import merged (`S_double`), as the
/// recursive-descent parser's token carries it; any other text is itself.
trait AsName {
    fn as_name(&self) -> String;
}

impl AsName for str {
    fn as_name(&self) -> String {
        crate::lexer::unqualify(self).into_owned()
    }
}

fn lower_expr(node: &SyntaxNode) -> Option<Expr> {
    // Compound/block forms and bracketed forms end at the NEXT token (parser.rs uses
    // `(s, span_here().0)` for them); atoms and App/BinOp derive their span otherwise.
    let sp = match node.kind() {
        IF_EXPR | LAMBDA_EXPR | TUPLE_EXPR | RECORD_EXPR | CASE_EXPR | LET_EXPR | DO_EXPR
        | LIST_EXPR | SECTION_EXPR | BORROW_EXPR => span_to_next_token(node),
        _ => node_span(node),
    };
    match node.kind() {
        LITERAL_EXPR => {
            // A negative literal built by `neg_literal` groups two tokens (`-` then the
            // number); a plain literal is one. Negate when the leading token is `-`.
            let toks: Vec<_> = node
                .children_with_tokens()
                .filter_map(|e| e.into_token())
                .filter(|t| !is_trivia(t.kind()))
                .collect();
            // an EMPTY literal is the zero of a prefix negation `-e`: an empty span at the `-`
            if toks.is_empty() {
                // (at the `-` itself: the empty node may sit before the trivia preceding it)
                let mut next = node.next_sibling_or_token();
                while let Some(t) = next.as_ref().and_then(|e| e.as_token()) {
                    if !is_trivia(t.kind()) {
                        break;
                    }
                    next = t.next_sibling_or_token();
                }
                let at = next.map_or(node_span(node).0, |e| usize::from(e.text_range().start()));
                return Some(Expr::Int(0, (at, at)));
            }
            let neg = toks.first().is_some_and(|t| t.text() == "-");
            let lit = if neg { toks.get(1)? } else { toks.first()? };
            let text = lit.text().as_name();
            match lex(&text).ok()?.first()?.tok.clone() {
                Tok::Int(IntLit::Small(n)) => Some(Expr::Int(if neg { -n } else { n }, sp)),
                Tok::Int(IntLit::Big(d)) => Some(Expr::App(
                    Box::new(Expr::Var("bignumFromStr".into(), sp)),
                    Box::new(Expr::Str(if neg { format!("-{d}") } else { d }, sp)),
                    sp,
                )),
                Tok::Float(f) => Some(Expr::Float(if neg { -f } else { f }, sp)),
                Tok::Str(s) => Some(Expr::Str(s, sp)),
                _ => None,
            }
        }
        NAME_EXPR => {
            let tok = head_token(node)?;
            let name = tok.text().as_name();
            Some(if tok.kind() == CONID {
                Expr::Con(name, sp)
            } else {
                Expr::Var(name, sp)
            })
        }
        PAREN_EXPR => lower_expr(&node.children().next()?), // parens are transparent
        APP_EXPR => {
            let mut kids = node.children();
            let f = lower_expr(&kids.next()?)?;
            let a = lower_expr(&kids.next()?)?;
            // `parser.rs`: App span = (f.start, arg.end), so a parenthesized argument
            // contributes its *inner* span (parens are transparent).
            let sp = (f.span().0, a.span().1);
            Some(Expr::App(Box::new(f), Box::new(a), sp))
        }
        BINOP_EXPR => {
            let op = binop_operator(node)?;
            let mut kids = node.children();
            let l = lower_expr(&kids.next()?)?;
            let rhs = lower_expr(&kids.next()?)?;
            // `parser.rs`: BinOp span = (lhs.start, rhs.end) — operand-derived.
            let sp = (l.span().0, rhs.span().1);
            // The same desugarings as `parser.rs`: `:`→`Cons`, `.`→`compose`, `$`→app.
            Some(match op.as_str() {
                ":" => app2(Expr::Con("Cons".into(), sp), l, rhs, sp),
                "." => app2(Expr::Var("compose".into(), sp), l, rhs, sp),
                "$" => Expr::App(Box::new(l), Box::new(rhs), sp),
                // SHORT-CIRCUIT `&&`/`||` → a lazy `if` (mirrors parser.rs::make_binop); the RHS
                // runs only when the LHS doesn't decide the result.
                "&&" => Expr::If(
                    Box::new(l),
                    Box::new(rhs),
                    Box::new(Expr::Con("False".into(), sp)),
                    sp,
                ),
                "||" => Expr::If(
                    Box::new(l),
                    Box::new(Expr::Con("True".into(), sp)),
                    Box::new(rhs),
                    sp,
                ),
                _ => Expr::BinOp(op, Box::new(l), Box::new(rhs), sp),
            })
        }
        IF_EXPR => {
            let mut kids = node.children();
            let c = lower_expr(&kids.next()?)?;
            let t = lower_expr(&kids.next()?)?;
            let e = lower_expr(&kids.next()?)?;
            Some(Expr::If(Box::new(c), Box::new(t), Box::new(e), sp))
        }
        LAMBDA_EXPR => {
            let mut pats = Vec::new();
            let mut body = None;
            for child in node.children() {
                if is_expr_kind(child.kind()) {
                    body = Some(lower_expr(&child)?);
                } else {
                    pats.push(lower_pat(&child)?);
                }
            }
            Some(Expr::Lam(pats, Box::new(body?), sp))
        }
        TUPLE_EXPR => {
            let es: Vec<Expr> = node
                .children()
                .map(|c| lower_expr(&c))
                .collect::<Option<_>>()?;
            // `()`: the unit value, a nullary constructor like `True`
            if es.is_empty() {
                return Some(Expr::Con("()".into(), sp));
            }
            Some(Expr::Tuple(es, sp))
        }
        LIST_EXPR => {
            let elems: Vec<Expr> = node
                .children()
                .map(|c| lower_expr(&c))
                .collect::<Option<_>>()?;
            let is_range = node
                .children_with_tokens()
                .filter_map(|e| e.into_token())
                .any(|t| t.text() == "..");
            if is_range && elems.len() == 2 {
                // `[a..b]` → `range a b`
                let mut it = elems.into_iter();
                Some(app2(
                    Expr::Var("range".into(), sp),
                    it.next()?,
                    it.next()?,
                    sp,
                ))
            } else {
                // `[e1, …]` → `Cons e1 (Cons … Nil)`; `[]` → `Nil`.
                let mut list = Expr::Con("Nil".into(), sp);
                for e in elems.into_iter().rev() {
                    list = app2(Expr::Con("Cons".into(), sp), e, list, sp);
                }
                Some(list)
            }
        }
        SECTION_EXPR => {
            // `(op)` → `\_op0 _op1 -> _op0 op _op1`
            let op = node
                .children_with_tokens()
                .filter_map(|e| e.into_token())
                .filter(|t| !is_trivia(t.kind()))
                .nth(1)? // between '(' and ')'
                .text()
                .to_string();
            let body = Expr::BinOp(
                op,
                Box::new(Expr::Var("_op0".into(), sp)),
                Box::new(Expr::Var("_op1".into(), sp)),
                sp,
            );
            Some(Expr::Lam(
                vec![Pat::Var("_op0".into(), sp), Pat::Var("_op1".into(), sp)],
                Box::new(body),
                sp,
            ))
        }
        RECORD_EXPR => {
            let base = lower_expr(&node.children().next()?)?;
            let mut fields = Vec::new();
            let mut pending: Option<String> = None;
            for el in node.children_with_tokens() {
                match el {
                    rowan::NodeOrToken::Token(t) if t.kind() == IDENT => {
                        pending = Some(t.text().as_name());
                    }
                    rowan::NodeOrToken::Node(n) if is_expr_kind(n.kind()) => {
                        if let Some(name) = pending.take() {
                            fields.push((name, lower_expr(&n)?));
                        }
                    }
                    _ => {}
                }
            }
            Some(match base {
                Expr::Con(name, _) => Expr::RecordCon(name, fields, sp),
                other => Expr::RecordUpd(Box::new(other), fields, sp),
            })
        }
        CASE_EXPR => {
            let mut kids = node.children();
            let scrut = lower_expr(&kids.next()?)?;
            let mut arms = Vec::new();
            // each remaining child is a CASE_ALT wrapping (pattern, body)
            for alt in kids {
                let mut ac = alt.children();
                let pnode = ac.next()?;
                let enode = ac.next()?;
                let body = lower_expr(&enode)?;
                for pat in lower_pat_alts(&pnode)? {
                    arms.push((pat, body.clone()));
                }
            }
            Some(Expr::Case(Box::new(scrut), arms, sp))
        }
        LET_EXPR => {
            let funcs = assemble_funcs(node.children())?;
            let body = lower_expr(&node.children().find(|c| is_expr_kind(c.kind()))?)?;
            Some(Expr::Let(funcs, Box::new(body), sp))
        }
        DO_EXPR => {
            // Desugar strictly via `case` (same as `parser::parse_do`): `pat <- e;
            // rest` → `case e of pat -> rest`; `e; rest` → `case e of _ -> rest`;
            // the last statement is the block's value.
            let stmts: Vec<DoStmt> = node
                .children()
                .map(|c| lower_stmt(&c))
                .collect::<Option<_>>()?;
            let mut it = stmts.into_iter().rev();
            let mut acc = match it.next()? {
                DoStmt::Expr(e) => e,
                DoStmt::Bind(..) | DoStmt::Let(..) => return None, // can't end in `<-` or `let`
            };
            for stmt in it {
                acc = match stmt {
                    DoStmt::Let(binds) => Expr::Let(binds, Box::new(acc), sp),
                    DoStmt::Bind(k, p, e) => desugar_bind(k, p, e, acc, sp),
                    DoStmt::Expr(e) => desugar_bind(BindKind::Io, Pat::Wild(sp), e, acc, sp),
                };
            }
            Some(acc)
        }
        BORROW_EXPR => {
            // children: buffer expr, then body expr; the `p` name is the bare IDENT token.
            let mut exprs = node.children().filter(|c| is_expr_kind(c.kind()));
            let buf = lower_expr(&exprs.next()?)?;
            let body = lower_expr(&exprs.next()?)?;
            let ptr = node
                .children_with_tokens()
                .filter_map(|e| e.into_token())
                .find(|t| t.kind() == IDENT)?
                .text()
                .to_string();
            Some(crate::ast::desugar_borrow(buf, ptr, body, sp))
        }
        _ => None,
    }
}

fn lower_stmt(node: &SyntaxNode) -> Option<DoStmt> {
    match node.kind() {
        BIND_STMT => {
            let pat = node.children().find(|c| !is_expr_kind(c.kind()))?;
            let e = node.children().find(|c| is_expr_kind(c.kind()))?;
            Some(DoStmt::Bind(
                bind_kind_of(node),
                lower_pat(&pat)?,
                lower_expr(&e)?,
            ))
        }
        EXPR_STMT => Some(DoStmt::Expr(lower_expr(&node.children().next()?)?)),
        LET_STMT => Some(DoStmt::Let(assemble_funcs(node.children())?)),
        _ => None,
    }
}

/// Lower a CST pattern node to `ast::Pat` (one pattern: no or-pattern alternatives).
fn lower_pat(node: &SyntaxNode) -> Option<Pat> {
    let mut alts = lower_pat_alts(node)?;
    if alts.len() == 1 {
        alts.pop()
    } else {
        None
    }
}

/// Lower a CST pattern node to its or-pattern alternatives (`parser::parse_or_pat`).
fn lower_pat_alts(node: &SyntaxNode) -> Option<Vec<Pat>> {
    let sp = node_span(node);
    match node.kind() {
        WILD_PAT => Some(vec![Pat::Wild(sp)]),
        VAR_PAT => Some(vec![Pat::Var(head_token(node)?.text().as_name(), sp)]),
        LIT_PAT => {
            // a negative integer pattern groups two tokens (`-` then the integer); negate
            // when the leading token is `-` (mirrors the LITERAL_EXPR lowering).
            let toks: Vec<_> = node
                .children_with_tokens()
                .filter_map(|e| e.into_token())
                .filter(|t| !is_trivia(t.kind()))
                .collect();
            let neg = toks.first().is_some_and(|t| t.text() == "-");
            let tok = if neg { toks.get(1)? } else { toks.first()? };
            match lex(tok.text()).ok()?.first()?.tok.clone() {
                Tok::Int(IntLit::Small(n)) => Some(vec![Pat::Int(if neg { -n } else { n }, sp)]),
                Tok::Str(s) => Some(vec![Pat::Str(s, sp)]),
                _ => None,
            }
        }
        CON_PAT => {
            let name = head_token(node)?.text().as_name();
            let args: Vec<Vec<Pat>> = node
                .children()
                .map(|c| lower_pat_alts(&c))
                .collect::<Option<_>>()?;
            // `parser.rs`: an APPLIED constructor (only produced by `parse_pat`) spans to
            // the next token. A NULLARY constructor spans to the next token only in
            // *pattern* position (a `case` arm, a tuple element or an or-pattern alternative,
            // all `parse_pat`); as a clause/lambda parameter or a constructor argument
            // (`parse_apat`) it is just its token.
            let pattern_pos = matches!(
                node.parent().map(|p| p.kind()),
                Some(CASE_ALT | TUPLE_PAT | OR_PAT)
            );
            let sp = if args.is_empty() && !pattern_pos {
                node_span(node)
            } else {
                span_to_next_token(node)
            };
            let combos = crate::ast::pat_product(args)?;
            Some(
                combos
                    .into_iter()
                    .map(|a| Pat::Con(name.clone(), a, sp))
                    .collect(),
            )
        }
        TUPLE_PAT => {
            let mut ps: Vec<Vec<Pat>> = node
                .children()
                .map(|c| lower_pat_alts(&c))
                .collect::<Option<_>>()?;
            if ps.is_empty() {
                // `()`: the unit pattern
                Some(vec![Pat::Con(
                    "()".into(),
                    Vec::new(),
                    span_to_next_token(node),
                )])
            } else if ps.len() == 1 {
                ps.pop()
            } else {
                let sp = span_to_next_token(node);
                let combos = crate::ast::pat_product(ps)?;
                Some(combos.into_iter().map(|c| Pat::Tuple(c, sp)).collect())
            }
        }
        OR_PAT => {
            let mut alts = Vec::new();
            for c in node.children() {
                alts.extend(lower_pat_alts(&c)?);
            }
            (alts.len() <= crate::ast::MAX_OR_ALTS && crate::ast::or_binders_agree(&alts))
                .then_some(alts)
        }
        _ => None,
    }
}

/// Zero every span in an expression, so two ASTs can be compared for STRUCTURAL
/// equality (the token-driven parser and the recursive-descent parser number spans
/// from different origins).
fn zero_spans(e: &mut Expr) {
    let z = (0usize, 0usize);
    match e {
        Expr::Int(_, s)
        | Expr::Float(_, s)
        | Expr::Str(_, s)
        | Expr::Var(_, s)
        | Expr::Con(_, s) => {
            *s = z;
        }
        Expr::App(a, b, s) | Expr::BinOp(_, a, b, s) => {
            *s = z;
            zero_spans(a);
            zero_spans(b);
        }
        Expr::If(a, b, c, s) => {
            *s = z;
            zero_spans(a);
            zero_spans(b);
            zero_spans(c);
        }
        Expr::Tuple(es, s) => {
            *s = z;
            es.iter_mut().for_each(zero_spans);
        }
        Expr::Lam(pats, b, s) => {
            *s = z;
            pats.iter_mut().for_each(zero_pat);
            zero_spans(b);
        }
        Expr::Let(funcs, b, s) => {
            *s = z;
            funcs.iter_mut().for_each(zero_func);
            zero_spans(b);
        }
        Expr::Case(sc, arms, s) => {
            *s = z;
            zero_spans(sc);
            arms.iter_mut().for_each(|(p, e)| {
                zero_pat(p);
                zero_spans(e);
            });
        }
        Expr::RecordCon(_, fs, s) => {
            *s = z;
            fs.iter_mut().for_each(|(_, e)| zero_spans(e));
        }
        Expr::RecordUpd(b, fs, s) => {
            *s = z;
            zero_spans(b);
            fs.iter_mut().for_each(|(_, e)| zero_spans(e));
        }
    }
}

fn zero_pat(p: &mut Pat) {
    let z = (0usize, 0usize);
    match p {
        Pat::Wild(s) | Pat::Var(_, s) | Pat::Int(_, s) | Pat::Str(_, s) => *s = z,
        Pat::Con(_, ps, s) | Pat::Tuple(ps, s) => {
            *s = z;
            ps.iter_mut().for_each(zero_pat);
        }
    }
}

/// Zero the spans of a `let`/`where` binding (its clauses' patterns and bodies).
fn zero_func(f: &mut Func) {
    f.span = (0, 0);
    for c in &mut f.clauses {
        c.span = (0, 0);
        c.pats.iter_mut().for_each(zero_pat);
        match &mut c.body {
            Body::Plain(e) => zero_spans(e),
            Body::Guarded(arms) => arms.iter_mut().for_each(|(g, r)| {
                zero_spans(g);
                zero_spans(r);
            }),
        }
        c.wher.iter_mut().for_each(zero_func);
    }
}

/// The recursive-descent parser's `ast::Expr` for the expression `src` (wrapped as
/// `main = src`), spans zeroed.
fn parser_expr(src: &str) -> Option<Expr> {
    let wrapped = format!("main = {src}\n");
    let toks = lex(&wrapped).ok()?;
    let lines = LineMap::new(&wrapped);
    let lt = crate::layout::layout(&toks, &lines);
    let (module, _errs) = crate::parser::parse_module_resilient(&lt);
    let main = module.funcs.iter().find(|f| f.name == "main")?;
    match &main.clauses.first()?.body {
        crate::ast::Body::Plain(e) => {
            let mut e = e.clone();
            zero_spans(&mut e);
            Some(e)
        }
        crate::ast::Body::Guarded(_) => None,
    }
}

/// Whether the token-driven CST parser + lowering reproduces the recursive-descent
/// parser's AST for the expression `src` (structurally, spans ignored). Used by the
/// differential test that gates the pipeline flip. `false` when `src` uses a
/// construct outside the supported subset (so the corpus stays honest).
pub fn expr_matches_parser(src: &str) -> bool {
    let wrapped = format!("main = {src}\n");
    let Some((cst, full)) = parse_expr_cst(&wrapped) else {
        return false;
    };
    if !full {
        return false;
    }
    let Some(node) = cst.children().next() else {
        return false;
    };
    let Some(mut lowered) = lower_expr(&node) else {
        return false;
    };
    zero_spans(&mut lowered);
    parser_expr(src).is_some_and(|expected| expected == lowered)
}

// === Stage 3f: types + declarations → ast::Module, and the module differential ===

fn is_type_kind(k: SyntaxKind) -> bool {
    matches!(
        k,
        TYPE_CON
            | TYPE_VAR
            | TYPE_APP
            | TYPE_ARROW
            | TYPE_TUPLE
            | TYPE_UNIT
            | TYPE_NAMED
            | TYPE_REFINE
    )
}

fn mult_of(text: &str) -> crate::ast::Mult {
    match text.trim_start_matches('%') {
        "1" => crate::ast::Mult::One,
        "0.5" => crate::ast::Mult::Half,
        _ => crate::ast::Mult::Many,
    }
}

fn lower_type(node: &SyntaxNode) -> Option<crate::ast::Type> {
    use crate::ast::Type;
    match node.kind() {
        TYPE_CON => Some(Type::Con(head_token(node)?.text().as_name())),
        TYPE_VAR => Some(Type::Var(head_token(node)?.text().as_name())),
        TYPE_UNIT => Some(Type::Unit),
        // a named or refined signature position: its type (`sig_refinement` reads the rest)
        TYPE_NAMED | TYPE_REFINE => lower_type(&node.children().find(|c| is_type_kind(c.kind()))?),
        TYPE_APP => {
            let mut kids = node.children();
            let f = lower_type(&kids.next()?)?;
            let a = lower_type(&kids.next()?)?;
            Some(Type::App(Box::new(f), Box::new(a)))
        }
        TYPE_TUPLE => {
            let ts: Option<Vec<Type>> = node.children().map(|c| lower_type(&c)).collect();
            Some(Type::Tuple(ts?))
        }
        TYPE_ARROW => {
            let mult = node
                .children_with_tokens()
                .filter_map(|e| e.into_token())
                .find(|t| t.text().starts_with('%'))
                .map_or(crate::ast::Mult::Many, |t| mult_of(t.text()));
            let mut kids = node.children();
            let from = lower_type(&kids.next()?)?;
            let to = lower_type(&kids.next()?)?;
            Some(Type::Arrow {
                mult,
                from: Box::new(from),
                to: Box::new(to),
            })
        }
        _ => None,
    }
}

/// `(class, var)` pairs from a constraint context type (`Eq a` → `[(Eq, a)]`,
/// `(Eq a, Ord b)` → both), mirroring `parser::context_constraints`.
fn constraints_of(t: &crate::ast::Type) -> Vec<(String, String)> {
    use crate::ast::Type;
    let mut out = Vec::new();
    fn one(t: &Type, out: &mut Vec<(String, String)>) {
        match t {
            Type::App(f, a) => {
                if let (Some(c), Type::Var(v)) = (f.head_con(), a.as_ref()) {
                    out.push((c.to_string(), v.clone()));
                }
            }
            Type::Tuple(ts) => ts.iter().for_each(|x| one(x, out)),
            _ => {}
        }
    }
    one(t, &mut out);
    out
}

/// `(name, class constraints, type)` of a signature.
type SigParts = (String, Vec<(String, String)>, crate::ast::Type);

fn lower_sig(node: &SyntaxNode) -> Option<SigParts> {
    let name = node
        .children_with_tokens()
        .filter_map(|e| e.into_token())
        .find(|t| matches!(t.kind(), IDENT | OPER))?
        .text()
        .to_string();
    let constraints = node
        .children()
        .find(|c| c.kind() == CONSTRAINT)
        .and_then(|c| lower_type(&c.children().next()?))
        .map(|t| constraints_of(&t))
        .unwrap_or_default();
    let ty_node = node.children().find(|c| is_type_kind(c.kind()))?;
    Some((name, constraints, lower_type(&ty_node)?))
}

fn lower_clause(node: &SyntaxNode) -> Option<(String, Clause)> {
    let sp = span_to_next_token(node);
    let name = node
        .children_with_tokens()
        .filter_map(|e| e.into_token())
        .find(|t| matches!(t.kind(), IDENT | OPER))?
        .text()
        .to_string();
    let mut pats = Vec::new();
    let mut guards: Vec<(Expr, Expr)> = Vec::new();
    let mut plain: Option<Expr> = None;
    let mut wher: Vec<Func> = Vec::new();
    for c in node.children() {
        match c.kind() {
            GUARD => {
                let mut g = c.children();
                guards.push((lower_expr(&g.next()?)?, lower_expr(&g.next()?)?));
            }
            WHERE => wher = assemble_funcs(c.children())?,
            k if is_expr_kind(k) => plain = Some(lower_expr(&c)?),
            _ => pats.push(lower_pat(&c)?),
        }
    }
    let body = if guards.is_empty() {
        Body::Plain(plain?)
    } else {
        Body::Guarded(guards)
    };
    Some((
        name,
        Clause {
            pats,
            body,
            wher,
            span: sp,
        },
    ))
}

/// The non-trivia tokens directly under `node` (not inside a child node).
fn direct_tokens(node: &SyntaxNode) -> impl Iterator<Item = rowan::SyntaxToken<AxionLang>> + '_ {
    node.children_with_tokens()
        .filter_map(|e| e.into_token())
        .filter(|t| !is_trivia(t.kind()))
}

fn first_kind_token(node: &SyntaxNode, kind: SyntaxKind) -> Option<String> {
    direct_tokens(node)
        .find(|t| t.kind() == kind)
        .map(|t| t.text().as_name())
}

/// The refinements of a top-level signature (`refine.rs`): each named or refined position of
/// its arrow spine, as `parser::parse_sig_param` records them (empty lists when it has none).
fn sig_refinement(sig: &SyntaxNode) -> Option<crate::ast::Refinement> {
    let (name, _, _) = lower_sig(sig)?;
    let mut node = sig.children().find(|c| is_type_kind(c.kind()))?;
    let mut names = Vec::new();
    let mut preds = Vec::new();
    let mut pos = 0;
    loop {
        let (param, next) = if node.kind() == TYPE_ARROW {
            let mut kids = node.children();
            (kids.next()?, kids.next())
        } else {
            (node.clone(), None)
        };
        match param.kind() {
            TYPE_NAMED => names.push((pos, head_token(&param)?.text().as_name())),
            TYPE_REFINE => {
                let binder = direct_tokens(&param)
                    .find(|t| t.kind() == IDENT)?
                    .text()
                    .to_string();
                let ty = lower_type(&param.children().find(|c| is_type_kind(c.kind()))?)?;
                let pred = lower_expr(&param.children().find(|c| is_expr_kind(c.kind()))?)?;
                names.push((pos, binder.clone()));
                preds.push(crate::ast::RefinePred {
                    pos,
                    binder,
                    ty,
                    pred,
                    span: node_span(&param),
                    dynamic: false,
                });
            }
            _ => {}
        }
        match next {
            Some(n) => {
                node = n;
                pos += 1;
            }
            None => break,
        }
    }
    Some(crate::ast::Refinement {
        func: name,
        names,
        preds,
    })
}

/// Does a signature use the top-level-only syntax (`x:T`, `{x:T | p}`)?
fn has_refinement_syntax(sig: &SyntaxNode) -> bool {
    sig.descendants()
        .any(|n| matches!(n.kind(), TYPE_NAMED | TYPE_REFINE))
}

/// Assemble a run of `SIG`/`FUN_CLAUSE` nodes into `Func`s by name and first-mention
/// order, exactly as `parser::assemble` does. Shared by the module and instance bodies.
/// A nested (`where`/`let`/instance) signature may not carry refinements: the parse is then
/// not lowered here, and the recursive-descent parser reports it.
fn assemble_funcs(decls: impl Iterator<Item = SyntaxNode>) -> Option<Vec<Func>> {
    assemble_funcs_at(decls, false)
}

fn assemble_funcs_at(decls: impl Iterator<Item = SyntaxNode>, top: bool) -> Option<Vec<Func>> {
    let mut funcs: Vec<Func> = Vec::new();
    let mut index: crate::fxhash::HashMap<String, usize> = crate::fxhash::HashMap::default();
    for decl in decls {
        if decl.kind() == SIG && !top && has_refinement_syntax(&decl) {
            return None;
        }
        let name = match decl.kind() {
            SIG => lower_sig(&decl)?.0,
            FUN_CLAUSE => lower_clause(&decl)?.0,
            _ => continue,
        };
        let i = *index.entry(name.clone()).or_insert_with(|| {
            funcs.push(Func {
                name: name.clone(),
                sig: None,
                clauses: Vec::new(),
                span: (0, 0),
                constraints: Vec::new(),
            });
            funcs.len() - 1
        });
        match decl.kind() {
            SIG => {
                let (_, constraints, ty) = lower_sig(&decl)?;
                funcs[i].sig = Some(ty);
                funcs[i].constraints = constraints;
            }
            FUN_CLAUSE => {
                // `Func.span` mirrors `parser::assemble`: the first clause's span.
                let clause = lower_clause(&decl)?.1;
                if funcs[i].span == (0, 0) {
                    funcs[i].span = clause.span;
                }
                funcs[i].clauses.push(clause);
            }
            _ => {}
        }
    }
    Some(funcs)
}

/// Lower a token-driven module CST to `ast::Module`.
fn lower_module(cst: &SyntaxNode) -> Option<crate::ast::Module> {
    // the tree's non-trivia tokens, in order, for `node_span`/`span_to_next_token` (each a binary
    // search instead of a walk under the node: quadratic in a nested `let … in` chain)
    let solid: Vec<(usize, usize)> = cst
        .descendants_with_tokens()
        .filter_map(|e| e.into_token())
        .filter(|t| !is_trivia(t.kind()))
        .map(|t| {
            let r = t.text_range();
            (usize::from(r.start()), usize::from(r.end()))
        })
        .collect();
    let prev = SOLID_TOKENS.with(|c| c.replace(Some(solid)));
    let out = lower_module_in(cst);
    SOLID_TOKENS.with(|c| c.replace(prev));
    out
}

/// A token's (start, end) offsets.
type TokRange = (usize, usize);

thread_local! {
    /// The non-trivia token ranges of the tree `lower_module` is lowering (see there).
    static SOLID_TOKENS: std::cell::RefCell<Option<Vec<TokRange>>> =
        const { std::cell::RefCell::new(None) };
}

/// `node`'s first and last non-trivia token ranges, from the tree's token index when one is
/// set; `None` for a node with no such token. `Err(())` when no index is set.
fn solid_bounds(node: &SyntaxNode) -> Result<Option<(TokRange, TokRange)>, ()> {
    SOLID_TOKENS.with(|c| {
        let c = c.borrow();
        let v = c.as_ref().ok_or(())?;
        let r = node.text_range();
        let (a, b) = (usize::from(r.start()), usize::from(r.end()));
        let i = v.partition_point(|t| t.0 < a);
        let j = v.partition_point(|t| t.1 <= b);
        Ok((i < j).then(|| (v[i], v[j - 1])))
    })
}

/// The start of the first non-trivia token at or after `at`, from the tree's token index.
fn solid_start_from(at: usize) -> Option<usize> {
    SOLID_TOKENS.with(|c| {
        let c = c.borrow();
        let v = c.as_ref()?;
        v.get(v.partition_point(|t| t.0 < at)).map(|t| t.0)
    })
}

fn lower_module_in(cst: &SyntaxNode) -> Option<crate::ast::Module> {
    use crate::ast;
    let funcs = assemble_funcs_at(cst.children(), true)?;
    let mut refinements = Vec::new();
    for decl in cst.children().filter(|d| d.kind() == SIG) {
        let r = sig_refinement(&decl)?;
        if !r.names.is_empty() || !r.preds.is_empty() {
            refinements.push(r);
        }
    }
    let mut m = ast::Module {
        name: None,
        imports: Vec::new(),
        funcs,
        datas: Vec::new(),
        foreigns: Vec::new(),
        foreign_structs: Vec::new(),
        foreign_enums: Vec::new(),
        classes: Vec::new(),
        instances: Vec::new(),
        level_ceiling: None,
        refinements,
        bounds_proven: Vec::new(),
        nowrap_ops: Vec::new(),
        total: Vec::new(),
        pure: Vec::new(),
        contracts: Vec::new(),
        lends: Default::default(),
    };
    for decl in cst.children() {
        match decl.kind() {
            DATA_DECL => m.datas.push(lower_data(&decl)?),
            CLASS_DECL => m.classes.push(lower_class(&decl)?),
            INSTANCE_DECL => m.instances.push(lower_instance(&decl)?),
            FOREIGN_DECL => m.foreigns.push(lower_foreign(&decl)?),
            FOREIGN_STRUCT => m.foreign_structs.push(lower_foreign_struct(&decl)?),
            FOREIGN_ENUM => m.foreign_enums.push(lower_foreign_enum(&decl)?),
            IMPORT_DECL => m.imports.push(lower_import(&decl)),
            MODULE_HEADER => m.name = Some(lower_module_name(&decl)),
            _ => {}
        }
    }
    Some(m)
}

fn lower_data(node: &SyntaxNode) -> Option<crate::ast::DataDecl> {
    let mut name = None;
    let mut params = Vec::new();
    let mut deriving = Vec::new();
    let mut seen_eq = false;
    let mut in_deriving = false;
    for t in direct_tokens(node) {
        let text = t.text();
        if !seen_eq {
            match t.kind() {
                CONID if name.is_none() => name = Some(text.to_string()),
                IDENT => params.push(text.to_string()),
                PUNCT if text == "=" => seen_eq = true,
                _ => {}
            }
        } else if in_deriving {
            if t.kind() == CONID {
                deriving.push(text.to_string());
            }
        } else if t.kind() == IDENT && text == "deriving" {
            in_deriving = true;
        }
    }
    let cons: Option<Vec<_>> = node
        .children()
        .filter(|c| c.kind() == CON_DECL)
        .map(|c| lower_con(&c))
        .collect();
    Some(crate::ast::DataDecl {
        name: name?,
        params,
        cons: cons?,
        deriving,
        span: span_to_next_token(node),
    })
}

fn lower_con(node: &SyntaxNode) -> Option<crate::ast::ConDecl> {
    let name = first_kind_token(node, CONID)?;
    let fields: Option<Vec<_>> = node
        .children()
        .filter(|c| c.kind() == FIELD)
        .map(|c| lower_field(&c))
        .collect();
    Some(crate::ast::ConDecl {
        name,
        fields: fields?,
    })
}

fn lower_field(node: &SyntaxNode) -> Option<crate::ast::Field> {
    let name = first_kind_token(node, IDENT).unwrap_or_default(); // "" for positional
    let ty = lower_type(&node.children().find(|c| is_type_kind(c.kind()))?)?;
    let mult = direct_tokens(node)
        .find(|t| t.text().starts_with('%'))
        .map_or(crate::ast::Mult::Many, |t| mult_of(t.text()));
    Some(crate::ast::Field { name, ty, mult })
}

fn lower_class(node: &SyntaxNode) -> Option<crate::ast::ClassDecl> {
    let name = first_kind_token(node, CONID)?;
    let tyvar = first_kind_token(node, IDENT)?;
    let methods: Option<Vec<_>> = node
        .children()
        .filter(|c| c.kind() == METHOD_SIG)
        .map(|m| {
            let mname = first_kind_token(&m, IDENT)?;
            let ty = lower_type(&m.children().find(|c| is_type_kind(c.kind()))?)?;
            Some((mname, ty))
        })
        .collect();
    Some(crate::ast::ClassDecl {
        name,
        tyvar,
        methods: methods?,
        span: span_to_next_token(node),
    })
}

fn lower_instance(node: &SyntaxNode) -> Option<crate::ast::InstanceDecl> {
    let constraints = node
        .children()
        .find(|c| c.kind() == CONSTRAINT)
        .and_then(|c| lower_type(&c.children().next()?))
        .map(|t| constraints_of(&t))
        .unwrap_or_default();
    let class_name = first_kind_token(node, CONID)?;
    let head_ty = lower_type(&node.children().find(|c| is_type_kind(c.kind()))?)?;
    let ty_head = head_ty.head_con()?.to_string();
    let methods = assemble_funcs(node.children())?;
    Some(crate::ast::InstanceDecl {
        class_name,
        ty_head,
        head_ty,
        constraints,
        methods,
        span: span_to_next_token(node),
    })
}

fn lower_foreign_enum(node: &SyntaxNode) -> Option<crate::ast::ForeignEnum> {
    let toks: Vec<_> = direct_tokens(node).collect();
    // first CONID is the enum name; each later CONID is a member, optionally `= <int>`.
    let mut i = 0;
    while i < toks.len() && toks[i].kind() != CONID {
        i += 1;
    }
    let name = toks.get(i)?.text().as_name();
    i += 1;
    let mut members = Vec::new();
    let mut next_val = 0i64;
    while i < toks.len() {
        if toks[i].kind() == CONID {
            let mname = toks[i].text().as_name();
            i += 1;
            let val = if toks.get(i).is_some_and(|t| t.text() == "=") {
                let lit = toks.get(i + 1)?;
                i += 2;
                match lex(lit.text()).ok()?.first()?.tok.clone() {
                    Tok::Int(IntLit::Small(n)) => n,
                    _ => return None,
                }
            } else {
                next_val
            };
            next_val = val + 1;
            members.push((mname, val));
        } else {
            i += 1;
        }
    }
    Some(crate::ast::ForeignEnum {
        name,
        members,
        span: span_to_next_token(node),
    })
}

fn lower_foreign_struct(node: &SyntaxNode) -> Option<crate::ast::ForeignStruct> {
    let name = first_kind_token(node, CONID)?;
    let fields: Option<Vec<_>> = node
        .children()
        .filter(|c| c.kind() == FIELD)
        .map(|c| lower_field(&c))
        .collect();
    Some(crate::ast::ForeignStruct {
        name,
        fields: fields?,
        span: span_to_next_token(node),
    })
}

fn lower_foreign(node: &SyntaxNode) -> Option<crate::ast::Foreign> {
    // A string BEFORE the name is the library path; one AFTER it (past `=`) is the C-symbol
    // alias. Walk the direct tokens in order, splitting the two literals by the name's position.
    let str_of = |t: &rowan::SyntaxToken<AxionLang>| match lex(t.text()).ok()?.first()?.tok.clone()
    {
        Tok::Str(s) => Some(s),
        _ => None,
    };
    // Two direct IDENTs means the first is the `pure` marker (see `foreign_decl`).
    let idents: Vec<String> = direct_tokens(node)
        .filter(|t| t.kind() == IDENT)
        .map(|t| t.text().as_name())
        .collect();
    let pure = idents.len() == 2 && idents[0] == "pure";
    let name = idents.last()?.clone();
    let mut lib = None;
    let mut symbol = None;
    let mut idents_seen = 0;
    let mut seen_name = false;
    for t in direct_tokens(node) {
        if t.kind() == IDENT {
            idents_seen += 1;
            seen_name = idents_seen == idents.len();
        } else if t.kind() == LITERAL {
            if seen_name {
                symbol = str_of(&t);
            } else {
                lib = str_of(&t);
            }
        }
    }
    let sig = lower_type(&node.children().find(|c| is_type_kind(c.kind()))?)?;
    Some(crate::ast::Foreign {
        name,
        symbol,
        sig,
        lib,
        pure,
        span: span_to_next_token(node),
    })
}

fn lower_import(node: &SyntaxNode) -> crate::ast::ImportDecl {
    let qualified = direct_tokens(node).any(|t| t.text() == "qualified");
    let mut module = Vec::new();
    let mut alias = None;
    let mut after_as = false;
    for t in direct_tokens(node) {
        match t.text() {
            "import" | "qualified" | "." => {}
            "as" => after_as = true,
            _ if matches!(t.kind(), IDENT | CONID) => {
                if after_as {
                    alias = Some(t.text().as_name());
                } else {
                    module.push(t.text().as_name());
                }
            }
            _ => {}
        }
    }
    crate::ast::ImportDecl {
        module,
        qualified,
        alias,
        span: (0, 0),
    }
}

fn lower_module_name(node: &SyntaxNode) -> Vec<String> {
    direct_tokens(node)
        .filter(|t| matches!(t.kind(), IDENT | CONID))
        .map(|t| t.text().as_name())
        .collect()
}

/// Parse a whole module via the token-driven parser and lower it to `ast::Module`,
/// returning `Some` only when the ENTIRE input parsed within the grammar (no leftover
/// real tokens). This is the primary parse path the pipeline is flipped onto; a
/// malformed file yields `None`, and the caller falls back to the recursive-descent
/// parser for error reporting and declaration-level recovery.
pub fn parse_module_full(src: &str) -> Option<crate::ast::Module> {
    let (cst, full) = parse_module_cst(src);
    if !full {
        return None;
    }
    lower_module(&cst)
}

fn parse_module_cst(src: &str) -> (SyntaxNode, bool) {
    // Recovering lex: illegal characters are skipped (they survive as trivia) instead of
    // aborting, so `parse_recover` stays useful on a buffer with a stray bad character.
    let (raw, lex_errs) = crate::lexer::lex_recover(src);
    let lines = LineMap::new(src);
    let toks = layout::layout(&raw, &lines);
    let mut p = ExprParser {
        src,
        toks: &toks,
        pos: 0,
        cursor: 0,
        b: GreenNodeBuilder::new(),
        ok: true,
        fixities: crate::parser::scan_fixities(&toks),
        sig_on: false,
    };
    p.b.start_node(MODULE.into());
    p.block(ExprParser::top_decl);
    let leftover_real = p.toks[p.pos..]
        .iter()
        .any(|s| matches!(s.tok, LTok::Tok(_)));
    // A lex error makes the parse non-`full`, so `module_matches_parser` (the flip's
    // differential gate) still demands a completely clean parse.
    let full = p.ok && !leftover_real && lex_errs.is_empty();
    p.trivia(src.len());
    p.b.finish_node();
    (SyntaxNode::new_root(p.b.finish()), full)
}

fn zero_module(m: &mut crate::ast::Module) {
    m.funcs.iter_mut().for_each(zero_func);
    m.datas.iter_mut().for_each(|d| d.span = (0, 0));
    m.classes.iter_mut().for_each(|c| c.span = (0, 0));
    m.foreigns.iter_mut().for_each(|f| f.span = (0, 0));
    m.foreign_structs.iter_mut().for_each(|s| s.span = (0, 0));
    m.foreign_enums.iter_mut().for_each(|e| e.span = (0, 0));
    m.imports.iter_mut().for_each(|i| i.span = (0, 0));
    for inst in &mut m.instances {
        inst.span = (0, 0);
        inst.methods.iter_mut().for_each(zero_func);
    }
}

/// Whether the token-driven module parser + lowering reproduces the recursive-descent
/// parser's `ast::Module` for `src` (structurally, spans ignored). The gate that will
/// authorise flipping the pipeline onto the CST. `false` for modules using constructs
/// outside the current subset (declarations other than functions/signatures).
pub fn module_matches_parser(src: &str) -> bool {
    let (cst, full) = parse_module_cst(src);
    if !full {
        return false;
    }
    let Some(mut got) = lower_module(&cst) else {
        return false;
    };
    zero_module(&mut got);

    let Ok(raw) = lex(src) else { return false };
    let lines = LineMap::new(src);
    let lt = layout::layout(&raw, &lines);
    let (mut expected, _errs) = crate::parser::parse_module_resilient(&lt);
    zero_module(&mut expected);

    got == expected
}

/// Collect every AST node's `(kind, span)` in pre-order (same traversal for both parsers,
/// so the two lists align since the trees are structurally identical). Used to pinpoint
/// the first span that differs between the token-driven and recursive-descent ASTs.
fn collect_module_spans(m: &crate::ast::Module) -> Vec<(&'static str, crate::ast::Span)> {
    let mut out = Vec::new();
    for f in &m.funcs {
        for c in &f.clauses {
            collect_clause_spans(c, &mut out);
        }
    }
    // Declaration-level spans are semantic too (diagnostics render them — e.g. AX0400 on
    // an instance), so the exactness gate must cover them.
    for d in &m.datas {
        out.push(("Data", d.span));
    }
    for c in &m.classes {
        out.push(("Class", c.span));
    }
    for i in &m.instances {
        out.push(("Instance", i.span));
        for meth in &i.methods {
            for c in &meth.clauses {
                collect_clause_spans(c, &mut out);
            }
        }
    }
    for fo in &m.foreigns {
        out.push(("Foreign", fo.span));
    }
    out
}

fn collect_clause_spans(c: &crate::ast::Clause, out: &mut Vec<(&'static str, crate::ast::Span)>) {
    for p in &c.pats {
        collect_pat_spans(p, out);
    }
    out.push(("Clause", c.span));
    match &c.body {
        crate::ast::Body::Plain(e) => collect_expr_spans(e, out),
        crate::ast::Body::Guarded(arms) => {
            for (g, r) in arms {
                collect_expr_spans(g, out);
                collect_expr_spans(r, out);
            }
        }
    }
    for w in &c.wher {
        for wc in &w.clauses {
            collect_clause_spans(wc, out);
        }
    }
}

fn collect_pat_spans(p: &crate::ast::Pat, out: &mut Vec<(&'static str, crate::ast::Span)>) {
    use crate::ast::Pat;
    match p {
        Pat::Wild(s) => out.push(("Wild", *s)),
        Pat::Var(_, s) => out.push(("PatVar", *s)),
        Pat::Int(_, s) => out.push(("PatInt", *s)),
        Pat::Str(_, s) => out.push(("PatStr", *s)),
        Pat::Con(_, ps, s) => {
            out.push(("PatCon", *s));
            for sub in ps {
                collect_pat_spans(sub, out);
            }
        }
        Pat::Tuple(ps, s) => {
            out.push(("PatTuple", *s));
            for sub in ps {
                collect_pat_spans(sub, out);
            }
        }
    }
}

fn collect_expr_spans(e: &crate::ast::Expr, out: &mut Vec<(&'static str, crate::ast::Span)>) {
    use crate::ast::Expr;
    match e {
        Expr::Int(_, s) => out.push(("Int", *s)),
        Expr::Float(_, s) => out.push(("Float", *s)),
        Expr::Str(_, s) => out.push(("Str", *s)),
        Expr::Var(_, s) => out.push(("Var", *s)),
        Expr::Con(_, s) => out.push(("Con", *s)),
        Expr::App(f, x, s) => {
            out.push(("App", *s));
            collect_expr_spans(f, out);
            collect_expr_spans(x, out);
        }
        Expr::BinOp(_, a, b, s) => {
            out.push(("BinOp", *s));
            collect_expr_spans(a, out);
            collect_expr_spans(b, out);
        }
        Expr::If(c, t, el, s) => {
            out.push(("If", *s));
            collect_expr_spans(c, out);
            collect_expr_spans(t, out);
            collect_expr_spans(el, out);
        }
        Expr::Let(funcs, body, s) => {
            out.push(("Let", *s));
            for f in funcs {
                for c in &f.clauses {
                    collect_clause_spans(c, out);
                }
            }
            collect_expr_spans(body, out);
        }
        Expr::Case(scrut, arms, s) => {
            out.push(("Case", *s));
            collect_expr_spans(scrut, out);
            for (p, r) in arms {
                collect_pat_spans(p, out);
                collect_expr_spans(r, out);
            }
        }
        Expr::Tuple(es, s) => {
            out.push(("Tuple", *s));
            for e in es {
                collect_expr_spans(e, out);
            }
        }
        Expr::RecordCon(_, fields, s) => {
            out.push(("RecordCon", *s));
            for (_, e) in fields {
                collect_expr_spans(e, out);
            }
        }
        Expr::RecordUpd(base, fields, s) => {
            out.push(("RecordUpd", *s));
            collect_expr_spans(base, out);
            for (_, e) in fields {
                collect_expr_spans(e, out);
            }
        }
        Expr::Lam(ps, body, s) => {
            out.push(("Lam", *s));
            for p in ps {
                collect_pat_spans(p, out);
            }
            collect_expr_spans(body, out);
        }
    }
}

/// The first node whose span differs between the token-driven and recursive-descent
/// ASTs, rendered as `kind got(a,b)="text" exp(c,d)="text"` — the precise target for a
/// span fix. `None` when the two are byte-identical (the flip gate). Diagnostic helper.
pub fn first_span_mismatch(src: &str) -> Option<String> {
    let (cst, full) = parse_module_cst(src);
    if !full {
        return Some("<not full>".to_string());
    }
    let got = lower_module(&cst)?;
    let Ok(raw) = lex(src) else { return None };
    let lines = LineMap::new(src);
    let lt = layout::layout(&raw, &lines);
    let (expected, _errs) = crate::parser::parse_module_resilient(&lt);
    let gs = collect_module_spans(&got);
    let es = collect_module_spans(&expected);
    let text = |sp: (usize, usize)| src.get(sp.0..sp.1).unwrap_or("<oob>").to_string();
    for (i, (gk, gsp)) in gs.iter().enumerate() {
        match es.get(i) {
            Some((_, esp)) if gsp == esp => {}
            Some((ek, esp)) => {
                return Some(format!(
                    "{gk}/{ek} got{gsp:?}={:?} exp{esp:?}={:?}",
                    text(*gsp),
                    text(*esp)
                ));
            }
            None => return Some(format!("{gk}/<none> got{gsp:?}={:?}", text(*gsp))),
        }
    }
    None
}

/// Span-EXACT differential: the token-driven AST vs recursive-descent, spans NOT zeroed.
/// `None` when byte-identical; otherwise the two `Debug` renderings (for locating the
/// first differing span). The gate that must pass over every fixture before the flip.
pub fn module_exact_diff(src: &str) -> Option<(String, String)> {
    let (cst, full) = parse_module_cst(src);
    if !full {
        return Some(("<not full>".to_string(), String::new()));
    }
    let Some(got) = lower_module(&cst) else {
        return Some(("<lower failed>".to_string(), String::new()));
    };
    let Ok(raw) = lex(src) else {
        return Some(("<lex failed>".to_string(), String::new()));
    };
    let lines = LineMap::new(src);
    let lt = layout::layout(&raw, &lines);
    let (expected, _errs) = crate::parser::parse_module_resilient(&lt);
    if got == expected {
        None
    } else {
        Some((format!("{got:#?}"), format!("{expected:#?}")))
    }
}
