# Ours, not taken from t3os: who may open the page of the desktops. websockify asks it before each file and websocket.
# It also answers the short link of a desktop, /s/<word> and /s/<word>/hands, with the way to the page of noVNC.
# tailscale serve puts the caller's address into X-Forwarded-For in place of what the caller sent. A call without that
# header comes from this computer itself, as over ssh -L. The addresses that may ask stand in the file of --auth-source.
# A browser says in Origin which page opened a websocket. That page has to come from the address that was called, which
# tailscale serve and ssh -L both leave in Host. So the page of another site in the person's browser gets nothing.
import os
import re
from urllib.parse import urlsplit

from websockify.auth_plugins import AuthenticationError
from websockify.websocketproxy import ProxyRequestHandler

LINKS = os.path.expanduser("~/.oma/agent-desktops/cache/links")  # t3os-space writes one file for each open desktop
SHORT = re.compile(r"/s/([0-9a-f]{32})(/hands)?")  # the word as t3os-space makes it
GONE = b"This desktop is gone. Ask the agent for a new link.\n"


def answer_short(handler):
    """Sends the person on to the desktop of the word, or says that it is gone."""
    handler.auth_connection()
    said = SHORT.fullmatch(handler.path)
    password = None
    if said:
        try:
            with open(os.path.join(LINKS, said[1])) as f:
                password = f.read()
        except OSError:
            pass
    body = b"" if password else GONE
    # send_response would write the word into the journal.
    handler.send_response_only(302 if password else 404)
    if password:
        # What stands behind # stays in the browser.
        handler.send_header("Location", f"/vnc.html#autoconnect=1&view_only={0 if said[2] else 1}&resize=scale"
                                        f"&path=websockify%3Ftoken%3D{said[1]}&password={password}")
    else:
        handler.send_header("Content-Type", "text/plain; charset=utf-8")
    handler.send_header("Cache-Control", "no-store")
    handler.send_header("Referrer-Policy", "no-referrer")
    handler.send_header("Content-Length", str(len(body)))
    handler.end_headers()
    if handler.command != "HEAD":
        handler.wfile.write(body)


def short_links(method):
    def answer(handler):
        return answer_short(handler) if handler.path.startswith("/s/") else method(handler)
    return answer


def without_words(method):
    """The word alone opens a desktop on this computer, and more people than its user may read the journal."""
    def log(handler, form, *said):
        method(handler, "%s", re.sub(r"[0-9a-f]{32}", "...", form % said))
    return log


class DoorFor:
    def __init__(self, src):
        self.src = src

    def authenticate(self, headers, target_host, target_port):
        origin = headers.get_all("Origin")
        if origin is not None and [urlsplit(one).netloc.lower() for one in origin] != [headers.get("Host", "").lower()]:
            raise AuthenticationError(response_msg="Forbidden")
        said = headers.get_all("X-Forwarded-For")
        if said is None:
            return
        with open(self.src) as f:
            if len(said) != 1 or said[0] not in f.read().split():
                raise AuthenticationError(response_msg="Forbidden")


# websockify tells a plugin nothing of the asked address. This stands here and not in DoorFor, because from Python 3.14 on
# each connection has a new process, which loads this file but does not make DoorFor again.
ProxyRequestHandler.do_GET = short_links(ProxyRequestHandler.do_GET)
ProxyRequestHandler.do_HEAD = short_links(ProxyRequestHandler.do_HEAD)
ProxyRequestHandler.log_message = without_words(ProxyRequestHandler.log_message)
