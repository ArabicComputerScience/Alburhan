// AlBurhan code laid out as in the Katib editor, for the Verso site.
//
// A page written in Arabic is right to left. In its code the statement reads
// right to left, but each operation (`س + ص`, `العدد > 3`) reads left to
// right as in English, Latin stretches (`(n : Nat) : n + 0 = n`) stay left
// to right, a sign such as `:=` or `<=` keeps its shape, and a comment stays
// at the end of its line. This is the rule of Katib's src/editor/bidi.ts.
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

  // AlBurhan's words (AlBurhan/Syntax.lean) and Lean's, which end an operation.
  var KEYWORDS = new Set(("قيم افحص عرف دالة ليكن إذا اذا فإن فان وإلا والا حسب مع نوع بنية حيث " +
    "مبرهنة البرهان افعل نفذ اطبع متغير لكل في بينما كرر مرات أرجع ارجع يوجد خذ " +
    "بالانعكاس بالضبط طبق عوض بسط بالحساب قرر بالاستقراء ليس و أو او " +
    "def theorem lemma example by fun if then else match with do let mut for in while " +
    "return import open namespace section end where structure inductive instance class " +
    "deriving have show from at intro apply exact rw simp omega decide rfl induction cases").split(" "));
  var SEP = new Set([":", ":=", "=:", "=>", "↤", "↦", "→", "←", "⟵", "⟶", "|", ";", "."]);
  var FUN_START = new Set(["دالة", "λ", "fun", "|"]);
  var UNARY = new Set(["-", "¬", "!"]);
  var OPEN = "([{⟨⦃", CLOSE = ")]}⟩⦄";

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
  var isOp = function (t) { return (t.kind === "op" || t.kind === "math") && !SEP.has(t.text); };
  var arabicSide = function (t) { return t.kind === "keyword" && ARABIC.test(t.text) || ARABIC.test(t.text); };
  var strongLtr = function (t) {
    if (ARABIC.test(t.text)) return false;
    if (t.kind === "string") return true;
    return LETTER.test(t.text);
  };

  /** [lo, hi] of the Latin stretch in a run (indices), widened to its brackets. */
  function ltrCore(run) {
    var lo = run.findIndex(strongLtr);
    if (lo < 0) return null;
    var hi = run.length - 1;
    while (!strongLtr(run[hi])) hi--;
    for (var changed = true; changed;) {
      changed = false;
      for (var k = lo; k <= hi; k++) {
        var d = 0, j;
        if (OPEN.includes(run[k].text)) {
          for (j = k; j < run.length; j++) {
            if (OPEN.includes(run[j].text)) d++;
            else if (CLOSE.includes(run[j].text) && --d === 0) break;
          }
          if (j < run.length && j > hi) { hi = j; changed = true; }
        } else if (CLOSE.includes(run[k].text)) {
          for (j = k; j >= 0; j--) {
            if (CLOSE.includes(run[j].text)) d++;
            else if (OPEN.includes(run[j].text) && --d === 0) break;
          }
          if (j >= 0 && j < lo) { lo = j; changed = true; }
        }
      }
    }
    return [lo, hi];
  }

  /** Operations in one line's tokens (null marks a comment): index ranges. */
  function operations(toks) {
    var out = [], seg = [];
    function piece(ix) {
      var a = 0, b = ix.length - 1;
      while (a <= b && isOp(toks[ix[a]]) && !UNARY.has(toks[ix[a]].text)) a++;
      while (b >= a && isOp(toks[ix[b]])) b--;
      if (b > a && ix.slice(a, b + 1).some(function (k) { return isOp(toks[k]); })) out.push([ix[a], ix[b]]);
    }
    function end() {
      var stack = [], bad = new Set();
      seg.forEach(function (k, n) {
        var t = toks[k].text;
        if (OPEN.includes(t)) stack.push(n);
        else if (CLOSE.includes(t)) { if (stack.length) stack.pop(); else bad.add(n); }
      });
      stack.forEach(function (n) { bad.add(n); });
      var cur = [];
      seg.forEach(function (k, n) { if (bad.has(n)) { piece(cur); cur = []; } else cur.push(k); });
      piece(cur);
      seg = [];
    }
    var expectArrow = false;
    toks.forEach(function (t, k) {
      if (!t) { end(); return; }
      var arrow = t.text === "<=" && expectArrow;
      if (FUN_START.has(t.text)) expectArrow = true;
      else if (arrow || t.text === "=>" || t.text === "↤") expectArrow = false;
      if (arrow || t.kind === "keyword" || t.kind === "punct" || (isSign(t) && SEP.has(t.text))) end();
      else seg.push(k);
    });
    end();
    return out;
  }

  /** The isolates for a piece of code: [from, to, opening mark]. */
  function isolates(text, keywordAt) {
    var out = [];
    var all = tokenize(text, keywordAt);
    var lineStart = 0;
    var lines = text.split("\n");
    var i = 0;
    for (var ln = 0; ln < lines.length; ln++) {
      var lineEnd = lineStart + lines[ln].length;
      var toks = [], ltr = [], run = [];
      var flush = function () {
        var core = run.length ? ltrCore(run) : null;
        if (core) ltr.push([run[core[0]].from, run[core[1]].to]);
        run = [];
      };
      while (i < all.length && all[i].from < lineEnd) {
        var t = all[i];
        if (t.to > lineEnd) { // a token over several lines (a block comment): this line's part
          t = { from: t.from, to: lineEnd, text: text.slice(t.from, lineEnd), kind: t.kind };
          all[i] = { from: lineEnd + 1, to: all[i].to, text: text.slice(lineEnd + 1, all[i].to), kind: all[i].kind };
        } else i++;
        if (t.from < lineStart) continue;
        if (t.kind === "comment") {
          flush(); toks.push(null);
          out.push([t.from, t.to, ARABIC.test(t.text) ? FSI : LRI]);
        } else if (t.kind === "string" && ARABIC.test(t.text)) {
          flush(); toks.push(t); out.push([t.from, t.to, FSI]);
        } else if (arabicSide(t)) {
          flush(); toks.push(t);
        } else {
          toks.push(t); run.push(t);
        }
      }
      flush();
      operations(toks).forEach(function (r) { ltr.push([toks[r[0]].from, toks[r[1]].to]); });
      ltr.sort(function (x, y) { return x[0] - y[0] || y[1] - x[1]; });
      var merged = [];
      ltr.forEach(function (r) {
        var last = merged[merged.length - 1];
        if (last && r[0] < last[1]) last[1] = Math.max(last[1], r[1]);
        else merged.push([r[0], r[1]]);
      });
      var inside = function (t) { return merged.some(function (m) { return t.from >= m[0] && t.to <= m[1]; }); };
      merged.forEach(function (m) { out.push([m[0], m[1], LRI]); });
      toks.forEach(function (t) {
        if (!t) return;
        if (t.kind !== "string" && ARABIC.test(t.text) && inside(t)) out.push([t.from, t.to, RLI]);
        else if (t.to - t.from > 1 && isSign(t) && !inside(t)) out.push([t.from, t.to, LRI]);
      });
      lineStart = lineEnd + 1;
    }
    return out;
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
      // Code with no Arabic in it is left to right as a whole (`3 - 5`).
      if (el.closest("[dir=rtl]")) el.setAttribute("dir", "ltr");
      return;
    }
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
    document.querySelectorAll("code").forEach(function (el) {
      if (el.closest(".alburhan-bidi")) return;
      apply(el);
      if (el.parentElement && el.parentElement.tagName === "PRE" || el.classList.contains("block")) {
        el.setAttribute("dir", ARABIC.test(el.textContent) ? "rtl" : "ltr");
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
