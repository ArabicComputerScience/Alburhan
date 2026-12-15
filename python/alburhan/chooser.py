"""The page that `katib alburhan` opens first: where should Katib open?

A terminal cannot show Arabic right to left, a browser can. So instead of a
question in the terminal, a small page on this computer (127.0.0.1, with a
secret token) offers two choices:

1. Katib on this computer, like a Jupyter notebook, no internet needed (the
   alkatib package serves its own page and Lean).
2. Katib on GitHub Pages, with the bridge to Lean on this computer.

A click starts that server, once, and takes the browser there.
"""
from __future__ import annotations

import asyncio
import hmac
import secrets
from html import escape
from pathlib import Path
from urllib.parse import urlsplit, parse_qs, quote

from . import __version__
from .bridge import Bridge, PAGES_URL, PAGES_ORIGIN


class Chooser:
    def __init__(self, start: Path, file: str | None, token: str, port: int, lsp_cmd, katib, say=print):
        self.start = start
        self.file = file
        self.token = token
        self.port = port
        self.lsp_cmd = lsp_cmd
        self.katib = katib  # the katib package (alkatib), or None
        self.say = say
        self.opened: dict[str, str] = {}  # choice -> address of its server, once started
        self.servers = []  # keep the started servers alive

    # ---- The two servers ------------------------------------------------

    async def open_local(self) -> str:
        """Katib's own server (alkatib), with its page: no internet needed."""
        from katib.server import Server
        from .project import is_lake
        from .cli import free_port
        token = secrets.token_hex(24)
        port = free_port(8890)
        projects_dir = self.start.parent if is_lake(self.start) else self.start
        server = Server(self.start, projects_dir, token, port, self.lsp_cmd)
        self.servers.append(await asyncio.start_server(server.handle, "127.0.0.1", port, limit=1 << 20))
        url = f"http://127.0.0.1:{port}/?token={token}"
        if self.start != Path(self.start.anchor):
            url += "&project=" + quote(str(self.start))
        if self.file:
            url += "&file=" + quote(self.file)
        self.say(f"Katib on this computer: {url}")
        return url

    async def open_online(self) -> str:
        """The bridge, for Katib on GitHub Pages."""
        from .cli import katib_link, free_port
        token = secrets.token_hex(24)
        port = free_port(8891)
        bridge = Bridge(self.start, token, port, self.lsp_cmd, {PAGES_ORIGIN})
        self.servers.append(await asyncio.start_server(bridge.handle, "127.0.0.1", port, limit=1 << 20))
        url = katib_link(port, token)
        self.say(f"Katib on GitHub Pages: {url}")
        return url

    # ---- HTTP -------------------------------------------------------------

    def allowed(self, headers: dict, query: dict) -> bool:
        if headers.get("host", "") not in {f"127.0.0.1:{self.port}", f"localhost:{self.port}", f"[::1]:{self.port}"}:
            return False  # DNS rebinding
        given = (query.get("token") or [""])[0]
        return bool(given) and hmac.compare_digest(given.encode(), self.token.encode())

    async def handle(self, reader: asyncio.StreamReader, writer: asyncio.StreamWriter):
        try:
            head = await asyncio.wait_for(reader.readuntil(b"\r\n\r\n"), 30)
        except (asyncio.IncompleteReadError, asyncio.LimitOverrunError, asyncio.TimeoutError, ConnectionError):
            writer.close()
            return
        lines = head.decode("latin-1").split("\r\n")
        try:
            method, target, _ = lines[0].split(" ", 2)
        except ValueError:
            writer.close()
            return
        headers = {}
        for line in lines[1:]:
            k, _, v = line.partition(":")
            if k:
                headers[k.strip().lower()] = v.strip()
        url = urlsplit(target)
        query = parse_qs(url.query)
        if url.path == "/favicon.ico":
            return await self.reply(writer, 404, "text/plain", b"")
        if method != "GET" or not self.allowed(headers, query):
            return await self.reply(writer, 403, "text/plain; charset=utf-8",
                                    b"Use the address that `katib alburhan` printed.\n")
        if url.path == "/open":
            choice = (query.get("to") or [""])[0]
            if choice not in ("local", "online") or (choice == "local" and not self.katib):
                return await self.reply(writer, 400, "text/plain; charset=utf-8", b"unknown choice\n")
            if choice not in self.opened:
                self.opened[choice] = await (self.open_local() if choice == "local" else self.open_online())
            return await self.reply(writer, 303, "text/plain", b"", {"Location": self.opened[choice]})
        return await self.reply(writer, 200, "text/html; charset=utf-8", self.page().encode("utf-8"))

    async def reply(self, writer, status: int, ctype: str, body: bytes, extra: dict | None = None):
        phrase = {200: "OK", 303: "See Other", 400: "Bad Request", 403: "Forbidden", 404: "Not Found"}[status]
        hdrs = {"Content-Type": ctype, "Content-Length": str(len(body)), "Cache-Control": "no-store",
                "Referrer-Policy": "no-referrer", "X-Content-Type-Options": "nosniff",
                "Connection": "close", **(extra or {})}
        writer.write((f"HTTP/1.1 {status} {phrase}\r\n" + "".join(f"{k}: {v}\r\n" for k, v in hdrs.items())
                      + "\r\n").encode("latin-1") + body)
        try:
            await writer.drain()
        finally:
            writer.close()

    def page(self) -> str:
        t = quote(self.token)
        local = (f'<a class="choice" href="/open?to=local&amp;token={t}">'
                 if self.katib else '<div class="choice off" aria-disabled="true">')
        local_end = "</a>" if self.katib else "</div>"
        missing = "" if self.katib else (
            '<p class="missing">غير مثبّت بعد: ثبّته مرة واحدة، والإنترنت متاح، بالأمر '
            '<code dir="ltr">pip install alkatib</code></p>'
            '<p class="missing en" dir="ltr" lang="en">Not installed yet: run '
            '<code>pip install alkatib</code> once, while online.</p>')
        return f"""<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>كاتب · Katib</title>
<style>
  :root {{ color-scheme: light dark; --teal: #026573; --bg: #fbfcfc; --card: #fff; --text: #17262b;
          --muted: #5b6b70; --border: #d5e0e2; }}
  @media (prefers-color-scheme: dark) {{
    :root {{ --teal: #5fc4d2; --bg: #11171b; --card: #182227; --text: #e4eef0; --muted: #9fb2b7; --border: #2c3b41; }}
  }}
  body {{ margin: 0; background: var(--bg); color: var(--text);
         font-family: "Noto Naskh Arabic", "Segoe UI", Tahoma, system-ui, sans-serif; line-height: 1.7; }}
  header {{ background: #026573; color: #fff; padding: 14px 24px; font-size: 22px; font-weight: 700; }}
  header small {{ font-weight: 400; opacity: .85; font-size: 14px; margin-inline-start: 10px; }}
  main {{ max-width: 760px; margin: 28px auto; padding: 0 18px; }}
  h1 {{ font-size: 21px; margin: 0 0 4px; }}
  .en {{ font-family: "Segoe UI", system-ui, sans-serif; color: var(--muted); font-size: 14px; margin: 0; }}
  .folder {{ margin: 10px 0 22px; color: var(--muted); }}
  .folder code {{ unicode-bidi: isolate; }}
  .choices {{ display: grid; grid-template-columns: repeat(auto-fit, minmax(280px, 1fr)); gap: 16px; }}
  .choice {{ display: block; background: var(--card); border: 2px solid var(--border); border-radius: 12px;
            padding: 18px 20px; color: inherit; text-decoration: none; }}
  a.choice:hover, a.choice:focus-visible {{ border-color: var(--teal); outline: none;
            box-shadow: 0 4px 16px rgba(2, 101, 115, .18); }}
  .choice.off {{ opacity: .75; }}
  .num {{ display: inline-block; width: 30px; height: 30px; border-radius: 50%; background: var(--teal);
          color: var(--card); text-align: center; line-height: 30px; font-weight: 700; margin-inline-end: 8px; }}
  .title {{ font-size: 19px; font-weight: 700; }}
  .choice p {{ margin: 8px 0 0; }}
  .missing {{ color: #b3261e; font-size: 14px; }}
  code {{ font-family: Consolas, "DejaVu Sans Mono", monospace; font-size: 13px; }}
  footer {{ margin-top: 24px; color: var(--muted); font-size: 13px; }}
</style>
</head>
<body>
<header>كاتب <small dir="ltr">Katib · AlBurhan {escape(__version__)}</small></header>
<main>
  <h1>أين تريد أن تفتح الكاتب؟</h1>
  <p class="en" dir="ltr" lang="en">Where should Katib open?</p>
  <p class="folder">المجلد: <code dir="ltr">{escape(str(self.start))}</code></p>
  <div class="choices">
    {local}
      <span class="num">١</span><span class="title">على هذا الحاسوب</span>
      <p>مثل دفتر Jupyter: كاتب وLean على حاسوبك، دون حاجة إلى الإنترنت.</p>
      <p class="en" dir="ltr" lang="en">On this computer, like a Jupyter notebook: no internet needed.</p>
      {missing}
    {local_end}
    <a class="choice" href="/open?to=online&amp;token={t}">
      <span class="num">٢</span><span class="title">على الإنترنت</span>
      <p>كاتب من GitHub Pages، وLean وملفاتك على حاسوبك. قد يسألك المتصفح مرة عن «الوصول إلى الشبكة المحلية»: اختر «سماح».</p>
      <p class="en" dir="ltr" lang="en">Katib on GitHub Pages, Lean and your files on this computer.
        The browser may ask once for local network access: choose Allow.</p>
    </a>
  </div>
  <footer>
    <p>أوقف كاتب بـ Ctrl+C في نافذة الأوامر.</p>
    <p class="en" dir="ltr" lang="en">Stop Katib with Ctrl+C in the terminal. Next time, skip this page with
      <code>katib alburhan --local</code> or <code>--online</code>.</p>
  </footer>
</main>
</body>
</html>
"""


async def run(chooser: Chooser, ready=None):
    srv = await asyncio.start_server(chooser.handle, "127.0.0.1", chooser.port, limit=1 << 20)
    if ready:
        ready(srv)
    async with srv:
        await srv.serve_forever()
