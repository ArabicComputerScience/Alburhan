import VersoManual
import AlBurhanDocs.Wordmark
import AlBurhan

/-!
Tables of words made from the library itself, so the documentation cannot fall behind:
`{keywordTable}`, `{tacticTable}`, `{leanWordTable}` and `{libraryNameTable}`.
-/

open Verso Doc Elab
open Verso.Genre Manual
open AlBurhan.Engine (entries)

namespace AlBurhanDocs

/-- The lines of a table of words, in the groups made by its `-- title` lines. -/
def groups (table : String) : Array (String × Array (String × String)) := Id.run do
  let mut out := #[]
  for line in table.splitOn "\n" do
    if line.startsWith "-- " then out := out.push ((line.drop 3).toString, #[])
    else for e in entries line do
      if out.isEmpty then out := out.push ("", #[])
      out := out.modify (out.size - 1) fun (t, es) => (t, es.push e)
  return out

def wordTables (table : String) : Block Manual :=
  .concat <| (groups table).flatMap fun (title, es) =>
    let cell (i : Inline Manual) : ListItem (Block Manual) := ⟨#[.para #[i]]⟩
    let cells := es.flatMap fun (a, w) => #[cell (.code a), cell (.code w)]
    let head := #[cell wordmark, cell (.text "Lean")]
    #[.para #[.bold #[.text title]],
      .other (Block.table 2 true none none) #[.ul (head ++ cells)]]

@[block_command]
def keywordTable : BlockCommandOf Unit
  | () => ``(wordTables AlBurhan.Engine.keywordWords)
@[block_command]
def tacticTable : BlockCommandOf Unit
  | () => ``(wordTables AlBurhan.Engine.tacticWords)
@[block_command]
def leanWordTable : BlockCommandOf Unit
  | () => ``(wordTables AlBurhan.Engine.leanWords)
@[block_command]
def libraryNameTable : BlockCommandOf Unit
  | () => ``(wordTables AlBurhan.libraryNames)

end AlBurhanDocs
