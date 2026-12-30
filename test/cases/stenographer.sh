# An invented Stenographer: a release as its maker packs it, with an "up", a "check" and an "off" that say and end as
# the real ones do. It records while ~/.tools/recording is there, and "check" also prints what stands in ~/.tools/health.
stenographer_release() {
  at=$BED/pack/$1/stenographer-$1
  mkdir -p "$at/.claude-plugin" "$at/plugin/skills/stenographer" "$BED/web"
  echo '{ "name": "stenographer-marketplace", "plugins": [ { "name": "stenographer", "source": "./plugin" } ] }' > "$at/.claude-plugin/marketplace.json"
  echo "Read what was said." > "$at/plugin/skills/stenographer/SKILL.md"
  mkdir -p "$at/src" "$at/speech" "$at/Stenographer.app/Contents/MacOS"
  printf '{\n  "version": "%s"\n}\n' "$1" > "$at/package.json"
  echo "$1" > "$at/src/version"
  echo "print('$1')" > "$at/speech/main.py"
  echo "app $1" > "$at/Stenographer.app/Contents/MacOS/Stenographer"
  put "$at/up" <<'END'
#!/bin/sh
here=$(cd "$(dirname "$0")" && pwd)
base=$HOME/.oma/stenographer
plist=$HOME/Library/LaunchAgents/oma.stenographer.plist
running() { launchctl print "gui/$(id -u)/oma.stenographer" >/dev/null 2>&1; }
mkdir -p "$base/config" "$base/data/meetings" "$base/cache/models" "$base/program" "$HOME/Library/LaunchAgents"
: > "$base/.stenographer"
if cmp -s "$here/src/version" "$base/program/current/src/version" && running; then echo "Stenographer is up to date."; exit 0; fi
if [ -f "$HOME/.tools/recording" ]; then echo "Stenographer is left as it is: it is recording. Run up again later."; exit 75; fi
rm -rf "$base/program/current" "$base/program/Stenographer.app"
mkdir -p "$base/program/current"
cp -R "$here/up" "$here/off" "$here/check" "$here/package.json" "$here/src" "$here/speech" "$base/program/current/"
cp -R "$here/Stenographer.app" "$base/program/"
printf '#!/bin/sh\ncase $1 in check|up) exec "%s/$1" ;; esac\n' "$base/program/current" > "$base/program/stenographer"
chmod +x "$base/program/current/up" "$base/program/current/off" "$base/program/current/check" "$base/program/stenographer"
[ -f "$base/config/config.json" ] || [ -f "$base/data/setup-done" ] || echo '{ "you": "Me" }' > "$base/config/config.json"
: > "$base/cache/models/ready"
printf '  <key>ProgramArguments</key><array><string>%s</string></array>\n' "$base/program/Stenographer.app/Contents/MacOS/Stenographer" > "$plist"
echo 1 >> "$base/data/starts"
running || launchctl bootstrap "gui/$(id -u)" "$plist"
echo "Stenographer is running."
END
  put "$at/check" <<'END'
#!/bin/sh
if [ -f "$HOME/.tools/health" ]; then
  cat "$HOME/.tools/health"
  ! grep -q '^FAIL' "$HOME/.tools/health" || exit 1
  exit 3
fi
echo "ok    app running"
END
  put "$at/off" <<'END'
#!/bin/sh
base=$HOME/.oma/stenographer
if [ -f "$HOME/.tools/recording" ]; then echo "Stenographer is left as it is: it is recording."; exit 75; fi
# The job of another folder is left alone.
if grep -qF "<string>$base/program/" "$HOME/Library/LaunchAgents/oma.stenographer.plist" 2>/dev/null; then
  launchctl bootout "gui/$(id -u)/oma.stenographer" 2>/dev/null
  while launchctl print "gui/$(id -u)/oma.stenographer" >/dev/null 2>&1; do sleep 1; done
  rm -f "$HOME/Library/LaunchAgents/oma.stenographer.plist"
fi
rm -rf "$base/program"
echo "Stenographer is off. Kept: $base/config, $base/data (your meetings), $base/cache (models and logs)."
END
  (cd "$at" && find . -type f | sed 's|^\./||' | LC_ALL=C sort | while IFS= read -r one; do sha256sum "$one"; done) > "$BED/sums"
  mv "$BED/sums" "$at/SHA256SUMS"
  tar -czf "$BED/web/stenographer-$1-macos-arm64.tar.gz" -C "$BED/pack/$1" "stenographer-$1"
}

