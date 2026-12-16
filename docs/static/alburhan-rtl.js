// AlBurhan code laid out as in the Katib editor, for the Verso site.
//
// A page written in Arabic is right to left, and so is all of its code:
// `س + ص` starts with `س` on the right. Only what is itself written from left
// to right keeps its order: the digits of a number (`123`, `-3`) and a Latin
// word (`Nat`). `:=`, `=:` and the arrow `<=` keep their shape; `<` and `>`
// are mirrored, as in Arabic mathematics. A line of English Lean
// (`theorem t (n : Nat) …`) stays left to right. This is the rule of Katib's
// src/editor/bidi.ts.
//
// The browser's own bidi algorithm does the layout: this script only adds
// Unicode isolates (LRI, RLI, FSI ... PDI) around those stretches. They work
// across Verso's token <span>s, and are taken out again when code is copied,
// so copied code is exactly the source.
(function () {
  "use strict";
  var LRI = "⁦", RLI = "⁧", FSI = "⁨", PDI = "⁩";
  var MARKS = /[⁦-⁩]/g;
  var ARABIC = /[؀-ۿݐ-ݿࢠ-ࣿﭐ-﷿ﹰ-﻿]/;
  var LETTER = /\p{L}/u;

  // AlBurhan's words (AlBurhan/Syntax.lean) and Lean's, which are coloured as keywords.
  var KEYWORDS = new Set(("قيم افحص عرف دالة ليكن إذا اذا فإن فان وإلا والا حسب مع نوع بنية حيث " +
    "مبرهنة البرهان افعل نفذ اطبع متغير لكل في بينما كرر مرات أرجع ارجع يوجد خذ " +
    "بالانعكاس بالضبط طبق عوض بسط بالحساب قرر بالاستقراء ليس و أو او " +
    "def theorem lemma example by fun if then else match with do let mut for in while " +
    "return import open namespace section end where structure inductive instance class " +
    "deriving have show from at intro apply exact rw simp omega decide rfl induction cases").split(" "));
  var FUN_START = new Set(["دالة", "λ", "fun", "|"]);
  var NEGATIVE = /(^|[^\p{L}\p{N}_)\]])(-[0-9]+(?:\.[0-9]+)?)/gu;
  var OPEN = "([{⟨⦃";

  // A small tokenizer with the token kinds of Katib's grammar.
  var TOKEN = new RegExp([
    "(--[^\\n]*)",                                    // 1 line comment
    "(/-[\\s\\S]*?-/)",                               // 2 block comment
    "(\"(?:[^\"\\\\]|\\\\.)*\"|'(?:[^'\\\\\\n]|\\\\.)')", // 3 string, char
    "(«[^»]*»)",                                      // 4 quoted name
    "([0-9٠-٩۰-۹]+(?:\\.[0-9]+)?)", // 5 number
    "([\\p{L}_][\\p{L}\\p{M}\\p{N}_!?'₀-ₜ]*(?:\\.[\\p{L}_][\\p{L}\\p{M}\\p{N}_!?']*)*)", // 6 name
    "([:=<>+\\-*/%&|^!?~@$#;.\\\\]+)",                // 7 operator
    "([¬×·←-⇿∀-⋿⌀-⏿■-◿⟀-⟥⟰-⟿⤀-⥿⦇-⧿⨀-⫿]+)", // 8 math sign
    "([,،؛`])",                                       // 9 punctuation
    "([()\\[\\]{}⟨⟩⦃⦄])",                              // 10 bracket
  ].join("|"), "gu");
  var KIND = [null, "comment", "comment", "string", "qname", "number", "name", "op", "math", "punct", "bracket"];

  function tokenize(text, keywordAt) {
    var out = [], m;
    TOKEN.lastIndex = 0;
    while ((m = TOKEN.exec(text))) {
      var k = 1;
      while (m[k] === undefined) k++;
      var t = { from: m.index, to: m.index + m[0].length, text: m[0], kind: KIND[k] };
      if (t.kind === "name" && (KEYWORDS.has(t.text) || keywordAt && keywordAt.has(t.from))) t.kind = "keyword";
      out.push(t);
    }
    return out;
  }
  var isSign = function (t) { return t.kind === "op" || t.kind === "math" || t.kind === "punct"; };
  var strongLtr = function (t) {
    if (ARABIC.test(t.text)) return false;
    if (t.kind === "string") return true;
    return LETTER.test(t.text);
  };

  /** The isolates for a piece of code: [from, to, opening mark]. */
  function isolates(text, keywordAt) {
    var out = [], all = tokenize(text, keywordAt), lineStart = 0, i = 0;
    text.split("\n").forEach(function (line) {
      var lineEnd = lineStart + line.length, toks = [];
      while (i < all.length && all[i].from < lineEnd) {
        var t = all[i];
        if (t.to > lineEnd) { // a token over several lines (a block comment): this line's part
          t = { from: t.from, to: lineEnd, text: text.slice(t.from, lineEnd), kind: t.kind };
          all[i] = { from: lineEnd + 1, to: all[i].to, text: text.slice(lineEnd + 1, all[i].to), kind: all[i].kind };
        } else i++;
        if (t.from < lineStart) continue;
        if (t.kind !== "comment") { toks.push(t); continue; }
        // A comment follows its own letters, or the line when it has none (`-- 6`).
        // After Arabic code `-- true` starts on the right too, and only its text is English.
        var after = /^--\s*/.exec(t.text);
        if (after && !ARABIC.test(t.text) && LETTER.test(t.text) &&
            toks.some(function (u) { return ARABIC.test(u.text); })) {
          out.push([t.from, t.to, RLI], [t.from + after[0].length, t.to, LRI]);
          continue;
        }
        out.push([t.from, t.to, ARABIC.test(t.text) ? FSI : LETTER.test(t.text) ? LRI : RLI]);
        if (ARABIC.test(t.text) || !LETTER.test(t.text)) {
          NEGATIVE.lastIndex = 0;
          for (var m; (m = NEGATIVE.exec(t.text));)
            out.push([t.from + m.index + m[1].length, t.from + m.index + m[0].length, LRI]);
        }
      }
      codeLine(toks, out);
      lineStart = lineEnd + 1;
    });
    return out;
  }

  /** The isolates of one line of code (its tokens, without comments). */
  function codeLine(toks, out) {
    if (!toks.length) return;
    var first = toks[0];
    var arabic = toks.some(function (t) { return ARABIC.test(t.text); });
    var english = first.text !== "|" && toks.some(strongLtr) &&
      (!arabic || first.kind === "keyword" && strongLtr(first));
    if (english) {
      out.push([first.from, toks[toks.length - 1].to, LRI]);
      toks.forEach(function (t) {
        if (ARABIC.test(t.text)) out.push([t.from, t.to, t.kind === "string" ? FSI : RLI]);
      });
      return;
    }
    var expectArrow = false;
    toks.forEach(function (t, k) {
      var arrow = t.text === "=>" || t.text === "<=" && expectArrow;
      if (FUN_START.has(t.text)) expectArrow = true;
      else if (arrow || t.text === "↤") expectArrow = false;
      if (t.kind === "number") {
        // `-3` is one number: a minus right before it, with nothing to subtract from.
        var minus = toks[k - 1], before = toks[k - 2];
        var negative = minus && minus.text === "-" && minus.to === t.from &&
          (!before || before.kind === "keyword" || isSign(before) || OPEN.includes(before.text));
        out.push([negative ? minus.from : t.from, t.to, LRI]);
      } else if (t.kind === "string" && ARABIC.test(t.text)) out.push([t.from, t.to, FSI]);
      else if (strongLtr(t)) out.push([t.from, t.to, LRI]);
      // A sign keeps its shape, except a comparison, which is mirrored like `<`.
      else if (isSign(t) && t.to - t.from > 1 && (arrow || !/[<>]/.test(t.text))) out.push([t.from, t.to, LRI]);
    });
  }

  /** Where Lean's own highlighting has a keyword: every word of AlBurhan's
   *  tables, not only the ones listed above (for code that is not highlighted). */
  function keywordStarts(el) {
    var out = new Set(), at = 0, n;
    var walker = document.createTreeWalker(el, NodeFilter.SHOW_TEXT);
    while ((n = walker.nextNode())) {
      var token = n.parentElement.closest(".token");
      if (token && el.contains(token) && token.classList.contains("keyword")) out.add(at);
      at += n.data.length;
    }
    return out;
  }

  /** Put the marks into the element's text, across its child elements. */
  function apply(el) {
    var text = el.textContent;
    if (!ARABIC.test(text)) {
      // Code with no Arabic in it is left to right as a whole, except a
      // calculation with numbers (`3 - 5`), which follows the Arabic page.
      if (!el.closest("[dir=rtl]")) return;
      if (LETTER.test(text) || !/[0-9]/.test(text)) { el.setAttribute("dir", "ltr"); return; }
    }
    el.setAttribute("dir", "rtl");
    var marks = [];
    isolates(text, keywordStarts(el)).forEach(function (r) {
      marks.push({ at: r[0], mark: r[2], len: r[1] - r[0], open: true });
      marks.push({ at: r[1], mark: PDI, len: r[1] - r[0], open: false });
    });
    // At one position: closings first (inner first), then openings (outer first).
    marks.sort(function (a, b) {
      return a.at - b.at || (a.open - b.open) || (a.open ? b.len - a.len : a.len - b.len);
    });
    var walker = document.createTreeWalker(el, NodeFilter.SHOW_TEXT);
    var nodes = [], n;
    while ((n = walker.nextNode())) nodes.push(n);
    var base = 0, k = 0;
    nodes.forEach(function (node) {
      var len = node.data.length, add = [];
      while (k < marks.length && marks[k].at <= base + len) {
        // A mark at the very end of this node goes into the next one, unless it closes.
        if (marks[k].at === base + len && marks[k].open && node !== nodes[nodes.length - 1]) break;
        add.push(marks[k++]);
      }
      if (add.length) {
        var s = node.data, res = "", p = 0;
        add.forEach(function (m) { res += s.slice(p, m.at - base) + m.mark; p = m.at - base; });
        node.data = res + s.slice(p);
      }
      base += len;
    });
    el.classList.add("alburhan-bidi");
  }

  function setDirection() {
    // Right to left when the page title is mostly Arabic letters.
    var h = document.querySelector("main h1");
    var t = h ? h.textContent : "";
    var ar = (t.match(/[\u0621-\u064A\u0671-\u06D3]/g) || []).length;
    var la = (t.match(/[A-Za-z]/g) || []).length;
    var rtl = ar > la;
    // Only the reading area: Verso's frame (header, table of contents) is laid
    // out for left to right, and stays so.
    document.documentElement.setAttribute("lang", rtl ? "ar" : "en");
    var main = document.querySelector("main");
    if (main) main.setAttribute("dir", rtl ? "rtl" : "ltr");
    // Verso's own heading for the list of sections, in Arabic on an Arabic page.
    if (rtl) document.querySelectorAll("main h2, main h3").forEach(function (h) {
      if (h.textContent.trim() === "Contents") h.textContent = "المحتويات";
    });
  }

  /** Verso shows names as Lean prints them: an Arabic name in «», as in
   *  `«مربع»`. AlBurhan's source has no «» (Katib does not show them
   *  either), so they are taken off; and AlBurhan's Arabic keywords, which
   *  Verso does not know, get Verso's keyword colour. */
  function tidyTokens(code) {
    code.querySelectorAll(".token").forEach(function (t) {
      var s = t.textContent;
      var m = /^«([^»\s]+)»$/.exec(s);
      if (m && ARABIC.test(m[1]) && t.childNodes.length === 1) t.textContent = m[1];
      else if (KEYWORDS.has(s) && ARABIC.test(s)) t.classList.add("keyword");
    });
  }

  function run() {
    setDirection();
    document.querySelectorAll("code.hl.lean").forEach(tidyTokens);
    // An Arabic title in the table of contents, which is laid out left to right.
    document.querySelectorAll("#toc a").forEach(function (link) {
      if (ARABIC.test(link.textContent)) link.setAttribute("dir", "rtl");
    });
    document.querySelectorAll("code").forEach(function (el) {
      if (el.closest(".alburhan-bidi")) return;
      apply(el);
      if (el.parentElement && el.parentElement.tagName === "PRE" || el.classList.contains("block")) {
        if (!el.hasAttribute("dir")) el.setAttribute("dir", "ltr");
      }
    });
  }

  // Copied code is the source, without the marks.
  document.addEventListener("copy", function (e) {
    var s = String(window.getSelection());
    if (!MARKS.test(s)) return;
    e.clipboardData.setData("text/plain", s.replace(MARKS, ""));
    e.preventDefault();
  });

  if (document.readyState === "loading") document.addEventListener("DOMContentLoaded", run);
  else run();
})();
