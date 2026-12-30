stenographer_of_an_older_release_is_renewed_when_no_meeting_runs() { # case
  stenographer_mac
  stenographer_by_hand
  echo '{ "recordCalls": false }' > "$steno/config/config.json"
  # The person gave its agent plugin of that release to their agent program too.
  HOME=$BED/desk claude plugin marketplace add "$BED/pack/0.1.0/stenographer-0.1.0"
  HOME=$BED/desk claude plugin install stenographer@stenographer-marketplace
  echo "Read what was said, and by whom." > "$BED/pack/0.2.0/stenographer-0.2.0/plugin/skills/stenographer/SKILL.md"
  (cd "$BED/pack/0.2.0/stenographer-0.2.0" && find . -type f ! -name SHA256SUMS | sed 's|^\./||' | while IFS= read -r one; do sha256sum "$one"; done) > "$BED/sums"
  mv "$BED/sums" "$BED/pack/0.2.0/stenographer-0.2.0/SHA256SUMS"
  tar -czf "$BED/web/stenographer-0.2.0-macos-arm64.tar.gz" -C "$BED/pack/0.2.0" stenographer-0.2.0
  stenographer_card 0.2.0
  : > "$BED/desk/.tools/recording"
  before=$(all_of desk)
  typed plan Desk
  has "Stenographer 0.2.0 in place of 0.1.0, by its own up, which starts it again"
  hasnt "other "
  same "$before" "$(all_of desk)" "a look changed something"
  dock up Desk
  has "waits    stenographer: On Desk a meeting is being recorded or written down"
  is "$(cat "$steno/program/current/src/version")" 0.1.0 "the program while it records"
  is "$(wc -l < "$steno/data/starts" | tr -d ' ')" 1 "how often it was started while it records"
  rm "$BED/desk/.tools/recording"
  dock up Desk
  hasnt "installed by hand"
  has "works    basics, node, tools, stenographer"
  is "$(cat "$steno/program/current/src/version")" 0.2.0 "the program"
  is "$(cat "$steno/config/config.json")" '{ "recordCalls": false }' "the settings"
  gone "$steno/cache/before"
  # Renewed by hand to a newer one than the card asks for next.
  stenographer_release 0.3.0
  stenographer_release 0.4.0
  stenographer_by_hand 0.4.0
  stenographer_card 0.3.0
  dock up Desk
  has "waits    stenographer: On Desk stands Stenographer 0.4.0"
  is "$(cat "$steno/program/current/src/version")" 0.4.0 "the newer program"
  stenographer_card 0.4.0
  dock up Desk
  has "works    basics, node, tools, stenographer"
  # The way back to an older version goes through the card.
  stenographer_card 0.3.0
  dock up Desk
  is "$(cat "$steno/program/current/src/version")" 0.3.0 "the older program"
}

stenographer_that_is_no_release_or_a_newer_one_stays() { # case
  stenographer_mac
  stays() { # what plan says
    before=$(steno_as_it_runs)
    dock plan Desk
    has "other    ~/.oma/stenographer/program"
    has "$1"
    hasnt "by its own up"
    dock up Desk
    has "waits    stenographer: On Desk"
    same "$before" "$(steno_as_it_runs)" "something changed"
    gone "$BED/desk/.oma/bin/stenographer"
  }
  mkdir -p "$BED/desk/.local/bin"
  stenographer_by_hand 0.2.0
  stenographer_card 0.1.0
  stays "it is at 0.2.0, which is newer than 0.1.0"
  has "Write for stenographer the version 0.2.0 and the sum that its release names"
  stenographer_card 0.2.0
  echo "built here" > "$steno/program/Stenographer.app/Contents/MacOS/Stenographer"
  stays "Stenographer.app/Contents/MacOS/Stenographer is not as in the release 0.2.0"
  rm -r "$steno/program"
  stenographer_by_hand 0.2.0
  rm "$steno/program/current/speech/main.py"
  stays "speech/main.py is not as in the release 0.2.0"
  stenographer_release 0.1.5
  rm "$BED/web/stenographer-0.1.5-macos-arm64.tar.gz"
  rm -r "$steno/program"
  stenographer_by_hand 0.1.5
  stays "the release 0.1.5 did not come"
  stenographer_card ""
  dock up Desk
  has "stenographer: gone. It had only waited"
  there "$steno/program/current/src/version"
  # One that does not run is not started by a take-over.
  rm -r "$steno/program"
  stenographer_by_hand
  rm "$BED/desk/.tools/running/oma.stenographer"
  stenographer_card 0.1.0
  dock up Desk
  has "the Stenographer that was installed by hand does not run. Type there: ~/.oma/stenographer/program/stenographer up"
  stenographer_by_hand
  : > "$BED/desk/.tools/running/oma.stenographer"
  dock up Desk
  has "works    basics, node, tools, stenographer"
}

stenographer_of_the_same_release_taken_over_and_cut_goes_on() { # case
  whole=$(BED=$BED/cut-0; stenographer_older_by_hand 0.1.0; dock up Desk; stenographer_left)
  moments stenographer_older_by_hand stenographer_cut 0 0.1.0
}

# An invented Engine Room: releases as its maker packs them. The installer, "lease" and the two units say and end as the real
# ones do. A job runs while ~/.tools/job is there, and the queue lies on attic. What was typed to each stands in ~/.tools.
engine_release() { # version
  at=$BED/pack/engine-$1
  mkdir -p "$at/src" "$at/marketplace/.claude-plugin" "$at/marketplace/plugin/hooks" "$BED/releases/$1"
  echo '{ "name": "engine-room-marketplace", "plugins": [ { "name": "engine-room", "source": "./plugin" } ] }' > "$at/marketplace/.claude-plugin/marketplace.json"
  echo "lease hook $1" > "$at/marketplace/plugin/hooks/engine-room.sh"
  echo '#!/bin/sh' > "$at/node"
  echo words | put "$at/src/words"
  printf 'src/lease.sh\nsrc/words\n' > "$at/files"
  put "$at/src/lease.sh" <<'END'
base=$HOME/.oma/engine-room
config=$base/config
echo "$*" >> "$HOME/.tools/lease"
field() { [ ! -f "$config/computer.json" ] || _FILE=$config/computer.json _KEY=$1 awk -v op=get -f "$FIELDS/json.awk" -f "$FIELDS/field.awk" | tr -d '"'; }
name=$(field name)
server=$(field server.address)
runs() { case $(uname) in Darwin) launchctl print "gui/$(id -u)/$1" ;; *) systemctl --user is-active "$1" ;; esac >/dev/null 2>&1; }
laid() { [ -f "$HOME/.config/systemd/user/$1.service" ] || [ -f "$HOME/Library/LaunchAgents/$1.plist" ]; }
wrong() { echo "$1	$2" >> "$HOME/.tools/wrong"; }
case "$1 $2" in
  "check --json")
    if [ -f "$HOME/.tools/cannot-start" ]; then echo "Engine Room: this computer has no room left." >&2; exit 1; fi
    : > "$HOME/.tools/wrong"
    [ -f "$base/program/current/src/words" ] || wrong program-incomplete
    if [ -n "$server" ]; then
      if ! laid engine-room.receiver; then wrong receiver-service-absent
      elif ! runs engine-room.receiver; then wrong receiver-service-stopped
      fi
      if [ ! -f "$config/key" ]; then wrong key-absent; wrong queue-silent
      elif ! cmp -s "$config/key" "$BED/attic/.oma/engine-room/config/keys/$name"; then wrong key-refused
      fi
    fi
    if laid engine-room.queue && ! runs engine-room.queue; then wrong queue-service-stopped; fi
    # Silent for as many questions as it says.
    left=$(cat "$HOME/.tools/silent" 2>/dev/null || echo 0)
    if [ "$left" -gt 0 ]; then echo $((left - 1)) > "$HOME/.tools/silent"; wrong receiver-silent; fi
    cat "$HOME/.tools/more-wrong" >> "$HOME/.tools/wrong" 2>/dev/null
    awk -F '\t' '{ all = all (NR > 1 ? "," : "") "{\"code\":\"" $1 "\",\"of\":" ($2 == "" ? "null" : "\"" $2 "\"") "}" }
      END { print "{\"form\":1,\"version\":\"0\",\"receiver_version\":null,\"whole\":" (NR ? "false" : "true") ",\"wrong\":[" all "],\"computers\":[{\"name\":\"Garden\",\"usable\":false,\"why\":\"not-32-bytes\"}]}" }' "$HOME/.tools/wrong"
    [ ! -s "$HOME/.tools/wrong" ] ;;
  "status --json")
    if [ -f "$HOME/.tools/no-queue" ]; then echo "lease: the queue does not answer. Nothing changed" >&2; exit 1; fi
    job=
    # The installer sees nothing of a job on another computer whose command is gone.
    if [ -f "$HOME/.tools/job" ] || [ -f "$HOME/.tools/far-job" ]; then job="{\"number\":\"7\",\"on\":\"$name\",\"typed_on\":\"Garden\"}"; fi
    echo "{\"form\":1,\"groups\":[{\"name\":\"$name\",\"runs\":[$job],\"hidden\":{\"jobs\":0}}],\"waiting\":[],\"waiting_hidden\":0,\"rented\":null,\"own\":[]}" ;;
  "leave ")
    if [ -f "$HOME/.tools/no-queue" ]; then echo "lease: The queue does not answer, so nothing was changed." >&2; exit 1; fi
    rm -f "${BED:?}/attic/.oma/engine-room/config/keys/${name:?}"
    _FILE=$config/computer.json _KEY=server _VALUE= _ENDS=yes _PARENTS=$config/none awk -v op=del -f "$FIELDS/json.awk" -f "$FIELDS/field.awk" > "$config/computer.new" && /bin/mv "$config/computer.new" "$config/computer.json" || exit 1
    echo "lease: This computer has left the queue." ;;
