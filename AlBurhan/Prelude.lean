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
def «طول» (l : List α) : Nat := l.length
def «مجموع» (l : List Nat) : Nat := l.foldl (· + ·) 0
def «جداء» (l : List Nat) : Nat := l.foldl (· * ·) 1
def «اعكس» (l : List α) : List α := l.reverse
def «حول» (f : α → β) (l : List α) : List β := l.map f
def «صف» (p : α → Bool) (l : List α) : List α := l.filter p
def «اطو» (f : β → α → β) (init : β) (l : List α) : β := l.foldl f init
def «من_إلى» (a b : Nat) : List Nat := (List.range (b + 1 - a)).map (· + a)
def «أكبر» (l : List Nat) : Nat := l.foldl max 0
def «رتب» (l : List Nat) : List Nat := l.mergeSort
end

/-! ## دوال أخرى -/
def «زوجي» (n : Nat) : Bool := n % 2 == 0
def «فردي» (n : Nat) : Bool := n % 2 == 1
def «نص_من» {α : Type} [ToString α] (a : α) : String := toString a

/-- يكتب العدد بالأرقام العربية المشرقية: `بالأرقام_العربية ١٢٣ = "١٢٣"`. -/
def «بالأرقام_العربية» (n : Nat) : String :=
  (toString n).map fun c => if c.isDigit then Char.ofNat (c.toNat - 48 + 0x0660) else c

/-- يقرأ سطراً من المستخدم. -/
def «اقرأ_سطرا» : IO String := do
  let stdin ← IO.getStdin
  return (← stdin.getLine).trimAscii.toString

/-! ## الأسهم من اليمين إلى اليسار -/

/-- `نص ⟵ عدد` : دالة من `عدد` إلى `نص` (= `Nat → String`)، مثل `نص ← عدد`.
القاعدة نفسها لكل سهم إلى اليسار: `ب ⟵ أ` هو `أ → ب`.
تكتب `⟵` في المحرر بـ `\from` أو `\<--`. -/
syntax:25 (name := arArrow) term:25 " ⟵ " term:26 : term
@[macro arArrow] def expandArArrow : Lean.Macro := fun stx =>
  `($(⟨stx[2]⟩) → $(⟨stx[0]⟩))

/-- `ب ← أ` : الاستلزام العكسي، `ب ← أ` هو `أ → ب` (اكتب `\l` لـ `←` و`\r` لـ `→`).
It associates to the left, so `ج ← ب ← أ` is `أ → ب → ج`, the mirror of `→`.
Lean's own `←` (in `x ← e` inside `do`, `(← e)` and `rw [← h]`) is unchanged. -/
syntax:25 (name := arRevImp) term:25 " ← " term:26 : term
@[macro arRevImp] def expandArRevImp : Lean.Macro := fun stx =>
  `($(⟨stx[2]⟩) → $(⟨stx[0]⟩))

/-- In a `do` block `x ← e` still assigns to a `let mut` variable. Read as a term it
would also be `ب ← أ`; this rule has the higher priority, so the assignment wins.
The node is built by hand because a quotation here would be just as ambiguous. -/
syntax (name := doArReassign) (priority := high) ident " ← " doElem : doElem
@[macro doArReassign] def expandDoArReassign : Lean.Macro := fun stx =>
  let decl := Lean.Syntax.node .none ``Lean.Parser.Term.doIdDecl
    #[stx[0], Lean.mkNullNode, stx[1], stx[2]]
  pure (Lean.Syntax.node .none ``Lean.Parser.Term.doReassignArrow #[decl])
