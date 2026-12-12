"""Tests of the `pip install alburhan` package.

    cd python && python -m unittest discover -s tests
"""
import asyncio
import os
import socket
import tempfile
import unittest
from pathlib import Path
from urllib.parse import unquote

from alburhan import LIB, LEAN_VERSION
from alburhan.bridge import Bridge, lean_env, lsp_command, version_warning, has_own_alburhan, PAGES_ORIGIN
from alburhan.cli import main, katib_link


class LeanSetup(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.dir = Path(self.tmp.name)

    def tearDown(self):
        self.tmp.cleanup()

    def test_folder_of_files_gets_alburhan_and_its_lean(self):
        (self.dir / "New.brhn").write_text("قيم 1\n", encoding="utf-8")
        env = lean_env(self.dir, {"LEAN_PATH": "/other"})
        self.assertEqual(env["LEAN_PATH"].split(os.pathsep), ["/other", str(LIB)])
        self.assertEqual(env["LEAN_SRC_PATH"], str(LIB))
        self.assertEqual(env["ELAN_TOOLCHAIN"], LEAN_VERSION)
        self.assertEqual(lsp_command(self.dir)[1:], ["--server"])
        self.assertIsNone(version_warning(self.dir))

    def test_lake_project_keeps_its_lean_version(self):
        (self.dir / "lakefile.toml").write_text('name = "p"\n')
        (self.dir / "lean-toolchain").write_text(LEAN_VERSION + "\n")
        env = lean_env(self.dir, {})
        self.assertNotIn("ELAN_TOOLCHAIN", env)
        self.assertIn(str(LIB), env["LEAN_PATH"])
        self.assertEqual(lsp_command(self.dir)[1:], ["serve"])
        self.assertIsNone(version_warning(self.dir))

    def test_other_lean_version_is_explained(self):
        (self.dir / "lean-toolchain").write_text("leanprover/lean4:v4.11.0\n")
        self.assertIn("v4.11.0", version_warning(self.dir))

    def test_project_with_its_own_alburhan_is_left_alone(self):
        (self.dir / "lean-toolchain").write_text("leanprover/lean4:v4.11.0\n")
        (self.dir / "lake-manifest.json").write_text('{"packages": [{"name": "alburhan"}]}')
        self.assertTrue(has_own_alburhan(self.dir))
        self.assertEqual(lean_env(self.dir, {"PATH": "x"}), {"PATH": "x"})
        self.assertIsNone(version_warning(self.dir))


class Command(unittest.TestCase):
    def test_only_the_alburhan_word(self):
        self.assertEqual(main([]), 2)
        self.assertEqual(main(["lab"]), 2)
        self.assertEqual(main(["--help"]), 0)
        self.assertEqual(main(["--version"]), 0)

    def test_other_words_go_to_katib_when_installed(self):
        from unittest import mock
        seen = []
        fake = mock.Mock(main=lambda argv: seen.append(argv) or 0)
        with mock.patch("alburhan.cli.katib_package", return_value=(fake, "0.3.2")):
            self.assertEqual(main(["example"]), 0)
            self.assertEqual(main([]), 0)
        self.assertEqual(seen, [["example"], []])

    def test_link_to_katib_on_pages(self):
        link = katib_link(8891, "abc")
        self.assertTrue(link.startswith("https://arabiccomputerscience.github.io/Katib/#bridge="))
        self.assertEqual(unquote(link.split("#bridge=")[1]), "ws://127.0.0.1:8891/lsp?token=abc")

    def test_missing_folder(self):
        self.assertEqual(main(["alburhan", "/no/such/folder"]), 1)


class WhoMayConnect(unittest.IsolatedAsyncioTestCase):
    """Only Katib on GitHub Pages (or a program), on 127.0.0.1, with the token."""

    async def asyncSetUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        with socket.socket() as s:
            s.bind(("127.0.0.1", 0))
            self.port = s.getsockname()[1]
        self.bridge = Bridge(Path(self.tmp.name), "s3cret", self.port, quiet=True)
        self.srv = await asyncio.start_server(self.bridge.handle, "127.0.0.1", self.port)

    async def asyncTearDown(self):
        self.srv.close()
        await self.srv.wait_closed()
        self.tmp.cleanup()

    async def status(self, query="", origin=None, host=None, upgrade=True):
        reader, writer = await asyncio.open_connection("127.0.0.1", self.port)
        head = f"GET /lsp{query} HTTP/1.1\r\nHost: {host or f'127.0.0.1:{self.port}'}\r\n"
        if upgrade:
            head += ("Upgrade: websocket\r\nConnection: Upgrade\r\nSec-WebSocket-Version: 13\r\n"
                     "Sec-WebSocket-Key: dGhlIHNhbXBsZSBub25jZQ==\r\n")
        if origin:
            head += f"Origin: {origin}\r\n"
        writer.write((head + "\r\n").encode())
        await writer.drain()
        line = await reader.readline()
        writer.close()
        return int(line.split()[1])

    async def test_katib_on_pages_with_token(self):
        self.assertEqual(await self.status("?token=s3cret", PAGES_ORIGIN), 101)

    async def test_program_with_token(self):
        self.assertEqual(await self.status("?token=s3cret"), 101)

    async def test_without_or_with_wrong_token(self):
        self.assertEqual(await self.status("", PAGES_ORIGIN), 403)
        self.assertEqual(await self.status("?token=nope", PAGES_ORIGIN), 403)
        self.assertEqual(await self.status(""), 403)

    async def test_other_sites_refused_even_with_token(self):
        self.assertEqual(await self.status("?token=s3cret", "https://evil.example"), 403)
        self.assertEqual(await self.status("?token=s3cret", "https://someone.github.io"), 403)
        self.assertEqual(await self.status("?token=s3cret", "http://localhost:8000"), 403)

    async def test_other_host_name_refused(self):
        self.assertEqual(await self.status("?token=s3cret", PAGES_ORIGIN, "evil.example"), 403)

    async def test_plain_visit_explains(self):
        self.assertEqual(await self.status(upgrade=False), 200)


class WhereKatibOpens(unittest.TestCase):
    """`katib alburhan` asks: 1) on this computer (alkatib), 2) on GitHub Pages."""

    def ask(self, answers, have_katib, tty=True):
        from unittest import mock
        from alburhan.cli import choose_local
        stdin = mock.Mock(isatty=lambda: tty)
        with mock.patch("sys.stdin", stdin), mock.patch("builtins.input", side_effect=answers), \
                mock.patch("builtins.print"):
            return choose_local(False, False, have_katib)

    def test_flags_decide_without_asking(self):
        from alburhan.cli import choose_local
        self.assertTrue(choose_local(True, False, False))
        self.assertFalse(choose_local(False, True, True))

    def test_answers(self):
        self.assertTrue(self.ask(["1"], True))
        self.assertFalse(self.ask(["2"], True))
        self.assertTrue(self.ask(["١"], False))  # Arabic digit
        self.assertFalse(self.ask(["x", "٢"], True))  # asks again

    def test_enter_and_no_terminal_take_the_default(self):
        self.assertTrue(self.ask([""], True))
        self.assertFalse(self.ask([""], False))
        self.assertTrue(self.ask([], True, tty=False))
        self.assertFalse(self.ask([], False, tty=False))

    def test_local_goes_to_katib_with_the_options(self):
        from unittest import mock
        seen = []
        fake = mock.Mock(main=lambda argv: seen.append(argv) or 0)
        with mock.patch("alburhan.cli.katib_package", return_value=(fake, "0.3.2")):
            self.assertEqual(main(["alburhan", "--local", "some/folder", "--port", "9000", "--no-browser"]), 0)
        self.assertEqual(seen, [["some/folder", "--port", "9000", "--no-browser"]])

    def test_local_without_alkatib_says_how(self):
        from unittest import mock
        with mock.patch("alburhan.cli.katib_package", return_value=None), mock.patch("builtins.print"):
            self.assertEqual(main(["alburhan", "--local"]), 1)