esac
END
  put "$at/install" <<'END'
#!/bin/sh
set -eu
stop() { echo "Engine Room: $1" >&2; exit 1; }
HOME=$(cd "$HOME" && pwd -P)
root=$HOME/.oma/engine-room/program data=$HOME/.oma/engine-room/data
mkdir -p "$HOME/.tools"
if [ "$(uname)" = Darwin ]; then units=$HOME/Library/LaunchAgents kind=plist; else units=$HOME/.config/systemd/user kind=service; fi
begins() {
  echo "$1" >> "$HOME/.tools/begun"
  if [ $kind = service ]; then systemctl --user restart "$1"; return; fi
  halts "$1"
  launchctl bootstrap "gui/$(id -u)" "$units/$1.plist"
}
halts() {
  if [ $kind = service ]; then systemctl --user disable --now "$1"; return; fi
  launchctl bootout "gui/$(id -u)/$1" 2>/dev/null || :
  while launchctl print "gui/$(id -u)/$1" >/dev/null 2>&1; do sleep 1; done
}
service() { # name, what "start" gets
  mkdir -p "$units"
  if [ $kind = service ]; then printf '[Service]\nExecStart="/bin/sh" -lc "exec '"'%s/start'"' %s"\n' "$root" "$2"
  else echo "<key>ProgramArguments</key><array><string>/bin/sh</string><string>-lc</string><string>exec '$root/start' $2</string></array>"
  fi > "$units/$1.new"
  mv "$units/$1.new" "$units/$1.$kind"
}
if [ "${1-}" = --remove ]; then
  echo remove >> "$HOME/.tools/installer"
  if [ -f "$HOME/.tools/job" ]; then echo "Engine Room: a job of this computer is not over. Nothing changed" >&2; exit 3; fi
  if [ "${2-}" != --nothing-rented ] && [ -f "$data/queue/line" ] && [ ! -x "$root/lease" ]; then stop "Nobody knows whether a computer is still rented"; fi
  for one in engine-room.receiver engine-room.queue; do
    [ -f "$units/$one.$kind" ] || continue
    halts "$one"
    rm -f "${units:?}/${one:?}.${kind:?}"
  done
  [ "$(readlink "$HOME/.local/bin/lease")" != "$root/lease" ] || rm -f "${HOME:?}/.local/bin/lease"
  rm -f "${root:?}/lease"
  rm -rf "${root:?}"/[0-9]*/node
  rm -rf "${root:?}"
  rm -rf "${data:?}/record/2026-01"
  rm -rf "${data:?}/record"
  rm -rf "${data:?}/queue/record"
  rm -rf "${data:?}/queue"
  rm -rf "${HOME:?}/.oma/engine-room/cache/code"
  rmdir "$data" "$HOME/.oma/engine-room/cache" "$HOME/.oma/engine-room" 2>/dev/null || :
  echo "Engine Room is gone."
  exit 0
fi
from= door=
while [ $# -gt 0 ]; do
  case $1 in --from) from=$2; shift 2 ;; --queue) door="$2 $3"; shift 3 ;; *) stop "it does not know $1" ;; esac
done
echo "install${door:+ $door}" >> "$HOME/.tools/installer"
[ ! -f "$HOME/.tools/no-git" ] || stop "it needs git, and this computer has none. Nothing changed"
if [ -z "$door" ] && grep -s '"server"' "$HOME/.oma/engine-room/config/computer.json" >/dev/null && ! grep -q '"address"' "$HOME/.oma/engine-room/config/computer.json"; then stop "computer.json does not say which queue this computer asks. Nothing changed"; fi
version=$(sed -n 's/^version //p' "$from/release")
old=$(readlink "$root/current" 2>/dev/null || :)
mkdir -p "$root" "$data"
if [ ! -d "$root/$version" ]; then
  rm -rf "${root:?}/new.it"
  mkdir "$root/new.it"
  tar -xzf "$from"/engine-room-*.tar.gz -C "$root/new.it"
  mv "$root/new.it" "$root/$version"
fi
printf '#!/bin/sh\nexit 0\n' > "$root/start"
printf '#!/bin/sh\nexec sh "%s/current/src/lease.sh" "$@"\n' "$root" > "$root/lease"
chmod 755 "$root/start" "$root/lease"
rm -f "${root:?}/current"
ln -s "$version" "$root/current"
if [ -n "$old" ] && [ "$old" != "$version" ] && [ -z "$door" ] && [ -f "$units/engine-room.queue.$kind" ]; then begins engine-room.queue; fi
if [ -n "$door" ]; then
  mkdir -p "$data/queue"
  [ -f "$data/queue/line" ] || echo "the jobs that wait" > "$data/queue/line"
  service engine-room.queue "queue '$data/queue' $door"
  if [ -f "$HOME/.tools/written-anew" ]; then cat "$HOME/.tools/written-anew" > "$units/turns.$kind"; : > "$HOME/.tools/running/turns"; fi
  [ ! -f "$HOME/.tools/not-ready" ] || stop "the queue was not ready within 2 minutes"
  begins engine-room.queue
fi
if [ -f "$units/engine-room.receiver.$kind" ] || grep -qs '"server"' "$HOME/.oma/engine-room/config/computer.json"; then
  service engine-room.receiver receiver
  if [ "$old" != "$version" ] || [ ! -f "$HOME/.tools/running/engine-room.receiver" ]; then begins engine-room.receiver; fi
fi
rm -rf "${root:?}/marketplace"
cp -R "$root/$version/marketplace" "$root/marketplace"
[ -e "$HOME/.local/bin/lease" ] || [ -L "$HOME/.local/bin/lease" ] || { mkdir -p "$HOME/.local/bin" && ln -s "$root/lease" "$HOME/.local/bin/lease"; }
echo "Engine Room $version."
END
  chmod +x "$at/node"
  echo "version $1" > "$BED/releases/$1/release"
  for one in linux-x64 linux-arm64 macos-x64 macos-arm64; do
    tar -czf "$BED/releases/$1/engine-room-$one.tar.gz" -C "$at" .
    echo "$(sha256sum "$BED/releases/$1/engine-room-$one.tar.gz" | cut -d ' ' -f 1)  engine-room-$one.tar.gz" >> "$BED/releases/$1/release"
  done
}

