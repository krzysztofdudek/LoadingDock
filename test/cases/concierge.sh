# An invented Concierge, with an invented node and npm that bring what the real ones bring, in small.
concierge_maker() {
  mkdir -p "$BED/concierge/bin" "$BED/concierge/plugin" "$BED/concierge/.claude-plugin"
  echo '{ "name": "concierge-marketplace", "plugins": [ { "name": "concierge", "source": "./plugin" } ] }' > "$BED/concierge/.claude-plugin/marketplace.json"
  put "$BED/concierge/bin/concierge.mjs" <<'END'
data=$HOME/.oma/concierge/data
case $1 in
  status)
    if [ -f "$data/fault" ]; then echo 'concierge 0.3.0 is broken: the schedule "new-tools" has an open fault. "concierge schedules" says what happened'; exit 1
    elif grep -q elsewhere "$HOME/.oma/concierge/config/config.json" 2>/dev/null; then
      if [ -f "$HOME/.tools/heard" ]; then echo 'concierge 0.1.0 waits for you: Desk was connected and is not now, since 14:20 (it may sleep)'
      else echo 'concierge 0.1.0 waits for you: no connection to a computer with a browser is recorded here yet. On the computer with the browser, config.json names this one, "computers": { "attic": { "ssh": "<the word typed after ssh to get here>", "profiles": ["<profile>"] } }, and "concierge serve" runs there'
      fi
      exit 3
    elif [ -d "$data/local/profiles/garden" ]; then echo "concierge 0.1.0 works: 1 profile, garden"
    else echo 'concierge 0.1.0 waits for you: there is no profile yet'; exit 3
    fi ;;
  close) echo "the browser of \"$2\" is closed" ;;
esac
END
  echo '{ "name": "concierge", "version": "0.5.0" }' > "$BED/concierge/package.json"
  git -C "$BED/concierge" init -q
  git -C "$BED/concierge" add -A
  git -C "$BED/concierge" -c user.name=Maker -c user.email=maker@example.org commit -q -m first
  export GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0="url.$BED/concierge.insteadOf" GIT_CONFIG_VALUE_0=https://github.com/krzysztofdudek/Concierge
  put "$BED/tools/node" <<'END'
#!/bin/sh
case $1 in
  --version) echo v24.0.0 ;;
  */cli.js) mkdir -p "$PLAYWRIGHT_BROWSERS_PATH/chromium-1/chrome-linux64"
    echo '#!/bin/sh' > "$PLAYWRIGHT_BROWSERS_PATH/chromium-1/chrome-linux64/chrome"
    chmod +x "$PLAYWRIGHT_BROWSERS_PATH/chromium-1/chrome-linux64/chrome" ;;
  *) sh "$@" ;;
esac
END
  put "$BED/tools/npm" <<'END'
#!/bin/sh
[ ! -f "$HOME/.tools/no-npm" ] || exit 1
mkdir -p node_modules/playwright-core
: > node_modules/playwright-core/cli.js
END
  printf '#!/bin/sh\n[ ! -f "%s/no-libraries" ] || echo "libnss3.so => not found"\n' "$BED" > "$BED/tools/ldd"
  chmod +x "$BED/tools/node" "$BED/tools/npm" "$BED/tools/ldd"
  put "$BED/desk/fleet/Sets/Everyday.json" <<END
{ "plugins": { "concierge": { "version": "$(git -C "$BED/concierge" rev-parse HEAD)", "laptop": "Desk" } } }
END
}

concierge_waits_for_the_person_and_off_leaves_the_sign_ins() { # case
  fleet
  concierge_maker
  oma=$BED/desk/.oma/concierge
  dock up Desk
  has "waits    concierge: On Desk Concierge waits for you: there is no profile yet"
  there "$oma/program/browsers/chromium-1"
  gone "$oma/cache/plugin/node_modules"
  is "$(cat "$BED/desk/.tools/claude")" concierge@concierge-marketplace "the agent plugin"
  mkdir -p "$oma/data/local/profiles/garden"
  echo '{}' > "$oma/config/config.json"
  dock up Desk
  has "works    basics, node, concierge"
  before=$(all_of desk)
  dock up Desk
  same "$before" "$(all_of desk)" "the second up changed something"
  # The folder for the agent programs is made out of the program, and nobody is asked for the same twice.
  rm -rf "$oma/cache/plugin" "$oma/cache/plugin.commit"
  mv "$BED/concierge" "$BED/concierge-away"
  dock up Desk
  has "works    basics, node, concierge"
  there "$oma/cache/plugin/.claude-plugin/marketplace.json"
  gone "$oma/cache/plugin/node_modules"
  gone "$oma/cache/plugin/browsers"
  mv "$BED/concierge-away" "$BED/concierge"
  cp -R "$oma/cache/plugin" "$BED/plugin"
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Desk
  has 'closed the browser of garden'
  for one in claude codex copilot; do
    has "took concierge out of $one"
    is "$(cat "$BED/desk/.tools/$one" 2>/dev/null)" "" "what $one has after off"
  done
  has "with their sign-ins stay"
  gone "$oma/program"
  gone "$BED/desk/.oma/bin/concierge"
  there "$oma/data/local/profiles/garden"
  # Up to 0.0.17 off left it in these, and led to a folder of ours that is gone.
  mkdir -p "$oma/cache" && cp -R "$BED/plugin" "$oma/cache/plugin"
  for one in claude codex copilot; do
    HOME=$BED/desk "$one" plugin marketplace add "$oma/cache/plugin" >/dev/null
    HOME=$BED/desk "$one" plugin install concierge@concierge-marketplace >/dev/null 2>&1 || HOME=$BED/desk "$one" plugin add concierge@concierge-marketplace >/dev/null
    is "$(cat "$BED/desk/.tools/$one")" concierge@concierge-marketplace "what $one was left with"
  done
  rm -rf "$oma/cache"
  concierge_maker
  dock plan Desk
  hasnt "is there already"
  dock up Desk
  has "put config.json back"
  has "works    basics, node, concierge"
  there "$oma/config/config.json"
}

a_concierge_that_the_person_installed_stays_whole() { # case
  fleet
  concierge_maker
  put "$BED/desk/.local/bin/concierge" <<'END'
#!/bin/sh
echo "concierge 0.1.0 works: 1 profile, garden"
END
  chmod +x "$BED/desk/.local/bin/concierge"
  echo theirs | put "$BED/desk/.oma/concierge/program/browsers/chrome"
  echo '{}' | put "$BED/desk/.oma/concierge/config/config.json"
  dock plan Desk
  hasnt "Move it away"
  dock up Desk
  has "works    basics, node, concierge"
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Desk
  has "concierge: gone from here. What the person installed themselves stays as it is"
  there "$BED/desk/.oma/concierge/program/browsers/chrome"
  there "$BED/desk/.oma/concierge/config/config.json"
}

# Another tool has laid Concierge into our folder: program, a browser that runs, a profile with a sign-in, settings with hosts,
# a link as its command and a service "quill-concierge".
concierge_of_another_tool() {
  fleet
  concierge_maker
  chmod +x "$BED/concierge/bin/concierge.mjs"
  concierge_is 0.5.0 ""
  place=$BED/desk/.oma/concierge
  tools=$BED/desk/.tools
  may_card '"Attic=attic: garden"'
  mkdir -p "$place" "$tools/running" "$place/data/local/profiles/garden" "$BED/desk/.local/bin"
  git clone -q "$BED/concierge" "$place/program" 2> /dev/null
  echo signed-in > "$place/data/local/profiles/garden/Cookies"
  echo '{ "language": "pl", "computers": {"Attic": {"ssh": "attic", "profiles": ["garden"]}} }' | put "$place/config/config.json"
  ln -s "$place/program/bin/concierge.mjs" "$BED/desk/.local/bin/concierge"
  their_unit=$BED/desk/.config/systemd/user/quill-concierge.service
  printf '[Service]\nExecStart=%%h/.local/bin/concierge serve\n' | put "$their_unit"
  : > "$tools/running/quill-concierge"
  echo "4711 $place/program/browsers/chromium-1/chrome-linux64/chrome --user-data-dir=$place/data/local/profiles/garden" > "$BED/processes"
}

