-- markdown.axi — a Markdown → HTML converter (flagship), checked byte for byte against cmark.
--
--   axionc --release examples/markdown.axi -o axmd && ./axmd README.md
--
-- A CommonMark subset: ATX and setext headings, paragraphs, thematic breaks, fenced and indented
-- code, block quotes (with lazy continuation), bullet and ordered lists (nested, tight/loose),
-- hard and soft line breaks; inline code spans, emphasis and strong emphasis (the delimiter-run
-- rules, including the rule of 3), inline links and images, reference links (full, collapsed,
-- shortcut), autolinks, backslash escapes. Not covered: raw HTML, entities, tabs inside lines.
--
-- Structure: lines → `Block` tree (container blocks parse their stripped lines recursively) →
-- reference definitions collected from the tree → HTML. Inline text is tokenized (`Tok`), the
-- emphasis delimiters are resolved over the token list, then rendered.

-- ─── characters and small string helpers ───

isSp :: Int -> Bool
isSp c = c == 32 || c == 9

isWs :: Int -> Bool
isWs c = c == 32 || c == 9 || c == 10 || c == 13 || c == -1

isPunct :: Int -> Bool
isPunct c = (c >= 33 && c <= 47) || (c >= 58 && c <= 64) || (c >= 91 && c <= 96) || (c >= 123 && c <= 126)

isAlnum :: Int -> Bool
isAlnum c = (c >= 48 && c <= 57) || (c >= 65 && c <= 90) || (c >= 97 && c <= 122)

-- number of leading spaces
indentOf :: String -> Int
indentOf s = indentFrom s 0

indentFrom :: String -> Int -> Int
indentFrom s i = if charAt i s == 32 then indentFrom s (i + 1) else i

isBlank :: String -> Bool
isBlank s = blankFrom s 0

blankFrom :: String -> Int -> Bool
blankFrom s i =
  let c = charAt i s in
  if c == -1 then True else if isSp c then blankFrom s (i + 1) else False

-- the string from index `i` on
from :: Int -> String -> String
from i s = substr i (strLen s - i) s

-- drop up to `n` leading spaces
dedent :: Int -> String -> String
dedent n s = from (min n (indentOf s)) s

min :: Int -> Int -> Int
min a b = if a < b then a else b

-- tabs → spaces to the next multiple of 4 (only leading tabs matter to the block structure)
expandTabs :: String -> String
expandTabs s = strConcat (reverse (expandGo s 0 0 Nil))

-- (the pieces of the result, last first: the string helpers below collect pieces in a list and
-- join them once, since growing a String with `++` copies it at every step)
expandGo :: String -> Int -> Int -> List String -> List String
expandGo s i col acc =
  let c = charAt i s in
  if c == -1 then acc
  else if c == 9 then
    let w = 4 - (col - (col / 4) * 4) in
    expandGo s (i + 1) (col + w) (Cons (spaces w) acc)
  else expandGo s (i + 1) (col + 1) (Cons (chr c) acc)

spaces :: Int -> String
spaces n = rep 32 n

-- strip trailing spaces and tabs
rtrim :: String -> String
rtrim s = substr 0 (rtrimEnd s (strLen s)) s

rtrimEnd :: String -> Int -> Int
rtrimEnd s e = if e > 0 && isSp (charAt (e - 1) s) then rtrimEnd s (e - 1) else e

strip :: String -> String
strip s = rtrim (from (indentFrom s 0) s)

-- `n` copies of the character `c`
rep :: Int -> Int -> String
rep c n = strConcat (repList c n)

repList :: Int -> Int -> List String
repList c n = if n <= 0 then Nil else Cons (chr c) (repList c (n - 1))

-- length of the run of character `c` starting at `i`
runLen :: String -> Int -> Int -> Int
runLen s i c = if charAt i s == c then 1 + runLen s (i + 1) c else 0

joinLines :: List String -> String
joinLines ls = strJoin "\n" ls

-- ─── HTML escaping ───

escChar :: Int -> String
escChar c =
  if c == '&' then "&amp;"
  else if c == '<' then "&lt;"
  else if c == '>' then "&gt;"
  else if c == '"' then "&quot;"
  else chr c

escape :: String -> String
escape s = strConcat (reverse (escFrom s 0 Nil))

escFrom :: String -> Int -> List String -> List String
escFrom s i acc =
  let c = charAt i s in
  if c == -1 then acc else escFrom s (i + 1) (Cons (escChar c) acc)

hexDigit :: Int -> String
hexDigit d = if d < 10 then chr (48 + d) else chr (55 + d)

-- a URL as cmark writes it in an attribute: unsafe bytes percent-encoded, `&` as `&amp;`
urlSafe :: Int -> Bool
urlSafe c = isAlnum c || c == '-' || c == '_' || c == '.' || c == '!' || c == '~' || c == '*'
  || c == 39 || c == '(' || c == ')' || c == ';' || c == '/' || c == '?' || c == ':'
  || c == '@' || c == '=' || c == '+' || c == '$' || c == ',' || c == '%' || c == '#'

escUrl :: String -> String
escUrl s = strConcat (reverse (escUrlFrom s 0 Nil))