# The invented web is one flat folder, so it gives out one release at a time.
engine_out() { mkdir -p "$BED/web"; cp "$BED/releases/$1"/* "$BED/web/"; }

engine_card() { # computer, version or nothing for a card without it, settings
  plugin=
  [ -z "$2" ] || plugin="\"engine-room\": { \"version\": \"$2\", \"sum\": \"$(sha256sum "$BED/releases/$2/release" | cut -d ' ' -f 1)\"${3:+, $3} }"
  reach= folder=$BED/desk/fleet/Computers work="Own work"
  case $1 in
    Attic) reach='"reach": { "ssh": "attic" }, ' ;;
    Booth) reach='"reach": { "ssh": "booth" }, ' folder="$BED/desk/fleet/Clients/Tallow Street Radio/Computers" work="Tallow Street Radio" ;;
  esac
  put "$folder/$1.json" <<END
{ "computer": 1, "name": "$1", "system": "${system:-linux}", $reach"works_for": ["$work"], "plugins": { $plugin } }
END
}

engines() {
  fleet "${system:-linux}"
  export SHELL=/bin/sh
  # The invented installer asks for the system, and here that is the one of the card, whatever the test runs on.
  printf '#!/bin/sh\ncase $* in "" | -s) echo %s ;; *) exec /usr/bin/uname "$@" ;; esac\n' "$([ "${system:-linux}" = linux ] && echo Linux || echo Darwin)" > "$BED/tools/uname"
  chmod +x "$BED/tools/uname"
  shared='"queue_on": "Attic", "address": "attic.example.ts.net", "port": "4600"'
  room=$BED/attic/.oma/engine-room
  engine_release 0.6.0
  engine_release 0.7.0
  engine_out 0.6.0
  engine_card Desk ""
  engine_card Attic ""
}

# What the installer of the maker does when the person types it. Without a door it keeps no queue.
engine_by_hand() { # home, version, door
  mkdir -p "$BED/by-hand/$2"
  cp "$BED/releases/$2/release" "$BED/releases/$2/engine-room-linux-x64.tar.gz" "$BED/by-hand/$2/"
  HOME=$BED/$1 sh "$BED/pack/engine-$2/install" --from "$BED/by-hand/$2" ${3:+--queue $3} >/dev/null 2>&1 </dev/null || wrong "the installer by hand on $1"
}

# A computer.json and a key by hand, on both sides.
engine_let_in() { # home, its name in the queue
  mkdir -p "$BED/$1/.oma/engine-room/config" "$room/config/keys"
  chmod 700 "$room/config" "$room/config/keys"
  echo "{ \"name\": \"$2\", \"server\": { \"address\": \"attic.example.ts.net:4600\", \"key_file\": \"~/.oma/engine-room/config/key\" } }" > "$BED/$1/.oma/engine-room/config/computer.json"
  (umask 077; head -c 32 /dev/urandom > "$BED/$1/.oma/engine-room/config/key")
  cp -p "$BED/$1/.oma/engine-room/config/key" "$room/config/keys/$2"
}

# Which files these are, what is in them, and how often each service began.
engine_as_it_runs() {
  (cd "$BED/$1" && find .oma/engine-room .config/systemd .local/bin .tools/running ! -type d ! -path '*/cache/*' -exec ls -i {} + 2>/dev/null | sort
    find .oma/engine-room/config .oma/engine-room/data -type f -exec cksum {} + 2>/dev/null | sort
    cat .tools/begun .tools/installer 2>/dev/null)
}

engine_room_alone_is_its_installer_and_nothing_else() { # case
  engines
  put Computers/Attic.json <<'END'
{ "computer": 1, "name": "Attic", "system": "linux", "reach": { "ssh": "attic" }, "works_for": ["Own work"], "plugins": { "engine-room": {} } }
END
  # The list names a release that the invented web does not have.
  dock up Attic
  has "EngineRoom/releases/download/v0.7.7/release is not the file it should be"
  gone "$room/program"
  put Computers/Attic.json <<'END'
{ "computer": 1, "name": "Attic", "system": "linux", "reach": { "ssh": "attic" }, "works_for": ["Own work"], "plugins": { "engine-room": { "sum": "" } } }
END
  dock up Attic
  has "broken   engine-room: engine-room has no sum"
  gone "$room/program"
  gone "$BED/attic/.tools/installer"
  engine_card Attic 0.6.0
  dock up Attic
  has "engine-room: installed Engine Room 0.6.0"
  has "works    basics, engine-room"
  is "$(cat "$BED/attic/.tools/installer")" install "what the installer was told"
  gone "$room/config/computer.json"
  gone "$BED/attic/.tools/begun"
  is "$(cat "$BED/attic/.tools/claude")" engine-room@engine-room-marketplace "the agent plugin"
  there "$BED/attic/.oma/bin/lease"
  is "$(sort -u "$BED/attic/.tools/lease")" "check --json" "what lease was asked"
  before=$(all_of attic)
  dock up Attic
  same "$(engine_quiet "$before")" "$(engine_quiet "$(all_of attic)")" "the second up changed something"
  engine_card Attic 0.6.0 '"cores": "4", "last": "true", "of_others": "0", "group": "mac=10=Desk", "more": ["secret_files=[\"~/.netrc\"]", "who=[\"~/bin/who-types\"]", "own_programs=[{\"program\":\"python3.12\",\"with\":[\"main.py\"],\"memory_gb\":30}]"]'
  dock up Attic
  has "works    basics, engine-room"
  is "$(tr -d ' \n' < "$room/config/computer.json")" '{"cores":4,"last":true,"of_others":0,"group":{"name":"mac","cores":10,"alone":"Desk"},"secret_files":["~/.netrc"],"who":["~/bin/who-types"],"own_programs":[{"program":"python3.12","with":["main.py"],"memory_gb":30}]}' "the settings"
  engine_card Attic 0.6.0
  dock up Attic
  is "$(tr -d ' \n' < "$room/config/computer.json")" '{"last":false}' "the settings after they left the card"
  is "$(cat "$BED/attic/.tools/installer")" install "the installer after other settings"
}

# What the invented lease writes down of being asked is no change.
engine_quiet() { printf '%s\n' "$1" | grep -vE '/\.tools/(lease|wrong)'; }

engine_room_takes_no_setting_that_does_not_fit() { # case
  engines
  refuses() { # settings, what it says
    engine_card Attic 0.6.0 "$1"
    dock up Attic
    has "$2"
    gone "$room/program"
    gone "$room/config/computer.json"
  }
  refuses '"queue_on": "Attic"' "need the address and the port"
  refuses '"address": "attic.example.ts.net"' "need the address and the port"
  refuses '"queue_on": "Attic", "address": "https://attic.example.ts.net", "port": "4600"' "write the address alone"
  refuses '"queue_on": "Attic", "address": "203.0.113.7", "port": "4600"' "is open to the internet"
  refuses '"group": "mac=ten=Desk"' "the setting group cannot be"
  refuses '"more": ["cores=3"]' "cores is written from the card already"
  refuses '"more": ["name=attic"]' "is not <field>=<value in JSON>"
  engine_card Attic 0.6.0
  swap Computers/Attic.json '"version": "0.6.0"' '"version": "0.5.0"'
  dock up Attic
  has "write a release of 0.6.0 or newer"
  engine_card Attic 0.6.0
  echo "version 0.6.0" > "$BED/web/release"
  dock up Attic
  has "is not the file it should be"
  engine_out 0.6.0
  for one in "$BED"/web/engine-room-*; do echo half > "$one"; done
  dock up Attic
  has "did not arrive whole"
  gone "$BED/attic/.tools/installer"
  engine_out 0.6.0
  : | put "$BED/attic/.tools/no-git"
  dock up Attic
  has "waits    engine-room: On Attic Engine Room was not installed: it needs git"
  gone "$room/program"
}

engine_queue() {
  engines
  engine_card Attic 0.6.0 "$shared, \"cores\": \"6\""
  engine_card Desk 0.6.0 "$shared"
  dock up Attic
}

# The line of a key with the words of the invented ssh.
engine_line() { sed "s/ssh KEEPER/ssh attic/g; s/ssh COMPUTER/ssh $1/g"; }

engine_room_shares_a_queue_and_one_line_makes_the_key() { # case
  engine_queue
  has "made the key of Attic for its own queue"
  is "$(cat "$BED/attic/.tools/installer")" "install attic.example.ts.net 4600" "what the installer was told"
  cmp "$room/config/key" "$room/config/keys/Attic" || wrong "the two sides of its own key"
  is "$(ls -l "$room/config/key" | cut -c 1-10) $(ls -ld "$room/config/keys" | cut -c 1-10)" "-rw------- drwx------" "who may read the keys"
  has "waits    engine-room: No card of an area on Attic says"
  hasnt "is there on one side only"
  echo '{ "area": 1, "name": "Own work", "kind": "own", "heavy_on": ["Attic", "Desk"] }' | put "$BED/attic/.oma/areas/own.json"
  dock check Attic
  has "works    basics, engine-room"
  dock up Desk
  has "broken   engine-room: Desk has no key for the queue yet"
  there "$BED/desk/.tools/running/engine-room.receiver"
  hasnt "does not reach the computer that keeps the queue"
  gone "$BED/desk/.config/systemd/user/engine-room.queue.service"
  gone "$BED/desk/.oma/engine-room/config/key"
  # What is printed is what Agent.md says, and it is typed as it stands.
  line=$(printf '%s\n' "$said" | sed -n "s/.*The key is not shown: \(ssh KEEPER.*'cd ~\/.oma\/engine-room\/config && mv key.new key'\).*/\1/p" | head -n 1)
  same "$(sed -n '/^ssh KEEPER/s/NAME/Desk/gp' "$here/Plugins/engine-room/Agent.md")" "$line" "the line of check and the one of Agent.md"
  printf '%s\n' "$line" | engine_line desk > "$BED/line"
  shown=$(sh "$BED/line" 2>&1) || wrong "the line did not come to its end: $shown"
  is "$shown" "" "what the line shows"
  key=$BED/desk/.oma/engine-room/config/key
  is "$(wc -c < "$key" | tr -d ' ')" 32 "the length of the key"
  cmp "$key" "$room/config/keys/Desk" || wrong "the two sides are not the same"
  is "$(ls -l "$key" | cut -c 1-10) $(ls -l "$room/config/keys/Desk" | cut -c 1-10)" "-rw------- -rw-------" "who may read the key"
  gone "$key.new"
  is "$(ls -A "$room/config/keys" | paste -s -d ' ' -)" "Attic Desk" "the keys on attic"
  echo '{ "area": 1, "name": "Own work", "kind": "own", "heavy_on": ["Attic", "Desk"] }' | put "$BED/desk/.oma/areas/own.json"
  dock up Desk
  has "works    basics, engine-room"
  # A key that stands is not made anew, on whichever side.
  before=$(cksum < "$key")
  if sh "$BED/line" >/dev/null 2>&1; then wrong "the line was typed twice"; fi
  rm "$room/config/keys/Desk"
  if sh "$BED/line" > "$BED/shown" 2>&1; then wrong "the line wrote over the key of desk"; fi
  grep -q "Desk has a key already" "$BED/shown" || wrong "it does not say why: $(cat "$BED/shown")"
  is "$(cksum < "$key")" "$before" "the key of desk"
  gone "$room/config/keys/Desk"
  is "$(ls -A "$room/config/keys")" Attic "what a line that failed left on attic"
  dock check Desk
  has "broken   engine-room: the key of Desk is there on one side only"
  dock up Desk
  is "$(cksum < "$key")" "$before" "the key of desk after up"
  # The other way round.
  cp -p "$key" "$room/config/keys/Desk"
  rm "$key"
  dock up Desk
  has "Desk has no key for the queue yet"
  gone "$key"
  if sh "$BED/line" > "$BED/shown" 2>&1; then wrong "the line wrote over the key on attic"; fi
  grep -q "The queue has a key of Desk already" "$BED/shown" || wrong "it does not say why: $(cat "$BED/shown")"
  gone "$key.new"
  # The one that keeps the queue: neither side of its own is made while the other is there.
  mine=$(cksum < "$room/config/keys/Attic")
  rm "$room/config/key"
  dock up Attic
  has "the key of Attic is there on one side only"
  is "$(cksum < "$room/config/keys/Attic")" "$mine" "the side that stands"
  gone "$room/config/key"
  chmod 644 "$BED/desk/.oma/engine-room/config/computer.json"
  # Nothing here starts a receiver, rents or switches on a guard, and no key leaves its place.
  is "$(cat "$BED/attic/.tools/lease" "$BED/desk/.tools/lease" | sort -u)" "check --json" "what lease was asked"
  cat "$BED/line" | grep -q /dev/urandom || wrong "the line makes no key"
}

