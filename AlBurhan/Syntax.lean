import AlBurhan.Parser
import AlBurhan.Explain
/-!
# الكلمات المفتاحية للغة «البرهان»

كل كلمة عربية هنا ماكرو يتحول إلى شفرة Lean عادية.
بعض الكلمات تقبل الكتابة بالهمزة وبدونها (إذا / اذا ...).

ملاحظة تقنية: في فئة `tactic` يحوّل Lean أول كلمة في الصيغة إلى «رمز غير محجوز»
لا يعمل إلا مع الأسماء اللاتينية، لذلك نبدأ صيغ التكتيكات بـ `colGe` (لا يستهلك شيئاً).
-/
open Lean Parser

namespace AlBurhan

/-- يحوّل نتيجة `AlBurhan.arIdent` إلى `Ident` عادي. -/
def toId (x : Syntax) : Ident := ⟨x⟩

/-! ## المعاملات (binders): `س`، `(س ص : عدد)`، `{ن : Type}` -/

declare_syntax_cat arBinder
syntax AlBurhan.arIdent : arBinder
syntax "(" AlBurhan.arIdent+ " : " term ")" : arBinder
syntax "{" AlBurhan.arIdent+ (" : " term)? "}" : arBinder

/-- معامل لـ `def` و`theorem`. -/
def toDeclBinder : TSyntax `arBinder → MacroM Syntax
  | `(arBinder| $x:ident) => pure x
  | `(arBinder| ($xs* : $t)) =>
      `(Lean.Parser.Term.bracketedBinderF| ($(xs.map (toId ·.raw))* : $t))
  | `(arBinder| {$xs* : $t}) =>
      `(Lean.Parser.Term.bracketedBinderF| {$(xs.map (toId ·.raw))* : $t})
  | `(arBinder| {$xs*}) =>
      `(Lean.Parser.Term.bracketedBinderF| {$(xs.map (toId ·.raw))*})
  | _ => Macro.throwUnsupported

def toDeclBinders (bs : Array (TSyntax `arBinder)) : MacroM (Array (TSyntax `Lean.Parser.Term.bracketedBinder)) :=
  bs.mapM fun b => return ⟨← toDeclBinder b⟩

