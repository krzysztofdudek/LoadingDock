# Taken from t3os (MIT, Copyright (c) 2026 T3 Tools Inc., see ../LICENSE.t3os): stick/root/usr/local/lib/t3os/desktop_mcp.py,
# from the branch orbstack-arm of github.com/krzysztofdudek/t3os, a fork of github.com/pingdotgg/t3os. Changed for
# Loading Dock.
"""Desktop MCP server: lets an agent see and drive a desktop with screenshots,
the mouse, and the keyboard.

Each agent session gets its own desktop (a t3os-space) on its first GUI action.
The session holds one connection to the daemon, and the daemon deletes the space
30 minutes after that connection closes, even if this process is killed or runs
in Codex's sandbox, or after 2 hours without a tool call.

The space is tagged with the session's key: CLAUDE_CODE_SESSION_ID of Claude Code,
COPILOT_AGENT_SESSION_ID of Copilot, or the thread id that Codex sends with each
tool call.

Standard library only. Codex starts one of these per thread and per helper, and keeps
it until the thread is archived or its app server ends, so the process must stay small.
"""

import base64
import json
import os
import re
import socket
import stat
import subprocess
import sys
import threading
import time

PLACE = os.path.expanduser("~/.oma/agent-desktops")
SPACES = "/tmp/agent-desktops"
BUTTONS = {"left": "1", "middle": "2", "right": "3"}
SCROLL = {"up": "4", "down": "5", "left": "6", "right": "7"}
KEYS_WAIT = 0.2  # seconds an app needs to read its keys before and after a change of the keyboard
CHROME = ["google-chrome", "--force-dark-mode", "--ozone-platform=x11", "--password-store=basic",
          "--no-first-run", "--no-default-browser-check"]

SIGN_IN = """Never take a password or a code in the conversation: ask the person to
sign in at the link, and touch nothing until they say they are done. With a page
of questions, such as Front Desk, ask there with the kind steps: the link with
/hands goes into "open" of a step or into "links", not into the text, and the text
says that every agent on this computer can use the sign-in while the desktop is open."""

SHARED = "shared with your helpers"
ALONE = "and each helper gets one of its own"  # Codex starts a server for each helper too
# Copilot starts its servers once for its window, and says nothing when the conversation in it is another one.
LEFT = SHARED + """. After /clear, or a
switch in the same window, it may still be the one of the conversation before, with
its sign-ins: tell the person before you use one of those"""

SCREENS = f"""You get a private desktop for this conversation, {SHARED}.
The desktop tools show it and control it. It starts at your first desktop tool
call. Call screen_info first: it gives DISPLAY, and the link at which the person
watches the desktop in a browser, and a second one that ends in /hands. Give
them the first when they should look, and the second when they have to sign in
or click. Shells do not know the desktop: put DISPLAY=... before a command
that needs it, or use the launch tool. The desktop and everything in it, sign-ins
included, goes 30 minutes after the conversation ends, or after 2 hours without a
desktop tool call.
""" + SIGN_IN

space: dict = {}  # n, display, token, password once this session has a screen
lock = threading.Lock()  # tools can run in parallel; they share one space
mouse_lock = threading.Lock()  # a click during a drag would release the button
type_lock = threading.Lock()  # two texts at once would take each other's spare keys
notices: list[str] = []  # told to the agent once, in the next tool result
session = {"key": ""}


class Image:
    """A PNG tool result."""

    def __init__(self, data: bytes) -> None:
        self.data = data


def agent() -> str:
    """The name of the program that started this server."""
    with open(f"/proc/{os.getppid()}/comm") as f:
        return f.read().strip()


def key_from_environment() -> str:
    """The session as Claude Code or Copilot names it. One that was started in a shell of the
    other has both, and the other's would give it the other's desktop. Codex names it with each call."""
    if agent() == "codex":
        return ""
    claude, copilot = (os.environ.get(name, "") for name in ("CLAUDE_CODE_SESSION_ID", "COPILOT_AGENT_SESSION_ID"))
    return claude if agent() == "claude" else copilot or claude


