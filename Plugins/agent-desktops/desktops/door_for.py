# Ours, not taken from t3os: who may open the page of the desktops. websockify asks it before each file and websocket.
# tailscale serve puts the caller's address into X-Forwarded-For in place of what the caller sent. A call without that
# header comes from this computer itself, as over ssh -L. The addresses that may ask stand in the file of --auth-source.
# A browser says in Origin which page opened a websocket. That page has to come from the address that was called, which
# tailscale serve and ssh -L both leave in Host. So the page of another site in the person's browser gets nothing.
from urllib.parse import urlsplit

from websockify.auth_plugins import AuthenticationError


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
