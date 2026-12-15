import Std.Data.HashMap
import Lean.Data.Name
/-!
# جدول الكلمات: كل كلمة في قواعد Lean ومقابلها العربي

هذا هو المكان الوحيد الذي تُختار فيه الكلمات. لتغيير كلمة غيّر سطرها هنا.
`tests/Coverage.lean` يفشل إن بقيت كلمة من قواعد Lean بلا مقابل.

Each line is `Arabic word = Lean word`; a line that starts with `--` is a title.
* Several Arabic words may stand for one Lean word; the first one is the one shown in messages.
* A Lean word may take at most four bytes for each Arabic letter (see `Engine.ruler`).
* A few words depend on what follows them (`ليكن`, `لكل`, `نوع`, `بسط`, `بالاستقراء`, `كرر`);
  `AlBurhan/Engine.lean` decides those. Words that are macros of `AlBurhan/Syntax.lean`
  with the same meaning as in Lean (`قيم`, `افحص`, `و`, `أو`, `ليس`, `صحيح`…) are not repeated here.

The tables are text, not lists: Lean's interpreter reads one long string at once, but
looks up thousands of small constants one by one (seconds, each time a file is opened).
The editor Katib reads the same lines to colour the words.
-/
namespace AlBurhan.Engine

/-- Reserved words: like Lean's, they cannot be names (write `«مثال»` for a name). -/
def keywordWords : String := "
-- التعريفات
عرف = def
اختصار = abbrev
مبرهنة = theorem
نظرية = theorem
توطئة = theorem
مثال = example
موضوعة = axiom
مسلمة = axiom
معتم = opaque
نوع = inductive
استقرائي = inductive
استقرائي_مرافق = coinductive
بنية = structure
صنف = class
مثيل = instance
حيث = where
يوسع = extends
اشتق = deriving
متبادل = mutual
البرهان = := by
بواسطة = by
ينتهي_ب = termination_by
يتناقص_ب = decreasing_by
رتيب_ب = monotonicity_by
نقطة_ثابتة_جزئية = partial_fixpoint
نقطة_ثابتة_استقرائية = inductive_fixpoint
نقطة_ثابتة_مرافقة = coinductive_fixpoint

-- صفات التعريف
خاص = private
محمي = protected
عام = public
محلي = local
نطاقي = scoped
جزئي = partial
غير_آمن = unsafe
غير_حسابي = noncomputable
غير_عودي = nonrec
فوقي = meta

-- الملفات والفضاءات والمقاطع
استورد = import
فضاء = namespace
مقطع = section
قسم = section
نهاية = end
افتح = open
باستثناء = hiding
بتسمية = renaming
صدر = export
في = in
لـ = for
متغيرات = variable
كون = universe
أكوان = universe
أدرج = include
استبعد = omit
اضبط = set_option
سمة = attribute
هيئ = initialize
أضف_توثيقا = add_decl_doc
اختم = seal
فك_الختم = unseal
فضاء_ضعيف = with_weak_namespace
بلا_فهرسة = no_index
أكد_عدم_وجود = assert_not_exists
أكد_عدم_استيراد = assert_not_imported
وحدة_مهجورة = deprecated_module
صياغة_مهجورة = deprecated_syntax

-- أوامر السؤال
اعرض = #print
اختزل = #reduce
استنبط = #synth
تحقق = #guard
تحقق_الرسائل = #guard_msgs
تحقق_الذعر = #guard_panic
تحقق_التعبير = #guard_expr
افحص_الفشل = #check_failure
افحص_التكتيك = #check_tactic
افحص_فشل_التكتيك = #check_tactic_failure
افحص_التبسيط = #check_simp
افحص_التأكيدات = #check_assertions
مسار_الاستيراد = #import_path
اخرج_من_الملف = #exit
أين = #where
إصدار = #version
قس_الوقت = #time
أداة_عرض = #widget
وحدات_مهجورة = #show_deprecated_modules
أشجار_المعلومات = #info_trees
مفتاح_شجرة_التمييز = #discr_tree_key
مفتاح_تمييز_التبسيط = #discr_tree_simp_key
بالتصدير = #with_exporting
راجع_قواعد_اطحن = #grind_lint