engine_room_of_a_client_knows_only_the_address() { # case
  engine_queue
  client
  engine_card Booth 0.6.0 '"address": "attic.example.ts.net", "port": "4600"'
  dock up Booth
  has "Booth has no key for the queue yet"
  hasnt Attic
  is "$(tr -d ' \n' < "$BED/booth/.oma/engine-room/config/computer.json")" '{"name":"Booth","server":{"address":"attic.example.ts.net:4600","key_file":"~/.oma/engine-room/config/key"}}' "its settings"
  # The script of the plugin is the same for everybody, and its examples name computers that are nobody's.
  named=$(grep -rlE 'Attic|Desk' "$BED/booth/.oma" "$BED/booth/.config" | grep -v '/data/engine-room/plugin/')
  is "$named" "" "what names another computer of the person"
}

engine_room_that_stands_is_taken_over_as_it_runs() { # case
  engines
  # Alone, by hand, with settings.
  engine_by_hand desk 0.6.0
  echo '{ "cores": 3 }' | put "$BED/desk/.oma/engine-room/config/computer.json"
  engine_card Desk 0.6.0
  : > "$BED/desk/.tools/job"
  before=$(engine_as_it_runs desk)
  dock up Desk
  has "works    basics, engine-room"
  same "$before" "$(engine_as_it_runs desk)" "taking over one that stands alone"
  # The one that keeps the queue, with everything in it.
  engine_let_in attic Attic
  engine_let_in desk Desk
  engine_by_hand attic 0.6.0 "attic.example.ts.net 4600"
  echo "job 7 is open, one computer is rented" > "$room/data/queue/line"
  echo ended | put "$room/data/queue/record/2026-01"
  echo ended | put "$room/data/record/2026-01"
  echo '{ "area": 1, "name": "Own work", "kind": "own", "heavy_on": [] }' | put "$BED/attic/.oma/areas/own.json"
  : > "$BED/attic/.tools/job"
  before=$(engine_as_it_runs attic)
  # The card names none, or another door.
  engine_card Attic 0.6.0
  dock plan Attic
  has "other    service engine-room.queue"
  dock up Attic
  has "On Attic runs the queue of Engine Room at attic.example.ts.net 4600, and the card does not name Attic as queue_on"
  engine_card Attic 0.6.0 '"queue_on": "Attic", "address": "attic.example.ts.net", "port": "4700"'
  dock up Attic
  has "the queue of Engine Room is at attic.example.ts.net 4600, and the card says attic.example.ts.net 4700"
  same "$before" "$(engine_as_it_runs attic)" "one that has to wait"
  gone "$BED/attic/.oma/bin/lease"
  engine_card Attic 0.6.0 "$shared"
  dock plan Attic
  has "service engine-room.receiver, service engine-room.queue"
  hasnt "other "
  hasnt "by its own installer"
  dock up Attic
  has "works    basics, engine-room"
  same "$before" "$(engine_as_it_runs attic)" "taking over the one with the queue"
  hasnt "made the key"
  # A home may have a space in its name.
  for file in engine-room.queue engine-room.receiver; do
    file=$BED/attic/.config/systemd/user/$file.service
    sed "s|[^ '\"]*/attic/\.oma/|$BED/the attic/.oma/|g" "$file" > "$BED/spaced"
    cat "$BED/spaced" > "$file"
  done
  grep -qF "$BED/the attic/.oma/engine-room/data/queue'" "$BED/attic/.config/systemd/user/engine-room.queue.service" || wrong "the service has no space in it"
  before=$(engine_as_it_runs attic)
  dock up Attic
  has "works    basics, engine-room"
  same "$before" "$(engine_as_it_runs attic)" "a queue in a home with a space"
  # Off again, no server without an address is left, which its installer would refuse.
  rm "$BED/attic/.tools/job"
  rm "$room/config/keys/Desk"
  key=$(cksum < "$room/config/key")
  engine_card Attic ""
  dock up Attic
  has "took Engine Room away with its own installer"
  # What the person wrote of the server stays, and Engine Room refuses it so. A later one without a queue goes on all the same.
  has "left server in ~/.oma/engine-room/config/computer.json, because Loading Dock did not write all of it"
  grep -q key_file "$room/config/computer.json" || wrong "the key_file that the person wrote: $(cat "$room/config/computer.json")"
  is "$(cksum < "$room/config/key")" "$key" "the key of the one that went"
  engine_card Attic 0.6.0
  typed plan Attic
  has "without its server, which names no queue"
  grep -q key_file "$room/config/computer.json" || wrong "a plan changed the settings"
  dock up Attic
  has "installed Engine Room 0.6.0"
  has "kept a copy of ~/.oma/engine-room/config/computer.json in"
  ! grep -q server "$room/config/computer.json" || wrong "a server without an address: $(cat "$room/config/computer.json")"
  grep -rqs key_file "$BED/attic/.oma/loading-dock/data/engine-room/before" || wrong "no copy of the settings: $said"
  is "$(cksum < "$room/config/key")" "$key" "the key after a later up"
  # A further one, which the queue knows by the name of its system.
  client
  engine_let_in booth booth-7
  engine_by_hand booth 0.6.0
  before=$(engine_as_it_runs booth)
  engine_card Booth 0.6.0 '"address": "garden.example.ts.net", "port": "4600", "more": ["name=\"booth-7\""]'
  dock up Booth
  has "asks the queue at attic.example.ts.net:4600, and the card says garden.example.ts.net:4600"
  engine_card Booth 0.6.0 '"address": "attic.example.ts.net", "port": "4600"'
  dock up Booth
  has "the queue knows this computer as booth-7"
  typed plan Booth
  has "it is booth-7 there, and would be Booth"
  is "$(signs)" "" "a sign for a name that the queue goes by"
  engine_card Booth 0.6.0 '"address": "attic.example.ts.net", "port": "4600", "more": ["name=\"booth-7\""]'
  dock up Booth
  hasnt "broken "
  same "$before" "$(engine_as_it_runs booth)" "taking over a further one"
}

engine_room_older_by_hand_is_renewed_and_a_newer_one_waits() { # case
  engines
  engine_let_in attic Attic
  engine_by_hand attic 0.6.0 "attic.example.ts.net 4600"
  echo "job 7 is open" > "$room/data/queue/line"
  HOME=$BED/attic claude plugin marketplace add "$room/program/marketplace"
  HOME=$BED/attic claude plugin install engine-room@engine-room-marketplace
  engine_out 0.7.0
  engine_card Attic 0.7.0 "$shared"
  dock plan Attic
  has "Engine Room 0.7.0 in place of 0.6.0, by its own installer"
  has "the queue is away for up to 2 minutes"
  dock up Attic
  has "engine-room: installed Engine Room 0.7.0 in place of 0.6.0"
  hasnt "by hand"
  is "$(readlink "$room/program/current")" 0.7.0 "the program"
  is "$(cat "$room/data/queue/line")" "job 7 is open" "the queue"
  is "$(tail -n 1 "$BED/attic/.tools/installer")" install "the installer has the door already"
  is "$(cat "$BED/attic/.claude/plugins/cache/engine-room-marketplace/engine-room"/*/hooks/engine-room.sh)" "lease hook 0.7.0" "the agent plugin"
  # Somebody brought a newer one by hand meanwhile.
  engine_release 0.8.0
  engine_by_hand attic 0.8.0
  before=$(engine_as_it_runs attic)
  dock up Attic
  has "waits    engine-room: On Attic stands Engine Room 0.8.0, which is newer than 0.7.0 of the card"
  has 'the version "0.8.0", and as sum the sha256 of https://github.com/krzysztofdudek/EngineRoom/releases/download/v0.8.0/release'
  same "$before" "$(engine_as_it_runs attic)" "a newer one that waits"
  engine_card Attic 0.8.0 "$shared"
  engine_out 0.8.0
  dock up Attic
  same "$before" "$(engine_as_it_runs attic)" "the newer one once the card names it"
  # The way back goes through the card.
  engine_out 0.7.0
  engine_card Attic 0.7.0 "$shared"
  dock up Attic
  is "$(readlink "$room/program/current")" 0.7.0 "the program after the way back"
  is "$(cat "$room/data/queue/line")" "job 7 is open" "the queue after the way back"
}

engine_room_of_an_unfinished_up_goes_back_by_the_card() { # case
  engines
  mkdir "$BED/away"
  mv "$BED/tools/claude" "$BED/away/claude"
  rm "$BED/tools/codex" "$BED/tools/copilot"
  engine_out 0.7.0
  engine_card Attic 0.7.0
  dock up Attic
  has "installed Engine Room 0.7.0"
  has "waits    engine-room: There is no agent program on Attic"
  engine_out 0.6.0
  engine_card Attic 0.6.0
  dock up Attic
  has "installed Engine Room 0.6.0 in place of 0.7.0"
  is "$(readlink "$room/program/current")" 0.6.0 "the program after the way back"
  # One that somebody renewed by hand since waits all the same.
  engine_by_hand attic 0.7.0
  dock up Attic
  has "waits    engine-room: On Attic stands Engine Room 0.7.0, which is newer than 0.6.0 of the card"
  is "$(readlink "$room/program/current")" 0.7.0 "a newer one by hand"
}

