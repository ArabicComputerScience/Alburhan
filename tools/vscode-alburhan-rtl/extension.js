// البرهان: عرض ملفات .brhn و .lean من اليمين إلى اليسار.
// محرر VS Code يرتب كل سطر من اليسار إلى اليمين، ولا يمكن تغيير ذلك؛
// لذا نفتح لوحة جانبية تعرض الملف نفسه باتجاه RTL، تتحدث مع كل تعديل،
// وتعرض نتائج `قيم` والأخطاء بجانب كل سطر. النقر على سطر ينقل المؤشر إليه.
const vscode = require('vscode');

const KEYWORDS = new Set(('عرف قيم نفذ نوع بنية حيث مبرهنة البرهان إذا اذا فإن فان وإلا والا ' +
  'دالة ليكن حسب مع اطبع لكل يوجد في افعل متغير أرجع ارجع بينما كرر مرات ' +
  'و أو او ليس بعض لا_شيء بالانعكاس طبق بالضبط عوض بالاستقراء بسط بالحساب قرر خذ ' +
  'import open λ').split(/\s+/));
const TYPES = new Set('عدد عدد_صحيح عشري نص حرف منطقي قائمة اختياري وحدة إجراء عبارة'.split(' '));
const CONSTS = new Set(['صحيح', 'خطأ']);

// ملف .brhn مقبول حتى لو لم يتعرف عليه VS Code بلغة lean4.
const isSource = d => d.languageId === 'lean4' || /\.(brhn|lean)$/i.test(d.fileName);

const esc = s => s.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');

// تلوين بسيط: تعليقات، نصوص، أعداد، كلمات مفتاحية، أنواع.
function highlight(line) {
  const re = /(--.*$)|("(?:[^"\\]|\\.)*"?)|(\d+)|([ء-يٱ-ۓـً-ٟ_A-Za-z'][ء-يٱ-ۓـً-ٟ_A-Za-z0-9'.]*)|(λ)/g;
  let out = '', last = 0, m;
  while ((m = re.exec(line))) {
    out += esc(line.slice(last, m.index));
    const t = m[0];
    let cls = null;
    if (m[1]) cls = 'c';
    else if (m[2]) cls = 's';
    else if (m[3]) cls = 'n';
    else if (m[5] || KEYWORDS.has(t)) cls = 'k';
    else if (TYPES.has(t)) cls = 't';
    else if (CONSTS.has(t)) cls = 'n';
    out += cls ? `<span class="${cls}">${esc(t)}</span>` : esc(t);
    last = m.index + t.length;
  }
  return out + esc(line.slice(last));
}