escUrlFrom :: String -> Int -> List String -> List String
escUrlFrom s i acc =
  let c = charAt i s in
  if c == -1 then acc
  else if c == '&' then escUrlFrom s (i + 1) (Cons "&amp;" acc)
  else if urlSafe c then escUrlFrom s (i + 1) (Cons (chr c) acc)
  else escUrlFrom s (i + 1) (Cons ("%" ++ hexDigit (c / 16) ++ hexDigit (c - (c / 16) * 16)) acc)

-- backslash escapes removed (link destinations and titles)
unescape :: String -> String
unescape s = strConcat (reverse (unescFrom s 0 Nil))

unescFrom :: String -> Int -> List String -> List String
unescFrom s i acc =
  let c = charAt i s in
  if c == -1 then acc
  else if c == 92 && isPunct (charAt (i + 1) s) then unescFrom s (i + 2) (Cons (chr (charAt (i + 1) s)) acc)
  else unescFrom s (i + 1) (Cons (chr c) acc)

-- ─── block structure ───

data Ref = Ref String String String

data Block
  = BPara String
  | BHead Int String
  | BCode String String
  | BQuote (List Block)
  | BList Bool Int Bool (List (List Block))
  | BRule
  | BBlank
  | BRefs (List Ref)

-- lines collected for a block, and the lines after it
data Split = Split (List String) (List String)

-- a thematic break: 3+ of one of `-*_`, only spaces between
isRule :: String -> Bool
isRule s =
  let c = charAt 0 s in
  (c == '-' || c == '*' || c == '_') && ruleCount s 0 c 0 >= 3

ruleCount :: String -> Int -> Int -> Int -> Int
ruleCount s i c n =
  let d = charAt i s in
  if d == -1 then n
  else if d == c then ruleCount s (i + 1) c (n + 1)
  else if isSp d then ruleCount s (i + 1) c n
  else 0

-- ATX heading level (0 = not a heading)
atxLevel :: String -> Int
atxLevel s =
  let n = runLen s 0 '#' in
  if n >= 1 && n <= 6 && isWs (charAt n s) then n else 0

-- the heading text: trimmed, with an optional closing `#` sequence removed
atxText :: Int -> String -> String
atxText n s =
  let t = strip (from n s) in
  let e = closingHashes t (strLen t) in
  strip (substr 0 e t)

closingHashes :: String -> Int -> Int
closingHashes t e =
  let b = hashStart t e in
  if b == e then e
  else if b == 0 then 0
  else if isSp (charAt (b - 1) t) then b
  else e

hashStart :: String -> Int -> Int
hashStart t e = if e > 0 && charAt (e - 1) t == '#' then hashStart t (e - 1) else e

-- a code fence: 3+ backticks or tildes (the info string of a backtick fence has no backtick)
fenceLen :: String -> Int
fenceLen s =
  let c = charAt 0 s in
  if c == '`' || c == '~' then
    let n = runLen s 0 c in
    if n >= 3 && (c == '~' || not (hasChar '`' (from n s))) then n else 0
  else 0

hasChar :: Int -> String -> Bool
hasChar c s = findChar c s 0 (strLen s) < strLen s

-- a setext underline: `=` → 1, `-` → 2, else 0
setextLevel :: String -> Int
setextLevel s =
  let c = charAt 0 s in
  if (c == '=' || c == '-') && isBlank (from (runLen s 0 c) s) then (if c == '=' then 1 else 2) else 0

-- ─── list markers ───

-- a list marker at the start of `s`: kind (`-`, `+`, `*`, or `.`/`)` for ordered), the number,
-- the marker's width, and the content offset (marker + following spaces)
data Marker = Marker Int Int Int Int | NoMarker

listMarker :: String -> Marker
listMarker s =
  let c = charAt 0 s in
  if c == '-' || c == '+' || c == '*' then markerAt s c 0 1
  else
    let d = runLen s 0 '0' + digitRun s 0 in
    if d >= 1 && d <= 9 && (charAt d s == '.' || charAt d s == ')')
      then markerAt s (charAt d s) (fromMaybe 0 (readInt (substr 0 d s))) (d + 1)
      else NoMarker

digitRun :: String -> Int -> Int
digitRun s i = if isDigit (charAt i s) then 1 + digitRun s (i + 1) else 0

-- after a marker of width `w`: a space (or end of line) is required; 1–4 spaces set the content
-- column, 5+ mean indented code inside the item (the content column is then w + 1)
markerAt :: String -> Int -> Int -> Int -> Marker
markerAt s kind num w =
  let c = charAt w s in
  if c == -1 then Marker kind num w (w + 1)
  else if c /= 32 then NoMarker
  else
    let n = indentFrom s w - w in
    if isBlank (from w s) then Marker kind num w (w + 1)
    else if n >= 5 then Marker kind num w (w + 1)
    else Marker kind num w (w + n)

isMarker :: Marker -> Bool
isMarker m = case m of
  NoMarker -> False
  Marker _ _ _ _ -> True

markerKind :: Marker -> Int
markerKind m = case m of
  NoMarker -> 0
  Marker k _ _ _ -> k

-- a line that ends a paragraph (it starts another block)
interrupts :: String -> Bool
interrupts l =
  if isBlank l || indentOf l >= 4 then isBlank l
  else
    let t = from (indentOf l) l in
    fenceLen t > 0 || atxLevel t > 0 || isRule t || charAt 0 t == '>' || startsList t

