# AlBurhan (البرهان): syntax reference for the Katib editor

AlBurhan is an Arabic front end for Lean 4. This file describes how it is built and lists every Arabic word it adds, so that Katib (كاتب) can highlight, complete and run it correctly.

## 1. How AlBurhan is built

- **Standard Lean, not a modified Lean.** AlBurhan is an ordinary Lake library. The Lean compiler is unchanged. Every Arabic word is a `macro`, `syntax` plus `macro_rules`, `notation`, an `elab`, or a custom `@[term_parser]`, and each one expands to normal Lean 4 code.
- **Lean version:** `leanprover/lean4:v4.36.0` (see [lean-toolchain](../lean-toolchain)). Verified on 2026-12-12: `lake build` succeeds, and `examples/Examples.brhn`, `examples/Examples2.brhn` and `tests/Arrows.brhn` compile with no errors.
- **No Mathlib.** The package has no dependencies (`lake-manifest.json` has `"packages": []`). It imports only `Lean` (in `AlBurhan/Parser.lean`). Proofs use core tactics only (`rfl`, `simp_all`, `omega`, `decide`, ...).
- **Source files** are `.brhn`. They are Lean files: they start with `import AlBurhan` and are checked by the Lean server. `.vscode/settings.json` maps `*.brhn` to the `lean4` language. To check one from the command line, run `lake env lean examples/Examples.brhn`. In Katib a `.brhn` file may leave out `import AlBurhan`: Katib adds it for Lean and hides it (VS Code and `lake env lean` still need the line).

### Arabic identifiers (the one non-obvious part)

Lean's own tokenizer does not accept Arabic letters in names, so plain Lean would need `«العدد»`. [AlBurhan/Parser.lean](../AlBurhan/Parser.lean) works around this without changing Lean:

1. Every Arabic letter (U+0621–U+064A, U+0671–U+06D3) and every Arabic digit (U+0660–U+0669, U+06F0–U+06F9) is registered as a token, so the tokenizer does not fail on them.
2. `arIdentFn` then reads the whole word and produces a normal Lean `ident` node.
   - First character: an Arabic letter.
   - Later characters: Arabic letters, diacritics (U+064B–U+065F, U+0670), tatweel (U+0640), Arabic or Latin digits, `_` and `'`.
   - Dotted parts are allowed: `لون.أخضر`, `أ.س`, `س.length`.
3. A word that is also a keyword is rejected as a name. For example, `عرف` cannot be a variable. The single letter `و` is also reserved.
4. `arSym` matches a keyword only when it is not the start of a longer word. So `أو` is the "or" operator, but `أوراق` is a name.
5. `.أحمر` is parsed as Lean's `dotIdent` (like `.red`). Latin names still work everywhere (see `examples/Examples2.brhn`).

The parser for Eastern Arabic digits (`arNumFn`, which turns `١٢٣` into `123`) is defined in this file. However, it is not registered as a term parser, so **source code should use Latin digits** `0-9`. Arabic digits are produced only on output, by `بالأرقام_العربية`.

### Editor notes for Katib

- **Input abbreviations** (from `.vscode/settings.json`):
  - `\from` gives `⟵`
  - `\mf` gives `↤`
  - Lean's `\l` gives `←` and `\r` gives `→`
  - Lean's standard `\la` gives `λ`
- **Arabic punctuation is part of the syntax:**
  - `،` (U+060C) separates arguments and comes after `لكل` / `يوجد` binders. The ASCII `,` is also accepted.
  - `؛` (U+061B) separates `ليكن` from its body. `;` is also accepted.
- **Hamza variants:** several keywords accept both spellings: `احسب`/`أحسب`, `إذا`/`اذا`, `فإن`/`فان`, `وإلا`/`والا`, `أو`/`او`, `أرجع`/`ارجع`. Every spelling works the same: these macros read their parts by position (`stx[i]`), because a quotation pattern only matches the spelling written in it, and before this fix the second spelling of `إذا`, `ليكن ... ;`, `لكل ... ,`, `أرجع` and `احسب` failed with "elaboration function ... has not been implemented".
- **Arrows read right to left:** a function or a case is written `دالة س <= س + 1` and `| 0 <= 1`. `<=` points from the arguments to the result. `=>` and `↤` still work. A pattern stops before `<=` (it is read at precedence 51), so a result may itself compare with `<=`. In Katib `<=` is shown as typed; without its own left-to-right isolate the browser would mirror it into `=>`.
- **`=:` is `:=`:** the sign of a definition may be written either way, `عرف ثلاثة =: 3` or `عرف ثلاثة := 3`, in `عرف`, `ليكن` (in a term and in a `do` block) and `متغير`.
- **Reverse implication:** `ب ← أ` is `أ → ب` (left-associative, so `ج ← ب ← أ` is `أ → ب → ج`). Inside `do`, `x ← e` still assigns to a `let mut` variable, and `(← e)` and `rw [← h]` are unchanged. The long arrow `⟵` (`\from`) follows the same rule: `ب ⟵ أ` is `أ → ب`, so a function from `عدد` to `نص` has type `نص ⟵ عدد`. (Before this change `أ ⟵ ب` meant `أ → ب`.)
- **The same word in several contexts:** `ليكن`, `لكل`, `إذا` and `افعل` mean different things in a term, in a `do` block, and in a tactic block (see the tables below).
- **Output arabizing:** `افحص` rewrites Lean's output: `«»` are removed and `Prop` becomes `عبارة`. The arrow stays Lean's `→` (`عدد → نص`), because writing it as `⟵` would mean swapping its two sides.
- **Existing RTL viewer:** [tools/vscode-alburhan-rtl/extension.js](../tools/vscode-alburhan-rtl/extension.js) is a VS Code extension ("البرهان") that shows a `.brhn` file right-to-left in a side panel, with results and errors beside each line. Its `KEYWORDS`, `TYPES` and `CONSTS` sets can be reused for highlighting.