engine_room_names_what_another_tool_laid_beside_it() { # case
  engines
  engine_by_hand attic 0.6.0
  rm "$BED/attic/.local/bin/lease"
  ln -s ../../lease.sh "$BED/attic/.local/bin/lease"
  units=$BED/attic/.config/systemd/user
  printf '[Service]\nExecStart=%s/program/start receiver\n' "$room" | put "$units/old-lease.service"
  : | put "$BED/attic/.tools/running/old-lease"
  echo '{ "hooks": { "SessionStart": [ { "hooks": [ { "type": "command", "command": "lease help agents" } ] } ] } }' | put "$BED/attic/.claude/settings.json"
  engine_card Attic 0.6.0
  dock plan Attic
  has "other    service old-lease"
  has "calls lease by itself"
  dock up Attic
  has "waits    engine-room: On Attic the service old-lease starts Engine Room, and Engine Room did not write it"
  there "$BED/attic/.tools/running/old-lease"
  is "$(readlink "$BED/attic/.local/bin/lease")" ../../lease.sh "the command of the other tool"
  for round in 1 2; do
    typed plan Attic
    typed up Attic $(signs)
  done
  gone "$BED/attic/.tools/running/old-lease"
  gone "$units/old-lease.service"
  is "$(readlink "$BED/attic/.local/bin/lease")" "$(cd "$BED/attic" && pwd -P)/.oma/engine-room/program/lease" "the command after the yes"
  has "calls lease by itself, and the agent plugin does the same"
  grep -q "lease help agents" "$BED/attic/.claude/settings.json" || wrong "the hook of the person is gone"
  rm "$BED/attic/.claude/settings.json"
  dock up Attic
  has "engine-room"
  hasnt "calls lease"
  engine_card Attic ""
  dock up Attic
  gone "$units/old-lease.service"
  is "$(readlink "$BED/attic/.local/bin/lease")" ../../lease.sh "the command of the other tool, back"
}

engine_room_goes_when_no_job_runs_and_the_queue_goes_last() { # case
  engine_queue
  dock up Desk
  printf '%s\n' "$said" | sed -n "s/.*The key is not shown: \(ssh KEEPER.*mv key.new key'\).*/\1/p" | head -n 1 | engine_line desk > "$BED/line"
  sh "$BED/line" || wrong "the line"
  echo ended | put "$room/data/queue/record/2026-01"
  echo ended | put "$BED/desk/.oma/engine-room/data/record/2026-01"
  engine_card Attic ""
  dock up Attic
  has "Engine Room on Attic stays as it is: it keeps the queue for Desk"
  there "$BED/attic/.tools/running/engine-room.queue"
  engine_card Desk ""
  : > "$BED/desk/.tools/job"
  dock up Desk
  has "waits    engine-room: it has to go, and waits: Engine Room on Desk stays as it is: a job runs or waits there. When it is over, loading-dock plan Desk, then loading-dock up Desk takes it off"
  hasnt "broken "
  hasnt "still there"
  dock check Desk
  has "waits    engine-room: it waits to go. The last up said: Engine Room on Desk stays as it is: a job runs or waits there"
  there "$room/config/keys/Desk"
  there "$BED/desk/.tools/running/engine-room.receiver"
  rm "$BED/desk/.tools/job"
  : > "$BED/desk/.tools/no-queue"
  dock up Desk
  has "nobody can tell whether a job runs, because lease status fails and says: the queue does not answer"
  has "broken   engine-room: it had to go, and is not taken off whole"
  dock check Desk
  hasnt "waits to go"
  there "$BED/desk/.oma/engine-room/program/current/node"
  rm "$BED/desk/.tools/no-queue"
  dock up Desk
  has "left the queue"
  has "took Engine Room away with its own installer"
  has "kept its keys, and the settings that were not from the card, in ~/.oma/engine-room/config"
  has "kept the record of ended jobs"
  gone "$room/config/keys/Desk"
  gone "$BED/desk/.oma/engine-room/program"
  gone "$BED/desk/.oma/bin/lease"
  gone "$BED/desk/.local/bin/lease"
  there "$BED/desk/.oma/engine-room/config/key"
  there "$BED/desk/.oma/engine-room/data/record/2026-01"
  gone "$BED/desk/.tools/running/engine-room.receiver"
  [ ! -s "$BED/desk/.tools/claude" ] || wrong "the agent plugin is still there: $(cat "$BED/desk/.tools/claude")"
  : > "$BED/attic/.tools/job"
  dock up Attic
  has "Engine Room on Attic stays as it is: a job runs or waits there"
  rm "$BED/attic/.tools/job"
  mine=$(cksum < "$room/config/key")
  dock up Attic
  has "the queue went with it"
  gone "$room/program"
  there "$room/data/queue/record/2026-01"
  is "$(cksum < "$room/config/keys/Attic")" "$mine" "the key that was kept"
  # Named again with another setting, it goes on with its keys, and nobody is asked for a yes.
  engine_card Attic 0.6.0 "$shared, \"cores\": \"2\""
  dock plan Attic
  hasnt "other "
  dock up Attic
  has "engine-room: installed Engine Room 0.6.0"
  hasnt "by hand"
  hasnt "made the key"
  is "$(cksum < "$room/config/keys/Attic")" "$mine" "the key that came back"
  grep -q '"cores": 2' "$room/config/computer.json" || wrong "the setting that was changed meanwhile"
  there "$room/data/queue/record/2026-01"
}

engine_room_by_hand_does_not_go_with_its_plugin() { # case
  engines
  engine_by_hand attic 0.6.0
  engine_card Attic 0.7.0
  before=$(engine_as_it_runs attic)
  # It would be renewed, and the release does not come. So nothing was taken over, and the plugin is not only waiting.
  rm "$BED/web/release"
  dock up Attic
  has "release of Engine Room 0.7.0 did not come to Attic"
  gone "$BED/attic/.oma/bin/lease"
  engine_card Attic ""
  dock up Attic
  has "Engine Room was installed by hand on Attic. Take it off with its installer first"
  same "$before" "$(engine_as_it_runs attic)" "one that was never taken over"
}

# The unit of another tool, which starts the queue of attic in words of its own.
engine_odd_queue() { # name, folder of its jobs
  printf '[Unit]\nDescription=Turns\n[Service]\nExecStart=%s/program/current/node %s/program/current/src/programs/queue.ts %s attic.example.ts.net 4600\n' "$room" "$room" "${2:-$room/data/queue}" |
    put "$BED/attic/.config/systemd/user/$1.service"
  : | put "$BED/attic/.tools/running/$1"
}

engine_room_leaves_a_queue_that_another_tool_starts() { # case
  engines
  engine_let_in attic Attic
  engine_by_hand attic 0.6.0
  for name in engine-room.queue turns; do
    engine_odd_queue $name
    before=$(engine_as_it_runs attic)
    engine_card Attic 0.6.0
    typed plan Attic
    has "it keeps the queue, and the card has none here"
    is "$(signs)" "" "a sign that would end the queue $name"
    typed up Attic
    has "On Attic runs the queue of Engine Room at attic.example.ts.net 4600, and the card does not name Attic as queue_on"
    engine_card Attic 0.6.0 '"queue_on": "Attic", "address": "attic.example.ts.net", "port": "4700"'
    dock up Attic
    has "the queue of Engine Room is at attic.example.ts.net 4600, and the card says attic.example.ts.net 4700"
    engine_odd_queue $name "$BED/attic/turns"
    engine_card Attic 0.6.0 "$shared"
    typed plan Attic
    is "$(signs)" "" "a sign for a queue with other jobs"
    typed up Attic
    has "it keeps its jobs in another folder than ~/.oma/engine-room/data/queue"
    engine_odd_queue $name
    # Only with the card that fits it goes after a yes, and not before what comes in its place is there.
    typed plan Attic
    signs=$(signs)
    [ -n "$signs" ] || wrong "no sign for $name: $said"
    rm -rf "$BED/aside"
    mv "$BED/web" "$BED/aside"
    typed up Attic $signs
    has "did not come to Attic"
    same "$before" "$(engine_as_it_runs attic)" "the queue $name after a download that failed"
    mv "$BED/aside" "$BED/web"
    # Nor when its installer fails after the yes.
    : > "$BED/attic/.tools/no-git"
    unit=$(cksum < "$BED/attic/.config/systemd/user/$name.service")
    typed plan Attic
    typed up Attic $(signs)
    has "Engine Room was not installed: it needs git, and this computer has none. Then loading-dock up Attic"
    hasnt "Nothing changed"
    hasnt "took away the service"
    has "laid the service $name back"
    has "started $name again as it was"
    is "$(cksum < "$BED/attic/.config/systemd/user/$name.service")" "$unit" "the service $name after an installer that failed"
    there "$BED/attic/.tools/running/$name"
    gone "$room/cache/set-aside"
    rm "$BED/attic/.tools/no-git"
    [ $name = engine-room.queue ] || break
    rm "$BED/attic/.config/systemd/user/$name.service" "$BED/attic/.tools/running/$name"
  done
  typed plan Attic
  typed up Attic $(signs)
  has "took away the service turns"
  gone "$BED/attic/.tools/running/turns"
  there "$BED/attic/.tools/running/engine-room.queue"
  is "$(tail -n 1 "$BED/attic/.tools/installer")" "install attic.example.ts.net 4600" "the queue in its place"
}

