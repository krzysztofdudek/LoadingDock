"""Tests for who may open the page of the desktops. websockify is invented here. Run: test/run desktops"""

import importlib.util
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


class DoorTests(unittest.TestCase):
    def test_only_the_listed_addresses_and_this_computer_get_in(self):
        invented = types.ModuleType("websockify.auth_plugins")
        invented.AuthenticationError = Refused
        spec = importlib.util.spec_from_file_location("door_for", PROGRAM)
        module = importlib.util.module_from_spec(spec)
        with mock.patch.dict(sys.modules, {"websockify": types.ModuleType("websockify"),
                                           "websockify.auth_plugins": invented}), \
                mock.patch.object(sys, "dont_write_bytecode", True):
            spec.loader.exec_module(module)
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


if __name__ == "__main__":
    unittest.main()