def daemon(msg: dict, retry: bool = True) -> dict:
    """Sends one request on this session's daemon connection. Opens it and
    creates the space on first use. Call with lock held."""
    if "conn" not in space:
        # Every account can write to /tmp. Whoever owns this folder owns the socket in
        # it, gets this session's commands, and chooses the screen that it uses.
        try:
            owner = os.lstat(SPACES)
        except OSError:
            owner = None  # no service yet: the connection below says so
        if owner and (not stat.S_ISDIR(owner.st_mode) or owner.st_uid != os.getuid()):
            raise RuntimeError(f"{SPACES} does not belong to this user. Remove it (sudo rm -rf {SPACES}), "
                               "then run: systemctl --user restart agent-desktops")
        conn = socket.socket(socket.AF_UNIX)
        try:
            conn.connect(f"{SPACES}/ctl.sock")
        except OSError as error:
            conn.close()
            raise RuntimeError(f"the screen service does not answer ({error}). After a start of the PC it "
                               "can need 40 seconds. Wait, then try again, or have the person run loading-dock check.") from None
        space["conn"], space["io"] = conn, conn.makefile("rw")
    try:
        space["io"].write(json.dumps(msg) + "\n")
        space["io"].flush()
        line = space["io"].readline()
        if not line:
            raise ConnectionError("the desktop daemon closed the connection")
    except OSError:
        # The daemon restarted or gave up on an idle session, and deleted its screen. Start over
        # with a new one, so the session keeps working.
        drop()
        if msg["op"] != "create" or not retry:
            raise RuntimeError("this session has no screen now. The desktop service "
                               "removed it. Call screen_info for a new screen.")
        return daemon(msg, retry=False)
    reply = json.loads(line)
    if "error" in reply:
        raise RuntimeError(reply["error"])
    return reply


def drop() -> None:
    """Forgets this session's screen and closes its daemon connection."""
    if "conn" in space:
        space["io"].close()
        space["conn"].close()
    space.clear()


def owned() -> bool:
    """Whether the daemon still holds this session's connection, and so its
    screen. A restarted daemon closed it, and may have given the same screen
    number to another session, so the X socket alone proves nothing."""
    try:
        return space["conn"].recv(1, socket.MSG_PEEK | socket.MSG_DONTWAIT) != b""
    except BlockingIOError:
        return True  # open, nothing to read
    except OSError:
        return False


def answers(path: str) -> bool:
    """Whether a server listens on this socket. A killed X server leaves the file."""
    with socket.socket(socket.AF_UNIX) as probe:
        probe.settimeout(2)
        try:
            probe.connect(path)
        except OSError:
            return False
    return True


def folder() -> str:
    """The session's working directory, or / while it does not exist. Not the home folder:
    a command with a relative path must not change a file there."""
    try:
        return os.getcwd()
    except FileNotFoundError:
        # The agent removed its worktree, or left a branch and came back. Then there is a new
        # folder with the same path, but this process is still in the old one.
        path = os.readlink("/proc/self/cwd").removesuffix(" (deleted)")
        return path if os.path.isdir(path) else "/"


def display() -> str:
    """This session's display. Creates its space on first use."""
    with lock:
        old = space.get("display")
        if old and (not owned() or not answers(f"/tmp/.X11-unix/X{100 + space['n']}")):
            # The daemon restarted or gave up on this session, or the screen's X server died.
            # Dropping the connection deletes what is left of it; make a new one.
            drop()
        if "display" in space:
            daemon({"op": "use"})  # still in use
        if "display" not in space:
            space.update(daemon({"op": "create", "link": "short", "key": session["key"],
                                 "label": f"{agent().capitalize()} · {os.path.basename(folder()) or '/'}"}))
            if old:
                notices.append(f"Your old screen is gone. You now have a new empty screen, "
                               f"DISPLAY={space['display']}. Start your apps again on "
                               f"DISPLAY={space['display']}.")
        return space["display"]


def current() -> dict:
    """A copy of this session's screen state, creating the screen if needed."""
    display()
    with lock:
        return dict(space)


