"""Tests for who may open the page of the desktops. websockify is invented here. Run: test/run desktops"""

import importlib.util
import io
import sys
import tempfile
import types
import unittest
from email.message import Message
from pathlib import Path
from unittest import mock

PROGRAM = Path(__file__).resolve().parents[2] / "Plugins/agent-desktops/desktops/door_for.py"


class Refused(Exception):
    def __init__(self, response_msg):
        super().__init__(response_msg)


def load(handler):
    invented = types.ModuleType("websockify.auth_plugins")
    invented.AuthenticationError = Refused
    proxy = types.ModuleType("websockify.websocketproxy")
    proxy.ProxyRequestHandler = handler
    spec = importlib.util.spec_from_file_location("door_for", PROGRAM)
    module = importlib.util.module_from_spec(spec)
    with mock.patch.dict(sys.modules, {"websockify": types.ModuleType("websockify"),
                                       "websockify.auth_plugins": invented, "websockify.websocketproxy": proxy}), \
            mock.patch.object(sys, "dont_write_bytecode", True):
        spec.loader.exec_module(module)
    return module


class Handler:
    """What door_for uses of the handler of websockify."""

    def do_GET(self):
        self.sent.append("file")

    do_HEAD = do_GET

    def __init__(self, path, command="GET", refused=False):
        self.path, self.command, self.refused = path, command, refused
        self.sent, self.headers, self.wfile = [], {}, io.BytesIO()

    def auth_connection(self):
        if self.refused:
            raise Refused("Forbidden")

    def log_message(self, form, *said):
        self.sent.append(form % said)

    def send_response_only(self, code):
        self.sent.append(code)

    def send_header(self, name, value):
        self.headers[name] = value

    def end_headers(self):
        pass


class DoorTests(unittest.TestCase):
    def test_only_the_listed_addresses_and_this_computer_get_in(self):
        module = load(type("Copy", (Handler,), {}))
        with tempfile.NamedTemporaryFile("w") as listed:
            listed.write("192.0.2.7\n2001:db8::7\n")
            listed.flush()
            door = module.DoorFor(listed.name)

            def ask(*said, origin=None, host="booth.example.ts.net:6080"):
                headers = Message()
                headers["Host"] = host
                if origin is not None:
                    headers["Origin"] = origin
                for one in said:
                    headers["X-Forwarded-For"] = one
                door.authenticate(headers, None, None)

            for said in ((), ("192.0.2.7",), ("2001:db8::7",)):
                with self.subTest(said=said):
                    ask(*said)
            for said in (("192.0.2.8",), ("",), ("192.0.2.7, 192.0.2.8",), ("192.0.2.7", "192.0.2.8")):
                with self.subTest(said=said), self.assertRaises(Refused):
                    ask(*said)
            ask("192.0.2.7", origin="https://booth.example.ts.net:6080")
            ask(origin="http://localhost:6080", host="localhost:6080")
            for origin in ("https://example.com", "https://booth.example.ts.net", "null"):
                with self.subTest(origin=origin), self.assertRaises(Refused):
                    ask("192.0.2.7", origin=origin)

    def test_the_short_link_of_an_open_desktop_shows_it_and_every_other_says_only_that_it_is_gone(self):
        handler = type("Copy", (Handler,), {})
        module = load(handler)
        word = "0a" * 16
        with tempfile.TemporaryDirectory() as tmp, mock.patch.object(module, "LINKS", f"{tmp}/links"):
            Path(tmp, "links").mkdir()
            Path(tmp, "links", word).write_text("secret12")
            Path(tmp, "beside").write_text("not for anybody")

            def get(path, **kwargs):
                asked = handler(path, **kwargs)
                asked.do_GET()
                return asked

            for tail, view in (("", 1), ("/hands", 0)):
                asked = get(f"/s/{word}{tail}")
                page = asked.wfile.getvalue().decode()
                self.assertEqual(asked.sent, [200])
                self.assertNotIn("Location", asked.headers)  # else the address bar shows the password
                self.assertIn(f'"/vnc.html#autoconnect=1&view_only={view}&path=websockify%3Ftoken%3D{word}'
                              '&password=secret12&resize="', page)
                self.assertNotIn("remote", page)  # it would change the size of the desktop under the agent
                self.assertEqual(asked.headers["Content-Type"], "text/html; charset=utf-8")
                self.assertEqual(asked.headers["Content-Length"], str(len(page.encode())))
                self.assertEqual(asked.headers["Content-Security-Policy"], "frame-ancestors 'none'")
                self.assertEqual(asked.headers["Cache-Control"], "no-store")
                self.assertEqual(asked.headers["Referrer-Policy"], "no-referrer")
            for path in ("/s/" + "b" * 32, "/s/", "/s/../beside", "/s/%2e%2e%2fbeside", f"/s/{word}/", f"/s/{word}?x=1",
                         f"/s/{word}/other", f"/s/{word}\n"):
                with self.subTest(path=path):
                    asked = get(path)
                    self.assertEqual(asked.sent, [404])
                    self.assertEqual(asked.wfile.getvalue(), module.GONE)
            asked = get(f"/s/{word}", command="HEAD")
            self.assertEqual((asked.sent, asked.wfile.getvalue()), ([200], b""))
            self.assertEqual(get("/s/x", command="HEAD").wfile.getvalue(), b"")
            refused = handler(f"/s/{word}", refused=True)
            with self.assertRaises(Refused):
                refused.do_GET()
            self.assertEqual(refused.sent, [])
            self.assertEqual(get("/vnc.html").sent, ["file"])

    def test_the_journal_never_holds_the_word_of_a_link(self):
        handler = type("Copy", (Handler,), {})
        load(handler)
        asked = handler("/")
        asked.log_message("%s: Path: '%s'", "192.0.2.7", f"/websockify?token={'0a' * 16}")
        self.assertEqual(asked.sent, ["192.0.2.7: Path: '/websockify?token=...'"])


if __name__ == "__main__":
    unittest.main()
