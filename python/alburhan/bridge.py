"""The bridge between Katib on GitHub Pages and Lean on this computer.

Katib, the AlBurhan editor, is a web page
(https://arabiccomputerscience.github.io/Katib/). This bridge runs on your
computer: it starts Lean's language server in the project folder, with the
AlBurhan library of this package, and relays it and the project's files to
the page over a WebSocket. Same protocol as Katib's scripts/ws-bridge.mjs.

Only this computer can connect (127.0.0.1), only Katib's page (or a program
that is not a browser), and only with the secret token in the link the
bridge prints, like Jupyter: Lean code can run programs, so nobody else
should reach the bridge.
"""
from __future__ import annotations

import asyncio
import hmac
import json
import os
from pathlib import Path
from urllib.parse import urlsplit, parse_qs

from . import LIB, LEAN_VERSION
from .lean import find, project_toolchain
from .project import Project, is_lake
from .websocket import WebSocket, Closed, accept_key

PAGES_URL = "https://arabiccomputerscience.github.io/Katib/"
PAGES_ORIGIN = "https://arabiccomputerscience.github.io"


def frame(text: str) -> bytes:
    body = text.encode("utf-8")
    return f"Content-Length: {len(body)}\r\n\r\n".encode("ascii") + body


class LspReader:
    """Splits Lean's output (Content-Length framing) into messages."""

    def __init__(self):
        self.buf = b""

    def feed(self, chunk: bytes):
        self.buf += chunk
        while True:
            sep = self.buf.find(b"\r\n\r\n")
            if sep < 0:
                return
            length = None
            for line in self.buf[:sep].split(b"\r\n"):
                k, _, v = line.partition(b":")
                if k.strip().lower() == b"content-length":
                    length = int(v.strip())
            if length is None:
                self.buf = self.buf[sep + 4:]
                continue
            if len(self.buf) < sep + 4 + length:
                return
            yield self.buf[sep + 4: sep + 4 + length].decode("utf-8")
            self.buf = self.buf[sep + 4 + length:]


# ---- Lean with AlBurhan ---------------------------------------------------

def has_own_alburhan(root: Path) -> bool:
    """The project is AlBurhan itself, or takes AlBurhan as a Lake package:
    Lake then finds it, and this package's copy must stay out of the way."""
    if (root / "AlBurhan.lean").is_file() or (root / ".lake" / "packages" / "alburhan").is_dir():
        return True
    try:
        return '"alburhan"' in (root / "lake-manifest.json").read_text(encoding="utf-8").lower()
    except OSError:
        return False


def lean_env(root: Path, base: dict | None = None) -> dict:
    """Lean's environment for a project: this package's AlBurhan on Lean's
    search path, and, in a folder that names no Lean version, the version
    AlBurhan was built with."""
    env = dict(os.environ if base is None else base)
    if has_own_alburhan(root):
        return env
    for var in ("LEAN_PATH", "LEAN_SRC_PATH"):
        env[var] = os.pathsep.join(p for p in (env.get(var), str(LIB)) if p)
    if not project_toolchain(root):
        env["ELAN_TOOLCHAIN"] = LEAN_VERSION
    return env


def lsp_command(root: Path) -> list[str]:
    """`lake serve` in a Lake project, plain `lean --server` in a folder of files."""
    if (root / "lakefile.lean").is_file() or (root / "lakefile.toml").is_file():
        return [find("lake") or "lake", "serve"]
    return [find("lean") or "lean", "--server"]


def version_warning(root: Path) -> str | None:
    tc = project_toolchain(root)
    if tc and tc != LEAN_VERSION and not has_own_alburhan(root):
        return (f"This project uses Lean {tc}, but this AlBurhan package is built for {LEAN_VERSION}: "
                f"Lean will refuse `import AlBurhan`. Use {LEAN_VERSION} in lean-toolchain, "
                "or add AlBurhan to the project as a Lake package.")
    return None


# ---- The server -------------------------------------------------------------

