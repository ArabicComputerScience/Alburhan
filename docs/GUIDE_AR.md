<!-- Generated from GUIDE_AR.source.md by Katib's scripts/rtl-doc.ts: edit that file, then run it again. -->
<div dir="rtl">

# دليل البرهان: كيف تكتب برامجك وبراهينك بالعربية

«البرهان» لغة برمجة عربية. تكتب بها الحسابات والدوال والبرامج، وتبرهن بها على صحة ما تكتب. هي مبنية على Lean 4: كل كلمة عربية فيها تتحول إلى كلمة Lean، ولذلك يتحقق Lean من كل سطر تكتبه، ومن كل برهان.

يشرح هذا الدليل اللغة خطوة خطوة. كل مثال فيه صحيح ويعمل كما هو، والنتيجة مكتوبة بجانبه بعد <code><span dir="ltr">--</span></code>.

## المحتويات

1. [البداية](#1-البداية)
2. [الحساب: `احسب`](#2-الحساب-احسب)
3. [التعريف: `عرف`](#3-التعريف-عرف)
4. [الدوال](#4-الدوال)
5. [الشروط والمنطق](#5-الشروط-والمنطق)
6. [القوائم](#6-القوائم)
7. [التعريف بالحالات والعودية](#7-التعريف-بالحالات-والعودية)
8. [أنواع جديدة: `نوع` و`بنية`](#8-أنواع-جديدة-نوع-وبنية)
9. [الأسهم وأنواع الدوال](#9-الأسهم-وأنواع-الدوال)
10. [البرامج: `افعل` و`نفذ`](#10-البرامج-افعل-ونفذ)
11. [البراهين: `مبرهنة`](#11-البراهين-مبرهنة)
12. [كتابة الرموز بلوحة المفاتيح](#12-كتابة-الرموز-بلوحة-المفاتيح)
13. [أخطاء شائعة](#13-أخطاء-شائعة)
14. [ملخص الكلمات](#14-ملخص-الكلمات)

## 1. البداية

### في كاتب

«كاتب» هو محرر البرهان، يكتب من اليمين إلى اليسار.

1. افتح كاتب، واختر «فتح مجلد…» (أو Ctrl+O).
2. افتح مجلد البرهان، أو أي مشروع فيه ملفات <code>.<span dir="ltr">brhn</span></code>.
3. افتح ملفًا من <code><span dir="ltr">examples</span></code>، أو أنشئ ملفًا جديدًا.

يتحقق كاتب من الملف وأنت تكتب: تظهر النتائج والأخطاء في لوحة «الأهداف والرسائل»، ويظهر الهدف الحالي للبرهان حيث يقف المؤشر.

### اتجاه السطر في كاتب

يُقرأ السطر من اليمين إلى اليسار، أما العمليات فتُقرأ من اليسار إلى اليمين كما في الرياضيات والإنجليزية. في السطر:

<pre dir="rtl"><code>عرف جمع (س ص : عدد) : عدد <span dir="ltr">:=</span> <span dir="ltr"><span dir="rtl">س</span> + <span dir="rtl">ص</span></span></code></pre>

تُقرأ <code>عرف جمع (س ص : عدد) : عدد <span dir="ltr">:=</span></code> من اليمين، ثم <code><span dir="ltr"><span dir="rtl">س</span> + <span dir="rtl">ص</span></span></code> من اليسار: `س` على اليسار و`ص` على اليمين. وكذلك <code><span dir="ltr"><span dir="rtl">العدد</span> &gt; 3</span></code> و<code><span dir="ltr">(<span dir="rtl">ن</span> + 1) * <span dir="rtl">مضروب</span> <span dir="rtl">ن</span></span></code>.

- **عملية:** أسماء وأعداد وأقواس بينها إشارة حساب أو مقارنة أو منطق (<code>+ <span dir="ltr">- * / % ^ = ≠ &lt; &gt; &lt;= &gt;= ∧ ∨ …</span></code>).
- **ما يفصل بين العمليات:** الكلمات (`عرف`، `احسب`، `إذا`، `فإن`…)، و`:`، و<code><span dir="ltr">:=</span></code>، والأسهم (<code>⟵ ← → <span dir="ltr">=&gt;</span> ↤</code>)، والفواصل، و`|`. لذلك يبقى السهم في <code><span dir="ltr"><span dir="rtl">أ</span> = <span dir="rtl">ب</span></span> ⟵ <span dir="ltr"><span dir="rtl">ب</span> = <span dir="rtl">أ</span></span></code> في الوسط، وكل جهة منه تُقرأ من اليسار.
- **معاملات بلا إشارة** تبقى بترتيب السطر: في `احسب جمع 10 20` يكون `10` على اليمين.
- **التعليق** يبقى في آخر السطر.

هذا في العرض فقط: الملف نفسه لا يتغير، ويكتب المؤشر في المكان الذي تراه.

### الملف

ملف البرهان امتداده <code>.<span dir="ltr">brhn</span></code>. يبدأ عادة بهذا السطر:

<pre dir="rtl"><code><span dir="ltr">import AlBurhan</span></code></pre>

في كاتب يمكنك ترك هذا السطر: يضيفه كاتب وحده. أما خارج كاتب (VS Code أو سطر الأوامر) فهو ضروري.

### من سطر الأوامر

في مجلد البرهان:

<div dir="ltr">

```
lake build
lake env lean examples/Examples.brhn
```

</div>

الأمر الأول يبني المكتبة مرة واحدة، والثاني يتحقق من ملف ويطبع نتائجه.

### التعليقات

<pre dir="rtl"><code><span dir="auto">-- تعليق في سطر واحد</span>
<span dir="auto">/- تعليق</span>
<span dir="auto">   في عدة أسطر -/</span></code></pre>

## 2. الحساب: `احسب`

`احسب` (أو `أحسب`، الكتابتان صحيحتان) تحسب قيمة وتعرضها:

<pre dir="rtl"><code>احسب <span dir="ltr">2 + 3</span>          <span dir="ltr">-- 5</span>
احسب <span dir="ltr">10 - 4</span>         <span dir="ltr">-- 6</span>
احسب <span dir="ltr">6 * 7</span>          <span dir="ltr">-- 42</span>
احسب <span dir="ltr">17 / 5</span>         <span dir="ltr">-- 3</span>
احسب <span dir="ltr">17 % 5</span>         <span dir="ltr">-- 2</span>
احسب <span dir="ltr">2 ^ 10</span>         <span dir="ltr">-- 1024</span>
أحسب <span dir="auto">"مرحبا"</span>        <span dir="auto">-- "مرحبا"</span></code></pre>

الأعداد هنا طبيعية (`عدد`): لا كسور ولا أعداد سالبة، فالقسمة `/` تعطي حاصل القسمة الصحيح، و`%` الباقي، و<code><span dir="ltr">3 - 5</span></code> تعطي `0`.

### الأنواع

| البرهان | المعنى | مثال |
|---|---|---|
| `عدد` | عدد طبيعي: 0، 1، 2، … | `5` |
| `عدد_صحيح` | عدد صحيح، يقبل السالب | <code><span dir="ltr">-3</span></code> |
| `عشري` | عدد عشري | `2.5` |
| `نص` | نص | <code><span dir="auto">"سلام"</span></code> |
| `حرف` | حرف واحد | `'ب'` |
| `منطقي` | `صحيح` أو `خطأ` | `صحيح` |
| `قائمة` | قائمة قيم | `[1, 2, 3]` |
| `اختياري` | قيمة أو لا شيء | `بعض 5`، `لا_شيء` |
| `وحدة` | لا قيمة (نتيجة برنامج يطبع فقط) | |
| `إجراء` | برنامج يطبع أو يقرأ | `إجراء وحدة` |
| `عبارة` | قضية رياضية تُبرهن | <code><span dir="ltr">2 + 2 = 4</span></code> |

<pre dir="rtl"><code>احسب (<span dir="ltr">-3</span> : عدد_صحيح) + 1   <span dir="ltr">-- -2</span>
احسب <span dir="ltr">2.5 * 2</span>              <span dir="ltr">-- 5.000000</span></code></pre>

### معرفة النوع: `افحص`

`افحص` تعرض نوع الشيء دون حسابه:

<pre dir="rtl"><code>افحص 5            <span dir="auto">-- 5 : عدد</span>
افحص <span dir="auto">"سلام"</span>       <span dir="auto">-- "سلام" : نص</span>
افحص [1, 2, 3]    <span dir="auto">-- [1, 2, 3] : قائمة عدد</span></code></pre>

## 3. التعريف: `عرف`

`عرف` تعطي اسمًا لقيمة أو لدالة:

<pre dir="rtl"><code>عرف العدد <span dir="ltr">:=</span> 5
عرف التحية : نص <span dir="ltr">:=</span> <span dir="auto">"السلام عليكم"</span>
احسب <span dir="ltr"><span dir="rtl">العدد</span> + 2</span>     <span dir="ltr">-- 7</span>
احسب التحية        <span dir="auto">-- "السلام عليكم"</span></code></pre>

إشارة التعريف تُكتب <code><span dir="ltr">:=</span></code> أو <code><span dir="ltr">=:</span></code>، المعنى واحد:

<pre dir="rtl"><code>عرف ثلاثة <span dir="ltr">=:</span> 3
احسب <span dir="ltr"><span dir="rtl">ثلاثة</span> * 2</span>     <span dir="ltr">-- 6</span></code></pre>

### دالة لها معاملات

تكتب المعاملات بين أقواس مع نوعها، ثم نوع النتيجة:

<pre dir="rtl"><code>عرف مربع (س : عدد) : عدد <span dir="ltr">:=</span> <span dir="ltr"><span dir="rtl">س</span> * <span dir="rtl">س</span></span>
عرف جمع (س ص : عدد) : عدد <span dir="ltr">:=</span> <span dir="ltr"><span dir="rtl">س</span> + <span dir="rtl">ص</span></span>
احسب مربع 5        <span dir="ltr">-- 25</span>
احسب جمع 10 20     <span dir="ltr">-- 30</span>
افحص مربع          <span dir="auto">-- مربع (س : عدد) : عدد</span></code></pre>

تستدعي الدالة باسمها ثم معاملاتها مفصولة بمسافات: `جمع 10 20`. ويمكنك أيضًا الكتابة بأسلوب الرياضيات، بلا مسافة قبل القوس وبفاصلة عربية:

<pre dir="rtl"><code>احسب مربع(5)              <span dir="ltr">-- 25</span>
احسب جمع(10، 20)          <span dir="ltr">-- 30</span>
احسب جمع(3، مربع(2))      <span dir="ltr">-- 7</span></code></pre>

الأقواس تجمع ما بداخلها: <code><span dir="ltr"><span dir="rtl">مربع</span> (2 + 3)</span></code> هي `25`، أما <code><span dir="ltr"><span dir="rtl">مربع</span> 2 + 3</span></code> فهي `7`.

### أسماء بأحرف لاتينية

الأسماء العربية واللاتينية كلاهما مقبول، ويمكن الخلط بينهما:

<pre dir="rtl"><code>عرف القوة (<span dir="ltr">x n</span> : عدد) : عدد <span dir="ltr">:=</span> <span dir="ltr">x ^ n</span>
احسب القوة 2 10    <span dir="ltr">-- 1024</span></code></pre>

## 4. الدوال

### الدالة المجهولة: `دالة`

`دالة` تكتب دالة بلا اسم. السهم <code><span dir="ltr">&lt;=</span></code> يشير من المعاملات إلى النتيجة:

<pre dir="rtl"><code>عرف مضاعف <span dir="ltr">:=</span> دالة (س : عدد) <span dir="ltr">&lt;=</span> <span dir="ltr">2 * <span dir="rtl">س</span></span>
احسب مضاعف 21                         <span dir="ltr">-- 42</span>
احسب (دالة (س ص : عدد) <span dir="ltr">&lt;=</span> <span dir="ltr"><span dir="rtl">س</span> * <span dir="rtl">ص</span></span>) 6 7   <span dir="ltr">-- 42</span></code></pre>

<code><span dir="ltr">&lt;=</span></code> بعد `دالة` أو <code><span dir="ltr">λ</span></code> أو `|` سهم الدالة. وفي غير ذلك هي المقارنة «أصغر أو يساوي» (<code>إذا <span dir="ltr"><span dir="rtl">س</span> &lt;= 5</span> فإن …</code>).

ويمكنك كتابة <code><span dir="ltr">λ</span></code> بدل `دالة`، و<code><span dir="ltr">=&gt;</span></code> أو `↤` بدل <code><span dir="ltr">&lt;=</span></code>:

<pre dir="rtl"><code>احسب (<span dir="ltr">λ</span> س <span dir="ltr">&lt;=</span> <span dir="ltr"><span dir="rtl">س</span> + 1</span>) 4            <span dir="ltr">-- 5</span>
احسب (<span dir="ltr">λ</span> (س ص : عدد) ↤ <span dir="ltr"><span dir="rtl">س</span> * <span dir="rtl">ص</span></span>) 6 7   <span dir="ltr">-- 42</span></code></pre>

### دالة تأخذ دالة

<pre dir="rtl"><code>عرف طبق_مرتين (د : عدد ⟵ عدد) (س : عدد) : عدد <span dir="ltr">:=</span> د (د س)
احسب طبق_مرتين مضاعف 3     <span dir="ltr">-- 12</span></code></pre>

النوع `عدد ⟵ عدد` يعني «دالة تأخذ عددًا وتعطي عددًا» (انظر [الأسهم](#9-الأسهم-وأنواع-الدوال)).

### `ليكن`: اسم مؤقت

`ليكن` تعطي اسمًا يُستعمل في ما بعد الفاصلة المنقوطة `؛` فقط:

<pre dir="rtl"><code>احسب ليكن س <span dir="ltr">:=</span> 3 ؛ <span dir="ltr"><span dir="rtl">س</span> * <span dir="rtl">س</span> + 1</span>       <span dir="ltr">-- 10</span>
احسب ليكن س <span dir="ltr">=:</span> 4 ؛ ليكن ص <span dir="ltr">:=</span> <span dir="ltr"><span dir="rtl">س</span> + 1</span> ؛ <span dir="ltr"><span dir="rtl">س</span> * <span dir="rtl">ص</span></span>   <span dir="ltr">-- 20</span></code></pre>

## 5. الشروط والمنطق

### `إذا … فإن … وإلا …`

<pre dir="rtl"><code>احسب إذا <span dir="ltr"><span dir="rtl">العدد</span> &gt; 3</span> فإن <span dir="auto">"كبير"</span> وإلا <span dir="auto">"صغير"</span>     <span dir="auto">-- "كبير"</span>

عرف القيمة_المطلقة (س : عدد_صحيح) : عدد_صحيح <span dir="ltr">:=</span>
  إذا <span dir="ltr"><span dir="rtl">س</span> &lt; 0</span> فإن <span dir="ltr">-<span dir="rtl">س</span></span> وإلا س
احسب <span dir="ltr"><span dir="rtl">القيمة_المطلقة</span> (-7)</span>                       <span dir="ltr">-- 7</span></code></pre>

الكتابة بلا همزة مقبولة أيضًا: `اذا … فان … والا …`.

### المقارنة

| البرهان | المعنى |
|---|---|
| `=` و `≠` | يساوي، لا يساوي |
| `<` و `>` | أصغر، أكبر |
| <code><span dir="ltr">&lt;=</span></code> و <code><span dir="ltr">&gt;=</span></code> (أو `≤` و `≥`) | أصغر أو يساوي، أكبر أو يساوي |
| <code><span dir="ltr">==</span></code> | يساوي (في الحساب: يعطي `صحيح` أو `خطأ`) |

<code><span dir="ltr">&lt;=</span></code> بعد `دالة` أو <code><span dir="ltr">λ</span></code> أو `|` هي سهم الدالة، لا المقارنة (انظر [الدوال](#4-الدوال)). وإن أردت المقارنة هناك فاكتب `≤`.

### `و` و`أو` و`ليس`

<pre dir="rtl"><code>احسب صحيح و ليس خطأ     <span dir="ltr">-- true</span>
احسب خطأ أو صحيح        <span dir="ltr">-- true</span>
احسب <span dir="ltr">3 &gt; 2 <span dir="rtl">و</span> 5 &gt; 9</span>      <span dir="ltr">-- false</span></code></pre>

النتيجة تُعرض بلغة Lean: <code><span dir="ltr">true</span></code> هي `صحيح`، و<code><span dir="ltr">false</span></code> هي `خطأ`. وتُكتب `أو` أيضًا `او`.

## 6. القوائم

القائمة تُكتب بين معقوفين، وعناصرها مفصولة بفواصل:

<pre dir="rtl"><code>احسب [1, 2, 3]                   <span dir="ltr">-- [1, 2, 3]</span>
احسب من_إلى 1 5                  <span dir="ltr">-- [1, 2, 3, 4, 5]</span>
احسب طول [5, 6, 7]               <span dir="ltr">-- 3</span>
احسب مجموع (من_إلى 1 100)        <span dir="ltr">-- 5050</span>
احسب جداء [1, 2, 3, 4]           <span dir="ltr">-- 24</span>
احسب اعكس [1, 2, 3]              <span dir="ltr">-- [3, 2, 1]</span>
احسب رتب [3, 1, 2]               <span dir="ltr">-- [1, 2, 3]</span>
احسب أكبر [4, 9, 2]              <span dir="ltr">-- 9</span>
احسب حول مضاعف [1, 2, 3]         <span dir="ltr">-- [2, 4, 6]</span>
احسب صف زوجي (من_إلى 1 10)        <span dir="ltr">-- [2, 4, 6, 8, 10]</span>
احسب اطو (دالة (م ع : عدد) <span dir="ltr">&lt;=</span> <span dir="ltr"><span dir="rtl">م</span> + <span dir="rtl">ع</span></span>) 0 [1, 2, 3]   <span dir="ltr">-- 6</span></code></pre>

| الدالة | ما تفعله |
|---|---|
| `طول ق` | عدد عناصر القائمة |
| `مجموع ق` | مجموع عناصرها |
| `جداء ق` | جداء عناصرها |
| `اعكس ق` | القائمة معكوسة |
| `رتب ق` | القائمة مرتبة من الأصغر |
| `أكبر ق` | أكبر عنصر (0 إن كانت فارغة) |
| `حول د ق` | تطبّق الدالة `د` على كل عنصر |
| `صف شرط ق` | تبقي العناصر التي تحقق الشرط |
| `اطو د بداية ق` | تجمع العناصر واحدًا بعد آخر بالدالة `د` |
| `من_إلى أ ب` | القائمة `[أ، …، ب]` |
| `زوجي ن` و`فردي ن` | هل العدد زوجي؟ فردي؟ |
| `نص_من س` | القيمة نصًّا |
| `بالأرقام_العربية ن` | العدد مكتوبًا بالأرقام العربية المشرقية |

<pre dir="rtl"><code>احسب بالأرقام_العربية 2026       <span dir="auto">-- "٢٠٢٦"</span></code></pre>

## 7. التعريف بالحالات والعودية

تعرّف الدالة حالةً حالةً، كل حالة في سطر يبدأ بـ `|`. وتستطيع الدالة أن تستدعي نفسها (العودية):

<pre dir="rtl"><code>عرف مضروب : عدد ⟵ عدد
  | 0 <span dir="ltr">&lt;=</span> 1
  | <span dir="ltr"><span dir="rtl">ن</span> + 1</span> <span dir="ltr">&lt;=</span> <span dir="ltr">(<span dir="rtl">ن</span> + 1) * <span dir="rtl">مضروب</span> <span dir="rtl">ن</span></span>

احسب مضروب 5       <span dir="ltr">-- 120</span></code></pre>

اقرأها هكذا: مضروب 0 هو 1، ومضروب (ن + 1) هو (ن + 1) مضروبًا في مضروب ن.

<pre dir="rtl"><code>عرف فيبوناتشي : عدد ⟵ عدد
  | 0 <span dir="ltr">&lt;=</span> 0
  | 1 <span dir="ltr">&lt;=</span> 1
  | <span dir="ltr"><span dir="rtl">ن</span> + 2</span> <span dir="ltr">&lt;=</span> <span dir="ltr"><span dir="rtl">فيبوناتشي</span> <span dir="rtl">ن</span> + <span dir="rtl">فيبوناتشي</span> (<span dir="rtl">ن</span> + 1)</span>

احسب حول فيبوناتشي (من_إلى 0 10)   <span dir="ltr">-- [0, 1, 1, 2, 3, 5, 8, 13, 21, 34, 55]</span></code></pre>

الحالة `_` تعني «أي قيمة أخرى». ولدالة بمعاملين، افصل بين الأنماط بفاصلة:

<pre dir="rtl"><code>عرف الأصغر : عدد ⟵ عدد ⟵ عدد
  | 0، _ <span dir="ltr">&lt;=</span> 0
  | _، 0 <span dir="ltr">&lt;=</span> 0
  | <span dir="ltr"><span dir="rtl">ن</span> + 1</span>، <span dir="ltr"><span dir="rtl">م</span> + 1</span> <span dir="ltr">&lt;=</span> <span dir="ltr"><span dir="rtl">الأصغر</span> <span dir="rtl">ن</span> <span dir="rtl">م</span> + 1</span>

احسب الأصغر 3 8    <span dir="ltr">-- 3</span></code></pre>

### `حسب … مع`

`حسب` تختار حسب قيمة، داخل تعريف:

<pre dir="rtl"><code>عرف وصف (ن : عدد) : نص <span dir="ltr">:=</span>
  حسب ن مع
  | 0 <span dir="ltr">&lt;=</span> <span dir="auto">"صفر"</span>
  | 1 <span dir="ltr">&lt;=</span> <span dir="auto">"واحد"</span>
  | _ <span dir="ltr">&lt;=</span> <span dir="auto">"كثير"</span>

احسب وصف 1     <span dir="auto">-- "واحد"</span>
احسب وصف 7     <span dir="auto">-- "كثير"</span></code></pre>

## 8. أنواع جديدة: `نوع` و`بنية`

### `نوع`: قيم معدودة

<pre dir="rtl"><code>نوع لون | أحمر | أخضر | أزرق

عرف اسم_اللون : نص ⟵ لون
  | .أحمر <span dir="ltr">&lt;=</span> <span dir="auto">"أحمر"</span>
  | .أخضر <span dir="ltr">&lt;=</span> <span dir="auto">"أخضر"</span>
  | .أزرق <span dir="ltr">&lt;=</span> <span dir="auto">"أزرق"</span>

احسب اسم_اللون لون.أخضر     <span dir="auto">-- "أخضر"</span></code></pre>

النقطة في `.أحمر` تعني «القيمة `أحمر` من النوع المنتظر».

### قيم تحمل بيانات

<pre dir="rtl"><code>نوع شجرة | ورقة | فرع (يسار : شجرة) (قيمة : عدد) (يمين : شجرة)

عرف مجموع_الشجرة : عدد ⟵ شجرة
  | .ورقة <span dir="ltr">&lt;=</span> 0
  | .فرع ي ق م <span dir="ltr">&lt;=</span> <span dir="ltr"><span dir="rtl">مجموع_الشجرة</span> <span dir="rtl">ي</span> + <span dir="rtl">ق</span> + <span dir="rtl">مجموع_الشجرة</span> <span dir="rtl">م</span></span>

احسب مجموع_الشجرة (.فرع (.فرع .ورقة 1 .ورقة) 2 (.فرع .ورقة 3 .ورقة))   <span dir="ltr">-- 6</span></code></pre>

### `بنية`: سجل له حقول

<pre dir="rtl"><code>بنية نقطة حيث (س ص : عدد)

عرف مسافة_مانهاتن (أ : نقطة) : عدد <span dir="ltr">:=</span> <span dir="ltr"><span dir="rtl">أ.س</span> + <span dir="rtl">أ.ص</span></span>
احسب مسافة_مانهاتن ⟨3, 4⟩      <span dir="ltr">-- 7</span>
احسب (⟨1, 2⟩ : نقطة)           <span dir="auto">-- { س := 1, ص := 2 }</span></code></pre>

تُبنى القيمة بـ `⟨…⟩` (اكتبها <code><span dir="ltr">\&lt;</span></code> و<code><span dir="ltr">\&gt;</span></code>)، ويُقرأ الحقل بنقطة: `أ.س`.

## 9. الأسهم وأنواع الدوال

نوع دالة من `عدد` إلى `نص` يُكتب بثلاث طرق، المعنى واحد:

| الكتابة | تُقرأ |
|---|---|
| `نص ⟵ عدد` | من اليمين: تأخذ `عدد` وتعطي `نص` |
| `نص ← عدد` | مثلها |
| `عدد → نص` | كتابة Lean |

القاعدة: `ب ⟵ أ` و`ب ← أ` تعنيان `أ → ب`. ولمعاملين: `نص ⟵ منطقي ⟵ عدد` تعني `عدد → منطقي → نص` (تأخذ عددًا ثم قيمة منطقية، وتعطي نصًّا). أما `عدد ⟵ عدد`، فالجهتان سواء.

<pre dir="rtl"><code>عرف كرر_النص (ن : عدد) (ن_ص : نص) : نص <span dir="ltr">:=</span> <span dir="ltr">String.join (List.replicate</span> ن ن_ص)
افحص كرر_النص       <span dir="auto">-- كرر_النص (ن : عدد) (ن_ص : نص) : نص</span>
<span dir="ltr">example</span> : (نص ⟵ نص ⟵ عدد) = (عدد → نص → نص) <span dir="ltr">:=</span> <span dir="ltr">rfl</span></code></pre>

السطر الأخير مثال من Lean (<code><span dir="ltr">example</span></code>): يتحقق أن الكتابتين نوع واحد.

## 10. البرامج: `افعل` و`نفذ`

البرنامج سلسلة أوامر تُنفّذ بالترتيب. `نفذ` تنفّذ الأوامر المكتوبة تحتها مباشرة، بإزاحة:

<pre dir="rtl"><code>نفذ
  اطبع <span dir="auto">"مرحبا بالعالم!"</span>
  ليكن الاسم <span dir="ltr">:=</span> <span dir="auto">"البرهان"</span>
  اطبع <span dir="ltr">s!</span><span dir="auto">"لغة {الاسم} تعمل!"</span></code></pre>

الناتج:

<div dir="ltr">

```
مرحبا بالعالم!
لغة البرهان تعمل!
```

</div>

<code><span dir="ltr">s!</span><span dir="auto">"…{س}…"</span></code> نص تُوضع فيه قيمة `س` مكان `{س}`.

### برنامج له اسم

`افعل` تبدأ سلسلة أوامر داخل تعريف. نوع البرنامج الذي يطبع فقط هو `إجراء وحدة`:

<pre dir="rtl"><code>عرف رئيسي : إجراء وحدة <span dir="ltr">:=</span> افعل
  متغير المجموع <span dir="ltr">:=</span> 0
  لكل ع في من_إلى 1 5 افعل
    <span dir="ltr"><span dir="rtl">المجموع</span> += <span dir="rtl">ع</span></span>
  اطبع <span dir="ltr">s!</span><span dir="auto">"المجموع = {المجموع}"</span>

  متغير ك <span dir="ltr">:=</span> 1
  بينما <span dir="ltr"><span dir="rtl">ك</span> &lt; 100</span> افعل
    ك <span dir="ltr">:=</span> <span dir="ltr"><span dir="rtl">ك</span> * 2</span>
  اطبع <span dir="ltr">s!</span><span dir="auto">"أول قوة لـ 2 أكبر من 100: {ك}"</span>

  إذا زوجي ك فإن
    اطبع <span dir="auto">"زوجي"</span>
  وإلا
    اطبع <span dir="auto">"فردي"</span>

  كرر 2 مرات افعل
    اطبع <span dir="auto">"تكرار"</span>

احسب رئيسي</code></pre>

الناتج:

<div dir="ltr">

```
المجموع = 15
أول قوة لـ 2 أكبر من 100: 128
زوجي
تكرار
تكرار
```

</div>

### أوامر البرنامج

| البرهان | المعنى |
|---|---|
| `اطبع ق` | يطبع القيمة في سطر |
| <code>ليكن س <span dir="ltr">:=</span> ق</code> | اسم ثابت |
| <code>متغير س <span dir="ltr">:=</span> ق</code> | اسم يمكن تغيير قيمته |
| <code>س <span dir="ltr">:=</span> ق</code> | يغيّر قيمة المتغير |
| <code><span dir="ltr"><span dir="rtl">س</span> += <span dir="rtl">ق</span></span></code> | يزيد المتغير بمقدار `ق` |
| `لكل س في ق افعل` | يكرر الأوامر المزاحة لكل عنصر من القائمة |
| `بينما شرط افعل` | يكرر ما دام الشرط صحيحًا |
| `كرر ن مرات افعل` | يكرر `ن` مرة |
| `إذا شرط فإن … وإلا …` | يختار بين أمرين (`وإلا` اختيارية) |
| `ليكن س → إجراء` | ينفّذ إجراء ويسمّي نتيجته |
| `أرجع ق` | يُنهي البرنامج بالقيمة `ق` |

### برنامج يعطي قيمة

<pre dir="rtl"><code>عرف مجموع_المربعات (ن : عدد) : عدد <span dir="ltr">:=</span> <span dir="ltr">Id.run</span> (افعل
  متغير م <span dir="ltr">:=</span> 0
  لكل ع في من_إلى 1 ن افعل
    <span dir="ltr"><span dir="rtl">م</span> += <span dir="rtl">ع</span> * <span dir="rtl">ع</span></span>
  أرجع م)

احسب مجموع_المربعات 3    <span dir="ltr">-- 14</span></code></pre>

<code><span dir="ltr">Id.run</span></code> تشغّل البرنامج الذي لا يطبع شيئًا وتعطي قيمته.

### قراءة ما يكتبه المستخدم

`اقرأ_سطرا` تقرأ سطرًا يكتبه المستخدم. تعمل عند تشغيل البرنامج من سطر الأوامر، لأن المحرر لا يكتب شيئًا للبرنامج:

<pre dir="rtl"><code>عرف حوار : إجراء وحدة <span dir="ltr">:=</span> افعل
  اطبع <span dir="auto">"ما اسمك؟"</span>
  ليكن الاسم → اقرأ_سطرا
  اطبع <span dir="ltr">s!</span><span dir="auto">"أهلًا يا {الاسم}"</span></code></pre>

## 11. البراهين: `مبرهنة`

تكتب العبارة التي تريد إثباتها، ثم `البرهان`، ثم خطوات البرهان (التكتيكات)، كل خطوة في سطر مزاح:

<pre dir="rtl"><code>مبرهنة جمع_بسيط : <span dir="ltr">2 + 2 = 4</span> البرهان
  بالانعكاس</code></pre>

إذا قبل Lean البرهان فلا تظهر رسالة. وإن كان ناقصًا أو خاطئًا ظهر خطأ، وفي كاتب تظهر الأهداف التي بقيت.

### الخطوات (التكتيكات)

| البرهان | ما تفعله |
|---|---|
| `بالانعكاس` | يُنهي هدفًا طرفاه متساويان بالحساب |
| `ليكن س ص …` | يُدخل المتغيرات والفرضيات ويسمّيها |
| `بالضبط ح` | الهدف هو تمامًا `ح` |
| `طبق ح` | يطبّق `ح`، فيبقى إثبات فرضياتها |
| `عوض [ح]` | يعوّض باستعمال المساواة `ح` |
| `بسط` | يبسّط الهدف والفرضيات |
| `بالحساب` | يُنهي هدفًا في الأعداد بالحساب (جمع، طرح، مقارنات) |
| `قرر` | يحسب صحة عبارة يمكن حسابها |
| `خذ ق` | لإثبات «يوجد»: يقدّم `ق` شاهدًا |
| `بالاستقراء ن` | استقراء على `ن`، ثم تبسيط |

### `لكل` و`يوجد`

<pre dir="rtl"><code>مبرهنة صفر_زائد : لكل ن : عدد ، <span dir="ltr">0 + <span dir="rtl">ن</span> = <span dir="rtl">ن</span></span> البرهان
  ليكن ن
  بالاستقراء ن

مبرهنة وجود : يوجد ن : عدد ، <span dir="ltr"><span dir="rtl">ن</span> &gt; 3</span> البرهان
  خذ 4</code></pre>

### الحساب والتعويض

<pre dir="rtl"><code>مبرهنة إبدال (أ ب : عدد) : <span dir="ltr"><span dir="rtl">أ</span> + <span dir="rtl">ب</span> + 0 = <span dir="rtl">ب</span> + <span dir="rtl">أ</span></span> البرهان
  بالحساب

مبرهنة التناظر (أ ب : عدد) : <span dir="ltr"><span dir="rtl">ب</span> = <span dir="rtl">أ</span></span> ⟵ <span dir="ltr"><span dir="rtl">أ</span> = <span dir="rtl">ب</span></span> البرهان
  ليكن ح
  عوض [ح]</code></pre>

في `التناظر`: الفرضية <code><span dir="ltr"><span dir="rtl">أ</span> = <span dir="rtl">ب</span></span></code> تسمّى `ح`، ثم `عوض [ح]` تكتب `ب` مكان `أ`، فيصير الهدف <code><span dir="ltr"><span dir="rtl">ب</span> = <span dir="rtl">ب</span></span></code> ويُغلق.

### الاستلزام

`ب ⟵ أ` بين عبارتين تعني «إذا كان أ فإن ب»:

<pre dir="rtl"><code>مبرهنة الاستلزام : لكل أ ب : عبارة ، ب ⟵ أ ⟵ (ب ⟵ أ) البرهان
  ليكن أ ب ح ف
  طبق ح
  بالضبط ف</code></pre>

`ح` هي «إذا أ فإن ب»، و`ف` هي «أ». `طبق ح` تجعل الهدف `أ`، و`بالضبط ف` تُنهيه.

### البرهان على دوالك

<pre dir="rtl"><code>مبرهنة مضروب_ثلاثة : <span dir="ltr"><span dir="rtl">مضروب</span> 3 = 6</span> البرهان
  قرر

مبرهنة مربع_اثنين : <span dir="ltr"><span dir="rtl">مربع</span> 2 = 4</span> البرهان
  بالانعكاس</code></pre>

### «و» و«أو» في العبارات

`و` و`أو` و`ليس` تعمل على القيم المنطقية (`صحيح` و`خطأ`). أما في العبارات التي تُبرهن، فاستعمل رموز Lean: `∧` (و)، `∨` (أو)، `¬` (ليس)، و`↔` (إذا وفقط إذا):

<pre dir="rtl"><code>مبرهنة عطف : <span dir="ltr">1 &lt; 2 ∧ 2 &lt; 3</span> البرهان
  بالحساب</code></pre>

## 12. كتابة الرموز بلوحة المفاتيح

في كاتب (وفي VS Code مع إضافة Lean) تكتب `\` ثم اسم الرمز، فيتحول. تظهر قائمة بالرموز الممكنة: اختر بالأسهم، ثم Enter أو Tab.

| تكتب | تحصل على |
|---|---|
| <code>\<span dir="ltr">from</span></code> | `⟵` |
| <code>\<span dir="ltr">l</span></code> | `←` |
| <code>\<span dir="ltr">r</span></code> أو <code>\<span dir="ltr">to</span></code> | `→` |
| <code>\<span dir="ltr">mf</span></code> | `↤` |
| <code>\<span dir="ltr">la</span></code> | <code><span dir="ltr">λ</span></code> |
| <code><span dir="ltr">\&lt;</span></code> و <code><span dir="ltr">\&gt;</span></code> | `⟨` و `⟩` |
| <code>\<span dir="ltr">and</span></code> و <code>\<span dir="ltr">or</span></code> و <code>\<span dir="ltr">not</span></code> | `∧` و `∨` و `¬` |
| <code>\<span dir="ltr">le</span></code> و <code>\<span dir="ltr">ge</span></code> و <code>\<span dir="ltr">ne</span></code> | `≤` و `≥` و `≠` |
| <code>\<span dir="ltr">forall</span></code> و <code>\<span dir="ltr">exists</span></code> | `∀` و `∃` |

## 13. أخطاء شائعة

- **الأرقام العربية المشرقية في الشيفرة:** اكتب الأعداد بالأرقام <code><span dir="ltr">0-9</span></code>. الأرقام <code><span dir="ltr"><span dir="rtl">٠</span>-<span dir="rtl">٩</span></span></code> تأتي في النتائج فقط، بـ `بالأرقام_العربية`.
- **مسافة قبل القوس في أسلوب الرياضيات:** `مربع(5)` بلا مسافة. أما `مربع (5)` فاستدعاء عادي، وهو صحيح أيضًا.
- **نسيان الإزاحة:** أوامر `افعل` و`نفذ` و`البرهان` تُكتب في أسطر مزاحة بالمسافات، وكلها بالإزاحة نفسها.
- **الهمزة:** `أحسب`/`احسب`، `إذا`/`اذا`، `فإن`/`فان`، `وإلا`/`والا`، `أو`/`او`، `أرجع`/`ارجع` كلها مقبولة. أما أسماؤك أنت فتُكتب دائمًا بالطريقة نفسها: `أصغر` و`اصغر` اسمان مختلفان، وينبّهك كاتب إن خلطت بينهما.
- **`و` في البراهين:** انظر [«و» و«أو» في العبارات](#و-وأو-في-العبارات).
- **الأعداد الطبيعية لا تنزل تحت الصفر:** <code><span dir="ltr">3 - 5</span></code> في `عدد` تساوي `0`. استعمل `عدد_صحيح` للسالب.
- **<code><span dir="ltr">import AlBurhan</span></code>:** ضروري خارج كاتب.
- **الأسماء بين «» في النتائج:** خارج كاتب قد يعرض Lean الأسماء العربية بين «»، مثل <code>{ «س» <span dir="ltr">:=</span> 1, «ص» <span dir="ltr">:=</span> 2 }</code>. هي الأسماء نفسها، وكاتب يعرضها بلا «».

## 14. ملخص الكلمات

| الكلمة | المعنى | في Lean |
|---|---|---|
| `احسب` / `أحسب` | احسب واعرض | <code><span dir="ltr">#eval</span></code> |
| `افحص` | اعرض النوع | <code><span dir="ltr">#check</span></code> |
| `عرف` | عرّف | <code><span dir="ltr">def</span></code> |
| `دالة` / <code><span dir="ltr">λ</span></code> | دالة مجهولة | <code><span dir="ltr">fun</span></code> |
| `ليكن … ؛` | اسم مؤقت | <code><span dir="ltr">let</span></code> |
| `إذا … فإن … وإلا` | شرط | <code><span dir="ltr">if … then … else</span></code> |
| `حسب … مع` | اختيار حسب الحالة | <code><span dir="ltr">match … with</span></code> |
| `صحيح`، `خطأ` | القيم المنطقية | <code><span dir="ltr">true</span></code>، <code><span dir="ltr">false</span></code> |
| `بعض`، `لا_شيء` | قيمة اختيارية | <code><span dir="ltr">some</span></code>، <code><span dir="ltr">none</span></code> |
| `و`، `أو`، `ليس` | المنطق | <code><span dir="ltr">&amp;&amp;</span></code>، `\|\|`، `!` |
| `لكل … ،` | لكل | `∀` |
| `يوجد … ،` | يوجد | `∃` |
| `نوع` | نوع جديد | <code><span dir="ltr">inductive</span></code> |
| `بنية … حيث` | سجل بحقول | <code><span dir="ltr">structure</span></code> |
| `مبرهنة … البرهان` | مبرهنة وبرهانها | <code><span dir="ltr">theorem … := by</span></code> |
| `افعل` | سلسلة أوامر | <code><span dir="ltr">do</span></code> |
| `نفذ` | نفّذ الآن | <code><span dir="ltr">#eval do</span></code> |
| `اطبع` | اطبع | <code><span dir="ltr">IO.println</span></code> |
| `متغير` | متغير | <code><span dir="ltr">let mut</span></code> |
| `لكل … في … افعل` | حلقة على قائمة | <code><span dir="ltr">for … in … do</span></code> |
| `بينما … افعل` | حلقة بشرط | <code><span dir="ltr">while … do</span></code> |
| `كرر … مرات افعل` | كرر عددًا من المرات | <code><span dir="ltr">for _ in [0:n] do</span></code> |
| `أرجع` / `ارجع` | أرجع قيمة | <code><span dir="ltr">return</span></code> |

للتفاصيل التقنية، ولقائمة الكلمات كاملة، انظر [ALBURHAN_SYNTAX.md](ALBURHAN_SYNTAX.md). وأمثلة أطول في [examples](../examples).

</div>
