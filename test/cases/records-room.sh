# Only the bash of a Mac, 3.2, tells of a child that was killed.
# An invented Records Room stands where the real one is brought from. Its node "runs" the packer, which is a shell script here,
# and its install does what the real one does, in small. ~/.tools/refuses is what the install says before it ends with 1, and
# ~/.tools/records-says what "records check" says, behind its number in the first line. It is as 0.1.0 was: its build names no
# commit, and its install ends with 0 or 1. With the file "new" in the room (newer_room) it is as 0.1.1.
records_maker() { # the further settings of the card, each with a comma before it
  room=$BED/room
  mkdir -p "$room/.claude-plugin" "$room/plugin" "$room/install"
  echo '{ "name": "records-room-marketplace", "plugins": [ { "name": "records-room", "source": "./plugin" } ] }' > "$room/.claude-plugin/marketplace.json"
  echo first | tee "$room/plugin/note.sh" > "$room/version"
  put "$room/install/pack.mjs" <<'END'
mkdir "$1" || exit 1
room=$(cd "$(dirname "$0")/.." && pwd -P)
cp "$room/install/install" "$room/version" "$1/"
number=0.1.0 commit=
if [ -f "$room/new" ]; then
  : > "$1/new"
  number=0.1.1 commit=',"noCommit":"packed from a folder without Git"'
  [ ! -e "$room/.git" ] || [ -n "$(git -C "$room" status --porcelain)" ] || commit=",\"commit\":{\"id\":\"$(git -C "$room" rev-parse HEAD)\",\"time\":1}"
fi
its=$(sed -n 's/.*"version": *"\([^"]*\)".*/\1/p' "$room/package.json" 2>/dev/null)
number=${its:-$number}
[ ! -f "$room/package-lock.json" ] || [ -f "$room/node_modules/pictures/encode.js" ] || { echo "Type npm ci in this folder"; exit 1; }
[ ! -f "$HOME/.tools/no-net" ] || { echo "Nothing was packed"; exit 1; }
sum=$(cat "$1"/* | git hash-object --stdin)
echo "{\"version\":\"$number\",\"sum\":\"$sum\",\"model\":{\"name\":\"m\",\"sum\":\"0\"}$commit}" > "$1/release.json"
END
  put "$room/install/install" <<'END'
here=$(cd "$(dirname "$0")" && pwd -P)
oma=$HOME/.oma/records-room
units=$HOME/.config/systemd/user
agents=$HOME/Library/LaunchAgents
if [ "$1" = --remove ]; then
  systemctl --user disable --now records-room
  systemctl --user disable --now records-room-taker
  launchctl bootout gui/1/records-room-taker
  rm -rf "$oma/program" "$oma/cache" "$HOME/.local/bin/records" "$units"/records-room*.service
  exit 0
fi
echo "install $*" >> "$HOME/.tools/installs"
started=$oma/program/started.json
if [ "$1" = --back ]; then
  before=$(sed -n 's/.*"before":"\([^"]*\)".*/\1/p' "$started")
  [ -n "$before" ] || { echo "Nothing was changed: no release before this one lies here." >&2; exit 1; }
  rm -f "$oma/program/current" && ln -s "$before" "$oma/program/current"
  echo "{\"release\":\"$before\"}" > "$started"
  exit 0
fi
cat "$HOME/.tools/install-says" 2>/dev/null
if [ -f "$HOME/.tools/refuses" ]; then cat "$HOME/.tools/refuses" >&2; exit 1; fi
[ ! -d "$HOME/.local/share/records-room" ] || [ -e "$oma/data" ] || { mkdir -p "$oma"; mv "$HOME/.local/share/records-room" "$oma/data"; }
sum=$(sed 's/.*"sum":"\([0-9a-f]\{12\}\).*"model".*/\1/' "$here/release.json")
name=$(sed 's/.*"version":"\([^"]*\)".*/\1/' "$here/release.json")-$sum
before=$(sed -n 's/.*"release":"\([^"]*\)".*/\1/p' "$started" 2>/dev/null)
mkdir -p "$oma/program" "$oma/data" "$oma/config" "$HOME/.local/bin" "$units" "$agents"
[ -d "$oma/program/$name" ] || cp -R "$here" "$oma/program/$name"
rm -f "$oma/program/current" && ln -s "$name" "$oma/program/current"
[ -f "$oma/data/key.pem" ] || echo "key $$" > "$oma/data/key.pem"
if [ -f "$HOME/.tools/dead" ]; then
  printf '%s\n' "Records Room 0.1.1 did not start on velvet. What it said: velvet" "records check says:" "Broken. Records Room on velvet does not answer." >&2
  exit 3
fi
[ ! -f "$HOME/.tools/halts" ] || { echo "This did not work: systemctl" >&2; exit 1; }
if [ "$1" = --store ]; then mkdir -p "$oma/data/archive"; : > "$units/records-room.service"; shift; fi
[ "$1" != --address ] || echo "$2" > "$oma/config/address.txt"
[ ! -f "$units/records-room.service" ] || systemctl --user restart records-room
: > "$units/records-room-taker.service"
: > "$agents/records-room-taker.plist"
if [ -f "$HOME/.mac" ]; then launchctl bootstrap gui/1 "$agents/records-room-taker.plist"; else systemctl --user restart records-room-taker; fi
echo "{\"release\":\"$name\",\"before\":\"$before\"}" > "$started"
foreign=0
[ ! -f "$here/new" ] || foreign=3
[ -f "$HOME/.local/bin/records" ] && ! grep -q 'The command of Records Room' "$HOME/.local/bin/records" && exit $foreign
cat > "$HOME/.local/bin/records" <<'RECORDS'
#!/bin/sh
# The command of Records Room, written by its installer.
echo "$*" >> "$HOME/.tools/asked"
[ -f "$HOME/.tools/records-says" ] || { echo "Works."; exit 0; }
says=$HOME/.tools/records-says
[ ! -f "$says.once" ] || { says=$HOME/.tools/records-now; mv "$HOME/.tools/records-says.once" "$says"; }
sed 1d "$says"
exit "$(sed -n 1p "$says")"
RECORDS
chmod +x "$HOME/.local/bin/records"
[ -f "$here/new" ] || exit 0
said=$("$HOME/.local/bin/records" check) && exit 0
ended=$?
printf '%s\n' "Records Room runs on velvet." "records check says:" "$said"
case $ended in 4 | 5) exit 4 ;; *) exit 3 ;; esac
END
  git -C "$room" init -q
  later_room first > /dev/null
  export GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0="url.$room.insteadOf" GIT_CONFIG_VALUE_0=https://github.com/krzysztofdudek/RecordsRoom
  put "$BED/tools/node" <<'END'
