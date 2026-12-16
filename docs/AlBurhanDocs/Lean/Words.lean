import VersoManual
import AlBurhanDocs.Wordmark
import AlBurhanDocs.Lean.Tables

open Verso.Genre Manual
open AlBurhanDocs

#doc (Manual) "كل كلمات Lean ومقابلها العربي" =>
%%%
tag := "lean-words"
file := "lean-words"
%%%

هذه الجداول مصنوعة من ملف اللغة نفسه ([AlBurhan/Words.lean](https://github.com/ArabicComputerScience/Alburhan/blob/main/AlBurhan/Words.lean)): تغيير كلمة هناك يغيرها في اللغة وفي هذه الصفحة معًا. الكلمات التي كانت في {alburhan}[] من قبل (`قيم`، `افحص`، `و`، `أو`، `ليس`، `صحيح`، `خطأ`، `بعض`، `اطبع`…) في {ref "summary"}[ملخص الكلمات].

# الكلمات المحجوزة

لا تصلح أسماءً، كما في Lean. إن احتجت إلى واحدة منها اسمًا فاكتبها بين علامتين: `«مثال»`.

{keywordTable}

# التكتيكات والكلمات التابعة

تُفهم في مكانها فقط، وتبقى حرة أسماءً في غيره.

{tacticTable}

# السمات والخيارات وفئات الصياغة

تُفهم داخل `@[…]` و`سمة` و`اضبط` و`صياغة` وإعدادات التكتيكات فقط.

{leanWordTable}

# أسماء المكتبة

هذه أسماء أخرى لأسماء Lean نفسها، لا تعريفات جديدة: كل مبرهنة عن `Monad` صحيحة عن `موناد`. إن كان للاسم جزآن، مثل `قائمة.طول`، فاكتبه بعد القيمة أيضًا: `ق.طول`.

{libraryNameTable}
