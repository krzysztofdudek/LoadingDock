#!/usr/bin/python3
# Taken from t3os (MIT, Copyright (c) 2026 T3 Tools Inc., see Plugins/agent-desktops/LICENSE.t3os): orbstack/check.py,
# from the branch orbstack-arm of github.com/krzysztofdudek/t3os. Changed for Loading Dock.
"""Checks that two agent sessions work at the same time, each on its own desktop.

  python3 check.py [folder for the two screenshots]     run it on the computer that has agent-desktops

Both open Chrome, click in a text field and type at once. The page puts the typed text into
the window title, so a keystroke or a click on the wrong screen shows up there.
"""
import base64
import json
import os
import subprocess
import sys
import threading
import time
import uuid

SERVER = ["/usr/bin/python3", os.path.expanduser("~/.oma/agent-desktops/program/desktops/desktop_mcp.py")]
PAGE = ("data:text/html,<title>empty</title><body style='font:40px sans-serif;background:{color}'>{name}<br>"
        "<textarea autofocus style='font:40px monospace;width:90%25;height:400px' "
        "oninput='document.title=this.value'></textarea>")


class Session:
    def __init__(self, name: str, color: str) -> None:
        self.name, self.color, self.id = name, color, 0
        env = {**os.environ, "CLAUDE_CODE_SESSION_ID": str(uuid.uuid4())}
        env.pop("DISPLAY", None)
        self.server = subprocess.Popen(SERVER, stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                                       text=True, env=env)
        self.ask("initialize", {})

    def ask(self, method: str, params: dict) -> dict:
        self.id += 1
        self.server.stdin.write(json.dumps({"jsonrpc": "2.0", "id": self.id, "method": method, "params": params}) + "\n")
        self.server.stdin.flush()
        return json.loads(self.server.stdout.readline())["result"]

    def tool(self, tool: str, **arguments) -> list:
        result = self.ask("tools/call", {"name": tool, "arguments": arguments})
        if result.get("isError"):
            raise RuntimeError(f"{self.name}: {tool}: {result['content'][0]['text']}")
        return result["content"]


def main() -> int:
    folder = sys.argv[1] if len(sys.argv) > 1 else "."
    sessions = [Session("first", "lightblue"), Session("second", "lightpink")]
    texts = {"first": "alpha " * 12, "second": "omega " * 12}
    errors, ready = [], threading.Barrier(len(sessions), timeout=60)

    def work(s: Session) -> None:
        try:
            s.screen = s.tool("screen_info")[0]["text"].split("DISPLAY=")[1].split(".")[0]
            s.tool("open_url", url=PAGE.format(name=s.name, color=s.color))
            deadline = time.monotonic() + 40
            while "empty" not in s.tool("windows")[0]["text"]:
                if time.monotonic() > deadline:
                    raise RuntimeError(f"{s.name}: Chrome did not open: {s.tool('windows')[0]['text']}")
                time.sleep(0.5)
            time.sleep(2)
            ready.wait()
            s.tool("click", x=700, y=450)
            s.tool("type_text", text=texts[s.name])
            time.sleep(2)
            s.title = s.tool("windows")[0]["text"]
            image = next(c for c in s.tool("screenshot") if c["type"] == "image")
            with open(os.path.join(folder, f"{s.name}.png"), "wb") as file:
                file.write(base64.b64decode(image["data"]))
        except Exception as error:
            errors.append(error)
            ready.abort()

    threads = [threading.Thread(target=work, args=(s,)) for s in sessions]
    for t in threads:
        t.start()
    for t in threads:
        t.join()
    for s in sessions:
        s.server.stdin.close()
        s.server.wait()
    for error in errors:
        print("FAIL", error)
    if errors:
        return 1
    ok = sessions[0].screen != sessions[1].screen
    for s, other in (sessions, sessions[::-1]):
        good = texts[s.name].strip() in s.title and texts[other.name][:5] not in s.title
        ok = ok and good
        print("ok  " if good else "FAIL", s.name, "on", s.screen, "|", s.title)
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
