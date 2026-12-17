import VersoManual
import AlBurhanDocs.Wordmark
import AlBurhan
import AlBurhanDocs.Code
import AlBurhanDocs.Lean.Words
import AlBurhanDocs.Lean.Ch01
import AlBurhanDocs.Lean.Ch02
import AlBurhanDocs.Lean.Ch03
import AlBurhanDocs.Lean.Ch04
import AlBurhanDocs.Lean.Ch05
import AlBurhanDocs.Lean.Ch06
import AlBurhanDocs.Lean.Ch07
import AlBurhanDocs.Lean.Ch08
import AlBurhanDocs.Lean.Ch09
import AlBurhanDocs.Lean.Ch10
import AlBurhanDocs.Lean.Ch11
import AlBurhanDocs.Lean.Ch12
import AlBurhanDocs.Lean.Ch13
import AlBurhanDocs.Lean.Ch14
import AlBurhanDocs.Lean.Ch15
import AlBurhanDocs.Lean.Ch16
import AlBurhanDocs.Lean.Ch17
import AlBurhanDocs.Lean.Ch18
import AlBurhanDocs.Lean.Ch19
import AlBurhanDocs.Lean.Ch20
import AlBurhanDocs.Lean.Ch21
import AlBurhanDocs.Lean.Ch22

open Verso.Genre Manual
open AlBurhanDocs

#doc (Manual) "كل قدرات Lean بالعربية" =>
%%%
tag := "lean"
file := "lean"
shortTitle := "قدرات Lean"
%%%