-- a list item may interrupt a paragraph if it is not empty, and (ordered) starts at 1
startsList :: String -> Bool
startsList t = case listMarker t of
  NoMarker -> False
  Marker k num w off ->
    not (isBlank (from w t)) && (k == '-' || k == '+' || k == '*' || num == 1)

-- ─── the block parser ───

parseBlocks :: List String -> List Block
parseBlocks ls = case ls of
  Nil -> Nil
  Cons l rest ->
    if isBlank l then Cons BBlank (parseBlocks rest)
    else if indentOf l >= 4 then codeBlock (Cons l rest)
    else
      let ind = indentOf l in
      let t = from ind l in
      if fenceLen t > 0 then fenced ind t rest
      else if atxLevel t > 0 then Cons (BHead (atxLevel t) (atxText (atxLevel t) t)) (parseBlocks rest)
      else if isRule t then Cons BRule (parseBlocks rest)
      else if charAt 0 t == '>' then quote (Cons l rest)
      else if isMarker (listMarker t) then list (Cons l rest)
      else paragraph (Cons l rest)

-- indented code: lines indented 4+, and blank lines between them
codeBlock :: List String -> List Block
codeBlock ls = case codeLines ls of
  Split body rest -> case splitTrail body of
    Split kept blanks -> Cons (BCode "" (codeText kept)) (parseBlocks (append blanks rest))

codeLines :: List String -> Split
codeLines ls = case ls of
  Nil -> Split Nil Nil
  Cons l rest ->
    if isBlank l || indentOf l >= 4 then
      (case codeLines rest of
        Split body after -> Split (Cons (dedent 4 l) body) after)
    else Split Nil (Cons l rest)

-- the code text: every line followed by a newline
codeText :: List String -> String
codeText ls = unlines ls

-- the trailing blank lines are not part of the block: they go back to the parser
splitTrail :: List String -> Split
splitTrail ls = case ls of
  Nil -> Split Nil Nil
  Cons l rest -> case splitTrail rest of
    Split kept blanks ->
      if null kept && isBlank l then Split Nil (Cons l blanks) else Split (Cons l kept) blanks

-- a fenced code block, closed by a fence of the same character at least as long
fenced :: Int -> String -> List String -> List Block
fenced ind t rest =
  let c = charAt 0 t in
  let n = runLen t 0 c in
  let info = unescape (strip (from n t)) in
  case fenceBody c n ind rest of
    Split body after -> Cons (BCode info (codeText body)) (parseBlocks after)

fenceBody :: Int -> Int -> Int -> List String -> Split
fenceBody c n ind ls = case ls of
  Nil -> Split Nil Nil
  Cons l rest ->
    let t = from (indentOf l) l in
    if indentOf l < 4 && runLen t 0 c >= n && isBlank (from (runLen t 0 c) t) then Split Nil rest
    else case fenceBody c n ind rest of
      Split body after -> Split (Cons (dedent ind l) body) after

-- a block quote: the `>` lines with their marker removed, plus lazy paragraph continuations
quote :: List String -> List Block
quote ls = case quoteLines False ls of
  Split body rest -> Cons (BQuote (parseBlocks body)) (parseBlocks rest)

quoteLines :: Bool -> List String -> Split
quoteLines inPara ls = case ls of
  Nil -> Split Nil Nil
  Cons l rest ->
    let t = from (indentOf l) l in
    if indentOf l < 4 && charAt 0 t == '>' then
      let inner = if charAt 1 t == 32 then from 2 t else from 1 t in
      let para = not (isBlank inner) && not (interrupts inner) && not (indentOf inner >= 4 && not inPara) in
      case quoteLines para rest of
        Split body after -> Split (Cons inner body) after
    else if inPara && not (interrupts l) then
      (case quoteLines True rest of
        Split body after -> Split (Cons l body) after)
    else Split Nil (Cons l rest)

-- a paragraph: lines up to a blank line or a line that starts another block; a setext underline
-- turns it into a heading
paragraph :: List String -> List Block
paragraph ls = case ls of
  Nil -> Nil
  Cons l rest -> paraGo (Cons (from (indentOf l) l) Nil) rest

paraGo :: List String -> List String -> List Block
paraGo acc ls = case ls of
  Nil -> finishPara acc Nil
  Cons l rest ->
    let t = from (indentOf l) l in
    if indentOf l < 4 && setextLevel t > 0 then
      Cons (BHead (setextLevel t) (joinLines (reverse acc))) (parseBlocks rest)
    else if interrupts l then finishPara acc (Cons l rest)
    else paraGo (Cons (from (indentOf l) l) acc) rest

-- a paragraph's leading reference definitions become `BRefs`
finishPara :: List String -> List String -> List Block
finishPara acc rest =
  let ls = reverse acc in
  case refDefs ls of
    Split defs body ->
      let refs = map toRef defs in
      let tail = parseBlocks rest in
      if null body then Cons (BRefs refs) tail
      else Cons (BRefs refs) (Cons (BPara (rtrim (joinLines body))) tail)

-- leading lines of the form `[label]: destination "title"`
refDefs :: List String -> Split
refDefs ls = case ls of
  Nil -> Split Nil Nil
  Cons l rest ->
    if isRefDef l then
      (case refDefs rest of
        Split defs body -> Split (Cons l defs) body)
    else Split Nil (Cons l rest)