-- الحدود
دالة = fun
ليكن = let
لدينا = have
أظهر = show
يكفي = suffices
من = from
حسب = match
طابق = match
مع = with
حسب_تعبير = match_expr
ليكن_تعبير = let_expr
يطابق = matches
لا_حالة = nomatch
لا_دالة = nofun
إذا = if
اذا = if
فإن = then
فان = then
وإلا = else
والا = else
إذا_منطقي = bif
يوجد = ∃
عند = at
باستعمال = using
بتعميم = generalizing
بالتسلسل = calc
مؤجل = sorry
فرز = Sort
لدينا_مثيل = haveI
ليكن_مثيل = letI
ليكن_دالة = let_fun
ليكن_مؤخر = let_delayed
ليكن_مؤقت = let_tmp
مثيل_من = inferInstanceAs
أدرج_نصا = include_str
أظهر_الحد = show_term
عدد_حرفي = nat_lit
نوع_من% = type_of%
قيمة_من% = value_of%
بتفصيل = by_elab
أكد! = assert!
أكد_للتنقيح! = debug_assert!
لا_يبلغ! = unreachable!
ذعر! = panic!
تتبع_تصحيح = dbg_trace
تنقيح = idbg
نص! = s!
رسالة! = m!
تنسيق! = f!
ارم_خطأ = throwError
ارم_خطأ_عند = throwErrorAt
ارم_خطأ_مسمى = throwNamedError
ارم_خطأ_مسمى_عند = throwNamedErrorAt
سجل_خطأ_مسمى = logNamedError
سجل_خطأ_مسمى_عند = logNamedErrorAt
سجل_تحذيرا_مسمى = logNamedWarning
سجل_تحذيرا_مسمى_عند = logNamedWarningAt

-- كتلة الأوامر
افعل = do
متغير = let mut
قابل_للتغيير = mut
أرجع = return
ارجع = return
بينما = while
كرر = repeat
حتى = until
توقف = break
واصل = continue
حاول = try
التقط = catch
أخيرا = finally
ما_لم = unless

-- الصياغة والماكرو والتفصيل
صياغة = syntax
ترميز = notation
ماكرو = macro
قواعد_الماكرو = macro_rules
وسطي = infix
وسطي_يساري = infixl
وسطي_يميني = infixr
سابقي = prefix
لاحقي = postfix
فئة_نحوية = declare_syntax_cat
محمول_رابط = binder_predicate
تفصيل = elab
قواعد_التفصيل = elab_rules
نفذ_أمرا = run_cmd
نفذ_تفصيلا = run_elab
نفذ_فوقيا = run_meta
محلل_بادئ = leading_parser
محلل_تابع = trailing_parser
أولوية_قصوى = max_prec
احسب_الأسبقية = eval_prec
احسب_الأولوية = eval_prio
تلميح_توحيد = unif_hint
تهجئة_مستحسنة = recommended_spelling
امتداد_تكتيك = tactic_extension
بديل_تكتيك = tactic_alt
وسم_تكتيك = tactic_tag
اسم_تكتيك = tactic_name
سجل_وسم_تكتيك = register_tactic_tag
سجل_خيارا = register_option
سجل_سمة_تبسيط = register_simp_attr
سجل_سمة_وسم = register_label_attr
سجل_سمة_اطحن = register_grind_attr
سجل_تبسيط_رمزي = register_sym_simp
سجل_تبسيط_رمزي_تعريفي = register_sym_dsimp
سجل_سمة_تبسيط_رمزي = register_sym_simp_attr
سجل_مجموعة_فاحصات = register_linter_set
سجل_شرح_خطأ = register_error_explanation
سجل_تكتيك_حاول؟ = register_try?_tactic
سجل_لقب_محلل = register_parser_alias
إجراء_تبسيط = simproc
إجراء_تبسيط_تعريفي = dsimproc
صرح_إجراء_تبسيط = simproc_decl
صرح_إجراء_تبسيط_تعريفي = dsimproc_decl
إجراء_تبسيط_بالحساب = cbv_simproc
صرح_إجراء_تبسيط_بالحساب = cbv_simproc_decl
قيمة_بالحساب = cbv_eval
نمط_اطحن = grind_pattern
معلم_اطحن = grind_annotated
ناشر_اطحن = grind_propagator
تفصيل_إعدادات = declare_config_elab
تفصيل_إعدادات_أمر = declare_command_config_elab
تفصيل_إعدادات_حد = declare_term_config_elab
تفصيل_إعدادات_أساسية = declare_core_config_elab
ألواح_العرض = show_panel_widgets
اقتراحات_المكتبة = set_library_suggestions
توثيق_فيرسو = docs_to_verso
كرر_البرهان = reprove
اختبار_خارجي = test_extern
فك_الحدود = unlock_limits
بالتحويل = mod_cast
"

