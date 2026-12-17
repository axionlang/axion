//! Lexical analysis of `.axi` with `logos` (§18) + a line table for spans.
//!
//! The lexer ignores spaces, newlines and comments; the (line, column) position
//! of each token is recovered from the byte offset against a table of
//! line starts. The layout rule (indentation) is applied separately, in
//! [`crate::layout`], over these already-positioned tokens.

use logos::Logos;

/// An integer literal token: fits i64 (`Small`), or exceeds it and keeps its digits
/// (`Big`, → an arbitrary-precision `Integer` at parse time).
#[derive(Debug, Clone, PartialEq)]
pub enum IntLit {
    Small(i64),
    Big(String),
}

#[derive(Logos, Debug, Clone, PartialEq)]
#[logos(skip r"[ \t\r\n\f]+")]
#[logos(skip r"--[^\n]*")]
// `{-# … #-}` pragmas (e.g. `{-# LEVEL L1 #-}`, §8) are scanned off the raw
// source in `main.rs`; the grammar never sees them. `[^#]*` is fine — the LEVEL
// pragma has no interior `#`, and the closing `#-}` terminates the match.
#[logos(skip r"\{-#[^#]*#-\}")]
pub enum Tok {
    // --- keywords (priority over VarId since they are literals) ---
    #[token("where")]
    Where,
    #[token("let")]
    Let,
    #[token("in")]
    In,
    #[token("of")]
    Of,
    #[token("if")]
    If,
    #[token("then")]
    Then,
    #[token("else")]
    Else,
    #[token("case")]
    Case,
    #[token("data")]
    Data,
    #[token("do")]
    Do,
    #[token("foreign")]
    Foreign,
    #[token("class")]
    Class,
    #[token("instance")]
    Instance,
    #[token("module")]
    Module,
    #[token("import")]
    Import,
    #[token("qualified")]
    Qualified,
    #[token("as")]
    As,
    #[token("borrow")]
    Borrow,

    // --- punctuation and symbols ---
    #[token("::")]
    ColonColon,
    #[token("=>")]
    FatArrow,
    #[token("$")]
    Dollar,
    #[token("<-")]
    LArrow,
    #[token("=")]
    Equals,
    #[token("->")]
    Arrow,
    #[token("..")]
    DotDot,
    #[token(":")]
    Colon,
    #[token(".")]
    Dot,
    #[token("(")]
    LParen,
    #[token(")")]
    RParen,
    #[token("[")]
    LBracket,
    #[token("]")]
    RBracket,
    #[token("{")]
    LBrace,
    #[token("}")]
    RBrace,
    #[token(",")]
    Comma,
    // explicit block-item separator (`case x of a -> 1 ; b -> 2`); the layout pass turns it into a
    // virtual `VSemi`, so both parsers treat it exactly like a column-inserted separator.
    #[token(";")]
    Semi,
    #[token("|")]
    Bar,
    #[token("\\")]
    Backslash,
    #[token("`")]
    Backtick,

    // multiplicity: %1 (linear), %0.5 (fractional) — the L1 mark
    #[regex(r"%[0-9]+(\.[0-9]+)?", |lex| lex.slice().to_string())]
    Mult(String),

    // operators
    #[token("++")]
    PlusPlus,
    // float arithmetic (§4): `+.` `-.` `*.` `/.` — distinct from the Int operators
    // (OCaml-style), so codegen is not type-directed. Longer than `+`/`-`/`*`, so
    // logos picks them (and `2.0 *. 3.0` splits as Float StarDot Float).
    #[token("+.")]
    PlusDot,
    #[token("-.")]
    MinusDot,
    #[token("*.")]
    StarDot,
    #[token("/.")]
    SlashDot,
    #[token("+")]
    Plus,
    #[token("-")]
    Minus,
    #[token("*")]
    Star,
    #[token("==.")]
    EqEqDot,
    #[token("<.")]
    LtDot,
    #[token(">.")]
    GtDot,
    #[token("==")]
    EqEq,
    #[token("<")]
    Lt,
    #[token(">")]
    Gt,
    // user-defined symbolic operators (`<+>`, `>>>`, `|>`, `<>`, `<$>`, …): a run of
    // operator chars that isn't one of the built-in tokens above. Logos gives the
    // literal tokens higher priority, so `+`/`==`/`->`/`$`/… still win as themselves; a
    // multi-char run with no matching token becomes an `Op` (so bare `$` is `Dollar` but
    // `<$>` is an `Op`). (`--…` is a comment, so operators may not start with `--`.)
    // Lowered like a backtick-infix call: `a <+> b` ≡ `(<+>) a b`.
    #[regex(r"[<>=+\-*/&|!?^~$]+", |lex| lex.slice().to_string(), priority = 1)]
    // the bitwise `.&.` / `.|.` (`Data.Bits`): they start with `.`, which no other operator run
    // contains (it is `compose`), so they are spelled out
    #[token(".&.", |_| ".&.".to_string())]
    #[token(".|.", |_| ".|.".to_string())]
    Op(String),

