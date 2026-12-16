import VersoManual
import AlBurhanDocs.Guide
import AlBurhanDocs.Lean
import AlBurhanDocs.Syntax

open Verso.Genre Manual

#doc (Manual) "البرهان" =>
%%%
shortTitle := "البرهان"
%%%

![شعار البرهان](logo/alburhan-logo.svg)

«البرهان» لغة برمجة عربية مبنية على Lean 4، تكتب بها الحسابات والدوال والبرامج، وتبرهن بها على صحة ما تكتب.

كل مثال في هذا الموقع شيفرة برهان حقيقية: يتحقق منها Lean عند بناء الموقع، فلا يُنشر مثال فيه خطأ.

* {ref "guide"}[دليل البرهان]: اللغة خطوة خطوة، بالأمثلة.
* {ref "lean"}[كل قدرات Lean بالعربية]: الأصناف والتكتيكات والماكرو وكل ما في Lean، فصلًا فصلًا بالأمثلة، وجدول كل الكلمات.
* {ref "syntax"}[Syntax reference]: كل كلمة عربية وما تقابله في Lean (بالإنجليزية).
* الشيفرة: [github.com/ArabicComputerScience/Alburhan](https://github.com/ArabicComputerScience/Alburhan)
* المحرر «كاتب»: [github.com/ArabicComputerScience/Katib](https://github.com/ArabicComputerScience/Katib)

{include 1 AlBurhanDocs.Guide}

{include 1 AlBurhanDocs.Lean}

{include 1 AlBurhanDocs.Syntax}