engine_room_changes_nothing_when_the_release_does_not_come() { # case
  engine_queue
  before=$(engine_as_it_runs attic)
  mv "$BED/web" "$BED/aside"
  engine_card Attic 0.6.0 '"queue_on": "Attic", "address": "attic.example.ts.net", "port": "4700", "cores": "6"'
  dock up Attic
  has "release of Engine Room 0.6.0 did not come to Attic"
  same "$before" "$(engine_as_it_runs attic)" "the queue and its settings"
  mv "$BED/aside" "$BED/web"
  dock up Attic
  grep -q 4700 "$room/config/computer.json" || wrong "the settings after the release came"
  is "$(tail -n 1 "$BED/attic/.tools/installer")" "install attic.example.ts.net 4700" "the door after the release came"
}

engine_room_that_is_newer_and_broken_is_not_made_older() { # case
  engines
  engine_by_hand attic 0.7.0
  rm "$room/program/0.7.0/node"
  engine_card Attic 0.6.0
  dock up Attic
  has "On Attic stands Engine Room 0.7.0, which is newer than 0.6.0 of the card"
  is "$(readlink "$room/program/current")" 0.7.0 "the version"
  # Its installer takes the folder of a version for a whole one.
  engine_out 0.7.0
  engine_card Attic 0.7.0
  # Services run out of it, so it stays when the installer fails.
  before=$(cd "$room/program" && find . ! -type d | sort)
  : > "$BED/attic/.tools/no-git"
  dock up Attic
  has "it needs git"
  same "$before" "$(cd "$room/program" && find . ! -type d | sort)" "the program after an installer that failed"
  rm "$BED/attic/.tools/no-git"
  # After a cut it still lies aside.
  mkdir "$room/program/lacking"
  mv "$room/program/0.7.0" "$room/program/lacking/"
  : > "$BED/attic/.tools/no-git"
  dock up Attic
  there "$room/program/current/src/lease.sh"
  gone "$room/program/lacking"
  rm "$BED/attic/.tools/no-git"
  dock up Attic
  has "completed Engine Room 0.7.0"
  there "$room/program/0.7.0/node"
  gone "$room/program/lacking"
}

engine_room_brings_no_older_queue_of_another_tool_to_a_newer_version() { # case
  engines
  engine_let_in attic Attic
  engine_by_hand attic 0.6.0
  engine_odd_queue turns
  engine_out 0.7.0
  engine_card Attic 0.7.0 "$shared"
  before=$(engine_as_it_runs attic)
  typed plan Attic
  is "$(signs)" "" "a sign that leaves no way back"
  has "it keeps the queue with 0.6.0, and has to be at 0.7.0 before it is taken over"
  typed up Attic
  has "Let whoever laid that service bring Engine Room to 0.7.0 first"
  has 'When the tool that laid it is gone, write under engine-room the version "0.6.0", and as sum the sha256 of https://github.com/krzysztofdudek/EngineRoom/releases/download/v0.6.0/release'
  same "$before" "$(engine_as_it_runs attic)" "an older queue of another tool"
  # One that names its version starts that one, whatever lies beside it.
  engine_by_hand attic 0.7.0
  sed "s|program/current|program/0.6.0|g" "$BED/attic/.config/systemd/user/turns.service" > "$BED/turns"
  cat "$BED/turns" > "$BED/attic/.config/systemd/user/turns.service"
  typed plan Attic
  is "$(signs)" "" "a sign for a service that names an older version"
  hasnt "When the tool that laid it is gone"
  # A newer one than the card names, beside an older one that "current" leads to.
  sed "s|program/current|program/0.7.0|g; s|program/0.6.0|program/0.7.0|g" "$BED/turns" > "$BED/attic/.config/systemd/user/turns.service"
  engine_by_hand attic 0.6.0
  engine_out 0.6.0
  engine_card Attic 0.6.0 "$shared"
  typed plan Attic
  is "$(signs)" "" "a sign for a queue that is newer than the card"
  typed up Attic
  has 'keeps the queue with 0.7.0, which is newer than 0.6.0 of the card'
  has 'Write under engine-room the version "0.7.0", and as sum the sha256 of'
  # The way for one whose tool is gone: first at the version that stands there, then the card is raised.
  engine_odd_queue turns
  typed plan Attic
  typed up Attic $(signs)
  is "$(engine_queues_that_run)" engine-room.queue "the queue once both are at one version"
  engine_out 0.7.0
  engine_card Attic 0.7.0 "$shared"
  dock up Attic
  has "installed Engine Room 0.7.0 in place of 0.6.0"
}

# A queue of three days in each state that its service can be in.
engine_in_state() { # state
  one_agent
  engines
  engine_card Attic 0.6.0 "$shared"
  dock up Attic
  echo "job 7 is open" > "$room/data/queue/line"
  echo ended | put "$room/data/queue/record/2026-01"
  cp "$room/config/keys/Attic" "$room/config/keys/.kept"
  own=$BED/attic/.config/systemd/user/engine-room.queue.service
  on=$BED/attic/.tools/running
  case $1 in ours | ours-stopped | *-beside-ours) ;; *) rm "$own" ;; esac
  [ "$1" = ours ] || rm "$on/engine-room.queue"
  case $1 in theirs*) engine_odd_queue turns ;; esac
  case $1 in theirs-stopped) rm "$on/turns" ;; esac
  case $1 in none | *-stopped) : > "$BED/attic/.tools/no-queue" ;; esac
  [ "$1" != process ] || echo "77 $room/program/current/node $room/program/current/src/programs/queue.ts $room/data/queue attic.example.ts.net 4600" > "$BED/processes"
}

engine_state_now() {
  its=$(engine_queues_that_run)$([ ! -s "$BED/processes" ] || echo process)
  echo "${its:-nothing} runs, units: $(cd "$BED/attic/.config/systemd/user" 2>/dev/null && ls | grep -v receiver | sed 's/\.service$//' | paste -s -d , -), jobs: $(cat "$room/data/queue/line" 2>/dev/null || echo gone), record: $(cat "$room/data/queue/record/2026-01" 2>/dev/null || echo gone), key: $(cmp -s "$room/config/key" "$room/config/keys/Attic" && echo there || echo gone)"
}

engine_room_in_each_state_of_its_queue() { # case
  all=$BED
  whole="jobs: job 7 is open, record: ended, key: there"
  off="jobs: gone, record: ended, key: there"
  rows=0
  while read -r state act is; do
    (
      BED=$all/$state-$act
      engine_in_state $state
      case $act in
        up) engine_card Attic 0.6.0 "$shared, \"cores\": \"2\"" ;;
        failed) engine_card Attic 0.6.0 "$shared, \"cores\": \"2\""; : > "$BED/attic/.tools/not-ready"; rm "$room/program/current/src/words" ;;
        off) engine_card Attic "" ;;
      esac
      typed plan Attic
      typed up Attic $(signs)
      is "$(engine_state_now)" "$(eval "echo \"$is\"")" "a queue that is $state, after $act"
      [ ! -f "$BED/wrong" ] || : > "$all/wrong"
    ) &
    rows=$((rows + 1))
    [ $((rows % 3)) != 0 ] || wait
  done <<'END'
none up engine-room.queue runs, units: engine-room.queue, $whole
none failed nothing runs, units: engine-room.queue, $whole
none off nothing runs, units: , $whole
ours up engine-room.queue runs, units: engine-room.queue, $whole
ours failed engine-room.queue runs, units: engine-room.queue, $whole
ours off nothing runs, units: , $off
ours-stopped up engine-room.queue runs, units: engine-room.queue, $whole
ours-stopped failed nothing runs, units: engine-room.queue, $whole
ours-stopped off nothing runs, units: engine-room.queue, $whole
theirs up engine-room.queue runs, units: engine-room.queue, $whole
theirs failed turns runs, units: turns, $whole
theirs off turns runs, units: turns, $whole
theirs-stopped up engine-room.queue runs, units: engine-room.queue, $whole
theirs-stopped failed nothing runs, units: turns, $whole
theirs-stopped off nothing runs, units: turns, $whole
theirs-beside-ours up engine-room.queue runs, units: engine-room.queue, $whole
theirs-beside-ours failed turns runs, units: engine-room.queue,turns, $whole
theirs-beside-ours off turns runs, units: engine-room.queue,turns, $whole
process up process runs, units: , $whole
process failed process runs, units: , $whole
process off process runs, units: , $whole
END
  wait
}

engine_room_keeps_a_service_that_was_written_anew() { # case
  engine_in_state theirs
  sed 's/Turns/Turns of today/' "$BED/attic/.config/systemd/user/turns.service" > "$BED/attic/.tools/written-anew"
  : > "$BED/attic/.tools/not-ready"
  typed plan Attic
  typed up Attic
  typed plan Attic
  typed up Attic $(signs)
  has "kept the service turns as it was written anew since"
  hasnt "took away the service"
  same "$(cat "$BED/attic/.tools/written-anew")" "$(cat "$BED/attic/.config/systemd/user/turns.service")" "the newer file"
  is "$(engine_queues_that_run)" turns "the queue"
  gone "$room/cache/set-aside"
  grep -rqs 'Description=Turns$' "$BED/attic/.oma/loading-dock/data/engine-room/before" || wrong "the older file is not kept"
  # The same while the installer comes to its end: then both run, and that is said at once.
  rm "$BED/attic/.tools/not-ready"
  typed plan Attic
  typed up Attic $(signs)
  has "On Attic another tool has laid turns again while Engine Room was installed"
  hasnt "took away the service turns"
  hasnt "works    basics, engine-room"
  rm "$BED/attic/.tools/written-anew"
  typed plan Attic
  typed up Attic $(signs)
  is "$(engine_queues_that_run)" engine-room.queue "the queue once the other tool is stopped"
}