    // literals (decimal and hexadecimal `0x…`; logos picks the longest
    // match, so `0x5A` matches the hex, not `0`). A `Float` needs a fractional
    // part (`3.14`) so it wins over `Int` `.` `Int`.
    #[regex(r"[0-9]+\.[0-9]+", |lex| lex.slice().parse::<f64>().ok())]
    // scientific notation (`1e9`, `2.0E10`, `1.5e-3`) — the fractional part is
    // optional and the `[-+]` is the EXPONENT sign, consumed inside the token, so it
    // never conflicts with the binary `-`. Longest-match keeps `3.0e5` one token.
    #[regex(r"[0-9]+(\.[0-9]+)?[eE][-+]?[0-9]+", |lex| lex.slice().parse::<f64>().ok())]
    // leading-dot (`.5`, `.5e3`). `.` alone stays the compose operator (`Dot`); logos
    // picks `.5` (longer) only when a digit follows, so `f.g` compose is untouched. We
    // deliberately do NOT lex a bare trailing-dot `3.` — it would swallow the `.` in
    // `3.foo` and collide with compose; `3.0` is the canonical form.
    #[regex(r"\.[0-9]+([eE][-+]?[0-9]+)?", |lex| lex.slice().parse::<f64>().ok())]
    Float(f64),
    // an integer literal that fits i64 is `Small`; one that overflows keeps its
    // digits (`Big`) so the parser can desugar it to an arbitrary-precision `Integer`.
    #[regex(r"[0-9]+", |lex| Some(lex.slice().parse::<i64>().map_or_else(|_| IntLit::Big(lex.slice().to_string()), IntLit::Small)))]
    #[regex(r"0x[0-9a-fA-F]+", |lex| i64::from_str_radix(lex.slice().strip_prefix("0x").unwrap_or(""), 16).ok().map(IntLit::Small))]
    // a char literal is just its code point as an `Int` (byte-oriented string model, matches `chr`):
    // `'A'` == 65, `'\n'` == 10, `'\e'` == 27, `'\x1b'` == 27. The `\xNN` alternative is listed FIRST so
    // the inner escape can be the 4-char `\xHH` (two hex digits) — matching the `\xNN` the string literal
    // and `resolve_escape` already accept; without it `'\xNN'` matched no token, the stray quote fed the
    // CST recovery an infinite loop. No conflict with identifier apostrophes (`buf'`) — a `'`-leading
    // position can only be a char literal; a trailing `'` is consumed inside the ident.
    #[regex(r"'(\\x[0-9a-fA-F][0-9a-fA-F]|\\.|[^'\\])'", |lex| char_lit(lex.slice()))]
    Int(IntLit),
    #[regex(r#""([^"\\]|\\.)*""#, |lex| unquote(lex.slice()))]
    Str(String),

    // identifiers
    #[regex(r"[a-z_][A-Za-z0-9_']*", |lex| lex.slice().to_string())]
    VarId(String),
    #[regex(r"[A-Z][A-Za-z0-9_']*", |lex| lex.slice().to_string())]
    ConId(String),
}