/-- Words that Lean reads by their place (tactics, and words such as `only`).
They stay free as names: `أول`, `حالة`, `يمين` may name anything. -/
def tacticWords : String := "
-- الأساسية
طبق = apply
بالضبط = exact
نقح = refine
نقح' = refine'
أدخل = intro
أدخل_الكل = intros
أدخل_بنمط = rintro
بالفرض = assumption
بالانعكاس = rfl
بالانعكاس' = rfl'
طبق_الانعكاس = apply_rfl
بالمساواة = eq_refl
بالتماثل = symm
أشبع_بالتماثل = symm_saturate
عوض = rw
أعد_الكتابة = rewrite
عوض_بالتعريف = erw
عوض_وأنه = rwa
عوض_بالتحويل = rw_mod_cast
خذ = exists
ابن = constructor
يسار = left
يمين = right
افصل_العطف = and_intros
حالات = cases
استقراء = induction
فكك = rcases
احصل = obtain
استقراء_دالة = fun_induction
حالات_دالة = fun_cases
ميز = by_cases
افصل = split
حقن = injection
حقن_الكل = injections
بالتناقض = contradiction
من_الكذب = exfalso
كذب_أو_بالخلف = false_or_by_contra
مستحيل = impossible
عمم = generalize
خصص = specialize
استبدل = subst
استبدل_المتغيرات = subst_vars
استبدل_المساويات = subst_eqs
انشر = unfold
انشر_دلتا = delta
بدل = change
أبدل = replace
امسح = clear
امسح_القيمة = clear_value
رد = revert
سم = rename_i
غير_الاسم = rename
أظهر_الأسماء = expose_names
لدينا' = have'
ليكن' = let'
استخرج_ليكن = extract_lets
ارفع_ليكن = lift_lets
ليكن_إلى_لدينا = let_to_have
وسع = ext
وسع_مرة = ext1
وسع_الدالة = funext
بالتطابق = congr
طبق_مبرهنة_التوسيع = apply_ext_theorem
طبق_فرضا = apply_assumption
طبق_القواعد = apply_rules
حل_بالتراجع = solve_by_elim
بديهي = trivial
كلاسيكي = classical
استنبط_المثيل = infer_instance

