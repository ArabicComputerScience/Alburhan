import AlBurhan.Engine
import AlBurhan.Syntax
/-!
# أسماء عربية لمكتبة Lean

Other names for the types, classes and functions of Lean's library. They are Lean
*aliases*, as made by `export`: `موناد` **is** `Monad`, so every instance, theorem and tactic
about `Monad` applies, and messages show Lean's name.

Each line is `Arabic name = Lean name`. When both names have two parts, the Arabic part is also
added to the Lean type, so `قائمة.طول = List.length` gives `ق.طول` for a list `ق`.

Names that programs often define themselves (`جمع`, `حجم`, `هوية`…) are left free on purpose.
-/
open Lean Elab Command

namespace AlBurhan

def libraryNames : String := "
-- أصناف
موناد = Monad
دالي = Functor
تطبيقي = Applicative
بديل_فاشل = Alternative
موناد_قانوني = LawfulMonad
رفع_موناد = MonadLift
موناد_حالة = MonadState
موناد_استثناء = MonadExcept
تمثيل = Repr
إلى_نص = ToString
مسكون = Inhabited
غير_خال = Nonempty
قابل_للبت = Decidable
مساواة_قابلة_للبت = DecidableEq
مساواة_منطقية = BEq
مساواة_منطقية_قانونية = LawfulBEq
قابل_للتجزئة = Hashable
ترتيب_حسابي = Ord
صنف_الجمع = Add
صنف_الطرح = Sub
صنف_الضرب = Mul
صنف_القسمة = Div
صنف_الباقي = Mod
صنف_السالب = Neg
صنف_القوة = Pow
صنف_الوصل = Append
صنف_الأصغر = LT
صنف_الأصغر_أو_يساوي = LE
صنف_الجمع_المتباين = HAdd
صنف_الضرب_المتباين = HMul
صنف_العدد_الحرفي = OfNat
صنف_الفهرسة = GetElem
صنف_الانتماء = Membership
صنف_الحلقة = ForIn
إكراه = Coe
إكراه_إلى_دالة = CoeFun
إكراه_إلى_نوع = CoeSort
مؤسس_جيدا = WellFounded
صنف_التأسيس = WellFoundedRelation
-- أنواع
مصفوفة = Array
متجه = Vector
منته = Fin
متجه_بتات = BitVec
زوج_مرتب = Prod
اتحاد = Sum
زوج_معتمد = Sigma
نوع_جزئي = Subtype
نوع_القسمة = Quotient
نوع_الخارج = Quot
تكافؤ_معين = Setoid
نتيجة = Except
حساب_مؤجل = Thunk
مهمة = Task
نوع_فارغ = Empty
موناد_الحالة = StateM
ناقل_الحالة = StateT
موناد_القارئ = ReaderM
ناقل_القارئ = ReaderT
ناقل_الاستثناء = ExceptT
ناقل_الاختياري = OptionT
موناد_الهوية = Id
مرجع = IO.Ref
خريطة_تجزئة = Std.HashMap
مجموعة_تجزئة = Std.HashSet
-- قضايا
عطف = And
فصل = Or
نفي = Not
تكافؤ = Iff
تساو = Eq
وجود = Exists
صدق = True
كذب = False
تساو_متباين = HEq
-- دوال ومبرهنات
خالص = pure
ارم = throw
افتراضي = default
خطأ_مستخدم = IO.userError
اطبع_سطرا = IO.println
اطبع_بلا_سطر = IO.print
اطبع_خطأ = IO.eprintln
مرجع_جديد = IO.mkRef
اقرأ_الحالة = get
اكتب_الحالة = set
عدل_الحالة = modify
اقرأ_البيئة = read
مهمة.ابدأ = Task.spawn
انعكاس = rfl
تناقض_مع = absurd
بالفحص = of_decide_eq_true
الثالث_المرفوع = Classical.em
اختر_شاهدا = Classical.choose
خاصية_الشاهد = Classical.choose_spec
امتدادية_الدوال = funext
امتدادية_القضايا = propext
تركيب = Function.comp
-- أعضاء الأنواع
عدد.صفر = Nat.zero
عدد.التالي = Nat.succ
عدد.السابق = Nat.pred
قائمة.فارغة = List.nil
قائمة.زد = List.cons
قائمة.طول = List.length
قائمة.حول = List.map
قائمة.رشح = List.filter
قائمة.اطو = List.foldl
قائمة.اطو_يمينا = List.foldr
قائمة.اعكس = List.reverse
قائمة.ذيل = List.tail
قائمة.خذ_أول = List.take
قائمة.أسقط = List.drop
قائمة.يحوي = List.contains
قائمة.زاوج = List.zip
قائمة.مدى = List.range
قائمة.لكل_عنصر = List.forM
اختياري.بعض = Option.some
اختياري.لاشيء = Option.none
اختياري.وإلا_فهو = Option.getD
مصفوفة.حجم = Array.size
مصفوفة.ادفع = Array.push
مصفوفة.حول = Array.map
مصفوفة.اطو = Array.foldl
مصفوفة.إلى_قائمة = Array.toList
نص.طول = String.length
نص.ألحق = String.append
نص.قسم_عند = String.splitOn
نص.إلى_عدد؟ = String.toNat?
نتيجة.سليم = Except.ok
نتيجة.خلل = Except.error
اتحاد.يسار = Sum.inl
اتحاد.يمين = Sum.inr
نوع_جزئي.قيمة = Subtype.val
نوع_جزئي.خاصية = Subtype.property
نوع_القسمة.صنف_عنصر = Quotient.mk
نوع_القسمة.ارفع = Quotient.lift
نوع_القسمة.سلامة = Quotient.sound
مهمة.نتيجتها = Task.get
حساب_مؤجل.قيمته = Thunk.get
عطف.ابن = And.intro
عطف.يسار = And.left
عطف.يمين = And.right
فصل.يسار = Or.inl
فصل.يمين = Or.inr
فصل.احذف = Or.elim
تكافؤ.ابن = Iff.intro
تكافؤ.ذهابا = Iff.mp
تكافؤ.إيابا = Iff.mpr
تساو.اعكسه = Eq.symm
تساو.ثم = Eq.trans
وجود.ابن = Exists.intro
كذب.احذف = False.elim
صدق.ابن = True.intro
"