/// Resolve one backslash escape, consuming any trailing bytes it needs from `chars`:
/// `\n \r \t \\ \" \' \e`(ESC) `\0`(NUL) and `\xNN` (two hex digits). An unknown escape
/// yields the escaped char itself (`\q` → `q`). Shared by string and char literals.
fn resolve_escape(chars: &mut std::str::Chars) -> Option<char> {
    Some(match chars.next()? {
        'n' => '\n',
        'r' => '\r',
        't' => '\t',
        '\\' => '\\',
        '"' => '"',
        '\'' => '\'',
        'e' => '\u{1b}',
        '0' => '\0',
        'x' => {
            // two hex digits → a byte; malformed falls back to a literal 'x'
            let hi = chars.next();
            let lo = chars.next();
            match (
                hi.and_then(|c| c.to_digit(16)),
                lo.and_then(|c| c.to_digit(16)),
            ) {
                (Some(h), Some(l)) => char::from((h * 16 + l) as u8),
                _ => 'x',
            }
        }
        other => other,
    })
}

fn unquote(s: &str) -> String {
    // strip quotes and resolve escapes
    let inner = s
        .strip_prefix('"')
        .and_then(|t| t.strip_suffix('"'))
        .unwrap_or(s);
    let mut out = String::with_capacity(inner.len());
    let mut chars = inner.chars();
    while let Some(c) = chars.next() {
        if c == '\\' {
            if let Some(r) = resolve_escape(&mut chars) {
                out.push(r);
            }
        } else {
            out.push(c);
        }
    }
    out
}

/// A char literal (`'A'`, `'\n'`, `'\e'`) → its code point as an `IntLit::Small`.
fn char_lit(s: &str) -> Option<IntLit> {
    let inner = s.strip_prefix('\'')?.strip_suffix('\'')?;
    let mut chars = inner.chars();
    let c = match chars.next()? {
        '\\' => resolve_escape(&mut chars)?,
        other => other,
    };
    Some(IntLit::Small(c as i64))
}

/// A token with its byte range in the source.
#[derive(Debug, Clone)]
pub struct Spanned {
    pub tok: Tok,
    pub start: usize,
    pub end: usize,
}

/// Map of offsets → (line, column), both 1-based.
#[derive(Debug)]
pub struct LineMap {
    line_starts: Vec<usize>,
}

impl LineMap {
    pub fn new(src: &str) -> Self {
        let mut line_starts = vec![0];
        for (i, b) in src.bytes().enumerate() {
            if b == b'\n' {
                line_starts.push(i + 1);
            }
        }
        LineMap { line_starts }
    }

    /// 1-based (line, column) of the given offset.
    pub fn pos(&self, offset: usize) -> (usize, usize) {
        let line = match self.line_starts.binary_search(&offset) {
            Ok(i) => i,
            Err(i) => i - 1,
        };
        let col = offset - self.line_starts[line] + 1;
        (line + 1, col)
    }

    /// Byte offset of a 0-based `(line, column)` — the inverse of [`LineMap::pos`]
    /// on the LSP's 0-based coordinates. Clamped to the source bounds.
    pub fn offset(&self, line: u32, column: u32) -> usize {
        let start = self
            .line_starts
            .get(line as usize)
            .copied()
            .unwrap_or_else(|| self.line_starts.last().copied().unwrap_or(0));
        start + column as usize
    }
}

/// The name a qualified use stands for: `S.double` → `S_double`, `S.Circle` → `S_Circle`,
/// `Data.Map.insert` → `Map_insert` (an `import qualified A.B` without `as` prefixes with its last
/// component). Any other text is returned unchanged, so the CST lowering can pass every identifier
/// through it.
pub fn unqualify(text: &str) -> std::borrow::Cow<'_, str> {
    let parts: Vec<&str> = text.split('.').collect();
    let ident = |p: &str| {
        let mut cs = p.chars();
        cs.next()
            .is_some_and(|c| c.is_ascii_alphabetic() || c == '_')
            && cs.all(|c| c.is_ascii_alphanumeric() || c == '_' || c == '\'')
    };
    let qualified = parts.len() >= 2
        && parts.iter().all(|p| ident(p))
        && parts[..parts.len() - 1]
            .iter()
            .all(|p| p.starts_with(|c: char| c.is_ascii_uppercase()));
    if qualified {
        let n = parts.len();
        format!("{}_{}", parts[n - 2], parts[n - 1]).into()
    } else {
        text.into()
    }
}

