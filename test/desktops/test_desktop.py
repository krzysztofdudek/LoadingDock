# Taken from t3os (MIT, Copyright (c) 2026 T3 Tools Inc., see Plugins/agent-desktops/LICENSE.t3os): tests/test_desktop.py,
# from the branch orbstack-arm of github.com/krzysztofdudek/t3os. Changed for Loading Dock.
"""Tests for the daemon of the agent desktops, its sweep, its silent viewer and the google-chrome beside it.
Run: test/run desktops"""

import importlib.machinery
import importlib.util
import io
import os
import shutil
import socket
import subprocess
import sys
import tempfile
import threading
import time
import unittest
import xml.etree.ElementTree as ET
from contextlib import redirect_stderr, redirect_stdout
from pathlib import Path
from unittest import mock

PROGRAMS = Path(__file__).resolve().parents[2] / "Plugins/agent-desktops/desktops"
SIZE = "1440x900"


def load_space():
    path = str(PROGRAMS / "t3os-space")
    loader = importlib.machinery.SourceFileLoader("t3os_space", path)
    module = importlib.util.module_from_spec(importlib.util.spec_from_loader("t3os_space", loader))
    sys.dont_write_bytecode, before = True, sys.dont_write_bytecode
    try:
        loader.exec_module(module)
    finally:
        sys.dont_write_bytecode = before
    return module


class DesktopTests(unittest.TestCase):
    @unittest.skipIf(sys.version_info < (3, 10), "the daemon needs Python 3.10")
    def test_hold_closes_the_connection_on_enter_eof_and_interrupt(self):
        space = load_space()
        for end, code in (("", None), (EOFError(), "t3os-space hold: standard input closed"),
                          (KeyboardInterrupt(), 130)):
            with self.subTest(end=end), mock.patch.object(sys, "argv", ["t3os-space", "hold"]), \
                    mock.patch.object(space, "connect") as connect, \
                    mock.patch.object(space, "request", return_value={"n": 1}), \
                    mock.patch("builtins.input", side_effect=[end]), redirect_stdout(io.StringIO()):
                if code is None:
                    space.main()
                else:
                    with self.assertRaises(SystemExit) as stopped:
                        space.main()
                    self.assertEqual(stopped.exception.code, code)
                connect.return_value.__exit__.assert_called_once()

    @unittest.skipIf(sys.version_info < (3, 10), "the daemon needs Python 3.10")
    def test_hold_stops_when_the_daemon_cannot_create_a_space(self):
        space = load_space()
        with mock.patch.object(sys, "argv", ["t3os-space", "hold"]), \
                mock.patch.object(space, "connect") as connect, \
                mock.patch.object(space, "request", return_value={"error": "all 40 spaces are in use"}), \
                mock.patch("builtins.input") as wait, self.assertRaises(SystemExit) as stopped:
            space.main()
        self.assertEqual(stopped.exception.code, "all 40 spaces are in use")
        wait.assert_not_called()
        connect.return_value.__exit__.assert_called_once()

    def test_chrome_fills_the_screen_unless_the_caller_sets_a_size(self):
        script = (PROGRAMS / "google-chrome").read_text().replace("exec /usr/bin/google-chrome-stable", "echo")
        def run(*args, display=":101"):
            env = {"PATH": "/usr/bin:/bin", **({"DISPLAY": display} if display else {})}
            return subprocess.run(["sh", "-c", script, "google-chrome", *args], env=env, check=True,
                                  capture_output=True, text=True).stdout.strip()
        self.assertEqual(run("http://example.com/"), "--start-maximized http://example.com/")
        for args in (["--window-size=860,770", "x"], ["--headless=new", "x"], ["--kiosk"], ["--start-fullscreen"]):
            self.assertEqual(run(*args), " ".join(args))
        self.assertEqual(run("x", display=None), "x")

