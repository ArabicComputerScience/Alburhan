// How to type a symbol: with the mouse over a symbol such as ≤ (or a tap on
// it), a small box under it shows its code, `\le`.
//
// The codes are those of Lean's VS Code extension, which Katib uses too; the
// Arabic ones are Katib's (ARABIC_ALIASES in its src/editor/abbrev.ts).
//
// The symbol is found from the pointer's position, so the page's text stays
// as it is: code is copied, coloured and laid out as before. Verso's own box
// (a message, a name's type) is a separate one, and this one goes under it.
(function () {
  "use strict";
  var CODES = {
    "←": "l", "→": "r", "⟵": "from", "↤": "mf", "↦": "mapsto", "⟶": "r--", "⇒": "=>", "↔": "iff",
    "↑": "u", "↓": "d", "⇓": "d=", "▸": "t",
    "λ": "la", "α": "a", "β": "b", "γ": "g", "σ": "sigma",
    "∀": "forall", "∃": "exists", "∧": "and", "∨": "or", "¬": "not", "⊢": "|-",
    "≤": "le", "≥": "ge", "≠": "ne", "≟": "?=", "≡": "==", "≈": "~~", "∣": "|",
    "×": "x", "·": ".", "∘": "o", "∸": ".-", "√": "sqrt", "∑": "sum", "∏": "prod", "∞": "infty", "⊤": "top", "⊓": "glb", "⊑": "squb",
    "∈": "in", "∉": "notin", "⊆": "sub", "∪": "un", "∩": "i", "∅": "empty",
    "ℕ": "N", "ℤ": "Z", "ℚ": "Q", "ℝ": "R",
    "⟨": "<", "⟩": ">", "⟪": "<<", "⟫": ">>", "⟦": "[[", "⟧": "]]", "⦃": "{{", "⦄": "}}",
    "⌜": "cul", "⌝": "cur", "‹": "f<", "›": "f>",
    "⊕": "oplus", "⊞": "boxplus", "⊛": "circledast", "‼": "!!",
    "¹": "^1", "²": "^2", "³": "^3", "⁻": "^-", "₀": "_0", "₁": "_1", "₂": "_2", "₃": "_3",
    "ₛ": "_s", "ₜ": "_t", "ₐ": "_a"
  };
  // In a sentence these are punctuation; in code they are typed as symbols.
  var CODE_ONLY = { "«": "f<<", "»": "f>>" };
  var ARABIC = {
    "∀": "لكل", "∃": "يوجد", "λ": "دالة", "ℕ": "طبيعي", "ℤ": "صحيح", "ℚ": "نسبي", "ℝ": "حقيقي",
    "→": "يستلزم", "↔": "يكافئ", "∧": "و", "∨": "أو", "¬": "ليس", "∈": "ينتمي",
    "≤": "أصغر", "≥": "أكبر", "≠": "لايساوي", "⊢": "إذن"
  };

  // shown: the text node and place of the symbol; frame: the next call of place.
  var box = null, shown = null, frame = 0;

  function codeOf(ch, node) {
    if (Object.prototype.hasOwnProperty.call(CODES, ch)) return CODES[ch];
    if (Object.prototype.hasOwnProperty.call(CODE_ONLY, ch) && node.parentElement.closest("code")) return CODE_ONLY[ch];
    return null;
  }

  /** The symbol drawn at this point of the window, in the text of the element
   *  there. (Not with caretPositionFromPoint: where the direction changes, it
   *  gives the symbol's neighbour.) */
  function symbolAt(el, x, y) {
    var range = document.createRange();
    for (var node = el.firstChild; node; node = node.nextSibling) {
      if (node.nodeType !== Node.TEXT_NODE) continue;
      for (var i = 0; i < node.data.length; i++) {
        var code = codeOf(node.data[i], node);
        if (code === null) continue;
        range.setStart(node, i); range.setEnd(node, i + 1);
        var r = range.getBoundingClientRect();
        if (x >= r.left && x <= r.right && y >= r.top && y <= r.bottom)
          return { node: node, at: i, ch: node.data[i], code: code, rect: r };
      }
    }
    return null;
  }

  function hide() {
    shown = null;
    if (box) box.hidden = true;
  }

  /** Puts the box under the symbol, and under Verso's own box (a message or a
   *  type) when that one is open there too, so it never covers a message. */
  function place() {
    if (!shown) return;
    var r = shown.rect, w = box.offsetWidth, h = box.offsetHeight;
    var left = (r.left + r.right - w) / 2, page = document.documentElement.clientWidth;
    left = Math.max(4, Math.min(page - w - 4, left));
    var above = r.top, below = r.bottom;
    document.querySelectorAll("[data-tippy-root]").forEach(function (other) {
      var o = other.getBoundingClientRect();
      if (!o.height || o.left > left + w || o.right < left) return;
      if (o.bottom > r.bottom) below = Math.max(below, o.bottom); else above = Math.min(above, o.top);
    });
    // Above everything only when there is no room below.
    var top = below + 6;
    if (top + h > window.innerHeight && above - h - 6 >= 0) top = above - h - 6;
    box.style.left = left + "px";
    box.style.top = top + "px";
    frame = requestAnimationFrame(place); // Verso's box opens a little later, and may move
  }

  function show(s) {
    if (shown && shown.node === s.node && shown.at === s.at) return;
    shown = s;
    if (!box) {
      box = document.createElement("div");
      box.id = "symbol-hint";
      box.setAttribute("role", "tooltip");
      document.body.append(box);
    }
    var ar = document.documentElement.lang === "ar";
    var key = function (name) {
      var c = document.createElement("code");
      c.dir = "auto";
      c.textContent = "\\" + name;
      return c;
    };
    box.dir = ar ? "rtl" : "ltr";
    box.replaceChildren(ar ? "اكتب " : "Type ", key(s.code), ar ? " ثم مسافة" : " then a space");
    if (ARABIC[s.ch]) {
      var line = document.createElement("div");
      line.append(ar ? "وفي كاتب أيضًا " : "In Katib also ", key(ARABIC[s.ch]));
      box.append(line);
    }
    box.hidden = false;
    cancelAnimationFrame(frame);
    place();
  }

  function look(target, x, y) {
    // The text and Verso's boxes; not the next and previous arrows, nor the ⊢ of the wordmark.
    var inText = target instanceof Element && target.closest("main, [data-tippy-root]") &&
      !target.closest(".prev-next-buttons, .alburhan-wordmark");
    var s = inText ? symbolAt(target, x, y) : null;
    if (s) show(s); else hide();
  }

  var next = null;
  document.addEventListener("pointermove", function (e) {
    if (e.pointerType === "touch") return;
    if (!next) requestAnimationFrame(function () {
      var n = next; next = null;
      look(n.target, n.x, n.y);
    });
    next = { target: e.target, x: e.clientX, y: e.clientY };
  });
  // A tap. In a proof, it also clicks the hidden checkbox that opens the proof state.
  document.addEventListener("click", function (e) {
    if (!(e.target instanceof HTMLInputElement)) look(e.target, e.clientX, e.clientY);
  });
  document.addEventListener("scroll", hide, true);
  document.addEventListener("keydown", function (e) { if (e.key === "Escape") hide(); });
  document.documentElement.addEventListener("pointerleave", hide);
})();