a_concierge_that_another_tool_laid_into_our_folder_waits() { # case
  concierge_of_another_tool
  lies=$(all_of desk)
  dock plan Desk
  has "other    ~/.oma/concierge/program"
  has "To have the one of Loading Dock, close its browsers with concierge close, disable the service that runs its concierge serve"
  hasnt "~/.oma/concierge/program  ["
  hasnt "folder ~/.oma/concierge"
  hasnt "unknown"
  is "$(all_of desk)" "$lies" "a look changed something"
  dock up Desk
  has "waits    concierge: On Desk another tool laid a Concierge into ~/.oma/concierge/program. It goes on as it is, and nothing of the card holds for it. To have the one of Loading Dock"
  hasnt "closed the browser"
  there "$tools/running/quill-concierge"
  gone "$tools/running/concierge"
  gone "$place/program.commit"
  gone "$BED/desk/.oma/bin/concierge"
  is "$(readlink "$BED/desk/.local/bin/concierge")" "$place/program/bin/concierge.mjs" "its command"
  # Without its command too.
  mv "$BED/desk/.local/bin/concierge" "$BED/link"
  dock plan Desk
  has "other    ~/.oma/concierge/program"
  mv "$BED/link" "$BED/desk/.local/bin/concierge"
  cp Sets/Everyday.json "$BED/set"
  echo '{ "plugins": {} }' > Sets/Everyday.json
  typed plan Desk
  has "* goes     concierge, of which only a note goes"
  dock up Desk
  there "$place/program/bin/concierge.mjs"
  there "$tools/running/quill-concierge"
  # As the sentence says it.
  cp "$BED/set" Sets/Everyday.json
  : > "$BED/processes"
  rm "$their_unit" "$tools/running/quill-concierge" "$BED/desk/.local/bin/concierge"
  mkdir "$BED/desk/aside"
  mv "$place/program" "$place/config" "$BED/desk/aside"
  dock plan Desk
  dock up Desk
  has "works    basics, node, concierge"
  there "$tools/running/concierge"
  is "$(cat "$place/data/local/profiles/garden/Cookies")" signed-in "the sign-in"
}

# What the versions 0.0.29 to 0.0.31 left where they had taken one over: a link to ours in the place of the other command, and
# the rows that say what went for good.
a_concierge_that_an_earlier_version_took_over_goes_on() { # case
  fleet
  concierge_maker
  place=$BED/desk/.oma/concierge
  mkdir -p "$place/data/local/profiles/garden"
  dock up Desk
  has "works    basics, node, concierge"
  link=$BED/desk/.local/bin/concierge
  mkdir -p "$BED/desk/.local/bin"
  ln -s "$BED/desk/.oma/bin/concierge" "$link"
  notes=$BED/desk/.oma/loading-dock/data/concierge
  printf 'link\t%s\n' "$link" >> "$notes/made"
  printf '%s\t%s\n' "$link" "$BED/desk/.oma/bin/concierge" >> "$notes/targets"
  printf '%s\t%s\t%s\n' file "~/.oma/concierge/program" "~/.oma/concierge/program" command "~/.local/bin/concierge" "command ~/.local/bin/concierge	lost" \
    service quill-concierge "service quill-concierge	lost" >> "$notes/taken"
  echo "4711 $place/program/browsers/chromium-1/chrome-linux64/chrome --user-data-dir=$place/data/local/profiles/garden" > "$BED/processes"
  before=$(all_of desk)
  dock up Desk
  has "works    basics, node, concierge"
  hasnt "  concierge:"
  same "$before" "$(all_of desk)" "it changed something"
  typed check Desk
  has "works    basics, node, concierge"
  # One that was cut on the way waits, so that no two serves run.
  echo service > "$notes/moving"
  dock up Desk
  has "waits    concierge: An earlier Loading Dock began to take over the Concierge of another tool on Desk"
  there "$BED/desk/.tools/running/concierge"
  rm "$notes/moving"
  dock up Desk
  has "works    basics, node, concierge"
  echo '{ "plugins": {} }' > Sets/Everyday.json
  typed plan Desk
  has "What stood there before does not come back: command ~/.local/bin/concierge, service quill-concierge"
  has "* means    concierge: closes the browser that runs"
  dock up Desk
  has "closed the browser of garden"
  has "concierge: gone. Its data stays"
  gone "$place/program"
  gone "$BED/desk/.tools/running/concierge"
  [ ! -L "$link" ] || wrong "the link is still there"
}

a_concierge_from_elsewhere_stays_and_plan_says_what_does_not_hold() { # case
  concierge_of_another_tool
  rm "$BED/desk/.local/bin/concierge"
  printf '#!/bin/sh\necho "concierge 0.5.0 works"\n' > "$BED/desk/.local/bin/concierge"
  chmod +x "$BED/desk/.local/bin/concierge"
  mv "$place/program" "$BED/desk/elsewhere"
  said_so="with the command ~/.local/bin/concierge, and stays as it is. Nothing of the card holds for it, neither hosts nor may, and Loading Dock starts no concierge serve"
  dock plan Desk
  has "$said_so"
  dock up Desk
  gone "$tools/running/concierge"
  there "$tools/running/quill-concierge"
  dock check Desk
  has "$said_so"
  has "works    basics, node, concierge"
  echo '{ "plugins": {} }' > Sets/Everyday.json
  typed plan Desk
  has "* goes     concierge, of which only a note goes: what the person installed themselves stays as it is"
  hasnt "which other computers use from here"
}

concierge_asks_for_the_libraries_only_where_the_person_sits() { # case
  fleet
  concierge_maker
  : > "$BED/no-libraries"
  swap Computers/Attic.json ', "plugins": {.*} }' ' }'
  dock up Desk
  has "waits    concierge: Type on Desk: sudo "
  has "install-deps chromium"
  dock up Attic
  has "waits    concierge: No computer with a browser has reached Attic yet. On the card of Desk, under concierge, hosts has to name it"
  hasnt "computers"
  : > "$BED/attic/.tools/heard"
  dock check Attic
  has "waits    concierge: On Attic Concierge waits for you: Desk was connected and is not now"
  gone "$BED/attic/.oma/concierge/program/browsers"
  is "$(tr -d ' \n' < "$BED/attic/.oma/concierge/config/config.json")" '{"browser":"elsewhere"}' "the config of the other computer"
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Attic
  gone "$BED/attic/.oma/concierge/config"
}

