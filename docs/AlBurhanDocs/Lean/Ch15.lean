import VersoManual
import AlBurhan
import AlBurhanDocs.Code

-- Made from examples/Lean/15-IteratorsLinters.brhn: the same code, checked here again by Lean.

open Verso.Genre Manual
open AlBurhanDocs

set_option verso.code.warnLineLength 110

#doc (Manual) "المكررات والفاحصات والتحقق من البراهين" =>
%%%
tag := "lean-iterators"
file := "lean-iterators"
%%%

المكرر ينتج عناصره عند الطلب، والفاحص ينبه إلى ما يبدو خطأ، و`اعرض الموضوعات` يكشف البرهان الناقص.

_In the Lean reference: Iterators, Linters, Validating Proofs. The whole file: [examples/Lean/15-IteratorsLinters.brhn](https://github.com/ArabicComputerScience/Alburhan/blob/main/examples/Lean/15-IteratorsLinters.brhn)._

```brhn -show
namespace LeanChapter15
```

# المكررات: سلسلة تُنتج عند الطلب

```brhn
تحقق ([1، 2، 3، 4].iter.map (· * 10)).toList == [10، 20، 30، 40]
تحقق ([1، 2، 3، 4، 5].iter.filter (· % 2 == 1)).toList == [1، 3، 5]
عرف مجموع_المكرر : عدد =: Id.run افعل
  متغير م =: 0
  لكل س في [5، 6، 7].iter افعل
    م =: م + س
  أرجع م
تحقق مجموع_المكرر == 18
```

# صنف الفهرسة: `س[ف]` لأنواعنا

```brhn
بنية لوح حيث
  خلايا : مصفوفة عدد
مثيل : صنف_الفهرسة لوح عدد عدد (دالة ل ف <= ف < ل.خلايا.size) حيث
  getElem ل ف ح =: ل.خلايا[ف]
تحقق (لوح.mk #[4، 5])[1]'(بواسطة قرر) == 5
```

# صنف الحلقة: `لكل … في` لأنواعنا

```brhn
بنية عد_تنازلي حيث
  من_أين : عدد
مثيل : صنف_الحلقة Id عد_تنازلي عدد حيث
  forIn ع أولي خطوة =: forIn (قائمة.مدى ع.من_أين).reverse أولي خطوة
عرف تنازل : قائمة عدد =: Id.run افعل
  متغير ن =: []
  لكل س في عد_تنازلي.mk 3 افعل ن =: ن ++ [س]
  أرجع ن
تحقق تنازل == [2، 1، 0]
```

# الفاحصات

```brhn
اضبط فاحص.متغيرات_غير_مستعملة خطأ في
عرف ثابتة (س : عدد) : عدد =: 0
```

# هل البرهان كامل؟

```brhn
نظرية كامل : 2 + 2 = 4 =: rfl

#guard_msgs (drop info) in
اعرض الموضوعات كامل

#guard_msgs (drop warning) in
نظرية ناقص : 2 + 2 = 4 =: مؤجل               -- `مؤجل` يترك تحذيراً
#guard_msgs (drop info) in
اعرض الموضوعات ناقص                          -- يظهر فيها sorryAx
```

# عائلات من المبرهنات: `متبادل` و`تلميح_توحيد`

```brhn
متبادل
نظرية أزوج (ن : عدد) : (2 * ن) % 2 = 0 =: بواسطة بالحساب
نظرية أفرد (ن : عدد) : (2 * ن + 1) % 2 = 1 =: بواسطة بالحساب
نهاية
```

```brhn -show
end LeanChapter15
```