@unittest.skipIf(sys.version_info < (3, 10), "the daemon needs Python 3.10")
class SpaceDaemonTests(unittest.TestCase):
    """The bookkeeping of the daemon, with no systemd, X server or process scan."""

    def setUp(self):
        self.space = space = load_space()
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.home = Path(tmp.name)
        self.space.x_socket = lambda n: f"{tmp.name}/X{100 + n}"
        self.by_key = self.home / "by-key"
        mocks = mock.patch.multiple(space, DIR=tmp.name, SOCK=f"{tmp.name}/ctl.sock", BY_KEY=str(self.by_key),
                                    HOME=tmp.name, PLACE=tmp.name, SPACE_FILES=f"{tmp.name}/.oma/agent-desktops/cache/spaces",
                                    TOKENS=f"{tmp.name}/tokens", LINKS=f"{tmp.name}/links",
                                    des=mock.MagicMock(return_value=bytes(8)), sweep=mock.DEFAULT, in_space=mock.DEFAULT, subprocess=mock.DEFAULT,
                                    time=mock.DEFAULT, keep_awake=mock.DEFAULT, on_display=mock.DEFAULT)
        self.mocks = mocks.start()
        self.mocks["on_display"].return_value = {}
        self.mocks["subprocess"].run.return_value.stdout = ""
        self.addCleanup(mocks.stop)

    def only(self, numbers: int) -> None:
        """Leaves this many screen numbers. The real screens of the PC that runs the test do not count."""
        self.space.MAX = numbers
        self.space.listens = lambda n: False

    def test_a_folder_in_tmp_from_another_account_is_refused(self):
        self.space.own_dir()
        with mock.patch("os.getuid", return_value=os.getuid() + 1), self.assertRaises(SystemExit):
            self.space.own_dir()
        # Another account can also link the name to a folder of this user.
        (self.home / "link").symlink_to(self.home)
        with mock.patch.object(self.space, "DIR", str(self.home / "link")), self.assertRaises(SystemExit):
            self.space.own_dir()

    def test_each_screen_asks_for_its_own_password_which_goes_with_it(self):
        spaces = self.space.Spaces()
        a, b = spaces.create("Claude"), spaces.create("Codex")
        self.assertNotEqual(spaces.passwords[a], spaces.passwords[b])
        self.assertEqual(len(spaces.passwords[a]), 8)
        hidden = self.home / f".oma/agent-desktops/cache/spaces/{a}/vncpasswd"
        self.assertEqual(hidden.stat().st_mode & 0o777, 0o600)
        self.assertIn(str(hidden), self.mocks["in_space"].call_args_list[0][0])
        spaces.destroy(a)
        self.assertFalse(hidden.exists())
        self.assertNotIn(a, spaces.passwords)

    def test_a_screen_that_fails_to_start_frees_its_number(self):
        spaces = self.space.Spaces()
        self.mocks["in_space"].side_effect = [None, OSError("systemd is busy")] * (self.space.MAX + 1)
        for _ in range(self.space.MAX + 1):
            with self.assertRaisesRegex(OSError, "busy"):
                spaces.create("Claude", "session")
        self.assertEqual(spaces.live, {})

    def test_a_viewer_cannot_resize_the_screen_of_an_agent(self):
        self.space.Spaces().create("Claude")
        self.assertIn("-AcceptSetDesktopSize=0", self.mocks["in_space"].call_args_list[0][0])

    def test_chrome_uses_the_open_url_profile_only_while_the_screen_is_live(self):
        script = (PROGRAMS / "google-chrome").read_text() \
            .replace("exec /usr/bin/google-chrome-stable", "printf '%s\\n'") \
            .replace('/usr/bin/python3 "$HOME/.oma/agent-desktops/program/desktops/t3os-space" list', f"cat '{self.home}/list'")

        def run(display, *args, **env):
            (self.home / "list").write_text("".join(f"{n}\t{self.space.display(n)}\n" for n in spaces.live))
            return subprocess.check_output(
                ["sh", "-c", script, "google-chrome", *args, "http://example.com/"], text=True,
                env={"HOME": str(self.home), "DISPLAY": display, **env}).splitlines()

        spaces = self.space.Spaces()
        a, b = spaces.create("Claude"), spaces.create("Codex")
        first, second = self.space.display(a), self.space.display(b)
        default = ["--start-maximized", "http://example.com/"]
        for n, display in ((a, first), (b, second + ".0")):
            self.assertEqual(run(display), [
                f"--user-data-dir={self.home}/.oma/agent-desktops/cache/spaces/{n}/chrome", "--no-first-run",
                "--no-default-browser-check", "--password-store=basic", *default])
        self.assertEqual(run(":99"), default)
        custom = "--user-data-dir=/my profile"
        self.assertEqual(run(first, custom), ["--start-maximized", custom, "http://example.com/"])
        self.assertEqual(run(first, CHROME_USER_DATA_DIR="/mine"), default)
        self.assertEqual(run(first, "--headless=new"), ["--headless=new", "http://example.com/"])
        with mock.patch.object(self.space.shutil, "rmtree"):  # the folder stays
            spaces.destroy(a)
        self.assertEqual(run(first), default)  # xvfb-run can use the number now

    def test_the_number_of_a_closed_screen_is_given_out_last(self):
        self.only(3)
        spaces = self.space.Spaces()
        a, b = spaces.create("a"), spaces.create("b")
        spaces.destroy(b)
        spaces.destroy(a)
        self.assertNotIn(spaces.create("c"), (a, b))  # unused first
        self.assertEqual(spaces.create("d"), b)  # then the one free longest
        self.assertEqual(spaces.create("e"), a)
        with self.assertRaisesRegex(RuntimeError, "all 3 spaces"):
            spaces.create("f")

    def test_a_new_screen_never_gets_the_files_of_an_old_one(self):
        self.only(1)  # so the next screen must get the old number
        spaces = self.space.Spaces()
        n = spaces.create("Claude")
        folder = self.home / f".oma/agent-desktops/cache/spaces/{n}"
        (folder / "chrome").mkdir()
        with mock.patch.object(self.space.shutil, "rmtree"):  # as when a file cannot be deleted
            spaces.destroy(n)
            with self.assertRaises(RuntimeError):
                spaces.create("Codex")
        self.assertEqual(spaces.create("Codex"), n)
        self.assertCountEqual(folder.iterdir(), [folder / "tmp", folder / "vncpasswd"])

    def test_closing_an_old_screen_keeps_the_new_one_of_the_same_session(self):
        spaces = self.space.Spaces()
        old, new = spaces.create("Claude", "session"), spaces.create("Claude", "session")
        spaces.destroy(old)
        self.assertEqual((self.by_key / "session").read_text(), f":{100 + new}\n")
        spaces.destroy(new)
        self.assertEqual(list(self.by_key.iterdir()), [])

    def test_closing_the_newest_screen_does_not_leave_its_number_to_the_session(self):
        spaces = self.space.Spaces()
        spaces.create("Claude", "session")
        spaces.destroy(spaces.create("Claude", "session"))
        self.assertEqual(list(self.by_key.iterdir()), [])

    def test_an_app_goes_on_after_the_command_that_started_it_ends(self):
        in_space, run = load_space().in_space, self.mocks["subprocess"].run
        in_space.__globals__["subprocess"] = self.mocks["subprocess"]
        in_space(1, "bash", "-lc", "code .", unit="t3os-space-1-app.service")
        in_space(1, "openbox")
        app, own = (call.args[0] for call in run.call_args_list)
        self.assertIn("--property=ExitType=cgroup", app[:app.index("--")])
        self.assertTrue(any(word.startswith("TMPDIR=") and word.endswith("/spaces/1/tmp") for word in app))
        self.assertNotIn("--property=ExitType=cgroup", own)

    def test_a_screen_waits_for_its_session_and_for_no_other(self):
        space, spaces, killed, shell = self.space, self.space.SPACES, set(), self.by_key / "login"
        space.x_runs = lambda n: n not in killed
        server = space.Server(space.SOCK, space.Session)
        self.addCleanup(server.server_close)
        threading.Thread(target=server.serve_forever, args=(0.01,), daemon=True).start()
        self.addCleanup(server.shutdown)

        def start(key=""):
            conn = space.connect()
            self.addCleanup(conn.close)
            return space.request(conn, {"op": "create", "link": "short", "key": key})["n"], conn

        def end(conn, live, waiting):
            conn.close()
            deadline = time.monotonic() + 10
            while (set(spaces.live), set(spaces.waiting)) != (live, waiting):
                self.assertLess(time.monotonic(), deadline, (spaces.live, spaces.waiting))
                time.sleep(0.01)

        (login, first), (_, second) = start("login"), start()
        end(second, {login}, set())  # no session can ask for this one
        twin, second = start("login")  # two agents with one session
        end(first, {login, twin}, {login})
        self.assertEqual(shell.read_text(), f":{100 + twin}\n")
        self.assertEqual((self.by_key / f"login.{login}").read_text(), f":{100 + login}\n")  # for daemon() after a crash
        other, third = start("other")
        again, first = start("login")
        self.assertEqual((again, len({login, twin, other})), (login, 3))
        self.assertEqual(shell.read_text(), f":{100 + login}\n")
        end(first, {login, twin, other}, {login})
        # The end of the wait stops what has this DISPLAY, so new shell commands do not get it.
        self.assertFalse(shell.exists())
        killed.add(login)
        new, first = start("login")
        self.assertNotIn(new, (login, twin, other))
        space.KEEP_MAX = 1
        end(second, {new, twin, other}, {twin})  # the dead one closed too
        end(third, {new, other}, {other})  # the oldest goes first
        end(first, {new}, {new})
        space.KEEP = 0
        end(start("login")[1], set(), set())
        self.assertEqual(list(self.by_key.iterdir()), [])

    def test_each_screen_has_its_own_word_and_an_old_one_leads_nowhere(self):
        self.only(1)  # so the next screen gets the old number
        spaces = self.space.Spaces()
        file = self.home / "tokens/1"
        spaces.create("first")
        first = file.read_text()
        link = self.home / "links" / spaces.tokens[1]
        self.assertEqual(link.read_text(), spaces.passwords[1])
        self.assertEqual(link.stat().st_mode & 0o777, 0o600)
        self.assertEqual(first, f"{spaces.tokens[1]}: 127.0.0.1:5911\n")
        spaces.destroy(1)
        self.assertFalse(file.exists())
        self.assertFalse(link.exists())
        spaces.create("second")
        self.assertNotEqual(file.read_text(), first)

    def test_a_session_that_calls_no_tool_loses_its_screen_without_a_wait(self):
        space, spaces = self.space, self.space.SPACES
        space.x_runs = lambda n: True
        space.IDLE = 0.5
        server = space.Server(space.SOCK, space.Session)
        self.addCleanup(server.server_close)
        threading.Thread(target=server.serve_forever, args=(0.01,), daemon=True).start()
        self.addCleanup(server.shutdown)
        conn = space.connect()
        self.addCleanup(conn.close)
        # Tools of an older version, in a conversation that goes on, know of no password.
        for older in ({}, {"link": "whole"}):
            said = space.request(conn, {"op": "create", "key": "session", **older})["error"]
            self.assertIn("Start a new conversation", said)
        n = space.request(conn, {"op": "create", "link": "short", "key": "session"})["n"]
        for _ in range(4):  # a call holds it open longer than the limit
            threading.Event().wait(0.2)
            self.assertEqual(space.request(conn, {"op": "use"}), {"ok": True})
        conn.settimeout(10)
        self.assertEqual(conn.recv(1), b"")
        deadline = time.monotonic() + 10
        while n in spaces.live:
            self.assertLess(time.monotonic(), deadline, spaces.live)
            threading.Event().wait(0.01)
        self.assertEqual(spaces.waiting, {})

    def test_a_browser_that_looks_holds_a_screen_and_the_quiet_watcher_does_not(self):
        space = load_space()
        with socket.create_server(("127.0.0.1", 0)) as server:
            here = server.getsockname()
            with mock.patch.object(space, "port", return_value=here[1]), socket.create_connection(here), server.accept()[0]:
                self.assertFalse(space.somebody_looks(1))
                with socket.create_connection(here), server.accept()[0]:
                    self.assertTrue(space.somebody_looks(1))

    def test_a_number_that_something_else_uses_is_not_given_out(self):
        self.mocks["on_display"].side_effect = lambda n, kept: {4242: "7"} if n == 2 else {}
        with socket.create_server(("127.0.0.1", 0)) as program:
            ports = {1: program.getsockname()[1]}
            with mock.patch.object(self.space, "port", lambda n: ports.get(n, 0)):  # 0: any free port
                self.assertEqual(self.space.Spaces().create("Claude"), 3)

    @unittest.skipUnless(sys.platform == "linux", "abstract Unix sockets need Linux")
    def test_an_x_server_can_use_a_number_without_a_socket_file(self):
        self.only(2)
        spaces = self.space.Spaces()
        with socket.socket(socket.AF_UNIX) as server:
            server.bind("\0" + self.space.x_socket(1))
            server.listen()
            self.assertEqual(spaces.create("first"), 2)
        self.assertEqual(spaces.create("second"), 1)

    def test_the_daemon_starts_after_a_power_cut_and_forgets_only_its_old_screens(self):
        self.by_key.mkdir()
        (self.by_key / "cut").touch()  # the power went before the text was on the disk
        (self.by_key / "session").write_text(":103\n")
        (self.by_key / "waiting.4").write_text(":104\n")
        chrome = self.home / ".oma/agent-desktops/cache/spaces/3/chrome"
        chrome.mkdir(parents=True)
        with mock.patch.object(self.space, "Server") as server, mock.patch.object(self.space.os, "chmod"):
            self.space.daemon()
        server.return_value.__enter__.return_value.serve_forever.assert_called_once()
        # Not :101 to :140, because tests that run under xvfb-run use those too.
        self.assertCountEqual(self.mocks["sweep"].call_args_list, [mock.call(3, "session"), mock.call(4, "waiting")])
        self.assertEqual(list(self.by_key.iterdir()), [])
        self.assertFalse(chrome.exists())