-- التبسيط والأتمتة
تبسيط = simp
بسط_الكل = simp_all
بسط_تعريفيا = dsimp
بسط_وأنه = simpa
بسط_حسابيا = simp_arith
بسط_الكل_حسابيا = simp_all_arith
بسط_المطابقة = simp_match
بسط_التأسيس = simp_wf
بالحساب = omega
قرر = decide
قرر_بالمترجم = native_decide
قرر_بالقيمة = decide_cbv
احسب_بالقيمة = cbv
اطحن = grind
اطحن_ترتيبا = grind_order
اطحن_خطيا = grind_linarith
وحد_الطحن = grind_norm
حسابي_صحيح = lia
مستويات_القطع = cutsat
قواعد_غروبنر = grobner
خطي = linarith
حلقي = ring
قرر_البتات = bv_decide
افحص_البتات = bv_check
وحد_البتات = bv_normalize
حساب_البتات = bv_omega
وحد_التحويل = norm_cast
وحد_التحويل_وحده = norm_cast0
ادفع_التحويل = push_cast
بالضبط_بالتحويل = exact_mod_cast
طبق_بالتحويل = apply_mod_cast
بالفرض_بالتحويل = assumption_mod_cast
بالتجميع_والإبدال = ac_rfl
وحد_التجميع = ac_nf
وحد_التجميع_وحده = ac_nf0
تجميعي = ac
اقتراحات = suggestions
جرب_الاقتراحات = try_suggestions
يتناقص = decreasing_tactic
يتناقص_بديهيا = decreasing_trivial
يتناقص_مع = decreasing_with
يتناقص_قبل_الحساب = decreasing_trivial_pre_omega
نظف_التأسيس = clean_wf
حد_الفهرس = get_elem_tactic
حد_الفهرس_بديهيا = get_elem_tactic_trivial
حد_الفهرس_قابل_للتوسيع = get_elem_tactic_extensible
مبرهنة_مساعدة = as_aux_lemma

-- تنظيم البرهان
كل_الأهداف = all_goals
أي_هدف = any_goals
ركز = focus
التالي = next
حالة = case
حالة' = case'
أول = first
حل = solve
مرر = iterate
تجاوز = skip
تم = done
أخفق = fail
أخفق_إن_نجح = fail_if_success
سلم = admit
أوقف = stop
أدر_يسارا = rotate_left
أدر_يمينا = rotate_right
كرر' = repeat'
كرر_مرة' = repeat1'
أظهر_الحالة = trace_state
أثر = trace
نفذ_تكتيكا = run_tac
نم = sleep
بشفافية_كاملة = with_unfolding_all
بلا_نشر = with_unfolding_none
بالقابل_للاختزال = with_reducible
بالمثيلات_القابلة = with_reducible_and_instances
بالضمني = with_implicit
بلا_عزل = unhygienic
تحقق_الهدف = guard_target
تحقق_الفرض = guard_hyp
تحقق_من_التعبير = guard_expr
جرب_الكل = attempt_all
جرب_الكل_معا = attempt_all_par
أول_معا = first_par
نقح_الرفع = refine_lift
نقح_الرفع' = refine_lift'

-- بتحويل (conv)
بتحويل = conv
بتحويل' = conv'
الطرف_الأيسر = lhs
الطرف_الأيمن = rhs
وسيط = arg
وسائط = args
ادخل = enter
تكتيك' = tactic'
نمط = pattern
الشكل_الرأسي = whnf
اختزل_الهدف = reduce
زيتا = zeta
الدالة = fun

-- كلمات تابعة
فقط = only
دافع = motive
بنيويا = structural
عودي = rec
الموضوعات = axioms
المعادلات = equations
معادلات = eqns
متناقص = decreasing
بما_أن = since
أقصى = max
أقصى_غير_محمول = imax
أدنى = min
كلاهما = both
الكل = all
بالفرز = sorted
جزء_من = substring
المعطى = given
بإسقاط = drop
بتمرير = pass
بالفحص_فقط = check
المسافات = whitespace
الترتيب = ordering
متراخ = lax
موحد = normalized
بحرفه = exact
معلومة = info
تحذير = warning
خلل = error
المواضع = positions
بالأنواع = types