stenographer_card() { # version, or nothing for a card without it
  plugin=
  [ -z "$1" ] || plugin=", \"stenographer\": { \"version\": \"$1\", \"sum\": \"$(sha256sum "$BED/web/stenographer-$1-macos-arm64.tar.gz" | cut -d ' ' -f 1)\" }"
  put "$BED/desk/fleet/Computers/Desk.json" <<END
{ "computer": 1, "name": "Desk", "system": "${system:-macos}", "works_for": ["Own work"],
  "plugins": { "node": {}, "tools": { "packages": [], "releases": [] }$plugin } }
END
}

stenographer_mac() {
  fleet macos
  printf '#!/bin/sh\ncase $1 in -m) echo arm64 ;; -n) echo desk ;; *) echo Darwin ;; esac\n' > "$BED/tools/uname"
  printf '#!/bin/sh\necho v24.24.0\n' > "$BED/tools/node"
  printf '#!/bin/sh\n' > "$BED/tools/xcode-select"
  chmod +x "$BED/tools/uname" "$BED/tools/node" "$BED/tools/xcode-select"
  stenographer_release 0.1.0
  stenographer_release 0.2.0
  steno=$BED/desk/.oma/stenographer
}

stenographer_comes_stays_and_goes_without_losing_settings() { # case
  stenographer_mac
  system=linux stenographer_card 0.1.0
  dock up Desk
  has "waits    stenographer: Stenographer runs on a Mac alone"
  gone "$steno/program"
  stenographer_card 0.1.0
  dock up Desk
  has "stenographer: installed Stenographer 0.1.0 and started it"
  has "works    basics, node, tools, stenographer"
  there "$BED/desk/.tools/running/oma.stenographer"
  is "$(cat "$BED/desk/.tools/claude")" stenographer@stenographer-marketplace "the agent plugin"
  echo '{ "you": "Marta" }' > "$steno/config/config.json"
  echo talk > "$steno/data/meetings/first"
  before=$(all_of desk)
  dock up Desk
  same "$before" "$(all_of desk)" "the second up changed something"
  : > "$BED/desk/.tools/recording"
  stenographer_card 0.2.0
  dock up Desk
  has "waits    stenographer: On Desk a meeting is being recorded or written down"
  is "$(cat "$steno/program/current/src/version")" 0.1.0 "the program while it records"
  stenographer_card ""
  dock up Desk
  has "waits    stenographer: it has to go, and waits:"
  has "it is recording. When the meeting is over, loading-dock plan Desk, then loading-dock up Desk takes it off"
  hasnt "broken "
  dock check Desk
  has "waits    stenographer: it waits to go. The last up said:"
  has "it is recording."
  there "$steno/program/current/src/version"
  there "$steno/config/config.json"
  there "$BED/desk/.tools/running/oma.stenographer"
  rm "$BED/desk/.tools/recording"
  dock up Desk
  has "kept the settings in ~/.oma/stenographer/config-kept"
  gone "$steno/program"
  gone "$BED/desk/.oma/bin/stenographer"
  there "$steno/data/meetings/first"
  # A download that fails must not make its own settings look like those of a hand install.
  stenographer_card 0.2.0
  mv "$BED/web/stenographer-0.2.0-macos-arm64.tar.gz" "$BED/away"
  dock up Desk
  mv "$BED/away" "$BED/web/stenographer-0.2.0-macos-arm64.tar.gz"
  dock up Desk
  hasnt "installed by hand"
  has "works    basics, node, tools, stenographer"
  is "$(cat "$steno/config/config.json")" '{ "you": "Marta" }' "the settings that came back"
  printf 'FAIL  app running: run it anew\nYOU   microphone: choose it in the menu\n' > "$BED/desk/.tools/health"
  dock check Desk
  has "broken   stenographer: app running: run it anew. To mend it: stenographer check on Desk says it again. Where it names up: loading-dock up Desk"
  has "waits    stenographer: On Desk, for Stenographer, microphone: choose it in the menu"
  # A newer one that the person brought with its own "up" stays, also while something waits.
  echo 'FAIL  failed meetings: 2; see them in the window and try again' > "$BED/desk/.tools/health"
  stenographer_release 0.3.0
  HOME=$BED/desk sh "$BED/pack/0.3.0/stenographer-0.3.0/up" >/dev/null
  dock up Desk
  has "waits    stenographer: On Desk, for Stenographer, failed meetings: 2"
  is "$(cat "$steno/program/current/src/version")" 0.3.0 "the newer program"
  # One installed by hand in another folder meanwhile: ours goes all the same, and its settings are kept.
  : | put "$BED/desk/Own/program/stenographer"
  echo "<key>ProgramArguments</key><array><string>$BED/desk/Own/program/Stenographer.app/Contents/MacOS/Stenographer</string></array>" > "$BED/desk/Library/LaunchAgents/oma.stenographer.plist"
  stenographer_card ""
  dock up Desk
  has "kept the settings in"
  gone "$steno/program"
  there "$BED/desk/Library/LaunchAgents/oma.stenographer.plist"
  there "$BED/desk/Own/program/stenographer"
}

