import AlBurhan
/-!
# Every word has an example

Every Lean word that has an Arabic word in `AlBurhan/Words.lean` must be used, with one of its
Arabic words, in some file of `examples/Lean/`. A word that cannot be shown there is listed in
`without`, with the reason. No output means everything passed.

Run from the folder of the project: `lake env lean tests/Examples.lean`
-/
open Lean Elab Command AlBurhan.Engine

def without : List (String × String) :=
  [("import", "read before AlBurhan is loaded: it stays in English"),
   ("idbg", "opens a connection to the editor and waits for a running program"),
   ("bv_check", "needs a certificate file that `bv_decide?` writes"),
   ("simp_arith", "removed from Lean: it only reports that `simp +arith` replaced it"),
   ("simp_all_arith", "removed from Lean, as `simp_arith`"),
   ("grind_propagator", "Lean declares it but has not implemented it outside its own build")]

/-- The words of the code of a file: comments and strings do not count. -/
def wordsOf (src : String) : List String :=
  let toks := (lexCode src ⟨src.utf8ByteSize⟩ { pos := 0 } none).toks
  -- `أ.ب` is one word of the file: `عدد.صفر` uses `عدد`
  (toks.toList.filter (·.kind == .word)).flatMap fun t => t.text :: (t.text.splitOn ".")

partial def brhnFiles (dir : System.FilePath) : IO (List System.FilePath) := do
  let mut out := []
  for e in ← dir.readDir do
    if ← e.path.isDir then out := out ++ (← brhnFiles e.path)
    else if e.path.extension == some "brhn" then out := e.path :: out
  return out

#eval show CommandElabM Unit from do
  let files ← brhnFiles "examples/Lean"
  if files.length < 20 then throwError "only {files.length} files in examples/Lean"
  let mut used : Std.HashSet String := {}
  for f in files do
    for w in wordsOf (← IO.FS.readFile f) do
      -- `بسط؟` uses `بسط`
      used := (used.insert w).insert (w.dropEndWhile (fun c => c == '؟' || c == '!' || c == '?')).toString
  let mut shown : Std.HashSet String := {}
  for (a, w) in allWords do
    if used.contains a then shown := shown.insert w
  let missing := allWords.filter fun (_, w) => !shown.contains w && !without.any (·.1 == w)
  unless missing.isEmpty do
    throwError "{missing.length} words have no example: {missing}"
  for (w, _) in without do
    if shown.contains w then throwError "`{w}` has an example now: remove it from `without`"