/// Merges a qualified use written without spaces — `S.double`, `S.Circle`, `A.B.f` — into one
/// identifier token (`VarId("S_double")`, `ConId("S_Circle")`) spanning all of it, as Haskell
/// reads it: `F.g` is a qualified name, `F . g` a composition. A module path after `import` or
/// `module` stays as written (the declaration parses its parts).
fn merge_qualified(toks: &[Spanned]) -> Vec<Spanned> {
    let name_of = |t: &Spanned| match &t.tok {
        Tok::VarId(n) | Tok::ConId(n) => n.clone(),
        _ => String::new(),
    };
    let mut out: Vec<Spanned> = Vec::with_capacity(toks.len());
    let mut i = 0;
    while i < toks.len() {
        let after_path_kw = matches!(
            out.last().map(|t| &t.tok),
            Some(Tok::Import | Tok::Module | Tok::Qualified)
        );
        if let Tok::ConId(_) = toks[i].tok {
            if after_path_kw {
                // skip the whole dotted path of the declaration
                while i + 2 < toks.len()
                    && matches!(toks[i].tok, Tok::ConId(_))
                    && matches!(toks[i + 1].tok, Tok::Dot)
                    && matches!(toks[i + 2].tok, Tok::ConId(_))
                {
                    out.push(toks[i].clone());
                    out.push(toks[i + 1].clone());
                    i += 2;
                }
            } else {
                // the longest run ConId . ConId . … . (VarId | ConId), each part touching the next
                let mut j = i;
                while j + 2 < toks.len()
                    && matches!(toks[j].tok, Tok::ConId(_))
                    && matches!(toks[j + 1].tok, Tok::Dot)
                    && matches!(toks[j + 2].tok, Tok::VarId(_) | Tok::ConId(_))
                    && toks[j].end == toks[j + 1].start
                    && toks[j + 1].end == toks[j + 2].start
                {
                    j += 2;
                }
                if j > i {
                    let dotted: Vec<String> = toks[i..=j].iter().step_by(2).map(name_of).collect();
                    let name = unqualify(&dotted.join(".")).into_owned();
                    let tok = match toks[j].tok {
                        Tok::VarId(_) => Tok::VarId(name),
                        _ => Tok::ConId(name),
                    };
                    out.push(Spanned {
                        tok,
                        start: toks[i].start,
                        end: toks[j].end,
                    });
                    i = j + 1;
                    continue;
                }
            }
        }
        out.push(toks[i].clone());
        i += 1;
    }
    out
}

/// Lexical error (unexpected character): reported as AX0100.
#[derive(Debug, Clone)]
pub struct LexError {
    pub start: usize,
    pub end: usize,
}

/// Tokenizes the whole source. Returns the positioned tokens or the first error.
pub fn lex(src: &str) -> Result<Vec<Spanned>, LexError> {
    let mut out = Vec::new();
    let mut lexer = Tok::lexer(src);
    while let Some(res) = lexer.next() {
        let span = lexer.span();
        match res {
            Ok(tok) => out.push(Spanned {
                tok,
                start: span.start,
                end: span.end,
            }),
            Err(()) => {
                return Err(LexError {
                    start: span.start,
                    end: span.end,
                })
            }
        }
    }
    Ok(merge_qualified(&out))
}

/// Like [`lex`], but never fails: an unrecognized character is **skipped** (its span
/// collected) and lexing continues. The skipped bytes stay in `src`, so a CST built from
/// these tokens is still lossless — they land in the inter-token trivia. For the editor
/// path, where a single stray illegal character must not blank out the whole buffer;
/// the compiler's own `lex` still reports it (AX0100). Returns the tokens and every
/// skipped span, in source order.
#[cfg(feature = "cst")]
pub fn lex_recover(src: &str) -> (Vec<Spanned>, Vec<LexError>) {
    let mut out = Vec::new();
    let mut errs = Vec::new();
    let mut lexer = Tok::lexer(src);
    while let Some(res) = lexer.next() {
        let span = lexer.span();
        match res {
            Ok(tok) => out.push(Spanned {
                tok,
                start: span.start,
                end: span.end,
            }),
            Err(()) => errs.push(LexError {
                start: span.start,
                end: span.end,
            }),
        }
    }
    (merge_qualified(&out), errs)
}