-- منطق البرامج (Std.Do)
يتطلب = requires
يضمن = ensures
لا_متغير = invariant
يرمي = throws
أكد_أن = assert
شروط_التحقق = vcgen
شروط_التحقق_القديمة = mvcgen
لا_متغيرات = invariants
إطارات = frames
بتبسيط_الفروض = simplifying_assumptions
ابدأ_المنطق = mstart
أوقف_المنطق = mstop
أدخل_منطقيا = mintro
بالضبط_منطقيا = mexact
حالات_منطقيا = mcases
نقح_منطقيا = mrefine
لدينا_منطقيا = mhave
أبدل_منطقيا = mreplace
خصص_منطقيا = mspecialize
خصص_نقيا = mspecialize_pure
نقي_منطقيا = mpure
أدخل_نقيا = mpure_intro
رد_منطقيا = mrevert
سم_منطقيا = mrename_i
امسح_منطقيا = mclear
ابن_منطقيا = mconstructor
يسار_منطقيا = mleft
يمين_منطقيا = mright
خذ_منطقيا = mexists
من_الكذب_منطقيا = mexfalso
بالفرض_منطقيا = massumption
مواصفة = mspec
مواصفة_بلا_ربط = mspec_no_bind
مواصفة_بلا_تبسيط = mspec_no_simp
إطار = mframe
ضاعف_منطقيا = mdup
اترك_المنطق = mleave
بديهي_الشروط = mvcgen_trivial
بديهي_الشروط_قابل_للتوسيع = mvcgen_trivial_extensible

-- وضع اطحن
أنه = finish
نسخ_المبرهنات = instantiate
أظهر_المساويات = show_eqcs
أظهر_المؤكدات = show_asserted
أظهر_الحالات = show_cases
أظهر_الصادق = show_true
أظهر_الكاذب = show_false
أظهر_الأهداف = show_goals
أظهر_المبرهنات_المحلية = show_local_thms
أظهر_الوضع = show_state
الحالة_التالية = cases_next
استوعب = internalize
استوعب_الكل = internalize_all
اضبط_الإعداد = set_config
استعمل = use
بالخلف = by_contra
اجمع_النماذج = mbtc
"

/-- Names that Lean itself looks up: attributes, options, syntax categories, precedences.
They keep their Lean meaning only in those places. -/
def leanWords : String := "
-- السمات
مختزل = reducible
قابل_للاختزال = reducible
شبه_مختزل = semireducible
غير_مختزل = irreducible
مضمن = inline
مضمن_دائما = always_inline
مضمن_بالماكرو = macro_inline
غير_مضمن = noinline
توسيعي = ext
مثيل_افتراضي = default_instance
مهجور = deprecated
خارجي = extern
منفذ_بـ = implemented_by
تبسيط_المترجم = csimp
مخصص = specialize
محول = coe
مطابقة = match_pattern
معاود = recursor
تفصيل_كحذف = elab_as_elim
تفصيل_بلا_نوع_متوقع = elab_without_expected_type
تطابقي = congr
انعكاسي = refl
تماثلي = symm
مكشوف = expose
باسم_خارجي = export
مهيأ_بـ = init
محلل_حدود = term_parser
مفصل_حدود = term_elab
مفصل_أوامر = command_elab
مفصل_تكتيكات = tactic
عارض = app_unexpander
عكس_التفصيل = app_delab
فاحص = linter
مواصفة_برنامج = spec

-- فئات الصياغة
حد = term
تكتيك = tactic
أمر = command
عنصر_فعل = doElem
معرف = ident
عدد_حر = num
نص_حر = str
حرف_حر = char
اسم_حر = name
عشري_حر = scientific
مستوى = level
أسبقية = prec
أولوية = prio
سمة_نحوية = attr
تكتيكات = tacticSeq
أوامر_فعل = doSeq
اسم = name

-- الأولويات
أولوية_دنيا = low
أولوية_وسطى = mid
أولوية_عليا = high
عادية = default
وسيطة = arg
رأس = lead

-- الخيارات
أقصى_عمق = maxRecDepth
أقصى_نبضات = maxHeartbeats
ضمني_تلقائي = autoImplicit
ضمني_تلقائي_مرن = relaxedAutoImplicit
اطبع.كل = pp.all
اطبع.صريح = pp.explicit
اطبع.ترميز = pp.notation
اطبع.أكوان = pp.universes
اطبع.أسماء_كاملة = pp.fullNames
اطبع.براهين = pp.proofs
فاحص.متغيرات_غير_مستعملة = linter.unusedVariables
فاحص.كل = linter.all
تتبع.بسط.إعادة_كتابة = trace.Meta.Tactic.simp.rewrite
تتبع.استنباط = trace.Meta.synthInstance
استنباط.أقصى_نبضات = synthInstance.maxHeartbeats
استنباط.أقصى_حجم = synthInstance.maxSize
تشخيص = diagnostics
تشخيص.عتبة = diagnostics.threshold