def told(text: str = "ok") -> str:
    """A tool's reply, plus any notice the agent has not seen yet."""
    with lock:
        extra = notices[:]
        notices.clear()
    return "\n".join([text, *extra])


def run(*args: str, timeout: float = 30) -> bytes:
    """Runs a command on this session's screen and returns its stdout."""
    out = subprocess.run(args, env={**os.environ, "DISPLAY": display()}, capture_output=True, timeout=timeout)
    if out.returncode != 0:
        raise RuntimeError(out.stderr.decode(errors="replace").strip() or f"{args[0]} failed")
    # xdotool warns on both press and release but exits 0 and sends the other keys.
    if args[:2] == ("xdotool", "key") and b"No such key name" in out.stderr:
        warnings = dict.fromkeys(out.stderr.decode(errors="replace").splitlines())
        raise RuntimeError(told("\n".join(warnings) + "\nOther keys may have been pressed."))
    return out.stdout


def spawn(args: list[str]) -> str:
    """Starts a GUI program on this session's screen without waiting for it,
    in the session's working directory. The daemon starts it inside the space's
    slice as a systemd unit; returns the unit name."""
    display()
    with lock:
        unit = f"t3os-space-{space['n']}-{os.urandom(4).hex()}.service"
        daemon({"op": "run", "argv": args, "cwd": folder(), "unit": unit})
    return unit


def xprop(d: str, *args: str) -> str | None:
    out = subprocess.run(["xprop", *args], env={**os.environ, "DISPLAY": d}, capture_output=True,
                         text=True, timeout=10)
    return out.stdout if out.returncode == 0 else None


def app_windows(d: str, first_only: bool = False) -> list[str] | None:
    """Top-level app windows on display d as "id x y width height title" lines,
    without the tint2 bar. None if the window manager is not up yet.
    Windows that close during the scan are skipped. first_only stops at the
    first app window."""
    env = {**os.environ, "DISPLAY": d}
    out = xprop(d, "-root", "_NET_CLIENT_LIST")
    if out is None:
        raise RuntimeError(f"cannot read windows on {d}")
    if "window id" not in out:
        return None  # no _NET_CLIENT_LIST yet: openbox is still starting
    rows = []
    for wid in re.findall(r"0x[0-9a-f]+", out.split("#", 1)[1]):
        kind = xprop(d, "-id", wid, "_NET_WM_WINDOW_TYPE")
        if kind is None or "_NET_WM_WINDOW_TYPE_DOCK" in kind:
            continue
        if first_only:
            return [wid]
        name = subprocess.run(["xdotool", "getwindowname", wid], env=env, capture_output=True, text=True,
                              errors="replace", timeout=5)
        # xdotool getwindowgeometry adds the title bar and border to the position twice.
        geo = subprocess.run(["xwininfo", "-id", wid], env=env, capture_output=True, text=True,
                             errors="replace", timeout=5)
        if name.returncode != 0 or geo.returncode != 0:
            continue
        place = re.findall(r"^  (?:Absolute upper-left [XY]|Width|Height): +(-?\d+)$", geo.stdout, re.M)
        if len(place) >= 4:
            rows.append(f"{wid} {' '.join(place[-4:])} {name.stdout.strip()}")
    return rows


# ------------------------------------------------------------------ tools

TOOLS: dict = {}


def tool(fn):
    """Registers fn as an MCP tool. Its docstring is the description, and its
    typed parameters are the input schema."""
    types = {int: "integer", float: "number", str: "string"}
    # Every idle agent session keeps this server open, so it does not load inspect.
    # Tools take ordinary named arguments, with optional arguments last.
    params = fn.__code__.co_varnames[:fn.__code__.co_argcount]
    required = len(params) - len(fn.__defaults__ or ())
    TOOLS[fn.__name__] = (fn, {
        "name": fn.__name__,
        "description": "\n".join(line.strip() for line in (fn.__doc__ or "").splitlines()),
        "inputSchema": {"type": "object",
                        "properties": {name: {"type": types[fn.__annotations__[name]]} for name in params},
                        "required": list(params[:required])},
    })
    return fn


