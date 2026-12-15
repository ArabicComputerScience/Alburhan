import AlBurhan
import Std.Tactic.BVDecide
import Std.Tactic.Do
/-!
# Does AlBurhan have a word for every word of Lean?

Lean's grammar is data: every token and every word that starts a command, a term,
a tactic, an attribute… is in the environment. This file lists them all and fails
if one has no Arabic word in `AlBurhan/Words.lean`, is not one of AlBurhan's own
macros (`covered`), and is not listed below with a reason (`internal`).
It also checks the table itself. No output means everything passed.

Run: `lake env lean tests/Coverage.lean`
-/
open Lean Parser Elab Command AlBurhan.Engine

/-- Written with a macro of `AlBurhan/Syntax.lean` or `Prelude.lean`, or by a rule of the engine. -/
def covered : List String :=
  ["#check", "#eval", "#eval!",          -- افحص، قيم، قيم!
   "Type", "Prop",                       -- نوع، عبارة
   "for", "forall", "let", "exists",     -- لكل، ليكن، يوجد / خذ
   "true", "false",                      -- صحيح، خطأ
   "simp", "simp!", "by?", "fun", "λ"]

/-- Words of Lean's grammar that are not for programs: -/
def internal : List String :=
  -- used once each, to build Lean's own library
  ["aux_def", "init_quot", "init_grind_norm", "gen_injective_theorems%", "declare_bitwise_int_theorems",
   "declare_bitwise_uint_theorems", "declare_decidable_int_quantifiers", "declare_decidable_uint_quantifiers",
   "declare_eval_bin", "declare_eval_bin_bitwise", "declare_eval_bin_bool_pred", "declare_int_theorems",
   "declare_sint_simprocs", "declare_uint_simprocs", "declare_uint_theorems", "declare_simp_like_tactic",
   "declare_command", "def_eval_config_item", "norm_cast_add_elim", "private_decl%", "show_term_elab",
   "reset_grind_attrs%", "register_builtin_option", "#dump_async_env_state", "with_annotate_term", "recall",
   "recall?", "register_grind_attr",
   "declare_config_elab_legacy", "declare_command_config_elab_legacy", "StateRefT", "elabToSyntax%", "elab_stx_quot",
   "sizeOf_list_dec", "array_get_dec", "array_mem_dec", "wait_for_unblock_async",
   "deriving_LawfulEq_tactic", "deriving_LawfulEq_tactic_step", "deriving_ReflEq_tactic",
   -- literals made by an embedded language: what is inside is data, not Lean
   "date(", "datetime(", "datespec(", "offset(", "time(", "timezone(", "zoned(", "html%", "json%", "#v[",
   "unicode(", "sepBy(", "sepBy1(", "trace[", "trace_goal[", "Macro.trace[",
   "null", "str", "num", "char", "scientific", "ident", "name", "min1", "none", "self",
   "reportDbgIssue!", "reportEMatchIssue!", "reportIssue!", "println!"]

/-- `builtin_…` is for code linked into Lean, `…%` for terms that elaborators write. -/
def isInternal (w : String) : Bool :=
  internal.contains w || w.startsWith "builtin_" || w.endsWith "%" || w.startsWith "`("

/-- Words that Lean reads by their place, after another word: they are in no table of
Lean, so they are listed here (from `&"…"` and `nonReservedSymbol "…"` in Lean's sources). -/
def following : List String :=
  ["only", "rec", "motive", "structural", "priority", "name", "max", "imax", "axioms", "equations", "eqns",
   "decreasing", "since", "generalizing", "all", "both", "sorted", "substring", "config", "erased",
   "requires", "ensures", "invariant", "throws", "assert", "tactic", "kind", "extern", "recursor", "specialize",
   "default_instance", "expose", "discharger", "invariants", "invariants?", "frames", "simplifying_assumptions",
   "given", "drop", "pass", "check", "whitespace", "ordering", "lax", "normalized", "info", "warning", "error",
   "positions", "types"]

def isWord (s : String) : Bool :=
  s.any Char.isAlpha && s.all (fun (c : Char) => c.toNat < 128)

/-- The Lean words that some Arabic word gives. -/
def written : Std.HashSet String :=
  allWords.foldl (init := {}) fun s (_, w) =>
    ((w.splitOn " ").foldl (·.insert ·) s).insert w

def hasWord (w : String) : Bool :=
  let base := (w.dropEndWhile (fun c => c == '?' || c == '!')).toString
  let base := if base == "" then w else base
  [w, base].any fun w => written.contains w || covered.contains w

#eval show CommandElabM Unit from do
  let env ← getEnv
  let mut words := (getTokenTable env).values.filter isWord
  for (_, cat) in (parserExtension.getState env).categories.toList do
    words := words ++ (cat.tables.leadingTable.toList.map (·.1.toString)).filter isWord
  words := words ++ following
  let all := words.toList.mergeSort.eraseDups
  let missing := all.filter fun w => !isInternal w && !hasWord w
  unless missing.isEmpty do
    throwError "{missing.length} words of Lean have no Arabic word: {missing}"
  if all.length < 500 then throwError "only {all.length} words found: has Lean changed its tables?"

-- One Arabic word, one Lean word.
#eval show CommandElabM Unit from do
  let mut seen : Std.HashMap String String := {}
  let mut bad := #[]
  for (a, w) in allWords do
    match seen[a]? with
    | some v => if v != w then bad := bad.push s!"«{a}»: {v}, {w}"
    | none => seen := seen.insert a w
  unless bad.isEmpty do throwError "words with two meanings: {bad}"

-- Each Arabic word is long enough for the ruler, and the lexer reads it as one word.
#eval show CommandElabM Unit from do
  for (a, w) in allWords do
    if w.utf8ByteSize > 4 * a.length then throwError "«{a}» is too short for {w}"
    let r := ruler a.length (max a.length w.utf8ByteSize)
    unless r.length == a.length && r.utf8ByteSize == max a.length w.utf8ByteSize do
      throwError "wrong ruler for «{a}»"
    let t := (lexCode a a.rawEndPos { pos := 0 } none).toks
    unless t.size == 1 || a.endsWith "%" do throwError "«{a}» is not one word"

-- Every word the table gives is a word of Lean: no typing mistakes.
#eval show CommandElabM Unit from do
  let env ← getEnv
  let toks := getTokenTable env
  let mut known : Std.HashSet String := {}
  for (_, cat) in (parserExtension.getState env).categories.toList do
    for (k, _) in cat.tables.leadingTable.toList do known := known.insert k.toString
  let mut bad := #[]
  for (_, w) in entries (keywordWords ++ tacticWords) do
    for w in w.splitOn " " do
      unless (toks.find? w).isSome || known.contains w || following.contains w ||
          ["pattern", "bitwise", "min", "rhs", "lhs"].contains w do bad := bad.push w
  unless bad.isEmpty do throwError "not words of Lean: {bad}"