-- معدلات التكتيكات والسمات المتقدمة
أولوية_المثيل = priority
صنف_الصياغة = kind
بلا_نوع_متوقع = without_expected_type
ممحو = erased
قبل = pre
بعد = post
بيتا = beta
زيتا_دلتا = zetaDelta
انشر_المحليات = zeta_delta
إسقاط = proj
مولد = gen
حقني = inj
رمزي = sym
رمز = symbol
مستعمل = usr
معياري = norm
تشاكل = hom
محمول_تشاكل = hom_pred
تطابق_الدوال = funCC
مغلق = ground
تحكم = control
مقراب = telescope
مقراب_السهم = arrow_telescope
أقصى_عمق_للإبراء = maxDischargeDepth
ادفع_البتات = bv_decide_push
وسيط_مهجور = deprecated_arg
مقترح_لـ = suggest_for
إجراء_أوامر = command_code_action
مواصفات_الطرائق_بالتبسيط = method_specs_simp
إجراء_قيمة = sevalproc
مهيئ_التأسيس = wf_preprocess
أكوان_مخرجة = univ_out_params

-- إعدادات التكتيكات
إعدادات = config
أقصى_خطوات = maxSteps
حسابيا = arith
مبرئ = discharger
نواة = kernel
سياقيا = contextual
بالقرار = decide
بالمحليات = locals
انشقاقات = splits
"

/-- The types of AlBurhan: at the head of a longer name they give Lean's name (`عدد.succ` = `Nat.succ`). -/
def typeWords : String := "
عدد = Nat
عدد_صحيح = Int
عشري = Float
نص = String
حرف = Char
منطقي = Bool
قائمة = List
اختياري = Option
وحدة = Unit
إجراء = IO
"

/-- The lines of a table. -/
def entries (table : String) : List (String × String) :=
  (table.splitOn "\n").filterMap fun line =>
    if line.startsWith "--" then none else
    match line.splitOn " = " with
    | [a, w] => some (a, w)
    | _ => none

/-- A map in which the first entry of a word wins. -/
def mapOf (es : List (String × String)) : Std.HashMap String String :=
  es.foldl (fun m (a, b) => m.insertIfNew a b) {}

def allWords : List (String × String) := entries (keywordWords ++ tacticWords ++ leanWords)

-- `initialize`: built once when the library is loaded, not each time a command is read.
initialize wordTable : Std.HashMap String String ← pure (mapOf allWords)
initialize typeTable : Std.HashMap String String ← pure (mapOf (entries typeWords))
/-- From a Lean word to the Arabic word shown in messages. -/
initialize reverseTable : Std.HashMap String String ← pure (mapOf (allWords.map fun (a, b) => (b, a)))

/-- Parts of Lean's syntax whose names belong to Lean: attributes, options, syntax
categories, the settings of a tactic. There a word of the table keeps its Lean spelling.
Everywhere else it is a name that the file is free to use, as in Lean. -/
initialize leanNames : Std.HashSet Lean.Name ← do
  let names := "Attr.simple Command.set_option Term.set_option Tactic.set_option Syntax.cat Command.syntax \
    Command.macroTail Command.elabTail Command.mixfix Command.notation Command.eraseAttr \
    Tactic.optConfig Tactic.configItem Tactic.posConfigItem Tactic.negConfigItem Tactic.valConfigItem \
    Command.openSimple Command.openOnly Command.openHiding Command.openRenaming Command.openScoped \
    Command.namespace Command.end Command.export \
    Syntax.unary Syntax.binary Syntax.nonReserved Term.dynamicQuot Command.namedPrio Command.elab_rules"
  let names := names.splitOn " " |>.map fun n => (n.splitOn ".").foldl Lean.Name.str `Lean.Parser
  pure (Std.HashSet.ofList names)

end AlBurhan.Engine