engine_room_sees_a_queue_that_a_script_starts() { # case
  engines
  engine_let_in attic Attic
  engine_by_hand attic 0.6.0
  printf '[Service]\nExecStart=%s/turns\n' "$BED/attic" | put "$BED/attic/.config/systemd/user/turns.service"
  : | put "$BED/attic/.tools/running/turns"
  echo "77 $room/program/current/node $room/program/current/src/programs/queue.ts $room/data/queue attic.example.ts.net 4600" > "$BED/processes"
  before=$(engine_as_it_runs attic)
  for card in "" "$shared"; do
    engine_card Attic 0.6.0 "$card"
    typed plan Attic
    is "$(signs)" "" "a sign for a queue of which nobody knows the service"
    typed up Attic
    has "On Attic runs a queue of Engine Room at attic.example.ts.net 4600, and no service that names it runs"
    same "$before" "$(engine_as_it_runs attic)" "a queue that a script starts"
  done
  # Another program that only reads that file is no queue.
  for line in "/usr/bin/vi $room/program/current/src/programs/queue.ts 4600" "$room/program/current/node $room/program/current/src/programs/queue.ts --help"; do
    echo "79 $line" > "$BED/processes"
    typed plan Attic
    hasnt "no service that names it runs"
  done
  # Its own service is known, and then the process is that one's.
  rm "$BED/processes" "$BED/attic/.config/systemd/user/turns.service" "$BED/attic/.tools/running/turns"
  dock up Attic
  there "$BED/attic/.tools/running/engine-room.queue"
  echo "78 $room/program/current/node $room/program/current/src/programs/queue.ts $room/data/queue attic.example.ts.net 4600" > "$BED/processes"
  dock up Attic
  hasnt "no service that names it runs"
}

engine_room_asks_whether_the_queue_of_a_client_moved() { # case
  engine_queue
  client
  engine_let_in booth Booth
  engine_card Booth 0.6.0 '"address": "attic.example.ts.net", "port": "4600"'
  dock up Booth
  file=$BED/booth/.oma/engine-room/config/computer.json
  engine_card Booth 0.6.0 '"address": "garden.example.ts.net", "port": "4600"'
  before=$(cat "$file")
  typed plan Booth
  is "$(signs)" "" "a sign for the other queue"
  typed up Booth
  has "When it is another queue, type on Booth: lease leave. When the same queue has moved, write garden.example.ts.net:4600 as address"
  is "$(cat "$file")" "$before" "the settings while nobody has said it"
  there "$room/config/keys/Booth"
  # It moved.
  swap "$file" attic.example garden.example
  dock up Booth
  hasnt "another queue"
  there "$room/config/keys/Booth"
  # It is another one.
  engine_card Booth 0.6.0 '"address": "attic.example.ts.net", "port": "4600"'
  dock up Booth
  has "When it is another queue"
  HOME=$BED/booth sh "$BED/booth/.oma/engine-room/program/lease" leave > "$BED/left"
  dock up Booth
  hasnt "When it is another queue"
  gone "$room/config/keys/Booth"
  grep -q attic.example "$file" || wrong "it does not ask the other queue"
}

engine_repacked() {
  for one in linux-x64 linux-arm64; do tar -czf "$BED/releases/0.6.0/engine-room-$one.tar.gz" -C "$BED/pack/engine-0.6.0" .; done
  { echo "version 0.6.0"; for one in linux-x64 linux-arm64; do echo "$(sha256sum "$BED/releases/0.6.0/engine-room-$one.tar.gz" | cut -d ' ' -f 1)  engine-room-$one.tar.gz"; done; } > "$BED/releases/0.6.0/release"
  engine_out 0.6.0
  engine_card Attic 0.6.0
}

engine_room_passes_on_no_path_of_an_account() { # case
  engines
  : | put "$BED/attic/.tools/no-git"
  for one in "$BED"/pack/engine-0.6.0/install; do
    sed 's|it needs git, and this computer has none. Nothing changed|$HOME/bin holds no git, nor does $HOME/lib|' "$one" > "$BED/installer" && cp "$BED/installer" "$one"
  done
  engine_repacked
  dock up Attic
  has "~/bin holds no git, nor does ~/lib"
  hasnt "$BED"
  # A home that lies behind a link, whose real name holds the other one.
  mkdir -p "$BED/private$BED"
  mv "$BED/attic" "$BED/private$BED/attic"
  ln -s "$BED/private$BED/attic" "$BED/attic"
  sed 's|\$HOME/lib|$(cd "$HOME" \&\& pwd -P)/lib|' "$BED/installer" > "$BED/pack/engine-0.6.0/install"
  engine_repacked
  dock up Attic
  has "~/bin holds no git, nor does ~/lib"
  hasnt "$BED"
}

engine_room_goes_to_another_queue_only_after_leaving_its_own() { # case
  engine_queue
  dock up Desk
  printf '%s\n' "$said" | sed -n "s/.*The key is not shown: \(ssh KEEPER.*mv key.new key'\).*/\1/p" | head -n 1 | engine_line desk > "$BED/line"
  sh "$BED/line" || wrong "the line"
  : > "$BED/desk/.tools/no-queue"
  engine_card Desk 0.6.0
  dock plan Desk
  has "it leaves the queue at attic.example.ts.net:4600"
  dock up Desk
  has "waits    engine-room: Desk did not leave its queue, so nothing of Engine Room was changed there: The queue does not answer"
  grep -q attic.example.ts.net "$BED/desk/.oma/engine-room/config/computer.json" || wrong "it asks no queue any more"
  rm "$BED/desk/.tools/no-queue"
  dock up Desk
  has "left the queue"
  gone "$room/config/keys/Desk"
  if grep -qs server "$BED/desk/.oma/engine-room/config/computer.json"; then wrong "it still asks a queue"; fi
  # The door of the queue moves without a new key.
  mine=$(cksum < "$room/config/key")
  engine_card Attic 0.6.0 '"queue_on": "Attic", "address": "attic.example.ts.net", "port": "4700", "of_others": "1"'
  dock up Attic
  is "$(tail -n 1 "$BED/attic/.tools/installer")" "install attic.example.ts.net 4700" "the new door"
  is "$(cksum < "$room/config/key")" "$mine" "its key"
  grep -q 4700 "$room/config/computer.json" || wrong "it asks behind the old door"
}

engine_room_says_what_lease_check_finds() { # case
  engine_queue
  finds() { # code, of, what is said
    printf '%s\t%s\n' "$1" "$2" > "$BED/attic/.tools/more-wrong"
    dock check Attic
    has "$3"
  }
  finds settings-wrong cores "broken   engine-room: cores in ~/.oma/engine-room/config/computer.json is wrong"
  finds receiver-other-version "" "still runs another version"
  finds too-far-apart "" "the one that keeps the queue first"
  finds queue-silent "" "the queue on Attic does not answer"
  finds computer-key-unusable Garden "the queue cannot use the key of Garden, in ~/.oma/engine-room/config/keys: not-32-bytes"
  finds something-new Garden "Engine Room says something-new of Garden"
  finds could-not-ask "" "Engine Room says could-not-ask."
  # Just after an installation the receiver is silent for some seconds.
  rm "$BED/attic/.tools/more-wrong"
  echo 7 > "$BED/attic/.tools/silent"
  dock check Attic
  hasnt "does not answer"
  is "$(cat "$BED/attic/.tools/silent")" 0 "the questions until it answered"
  echo 99 > "$BED/attic/.tools/silent"
  dock check Attic
  has "the receiver of Engine Room does not answer"
  is "$(cat "$BED/attic/.tools/silent")" 91 "how often a silent one was asked"
  rm "$BED/attic/.tools/silent"
  : > "$BED/attic/.tools/more-wrong"
  : > "$BED/attic/.tools/cannot-start"
  dock check Attic
  has "lease check ended with 1 and says: this computer has no room left."
  rm "$BED/attic/.tools/cannot-start"
  rm "$BED/attic/.tools/more-wrong" "$BED/attic/.tools/running/engine-room.queue"
  dock check Attic
  has "broken   engine-room: the service engine-room.queue is stopped"
  dock up Attic
  hasnt "is stopped"
  there "$BED/attic/.tools/running/engine-room.queue"
  rm "$room/program/current/src/words"
  dock check Attic
  has "Engine Room does not stand there whole"
  dock up Attic
  has "completed Engine Room 0.6.0 by its own installer"
  there "$room/program/current/src/words"
}

