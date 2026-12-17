import VersoManual

/-!
The name of the language as a wordmark, so that it does not read as the ordinary word البرهان (a
proof): `{alburhan}[]` shows ⊢البرهان and `{alburhan +latin}[]` shows ⊢Al-Burhan.

The text of the mark is here; its font and colour are the variables `--alburhan-wordmark-…` at
the top of `static/alburhan.css`.
-/

open Lean Verso Doc Elab ArgParse
open Verso.Genre Manual

namespace AlBurhanDocs

/-- The name alone, also used where only plain text can be shown (the browser tab, the search). -/
def languageName (latin : Bool) : String := if latin then "Al-Burhan" else "البرهان"

/- ⊢ is on the left of the name in both marks, as in the logo. The mark is laid out left to right
(`dir="ltr"`) for that: right to left, the browser would put ⊢ on the right and mirror it. The
letters of البرهان still run right to left. -/
inline_extension Inline.wordmark (latin : Bool) where
  data := ToJson.toJson latin
  traverse := fun _ _ _ => pure none
  toTeX := some fun _ _ data _ => do
    let latin := (FromJson.fromJson? (α := Bool) data).toOption.getD false
    pure (.text ("⊢" ++ languageName latin))
  toHtml := some fun _ _ data _ => do
    let latin := (FromJson.fromJson? (α := Bool) data).toOption.getD false
    let lang := if latin then "en" else "ar"
    pure html%{<bdi class="alburhan-wordmark" lang={lang} dir="ltr">{"⊢" ++ languageName latin}</bdi>}

/-- The wordmark, for code that makes pages (`Lean/Tables.lean`). -/
def wordmark (latin : Bool := false) : Doc.Inline Manual := .other (Inline.wordmark latin) #[]

structure WordmarkConfig where
  latin : Bool

instance : FromArgs WordmarkConfig DocElabM where
  fromArgs := WordmarkConfig.mk <$> .flag `latin false

/-- The name of the language: `{alburhan}[]` in Arabic, `{alburhan +latin}[]` in Latin letters. -/
@[role]
def alburhan : RoleExpanderOf WordmarkConfig
  | { latin }, content => do
    unless content.isEmpty do throwError "write the wordmark with nothing in the brackets: alburhan[]"
    ``(wordmark $(quote latin))

@[inline_to_string Lean.Doc.Parser.Inline.role]
def alburhan.inline_to_string : InlineToString
  | _, stx => do
    let v ← Lean.Doc.RoleView.of ⟨stx⟩
    guard (v.name.getId ∈ [`alburhan, ``alburhan])
    some (languageName ((stx.reprint.getD "").contains "+latin"))

/- Lean's own writing in an Arabic page, laid out left to right as Lean reads it:
`{ltrCode}[`عدد → نص`]` shows عدد on the left and نص on the right, the arrow going to the result.
`static/alburhan-rtl.js` lays the code inside out left to right (`alburhan-ltr`), each Arabic word
its own island. -/
inline_extension Inline.ltr where
  traverse := fun _ _ _ => pure none
  toTeX := some fun go _ _ content => content.mapM go
  toHtml :=
    open Verso.Output.Html in
    some fun go _ _ content => do
      pure {{<bdi class="alburhan-ltr" dir="ltr">{{← content.mapM go}}</bdi>}}

/-- `{ltrCode}[`عدد → نص`]`: Lean's own writing, left to right (see `Inline.ltr`). -/
@[role]
def ltrCode : RoleExpanderOf Unit
  | (), content => do
    ``(Verso.Doc.Inline.other AlBurhanDocs.Inline.ltr #[$[$(← content.mapM elabInline)],*])

end AlBurhanDocs