#!/bin/sh
case $1 in -p) echo "$0" ;; */pack.mjs | */npm-cli.js) exec sh "$@" ;; *) echo v24.0.0 ;; esac
END
  chmod +x "$BED/tools/node"
  mkdir -p "$BED/desk/.tools"
  records_card "$@"
}

later_room() { # what is in it now. Prints its commit
  echo "$1" > "$BED/room/version"
  git -C "$BED/room" add -A
  git -C "$BED/room" -c user.name=Maker -c user.email=maker@example.org commit -q --allow-empty -m "$1"
  git -C "$BED/room" rev-parse HEAD
}

newer_room() { : > "$BED/room/new"; later_room "$1"; }

records_card() { # the further settings, the commit
  put "$BED/desk/fleet/Sets/Everyday.json" <<END
{ "plugins": { "basics": {}, "node": {}, "records-room": { "version": "${2:-$(git -C "$BED/room" rev-parse HEAD)}"${1:-} } } }
END
}

# From 0.3.0 on its packer wants a package that npm brings. The invented npm lies beside the invented node, as the real one does, and
# keeps what it brought in the home, unless it is told another place.
room_with_a_package() { # what is in it now. Prints its commit
  echo node_modules/ > "$BED/room/.gitignore"
  echo '{ "name": "records-room", "dependencies": { "pictures": "1.0.0" } }' > "$BED/room/package.json"
  echo '{ "lockfileVersion": 3 }' > "$BED/room/package-lock.json"
  put "$BED/lib/node_modules/npm/bin/npm-cli.js" <<'END'
echo "$*" >> "$HOME/.tools/npm"
keeps=$HOME/.npm logs=$HOME/.npm/_logs
for one in "$@"; do case $one in --cache=*) keeps=${one#*=} ;; --logs-dir=*) logs=${one#*=} ;; esac; done
mkdir -p "$keeps" "$logs" && : > "$keeps/kept" && : > "$logs/log"
[ ! -f "$HOME/.tools/no-npm" ] || { echo "npm error ENOTFOUND registry.example.com, key velvet" >&2; exit 1; }
[ "$1" = ci ] && [ -f package-lock.json ] || exit 1
mkdir -p node_modules/pictures && : > node_modules/pictures/encode.js
END
  newer_room "$1"
}

installs_of_records() { cat "$BED/desk/.tools/installs" 2>/dev/null | wc -l | tr -d ' '; }

# Somebody installed it by hand, out of the commit that the repository has now.
records_by_hand() { # the words for its install
  (cd "$BED" && export HOME=$BED/desk && sh "$BED/room/install/pack.mjs" "$BED/by-hand" && sh "$BED/by-hand/install" "$@")
  rm -f "$BED/desk/.tools/installs"
}

records_room_brings_and_asks_and_off_keeps_what_it_knows() { # case
  fleet
  records_maker
  dock up Desk
  has "works    basics, node, records-room"
  hasnt "12 minutes"
  oma=$BED/desk/.oma/records-room
  is "$(cat "$BED/desk/.tools/installs")" "install " "how it was installed"
  is "$(cat "$oma/builds.txt")" "$(readlink "$oma/program/current") $(git -C "$BED/room" rev-parse HEAD)" "the commit that was written down"
  gone "$oma/cache/release"
  there "$BED/desk/.oma/bin/records"
  for one in claude codex copilot; do is "$(cat "$BED/desk/.tools/$one")" "records-room@records-room-marketplace" "the agent plugin in $one"; done
  before=$(all_of desk | grep -v tools/asked)
  dock up Desk
  same "$before" "$(all_of desk | grep -v tools/asked)" "the second up changed something"
  is "$(installs_of_records)" 1 "how often it was installed"
  rm "$BED/desk/.tools/running/records-room-taker"
  dock up Desk
  is "$(installs_of_records)" 2 "installs after its service stopped"
  key=$(cat "$oma/data/key.pem")
  echo 45 > "$oma/config/older-floor.txt"
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Desk
  has "records-room: gone. Its data stays"
  has "Settings, keys, what was not brought yet and an archive stay"
  gone "$oma/program"
  gone "$oma/cache"
  gone "$BED/desk/.oma/bin/records"
  gone "$BED/desk/.tools/running/records-room-taker"
  is "$(cat "$oma/config/older-floor.txt") $(cat "$oma/data/key.pem")" "45 $key" "settings and key after off"
  is "$(cat "$BED/desk/.tools/claude")" "" "the agent plugin after off"
  records_card
  dock up Desk
  has "works    basics, node, records-room"
  is "$(cat "$oma/data/key.pem")" "$key" "the key after it came back"
}

the_archive_of_records_room_opens_only_as_the_card_says() { # case
  fleet
  records_maker ', "store": "true"'
  typed plan Desk
  has "* means    records-room: this computer keeps the archive"
  has "Records Room and its services, by its own install, command ~/.oma/bin/records, agent plugin records-room@records-room-marketplace in claude"
  hasnt unknown
  dock up Desk
  has "may take over 12 minutes"
  has "works    basics, node, records-room"
  is "$(cat "$BED/desk/.tools/installs")" "install --store" "how it was installed"
  records_card ', "store": "true", "address": "192.0.2.7"'
  typed up Desk
  has "* opens    records-room: address: before nothing, after \"192.0.2.7\""
  dock up Desk
  is "$(tail -n 1 "$BED/desk/.tools/installs")" "install --store --address 192.0.2.7" "how the address was given"
  dock up Desk
  is "$(installs_of_records)" 2 "installs with the same address"
  records_card ', "store": "true"'
  dock up Desk
  has "broken   records-room: the archive on Desk still answers other computers"
  there "$BED/desk/.oma/records-room/config/address.txt"
  rm "$BED/desk/.oma/records-room/config/address.txt"
  dock up Desk
  has "works    basics, node, records-room"
  # The archive does not go because a word is missing on the card.
  records_card
  dock up Desk
  has 'waits    records-room: Desk keeps an archive of Records Room'
  there "$BED/desk/.tools/running/records-room"
  is "$(installs_of_records)" 2 "installs after the card forgot the archive"
}

