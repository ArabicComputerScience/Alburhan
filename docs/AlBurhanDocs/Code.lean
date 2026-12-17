import VersoManual
import AlBurhan

/-!
The code block `brhn`: Verso's `lean` block, shown in the words of the source.

AlBurhan gives Lean's parser the Lean word of each Arabic word (`AlBurhan/Engine.lean`), and
Verso shows the words that the syntax tree holds: `def` where the source has `عرف`. Both keep
the order of the source, so the highlighted words are matched to the source here, one by one.
-/

open Lean Elab Verso Doc Elab ArgParse
open Verso.Genre.Manual Verso.Genre.Manual.InlineLean
open SubVerso.Highlighting
open AlBurhan.Engine (Tok Pos lexCode wordTable typeTable at' sub)

namespace AlBurhanDocs

structure Align where
  src : String
  toks : Array Tok
  /-- What is before this position is already shown. -/
  pos : Pos := 0
  /-- The rest of the Lean text of the last Arabic word: `mut` after the `let` of `متغير`. -/
  rest : String := ""
  /-- Pairs of a Lean word and a source word that do not belong together: the two texts are out
  of step. -/
  odd : Array (String × String) := #[]

/-- The Lean words of the source words that depend on their place, and of the other signs. -/
def otherWords : List (String × List String) :=
  [("ليكن", ["let", "intro"]), ("لكل", ["for", "∀"]), ("نوع", ["inductive", "Type"]),
   ("بسط", ["simp"]), ("قيم", ["#eval"]), ("بالاستقراء", ["induction"]), ("صحيح", ["true"]), ("خطأ", ["false"]),
   ("<=", ["=>"]), ("=:", [":="]), ("↤", ["=>"]), ("،", [","]), ("؛", [";"]), ("؟", ["?"]), ("←", ["<-"]), ("→", ["←"])]

abbrev AlignM := StateM Align

def startsAt (src : String) (i : Pos) (s : String) : Bool :=
  let e : Pos := ⟨i.byteIdx + s.utf8ByteSize⟩
  e.byteIdx ≤ src.utf8ByteSize && sub src i e == s

/-- Text between words: kept when the source has it here. -/
def alignText (s : String) : AlignM Bool := do
  let st ← get
  if startsAt st.src st.pos s then
    set { st with pos := ⟨st.pos.byteIdx + s.utf8ByteSize⟩ }
    return true
  return false

/-- A word: the text before it that was not shown yet, and the word as the source has it. -/
def alignToken (content : String) : AlignM (String × String) := do
  let st ← get
  if startsAt st.src st.pos content then
    set { st with pos := ⟨st.pos.byteIdx + content.utf8ByteSize⟩, rest := "" }
    return ("", content)
  -- `«س».length` is `س.length` in the source
  let content := (content.replace "«" "").replace "»" ""
  if startsAt st.src st.pos content then
    set { st with pos := ⟨st.pos.byteIdx + content.utf8ByteSize⟩, rest := "" }
    return ("", content)
  if st.rest != "" && st.rest.startsWith content then
    set { st with rest := (st.rest.drop content.length).trimAsciiStart.toString }
    return ("", "")
  -- the engine adds it to the syntax of tactics
  if content == "colGe" then return ("", "")
  -- and `(-19)` around a number given to a function as `-19`
  if content == "(" && (st.toks.find? (·.stop > st.pos)).any (·.text == "-") then return ("", "")
  if content == ")" && st.pos.byteIdx > 0 && (at' st.src ⟨st.pos.byteIdx - 1⟩).isDigit then return ("", "")
  let some t := st.toks.find? fun t => t.stop > st.pos | return ("", "")
  let start := if t.start > st.pos then t.start else st.pos
  let gap := sub st.src st.pos start
  if startsAt st.src start content then
    set { st with pos := ⟨start.byteIdx + content.utf8ByteSize⟩, rest := "" }
    return (gap, content)
  -- `` `(tactic| `` is one word for Lean
  if content.startsWith "`(" && content.endsWith "|" then
    let i := st.toks.findIdx (·.stop > st.pos)
    if let some bar := st.toks[i+2]? then
      if t.text == "`(" && bar.text == "|" then
        set { st with pos := bar.stop, rest := "" }
        return (gap, sub st.src start bar.stop)
  let lean := (wordTable[t.text]?).getD ""
  let word := sub st.src start t.stop
  let parts := word.splitOn "."
  if t.kind == .word && parts.length > 1 && !content.contains '.' then
    -- One part of a name: `List` for the first word of `قائمة.طول`
    let part := parts.head!
    let known := typeTable[part]? == some content || (wordTable[part]?) == some content ||
      (lean.splitOn ".").contains content
    set { st with
      pos := ⟨start.byteIdx + part.utf8ByteSize⟩, rest := ""
      odd := if known then st.odd else st.odd.push (content, part) }
    return (gap, part)
  let rest := if lean.startsWith content then (lean.drop content.length).trimAsciiStart.toString else ""
  -- `تبسيط؟` is `simp?`
  let bare (s : String) : String := (s.dropEndWhile fun c => c == '؟' || c == '!' || c == '?').toString
  let others := (otherWords.lookup (bare t.text)).getD ((otherWords.lookup t.text).getD [])
  let known : Bool := lean.startsWith content || (lean.splitOn ".").contains content ||
    typeTable[t.text]? == some content ||
    bare content != "" && ((wordTable[bare t.text]?).getD "").startsWith (bare content) ||
    others.any fun w => w == content || w == bare content
  set { st with pos := t.stop, rest, odd := if known then st.odd else st.odd.push (content, word) }
  return (gap, word)

partial def align : Highlighted → AlignM Highlighted
  | .token t@{ kind := .lineComment, .. } | .token t@{ kind := .blockComment, .. }
  | .token t@{ kind := .commentDelim, .. } => do
    return if ← alignText t.content then .token t else .empty
  | .token t => do
    let (gap, content) ← alignToken t.content
    let shown := if content == "" then .empty else .token { t with content }
    return if gap == "" then shown else .seq #[.text gap, shown]
  | .text s => do return if ← alignText s then .text s else .empty
  | .unparsed s => do return if ← alignText s then .unparsed s else .empty
  | .seq hs => do return .seq (← hs.mapM align)
  | .span info h => do return .span info (← align h)
  | .tactics gs s e h => do return .tactics gs s e (← align h)
  | .point k i => return .point k i

/-- The text that a highlighting shows. -/
partial def shownText : Highlighted → String
  | .token t => t.content
  | .text s | .unparsed s => s
  | .seq hs => hs.foldl (fun s h => s ++ shownText h) ""
  | .span _ h | .tactics _ _ _ h => shownText h
  | .point .. => ""

def inSource (src : String) (hls : Highlighted) : Highlighted × Array (String × String) :=
  let toks := (lexCode src ⟨src.utf8ByteSize⟩ { pos := 0 } none).toks
  let (hls, st) := (align hls).run { src, toks }
  let tail := sub src st.pos ⟨src.utf8ByteSize⟩
  (if tail == "" then hls else .seq #[hls, .text tail], st.odd)

def brhnBlock {k} [Verso.Literal k] (shouldShow : Bool) (hls : Highlighted) (str : TSyntax k) :
    DocElabM Term := do
  if !shouldShow then return ← ``(Verso.Doc.Block.concat #[])
  let src := Verso.Literal.decode str
  let (hls, odd) := inSource src hls
  unless odd.isEmpty do throwErrorAt str "words out of step with the source: {odd}"
  let shown := shownText hls
  if shown.trimAscii != src.trimAscii then
    throwErrorAt str "this block would be shown as{indentD shown}"
  let code ← match (← readThe DocElabContext).docReconstructionPlaceholder,
      (← getThe DocElabM.State).highlightDeduplicationTable with
    | some placeholder, some table =>
      let (key, table) := hls.export.run table
      modifyThe DocElabM.State ({ · with highlightDeduplicationTable := some table })
      ``(reconstructHighlight $placeholder $(quote key))
    | _, _ => ``(hlFromExport! $(quote (hlToExport hls)))
  let range := str.raw.getRange?.map (← getFileMap).utf8RangeToLspRange
  ``(Verso.Doc.Block.other
      (Verso.Genre.Manual.InlineLean.Block.lean $code (some $(quote (← getFileName))) $(quote range))
      #[Verso.Doc.Block.code $(quote src)])

/-- AlBurhan code, checked by Lean; the options are those of `lean`. -/
@[code_block]
def brhn : CodeBlockExpanderOf LeanBlockConfig
  | config, str => elabCommands config str brhnBlock

end AlBurhanDocs