isRefDef :: String -> Bool
isRefDef l =
  let e = labelEnd l 1 in
  charAt 0 l == '[' && e > 1 && charAt (e + 1) l == ':' && not (isBlank (from (e + 2) l))

-- index of the `]` closing a label opened just before `i` (-1 if none)
labelEnd :: String -> Int -> Int
labelEnd s i =
  let c = charAt i s in
  if c == -1 || c == '[' then -1
  else if c == ']' then i
  else if c == 92 then labelEnd s (i + 2)
  else labelEnd s (i + 1)

toRef :: String -> Ref
toRef l =
  let e = labelEnd l 1 in
  let label = normLabel (substr 1 (e - 1) l) in
  let r = strip (from (e + 2) l) in
  let dEnd = destEnd r 0 in
  let dest = if charAt 0 r == '<' then substr 1 (dEnd - 2) r else substr 0 dEnd r in
  let title = titleText (strip (from dEnd r)) in
  Ref label (unescape dest) title

-- `"title"`, `'title'` or `(title)` → title, else ""
titleText :: String -> String
titleText s =
  let c = charAt 0 s in
  let n = strLen s in
  if n >= 2 && ((c == '"' && charAt (n - 1) s == '"') || (c == 39 && charAt (n - 1) s == 39)
      || (c == '(' && charAt (n - 1) s == ')'))
    then unescape (substr 1 (n - 2) s) else ""

-- end of a link destination starting at `i`: `<…>` or a run without spaces and with balanced
-- parentheses
destEnd :: String -> Int -> Int
destEnd s i = if charAt i s == '<' then angleEnd s (i + 1) else bareEnd s i 0

angleEnd :: String -> Int -> Int
angleEnd s i =
  let c = charAt i s in
  if c == -1 || c == 10 then i else if c == '>' then i + 1 else if c == 92 then angleEnd s (i + 2) else angleEnd s (i + 1)

bareEnd :: String -> Int -> Int -> Int
bareEnd s i depth =
  let c = charAt i s in
  if c == -1 || isWs c then i
  else if c == 92 && isPunct (charAt (i + 1) s) then bareEnd s (i + 2) depth
  else if c == '(' then bareEnd s (i + 1) (depth + 1)
  else if c == ')' then (if depth == 0 then i else bareEnd s (i + 1) (depth - 1))
  else bareEnd s (i + 1) depth

-- labels match case-insensitively, with runs of whitespace collapsed
normLabel :: String -> String
normLabel s = toLower (unwords (words s))

-- ─── lists ───

-- consecutive items with the same kind of marker form one list
list :: List String -> List Block
list ls = case ls of
  Nil -> Nil
  Cons l rest ->
    let t = from (indentOf l) l in
    case listMarker t of
      NoMarker -> paragraph (Cons l rest)
      Marker kind num w off -> listGo kind num True Nil (Cons l rest)

listGo :: Int -> Int -> Bool -> List (List Block) -> List String -> List Block
listGo kind start tight acc ls = case ls of
  Nil -> finishList kind start tight acc Nil
  Cons l rest ->
    let ind = indentOf l in
    let t = from ind l in
    let m = listMarker t in
    if ind < 4 && isMarker m && markerKind m == kind then
      (case m of
        NoMarker -> finishList kind start tight acc (Cons l rest)
        Marker k num w off ->
          case itemLines (ind + off) rest of
            Split body after ->
              let first = if isBlank (from w t) then "" else from off t in
              let blocks = parseBlocks (Cons first body) in
              let gap = blankThenItem kind after in
              let loose = itemLoose blocks || gap in
              let next = if gap then dropWhile isBlank after else after in
              listGo kind start (tight && not loose) (Cons blocks acc) next)
    else finishList kind start tight acc (Cons l rest)

finishList :: Int -> Int -> Bool -> List (List Block) -> List String -> List Block
finishList kind start tight acc rest =
  let ordered = kind == '.' || kind == ')' in
  Cons (BList ordered start tight (reverse acc)) (parseBlocks rest)

-- the lines of one item: indented to its content column, blank, or lazy paragraph lines
itemLines :: Int -> List String -> Split
itemLines col ls = itemGo col True ls

itemGo :: Int -> Bool -> List String -> Split
itemGo col prevText ls = case ls of
  Nil -> Split Nil Nil
  Cons l rest ->
    if isBlank l then
      (if isBlank (firstOr "" rest) || startsAt col rest then
        (case itemGo col False rest of
          Split body after -> Split (Cons "" body) after)
      else Split Nil (Cons l rest))
    else if indentOf l >= col then
      (case itemGo col True rest of
        Split body after -> Split (Cons (from col l) body) after)
    else if prevText && not (interrupts l) && not (isMarker (listMarker (from (indentOf l) l))) then
      (case itemGo col True rest of
        Split body after -> Split (Cons (from (indentOf l) l) body) after)
    else Split Nil (Cons l rest)

-- after blank lines: does a line indented to the content column follow? (then they belong to the item)
startsAt :: Int -> List String -> Bool
startsAt col ls = case ls of
  Nil -> False
  Cons l rest -> if isBlank l then startsAt col rest else indentOf l >= col