records_room_changes_its_role_only_after_a_decision() { # case
  fleet
  records_maker
  dock up Desk
  records_card ', "store": "true"'
  dock up Desk
  has "has to be decided"
  gone "$BED/desk/.oma/records-room/data/archive"
  is "$(installs_of_records)" 1 "installs without a decision"
  printf 'attic.example.net 7373\n-----BEGIN CERTIFICATE-----\n' > "$BED/desk/.oma/records-room/data/store.pem"
  dock up Desk
  has "brings to the archive of another computer"
  hasnt attic.example.net
  is "$(installs_of_records)" 1 "installs on a computer that belongs to another"
  records_card
  dock up Desk
  has "works    basics, node, records-room"
  records_card ', "address": "192.0.2.7"'
  dock up Desk
  has "Only the computer that keeps the archive has an address"
  records_card ', "store": "true", "address": "desk.example.net"'
  dock up Desk
  has "an address in numbers, never a name"
}

a_records_room_of_an_unknown_build_waits_until_somebody_names_its_commit() { # case
  fleet
  records_maker
  records_by_hand
  build=$(readlink "$BED/desk/.oma/records-room/program/current")
  key=$(cat "$BED/desk/.oma/records-room/data/key.pem")
  stood=$(git -C "$BED/room" rev-parse HEAD)
  later_room second > /dev/null
  records_card
  before=$(like desk | grep -e '/records-room' -e '/\.local')
  dock up Desk
  has "waits    records-room: On Desk Records Room stands already as the build $build"
  has "\"stood\": \"$build=<commit>\""
  same "$before" "$(like desk | grep -v loading-dock | grep -e '/records-room' -e '/\.local')" "it was not left as it was"
  dock check Desk
  has "nobody has written down its commit"
  # A word for another build says nothing of this one.
  records_card ", \"stood\": \"0.1.0-000000000000=$stood\""
  dock up Desk
  has "nobody has written down its commit"
  records_card ", \"stood\": \"$build=$stood\""
  dock up Desk
  has "works    basics, node, records-room"
  is "$(cat "$BED/desk/.oma/records-room/program/current/version")" second "what runs now"
  is "$(cat "$BED/desk/.oma/records-room/data/key.pem")" "$key" "its key"
  is "$(installs_of_records)" 1 "installs"
}

a_records_room_of_the_same_commit_is_taken_over_as_it_runs() { # case
  fleet
  records_maker
  records_by_hand --store
  build=$(readlink "$BED/desk/.oma/records-room/program/current")
  records_card ", \"store\": \"true\", \"stood\": \"$build=$(git -C "$BED/room" rev-parse HEAD)\""
  typed takes Desk
  has "will	file	~/.oma/records-room/program	records-room"
  has "will	service	records-room-taker	records-room"
  dock up Desk
  has "works    basics, node, records-room"
  is "$(installs_of_records)" 0 "installs of what is the same"
  # Once taken over, its commit is written down, and the card needs the word no more.
  records_card ', "store": "true"'
  dock up Desk
  has "works    basics, node, records-room"
  is "$(installs_of_records)" 0 "installs without the word"
}

a_records_room_of_before_moves_with_its_data() { # case
  fleet
  records_maker
  old=$BED/desk/.local
  mkdir -p "$old/share/records-room" "$old/lib/records-room/0.0.9"
  ln -s 0.0.9 "$old/lib/records-room/current"
  echo old-key > "$old/share/records-room/key.pem"
  dock up Desk
  has "stands already as the build 0.0.9"
  gone "$BED/desk/.oma/records-room/data"
  first=$(git -C "$BED/room" rev-parse HEAD)
  later_room second > /dev/null
  records_card ", \"stood\": \"0.0.9=$first\""
  dock up Desk
  has "works    basics, node, records-room"
  is "$(cat "$BED/desk/.oma/records-room/data/key.pem")" old-key "the key of before"
}

an_older_records_room_never_comes_over_a_newer_one() { # case
  fleet
  records_maker
  first=$(git -C "$BED/room" rev-parse HEAD)
  second=$(later_room second)
  records_card
  dock up Desk
  records_card "" "$first"
  dock up Desk
  has "waits    records-room: On Desk stands Records Room of the commit $second"
  is "$(cat "$BED/desk/.oma/records-room/program/current/version")" second "what stands there"
  # Nor over the data that a newer one has left.
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Desk
  records_card "" "$first"
  dock up Desk
  has "stands Records Room of the commit $second"
  gone "$BED/desk/.oma/records-room/program"
  third=$(later_room third)
  records_card
  dock up Desk
  has "works    basics, node, records-room"
  is "$(tail -n 1 "$BED/desk/.oma/records-room/builds.txt" | cut -d ' ' -f 2)" "$third" "the commit that was written down last"
}

records_room_that_waits_for_the_person_is_installed() { # case
  fleet
  records_maker
  dock up Desk
  oma=$BED/desk/.oma/records-room
  # The one of before runs, and the newer one comes over it.
  second=$(newer_room second)
  records_card
  for one in "4 Waits for a person. Nobody has chosen a passphrase for this archive yet. velvet" "5 Not joined yet. velvet"; do
    printf '%s\n' "${one%% *}" "${one#* }" "Records Room 0.1.1, build 0.1.1-0, commit 0000000, on velvet." > "$BED/desk/.tools/records-says"
    dock up Desk
    hasnt broken
    hasnt velvet
    there "$BED/desk/.oma/bin/records"
    gone "$oma/cache/release"
    is "$(installs_of_records)" 2 "installs of what waits"
  done
  has "waits    records-room: Desk belongs to no archive yet"
  is "$(cat "$oma/program/current/version")" second "what runs now"
  case $(cat "$oma/program/current/release.json") in *"\"commit\":{\"id\":\"$second\""*) ;; *) wrong "the build does not name its commit" ;; esac
  rm "$BED/desk/.tools/records-says"
  dock up Desk
  has "works    basics, node, records-room"
  is "$(installs_of_records)" 2 "installs of what works"
}