engine_room_on_a_mac() { # case
  system=macos
  engines
  printf '#!/bin/sh\n' > "$BED/tools/xcode-select"
  chmod +x "$BED/tools/xcode-select"
  : | put "$BED/attic/.tools/no-screen"
  engine_card Attic 0.6.0 "$shared"
  dock up Attic
  has "Sign in at the screen of Attic"
  gone "$room/program"
  rm "$BED/attic/.tools/no-screen"
  dock up Attic
  there "$BED/attic/Library/LaunchAgents/engine-room.queue.plist"
  there "$BED/attic/.tools/running/engine-room.queue"
  there "$BED/attic/.tools/running/engine-room.receiver"
  hasnt "broken "
  before=$(cat "$BED/attic/.tools/installer")
  dock up Attic
  is "$(cat "$BED/attic/.tools/installer")" "$before" "the second up"
  engine_card Attic ""
  dock up Attic
  has "the queue went with it"
  gone "$BED/attic/Library/LaunchAgents/engine-room.queue.plist"
  # Another tool writes each word of its command on a line of its own.
  engine_by_hand attic 0.6.0
  {
    echo '<plist version="1.0"><dict><key>Label</key><string>turns</string><key>ProgramArguments</key><array>'
    for word in "$room/program/current/node" "$room/program/current/src/programs/queue.ts" "$room/data/queue" attic.example.ts.net 4600; do echo "  <string>$word</string>"; done
    echo '</array></dict></plist>'
  } | put "$BED/attic/Library/LaunchAgents/turns.plist"
  : | put "$BED/attic/.tools/running/turns"
  engine_card Attic 0.6.0
  typed plan Attic
  has "it keeps the queue, and the card has none here"
  engine_card Attic 0.6.0 "$shared"
  typed plan Attic
  typed up Attic $(signs)
  has "took away the service turns"
  gone "$BED/attic/.tools/running/turns"
  there "$BED/attic/.tools/running/engine-room.queue"
}

# Lets the power go at each moment of an "up" that takes over and renews the one with the queue, and of one that begins it.
engine_before_a_cut() {
  one_agent
  engines
  if [ "$1" = older ]; then
    engine_let_in attic Attic
    engine_by_hand attic 0.6.0 "attic.example.ts.net 4600"
  fi
  engine_out 0.7.0
  engine_card Attic 0.7.0 "$shared"
  typed plan Attic
}

engine_cut() {
  export CUT=$1
  typed up Attic
  unset CUT
  [ $ended != 0 ] || : > "$all/whole-$1"
  dock up Attic
  hasnt "by hand"
  hasnt "broken "
  cmp "$room/config/key" "$room/config/keys/Attic" || wrong "after a cut at $1 the key is on one side only"
  same "$whole" "$(engine_left)" "after a cut at $1 it is not whole"
}

# Each bed makes its own keys and packs its own archives, and how often a service began is not what counts.
engine_left() {
  (cd "$BED/attic" && find . \( -name cache -o -name .git \) -prune -o -print | grep -v '/\.tools' | sort
    find .oma/engine-room/config .oma/engine-room/data .config .local -type f ! -name key ! -path '*/keys/*' -exec grep -H '' {} + | sort
    ls .tools/running
    readlink .oma/engine-room/program/current) | sed "s|$BED|<bed>|g"
}

# Lets the power go at each moment in which the one with the queue goes. Then it is taken off, or its card names it again.
engine_before_it_goes() {
  one_agent
  engines
  engine_card Attic 0.6.0 "$shared"
  dock up Attic
  echo ended | put "$room/data/record/2026-01"
  echo ended | put "$room/data/queue/record/2026-01"
  cksum < "$room/config/keys/Attic" > "$BED/its-key"
  engine_card Attic ""
  typed plan Attic
}

engine_cut_as_it_goes() {
  export CUT=$1
  typed up Attic
  unset CUT
  [ $ended != 0 ] || : > "$all/whole-$1"
  if [ -n "$named_again" ]; then
    engine_card Attic 0.6.0 "$shared"
    dock up Attic
    hasnt "broken "
    cmp -s "$BED/pack/engine-0.6.0/src/lease.sh" "$room/program/current/src/lease.sh" || wrong "after a cut at $1 the program is not whole: $said"
    there "$room/program/current/node"
    there "$BED/attic/.tools/running/engine-room.queue"
  else
    # Before its installer takes anything, a job may begin that only the queue knows of.
    if [ -d "$room/cache/removing" ] && ! grep -qx remove "$BED/attic/.tools/installer"; then
      : > "$all/noted-$1"
      : > "$BED/attic/.tools/far-job"
      dock up Attic
      has "Engine Room on Attic stays as it is: a job runs or waits there"
      there "$room/program/current/node"
      there "$BED/attic/.tools/running/engine-room.queue"
      ! grep -qx remove "$BED/attic/.tools/installer" || wrong "after a cut at $1 the installer was called while a job ran"
      rm "$BED/attic/.tools/far-job"
    fi
    dock up Attic
    hasnt "stays as it is"
    hasnt "broken "
    gone "$room/program"
    gone "$room/cache"
    gone "$BED/attic/.config/systemd/user/engine-room.queue.service"
    [ ! -s "$BED/attic/.tools/claude" ] || wrong "after a cut at $1 the agent plugin is still there"
  fi
  is "$(cat "$room/data/record/2026-01")" ended "the record after a cut at $1"
  is "$(cat "$room/data/queue/record/2026-01")" ended "the record of the queue after a cut at $1"
  gone "$room/data/record-kept"
  is "$(cksum < "$room/config/keys/Attic")" "$(cat "$BED/its-key")" "the key after a cut at $1"
}

a_cut_of_engine_room_that_goes() { # case
  named_again=
  moments engine_before_it_goes engine_cut_as_it_goes 8
  ls "$BED"/noted-* >/dev/null 2>&1 || wrong "no cut came between the note and the installer"
}

engine_before_it_takes_over() {
  one_agent
  engines
  engine_let_in attic Attic
  engine_by_hand attic 0.6.0
  engine_odd_queue turns
  engine_card Attic 0.6.0 "$shared"
  typed plan Attic
  signs > "$BED/signs"
}

engine_queues_that_run() { ls "$BED/attic/.tools/running" | grep -vx engine-room.receiver | paste -s -d , -; }

engine_cut_as_it_takes_over() {
  export CUT=$1
  typed up Attic $(cat "$BED/signs")
  unset CUT
  [ $ended != 0 ] || : > "$all/whole-$1"
  [ "$(engine_queues_that_run)" ] || : > "$all/without-$1"
  # Without a further yes one of the two runs, and never both.
  dock up Attic
  case $(engine_queues_that_run) in turns | engine-room.queue) ;; *) wrong "after a cut at $1 these run: $(engine_queues_that_run)" ;; esac
  typed plan Attic
  typed up Attic $(signs)
  is "$(engine_queues_that_run)" engine-room.queue "the queue after a cut at $1 and a yes"
  gone "$BED/attic/.config/systemd/user/turns.service"
  gone "$room/cache/set-aside"
}

a_cut_of_engine_room_that_takes_over_a_queue() { # case
  moments engine_before_it_takes_over engine_cut_as_it_takes_over 8
  ls "$BED"/without-* >/dev/null 2>&1 || wrong "no cut came while no queue ran"
}

engine_before_a_state_is_cut() { # state, up or off
  engine_in_state $1
  if [ "$2" = off ]; then engine_card Attic ""; else engine_card Attic 0.6.0 "$shared, \"cores\": \"2\""; fi
  typed plan Attic
  signs > "$BED/signs"
  echo "$1 $2" > "$BED/state"
}

engine_state_is_cut() {
  read -r state act < "$BED/state"
  export CUT=$1
  typed up Attic $(cat "$BED/signs")
  unset CUT
  [ $ended != 0 ] || : > "$all/whole-$1"
  dock up Attic
  now=$(engine_state_now)
  case $now in
    turns,* | *,turns\ runs*) wrong "after a cut at $1 of $state, $act: two queues run: $now" ;;
    *"key: there") ;;
    *) wrong "after a cut at $1 of $state, $act: $now" ;;
  esac
  case $now in *"record: ended"*) ;; *) wrong "the record after a cut at $1 of $state, $act: $now" ;; esac
  [ $act = off ] || case $now in *"jobs: job 7"*) ;; *) wrong "the jobs after a cut at $1 of $state: $now" ;; esac
  [ $state != process ] || case $now in *"jobs: job 7"*) ;; *) wrong "the jobs of a process after a cut at $1: $now" ;; esac
  typed plan Attic
  typed up Attic $(signs)
  now=$(engine_state_now)
  case $state.$act in
    process.* | theirs*.off | none.off | ours-stopped.off) ;;
    *.up) case $now in "engine-room.queue runs, units: engine-room.queue, jobs: job 7"*) ;; *) wrong "after a cut at $1 of $state and a further up: $now" ;; esac ;;
    *.off) case $now in "nothing runs, units: , jobs: gone"*) ;; *) wrong "after a cut at $1 of $state and a further off: $now" ;; esac ;;
  esac
  gone "$room/cache/set-aside"
}

a_cut_of_engine_room_that_takes_over_beside_its_own() { # case
  moments engine_before_a_state_is_cut engine_state_is_cut 8 theirs-beside-ours up
}

a_cut_of_engine_room_that_goes_and_is_named_again() { # case
  named_again=yes
  moments engine_before_it_goes engine_cut_as_it_goes 8
}

a_cut_of_engine_room_that_is_renewed() { # case
  whole=$(BED=$BED/cut-0; engine_before_a_cut older; dock up Attic; engine_left)
  moments engine_before_a_cut engine_cut 8 older
}

a_cut_of_engine_room_that_begins() { # case
  whole=$(BED=$BED/cut-0; engine_before_a_cut; dock up Attic; engine_left)
  moments engine_before_a_cut engine_cut 8
}