@unittest.skipUnless(sys.platform == "linux" and sys.version_info >= (3, 10), "the daemon needs Linux and Python 3.10")
class SweepTests(unittest.TestCase):
    def test_finds_the_apps_of_a_screen_but_no_agent_with_its_own_screen(self):
        space = load_space()
        n = 1000 + os.getpid()  # no real screen has this number
        pids = {}
        with tempfile.TemporaryDirectory() as tmp:
            # Real processes: copies of Bash. Each starts the next one, and the last one waits.
            script = Path(tmp, "script")
            script.write_text('echo $$; shift; if [ $# -gt 0 ]; then "${0%/*}/$1" "$0" "$@"; else read -r _; fi; :\n')
            long = "a" + "\N{CJK UNIFIED IDEOGRAPH-684C}" * 6  # Linux cuts it inside a letter
            for name in ("codex", "app", "timeout", "tmux: server", long):
                shutil.copy(shutil.which("bash"), Path(tmp, name))
            for names in (["codex", "app"], ["app", "codex"], ["timeout"], ["tmux: server", "app"], [long]):
                process = subprocess.Popen([Path(tmp, names[0]), script, *names], stdin=subprocess.PIPE,
                                           stdout=subprocess.PIPE, text=True, env={"DISPLAY": space.display(n)})
                self.addCleanup(process.communicate)  # ends them all, because the last one reads
                pids.update({int(process.stdout.readline()): f"{names[0]} > {name}" for name in names})
            found = {pids[pid] for pid in space.on_display(n)}
            self.assertEqual(found, {"app > app", "tmux: server > app", f"{long} > {long}"})
            self.assertEqual(set(space.on_display(n, kept=True)), set(pids))

    def test_finds_session_parent_loops_and_screen_suffixes_without_partial_matches(self):
        for far, agent, named in ((0, "claude", "CLAUDE_CODE_SESSION_ID"), (1, "codex", "CODEX_THREAD_ID"),
                                  (2, "copilot", "COPILOT_AGENT_SESSION_ID")):
            with self.subTest(agent=agent):
                self.finds_loops_of(agent, named, 2000 + os.getpid() + far * 10_000_000)

    def finds_loops_of(self, agent, named, n):
        space = load_space()
        key = f"session-{n}"
        disp = space.display(n)
        with tempfile.TemporaryDirectory() as tmp:
            # Chain: agent (key) -> loop (key) -> timeout (key) -> app (key, DISPLAY=:N.0)
            script = Path(tmp, "chain")
            script.write_text(
                'echo $$; name=$1; shift\n'
                'if [ $# -gt 0 ]; then\n'
                '  if [ "$1" = app ]; then export DISPLAY="$TARGET_DISPLAY"; fi\n'
                '  "${0%/*}/$1" "$0" "$@"\n'
                'else\n'
                '  read -r _\n'
                'fi; :\n'
            )
            for exe in (agent, "loop", "timeout", "app", "decoy"):
                shutil.copy(shutil.which("bash"), Path(tmp, exe))
            chain = subprocess.Popen(
                [Path(tmp, agent), script, agent, "loop", "timeout", "app"],
                stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True,
                env={named: key, "TARGET_DISPLAY": f"{disp}.0"},
            )
            self.addCleanup(chain.communicate)
            roles = {int(chain.stdout.readline()): role for role in (agent, "loop", "timeout", "app")}
            # Decoys with prefix/suffix traps on DISPLAY must not match.
            for env in ({"FOO_DISPLAY": disp}, {"DISPLAY": f"{disp}0"}, {"DISPLAY": f"{disp}.00"}):
                decoy = subprocess.Popen(
                    [Path(tmp, "decoy"), script, "decoy"],
                    stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True, env=env,
                )
                self.addCleanup(decoy.communicate)
                decoy.stdout.readline()
            found = {roles[pid] for pid in space.on_display(n, key=key)}
            self.assertEqual(found, {"app", "loop"})
            # Without the session key, only the app with DISPLAY is returned.
            self.assertEqual({roles[pid] for pid in space.on_display(n)}, {"app"})


