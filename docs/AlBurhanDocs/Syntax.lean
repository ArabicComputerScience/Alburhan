import VersoManual
import AlBurhanDocs.Wordmark

open Verso.Genre Manual
open AlBurhanDocs

#doc (Manual) "{alburhan +latin}[] syntax reference" =>
%%%
tag := "syntax"
file := "syntax"
shortTitle := "Syntax reference"
%%%

{alburhan +latin}[] is an Arabic front end for Lean 4. Everything that Lean's grammar can say can be written in it. This reference describes how it is built and lists the short forms {alburhan +latin}[] adds on top of Lean, so that Katib (كاتب) can highlight, complete and run it correctly. The Arabic word of every Lean keyword, tactic, attribute and option is in {ref "lean-words"}[the word tables], and {ref "lean"}[one chapter per chapter of the Lean reference] shows them in use.

# How {alburhan +latin}[] is built
%%%
tag := "built"
file := "built"
%%%

* *Standard Lean, not a modified Lean.* {alburhan +latin}[] is an ordinary Lake library. The Lean compiler is unchanged. Lean's own notation is read by the engine described below. The short forms in this reference are each a `macro`, `syntax` plus `macro_rules`, `notation`, an `elab`, or a custom `@[term_parser]`, and each one expands to normal Lean 4 code.
* *Lean version:* `leanprover/lean4:v4.36.0` (see [lean-toolchain](https://github.com/ArabicComputerScience/Alburhan/blob/main/lean-toolchain)). Verified on 2026-12-15: `lake build` succeeds, and every file in `examples/` and `examples/Lean/` compiles with no errors, as do `tests/Arrows.brhn`, `tests/Coverage.lean`, `tests/Examples.lean` and `tests/RoundTrip.lean`.
* *No Mathlib.* The package has no dependencies (`lake-manifest.json` has `"packages": []`). It imports only `Lean` (in `AlBurhan/Parser.lean`). Proofs use core tactics only (`rfl`, `simp_all`, `omega`, `decide`, ...).
* *Source files* are `.brhn`. They are Lean files: they start with `import AlBurhan` and are checked by the Lean server. `.vscode/settings.json` maps `*.brhn` to the `lean4` language. To check one from the command line, run `lake env lean examples/Examples.brhn`. In Katib a `.brhn` file may leave out `import AlBurhan`: Katib adds it for Lean and hides it (VS Code and `lake env lean` still need the line).

## The engine: all of Lean in Arabic words

There is no Arabic copy of Lean's grammar. [AlBurhan/Engine.lean](https://github.com/ArabicComputerScience/Alburhan/blob/main/AlBurhan/Engine.lean) is one command parser, `leanCommand`, which works in three steps:

1. It splits the command into words and replaces each Arabic word of the tables in [AlBurhan/Words.lean](https://github.com/ArabicComputerScience/Alburhan/blob/main/AlBurhan/Words.lean) by its Lean word, and each Arabic name by a placeholder. Columns are kept, because Lean's layout rules depend on them.
2. Lean's own command parser reads the result, with every notation and macro that is in scope at that point, including the ones the file itself declares.
3. Names, literals and positions are mapped back to the Arabic text. The syntax tree is an ordinary Lean tree, so elaboration, errors, hovers and goals are Lean's own.

When the engine and a short form below both read a command, the longer reading wins, and the engine wins a tie. The one exception is the short form of `نوع` and `بنية`, which also derives `Repr` and `BEq`.

A few words depend on their place: `ليكن` (`let` or `intro`), `لكل` (`for` or `∀`), `نوع` (`inductive` or `Type`), `بسط` (`simp_all`, or `simp` before `[`, `فقط` or `عند`), and `<=` (`=>` after `دالة`, `λ` or `|`).

Three tests hold this to Lean:

* [tests/Coverage.lean](https://github.com/ArabicComputerScience/Alburhan/blob/main/tests/Coverage.lean) fails if any word of Lean's grammar has no Arabic word and is not on its list of exceptions: words used only to build Lean's own library, and openings of embedded literals such as `json%` or `date(`.
* [tests/RoundTrip.lean](https://github.com/ArabicComputerScience/Alburhan/blob/main/tests/RoundTrip.lean) rewrites commands of the Lean library with Arabic keywords and fails if {alburhan +latin}[] does not read the same syntax tree as Lean. `ROUND_TRIP` names the files to read and `ROUND_TRIP_STEP=1` checks every command, not a sample.
* [tests/Examples.lean](https://github.com/ArabicComputerScience/Alburhan/blob/main/tests/Examples.lean) fails if a word of the tables is used in no example, unless it is listed there with the reason.

What stays in English: `import` lines (Lean reads them before {alburhan +latin}[] is loaded), library names without an Arabic name, constructor names of Lean's own types in `استقراء … مع`, and the text of Lean's messages.

## Arabic identifiers (the one non-obvious part)

Lean's own tokenizer does not accept Arabic letters in names, so plain Lean would need `«العدد»`. [AlBurhan/Parser.lean](https://github.com/ArabicComputerScience/Alburhan/blob/main/AlBurhan/Parser.lean) works around this without changing Lean:

1. Every Arabic letter (U+0621–U+064A, U+0671–U+06D3) and every Arabic digit (U+0660–U+0669, U+06F0–U+06F9) is registered as a token, so the tokenizer does not fail on them.
2. `arIdentFn` then reads the whole word and produces a normal Lean `ident` node.
   * First character: an Arabic letter.
   * Later characters: Arabic letters, diacritics (U+064B–U+065F, U+0670), tatweel (U+0640), Arabic or Latin digits, `_` and `'`.
   * Dotted parts are allowed: `لون.أخضر`, `أ.س`, `س.length`.
3. A word that is also a keyword is rejected as a name. For example, `عرف` cannot be a variable. The single letter `و` is also reserved.
4. `arSym` matches a keyword only when it is not the start of a longer word. So `أو` is the "or" operator, but `أوراق` is a name.
5. `.أحمر` is parsed as Lean's `dotIdent` (like `.red`). Latin names still work everywhere (see `examples/Examples2.brhn`).

The parser for Eastern Arabic digits (`arNumFn`, which turns `١٢٣` into `123`) is defined in this file. However, it is not registered as a term parser, so *source code should use Latin digits* `0-9`. Arabic digits are produced only on output, by `بالأرقام_العربية`.

## Editor notes for Katib

* *Input abbreviations* (from `.vscode/settings.json`):
  * `\from` gives `⟵`
  * `\mf` gives `↤`
  * Lean's `\l` gives `←` and `\r` gives `→`
  * Lean's standard `\la` gives `λ`
* *Arabic punctuation is part of the syntax:*
  * `،` (U+060C) separates arguments and comes after `لكل` / `يوجد` binders. The ASCII `,` is also accepted.
  * `؛` (U+061B) separates `ليكن` from its body. `;` is also accepted.
* *Hamza variants:* several keywords accept both spellings: `إذا`/`اذا`, `فإن`/`فان`, `وإلا`/`والا`, `أو`/`او`, `أرجع`/`ارجع`. Every spelling works the same: these macros read their parts by position (`stx[i]`), because a quotation pattern only matches the spelling written in it, and before this fix the second spelling of `إذا`, `ليكن ... ;`, `لكل ... ,` and `أرجع` failed with "elaboration function ... has not been implemented".
* *Arrows read right to left:* a function or a case is written `دالة س <= س + 1` and `| 0 <= 1`. `<=` points from the arguments to the result. `=>` and `↤` still work. A pattern stops before `<=` (it is read at precedence 51), so a result may itself compare with `<=`. In Katib this arrow is shown as typed; without its own left-to-right isolate the browser would mirror it into `=>`.
* *Arithmetic reads left to right:* in a line that reads right to left, `10 - 4`, `س / ص` and `(ن + 1) * مضروب ن` (the signs `+ - * / % ^`) read as in mathematics. A call inside, such as `مضروب ن`, reads right to left, and so do comparisons, arrows and everything else. `<`, `>`, `≤`, `≥` and the comparison `<=` are mirrored, as in Arabic mathematics.
* *`=:` is `:=`:* the sign of a definition may be written either way, `عرف ثلاثة =: 3` (the form used in these pages) or `عرف ثلاثة := 3`, in `عرف`, `ليكن` (in a term and in a `do` block) and `متغير`.
* *The arrow `←` reads right to left:* `أ ← ب` is `أ → ب`: the antecedent is on the right and the arrow goes to the result, on the left. It associates to the right like `→`, so `أ ← ب ← ج` is `أ → ب → ج`, and a function from `عدد` to `نص` has type `عدد ← نص`. The characters are Lean's (`\l` gives `←`, `\r` gives `→`, as in VS Code); only the meaning of `←` between two terms is AlBurhan's. Inside `do`, `x ← e` still assigns to a `let mut` variable, and `(← e)` and `rw [← h]` are unchanged. The long arrow `⟵` (`\from`) follows the same rule: `أ ⟵ ب` is `أ → ب`. (Until December 2026 `ب ← أ` meant `أ → ب`.)
* *The same word in several contexts:* `ليكن`, `لكل`, `إذا` and `افعل` mean different things in a term, in a `do` block, and in a tactic block (see the tables below).
* *Output arabizing:* `افحص` rewrites Lean's output: `«»` are removed, `Prop` becomes `عبارة`, and the arrow `→` becomes `←` in the same order (`عدد ← نص`), since `أ ← ب` is `أ → ب`.
* *Existing RTL viewer:* [tools/vscode-alburhan-rtl/extension.js](https://github.com/ArabicComputerScience/Alburhan/blob/main/tools/vscode-alburhan-rtl/extension.js) is a VS Code extension ("البرهان") that shows a `.brhn` file right-to-left in a side panel, with results and errors beside each line. Its `KEYWORDS`, `TYPES` and `CONSTS` sets can be reused for highlighting.

# Short forms
%%%
tag := "keywords"
file := "keywords"
%%%

These are the forms {alburhan +latin}[] adds to Lean's own. All of them are in [AlBurhan/Syntax.lean](https://github.com/ArabicComputerScience/Alburhan/blob/main/AlBurhan/Syntax.lean), except the `⟵` and `←` arrows, which are in [AlBurhan/Prelude.lean](https://github.com/ArabicComputerScience/Alburhan/blob/main/AlBurhan/Prelude.lean).

## Commands (top level)

:::table +header
*
  * {alburhan +latin}[]
  * Lean
  * Example
*
  * `عرف` _name binders_ `: T =: v`
  * `def`
  * `عرف مربع (س : عدد) : عدد =: س * س`
*
  * `عرف` _name_ `: T | p <= r | ...`
  * `def ... := fun | p => r ...` (definition by cases; patterns separated by `،` or `,`)
  * `عرف مضروب : عدد ← عدد | 0 <= 1 | ن + 1 <= (ن + 1) * مضروب ن`
*
  * `قيم` _t_
  * `#eval t`
  * `قيم مربع 5`
*
  * `افحص` _t_
  * `#check t`, with arabized output (custom `elab`)
  * `افحص مربع` gives `مربع (س : عدد) : عدد`
*
  * `نفذ` _do-block_
  * `#eval (do ... : IO Unit)`
  * `نفذ` followed by indented lines
*
  * `نوع` _N_ `| c1 | c2 binders ...`
  * `inductive N where | c1 | c2 ... deriving Repr, BEq`
  * `نوع لون | أحمر | أخضر | أزرق`
*
  * `بنية` _N_ `حيث (f ... : T) ...`
  * `structure N where (f : T) ... deriving Repr, BEq`
  * `بنية نقطة حيث (س ص : عدد)`
*
  * `مبرهنة` _name binders_ `: P البرهان` _tactics_
  * `theorem name binders : P := by tactics`
  * `مبرهنة جمع_بسيط : 2 + 2 = 4 البرهان بالانعكاس`
:::

Binders (`arBinder`) can be written as `س`, `(س ص : T)`, `{ن : T}` or `{ن}`.

## Terms and expressions

:::table +header
*
  * {alburhan +latin}[]
  * Lean
*
  * `صحيح`
  * `true`
*
  * `خطأ`
  * `false`
*
  * `لاشيء`
  * `none`
*
  * `بعض` _t_
  * `some t`
*
  * _a_ `و` _b_
  * `a && b` (precedence 35)
*
  * _a_ `أو` / `او` _b_
  * `a || b` (precedence 30)
*
  * `ليس` _b_
  * `!b`
*
  * `إذا` / `اذا` _c_ `فإن` / `فان` _a_ `وإلا` / `والا` _b_
  * `if c then a else b`
*
  * `دالة` _binders_ `<=` (or `=>` / `↤`) _body_
  * `fun binders => body`
*
  * `λ` _binders_ `<=` (or `=>` / `↤`) _body_
  * `fun` (λ that accepts Arabic names)
*
  * `دالة | p <= r | ...`
  * `fun | p => r | ...`
*
  * _f_`(a، b)` (no space before `(`)
  * `f a b` (math-style call)
*
  * `ليكن` _x_ `(: T)? =:` _v_ `؛` _b_
  * `let x := v; b`
*
  * `حسب` _t_ `مع | p <= r ...`
  * `match t with | p => r ...`
*
  * `اطبع` _t_
  * `IO.println (toString t)`
*
  * `لكل` _x ..._ `(: T)? ،` _P_
  * `∀ x ..., P`
*
  * `يوجد` _x ..._ `(: T)? ،` _P_
  * `∃ x ..., P`
*
  * `افعل` _do-seq_
  * `do ...`
*
  * _A_ `⟵` _B_
  * `A → B`, the same as `←` (`\from`). Right-associative, precedence 25: `عدد ⟵ منطقي ⟵ نص` is `عدد → منطقي → نص`. (`Prelude.lean`)
*
  * _A_ `←` _B_
  * `A → B` (`\l`): read right to left, the arrow goes to the result. Right-associative, precedence 25. `x ← e` inside `do` is still an assignment. (`Prelude.lean`)
:::

## Inside a do block (`افعل` / `نفذ`)

:::table +header
*
  * {alburhan +latin}[]
  * Lean
*
  * `ليكن` _x_ `(: T)? =:` _v_
  * `let x := v`
*
  * `ليكن` _x_ `→` _action_
  * `let x ← action`
*
  * `متغير` _x_ `(: T)? =:` _v_
  * `let mut x := v`
*
  * _x_ `+=` _v_
  * `x := x + v`
*
  * `أرجع` / `ارجع` _t_
  * `return t`
*
  * `لكل` _x_ `في` _l_ `افعل` _seq_
  * `for x in l do seq`
*
  * `بينما` _c_ `افعل` _seq_
  * `while c do seq`
*
  * `كرر` _n_ `مرات افعل` _seq_
  * `for _ in [0:n] do seq`
*
  * `إذا` _c_ `فإن` _seq_ (`وإلا` _seq_)?
  * `if c then seq (else seq)?`
:::

## Tactics (after `البرهان`)

:::table +header
*
  * {alburhan +latin}[]
  * Lean
*
  * `بالانعكاس`
  * `rfl`
*
  * `ليكن` _x ..._
  * `intro x ...`
*
  * `طبق` _t_
  * `apply t`
*
  * `بالضبط` _t_
  * `exact t`
*
  * `عوض [` _r, ..._ `]`
  * `rw [r, ...]`
*
  * `بالاستقراء` _x_
  * `induction x <;> simp_all`
*
  * `بسط`
  * `simp_all`
*
  * `بالحساب`
  * `omega`
*
  * `قرر`
  * `decide`
*
  * `خذ` _t_
  * `exists t`
:::

The tactic syntaxes begin with `colGe`. Without it, Lean would turn the first word into a "non-reserved symbol", which only works for Latin words.

# Library names (`AlBurhan/Prelude.lean`)
%%%
tag := "library"
file := "library"
%%%

These are names, not keywords. A highlighter may color the types differently.

*Types.* These are defined with `notation`, so they are the Lean types themselves, and Lean shows goals with these names.

:::table +header
*
  * {alburhan +latin}[]
  * Lean
*
  * `عدد`
  * `Nat`
*
  * `عدد_صحيح`
  * `Int`
*
  * `عشري`
  * `Float`
*
  * `نص`
  * `String`
*
  * `حرف`
  * `Char`
*
  * `منطقي`
  * `Bool`
*
  * `قائمة`
  * `List`
*
  * `اختياري`
  * `Option`
*
  * `وحدة`
  * `Unit`
*
  * `إجراء`
  * `IO`
*
  * `عبارة`
  * `Prop`
:::

*Functions.* These are defined with `def`, using `«»` internally.

:::table +header
*
  * {alburhan +latin}[]
  * Lean / meaning
*
  * `طول`
  * `List.length`
*
  * `مجموع`
  * sum of a `List Nat`
*
  * `جداء`
  * product of a `List Nat`
*
  * `اعكس`
  * `List.reverse`
*
  * `حول`
  * `List.map` (function first)
*
  * `رشح`
  * `List.filter` (predicate first)
*
  * `اطو`
  * `List.foldl`
*
  * `من_إلى a b`
  * `[a, a+1, ..., b]`
*
  * `أكبر`
  * maximum of a `List Nat` (0 if empty)
*
  * `رتب`
  * `List.mergeSort`
*
  * `زوجي`
  * `n % 2 == 0`
*
  * `فردي`
  * `n % 2 == 1`
*
  * `نص_من`
  * `toString`
*
  * `بالأرقام_العربية`
  * `Nat` to a string in Eastern Arabic digits (`١٢٣`)
*
  * `اقرأ_سطرا`
  * reads one line from stdin (`IO String`)
:::

# Files
%%%
tag := "files"
file := "files"
%%%

:::table +header
*
  * File
  * Role
*
  * [lean-toolchain](https://github.com/ArabicComputerScience/Alburhan/blob/main/lean-toolchain)
  * Pins Lean `v4.36.0`
*
  * [lakefile.lean](https://github.com/ArabicComputerScience/Alburhan/blob/main/lakefile.lean)
  * Package `alburhan` with one library, `AlBurhan` (default target)
*
  * [lake-manifest.json](https://github.com/ArabicComputerScience/Alburhan/blob/main/lake-manifest.json)
  * No dependencies
*
  * [AlBurhan.lean](https://github.com/ArabicComputerScience/Alburhan/blob/main/AlBurhan.lean)
  * Library root: imports the files below
*
  * [AlBurhan/Words.lean](https://github.com/ArabicComputerScience/Alburhan/blob/main/AlBurhan/Words.lean)
  * The word tables: the Arabic word of every Lean word
*
  * [AlBurhan/Engine.lean](https://github.com/ArabicComputerScience/Alburhan/blob/main/AlBurhan/Engine.lean)
  * Reads all of Lean's notation in Arabic words
*
  * [AlBurhan/Names.lean](https://github.com/ArabicComputerScience/Alburhan/blob/main/AlBurhan/Names.lean)
  * Arabic names of library definitions
*
  * [AlBurhan/Parser.lean](https://github.com/ArabicComputerScience/Alburhan/blob/main/AlBurhan/Parser.lean)
  * Arabic identifier and digit parsers, `arSym`, `.name` dot-identifiers, formatters
*
  * [AlBurhan/Syntax.lean](https://github.com/ArabicComputerScience/Alburhan/blob/main/AlBurhan/Syntax.lean)
  * The short forms: commands, terms, do-elements, tactics
*
  * [AlBurhan/Prelude.lean](https://github.com/ArabicComputerScience/Alburhan/blob/main/AlBurhan/Prelude.lean)
  * Arabic type names, library functions, the `⟵` and `←` arrows
*
  * [examples/Examples.brhn](https://github.com/ArabicComputerScience/Alburhan/blob/main/examples/Examples.brhn)
  * Full tour with Arabic names (compiles)
*
  * [examples/Examples2.brhn](https://github.com/ArabicComputerScience/Alburhan/blob/main/examples/Examples2.brhn)
  * The same tour with Latin names (compiles)
*
  * [examples/Lean/](https://github.com/ArabicComputerScience/Alburhan/tree/main/examples/Lean)
  * One file per chapter of the Lean reference, for every capability of Lean
*
  * [tests/Coverage.lean](https://github.com/ArabicComputerScience/Alburhan/blob/main/tests/Coverage.lean), [tests/RoundTrip.lean](https://github.com/ArabicComputerScience/Alburhan/blob/main/tests/RoundTrip.lean)
  * The two tests that compare {alburhan +latin}[] with Lean
*
  * [tests/Examples.lean](https://github.com/ArabicComputerScience/Alburhan/blob/main/tests/Examples.lean)
  * Checks that every word of the tables has an example
*
  * [tests/Arrows.brhn](https://github.com/ArabicComputerScience/Alburhan/blob/main/tests/Arrows.brhn)
  * Checks of the arrows (`<=`, `←`, `⟵`); no output from `lake env lean` means they pass
*
  * [docs/AlBurhanDocs/Syntax.lean](https://github.com/ArabicComputerScience/Alburhan/blob/main/docs/AlBurhanDocs/Syntax.lean)
  * This reference
*
  * [.vscode/settings.json](https://github.com/ArabicComputerScience/Alburhan/blob/main/.vscode/settings.json)
  * `*.brhn` → `lean4`, plus the `\from` / `\mf` abbreviations
*
  * [tools/vscode-alburhan-rtl/](https://github.com/ArabicComputerScience/Alburhan/tree/main/tools/vscode-alburhan-rtl/)
  * "البرهان" VS Code extension: RTL preview panel
*
  * [assets/logo/](https://github.com/ArabicComputerScience/Alburhan/tree/main/assets/logo/)
  * The logo: SVG, PDF, PNG and favicons
:::

# Smallest complete example
%%%
tag := "smallest"
file := "smallest"
%%%

```
import AlBurhan

عرف مربع (س : عدد) : عدد := س * س
قيم مربع(7)                                   -- 49

مبرهنة صفر_زائد : لكل ن : عدد ، 0 + ن = ن البرهان
  ليكن ن
  بالاستقراء ن
```