كل ما يُكتب في Lean يُكتب في {alburhan}[] بكلمات عربية: الأصناف والمثيلات، والفضاءات، والأنواع المعتمدة، وكل التكتيكات، والماكرو والبرمجة الفوقية. لكل فصل من [مرجع Lean](https://lean-lang.org/doc/reference/latest/) فصل هنا، ولكل فصل ملف أمثلة في [examples/Lean](https://github.com/ArabicComputerScience/Alburhan/tree/main/examples/Lean) يتحقق منه Lean.

# كيف يعمل هذا؟
%%%
tag := "lean-how"
%%%

لا توجد نسخة عربية من قواعد Lean. يضع {alburhan}[] مكان كل كلمة عربية كلمة Lean التي تقابلها، ثم يقرأ *محلل Lean نفسه* النص، ثم تعود الأسماء والمواضع إلى ما كتبته أنت. لذلك:

* كل صيغة يعرفها Lean يعرفها {alburhan}[]، ومعها الصيغ التي تعرّفها أنت في ملفك.
* الأخطاء والأهداف تظهر عند كلماتك العربية، في أماكنها.
* يمكنك خلط الكلمات العربية واللاتينية في السطر الواحد.

```brhn -keep
صنف محيّي (أ : نوع) حيث
  تحية : أ ← نص

مثيل : محيّي عدد حيث
  تحية ن =: نص!"مرحبا يا {ن}"

قيم محيّي.تحية 5        -- "مرحبا يا 5"

نظرية صفر_زائد (ن : عدد) : 0 + ن = ن =: بواسطة
  استقراء ن مع
  | zero <= بالانعكاس
  | succ ن فرض <= عوض [← Nat.add_assoc، فرض]
```

# كيف نعرف أنه يساوي Lean؟
%%%
tag := "lean-equivalent"
%%%

ثلاثة اختبارات تعمل عند كل تغيير في اللغة:

* [tests/Coverage.lean](https://github.com/ArabicComputerScience/Alburhan/blob/main/tests/Coverage.lean) يسرد كل كلمة في قواعد Lean، ويفشل إن بقيت واحدة بلا مقابل عربي. المستثنى منها مكتوب فيه مع سببه: كلمات لا تُستعمل إلا لبناء مكتبة Lean نفسها، وبدايات لغات صغيرة داخل Lean مثل `json%` و`date(` تُكتب كما هي.
* [tests/RoundTrip.lean](https://github.com/ArabicComputerScience/Alburhan/blob/main/tests/RoundTrip.lean) يأخذ أوامر من مكتبة Lean، ويضع الكلمات العربية مكان كلماتها، ثم يتأكد أن {alburhan}[] يقرأ منها الشجرة نفسها التي يقرؤها Lean.
* [tests/Examples.lean](https://github.com/ArabicComputerScience/Alburhan/blob/main/tests/Examples.lean) يتأكد أن لكل كلمة في الجداول مثالًا في `examples/Lean`، وإلا فسبب مكتوب.

# كلمات معناها من مكانها
%%%
tag := "lean-context"
%%%

* `نوع` في أول الأمر تعريف نوع جديد (`inductive`)، وفي غيره نوع الأنواع (`Type`): `(أ : نوع)`.
* `ليكن س =: …` تعريف محلي (`let`)، و`ليكن س ح` في البرهان إدخال (`intro`). ويمكنك أن تكتب `أدخل س ح`.
* `لكل س في ق` حلقة (`for`)، و`لكل س : عدد، …` عبارة (`∀`).
* `بسط` وحدها تبسط الهدف والفروض معًا (`simp_all`)، و`بسط [ح]` و`بسط فقط [ح]` و`تبسيط` هي `simp`.
* `بالاستقراء ن` تبرهن الحالات وحدها، ومع `مع` أو `بتعميم` تصير `induction` وتكتب أنت الحالات.
* `<=` بعد `دالة` أو بعد `|` سهم (`=>`)، وفي غيرهما «أصغر من أو يساوي». وفي أمر `نوع` و`بنية` و`صنف` هي مقارنة دائمًا.
* `؟` بعد اسم التكتيك تطلب اقتراحًا: `تبسيط؟`، `بالضبط؟`.

# ما يبقى بالإنجليزية
%%%
tag := "lean-english"
%%%

* سطر `import` في أول الملف: يقرؤه Lean قبل أن يحمّل {alburhan}[]. كاتب يضيف `import AlBurhan` وحده.
* أسماء المكتبة التي ليس لها مقابل بعد، مثل `Nat.add_comm`. يمكنك أن تعطيها اسمًا عربيًا: `اختصار جمع_إبدالي := @Nat.add_comm`.
* أسماء الحالات في الأنواع المعرّفة في Lean، مثل `zero` و`succ` و`inl` بعد `استقراء … مع`.
* شرح الأخطاء الذي يكتبه Lean.

{include 1 AlBurhanDocs.Lean.Words}

{include 1 AlBurhanDocs.Lean.Ch01}

{include 1 AlBurhanDocs.Lean.Ch02}

{include 1 AlBurhanDocs.Lean.Ch03}

{include 1 AlBurhanDocs.Lean.Ch04}

{include 1 AlBurhanDocs.Lean.Ch05}

{include 1 AlBurhanDocs.Lean.Ch06}

{include 1 AlBurhanDocs.Lean.Ch07}

{include 1 AlBurhanDocs.Lean.Ch08}

{include 1 AlBurhanDocs.Lean.Ch09}

{include 1 AlBurhanDocs.Lean.Ch10}

{include 1 AlBurhanDocs.Lean.Ch11}

{include 1 AlBurhanDocs.Lean.Ch12}

{include 1 AlBurhanDocs.Lean.Ch13}

{include 1 AlBurhanDocs.Lean.Ch14}

{include 1 AlBurhanDocs.Lean.Ch15}

{include 1 AlBurhanDocs.Lean.Ch16}

{include 1 AlBurhanDocs.Lean.Ch17}

{include 1 AlBurhanDocs.Lean.Ch18}

{include 1 AlBurhanDocs.Lean.Ch19}

{include 1 AlBurhanDocs.Lean.Ch20}

{include 1 AlBurhanDocs.Lean.Ch21}

{include 1 AlBurhanDocs.Lean.Ch22}