@unittest.skipUnless(sys.platform == "linux" and sys.version_info >= (3, 10), "the daemon needs Linux and Python 3.10")
class SilentViewerTests(unittest.TestCase):
    """The viewer that keeps a screen at full speed, against a small VNC server."""

    CHALLENGE = b"0123456789abcdef"
    ANSWER = bytes.fromhex("5645abeb5f1e6475e8feb11beb66ea19")  # for the password "password", from openssl

    def setUp(self):
        self.space = load_space()
        self.server = socket.create_server(("127.0.0.1", 0))
        self.addCleanup(self.server.close)
        self.server.settimeout(10)
        patch = mock.patch.object(self.space.time, "sleep")
        patch.start()
        self.addCleanup(patch.stop)

    def start(self):
        port = self.server.getsockname()[1]
        viewer = threading.Thread(target=self.space.keep_awake, args=(port, "password"), daemon=True)
        viewer.start()
        return viewer

    def log_in(self, result):
        conn = self.server.accept()[0]
        self.addCleanup(conn.close)
        conn.settimeout(10)
        conn.sendall(b"RFB 003.008\n")
        self.assertEqual(conn.recv(12), b"RFB 003.008\n")
        conn.sendall(b"\x01\x02")
        self.assertEqual(conn.recv(1), b"\x02")
        conn.sendall(self.CHALLENGE)
        self.assertEqual(conn.recv(16), self.ANSWER)
        conn.sendall(result.to_bytes(4, "big"))
        return conn

    def test_a_password_is_hidden_as_vncpasswd_hides_it(self):
        self.assertEqual(self.space.des(self.space.VNC_KEY, b"password", encrypt=True),
                         bytes.fromhex("dbd83cfd727a1458"))  # vncpasswd -f <<<password

    def test_it_logs_in_shares_the_screen_and_never_asks_for_a_picture(self):
        viewer = self.start()
        conn = self.log_in(0)
        self.assertEqual(conn.recv(1), b"\x01")
        conn.sendall(bytes(24) + b"\x02")  # the size and name of the screen, then a bell
        conn.settimeout(0.3)
        with self.assertRaises(TimeoutError):
            conn.recv(1)
        conn.close()
        viewer.join(10)
        self.assertFalse(viewer.is_alive())

    def test_it_does_not_try_a_wrong_password_again(self):
        # Xvnc would block this address after a few tries, and real viewers with it.
        with redirect_stderr(io.StringIO()) as err:
            viewer = self.start()
            self.log_in(1)
            viewer.join(10)
        self.assertFalse(viewer.is_alive())
        self.assertIn("wrong VNC password", err.getvalue())

if __name__ == "__main__":
    unittest.main()