a_records_room_in_place_that_does_not_work_is_not_installed_again() { # case
  fleet
  records_maker
  newer_room second > /dev/null
  records_card
  oma=$BED/desk/.oma/records-room
  printf '1\n%s\n' "Broken. velvet is full." > "$BED/desk/.tools/records-says"
  dock up Desk
  has "records-room: Records Room is in place on Desk and does not work yet"
  has "broken   records-room: Records Room says that something is broken. To mend it: records check on Desk says more"
  hasnt velvet
  there "$BED/desk/.oma/bin/records"
  is "$(cat "$BED/desk/.tools/claude")" "records-room@records-room-marketplace" "the agent plugin"
  dock up Desk
  is "$(installs_of_records)" 1 "installs of what is in place"
  rm "$BED/desk/.tools/records-says"
  dock check Desk
  has "works    basics, node, records-room"
  # One whose service does not start is in place too, and starts from there.
  newer_room third > /dev/null
  records_card
  : > "$BED/desk/.tools/dead"
  dock up Desk
  has "broken   records-room: Records Room is in place on Desk and does not start"
  hasnt velvet
  is "$(installs_of_records)" 2 "installs of what does not start"
  is "$(cat "$oma/program/current/version")" third "what is in place"
  gone "$oma/cache/release"
  rm "$BED/desk/.tools/dead"
  dock up Desk
  has "started Records Room by its own install"
  has "works    basics, node, records-room"
  is "$(installs_of_records)" 3 "installs until it works"
}

a_build_that_names_its_commit_needs_no_word_for_it() { # case
  fleet
  records_maker
  first=$(git -C "$BED/room" rev-parse HEAD)
  second=$(newer_room second)
  records_by_hand
  oma=$BED/desk/.oma/records-room
  build=$(readlink "$oma/program/current")
  third=$(newer_room third)
  # What the build says counts, and not what somebody wrote of it.
  mkdir -p "$oma"
  echo "$build $third" > "$oma/builds.txt"
  records_card ", \"stood\": \"$build=$third\"" "$first"
  dock up Desk
  has "waits    records-room: On Desk stands Records Room of the commit $second"
  is "$(installs_of_records)" 0 "installs of an older one"
  records_card
  dock up Desk
  has "works    basics, node, records-room"
  is "$(cat "$oma/program/current/version")" third "what runs now"
}

a_newer_records_room_that_refuses_is_said_in_plain_words() { # case
  fleet
  records_maker
  dock up Desk
  newer_room second > /dev/null
  records_card
  printf '%s\n' "Nothing was changed: the release here, 0.1.2 of commit 0000000, is newer than this one, 0.1.1 of commit 1111111." "velvet cannot read it" "To put this one in all the same, type it once more with --older." > "$BED/desk/.tools/refuses"
  dock up Desk
  has "waits    records-room: The Records Room on Desk is newer than the one that the card names, so the installer changed nothing"
  has "Going back to an older one is for the person to decide"
  hasnt velvet
  hasnt --older
  is "$(cat "$BED/desk/.oma/records-room/program/current/version")" first "what stands there"
  is "$(sort -u "$BED/desk/.tools/installs")" "install " "what was typed"
}

a_records_room_that_somebody_took_back_is_renewed_only_after_a_plan() { # case
  fleet
  records_maker
  first=$(git -C "$BED/room" rev-parse HEAD)
  dock up Desk
  second=$(newer_room second)
  records_card
  dock up Desk
  has "works    basics, node, records-room"
  current=$BED/desk/.oma/records-room/program/current
  back() { HOME=$BED/desk sh "$current/install" --back; is "$(cat "$current/version")" first "what runs after the way back"; rm "$BED/desk/.tools/installs"; }
  back
  # The card still names the newer one. No plan has looked behind it, so it stays.
  dock up Desk
  has "waits    records-room: No plan has shown that this puts Records Room at $(printf %.7s "$second") in place again"
  has "write \"version\": \"$first\" for records-room"
  is "$(installs_of_records)" 0 "installs that no plan has shown"
  typed plan Desk
  has "* means    records-room: puts Records Room at $(printf %.7s "$second") in place again"
  typed up Desk
  has "works    basics, node, records-room"
  is "$(cat "$current/version")" second "what the plan showed"
  # With the version of the earlier one on the card that one stays.
  back
  records_card "" "$first"
  for time in first second; do
    dock up Desk
    has "works    basics, node, records-room"
    hasnt "in place again"
  done
  is "$(installs_of_records)" 0 "installs of what was taken back"
  # Its data ask for no later one after it was taken off.
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Desk
  is "$(tail -n 1 "$BED/desk/.oma/records-room/builds.txt" | cut -d ' ' -f 2)" "$first" "the commit that was written down last"
  records_card
  dock up Desk
  has "works    basics, node, records-room"
  hasnt "in place again"
}

records_room_says_what_waits_and_nothing_that_is_private() { # case
  fleet
  records_maker
  dock up Desk
  says() { printf '%s\n' "$@" > "$BED/desk/.tools/records-says"; : > "$BED/desk/.tools/asked"; dock check Desk; hasnt velvet; }
  asked() { is "$(wc -l < "$BED/desk/.tools/asked" | tr -d ' ')" "$1" "how often it was asked"; }
  says 0 "Works. velvet has not answered since noon."
  has "works    basics, node, records-room"
  says 4 "Waits for a person. Nobody has chosen a passphrase for this archive yet. velvet"
  has "waits    records-room: On Desk, in a terminal of your own, type: records open. There you choose the passphrase"
  says 4 "Waits for a person. They see it with: records open state"
  has "type: records open state."
  says 4 "Waits for a person. velvet"
  has "type: records check."
  asked 1
  says 4 "Waits for a person. Nothing comes in from the older archive, because what has to stay free for it is no number."
  has "~/.oma/records-room/config/older-floor.txt holds no number"
  # Of several findings the first one names the fault.
  says 1 "Broken. T3 on velvet is set to delete old commands." "Waits for a person. They see it with: records open state"
  has "broken   records-room: Records Room says that something is broken"
  says 1 "Broken. The clocks are apart." "Records Room has just started here."
  asked 1
  says 1 "Broken. The archive stands still, because a file of its own cannot be read. Tell the person: records open."
  has "a file of its own cannot be read"
  says 5 "Not joined yet. On the computer that keeps the archive type: records computers add Desk velvet"
  has "waits    records-room: Desk belongs to no archive yet"
  says 1 "Broken. Records Room on velvet does not answer."
  has "broken   records-room: Records Room on Desk does not answer"
  asked 2
  says 1 "Broken. velvet is full."
  has "broken   records-room: Records Room says that something is broken"
  asked 1
  says 1 "Records Room has just started here. Ask the same again in a minute."
  has "broken   records-room: Records Room has been starting for two minutes"
  asked 13
  says 7 "velvet"
  has "broken   records-room: records check ended with 7"
  # One that has only just started, or is silent for a moment, works in the end.
  for one in "Records Room has just started here." "Broken. Records Room does not answer."; do
    printf '1\n%s\n' "$one" > "$BED/desk/.tools/records-says.once"
    says 0 Works.
    has "works    basics, node, records-room"
    asked 2
  done
}