class Bridge:
    def __init__(self, start: Path, token: str, port: int, lsp_cmd: list[str] | None = None,
                 origins: set[str] | None = None, quiet: bool = False):
        self.start = start
        self.projects_dir = start.parent if is_lake(start) else start
        self.token = token
        self.port = port
        self.lsp_cmd = lsp_cmd
        self.origins = origins if origins is not None else {PAGES_ORIGIN}
        self.quiet = quiet

    def allowed_host(self, headers: dict) -> bool:
        """Refuse other names for this address (DNS rebinding)."""
        return headers.get("host", "") in {f"127.0.0.1:{self.port}", f"localhost:{self.port}", f"[::1]:{self.port}"}

    def refusal(self, headers: dict, query: dict) -> str:
        """Why a connection is refused, or "" when it may connect."""
        if not self.allowed_host(headers):
            return "the bridge only answers on 127.0.0.1 or localhost"
        origin = headers.get("origin")
        if origin and origin not in self.origins:
            return "this web site may not use the bridge"
        given = (query.get("token") or [""])[0]
        if not (given and hmac.compare_digest(given.encode(), self.token.encode())):
            return "missing or wrong token"
        return ""

    def say(self, text: str) -> None:
        if not self.quiet:
            print(text, flush=True)

    async def handle(self, reader: asyncio.StreamReader, writer: asyncio.StreamWriter):
        try:
            head = await asyncio.wait_for(reader.readuntil(b"\r\n\r\n"), 30)
        except (asyncio.IncompleteReadError, asyncio.LimitOverrunError, asyncio.TimeoutError, ConnectionError):
            writer.close()
            return
        lines = head.decode("latin-1").split("\r\n")
        try:
            _method, target, _ = lines[0].split(" ", 2)
        except ValueError:
            writer.close()
            return
        headers = {}
        for line in lines[1:]:
            k, _, v = line.partition(":")
            if k:
                headers[k.strip().lower()] = v.strip()
        query = parse_qs(urlsplit(target).query)
        if headers.get("upgrade", "").lower() != "websocket" or "sec-websocket-key" not in headers:
            return await self.reply(writer, 200, (
                "This is AlBurhan's bridge for Katib. Open the link that `katib alburhan` printed:\n"
                f"{PAGES_URL}#bridge=…\n").encode("utf-8"))
        why = self.refusal(headers, query)
        if why:
            self.say(f"refused a connection from {headers.get('origin', 'a program')}: {why}")
            return await self.reply(writer, 403, why.encode("utf-8"))
        writer.write(("HTTP/1.1 101 Switching Protocols\r\nUpgrade: websocket\r\nConnection: Upgrade\r\n"
                      f"Sec-WebSocket-Accept: {accept_key(headers['sec-websocket-key'])}\r\n\r\n").encode("ascii"))
        await writer.drain()
        return await self.session(WebSocket(reader, writer))

    async def reply(self, writer, status: int, body: bytes):
        phrase = {200: "OK", 403: "Forbidden"}.get(status, "Error")
        writer.write((f"HTTP/1.1 {status} {phrase}\r\nContent-Type: text/plain; charset=utf-8\r\n"
                      f"Content-Length: {len(body)}\r\nConnection: close\r\n\r\n").encode("latin-1") + body)
        try:
            await writer.drain()
        finally:
            writer.close()

    # ---- One page: Lean and files ---------------------------------------

    async def session(self, ws: WebSocket):
        project = Project(self.start, self.projects_dir)
        state = {"child": None}
        self.say("Katib connected.")

        async def out(obj):
            await ws.send(json.dumps(obj, ensure_ascii=False))

        async def pump_stdout(child):
            reader = LspReader()
            while True:
                chunk = await child.stdout.read(65536)
                if not chunk:
                    break
                for m in reader.feed(chunk):
                    await out({"t": "lsp", "m": m})
            code = await child.wait()
            if state["child"] is child:
                await out({"t": "exit", "code": code})

        async def pump_stderr(child):
            while True:
                line = await child.stderr.readline()
                if not line:
                    break
                text = line.decode("utf-8", "replace").rstrip()
                if text:
                    await out({"t": "log", "line": text})

        async def start():
            stop(state["child"])
            root = project.root
            cmd = self.lsp_cmd or lsp_command(root)
            warning = version_warning(root)
            try:
                child = await asyncio.create_subprocess_exec(
                    *cmd, cwd=str(root), env=lean_env(root), stdin=asyncio.subprocess.PIPE,
                    stdout=asyncio.subprocess.PIPE, stderr=asyncio.subprocess.PIPE)
            except OSError as e:
                state["child"] = None
                await out({"t": "started", "command": " ".join(cmd)})
                await out({"t": "log", "line": f"cannot start the Lean server ({' '.join(cmd)}): {e}"})
                await out({"t": "exit", "code": None})
                return
            state["child"] = child
            asyncio.ensure_future(pump_stdout(child))
            asyncio.ensure_future(pump_stderr(child))
            await out({"t": "started", "command": " ".join(cmd)})
            if warning:
                await out({"t": "log", "line": warning})

        try:
            while True:
                msg = json.loads(await ws.receive())
                t = msg.get("t")
                if t == "start":
                    await start()
                elif t == "lsp":
                    child = state["child"]
                    if child and child.stdin and not child.stdin.is_closing():
                        child.stdin.write(frame(msg["m"]))
                        try:
                            await child.stdin.drain()
                        except ConnectionError:
                            pass
                elif t == "req":
                    try:
                        value = project.handle(msg)
                        await out({"t": "res", "id": msg.get("id"), "ok": True, "value": value})
                    except Exception as e:  # report every failure to the page
                        await out({"t": "res", "id": msg.get("id"), "ok": False, "error": str(e)})
        except (Closed, json.JSONDecodeError):
            pass
        finally:
            stop(state["child"])
            await ws.close()
            self.say("Katib disconnected.")


def stop(child):
    if child and child.returncode is None:
        try:
            child.kill()
        except ProcessLookupError:
            pass


async def serve(bridge: Bridge, ready=None):
    srv = await asyncio.start_server(bridge.handle, "127.0.0.1", bridge.port, limit=1 << 20)
    if ready:
        ready(srv)
    async with srv:
        await srv.serve_forever()
