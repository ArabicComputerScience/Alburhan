import VersoManual
import AlBurhan
import AlBurhanDocs.Code

-- Made from examples/Lean/13-AttributesOptions.brhn: the same code, checked here again by Lean.

open Verso.Genre Manual
open AlBurhanDocs

set_option verso.code.warnLineLength 110

#doc (Manual) "السمات والخيارات وشفرة التنفيذ" =>
%%%
tag := "lean-attributes"
file := "lean-attributes"
%%%

السمة تصف تعريفًا لـ Lean أو للمترجم، والخيار يغيّر سلوك Lean. أسماء السمات والخيارات العربية تُفهم في مكانها فقط، ولا تحجز شيئًا من أسمائك.

_In the Lean reference: Attributes, Options, Run-Time Code. The whole file: [examples/Lean/13-AttributesOptions.brhn](https://github.com/ArabicComputerScience/Alburhan/blob/main/examples/Lean/13-AttributesOptions.brhn)._

```brhn -show
namespace LeanChapter13
```

# السمات

```brhn
@[مضمن] عرف مربع (ن : عدد) : عدد =: ن * ن
@[تبسيط، مختزل] عرف واحد_دائما : عدد =: 1
@[غير_مختزل] عرف مغلق_على_نفسه : عدد =: 7
سمة [تبسيط] مربع
مثال : مربع 3 = 9 =: بواسطة تبسيط

@[توسيعي] بنية نقطة حيث
  (س ص : عدد)
مثال (أ ب : نقطة) (ح : أ.س = ب.س) (خ : أ.ص = ب.ص) : أ = ب =: بواسطة
  وسع
  · بالضبط ح
  · بالضبط خ

@[مهجور مربع (since =: "2026-01-01")] عرف تربيع =: مربع
#guard_msgs (drop warning) in
مثال : عدد =: تربيع 3

@[مطابقة] عرف زوج_صفر (ن : عدد) : عدد × عدد =: (0، ن)
عرف ثاني_الصفر : عدد × عدد → عدد
  | زوج_صفر ن <= ن
  | _ <= 0
تحقق ثاني_الصفر (0، 5) == 5
```

# الخيارات

```brhn
اضبط أقصى_عمق 1000
اضبط ضمني_تلقائي خطأ
مقطع
اضبط اطبع.كل صحيح
#guard_msgs (drop info) in
افحص 1 + 1
نهاية
اضبط أقصى_نبضات 400000 في
مثال : 2 + 2 = 4 =: rfl
اضبط فاحص.متغيرات_غير_مستعملة خطأ في
نظرية غير_مستعمل (س : عدد) : 1 = 1 =: rfl
```

# شفرة التنفيذ

```brhn
-- تنفيذ أسرع لتعريف يسهل البرهان عليه
عرف مجموع_سريع (ن : عدد) : عدد =: ن * (ن + 1) / 2
@[منفذ_بـ مجموع_سريع]
عرف مجموع_بطيء : عدد → عدد
  | 0 <= 0
  | ن + 1 <= (ن + 1) + مجموع_بطيء ن
تحقق مجموع_بطيء 100000 == 5000050000

-- دالة من لغة C
@[خارجي "lean_nat_gcd"]
معتم قاسم_من_سي : @& عدد → @& عدد → عدد

-- قيمة تُحسب مرة واحدة عند بداية البرنامج
-- (لا تُقرأ في الملف نفسه، بل في الملفات التي تستورده)
هيئ جدول : مرجع (قائمة عدد) ← مرجع_جديد [1، 2، 3]
```

# الأسئلة

```brhn
اعرض مربع
اعرض صنف_الجمع
اختزل (دالة س : عدد <= س + 1) 2
افحص_الفشل (1 + "أ")
/-- info: 4 -/
تحقق_الرسائل في
قيم! 2 + 2
```

```brhn -show
end LeanChapter13
```
