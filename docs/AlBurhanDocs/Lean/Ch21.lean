import VersoManual
import AlBurhan
import AlBurhanDocs.Code
import Lean
import Std.WP

-- Made from examples/Lean/21-Inspecting.brhn: the same code, checked here again by Lean.

open Verso.Genre Manual
open AlBurhanDocs

set_option verso.code.warnLineLength 110

#doc (Manual) "سؤال Lean" =>
%%%
tag := "lean-inspecting"
file := "lean-inspecting"
%%%

أوامر تسأل Lean عن تعريف أو تتحقق من رسالة. لا تغير شيئًا في برنامجك.

_In the Lean reference: Interacting with Lean. The whole file: [examples/Lean/21-Inspecting.brhn](https://github.com/ArabicComputerScience/Alburhan/blob/main/examples/Lean/21-Inspecting.brhn)._

```brhn -show
namespace LeanChapter21
```

```brhn
افتح Lean Meta
```

# ما هذا؟

```brhn
عرف مربع : عدد ← عدد
  | ن <= ن * ن
#guard_msgs (drop info) in
اعرض المعادلات مربع
#guard_msgs (drop info) in
اعرض معادلات مربع
#guard_msgs (drop info) in
إصدار
#guard_msgs (drop info) in
أين
#guard_msgs (drop info) in
مسار_الاستيراد Nat.add_comm
#guard_msgs (drop info) in
وحدات_مهجورة
#guard_msgs (drop info) in
قس_الوقت مثال : 2 + 2 = 4 =: rfl
#guard_msgs (drop info) in
بالتصدير افحص مربع
#guard_msgs (drop info) in
مفتاح_شجرة_التمييز (∀ أ ب : عدد، أ + ب = ب + أ)
#guard_msgs (drop info) in
مفتاح_تمييز_التبسيط Nat.add_comm
#guard_msgs (drop info) in
أشجار_المعلومات في
افحص مربع
```

# اختبار بلا برهان

```brhn
تحقق_التعبير مربع 3 =~ مربع 3
افحص_التكتيك (1 + 1 = 2 ∧ صدق) ~> صدق بواسطة تبسيط
افحص_فشل_التكتيك (1 = 2) بواسطة بالانعكاس
افحص_التبسيط (مربع 3 + 0) ~> مربع 3
افحص_التبسيط (مربع 3) !~>
```

# الرسائل المنتظرة

```brhn
/-- info: 9 -/
تحقق_الرسائل في
قيم! مربع 3
تحقق_الرسائل (بإسقاط معلومة) في
قيم! مربع 3
تحقق_الرسائل (بإسقاط تحذير) في
مثال : 1 = 2 =: مؤجل
تحقق_الرسائل (بإسقاط خلل) في
مثال : 1 = 2 =: rfl
تحقق_الرسائل (بإسقاط الكل) في
مثال : 1 = 2 =: rfl
/-- info: 9 -/
تحقق_الرسائل (بالفحص_فقط معلومة، بتمرير خلل) في
قيم! مربع 3
/--
info:   9
-/
تحقق_الرسائل (المسافات =: متراخ) في
قيم! مربع 3
/-- info: 9 -/
تحقق_الرسائل (المسافات =: موحد، الترتيب =: بالفرز) في
قيم! مربع 3
/-- info: 9 -/
تحقق_الرسائل (المسافات =: بحرفه، الترتيب =: بحرفه) في
قيم! مربع 3
/-- 9 -/
تحقق_الرسائل (جزء_من =: صحيح) في
قيم! مربع 3
/--
@ +1:0...4
info: 9
-/
تحقق_الرسائل (المواضع =: صحيح) في
قيم! مربع 3
```

# ماذا في الملف وماذا ليس فيه

```brhn
أكد_عدم_وجود Mathlib.Nothing
أكد_عدم_استيراد Mathlib.Nothing
#guard_msgs (drop all) in
افحص_التأكيدات
```

# مراجعة قواعد اطحن

```brhn
مسلمة مربع_موجب (س : عدد) : مربع س > 0 ← س > 0
سمة [اطحن →] مربع_موجب
راجع_قواعد_اطحن skip مربع_موجب
#guard_msgs (drop info) in
راجع_قواعد_اطحن inspect مربع_موجب
معلم_اطحن "2026-12-15"
```

# إعادة برهان، وفك الحدود

```brhn
نظرية صفر_جمع (ن : عدد) : 0 + ن = ن =: بواسطة تبسيط
كرر_البرهان صفر_جمع بواسطة بالحساب
مقطع
فك_الحدود
مثال : (List.range 300).length = 300 =: بواسطة تبسيط
نهاية
```

# الصفحات المتفاعلة (widgets)

```brhn
@[widget_module] عرف مرحبا_بالزائر : Widget.Module حيث
  javascript =: "import * as React from 'react';
export default function(props) { return React.createElement('p', {}, 'مرحبا ' + props.name) }"
أداة_عرض مرحبا_بالزائر مع json% { name: "سلمى" }
ألواح_العرض [محلي مرحبا_بالزائر مع json% { name: "سلمى" }]
```

# لغة C

```brhn
@[خارجي "lean_nat_gcd"] عرف قاسم_من_سي (أ ب : @& عدد) : عدد =: Nat.gcd أ ب
#guard_msgs (drop all) in
اختبار_خارجي قاسم_من_سي 12 18
```

# آخر الملف

```
وحدة_مهجورة "هذا الملف مثال فقط" (بما_أن =: "2026-12-15")
اخرج_من_الملف
كل ما بعد هذا السطر لا يقرؤه Lean.
```

```brhn -show
end LeanChapter21
```