## 2. Keywords

All of these are in [AlBurhan/Syntax.lean](../AlBurhan/Syntax.lean), except the `⟵` and `←` arrows, which are in [AlBurhan/Prelude.lean](../AlBurhan/Prelude.lean).

### Commands (top level)

| AlBurhan | Lean | Example |
|---|---|---|
| `عرف` *name binders* `: T := v` | `def` | `عرف مربع (س : عدد) : عدد := س * س` |
| `عرف` *name* `: T \| p <= r \| ...` | `def ... := fun \| p => r ...` (definition by cases; patterns separated by `،` or `,`) | `عرف مضروب : عدد ⟵ عدد \| 0 <= 1 \| ن + 1 <= (ن + 1) * مضروب ن` |
| `احسب` (or `أحسب`) *t* | `#eval t` | `احسب مربع 5` |
| `افحص` *t* | `#check t`, with arabized output (custom `elab`) | `افحص مربع` gives `مربع (س : عدد) : عدد` |
| `نفذ` *do-block* | `#eval (do ... : IO Unit)` | `نفذ` followed by indented lines |
| `نوع` *N* `\| c1 \| c2 binders ...` | `inductive N where \| c1 \| c2 ... deriving Repr, BEq` | `نوع لون \| أحمر \| أخضر \| أزرق` |
| `بنية` *N* `حيث (f ... : T) ...` | `structure N where (f : T) ... deriving Repr, BEq` | `بنية نقطة حيث (س ص : عدد)` |
| `مبرهنة` *name binders* `: P البرهان` *tactics* | `theorem name binders : P := by tactics` | `مبرهنة جمع_بسيط : 2 + 2 = 4 البرهان بالانعكاس` |

Binders (`arBinder`) can be written as `س`, `(س ص : T)`, `{ن : T}` or `{ن}`.

### Terms and expressions

| AlBurhan | Lean |
|---|---|
| `صحيح` | `true` |
| `خطأ` | `false` |
| `لا_شيء` | `none` |
| `بعض` *t* | `some t` |
| *a* `و` *b* | `a && b` (precedence 35) |
| *a* `أو` / `او` *b* | `a \|\| b` (precedence 30) |
| `ليس` *b* | `!b` |
| `إذا` / `اذا` *c* `فإن` / `فان` *a* `وإلا` / `والا` *b* | `if c then a else b` |
| `دالة` *binders* `<=` (or `=>` / `↤`) *body* | `fun binders => body` |
| `λ` *binders* `<=` (or `=>` / `↤`) *body* | `fun` (λ that accepts Arabic names) |
| `دالة \| p <= r \| ...` | `fun \| p => r \| ...` |
| *f*`(a، b)` (no space before `(`) | `f a b` (math-style call) |
| `ليكن` *x* `(: T)? :=` *v* `؛` *b* | `let x := v; b` |
| `حسب` *t* `مع \| p <= r ...` | `match t with \| p => r ...` |
| `اطبع` *t* | `IO.println (toString t)` |
| `لكل` *x ...* `(: T)? ،` *P* | `∀ x ..., P` |
| `يوجد` *x ...* `(: T)? ،` *P* | `∃ x ..., P` |
| `افعل` *do-seq* | `do ...` |
| *B* `⟵` *A* | `A → B`, the same as `←` (`\from`). Left-associative, precedence 25: `نص ⟵ منطقي ⟵ عدد` is `عدد → منطقي → نص`. (`Prelude.lean`) |
| *B* `←` *A* | `A → B` (reverse implication, `\l`). Left-associative, precedence 25. `x ← e` inside `do` is still an assignment. (`Prelude.lean`) |

### Inside a do block (`افعل` / `نفذ`)