firstOr :: String -> List String -> String
firstOr d ls = case ls of
  Nil -> d
  Cons l _ -> l

-- blank lines and then another item of the same list: the list is loose
blankThenItem :: Int -> List String -> Bool
blankThenItem kind ls = case ls of
  Nil -> False
  Cons l rest -> isBlank l && itemNext kind rest

-- past any blank lines, the next line is an item of the same list
itemNext :: Int -> List String -> Bool
itemNext kind ls = case ls of
  Nil -> False
  Cons m rest ->
    if isBlank m then itemNext kind rest
    else indentOf m < 4 && markerKind (listMarker (from (indentOf m) m)) == kind

-- an item is loose when a blank line separates two of its blocks
itemLoose :: List Block -> Bool
itemLoose bs = looseGo False False bs

looseGo :: Bool -> Bool -> List Block -> Bool
looseGo seen gap bs = case bs of
  Nil -> False
  Cons b rest -> case b of
    BBlank -> looseGo seen seen rest
    BRefs _ -> looseGo seen gap rest
    _ -> gap || looseGo True False rest

-- ─── reference definitions across the document ───

collectRefs :: List Block -> List Ref
collectRefs bs = case bs of
  Nil -> Nil
  Cons b rest -> append (blockRefs b) (collectRefs rest)

blockRefs :: Block -> List Ref
blockRefs b = case b of
  BRefs rs -> map copyRef rs
  BQuote inner -> collectRefs inner
  BList _ _ _ items -> concatMap collectRefs items
  _ -> Nil

copyRef :: Ref -> Ref
copyRef r = case r of
  Ref l d t -> Ref (l ++ "") (d ++ "") (t ++ "")

-- the first definition of a label wins
findRef :: String -> List Ref -> Maybe Ref
findRef label rs = case rs of
  Nil -> Nothing
  Cons r rest -> case r of
    Ref l d t -> if l == label then Just (Ref (l ++ "") (d ++ "") (t ++ "")) else findRef label rest

-- ─── inline parsing ───

-- TDelim char count canOpen canClose originalCount closerDone (a closer that found no opener)
data Tok
  = TText String
  | TRaw String
  | TDelim Int Int Bool Bool Int Bool

-- render inline Markdown to HTML
inline :: List Ref -> String -> String
inline refs s = renderToks (resolve Nil (tokens refs s 0 0))

-- scan from `i`; `st` is where the pending plain text started
tokens :: List Ref -> String -> Int -> Int -> List Tok
tokens refs s st i =
  let c = charAt i s in
  if c == -1 then textTok s st i Nil
  else if c == 92 then backslash refs s st i
  else if c == '`' then codeSpan refs s st i
  else if c == '*' || c == '_' then delim refs s st i c
  else if c == '!' && charAt (i + 1) s == '[' then link refs s st i True
  else if c == '[' then link refs s st i False
  else if c == '<' then autolink refs s st i
  else if c == 10 then lineBreak refs s st i
  else tokens refs s st (i + 1)

-- the plain text in [st, i), then `more`
textTok :: String -> Int -> Int -> List Tok -> List Tok
textTok s st i more = if i > st then Cons (TText (substr st (i - st) s)) more else more

backslash :: List Ref -> String -> Int -> Int -> List Tok
backslash refs s st i =
  let d = charAt (i + 1) s in
  if isPunct d then textTok s st i (Cons (TText (chr d)) (tokens refs s (i + 2) (i + 2)))
  else if d == 10 then textTok s st i (Cons (TRaw "<br />\n") (tokens refs s (i + 2) (i + 2)))
  else tokens refs s st (i + 1)

-- a newline: two or more spaces before it make a hard break; the spaces are dropped
lineBreak :: List Ref -> String -> Int -> Int -> List Tok
lineBreak refs s st i =
  let e = rtrimEnd s i in
  let e2 = if e < st then st else e in
  let brk = if i - e >= 2 then "<br />\n" else "\n" in
  let j = indentFrom s (i + 1) in
  textTok s st e2 (Cons (TRaw brk) (tokens refs s j j))

-- a code span: a backtick run closed by a run of the same length
codeSpan :: List Ref -> String -> Int -> Int -> List Tok
codeSpan refs s st i =
  let n = runLen s i '`' in
  let close = closingTicks s (i + n) n in
  if close < 0 then tokens refs s st (i + n)
  else
    let body = codeNorm (substr (i + n) (close - i - n) s) in
    textTok s st i (Cons (TRaw ("<code>" ++ escape body ++ "</code>")) (tokens refs s (close + n) (close + n)))

closingTicks :: String -> Int -> Int -> Int
closingTicks s i n =
  let c = charAt i s in
  if c == -1 then -1
  else if c == '`' then
    let m = runLen s i '`' in
    if m == n then i else closingTicks s (i + m) n
  else closingTicks s (i + 1) n

-- newlines become spaces; one leading and trailing space are stripped when both are there
codeNorm :: String -> String
codeNorm raw =
  let s = strConcat (reverse (nlToSpace raw 0 Nil)) in
  let n = strLen s in
  if n >= 2 && charAt 0 s == 32 && charAt (n - 1) s == 32 && not (isBlank s) then substr 1 (n - 2) s else s

