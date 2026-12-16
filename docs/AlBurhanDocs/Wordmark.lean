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

/- ⊢ comes first in the text, so it is on the right of the Arabic name and on the left of the
Latin one. In the Arabic mark the browser mirrors it, and its bar points at the name in both. -/
inline_extension Inline.wordmark (latin : Bool) where
  data := ToJson.toJson latin
  traverse := fun _ _ _ => pure none
  toTeX := some fun _ _ data _ => do
    let latin := (FromJson.fromJson? (α := Bool) data).toOption.getD false
    pure (.text ("⊢" ++ languageName latin))
  toHtml := some fun _ _ data _ => do
    let latin := (FromJson.fromJson? (α := Bool) data).toOption.getD false
    let lang := if latin then "en" else "ar"
    let dir := if latin then "ltr" else "rtl"
    pure html%{<bdi class="alburhan-wordmark" lang={lang} dir={dir}>{"⊢" ++ languageName latin}</bdi>}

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

end AlBurhanDocs