| AlBurhan | Lean |
|---|---|
| `ليكن` *x* `(: T)? :=` *v* | `let x := v` |
| `ليكن` *x* `→` *action* | `let x ← action` |
| `متغير` *x* `(: T)? :=` *v* | `let mut x := v` |
| *x* `+=` *v* | `x := x + v` |
| `أرجع` / `ارجع` *t* | `return t` |
| `لكل` *x* `في` *l* `افعل` *seq* | `for x in l do seq` |
| `بينما` *c* `افعل` *seq* | `while c do seq` |
| `كرر` *n* `مرات افعل` *seq* | `for _ in [0:n] do seq` |
| `إذا` *c* `فإن` *seq* (`وإلا` *seq*)? | `if c then seq (else seq)?` |

### Tactics (after `البرهان`)

| AlBurhan | Lean |
|---|---|
| `بالانعكاس` | `rfl` |
| `ليكن` *x ...* | `intro x ...` |
| `طبق` *t* | `apply t` |
| `بالضبط` *t* | `exact t` |
| `عوض [` *r, ...* `]` | `rw [r, ...]` |
| `بالاستقراء` *x* | `induction x <;> simp_all` |
| `بسط` | `simp_all` |
| `بالحساب` | `omega` |
| `قرر` | `decide` |
| `خذ` *t* | `exists t` |

The tactic syntaxes begin with `colGe`. Without it, Lean would turn the first word into a "non-reserved symbol", which only works for Latin words.

## 3. Library names (`AlBurhan/Prelude.lean`)

These are names, not keywords. A highlighter may color the types differently.

**Types.** These are defined with `notation`, so they are the Lean types themselves, and Lean shows goals with these names.

| AlBurhan | Lean |
|---|---|
| `عدد` | `Nat` |
| `عدد_صحيح` | `Int` |
| `عشري` | `Float` |
| `نص` | `String` |
| `حرف` | `Char` |
| `منطقي` | `Bool` |
| `قائمة` | `List` |
| `اختياري` | `Option` |
| `وحدة` | `Unit` |
| `إجراء` | `IO` |
| `عبارة` | `Prop` |

**Functions.** These are defined with `def`, using `«»` internally.

| AlBurhan | Lean / meaning |
|---|---|
| `طول` | `List.length` |
| `مجموع` | sum of a `List Nat` |
| `جداء` | product of a `List Nat` |
| `اعكس` | `List.reverse` |
| `حول` | `List.map` (function first) |
| `صف` | `List.filter` (predicate first) |
| `اطو` | `List.foldl` |
| `من_إلى a b` | `[a, a+1, ..., b]` |
| `أكبر` | maximum of a `List Nat` (0 if empty) |
| `رتب` | `List.mergeSort` |
| `زوجي` | `n % 2 == 0` |
| `فردي` | `n % 2 == 1` |
| `نص_من` | `toString` |
| `بالأرقام_العربية` | `Nat` to a string in Eastern Arabic digits (`١٢٣`) |
| `اقرأ_سطرا` | reads one line from stdin (`IO String`) |

## 4. Files

| File | Role |
|---|---|
| [lean-toolchain](../lean-toolchain) | Pins Lean `v4.36.0` |
| [lakefile.lean](../lakefile.lean) | Package `alburhan` with one library, `AlBurhan` (default target) |
| [lake-manifest.json](../lake-manifest.json) | No dependencies |
| [AlBurhan.lean](../AlBurhan.lean) | Library root: imports `Parser`, `Syntax`, `Prelude` |
| [AlBurhan/Parser.lean](../AlBurhan/Parser.lean) | Arabic identifier and digit parsers, `arSym`, `.name` dot-identifiers, formatters |
| [AlBurhan/Syntax.lean](../AlBurhan/Syntax.lean) | All the keywords: commands, terms, do-elements, tactics |
| [AlBurhan/Prelude.lean](../AlBurhan/Prelude.lean) | Arabic type names, library functions, the `⟵` and `←` arrows |
| [examples/Examples.brhn](../examples/Examples.brhn) | Full tour with Arabic names (compiles) |
| [examples/Examples2.brhn](../examples/Examples2.brhn) | The same tour with Latin names (compiles) |
| [tests/Arrows.brhn](../tests/Arrows.brhn) | Checks of the arrows (`<=`, `←`, `⟵`); no output from `lake env lean` means they pass |
| [docs/ALBURHAN_SYNTAX.md](ALBURHAN_SYNTAX.md) | This reference |
| [.vscode/settings.json](../.vscode/settings.json) | `*.brhn` → `lean4`, plus the `\from` / `\mf` abbreviations |
| [tools/vscode-alburhan-rtl/](../tools/vscode-alburhan-rtl/) | "البرهان" VS Code extension: RTL preview panel |
| [assets/logo/](../assets/logo/) | The logo: SVG, PDF, PNG and favicons |

## 5. Smallest complete example

```
import AlBurhan

عرف مربع (س : عدد) : عدد := س * س
احسب مربع(7)                                   -- 49

مبرهنة صفر_زائد : لكل ن : عدد ، 0 + ن = ن البرهان
  ليكن ن
  بالاستقراء ن
```