nlToSpace :: String -> Int -> List String -> List String
nlToSpace s i acc =
  let c = charAt i s in
  if c == -1 then acc else nlToSpace s (i + 1) (Cons (if c == 10 then " " else chr c) acc)

-- a run of `*` or `_`, classified by what surrounds it (left/right flanking)
delim :: List Ref -> String -> Int -> Int -> Int -> List Tok
delim refs s st i c =
  let n = runLen s i c in
  let before = charAt (i - 1) s in
  let after = charAt (i + n) s in
  let left = not (isWs after) && (not (isPunct after) || isWs before || isPunct before) in
  let right = not (isWs before) && (not (isPunct before) || isWs after || isPunct after) in
  let open = if c == '*' then left else left && (not right || isPunct before) in
  let close = if c == '*' then right else right && (not left || isPunct after) in
  textTok s st i (Cons (TDelim c n open close n False) (tokens refs s (i + n) (i + n)))

-- `<scheme:…>` or `<user@host>`; an inline HTML tag is omitted, as cmark's safe mode does
autolink :: List Ref -> String -> Int -> Int -> List Tok
autolink refs s st i =
  let e = autoEnd s (i + 1) in
  let u = if e < 0 then "" else substr (i + 1) (e - i - 1) s in
  let isUri = e >= 0 && schemeLen u 0 >= 2 && charAt (schemeLen u 0) u == ':' in
  let isMail = e >= 0 && not isUri && hasChar '@' u && not (hasChar 32 u) in
  let h = tagEnd s i in
  if isUri then textTok s st i (Cons (TRaw ("<a href=\"" ++ escUrl u ++ "\">" ++ escape u ++ "</a>")) (tokens refs s (e + 1) (e + 1)))
  else if isMail then textTok s st i (Cons (TRaw ("<a href=\"mailto:" ++ escUrl u ++ "\">" ++ escape u ++ "</a>")) (tokens refs s (e + 1) (e + 1)))
  else if h > 0 then textTok s st i (Cons (TRaw "<!-- raw HTML omitted -->") (tokens refs s h h))
  else tokens refs s st (i + 1)

-- the end of an HTML open or closing tag starting at `i` (just past the `>`), or -1
tagEnd :: String -> Int -> Int
tagEnd s i =
  if charAt (i + 1) s == '/' then
    let n = tagName s (i + 2) in
    if n == i + 2 then -1 else (let j = skipWs s n in if charAt j s == '>' then j + 1 else -1)
  else
    let n = tagName s (i + 1) in
    if n == i + 1 then -1 else attrs s n

tagName :: String -> Int -> Int
tagName s i = let c = charAt i s in if isAlnum c && not (isDigit c) then tagRest s (i + 1) else i

tagRest :: String -> Int -> Int
tagRest s i = let c = charAt i s in if isAlnum c || c == '-' then tagRest s (i + 1) else i

-- attributes up to `>` or `/>`
attrs :: String -> Int -> Int
attrs s i =
  let j = skipWs s i in
  let c = charAt j s in
  if c == '>' then j + 1
  else if c == '/' && charAt (j + 1) s == '>' then j + 2
  else if j > i && (isAlnum c || c == '_' || c == ':') then
    let n = attrNameEnd s j in
    let k = skipWs s n in
    if charAt k s == '=' then
      let v = attrValueEnd s (skipWs s (k + 1)) in
      if v < 0 then -1 else attrs s v
    else attrs s n
  else -1

attrNameEnd :: String -> Int -> Int
attrNameEnd s i =
  let c = charAt i s in
  if isAlnum c || c == '_' || c == ':' || c == '.' || c == '-' then attrNameEnd s (i + 1) else i

attrValueEnd :: String -> Int -> Int
attrValueEnd s i =
  let c = charAt i s in
  if c == '"' || c == 39 then
    let e = findChar c s (i + 1) (strLen s) in
    if e < strLen s then e + 1 else -1
  else
    let e = unquotedEnd s i in
    if e == i then -1 else e

unquotedEnd :: String -> Int -> Int
unquotedEnd s i =
  let c = charAt i s in
  if c == -1 || isWs c || c == '"' || c == 39 || c == '=' || c == '<' || c == '>' || c == '`' then i
  else unquotedEnd s (i + 1)

autoEnd :: String -> Int -> Int
autoEnd s i =
  let c = charAt i s in
  if c == -1 || c == '<' || isWs c then -1 else if c == '>' then i else autoEnd s (i + 1)

schemeLen :: String -> Int -> Int
schemeLen u i =
  let c = charAt i u in
  if (i == 0 && isAlnum c && not (isDigit c)) || (i > 0 && (isAlnum c || c == '+' || c == '.' || c == '-'))
    then schemeLen u (i + 1) else i

-- ─── links and images ───

-- `[text](dest "title")`, `[text][label]`, `[text][]`, `[text]`; images start with `!`
link :: List Ref -> String -> Int -> Int -> Bool -> List Tok
link refs s st i img =
  let o = if img then i + 1 else i in
  let close = bracketEnd s (o + 1) 0 in
  if close < 0 then tokens refs s st (o + 1)
  else
    let text = substr (o + 1) (close - o - 1) s in
    if charAt (close + 1) s == '(' then inlineLink refs s st i img text close
    else refLink refs s st i img text close

