# A service of one's own

Marta has a key for a tape archive on the internet. Attic shall ask the archive, Desk alone may ask Attic, and the key never leaves Attic. The files below are whole, and the tests of Loading Dock set them up as they stand here.

One plugin stands on both computers, and `desk_on` says which one runs the service. So both sides change together.

`Plugins/tape-desk/plugin.json`

```json
{
  "plugin": 1,
  "looks": true,
  "what": "The tape desk: one computer asks the tape archive with your key, and others ask that computer",
  "opens": "The list of your tapes, to the computers that you name in guests",
  "needs": ["basics", "node"],
  "settings": {
    "desk_on": { "opens": true, "say": "the computer that has the key, by the name of its card" },
    "port":    { "opens": true, "say": "the port on which the others ask it", "is": "4610" },
    "guests":  { "opens": true, "say": "the computers that may ask, by the names that tailscale status gives them", "is": [] },
    "page":    { "say": "the address by which they reach it, such as https://attic.example.ts.net:4610" },
    "archive": { "say": "the address of the archive that gets the key" }
  }
}
```

`Plugins/tape-desk/linux.sh`

```sh
# "local" stays out of a backup, and is where a plugin keeps sign-ins.
key=$DATA/local/key

keeps_desk() { [ "$COMPUTER" = "$desk_on" ]; }

withdraw() {
  if ! keeps_desk || dropped guests; then
    close_doors "the port closed first, because not everybody may still ask"
  fi
}

up() {
  bring program .
  if ! keeps_desk; then
    launcher tape-desk sh "$PROGRAM/ask.sh" "$page"
    return 0
  fi
  launcher tape-desk sh "$PROGRAM/ask.sh" "http://127.0.0.1:$port"
  launcher tape-desk-key sh "$PROGRAM/key.sh" "$key"
  who=$(addresses_of tape-desk guests "$guests") || { waits "$who"; return 1; }
  printf '%s\n' "$who" > "$CACHE/guests"
  lay "$CACHE/guests" "$CONFIG/guests"
  service tape-desk node "$PROGRAM/desk.mjs" "$port" "$CONFIG/guests" "$key" "$archive"
  # Else the port may be that of another program, and would open to the others.
  runs tape-desk || return 1
  door "$port" "http://127.0.0.1:$port"
}

check() {
  keeps_desk || return 0
  [ -s "$key" ] || waits "Type on $COMPUTER: ~/.oma/bin/tape-desk-key. It asks for the key of the tape archive"
  if ! who=$(addresses_of tape-desk guests "$guests"); then waits "$who"
  elif [ "$who" != "$(cat "$CONFIG/guests")" ]; then
    broken "a computer in guests has another address in the private network now" "loading-dock up $COMPUTER"
  fi
  curl -s -o /dev/null --max-time 5 "http://127.0.0.1:$port/" ||
    broken "the tape desk does not answer" "loading-dock up $COMPUTER, and if that does not help, read why, as the skill look-after says"
}

off() {
  undo
  [ ! -f "$key" ] || did "the key of the tape archive stays. To delete it, type on $COMPUTER: rm '$key'"
}
```

`Plugins/tape-desk/mac.sh`

```sh
. "$PLUGIN/linux.sh"
```

`Plugins/tape-desk/program/desk.mjs`

```js
// desk.mjs <port> <file of the guests> <file of the key> <address of the archive>
import http from "node:http";
import { readFileSync } from "node:fs";

const [port, guests, key, archive] = process.argv.slice(2);
const lines = (file) => readFileSync(file, "utf8").split("\n").filter(Boolean);

http.createServer(async (call, answer) => {
  const say = (code, text) => answer.writeHead(code, { "content-type": "text/plain" }).end(text);
  try {
    // tailscale serve writes who calls. A call without this header comes from this computer itself.
    const from = call.headers["x-forwarded-for"];
    if (from !== undefined && !lines(guests).includes(from)) return say(403, "This computer is not in guests.\n");
    if (call.url !== "/tapes") return say(404, "Ask for /tapes.\n");
    const tapes = await fetch(archive, { headers: { authorization: `Bearer ${lines(key)[0]}` } });
    say(tapes.status, await tapes.text());
  } catch {
    say(502, "The key is missing, or the archive does not answer.\n");
  }
}).listen(port, "127.0.0.1");
```

`Plugins/tape-desk/program/key.sh`

```sh
# key.sh <file>   asks for the key without showing it, and keeps it for this user alone
umask 077
if [ -t 0 ]; then
  trap 'stty echo' EXIT
  trap 'exit 1' HUP INT TERM
  stty -echo
fi
printf 'The key of the tape archive: '
IFS= read -r key
echo
[ -n "$key" ] || { echo "Nothing came, so nothing changed."; exit 1; }
mkdir -p "$(dirname "$1")" && printf '%s\n' "$key" > "$1.new" && mv "$1.new" "$1" && echo "Kept."
```

`Plugins/tape-desk/program/ask.sh`

```sh
# ask.sh <address of the tape desk>   prints the tapes
curl -fsS --max-time 20 "$1/tapes"
```

`Plugins/tape-desk/Agent.md`

```
The person needs an account at the archive, and makes the key there themselves. They type it on the computer in
desk_on, at the line that check gives. Never take it in the conversation, and never read its file.
desk_on needs tailscale on its card. guests holds names out of `tailscale status`, and page the whole name of desk_on
in that network.
On the others `tape-desk` prints the tapes. A 403 there says that this computer is not in guests.
```

Both computers need the same settings, so they stand in a set, and each card names it.

`Sets/Tapes.json`

```json
{ "plugins": { "tape-desk": {
    "desk_on": "Attic", "guests": ["Desk"],
    "page": "https://attic.example.ts.net:4610", "archive": "https://archive.example/tapes" } } }
```

`Computers/Attic.json`

```json
{ "computer": 1, "name": "Attic", "system": "linux", "always_on": true, "reach": { "ssh": "attic" },
  "works_for": ["Own work"], "sets": ["Everyday", "Tapes"], "plugins": { "tailscale": {} } }
```

`Computers/Desk.json`

```json
{ "computer": 1, "name": "Desk", "system": "macos",
  "works_for": ["Own work"], "sets": ["Everyday", "Tapes"], "plugins": { "tailscale": {} } }
```

## What is easy to get wrong

- **Listen on `127.0.0.1` alone.** Then everybody else comes through the door. Behind it every call has the address of the computer itself, so only `X-Forwarded-For` tells who it was. `tailscale serve` sets it anew, whatever the caller wrote there.
- **`addresses_of` gives addresses, and those may change.** So `check` compares them.
- **A program that reads its lists and its key at each call needs no new start.** Else a key that the person types later does nothing until the service starts again.
- **A missing key belongs into `check`, not into `up`.** Then `up` lays everything, the plugin waits with the line to type, and once the key is there no further `up` is needed.
- **When a guest goes, the port closes first** and opens again behind the new list. `dropped` compares with the last `up` that came to its end.
- **The key is in no command line,** where other users of the computer could read it. The service gets the path of its file.

## Something that runs at night

A copy of the list each night at three would be one more line in `up`, behind `door`, and a `copy.sh` in `program`:

```sh
  job tape-desk-copy 03:00 sh "$PROGRAM/copy.sh" "http://127.0.0.1:$port" "$DATA/copies"
```

`up` does not start it. The first copy comes at three. To try it before, type on Attic `systemctl --user start tape-desk-copy`, or on a Mac `launchctl kickstart gui/$(id -u)/tape-desk-copy`.
