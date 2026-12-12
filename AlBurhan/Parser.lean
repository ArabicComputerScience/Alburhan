import Lean
/-!
# محلل الأسماء والأرقام العربية

لا يقبل Lean الحروف العربية في الأسماء (`isIdFirst` في Lean يقبل اللاتينية واليونانية فقط)،
فكان يلزم كتابة `«العدد»` بدل `العدد`. هذا الملف يضيف:

* `AlBurhan.arIdent` : محلل لاسم عربي مثل `العدد` أو `قائمة.طول` (أجزاء مفصولة بنقطة).
* حدّاً (term) لكل اسم عربي، فيصبح `العدد + 1` حدّاً صحيحاً في أي مكان.
* الأعداد تُكتب بالأرقام المعتادة 1 2 3.

الفكرة: نسجّل كل حرف عربي كرمز (token) حتى لا يفشل المرمِّز عند رؤيته،
ثم نقرأ الكلمة كاملة حرفاً حرفاً وننتج عقدة `ident` عادية يفهمها Lean.
-/
open Lean Parser

namespace AlBurhan

/-- حرف عربي يصلح لبداية اسم. -/
def isArLetter (c : Char) : Bool :=
  (0x0621 ≤ c.val && c.val ≤ 0x064A) || (0x0671 ≤ c.val && c.val ≤ 0x06D3)

/-- رقم عربي مشرقي أو فارسي، محوَّلاً إلى الرقم اللاتيني المقابل. -/
def arDigit? (c : Char) : Option Char :=
  if 0x0660 ≤ c.val && c.val ≤ 0x0669 then some (Char.ofNat (c.val.toNat - 0x0660 + 48))
  else if 0x06F0 ≤ c.val && c.val ≤ 0x06F9 then some (Char.ofNat (c.val.toNat - 0x06F0 + 48))
  else none

def isArDigit (c : Char) : Bool := (arDigit? c).isSome

/-- حرف يصلح داخل الاسم: حرف عربي، تشكيل، تطويل، أرقام، `_` أو `'`. -/
def isArRest (c : Char) : Bool :=
  isArLetter c || (0x064B ≤ c.val && c.val ≤ 0x065F) || c.val == 0x0670 || c.val == 0x0640 ||
  isArDigit c || c.isDigit || c == '_' || c == '\''

/-- كلمات من حرف واحد محجوزة (لا تصلح اسماً). -/
def reservedLetters : List String := ["و"]

private def rangeChars (lo hi : Nat) : List String :=
  (List.range (hi - lo + 1)).map fun n => (Char.ofNat (n + lo)).toString

/-- كل حرف عربي يُسجَّل كرمز حتى لا يفشل المُرمِّز (tokenizer) عند رؤيته. -/
def arLetterTokens : List Token := rangeChars 0x0621 0x064A ++ rangeChars 0x0671 0x06D3

def arDigitTokens : List Token := rangeChars 0x0660 0x0669 ++ rangeChars 0x06F0 0x06F9

/-- يقرأ الأجزاء التالية للاسم بعد النقطة: `قائمة.طول`، `س.length`. -/
private partial def readParts (c : ParserContext) (s : ParserState) (acc : Name) :
    ParserState × Name :=
  let i := s.pos
  if c.atEnd i || c.get i != '.' then (s, acc) else
  let j := c.next i
  if c.atEnd j then (s, acc) else
  let ch := c.get j
  if isArLetter ch || isIdFirst ch then
    let s := takeWhileFn (fun x => isArRest x || isIdRest x) c (s.setPos (c.next j))
    readParts c s (.str acc (c.extract j s.pos))
  else (s, acc)