stenographer_by_hand() { # version, or none for 0.1.0
  HOME=$BED/desk sh "$BED/pack/${1:-0.1.0}/stenographer-${1:-0.1.0}/up" >/dev/null
}

# What a take-over leaves as it is: which files these are, what is in them, and how often it was started.
steno_as_it_runs() {
  (cd "$BED/desk" && find .oma/stenographer/program .oma/stenographer/config .oma/stenographer/data Library/LaunchAgents .local/bin .tools/running ! -type d -exec ls -i {} + | sort
    cat .oma/stenographer/config/* .oma/stenographer/data/starts Library/LaunchAgents/*)
}

stenographer_installed_by_hand_is_taken_over_as_it_runs() { # case
  stenographer_mac
  mkdir -p "$BED/desk/.tools" "$BED/desk/.local/bin"
  : > "$BED/desk/.tools/no-screen"
  stenographer_card 0.1.0
  dock up Desk
  has "waits    stenographer: Sign in at the screen of Desk"
  rm "$BED/desk/.tools/no-screen"
  stenographer_by_hand
  ln -s "$steno/program/stenographer" "$BED/desk/.local/bin/stenographer"
  echo '{ "you": "Marta", "recordCalls": false }' > "$steno/config/config.json"
  echo "Tallow Street" > "$steno/config/glossary.txt"
  echo talk > "$steno/data/meetings/first"
  # Python and the Finder leave these beside what was installed.
  echo cached | put "$steno/program/current/speech/__pycache__/main.pyc"
  : > "$steno/program/current/.DS_Store"
  # It was not taken over, so what goes with a plugin does not take it.
  stenographer_card ""
  dock up Desk
  has "Stenographer was installed by hand on Desk. Take it off the way it came first"
  there "$steno/program/current/src/version"
  stenographer_card 0.1.0
  : > "$BED/desk/.tools/recording"
  before=$(steno_as_it_runs)
  dock plan Desk
  has "same     service oma.stenographer, ~/.oma/stenographer/program, command ~/.local/bin/stenographer"
  hasnt "other "
  hasnt "by its own up"
  # What waits for the person is no reason to start it again.
  echo 'YOU   microphone: choose it in the menu' > "$BED/desk/.tools/health"
  dock up Desk
  has "waits    stenographer: On Desk, for Stenographer, microphone: choose it in the menu"
  has "Where it names up: loading-dock up Desk"
  rm "$BED/desk/.tools/health"
  dock up Desk
  has "works    basics, node, tools, stenographer"
  same "$before" "$(steno_as_it_runs)" "something was written anew or started again"
  there "$BED/desk/.oma/bin/stenographer"
  HOME=$BED/desk sh "$BED/desk/.local/bin/stenographer" check >/dev/null || wrong "the command of the person does not answer"
  rm "$BED/desk/.tools/recording"
  stenographer_card 0.2.0
  dock up Desk
  has "stenographer: installed Stenographer 0.2.0 and started it"
  is "$(cat "$steno/program/current/src/version")" 0.2.0 "the program after a new version"
  is "$(cat "$steno/config/config.json")" '{ "you": "Marta", "recordCalls": false }' "the settings after a new version"
  stenographer_card ""
  typed plan Desk
  has "* goes     stenographer, with"
  dock up Desk
  has "kept the settings in ~/.oma/stenographer/config-kept"
  gone "$steno/program"
  gone "$BED/desk/.tools/running/oma.stenographer"
  there "$steno/data/meetings/first"
  is "$(cat "$steno/config-kept/config.json")" '{ "you": "Marta", "recordCalls": false }' "the settings that were kept"
  stenographer_card 0.2.0
  dock up Desk
  hasnt "installed by hand"
  has "works    basics, node, tools, stenographer"
}

stenographer_in_another_folder_or_taken_off_by_hand() { # case
  stenographer_mac
  echo '#!/bin/sh' | put "$BED/desk/Own/program/stenographer"
  chmod +x "$BED/desk/Own/program/stenographer"
  mkdir -p "$BED/desk/Library/LaunchAgents"
  echo "<key>ProgramArguments</key><array><string>$BED/desk/Own/program/Stenographer.app/Contents/MacOS/Stenographer</string></array>" > "$BED/desk/Library/LaunchAgents/oma.stenographer.plist"
  stenographer_card 0.1.0
  dock up Desk
  has "works    basics, node, tools, stenographer"
  gone "$steno/program"
  gone "$BED/desk/.oma/bin/stenographer"
  stenographer_card ""
  dock up Desk
  has "What the person installed themselves stays as it is"
  there "$BED/desk/Own/program/stenographer"
  rm -r "$BED/desk/Own" "$BED/desk/Library/LaunchAgents/oma.stenographer.plist"
  # Its own "off" leaves settings and models. The line that is printed is typed as it stands.
  stenographer_by_hand
  HOME=$BED/desk sh "$steno/program/current/off" >/dev/null
  stenographer_card 0.2.0
  dock up Desk
  has "waits    stenographer: On Desk lies what a Stenographer that was installed by hand left"
  line=$(printf '%s\n' "$said" | sed -n 's/.*type there: \(.*\) (its models come again).*/\1/p' | head -n 1)
  HOME=$BED/desk sh -c "$line"
  dock up Desk
  has "works    basics, node, tools, stenographer"
  is "$(cat "$steno/config/config.json")" '{ "you": "Me" }' "the settings of the hand install"
}

# Lets the power go at each moment of an "up" that takes over and renews in one. The next one goes on where it was, and calls
# nothing left behind or installed by hand.
stenographer_older_by_hand() {
  one_agent
  stenographer_mac
  stenographer_by_hand
  echo '{ "recordCalls": false }' > "$steno/config/config.json"
  HOME=$BED/desk claude plugin marketplace add "$BED/pack/0.1.0/stenographer-0.1.0"
  HOME=$BED/desk claude plugin install stenographer@stenographer-marketplace
  stenographer_card "$1"
  typed plan Desk
}

stenographer_cut() {
  export CUT=$1
  typed up Desk
  unset CUT
  [ $ended != 0 ] || : > "$all/whole-$1"
  dock up Desk
  hasnt "by hand"
  has "works    basics, node, tools, stenographer"
  same "$whole" "$(stenographer_left)" "after a cut at $1 it is not whole"
}

# Each bed packs its own archives, so their sums are other ones.
stenographer_left() { like desk | grep -v "stenographer/settings:sum="; }

stenographer_taken_over_and_cut_goes_on() { # case
  whole=$(BED=$BED/cut-0; stenographer_older_by_hand 0.2.0; dock up Desk; stenographer_left)
  moments stenographer_older_by_hand stenographer_cut 8 0.2.0
}