a_records_room_that_is_not_packed_or_not_installed_leaves_nothing_half() { # case
  fleet
  records_maker
  : > "$BED/desk/.tools/no-net"
  dock up Desk
  has "broken   records-room: Records Room could not be packed"
  gone "$BED/desk/.oma/records-room/cache/release"
  is "$(installs_of_records)" 0 "installs of what was not packed"
  rm "$BED/desk/.tools/no-net"
  # What somebody has changed or added in the copy is not packed.
  echo velvet > "$BED/desk/.oma/records-room/cache/source/version"
  echo "Nothing was changed: this computer has two names, velvet" > "$BED/desk/.tools/refuses"
  dock up Desk
  has "waits    records-room: Desk has two names"
  hasnt velvet
  echo "0.1.0 did not start. Desk goes on with the one before. velvet" > "$BED/desk/.tools/refuses"
  dock up Desk
  has "broken   records-room: the new Records Room did not start"
  has "write as version for records-room on the card of Desk the commit that runs now, then loading-dock up Desk"
  hasnt velvet
  echo "Records Room 0.1.0 lies in velvet. Nothing was started, because systemd does not answer" > "$BED/desk/.tools/refuses"
  dock up Desk
  has "waits    records-room: On Desk no service can start while nobody is signed in there"
  hasnt velvet
  rm "$BED/desk/.tools/refuses"
  dock up Desk
  has "works    basics, node, records-room"
  is "$(cat "$BED/desk/.oma/records-room/program/current/version")" first "what was packed"
  gone "$BED/desk/.oma/records-room/cache/release"
  first=$(git -C "$BED/room" rev-parse HEAD)
  newer_room second > /dev/null
  records_card
  echo "0.1.1 did not start. Desk goes on with the one before. velvet" > "$BED/desk/.tools/refuses"
  dock up Desk
  has "on the card of Desk $first, the commit that runs now, then loading-dock up Desk"
  # One that ends otherwise with the new build in place already: what was packed goes, so it is named where it lies.
  rm "$BED/desk/.tools/refuses"
  : > "$BED/desk/.tools/halts"
  dock up Desk
  has "broken   records-room: the install of Records Room ended with 1. To mend it: type on Desk: sh ~/.oma/records-room/program/current/install, which says why"
  gone "$BED/desk/.oma/records-room/cache/release"
  there "$BED/desk/.oma/records-room/program/current/install"
}

a_records_room_with_a_package_is_packed_with_the_npm_of_its_node() { # case
  fleet
  records_maker
  oma=$BED/desk/.oma/records-room
  # One that needs no package asks no npm.
  echo '{ "name": "records-room", "dependencies": {} }' > "$BED/room/package.json"
  echo '{ "lockfileVersion": 3 }' > "$BED/room/package-lock.json"
  sed '/package-lock.json/d' "$BED/room/install/pack.mjs" > "$BED/pack" && cp "$BED/room/install/pack.mjs" "$BED/pack.later" && cp "$BED/pack" "$BED/room/install/pack.mjs"
  later_room first > /dev/null
  records_card
  dock up Desk
  has "works    basics, node, records-room"
  cp "$BED/pack.later" "$BED/room/install/pack.mjs"
  second=$(room_with_a_package second)
  gone "$BED/desk/.tools/npm"
  echo no > "$oma/config/pictures.txt"
  records_card
  dock up Desk
  has "works    basics, node, records-room"
  case $(cat "$BED/desk/.tools/npm") in "ci --omit=dev --ignore-scripts --dry-run=false --global=false "*) ;; *) wrong "npm was asked otherwise: $(cat "$BED/desk/.tools/npm")" ;; esac
  case $(cat "$oma/program/current/release.json") in *"\"commit\":{\"id\":\"$second\""*) ;; *) wrong "the build does not name its commit" ;; esac
  gone "$BED/desk/.npm"
  gone "$oma/cache/packing.txt"
  # Only the person writes the yes to smaller pictures, and nothing here touches it.
  is "$(cat "$oma/config/pictures.txt")" no "the word about pictures after up"
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Desk
  has "records-room: gone. Its data stays"
  is "$(cat "$oma/config/pictures.txt")" no "the word about pictures after off"
}

a_new_archive_tells_before_that_it_makes_pictures_smaller() { # case
  fleet
  records_maker ', "store": "true"'
  oma=$BED/desk/.oma/records-room
  smaller="makes pictures smaller that your agents looked at, and deletes their originals for good, because the archive is new"
  echo '{ "version": "0.3.0" }' > "$BED/room/package.json"
  later_room first > /dev/null
  records_card ', "store": "true"'
  typed plan Desk
  has "* means    records-room: this computer keeps the archive"
  has "* means    records-room: $smaller"
  # The person wants them whole, and says so before the archive is there.
  mkdir -p "$oma/config"
  echo whole > "$oma/config/pictures.txt"
  typed plan Desk
  hasnt "$smaller"
  dock up Desk
  has "works    basics, node, records-room"
  is "$(cat "$oma/config/pictures.txt")" whole "the word about pictures after the first up"
  is "$(tail -n 1 "$BED/desk/.tools/installs")" "install --store" "how it was installed"
}

