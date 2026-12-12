"""`katib alburhan`: open Katib, the AlBurhan editor, on this folder.

    katib alburhan [folder or file]   a page in the browser asks where Katib opens:
                                      1) on this computer, like Jupyter, no internet
                                         needed (pip install alkatib), or
                                      2) on GitHub Pages, with a bridge to Lean here
    katib alburhan --local            1) without asking
    katib alburhan --online           2) without asking
    katib alburhan --port 9000        first port to try
    katib alburhan --no-browser       only print the link
    katib alburhan --yes              install Lean without asking if it is missing

Like `jupyter lab`: it runs until Ctrl+C. Katib itself is the web page
https://arabiccomputerscience.github.io/Katib/; nothing of it is installed.
With `pip install alkatib` (Katib with its page, offline), the same `katib`
command also opens folders the Katib way: `katib [folder]`.
"""
from __future__ import annotations

import argparse
import asyncio
import errno
import os
import platform
import secrets
import shutil
import socket
import subprocess
import sys
import webbrowser
from pathlib import Path
from urllib.parse import quote

from . import __version__, LIB, LEAN_VERSION
from .bridge import Bridge, PAGES_URL, PAGES_ORIGIN, serve, has_own_alburhan
from .lean import ensure_lean, find, toolchain_installed, install_toolchain, ask, install_elan, project_toolchain
from .project import is_lake

USAGE = "usage: katib alburhan [folder or file] [--local | --online] [--port N] [--no-browser] [--yes]"


def project_root(path: Path) -> Path:
    """A .lean or .brhn file opens the project that holds it."""
    if path.is_file():
        folder = path.parent
        for p in [folder, *folder.parents]:
            if is_lake(p):
                return p
        return folder
    return path


def free_port(start: int) -> int:
    for port in range(start, start + 50):
        with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as s:
            try:
                s.bind(("127.0.0.1", port))
                return port
            except OSError as e:
                if e.errno not in (errno.EADDRINUSE, getattr(errno, "WSAEADDRINUSE", -1), errno.EACCES):
                    raise
    raise SystemExit(f"No free port between {start} and {start + 49}; choose one with --port.")


def katib_link(port: int, token: str) -> str:
    bridge = f"ws://127.0.0.1:{port}/lsp?token={token}"
    return PAGES_URL + "#bridge=" + quote(bridge, safe="")


def open_browser(url: str) -> None:
    """The default browser; in WSL, the Windows one (WSL has none of its own)."""
    if "microsoft" in platform.uname().release.lower() and shutil.which("powershell.exe"):
        try:
            subprocess.run(["powershell.exe", "-NoProfile", "-Command", f"Start-Process '{url}'"],
                           stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=30)
            return
        except (OSError, subprocess.SubprocessError):
            pass
    try:
        webbrowser.open(url)
    except Exception:
        pass


def ensure_alburhan_lean(root: Path, yes: bool) -> None:
    """Lean for this folder: the project's own version, or, in a folder that
    names none, the version this AlBurhan is built with."""
    if project_toolchain(root) or has_own_alburhan(root):
        ensure_lean(root, yes=yes)
        return
    if not find("elan"):
        if find("lean") or find("lake"):
            print(f"Lean is installed without elan: make sure it is {LEAN_VERSION}, the version AlBurhan is built with.")
            return
        print("Lean is not installed on this computer.")
        if not ask("Install elan, Lean's installer, in your user folder now?", yes):
            print("Katib opens without Lean: you can edit files, but no checking, goals or errors.")
            return
        if not install_elan():
            print("elan could not be installed. See https://lean-lang.org/install/ to install it by hand.")
            return
    if not toolchain_installed(LEAN_VERSION):
        print(f"AlBurhan needs Lean {LEAN_VERSION}, which is not installed yet.")
        if ask(f"Download Lean {LEAN_VERSION} now (a few hundred MB)?", yes) and not install_toolchain(LEAN_VERSION):
            print(f"Lean {LEAN_VERSION} could not be installed.")


def katib_package():
    """The `katib` module of `pip install alkatib` (Katib with its page, offline), or None."""
    try:
        from katib import cli as katib_cli, __version__ as katib_version
        return katib_cli, katib_version
    except ImportError:
        return None