def check_screen(d: str) -> None:
    try:
        probe = subprocess.run(["xdpyinfo", "-display", d], capture_output=True, timeout=30)
    except subprocess.TimeoutExpired:
        raise RuntimeError(f"Desktop {d} did not answer X11 within 30 seconds.") from None
    if probe.returncode:
        raise RuntimeError(f"Cannot connect to desktop {d}.")


def link(token: str) -> tuple[str, str]:
    """Where the person watches this desktop. Over the private network when the port is
    open there, and else through ssh: the address, and what the person has to do first."""
    try:
        with open(f"{PLACE}/config/port") as f:
            port = f.read().strip()
    except OSError:
        port = ""
    local = port or "6080"
    if port:
        try:
            status = json.loads(subprocess.check_output(["tailscale", "serve", "status", "--json"],
                                                        stderr=subprocess.DEVNULL, timeout=5))
            for host, served in status["Web"].items():
                if host.endswith(f":{port}") and served["Handlers"]["/"]["Proxy"] == f"http://127.0.0.1:{port}":
                    return f"https://{host}/s/{token}", ""
        except (OSError, subprocess.SubprocessError, ValueError, KeyError, TypeError, AttributeError):
            pass
    name = os.uname().nodename
    return (f"http://localhost:{local}/s/{token}", f" Both work after the person has typed on their own computer: "
            f"ssh -L {local}:localhost:{local} {name}@orb")


@tool
def screen_info() -> str:
    """Get the desktop of this session. Call this before you start a GUI app.
    It returns DISPLAY and the link at which the person watches the desktop."""
    s = current()
    d = s["display"]
    check_screen(d)
    url, first = link(s["token"])
    return told(f"Private desktop: space {s['n']}, DISPLAY={d}. Put DISPLAY={d} before a shell command that needs it. "
                f"To look, the person opens {url} . To sign in or click, they open {url}/hands .{first} Give them the one "
                f"that fits, whole: it is all they need. The first only starts as watching, and they can turn that off "
                f"on the page. {SIGN_IN}")


@tool
def screenshot():
    """Take a screenshot of the full screen (1440x900). Other tools use the
    pixel coordinates of this image. The bar at the bottom names the open
    windows. The one with a pink line gets the keys that you type."""
    s = current()
    # The default level (7) takes more CPU time than the rest of the screenshot. Level 1 gives the same pixels.
    image = Image(run("import", "-window", "root", "-define", "png:compression-level=1", "png:-"))
    d = s["display"]
    hint = ""
    try:
        if not app_windows(d, first_only=True):
            hint = (f"No app windows on this screen ({d}) yet. "
                    f"Check that the app started with DISPLAY={d}.")
    except Exception:  # the hint is optional; never fail the screenshot
        pass
    if current() != s:  # a new screen can have the same number, but not the same connection
        raise RuntimeError(told("The screen was replaced during the screenshot. Take a new screenshot."))
    note = told(hint).strip()
    return [image, note] if note else image


def mouse(x: int, y: int, *args: str) -> str:
    with mouse_lock:
        run("xdotool", "mousemove", str(x), str(y), *args)
    return told()


@tool
def click(x: int, y: int, button: str = "left", count: int = 1) -> str:
    """Move the mouse to (x, y) and click. button: left, middle, or right.
    count: 2 gives a double click."""
    reply = mouse(x, y, "click", "--repeat", str(count), BUTTONS[button])
    # Openbox can hold the click back while the app already gets keys. Xlib exits if the
    # screen goes away, so it runs in a process of its own.
    try:
        run(sys.executable, "-IS", os.path.join(os.path.dirname(__file__), "wait_button.py"),
            BUTTONS[button], timeout=15)
    except subprocess.TimeoutExpired:
        raise RuntimeError("The click did not arrive within 15 seconds. Check the focus before you type.") from None
    return told(reply)  # the check makes a new screen if this one died


@tool
def move(x: int, y: int) -> str:
    """Move the mouse to (x, y) with no click. Use this for hover menus."""
    return mouse(x, y)