-- the `]` matching the `[` before `i` (code spans and escapes skipped), -1 if none
bracketEnd :: String -> Int -> Int -> Int
bracketEnd s i depth =
  let c = charAt i s in
  if c == -1 then -1
  else if c == 92 then bracketEnd s (i + 2) depth
  else if c == '`' then
    let n = runLen s i '`' in
    let e = closingTicks s (i + n) n in
    if e < 0 then bracketEnd s (i + n) depth else bracketEnd s (e + n) depth
  else if c == '[' then bracketEnd s (i + 1) (depth + 1)
  else if c == ']' then (if depth == 0 then i else bracketEnd s (i + 1) (depth - 1))
  else bracketEnd s (i + 1) depth

inlineLink :: List Ref -> String -> Int -> Int -> Bool -> String -> Int -> List Tok
inlineLink refs s st i img text close =
  let d0 = skipWs s (close + 2) in
  let dEnd = destEnd s d0 in
  let dest = if charAt d0 s == '<' then substr (d0 + 1) (dEnd - d0 - 2) s else substr d0 (dEnd - d0) s in
  let t0 = skipWs s dEnd in
  let tEnd = titleEnd s t0 in
  let title = if tEnd > t0 then titleText (substr t0 (tEnd - t0) s) else "" in
  let e = skipWs s tEnd in
  if charAt e s == ')' && (tEnd > t0 || t0 == dEnd || charAt t0 s == ')')
    then textTok s st i (Cons (TRaw (linkHtml refs img text (unescape dest) title)) (tokens refs s (e + 1) (e + 1)))
    else fallback refs s st i img

skipWs :: String -> Int -> Int
skipWs s i = if isWs (charAt i s) && charAt i s /= -1 then skipWs s (i + 1) else i

-- end of a link title starting at `i` (`i` itself if there is none)
titleEnd :: String -> Int -> Int
titleEnd s i =
  let c = charAt i s in
  let closer = if c == '(' then ')' else c in
  if c == '"' || c == 39 || c == '(' then quoteEnd s (i + 1) closer i else i

quoteEnd :: String -> Int -> Int -> Int -> Int
quoteEnd s i q start =
  let c = charAt i s in
  if c == -1 then start
  else if c == 92 then quoteEnd s (i + 2) q start
  else if c == q then i + 1
  else quoteEnd s (i + 1) q start

refLink :: List Ref -> String -> Int -> Int -> Bool -> String -> Int -> List Tok
refLink refs s st i img text close =
  let hasLabel = charAt (close + 1) s == '[' in
  let lEnd = if hasLabel then labelEnd s (close + 2) else -1 in
  let label = if lEnd > close + 2 then substr (close + 2) (lEnd - close - 2) s else text in
  let next = if lEnd >= 0 then lEnd + 1 else close + 1 in
  case findRef (normLabel label) refs of
    Nothing -> fallback refs s st i img
    Just r -> case r of
      Ref _ d t -> textTok s st i (Cons (TRaw (linkHtml refs img text d t)) (tokens refs s next next))

-- not a link: the bracket is literal text
fallback :: List Ref -> String -> Int -> Int -> Bool -> List Tok
fallback refs s st i img = tokens refs s st (if img then i + 2 else i + 1)

linkHtml :: List Ref -> Bool -> String -> String -> String -> String
linkHtml refs img text dest title =
  let t = if strLen title > 0 then " title=\"" ++ escape title ++ "\"" else "" in
  if img then "<img src=\"" ++ escUrl dest ++ "\" alt=\"" ++ stripTags (inline refs text) ++ "\"" ++ t ++ " />"
  else "<a href=\"" ++ escUrl dest ++ "\"" ++ t ++ ">" ++ inline refs text ++ "</a>"

-- an image's alt text is the plain text of its description
stripTags :: String -> String
stripTags s = strConcat (reverse (stripGo s 0 False Nil))

stripGo :: String -> Int -> Bool -> List String -> List String
stripGo s i inTag acc =
  let c = charAt i s in
  if c == -1 then acc
  else if c == '<' then stripGo s (i + 1) True acc
  else if c == '>' && inTag then stripGo s (i + 1) False acc
  else if inTag then stripGo s (i + 1) True acc
  else stripGo s (i + 1) False (Cons (chr c) acc)

-- ─── emphasis ───

-- `before` holds the tokens already passed, nearest first. At each closer, look back for the
-- nearest opener of the same character; wrap what lies between and start over.
resolve :: List Tok -> List Tok -> List Tok
resolve before ts = case ts of
  Nil -> reverse before
  Cons t rest -> case t of
    TDelim c n op cl orig done ->
      if cl && not done then
        (case findOpener c orig op Nil before of
          NotFound back -> resolve (Cons (TDelim c n op cl orig True) back) rest
          Found m -> resolve Nil (matchAt m n op cl orig rest))
      else resolve (Cons (TDelim c n op cl orig done) before) rest
    _ -> resolve (Cons t before) rest

-- the opener found: the tokens between (in order), the opener's run, and the tokens before it
data Match = Match (List Tok) Int Int Bool Bool Int Bool (List Tok)

-- no opener: the passed tokens are handed back (nearest first, as they came)
data Found = Found Match | NotFound (List Tok)