def main(argv: list[str] | None = None) -> int:
    """The `katib` command. `katib alburhan …` is this package's; anything
    else (`katib [folder]`, `katib example`) goes to Katib's own package when
    it is installed (`pip install alkatib`), so the two never fight over the
    command."""
    argv = sys.argv[1:] if argv is None else argv
    katib = katib_package()
    if argv[:1] in (["--version"], ["-V"]):
        print(f"alburhan {__version__} (Lean {LEAN_VERSION})")
        if katib:
            print(f"katib {katib[1]} (pip install alkatib)")
        return 0
    if argv[:1] != ["alburhan"]:
        if katib:
            return katib[0].main(argv)
        print(USAGE)
        print("Opens Katib, the AlBurhan editor, on a folder of this computer.")
        print("For `katib [folder]` with the editor on this computer (offline): pip install alkatib")
        return 0 if argv[:1] in (["-h"], ["--help"]) else 2
    ap = argparse.ArgumentParser(prog="katib alburhan",
                                 description="Open Katib, the AlBurhan editor, with Lean on this computer. "
                                             "A page in the browser asks where: on this computer (alkatib, "
                                             "no internet needed) or on GitHub Pages.")
    ap.add_argument("path", nargs="?", default=".", help="a folder, or a .brhn / .lean file in it (default: this folder)")
    where = ap.add_mutually_exclusive_group()
    where.add_argument("--local", action="store_true",
                       help="Katib on this computer, like Jupyter (pip install alkatib; works without internet), without asking")
    where.add_argument("--online", action="store_true", help=f"Katib on GitHub Pages ({PAGES_URL}), without asking")
    ap.add_argument("--port", type=int, default=None, help="first port to try")
    ap.add_argument("--no-browser", action="store_true", help="do not open the browser, only print the link")
    ap.add_argument("--yes", action="store_true", help="install Lean without asking if it is missing")
    ap.add_argument("--version", action="version", version=f"alburhan {__version__} (Lean {LEAN_VERSION})")
    a = ap.parse_args(argv[1:])

    if hasattr(sys.stdout, "reconfigure"):
        try:
            # Arabic paths in a Windows console; each line at once, also into a file or a pipe
            sys.stdout.reconfigure(encoding="utf-8", errors="replace", line_buffering=True)
        except Exception:
            pass

    if a.local:
        if not katib:
            print("Katib on this computer comes with `pip install alkatib` (once, with internet).")
            print("Or open it online: katib alburhan --online")
            return 1
        rest = [a.path] + (["--port", str(a.port)] if a.port else []) \
            + (["--no-browser"] if a.no_browser else []) + (["--yes"] if a.yes else [])
        return katib[0].main(rest)

    path = Path(a.path).expanduser()
    if not path.exists():
        print(f"Not found: {path}")
        return 1
    start = project_root(path.resolve())
    if not (LIB / "AlBurhan.olean").is_file():
        print("This copy of alburhan has no built library (alburhan/lib). Build the package with python/build.sh.")
        return 1
    file = None
    if path.is_file():
        try:
            file = path.resolve().relative_to(start).as_posix()
        except ValueError:
            pass

    lsp_env = os.environ.get("KATIB_LSP_CMD") or os.environ.get("ALBURHAN_LSP_CMD")
    lsp_cmd = lsp_env.split() if lsp_env else None
    if not lsp_cmd:
        ensure_alburhan_lean(start, a.yes)

    if a.online:
        return run_online(start, lsp_cmd, a)
    return run_chooser(start, file, lsp_cmd, katib, a)


def run_online(start: Path, lsp_cmd, a) -> int:
    origins = set((os.environ.get("KATIB_PAGES_ORIGINS") or PAGES_ORIGIN).split())
    token = os.environ.get("KATIB_TOKEN") or secrets.token_hex(24)
    port = free_port(a.port or 8891)
    link = katib_link(port, token)

    def ready(_srv):
        print(f"AlBurhan {__version__} (Lean {LEAN_VERSION}): {start}")
        print("Open Katib with this link (it is only for you, keep it private):")
        print(f"    {link}")
        print("Press Ctrl+C to stop.")
        if not a.no_browser:
            open_browser(link)

    bridge = Bridge(start, token, port, lsp_cmd, origins)
    try:
        asyncio.run(serve(bridge, ready))
    except KeyboardInterrupt:
        print("\nStopped.")
    return 0


def run_chooser(start: Path, file, lsp_cmd, katib, a) -> int:
    """A page in the browser asks where Katib opens (a terminal cannot show
    Arabic right to left)."""
    from .chooser import Chooser, run
    if katib:
        from katib.server import STATIC
        if not (STATIC / "index.html").is_file():
            katib = None  # a copy of Katib without its page
    token = secrets.token_hex(24)
    port = free_port(a.port or 8892)
    url = f"http://127.0.0.1:{port}/?token={token}"
    chooser = Chooser(start, file, token, port, lsp_cmd, katib)

    def ready(_srv):
        print(f"AlBurhan {__version__} (Lean {LEAN_VERSION}): {start}")
        print("Choose where Katib opens, on this page (it is only for you, keep it private):")
        print(f"    {url}")
        print("  1) on this computer, no internet needed" + ("" if katib else " (needs: pip install alkatib)"))
        print("  2) online, on GitHub Pages")
        print("Next time: katib alburhan --local, or --online. Press Ctrl+C to stop.")
        if not a.no_browser:
            open_browser(url)

    try:
        asyncio.run(run(chooser, ready))
    except KeyboardInterrupt:
        print("\nStopped.")
    return 0
