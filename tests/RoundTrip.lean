import AlBurhan
import Std.Tactic.BVDecide
import Std.Tactic.Do
import Std.WP
/-!
# Lean's own library, read with Arabic words

For each command of a file of Lean's library: parse it as Lean does, put the Arabic word of
`AlBurhan/Words.lean` in place of every keyword, read that text with AlBurhan, and compare the
two syntax trees. They must be the same.

Nothing is elaborated, so a command that uses a notation declared earlier in its own file
may not parse: Lean itself cannot read it here, and it is skipped (and counted).

Run: `lake env lean tests/RoundTrip.lean`
One command in ten is checked; `ROUND_TRIP_STEP=1` checks them all (`ROUND_TRIP="Init/Core.lean Init/Meta.lean"` in the environment chooses other files)
-/
open Lean Parser AlBurhan.Engine

/-- The keywords of a tree, with their positions. -/
partial def atoms (stx : Syntax) (out : Array (Pos × Pos × String)) : Array (Pos × Pos × String) :=
  match stx with
  | .node _ k args =>
    -- What is inside a literal is data.
    if [strLitKind, charLitKind, numLitKind, nameLitKind, interpolatedStrLitKind, `Lean.Parser.Command.docComment,
        `Lean.Parser.Command.moduleDoc].contains k then out else
    args.foldl (fun out a => atoms a out) out
  | .atom i v => match i.getPos?, i.getTailPos? with
    | some p, some e => out.push (p, e, v.trimAscii.toString)
    | _, _ => out
  | _ => out

/-- The same command with Arabic keywords. Columns matter in Lean, so a command in which
a replaced word moves the code that others are aligned with is written with each Arabic
word padded or shortened by the spaces after it when possible. -/
def arabicize (src : String) (start stop : Pos) (stx : Syntax) : String × Nat := Id.run do
  let mut out := ""
  let mut at_ := start
  let mut n := 0
  let mut debt := 0   -- how many columns the text is ahead of the original on this line
  for (p, e, w) in (atoms stx #[]).qsort (fun a b => a.1 < b.1) do
    if p < at_ then continue
    let between := sub src at_ p
    if between.contains '\n' then debt := 0
    out := out ++ between
    match reverseTable[w]? with
    | some a =>
      if a.length ≤ w.length then
        -- `def x` ↦ `عرف x`; a shorter word is followed by spaces
        let next := at' src e
        if next == ' ' || next == '\n' || a.length == w.length then
          out := out ++ a.pushn ' ' (w.length - a.length); n := n + 1
        else out := out ++ sub src p e
      else out := out ++ sub src p e
    | none => out := out ++ sub src p e
    at_ := e
  return (out ++ sub src at_ stop, n + debt)

/-- The tree without positions. -/
partial def same : Syntax → Syntax → Bool
  | .missing, .missing => true
  | .node _ k as, .node _ l bs => k == l && as.size == bs.size && (as.zip bs).all fun (a, b) => same a b
  | .atom _ v, .atom _ w => let v := v.trimAscii.toString; let w := w.trimAscii.toString; v == w || (v == "←" && w == "<-")
  | .ident _ _ v _, .ident _ _ w _ => v == w
  | _, _ => false

partial def firstDifference : Syntax → Syntax → String
  | .node _ k as, .node _ l bs =>
    if k != l || as.size != bs.size then s!"{k} / {l}" else
    ((as.zip bs).findSome? fun (a, b) => if same a b then none else some (firstDifference a b)).getD "?"
  | a, b => s!"{a} / {b}"

structure Count where
  read : Nat := 0
  skipped : Nat := 0
  words : Nat := 0
  wrong : Nat := 0

def checkFile (env : Environment) (step : Nat) (path : System.FilePath) (total : Count) : IO Count := do
  let src := (← IO.FS.readFile path).crlfToLf
  let ictx := mkInputContext src path.toString
  let (_, state, _) ← parseHeader ictx
  let mut state := state
  let mut count := total
  let pmctx : ParserModuleContext := { env, options := {} }
  let mut index := 0
  repeat
    index := index + 1
    let start := state.pos
    let (stx, next, messages) := parseCommand ictx pmctx { state with recovering := false } {}
    if isTerminalCommand stx then break
    state := next
    if messages.hasErrors || start == next.pos then count := { count with skipped := count.skipped + 1 }; continue
    if index % step != 0 then continue
    let (text, n) := arabicize src start next.pos stx
    if n == 0 then continue
    let ictx' := mkInputContext text path.toString
    let (stx', next', messages') := parseCommand ictx' pmctx { pos := ⟨0⟩ } {}
    count := { count with read := count.read + 1, words := count.words + n }
    if messages'.hasErrors || !same stx stx' || (sub text next'.pos text.rawEndPos).trimAscii.toString != "" then
      count := { count with wrong := count.wrong + 1 }
      if count.wrong ≤ 10 then
        IO.println s!"-- {path}: {(ictx.fileMap.toPosition start).line}"
        for m in messages'.toList do IO.println (← m.toString)
        IO.println s!"{firstDifference stx stx'}\n{text.trimAscii}\n"
  return count

def defaults : List String :=
    ["Init/Core.lean", "Init/Prelude.lean", "Init/Data/List/Lemmas.lean", "Init/Data/Nat/Lemmas.lean",
     "Init/Data/Array/Basic.lean", "Init/Control/State.lean", "Init/System/IO.lean", "Init/Conv.lean",
     "Lean/Elab/Do/Basic.lean", "Lean/Meta/Basic.lean", "Lean/Parser/Command.lean", "Std/Data/HashMap/Lemmas.lean"]

#eval show Elab.Command.CommandElabM Unit from do
  let env ← getEnv
  let lib := (← findSysroot) / "src" / "lean"
  let files := ((← IO.getEnv "ROUND_TRIP").map (·.splitOn " ")).getD defaults
  let step := ((← IO.getEnv "ROUND_TRIP_STEP").bind (·.toNat?)).getD 10
  let mut total : Count := {}
  for f in files do total ← checkFile env step (lib / f) total
  IO.println s!"{files.length} files of Lean's library: {total.read} commands read with {total.words} Arabic words, \
    {total.wrong} wrong; {total.skipped} skipped (Lean alone cannot read them here)"
  if total.wrong > 0 || total.read == 0 then throwError "AlBurhan and Lean read {total.wrong} commands differently"
