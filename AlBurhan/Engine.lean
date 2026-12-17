import AlBurhan.Parser
import AlBurhan.Words
/-!
# محرك «البرهان»: كل قواعد Lean بكلمات عربية

The rest of the library gives AlBurhan its own short forms (`عرف`, `قيم`, `افعل`…).
This file opens *all* of Lean's grammar to Arabic words, without copying that grammar:

1. the text of the command is lexed, and each Arabic word of the table in
   `AlBurhan/Words.lean` is replaced by its Lean word (`صنف` ↦ `class`);
   an Arabic name becomes a placeholder that Lean accepts as a name;
2. **Lean's own parser** reads the result, with the tokens, notations and macros
   known at that point of the file;
3. every position, name and literal of the syntax tree is put back to what the
   file really contains, so messages, goals and names stay Arabic.

Lean therefore sees an ordinary syntax tree: whatever Lean can say, AlBurhan says.

Lean keeps the parser that reads furthest, so a command that only the short forms of
`AlBurhan/Syntax.lean` can read still works, and on a tie the engine wins. Two short forms
say more than Lean's: `نوع لون | أحمر | أخضر` and `بنية نقطة حيث (س : عدد)` also derive
`Repr` and `BEq`. For those the engine gives way (`shortForm`).

## Layout

Lean's parser compares columns (`checkColGe`, the bullets `·`…), and a Lean word does
not have the length of the Arabic one. So the parser is given, next to the Lean text,
a *ruler*: a text with the same byte positions but, for each replaced word, exactly
as many characters as the Arabic word has. Columns are measured on the ruler,
hence they are the columns of the file.
-/
open Lean Parser

namespace AlBurhan.Engine

-- The parser runs in Lean's interpreter, where each extracted constant costs a lookup.
set_option compiler.extract_closed false

abbrev Pos := String.Pos.Raw

def sub (s : String) (b e : Pos) : String := String.Pos.Raw.extract s b e
def at' (s : String) (i : Pos) : Char := String.Pos.Raw.get s i
def after (s : String) (i : Pos) : Pos := String.Pos.Raw.next s i

/-! ## 1. Lexing -/

inductive Kind
  | word | sym | lit | doc
  deriving BEq, Inhabited, Repr

structure Tok where
  kind : Kind
  start : Pos
  stop : Pos
  text : String
  /-- how many brackets are open before this token -/
  depth : Nat
  /-- a line break lies between the previous token and this one -/
  newline : Bool
  /-- nothing lies between the previous token and this one -/
  glued : Bool
  deriving Inhabited, Repr

def isArabicStart (c : Char) : Bool := isArLetter c
def isWordStart (c : Char) : Bool := isArLetter c || isIdFirst c || c == '«'
def isWordRest (c : Char) : Bool := isArRest c || isIdRest c
def hasArabic (s : String) : Bool := s.any fun c => 0x0600 ≤ c.val && c.val ≤ 0x06FF

structure LexState where
  pos : Pos
  toks : Array Tok := #[]
  depth : Nat := 0
  newline : Bool := false
  /-- The text ended inside a string, a comment or a bracketed name. -/
  cut : Bool := false
  deriving Inhabited

/-- Symbols of more than one character that the translation must not split. -/
def symbols : List String :=
  ["<|>", "<;>", "|||", "|>.", "<==", "<=>", "<|", "|>", "||", "<=", "=>", ":=", "=:", "==",
   "!=", "`(", "#[", "#v[", "%[", "//", "++", ".."]

/-- Words after which a string may hold `{…}` code, besides those that end in `!`. -/
def interpolating : List String :=
  ["throwError", "throwErrorAt", "dbg_trace", "logNamedError", "logNamedWarning",
   "throwNamedError", "ارم_خطأ", "ارم_خطأ_عند", "تتبع_تصحيح"]

section
variable (s : String) (stop : Pos)

def LexState.push (st : LexState) (kind : Kind) (e : Pos) : LexState :=
  let glued := match st.toks.back? with
    | some t => t.stop == st.pos
    | none => false
  { st with
    pos := e, newline := false
    toks := st.toks.push
      { kind, start := st.pos, stop := e, text := sub s st.pos e, depth := st.depth,
        newline := st.newline, glued } }

