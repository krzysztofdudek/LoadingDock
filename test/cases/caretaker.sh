# An invented Caretaker stands where the real one is brought from. Its install does what the real one does, in small.
caretaker_maker() {
  mkdir -p "$BED/maker/.claude-plugin" "$BED/maker/install"
  echo '{ "name": "caretaker-marketplace", "plugins": [ { "name": "caretaker", "source": "./plugin" } ] }' > "$BED/maker/.claude-plugin/marketplace.json"
  mkdir -p "$BED/maker/src" "$BED/maker/plugin"
  echo first | tee "$BED/maker/src/caretaker.ts" "$BED/maker/plugin/note.sh" > "$BED/maker/package.json"
  put "$BED/maker/install/up" <<'END'
mark="made by Caretaker"
oma=$HOME/.oma/caretaker
bin=${1:-$HOME/.local/bin}
mkdir -p "$bin" "$oma/program" "$oma/config" "$oma/data" "$oma/cache" "$HOME/.config/systemd/user" "$HOME/Library/LaunchAgents"
cp -R "$(dirname "$0")/../src" "$(dirname "$0")/../package.json" "$oma/program/"
node=$(command -v node) && node=$("$node" -p process.execPath)
echo "$mark: $bin/caretaker" > "$oma/program/.caretaker"
echo ': job' > "$oma/job.sh"
mkdir -p "$oma/guard" && echo ': guard' > "$oma/guard/shell.sh" && rm -f "$oma/guard/off"
printf '#!/bin/sh\n# %s\nnode=\047%s\047\n[ ! -f "%s/.tools/troubles" ] || { cat "%s/.tools/troubles"; exit 1; }\n' "$mark" "$node" "$HOME" "$HOME" > "$bin/caretaker"
chmod +x "$bin/caretaker"
echo 1 >> "$oma/data/installs"
cat > "$HOME/.config/systemd/user/caretaker.service" <<UNIT
# $mark
[Service]
ExecStart="$node" "$oma/program/src/caretaker.ts" --service
Restart=always
UNIT
printf '    <string>%s</string><string>--quiet</string>\n' "$node" > "$HOME/Library/LaunchAgents/dev.oma.caretaker.plist"
if command -v launchctl >/dev/null && [ -f "$HOME/.mac" ]; then launchctl bootstrap "gui/1" "$HOME/Library/LaunchAgents/dev.oma.caretaker.plist"
else systemctl --user restart caretaker; fi
END
  put "$BED/maker/install/off" <<'END'
jobs=
! grep -qsE '(caretaker|job\.sh) run ' "$HOME/.tools/crontab" || jobs=' your crontab'
for file in "$HOME"/.config/systemd/user/*.service "$HOME"/Library/LaunchAgents/*.plist; do
  ! grep -qsE '(caretaker|job\.sh) run ' "$file" || jobs="$jobs $file"
done
[ -z "$jobs" ] || { echo "Jobs run through Caretaker, and without it they would not run. Take \`caretaker run\` out of these first, then run install/off again:$jobs. Nothing was changed." >&2; exit 1; }
rm -f "$(sed 's/^made by Caretaker: //' "$HOME/.oma/caretaker/program/.caretaker")"
rm -rf "$HOME/.oma/caretaker/program" "$HOME/.oma/caretaker/cache" "$HOME/.oma/caretaker/job.sh" "$HOME/.config/systemd/user/caretaker.service"
systemctl --user disable --now caretaker
oma=$HOME/.oma/caretaker
[ -d "$oma/guard" ] && [ ! -f "$oma/guard/off" ] || exit 0
[ ! -f "$HOME/.tools/full-disk" ] || exit 2
undone=
if [ -f "$HOME/.tools/no-start-files" ]; then
  echo "The guard's start-files.sh could not run: it is missing, or there is no temporary folder. The 3 lines may still stand in your start files; without the guard they do nothing."
  undone=1
fi
cat "$HOME/.tools/start-files-said" 2>/dev/null
rm -f "$oma/config/guard.json" "$oma/data/guard/rules" "$oma/guard/shell.sh"
echo 1 > "$oma/guard/off"
echo 'Caretaker is off.'
[ -z "$undone" ]
END
  git -C "$BED/maker" init -q
  git -C "$BED/maker" add -A
  git -C "$BED/maker" -c user.name=Maker -c user.email=maker@example.org commit -q -m first
  export GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0="url.$BED/maker.insteadOf" GIT_CONFIG_VALUE_0=https://github.com/krzysztofdudek/Caretaker
  fake_node "$BED/tools/node"
  echo "{}" | put "$BED/web/now"
  # $1 is what the set gives to the plugin, as fields of a JSON object.
  put "$BED/desk/fleet/Sets/Everyday.json" <<END
{ "plugins": { "basics": {}, "node": {}, "caretaker": { "version": "$(git -C "$BED/maker" rev-parse HEAD)"${1:+, $1} } } }
END
}

caretaker_is_set_up_once_and_taken_off() { # case
  fleet
  caretaker_maker '"then": "thread:Desk notes", "look_at": ["Attic=https://attic.example.net:4747"], "machines": ["Builder=https://builder.example.net:4747=VM Host"], "door": "4747", "for": ["Phone"]'
  network_of 192.0.2.7
  dock up Desk
  has "works    basics, node, caretaker"
  oma=$BED/desk/.oma/caretaker
  for line in '"name": "Desk"' '"then": { "thread": "Desk notes" }' '"Attic": "https://attic.example.net:4747"' \
    '"Builder": { "address": "https://builder.example.net:4747", "program": "VM Host" }' '"door": { "port": 4747, "names": false, "for": ["192.0.2.7", "2001:db8::7"] }'; do
    said=$(cat "$oma/config/settings.json") && has "$line"
  done
  there "$BED/desk/.tools/running/caretaker"
  is "$(cat "$BED/desk/.tools/claude")" "caretaker@caretaker-marketplace" "the agent plugin"
  is "$(grep -c ^http "$BED/desk/.tools/doors")" 1 "the open ports"
  before=$(all_of desk)
  dock up Desk
  same "$before" "$(all_of desk)" "the second up changed something"
  is "$(wc -l < "$oma/data/installs" | tr -d ' ')" 1 "how often it was installed"
  rm "$BED/desk/.tools/running/caretaker"
  dock up Desk
  is "$(wc -l < "$oma/data/installs" | tr -d ' ')" 2 "installs after the service stopped"
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Desk
  has "caretaker: gone. Its data stays"
  gone "$oma/program"
  gone "$oma/config"
  gone "$BED/desk/.oma/bin/caretaker"
  gone "$BED/desk/.tools/running/caretaker"
  is "$(cat "$BED/desk/.tools/claude")" "" "the agent plugin after off"
}

caretaker_opens_nothing_and_keeps_changed_settings() { # case
  fleet
  caretaker_maker
  dock up Desk
  has "works    basics, node, caretaker"
  gone "$BED/desk/.tools/doors"
  settings=$BED/desk/.oma/caretaker/config/settings.json
  said=$(cat "$settings") && has '"then": null' && has '"door": null'
  echo '{ "then": "elsewhere" }' > "$settings"
  dock up Desk
  is "$(cat "$settings")" '{ "then": "elsewhere" }' "the settings"
  has "somebody has changed ~/.oma/caretaker/config/settings.json"
}

caretaker_says_what_waits_for_the_person() { # case
  fleet
  caretaker_maker
  dock up Desk
  echo 'Nobody can be told on this computer: set `then`, or switch `tell.next` off.' > "$BED/desk/.tools/troubles"
  dock check Desk
  has "waits    caretaker: On Desk: Nobody can be told"
  echo 'The service does not run.' > "$BED/desk/.tools/troubles"
  dock check Desk
  has "broken   caretaker: The service does not run."
  # The other sentences of 0.2.0: what is for the person, and what is for the agent.
  for said_by_it in '"Desk notes" has not been reached since 14:20: T3 does not answer.' \
    'A word for the next in line has waited since 2026-05-02T14:20:00Z, and no computer asked for it.'; do
    echo "$said_by_it" > "$BED/desk/.tools/troubles"
    dock check Desk
    has "waits    caretaker: On Desk: $said_by_it"
  done
  echo 'Docker is set to start with this computer, and does not run.' > "$BED/desk/.tools/troubles"
  dock check Desk
  has "waits    caretaker: On Desk: Docker is set to start with this computer, and does not run. Type there: sudo systemctl start docker, or for a Docker of your own user: systemctl --user start docker"
  for said_by_it in 'settings.json: `tidy.shelf` is no setting. The settings from before 14:20 hold.' \
    'cron has not answered since 14:20. What runs by itself is not looked after.' \
    'T3 has not answered since 14:20, so no working copy and no scratch goes.' \
    'config/tidy.json cannot be read, so nothing is removed.' \
    'The command of `then` has not taken a word since 14:20: it ended badly or did not end.' \
    'The guard does not reach codex: its newest conversation ran commands without it.' \
    'The guard did not work once in the last day, last at 2 May, 14:20 for kill: judge.sh ended with 127. Such a command runs without it.' \
    'The guard’s list of shared folders is from 2 May, 11:07.'; do
    echo "$said_by_it" > "$BED/desk/.tools/troubles"
    dock check Desk
    has "broken   caretaker: $said_by_it"
  done
  printf '%s\n' 'Nobody can be told on this computer: set `then`.' 'The disk was last read at 09:05.' 'The service runs, but has written no line yet.' \
    'Switched off: reading the disk.' 'Whether the guard stands over ssh is not known. From another computer, `type kill` must answer.' 'Attic does not answer at https://attic.example.net:4747, since 1 May 14:20.' \
    'A word for the next in line has been waiting since 2026-05-02T14:20:00Z: no computer has asked for it since 2 May, 14:10.' \
    'Since 1 May 14:20 an agent may end one thing that is not its own, on a yes that `/opt/page` confirms.' 'What Booth takes is not shown as its own: no program here is called Booth, as `machines` says.' > "$BED/desk/.tools/troubles"
  dock check Desk
  has "waits    caretaker: On Desk: Nobody can be told"
  has "broken   caretaker: The disk was last read at 09:05."
  has "broken   caretaker: The service runs, but has written no line yet."
  hasnt "Switched off"
  hasnt "over ssh is not known"
  hasnt "Attic does not answer"
  hasnt "A word for the next in line"
  has "waits    caretaker: On Desk: Since 1 May 14:20 an agent may end one thing"
  hasnt "is not shown as its own"
  # Caretaker says it also when all works. One that the card names is no news.
  says_since() { printf '#!/bin/sh\necho "It runs."\necho "Since 1 May 14:20 an agent may end one thing that is not its own, on a yes that \140/opt/page\140 confirms."\n' > "$BED/desk/.oma/caretaker/cache/bin/caretaker"; }
  rm "$BED/desk/.tools/troubles"
  says_since
  dock check Desk
  has "waits    caretaker: On Desk: Since 1 May 14:20 an agent may end one thing"
  hasnt "It runs."
  put Sets/Everyday.json <<END
{ "plugins": { "basics": {}, "node": {}, "caretaker": { "version": "$(git -C "$BED/maker" rev-parse HEAD)", "more": ["guard.once=[\"/opt/page\", \"{number}\", \"{text}\"]"] } } }
END
  dock up Desk
  says_since
  dock check Desk
  has "works    basics, node, caretaker"
}

caretaker_writes_the_folders_of_copies_and_further_settings() { # case
  fleet
  caretaker_maker '"tidy_copies_in": ["~/Worktrees", "~/trees"], "more": ["tell.jobs=false", "limits.disk_free_gb=60", "tidy.leave=[\"~/films\"]"]'
  dock up Desk
  has "works    basics, node, caretaker"
  settings=$BED/desk/.oma/caretaker/config/settings.json
  said=$(cat "$settings")
  has '"copies_in": ["~/Worktrees", "~/trees"]'
  has '"leave": ["~/films"]'
  has '"jobs": false'
  has '"disk_free_gb": 60'
  gone "$BED/desk/.oma/caretaker/config/tidy.json"
  before=$(all_of desk)
  dock up Desk
  same "$before" "$(all_of desk)" "the second up changed something"
  # Where nothing of Loading Dock stands yet, a look makes no folder for itself, and needs none.
  echo '{ "computer": 1, "name": "Attic", "system": "linux", "reach": { "ssh": "attic" }, "sets": ["Everyday"] }' > Computers/Attic.json
  dock plan Attic
  has "new      Caretaker and its service, by its own install"
  hasnt "could not be written"
  hasnt "did not come to its end"
  gone "$BED/attic/.oma"
  caretaker_maker >/dev/null 2>&1
  dock up Desk
  has "works    basics, node, caretaker"
  said=$(cat "$settings")
  hasnt tidy
  hasnt disk_free_gb
}

caretaker_refuses_a_further_setting_that_it_cannot_write() { # case
  fleet
  for one in 'tell.jobs' 'tell.jobs=no' '=1' 'limits.cores=1, 2'; do
    caretaker_maker "\"more\": [\"$one\"]" >/dev/null 2>&1
    dock up Desk
    has "has \"$one\", which is not <key>=<value in JSON>"
    gone "$BED/desk/.oma/caretaker/config/settings.json"
  done
  for one in name then machines.Attic host look_at door.port container_label tell tell.agent tidy tidy.copies_in; do
    caretaker_maker "\"more\": [\"$one=1\"]" >/dev/null 2>&1
    dock up Desk
    has "is written from the card already"
    gone "$BED/desk/.oma/caretaker/config/settings.json"
  done
  has "Take it out of more"
  caretaker_maker '"more": ["tell={}"]' >/dev/null 2>&1
  dock plan Desk
  has "tell.agent is written from the card already, by the setting agents. Take it out of more, and write each other key of tell by itself, as tell.<key>=<value in JSON>"
  for one in 'limits.cores=3|limits={}' 'limits={}|limits.cores=3' 'limits=5|limits.cores=3' 'tell.jobs=false|tell.jobs=true'; do
    caretaker_maker "\"more\": [\"${one%|*}\", \"${one#*|}\"]" >/dev/null 2>&1
    dock up Desk
    has "which set the same thing. Write only one of them"
    gone "$BED/desk/.oma/caretaker/config/settings.json"
  done
}

caretaker_stays_while_jobs_run_through_it() { # case
  fleet
  caretaker_maker
  dock up Desk
  echo '0 3 * * * ~/.oma/bin/caretaker run backup 1d -- backup' > "$BED/desk/.tools/crontab"
  echo 'ExecStart=%h/.oma/caretaker/job.sh run films 1h -- films' | put "$BED/desk/.config/systemd/user/films.service"
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock plan Desk
  before=$(hand_made caretaker)
  dock up Desk
  has "waits    caretaker: it has to go, and waits: Caretaker on Desk stays as it runs, because it names jobs that run through it"
  has "then loading-dock plan Desk, then loading-dock up Desk:"
  hasnt "broken "
  has "your crontab $BED/desk/.config/systemd/user/films.service"
  same "$before" "$(hand_made caretaker)" "something went"
  dock check Desk
  has "waits    caretaker: it waits to go. The last up said: Caretaker on Desk stays as it runs"
  there "$BED/desk/.oma/bin/caretaker"
  there "$BED/desk/.oma/caretaker/job.sh"
  is "$(cat "$BED/desk/.tools/claude")" "caretaker@caretaker-marketplace" "the agent plugin"
  rm "$BED/desk/.tools/crontab" "$BED/desk/.config/systemd/user/films.service"
  echo '{ "kinds": ["copies"] }' > "$BED/desk/.oma/caretaker/config/tidy.json"
  dock up Desk
  has "caretaker: gone. Its data stays"
  gone "$BED/desk/.oma/bin/caretaker"
  gone "$BED/desk/.oma/caretaker/job.sh"
  gone "$BED/desk/.oma/caretaker/program"
  is "$(cat "$BED/desk/.tools/claude")" "" "the agent plugin after off"
  is "$(cat "$BED/desk/.oma/caretaker/data/tidy.json")" '{ "kinds": ["copies"] }' "the yes"
}

# Caretaker as its own install puts it there by hand, with settings in the words and the order of the person.
caretaker_by_hand() {
  fleet
  caretaker_maker '"then": "elsewhere", "door": "4747", "for": ["Phone"]'
  network_of 192.0.2.7
  HOME=$BED/desk sh "$BED/maker/install/up"
  put "$BED/desk/.oma/caretaker/config/settings.json" <<'END'
{
    "limits": { "cores": 5 },
    "door": { "for": ["2001:db8::7", "192.0.2.7"], "port": 4747 },
    "then": "elsewhere"
}
END
  echo measured > "$BED/desk/.oma/caretaker/data/minutes"
  HOME=$BED/desk tailscale serve --bg --https=4747 http://127.0.0.1:4747
  git clone -q "$BED/maker" "$BED/clone"
  for one in claude codex copilot; do
    HOME=$BED/desk "$one" plugin marketplace add "$BED/clone"
    HOME=$BED/desk "$one" plugin install caretaker@caretaker-marketplace
  done
}

# What of it runs or was written by the person, and which files these are.
hand_made() {
  (cd "$BED/desk" && ls -i .local/bin/* .config/systemd/user/*.service .tools/running/* .oma/"$1"/program/src/* .oma/"$1"/config/* &&
    cat .oma/"$1"/config/*)
}

caretaker_installed_by_hand_is_taken_over_as_it_runs() { # case
  caretaker_by_hand
  still desk
  before=$(whole_of desk)
  typed takes Desk
  same "$(printf 'will\t%s\tcaretaker\n' "command	~/.local/bin/caretaker" "service	caretaker" "file	~/.oma/caretaker/program" \
    "field	~/.oma/caretaker/config/settings.json then" "field	~/.oma/caretaker/config/settings.json door" \
    "agent	claude caretaker@caretaker-marketplace" "agent	codex caretaker@caretaker-marketplace" "agent	copilot caretaker@caretaker-marketplace" "door	4747")" \
    "$said" "the things"
  same "$before" "$(whole_of desk)" "a look changed something"
  dock plan Desk
  has "  takes    caretaker: 9 things stand here already and are the same. Its own copy comes to ~/.oma/caretaker
"
  before=$(hand_made caretaker)
  dock up Desk
  has "works    basics, node, caretaker"
  dock up Desk
  same "$before" "$(hand_made caretaker)" "something was written anew or started again"
  is "$(wc -l < "$BED/desk/.oma/caretaker/data/installs" | tr -d ' ')" 1 "how often it was installed"
  there "$BED/desk/.oma/bin/caretaker"
  echo '{ "plugins": {} }' > Sets/Everyday.json
  typed plan Desk
  has "* goes     caretaker, with 9 things that stood here before Loading Dock"
  dock up Desk
  has "caretaker: gone. Its data stays"
  gone "$BED/desk/.local/bin/caretaker"
  gone "$BED/desk/.tools/running/caretaker"
  gone "$BED/desk/.oma/caretaker/program"
  is "$(cat "$BED/desk/.oma/caretaker/data/minutes")" measured "what it measured"
  said=$(cat "$BED/desk/.oma/caretaker/data/settings.json")
  has '"cores": 5'
  hasnt '"door"'
}

a_cache_that_is_a_link_keeps_caretaker_away() { # case
  caretaker_by_hand
  mv "$BED/desk/.oma/caretaker/cache" "$BED/desk/elsewhere"
  ln -s "$BED/desk/elsewhere" "$BED/desk/.oma/caretaker/cache"
  dock up Desk
  has "~/.oma/caretaker/cache is there already, and Loading Dock did not put it there"
  there "$BED/desk/elsewhere"
}

caretaker_of_an_earlier_commit_is_renewed_where_it_stands() { # case
  caretaker_by_hand
  echo second | tee "$BED/maker/src/caretaker.ts" > "$BED/maker/plugin/note.sh"
  git -C "$BED/maker" -c user.name=Maker -c user.email=maker@example.org commit -q -a -m second
  swap Sets/Everyday.json '"version": "[0-9a-f]*"' "\"version\": \"$(git -C "$BED/maker" rev-parse HEAD)\""
  dock plan Desk
  has "in place of the one at $(git -C "$BED/maker" rev-parse --short=7 HEAD~1), by its own install, which starts its service again"
  hasnt "other "
  # Which version stands there nobody can tell without the history, and then it stays.
  rm "$BED/tools/git"
  printf '#!/bin/sh\ncase " $* " in *" --bare "*) exit 128 ;; esac\nexec "%s" "$@"\n' "$git" > "$BED/tools/git"
  chmod +x "$BED/tools/git"
  rm -rf "$BED/desk/.oma/loading-dock/cache"
  dock up Desk
  has "git does not bring the history of https://github.com/krzysztofdudek/Caretaker"
  hasnt "not the version"
  is "$(cat "$BED/desk/.oma/caretaker/program/src/caretaker.ts")" "$(git -C "$BED/maker" show HEAD~1:src/caretaker.ts)" "the program without a history"
  ln -sf "$git" "$BED/tools/git"
  dock up Desk
  has "works    basics, node, caretaker"
  is "$(cat "$BED/desk/.oma/caretaker/program/src/caretaker.ts")" second "the program"
  is "$(wc -l < "$BED/desk/.oma/caretaker/data/installs" | tr -d ' ')" 2 "how often it was installed"
  there "$BED/desk/.local/bin/caretaker"
  gone "$BED/desk/.oma/caretaker/cache/bin"
  has "installed Caretaker and started it"
}

# The same with what the person wrote of tidying and more, and with a yes and a job of their own.
caretaker_by_hand_with_more_is_taken_over_and_stays_for_its_jobs() { # case
  caretaker_by_hand
  swap Sets/Everyday.json '"for": \["Phone"\]' '"for": ["Phone"], "tidy_copies_in": ["~/trees", "~/Worktrees"], "more": ["limits.disk_free_gb=60", "tell.pause=false"]'
  put "$BED/desk/.oma/caretaker/config/settings.json" <<'END'
{
    "limits": { "cores": 5, "disk_free_gb": 60 },
    "door": { "for": ["2001:db8::7", "192.0.2.7"], "port": 4747 },
    "tidy": { "leave": ["~/films"], "copies_in": ["~/Worktrees", "~/trees"] },
    "tell": { "pause": false },
    "then": "elsewhere"
}
END
  echo '{ "kinds": [] }' > "$BED/desk/.oma/caretaker/config/tidy.json"
  dock plan Desk
  has "takes    caretaker: "
  # The same with its guard switched on. A look that reads "more" writes no note into the folder of Loading Dock.
  guard_on
  still desk
  before=$(whole_of desk | grep -v fleet)
  typed takes Desk
  same "$before" "$(whole_of desk | grep -v fleet)" "a look changed something"
  dock plan Desk
  has "takes    caretaker: "
  before=$(hand_made caretaker)
  dock up Desk
  has "works    basics, node, caretaker"
  same "$before" "$(hand_made caretaker)" "something was written anew or started again"
  echo '0 3 * * * ~/.local/bin/caretaker run backup 1d -- backup' > "$BED/desk/.tools/crontab"
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock plan Desk
  dock up Desk
  has "stays as it runs, because it names jobs that run through it"
  same "$before" "$(hand_made caretaker)" "something went"
  rm "$BED/desk/.tools/crontab"
  dock up Desk
  has "caretaker: gone. Its data stays"
  gone "$BED/desk/.local/bin/caretaker"
  gone "$BED/desk/.tools/running/caretaker"
  gone "$BED/desk/.oma/caretaker/job.sh"
  said=$(cat "$BED/desk/.oma/caretaker/data/settings.json")
  has '"leave": ["~/films"]'
  has '"cores": 5'
}

caretaker_installed_by_hand_and_not_the_same_stays() { # case
  caretaker_by_hand
  # Before the card is right nobody can tell, and nobody is told to move it away.
  swap Sets/Everyday.json '"for": \["Phone"\]' '"for": ["Phone"], "more": ["tell=1"]'
  before=$(hand_made caretaker)
  dock plan Desk
  has "its script stopped before it looked there"
  dock up Desk
  has "tell.agent is written from the card already"
  has "~/.oma/caretaker/program is there already. Leave it there"
  hasnt "Move it away"
  same "$before" "$(hand_made caretaker)" "something changed"
  swap Sets/Everyday.json ', "more": \["tell=1"\]' ''
  echo mine > "$BED/desk/.oma/caretaker/program/src/caretaker.ts"
  echo Nice=5 >> "$BED/desk/.config/systemd/user/caretaker.service"
  swap Sets/Everyday.json elsewhere "thread:Desk notes"
  before=$(hand_made caretaker)
  dock plan Desk
  has "other    ~/.oma/caretaker/program"
  has "src is as in no version up to"
  has "other    service caretaker"
  has "other    field then in ~/.oma/caretaker/config/settings.json"
  dock up Desk
  has "waits    caretaker: On Desk Caretaker was installed by hand"
  same "$before" "$(hand_made caretaker)" "something changed"
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Desk
  has "caretaker: gone. It had only waited"
  same "$before" "$(hand_made caretaker)" "something went"
}

# The person's yes to the guard, as `caretaker guard on` leaves it, and a shell that ran it.
guard_on() {
  oma=$BED/desk/.oma/caretaker
  echo '{ "rules": ["programs"] }' > "$oma/config/guard.json"
  put "$oma/data/guard/rules" <<'END'
programs
END
  : | put "$oma/data/guard/seen/one"
}

caretaker_never_switches_its_guard_on_and_takes_the_yes_back() { # case
  fleet
  caretaker_maker
  dock up Desk
  oma=$BED/desk/.oma/caretaker
  there "$oma/guard/shell.sh"
  gone "$oma/config/guard.json"
  # Without a shell that ran it, nothing of the guard stays.
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Desk
  has "caretaker: gone. Its data stays"
  gone "$oma/guard"
  gone "$oma/config/guard.json"
  caretaker_maker >/dev/null 2>&1
  dock up Desk
  guard_on
  dock up Desk
  is "$(cat "$oma/config/guard.json")" '{ "rules": ["programs"] }' "the yes"
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Desk
  has "kept ~/.oma/caretaker/guard for the shells that are open"
  has "caretaker: gone. Its data stays"
  there "$oma/guard/off"
  gone "$oma/config"
  gone "$oma/data/guard/rules"
}

caretaker_goes_and_tells_of_the_guards_lines_that_stay() { # case
  fleet
  caretaker_maker
  dock up Desk
  guard_on
  : > "$BED/desk/.tools/no-start-files"
  printf '%s\n' '~/.bashrc is a link, so it was not changed. Take these lines out of it yourself:' '  # >>> caretaker guard >>>' \
    '~/.profile could not be written. These lines have to be taken out of it by hand:' \
    "The guard's lines in ~/.zshenv were changed, so they stay. Without the guard they do nothing." > "$BED/desk/.tools/start-files-said"
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Desk
  is "$ended" 0 "the end of up"
  has "start-files.sh could not run"
  has ".bashrc is a link, so it was not changed. Take the guard's 3 lines"
  has ".profile could not be written. Take the guard's 3 lines"
  has ".zshenv were changed, so they stay"
  has "caretaker: gone. Its data stays"
  gone "$BED/desk/.oma/caretaker/program"
}

caretaker_stays_until_its_install_off_is_through_the_guard() { # case
  fleet
  caretaker_maker
  dock up Desk
  guard_on
  # It breaks off in the guard, with the program gone already.
  : > "$BED/desk/.tools/full-disk"
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Desk
  has "the install/off of Caretaker failed on Desk"
  has "broken   caretaker: it had to go, and is not taken off whole"
  gone "$BED/desk/.oma/caretaker/program"
  there "$BED/desk/.oma/bin/caretaker"
  rm "$BED/desk/.tools/full-disk"
  dock up Desk
  has "caretaker: gone. Its data stays"
  there "$BED/desk/.oma/caretaker/guard/off"
}

caretaker_lays_a_damaged_guard_anew() { # case
  fleet
  caretaker_maker
  dock up Desk
  oma=$BED/desk/.oma/caretaker
  mv "$oma/guard/shell.sh" "$oma/guard/shell.sh.damaged"
  echo 'The guard’s shell.sh was damaged and is put aside, so no shell is guarded. Run install/up again.' > "$BED/desk/.tools/troubles"
  dock check Desk
  has "broken   caretaker: The guard’s shell.sh was damaged"
  has "To mend it: loading-dock up Desk"
  rm "$BED/desk/.tools/troubles"
  dock up Desk
  there "$oma/guard/shell.sh"
  is "$(wc -l < "$oma/data/installs" | tr -d ' ')" 2 "how often it was installed"
}

caretaker_opens_no_port_until_somebody_is_named() { # case
  fleet
  caretaker_maker '"door": "4747"'
  network_of 192.0.2.7
  dock up Desk
  has "works    basics, node, caretaker"
  gone "$BED/desk/.tools/doors"
  said=$(cat "$BED/desk/.oma/caretaker/config/settings.json") && has '"door": { "port": 4747, "names": false, "for": [] }'
  dock check Desk
  has "works    basics, node, caretaker"
  caretaker_maker '"door": "4747", "for": ["Phone"]' >/dev/null 2>&1
  dock up Desk
  has "works    basics, node, caretaker"
  network_of 192.0.2.8
  dock check Desk
  has "broken   caretaker: a computer of the setting for has another address"
  dock up Desk
  said=$(cat "$BED/desk/.oma/caretaker/config/settings.json") && has '"192.0.2.8"'
  # Whoever is no longer named finds the port closed, also when up stops at once.
  settled=$(cat Sets/Everyday.json)
  swap Sets/Everyday.json '"for": \["Phone"\]' '"for": ["Desk"], "more": ["x"]'
  dock up Desk
  has "closed port 4747"
  has "which is not <key>=<value in JSON>"
  same "" "$(cat "$BED/desk/.tools/doors")" "the port is open"
  swap Sets/Everyday.json ', "more": \["x"\]' ''
  dock up Desk
  has "works    basics, node, caretaker"
  has "opened port 4747"
  said=$(cat "$BED/desk/.oma/caretaker/config/settings.json") && hasnt '"192.0.2.8"'
  # One more closes nothing.
  swap Sets/Everyday.json '"for": \["Desk"\]' '"for": ["Desk", "Phone"]'
  dock up Desk
  hasnt "closed port"
  has "works    basics, node, caretaker"
  # Also when what it needs does not work any more.
  swap Sets/Everyday.json '"Desk", "Phone"\]' '"Desk"]'
  mv "$BED/tools/node" "$BED/node"
  dock up Desk
  has "waits    caretaker: It needs node first"
  has "closed port 4747"
  same "" "$(cat "$BED/desk/.tools/doors")" "the port is open while node is broken"
  mv "$BED/node" "$BED/tools/node"
  dock up Desk
  has "works    basics, node, caretaker"
  has "opened port 4747"
  # Telling more is no narrowing, telling less is one.
  swap Sets/Everyday.json '"for": \["Desk"\]' '"for": ["Desk"], "door_names": "true"'
  dock up Desk
  hasnt "closed port"
  has "works    basics, node, caretaker"
  swap Sets/Everyday.json ', "door_names": "true"' ', "more": ["x"]'
  dock up Desk
  has "closed port 4747"
  same "" "$(cat "$BED/desk/.tools/doors")" "the port is open and still gives the names"
  swap Sets/Everyday.json ', "more": \["x"\]' ''
  dock up Desk
  has "works    basics, node, caretaker"
  has "opened port 4747"
}

caretaker_answers_only_its_own_computer_once_nobody_is_named() { # case
  fleet
  caretaker_maker '"door": "4747", "for": ["Phone"]'
  network_of 192.0.2.7
  dock up Desk
  has "opened port 4747"
  swap Sets/Everyday.json ', "for": \["Phone"\]' ''
  dock plan Desk
  has "* opens    caretaker: for: before \"Phone\", after nothing"
  dock up Desk
  has "closed port 4747"
  has "works    basics, node, caretaker"
  same "" "$(cat "$BED/desk/.tools/doors")" "the port is open to the network"
  said=$(cat "$BED/desk/.oma/caretaker/config/settings.json") && has '"door": { "port": 4747, "names": false, "for": [] }'
  before=$(all_of desk)
  dock up Desk
  same "$before" "$(all_of desk)" "the second up changed something"
}

caretaker_out_of_the_network_keeps_only_who_was_named_before() { # case
  fleet
  caretaker_maker '"door": "4747", "for": ["Desk", "Phone"]'
  network_of 192.0.2.7
  settings=$BED/desk/.oma/caretaker/config/settings.json
  dock up Desk
  has "works    basics, node, caretaker"
  : > "$BED/desk/.tools/away"
  before=$(cat "$settings")
  dock up Desk
  hasnt "closed port"
  same "$before" "$(cat "$settings")" "the settings with the same names"
  is "$(grep -c ^http "$BED/desk/.tools/doors")" 1 "the open ports with the same names"
  swap Sets/Everyday.json '"Desk", "Phone"' '"Desk"'
  for time in first second; do
    dock up Desk
    has "waits    caretaker: Caretaker on Desk opens no port for now: Desk is not in the private network"
    same "" "$(cat "$BED/desk/.tools/doors")" "the port is open for whoever was taken out"
    said=$(cat "$settings") && hasnt "192.0.2.7"
  done
  dock check Desk
  has "Desk is not in the private network"
  rm "$BED/desk/.tools/away"
  dock up Desk
  has "works    basics, node, caretaker"
  has "opened port 4747"
  said=$(cat "$settings") && has '"192.0.2.1"' && hasnt "192.0.2.7"
}

caretaker_refuses_a_setting_of_another_form() { # case
  fleet
  caretaker_maker '"machines": ["Builder"]'
  dock up Desk
  has 'which is not of its form'
  gone "$BED/desk/.oma/caretaker/config/settings.json"
}

caretaker_that_somebody_renewed_by_hand_is_not_put_back() { # case
  caretaker_by_hand
  dock up Desk
  has "works    basics, node, caretaker"
  for one in second third; do
    echo $one | tee "$BED/maker/src/caretaker.ts" > "$BED/maker/plugin/note.sh"
    git -C "$BED/maker" -c user.name=Maker -c user.email=maker@example.org commit -q -a -m $one
  done
  third=$(git -C "$BED/maker" rev-parse HEAD)
  HOME=$BED/desk sh "$BED/maker/install/up"
  card_at() { swap Sets/Everyday.json '"version": "[0-9a-f]*"' "\"version\": \"$(git -C "$BED/maker" rev-parse "$1")\""; }
  card_at HEAD~1
  dock plan Desk
  hasnt "in place of the one"
  dock up Desk
  has "waits    caretaker: On Desk Caretaker was installed by hand, and it is not the version"
  has "Write that version for caretaker: $third"
  is "$(cat "$BED/desk/.oma/caretaker/program/src/caretaker.ts")" third "the program"
  card_at HEAD
  dock up Desk
  has "works    basics, node, caretaker"
  is "$(wc -l < "$BED/desk/.oma/caretaker/data/installs" | tr -d ' ')" 2 "how often it was installed"
  # The way back to an older version goes through the card.
  card_at HEAD~2
  dock plan Desk
  has "in place of the one at $(git -C "$BED/maker" rev-parse --short=7 HEAD)"
  dock up Desk
  is "$(cat "$BED/desk/.oma/caretaker/program/src/caretaker.ts")" first "the older program"
}

# How often the invented install of $1 has run, and which node it wrote where.
installs() { wc -l < "$BED/desk/.oma/$1/data/installs" | tr -d ' '; }
ours_in() { said=$(cat "$BED/desk/$1") && has "$BED/desk/.oma/node/program/bin/node" && hasnt "$BED/tools/node"; }

caretaker_starts_again_once_on_our_node_after_a_yes() { # case
  fleet
  caretaker_maker
  dock up Desk
  node_to_come
  dock up Desk
  is "$(installs caretaker)" 1 "how often it was installed while the node of the person stays"
  dock plan Desk
  hasnt "node of Loading Dock"
  typed up Desk "$(printf '%s\n' "$said" | sed -n 's/.*(ours would be[^[]*\[\([0-9a-f]*\)\].*/\1/p')"
  is "$ended" 0 "the end of up"
  is "$(installs caretaker)" 2 "how often it was installed"
  ours_in .oma/caretaker/cache/bin/caretaker
  ours_in .config/systemd/user/caretaker.service
  dock plan Desk
  hasnt "a new start"
  dock up Desk
  is "$(installs caretaker)" 2 "how often it was installed after that"
}