concierge_serves_the_computers_of_hosts_and_leaves_the_rest_of_its_config() { # case
  fleet
  concierge_maker
  swap Sets/Everyday.json '"laptop": "Desk"' '"laptop": "Desk", "hosts": ["Attic=attic: garden, studio"]'
  config=$BED/desk/.oma/concierge/config/config.json
  dock up Desk
  has "started concierge"
  is "$(tr -d '\n' < "$config")" '{  "computers": {"Attic": {"ssh": "attic", "profiles": ["garden", "studio"]}}}' "the config that was made"
  echo '{ "language": "pl" }' > "$config"
  dock up Desk
  is "$(cat "$config")" '{ "language": "pl", "computers": {"Attic": {"ssh": "attic", "profiles": ["garden", "studio"]}} }' "the config"
  unit=$(cat "$BED/desk/.config/systemd/user/concierge.service")
  said=$unit
  has 'bin/concierge.mjs" "serve"'
  has "KillMode=process"
  swap Sets/Everyday.json ', "hosts": \[[^]]*\]' ''
  dock up Desk
  there "$BED/desk/.config/systemd/user/concierge.service"
  is "$(cat "$config")" '{ "language": "pl" }' "the config without hosts"
  mine='{ "schedules": { "new-tools": { "profile": "garden" } }, "alarm": ["tell"] }'
  echo "$mine" > "$config"
  mkdir -p "$BED/desk/.oma/concierge/data"
  : > "$BED/desk/.oma/concierge/data/fault"
  dock up Desk
  is "$(cat "$config")" "$mine" "the schedules of the person"
  dock check Desk
  has 'broken   concierge: concierge 0.3.0 is broken: the schedule "new-tools" has an open fault'
  rm "$BED/desk/.oma/concierge/data/fault"
  echo '{ "computers": { "attic": {} } }' > "$config"
  dock up Desk
  has "and Loading Dock did not write it"
  gone "$BED/desk/.tools/running/concierge"
  dock check Desk
  has "waits    concierge: On Desk the field computers in ~/.oma/concierge/config/config.json names who may use the browser"
  echo '{ "language": "pl" }' > "$config"
  swap Sets/Everyday.json '"laptop": "Desk"' '"laptop": "Desk", "hosts": ["Attic=attic"]'
  dock up Desk
  has 'the line for Attic in the setting hosts is not written as it has to be'
  is "$(cat "$config")" '{ "language": "pl" }' "the config after a line without profiles"
  swap Sets/Everyday.json 'Attic=attic"' 'Attic=attic: *"'
  dock up Desk
  has 'the line for Attic in the setting hosts is not written as it has to be'
  swap Sets/Everyday.json '"Attic=attic: \*"' '"Attic=attic: garden", "Booth=booth: garden"'
  dock up Desk
  has "started concierge"
  # Whoever is taken out has no access any more, also when the new version does not come.
  echo second > "$BED/concierge/note"
  git -C "$BED/concierge" add -A
  git -C "$BED/concierge" -c user.name=Maker -c user.email=maker@example.org commit -q -m second
  swap Sets/Everyday.json '"version": "[0-9a-f]*"' "\"version\": \"$(git -C "$BED/concierge" rev-parse HEAD)\""
  swap Sets/Everyday.json ', "Booth=booth: garden"' ''
  : > "$BED/desk/.tools/no-npm"
  dock up Desk
  has "npm did not install"
  is "$(cat "$config")" '{ "language": "pl", "computers": {"Attic": {"ssh": "attic", "profiles": ["garden"]}} }' "the config without Booth"
  there "$BED/desk/.tools/running/concierge"
  # Nor when the Node is too old.
  swap Sets/Everyday.json 'attic: garden"' 'attic: garden", "Booth=booth: garden"'
  rm "$BED/desk/.tools/no-npm"
  dock up Desk
  has 'waits    concierge: On Desk'
  swap Sets/Everyday.json ', "Booth=booth: garden"' ''
  cp "$BED/tools/node" "$BED/node"
  swap "$BED/tools/node" v24.0.0 v18.0.0
  dock up Desk
  has "waits    concierge: It needs node first"
  is "$(cat "$config")" '{ "language": "pl", "computers": {"Attic": {"ssh": "attic", "profiles": ["garden"]}} }' "the config without Booth and with an old Node"
  cp "$BED/node" "$BED/tools/node"
  : > "$BED/desk/.tools/no-npm"
  # A line that cannot be read keeps nobody in either.
  swap Sets/Everyday.json 'attic: garden"' 'attic: "'
  dock up Desk
  has 'the line for Attic in the setting hosts is not written as it has to be'
  is "$(cat "$config")" '{ "language": "pl" }' "the config when nobody is left"
  there "$BED/desk/.tools/running/concierge"
  rm "$BED/desk/.tools/no-npm"
  swap Sets/Everyday.json ', "hosts": \[[^]]*\]' ''
  dock up Desk
  there "$BED/desk/.config/systemd/user/concierge.service"
  # Nor does a config.json that nobody can read: the service ends until it is mended, and then nobody is let in again.
  swap Sets/Everyday.json '"laptop": "Desk"' '"laptop": "Desk", "hosts": ["Attic=attic: garden"]'
  dock up Desk
  has "works"
  cp "$config" "$BED/whole.json"
  # "plan" looks twice at what somebody changed, to take access and to set up, and says it once.
  swap "$config" '"ssh": "attic"' '"ssh": "other"'
  cp Sets/Everyday.json "$BED/whole.card"
  swap Sets/Everyday.json 'attic: garden"' 'attic: garden, studio"'
  typed plan Desk
  is "$(printf '%s\n' "$said" | grep -c 'other  *field computers')" 1 "how often the changed field is named"
  is "$(printf '%s\n' "$said" | grep -c 'its value is not shown')" 1 "how often its difference is told"
  cp "$BED/whole.json" "$config"
  cp "$BED/whole.card" Sets/Everyday.json
  swap "$config" '"pl",' '"pl",,'
  # With the same card nobody has to go, so it runs on.
  dock up Desk
  has "config.json cannot be read, so nothing in it was changed"
  there "$BED/desk/.tools/running/concierge"
  swap Sets/Everyday.json ', "hosts": \[[^]]*\]' ''
  cp "$BED/tools/node" "$BED/node"
  swap "$BED/tools/node" v24.0.0 v18.0.0
  dock up Desk
  has "so concierge serve does not run until the file is mended"
  gone "$BED/desk/.tools/running/concierge"
  cp "$BED/node" "$BED/tools/node"
  dock up Desk
  has "config.json cannot be read"
  gone "$BED/desk/.tools/running/concierge"
  cp "$BED/whole.json" "$config"
  dock up Desk
  is "$(cat "$config")" '{ "language": "pl" }' "the mended config"
  there "$BED/desk/.tools/running/concierge"
}

# Concierge as "$1", and its commit on the card. The setting may is what stands behind it, as JSON, or nothing.
concierge_is() {
  echo "{ \"name\": \"concierge\", \"version\": \"$1\" }" > "$BED/concierge/package.json"
  git -C "$BED/concierge" add -A
  git -C "$BED/concierge" -c user.name=Maker -c user.email=maker@example.org commit -q --allow-empty -m "$1"
  may_card "$2" "${3:-}"
}

may_card() { # hosts, may
  setting=
  [ -z "${2:-}" ] || setting=", \"may\": [$2]"
  put "$BED/desk/fleet/Sets/Everyday.json" <<END
{ "plugins": { "concierge": { "version": "$(git -C "$BED/concierge" rev-parse HEAD)", "laptop": "Desk", "hosts": [$1]$setting } } }
END
}

may_bed() {
  fleet
  concierge_maker
  config=$BED/desk/.oma/concierge/config/config.json
  running=$BED/desk/.tools/running/concierge
  attic='"Attic": {"ssh": "attic", "profiles": ["garden"]}'
  booth='"Booth": {"ssh": "booth", "profiles": ["garden"]}'
  both='"Attic=attic: garden", "Booth=booth: garden"'
  limit='{"sites": ["https://garden.example", "https://*.files.example"], "scripts": {"new-tools": ["days"], "read-list": []}}'
  narrow='{"scripts": {}}'
  limited="${booth%\}}, \"may\": $limit}"
}

# An entry of the setting may, as it stands on a card.
as_text() { printf '"%s"' "$(printf '%s' "$1" | sed 's/[\\"]/\\&/g')"; }

