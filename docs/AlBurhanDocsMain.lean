import VersoManual
import AlBurhanDocs

open Verso.Genre Manual

/-- Builds the site. The files in static/ are read when the site is built:
right-to-left pages, AlBurhan code laid out as in Katib, how to type the symbol
under the mouse, and the Arabic font. -/
def main (args : List String) : IO UInt32 := do
  let css ← IO.FS.readFile "static/alburhan.css"
  let js ← IO.FS.readFile "static/alburhan-rtl.js"
  let hints ← IO.FS.readFile "static/symbol-hints.js"
  let font (file : String) : IO DataFile := do
    return { filename := file, contents := ← IO.FS.readBinFile s!"static/fonts/{file}" }
  let fonts := [← font "NotoNaskhArabic-Regular.ttf", ← font "NotoNaskhArabic-Bold.ttf",
    ← font "NotoKufiArabic-Bold.ttf", ← font "NotoSansMono-Bold-Wordmark.ttf"]
  manualMain (%doc AlBurhanDocs) (options := args) (config := {
    extraCss := (∅ : Std.HashSet CSS).insert ⟨css⟩
    extraJs := (∅ : Std.HashSet JS).insert ⟨js⟩ |>.insert ⟨hints⟩
    extraDataFiles := Std.HashSet.ofList fonts
    sourceLink := some "https://github.com/ArabicComputerScience/Alburhan"
    issueLink := some "https://github.com/ArabicComputerScience/Alburhan/issues"
    emitTeX := false
    -- The logo's mark (⊢ب) left of the title, as the Lean logo in
    -- Functional Programming in Lean, and as the site's icon.
    -- The full logo is shown at the top of the first page (AlBurhanDocs.lean).
    extraFiles := [("../assets/logo/favicon", "logo"),
      ("../assets/logo/svg/alburhan-logo.svg", "logo/alburhan-logo.svg"),
      ("../assets/logo/svg/alburhan-logo-dark.svg", "logo/alburhan-logo-dark.svg")]
    logo := some "logo/favicon.svg"
    extraHead := #[
      .element "link" #[("rel", "icon"), ("href", "logo/favicon.svg"), ("type", "image/svg+xml")] .empty,
      .element "link" #[("rel", "apple-touch-icon"), ("href", "logo/apple-touch-icon-180.png")] .empty]
  })