function render(doc) {
  const diags = vscode.languages.getDiagnostics(doc.uri);
  const byLine = new Map();
  for (const d of diags) {
    const l = d.range.start.line;
    if (!byLine.has(l)) byLine.set(l, []);
    byLine.get(l).push(d);
  }
  const sev = s => s === vscode.DiagnosticSeverity.Error ? 'err'
    : s === vscode.DiagnosticSeverity.Warning ? 'warn' : 'info';
  let body = '';
  for (let i = 0; i < doc.lineCount; i++) {
    const text = doc.lineAt(i).text;
    const msgs = (byLine.get(i) || []).map(d => {
      const full = d.message.trim();
      const short = full.split('\n').slice(0, 6).join('\n');
      return `<span class="msg ${sev(d.severity)}" title="${esc(full)}">${esc(short)}</span>`;
    }).join('');
    body += `<div class="line" data-line="${i}"><span class="no">${i + 1}</span>` +
      `<span class="code">${highlight(text) || '&nbsp;'}</span>${msgs}</div>`;
  }
  return `<!DOCTYPE html><html lang="ar" dir="rtl"><head><meta charset="utf-8">
<meta http-equiv="Content-Security-Policy" content="default-src 'none'; style-src 'unsafe-inline'; script-src 'unsafe-inline';">
<style>
  body { direction: rtl; font-family: var(--vscode-editor-font-family), 'Segoe UI', Tahoma, sans-serif;
         font-size: calc(var(--vscode-editor-font-size) * 1.15); color: var(--vscode-editor-foreground);
         background: var(--vscode-editor-background); margin: 0; padding: 8px 0; }
  .line { display: flex; align-items: baseline; gap: 12px; padding: 1px 8px; white-space: pre; cursor: pointer;
          unicode-bidi: isolate; direction: rtl; }
  .line:hover { background: var(--vscode-editor-lineHighlightBackground, rgba(128,128,128,.12)); }
  .line.cur { background: var(--vscode-editor-selectionHighlightBackground, rgba(128,128,128,.2)); }
  .no { color: var(--vscode-editorLineNumber-foreground); min-width: 2.5em; text-align: left;
        font-size: .8em; direction: ltr; }
  .code { unicode-bidi: plaintext; direction: rtl; }
  .k { color: var(--vscode-symbolIcon-keywordForeground, #c586c0); font-weight: 600; }
  .t { color: var(--vscode-symbolIcon-classForeground, #4ec9b0); }
  .s { color: var(--vscode-debugTokenExpression-string, #ce9178); }
  .n { color: var(--vscode-debugTokenExpression-number, #b5cea8); }
  .c { color: var(--vscode-editorLineNumber-foreground, #6a9955); font-style: italic; }
  .msg { white-space: pre-wrap; border-radius: 4px; padding: 0 8px; font-size: .85em; margin-inline-start: auto;
         unicode-bidi: plaintext; max-width: 45%; }
  .info { background: rgba(80,160,255,.15); color: var(--vscode-editorInfo-foreground, #3794ff); }
  .warn { background: rgba(255,200,0,.15); color: var(--vscode-editorWarning-foreground, #cca700); }
  .err  { background: rgba(255,80,80,.15); color: var(--vscode-editorError-foreground, #f14c4c); }
</style></head><body>${body}
<script>
  const vscode = acquireVsCodeApi();
  document.body.addEventListener('click', e => {
    const l = e.target.closest('.line'); if (l) vscode.postMessage({ line: +l.dataset.line });
  });
  window.addEventListener('message', e => {
    const n = e.data.reveal; if (n === undefined) return;
    document.querySelectorAll('.cur').forEach(x => x.classList.remove('cur'));
    const el = document.querySelector('[data-line="' + n + '"]');
    if (el) { el.classList.add('cur'); el.scrollIntoView({ block: 'center' }); }
  });
</script></body></html>`;
}

function activate(context) {
  let panel = null, doc = null, timer = null;

  const refresh = () => {
    clearTimeout(timer);
    timer = setTimeout(() => { if (panel && doc) panel.webview.html = render(doc); }, 150);
  };

  context.subscriptions.push(vscode.commands.registerCommand('alburhan.rtlPreview', () => {
    const editor = vscode.window.activeTextEditor;
    if (!editor) return;
    doc = editor.document;
    if (!panel) {
      panel = vscode.window.createWebviewPanel('alburhanRtl', 'البرهان ←', vscode.ViewColumn.Beside,
        { enableScripts: true });
      panel.onDidDispose(() => { panel = null; });
      panel.webview.onDidReceiveMessage(async m => {
        const ed = await vscode.window.showTextDocument(doc, vscode.ViewColumn.One);
        const pos = new vscode.Position(m.line, 0);
        ed.selection = new vscode.Selection(pos, pos);
        ed.revealRange(new vscode.Range(pos, pos), vscode.TextEditorRevealType.InCenter);
      });
    }
    panel.title = 'البرهان ← ' + doc.fileName.split(/[\\/]/).pop();
    refresh();
  }));

  context.subscriptions.push(
    vscode.workspace.onDidChangeTextDocument(e => { if (doc && e.document === doc) refresh(); }),
    vscode.languages.onDidChangeDiagnostics(e => {
      if (doc && e.uris.some(u => u.toString() === doc.uri.toString())) refresh();
    }),
    vscode.window.onDidChangeActiveTextEditor(ed => {
      if (panel && ed && isSource(ed.document) && ed.document !== doc) {
        doc = ed.document; panel.title = 'البرهان ← ' + doc.fileName.split(/[\\/]/).pop(); refresh();
      }
    }),
    vscode.window.onDidChangeTextEditorSelection(e => {
      if (panel && e.textEditor.document === doc)
        panel.webview.postMessage({ reveal: e.selections[0].active.line });
    })
  );
}

function deactivate() {}
module.exports = { activate, deactivate };