/-- يلف جسم الدالة بمعامل واحد: `fun س => جسم`. -/
def wrapFun (b : TSyntax `arBinder) (body : Term) : MacroM Term :=
  match b with
  | `(arBinder| $x:ident) => `(fun $(toId x.raw) => $body)
  | `(arBinder| ($xs* : $t)) =>
      xs.foldrM (fun x acc => `(fun ($(toId x.raw) : $t) => $acc)) body
  | `(arBinder| {$xs* : $t}) =>
      xs.foldrM (fun x acc => `(fun {$(toId x.raw) : $t} => $acc)) body
  | `(arBinder| {$xs*}) =>
      xs.foldrM (fun x acc => `(fun {$(toId x.raw)} => $acc)) body
  | _ => Macro.throwUnsupported

/-! ## القيم والعمليات المنطقية -/

macro "صحيح" : term => `(true)
macro "خطأ" : term => `(false)
macro "لاشيء" : term => `(none)
macro:lead "بعض " t:term:max : term => `(some $t)

/-- `أ و ب` -/
@[term_parser] def arAnd := trailing_parser:35:35 arSym "و" >> termParser 36
/-- `أ أو ب` -/
@[term_parser] def arOr := trailing_parser:30:30 (arSym "أو" <|> arSym "او") >> termParser 31

@[macro arAnd] def expandAnd : Macro := fun stx => `($(⟨stx[0]⟩) && $(⟨stx[2]⟩))
@[macro arOr] def expandOr : Macro := fun stx => `($(⟨stx[0]⟩) || $(⟨stx[2]⟩))

macro:max "ليس " b:term:40 : term => `(!$b)

/-! ## الحدود (terms) -/

/-- `إذا شرط فإن أ وإلا ب` -/
syntax (name := arIf) ("إذا " <|> "اذا ") term (" فإن " <|> " فان ") term
  (" وإلا " <|> " والا ") term : term
-- The parts are read by position: a pattern such as `(إذا $c فإن ...) matches only
-- the spelling written in it, so `اذا ... فان ... والا` would not expand.
@[macro arIf] def expandArIf : Macro := fun stx =>
  `(if $(⟨stx[1]⟩) then $(⟨stx[3]⟩) else $(⟨stx[5]⟩))

/-- The arrow of a function or of a case. `<=` points from the arguments to the
result when the line is read right to left; `=>` and `↤` are still accepted. -/
syntax arFunArrow := " <= " <|> " => " <|> " ↤ "

/-- `دالة س ص <= س + ص` أو `دالة (س : عدد) <= س * س` -/
syntax:lead (name := arFun) "دالة " arBinder+ arFunArrow term : term
/-- `λ س <= س * س` : الرمز λ (اكتب `\la` أو `\fun` في المحرر) مع أسماء عربية. -/
syntax:lead (name := arLam) (priority := low) "λ" arBinder+ arFunArrow term : term

@[macro arFun, macro arLam] def expandArFun : Macro := fun stx => do
  let bs : Array (TSyntax `arBinder) := stx[1].getArgs.map (⟨·⟩)
  let r ← bs.foldrM (β := Term) wrapFun ⟨stx[3]⟩
  pure r

/-- استدعاء بأسلوب الرياضيات: `مربع(5)` ، `جمع(10، 20)` = `جمع 10 20`. -/
syntax:max (name := arCall) term:max noWs "(" sepBy1(term, "، ", ("،" <|> ",")) ")" : term
@[macro arCall] def expandArCall : Macro := fun stx => do
  let f : Term := ⟨stx[0]⟩
  let args : Array Term := stx[2].getSepArgs.map (⟨·⟩)
  `($f $args*)

/-- One case: `| 0 <= 1` or `| ن + 1، م <= ...`. A pattern is read at precedence 51,
so it stops before `<=` (which means `≤` inside a term). -/
syntax arAlt := " | " sepBy1(term:51, "، ", ("،" <|> ",")) arFunArrow term

/-- The patterns and the results of the cases, read by position so that every
arrow spelling works (see `expandArIf`). -/
def splitAlts (alts : Syntax) : Array (Syntax.TSepArray `term ",") × Array Term :=
  (alts.getArgs.map fun a => ⟨a[1].getArgs⟩, alts.getArgs.map fun a => ⟨a[3]⟩)

/-- `دالة | 0 <= ... | ن + 1 <= ...` -/
syntax:lead (name := arFunAlts) "دالة" arAlt+ : term
@[macro arFunAlts] def expandArFunAlts : Macro := fun stx => do
  let (ps, rs) := splitAlts stx[1]
  `(fun $[| $ps,* => $rs]*)

/-- The sign of a definition: `:=`, or `=:`, the same sign read right to left.
Every rule that uses it reads its parts by position (see `expandArIf`). -/
syntax arAssign := " := " <|> " =: "

/-- `ليكن س := 5 ؛ س + 1` (أو `ليكن س =: 5 ؛ س + 1`) -/
syntax:lead (name := arLet) "ليكن " AlBurhan.arIdent (" : " term)? arAssign term (" ؛ " <|> "; ") term : term
@[macro arLet] def expandArLet : Macro := fun stx => do
  -- `:=` or `=:`, `؛` or `;`: read by position (see `expandArIf`).
  let x := toId stx[1]; let v : Term := ⟨stx[4]⟩; let b : Term := ⟨stx[6]⟩
  if stx[2].isNone then `(let $x := $v; $b)
  else `(let $x : $(⟨stx[2][1]⟩) := $v; $b)

/-- `حسب س مع | 0 <= "صفر" | _ <= "غير ذلك"` -/
syntax:lead (name := arMatch) "حسب " term,+ " مع" arAlt+ : term
@[macro arMatch] def expandArMatch : Macro := fun stx => do
    let ts : Array Term := stx[1].getSepArgs.map (⟨·⟩)
    let (ps, rs) := splitAlts stx[3]
    let ds ← ts.mapM fun t => `(Lean.Parser.Term.matchDiscr| $t:term)
    `(match $[$ds:matchDiscr],* with $[| $ps,* => $rs]*)


/-- `اطبع "مرحبا"` يطبع قيمة في الإخراج. -/
macro:lead "اطبع " t:term : term => `(IO.println (toString $t))

/-- `لكل س : عدد ، س + 0 = س` -/
syntax:lead (name := arForall) "لكل " AlBurhan.arIdent+ (" : " term)? (" ، " <|> ", ") term : term
@[macro arForall] def expandArForall : Macro := fun stx => do
  -- `،` or `,`: read by position (see `expandArIf`).
  let xs := stx[1].getArgs.map toId; let p : Term := ⟨stx[4]⟩
  if stx[2].isNone then `(∀ $xs*, $p)
  else `(∀ $xs* : $(⟨stx[2][1]⟩), $p)

/-- `يوجد س : عدد ، س > 3` -/
syntax:lead (name := arExists) "يوجد " AlBurhan.arIdent+ (" : " term)? (" ، " <|> ", ") term : term
@[macro arExists] def expandArExists : Macro := fun stx => do
  -- `،` or `,`: read by position (see `expandArIf`).
  let xs := stx[1].getArgs.map toId; let p : Term := ⟨stx[4]⟩
  if stx[2].isNone then xs.foldrM (β := Term) (fun x acc => `(∃ $x:ident, $acc)) p
  else
    let t : Term := ⟨stx[2][1]⟩
    xs.foldrM (β := Term) (fun x acc => `(∃ $x:ident : $t, $acc)) p

/-! ## كتلة الأوامر: `افعل` (= `do`) -/

macro:lead "افعل " s:doSeq : term => `(do $s)

syntax (name := doArLet) "ليكن " AlBurhan.arIdent (" : " term)? arAssign term : doElem
syntax (name := doArBind) "ليكن " AlBurhan.arIdent " → " term : doElem
syntax (name := doArMut) "متغير " AlBurhan.arIdent (" : " term)? arAssign term : doElem
syntax (name := doArAdd) (AlBurhan.arIdentNoAntiquot <|> ident) " += " term : doElem
syntax (name := doArRet) ("أرجع " <|> "ارجع ") term : doElem
syntax (name := doArFor) "لكل " AlBurhan.arIdent " في " term " افعل " doSeq : doElem
syntax (name := doArWhile) "بينما " term " افعل " doSeq : doElem
syntax (name := doArRepeat) "كرر " term " مرات" " افعل " doSeq : doElem
syntax (name := doArIf) (priority := high) ("إذا " <|> "اذا ") term (" فإن " <|> " فان ") doSeq
  ((" وإلا " <|> " والا ") doSeq)? : doElem

-- `:=` or `=:`: read by position (see `arAssign`).
@[macro doArLet] def expandDoArLet : Macro := fun stx => do
  let x := toId stx[1]; let v : Term := ⟨stx[4]⟩
  if stx[2].isNone then `(doElem| let $x:ident := $v)
  else `(doElem| let $x:ident : $(⟨stx[2][1]⟩) := $v)
macro_rules (kind := doArBind)
  | `(doElem| ليكن $x → $v) => `(doElem| let $(toId x.raw) ← $v:term)
@[macro doArMut] def expandDoArMut : Macro := fun stx => do
  let x := toId stx[1]; let v : Term := ⟨stx[4]⟩
  if stx[2].isNone then `(doElem| let mut $x:ident := $v)
  else `(doElem| let mut $x:ident : $(⟨stx[2][1]⟩) := $v)
@[macro doArAdd] def expandAdd : Macro := fun stx => do
  let x := toId stx[0]; let v : Term := ⟨stx[2]⟩
  `(doElem| $x:ident := $x + $v)
@[macro doArRet] def expandDoArRet : Macro := fun stx =>
  -- `أرجع` or `ارجع`: read by position (see `expandArIf`).
  `(doElem| return $(⟨stx[1]⟩):term)
macro_rules (kind := doArFor)
  | `(doElem| لكل $x في $l افعل $s) => `(doElem| for $(toId x.raw) in $l do $s)
macro_rules (kind := doArWhile)
  | `(doElem| بينما $c افعل $s) => `(doElem| while $c do $s)
macro_rules (kind := doArRepeat)
  | `(doElem| كرر $n مرات افعل $s) => `(doElem| for _ in [0:$n] do $s)
@[macro doArIf] def expandDoArIf : Macro := fun stx => do
  -- Any spelling of `إذا` / `فإن` / `وإلا`: read by position (see `expandArIf`).
  let c : Term := ⟨stx[1]⟩
  let a : TSyntax ``Lean.Parser.Term.doSeq := ⟨stx[3]⟩
  if stx[4].isNone then `(doElem| if $c then $a)
  else
    let b : TSyntax ``Lean.Parser.Term.doSeq := ⟨stx[4][1]⟩
    `(doElem| if $c then $a else $b)

/-! ## الأوامر (commands) -/

/-- `عرف مربع (س : عدد) : عدد := س * س` (أو `=:`) -/
syntax (name := arDef) "عرف " AlBurhan.arIdent arBinder* (" : " term)? arAssign term : command
@[macro arDef] def expandArDef : Macro := fun stx => do
  -- `:=` or `=:`: read by position (see `arAssign`).
  let n := toId stx[1]; let v : Term := ⟨stx[5]⟩
  let bs ← toDeclBinders (stx[2].getArgs.map (⟨·⟩))
  if stx[3].isNone then `(def $n:ident $bs* := $v)
  else `(def $n:ident $bs* : $(⟨stx[3][1]⟩) := $v)

/-- `عرف مضروب : عدد ← عدد | 0 <= 1 | ن + 1 <= (ن + 1) * مضروب ن` -/
syntax (name := arDefAlts) "عرف " AlBurhan.arIdent arBinder* " : " term arAlt+ : command
@[macro arDefAlts] def expandArDefAlts : Macro := fun stx => do
    let n := stx[1]; let t : Term := ⟨stx[4]⟩
    let bs : Array (TSyntax `arBinder) := stx[2].getArgs.map (⟨·⟩)
    let (ps, rs) := splitAlts stx[5]
    `(def $(toId n):ident $(← toDeclBinders bs)* : $t := fun $[| $ps,* => $rs]*)

/-- `قيم 2 + 3` يقيّم الحد ويعرض النتيجة (= `#eval`). -/
syntax (name := arEval) "قيم " term : command
@[macro arEval] def expandArEval : Macro := fun stx =>
  `(#eval $(⟨stx[1]⟩))

/-- يجعل مخرجات Lean أقرب إلى البرهان: تُحذف «» من الأسماء العربية، و`Prop` تصبح `عبارة`،
والسهم `→` يصبح `←` بالترتيب نفسه (`أ ← ب` هو `أ → ب`)، فيتجه إلى النتيجة على اليسار. -/
def arabizeOutput (s : String) : String :=
  ((((s.replace "«" "").replace "»" "").replace "Prop" "عبارة").replace " → " " ← ")

open Elab Command Meta in
/-- `افحص مربع` يعرض نوع الحد (= `#check`)، مثل
`مربع (س : عدد) : عدد`. -/
elab tk:"افحص " t:term : command => liftTermElabM do
  -- اسم ثابت معرّف: نعرض توقيعه الكامل (المعاملات بأسمائها) كما يفعل `#check`.
  if let `($id:ident) := t then
    if let some c := (← resolveGlobalName id.getId).head?.map (·.1) then
      if (← getEnv).contains c then
        let sig ← PrettyPrinter.ppSignature c
        -- then what the word is and what it does, in Arabic (AlBurhan/Explain.lean)
        let own : Option String ← findDocString? (← getEnv) c
        let own := own.filter fun (d : String) => d.any fun (ch : Char) => 0x0600 ≤ ch.val && ch.val ≤ 0x06FF
        let doc : Option String := (libraryExplanation id.getId.toString).orElse fun _ => own
        let shown := arabizeOutput (toString sig.fmt)
        let msg : String := match doc with
          | some d => shown ++ "\n\n" ++ d.trimAscii.toString
          | none => shown
        logInfoAt tk msg
        return
  -- أي حد آخر: نحسب نوعه.
  let e ← Term.elabTerm t none
  Term.synthesizeSyntheticMVarsNoPostponing
  let e ← instantiateMVars e
  let ty ← instantiateMVars (← inferType e)
  logInfoAt tk (arabizeOutput s!"{← ppExpr e} : {← ppExpr ty}")

/-- `نفذ` ثم أوامر: ينفّذ برنامجاً يطبع في الإخراج. -/
macro "نفذ " s:doSeq : command => `(#eval (do $s : IO Unit))

/-- `نوع لون | أحمر | أخضر | أزرق` : نوع جديد. -/
syntax (name := arInductive) "نوع " AlBurhan.arIdent arBinder* (" | " AlBurhan.arIdent arBinder*)+ : command
macro_rules (kind := arInductive)
  | `(نوع $n $bs* $[| $cs $cbs*]*) => do
    let ctors ← (cs.zip cbs).mapM fun (c, cb) => do
      `(Lean.Parser.Command.ctor| | $(toId c.raw):ident $(← toDeclBinders cb)*)
    `(inductive $(toId n.raw):ident $(← toDeclBinders bs)* where $ctors:ctor* deriving Repr, BEq)

/-- `بنية نقطة حيث (س : عدد) (ص : عدد)` -/
syntax (name := arStructure) "بنية " AlBurhan.arIdent " حيث" ("(" AlBurhan.arIdent+ " : " term ")")+ : command
macro_rules (kind := arStructure)
  | `(بنية $n حيث $[($fs* : $ts)]*) => do
    let fields ← (fs.zip ts).mapM fun (f, t) =>
      `(Lean.Parser.Command.structExplicitBinder| ($(f.map (toId ·.raw))* : $t))
    `(structure $(toId n.raw):ident where $fields:structExplicitBinder* deriving Repr, BEq)

/-! ## البراهين -/

/-- `مبرهنة اسم : عبارة البرهان تكتيكات` -/
syntax (name := arTheorem) "مبرهنة " AlBurhan.arIdent arBinder* " : " term " البرهان "
  Lean.Parser.Tactic.tacticSeq : command
macro_rules (kind := arTheorem)
  | `(مبرهنة $n $bs* : $t البرهان $p) => do
    `(theorem $(toId n.raw):ident $(← toDeclBinders bs)* : $t := by $p)

macro colGe "بالانعكاس" : tactic => `(tactic| rfl)
syntax (name := arIntro) colGe "ليكن " AlBurhan.arIdent+ : tactic
macro_rules (kind := arIntro) | `(tactic| ليكن $xs*) => `(tactic| intro $(xs.map (toId ·.raw))*)
macro colGe "طبق " t:term : tactic => `(tactic| apply $t)
macro colGe "بالضبط " t:term : tactic => `(tactic| exact $t)
macro colGe "عوض " "[" rs:term,* "]" : tactic => do
  let rules ← rs.getElems.mapM fun r => `(Lean.Parser.Tactic.rwRule| $r:term)
  `(tactic| rw [$rules,*])
syntax (name := arInduction) colGe "بالاستقراء " AlBurhan.arIdent : tactic
macro_rules (kind := arInduction)
  | `(tactic| بالاستقراء $x) => `(tactic| induction $(toId x.raw):ident <;> simp_all)
macro colGe "بسط" : tactic => `(tactic| simp_all)
macro colGe "بالحساب" : tactic => `(tactic| omega)
macro colGe "قرر" : tactic => `(tactic| decide)
macro colGe "خذ " t:term : tactic => `(tactic| exists $t)

end AlBurhan