computers_are() { is "$(tr -d ' \n' < "$config")" "$(printf '%s' "{\"computers\":{$1}}" | tr -d ' ')" "$2"; }

concierge_writes_may_as_it_is_and_each_change_needs_a_yes() { # case
  may_bed
  may_card "$both" "$(as_text "Booth=$limit")"
  dock plan Desk
  has '* opens    concierge: may is "Booth={"sites": ["https://garden.example"'
  dock up Desk
  computers_are "$attic, $limited" "the config with a may"
  before=$(all_of desk)
  dock up Desk
  same "$before" "$(all_of desk)" "the second up changed something"
  # A narrower one holds also when nothing else goes on.
  may_card "$both" "$(as_text "Booth=$narrow")"
  typed up Desk
  has '* opens    concierge: may: before "Booth={"sites"'
  computers_are "$attic, $limited" "the config before a yes"
  cp "$BED/tools/node" "$BED/node"
  swap "$BED/tools/node" v24.0.0 v18.0.0
  dock up Desk
  has "It needs node first"
  computers_are "$attic, ${booth%\}}, \"may\": $narrow}" "the narrower config with an old Node"
  cp "$BED/node" "$BED/tools/node"
  # The end of one opens, and the plan says whose.
  may_card "$both"
  dock plan Desk
  has "* opens    concierge: may: before"
  has "after nothing"
  has "Booth without a may, so it may ask all that its profiles show"
  dock up Desk
  computers_are "$attic, $booth" "the config without a may"
  may_card '"Attic=attic: garden"'
  dock up Desk
  computers_are "$attic" "the config without Booth"
}

concierge_lets_nobody_in_whose_may_is_wrong() { # case
  may_bed
  may_card "$both"
  dock up Desk
  computers_are "$attic, $booth" "the config before"
  may_card "$both" "$(as_text 'Booth={"sites": ["garden.example"]}')"
  dock up Desk
  has "Concierge would not take what the setting may says for Booth, so Booth does not get in"
  computers_are "$attic" "the config with a site that is none"
  may_card "$both" "$(as_text "Booth=$limit"), $(as_text "Booth=$limit")"
  dock up Desk
  has "the setting may names Booth twice"
  computers_are "$attic" "the config with two for Booth"
  # Whose it is nobody can tell, so only who has one of their own gets in.
  may_card "$both" "$(as_text "Attic=$narrow"), $(as_text "Both=$limit")"
  dock up Desk
  has "the setting may names Both, and hosts does not"
  computers_are "${attic%\}}, \"may\": $narrow}" "the config with one for nobody"
  may_card "$both" "$(as_text "$limit")"
  dock up Desk
  has "does not begin with the name of a computer"
  gone "$config"
}

# What a may lets in, asked of the script alone.
let_in_by() {
  (COMPUTER=Desk laptop=Desk hosts='Booth=booth: garden' may=Booth=$1 LOOK= OMA=$BED/oma CACHE=$BED WORK=$BED ANSWER=$BED/answer TOOLS=$here/programs
    read_helpers
    . "$here/Plugins/concierge/linux.sh"
    who_may_ask
    printf '%s\n' "$allowed")
}

concierge_takes_no_may_that_would_be_refused() { # case
  while IFS= read -r one; do is "$(let_in_by "$one")" "" "who gets in with $one"; done <<'END'
{"sites": ["https://garden.example"]
everything
[]

{"site": ["https://garden.example"]}
{"sites": "https://garden.example"}
{"sites": ["garden.example"]}
{"sites": ["https://garden.example/path"]}
{"sites": ["https://marta@garden.example"]}
{"sites": ["https://garden.example" "https://attic.example"]}
{"sites": ["*"]}
{"sites": ["https://*"]}
{"sites": ["https://*.example"]}
{"sites": ["https://*.co.uk"]}
{"sites": ["https://*.192.0.2.7"]}
{"sites": ["https://192.0.2.777"]}
{"sites": ["https://garden.example:65536"]}
{"sites": ["https://garden.exampleó"]}
{"sites": null}
{"sites": [], "sites": ["https://garden.example"]}
{"scripts": ["new-tools"]}
{"scripts": {"new-tools": "days"}}
{"scripts": {"a/b": []}}
{"scripts": {"..": []}}
{"scripts": {"new-tools": ["--days"]}}
{"scripts": {"new-tools": ["days", "out"]}}
END
  while IFS= read -r one; do is "$(let_in_by "$one")" "\"Booth\": {\"ssh\": \"booth\", \"profiles\": [\"garden\"], \"may\": $one}" "who gets in with $one"; done <<'END'
{}
{"scripts": {}}
{"sites": []}
{"sites":["https://garden.example/","https://*.files.example"]}
{"sites": ["https://192.0.2.7:65535"]}
{"scripts": {"new tools": ["days", "out-of"], "read-list": []}, "sites": ["http://garden.example:8080"]}
END
}

braces_with_nobody_in_them_let_nobody_in() { # case
  said=$(settings_by concierge '"laptop": "Desk", "hosts": ["Attic=attic: garden"], "may": {}')
  has "concierge has an empty { } as may, which could mean nobody or no limit. Write [] for none of it, or a name with what it gets"
}

an_entry_of_a_list_is_one_text() { # case
  may_bed
  may_card "$both"
  dock up Desk
  for one in '{"Booth": {"scripts": {}}}' '["Booth={}"]' '"Attic={}", {"Booth": {}}'; do
    may_card "$both" "$one"
    for word in plan up; do
      typed $word Desk
      has "of may stands in { } or [ ]. Each entry of that list has to be one text or number"
    done
    computers_are "$attic, $booth" "the config with $one"
  done
  for one in '""' '"  "' '"Attic={}", ""'; do
    may_card "$both" "$one"
    for word in plan up; do
      typed $word Desk
      has "of may is empty. Write what it should say, or take it out. An empty list is []"
    done
    computers_are "$attic, $booth" "the config with $one"
  done
  may_card "$both"
  swap Sets/Everyday.json '"laptop"' '"may": "", "laptop"'
  for word in plan up; do
    typed $word Desk
    has "concierge takes a list as may, and an empty text stands there"
  done
  computers_are "$attic, $booth" "the config with an empty text"
  swap Sets/Everyday.json '"may": ""' '"may": []'
  dock up Desk
  hasnt "takes a list"
  computers_are "$attic, $booth" "the config with an empty list"
  put Computers/Desk.json <<'END'
{ "computer": 1, "name": "Desk", "system": "linux", "plugins": { "git-guard": { "words": ["velvet", ["tallow"]] } } }
END
  typed plan Desk
  has "git-guard: entry 2 of words stands in { } or [ ]"
}

concierge_lets_nobody_in_by_a_may_that_names_nobody() { # case
  may_bed
  may_card "$both"
  dock up Desk
  # The first = of these stands inside an address, and is not to be read outside of plan.
  for one in 'Booth {"sites": ["https://garden.example/?a=b"]}' '"https://garden.example/?a=b"'; do
    may_card "$both" "$(as_text "$one")"
    typed plan Desk
    printf '%s\n' "$said" | grep -v '^\* opens\|^ *after\|^ *before' > "$BED/plan"
    typed up Desk
    said="$said$(cat "$BED/plan")"
    has "does not begin with the name of a computer and ="
    hasnt garden.example
    ! grep -q Booth "$config" 2>/dev/null || wrong "Booth is in with $one"
  done
  # A sign that JSON does not take would shut out Attic too.
  may_card "$both" '"Booth={\"scripts\": {\"new\u0007tools\": []}}"'
  dock up Desk
  has "Concierge would not take what the setting may says for Booth"
  computers_are "$attic" "the config with a bell in the name of a script"
  may_card '"Attic=attic: garden", "Bo\u0007oth=booth: garden"'
  dock up Desk
  has 'a line in the setting hosts is not written as it has to be'
  computers_are "$attic" "the config with a bell in the name of a computer"
}

concierge_ends_where_a_field_stands_twice() { # case
  may_bed
  may_card "$both" "$(as_text "Booth=$limit")"
  for twice in "\"computers\": {$attic, $limited}, \"computers\": {$attic, $booth}" "\"computers\": {$attic, $limited}, \"comp\\u0075ters\": {$attic, $booth}"; do
    rm -f "$config"
    dock up Desk
    there "$running"
    printf '{%s}\n' "$twice" > "$config"
    before=$(cat "$config")
    dock up Desk
    has "has a field twice, or text where a field with others in it belongs"
    has "so concierge serve does not run until the file is mended"
    gone "$running"
    may_card "$both" "$(as_text "Booth=$narrow")"
    typed plan Desk
    has "config.json, which cannot be read"
    typed up Desk
    has "has a field twice"
    is "$(cat "$config")" "$before" "the config of the person"
    gone "$running"
    may_card "$both" "$(as_text "Booth=$limit")"
  done
}

concierge_asks_again_for_a_may_after_an_up_that_was_cut() { # case
  may_bed
  may_card "$both" "$(as_text "Booth=$limit")"
  dock up Desk
  may_card "$both" "$(as_text "Booth=$narrow")"
  cp "$BED/tools/node" "$BED/node"
  swap "$BED/tools/node" v24.0.0 v18.0.0
  dock up Desk
  has "It needs node first"
  computers_are "$attic, ${booth%\}}, \"may\": $narrow}" "the narrower config"
  cp "$BED/node" "$BED/tools/node"
  # Back to the one from before is wider than what holds now.
  may_card "$both" "$(as_text "Booth=$limit")"
  typed up Desk
  has '* opens    concierge: may: before "Booth={"scripts": {}}"'
  computers_are "$attic, ${booth%\}}, \"may\": $narrow}" "the config before a yes"
  dock up Desk
  computers_are "$attic, $limited" "the config after a yes"
  gone "$BED/desk/.oma/loading-dock/data/concierge/applied"
  typed plan Desk
  hasnt "* opens"
}

concierge_names_who_is_without_a_limit() { # case
  may_bed
  free="without a may, so it may ask all that its profiles show"
  may_card "$both" "$(as_text "Booth=$limit")"
  dock plan Desk
  has "Attic $free"
  hasnt "Booth $free"
  dock up Desk
  computers_are "$attic, $limited" "the config of the set"
  # The may of the card stands in place of the whole one of the set.
  put Computers/Desk.json <<'END'
{ "computer": 1, "name": "Desk", "system": "linux", "sets": ["Everyday"], "plugins": { "concierge": { "may": [] } } }
END
  dock plan Desk
  has "* opens    concierge: may: before"
  has "Attic $free"
  has "Booth $free"
  dock up Desk
  computers_are "$attic, $booth" "the config of the card"
}

concierge_says_no_address_outside_of_plan() { # case
  may_bed
  for one in 'Booth https://garden.example/?a=b' 'Booth {\"a\"=b' 'https://garden.example'; do
    may_card "\"Attic=attic: garden\", \"$one\""
    typed plan Desk
    printf '%s\n' "$said" | grep -v '^\* opens\|^ *after\|^ *before' > "$BED/plan"
    typed up Desk
    said="$said$(cat "$BED/plan")"
    has "a line in the setting hosts is not written as it has to be"
    hasnt garden.example
  done
  may_card "$both" "$(as_text 'https://garden.example/?a=b')"
  dock up Desk
  has "does not begin with the name of a computer and ="
  hasnt garden.example
}

concierge_lets_one_computer_in_by_one_name() { # case
  may_bed
  shed='"Attic=attic: garden", "Booth=booth: garden", "Shed=booth: studio"'
  may_card "$shed" "$(as_text "Booth=$limit")"
  typed plan Desk
  has "the setting hosts gives Booth and Shed the same computer after ssh"
  typed up Desk
  has "the setting hosts gives Booth and Shed the same computer after ssh, and not each of them has a may, so none of them gets in"
  computers_are "$attic" "the config with one computer by two names"
  may_card "$shed" "$(as_text "Booth=$limit"), $(as_text "Shed=$narrow")"
  dock up Desk
  hasnt "same computer"
  computers_are "$attic, $limited, \"Shed\": {\"ssh\": \"booth\", \"profiles\": [\"studio\"], \"may\": $narrow}" "the config with a may for each name"
  # The user before it makes no other computer of it.
  may_card '"Attic=attic: garden", "Booth=booth: garden", "Shed=marta@Booth: studio"' "$(as_text "Booth=$limit")"
  dock up Desk
  has "gives Booth and Shed the same computer after ssh"
  computers_are "$attic" "the config with one computer by two users"
  # Nor does the dot at the end of a whole name.
  may_card '"Attic=attic: garden", "Booth=booth: garden", "Shed=booth.: studio"' "$(as_text "Booth=$limit")"
  dock up Desk
  has "gives Booth and Shed the same computer after ssh"
  computers_are "$attic" "the config with one computer with and without a dot"
}

concierge_ends_where_a_field_by_hand_lets_in_whom_the_card_limits() { # case
  may_bed
  # The may taken out by hand.
  may_card "$both" "$(as_text "Booth=$limit")"
  dock up Desk
  there "$running"
  echo "{\"computers\": {$attic, $booth}}" > "$config"
  # The card is the same, so it is "check" that tells of it before "up".
  typed check Desk
  has "somebody has changed the field computers"
  ends_for_booth same
  # Changed by hand, and then the card limits.
  rm "$config"
  may_card "$both"
  dock up Desk
  there "$running"
  echo "{\"computers\": {${attic%]\}}, \"studio\"]}, $booth}}" > "$config"
  may_card "$both" "$(as_text "Booth=$limit")"
  ends_for_booth
  # Written by hand while hosts was empty.
  rm "$config"
  may_card ''
  dock up Desk
  there "$running"
  echo "{\"computers\": {$booth}}" > "$config"
  may_card "$both" "$(as_text "Booth=$limit")"
  ends_for_booth
  # By another name nobody can tell who it is.
  echo "{\"computers\": {\"booth\": {\"ssh\": \"booth\", \"profiles\": [\"garden\"]}}}" > "$config"
  dock up Desk
  has "is not what hosts and may on the card say"
  gone "$running"
  # A further key of the same length is not the same.
  other=$(printf '%s' "$limited" | sed 's/"may": {/"mai": {/')
  echo "{\"computers\": {$other, $attic}}" > "$config"
  dock up Desk
  has "lets Booth in without the may that the card gives"
  gone "$running"
  # Nor one that nobody can read any more.
  rm "$config"
  dock up Desk
  there "$running"
  computers_are "$attic, $limited" "the config that was written anew"
}

ends_for_booth() {
  before=$(cat "$config")
  dock plan Desk
  if [ -z "${1:-}" ]; then
    has "lets Booth in without the may that the card gives, and Loading Dock did not write it so"
    has "Until then concierge serve does not run"
  fi
  there "$running"
  typed up Desk
  has "waits    concierge: On Desk the field computers in ~/.oma/concierge/config/config.json lets Booth in without the may that the card gives"
  is "$(cat "$config")" "$before" "the field of the person"
  gone "$running"
}

concierge_says_that_may_does_not_reach_one_installed_by_hand() { # case
  may_bed
  put "$BED/desk/.local/bin/concierge" <<'END'
#!/bin/sh
echo "concierge $(cat "$HOME/.tools/version") works: 1 profile, garden"
END
  chmod +x "$BED/desk/.local/bin/concierge"
  echo 0.5.0 | put "$BED/desk/.tools/version"
  echo "{\"computers\": {$attic, $booth}}" | put "$config"
  may_card "$both" "$(as_text "Booth=$limit")"
  dock plan Desk
  has "Concierge was installed by hand, so Loading Dock does not apply may for Booth"
  for word in up check; do
    typed $word Desk
    has "waits    concierge: On Desk Concierge was installed by hand, so Loading Dock does not apply may for Booth"
    hasnt garden.example
  done
  echo "{\"computers\": {$attic, $limited}}" > "$config"
  typed check Desk
  has "works    basics, node, concierge"
  echo 0.4.2 > "$BED/desk/.tools/version"
  typed check Desk
  has "does not apply may for Booth"
}

concierge_holds_back_a_limit_until_its_own_serve_runs() { # case
  may_bed
  # Another serve, on no list, may read the file from the first moment on.
  : | put "$BED/desk/.tools/no-npm"
  may_card "$both" "$(as_text "Booth=$limit")"
  dock up Desk
  has "npm did not install"
  computers_are "$attic" "the config before the first start"
  rm "$BED/desk/.tools/no-npm"
  dock up Desk
  computers_are "$attic, $limited" "the config after it"
  # A step back forgets what the newer one knew, also where it does not come to its end.
  concierge_is 0.4.2 "$both"
  : > "$BED/desk/.tools/no-npm"
  dock up Desk
  gone "$BED/desk/.oma/concierge/cache/knows-may"
  computers_are "$attic, $booth" "the config of the old one"
  concierge_is 0.5.0 "$both" "$(as_text "Booth=$limit")"
  for word in first second; do
    dock up Desk
    has "npm did not install"
    computers_are "$attic" "the config at the $word up after a step back"
  done
  rm "$BED/desk/.tools/no-npm"
  dock up Desk
  computers_are "$attic, $limited" "the config after the way back"
  # Where our own does not run, it may be another one that reads the file.
  rm "$running"
  : > "$BED/desk/.tools/no-npm"
  concierge_is 0.5.1 "$both" "$(as_text "Booth=$limit")"
  dock up Desk
  computers_are "$attic" "the config while our own does not run"
  rm "$BED/desk/.tools/no-npm"
  dock up Desk
  computers_are "$attic, $limited" "the config when it runs again"
}

concierge_waits_after_off_before_what_somebody_wrote() { # case
  may_bed
  may_card "$both" "$(as_text "Booth=$limit")"
  dock up Desk
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Desk
  gone "$config"
  echo "{\"computers\": {$booth}}" | put "$BED/desk/.oma/concierge/data/config.json"
  may_card "$both" "$(as_text "Booth=$limit")"
  dock up Desk
  has "lets Booth in without the may that the card gives"
  has "Until then Loading Dock starts no concierge serve"
  computers_are "$booth" "the field of the person"
  gone "$running"
  rm "$config"
  dock up Desk
  computers_are "$attic, $limited" "the config after off and back"
  there "$running"
}

signs_but_of_node() { printf '%s\n' "$said" | grep -v ' node ' | grep '\[[0-9a-f]\{6\}\]$'; }

concierge_waits_before_a_may_that_somebody_wrote() { # case
  may_bed
  may_card "$both"
  dock up Desk
  echo "{ \"alarm\": [\"tell\"], \"computers\": {$attic, $limited} }" > "$config"
  before=$(cat "$config")
  may_card "$both, \"Shed=shed: garden\""
  dock plan Desk
  has "says with may what Booth may ask"
  hasnt garden.example
  # The only sign is that of the node.
  [ -z "$(signs_but_of_node)" ] || wrong "a yes is offered: $(signs_but_of_node)"
  dock up Desk
  has "waits    concierge: On Desk the field computers"
  hasnt garden.example
  is "$(cat "$config")" "$before" "the config of the person"
  may_card "$both" "$(as_text "Booth=$narrow")"
  dock up Desk
  has "says with may what Booth may ask"
  is "$(cat "$config")" "$before" "the config of the person when the card has another one"
  # The same in another order is the same.
  turned="{ \"alarm\": [\"tell\"], \"computers\": {\"Booth\": {\"may\": $limit, \"profiles\": [\"garden\"], \"ssh\": \"booth\"}, $attic} }"
  gone "$running"
  rm "$config"
  may_card "$both" "$(as_text "Booth=$limit")"
  dock up Desk
  there "$running"
  echo "$turned" > "$config"
  dock up Desk
  hasnt "says with may"
  is "$(cat "$config")" "$turned" "the config that says the same"
  there "$running"
  before=$(all_of desk)
  dock up Desk
  same "$before" "$(all_of desk)" "the second up changed something"
  # Without hosts nobody is named, and the service ends.
  may_card ''
  dock up Desk
  is "$(tr -d ' ' < "$config")" '{"alarm":["tell"]}' "the config without hosts"
  echo "$turned" > "$config"
  dock up Desk
  has 'and copy what stands there behind "may" into the setting may'
  is "$(cat "$config")" "$turned" "the config of the person without hosts"
  gone "$running"
}

concierge_from_before_may_never_serves_one() { # case
  may_bed
  concierge_is 0.4.2 "$both"
  dock up Desk
  computers_are "$attic, $booth" "the config of the old one"
  # An old one that the card asks for gets nobody with a may.
  may_card "$both" "$(as_text "Booth=$limit")"
  dock up Desk
  has "the setting may needs Concierge 0.5.0 or newer"
  computers_are "$attic" "the config with a may and an old version"
  there "$running"
  # Neither does one that goes on because the new one did not come.
  concierge_is 0.5.0 "$both" "$(as_text "Booth=$limit")"
  mv "$BED/concierge" "$BED/concierge-away"
  dock up Desk
  computers_are "$attic" "the config without a network"
  there "$running"
  mv "$BED/concierge-away" "$BED/concierge"
  : > "$BED/desk/.tools/no-npm"
  dock up Desk
  has "Booth may ask nothing until a concierge serve that knows may has started"
  has "npm did not install"
  computers_are "$attic" "the config without npm"
  rm "$BED/desk/.tools/no-npm"
  dock up Desk
  computers_are "$attic, $limited" "the config of the new one"
  # From there on a newer one that does not come shuts nobody out.
  concierge_is 0.6.0 "$both" "$(as_text "Booth=$limit")"
  : > "$BED/desk/.tools/no-npm"
  dock up Desk
  has "npm did not install"
  computers_are "$attic, $limited" "the config while 0.6.0 does not come"
  rm "$BED/desk/.tools/no-npm"
  concierge_is 0.4.2 "$both" "$(as_text "Booth=$limit")"
  dock up Desk
  has "the setting may needs Concierge 0.5.0 or newer"
  is "$(sed -n 's/.*"version": "\([^"]*\)".*/\1/p' "$BED/desk/.oma/concierge/program/package.json")" 0.6.0 "the version that stays"
  computers_are "$attic, $limited" "the config while an older one is asked for"
}

concierge_ends_an_old_serve_before_a_may_that_somebody_wrote() { # case
  may_bed
  concierge_is 0.4.2 "$both"
  dock up Desk
  there "$running"
  echo "{ \"computers\": {$attic, $limited} }" > "$config"
  concierge_is 0.5.0 "$both"
  dock up Desk
  has "Until then concierge serve does not run"
  gone "$running"
  may_card "$both" "$(as_text "Booth=$limit")"
  dock up Desk
  there "$running"
  computers_are "$attic, $limited" "the config that was the same"
}

# At each moment an old serve that runs reads nobody with a may, and nobody whose may the card has as open to all.
a_cut_while_concierge_learns_may_opens_to_nobody() { # case
  moments before_may cut_may 12
}

before_may() {
  one_agent
  # No agent program at all: their moments say nothing of who gets in.
  rm "$BED/tools/claude"
  may_bed
  concierge_is 0.4.2 "$both"
  dock up Desk
  notes_what_serves
  concierge_is 0.5.0 "$both" "$(as_text "Booth=$limit")"
  typed plan Desk
}

# Each start says which program it is that runs.
notes_what_serves() {
  put "$BED/tools/systemctl.d" < "$BED/tools/systemctl"
  cat > "$BED/tools/systemctl" <<'END'
#!/bin/sh
sh "$BED/tools/systemctl.d" "$@" || exit
case $* in *restart*concierge*) cp "$HOME/.oma/concierge/program/package.json" "$HOME/.tools/serves" ;; esac
END
  chmod +x "$BED/tools/systemctl"
  cp "$BED/desk/.oma/concierge/program/package.json" "$BED/desk/.tools/serves"
}

cut_may() {
  export CUT=$1
  typed up Desk
  unset CUT
  [ $ended != 0 ] || : > "$all/whole-$1"
  # Before the first change of the config Booth stands there as it did.
  if [ -f "$running" ] && grep -q 0.4.2 "$BED/desk/.tools/serves" && grep -q '"may"' "$config"; then wrong "after a cut at $1 an old serve reads a may"; fi
  dock up Desk
  is "$ended" 0 "the end of up after a cut at $1"
  computers_are "$attic, $limited" "the config after a cut at $1"
  grep -q 0.5.0 "$BED/desk/.tools/serves" || wrong "after a cut at $1 the old serve goes on"
}

concierge_says_without_sites_that_a_computer_may_ask_nothing() { # case
  fleet
  concierge_maker
  swap Computers/Attic.json ', "plugins": {.*} }' ' }'
  put "$BED/concierge/bin/concierge.mjs" <<'END'
[ ! -f "$HOME/.tools/shut" ] || { echo 'concierge 0.5.0 is broken: the computer with the browser lets this one ask nothing, its entry in config.json there is broken: its "may": "sites" holds "garden.example/all", which is no site'; exit 1; }
echo 'concierge 0.5.0 works: Desk answers; this computer may use: garden; it may: look, requests, check and ask on https://garden.example; run no script'
END
  concierge_is 0.5.0
  dock up Attic
  has "works    basics, node, concierge"
  hasnt garden.example
  : > "$BED/attic/.tools/shut"
  dock check Attic
  has "On Desk Concierge lets Attic ask nothing"
  hasnt garden.example
  put "$BED/concierge/bin/concierge.mjs" <<'END'
echo 'concierge 0.5.0 is broken: the computer "Booth" may ask nothing, its entry is broken: its "may": "sites" holds "garden.example/all", which is no site'
exit 1
END
  concierge_is 0.5.0 '"Booth=booth: garden"'
  dock up Desk
  has "On Desk Concierge lets Booth ask nothing"
  hasnt garden.example
}

# --- a computer of hosts that is a virtual machine of this one ----------------------------------------------------------

# Booth is a machine of OrbStack on Desk ("orbstack" in virtual-machines.sh).
inside_bed() {
  may_bed
  orbstack
  mkdir -p "$BED/desk/.oma/concierge/data/local/profiles/garden"
  inside='"Attic=attic: garden", "Booth=booth@orb: garden"'
  look_line=". '$BED/desk/.oma/loading-dock/data/concierge/machines.sh' && _is_there '"
  looked="\"Booth\": {\"ssh\": \"booth@orb\", \"profiles\": [\"garden\"], \"there\": [\"/bin/sh\", \"-c\", \"${look_line}booth@orb'\"]}"
}

# What the service would run, with nothing of this session but the home and the path. A "there" is a list of three words.
says_there() {
  ran=$(sed -n "s|.*\"/bin/sh\", \"-c\", \"\(.*$1'\)\"\].*|\1|p" "$config")
  [ -n "$ran" ] || wrong "there is no command for $1"
  (cd / && env -i HOME="$BED/desk" PATH="$PATH" BED="$BED" LOADING_DOCK_ROOT="$LOADING_DOCK_ROOT" TMPDIR="$BED/tmp" /bin/sh -c "$ran" > "$BED/there-said" 2>&1)
}

concierge_looks_whether_a_machine_runs_before_it_connects() { # case
  inside_bed
  concierge_is 0.6.0 "$inside"
  dock up Desk
  has "works    basics, node, concierge"
  computers_are "$attic, $looked" "the config with a machine"
  never_woken up
  ! says_there booth@orb || wrong "it is there while OrbStack is off"
  is "$(cat "$BED/there-said")" "" "what the look says"
  never_woken there
  orbstack_on stopped
  ! says_there booth@orb || wrong "it is there while it is stopped"
  is "$(grep -c -e woke -e booth "$BED/calls")" 0 "the calls that lead to a machine that is off"
  orbstack_on running
  says_there booth@orb || wrong "it is not there while it runs"
  # Whether it runs or not, the next "up" writes the same.
  before=$(all_of desk)
  dock up Desk
  same "$before" "$(all_of desk)" "the second up changed something"
  orbstack_off
  dock check Desk
  has "works    basics, node, concierge"
  # Two ways that do not show it, and a limit beside it.
  may_card '"Attic=attic: garden", "Booth=boothalias: garden", "Shed=jumps: garden"' "$(as_text "Booth=$narrow")"
  dock up Desk
  is "$(grep -o '"there"' "$config" | wc -l | tr -d ' ')" 2 "how many have a look"
  ! says_there boothalias || wrong "the alias is there while OrbStack is off"
  never_woken "an alias"
  orbstack_on running
  says_there boothalias || wrong "the alias is not there while it runs"
  # Off takes the entry and the service, and nothing is left that asks.
  orbstack_off
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Desk
  gone "$running"
  gone "$BED/desk/.oma/loading-dock/data/concierge"
  never_woken off
}

# Loading Dock notes why it did not go on, and that is no change of the computer.
all_but_notes() { all_of desk | grep -v '\./\.oma/loading-dock'; }

concierge_from_before_there_never_gets_a_machine() { # case
  inside_bed
  concierge_is 0.5.0 '"Attic=attic: garden"'
  dock up Desk
  computers_are "$attic" "the config of the old one"
  before=$(all_but_notes)
  may_card "$inside"
  refused="hosts names Booth in a virtual machine of Desk, and the Concierge 0.5.0 that version names would start it while it is off. To mend it: take version off the card, or name a commit of Concierge 0.6.0 or newer"
  typed plan Desk
  has "$refused"
  typed up Desk
  has "broken   concierge: $refused"
  same "$before" "$(all_but_notes)" "an up that was refused changed something"
  there "$running"
  typed check Desk
  has "$refused"
  concierge_is 0.6.0 "$inside"
  dock up Desk
  computers_are "$attic, $looked" "the config of the new one"
  # Neither on the way back, until the machine is off the card.
  before=$(all_but_notes)
  concierge_is 0.5.0 "$inside"
  dock up Desk
  has "$refused"
  same "$before" "$(all_but_notes)" "the way back changed something"
  may_card '"Attic=attic: garden"'
  dock up Desk
  has "works    basics, node, concierge"
  computers_are "$attic" "the config of the old one again"
  gone "$BED/desk/.oma/concierge/cache/knows-there"
  # New on a computer, it is refused as well.
  may_card "$inside"
  rm -r "$BED/desk/.oma/concierge" "$BED/desk/.oma/bin/concierge" "$BED/desk/.config/systemd/user/concierge.service" "$BED/desk/.oma/loading-dock/data" "$running"
  dock up Desk
  has "$refused"
  gone "$config"
  never_woken "an older version"
}

concierge_shuts_out_who_is_off_the_card_before_it_refuses_a_version() { # case
  inside_bed
  shed='"Shed": {"ssh": "shed", "profiles": ["garden"], "may": '
  concierge_is 0.5.0 '"Attic=attic: garden", "Shed=shed: garden"' "\"Attic={}\", $(as_text "Shed=$limit")"
  dock up Desk
  has "works    basics, node, concierge"
  is "$(grep -c '"attic"' "$config")" 1 "Attic before it is off the card"
  refused="the Concierge 0.5.0 that version names would start it while it is off"
  may_card '"Shed=shed: garden", "Booth=booth@orb: garden"' "\"Booth={}\", $(as_text "Shed=$limit")"
  dock up Desk
  has "$refused"
  computers_are "$shed$limit}" "the config without Attic"
  may_card '"Shed=shed: garden", "Booth=booth@orb: garden"' "\"Booth={}\", $(as_text "Shed=$narrow")"
  dock up Desk
  has "$refused"
  computers_are "$shed$narrow}" "the config with a narrower may"
  there "$running"
  may_card '"Booth=booth@orb: garden"'
  dock up Desk
  has "$refused"
  ! grep -q 'shed\|booth' "$config" || wrong "somebody is still in the config"
  never_woken "an older version"
}

concierge_says_when_what_looks_is_gone() { # case
  inside_bed
  concierge_is 0.6.0 "$inside"
  dock up Desk
  dock check Desk
  has "works    basics, node, concierge"
  rm "$BED/desk/.oma/loading-dock/data/concierge/machines.sh"
  dock check Desk
  has "broken   concierge: what looks whether Booth runs is gone, so Booth is not connected. To mend it: loading-dock up Desk"
  hasnt "whether Attic runs"
  gone "$BED/desk/.oma/loading-dock/data/concierge/machines.sh"
  dock up Desk
  dock check Desk
  has "works    basics, node, concierge"
  never_woken "a look that is gone"
}

concierge_takes_a_machine_from_a_serve_that_does_not_look() { # case
  inside_bed
  # An alias that led elsewhere when the old one was set up.
  concierge_is 0.5.0 '"Attic=attic: garden", "Booth=newalias: garden"'
  dock up Desk
  has "works    basics, node, concierge"
  is "$(grep -c newalias "$config")" 1 "the entry of the old one"
  printf 'Host newalias\n  HostName orb\n  User booth\n  ProxyCommand ssh -W %%h:%%p booth@orb\n' >> "$BED/ssh-config"
  concierge_is 0.6.0 '"Attic=attic: garden", "Booth=newalias: garden"'
  : > "$BED/desk/.tools/no-npm"
  dock up Desk
  has "npm did not install"
  has "Booth is connected only once concierge serve has started again with Concierge 0.6.0 or newer"
  computers_are "$attic" "the config while the new one does not come"
  rm "$BED/desk/.tools/no-npm"
  dock up Desk
  has "works    basics, node, concierge"
  ! says_there newalias || wrong "it is there while OrbStack is off"
  # From there on it stays, also when a newer one does not come.
  before=$(cat "$config")
  concierge_is 0.6.1 '"Attic=attic: garden", "Booth=newalias: garden"'
  : > "$BED/desk/.tools/no-npm"
  dock up Desk
  is "$(cat "$config")" "$before" "the config while 0.6.1 does not come"
  # Where our own does not run, it may be another one that reads the file.
  rm "$running"
  dock up Desk
  computers_are "$attic" "the config while our own does not run"
  never_woken "a change of version"
}

concierge_waits_before_a_there_that_somebody_wrote() { # case
  inside_bed
  concierge_is 0.6.0 "$inside"
  dock up Desk
  mine="{ \"computers\": {$attic, \"Booth\": {\"ssh\": \"booth@orb\", \"profiles\": [\"garden\"], \"there\": [\"$BED/desk/bin/booth-runs\"]}} }"
  echo "$mine" > "$config"
  dock up Desk
  has "somebody has changed the field computers in ~/.oma/concierge/config/config.json"
  is "$(cat "$config")" "$mine" "the config of the person"
  there "$running"
  typed plan Desk
  is "$(printf '%s\n' "$said" | grep -c 'other  *field computers')" 1 "how often the field is named"
  # As the sentence says it.
  echo '{}' > "$config"
  dock up Desk
  computers_are "$attic, $looked" "the config once the field is out"
  # Ours in another order is the same.
  turned="{ \"computers\": {\"Booth\": {\"there\": [\"/bin/sh\", \"-c\", \"${look_line}booth@orb'\"], \"profiles\": [\"garden\"], \"ssh\": \"booth@orb\"}, $attic} }"
  echo "$turned" > "$config"
  dock up Desk
  is "$(cat "$config")" "$turned" "the config that says the same"
}

concierge_that_names_a_machine_as_off_works() { # case
  inside_bed
  put "$BED/concierge/bin/concierge.mjs" <<'END'
[ ! -f "$HOME/.tools/lacks" ] || { echo 'concierge 0.6.0 is broken: the way to Booth starts it when somebody connects, so it is not connected: put "there" into its entry in config.json, a command that ends with 0 while it runs'; exit 1; }
echo 'concierge 0.6.0 works: 1 profile, garden. "concierge serve" runs: Attic connected, Booth is off'
END
  concierge_is 0.6.0 "$inside"
  dock up Desk
  dock check Desk
  has "works    basics, node, concierge"
  hasnt "waits "
  : > "$BED/desk/.tools/lacks"
  dock check Desk
  has "broken   concierge: Concierge does not connect to a virtual machine of Desk, because its entry in config.json does not say yet how to look whether it runs. To mend it: loading-dock up Desk"
}

# At each moment an old serve that runs reads nothing of the machine, and whatever reads its entry finds the look there.
a_cut_while_concierge_learns_there_wakes_nothing() { # case
  moments before_there cut_there 12
}

before_there() {
  one_agent
  rm "$BED/tools/claude"
  inside_bed
  concierge_is 0.5.0 '"Attic=attic: garden"'
  dock up Desk
  notes_what_serves
  concierge_is 0.6.0 "$inside"
  typed plan Desk
}

cut_there() {
  export CUT=$1
  typed up Desk
  unset CUT
  [ $ended != 0 ] || : > "$all/whole-$1"
  if grep -q Booth "$config"; then
    grep -q 0.6.0 "$BED/desk/.tools/serves" || wrong "after a cut at $1 an old serve reads the entry of Booth"
    grep -q '"there"' "$config" || wrong "after a cut at $1 Booth has no look"
    ! says_there booth@orb || wrong "after a cut at $1 Booth counts as there"
  fi
  dock up Desk
  is "$ended" 0 "the end of up after a cut at $1"
  computers_are "$attic, $looked" "the config after a cut at $1"
  grep -q 0.6.0 "$BED/desk/.tools/serves" || wrong "after a cut at $1 the old serve goes on"
  never_woken "a cut at $1"
}

# "withdraw" comes before "up", and stopped at the field before the yes counted.
a_yes_to_a_changed_field_of_concierge_counts() { # case
  inside_bed
  concierge_is 0.6.0 "$inside"
  dock up Desk
  theirs_now="{\"computers\": {$attic, \"Booth\": {\"ssh\": \"booth@orb\", \"profiles\": [\"garden\", \"studio\"]}}}"
  echo "$theirs_now" > "$config"
  dock up Desk
  has "somebody has changed the field computers"
  is "$(cat "$config")" "$theirs_now" "the config without a yes"
  typed plan Desk
  sign=$(signs_but_of_node | sed -n 's/.*field computers.*\[\([0-9a-f]*\)\].*/\1/p')
  # A yes to one thing is none while another one waits.
  mkdir -p "$BED/desk/.oma/bin"
  echo theirs > "$BED/desk/.oma/bin/concierge"
  typed plan Desk
  printf '%s\n' "$said" | grep -q 'other .*concierge  *\[' || wrong "nothing else waits: $said"
  typed up Desk "$sign"
  is "$(cat "$config")" "$theirs_now" "the config while something else waits"
  HOME=$BED/desk command cp "$BED/desk/.oma/loading-dock/data/concierge/files$BED/desk/.oma/bin/concierge" "$BED/desk/.oma/bin/concierge"
  chmod +x "$BED/desk/.oma/bin/concierge"
  typed plan Desk
  typed up Desk "$sign"
  is "$ended" 0 "the end of up with a yes"
  has "works    basics, node, concierge"
  computers_are "$attic, $looked" "the config after a yes"
  there "$running"
  before=$(all_of desk)
  dock up Desk
  same "$before" "$(all_of desk)" "the up after it changed something"
  # The old value was kept.
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Desk
  is "$(tr -d ' \n' < "$BED/desk/.oma/concierge/data/config.json")" "$(printf '%s' "$theirs_now" | tr -d ' ')" "the field after off"
  never_woken "a yes"
}