caretaker_by_hand_starts_again_on_the_node_that_comes() { # case
  caretaker_by_hand
  dock up Desk
  rm "$BED/tools/node"
  node_to_come
  dock plan Desk
  has "a new start of Caretaker on the node of Loading Dock, by its own install, because it starts another Node"
  dock up Desk
  has "works    basics, node, caretaker"
  is "$(installs caretaker)" 2 "how often it was installed"
  ours_in .local/bin/caretaker
  ours_in .config/systemd/user/caretaker.service
  dock up Desk
  is "$(installs caretaker)" 2 "how often it was installed after that"
}

caretaker_writes_only_to_the_agents_that_it_reaches() { # case
  fleet
  caretaker_maker '"agents": ["claude-code", "grok"]'
  dock up Desk
  has "works    basics, node, caretaker"
  settings=$BED/desk/.oma/caretaker/config/settings.json
  said=$(cat "$settings") && has '"tell": { "agent": ["claude", "cursor"] },'
  is "$(cat "$BED/desk/.tools/codex" "$BED/desk/.tools/copilot" 2>/dev/null)" "" "the hook of programs that are shut out"
  caretaker_maker >/dev/null 2>&1
  dock up Desk
  said=$(cat "$settings") && hasnt '"tell"'
  is "$(cat "$BED/desk/.tools/codex")" caretaker@caretaker-marketplace "the hook when all are reached again"
}