/-- يقرأ اسماً عربياً، ويرفضه إن كان كلمة محجوزة. -/
def arIdentFn : ParserFn := fun c s =>
  let start := s.pos
  if h : c.atEnd start then s.mkEOIError
  else if !isArLetter (c.get' start h) then
    s.mkErrorAt "اسم عربي" start
  else
    let s := takeWhileFn isArRest c (s.next' c start h)
    let word := c.extract start s.pos
    let isKeyword := (c.tokens.find? word).isSome &&
      (word.length > 1 || reservedLetters.contains word)
    if isKeyword then
      s.mkErrorAt s!"اسم (لكن «{word}» كلمة محجوزة)" start
    else
      let (s, n) := readParts c s (.str .anonymous word)
      mkIdResult start none n true c s

/-- يقرأ عدداً بأرقام عربية مثل `١٢٣` وينتج حرفاً عددياً عادياً `123`. -/
def arNumFn : ParserFn := fun c s =>
  let start := s.pos
  if h : c.atEnd start then s.mkEOIError
  else if !isArDigit (c.get' start h) then
    s.mkErrorAt "رقم عربي" start
  else
    let s := takeWhileFn isArDigit c s
    let stop := s.pos
    let ascii := (c.extract start stop).map fun ch => (arDigit? ch).getD ch
    let s := whitespace c s
    let info := SourceInfo.original (c.mkEmptySubstringAt start) start
      (c.substring (startPos := stop) (stopPos := s.pos)) stop
    s.pushSyntax (Syntax.mkLit numLitKind ascii info)

def arIdentNoAntiquot : Parser where
  fn   := arIdentFn
  info := { collectTokens := (arLetterTokens ++ ·), firstTokens := .unknown }

def arNumNoAntiquot : Parser where
  fn   := arNumFn
  info := { collectTokens := (arDigitTokens ++ ·), firstTokens := .unknown }

/-- اسم عربي أو لاتيني، مع دعم `$x` داخل الماكرو (ينتج دائماً عقدة `ident`). -/
def arIdent : Parser :=
  withAntiquot (mkAntiquot "ident" identKind) (arIdentNoAntiquot <|> ident)

/-- اسم عربي فقط (لا يقبل اللاتيني)، لتفادي التعارض مع صيغ Lean الأصلية. -/
def arIdentOnly : Parser :=
  withAntiquot (mkAntiquot "ident" identKind) arIdentNoAntiquot

/-- كلمة مفتاحية لا تُقبل إن كانت بداية لاسم أطول:
`أو` في `س أو ص` عملية، أما `أوراق` فاسم. -/
def arSym (sym : String) : Parser :=
  let p := symbol sym
  { p with fn := fun c s =>
      let i := s.pos
      let j : String.Pos.Raw := ⟨i.byteIdx + sym.utf8ByteSize⟩
      if c.extract i j == sym && (c.atEnd j || !isArRest (c.get j)) then p.fn c s
      else s.mkErrorAt s!"'{sym}'" i }

/-! ## المنسِّقات (يحتاجها Lean لطباعة الشفرة) -/
section
open PrettyPrinter
@[combinator_formatter AlBurhan.arSym]
def arSym.formatter (sym : String) : Formatter := Lean.Parser.symbol.formatter sym
@[combinator_parenthesizer AlBurhan.arSym]
def arSym.parenthesizer (sym : String) : Parenthesizer := Lean.Parser.symbol.parenthesizer sym
@[combinator_formatter AlBurhan.arIdentOnly]
def arIdentOnly.formatter : Formatter := Lean.Parser.Term.ident.formatter
@[combinator_parenthesizer AlBurhan.arIdentOnly]
def arIdentOnly.parenthesizer : Parenthesizer := Lean.Parser.Term.ident.parenthesizer
@[combinator_formatter AlBurhan.arIdent]
def arIdent.formatter : Formatter := Lean.Parser.Term.ident.formatter
@[combinator_parenthesizer AlBurhan.arIdent]
def arIdent.parenthesizer : Parenthesizer := Lean.Parser.Term.ident.parenthesizer
@[combinator_formatter AlBurhan.arIdentNoAntiquot]
def arIdentNoAntiquot.formatter : Formatter := Lean.Parser.Term.ident.formatter
@[combinator_parenthesizer AlBurhan.arIdentNoAntiquot]
def arIdentNoAntiquot.parenthesizer : Parenthesizer := Lean.Parser.Term.ident.parenthesizer
@[combinator_formatter AlBurhan.arNumNoAntiquot]
def arNumNoAntiquot.formatter : Formatter := Lean.Parser.Term.num.formatter
@[combinator_parenthesizer AlBurhan.arNumNoAntiquot]
def arNumNoAntiquot.parenthesizer : Parenthesizer := Lean.Parser.Term.num.parenthesizer
end

/-- الاسم العربي حدٌّ (term) عادي: `العدد + 1` يعمل في أي مكان. -/
@[term_parser] def arIdentTerm : Parser := arIdentNoAntiquot


/-- `.أحمر` : اسم بنّاء مختصر (مثل `.red`). ننتج عقدة `dotIdent` الأصلية نفسها
حتى يستنتج Lean النوع من السياق. -/
@[term_parser] def arDotIdent : Parser :=
  leadingNode ``Lean.Parser.Term.dotIdent maxPrec
    ("." >> checkNoWsBefore >> arIdentNoAntiquot)

end AlBurhan