findOpener :: Int -> Int -> Bool -> List Tok -> List Tok -> Found
findOpener c corig cOpen inner before = case before of
  Nil -> NotFound (reverse inner)
  Cons t rest -> case t of
    TDelim d n op cl orig done ->
      if d == c && op && n > 0 && not (ruleOf3 op cl orig cOpen corig) then
        Found (Match inner d n op cl orig done rest)
      else findOpener c corig cOpen (Cons (TDelim d n op cl orig done) inner) rest
    _ -> findOpener c corig cOpen (Cons t inner) rest

-- the rule of 3: when either side can both open and close, the run lengths may not add up to a
-- multiple of 3 unless both are
ruleOf3 :: Bool -> Bool -> Int -> Bool -> Int -> Bool
ruleOf3 oOpen oClose oOrig cOpen cOrig =
  (oClose || cOpen) && mod3 (oOrig + cOrig) == 0 && not (mod3 oOrig == 0 && mod3 cOrig == 0)

mod3 :: Int -> Int
mod3 x = x - (x / 3) * 3

-- rebuild the token list with the matched pair wrapped
matchAt :: Match -> Int -> Bool -> Bool -> Int -> List Tok -> List Tok
matchAt m cn cOpen cClose corig rest = case m of
  Match inner c on oOpen oClose oorig odone outer ->
    let use = if on >= 2 && cn >= 2 then 2 else 1 in
    let tag = if use == 2 then "strong" else "em" in
    let wrapped = TRaw ("<" ++ tag ++ ">" ++ renderToks inner ++ "</" ++ tag ++ ">") in
    let after = if cn - use > 0 then Cons (TDelim c (cn - use) cOpen cClose corig False) rest else rest in
    let mid = Cons wrapped after in
    let withOpen = if on - use > 0 then Cons (TDelim c (on - use) oOpen oClose oorig odone) mid else mid in
    append (reverse outer) withOpen

renderToks :: List Tok -> String
renderToks ts = strConcat (tokPieces ts)

tokPieces :: List Tok -> List String
tokPieces ts = case ts of
  Nil -> Nil
  Cons t rest -> Cons (tokHtml t) (tokPieces rest)

tokHtml :: Tok -> String
tokHtml t = case t of
  TText s -> escape s
  TRaw s -> s ++ ""
  TDelim c n _ _ _ _ -> rep c n

-- ─── HTML output ───

-- Each renderer returns the output as a list of pieces, joined once by `toHtml` (`strConcat`): a
-- list `++` copies only its left list's cells, where a String `++` copies both strings, so
-- building the document with String `++` would copy the growing output at every block.
render :: List Ref -> List Block -> List String
render refs bs = case bs of
  Nil -> Nil
  Cons b rest -> blockHtml refs b ++ render refs rest

blockHtml :: List Ref -> Block -> List String
blockHtml refs b = case b of
  BPara s -> ["<p>", inline refs s, "</p>\n"]
  BHead n s -> ["<h" ++ show n ++ ">", inline refs s, "</h" ++ show n ++ ">\n"]
  BCode info body -> ["<pre><code" ++ langAttr info ++ ">", escape body, "</code></pre>\n"]
  BQuote inner -> Cons "<blockquote>\n" (render refs inner ++ ["</blockquote>\n"])
  BList ordered start tight items ->
    let open = if not ordered then "<ul>\n" else if start == 1 then "<ol>\n" else "<ol start=\"" ++ show start ++ "\">\n" in
    let close = if ordered then "</ol>\n" else "</ul>\n" in
    Cons open (itemsHtml refs tight items ++ [close])
  BRule -> ["<hr />\n"]
  BBlank -> Nil
  BRefs _ -> Nil

langAttr :: String -> String
langAttr info =
  if isBlank info then "" else " class=\"language-" ++ escape (firstWord info) ++ "\""

firstWord :: String -> String
firstWord s = substr 0 (wordEndAt s 0) s

wordEndAt :: String -> Int -> Int
wordEndAt s i = if isWs (charAt i s) then i else wordEndAt s (i + 1)

itemsHtml :: List Ref -> Bool -> List (List Block) -> List String
itemsHtml refs tight items = case items of
  Nil -> Nil
  Cons it rest -> Cons "<li>" (itemBody refs tight False it ++ Cons "</li>\n" (itemsHtml refs tight rest))

-- in a tight list a paragraph is written without `<p>`; any other block starts on a new line
itemBody :: List Ref -> Bool -> Bool -> List Block -> List String
itemBody refs tight nl bs = case bs of
  Nil -> Nil
  Cons b rest -> case b of
    BBlank -> itemBody refs tight nl rest
    BRefs _ -> itemBody refs tight nl rest
    BPara s ->
      if tight then Cons (inline refs s) (itemBody refs tight False rest)
      else Cons (if nl then "" else "\n") (blockHtml refs b ++ itemBody refs tight True rest)
    _ -> Cons (if nl then "" else "\n") (blockHtml refs b ++ itemBody refs tight True rest)

-- ─── main ───

toHtml :: String -> String
toHtml src =
  let blocks = parseBlocks (map expandTabs (lines src)) in
  let refs = collectRefs blocks in
  strConcat (render refs blocks)

main :: IO ()
main = do
  let path = getArg 0
  let src = if strLen path == 0 then readFile "/dev/stdin" else readFile path
  putStr (toHtml src)