run_cmd
  for (a, w) in Engine.entries libraryNames do
    let parts (s : String) := (s.splitOn ".").foldl Name.str Name.anonymous
    -- `pure` is itself an alias, of `Pure.pure`
    let target ← resolveGlobalConstNoOverloadCore (parts w)
    let names : List Name := match parts a, target with
      | .str (.str .anonymous p) q, .str t _ =>
        -- `قائمة` is a notation, so only `List.طول` is needed (`قائمة.طول` reads as `List.طول`)
        if (Engine.typeTable[p]?).isSome then [.str t q] else [.str t q, parts a]
      | n, _ => [n]
    if names.any (·.isAtomic) && isProtected (← getEnv) target then
      throwError "{target} is protected: its alias needs two parts"
    for n in names do modifyEnv (addAlias · n target)

/-! `some 3` is shown as it is written in AlBurhan. -/

@[app_unexpander Option.some] def showSome : PrettyPrinter.Unexpander
  | `($_ $x) => `(بعض $x)
  | _ => throw ()
@[app_unexpander Option.none] def showNone : PrettyPrinter.Unexpander
  | `($_) => `(لاشيء)

/-! `true` and `false` are shown, printed and written as AlBurhan writes them: `صحيح` and `خطأ`,
in results (`قيم`), in lists, in `افحص` and in what a program prints. -/

instance (priority := high) showBool : Repr Bool := ⟨fun b _ => if b then "صحيح" else "خطأ"⟩
instance (priority := high) printBool : ToString Bool := ⟨fun b => if b then "صحيح" else "خطأ"⟩
@[app_unexpander Bool.true] def showTrue : PrettyPrinter.Unexpander
  | _ => `(صحيح)
@[app_unexpander Bool.false] def showFalse : PrettyPrinter.Unexpander
  | _ => `(خطأ)

end AlBurhan
