import AlBurhan.Syntax
/-!
# المكتبة الأساسية للغة «البرهان»: أنواع ودوال بأسماء عربية

الأنواع معرّفة بـ `notation` (لا `abbrev`) فهي هي أنواع Lean نفسها:
تعمل معها كل التكتيكات (`omega`...)، ويعرض Lean الأهداف بالعربية (`∀ (ن : عدد), ...`).
الدوال معرّفة بـ `def` الأصلية مع «» لأنها عامة (polymorphic).
-/

/-! ## الأنواع -/
notation "عدد" => Nat
notation "عدد_صحيح" => Int
notation "عشري" => Float
notation "نص" => String
notation "حرف" => Char
notation "منطقي" => Bool
notation "قائمة" => List
notation "اختياري" => Option
notation "وحدة" => Unit
/-- `إجراء وحدة` = `IO Unit` : عملية تطبع أو تقرأ. -/
notation "إجراء" => IO
notation "عبارة" => Prop

/-! ## دوال القوائم -/
section
variable {α β : Type}
-- Each doc comment says what the word is, then what it does: `افحص رشح` shows it.
/-- طول (اسم)
عدد عناصر القائمة: `طول [4, 5, 6]` هي `3`. -/
def «طول» (l : List α) : Nat := l.length
/-- مجموع (اسم)
مجموع أعداد القائمة: `مجموع [1, 2, 3]` هي `6`، ومجموع القائمة الفارغة `0`. -/
def «مجموع» (l : List Nat) : Nat := l.foldl (· + ·) 0
/-- جداء (اسم)
حاصل ضرب أعداد القائمة: `جداء [2, 3, 4]` هي `24`، وجداء القائمة الفارغة `1`. -/
def «جداء» (l : List Nat) : Nat := l.foldl (· * ·) 1
/-- اعكس (فعل أمر)
يعكس ترتيب عناصر القائمة: `اعكس [1, 2, 3]` هي `[3, 2, 1]`. -/
def «اعكس» (l : List α) : List α := l.reverse
/-- حول (فعل أمر)
يطبّق الدالة على كل عنصر من القائمة، ويعطي قائمة النتائج بالترتيب نفسه:
`حول (دالة س <= س * 2) [1, 2, 3]` هي `[2, 4, 6]`. -/
def «حول» (f : α → β) (l : List α) : List β := l.map f
/-- رشح (فعل أمر)
يرشّح من القائمة العناصر التي يحقق فيها الشرط، أي يعطي `صحيح`، ويبقيها بترتيبها،
ويترك الباقي: `رشح زوجي [1, 2, 3, 4]` هي `[2, 4]`. -/
def «رشح» (p : α → Bool) (l : List α) : List α := l.filter p
/-- صف: اسمها الآن `رشح`. -/
@[deprecated «رشح» "`صف` أصبحت `رشح`" (since := "2026-12-17")]
def «صف» (p : α → Bool) (l : List α) : List α := l.filter p
/-- اطو (فعل أمر)
يجمع عناصر القائمة في قيمة واحدة: يبدأ بالقيمة الأولى، ثم يدمج فيها العناصر بالدالة،
من أول القائمة إلى آخرها: `اطو (دالة م س <= م + س) 0 [1, 2, 3]` هي `6`. -/
def «اطو» (f : β → α → β) (init : β) (l : List α) : β := l.foldl f init
/-- من_إلى (تعبير)
قائمة الأعداد من الأول إلى الثاني، وكلاهما فيها: `من_إلى 1 4` هي `[1, 2, 3, 4]`. -/
def «من_إلى» (a b : Nat) : List Nat := (List.range (b + 1 - a)).map (· + a)
/-- أكبر (اسم تفضيل)
أكبر أعداد القائمة: `أكبر [3, 9, 2]` هي `9`، وأكبر القائمة الفارغة `0`. -/
def «أكبر» (l : List Nat) : Nat := l.foldl max 0
/-- رتب (فعل أمر)
يرتّب أعداد القائمة من الأصغر إلى الأكبر: `رتب [3, 1, 2]` هي `[1, 2, 3]`. -/
def «رتب» (l : List Nat) : List Nat := l.mergeSort
end

/-! ## دوال أخرى -/
/-- زوجي (صفة)
يعطي `صحيح` إذا كان العدد زوجيًا، أي يقبل القسمة على `2`. -/
def «زوجي» (n : Nat) : Bool := n % 2 == 0
/-- فردي (صفة)
يعطي `صحيح` إذا كان العدد فرديًا، أي لا يقبل القسمة على `2`. -/
def «فردي» (n : Nat) : Bool := n % 2 == 1
/-- نص_من (تعبير)
يكتب القيمة نصًا: `نص_من 12` هي `"12"`. -/
def «نص_من» {α : Type} [ToString α] (a : α) : String := toString a

/-- بالأرقام_العربية (جار ومجرور)
يكتب العدد بالأرقام العربية المشرقية: `بالأرقام_العربية 123` هي `"١٢٣"`. -/
def «بالأرقام_العربية» (n : Nat) : String :=
  (toString n).map fun c => if c.isDigit then Char.ofNat (c.toNat - 48 + 0x0660) else c

/-- اقرأ_سطرا (فعل أمر)
يقرأ سطرًا يكتبه المستخدم، ويعطيه نصًا. -/
def «اقرأ_سطرا» : IO String := do
  let stdin ← IO.getStdin
  return (← stdin.getLine).trimAscii.toString

/-! ## الأسهم من اليمين إلى اليسار -/

/-- `عدد ⟵ نص` : دالة من `عدد` إلى `نص` (= `Nat → String`)، مثل `عدد ← نص`.
السطر يُقرأ من اليمين إلى اليسار، والسهم يتجه إلى النتيجة على اليسار: `أ ⟵ ب` هو `أ → ب`.
تكتب `⟵` في المحرر بـ `\from` أو `\<--`. -/
syntax:25 (name := arArrow) term:26 " ⟵ " term:25 : term
@[macro arArrow] def expandArArrow : Lean.Macro := fun stx =>
  `($(⟨stx[0]⟩) → $(⟨stx[2]⟩))

/-- `أ ← ب` : دالة أو استلزام من `أ` إلى `ب`، أي `أ → ب` (اكتب `\l` لـ `←`).
السطر يُقرأ من اليمين إلى اليسار: المقدَّم `أ` على اليمين، والسهم يتجه إلى النتيجة `ب` على اليسار.
It associates to the right like `→`, so `أ ← ب ← ج` is `أ → ب → ج`.
Lean's own `←` (in `x ← e` inside `do`, `(← e)` and `rw [← h]`) is unchanged. -/
syntax:25 (name := arRevImp) term:26 " ← " term:25 : term
@[macro arRevImp] def expandArRevImp : Lean.Macro := fun stx =>
  `($(⟨stx[0]⟩) → $(⟨stx[2]⟩))

/-- In a `do` block `x ← e` still assigns to a `let mut` variable. Read as a term it
would also be `أ ← ب`; this rule has the higher priority, so the assignment wins.
The node is built by hand because a quotation here would be just as ambiguous. -/
syntax (name := doArReassign) (priority := high) ident " ← " doElem : doElem
@[macro doArReassign] def expandDoArReassign : Lean.Macro := fun stx =>
  let decl := Lean.Syntax.node .none ``Lean.Parser.Term.doIdDecl
    #[stx[0], Lean.mkNullNode, stx[1], stx[2]]
  pure (Lean.Syntax.node .none ``Lean.Parser.Term.doReassignArrow #[decl])