a_job_runs_with_caretaker_and_without() { # system
  counted_tapes $1
  dock up Attic
  run_the_job
  is "$ended" 0 "the end of the job without Caretaker"
  same "it's 5%
\$HOME <&" "$(cat "$BED/attic/counted")" "the words without Caretaker"
  rm "$BED/attic/counted"
  # Caretaker comes later, and the job is not laid anew for that.
  put "$BED/attic/.oma/bin/caretaker" <<'END'
#!/bin/sh
printf '%s\n' "$1 $2 $3 $4" > "$HOME/told"
shift 4
"$@"
END
  chmod +x "$BED/attic/.oma/bin/caretaker"
  run_the_job
  is "$ended" 0 "the end of the job with Caretaker"
  is "$(cat "$BED/attic/told")" "run tape-count 1d --" "what Caretaker hears"
  same "it's 5%
\$HOME <&" "$(cat "$BED/attic/counted")" "the words with Caretaker"
  : > "$BED/attic/no-tapes"
  run_the_job
  is "$ended" 1 "the end of a job that failed, through Caretaker"
  counts_at 10m 'TAPES=3 sh -c '"'"'echo "$TAPES" > "$HOME/counted"'"'"
  dock up Attic
  run_the_job
  is "$(cat "$BED/attic/told")" "run tape-count 10m --" "what Caretaker hears of a wait"
  is "$(cat "$BED/attic/counted")" 3 "a variable before the program"
  # Caretaker does not go while a unit has these words, and this job needs it for nothing.
  is "$(cat "$units"/tape-count.* | grep -cE 'caretaker["'"'"'`]?[[:space:]]+run')" 0 "caretaker run in the unit"
}

a_job_on_linux_runs_with_caretaker_and_without() { # case
  a_job_runs_with_caretaker_and_without linux
}

a_job_on_a_mac_runs_with_caretaker_and_without() { # case
  a_job_runs_with_caretaker_and_without macos
  log=$BED/attic/.oma/tape-count/cache/tape-count.log
  counts_at 10m 'sh "$PLUGIN/count.sh" one'
  dock up Attic
  run_the_job
  run_the_job
  is "$(cat "$log")" "counted 1" "what the last run printed"
  rm -r "${log%/*}" "$BED/attic/counted"
  run_the_job
  there "$BED/attic/counted"
}
