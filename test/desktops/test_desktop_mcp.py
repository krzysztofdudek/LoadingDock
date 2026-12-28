# Taken from t3os (MIT, Copyright (c) 2026 T3 Tools Inc., see Plugins/agent-desktops/LICENSE.t3os): tests/test_desktop_mcp.py,
# from the branch orbstack-arm of github.com/krzysztofdudek/t3os. Changed for Loading Dock.
"""Tests for the desktop MCP server's stdio protocol and tools. They need no screen.
Run: test/run desktops"""

import importlib.util
import json
import os
import socket
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path
from unittest import mock

SERVER = Path(__file__).resolve().parents[2] / "Plugins/agent-desktops/desktops/desktop_mcp.py"


def load_server():
    spec = importlib.util.spec_from_file_location("desktop_mcp", SERVER)
    server = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(server)
    return server


def talk(*messages: dict) -> dict:
    """Sends messages to a fresh server and returns its replies by id."""
    lines = "".join(json.dumps({"jsonrpc": "2.0", **m}) + "\n" for m in messages)
    out = subprocess.run([sys.executable, str(SERVER)], input=lines, capture_output=True, text=True,
                         timeout=10).stdout
    return {r["id"]: r for r in map(json.loads, out.splitlines())}


@unittest.skipIf(sys.version_info < (3, 10), "the server needs Python 3.10")
class DesktopMcpTests(unittest.TestCase):
    def test_tools_have_schemas_from_their_signatures(self):
        replies = talk({"id": 0, "method": "initialize", "params": {"protocolVersion": "2025-06-18"}},
                       {"method": "notifications/initialized"},
                       {"id": 1, "method": "tools/list"})
        self.assertIn("instructions", replies[0]["result"])
        tools = {t["name"]: t for t in replies[1]["result"]["tools"]}
        click = tools["click"]["inputSchema"]
        self.assertEqual(click["required"], ["x", "y"])
        self.assertEqual(click["properties"]["count"], {"type": "integer"})
        self.assertEqual(tools["wait"]["inputSchema"]["properties"]["seconds"], {"type": "number"})

    def test_tool_errors_are_results_and_unknown_methods_are_errors(self):
        replies = talk({"id": 1, "method": "tools/call", "params": {"name": "nope", "arguments": {}}},
                       {"id": 2, "method": "resources/list"})
        self.assertTrue(replies[1]["result"]["isError"])
        self.assertEqual(replies[2]["error"]["code"], -32601)

    def test_the_link_goes_over_the_private_network_when_the_port_is_open_there_and_else_over_ssh(self):
        server = load_server()
        with tempfile.TemporaryDirectory() as tmp, mock.patch.object(server, "PLACE", tmp), \
                mock.patch.object(server.os, "uname") as uname, mock.patch.object(subprocess, "check_output") as status:
            uname.return_value.nodename = "booth"
            Path(tmp, "config").mkdir()
            port = Path(tmp, "config/port")
            port.write_text("6080\n")
            served = {"Web": {"booth.example.ts.net:6080": {"Handlers": {"/": {"Proxy": "http://127.0.0.1:6080"}}}}}
            status.return_value = json.dumps(served).encode()
            self.assertEqual(server.link("word"), ("https://booth.example.ts.net:6080/s/word", ""))
            for other in (b"{}", b"null", json.dumps(served).replace("127.0.0.1:6080", "127.0.0.1:3000").encode()):
                status.return_value = other
                self.assertIn("ssh -L 6080:localhost:6080 booth@orb", server.link("word")[1])
                self.assertEqual(server.link("word")[0], "http://localhost:6080/s/word")
            port.write_text("\n")
            status.reset_mock()
            self.assertEqual(server.link("word")[0], "http://localhost:6080/s/word")
            status.assert_not_called()

    def test_the_person_gets_a_link_to_look_and_one_to_use_and_neither_holds_a_password(self):
        server = load_server()
        screen = {"n": 1, "display": ":101", "token": "word", "password": "secret12"}
        with mock.patch.object(server, "current", return_value=screen), mock.patch.object(server, "check_screen"), \
                mock.patch.object(server, "link", return_value=("https://booth.example.ts.net:6080/s/word", "")):
            said = server.screen_info()
        self.assertIn(" https://booth.example.ts.net:6080/s/word . ", said)
        self.assertIn(" https://booth.example.ts.net:6080/s/word/hands .", said)
        self.assertNotIn("secret12", said)
        self.assertIn('"open" of a step or into "links", not into the text', said)

    def test_each_tool_call_on_an_open_desktop_says_that_it_is_still_in_use(self):
        server = load_server()
        server.space.update(n=1, display=":101")
        with mock.patch.multiple(server, owned=lambda: True, answers=lambda path: True, daemon=mock.DEFAULT) as mocks:
            self.assertEqual(server.display(), ":101")
            mocks["daemon"].assert_called_once_with({"op": "use"})

    def test_click_answers_after_x_shows_the_button_as_released(self):
        server = load_server()
        with mock.patch.object(server, "run", side_effect=[b"", subprocess.TimeoutExpired("X", 15)]) as run:
            with self.assertRaisesRegex(RuntimeError, "did not arrive"):
                server.click(20, 30, "right")
        self.assertEqual(run.call_args_list, [
            mock.call("xdotool", "mousemove", "20", "30", "click", "--repeat", "1", "3"),
            mock.call(sys.executable, "-IS", str(SERVER.with_name("wait_button.py")), "3", timeout=15)])

        def new_screen(*args, **kwargs):  # the old one died after the click
            if args[0] == sys.executable:
                server.notices.append("Your old screen is gone.")

        with mock.patch.object(server, "run", side_effect=new_screen):
            self.assertEqual(server.click(20, 30), "ok\nYour old screen is gone.")

    def test_text_outside_ascii_gets_its_own_keys_before_it_is_typed(self):
        server = load_server()
        server.display = lambda: ":101"
        calls = []

        def run(*args: str, timeout: float = 30) -> bytes:
            calls.append(args)
            return b"keycode   8 =\nkeycode  38 = a A a A\nkeycode  97 =\n" if args[1] == "-pke" else b""

        with mock.patch.object(server, "run", run), mock.patch.object(server, "KEYS_WAIT", 0):
            server.type_text("plain")
            self.assertEqual([c[-1] for c in calls], ["plain"])  # ASCII needs no new keys
            calls.clear()
            server.type_text("\u00e9")
            self.assertEqual(calls[-1], ("xmodmap", "-e", "keycode 8 = "))  # not the unused key 97
            calls.clear()
            server.type_text("\u00e9a\u0436\x92\u00e9\U0001f680b")  # 3 characters, 2 spare keys. \x92 has no key name
        self.assertEqual([c[-1] if c[0] == "xdotool" else c[2::2] for c in calls[1:]], [
            ("keycode 8 = U00E9", "keycode 97 = U0436"), "\u00e9a\u0436\x92\u00e9",
            ("keycode 8 = U1F680",), "\U0001f680b",
            ("keycode 8 = ", "keycode 97 = ")])

    def test_a_line_break_types_a_return_key(self):
        server = load_server()
        typed = []
        with mock.patch.object(server, "type_keys", typed.append):
            server.display = lambda: ":99"
            server.type_text("one\ntwo\r\n\nfour")
        self.assertEqual(typed, ["one\rtwo\r\rfour"])  # GTK ignores the Linefeed that xdotool makes of \n

    def test_key_reports_a_name_xdotool_ignored_even_when_it_exits_zero(self):
        server = load_server()
        server.display = lambda: ":101"
        server.notices.append("Your old screen is gone.")
        warning = b"(symbol) No such key name 'cmd'. Ignoring it.\n"
        with mock.patch.object(subprocess, "run") as run:
            run.return_value = subprocess.CompletedProcess([], 0, b"", warning * 2)
            with self.assertRaises(RuntimeError) as error:
                server.key("cmd+a")
            self.assertEqual(str(error.exception).count("No such key name 'cmd'"), 1)
            self.assertIn("Other keys may have been pressed.", str(error.exception))
            self.assertIn("Your old screen is gone.", str(error.exception))
            run.return_value = subprocess.CompletedProcess([], 0, b"", b"")
            self.assertEqual(server.key("ctrl+a"), "ok")

    def test_drag_ends_with_three_motions_over_the_target(self):
        server = load_server()
        server.display = lambda: ":101"
        for x2 in (0, 1, 2, 1439):
            with mock.patch.object(subprocess, "run") as run:
                run.return_value = subprocess.CompletedProcess([], 0, b"", b"")
                server.drag(400, 300, x2, 80)
            held = " ".join(run.call_args.args[0]).split("mousedown 1")[1].split("mouseup 1")[0]
            moves = [tuple(map(int, m.split()[:2])) for m in held.split("mousemove ")[1:]]
            self.assertEqual(moves[-1], (x2, 80))
            for (x, y), (after, _) in zip(moves[-3:], moves[-2:]):
                self.assertEqual((abs(x - after), y), (1, 80))
            self.assertTrue(all(0 <= x < 1440 for x, _ in moves), moves)

    def test_windows_gives_the_place_on_the_screen_and_skips_a_window_that_closed(self):
        server = load_server()
        server.display = lambda: ":101"

        def run(args, **_):
            out, code = "", 0
            if "_NET_CLIENT_LIST" in args:
                out = "_NET_CLIENT_LIST(WINDOW): window id # 0x40000c, 0x60000c\n"
            elif args[1] == "getwindowname":
                out = "notes\n"
            elif args[1] == "getwindowgeometry":  # what xdotool says about the same window
                out = "WINDOW=4194316\nX=4\nY=24\nWIDTH=604\nHEIGHT=289\nSCREEN=0\n"
            elif args[0] == "xwininfo":
                code = int("0x60000c" in args)
                out = ('\nxwininfo: Window id: 0x40000c "notes"\n\n  Absolute upper-left X:  2\n'
                       "  Absolute upper-left Y:  -4\n  Relative upper-left X:  2\n  Relative upper-left Y:  28\n"
                       "  Width: 604\n  Height: 289\n  Border Width: 0\n")
            return subprocess.CompletedProcess(args, code, out, "")

        with mock.patch.object(subprocess, "run", run):
            self.assertEqual(server.windows(), "0x40000c 2 -4 604 289 notes")

    @unittest.skipUnless(sys.platform == "linux", "needs /proc")
    def test_screenshot_fails_when_its_screen_is_replaced_during_it(self):
        server = load_server()
        alive, dies = [True], [False]  # the X server, and whether it dies after the next capture

        def run(*args: str) -> bytes:
            server.display()
            if dies.pop():
                alive[0] = False
            dies.append(False)
            return b"png"

        def daemon(msg: dict) -> dict:
            alive[0] = alive[0] or msg["op"] == "create"
            return {"n": 1, "display": ":101", "conn": object()}  # the old number can be free again

        with mock.patch.multiple(server, run=run, daemon=daemon, drop=server.space.clear, owned=lambda: True,
                                 answers=lambda path: alive[0], app_windows=lambda *a, **k: ["0x1"]):
            server.display()
            dies[0] = True
            with self.assertRaisesRegex(RuntimeError, "(?s)replaced.*old screen is gone"):
                server.screenshot()
            self.assertEqual(server.screenshot().data, b"png")

    def test_one_non_utf8_title_does_not_hide_the_other_windows(self):
        server = load_server()
        server.display = lambda: ":101"
        titles = {"0x1": b"M\xfcller\n", "0x2": "café\n".encode()}

        def run(args, **kwargs):
            if args[1] == "getwindowname":
                out = titles[args[2]].decode(errors=kwargs.get("errors", "strict"))
            else:
                out = "  Absolute upper-left X:  1\n  Absolute upper-left Y:  2\n  Width: 30\n  Height: 40\n"
            return subprocess.CompletedProcess(args, 0, out, "")

        with mock.patch.object(server, "xprop", side_effect=["window id # 0x1, 0x2", "", ""]), \
                mock.patch.object(subprocess, "run", run):
            self.assertEqual(server.windows(), "0x1 1 2 30 40 M\ufffdller\n0x2 1 2 30 40 café")

    def test_the_socket_file_of_a_killed_x_server_is_not_a_screen(self):
        server = load_server()
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp, "X101")
            with socket.socket(socket.AF_UNIX) as x:
                x.bind(str(path))
                x.listen()
                self.assertTrue(server.answers(str(path)))
            self.assertTrue(path.exists())
            self.assertFalse(server.answers(str(path)))

    @unittest.skipUnless(sys.platform == "linux", "needs /proc")
    def test_apps_still_open_after_the_session_folder_is_removed(self):
        server = load_server()
        self.addCleanup(os.chdir, os.getcwd())
        with tempfile.TemporaryDirectory() as tmp:
            work = Path(tmp).resolve() / "worktree"
            work.mkdir()
            os.chdir(work)
            work.rmdir()
            with mock.patch.object(server, "owned", return_value=False), \
                    mock.patch.object(server, "daemon", return_value={"n": 1, "display": ":101"}) as daemon:
                server.launch("xterm")
                self.assertEqual(daemon.call_args.args[0]["cwd"], "/")
                work.mkdir()  # the branch with this folder is back
                server.launch("xterm")
                self.assertEqual(daemon.call_args.args[0]["cwd"], str(work))

    def test_function_keys_are_sent_by_keycode_because_xdotool_adds_alt_to_their_names(self):
        server = load_server()
        calls = []

        def run(*args: str, timeout: float = 30) -> bytes:
            calls.append(args)
            return (b"keycode  67 = F1 F1 F1 F1 F1 F1 XF86Switch_VT_1\nkeycode  70 = F4 F4\n"
                    b"keycode  76 = F10 F10\nkeycode  86 = KP_Add KP_Add\n") if args[0] == "xmodmap" else b""

        with mock.patch.object(server, "run", run):
            server.key("F1 alt+F4 ctrl+shift+F10 KP_Add F13 a")
            self.assertEqual(calls.pop(), ("xdotool", "key", "--", "67", "alt+70", "ctrl+shift+76", "86", "F13", "a"))
            calls.clear()
            server.key("ctrl+l XF86Reload Return")
            self.assertEqual(calls, [("xdotool", "key", "--", "ctrl+l", "XF86Reload", "Return")])

    def test_each_program_names_its_own_conversation_also_in_a_shell_of_another(self):
        server = load_server()
        both = {"CLAUDE_CODE_SESSION_ID": "of-claude", "COPILOT_AGENT_SESSION_ID": "of-copilot"}
        for agent, names, key in (("claude", both, "of-claude"), ("copilot", both, "of-copilot"), ("codex", both, ""),
                                  ("copilot", {}, ""), ("claude", {"CLAUDE_CODE_SESSION_ID": "of-claude"}, "of-claude")):
            with self.subTest(agent=agent, names=names), mock.patch.object(server, "agent", return_value=agent), \
                    mock.patch.dict(os.environ, names):
                for other in both.keys() - names.keys():
                    os.environ.pop(other, None)
                self.assertEqual(server.key_from_environment(), key)

    def test_a_second_conversation_of_codex_never_gets_the_desktop_of_the_first(self):
        server = load_server()
        said = []
        with mock.patch.object(server, "send", said.append), mock.patch.object(server.time, "sleep"):
            for thread in ("one", "one", "two"):
                server.call(1, {"name": "wait", "_meta": {"threadId": thread}})
        self.assertEqual([bool(one["result"].get("isError")) for one in said], [False, False, True])
        self.assertIn("another conversation", said[2]["result"]["content"][0]["text"])
        self.assertEqual(server.session["key"], "one")

    def test_an_agent_hears_whether_its_helpers_share_the_desktop(self):
        for client, words in (("codex-mcp-client", "each helper gets one of its own"), ("other", "shared with your helpers")):
            said = talk({"id": 0, "method": "initialize", "params": {"clientInfo": {"name": client}}})
            self.assertIn(words, said[0]["result"]["instructions"])

    def test_a_folder_in_tmp_from_another_account_is_refused(self):
        spec = importlib.util.spec_from_file_location("desktop_mcp", SERVER)
        server = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(server)
        with tempfile.TemporaryDirectory() as tmp:
            server.SPACES = tmp
            with self.assertRaisesRegex(RuntimeError, "does not answer"):  # this user's, no service
                server.daemon({"op": "list"})
            with mock.patch("os.getuid", return_value=os.getuid() + 1), \
                    self.assertRaisesRegex(RuntimeError, "does not belong"):
                server.daemon({"op": "list"})


if __name__ == "__main__":
    unittest.main()