@tool
def drag(x1: int, y1: int, x2: int, y2: int) -> str:
    """Drag with the left button from (x1, y1) to (x2, y2)."""
    # Openbox starts the drag on the first motion. Give it a second one to move the window.
    # A drop on a page in Chrome needs three motions over the target. abs() keeps them on screen.
    end = [arg for x in (abs(x2 - 2), abs(x2 - 1), x2) for arg in ("mousemove", str(x), str(y2), "sleep", "0.02")]
    return mouse(x1, y1, "mousedown", "1", "sleep", "0.02",
                 "mousemove", str((x1 + x2) // 2), str((y1 + y2) // 2), "sleep", "0.02",
                 *end, "mouseup", "1")


def type_keys(text: str) -> None:
    # It types about 140 characters per second. Leave room for a busy box.
    run("xdotool", "type", "--delay", "12", "--", text, timeout=30 + len(text) / 30)


def set_keys(codes: list[str], names: list[str]) -> None:
    """Puts each key name on a keycode. An empty name frees the keycode."""
    run("xmodmap", *[a for code, name in zip(codes, names) for a in ("-e", f"keycode {code} = {name}")])


def type_with_spare_keys(text: str) -> None:
    # xdotool puts a character that has no key on a spare key, and takes it off
    # again right after the press. An app that reads the key later loses the
    # character. So put them on spare keys before typing, and leave them there
    # until the app is done. Type in parts if there are more than spare keys.
    spare = re.findall(r"^keycode +(\d+) =\s*$", run("xmodmap", "-pke").decode(), re.M)
    if not spare:
        raise RuntimeError("this screen has no spare keys for characters outside ASCII")
    used = 0
    try:
        while text:
            extra = list(dict.fromkeys(c for c in text if c > "\x9f"))
            end = text.index(extra[len(spare)]) if len(extra) > len(spare) else len(text)
            used = max(used, min(len(extra), len(spare)))
            set_keys(spare, [f"U{ord(c):04X}" for c in extra[:len(spare)]])
            time.sleep(KEYS_WAIT)
            type_keys(text[:end])
            time.sleep(KEYS_WAIT)
            text = text[end:]
    finally:
        set_keys(spare, [""] * used)  # Openbox is busy for a while after each key, also an unused one


@tool
def type_text(text: str) -> str:
    """Type text into the window that has focus. A line break presses Return,
    so it can send a form."""
    # xdotool types "\n" as Linefeed, which GTK ignores, and "\r" as Return.
    text = text.replace("\r\n", "\n").replace("\n", "\r")
    with type_lock:
        if text.isascii():
            type_keys(text)
        else:
            type_with_spare_keys(text)
    return told()


def without_alt(keys: str) -> str:
    """Replaces the key names that xdotool sends with Alt by their keycodes. The
    keyboard map says that Alt+F5 gives F5 too. The xdotool in Ubuntu reads
    that as "F5 needs Alt"."""
    names = r"\b(?:F\d+|KP_(?:Add|Divide|Multiply|Subtract))\b"
    if not re.search(names, keys):
        return keys
    keymap = run("xmodmap", "-pke").decode()

    def keycode(name: re.Match) -> str:
        found = re.search(rf"^keycode +(\d+) = {name[0]}\b", keymap, re.M)
        return found[1] if found else name[0]

    return re.sub(names, keycode, keys)


@tool
def key(keys: str) -> str:
    """Press keys. Use xdotool syntax. Examples: "Return", "ctrl+l", "alt+Tab".
    For keys in order, use "ctrl+a BackSpace"."""
    run("xdotool", "key", "--", *without_alt(keys).split())
    return told()


@tool
def scroll(x: int, y: int, direction: str = "down", amount: int = 3) -> str:
    """Scroll at (x, y). direction: up, down, left, or right. amount: number of wheel steps."""
    return mouse(x, y, "click", "--repeat", str(amount), SCROLL[direction])


@tool
def windows() -> str:
    """List the app windows on this screen. Each row gives: id, x, y, width, height, title."""
    rows = app_windows(display())
    if rows is None:
        return told("no windows yet. The screen is still starting.")
    return told("\n".join(rows) or "no windows")


@tool
def open_url(url: str) -> str:
    """Open a URL in a new Google Chrome window on this screen. Each screen
    has its own new Chrome profile."""
    profile = [f"--user-data-dir={PLACE}/cache/spaces/{current()['n']}/chrome"]
    spawn([*CHROME, *profile, "--new-window", url])
    return told("opened. Wait for it to load. Then take a screenshot.")


@tool
def launch(command: str) -> str:
    """Start a GUI program on this screen. Examples: "xterm", an AppImage path,
    "pnpm dev:desktop". It runs in a login shell in your working directory.
    This tool does not wait for it. Output goes to the journal, and the reply
    names the unit."""
    unit = spawn(["bash", "-lc", command])
    return told(f"started. Read output with: journalctl --user -u {unit}")


@tool
def wait(seconds: float = 1.0) -> str:
    """Wait up to 25 seconds. Use this while a page or app loads."""
    time.sleep(min(seconds, 25))  # Copilot gives a call 30 seconds
    return told()


# ------------------------------------------------------------------ MCP over stdio

out_lock = threading.Lock()


def send(msg: dict) -> None:
    with out_lock:
        sys.stdout.write(json.dumps(msg) + "\n")
        sys.stdout.flush()


def content(result) -> list[dict]:
    """A tool's return value as MCP content blocks."""
    items = result if isinstance(result, list) else [result]
    return [{"type": "image", "data": base64.b64encode(i.data).decode(), "mimeType": "image/png"}
            if isinstance(i, Image) else {"type": "text", "text": str(i)} for i in items]


def call(rid, params: dict) -> None:
    """Runs one tool call and sends its result. Tool errors go back to the
    agent as an error result, not a protocol error."""
    key = (params.get("_meta") or {}).get("threadId")
    key = re.sub(r"[^A-Za-z0-9-]", "", str(key or ""))[:64]
    session["key"] = session["key"] or key
    try:
        # Codex starts a server for each thread. Should it ever share one, the second must not get the desktop of the first.
        if key and key != session["key"]:
            raise RuntimeError("No desktop: these tools already serve another conversation. Start a new one, and use them there.")
        fn = TOOLS[params["name"]][0]
        result = {"content": content(fn(**(params.get("arguments") or {})))}
    except Exception as e:
        result = {"content": [{"type": "text", "text": f"{type(e).__name__}: {e}"}], "isError": True}
    send({"jsonrpc": "2.0", "id": rid, "result": result})


def serve() -> None:
    """Reads JSON-RPC requests from stdin, one per line. Tool calls run in
    their own threads, so a long wait does not block a screenshot."""
    for line in sys.stdin:
        try:
            msg = json.loads(line)
        except ValueError:
            continue
        rid, method, params = msg.get("id"), msg.get("method"), msg.get("params") or {}
        if rid is None or method is None:
            continue  # a notification, or a reply to us
        if method == "tools/call":
            threading.Thread(target=call, args=(rid, params), daemon=True).start()
            continue
        if method == "initialize":
            client = str((params.get("clientInfo") or {}).get("name", "")).lower()
            shared = ALONE if client.startswith("codex") else LEFT if "copilot" in client else SHARED
            result = {"protocolVersion": params.get("protocolVersion", "2025-06-18"),
                      "capabilities": {"tools": {}}, "serverInfo": {"name": "desktop", "version": "1"},
                      "instructions": SCREENS.replace(SHARED, shared)}
        elif method == "tools/list":
            result = {"tools": [schema for _, schema in TOOLS.values()]}
        elif method == "ping":
            result = {}
        else:
            send({"jsonrpc": "2.0", "id": rid, "error": {"code": -32601, "message": f"no method {method}"}})
            continue
        send({"jsonrpc": "2.0", "id": rid, "result": result})


if __name__ == "__main__":
    session["key"] = key_from_environment()
    serve()