a_new_archive_that_waits_for_its_passphrase_says_how_to_keep_pictures() { # case
  fleet
  records_maker ', "store": "true"'
  echo '{ "version": "0.2.1" }' > "$BED/room/package.json"
  newer_room first > /dev/null
  records_card ', "store": "true"'
  waiting="There you choose the passphrase of the archive, which no agent may do or see. Until then the archive takes nothing in"
  smaller=". A new archive makes pictures smaller that your agents looked at, and deletes their originals for good. To keep them, write \`whole\` into ~/.oma/records-room/config/pictures.txt there before you choose the passphrase"
  printf '%s\n' 4 "Waits for a person. Nobody has chosen a passphrase for this archive yet. velvet" > "$BED/desk/.tools/records-says"
  dock up Desk
  has "$waiting"
  hasnt "makes pictures smaller"
  echo '{ "version": "0.3.0" }' > "$BED/room/package.json"
  later_room second > /dev/null
  records_card ', "store": "true"'
  dock up Desk
  has "$waiting$smaller"
  dock check Desk
  has "$waiting$smaller"
  echo whole > "$BED/desk/.oma/records-room/config/pictures.txt"
  dock check Desk
  has "$waiting"
  hasnt "makes pictures smaller"
}

an_empty_archive_in_a_folder_of_its_own_is_new_too() { # case
  fleet
  records_maker ', "store": "true"'
  echo '{ "version": "0.2.1" }' > "$BED/room/package.json"
  newer_room first > /dev/null
  records_card ', "store": "true"'
  printf '%s\n' 4 "Waits for a person. Nobody has chosen a passphrase for this archive yet. velvet" > "$BED/desk/.tools/records-says"
  dock up Desk
  hasnt "makes pictures smaller"
  oma=$BED/desk/.oma/records-room
  mv "$oma/data/archive" "$BED/desk/big disk"
  echo key > "$BED/desk/big disk/key.pem"
  echo "$BED/desk/big disk" > "$oma/config/archive.txt"
  echo '{ "version": "0.3.0" }' > "$BED/room/package.json"
  later_room second > /dev/null
  records_card ', "store": "true"'
  typed up Desk
  has "* means    records-room: makes pictures smaller"
  has "no plan has shown what stands above with *"
  is "$(installs_of_records)" 1 "installs that no plan has shown"
  # With its disk away nobody can tell whether it holds something.
  mv "$BED/desk/big disk" "$BED/away"
  typed plan Desk
  hasnt "makes pictures smaller"
  mv "$BED/away" "$BED/desk/big disk"
  dock up Desk
  is "$(installs_of_records)" 2 "installs after the plan"
  dock check Desk
  has "A new archive makes pictures smaller"
  mkdir -p "$BED/desk/big disk/areas/one"
  dock check Desk
  hasnt "makes pictures smaller"
}

an_archive_that_stands_needs_no_new_yes_for_its_pictures() { # case
  fleet
  records_maker ', "store": "true"'
  echo '{ "version": "0.2.1" }' > "$BED/room/package.json"
  later_room first > /dev/null
  records_card ', "store": "true"'
  typed plan Desk
  hasnt "makes pictures smaller"
  typed up Desk
  has "works    basics, node, records-room"
  echo '{ "version": "0.3.0" }' > "$BED/room/package.json"
  later_room second > /dev/null
  records_card ', "store": "true"'
  # Nothing came in yet, so to Records Room this archive is still new.
  typed plan Desk
  has "makes pictures smaller"
  mkdir -p "$BED/desk/.oma/records-room/data/archive/areas/one"
  typed plan Desk
  has "in place of the one at"
  hasnt "* means"
  typed up Desk
  has "works    basics, node, records-room"
  gone "$BED/desk/.oma/records-room/config/pictures.txt"
}

a_records_room_whose_package_does_not_come_says_where_to_read_why() { # case
  fleet
  records_maker
  commit=$(room_with_a_package first)
  records_card
  oma=$BED/desk/.oma/records-room
  : > "$BED/desk/.tools/no-npm"
  dock up Desk
  has "broken   records-room: Records Room could not be packed, because npm did not bring the package that it takes along. To mend it: see that Desk reaches the registry of npm, or the one that the person's own ~/.npmrc names"
  has "What was said lies on Desk in ~/.oma/records-room/cache/packing.txt"
  hasnt velvet
  case $(cat "$oma/cache/packing.txt") in *"ENOTFOUND registry.example.com"*) ;; *) wrong "the file does not say what npm said" ;; esac
  gone "$oma/cache/release"
  gone "$BED/desk/.npm"
  is "$(installs_of_records)" 0 "installs of what was not packed"
  # What was packed by hand into the cache needs no npm.
  rm "$BED/desk/.tools/no-npm" "$BED/desk/.tools/npm"
  (cd "$BED/room" && HOME=$BED/desk sh "$BED/lib/node_modules/npm/bin/npm-cli.js" ci --cache="$BED/kept" --logs-dir="$BED/kept") &&
    HOME=$BED/desk sh "$BED/room/install/pack.mjs" "$oma/cache/release" && echo "$commit" > "$oma/cache/release.commit"
  rm "$BED/desk/.tools/npm"
  there "$oma/cache/packing.txt"
  dock up Desk
  has "works    basics, node, records-room"
  gone "$BED/desk/.tools/npm"
  gone "$oma/cache/packing.txt"
}

what_was_packed_never_counts_as_whole_while_it_goes() { # case
  fleet
  records_maker
  # A cut in the middle of taking the folder away leaves half of it, and then no commit may stand beside it.
  put "$BED/tools/rm" <<'END'
#!/bin/sh
case "$*" in *cache/release | *cache/release\ *) [ ! -f "$HOME/.oma/records-room/cache/release.commit" ] || : > "$HOME/.tools/half" ;; esac
exec /bin/rm "$@"
END
  chmod +x "$BED/tools/rm"
  # One that an earlier "up" has packed and not installed goes first.
  mkdir -p "$BED/desk/.oma/records-room/cache/release"
  echo 1234567890123456789012345678901234567890 > "$BED/desk/.oma/records-room/cache/release.commit"
  dock up Desk
  has "works    basics, node, records-room"
  gone "$BED/desk/.tools/half"
  newer_room second > /dev/null
  records_card
  : > "$BED/desk/.tools/halts"
  dock up Desk
  has "ended with 1"
  gone "$BED/desk/.tools/half"
}

