/-! تجربة: كتابة Lean 4 بأوامر عربية (لا يحتاج إلى Mathlib) -/

-- ========== الأوامر ==========
macro "عرف " n:ident " := " v:term : command => `(def $n := $v)
macro "احسب " t:term : command => `(#eval $t)
macro "اذا " c:term " فان " a:term " والا " b:term : term =>
  `(if $c then $a else $b)
macro "مبرهنة " n:ident " : " t:term " البرهان " p:tacticSeq : command =>
  `(theorem $n : $t := by $p)

-- ========== التكتيكات ==========
macro "بالانعكاس" : tactic => `(tactic| rfl)
macro "ليكن " x:ident : tactic => `(tactic| intro $x:ident)
macro "طبق " t:term : tactic => `(tactic| apply $t)
macro "بالضبط " t:term : tactic => `(tactic| exact $t)
macro "عوض " "[" r:term "]" : tactic => `(tactic| rw [$r:term])
macro "بالاستقراء " x:ident : tactic =>
  `(tactic| induction $x:ident <;> simp_all)

-- ========== أمثلة البرمجة ==========
عرف «العدد» := 5
عرف «مربع» := fun n : Nat => n * n

احسب «العدد» + 2                                   -- 7
احسب «مربع» «العدد»                                 -- 25
احسب اذا «العدد» > 3 فان "كبير" والا "صغير"          -- "كبير"

-- ========== أمثلة البرهان ==========
مبرهنة «جمع» : 2 + 2 = 4 البرهان
  بالانعكاس

مبرهنة «الاستلزام» : ∀ P Q : Prop, (P → Q) → P → Q البرهان
  ليكن P
  ليكن Q
  ليكن h
  ليكن hp
  طبق h
  بالضبط hp

مبرهنة «التناظر» : ∀ a b : Nat, a = b → b = a البرهان
  ليكن a
  ليكن b
  ليكن h
  عوض [h]

مبرهنة «صفر_زائد» : ∀ n : Nat, 0 + n = n البرهان
  ليكن n
  بالاستقراء n