partial def blockComment (i : Pos) (nesting : Nat) : Pos × Bool :=
  if i ≥ stop then (stop, true) else
  let c := at' s i
  let j := after s i
  if c == '-' && at' s j == '/' && j < stop then
    if nesting ≤ 1 then (after s j, false) else blockComment (after s j) (nesting - 1)
  else if c == '/' && at' s j == '-' && j < stop then blockComment (after s j) (nesting + 1)
  else blockComment j nesting

partial def plainString (i : Pos) : Pos × Bool :=
  if i ≥ stop then (stop, true) else
  let c := at' s i
  if c == '\\' then plainString (after s (after s i))
  else if c == '"' then (after s i, false)
  else plainString (after s i)

partial def rawString (i : Pos) (close : String) : Pos × Bool :=
  if i ≥ stop then (stop, true) else
  let e : Pos := ⟨i.byteIdx + close.utf8ByteSize⟩
  if at' s i == '"' && sub s i e == close then (e, false) else rawString (after s i) close

partial def skipWhile (p : Char → Bool) (i : Pos) : Pos :=
  if i < stop && p (at' s i) then skipWhile p (after s i) else i

/-- One part of a name, from its first character; `«…»` is one part. -/
def wordPart (i : Pos) : Pos :=
  if at' s i == '«' then after s (skipWhile s stop (· != '»') i)
  else skipWhile s stop isWordRest (after s i)

partial def wordEnd (i : Pos) : Pos :=
  let e := wordPart s stop i
  if e < stop && at' s e == '.' then
    let f := after s e
    if f < stop && isWordStart (at' s f) then wordEnd f else e
  else if e < stop && at' s e == '؟' then after s e
  -- `نوع_من%`; in `ن%2` the sign is an operator
  else if e < stop && at' s e == '%' && wordTable.contains (sub s i e ++ "%") then after s e
  else e

mutual
/-- Lexes code up to `stop`, or up to the `}` that closes a hole of a string. -/
partial def lexCode (st : LexState) (hole : Option Nat) : LexState :=
  let i := st.pos
  if st.cut || i ≥ stop then { st with cut := st.cut || hole.isSome } else
  let c := at' s i
  let j := after s i
  if c == '\n' then lexCode { st with pos := j, newline := true } hole
  else if c.isWhitespace then lexCode { st with pos := j } hole
  else if c == '-' && at' s j == '-' then
    lexCode { st with pos := skipWhile s stop (· != '\n') i } hole
  else if c == '/' && at' s j == '-' then
    let k := after s j
    let (e, cut) := blockComment s stop k 1
    if at' s k == '-' || at' s k == '!' then
      lexCode { st.push s .doc e with cut } hole
    else lexCode { st with pos := e, cut, newline := st.newline || (sub s i e).contains '\n' } hole
  else if c == '"' then
    let interpolated : Bool := match st.toks.back? with
      | some t => (t.kind == .word || t.text == "]") &&
          (t.text.endsWith "!" || interpolating.contains t.text) ||
          (t.text == "]" && isTrace st.toks)
      | none => false
    if interpolated then
      lexCode (lexString { st with pos := j } i) hole
    else
      let (e, cut) := plainString s stop j
      lexCode { st.push s .lit e with cut } hole
  else if c == 'r' && (at' s j == '"' || (at' s j == '#' && at' s (skipWhile s stop (· == '#') j) == '"')) then
    let q := skipWhile s stop (· == '#') j
    let close := "\"" ++ "".pushn '#' (q.byteIdx - j.byteIdx)
    let (e, cut) := rawString s stop (after s q) close
    lexCode { st.push s .lit e with cut } hole
  else if c == '\'' && (at' s j == '\\' || at' s (after s j) == '\'') then
    let k := if at' s j == '\\' then after s (after s j) else after s j
    let e := after s (skipWhile s stop (· != '\'') k)
    lexCode (st.push s .lit e) hole
  else if c.isDigit then
    let e := skipWhile s stop Char.isAlphanum i
    let e := if at' s e == '.' && (at' s (after s e)).isDigit
      then skipWhile s stop Char.isAlphanum (after s e) else e
    lexCode (st.push s .lit e) hole
  else if isWordStart c then
    lexCode (st.push s .word (wordEnd s stop i)) hole
  else if c == '#' && (at' s j).isAlpha && at' s j != 'v' then
    lexCode (st.push s .sym (skipWhile s stop (fun c => c.isAlphanum || c == '_' || c == '!') j)) hole
  else
    let e : Pos := match symbols.find? fun (x : String) => sub s i ⟨i.byteIdx + x.utf8ByteSize⟩ == x with
      | some x => ⟨i.byteIdx + x.utf8ByteSize⟩
      | none => j
    let last := at' s ⟨e.byteIdx - 1⟩
    if c == '}' && hole == some st.depth then st
    else if "([{⟨⦃⟦⌊⌈".contains c || last == '(' || last == '[' then
      let st := st.push s .sym e
      lexCode { st with depth := st.depth + 1 } hole
    else if ")]}⟩⦄⟧⌋⌉".contains c then
      lexCode ({ st with depth := st.depth - 1 }.push s .sym e) hole
    else lexCode (st.push s .sym e) hole

/-- `trace[…] "…"` -/
partial def isTrace (toks : Array Tok) : Bool :=
  match toks.back? with
  | some close =>
    let before := toks.toList.reverse.drop 1 |>.dropWhile (fun t => t.depth > close.depth)
    match before with
    | o :: t :: _ => o.text == "[" && (t.text == "trace" || t.text == "Macro.trace" || t.text == "أثر")
    | _ => false
  | none => false

/-- An interpolated string. Its text stays as it is, the code in `{…}` is lexed. -/
partial def lexString (st : LexState) (from_ : Pos) : LexState :=
  let i := st.pos
  if st.cut || i ≥ stop then { st with cut := true } else
  let c := at' s i
  if c == '\\' then lexString { st with pos := after s (after s i) } from_
  else if c == '"' then { st with pos := from_ }.push s .lit (after s i)
  else if c == '{' then
    let st := { st with pos := from_ }.push s .lit (after s i)
    let depth := st.depth
    let st := lexCode { st with depth := depth + 1 } (some (depth + 1))
    lexString { st with depth } st.pos
  else lexString { st with pos := after s i } from_
end
end

/-! ## 2. Translating -/

/-- A stretch of the Lean text that replaces an Arabic word. -/
structure Seg where
  /-- range in the Lean text -/
  tStart : Pos
  tStop : Pos
  /-- range in the file -/
  oStart : Pos
  oStop : Pos
  deriving Inhabited, Repr

structure Translation where
  /-- the text given to Lean's parser -/
  text : String
  /-- the same positions with the columns of the file (see the header) -/
  ruler : String
  segs : Array Seg
  /-- position of `text` in the file -/
  base : Pos

/-- The character that stands for every Arabic letter of a name. -/
def placeholder : Char := 'ā'

/-- `n` characters that fill `bytes` bytes, the widest ones last. -/
def ruler (n bytes : Nat) : String := Id.run do
  let mut out := ""
  let mut left := bytes
  for k in [0:n] do
    let rest := n - k - 1
    -- the characters after this one can hold at most four bytes each
    let w := max 1 (left - 4 * rest)
    out := out.push (if w ≤ 1 then 'x' else if w == 2 then 'ā' else if w == 3 then '€' else '𝔸')
    left := left - min w 4
  return out

/-- Is this word one of Lean's or AlBurhan's tokens, or a token that the file declares? -/
def isToken (tokens : TokenTable) (w : String) : Bool :=
  (tokens.find? w).isSome && (w.length > 1 || reservedLetters.contains w)

/-- Words that may come before the word of a command. -/
def modifierWords : List String :=
  ["خاص", "محمي", "عام", "محلي", "نطاقي", "جزئي", "غير_آمن", "غير_حسابي", "غير_عودي", "فوقي", "في",
   "متبادل", "private", "protected", "public", "local", "scoped", "partial", "unsafe",
   "noncomputable", "nonrec", "meta", "in", "mutual"]

/-- `قائمة.طول` ↦ the name with these parts; `«…»` is one part. -/
def nameOf (w : String) : Name := Id.run do
  let mut parts : List String := []
  let mut cur := ""
  let mut quoted := false
  for c in w.toList do
    if c == '«' then quoted := true
    else if c == '»' then quoted := false
    else if c == '.' && !quoted then parts := cur :: parts; cur := ""
    else cur := cur.push c
  let whole := (cur :: parts).reverse
  -- `عدد.succ` is `Nat.succ`: the types are notations, not names.
  let named := match whole with
    | p :: q :: r => (typeTable[p]?.getD p) :: q :: r
    | _ => whole
  return named.foldl (init := .anonymous) fun n p =>
    match n, p.toNat? with
    | .anonymous, _ => .str n p
    | _, some k => .num n k
    | _, none => .str n p

/-- Words of a statement that may bind with `←`. -/
def bindWords : List String :=
  ["ليكن", "متغير", "هيئ", "لدينا", "let", "have", "initialize", "builtin_initialize"]

/-- The text of each token in Lean, `none` when it does not change. -/
def translate (tokens : TokenTable) (toks : Array Tok) : Array (Option String) := Id.run do
  let mut out : Array (Option String) := Array.replicate toks.size none
  -- For each open bracket: is the arrow of a `fun` or of a case still to come?
  let mut arrows : Array Bool := #[false]
  -- In `نوع` and `بنية`, `|` starts a constructor: it has no arrow.
  let mut constructors := false
  -- Arrows `→` of `ليكن س → …`, already seen to be `←`.
  let mut binds : List Nat := []
  -- Names of namespaces: the parser looks them up, so it needs the name and not a placeholder.
  let mut spaces := false
  -- Arrows `←` that bind: written `<-`, which AlBurhan's `ب ← أ` (an implication) does not take.
  let mut assigns : List Nat := []
  let arabic := toks.any fun t => (t.kind == .word || t.kind == .sym) && hasArabic t.text
  for h : i in [0:toks.size] do
    let t := toks[i]
    while arrows.size > t.depth + 1 do arrows := arrows.pop
    while arrows.size < t.depth + 1 do arrows := arrows.push false
    if t.newline then arrows := arrows.set! t.depth false
    let prev? := if i == 0 then none else some toks[i-1]!
    let prev := (prev?.map (·.text)).getD ""
    if t.newline || i == 0 then
      let cmd := !([":", ":=", "=:", "→", "←", "⟵", ",", "،", "("].contains prev)
      if cmd && !(t.text == "|") && t.depth == 0 && t.kind == .word then constructors := false
    -- The rest of the statement: up to a new line, a `;` or the closing bracket.
    let rest : Unit → List (Nat × Tok) := fun _ => Id.run do
      let mut r := []
      for j in [i+1:toks.size] do
        let u := toks[j]!
        if u.depth < t.depth || (u.newline && u.depth == t.depth) then break
        if u.depth == t.depth && (u.text == ";" || u.text == "؛") then break
        if u.depth == t.depth then r := (j, u) :: r
      return r.reverse
    let restHas := fun (xs : List String) => (rest ()).any fun (_, u) => xs.contains u.text
    let next := (toks[i+1]?.map (·.text)).getD ""
    if t.newline || t.text == "في" || t.text == "in" || t.depth > 0 then spaces := false
    if ["افتح", "فضاء", "نهاية", "صدر", "open", "namespace", "end", "export"].contains t.text then spaces := true
    else if spaces && t.kind == .word && hasArabic t.text && !["باستثناء", "بتسمية", "نطاقي"].contains t.text then
      let name := match typeTable[t.text]? with
        | some n => n
        | none => (nameOf t.text).toString
      if name.utf8ByteSize ≤ 4 * t.text.length then
        out := out.set! i (some name)
        continue
    if bindWords.contains t.text || (t.newline && ["(", "⟨"].contains t.text &&
        !([":", ":=", "=:", "→", "←", "⟵", ",", "،", "=>", "<="].contains prev)) then
      let r := rest ()
      let sign := r.find? fun (_, u) => [":=", "=:", "←", "<-"].contains u.text
      if let some (j, u) := sign then
        let typed := r.any fun (k, u) => k < j && u.text == ":"
        -- `ليكن ح : ب ← أ := …`: there the arrow is part of the type
        let type := typed && r.any fun (k, u) => k > j && (u.text == ":=" || u.text == "=:")
        if u.text == "←" && !type then assigns := j :: assigns
    if t.kind == .sym then
      match t.text with
      | "|" => if !constructors && !prev.startsWith "`(" &&
          !(i ≥ 2 && t.glued && toks[i-2]!.text == "`(") then arrows := arrows.set! t.depth true
      | "λ" => arrows := arrows.set! t.depth true
      | "=>" | "↤" =>
        if t.text == "↤" && arrows[t.depth]! then out := out.set! i (some "=>")
        arrows := arrows.set! t.depth false
      | "<=" =>
        if arabic && arrows[t.depth]! then
          out := out.set! i (some "=>")
          arrows := arrows.set! t.depth false
      | "=:" => out := out.set! i (some ":=")
      | "-" =>
        -- `القيمة_المطلقة -19`: a minus after a space and right before a number is the
        -- number's sign, not a subtraction (`س - 1` and `س-1` subtract). Lean gets `(-19)`.
        if let (some p, some n) := (prev?, toks[i+1]?) then
          if !t.glued && n.glued && n.kind == .lit && (at' n.text 0).isDigit && !n.newline &&
              (p.kind == .word || p.kind == .lit) then
            out := (out.set! i (some "(-")).set! (i+1) (some (n.text ++ ")"))
      | "،" => out := out.set! i (some ",")
      | "؛" => out := out.set! i (some ";")
      | "؟" => out := out.set! i (some "?")
      | "←" => if assigns.contains i then out := out.set! i (some "<-")
      | "→" => if binds.contains i then out := out.set! i (some "←")
      | _ => pure ()
    else if t.kind == .word then
      if t.text == "fun" then arrows := arrows.set! t.depth true
      if ["inductive", "structure", "class", "coinductive"].contains t.text then constructors := true
      if !hasArabic t.text then continue
      -- After `.`, `` ` `` or `$` it is a name.
      if t.glued && (prev == "." || prev == "`" || prev == "$" || prev == "``") then continue
      let mut word : Option String := none
      let mut keep := false
      match t.text with
      | "ليكن" =>
        let r := rest ()
        let sign := r.find? fun (_, u) => [":=", "=:", "←", "عودي"].contains u.text
        if sign.isSome then word := some "let"
        else
          -- `ليكن س → قراءة`: the arrow comes right after one name or one pattern
          match r.find? fun (_, u) => u.text == "→" || u.text == ":" with
          | some (j, u) =>
            let first := r.filter fun (k, _) => k < j
            if u.text == ":" then word := some "let"
            else if (first.length ≤ 1 ||
                (first.length == 2 && "([⟨".contains (at' first.head!.2.text 0))) then
              word := some "let"; binds := j :: binds
            else word := some "intro"
          | none => word := some "intro"
      | "لكل" => word := some (if (rest ()).takeWhile (fun (_, u) => u.text != "،" && u.text != ",")
          |>.any (fun (_, u) => u.text == "في") then "for" else "∀")
      | "صحيح" | "خطأ" =>
        -- Lean reads the words `true` and `false` themselves here, not a term
        if i ≥ 2 && (["اضبط", "set_option"].contains toks[i-2]!.text || (prev == ":=" || prev == "=:") &&
            ["جزء_من", "المواضع", "استوعب", "substring", "positions", "internalize", "dependent"].contains
              toks[i-2]!.text) then
          word := some (if t.text == "صحيح" then "true" else "false")
      | "افعل" => if prev == "مرات" then keep := true
      | "كرر" => if restHas ["مرات"] then keep := true
      | "بسط" => word := if ["[", "فقط", "عند"].contains next then some "simp" else none
                 keep := word.isNone
      | "بالاستقراء" =>
        if restHas ["مع", "بتعميم", "باستعمال"] then word := some "induction" else keep := true
      | "نوع" =>
        let command : Bool := match prev? with
          | none => true
          | some p => p.kind == .doc || p.text == "صنف" || p.text == "class" || modifierWords.contains p.text || p.text == "]" && p.depth == 0
              && (i < 2 || t.newline || toks[i-2]!.depth > 0 && !t.glued && isAttr toks (i-1)) ||
              (t.newline && !([":", ":=", "=:", "→", "←", "⟵", ",", "،", "(", "×"].contains p.text))
        word := some (if command then "inductive" else "Type")
      | _ => pure ()
      if keep then continue
      -- `؟` and `!` after a word: `بسط؟` is `simp?`
      let last := at' t.text ⟨t.text.utf8ByteSize - (if t.text.endsWith "؟" then 2 else 1)⟩
      let mark := if last == '؟' || last == '?' then "?" else if last == '!' then "!" else ""
      if word.isNone then
        if mark == "" then word := wordTable[t.text]?
        else
          let base := (t.text.dropEnd 1).toString
          word := wordTable[t.text]? <|> wordTable[base ++ mark]? <|> (wordTable[base]?.map (· ++ mark))
            <|> (if base == "بسط" then some ("simp" ++ mark) else none)
            <|> (if base == "قيم" then some ("#eval" ++ mark) else none)
      match word with
      | some w =>
        if ["inductive", "structure", "class", "coinductive"].contains w then constructors := true
        if w == "fun" then arrows := arrows.set! t.depth true
        out := out.set! i (some w)
      | none =>
        if isToken tokens t.text then continue
        out := out.set! i none
  return out
where
  /-- Does the `]` at `i` close an attribute `@[…]`? -/
  isAttr (toks : Array Tok) (i : Nat) : Bool := Id.run do
    let d := toks[i]!.depth
    for k in [1:i+1] do
      let u := toks[i-k]!
      if u.depth == d then
        return u.text == "[" && i-k ≥ 1 && toks[i-k-1]!.text == "@" || u.text == "@["
    return false

/-- In the categories `tactic` and `conv`, Lean makes the first word of a rule a word that stays
free as a name. It can do that only for words that it reads as names, which Arabic
words are not, so `colGe` (which reads nothing) is put before the first string of
`ماكرو "أغلق" : تكتيك`. Returns the strings that need it. -/
def firstWords (toks : Array Tok) : List Nat := Id.run do
  let mut out := []
  for h : i in [0:toks.size] do
    let t := toks[i]
    if !["ماكرو", "صياغة", "تفصيل", "macro", "syntax", "elab"].contains t.text then continue
    let mut first : Option Nat := none
    let mut category := ""
    for j in [i+1:toks.size] do
      let u := toks[j]!
      if u.newline && u.start.byteIdx > 0 && u.depth == t.depth && u.kind != .lit && toks[j-1]!.text != ":" &&
        first.isSome && u.text != ":" then break
      if u.depth != t.depth then continue
      if u.text == "=>" then break
      if u.kind == .lit && first.isNone then first := some j
      if toks[j-1]!.text == ":" then category := u.text
    if let some j := first then
      if ["تكتيك", "tactic", "بتحويل", "conv"].contains category && isArLetter (at' toks[j]!.text ⟨1⟩) &&
          !(j > 0 && toks[j-1]!.text == "colGe") then
        out := j :: out
  return out

/-- Names to leave in Arabic letters: tokens of AlBurhan or of the file. -/
def build (tokens : TokenTable) (s : String) (base pos stop : Pos) (toks : Array Tok) : Translation :=
  Id.run do
  let words := translate tokens toks
  let firsts := firstWords toks
  let mut text := sub s base pos
  let mut rul := text
  let mut segs : Array Seg := #[]
  let mut at_ := pos
  for h : i in [0:toks.size] do
    let t := toks[i]
    let between := sub s at_ t.start
    text := text ++ between
    rul := rul ++ between
    if firsts.contains i then
      let tStart := text.rawEndPos
      text := text ++ "colGe "
      rul := rul ++ ruler 2 6
      segs := segs.push { tStart, tStop := text.rawEndPos, oStart := t.start, oStop := t.start }
    match words[i]! with
    | some w =>
      let n := t.text.length
      let w := w.pushn ' ' (n - w.utf8ByteSize)
      let tStart := text.rawEndPos
      text := text ++ w
      rul := rul ++ ruler n w.utf8ByteSize
      segs := segs.push { tStart, tStop := text.rawEndPos, oStart := t.start, oStop := t.stop }
    | none =>
      let name := t.kind == .word && hasArabic t.text && !(isToken tokens t.text &&
        !(t.glued && i > 0 && [".", "`", "$", "``"].contains toks[i-1]!.text))
      text := text ++ (if name then t.text.map fun c =>
        if c == '؟' || 0x0600 ≤ c.val && c.val ≤ 0x06FF then placeholder else c else t.text)
      rul := rul ++ t.text
    at_ := t.stop
  let between := sub s at_ stop
  return { text := text ++ between, ruler := rul ++ between, segs, base }

/-- The position in the file of a position of the Lean text. -/
def Translation.back (tr : Translation) (p : Pos) : Pos := Id.run do
  -- the last replaced word that starts at or before `p`
  let mut lo := 0
  let mut hi := tr.segs.size
  while lo < hi do
    let m := (lo + hi) / 2
    if tr.segs[m]!.tStart ≤ p then lo := m + 1 else hi := m
  if lo == 0 then return ⟨tr.base.byteIdx + p.byteIdx⟩
  let g := tr.segs[lo-1]!
  if p == g.tStart then return g.oStart
  if p ≤ g.tStop then return g.oStop
  return ⟨g.oStop.byteIdx + (p.byteIdx - g.tStop.byteIdx)⟩

/-! ## 3. Back to the file -/

structure Back where
  tr : Translation
  /-- the text of the file -/
  src : String

def Back.sub (b : Back) (s : Substring.Raw) : Substring.Raw :=
  { str := b.src, startPos := b.tr.back s.startPos, stopPos := b.tr.back s.stopPos }

def Back.info (b : Back) : SourceInfo → SourceInfo
  | .original l p t e => .original (b.sub l) (b.tr.back p) (b.sub t) (b.tr.back e)
  | .synthetic p e c => .synthetic (b.tr.back p) (b.tr.back e) c
  | .none => .none

partial def Back.run (b : Back) (parent : List Name) : Syntax → Syntax
  | .missing => .missing
  | .node i k args => .node (b.info i) k (args.map (b.run (k :: parent.take 2)))
  | .atom i v =>
    let i := b.info i
    let kind := parent.head?.getD .anonymous
    match i.getPos?, i.getTailPos? with
    | some p, some e =>
      let orig := Engine.sub b.src p e
      if kind == nameLitKind && hasArabic orig then
        let n := nameOf (orig.dropWhile (· == '`')).toString
        .atom i ("`" ++ n.toString)
      else if v.contains placeholder || [strLitKind, charLitKind, interpolatedStrLitKind].contains kind then
        .atom i orig
      else .atom i v
    | _, _ => .atom i v
  | .ident i raw val pre =>
    let orig := b.sub raw
    let w := orig.toString
    if !hasArabic w then .ident (b.info i) orig val pre
    else if !raw.toString.contains placeholder && parent.any leanNames.contains then
      .ident (b.info i) orig val pre
    else .ident (b.info i) orig (nameOf w) pre

/-- The Arabic word of a Lean word in a message such as `expected 'then'`. -/
def arabicExpected (e : String) : String :=
  let w := (e.dropWhile (· == '\'')).toString
  let w := ((w.dropEndWhile (· == '\'')).trimAscii).toString
  match reverseTable[w]? with
  | some a => if e.startsWith "'" then s!"'{a}'" else e
  | none => e

def Back.error (b : Back) (e : Parser.Error) : Parser.Error :=
  let tk := match b.run [] e.unexpectedTk with
    | .atom i v => .atom i <| match i.getPos?, i.getTailPos? with
      | some p, some q => Engine.sub b.src p q
      | _, _ => v
    | t => t
  { e with unexpectedTk := tk, expected := e.expected.map arabicExpected }

def Back.stack (b : Back) (st : SyntaxStack) : Array Syntax :=
  (st.extract 0 st.size).map (b.run [])

/-! ## The parser -/

/-- Set while the engine runs: the commands inside its own text are Lean already. -/
def marker : Name := `alburhan.engine

/-- The start of the line of `i`. -/
partial def lineStart (s : String) (i : Pos) : Pos :=
  if i.byteIdx == 0 then i else
  let j := String.Pos.Raw.prev s i
  if at' s j == '\n' then i else lineStart s j

/-- The first line after `i`, at least `size` bytes further, that begins at column 0. -/
partial def chunkEnd (s : String) (stop : Pos) (from_ : Pos) (size : Nat) : Pos :=
  let rec go (i : Pos) : Pos :=
    if i ≥ stop then stop else
    let j := after s i
    if at' s i == '\n' && i.byteIdx ≥ from_.byteIdx + size && j < stop && !(at' s j).isWhitespace
    then j else go j
  go from_

/-- The tokens known to this command. `افتح فضاء في …` also brings the `نطاقي` notations of the
namespace, which are not in the table yet when the command starts. -/
def tokensAfterOpen (c : ParserContext) (toks : Array Tok) : TokenTable := Id.run do
  let mut env := c.env
  let mut found := false
  for h : i in [0:toks.size] do
    if toks[i].text != "افتح" && toks[i].text != "open" then continue
    for j in [i+1:toks.size] do
      let u := toks[j]!
      if u.kind != .word || u.text == "في" || u.text == "in" then break
      for ns in ResolveName.resolveNamespace env c.currNamespace c.openDecls (nameOf u.text) do
        env := parserExtension.activateScoped env ns
        found := true
  return if found then getTokenTable env else c.tokens

/-- Can the short form of `نوع` or `بنية` read this command, as far as `stop`? -/
def shortForm (c : ParserContext) (s : ParserState) (first : String) (stop : Pos) : Bool :=
  if first != "نوع" && first != "بنية" then false else
  let pmctx := { c.toParserModuleContext with options := c.options.setBool marker true }
  let r := topLevelCommandParserFn.run c.toInputContext pmctx c.tokens
    { cache := initCacheForInput c.inputString, pos := s.pos }
  r.errorMsg.isNone && r.pos ≥ stop

/-- The first code after `i`: comments may be long, and say nothing about the command. -/
partial def skipComments (s : String) (stop : Pos) (i : Pos) : Pos :=
  if i ≥ stop then i else
  let j := after s i
  if (at' s i).isWhitespace then skipComments s stop j
  else if at' s i == '/' && at' s j == '-' then skipComments s stop (blockComment s stop (after s j) 1).1
  else if at' s i == '-' && at' s j == '-' then skipComments s stop (skipWhile s stop (· != '\n') i)
  else i

partial def attempt (c : ParserContext) (s : ParserState) (size : Nat) : ParserState :=
  let src := c.inputString
  let start := s.pos
  let stop := chunkEnd src c.endPos start size
  let lexed := lexCode src stop { pos := start } none
  let whole := stop ≥ c.endPos
  if lexed.cut && !whole then attempt c s (size * 4) else
  let tr := build (tokensAfterOpen c lexed.toks) src (lineStart src start) start stop lexed.toks
  -- Nothing to translate, or Arabic in comments and strings only: the command belongs to Lean.
  if tr.segs.isEmpty && !lexed.toks.any (fun t => t.kind == .word && hasArabic t.text) then
    s.mkError "command" else
  let inner : ParserState := { cache := initCacheForInput tr.text, pos := ⟨start.byteIdx - tr.base.byteIdx⟩ }
  let ictx := { inputString := tr.text, fileName := c.fileName, fileMap := FileMap.ofString tr.ruler : InputContext }
  let pmctx := { c.toParserModuleContext with options := c.options.setBool marker true }
  let r := topLevelCommandParserFn.run ictx pmctx c.tokens inner
  -- The command may go on after the chunk.
  if r.pos ≥ tr.text.rawEndPos && !whole then attempt c s (size * 4) else
  let b : Back := { tr, src }
  let stopPos := tr.back r.pos
  if r.errorMsg.isNone && shortForm c s ((lexed.toks[0]?.map (·.text)).getD "") stopPos then
    s.mkError "command" else
  let stx := if r.stxStack.isEmpty then .missing else b.run [] r.stxStack.back
  let s := s.pushSyntax stx |>.setPos stopPos
  let recovered := r.recoveredErrors.map fun (p, st, e) =>
    (tr.back p, (b.stack st).foldl (·.push ·) SyntaxStack.empty, b.error e)
  -- Lean tries its other parsers after this one, and an English `def` would report the
  -- Arabic name after it even though the command is read. A token that matches nothing at the start
  -- of the command makes them all stop there.
  let s := if r.errorMsg.isSome then s else
    let empty := c.mkEmptySubstringAt start
    let token := .atom (.original empty start empty start) "\u0000"
    { s with cache.tokenCache := { startPos := start, stopPos := start, token } }
  { s with
    lhsPrec := r.lhsPrec
    errorMsg := r.errorMsg.map b.error
    recoveredErrors := s.recoveredErrors ++ recovered }

def engineFn : ParserFn := fun c s =>
  if c.options.getBool marker false || c.quotDepth > 0 || c.atEnd s.pos then s.mkError "command" else
  let start := s.pos
  -- A command without Arabic belongs to Lean alone, except for the arrow `←` (see `translate`).
  let code := skipComments c.inputString c.endPos start
  let stop := chunkEnd c.inputString c.endPos code 400
  let text := sub c.inputString start stop
  if !hasArabic text && !text.contains '←' then s.mkError "command" else
  attempt c s (code.byteIdx - start.byteIdx + 400)

def leanInArabic : Parser where
  fn := engineFn

open PrettyPrinter in
@[combinator_formatter AlBurhan.Engine.leanInArabic]
def leanInArabic.formatter : Formatter := Formatter.throwBacktrack
open PrettyPrinter in
@[combinator_parenthesizer AlBurhan.Engine.leanInArabic]
def leanInArabic.parenthesizer : Parenthesizer := Parenthesizer.throwBacktrack

/-- Every command of Lean, written with the Arabic words of `AlBurhan/Words.lean`. -/
@[command_parser high] def leanCommand : Parser := leanInArabic

end AlBurhan.Engine