why_it_was_not_packed_goes_with_the_version_of_before() { # case
  fleet
  records_maker
  first=$(git -C "$BED/room" rev-parse HEAD)
  dock up Desk
  newer_room second > /dev/null
  records_card
  : > "$BED/desk/.tools/no-net"
  dock up Desk
  has "its own packer stopped"
  there "$BED/desk/.oma/records-room/cache/packing.txt"
  records_card "" "$first"
  typed plan Desk
  there "$BED/desk/.oma/records-room/cache/packing.txt"
  typed up Desk
  has "works    basics, node, records-room"
  gone "$BED/desk/.oma/records-room/cache/packing.txt"
}

a_node_without_npm_packs_with_another_one_or_says_so() { # case
  fleet
  records_maker
  room_with_a_package first > /dev/null
  records_card
  mv "$BED/lib" "$BED/elsewhere"
  dock up Desk
  has "waits    records-room: Records Room is packed with npm, and the Node on Desk has none"
  is "$(installs_of_records)" 0 "installs without npm"
  gone "$BED/desk/.oma/records-room/cache/packing.txt"
  printf '#!/bin/sh\nexec sh "%s" "$@"\n' "$BED/elsewhere/node_modules/npm/bin/npm-cli.js" > "$BED/tools/npm"
  chmod +x "$BED/tools/npm"
  dock up Desk
  has "works    basics, node, records-room"
}

a_records_room_that_was_never_taken_over_does_not_go() { # case
  fleet
  records_maker
  records_by_hand --store
  records_card ', "store": "true"' 1234567890123456789012345678901234567890
  # Git brings nothing, so nobody has compared anything yet.
  dock up Desk
  hasnt "works    basics, node, records-room"
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Desk
  has "Records Room was installed by hand on Desk. Take it off with its own install first"
  there "$BED/desk/.tools/running/records-room"
  there "$BED/desk/.oma/records-room/program/current/install"
  there "$BED/desk/.local/bin/records"
}

the_data_of_a_newer_records_room_by_hand_ask_for_its_commit() { # case
  fleet
  records_maker
  first=$(git -C "$BED/room" rev-parse HEAD)
  dock up Desk
  second=$(later_room second)
  third=$(later_room third)
  records_by_hand
  build=$(readlink "$BED/desk/.oma/records-room/program/current")
  records_card "" "$first"
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Desk
  has "records-room: gone"
  records_card "" "$second"
  dock up Desk
  has "has left its data, without a program,"
  has "\"stood\": \"$build=<commit>\""
  gone "$BED/desk/.oma/records-room/program"
  records_card ", \"stood\": \"$build=$third\"" "$second"
  dock up Desk
  has "stands Records Room of the commit $third"
  records_card ", \"stood\": \"$build=$third\"" "$third"
  dock up Desk
  has "works    basics, node, records-room"
}

nobody_makes_an_empty_data_folder_before_an_older_records_room() { # case
  fleet
  records_maker
  old=$BED/desk/.local
  data=$BED/desk/.oma/records-room/data
  mkdir -p "$old/share/records-room/archive" "$old/lib/records-room/0.0.9" "$BED/desk/.config/systemd/user" "$BED/desk/.tools/running"
  ln -s 0.0.9 "$old/lib/records-room/current"
  echo old-key > "$old/share/records-room/key.pem"
  echo 192.0.2.7 > "$old/share/records-room/archive/address.txt"
  : > "$BED/desk/.config/systemd/user/records-room.service"
  : > "$BED/desk/.tools/running/records-room"
  first=$(git -C "$BED/room" rev-parse HEAD)
  records_card ", \"store\": \"true\", \"address\": \"192.0.2.7\", \"stood\": \"0.0.9=$first\"" "$(later_room second)"
  # "up" begins, and stops while it packs.
  : > "$BED/desk/.tools/no-net"
  dock up Desk
  has "could not be packed"
  gone "$data"
  # What it needs does not work.
  mv "$BED/tools/node" "$BED/node.away"
  printf '#!/bin/sh\nexit 1\n' > "$BED/tools/node"
  chmod +x "$BED/tools/node"
  dock up Desk
  has "waits    records-room: It needs node first"
  gone "$data"
  mv "$BED/node.away" "$BED/tools/node"
  # "withdraw" fails, and names the file where it lies.
  records_card ", \"store\": \"true\", \"stood\": \"0.0.9=$first\""
  dock up Desk
  has "rm ~/.local/share/records-room/archive/address.txt"
  gone "$data"
  rm "$old/share/records-room/archive/address.txt" "$BED/desk/.tools/no-net"
  dock up Desk
  has "works    basics, node, records-room"
  is "$(cat "$data/key.pem")" old-key "the key of before"
}

an_address_that_stays_open_is_said() { # case
  fleet
  records_maker ', "store": "true", "address": "192.0.2.7"'
  dock up Desk
  still_said() { has "still answers other computers at the address that it had before"; hasnt 192.0.2.7; }
  echo "Nothing was changed: 192.0.2.8 is no address of this computer." > "$BED/desk/.tools/refuses"
  records_card ', "store": "true", "address": "192.0.2.8"'
  dock up Desk
  has "is none of that computer"
  still_said
  dock check Desk
  has "is none of that computer"
  still_said
  records_card ', "store": "true", "address": "desk.example.net"'
  dock up Desk
  has "an address in numbers, never a name"
  still_said
  rm "$BED/desk/.tools/refuses"
  records_card ', "store": "true", "address": "192.0.2.8"'
  dock up Desk
  has "works    basics, node, records-room"
}

an_address_that_somebody_opened_by_hand_is_said() { # case
  fleet
  records_maker
  records_by_hand --store --address 192.0.2.7
  dock up Desk
  has "Desk keeps an archive of Records Room, and its card does not say so"
  has "still answers other computers at the address that it had before"
  records_card ', "store": "true"'
  dock up Desk
  has "answers other computers at an address that the card does not name"
  hasnt "that it had before"
}

what_the_install_of_records_room_says_beside_its_end_is_passed_on() { # case
  fleet
  records_maker ', "store": "true"'
  printf '%s\n' "The search by meaning does not start here, velvet" "Records Room stays in velvet, because velvet" > "$BED/desk/.tools/install-says"
  dock up Desk
  has "records-room: the archive searches by words alone"
  has "records-room: its data stay in the older folder ~/.local/share/records-room"
  has "works    basics, node, records-room"
  hasnt velvet
  echo "The archive does not answer at velvet, where another program may have port 7373" > "$BED/desk/.tools/install-says"
  records_card ', "store": "true", "address": "192.0.2.7"'
  dock up Desk
  has "broken   records-room: the archive on Desk runs, and does not answer at the address on its card"
  hasnt velvet
}

