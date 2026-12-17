// AlBurhan code laid out as in the Katib editor, for the Verso site.
//
// A page written in Arabic is right to left, and so is its code. Arithmetic
// reads left to right, as in mathematics: `10 - 4`, `(ن + 1) * مضروب ن`, with
// each call (`مضروب ن`) right to left inside. A number and a Latin word
// (`Nat`) keep their order. `:=`, `=:`, `=>` and `<=` keep their shape; `<` and `>`
// are mirrored, as in Arabic mathematics. A line of English Lean
// (`theorem t (n : Nat) …`) stays left to right. This is the rule of Katib's
// src/editor/bidi.ts.
//
// The browser's own bidi algorithm does the layout: this script only adds
// Unicode isolates (LRI, RLI, FSI ... PDI) around those stretches. They work
// across Verso's token <span>s, and are taken out again when code is copied,
// so copied code is exactly the source.
// Night mode comes first: the page's colours are set before anything is drawn.
(function () {
  "use strict";
  var KEY = "alburhan-theme", root = document.documentElement;
  var system = window.matchMedia("(prefers-color-scheme: dark)");
  /** The reader's choice, "dark" or "light"; null until the button is used. */
  function chosen() {
    try { var t = localStorage.getItem(KEY); return t === "dark" || t === "light" ? t : null; }
    catch (_) { return null; }
  }
  function apply(theme) {
    root.dataset.theme = theme || chosen() || (system.matches ? "dark" : "light");
    var button = document.getElementById("theme-toggle");
    if (!button) return;
    button.title = root.dataset.theme === "dark" ? "الوضع النهاري" : "الوضع الليلي";
    button.setAttribute("aria-label", button.title);
  }
  apply();
  system.addEventListener("change", function () { apply(); });
  window.addEventListener("storage", function (e) { if (e.key === KEY) apply(); }); // another tab

  function addButton() {
    var header = document.querySelector("header");
    if (!header) return;
    var button = document.createElement("button");
    button.id = "theme-toggle";
    button.type = "button";
    var svg = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true" class="';
    button.innerHTML = svg + 'moon"><path d="M21 12.8A9 9 0 1 1 11.2 3a7 7 0 0 0 9.8 9.8z"/></svg>' +
      svg + 'sun"><circle cx="12" cy="12" r="4"/><path d="M12 2v2M12 20v2M4.9 4.9l1.4 1.4M17.7 17.7l1.4 1.4M2 12h2M20 12h2M4.9 19.1l1.4-1.4M17.7 6.3l1.4-1.4"/></svg>';
    button.addEventListener("click", function () {
      var theme = root.dataset.theme === "dark" ? "light" : "dark";
      try { localStorage.setItem(KEY, theme); } catch (_) {}
      apply(theme);
    });
    header.append(button);
    apply();
  }
  if (document.readyState === "loading") document.addEventListener("DOMContentLoaded", addButton);
  else addButton();
})();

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
  /** A calculation with numbers in a comment: `-3`, `10 - 4`. */
  var CALCULATION = /(^|[^\p{L}\p{N}_)\]])(-?[0-9]+(?:\.[0-9]+)?(?: *[-+*\/%^] *-?[0-9]+(?:\.[0-9]+)?)*)/gu;
  var OPEN = "([{⟨⦃", CLOSE = ")]}⟩⦄";
  /** Signs with `<` or `>` that keep their shape: mirrored, `<=` would look like `=>`. */
  var ARROWS = new Set(["=>", "<="]);
  /** Arrows drawn mirrored in Arabic code, so that they point at the result, as in
   *  Katib (src/editor/bidi.ts): `نص ← لون` and `لون → نص` both point at نص. */
  var MIRRORED = new Set(["→", "←", "⟶", "⟵", "↦"]);
  var MIRROR = "mirror";
  var ARITHMETIC = new Set(["+", "-", "*", "/", "%", "^", "÷"]);
  /** Signs that belong to an operand: `.أحمر`, `$س`, `@ف`, `· + 1`. */
  var INSIDE = new Set([".", "$", "@", "!", "?", "#", "·"]);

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
          CALCULATION.lastIndex = 0;
          for (var m; (m = CALCULATION.exec(t.text));)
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
    var add = function (from, to, mark) { out.push([from, to, mark]); };
    // The closing bracket of each opening one.
    var closes = new Map(), open = [];
    toks.forEach(function (t, k) {
      if (OPEN.includes(t.text)) open.push(k);
      else if (CLOSE.includes(t.text) && open.length) closes.set(open.pop(), k);
    });

    var arithmetic = function (k) {
      var t = toks[k], before = toks[k - 1], after = toks[k + 1];
      if (!ARITHMETIC.has(t.text)) return false;
      var gapBefore = !before || before.to < t.from, gapAfter = !after || after.from > t.to;
      // Repetition in a macro (`$س,*`, `حد* `) and an option (`+سياقيا`) are not arithmetic.
      return !(!gapBefore && (gapAfter || isSign(after) || CLOSE.includes(after.text))) &&
        !(t.text === "+" && gapBefore && !gapAfter);
    };
    /** One token in a right-to-left context. */
    var word = function (k) {
      var t = toks[k];
      if (t.kind === "string" && ARABIC.test(t.text)) add(t.from, t.to, FSI);
      else if (t.kind === "number" || strongLtr(t)) add(t.from, t.to, LRI);
      else if (MIRRORED.has(t.text)) add(t.from, t.to, MIRROR);
      // A sign keeps its shape, except a comparison such as `>=`, which is mirrored like `>`.
      else if (isSign(t) && t.to - t.from > 1 && (ARROWS.has(t.text) || !/[<>]/.test(t.text))) add(t.from, t.to, LRI);
    };
    /** Tokens lo to hi in a right-to-left context, split into operands
     *  ([from, to]: one token, or a bracket with its contents). */
    var walk = function (lo, hi) {
      var run = [];
      var end = function () { expression(run); run = []; };
      for (var k = lo; k <= hi; k++) {
        var t = toks[k], close = closes.get(k);
        if (close !== undefined && close <= hi) { run.push([k, close]); k = close; }
        else if (t.kind === "keyword" || OPEN.includes(t.text) || CLOSE.includes(t.text) ||
          isSign(t) && !INSIDE.has(t.text) && !arithmetic(k)) { end(); word(k); }
        else run.push([k, k]);
      }
      end();
    };
    var plain = function (items) {
      for (var i = 0; i < items.length; i++)
        if (items[i][0] === items[i][1]) word(items[i][0]); else walk(items[i][0] + 1, items[i][1] - 1);
    };
    var expression = function (items) {
      var op = function (i) { return items[i][0] === items[i][1] && arithmetic(items[i][0]); };
      var a = 0, b = items.length - 1;
      while (a <= b && op(a) && toks[items[a][0]].text !== "-") a++;
      while (b >= a && op(b)) b--;
      if (!items.slice(a, b + 1).some(function (_, i) { return op(a + i); })) { plain(items); return; }
      add(toks[items[a][0]].from, toks[items[b][1]].to, LRI);
      for (var i = a; i <= b; i++) {
        if (op(i)) continue;
        var first = i;
        while (i < b && !op(i + 1)) i++;
        var operand = items.slice(first, i + 1), x = operand[0][0], y = items[i][1];
        if (x === y) { // one word or number
          if (ARABIC.test(toks[x].text)) add(toks[x].from, toks[x].to, toks[x].kind === "string" ? FSI : RLI);
        } else { add(toks[x].from, toks[y].to, RLI); plain(operand); }
      }
    };
    walk(0, toks.length - 1);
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

  /** Wrap each arrow at the given ranges in a mirrored span. The text stays the same,
   *  so the positions of the direction marks do not move. */
  function mirror(el, ranges) {
    if (!ranges.length) return;
    var walker = document.createTreeWalker(el, NodeFilter.SHOW_TEXT);
    var nodes = [], n;
    while ((n = walker.nextNode())) nodes.push(n);
    var base = 0, k = 0;
    nodes.forEach(function (node) {
      var len = node.data.length, end = base + len, inside = [];
      while (k < ranges.length && ranges[k][1] <= end) { if (ranges[k][0] >= base) inside.push(ranges[k]); k++; }
      // From the last, so the earlier offsets in this node stay right.
      inside.reverse().forEach(function (r) {
        var arrow = node.splitText(r[0] - base);
        arrow.splitText(r[1] - r[0]);
        var span = document.createElement("span");
        span.className = "alburhan-mirrored";
        arrow.parentNode.replaceChild(span, arrow);
        span.appendChild(arrow);
      });
      base = end;
    });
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
    var marks = [], ranges = isolates(text, keywordStarts(el));
    mirror(el, ranges.filter(function (r) { return r[2] === MIRROR; }).sort(function (a, b) { return a[0] - b[0]; }));
    ranges.filter(function (r) { return r[2] !== MIRROR; }).forEach(function (r) {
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
    // Verso's own heading for the list of sections, in Arabic: فهرست.
    document.querySelectorAll("main h2, main h3").forEach(function (h) {
      if (h.textContent.trim() === "Contents") h.textContent = "فهرست";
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

  /** The table of contents, in Arabic: its labels, and Verso's links under it. */
  function translateToc() {
    var words = { "Source Code": "الشيفرة المصدرية", "Report Issues": "الإبلاغ عن مشكلة" };
    document.querySelectorAll("#meta-links a").forEach(function (a) {
      var t = a.textContent.trim();
      if (words[t]) a.textContent = words[t];
    });
    // The heading above the sections ("Table of Contents"), a link or plain text.
    document.querySelectorAll("#toc .title, #toc .title *").forEach(function (el) {
      if (!el.children.length && el.textContent.trim() === "Table of Contents") el.textContent = "فهرست";
    });
    var nav = document.getElementById("toc");
    if (nav) nav.setAttribute("aria-label", "فهرست");
    var handle = document.querySelector(".toc-resize-handle");
    if (handle) handle.setAttribute("aria-label", "تغيير عرض الفهرست");
  }

  /** The table of contents is on the right (alburhan.css), so its width grows
   *  when its left edge is dragged to the left. Verso's toc-resize.js counts
   *  the other way; these listeners run first and do the moving. */
  function resizeFromLeft() {
    var handle = document.querySelector(".toc-resize-handle");
    var toc = document.getElementById("toc");
    if (!handle || !toc) return;
    var startX = 0, startWidth = 0;
    var setWidth = function (w, keep) {
      w = Math.round(Math.max(160, Math.min(800, w)));
      document.documentElement.style.setProperty("--verso-toc-user-width", w + "px");
      if (keep) try { localStorage.setItem("verso-toc-width", String(w)); } catch (_) {}
    };
    handle.addEventListener("pointerdown", function (e) {
      startX = e.clientX; startWidth = toc.getBoundingClientRect().width;
    }, true);
    document.addEventListener("pointermove", function (e) {
      if (e.target !== handle || !handle.classList.contains("dragging")) return;
      e.stopPropagation();
      setWidth(startWidth - (e.clientX - startX), false);
    }, true);
    document.addEventListener("keydown", function (e) {
      if (e.target !== handle || (e.key !== "ArrowLeft" && e.key !== "ArrowRight")) return;
      e.stopPropagation(); e.preventDefault();
      var step = e.shiftKey ? 64 : 16;
      setWidth(toc.getBoundingClientRect().width + (e.key === "ArrowLeft" ? step : -step), true);
    }, true);
  }

  function run() {
    setDirection();
    translateToc();
    resizeFromLeft();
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