records_room_takes_no_node_that_needs_other_libraries() { # case
  fleet
  records_maker
  printf '#!/bin/sh\n[ "$1" = -p ] || echo v24.0.0\n' > "$BED/tools/node"
  dock up Desk
  has "waits    records-room: Records Room takes its Node along"
  is "$(installs_of_records)" 0 "installs"
}

the_command_of_another_program_stays_beside_records_room() { # case
  fleet
  records_maker
  printf '#!/bin/sh\necho theirs\n' | put "$BED/desk/.local/bin/records"
  chmod +x "$BED/desk/.local/bin/records"
  dock up Desk
  has "~/.local/bin/records belongs to another program"
  gone "$BED/desk/.oma/bin/records"
  is "$(sed -n 2p "$BED/desk/.local/bin/records")" "echo theirs" "their command"
  rm "$BED/desk/.local/bin/records"
  dock up Desk
  has "works    basics, node, records-room"
  there "$BED/desk/.oma/bin/records"
}

records_room_on_a_mac_brings_and_keeps_no_archive() { # case
  fleet macos
  records_maker ', "store": "true"'
  : > "$BED/desk/.mac"
  printf '#!/bin/sh\n' > "$BED/tools/xcode-select"
  chmod +x "$BED/tools/xcode-select"
  # On a real Mac the node of Homebrew comes before the invented tools.
  mkdir -p "$BED/desk/.local/bin"
  mv "$BED/tools/node" "$BED/desk/.local/bin/node"
  dock up Desk
  has "Only a computer with Linux keeps the archive"
  is "$(installs_of_records)" 0 "installs of an archive on a Mac"
  records_card
  dock up Desk
  has "works    basics, node, records-room"
  there "$BED/desk/.tools/running/records-room-taker"
}

the_archive_of_records_room_does_not_go_by_the_card_alone() { # case
  fleet
  records_maker ', "store": "true"'
  dock up Desk
  has "works    basics, node, records-room"
  oma=$BED/desk/.oma/records-room
  before=$(like desk | grep -v /waiting | grep -e '\.oma/records-room' -e tools/running)
  for card in '{ "plugins": {} }' '{ "plugins": { "basics": {}, "node": {} } }'; do
    echo "$card" > Sets/Everyday.json
    dock up Desk
    has "waits    records-room: it has to go, and waits: Desk keeps the archive of Records Room, and no card alone ends that"
    has "sh ~/.oma/records-room/program/current/install --remove"
    there "$BED/desk/.tools/running/records-room"
    there "$BED/desk/.tools/running/records-room-taker"
    there "$BED/desk/.oma/bin/records"
    is "$(cat "$BED/desk/.tools/claude")" "records-room@records-room-marketplace" "the agent plugin"
  done
  same "$before" "$(like desk | grep -v /waiting | grep -e '\.oma/records-room' -e tools/running)" "something of the archive changed"
  (export HOME=$BED/desk && sh "$oma/program/current/install" --remove)
  dock up Desk
  has "records-room: gone. Its data stays"
  there "$oma/data/archive"
}

the_archive_stays_when_its_plugin_leaves_the_card() { # case
  fleet
  records_maker ', "store": "true"'
  dock up Desk
  has "works    basics, node, records-room"
  before=$(like desk | grep -v /waiting | grep -e '\.oma/records-room' -e tools/running)
  echo '{ "plugins": {} }' > Sets/Everyday.json
  for one in first second; do
    dock up Desk
    has "waits    records-room: it has to go, and waits: Desk keeps the archive of Records Room, and no card alone ends that"
    there "$BED/desk/.tools/running/records-room"
    there "$BED/desk/.oma/bin/records"
  done
  same "$before" "$(like desk | grep -v /waiting | grep -e '\.oma/records-room' -e tools/running)" "something of the archive changed"
  dock check Desk
  has "waits    records-room: it waits to go. The last up said: Desk keeps the archive"
}

# Of a script as it was before 0.0.24: what is new in "off" is taken out of the present one.
records_room_of_before() {
  sed '/= keeps \]; then$/,/^  fi$/d' "$1" > "$BED/of-before"
  ! cmp -s "$BED/of-before" "$1" || wrong "the script of before is the present one"
  cp "$BED/of-before" "$1"
}

the_archive_stays_also_where_an_older_script_set_it_up() { # case
  fleet
  records_maker ', "store": "true"'
  dock up Desk
  has "works    basics, node, records-room"
  records_room_of_before "$BED/desk/.oma/loading-dock/data/records-room/plugin/linux.sh"
  echo 0.0.23 > "$BED/desk/.oma/loading-dock/config/version"
  before=$(like desk | grep -v /waiting | grep -e '\.oma/records-room' -e tools/running)
  echo '{ "plugins": {} }' > Sets/Everyday.json
  for one in first second; do
    dock up Desk
    has "waits    records-room: it has to go, and waits: Desk keeps the archive of Records Room, and no card alone ends that"
    there "$BED/desk/.tools/running/records-room"
    there "$BED/desk/.oma/bin/records"
  done
  same "$before" "$(like desk | grep -v /waiting | grep -e '\.oma/records-room' -e tools/running)" "something of the archive changed"
  dock check Desk
  has "waits    records-room: it waits to go. The last up said: Desk keeps the archive"
}

a_records_room_that_only_brings_goes_and_a_plugin_of_that_name_keeps_its_own_off() { # case
  fleet
  records_maker
  dock up Desk
  has "works    basics, node, records-room"
  records_room_of_before "$BED/desk/.oma/loading-dock/data/records-room/plugin/linux.sh"
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Desk
  has "records-room: gone. Its data stays"
  gone "$BED/desk/.tools/running/records-room-taker"
  rm -rf "$BED/desk/.oma/records-room"
  echo '{ "plugin": 1, "what": "Where the tapes stand" }' | put Plugins/records-room/plugin.json
  put Plugins/records-room/linux.sh <<'END'
up() { launcher shelf echo tapes; }
off() { echo "  its own off"; undo; }
END
  echo '{ "plugins": { "records-room": {} } }' > Sets/Everyday.json
  dock up Desk
  has "works    records-room"
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Desk
  has "its own off"
  gone "$BED/desk/.oma/bin/shelf"
}
