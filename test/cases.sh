# Each case is a promise, and its name says which.

# A Node of this computer, for the programs in the texts. A case itself sees only the invented tools and those of the system.
real_node=$(command -v node || :)

what_stands_there_is_the_right_thing() { # case
  fleet
  dock up
  is "$ended" 0 "the end of up"
  has "Reached: Attic, Desk"
  for one in desk attic; do
    is "$(cat "$BED/$one/.config/lamp/colour")" "it's \"warm\"" "the colour on $one"
    is "$(HOME=$BED/$one "$BED/$one/.oma/bin/lamp")" "" "what the lamp says on $one"
    there "$BED/$one/.tools/running/lamp"
    there "$BED/$one/.claude/skills/tape-names/SKILL.md"
    is "$(cat "$BED/$one/.tools/claude" "$BED/$one/.tools/codex" "$BED/$one/.tools/copilot" | sort | uniq -c | tr -s ' ')" " 3 lamp@lamp-market" "the agent plugins on $one"
    there "$BED/$one/.oma/areas/Own work.json"
  done
  is "$(grep -c ^http "$BED/attic/.tools/doors")" 1 "the open ports of attic"
}

a_second_up_changes_nothing() { # case
  fleet
  dock up
  before=$(all_of desk; all_of attic)
  dock up
  same "$before" "$(all_of desk; all_of attic)" "the second up changed something"
  is "$(printf '%s\n' "$said" | grep -c '^  [a-z-]*: ')" 0 "lines about changes in the second up"
  dock check
  same "$before" "$(all_of desk; all_of attic)" "check changed something"
}

the_same_on_the_words_of_a_mac() { # case
  fleet macos
  dock up
  is "$ended" 0 "the end of up"
  has "works    lamp, tape-names"
  there "$BED/desk/Library/LaunchAgents/lamp.plist"
  swap Sets/Everyday.json 'warm' 'cold'
  dock up
  has "works    lamp, tape-names"
  : > "$BED/desk/.tools/no-screen"
  swap Sets/Everyday.json 'cold' 'warm'
  dock up Desk
  has "waits    lamp: Sign in at the screen of Desk"
  rm "$BED/desk/.tools/running/lamp"
  dock check Desk
  has "waits    lamp: Sign in at the screen of Desk"
  hasnt "broken"
  rm "$BED/desk/.tools/no-screen"
  dock up
  before=$(all_of desk; all_of attic)
  dock up
  same "$before" "$(all_of desk; all_of attic)" "the second up changed something"
  swap Sets/Everyday.json '"lamp": {[^}]*}, ' ''
  swap Computers/Attic.json ', "plugins": {.*} }' ''
  dock up
  gone "$BED/desk/Library/LaunchAgents/lamp.plist"
  gone "$BED/desk/.tools/running/lamp"
}

plan_changes_nothing() { # case
  fleet
  before=$(all_of desk; all_of attic)
  dock plan
  same "$before" "$(all_of desk; all_of attic)" "plan changed something"
  has "* opens    lamp: The lamp to the private network"
  has "comes    tape-names: How Marta names a recording"
  dock up
  swap Sets/Everyday.json ', "tape-names": {}' ''
  swap Sets/Everyday.json 'warm' 'cold'
  before=$(all_of desk; all_of attic)
  dock plan
  same "$before" "$(all_of desk; all_of attic)" "the second plan changed something"
  has "* goes     tape-names"
  has "after    colour='it'\\''s \"cold\"'"
}

somebody_elses_file_is_never_overwritten() { # case
  fleet
  echo mine | put "$BED/attic/.config/lamp/colour"
  dock up
  is "$(cat "$BED/attic/.config/lamp/colour")" mine "the file"
  has "waits    lamp: On Attic ~/.config/lamp/colour is there already"
  there "$BED/desk/.tools/running/lamp"
  gone "$BED/attic/.tools/running/lamp"
  rm "$BED/attic/.config/lamp/colour"
  dock up Attic
  has "works    lamp, tape-names"
}

a_file_that_somebody_changed_stays() { # case
  fleet
  dock up
  echo mine > "$BED/attic/.config/lamp/colour"
  swap Sets/Everyday.json warm cold
  dock up Attic
  is "$(cat "$BED/attic/.config/lamp/colour")" mine "the file after another setting"
  has "somebody has changed ~/.config/lamp/colour"
  swap Sets/Everyday.json '"lamp": {[^}]*}, ' ''
  swap Computers/Attic.json ', "plugins": {.*} }' ' }'
  swap Computers/Attic.json ' }$' ''
  echo '}' >> Computers/Attic.json
  dock up Attic
  is "$(cat "$BED/attic/.config/lamp/colour")" mine "the file after the lamp went"
  has "left ~/.config/lamp/colour"
}

off_leaves_only_data() { # case
  fleet
  dock up Desk
  echo 2 > "$BED/desk/.oma/lamp/data/evenings"
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Desk
  has "lamp: gone. Its data stays"
  left=$(cd "$BED/desk" && find . -name fleet -prune -o -name .tools -prune -o -path ./.oma/loading-dock -prune -o -path ./.oma/areas -prune -o -path ./.copilot/settings.json -o -type f -print)
  is "$left" "./.oma/lamp/data/evenings" "what is left"
  is "$(cat "$BED/desk/.tools/claude" "$BED/desk/.tools/codex" "$BED/desk/.tools/copilot")" "" "the agent plugins"
  gone "$BED/desk/.tools/running/lamp"
  gone "$BED/desk/.oma/loading-dock/data/lamp"
}

a_cut_at_any_moment_is_mended_by_up() { # case
  cuts fleet 20
}

a_cut_while_something_goes_is_mended_by_up() { # case
  the_lamp_goes() {
    fleet
    dock up Attic
    swap Sets/Everyday.json '"lamp": {[^}]*}, ' ''
    swap Computers/Attic.json '"lamp": {[^}]*}' ''
  }
  cuts the_lamp_goes 8
}

another_version_goes_on_and_back() { # case
  fleet
  dock up Desk
  before=$(like desk)
  echo second > "$BED/lamp/lamp.sh"
  second=$(commit_lamp)
  swap Sets/Everyday.json "$first" "$second"
  dock up Desk
  is "$(cat "$BED/desk/.oma/lamp/program/lamp.sh")" second "the lamp"
  swap Sets/Everyday.json "$second" "$first"
  dock up Desk
  same "$before" "$(like desk)" "the way back does not end where it began"
}

what_a_newer_script_no_longer_makes_goes() { # case
  fleet
  dock up Desk
  swap Plugins/tape-names/linux.sh 'skill tape-names' ':'
  dock up Desk
  gone "$BED/desk/.claude/skills/tape-names/SKILL.md"
  has "works    lamp, tape-names"
}

the_card_wins_over_the_set_and_the_set_over_the_plugin() { # case
  fleet
  swap Computers/Attic.json '"port": 4600' '"port": 4600, "colour": "red"'
  dock up
  is "$(cat "$BED/attic/.config/lamp/colour")" red "the colour on the card"
  swap Computers/Attic.json '"lamp": {[^}]*}' '"lamp": false'
  dock plan Attic
  has "* goes     lamp"
  swap Sets/Everyday.json ', "colour": "[^,]*" }' ' }'
  dock up Desk
  is "$(cat "$BED/desk/.config/lamp/colour")" white "the colour of the plugin itself"
}

a_card_that_is_wrong_stops_its_computer_before_any_change() { # case
  fleet
  before=$(all_of attic)
  for wrong in '"shade": 1' '"port": {}'; do
    cp Computers/Attic.json "$BED/card"
    swap Computers/Attic.json '"port": 4600' "$wrong"
    dock up
    is "$ended" 1 "the end with $wrong"
    has "stopped  before any change: "
    same "$before" "$(all_of attic)" "$wrong changed attic"
    cp "$BED/card" Computers/Attic.json
  done
  swap Sets/Everyday.json '"version": "[^"]*", ' ''
  dock up Attic
  has "lamp wants the setting version: a commit of the lamp"
  same "$before" "$(all_of attic)" "a missing setting changed attic"
}

nothing_of_the_person_goes_to_a_client() { # case
  fleet
  client
  dock up Booth
  has "works    mixer, tape-names"
  mkdir "$BED/sent"
  tar -xf "$BED/sent-booth.tar" -C "$BED/sent"
  is "$(ls "$BED/sent/plugins" | tr '\n' ' ')" "mixer tape-names " "the plugins that were sent"
  is "$(ls "$BED/sent/areas")" "Tallow Street Radio.json" "the areas that were sent"
  is "$(grep -rl -e Marta -e 'Own work' -e Everyday -e Attic "$BED/sent" "$BED/booth" | grep -v tape-names)" "" "files with something of the person"
  dock plan Booth
  has "stays    tape-names (one of your own plugins, which crosses to this client's computer)"

  swap "Clients/Tallow Street Radio/Computers/Booth.json" Broadcasts Everyday
  dock up Booth
  has "there is no set Everyday"
  swap "Clients/Tallow Street Radio/Computers/Booth.json" '"sets": \["Everyday"\]' '"plugins": { "lamp": {} }'
  dock up Booth
  has "there is no plugin lamp"
}

a_key_in_the_repository_stops_everything_and_is_not_shown() { # case
  fleet
  key=ghp_$(printf 'a%.0s' 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20)
  swap Sets/Everyday.json warm "$key"
  dock up
  is "$ended" 1 "the end of up"
  has "./Sets/Everyday.json:1"
  hasnt "$key"
  gone "$BED/desk/.oma/loading-dock/data"
}

another_computer_and_a_silent_one_are_named() { # case
  fleet
  client
  dock up Attic
  rm -r "$BED/booth"
  mv "$BED/attic" "$BED/booth"
  dock up
  is "$ended" 1 "the end of up"
  has "Not reached: Booth: that computer is set up under another name"
  has "Not reached: Attic: it does not answer over ssh. ssh: connect to host attic port 22: Connection refused"
  has "Reached: Desk"
  dock check Attic
  has "broken   it is always on, and it does not answer"
}

check_sees_what_is_missing() { # case
  fleet
  dock up Attic
  rm "$BED/attic/.tools/running/lamp" "$BED/attic/.oma/bin/lamp"
  : > "$BED/attic/.tools/doors"
  : > "$BED/attic/.tools/codex"
  dock check Attic
  has "broken   lamp: lamp does not run"
  has "broken   lamp: ~/.oma/bin/lamp is gone"
  has "broken   lamp: port 4600 is closed"
  has "broken   lamp: codex no longer has the agent plugin lamp"
  dock up Attic
  has "works    lamp, tape-names"
}

a_script_that_stops_halfway_is_broken() { # case
  fleet
  echo 'up() { false; echo behind it; }' > Plugins/tape-names/linux.sh
  dock up Desk
  hasnt "behind it"
  has "broken   tape-names: its script stopped before its end"
  dock check Desk
  has "broken   tape-names: it was cut off before its end"
}

what_waited_for_the_person_is_asked_anew() { # case
  fleet
  put Plugins/tape-names/linux.sh <<'END'
up() { [ -f "$HOME/tape" ] || { waits "Put a tape in"; return 1; }; }
check() {
  [ -f "$HOME/tape" ] || waits "Put a tape in"
  broken "nothing was made yet" "no matter"
}
END
  dock up Desk
  dock check Desk
  has "waits    tape-names: Put a tape in"
  hasnt "nothing was made yet"
  : > "$BED/desk/tape"
  dock check Desk
  hasnt "nothing was made yet"
  has "waits    tape-names: It is not finished. The last up waited: Put a tape in. Once that is settled, loading-dock up Desk finishes it"
}

what_is_needed_comes_first_or_it_waits() { # case
  fleet
  swap Plugins/lamp/plugin.json '"what"' '"needs": ["tape-names"], "what"'
  echo 'check() { waits "Put a tape in"; }' > Plugins/tape-names/linux.sh
  dock up Desk
  has "waits    lamp: It needs tape-names first"
  has "waits    tape-names: Put a tape in"
  gone "$BED/desk/.oma/bin/lamp"
}

a_plugin_comes_from_the_repository_it_names() { # case
  fleet
  echo '{ "plugin": 1, "what": "A lens", "settings": { "size": { "say": "its size" } } }' | put "$BED/lamp/Plugins/lens/plugin.json"
  echo 'up() { echo "$size" > "$CACHE/lens"; lay "$CACHE/lens" .config/lens; }' | put "$BED/lamp/Plugins/lens/linux.sh"
  at=$(commit_lamp)
  echo "{ \"plugins\": { \"lens\": { \"from\": \"$BED/lamp\", \"version\": \"$at\", \"size\": 35 } } }" > Sets/Everyday.json
  swap Computers/Attic.json '"lamp": {[^}]*}' ''
  dock plan Attic
  has "comes    lens: A lens"
  gone "$BED/attic/.oma"
  dock up Attic
  is "$(cat "$BED/attic/.config/lens")" 35 "the size"
  swap Sets/Everyday.json "$BED/lamp" "$BED/nobody"
  rm -rf "$BED/attic/.oma/loading-dock/cache"
  dock plan Attic
  has "* unknown  lens"
}

an_archive_with_another_sum_is_not_taken() { # case
  fleet
  mkdir -p "$BED/web" "$BED/pack/lens-1"
  echo glass > "$BED/pack/lens-1/lens"
  tar -czf "$BED/web/lens.tar.gz" -C "$BED/pack" lens-1
  sum=$(shasum -a 256 "$BED/web/lens.tar.gz" | cut -d ' ' -f 1)
  echo "up() { archive https://lens.example/lens.tar.gz $sum; }" > Plugins/tape-names/linux.sh
  dock up Desk
  is "$(cat "$BED/desk/.oma/tape-names/program/lens")" glass "the archive"
  echo other >> "$BED/web/lens.tar.gz"
  echo "up() { archive https://lens.example/lens.tar.gz ${sum}0; }" > Plugins/tape-names/linux.sh
  dock up Desk
  has "is not the file it should be"
  has "and \"${sum}0\" was written down"
  is "$(cat "$BED/desk/.oma/tape-names/program/lens")" glass "the archive after a wrong one"
}

old_cards_of_the_areas_move_and_those_of_others_wait() { # case
  fleet
  put "$BED/attic/.config/areas/Own work.json" < "Areas/Own work.json"
  dock plan Attic
  has "moves    areas: ~/.config/areas/Own work.json to ~/.oma/areas"
  dock up Attic
  there "$BED/attic/.oma/areas/Own work.json"
  gone "$BED/attic/.config/areas"

  rm "$BED/attic/.oma/areas/Own work.json"
  echo '{ "area": 1, "name": "Own work", "kind": "own", "lead": "Marta Quill" }' | put "$BED/attic/.config/areas/Own work.json"
  echo '{ "area": 1, "name": "Choir" }' | put "$BED/attic/.oma/areas/Choir.json"
  dock plan Attic
  has "* waits    areas: ~/.config/areas/Own work.json is not the card that the repository has"
  dock up Attic
  has "waits    areas: ~/.oma/areas/Choir.json is of an area that this computer does not work for in the repository"
  has "waits    areas: ~/.config/areas/Own work.json"
  there "$BED/attic/.oma/areas/Choir.json"
  gone "$BED/attic/.oma/areas/Own work.json"
}

a_card_that_another_tool_lays_for_an_area_stays() { # case
  fleet
  echo '{ "here": "holds", "area": 1, "name": "Choir" }' | put "$BED/attic/.oma/areas/Choir.json"
  dock up Attic
  hasnt Choir
  there "$BED/attic/.oma/areas/Choir.json"
  swap Computers/Attic.json '"works_for": \["Own work"\], ' ''
  dock up Attic
  has "areas: deleted ~/.oma/areas/Own work.json"
  hasnt Choir
  there "$BED/attic/.oma/areas/Choir.json"
}

two_at_once_do_not_mix() { # case
  fleet
  lock=$BED/attic/.oma/loading-dock/lock
  mkdir -p "$lock"
  mkfifo "$BED/ends"
  echo 'read -r _ < "$BED/ends"' > "$BED/run"
  sh "$BED/run" up &
  echo $! > "$lock/number"
  dock up Attic
  has "Not reached: Attic: an \"up\" is still at work there"
  has "stopped  the process $! has this computer, as ~/.oma/loading-dock/lock/number says. To see whether it still runs, type on Attic: ps -ww -o args= -p $!"
  echo > "$BED/ends"
  wait $!
  dock up Attic
  has "Reached: Attic"
  gone "$lock"
}

a_lock_that_nobody_holds_any_more_stops_no_up() { # case
  fleet
  lock=$BED/attic/.oma/loading-dock/lock
  # The computer lost its power before the number was on the disk.
  put "$lock/number" < /dev/null
  dock up Attic
  has "Reached: Attic"
  gone "$lock"
  # After a restart another program has the number.
  mkfifo "$BED/ends"
  echo 'read -r _ < "$BED/ends"' > "$BED/another"
  sh "$BED/another" up &
  other=$!
  echo $other | put "$lock/number"
  dock up Attic
  has "Reached: Attic"
  gone "$lock"
  echo > "$BED/ends"
  wait $other
  # One that was cut while it took over from one that was cut.
  echo $other | put "$lock/number"
  echo $other | put "$lock/number.1"
  dock up Attic
  has "Reached: Attic"
  gone "$lock"
}

one_alone_takes_over_the_lock_of_a_cut() { # case
  put "$BED/run" <<'END'
OWN=$BED/own OMA=$BED/oma COMPUTER=Desk
. "$FIELDS/lock.sh"
( lock ) > /dev/null || exit 0
echo x >> "$BED/got"
mkdir "$BED/inside" 2>/dev/null || : > "$BED/together"
rmdir "$BED/inside"
unlock
END
  (exit 0) &
  wait $!
  cut=$!
  round=0
  while [ $round -lt 25 ]; do
    mkdir -p "$BED/own/lock"
    echo $cut > "$BED/own/lock/number"
    for one in 1 2 3 4 5 6; do sh "$BED/run" up & done
    wait
    round=$((round + 1))
  done
  gone "$BED/together"
  gone "$BED/own/lock"
  [ "$(wc -l < "$BED/got")" -ge 25 ] || wrong "in some round nobody got the lock"
}

a_conversation_hears_once_a_day_what_is_broken() { # case
  fleet
  dock up
  mkfifo "$BED/ended"
  rm "$BED/attic/.tools/running/lamp"
  look() { said=$(HOME=$BED/desk sh "$here/programs/look" "$1"); }
  look claude
  is "$said" "" "what the first conversation hears"
  read -r _ < "$BED/ended"
  look codex
  has "- Attic: lamp: lamp does not run"
  look copilot
  has '{"additionalContext":"Loading Dock looked'
  is "$(printf '%s' "$said" | wc -l | tr -d ' ')" 0 "line breaks in the answer for copilot"
  dock up Attic
  look claude
  is "$said" "" "what is heard after it was mended"
  read -r _ < "$BED/ended"
}

the_repository_is_found_from_a_folder_that_only_looks_like_it() { # case
  fleet
  dock up Desk
  mkdir -p "$BED/desk/office/Clients/Harbour" "$BED/desk/office/Computers"
  said=$(cd "$BED/desk/office" && HOME=$BED/desk sh "$here/programs/loading-dock" plan Desk 2>&1)
  has "stays    lamp, tape-names"
  said=$(cd "$BED/attic" && HOME=$BED/attic sh "$here/programs/loading-dock" plan 2>&1)
  has "There is no card of a computer here"
}

the_examples_in_the_skills_hold() { # case
  cd "$BED/desk/fleet" || exit 1
  # Each file stands in a block of its own, behind a line that ends with its path or names it first.
  for page in "$here/skills/set-up/The repository.md" "$here/skills/write-a-plugin/SKILL.md"; do
    awk -v out="$BED/blocks" '
      /^```(json|sh)$/ && path != "" { inside = 1; next }
      /^```/ { inside = 0; path = ""; next }
      inside { print path "\t" $0 > out; next }
      match($0, /`(Computers|Sets|Areas|Clients|Plugins)\/[^`<>*]*\.(json|sh)`/) { path = substr($0, RSTART + 1, RLENGTH - 2) }
    ' "$page"
    while IFS="$(printf '\t')" read -r path line; do
      mkdir -p "$(dirname "$path")"
      printf '%s\n' "$line" >> "$path"
    done < "$BED/blocks"
  done
  echo 'Year, place, number.' | put Plugins/tape-names/tape-names/SKILL.md
  dock plan
  is "$ended" 0 "the end of plan"
  has "Reached: Attic, Desk, Booth"
  has "comes    front-desk"
  has "comes    t3-code"
  has "comes    tape-names: How Marta names a recording (one of your own plugins"
}

the_cards_find_the_computer_by_its_name() { # case
  fleet
  dock up Attic
  is "$(cat "$BED/attic/.oma/areas/This computer.txt")" Attic "the name beside the cards"
  dock up Attic
  hasnt "areas:"

  echo Attic | put "$BED/attic/.config/areas/This computer.txt"
  dock up Attic
  gone "$BED/attic/.config/areas"
  echo Cellar | put "$BED/attic/.config/areas/This computer.txt"
  dock plan Attic
  has "* waits    areas: ~/.config/areas/This computer.txt does not call this computer Attic"
  dock up Attic
  is "$(cat "$BED/attic/.config/areas/This computer.txt")" Cellar "the name that somebody wrote"
}

what_an_installer_brought_goes_and_an_off_that_fails_is_said() { # case
  fleet
  echo 'mkdir -p ~/.local/bin; echo : > ~/.local/bin/pen; chmod +x ~/.local/bin/pen' | put "$BED/web/install.sh"
  put Plugins/tape-names/linux.sh <<'END'
up() { have pen || installer sh https://pen.example/install.sh; }
off() { undo; brought || return 0; rm "$HOME/.local/bin/pen"; }
END
  dock up Desk
  dock up Desk
  swap Sets/Everyday.json ', "tape-names": {}' ''
  dock up Desk
  has "tape-names: gone"
  gone "$BED/desk/.local/bin/pen"

  swap Sets/Everyday.json ' } }$' ', "tape-names": {} } }'
  echo 'off() { false; undo; }' > Plugins/tape-names/linux.sh
  dock up Desk
  swap Sets/Everyday.json ', "tape-names": {}' ''
  for time in first second; do
    dock up Desk
    has "broken   tape-names: it had to go, and is not taken off whole"
    hasnt "tape-names: gone"
    there "$BED/desk/.oma/loading-dock/data/tape-names/made"
  done
}

what_cannot_go_yet_waits_and_what_stays_is_named_once() { # case
  fleet
  swap Plugins/tape-names/plugin.json '"what"' '"changes_system": "It hums", "what"'
  put Plugins/tape-names/linux.sh <<'END'
up() { fields .config/tape.json sound.level 4 sound.tone 2; }
off() {
  [ ! -f "$HOME/jobs" ] || { waits "A tape runs on $COMPUTER"; return 1; }
  [ ! -f "$HOME/fault" ] || return 1
  undo
}
END
  swap Sets/Everyday.json ', "tape-names": {}' ''
  on_desk '"tape-names": {}'
  dock up Desk
  has "works    lamp, tape-names"
  # It stands here by no card now, and a set alone does not keep what changes the system.
  on_desk ''
  : > "$BED/desk/jobs"
  dock up Desk
  has "waits    tape-names: it has to go, and waits: A tape runs on Desk"
  hasnt "still there"
  dock check Desk
  has "waits    tape-names: it waits to go. The last up said: A tape runs on Desk"
  rm "$BED/desk/jobs"
  : > "$BED/desk/fault"
  dock up Desk
  has "broken   tape-names: it had to go, and is not taken off whole"
  has "tape-names: still there: field $BED/desk/.config/tape.json sound.level"
  has "tape-names: still there: field $BED/desk/.config/tape.json sound.tone"
  is "$(printf '%s\n' "$said" | grep 'still there' | sort | uniq -d)" "" "a line said twice"
  dock check Desk
  hasnt "waits to go"
  rm "$BED/desk/fault"
  dock up Desk
  has "tape-names: gone"
  dock check Desk
  hasnt "tape-names: it waits"
}

what_a_plugin_that_stays_needs_stays_too() { # case
  fleet
  for one in reel shelf box; do
    echo "{ \"plugin\": 1, \"what\": \"A $one\" }" | put Plugins/$one/plugin.json
    echo ':' > Plugins/$one/linux.sh
  done
  swap Plugins/tape-names/plugin.json '"what"' '"needs": ["reel"], "what"'
  swap Plugins/reel/plugin.json '"what"' '"needs": ["shelf"], "what"'
  echo '[ ! -f "$HOME/jobs" ] || off() { return 1; }' >> Plugins/tape-names/linux.sh
  on_desk '"shelf": {}, "reel": {}, "tape-names": {}, "box": {}'
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Desk
  has "works    shelf, reel, tape-names, box"
  : > "$BED/desk/jobs"
  on_desk ''
  for time in first second; do
    dock up Desk
    has "broken   tape-names: it had to go"
    has "stays    reel, shelf, needed by what is not taken off: tape-names"
    there "$BED/desk/.oma/loading-dock/data/shelf"
    there "$BED/desk/.oma/loading-dock/data/reel"
    gone "$BED/desk/.oma/loading-dock/data/box"
  done
  rm "$BED/desk/jobs"
  dock up Desk
  hasnt "stays"
  gone "$BED/desk/.oma/loading-dock/data/shelf"
}

what_the_person_set_up_before_stays_theirs() { # case
  fleet
  echo lamp@lamp-market | put "$BED/desk/.tools/claude"
  echo 'https://attic.example.ts.net:4600 (tailnet only)' | put "$BED/attic/.tools/doors"
  dock up
  has "waits    lamp: On Desk claude has the agent plugin lamp already"
  has "waits    lamp: On Attic port 4600 is open already"
  dock check
  has "waits    lamp: It is not finished. The last up waited: On Desk claude has the agent plugin lamp already"
  echo '{ "plugins": {} }' > Sets/Everyday.json
  swap Computers/Attic.json ', "plugins": {.*} }' ' }'
  swap Computers/Attic.json ' }$' ''
  echo '}' >> Computers/Attic.json
  dock up
  is "$(cat "$BED/desk/.tools/claude")" lamp@lamp-market "the agent plugin of the person"
  is "$(grep -c ^http "$BED/attic/.tools/doors")" 1 "the open ports of the person"
}

a_script_works_only_when_it_came_to_its_end() { # case
  fleet
  put Plugins/tape-names/linux.sh <<'END'
up() { skill tape-names; }
check() { exit 0; }
END
  dock up Desk
  has "broken   tape-names: its script stopped before its end"

  echo 'up() { skill tape-names; ' > Plugins/tape-names/linux.sh
  dock plan Desk
  has "* unknown  tape-names"
  dock up Desk
  has "broken   tape-names: its script cannot be read: linux.sh"
  there "$BED/desk/.claude/skills/tape-names/SKILL.md"

  echo 'up() {' > "$BED/desk/.oma/loading-dock/data/tape-names/plugin/linux.sh"
  dock check Desk
  has "broken   tape-names: its script stopped before its end"
  swap Sets/Everyday.json ', "tape-names": {}' ''
  dock up Desk
  has "broken   tape-names: it had to go, and is not taken off whole"
  swap Sets/Everyday.json ' } }$' ', "tape-names": {} } }'
  echo 'up() { skill tape-names; }' > Plugins/tape-names/linux.sh
  dock up Desk
  has "works    lamp, tape-names"
  swap Sets/Everyday.json ', "tape-names": {}' ''
  dock up Desk
  has "tape-names: gone"
  gone "$BED/desk/.claude/skills/tape-names"
}

nothing_runs_on_a_computer_before_somebody_says_which_it_is() { # case
  fleet
  client
  swap "Clients/Tallow Street Radio/Computers/Booth.json" ', "reach": { "ssh": "booth" }' ''
  mv Computers/Desk.json "Computers/Marta's desk.json"
  swap "Computers/Marta's desk.json" '"Desk"' "\"Marta's desk\""
  rm -r "$BED/desk/.oma"
  for one in Booth "Marta's desk"; do
    dock up "$one"
    is "$ended" 1 "the end of up $one"
    has "nobody has said yet that this computer"
    gone "$BED/desk/.oma"
  done
  line=$(printf '%s\n' "$said" | sed -n 's/^Not reached: .* type: //p')
  HOME=$BED/desk sh -c "$line"
  dock up "Marta's desk"
  has "Reached: Marta's desk"
  dock up Booth
  has "this one is Marta's desk"
  gone "$BED/desk/.claude/skills/mixing"
}

agent_programs_come_before_what_is_given_to_them() { # case
  fleet
  mkdir "$BED/away"
  mv "$BED/tools/claude" "$BED/away/claude"
  rm "$BED/tools/codex" "$BED/tools/copilot"
  echo '{ "plugins": { "tape-names": {} } }' > Sets/Everyday.json
  dock up Desk
  has "waits    tape-names: There is no agent program on Desk"
  dock check Desk
  has "waits    tape-names: It is not finished. The last up waited: There is no agent program on Desk"
  echo '{ "plugin": 1, "what": "An agent program", "agent_program": true }' | put Plugins/pen/plugin.json
  echo "up() { launcher claude $BED/away/claude; }" | put Plugins/pen/linux.sh
  echo '{ "plugins": { "tape-names": {}, "pen": {} } }' > Sets/Everyday.json
  dock up Desk
  has "works    pen, tape-names"
  there "$BED/desk/.claude/skills/tape-names/SKILL.md"
}

a_field_that_nobody_knows_stops_the_computer() { # case
  fleet
  dock up
  before=$(all_of desk; all_of attic)
  swap Computers/Attic.json '"sets"' '"set"'
  dock up Attic
  has 'stopped  before any change: Computers/Attic.json: nobody knows the field "set"'
  swap Computers/Attic.json '"set"' '"sets"'
  swap Computers/Attic.json '"ssh"' '"shh"'
  dock up Attic
  has 'nobody knows the field "reach.shh"'
  swap Sets/Everyday.json '"plugins"' '"plugin"'
  dock up Desk
  has 'Sets/Everyday.json: nobody knows the field "plugin"'
  same "$before" "$(all_of desk; all_of attic)" "a misspelt field changed something"
}

up_does_nothing_that_needs_a_yes_and_that_no_plan_has_shown() { # case
  fleet
  typed up Desk
  is "$ended" 1 "the end of up"
  has "Not reached: Desk: no plan has shown"
  has "* opens    lamp: The lamp to the private network"
  gone "$BED/desk/.config/lamp"
  dock up Desk
  has "works    lamp, tape-names"
  typed up Desk
  has "works    lamp, tape-names"
  swap Sets/Everyday.json ', "tape-names": {}' ''
  typed up Desk
  has "* goes     tape-names"
  there "$BED/desk/.claude/skills/tape-names/SKILL.md"
}

a_setting_that_opens_something_needs_a_yes_at_each_change() { # case
  fleet
  dock up Desk
  # It comes new on a plugin that stands, and says nothing while it is empty.
  swap Plugins/lamp/plugin.json '"port":' '"guests": { "say": "who may switch it", "is": [], "opens": true }, "pin": { "say": "its number", "is": "", "opens": true, "secret": true }, "port":'
  dock plan Desk
  hasnt "* opens"
  swap Sets/Everyday.json '"colour"' '"guests": ["Attic: hall"], "colour"'
  typed plan Desk
  has '* opens    lamp: guests: before nothing, after "Attic: hall"'
  # What was shown is no yes to another value.
  swap Sets/Everyday.json 'hall"' 'hall, study", "Booth: hall"'
  typed up Desk
  has "no plan has shown"
  has '* opens    lamp: guests: before nothing, after "Attic: hall, study", "Booth: hall"'
  dock up Desk
  has "works    lamp, tape-names"
  typed up Desk
  is "$ended" 0 "up without a change"
  swap Sets/Everyday.json ', "Booth: hall"' ''
  swap Sets/Everyday.json '"colour"' '"pin": "4711", "colour"'
  typed up Desk
  has "no plan has shown"
  has '* opens    lamp: guests: before "Attic: hall, study", "Booth: hall", after "Attic: hall, study"'
  has "* opens    lamp: pin is other, and is not shown"
  hasnt 4711
  # Also where the last up did not come to its end.
  echo 'up() { false; }' >> Plugins/lamp/linux.sh
  dock up Desk
  has "broken   lamp"
  swap Sets/Everyday.json 'hall, study"' 'hall, study, attic"'
  typed up Desk
  has "no plan has shown"
  has 'after "Attic: hall, study, attic"'
  # Another value of a secret is another yes.
  swap Plugins/lamp/linux.sh '^up() { false; }$' ''
  dock up Desk
  has "works    lamp, tape-names"
  swap Sets/Everyday.json 4711 4712
  typed plan Desk
  has "* opens    lamp: pin is other, and is not shown. Its sum is "
  hasnt 4712
  swap Sets/Everyday.json 4712 4713
  typed up Desk
  has "no plan has shown"
  dock up Desk
  has "works    lamp, tape-names"
  # A yes for one plugin is none for another.
  swap Plugins/tape-names/plugin.json '"what"' '"settings": { "guests": { "say": "who may read", "is": [], "opens": true } }, "what"'
  dock up Desk
  settled=$(cat Sets/Everyday.json)
  swap Sets/Everyday.json 'hall, study, attic"' 'hall"'
  swap Sets/Everyday.json '"tape-names": {}' '"tape-names": { "guests": ["Attic: hall, study, attic"] }'
  dock up Desk
  has "works    lamp, tape-names"
  swap Sets/Everyday.json 'hall, study, attic"' 'hall"'
  typed plan Desk
  has '* opens    tape-names: guests: before "Attic: hall, study, attic", after "Attic: hall"'
  echo "$settled" > Sets/Everyday.json
  swap Sets/Everyday.json '"tape-names": {}' '"tape-names": { "guests": ["Attic: hall, study, attic"] }'
  typed up Desk
  has "no plan has shown"
  has '* opens    lamp: guests: before "Attic: hall", after "Attic: hall, study, attic"'
}

what_is_off_by_itself_opens_nothing_in_a_new_plugin() { # case
  fleet
  swap Plugins/tape-names/plugin.json '"what"' '"settings": { "loud": { "say": "whether others hear it", "is": "false", "opens": true }, "shut": { "say": "whether others stay out", "is": "true", "opens": true }, "shelf": { "say": "which one others see", "is": "7", "opens": true } }, "what"'
  typed plan Desk
  hasnt "tape-names: loud"
  # What stands there by itself may open something all the same.
  has '* opens    tape-names: shut is "true"'
  has '* opens    tape-names: shelf is "7"'
  # Somebody wrote this "false" on purpose, and it may open.
  swap Sets/Everyday.json '"tape-names": {}' '"tape-names": { "loud": "true", "shut": "false" }'
  typed plan Desk
  has '* opens    tape-names: loud is "true"'
  has '* opens    tape-names: shut is "false"'
}

what_a_new_plugin_opens_is_shown_with_its_settings() { # case
  fleet
  swap Plugins/tape-names/plugin.json '"what"' '"settings": { "guests": { "say": "who may read", "is": [], "opens": true }, "pin": { "say": "its number", "is": "", "opens": true, "secret": true }, "shelf": { "say": "where", "is": "left" } }, "what"'
  typed plan Desk
  hasnt "tape-names: guests"
  swap Sets/Everyday.json '"tape-names": {}' '"tape-names": { "guests": ["Attic"], "pin": "4711" }'
  typed plan Desk
  has '* opens    tape-names: guests is "Attic"'
  has "* opens    tape-names: pin is set, and is not shown. Its sum is "
  hasnt 4711
  hasnt "shelf"
  swap Sets/Everyday.json '"guests": \["Attic"' '"guests": ["Attic", "Booth"'
  typed up Desk
  has "no plan has shown"
  has '* opens    tape-names: guests is "Attic", "Booth"'
  gone "$BED/desk/.claude/skills/tape-names"
  dock up Desk
  has "works    lamp, tape-names"
}

# lamp keeps its guests in a file, and "withdraw" of its script takes those out that the card no longer has.
lamp_with_guests() {
  swap Plugins/lamp/plugin.json '"settings": {' '"needs": ["shelf"], "settings": { "guests": { "say": "who may switch it", "is": [], "opens": true },'
  cat >> Plugins/lamp/linux.sh <<'END'
withdraw() { act "" fewer_guests; }
fewer_guests() {
  printf '%s\n' "$guests" > "$CACHE/guests"
  ! grep -vxFf "$CACHE/guests" "$DATA/guests" > "$CACHE/out" || {
    grep -xFf "$CACHE/guests" "$DATA/guests" > "$DATA/guests.new" || :
    mv "$DATA/guests.new" "$DATA/guests"
    did "sent home: $(paste -s -d , "$CACHE/out")"
  }
}
eval "first_$(sed -n '/^up() {/,/^}/p' "$PLUGIN/linux.sh")"
up() { first_up; act "" all_guests; }
all_guests() { printf '%s\n' "$guests" > "$DATA/guests"; }
END
  echo '{ "plugin": 1, "what": "A shelf" }' | put Plugins/shelf/plugin.json
  echo 'check() { [ ! -f "$HOME/no-shelf" ] || broken "the shelf fell" "put it up"; }' > Plugins/shelf/linux.sh
  swap Sets/Everyday.json '"plugins": {' '"plugins": { "shelf": {},'
  swap Sets/Everyday.json '"colour"' '"guests": ["Attic", "Booth", "Cellar", "Den"], "colour"'
}

access_goes_first_whatever_else_does_not_work() { # case
  fleet
  lamp_with_guests
  guests=$BED/desk/.oma/lamp/data/guests
  dock up Desk
  has "works    shelf, lamp, tape-names"
  before=$(all_of desk)
  dock up Desk
  same "$before" "$(all_of desk)" "the second up changed something"
  hasnt "started lamp"
  # What it needs does not work.
  : > "$BED/desk/no-shelf"
  swap Sets/Everyday.json ', "Den"' ''
  dock up Desk
  has "waits    lamp: It needs shelf first"
  has "sent home: Den"
  is "$(paste -s -d , "$guests")" Attic,Booth,Cellar "the guests while the shelf is down"
  dock check Desk
  has "waits    lamp: It needs shelf first"
  rm "$BED/desk/no-shelf"
  dock check Desk
  has "The last up waited: It needs shelf first"
  # Nobody can read the script of the card: the one that stands here does it.
  cp Plugins/lamp/linux.sh "$BED/lamp.sh"
  echo 'up() {' >> Plugins/lamp/linux.sh
  swap Sets/Everyday.json ', "Cellar"' ''
  typed up Desk
  has "no plan has shown"
  has '* opens    lamp: guests: before "Attic", "Booth", "Cellar", after "Attic", "Booth"'
  dock up Desk
  has "broken   lamp: its script cannot be read"
  is "$(paste -s -d , "$guests")" Attic,Booth "the guests with a script that cannot be read"
  # Taking away fails, and then nothing else is done.
  cp "$BED/lamp.sh" Plugins/lamp/linux.sh
  echo 'withdraw() { false; }' >> Plugins/lamp/linux.sh
  swap Sets/Everyday.json '"version"' '"port": "4600", "version"'
  dock up Desk
  has "broken   lamp: what the card no longer allows is not taken away whole"
  hasnt "opened port"
  dock check Desk
  has "broken   lamp: what the card no longer allows"
  cp "$BED/lamp.sh" Plugins/lamp/linux.sh
  dock up Desk
  has "works    shelf, lamp, tape-names"
  is "$(paste -s -d , "$guests")" Attic,Booth "the guests in the end"
  gone "$BED/desk/.oma/loading-dock/data/lamp/worked"
}

access_goes_also_when_the_repository_of_the_plugin_does_not_answer() { # case
  fleet
  lamp_with_guests
  mkdir -p "$BED/lamp/Plugins"
  mv Plugins/lamp "$BED/lamp/Plugins/lamp"
  made=$(commit_lamp)
  swap Sets/Everyday.json '"version": "[0-9a-f]*"' "\"from\": \"$BED/lamp\", \"version\": \"$made\""
  dock up Desk
  has "works    shelf, lamp, tape-names"
  mv "$BED/lamp" "$BED/away"
  rm -rf "$BED/desk/.oma/loading-dock/cache/from"
  swap Sets/Everyday.json ', "Cellar", "Den"' ''
  dock plan Desk
  has "* unknown  lamp"
  has '* opens    lamp: guests: before "Attic", "Booth", "Cellar", "Den", after "Attic", "Booth"'
  dock up Desk
  has "sent home: Cellar,Den"
  is "$(paste -s -d , "$BED/desk/.oma/lamp/data/guests")" Attic,Booth "the guests"
}

data_lies_where_the_setting_says() { # case
  fleet
  swap Sets/Everyday.json '"colour"' '"data": "~/tapes", "colour"'
  dock up Desk
  there "$BED/desk/tapes/evenings"
  gone "$BED/desk/fleet/~"
  swap Sets/Everyday.json '~/tapes' 'tapes'
  dock up Desk
  has "stopped  before any change: lamp wants as data a path that begins with / or ~/"
}

passwords_of_other_kinds_are_refused_too() { # case
  fleet
  cp Sets/Everyday.json "$BED/set"
  for line in '"from": "https://marta:tape4711@git.example.org/lens"' '"from": "https://tape4711@git.example.org/lens"' \
    '"access_token": "tape4711"' '"clientSecret": "tape4711"' '"db-password": 4711'; do
    printf '{ "plugins": { "lens": { %s } } }\n' "$line" > Sets/Everyday.json
    dock plan
    is "$ended" 1 "the end with $line"
    has "./Sets/Everyday.json:1"
    hasnt 4711
  done
  cp "$BED/set" Sets/Everyday.json
  echo 'export LENS_TOKEN=tape4711tape' > Plugins/tape-names/more.sh
  dock plan
  has "./Plugins/tape-names/more.sh:1"
  echo 'LENS_TOKEN=$(cat "$DATA/token"); git clone ssh://git@git.example.org/lens' > Plugins/tape-names/more.sh
  dock plan
  has "Reached: Attic, Desk"
}

odd_characters_in_a_setting_stay_what_they_are() { # case
  fleet
  odd="it's \$HOME \"5%\" \\d & <b>"
  swap Sets/Everyday.json '"colour": "[^,]*" }' "\"colour\": \"it's \$HOME \\\\\"5%\\\\\" \\\\\\\\d \\& <b>\" }"
  put Plugins/lamp/linux.sh <<'END'
up() {
  launcher lamp printf '%s|' "$colour" end
  service lamp lamp "$colour" "a
b"
}
END
  dock up Desk
  is "$(HOME=$BED/desk "$BED/desk/.oma/bin/lamp")" "$odd|end|" "what the command gets"
  line=$(grep ExecStart= "$BED/desk/.config/systemd/user/lamp.service")
  is "$line" 'ExecStart=/usr/bin/env "lamp" "it'"'"'s $$HOME \"5%%\" \\d & <b>" "a\nb"' "the line for systemd"
}

a_list_arrives_in_a_script_line_by_line() { # case
  fleet
  swap Sets/Everyday.json '"colour": "[^,]*" }' '"colour": ["red", "it'"'"'s green", "blue"] }'
  put Plugins/lamp/linux.sh <<'END'
up() { launcher lamp printf '%s|' "$colour" end; }
END
  dock up Desk
  is "$(HOME=$BED/desk "$BED/desk/.oma/bin/lamp")" "red
it's green
blue|end|" "what the command gets"
}

# The real lists name what this computer has, so these two cases give their own.
only_tools() { # packages releases
  put Sets/Everyday.json <<SET
{ "plugins": { "tools": { "packages": [$1], "releases": [$2], "with": ["glue"] } } }
SET
  swap Computers/Attic.json '"lamp": {[^}]*}' ''
}

each_package_manager_gets_its_own_line() { # case
  fleet
  only_tools '"saw sawapt sawdnf sawpac sawbrew", "plane - planednf planepac planebrew"' ''
  dock up Desk
  has "Install on Desk with what this system uses to install: saw plane glue"
  for one in "apt-get:sudo apt-get update && sudo apt-get install -y sawapt glue" \
    "dnf:sudo dnf install -y sawdnf planednf glue" "pacman:sudo pacman -S --needed sawpac planepac glue"; do
    printf '#!/bin/sh\nexit 1\n' > "$BED/tools/${one%%:*}"
    chmod +x "$BED/tools/${one%%:*}"
    dock check Desk
    has "waits    tools: Type on Desk: ${one#*:}"
    rm "$BED/tools/${one%%:*}"
  done

  swap Computers/Desk.json '"linux"' '"macos"'
  printf '#!/bin/sh\nexit 0\n' | put "$BED/tools/xcode-select"
  # A Mac searches the folders of Homebrew first, so the invented one lies before them.
  printf '#!/bin/sh\nexit 1\n' | put "$BED/desk/.local/bin/brew"
  chmod +x "$BED/tools/xcode-select" "$BED/desk/.local/bin/brew"
  dock up Desk
  has "waits    tools: Type on Desk: brew install sawbrew planebrew glue"
}

a_command_of_somebody_stays_and_off_takes_only_what_it_brought() { # case
  fleet
  mkdir -p "$BED/web" "$BED/pack/lathe-1/bin"
  printf '#!/bin/sh\necho turned "$@"\n' > "$BED/pack/lathe-1/bin/lathe"
  chmod +x "$BED/pack/lathe-1/bin/lathe"
  tar -czf "$BED/web/lathe.tar.gz" -C "$BED/pack" lathe-1
  sum=$(shasum -a 256 "$BED/web/lathe.tar.gz" | cut -d ' ' -f 1)
  : > "$BED/pack/lathe-1/more"
  tar -czf "$BED/web/rasp.tar.gz" -C "$BED/pack" lathe-1
  rasp=$(shasum -a 256 "$BED/web/rasp.tar.gz" | cut -d ' ' -f 1)
  releases=
  for one in lathe awl gouge rasp; do
    for system in "$(uname -s | tr 'A-Z' 'a-z')-x64" "$(uname -s | tr 'A-Z' 'a-z')-arm64"; do
      from="$sum https://lathe.example/v2.4.0/lathe.tar.gz"
      [ $one != rasp ] || from="$rasp https://lathe.example/v3.1.0/rasp.tar.gz"
      releases="$releases\"$one $system $from bin/lathe $one\","
    done
  done
  only_tools '"chisel - - - - oldchisel"' "${releases%,}"
  for one in awl gouge oldchisel; do
    printf '#!/bin/sh\necho mine\n[ "$1" != --version ] || { echo "of 1.2.0 (2020)"; : > "$HOME/asked"; }\n' | put "$BED/desk/.local/bin/$one"
    chmod +x "$BED/desk/.local/bin/$one"
  done
  # What the packages of the system brought they renew, also behind a link.
  ln -s /bin/cat "$BED/desk/.local/bin/rasp"
  dock up Desk
  is "$("$BED/desk/.oma/bin/lathe" wood)" "turned lathe wood" "the command that came"
  is "$("$BED/desk/.oma/bin/chisel")" mine "the other name"
  is "$("$BED/desk/.local/bin/awl")" mine "the command of somebody"
  before=$(all_of desk)
  dock up Desk
  same "$before" "$(all_of desk)" "the second up changed something"
  # A plugin that stays has one line for the programs that ours could stand in for, and one sign for all of an archive.
  dock plan Desk
  sign=$(printf '%s\n' "$said" | sed -n 's/^  used     awl 1\.2\.0 at ~\/\.local\/bin\/awl (ours would be 2\.4\.0, with gouge) \[\([0-9a-f]*\)\]\. Yours.*/\1/p')
  is "${#sign}" 6 "the length of the sign in: $said"
  gone "$BED/desk/asked"
  theirs=$(ls -l "$BED/desk/.local/bin")
  dock up Desk "$sign"
  is "$("$BED/desk/.oma/bin/awl" wood), $("$BED/desk/.oma/bin/gouge" wood)" "turned awl wood, turned gouge wood" "ours in the place of theirs"
  gone "$BED/desk/.oma/bin/rasp"
  dock takes Desk
  has "$(printf 'did\tcommand\t~/.local/bin/awl\ttools\ndid\tcommand\t~/.local/bin/gouge\ttools')"
  hasnt rasp
  before=$(all_of desk)
  dock up Desk
  same "$before" "$(all_of desk)" "an up without the sign changed something"
  dock plan Desk
  hasnt "used  "
  # Ours is renewed with the card.
  for one in x64 arm64; do swap Sets/Everyday.json 'bin/lathe awl' 'bin/lathe new awl'; done
  dock up Desk
  is "$("$BED/desk/.oma/bin/awl" wood)" "turned new awl wood" "ours after a new card"
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Desk
  has "tools: gone"
  gone "$BED/desk/.oma/bin/awl"
  same "$theirs" "$(ls -l "$BED/desk/.local/bin")" "a command of somebody is not as it was"
}

# lamp has its service start a program that lies where only the PATH of the person leads, as node does with nvm.
wick_fleet() { # system
  fleet $1
  swap Plugins/lamp/linux.sh 'service lamp lamp' 'service lamp LAMP=warm wick'
  # Only the script of one that looks runs in a "plan".
  swap Plugins/lamp/plugin.json '"plugin": 1,' '"plugin": 1, "looks": true,'
  outside=$PATH
  unit_of_lamp=$BED/desk/.config/systemd/user/lamp.service
  [ "$1" != macos ] || unit_of_lamp=$BED/desk/Library/LaunchAgents/lamp.plist
}

wick_in() { echo '#!/bin/sh' | put "$1/wick"; chmod +x "$1/wick"; export PATH="$1:$outside"; }

starts() { # the word by which the unit has to name wick
  case $unit_of_lamp in
    *.plist) is "$(grep -c "<string>LAMP=warm</string><string>$1</string>" "$unit_of_lamp")" 1 "the program of the service" ;;
    *) is "$(grep -c "^ExecStart=/usr/bin/env \"LAMP=warm\" \"$1\" " "$unit_of_lamp")" 1 "the program of the service" ;;
  esac
}

ends_with() { # the folder that the PATH of the unit ends with
  case $unit_of_lamp in
    *.plist) is "$(grep -c ":/usr/bin:/bin:$1</string></dict>" "$unit_of_lamp")" 1 "the end of the PATH of the service" ;;
    *) is "$(grep -c ":/usr/bin:/bin:$1\"$" "$unit_of_lamp")" 1 "the end of the PATH of the service" ;;
  esac
}

a_program_outside_the_path_of_a_service() { # system
  wick_fleet $1
  wick_in "$BED/nvm/v24/bin"
  old=$(cd "$BED/nvm/v24/bin" && pwd -P)/wick
  dock up Desk
  has "works    lamp, tape-names"
  starts "$old"
  ends_with "${old%/*}"
  dock plan Desk
  hasnt "again    lamp"
  # A way in that does not find it keeps what another one found.
  export PATH="$outside"
  dock plan Desk
  hasnt "again    lamp"
  dock up Desk
  hasnt "lamp: started lamp"
  starts "$old"
  # fnm leads there by a folder of its own for each session.
  ln -s "$BED/nvm/v24" "$BED/session"
  export PATH="$BED/session/bin:$outside"
  dock plan Desk
  hasnt "again    lamp"
  # Another version that this way in finds changes nothing while the noted one is there.
  wick_in "$BED/nvm/v25/bin"
  dock plan Desk
  hasnt "again    lamp"
  dock up Desk
  hasnt "lamp: started lamp"
  starts "$old"
  # But not for ever: after a stop the next "up" searches anew.
  echo lamp | put "$BED/desk/.tools/dies"
  rm "$BED/desk/.tools/running/lamp"
  dock up Desk
  has "lamp stopped right after its start"
  rm "$BED/desk/.tools/dies"
  dock up Desk
  starts "$(cd "$BED/nvm/v25/bin" && pwd -P)/wick"
  rm -r "$BED/nvm/v24" "$BED/nvm/v25"
  wick_in "$BED/nvm/v26/bin"
  dock plan Desk
  has "again    lamp: it has to name a program by another path now"
  dock up Desk
  has "started lamp"
  starts "$(cd "$BED/nvm/v26/bin" && pwd -P)/wick"
  # Where the short PATH finds it too, "plan" says so before "up" writes the bare name.
  echo '#!/bin/sh' | put "$BED/desk/.local/bin/wick"
  chmod +x "$BED/desk/.local/bin/wick"
  dock plan Desk
  has "again    lamp: it has to name a program by another path now"
  dock up Desk
  starts wick
  dock plan Desk
  hasnt "again    lamp"
  rm "$BED/desk/.local/bin/wick"
  export PATH="$BED/nvm/v26/bin:$outside"
  dock up Desk
  rm -r "$BED/nvm/v26"
  export PATH="$outside"
  lacks="the service lamp starts wick, which is found neither in the PATH of a service nor in that of this run"
  dock plan Desk
  has "again    lamp: it has to name a program by another path now"
  has "$lacks"
  dock up Desk
  has "broken   lamp: $lacks"
  hasnt "stopped right after its start"
  # It is noted as lacking, so that "plan" sees it come back.
  wick_in "$BED/nvm/v27/bin"
  dock plan Desk
  has "again    lamp"
  hasnt "found neither"
  export PATH="$outside"
  # What the plugin makes no more is not looked for.
  swap Plugins/lamp/linux.sh 'service lamp' ': service lamp'
  dock up Desk
  dock plan Desk
  hasnt "again    lamp"
}

a_service_on_linux_names_a_program_outside_its_path_by_the_whole_path() { # case
  a_program_outside_the_path_of_a_service linux
}

a_service_of_a_mac_names_a_program_outside_its_path_by_the_whole_path() { # case
  a_program_outside_the_path_of_a_service macos
}

a_service_that_names_its_program_whole_itself_keeps_no_note() { # case
  wick_fleet linux
  wick_in "$BED/nvm/v24/bin"
  dock up Desk
  there "$BED/desk/.oma/loading-dock/data/lamp/reached/service-lamp"
  swap Plugins/lamp/linux.sh 'service lamp LAMP=warm wick' 'service lamp LAMP=warm /bin/sh'
  rm -r "$BED/nvm/v24"
  export PATH="$outside"
  dock up Desk
  gone "$BED/desk/.oma/loading-dock/data/lamp/reached/service-lamp"
  dock plan Desk
  hasnt "again    lamp"
}

a_service_that_becomes_a_unit_names_no_program_any_more() { # case
  wick_fleet linux
  wick_in "$BED/nvm/v24/bin"
  dock up Desk
  put Plugins/lamp/lamp.service <<'END'
[Service]
ExecStart=/bin/true
END
  swap Plugins/lamp/linux.sh 'service lamp LAMP=warm wick' 'unit lamp "$PLUGIN/lamp.service"; :'
  rm -r "$BED/nvm/v24"
  export PATH="$outside"
  dock up Desk
  gone "$BED/desk/.oma/loading-dock/data/lamp/reached/service-lamp"
  dock plan Desk
  hasnt "again    lamp"
}

a_service_keeps_the_bare_name_of_a_program_that_its_path_finds() { # case
  wick_fleet linux
  wick_in "$BED/nvm/v24/bin"
  echo '#!/bin/sh' | put "$BED/desk/.local/bin/wick"
  chmod +x "$BED/desk/.local/bin/wick"
  dock up Desk
  same "[Unit]
Description=lamp

[Service]
Environment=\"PATH=$BED/desk/.oma/bin:$BED/desk/.local/bin:/usr/local/bin:/usr/bin:/bin\"
ExecStart=/usr/bin/env \"LAMP=warm\" \"wick\" \"$BED/desk/.oma/lamp/data\"
Restart=always
RestartSec=10

[Install]
WantedBy=default.target" "$(cat "$unit_of_lamp")" "the unit of Linux"
  dock plan Desk
  hasnt "again    lamp"
}

a_service_of_a_mac_keeps_the_bare_name_of_a_program_that_its_path_finds() { # case
  wick_fleet macos
  wick_in "$BED/desk/.local/bin"
  dock up Desk
  same "<?xml version=\"1.0\" encoding=\"UTF-8\"?>
<plist version=\"1.0\"><dict>
<key>Label</key><string>lamp</string>
<key>EnvironmentVariables</key><dict><key>PATH</key><string>$BED/desk/.oma/bin:$BED/desk/.local/bin:/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin</string></dict>
<key>ProgramArguments</key><array><string>/usr/bin/env</string><string>LAMP=warm</string><string>wick</string><string>$BED/desk/.oma/lamp/data</string></array>
<key>RunAtLoad</key><true/><key>KeepAlive</key><true/><key>ThrottleInterval</key><integer>10</integer>
</dict></plist>" "$(cat "$unit_of_lamp")" "the unit of a Mac"
}

a_service_counts_a_program_that_this_up_brings_as_found() { # case
  wick_fleet linux
  swap Plugins/lamp/linux.sh 'service lamp' 'launcher wick true; service lamp'
  dock plan Desk
  hasnt "found neither"
  dock up Desk
  starts wick
}

# lamp has a command start such a program.
a_command_names_a_program_outside_the_plain_path_by_its_whole_path() { # system
  wick_fleet $1
  swap Plugins/lamp/linux.sh 'launcher lamp sh "$PROGRAM/lamp.sh"' 'launcher lamp wick "$PROGRAM/lamp.sh"'
  swap Plugins/lamp/linux.sh 'service lamp LAMP=warm wick' 'service lamp lamp'
  command=$BED/desk/.oma/bin/lamp
  runs_by() { is "$(grep -c "^exec '$1' " "$command")" 1 "the program of the command"; }
  wick_in "$BED/nvm/v24/bin"
  old=$(cd "$BED/nvm/v24/bin" && pwd -P)/wick
  dock up Desk
  has "works    lamp, tape-names"
  runs_by "$old"
  is "$(sed -n 2p "$command")" "PATH=\$PATH:\$HOME/.oma/bin:'${old%/*}'" "the PATH of the command"
  # What the program starts by itself lies beside it.
  echo '#!/bin/sh' | put "${old%/*}/sibling"
  chmod +x "${old%/*}/sibling"
  echo 'command -v sibling >/dev/null' >> "$old"
  # A shell without the PATH of the person.
  HOME=$BED/desk PATH=/usr/bin:/bin "$command" || wrong "the command does not start"
  export PATH="$outside"
  dock plan Desk
  hasnt "again    lamp"
  rm -r "$BED/nvm/v24"
  wick_in "$BED/nvm/v26/bin"
  dock plan Desk
  has "again    lamp: it has to name a program by another path now"
  dock up Desk
  runs_by "$(cd "$BED/nvm/v26/bin" && pwd -P)/wick"
  rm -r "$BED/nvm/v26"
  export PATH="$outside"
  lacks="the command lamp starts wick, which is found neither in the PATH of a service nor in that of this run"
  dock plan Desk
  has "again    lamp"
  has "$lacks"
  dock up Desk
  has "broken   lamp: $lacks"
  # Found again where a plain shell looks, the name is enough, and nothing is noted any more.
  wick_in "$BED/desk/.local/bin"
  dock up Desk
  runs_by wick
  is "$(sed -n 2p "$command")" 'PATH=$PATH:$HOME/.oma/bin' "the PATH of a command that names it bare"
  gone "$BED/desk/.oma/loading-dock/data/lamp/reached/command-lamp"
}

a_command_on_linux_names_a_program_outside_the_plain_path_by_its_whole_path() { # case
  a_command_names_a_program_outside_the_plain_path_by_its_whole_path linux
}

a_command_of_a_mac_names_a_program_outside_the_plain_path_by_its_whole_path() { # case
  a_command_names_a_program_outside_the_plain_path_by_its_whole_path macos
}

a_service_that_dies_at_once_is_broken() { # case
  fleet
  echo lamp | put "$BED/desk/.tools/dies"
  dock up Desk
  has "broken   lamp: lamp stopped right after its start"
  hasnt "lamp: started lamp"
  rm "$BED/desk/.tools/dies"
  dock up Desk
  has "works    lamp, tape-names"
}

# lamp writes its own unit file instead of asking "service" for one.
own_unit() {
  fleet
  put Plugins/lamp/lamp.service <<'UNIT'
[Service]
Environment=LAMP=warm
ExecStart=/usr/bin/env lamp

[Install]
WantedBy=default.target
UNIT
  echo 'up() { unit lamp "$PLUGIN/lamp.service"; }' | put Plugins/lamp/linux.sh
}

a_unit_of_the_plugin_is_laid_runs_on_and_goes_with_it() { # case
  own_unit
  lamp_unit=$BED/desk/.config/systemd/user/lamp.service
  runs_since() { (cd "$BED/desk" && ls -lin .tools/running/lamp .config/systemd/user/lamp.service); }
  dock up Desk
  has "started lamp"
  same "$(cat Plugins/lamp/lamp.service)" "$(cat "$lamp_unit")" "the unit"
  before=$(runs_since)
  dock up Desk
  hasnt "lamp: "
  same "$before" "$(runs_since)" "the second up started the service again"
  swap Plugins/lamp/lamp.service warm bright
  dock up Desk
  has "started lamp"
  is "$(grep -c LAMP=bright "$lamp_unit")" 1 "the changed line"
  : > Plugins/lamp/lamp.service
  before=$(runs_since)
  dock up Desk
  has "broken   lamp: the unit file of lamp is missing or empty"
  same "$before" "$(runs_since)" "an empty file changed something"
  rm Plugins/lamp/lamp.service
  dock up Desk
  has "broken   lamp: the unit file of lamp is missing or empty"
  same "$before" "$(runs_since)" "a missing file changed something"
  swap Sets/Everyday.json '"lamp": {[^}]*},' ''
  dock up Desk
  gone "$lamp_unit"
  gone "$BED/desk/.tools/running/lamp"
}

a_standing_unit_of_the_plugin_is_taken_over_as_it_runs() { # case
  own_unit
  swap Plugins/lamp/plugin.json '"plugin": 1,' '"plugin": 1, "looks": true,'
  put "$BED/desk/.config/systemd/user/lamp.service" < Plugins/lamp/lamp.service
  : | put "$BED/desk/.tools/running/lamp"
  runs_since() { (cd "$BED/desk" && ls -lin .tools/running/lamp .config/systemd/user/lamp.service); }
  before=$(runs_since)
  dock up Desk
  has "works    "
  hasnt "started lamp"
  same "$before" "$(runs_since)" "the service was started again"
  swap Sets/Everyday.json '"lamp": {[^}]*},' ''
  dock up Desk
  gone "$BED/desk/.config/systemd/user/lamp.service"
  gone "$BED/desk/.tools/running/lamp"
}

# git-guard on Desk, with a repository of Marta whose address looks like GitHub and leads to a folder of the bed.
# curl says "200" about it, so everybody can read it, until the file "code" says another number.
guarded() {
  cd "$BED/desk/fleet" || exit 1
  put Computers/Desk.json <<END
{ "computer": 1, "name": "Desk", "system": "linux", "works_for": ["Own work"], "sets": ["Everyday"] }
END
  put Sets/Everyday.json <<END
{ "plugins": { "git-guard": { "words": ["Tallow Street"], "ai_signature": false } } }
END
  put "Areas/Own work.json" <<END
{ "area": 1, "name": "Own work", "kind": "own" }
END
  dock up Desk
  has "works    basics, git-guard"
  put "$BED/web-git/curl" <<END
#!/bin/sh
cat "$BED/code"
END
  put "$BED/web-git/ssh" <<END
#!/bin/sh
for last; do :; done
eval "set -- \$last"
exec "\$1" "$BED/tape.git"
END
  chmod +x "$BED/web-git/curl" "$BED/web-git/ssh"
  echo 200 > "$BED/code"
  export GIT_SSH_COMMAND="$BED/web-git/ssh" GIT_SSH_VARIANT=simple GIT_AUTHOR_NAME=Marta GIT_AUTHOR_EMAIL=marta@example.com \
    GIT_COMMITTER_NAME=Marta GIT_COMMITTER_EMAIL=marta@example.com
  git init -q --bare "$BED/tape.git"
  git init -q "$BED/work"
  cd "$BED/work" || exit 1
  git remote add origin git@github.com:marta/tape.git
  guard add-and-commit start "a first line"
}

# The git that an agent on Desk gets. "add-and-commit <file> <text>" is short for the two.
guard() {
  if [ "$1" = add-and-commit ]; then
    printf '%s\n' "$3" > "$2"
    git add "$2"
    guard commit -q -m "add $2"
    return
  fi
  said=$(HOME=$BED/desk PATH=$BED/web-git:$PATH "$BED/desk/.oma/bin/git" "$@" 2>&1)
  ended=$?
}

# Commits one file on a branch of its own, pushes it, and wants it refused by the rule, or through without one.
pushed() {
  git checkout -q -B "try-$1" main
  guard add-and-commit "$1" "$2"
  guard push -q origin "try-$1"
  if [ -n "$3" ]; then
    is "$ended" 1 "the end of the push of $1"
    has "(rule $3) in commit"
    has "file $1, line 1"
    hasnt "$2"
  else
    is "$ended" 0 "the end of the push of $1: $said"
  fi
}

each_rule_stops_a_push_and_lets_its_neighbour_through() { # case
  guarded
  git branch -q -M main
  guard push -q origin main
  is "$ended" 0 "the first push: $said"
  token=ghp_$(printf 'a%.0s' $(seq 36))
  pushed token "$token" key
  pushed short-token "ghp_your_token_here" ""
  pushed pem "-----BEGIN OPENSSH PRIVATE"" KEY-----" key
  pushed address "ssh to desk.quill-tail.ts"".net" address
  pushed number "at 100.101"".7.9" address
  pushed made-up "at desk.example.ts.net or 100.64"".0.1" ""
  pushed home "see /ho""me/marta/tapes" home
  pushed placeholder "see /ho""me/user/tapes and https://example.com/home/page" ""
  pushed word "for the TallowStreet reels" word
  pushed other-word "a tall street" ""
  git checkout -q -B said main
  git commit -q --allow-empty -m 'for Tallow  Street'
  guard push -q origin said
  has "(rule word) in commit"
  has "its message"
  hasnt "Tallow"
  guard push -q origin main:refs/heads/tallow-street
  has "the name of a new branch or tag"
  git -c user.name=Marta -c user.email=marta@example.com tag -a -m 'Tallow Street' v1 main
  guard push -q origin v1
  has "in tag "
  # Nobody else reads a private one.
  git checkout -q try-word
  echo 404 > "$BED/code"
  guard push -q origin try-word
  is "$ended" 0 "a push to a private repository: $said"
  echo 503 > "$BED/code"
  guard push -q origin try-token
  is "$ended" 1 "a push when nobody can tell who reads it"
  echo 'key | marta/tape | it is invented' > "$BED/desk/.oma/git-guard/config/allow"
  echo 200 > "$BED/code"
  guard push -q origin try-token
  is "$ended" 0 "a push that an exception allows: $said"
  rm "$BED/desk/.oma/git-guard/config/words"
  guard push -q origin try-made-up:other
  is "$ended" 1 "a public push when the guard fails"
  has "the guard itself failed"
  guard status
  is "$ended" 0 "status when the guard fails"
}

the_hook_of_the_repository_still_runs_and_no_verify_skips_only_it() { # case
  guarded
  printf '#!/bin/sh\necho "the own hook ran"; exit 1\n' > .git/hooks/pre-push
  chmod +x .git/hooks/pre-push
  guard -C "$BED/work" push origin HEAD:main
  is "$ended" 1 "the push that the own hook refuses"
  has "the own hook ran"
  git config core.hooksPath "$BED/work/.git/hooks"
  guard push origin HEAD:main
  has "the own hook ran"
  guard push --no-verify origin HEAD:main
  is "$ended" 0 "push --no-verify: $said"
  hasnt "the own hook ran"
  guard add-and-commit key "see /ho""me/marta"
  git worktree add -q "$BED/second" -b second
  cd "$BED/second" || exit 1
  guard push --no-verify origin second
  is "$ended" 1 "push --no-verify of a home folder, from a worktree"
  has "(rule home)"
}

a_push_looks_at_the_signature_of_every_commit_that_no_remote_has() { # case
  guarded
  git branch -q -M main
  echo 404 > "$BED/code"
  guard push -q origin main
  is "$ended" 0 "the first push: $said"
  n=0
  for message in 'Add an AI model picker' 'Name the reels
Reject pictures generated by AI.' 'Name the reels

Generated by AI model picker' 'Name the reels

Co-Authored-By: Aiko <aiko@example.com>'; do
    n=$((n + 1))
    git commit -q --allow-empty -m "$message"
    guard push -q origin main
    is "$ended" 0 "ordinary text $n: $said"
  done
  for message in 'x

Co-Authored-By: AI <ai@example.com>' 'x

Assisted-by: AI' 'x

Generated with AI' 'x

Generated by [AI](https://example.com)' 'x

Co-Authored-By: Claude <claude@example.com>' 'x

Co-authored-by: claude[bot] <claude[bot]@example.com>' 'x

Assisted-by: Claude AI' 'x

Generated-by: claude.ai' 'x

Co-Authored-By: Claude Agent <agent@example.com>' 'x

Co-Authored-By: Claude-Code <agent@example.com>'; do
    git checkout -q -B signed main
    git commit -q --allow-empty -m "$message"
    hash=$(git log -1 --format=%h)
    guard push -q origin signed
    is "$ended" 1 "a push of: $message"
    has "has signed, as author, committer or in the message: $hash"
  done
  git checkout -q -B signed main
  GIT_COMMITTER_NAME='tape-helper[bot]' git commit -q --allow-empty -m x
  guard push -q origin signed
  is "$ended" 1 "a push of what a bot committed under this address"
  # What others have committed is theirs, also when no remote is known that has it.
  git checkout -q -B others main
  GIT_COMMITTER_NAME='tape-helper[bot]' GIT_COMMITTER_EMAIL=bot@example.com git commit -q --allow-empty --author='tape-helper[bot] <bot@example.com>' -m x
  GIT_COMMITTER_NAME=Ada GIT_COMMITTER_EMAIL=ada@example.com git commit -q --allow-empty --author='Ada <ada@example.com>' -m 'x

Assisted-by: AI'
  git commit -q --allow-empty -m 'Splice it

Co-Authored-By: Jean-Claude Ada <jc@example.com>'
  git commit -q --allow-empty -m 'Splice it

Co-Authored-By: Claude Ada <ca@example.com>'
  git commit -q --allow-empty -m 'Splice it

Co-Authored-By: Claude-Aimee Ada <ca@example.com>'
  guard push -q origin others
  is "$ended" 0 "a push of what others have signed: $said"
  # But an agent that committed as itself did it here.
  GIT_COMMITTER_NAME=Claude GIT_COMMITTER_EMAIL=claude@example.com git commit -q --allow-empty -m x
  guard push -q origin others:more
  is "$ended" 1 "a push of what an AI has committed"
  has "Then do not rewrite it. Ask the person for a line in the setting allow: signature | "
  echo 'signature | * | the reels are older than the rule' >> "$BED/desk/.oma/git-guard/config/allow"
  guard push -q origin others:more
  is "$ended" 0 "a push of what is allowed: $said"
  : > "$BED/desk/.oma/git-guard/config/allow"
  git checkout -q -B side main
  git commit -q --allow-empty --author='tape-helper[bot] <bot@example.com>' -m x
  git checkout -q main
  git commit -q --allow-empty -m y
  git merge -q --no-edit side
  guard push -q origin main
  is "$ended" 1 "a push of a merge that brings one"
  # What a remote has already is not looked at again.
  git update-ref refs/remotes/other/side side
  guard push -q origin main
  is "$ended" 0 "a push of what another remote has: $said"
  git commit -q --allow-empty -m 'x

Assisted-by: AI'
  git push -q "$BED/tape.git" main:kept 2>/dev/null
  git update-ref -d refs/remotes/origin/main
  guard push -q origin main:again
  is "$ended" 0 "a push of what the other end has, though nothing here tracks it: $said"
}

a_private_jwk_stops_a_push_and_a_public_one_passes() { # case
  guarded
  git branch -q -M main
  guard push -q origin main
  part=$(printf 'a%.0s' $(seq 43))
  pushed public '{"kty":"EC","crv":"P-256","x":"'"$part"'","y":"'"$part"'"}' ""
  pushed no-kty '{"d":"'"$part"'","k":"'"$part"'"}' ""
  pushed short '{"kty":"EC","d":"day"}' ""
  pushed private '{"kty":"EC","d":"'"$part"'"}' key
  pushed escaped 'JWK="{\"kty\":\"oct\",\"k\":\"'"$part"'\"}"' key
  git checkout -q -B lines main
  printf '{\n  "kty": "RSA",\n  "e": "AQAB",\n  "d": "%s"\n}\n' "$part" > jwk.json
  git add jwk.json
  guard commit -q -m jwk
  guard push -q origin lines
  has "(rule key) in commit"
  has "file jwk.json, line 4"
}

words_can_be_whole_only_or_the_start_of_one_in_any_case_of_letters() { # case
  guarded
  git branch -q -M main
  guard push -q origin main
  # Invented words, with a capital E with an accent and Cyrillic letters made here.
  upper=$(printf '\303\211'); lower=$(printf '\303\251')
  be_up=$(printf '\320\221'); be=$(printf '\320\261'); o=$(printf '\320\276'); r=$(printf '\321\200')
  printf '%s\n' '=Velvet' 'Quill*' "${lower}brane" "$be$o$r*" 'Tallow Street' '=' '*' > "$BED/desk/.oma/git-guard/config/words"
  pushed exact "the VELVET curtain" word
  pushed joined "VelvetRope and velvet2 and velvets" ""
  pushed starts "both Quillons" word
  pushed starts-inside "the TapeQuills" word
  pushed middle "a squill" ""
  pushed accent "the ${upper}BRANE reel" word
  pushed quoted "$(printf '\342\200\236')${upper}brane$(printf '\342\200\235')" word
  pushed longer "${upper}branes" ""
  pushed cyrillic "$be_up$o$r$o" word
  pushed plain-word "tallow-street" word
  pushed plain-longer "Tallow Streets" ""
}

a_commit_that_an_ai_signed_is_undone_and_stays_staged() { # case
  guarded
  before=$(git rev-parse HEAD)
  echo one > notes
  git add notes
  guard commit -q -m 'Name the reels

Co-Authored-By: Claude <claude@example.com>'
  is "$ended" 1 "a signed commit"
  is "$(git rev-parse HEAD)" "$before" "HEAD after it"
  is "$(git diff --cached --name-only)" notes "what is staged"
  guard commit -q -m 'Name the reels as Claudette Ai did'
  is "$ended" 0 "a commit that only sounds like it: $said"
  GIT_AUTHOR_NAME='tape-helper[bot]' guard commit -q --allow-empty -m x
  is "$ended" 1 "a commit that a bot wrote"
  git config alias.keep 'commit -q --allow-empty -m "work in progress"'
  guard keep
  is "$(git log -1 --format=%s)" "work in progress" "an alias with quotes: $said"
  git config alias.send 'push --no-verify origin'
  guard add-and-commit home "see /ho""me/marta"
  guard send HEAD:main
  is "$ended" 1 "a push through an alias"
  has "(rule home)"
}

plan_says_which_loading_dock_was_here_before() { # case
  fleet
  dock up Attic
  dock plan Attic
  hasnt "now by"
  echo 0.0.0 > "$BED/attic/.oma/loading-dock/config/version"
  dock plan Attic
  has "  now by   Loading Dock "
  has ", before by 0.0.0"
}

a_repository_without_an_area_leaves_the_cards_alone() { # case
  fleet
  swap Computers/Attic.json '"works_for": \["Own work"\], ' ''
  echo '{ "area": 1, "name": "Choir" }' | put "$BED/attic/.config/areas/Choir.json"
  echo Attic | put "$BED/attic/.config/areas/This computer.txt"
  dock up Attic
  is "$ended" 0 "up without an area"
  hasnt "areas:"
  is "$(ls "$BED/attic/.config/areas" | tr '\n' ' ')" "Choir.json This computer.txt " "the cards of somebody"
  is "$(ls -A "$BED/attic/.oma/areas")" "" "the cards of Loading Dock"
}

another_wrapper_around_git_with_hooks_of_its_own_hides_no_push() { # case
  guarded
  put "$BED/web-git/git" <<END
#!/bin/sh
echo wrapped >> "$BED/wrapped"
real=/usr/bin/git
[ ! -x "$BED/desk/.oma/bin/git" ] || real=$BED/desk/.oma/bin/git
# After the options that were typed, as git reads the last one.
case " \$* " in *" push "*)
  options=
  while [ "\$1" != push ]; do options="\$options \$1"; shift; done
  exec "\$real" \$options -c "core.hooksPath=$BED/other" "\$@" ;;
esac
exec "\$real" "\$@"
END
  put "$BED/other/pre-push" <<END
#!/bin/sh
echo "the hook of the other"
GIT_CONFIG_PARAMETERS=\${GIT_CONFIG_PARAMETERS%\\'core.hooks*}
export GIT_CONFIG_PARAMETERS
own=\$(/usr/bin/git rev-parse --git-path hooks)/pre-push
[ ! -x "\$own" ] || exec "\$own" "\$@"
END
  put .git/hooks/pre-push <<END
#!/bin/sh
echo "the own hook"
END
  chmod +x "$BED/web-git/git" "$BED/other/pre-push" .git/hooks/pre-push
  git config core.hooksPath "$BED/work/.git/hooks"
  guard push origin HEAD:main
  is "$ended" 0 "a push through both: $said"
  has "the hook of the other"
  has "the own hook"
  guard add-and-commit more "a second line"
  guard push --no-verify origin HEAD:main
  has "the hook of the other"
  hasnt "the own hook"
  guard add-and-commit home "see /ho""me/marta"
  is "$ended" 0 "a commit through both: $said"
  is "$(awk 'END { print (NR < 60) }' "$BED/wrapped")" 1 "its calls are few"
  guard push origin HEAD:main
  is "$ended" 1 "a push of a home folder through both"
  has "(rule home)"
}

an_ordinary_git_passes_unchanged_and_off_leaves_the_real_one() { # case
  guarded
  echo new > file
  guard status --porcelain
  is "$said" "$(git status --porcelain)" "status through the guard"
  cd "$BED/desk/fleet" || exit 1
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Desk
  gone "$BED/desk/.oma/bin/git"
  gone "$BED/desk/.oma/git-guard"
}

plan_does_not_show_a_secret_setting() { # case
  guarded
  cd "$BED/desk/fleet" || exit 1
  swap Sets/Everyday.json '"Tallow Street"' '"Tallow Street", "Quill'"'"'s reels"'
  dock plan Desk
  has "words is other, and is not shown"
  hasnt "Tallow"
  hasnt "reels"
}

# tape-desk with one more line in its script, and one of its settings on the card of attic.
a_word_for_tapes() { # settings of plugin.json, script, settings of the card
  tapes
  swap Computers/Attic.json '"tape-names": {}' '"tape-desk": {}'
  printf '{ "plugin": 1, "looks": true, "what": "Keeps the recordings in order", "settings": {\n%s } }\n' "$1" > Plugins/tape-desk/plugin.json
  printf '%s\n' "$2" > Plugins/tape-desk/linux.sh
  card=$(cat Computers/Attic.json)
  printf '%s\n' "${card%%\"tape-desk\": \{*}\"tape-desk\": { $3 } } }" > Computers/Attic.json
}

# in_a_bed <name> <function> [words]   with homes of its own inside those of the case.
in_a_bed() {
  (BED=$BED/$1; home; shift; "$@")
  [ ! -f "$BED/$1/wrong" ] || : > "$BED/wrong"
}

a_secret_setting_is_not_shown_whatever_its_name() { # case
  a_secret_called() {
    a_word_for_tapes "\"$1\": { \"say\": \"a word\", \"secret\": true }" \
      "up() { echo \"k=\$$1\" > \"\$CACHE/k\"; lay \"\$CACHE/k\" .config/tape/k; }" "\"$1\": \"velvet\""
    echo 'k=old' | put "$BED/attic/.config/tape/k"
    dock plan Attic
    has "other    ~/.config/tape/k"
    has "what differs is not shown"
    hasnt velvet
  }
  for word in word part name verb card; do in_a_bed $word a_secret_called $word; done
}

# What is read into the shell of a plugin, or runs there.
of_the_core() { cat "$here"/programs/run "$here"/programs/*.sh "$here"/helpers/*.sh; }

# Every word that a script of the core sets or reads anywhere, in shell or awk, as a setting of one plugin.
a_setting_may_have_any_name_of_the_core() { # case
  words=$(of_the_core | grep -v '^ *#' | tr -c 'A-Za-z0-9_$={\n' ' ' | tr ' ' '\n' |
    sed -n -e 's/^\${\{0,1\}\([a-z][a-z_]*\).*/\1/p' -e 's/^\([a-z][a-z_]*\)=.*/\1/p' | sort -u | grep -vxE 'data|agents|own_at')
  words="$words
part name verb card there answer why lacking path"
  words=$(printf '%s\n' $words | sort -u)
  settings=
  for word in $words; do settings="$settings${settings:+, }\"$word\": { \"say\": \"a word\", \"is\": \"$word of the card\" }"; done
  a_word_for_tapes "$settings" '
stand() { for _mine in $(cat "$PLUGIN/words"); do eval "[ \"\$$_mine\" = \"$_mine of the card\" ]" || echo "    $_mine is other $1"; done; }
up() {
  stand "at the beginning"
  lay "$PLUGIN/rules.md" .config/tape/rules.md
  link .config/tape Tape
  launcher tape sh "$PLUGIN/tape.sh"
  service tape sleep 1000
  fields .config/tape.json sound.level 4
  item .config/tape.json shelves "\"attic\""
  block .profile "export TAPE=1"
  skill tape-names
  ! dropped name
  stand "at the end"
}
check() { stand "in check"; }
off() { stand "in off"; undo; }' ''
  cp -R Plugins/tape-names/tape-names Plugins/tape-desk/
  put "$BED/attic/.config/tape/rules.md" < Plugins/tape-desk/rules.md
  printf '%s\n' "$words" > Plugins/tape-desk/words
  dock up Attic
  has "works    tape-desk"
  hasnt "is other"
  there "$BED/attic/.config/tape/rules.md"
  # What stood there before goes with a newer version, once a plan has shown it.
  sed '/lay "/d; /item /d' Plugins/tape-desk/linux.sh > "$BED/script"
  cp "$BED/script" Plugins/tape-desk/linux.sh
  dock up Attic
  has "works    tape-desk"
  hasnt "is other"
  gone "$BED/attic/.config/tape/rules.md"
  dock check Attic
  hasnt "is other"
  swap Computers/Attic.json '"tape-desk": {[^}]*}' ''
  dock up Attic
  hasnt "is other"
  hasnt broken
  gone "$BED/attic/.config/tape.json"
}

# A setting has small letters and _, and begins with a letter. So no name of that form is one of the core's own.
the_core_has_no_name_that_a_setting_may_have() { # case
  # The settings that helpers read, and what they tell a script. plugin.awk refuses the last one as a setting.
  meant='agents|data|packages|version|own_at'
  # A zsh reads "path" out of a file of the person, npm alone gets its word, and "$d" and "\$s" are the last line for sed.
  for one in "$here"/programs/run "$here"/programs/*.sh "$here"/helpers/*.sh; do
    grep -v '^ *#' "$one" | sed 's/ path=(\$HOME[^)]*)//; s/ npm_config_cache="//; s/; \$d'"'"'//g; s/\\\$[a-z]//g; s/-v [a-z_]*=//g' > "$BED/one"
    {
      grep -oE '[$][{]?[#]?[a-z][a-z_]*' "$BED/one" | tr -d '${#'
      grep -oE '(^|[;&|({`]|[;&|({] |^ +|then |do |else |! |local |export |unset )[a-z][a-z_]*=' "$BED/one" | sed 's/=$//; s/.*[^a-z_]//'
      grep -oE '(^|[ ;(])for [a-z][a-z_]*( in |;)' "$BED/one" | sed 's/.*for //; s/ in //; s/;//'
      grep -oE '(^ *|while |[;{(] *|&& |[|][|] )(IFS=[^ ]* )?read (-r )?[a-z_ ]*' "$BED/one" | sed 's/.*read //; s/-r //' | tr ' ' '\n' | grep '^[a-z]'
    } | sort -u | grep -vxE "$meant" > "$BED/names"
    [ ! -s "$BED/names" ] || wrong "${one##*/} has names that a setting may have too. Give them a _ in front, or capitals: $(paste -s -d ' ' "$BED/names")"
  done
}

a_setting_that_the_helpers_use_themselves_is_refused() { # case
  a_word_for_tapes '"own_at": { "say": "a word", "is": "" }' 'up() { :; }' ''
  dock plan Attic
  has "tape-desk has a setting own_at, which the helpers use themselves. Give it another name"
  hasnt "comes    tape-desk"
}

a_text_with_a_sign_that_moves_the_cursor_is_refused() { # case
  a_text_with() {
    a_word_for_tapes '"word": { "say": "a word", "opens": true }' 'up() { :; }' "\"word\": \"velvet$1silk\""
    dock plan Attic
    has "tape-desk: word has to stand on one line, without a tab or another control character"
    hasnt silk
  }
  number=0
  for sign in '\r' '\b' '\f' '\u001b[1A' '\n' '\t' '\u007f'; do
    number=$((number + 1))
    in_a_bed $number a_text_with "$sign"
  done
}

# "plan" leaves out a secret among the settings that are other. The one before it ends with a \, before the ' that closes it.
a_setting_that_ends_with_a_backslash_hides_the_secret_behind_it() { # case
  a_word_for_tapes '"folder": { "say": "a folder" }, "pass": { "say": "a word", "secret": true }, "level": { "say": "how loud" }' \
    'up() { :; }' '"folder": "tapes\\", "pass": "velvet", "level": "4"'
  dock up Attic
  has "works    tape-desk"
  swap Computers/Attic.json velvet satin
  swap Computers/Attic.json '"4"' '"it'"'"'s 5\\\\"'
  dock plan Attic
  has "pass is other, and is not shown"
  has "before   level='4'"
  has "after    level='it'\\''s 5\\'"
  hasnt velvet
  hasnt satin
}

a_secret_is_hidden_in_the_way_a_file_writes_it() { # case
  a_word_for_tapes '"word": { "say": "a word", "secret": true }' 'up() {
  printf "k=%s\n" "$(quoted "$word")" > "$CACHE/json"
  lay "$CACHE/json" .config/tape/json
  fields .config/tape.json sound "$(quoted "$word")"
  launcher tape echo "$word"
}' '"word": "vel\"v\\et'"'"'s"'
  for one in .config/tape/json .oma/bin/tape; do echo old | put "$BED/attic/$one"; done
  echo '{ "sound": "old" }' | put "$BED/attic/.config/tape.json"
  dock plan Attic
  has "other    ~/.config/tape/json"
  has "other    field sound in ~/.config/tape.json"
  has "other    command ~/.oma/bin/tape"
  hasnt "vel"
}

# A unit of systemd doubles % and $, and one way of writing can stand within another.
a_secret_is_hidden_in_a_unit_and_in_json_within_a_shell() { # case
  hidden_as() {
    a_word_for_tapes '"word": { "say": "a word", "secret": true }' 'up() {
  launcher tape echo "{\"k\": $(quoted "$word")}"
  service tape sleep "$word"
}' "\"word\": \"$1\""
    echo old | put "$BED/attic/.oma/bin/tape"
    printf '[Service]\nExecStart=/usr/bin/env "sleep" "4"\n' | put "$BED/attic/.config/systemd/user/tape.service"
    dock plan Attic
    has "other    command ~/.oma/bin/tape"
    has "other    service tape"
    hasnt vel
  }
  number=0
  for word in 'vel%vet' 'vel$vet' 'vel\"v%et' "vel\\\"v'et" 'vel\\\\v&<et'; do
    number=$((number + 1))
    in_a_bed $number hidden_as "$word"
  done
}

# Another tool may write a letter as its number.
what_differs_hides_a_secret_however_a_line_writes_it() { # case
  : > "$BED/old"
  hides() { # secret, line, "" or no
    printf '%s\n' "$1" > "$BED/secrets"
    printf 'first\n%s\n' "$2" > "$BED/new"
    said=$(_OLD=$BED/old _NEW=$BED/new _NAME= _SECRETS=$BED/secrets LC_ALL=C awk -v op=lines -f "$here/programs/difference.awk")
    if [ -z "${3:-}" ]; then hasnt "${2#k = }"; else has "$2"; fi
  }
  hides 'velé%x' 'k = "vel\u00e9%x"'
  hides 'vel<&vet' 'k = "vel\u003c\u0026vet"'
  hides 'vel"&vet' 'k = <a b="vel&quot;&amp;vet"/>'
  hides "it's" "k = 'it'\\''s'"
  hides velvet 'k = satin %% $$ é' no
  hides '"' 'k = satin' no
}

# In the letters of the person and without any, because each awk then counts and writes in another way.
a_text_is_read_as_json_says() { # case
  long=$(printf '%0600d' 0 | sed 's/0/é/g')
  read_with() {
    export LC_ALL=$1
    a_word_for_tapes '"word": { "say": "a word" }, "half": { "say": "a word" }, "old": { "say": "a word", "is": "1\r2\b3\f4" }, "none": { "say": "a word" }, "long": { "say": "a word" }' \
      'up() { printf "%s\n" "$word" "$half" "$old" "$none" "$long" > "$CACHE/words"; lay "$CACHE/words" .config/tape/words; }' \
      '"word": "\ud83d\ude00 \uD834\uDD1E \u00e9 \u2014 \/ é", "half": "a\ud83d b\uDE00 \ud83d\u0041", "none": "a\u0000b", "long": "x'"$long"'"'
    dock up Attic
    is "$ended" 0 "the end of up with the letters of $1"
    has "works    tape-desk"
    {
      printf '\360\237\230\200 \360\235\204\236 \303\251 \342\200\224 / \303\251\n'
      printf '%s\n' 'a\ud83d b\ude00 \ud83dA'
      printf '1\r2\b3\f4\n'
      printf '%s\n' 'a\u0000b' "x$long"
    } > "$BED/words"
    cmp "$BED/words" "$BED/attic/.config/tape/words" || wrong "the words with the letters of $1"
  }
  for letters in C C.UTF-8; do in_a_bed $letters read_with $letters; done
}

what_a_json_file_holds_beside_a_field_stays_to_the_byte() { # case
  beside='"a\ud83d": "\ud83d\ude00\r\b\f\n\t\/\u0000\u00E9", "a\ud83e": "\uDE00", "é😀": ["\ud83d", 1.0e2]'
  a_field_with() {
    export LC_ALL=$1
    a_word_for_tapes '' 'up() { fields .config/tape.json sound.level 4; }' ''
    printf '{\n  %s\n}\n' "$beside" | put "$BED/attic/.config/tape.json"
    cp "$BED/attic/.config/tape.json" "$BED/before"
    dock up Attic
    has "works    tape-desk"
    is "$(sed -n 2p "$BED/attic/.config/tape.json")" "  $beside," "what stands beside the field"
    swap Computers/Attic.json '"tape-desk": {[^}]*}' ''
    dock up Attic
    cmp "$BED/before" "$BED/attic/.config/tape.json" || wrong "the file is other after the field went"
  }
  for letters in C C.UTF-8; do in_a_bed $letters a_field_with $letters; done
}

# Invented: a tar that knows the two words of a Mac, and notes that it got them.
the_tar_of_a_mac_packs_no_extra_about_its_files() { # case
  fleet
  put "$BED/tools/tar" <<END
#!/bin/sh
case "\$1 \$2" in "--no-xattrs --no-mac-metadata") shift 2; echo "\$*" >> "$BED/plain" ;; esac
exec /usr/bin/tar "\$@"
END
  chmod +x "$BED/tools/tar"
  dock up Attic
  is "$ended" 0 "the end of up"
  has "works    lamp, tape-names"
  is "$(grep -c -- '-cf - \.' "$BED/plain")" 2 "what was sent without it"
}

a_computer_in_the_private_network_is_not_asked_to_join() { # case
  fleet
  on_desk '"tailscale": {}'
  dock plan Desk
  has "comes    tailscale"
  hasnt "joins the private network"
  : | put "$BED/desk/.tools/no-network"
  dock plan Desk
  has "* opens    tailscale: The computer joins the private network."
}

# A plugin that changes the system stands on the card of Desk itself, never in a set.
on_desk() { # the plugins, as in "awake": {}
  swap Computers/Desk.json '"sets": \["Everyday"\][^}]*}.*' "\"sets\": [\"Everyday\"], \"plugins\": { $1 } }"
}

# What "tailscale status --json" says on a computer: itself, and Attic as its peer. $1 is the day on which its key ends.
network() {
  put "$BED/desk/.tools/status.json" <<END
{
  "BackendState": "Running",
  "Self": {
    "DNSName": "desk.example.ts.net.",
    "Online": true,
    "KeyExpiry": "$1T12:00:00Z"
  },
  "Peer": {
    "nodekey:1": {
      "DNSName": "attic.example.ts.net.",
      "Online": false,
      "KeyExpiry": "2001-01-01T12:00:00Z"
    }
  }
}
END
}

a_service_is_found_by_its_name() { # case
  fleet
  swap Sets/Everyday.json '"tape-names": {}' '"tape-names": {}, "tailscale": { "services": ["speech=Desk:8300 Turns text into speech", "tapes=Attic:8400 Lists the tapes"] }'
  on_desk '"tailscale": {}'
  network 2999-01-01
  : | put "$BED/web/desk.example.ts.net:8300"
  dock up Desk
  has "works    "
  address() { said=$(HOME=$BED/desk "$BED/desk/.oma/bin/address" "$@" 2>&1); ended=$?; }
  address speech
  is "$said" "https://desk.example.ts.net:8300" "the address"
  address tapes
  is "$ended $said" "1 tapes is off: Attic is not on now." "a computer that is off"
  address
  has "speech  answers  https://desk.example.ts.net:8300  Turns text into speech"
  has "tapes  off      (Attic is not on now)  Lists the tapes"
}

a_key_that_ends_and_an_old_name_are_said_in_time() { # case
  fleet
  on_desk '"tailscale": {}'
  network 2999-01-01
  dock up Desk
  hasnt "waits"
  hasnt "broken"
  network 2001-01-01
  echo '    "desk.old.example.ts.net:4600": {' | put "$BED/desk/.tools/serve.json"
  dock check Desk
  has "The key of Desk in the private network ends on 2001-01-01."
  has "still shared under its old name desk.old.example.ts.net"
}

# What a person wrote into the settings of an agent program, hooks of their own included.
own_settings() {
  put "$BED/desk/.claude/settings.json" <<'END'
{
    "theme": "dark",
    "permissions": { "allow": ["Bash(ls:*)"] },
    "hooks": {
        "SessionStart": [ { "hooks": [ { "type": "command", "command": "echo \"mine\"" } ] } ]
    }
}
END
}

agent_settings() {
  swap Sets/Everyday.json '"tape-names": {} }' '"tape-names": {}, "claude-code": { "ask": false, "model": "fable", "context": 200000, "memory": false }, "codex": { "ask": false }, "copilot": { "skill_room": 40000 } }'
}

fields_are_set_beside_those_of_the_person_and_off_puts_back() { # case
  fleet
  own_settings
  cp "$BED/desk/.claude/settings.json" "$BED/before"
  echo 'alias ll="ls -l"' > "$BED/desk/.profile"
  agent_settings
  dock plan Desk
  has "* means    claude-code: Claude Code on this computer will run commands and change files without asking first"
  dock up Desk
  said=$(cat "$BED/desk/.claude/settings.json")
  has '"theme": "dark",'
  has '"allow": ["Bash(ls:*)"], "defaultMode": "bypassPermissions"'
  has '"command": "echo \"mine\""'
  has '"autoCompactWindow": 200000'
  has '"autoMemoryEnabled": false'
  said=$(cat "$BED/desk/.codex/config.toml")
  has '"approval_policy": "never"'
  is "$(sed -n 2p "$BED/desk/.profile")" "export SKILL_CHAR_BUDGET=40000" "the line in .profile"
  before=$(all_of desk)
  dock up Desk
  same "$before" "$(all_of desk)" "the second up changed something"
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Desk
  same "$(cat "$BED/before")" "$(cat "$BED/desk/.claude/settings.json")" "the settings of the person are not as before"
  is "$(cat "$BED/desk/.profile")" 'alias ll="ls -l"' ".profile"
  gone "$BED/desk/.codex/config.toml"
  # Copilot has its marketplaces in there, so the file was not made for this, and stays.
  is "$(tr -d ' \n' < "$BED/desk/.copilot/settings.json")" "{}" "the settings of Copilot"
}

a_field_of_the_person_waits_and_a_changed_one_is_not_put_back() { # case
  fleet
  echo '{ "model": "opus" }' | put "$BED/desk/.claude/settings.json"
  agent_settings
  dock up Desk
  has "waits    claude-code: On Desk the field model in ~/.claude/settings.json is set already"
  said=$(cat "$BED/desk/.claude/settings.json")
  has '{ "model": "opus",'
  hasnt "autoMemoryEnabled"
  echo '{}' > "$BED/desk/.claude/settings.json"
  dock up Desk
  swap "$BED/desk/.claude/settings.json" '"fable"' '"haiku"'
  dock check Desk
  has "somebody has changed the field model"
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Desk
  has "left model in ~/.claude/settings.json"
  is "$(tr -d ' \n' < "$BED/desk/.claude/settings.json")" '{"model":"haiku"}' "what is left"
}

broken_settings_are_said_and_not_touched() { # case
  fleet
  echo '{ "theme": ' | put "$BED/desk/.claude/settings.json"
  agent_settings
  dock up Desk
  has "~/.claude/settings.json cannot be read"
  is "$(cat "$BED/desk/.claude/settings.json")" '{ "theme": ' "the broken file"
  # Nobody can tell which of two a program reads.
  echo "{ \"model\": 1, \"model\": 2 }" > "$BED/desk/.claude/settings.json"
  dock up Desk
  has "~/.claude/settings.json has a field twice"
  said=$(cat "$BED/desk/.claude/settings.json")
  has '{ "model": 1, "model": 2'
}

beside_a_field_that_stands_twice_nothing_is_taken_out() { # case
  shelf
  file=$BED/attic/Shelf/a.json
  while IFS='|' read -r field words text; do
    shelf_makes "fields Shelf/a.json $field 4"
    echo '{}' | put "$file"
    dock up Attic
    has "works    shelf"
    echo "$text" > "$file"
    shelf_off
    has "$words"
    is "$(cat "$file")" "$text" "the file"
    has "still there: field"
    # Once it is mended, the field goes.
    echo "{ \"$field\": 4, \"deny\": [2] }" | sed 's/"box.level": 4/"box": { "level": 4 }/' > "$file"
    dock up Attic
    has "shelf: gone"
    is "$(tr -d ' \n' < "$file")" '{"deny":[2]}' "what is left"
    shelf_again
  done <<'END'
level|~/Shelf/a.json has the field deny twice, so nothing in it was changed|{ "level": 4, "deny": [1], "mine": true, "deny": [2] }
level|~/Shelf/a.json has the field deny twice, so nothing in it was changed|{ "deny": [1], "level": 4, "mine": true, "deny": [2] }
box.level|~/Shelf/a.json has the field deny twice, so nothing in it was changed|{ "box": { "level": 4 }, "deny": [1], "mine": true, "deny": [2] }
box.level|because the file cannot be read|{ "box": { "level": 4 }, "mine": true, "box": { "level": 4 } }
END
}

codex_trusts_the_hooks_of_what_it_was_given_and_again_after_a_change() { # case
  fleet
  dock up Desk
  has "lamp: trusted the hooks of lamp in codex"
  dock up Desk
  hasnt "trusted the hooks"
  echo two > "$BED/hook"
  dock up Desk
  has "trusted the hooks of lamp in codex"
}

the_folder_of_commands_comes_first_for_agents_and_goes_with_the_last_command() { # case
  fleet
  export SHELL=/bin/bash
  own_settings
  cp "$BED/desk/.claude/settings.json" "$BED/before"
  echo 'alias ll="ls -l"' > "$BED/desk/.bashrc"
  echo 'echo old' | put "$BED/desk/.local/bin/mine"
  dock up Desk
  has "works    lamp, tape-names"
  said=$(cat "$BED/desk/.claude/settings.json")
  has '"command": "echo \"mine\""'
  has 'CLAUDE_ENV_FILE'
  said=$(cat "$BED/desk/.copilot/settings.json")
  has "\"PATH\": \"$BED/desk/.oma/bin:"
  hasnt "BASH_ENV"
  said=$(env -i HOME="$BED/desk" PATH=/usr/bin:/bin bash -ic 'echo "$PATH"' 2>/dev/null)
  is "$said" "/usr/bin:/bin:$BED/desk/.oma/bin" "the PATH of their own terminal"
  said=$(env -i HOME="$BED/desk" PATH=/usr/bin:/bin bash -lic 'echo "$PATH"' 2>/dev/null)
  case $said in *.oma/bin:*) wrong "a sign-in has the folder before others: $said" ;; *".oma/bin") ;; *) wrong "a sign-in does not find the folder: $said" ;; esac
  for how in -lc -lic; do
    said=$(env -i HOME="$BED/desk" PATH=/usr/bin:/bin OMA_AGENT=yes bash $how 'echo "$PATH"' 2>/dev/null)
    is "${said%%:*}" "$BED/desk/.oma/bin" "the first folder of an agent's bash $how"
  done
  for one in .claude/settings.json .copilot/settings.json .codex/config.toml; do
    # Claude Code gets it by its hook.
    said=$(cat "$BED/desk/$one")
    has "OMA_AGENT"
  done
  said=$(env -i HOME="$BED/desk" SSH_CLIENT=x PATH=/usr/bin:/bin bash -c 'echo "$PATH"')
  has "$BED/desk/.oma/bin:"
  before=$(all_of desk)
  dock up Desk
  same "$before" "$(all_of desk)" "the second up changed something"
  cp "$BED/desk/.bashrc" "$BED/bashrc"
  echo 'PATH=/theirs:$PATH' >> "$BED/desk/.bashrc"
  dock check Desk
  hasnt "over ssh"
  cp "$BED/bashrc" "$BED/desk/.bashrc"
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock plan Desk
  has "  goes     agents: what made them find the commands in ~/.oma/bin first: an entry in the settings of Claude Code, of Copilot and of Codex, and a block in ~/.bashrc"
  dock up Desk
  same "$(cat "$BED/before")" "$(cat "$BED/desk/.claude/settings.json")" "the settings of the person are not as before"
  is "$(cat "$BED/desk/.bashrc")" 'alias ll="ls -l"' ".bashrc"
  is "$(cat "$BED/desk/.local/bin/mine")" "echo old" "a command of the person"
  gone "$BED/desk/.oma/loading-dock/env.sh"
  gone "$BED/desk/.profile"
  said=$(cat "$BED/desk/.claude/settings.json" "$BED/desk/.copilot/settings.json")
  hasnt "OMA_AGENT"
  # Copilot has its marketplaces in there, so the file was not made for this, and stays.
  is "$(tr -d ' \n' < "$BED/desk/.copilot/settings.json")" "{}" "the settings of Copilot"
  gone "$BED/desk/.codex/config.toml"
  is "$(cd "$BED/desk/.oma" && find . -type d -empty)" "" "empty folders of Loading Dock"
}

only_awake() {
  fleet "$1"
  echo '{ "plugins": {} }' > Sets/Everyday.json
  on_desk '"awake": {}'
  swap Computers/Attic.json '"lamp": {[^}]*}' ''
  mkdir -p "$BED/desk/.tools"
}

awake_asks_for_the_lid_of_a_linux_laptop_only() { # case
  only_awake linux
  echo laptop > "$BED/desk/.tools/chassis"
  export AWAKE_ROOT="$BED/desk/root"
  echo "'suspend'" > "$BED/desk/.tools/idle"
  dock up
  has "waits    awake: Type on Desk: sudo sh -c"
  hasnt "Type on Attic"
  is "$(cat "$BED/desk/.tools/idle")" "'nothing'" "GNOME"
  echo ignore > "$BED/desk/.tools/HandleLidSwitchExternalPower"
  dock check Desk
  has "works    awake"
  on_desk ''
  dock up Desk
  is "$(cat "$BED/desk/.tools/idle")" "'suspend'" "GNOME after off"
  hasnt "sudo sh -c"
  on_desk '"awake": {}'
  dock up Desk
  mkdir -p "$AWAKE_ROOT/etc/systemd/logind.conf.d"
  : > "$AWAKE_ROOT/etc/systemd/logind.conf.d/zz-awake.conf"
  on_desk ''
  dock up Desk
  has "type on Desk: sudo sh -c 'rm /etc/systemd/logind.conf.d/zz-awake.conf"
}

awake_asks_until_a_mac_does_not_sleep_on_its_charger() { # case
  only_awake macos
  echo 10 > "$BED/desk/.tools/sleep"
  dock up Desk
  has "waits    awake: Type on Desk: sudo pmset -c sleep 0"
  echo 0 > "$BED/desk/.tools/sleep"
  dock check Desk
  has "works    awake"
  on_desk ''
  dock up Desk
  has "type on Desk: sudo pmset -c sleep 10"
}

# A closed laptop on its charger, with the program loaded into this shell, so that a test takes its looks one by one.
lid() {
  export HOME="$BED/desk" AWAKE_ROOT="$BED/desk/root"
  mkdir -p "$HOME/.tools" "$AWAKE_ROOT/var/run"
  echo Yes > "$HOME/.tools/lid"
  echo AC > "$HOME/.tools/power"
  . "$here/Plugins/awake/lid.sh"
}

# What pmset was told since the last time.
told() { cat "$HOME/.tools/pmset.log" 2>/dev/null; rm -f "$HOME/.tools/pmset.log"; }

awake_keeps_a_closed_mac_up_on_its_charger_alone() { # case
  lid
  step > /dev/null; step > /dev/null; step > /dev/null
  is "$(told)" "-a disablesleep 1
displaysleepnow" "on the charger"
  echo Battery > "$HOME/.tools/power"
  step > /dev/null
  is "$(told)" "-a disablesleep 0
sleepnow" "with the charger pulled"
}

awake_lets_a_hot_closed_mac_sleep() { # case
  lid
  step > /dev/null; step > /dev/null
  told > /dev/null
  echo 3 > "$HOME/.tools/heat"
  step > /dev/null; step > /dev/null
  is "$(told)" "-a disablesleep 0
sleepnow" "when hot"
  echo 0 > "$HOME/.tools/heat"
  step > /dev/null
  is "$(told)" "" "cool for a moment"
}

awake_has_a_guard_for_a_silent_program() { # case
  lid
  echo Battery > "$HOME/.tools/power"
  : > "$HOME/.tools/held"
  touch "$beat"
  guard > /dev/null
  is "$(told)" "" "while the program speaks"
  rm "$beat"
  guard > /dev/null
  is "$(told)" "-a disablesleep 0
sleepnow" "after a restart without the program"
}

awake_works_on_a_mac_laptop_only_while_its_program_runs() { # case
  only_awake macos
  echo No > "$BED/desk/.tools/lid"
  export AWAKE_ROOT="$BED/desk/root"
  dock up Desk
  has "waits    awake: Type on Desk: sudo sh '"
  script=$BED/desk/.oma/loading-dock/data/awake/plugin/lid.sh
  copy="$AWAKE_ROOT/Library/Application Support/loading-dock/awake/awake"
  HOME=$BED/desk sh "$script" on > /dev/null
  dock check Desk
  has "works    awake"
  echo '# older' >> "$copy"
  dock check Desk
  has "waits    awake: Type on Desk: sudo sh '"
  on_desk ''
  dock up Desk
  has "type on Desk: sudo sh '$copy' off"
  HOME=$BED/desk sh "$copy" off > /dev/null
  gone "$AWAKE_ROOT/Library/Application Support/loading-dock"
  gone "$AWAKE_ROOT/Library/LaunchDaemons/awake.plist"
  gone "$BED/desk/.tools/held"
}

the_own_terminal_gets_the_folder_last_unless_the_card_refuses() { # case
  fleet
  export SHELL=/bin/zsh
  printf 'alias ll="ls -l"' > "$BED/desk/.zshrc"
  dock plan Desk
  has "  comes    terminal: your own terminal finds the commands in ~/.oma/bin too, after all of yours"
  has "  comes    agents: they find the commands in ~/.oma/bin first, by an entry in the settings of Claude Code, of Copilot and of Codex, and a block in ~/.zshenv"
  dock up Desk
  is "$(tail -n 2 "$BED/desk/.zshrc" | sed -n 1p | grep -c 'PATH="$PATH:$HOME/.oma/bin"')" 1 "the line at the end of .zshrc"
  dock plan Desk
  hasnt "terminal:"
  swap Computers/Desk.json '"sets"' '"terminal": false, "sets"'
  dock plan Desk
  has "  goes     terminal: your own terminal no longer searches ~/.oma/bin"
  dock up Desk
  has "works    lamp, tape-names"
  is "$(cat "$BED/desk/.zshrc"; echo .)" 'alias ll="ls -l".' ".zshrc as it was"
  is "$(grep -c OMA_AGENT "$BED/desk/.zlogin")" 1 "the line for agents in .zlogin"
  there "$BED/desk/.oma/bin/lamp"
  dock plan Desk
  hasnt "terminal:"
}

codex_gets_its_field_back_before_its_program_goes() { # case
  fleet
  export SHELL=/bin/bash
  put "$BED/web/install.sh" <<'END'
mkdir -p ~/.local/bin; cp "$BED/codex" ~/.local/bin/codex
END
  mv "$BED/tools/codex" "$BED/codex"
  put Plugins/codex/plugin.json <<'END'
{ "plugin": 1, "what": "Codex", "agent_program": true }
END
  put Plugins/codex/linux.sh <<'END'
up() { have codex || installer sh https://codex.example/install.sh; }
off() { undo; brought || return 0; rm "$HOME/.local/bin/codex"; }
END
  swap Sets/Everyday.json '"tape-names": {} }' '"tape-names": {}, "codex": {} }'
  dock up Desk
  said=$(cat "$BED/desk/.codex/config.toml")
  has "BASH_ENV"
  swap Sets/Everyday.json ', "codex": {}' ''
  dock up Desk
  gone "$BED/desk/.local/bin/codex"
  said=$(cat "$BED/desk/.codex/config.toml")
  hasnt "BASH_ENV"
}

a_field_in_a_file_that_cannot_be_read_is_not_gone() { # case
  fleet
  export SHELL=/bin/bash
  swap Sets/Everyday.json '"tape-names": {} }' '"tape-names": {}, "claude-code": { "ask": false } }'
  dock up Desk
  echo '// mine' >> "$BED/desk/.claude/settings.json"
  swap Sets/Everyday.json ', "claude-code": { "ask": false }' ''
  dock up Desk
  has "claude-code: still there: field"
  hasnt "claude-code: gone"
  # The same when it is Codex that does not answer while "up" goes over its field: it stays on the list.
  cp "$BED/tools/codex" "$BED/codex.real"
  swap "$BED/tools/codex" '= app-server \]; then' '= app-server ]; then exit 1;'
  swap Sets/Everyday.json 'warm' 'cold'
  dock up Desk
  has "config.toml cannot be read"
  cp "$BED/codex.real" "$BED/tools/codex"
  dock up Desk
  is "$(grep -c BASH_ENV "$BED/desk/.oma/loading-dock/shell/made")" 1 "BASH_ENV on the list once Codex answers again"
}

a_sign_in_of_an_agent_has_the_folder_first_and_the_persons_own_does_not() { # case
  fleet
  export SHELL=/bin/bash
  printf '. "$HOME/.profile"\nPATH=/own/bin:$PATH\n' > "$BED/desk/.bash_profile"
  echo 'PATH=/more/bin:$PATH' > "$BED/desk/.profile"
  dock up Desk
  # Only the folders of this test: the system's own files add others.
  signs_in() {
    env -i HOME="$BED/desk" PATH=/usr/bin:/bin "$@" 2>/dev/null </dev/null | while IFS= read -r line; do
      printf '%s\n' "$line" | tr ':' '\n' | grep -E '^(/venv|/own|/more)/bin$|/\.oma/bin$' | tr '\n' ' '
      echo
    done
  }
  said=$(signs_in OMA_AGENT=yes bash -lc 'echo "$PATH"; PATH=/venv/bin:$PATH BASH_ENV=$HOME/.oma/loading-dock/env.sh bash -c "echo \$PATH"')
  is "$said" "$BED/desk/.oma/bin /own/bin /more/bin 
/venv/bin $BED/desk/.oma/bin /own/bin /more/bin " "an agent's sign-in and a venv in it"
  is "$(signs_in bash -lc 'echo "$PATH"')" "/own/bin /more/bin " "the person's sign-in without -i"
  is "$(signs_in OMA_AGENT=yes dash -c '. "$HOME/.profile"; echo "$PATH"')" "/more/bin " "a dash that reads .profile alone"
  # The card refuses the person's terminal, and agents keep theirs.
  swap Computers/Desk.json '"sets"' '"terminal": false, "sets"'
  dock up Desk
  hasnt "waits"
  is "$(signs_in bash -lic 'echo "$PATH"')" "/own/bin /more/bin " "their terminal with terminal false"
  is "$(signs_in OMA_AGENT=yes bash -lic 'echo "$PATH"')" "$BED/desk/.oma/bin /own/bin /more/bin " "an agent's with terminal false"
  # A file that ends early never comes to the block.
  { echo 'return 0'; cat "$BED/desk/.bash_profile"; } > "$BED/early"
  cp "$BED/early" "$BED/desk/.bash_profile"
  said_so="a shell of an agent that signs in does not look into ~/.oma/bin first. See what ends ~/.bash_profile early"
  # "up" signs in once, and "check" never does: it says what was found, as long as the file is the same.
  { echo 'echo x >> "$HOME/ran"'; cat "$BED/early"; } > "$BED/desk/.bash_profile"
  dock up Desk
  has "$said_so"
  dock check Desk
  has "$said_so"
  is "$(cat "$BED/desk/ran")" x "how often it signed in"
  sed '/^return 0$/d' "$BED/desk/.bash_profile" > "$BED/early"
  cp "$BED/early" "$BED/desk/.bash_profile"
  dock check Desk
  hasnt "waits"
  dock up Desk
  hasnt "waits"
}

a_zsh_gets_its_blocks_where_it_reads() { # case
  fleet
  put "$BED/zsh" <<'EOF'
#!/bin/sh
# Invented: a zsh whose .zshenv sets ZDOTDIR. It puts the folder first when its .zlogin says so.
folder=$(cat "$BED/zdotdir")
echo "ZDOTDIR is $folder"
[ "$1" != -c ] || { echo "PATH is /usr/bin:$HOME/.oma/bin:/bin"; exit; }
! grep -qs OMA_AGENT "$folder/.zlogin" || { echo "PATH is $HOME/.oma/bin:/usr/bin"; exit; }
echo "PATH is /usr/bin"
EOF
  # It runs with an empty environment.
  swap "$BED/zsh" '\$BED' "$BED"
  chmod +x "$BED/zsh"
  export SHELL=$BED/zsh
  mine="$BED/desk/.config/my zsh"
  echo "$mine/" > "$BED/zdotdir"
  echo 'alias a=b' | put "$mine/.zshrc"
  dock plan Desk
  has "a block in ~/.zshenv and in ~/.config/my zsh/.zlogin"
  dock up Desk
  hasnt "waits"
  is "$(cat "$mine/.zshrc" "$mine/.zlogin" | grep -c '^# >>>')" 2 "the blocks"
  gone "$BED/desk/.zlogin"
  gone "$BED/desk/.zshrc"
  # In a folder where nobody may write nothing is laid, and nothing waits for good.
  echo /dev/null/zsh > "$BED/zdotdir"
  dock up Desk
  hasnt "waits"
  hasnt "broken"
  is "$(cat "$mine/.zshrc")" 'alias a=b' "the person's .zshrc"
  gone "$mine/.zlogin"
}

older_install_with_links() { # before, after or again: when the links were laid
  fleet
  export SHELL=/bin/bash
  mkdir -p "$BED/desk/dots" "$BED/desk/.claude" "$BED/desk/.codex"
  echo 'alias a=b' > "$BED/desk/.bashrc"
  echo 'export TAPE=1' > "$BED/desk/.profile"
  echo '{ "model": "x" }' | tee "$BED/desk/.claude/settings.json" > "$BED/desk/.codex/config.toml"
  become_links() {
    for one in .bashrc .profile .claude .codex; do
      [ -L "$BED/desk/$one" ] || mv "$BED/desk/$one" "$BED/desk/dots/$one"
      ln -sfn "dots/$one" "$BED/desk/$one"
    done
  }
  [ $1 = after ] || become_links
  dock up Desk
  has "works    lamp, tape-names"
  # As 0.0.15 left it: no way noted, the block without the line for agents, and what was made around a field noted elsewhere.
  made=$BED/desk/.oma/loading-dock/shell
  mv "$made/folders" "$BED/folders"
  for one in "$BED/desk/.profile" "$made/ends$BED/desk/.profile"; do
    grep -v OMA_AGENT "$one" > "$BED/older"
    cat "$BED/older" > "$one"
  done
  env=$made/fields$BED/desk/.copilot/settings.json/env
  mv "$env.OMA_AGENT.parents" "$env.PATH.parents"
  set=$made/fields$BED/desk/.codex/config.toml/shell_environment_policy.set
  mv "$set.OMA_AGENT.tables" "$set.BASH_ENV.tables"
  find "$made" -exec touch -t 202601010000 {} +
  [ $1 = before ] || become_links
  dock up Desk
  has "works    lamp, tape-names"
  hasnt "waits"
  is "$(grep -c OMA_AGENT "$BED/desk/.profile")" 1 "the renewed block"
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Desk
  is "$(cat "$BED/desk/.bashrc" "$BED/desk/.profile" "$BED/desk/.claude/settings.json" "$BED/desk/.codex/config.toml")" 'alias a=b
export TAPE=1
{ "model": "x" }
{ "model": "x" }' "the files of the person"
  is "$(tr -d ' \n' < "$BED/desk/.copilot/settings.json")" "{}" "the settings of Copilot"
  for one in .bashrc .profile .claude .codex; do is "$(readlink "$BED/desk/$one")" "dots/$one" "the link"; done
}

a_block_at_the_end_goes_and_the_one_it_replaced_comes_back() { # case
  shelf
  shelf_makes 'block Shelf/rc "TAPE=1" end'
  dock up Attic
  dock up Attic
  has "works    shelf"
  shelf_off
  has "shelf: gone"
  gone "$BED/attic/Shelf/rc"
  gone "$(notes_of shelf)"
  # One of the person under our marks, which a yes replaces, and a file that a yes moves aside.
  printf '%s\n' first '# >>> loading-dock: shelf, at the end >>>' TAPE=9 '# <<< loading-dock: shelf, at the end <<<' last > "$BED/attic/Shelf/rc"
  echo mine > "$BED/attic/Shelf/one"
  before=$(cat "$BED/attic/Shelf/rc" "$BED/attic/Shelf/one")
  echo ours > Plugins/shelf/one
  shelf_makes 'block Shelf/rc "TAPE=1" end; lay "$PLUGIN/one" Shelf/one'
  shelf_again
  agreed
  has "works    shelf"
  is "$(tail -n 2 "$BED/attic/Shelf/rc" | head -n 1)" TAPE=1 "the block at the end"
  shelf_off
  has "shelf: gone"
  same "$before" "$(cat "$BED/attic/Shelf/rc" "$BED/attic/Shelf/one")" "the files of the person are not as before"
  gone "$(notes_of shelf)"
}

an_older_install_behind_links_is_renewed_and_taken_off() { # case
  older_install_with_links before
}

an_older_install_whose_files_became_links_is_renewed_and_taken_off() { # case
  older_install_with_links after
}

an_older_install_whose_links_were_laid_again_is_renewed_and_taken_off() { # case
  older_install_with_links again
}

beside_a_file_of_the_person_only_our_own_name_is_written() { # case
  shelf
  echo ours > Plugins/shelf/one
  shelf_makes 'lay "$PLUGIN/one" Shelf/one; fields Shelf/a.json level 4; item Shelf/b.json reels 7; block Shelf/rc "TAPE=1"'
  mkdir -p "$BED/attic/Shelf"
  echo keep > "$BED/attic/target"
  echo '{ "mine": 1 }' | tee "$BED/attic/Shelf/a.json" > "$BED/attic/Shelf/b.json"
  echo mine > "$BED/attic/Shelf/rc"
  for one in one a.json b.json rc; do
    case $one in one | rc) echo keep > "$BED/attic/Shelf/$one.new" ;; *) ln -s ../target "$BED/attic/Shelf/$one.new" ;; esac
    ln -s ../target "$BED/attic/Shelf/$one.loading-dock-new"
  done
  theirs_too() {
    is "$(cat "$BED/attic/target" "$BED/attic/Shelf/"*.new | paste -s -d ' ' -)" "keep keep keep keep keep" "$1"
    is "$(find "$BED/attic" -name '*.loading-dock-new' -o -name half)" "" "what is left beside them, $1"
  }
  dock up Attic
  has "works    shelf"
  theirs_too "after up"
  echo newer > Plugins/shelf/one
  # What a cut left goes with the next "up", also where that writes nothing. A note that was cut short takes nothing away.
  echo half > "$BED/attic/Shelf/gone.loading-dock-new"
  echo "$BED/attic/Shelf/gone.loading-dock-new" > "$BED/attic/.oma/loading-dock/half"
  dock up Attic
  theirs_too "after a newer one"
  printf '%s' "$BED/attic/Shelf/rc" > "$BED/attic/.oma/loading-dock/half"
  shelf_off
  theirs_too "after off"
  is "$(cat "$BED/attic/Shelf/a.json" "$BED/attic/Shelf/b.json" "$BED/attic/Shelf/rc" | paste -s -d ' ' -)" '{ "mine": 1 } { "mine": 1 } mine' "their files"
}

a_link_that_led_nowhere_stays_when_the_file_made_there_goes() { # case
  shelf
  shelf_makes 'fields .a level 4; item .b reels 7; block .c "TAPE=1"'
  for one in a b c; do ln -s "dots/$one" "$BED/attic/.$one"; done
  dock up Attic
  has "works    shelf"
  is "$(ls "$BED/attic/dots" | paste -s -d ' ' -)" "a b c" "the files behind the links"
  shelf_off
  is "$(ls "$BED/attic/dots")" "" "what is left behind the links"
  for one in a b c; do is "$(readlink "$BED/attic/.$one")" "dots/$one" "the link"; done
}

the_block_of_an_older_loading_dock_gets_the_line_for_agents() { # case
  fleet
  export SHELL=/bin/bash
  echo 'export TAPE=1' > "$BED/desk/.profile"
  dock up Desk
  made=$BED/desk/.oma/loading-dock/shell
  # As 0.0.15 left it: the line for the terminal alone.
  for one in "$BED/desk/.profile" "$made/ends$BED/desk/.profile"; do
    grep -v OMA_AGENT "$one" > "$BED/older"
    cp "$BED/older" "$one"
  done
  dock plan Desk
  has "  comes    agents: a shell of theirs that signs in finds the commands in ~/.oma/bin first too"
  hasnt "somebody has changed"
  dock up Desk
  is "$(sed -n 1p "$BED/desk/.profile")" "export TAPE=1" "the line of the person"
  is "$(grep -c '^# >>> loading-dock: loading-dock, at the end' "$BED/desk/.profile")" 1 "one block at the end"
  is "$(grep -c OMA_AGENT "$BED/desk/.profile")" 1 "the line for agents"
  dock plan Desk
  hasnt "that signs in"
}

the_folder_comes_first_once_and_a_venv_stays_before_it() { # case
  fleet
  export SHELL=/bin/bash
  dock up Desk
  env_sh=$BED/desk/.oma/loading-dock/env.sh
  said=$(env -i HOME="$BED/desk" PATH=/usr/bin:/bin:"$BED/desk/.oma/bin" BASH_ENV="$env_sh" bash -c 'echo "$PATH"; PATH=/venv/bin:$PATH bash -c "echo \$PATH"')
  is "$said" "$BED/desk/.oma/bin:/usr/bin:/bin:$BED/desk/.oma/bin
/venv/bin:$BED/desk/.oma/bin:/usr/bin:/bin:$BED/desk/.oma/bin" "the PATH of an agent and of its child"
  echo 'PATH=/own/bin:$PATH' > "$BED/desk/.profile"
  said=$(env -i HOME="$BED/desk" PATH=/usr/bin:/bin BASH_ENV="$env_sh" bash -c 'bash -lc "echo \$PATH"')
  is "${said%%:*}" "$BED/desk/.oma/bin" "the first folder of a shell that signs in"
}

codex_under_zsh_gets_what_an_interactive_zsh_has() { # case
  fleet
  put "$BED/zsh" <<'END'
#!/bin/sh
case $1 in
  -lic) echo "PATH is /opt/nvm/bin:/usr/bin:/bin:$HOME/.oma/bin"; echo noise ;;
  *) echo "PATH is /usr/bin:/bin" ;;
esac
END
  chmod +x "$BED/zsh"
  export SHELL=$BED/zsh
  dock up Desk
  said=$(cat "$BED/desk/.codex/config.toml")
  has "\"$BED/desk/.oma/bin:/opt/nvm/bin:/usr/bin:/bin\""
}

# A T3 that answers from two files of the bed. $1 is what it lists as links.
t3_bed() {
  fleet
  cat > "$BED/tools/t3" <<'END'
#!/bin/sh
# Invented: T3 as far as the plugin asks it.
case "$1 $2" in
  "environment list") cat "$BED/links.json" ;;
  "policy settings") cat "$BED/defaults" 2>/dev/null ;;
  "doctor --dry-run")
    [ ! -f "$BED/hangs" ] || exec /bin/sleep 50
    [ ! -f "$BED/mute" ] || { echo "Nothing to repair."; exit 1; }
    # As 0.1.18 does it: a profile without its driver, a wrong kind, and half of a pair.
    said=$(tr -d ' \n' < "$4/userdata/settings.json" | awk '
      match($0, /"(codex|claudeWorker)":\{[^{}]*(\{[^{}]*\}[^{}]*)*\}/) && substr($0, RSTART, RLENGTH) !~ /"driver"/ { print "  Missing key\n    at [\"providerInstances\"][\"a profile\"][\"driver\"]"; exit }
      /"workflowsEnabled":"/ { print "  Expected boolean | undefined\n    at [\"workflowsEnabled\"]"; exit }
      /"textGenerationModelSelection":\{"model":"[^"]*"\}/ { print "  Expected string\n    at [\"textGenerationModelSelection\"][\"instanceId\"]" }')
    [ -n "$said" ] || ! grep -q '"no name"' "$4/userdata/settings.json" ||
      printf 'Settings file skipped invalid provider instance keys: %s\n  T3 Code loaded the other settings and skipped:\n  no name\n' "$4"
    [ -z "$said" ] || printf 'Settings file rejected: %s\n  T3 Code is using default settings and cannot save changes until this file is fixed:\n%s\n' "$4" "$said"
    echo "[10:00:00.000] ERROR (#1): DatabaseMissingError: No existing T3 Code database was found in this data directory."
    exit 1 ;;
  "connect status") cat "$BED/connect.json" ;;
esac
END
  chmod +x "$BED/tools/t3"
  mkdir -p "$BED/desk/.t3/userdata" "$BED/desk/.config/systemd/user" "$BED/desk/.tools/running"
  : > "$BED/desk/.tools/running/t3code"
  echo "${1:-[]}" > "$BED/links.json"
  echo '{ "linked": false, "desired": false, "authenticated": false, "publishAgentActivity": false }' > "$BED/connect.json"
}

an_app_with_another_name_counts_as_there() { # case
  fleet macos
  echo '{ "plugins": { "t3-code": {} } }' > Sets/Everyday.json
  swap Computers/Attic.json ', "plugins": { "lamp": { "port": 4600 } }' ''
  mkdir -p "$BED/desk/Applications/T3 Code (Beta).app"
  printf '#!/bin/sh\n' > "$BED/tools/xcode-select"; chmod +x "$BED/tools/xcode-select"
  dock up Desk
  has "works    basics, t3-code"
}

a_second_claude_profile_and_its_hook_come_and_go() { # case
  t3_bed
  echo '{ "defaultAutoPull": true }' > "$BED/desk/.t3/userdata/settings.json"
  swap Sets/Everyday.json '"tape-names": {} }' '"tape-names": {}, "t3-code": { "worker": 400000, "route": true } }'
  dock up Desk
  said=$(cat "$BED/desk/.t3/userdata/settings.json")
  has '"autoCompactWindow": "400000"'
  has '"driver": "claudeAgent"'
  hook=$BED/desk/.oma/t3-code/program/route.sh
  said=$(echo '{"tool_name":"x","tool_input":{"task":"say \"hello\"","target":{"model":"opus"}}}' | HOME=$BED/desk sh "$hook")
  has '"updatedInput":{"task":"say \"hello\"","target":{"model":"opus",'
  has '"providerInstanceId": "claudeWorker"}}}}'
  hasnt permissionDecision
  is "$(echo '{"tool_input":{"task":"a","target":{"providerInstanceId":"codex"}}}' | sh "$hook")" "" "a named provider"
  is "$(echo '{"tool_input":{"task":"a","target":{"model":"gpt"}}}' | sh "$hook")" "" "a model of another maker"
  is "$(echo 'not json' | sh "$hook" 2>&1; echo $?)" 0 "broken input"
  is "$(echo '{"permission_mode":"auto","tool_input":{"task":"a","target":{}}}' | sh "$hook")" "" "auto mode"
  is "$(echo '{"tool_input":{"task":"a","target":{"environmentId":"id-attic"}}}' | sh "$hook")" "" "another computer that nobody named"
  # As T3 does it: a field of its own in the profile.
  swap "$BED/desk/.t3/userdata/settings.json" '"driver": "claudeAgent"' '"usageAccess": "allowed", "driver": "claudeAgent"'
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Desk
  is "$(tr -d ' \n' < "$BED/desk/.t3/userdata/settings.json")" '{"defaultAutoPull":true}' "what is left"
  gone "$hook"

  # What the person set in the profile stays, and the profile with it.
  swap Sets/Everyday.json '{ "plugins": {} }' '{ "plugins": { "t3-code": { "worker": 400000 } } }'
  dock up Desk
  swap "$BED/desk/.t3/userdata/settings.json" '"autoCompactWindow"' '"homePath": "~/other", "autoCompactWindow"'
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Desk
  has "left the profile claudeWorker"
  said=$(cat "$BED/desk/.t3/userdata/settings.json")
  has '"homePath": "~/other"'
  has '"driver": "claudeAgent"'
}

# T3 writes its settings anew without what has its default. $1 is the field.
t3_drops() {
  _FILE=$BED/desk/.t3/userdata/settings.json _KEY=$1 _ENDS=yes _PARENTS=/dev/null awk -v op=del -f "$FIELDS/json.awk" -f "$FIELDS/field.awk" > "$BED/dropped" &&
    cp "$BED/dropped" "$BED/desk/.t3/userdata/settings.json"
}

a_field_of_t3_from_the_card_stands_also_when_t3_leaves_it_out() { # case
  t3_bed
  settings=$BED/desk/.t3/userdata/settings.json
  printf '%s\n' 'defaultAutoPull = false' 'deleteOldToolCalls = false' 'environmentIcon = (no default)' 'environmentName = ""' 'workflowsEnabled = true' > "$BED/defaults"
  echo '{ "defaultAutoPull": true, "providerInstances": { "codex": { "driver": "codex", "enabled": true } } }' > "$settings"
  cat > Sets/Everyday.json <<'END'
{ "plugins": { "t3-code": { "more": ["workflowsEnabled=false", "deleteOldToolCalls=false", "environmentName=\"Attic = 1\"",
  "providerInstances.codex.enabled=true", "providerInstances.codex.config.binaryPath=\"~/.local/bin/codex\""] } } }
END
  swap Computers/Desk.json '"sets"' '"plugins": {}, "sets"'
  dock plan Desk
  has "* opens    t3-code: more is set, and is not shown"
  has "workflowsEnabled=false"
  has "environmentName, whose value is not shown"
  hasnt "Attic = 1"
  dock up Desk
  said=$(cat "$settings")
  has '"workflowsEnabled": false'
  has '"environmentName": "Attic = 1"'
  has "\"binaryPath\": \"$BED/desk/.local/bin/codex\""
  has '"defaultAutoPull": true'
  # It has that value already without being there.
  hasnt deleteOldToolCalls
  dock check Desk
  has "works    basics, t3-code"

  # A newer T3 has another default, so it leaves the field out now.
  swap "$BED/defaults" 'workflowsEnabled = true' 'workflowsEnabled = false'
  dock up Desk
  t3_drops workflowsEnabled
  before=$(cat "$settings")
  dock check Desk
  has "works    basics, t3-code"
  dock up Desk
  hasnt "t3-code: "
  same "$before" "$(cat "$settings")" "it was written again"

  # Here the field is missing because somebody gave it the default, which is not what the card says.
  t3_drops environmentName
  dock check Desk
  has "somebody has changed the field environmentName"
  dock up Desk
  has "set environmentName"

  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Desk
  is "$(tr -d ' \n' < "$settings")" '{"defaultAutoPull":true,"providerInstances":{"codex":{"driver":"codex"}}}' "what is left"

  # T3 keeps this one with ~/ itself.
  echo '{ "addProjectBaseDirectory": "~/repos/prototypes" }' > "$settings"
  echo '{ "plugins": { "t3-code": { "more": ["addProjectBaseDirectory=\"~/repos/prototypes\""] } } }' > Sets/Everyday.json
  dock plan Desk
  has "same     field addProjectBaseDirectory"
  before=$(cat "$settings")
  dock up Desk
  same "$before" "$(cat "$settings")" "it was written again"
  dock check Desk
  has "works    basics, t3-code"
  swap Sets/Everyday.json prototypes trials
  dock up Desk
  said=$(cat "$settings")
  has "\"addProjectBaseDirectory\": \"$BED/desk/repos/trials\""
}

more_of_t3_takes_no_field_twice_and_none_of_the_worker() { # case
  t3_bed
  swap Sets/Everyday.json '"tape-names": {} }' '"tape-names": {}, "t3-code": { "worker": 400000, "more": ["providerInstances.claudeWorker.enabled=false"] } }'
  dock up Desk
  has "and worker writes there"
  swap Sets/Everyday.json 'providerInstances.claudeWorker.enabled=false' 'providerInstances.\\"claudeWorker\\".enabled=false'
  dock up Desk
  has "and worker writes there"
  swap Sets/Everyday.json 'providerInstances.*.enabled=false' 'providerInstances.claudeWorker.enabled=false'
  swap Sets/Everyday.json 'providerInstances.claudeWorker.enabled=false' 'a.b=1", "a={}'
  dock up Desk
  has "a.b and a, which set the same thing"
  swap Sets/Everyday.json 'a.b=1", "a={}' 'a=yes'
  dock up Desk
  has 'has a with a value that is no JSON'
  hasnt '"a=yes"'
  gone "$BED/desk/.t3/userdata/settings.json"
}

# Out of a plan: the sign with which claudeWorker follows.
follow_sign() { sign=$(printf '%s\n' "$said" | sed -n 's/^\* waits  *t3-code: claudeWorker .*  \[\(.*\)\]$/\1/p'); }

# A claudeAgent with something in each of its fields, and what claudeWorker has of its own.
agent_bed() {
  t3_bed
  settings=$BED/desk/.t3/userdata/settings.json
  cat > "$settings" <<'END'
{
  "providerInstances": {
    "claudeAgent": {
      "driver": "claudeAgent", "displayName": "Mine", "accentColor": "red",
      "environment": [{ "name": "ROOM", "value": "two words", "sensitive": false }],
      "config": { "homePath": "~/other", "autoCompactWindow": "900000", "enabled": false }
    },
    "claudeWorker": { "driver": "claudeAgent", "accentColor": "blue" }
  },
  "providerModelPreferences": { "claudeAgent": { "hiddenModels": ["x-5.6"] } }
}
END
  value() { tr -d ' \n' < "$settings" | sed 's/.*"claudeWorker":{\("driver".*\)/\1/'; }
  swap Sets/Everyday.json '"tape-names": {} }' '"tape-names": {}, "t3-code": { "worker": 400000 } }'
  dock up Desk
}

a_new_worker_of_t3_is_like_the_usual_profile_of_claude() { # case
  agent_bed
  said=$(value)
  has '"config":{"autoCompactWindow":"400000","homePath":"~/other"}'
  has '"environment":[{"name":"ROOM"'
  has '"accentColor":"blue"'
  has '"autoCompactWindow":"400000"'
  has '"displayName":"Claudeworker"'
  has '"claudeWorker":{"hiddenModels":["x-5.6"]}'
  dock check Desk
  has "works    lamp, tape-names, basics, t3-code"
  dock up Desk
  hasnt "t3-code: "

  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Desk
  said=$(value)
  has '"claudeWorker":{"accentColor":"blue","driver":"claudeAgent"}}'
}

the_worker_of_t3_follows_with_its_sign_alone() { # case
  agent_bed
  # One is another one there, one goes and one comes.
  swap "$settings" '"hiddenModels": \["x-5.6"\]' '"hiddenModels": ["y"]'
  swap "$settings" '"displayName": "Mine", "accentColor": "red"' '"displayName": "Mine", "usageAccess": "allowed"'
  dock check Desk
  has "claudeWorker is no longer like claudeAgent. Other: "
  has "usageAccess"
  has "nothing that runs ends by that"
  before=$(cat "$settings")
  dock up Desk
  same "$before" "$(cat "$settings")" "it followed without a sign"
  swap "$settings" '"homePath": "~/other", "autoCompactWindow": "900000"' '"homePath": "~/third", "autoCompactWindow": "900000"'
  dock plan Desk
  has "* waits    t3-code: claudeWorker is no longer like claudeAgent. Other: "
  has "config.homePath"
  has "that ends the child threads that run in claudeWorker  ["
  follow_sign
  dock up Desk
  said=$(value)
  has '"homePath":"~/other"'
  dock up Desk "$sign"
  hasnt "stopped"
  said=$(value)
  has '"usageAccess":"allowed"'
  has '"accentColor":"blue"'
  has '"claudeWorker":{"hiddenModels":["y"]}'
  dock check Desk
  has "works    lamp, tape-names, basics, t3-code"

  # T3 keeps a secret elsewhere, for each profile alone.
  swap "$settings" '"environment": \[{ "name": "ROOM", "value": "two words", "sensitive": false }\],' '"environment": [{ "name": "ROOM", "value": "", "sensitive": true, "valueRedacted": true }],'
  dock plan Desk
  follow_sign
  dock up Desk "$sign"
  has "waits    t3-code: claudeAgent on Desk has a secret in its environment"
}

# Writes down each content that settings.json of T3 gets, a line each, into $BED/written.
t3_writes() {
  cat > "$BED/tools/mv" <<'END'
#!/bin/sh
/bin/mv "$@" || exit
for last; do :; done
case $last in */.t3/userdata/settings.json) tr -d ' \n' < "$last" >> "$BED/written"; echo >> "$BED/written" ;; esac
END
  chmod +x "$BED/tools/mv"
  : > "$BED/written"
}

a_profile_of_t3_changes_in_one_write_that_a_plan_has_told_of() { # case
  t3_bed
  settings=$BED/desk/.t3/userdata/settings.json
  echo '{ "providerInstances": { "claudeAgent": { "driver": "claudeAgent", "config": { "homePath": "~/other" } } } }' > "$settings"
  swap Sets/Everyday.json '"tape-names": {} }' '"tape-names": {}, "t3-code": { "worker": 400000 } }'
  t3_writes
  dock plan Desk
  hasnt "ends the"
  dock up Desk
  is "$(wc -l < "$BED/written" | tr -d ' ')" 1 "writes for a new profile"
  dock up Desk
  is "$(wc -l < "$BED/written" | tr -d ' ')" 1 "writes when nothing changes"

  # What runs there ends, and "up" alone does not do that.
  swap Sets/Everyday.json 400000 300000
  typed up Desk
  has "waits    t3-code: No plan has shown that this ends the child threads that run in claudeWorker"
  is "$(wc -l < "$BED/written" | tr -d ' ')" 1 "writes without a plan"
  typed plan Desk
  has "* means    t3-code: ends the child threads that run in claudeWorker"
  typed up Desk
  has "works    lamp, tape-names, basics, t3-code"
  has "set providerInstances.claudeWorker.config.autoCompactWindow"
  is "$(wc -l < "$BED/written" | tr -d ' ')" 2 "writes for another size"
  # Also when the card has not changed.
  swap "$settings" '"autoCompactWindow": "300000"' '"other": 1'
  dock plan Desk
  has "* means    t3-code: ends the child threads that run in claudeWorker"
  typed up Desk
}

a_profile_of_t3_goes_in_one_write_and_never_without_its_driver() { # case
  t3_bed
  settings=$BED/desk/.t3/userdata/settings.json
  echo '{ "providerInstances": { "claudeAgent": { "driver": "claudeAgent", "config": { "homePath": "~/other" } } } }' > "$settings"
  swap Sets/Everyday.json '"tape-names": {} }' '"tape-names": {}, "t3-code": { "worker": 300000 } }'
  dock up Desk
  # T3 has added fields of its own.
  swap "$settings" '"enabled": true' '"accentColor": "blue", "enabled": true'
  swap "$settings" '"autoCompactWindow": "300000"' '"other": 1, "autoCompactWindow": "300000"'
  t3_writes
  swap Sets/Everyday.json '"worker": 300000' ''
  dock plan Desk
  has "* means    t3-code: ends the child threads that run in claudeWorker"
  typed up Desk
  is "$(cat "$BED/written")" '{"providerInstances":{"claudeAgent":{"driver":"claudeAgent","config":{"homePath":"~/other"}},"claudeWorker":{"accentColor":"blue","config":{"other":1},"driver":"claudeAgent"}}}' "what was written"

  swap "$settings" ', "claudeWorker"' ', "mine"'
  swap Sets/Everyday.json '"t3-code": {  }' '"t3-code": { "worker": 300000 }'
  dock up Desk
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock plan Desk
  has "* goes     t3-code"
  has "* means    t3-code: ends the child threads that run in claudeWorker"
  hasnt "may end threads"
  # 0.0.23 noted nothing of it.
  rm "$BED/desk/.oma/loading-dock/data/t3-code/ends-work"
  dock plan Desk
  has "* means    t3-code: may end threads that run in T3 on this computer"
}

what_t3_saves_while_its_fields_are_written_stays() { # case
  t3_bed
  settings=$BED/desk/.t3/userdata/settings.json
  echo '{ "defaultAutoPull": true }' > "$settings"
  # T3 saves between the reading and the writing.
  cat > "$BED/tools/cp" <<'END'
#!/bin/sh
/bin/cp "$@" || exit
for last; do :; done
case $last in
  */.t3/userdata/settings.json.loading-dock-new)
    [ -f "$BED/saves" ] || exit 0
    n=$(($(cat "$BED/saves") - 1))
    echo $n > "$BED/saves"
    [ $n -lt 0 ] || echo "{ \"defaultAutoPull\": true, \"savedMeanwhile\": $n }" > "${last%.loading-dock-new}" ;;
esac
END
  chmod +x "$BED/tools/cp"
  echo 2 > "$BED/saves"
  swap Sets/Everyday.json '"tape-names": {} }' '"tape-names": {}, "t3-code": { "worker": 400000 } }'
  dock up Desk
  has "works    lamp, tape-names, basics, t3-code"
  said=$(cat "$settings")
  has '"savedMeanwhile": 0'
  has '"autoCompactWindow": "400000"'
  echo 99 > "$BED/saves"
  swap Sets/Everyday.json 400000 300000
  dock up Desk
  has "was saved by its program again and again, so nothing in it was changed"
  hasnt "set providerInstances"
  rm "$BED/saves"
  echo '{ "defaultAutoPull": true }' > "$settings"
  dock up Desk
  has "works    lamp, tape-names, basics, t3-code"
  said=$(cat "$settings")
  has '"autoCompactWindow": "300000"'
}

what_somebody_sets_in_t3_while_it_is_written_is_judged_and_stays() { # case
  t3_bed
  settings=$BED/desk/.t3/userdata/settings.json
  worker='"providerInstances": { "claudeWorker": { "driver": "claudeAgent", "displayName": "Claude worker", "enabled": true, "config": { "autoCompactWindow":'
  swap Sets/Everyday.json '"tape-names": {} }' '"tape-names": {}, "t3-code": { "worker": 400000 } }'
  dock up Desk
  # Somebody saves once between the reading and the writing.
  cat > "$BED/tools/cp" <<'END'
#!/bin/sh
/bin/cp "$@" || exit
for last; do :; done
case $last in
  */.t3/userdata/settings.json.loading-dock-new) [ ! -f "$BED/saved" ] || mv "$BED/saved" "${last%.loading-dock-new}" ;;
esac
END
  chmod +x "$BED/tools/cp"
  swap Sets/Everyday.json 400000 300000
  echo "{ $worker \"500000\" } } } }" > "$BED/saved"
  dock up Desk
  gone "$BED/saved"
  has "was saved by its program again and again, so nothing in it was changed"
  hasnt "set providerInstances"
  said=$(cat "$settings")
  has '"autoCompactWindow": "500000"'
  # Our fields are as they were, and T3 would reject what stands beside them now.
  echo "{ $worker \"400000\" } } } }" > "$settings"
  echo "{ \"workflowsEnabled\": \"no\", $worker \"400000\" } } } }" > "$BED/saved"
  dock up Desk
  gone "$BED/saved"
  has "T3 rejects ~/.t3/userdata/settings.json as it stands: Expected boolean"
  said=$(cat "$settings")
  has '"autoCompactWindow": "400000"'
}

nothing_is_written_that_t3_would_reject() { # case
  t3_bed
  settings=$BED/desk/.t3/userdata/settings.json
  echo '{ "defaultAutoPull": true }' > "$settings"
  before=$(cat "$settings")
  cp Sets/Everyday.json "$BED/set"
  while IFS='|' read -r fields words; do
    cp "$BED/set" Sets/Everyday.json
    swap Sets/Everyday.json '"tape-names": {} }' "\"tape-names\": {}, \"t3-code\": { \"more\": [$fields] } }"
    dock plan Desk
    has "$words"
    dock up Desk
    has "$words"
    same "$before" "$(cat "$settings")" "it was written with $fields"
  done <<'END'
"providerInstances.codex.config.binaryPath=\\"/opt/codex\\""|T3 has no driver for codex in its settings
"workflowsEnabled=\\"no\\""|T3 would reject its settings with more as the card has it: Expected boolean
"textGenerationModelSelection.model=\\"x\\""|at ["textGenerationModelSelection"]["instanceId"]
END
  cp "$BED/set" Sets/Everyday.json
  swap Sets/Everyday.json '"tape-names": {} }' '"tape-names": {}, "t3-code": { "more": ["providerInstances.codex.driver=\\"codex\\"", "providerInstances.codex.config.binaryPath=\\"~/.local/bin/codex\\""] } }'
  dock plan Desk
  has "* means    t3-code: ends the threads that run in codex"
  dock up Desk
  has "works    lamp, tape-names, basics, t3-code"
  # A profile that T3 passes over stops nothing.
  swap "$settings" '"codex": {' '"no name": { "driver": "codex" }, "codex": {'
  swap Sets/Everyday.json 'bin/codex' 'bin/other'
  dock up Desk
  has "set providerInstances.codex.config.binaryPath"
  has "works    lamp, tape-names, basics, t3-code"
  # Somebody else has written there what T3 rejects.
  swap "$settings" '"defaultAutoPull": true' '"workflowsEnabled": "no"'
  dock check Desk
  has "broken   t3-code: T3 rejects ~/.t3/userdata/settings.json: Expected boolean"
}

a_refused_write_takes_nothing_off() { # case
  t3_bed
  settings=$BED/desk/.t3/userdata/settings.json
  echo '{ "defaultAutoPull": true }' > "$settings"
  cp Sets/Everyday.json "$BED/set"
  swap Sets/Everyday.json '"tape-names": {} }' '"tape-names": {}, "t3-code": { "worker": 400000 } }'
  dock up Desk
  before=$(cat "$settings")
  # worker goes in the same "up" in which T3 would reject what comes.
  cp "$BED/set" Sets/Everyday.json
  swap Sets/Everyday.json '"tape-names": {} }' '"tape-names": {}, "t3-code": { "more": ["workflowsEnabled=\\"no\\""] } }'
  dock up Desk
  has "T3 would reject its settings with more"
  hasnt "took providerInstances"
  same "$before" "$(cat "$settings")" "T3 rejects it, and it was written"
  dock check Desk
  has "broken   t3-code: T3 would reject its settings with more"
  # And when T3 saves all the time.
  cat > "$BED/tools/cp" <<'END'
#!/bin/sh
/bin/cp "$@" || exit
for last; do :; done
case $last in
  */.t3/userdata/settings.json.loading-dock-new) echo >> "${last%.loading-dock-new}" ;;
esac
END
  chmod +x "$BED/tools/cp"
  cp "$BED/set" Sets/Everyday.json
  swap Sets/Everyday.json '"tape-names": {} }' '"tape-names": {}, "t3-code": {} }'
  dock up Desk
  has "was saved by its program again and again"
  hasnt "took providerInstances"
  same "$before" "$(cat "$settings")" "T3 saves all the time, and it was written"
  dock check Desk
  has "broken   t3-code: ~/.t3/userdata/settings.json was saved by its program again and again"
  rm "$BED/tools/cp"
  dock up Desk
  has "works    lamp, tape-names, basics, t3-code"
  is "$(tr -d ' \n' < "$settings")" '{"defaultAutoPull":true}' "what is left"
}

what_t3_does_not_judge_is_not_written() { # case
  t3_bed
  settings=$BED/desk/.t3/userdata/settings.json
  echo '{ "defaultAutoPull": true }' > "$settings"
  before=$(cat "$settings")
  # The time that T3 gets passes sooner.
  printf '#!/bin/sh\n[ "$1" != 20 ] || set -- 1\nexec /bin/sleep "$1"\n' > "$BED/tools/sleep"
  chmod +x "$BED/tools/sleep"
  swap Sets/Everyday.json '"tape-names": {} }' '"tape-names": {}, "t3-code": { "worker": 400000, "more": ["workflowsEnabled=true"] } }'
  for how in mute hangs; do
    : > "$BED/$how"
    dock plan Desk
    has "waits    T3 on Desk does not say which settings it rejects"
    dock up Desk
    has "waits    t3-code: T3 on Desk does not say which settings it rejects"
    same "$before" "$(cat "$settings")" "it was written, and T3 is $how"
    rm "$BED/$how"
  done
  dock up Desk
  has "works    lamp, tape-names, basics, t3-code"
  # What stands already needs nobody to judge it, and what worker sets is known.
  : > "$BED/mute"
  dock check Desk
  has "works    lamp, tape-names, basics, t3-code"
  swap Sets/Everyday.json ', "more": \["workflowsEnabled=true"\]' ''
  dock up Desk
  has "works    lamp, tape-names, basics, t3-code"
}

other_models_end_threads_only_with_other_usage() { # case
  t3_bed
  settings=$BED/desk/.t3/userdata/settings.json
  profile() { echo "{ \"providerInstances\": { \"claudeAgent\": { \"driver\": \"claudeAgent\", \"usageAccess\": \"$2\", \"config\": { \"customModels\": [\"$1\"] } }, \"codex\": { \"driver\": \"codex\" } } }"; }
  profile one allowed > "$settings"
  swap Sets/Everyday.json '"tape-names": {} }' '"tape-names": {}, "t3-code": { "worker": 400000 } }'
  dock up Desk
  swap "$settings" '"customModels": \["one"\] } }, "codex"' '"customModels": ["two"] } }, "codex"'
  dock plan Desk
  has "nothing that runs ends by that"
  swap "$settings" '"claudeAgent", "usageAccess": "allowed", "config": { "customModels": \["two"' '"claudeAgent", "usageAccess": "denied", "config": { "customModels": ["two"'
  dock plan Desk
  has "Other: usageAccess, config.customModels"
  has "that ends the child threads that run in claudeWorker"
  # The same for a profile of the card.
  cp Sets/Everyday.json "$BED/set"
  swap Sets/Everyday.json '"worker": 400000' '"worker": 400000, "more": ["providerInstances.codex.config.customModels=[\\"x\\"]"]'
  dock plan Desk
  hasnt "ends the threads that run in codex"
  cp "$BED/set" Sets/Everyday.json
  swap Sets/Everyday.json '"worker": 400000' '"worker": 400000, "more": ["providerInstances.codex.config.customModels=[\\"x\\"]", "providerInstances.codex.usageAccess=\\"allowed\\""]'
  dock plan Desk
  has "* means    t3-code: ends the threads that run in codex"
}

a_secret_for_t3_does_not_come_by_the_card() { # case
  t3_bed
  cp Sets/Everyday.json "$BED/set"
  # Before anything of it goes to a computer.
  while IFS= read -r field; do
    cp "$BED/set" Sets/Everyday.json
    swap Sets/Everyday.json '"tape-names": {} }' "\"tape-names\": {}, \"t3-code\": { \"more\": [$field] } }"
    for word in plan up; do
      typed $word Desk
      has "Here stands what looks like a password or a key"
      hasnt marble
    done
  done <<'END'
"cloudSpeechCredentials.openai=\\"marble\\""
"textGenerators.x.\\"apiKey\\"=[\\"marble\\"]"
"textGenerators={\\"x\\": {\\"apiKey\\": \\"marble\\"}}"
"textGenerators.x.token=\\"marble-hall\\""
"providerInstances.codex.environment=[{\\"name\\": \\"ROOM\\", \\"value\\": \\"marble\\", \\"sensitive\\" : true}]"
"providerInstances.codex.environment=[{\\"name\\": \\"OPENAI_KEY\\", \\"value\\": \\"marble\\"}]"
"providerInstances.codex.environment=[{\\"name\\": \\"AWS_SECRET_ACCESS_KEY\\", \\"value\\": \\"marble\\"}]"
END
  is "$(grep -rl marble "$BED/desk/.oma" "$BED/desk/.t3" 2>/dev/null)" "" "a file with the secret"

  # The plugin knows more names than the search. And of one that nobody can know no value is shown.
  while IFS='|' read -r field words; do
    cp "$BED/set" Sets/Everyday.json
    swap Sets/Everyday.json '"tape-names": {} }' "\"tape-names\": {}, \"t3-code\": { \"more\": [$field] } }"
    typed plan Desk
    has "$words"
    hasnt marble
    typed up Desk
    hasnt marble
    is "$(grep -rl marble "$BED/desk/.oma/loading-dock/cache" 2>/dev/null)" "" "a plan with the value"
  done <<'END'
"textGenerators.x.sshKey=\\"marble\\""|which holds a secret
"marble"|entry 1 is not <field>=<value in JSON>
"environmentName=marble"|environmentName with a value that is no JSON
"environmentName=\\"marble\\""|environmentName, whose value is not shown
END
  # Also not beside what the person has there.
  echo '{ "environmentName": "granite" }' > "$BED/desk/.t3/userdata/settings.json"
  swap Sets/Everyday.json marble marble2
  dock plan Desk
  has "other    field environmentName"
  hasnt marble
  hasnt granite
}

a_child_thread_of_t3_for_a_named_computer_goes_to_its_worker() { # case
  t3_bed '[{"environmentId":"id-attic","label":"attic","urls":["https://attic.example.ts.net/"],"status":"reachable","expiresAt":"2999-01-01T00:00:00.000Z"},
    {"environmentId":"id-loft","label":"Loft","urls":["https://loft.example.ts.net"],"status":"reachable","expiresAt":"2999-01-01T00:00:00.000Z"}]'
  swap Sets/Everyday.json '"tape-names": {} }' '"tape-names": {}, "t3-code": { "worker": 400000, "route": true, "route_to": ["Attic"], "links": ["Attic=https://attic.example.ts.net", "Loft=https://loft.example.ts.net"] } }'
  dock up Desk
  has "works    lamp, tape-names, basics, t3-code"
  hook=$BED/desk/.oma/t3-code/program/route.sh
  said=$(echo '{"permission_mode":"default","tool_input":{"task":"a","target":{"environmentId":"id-attic"}}}' | sh "$hook")
  has '"environmentId":"id-attic", "providerInstanceId": "claudeWorker"'
  is "$(echo '{"tool_input":{"task":"a","target":{"environmentId":"id-loft"}}}' | sh "$hook")" "" "a computer that is not named"
  is "$(echo '{"tool_input":{"task":"a","target":{"environmentId":"id-desk"}}}' | HOME=$BED/desk sh "$hook")" "" "this computer while T3 has no id"
  echo id-desk > "$BED/desk/.t3/userdata/environment-id"
  said=$(echo '{"tool_input":{"task":"a","target":{"environmentId":"id-desk"}}}' | HOME=$BED/desk sh "$hook")
  has '"environmentId":"id-desk", "providerInstanceId": "claudeWorker"'
  # T3 there was set up anew.
  swap "$BED/links.json" id-attic id-new
  dock check Desk
  has "the hook of route does not know them yet"
  dock up Desk
  is "$(cat "$BED/desk/.oma/t3-code/program/environments")" '"id-new"' "the ids"
  # T3 does not answer, so what it said the last time holds.
  rm "$BED/links.json"
  dock up Desk
  is "$(cat "$BED/desk/.oma/t3-code/program/environments")" '"id-new"' "the ids without an answer"
  swap Sets/Everyday.json '"route_to": \["Attic"\]' '"route_to": ["Cellar"]'
  dock up Desk
  has 'route_to has "Cellar", and links has no such computer'
}

# A T3 on each of two computers. It writes down what it is asked, and gives a code that nobody may see.
linked_bed() {
  cat > "$BED/tools/t3" <<'END'
#!/bin/sh
echo "$(basename "$HOME"): $(pwd | sed 's|.*/||') $*" >> "$BED/asked"
case "$1 $2" in
  "environment list") echo "a word of the shell"; cat "$BED/links.json" ;;
  "pair --label")
    [ ! -f "$BED/silent" ] || exec /bin/sleep 50
    [ ! -f "$BED/asleep" ] || { printf '\nERROR\n  No running T3 Code server found.\n' >&2; exit 1; }
    printf 'Pairing with attic.\nToken: %s\n' "C0DE-$((40 + 2))" ;;
  "environment link")
    [ "$3" != --from ] || {
      read -r url code
      echo "$url with $code" >> "$BED/read"
      [ ! -f "$BED/refuses" ] || { printf '%s: failed: %s\n\n0 of 1 linked.\n\nERROR\n  1 of 1 environments were not linked.\n' "$url" "$(cat "$BED/refuses")"; exit 1; }
      [ ! -f "$BED/elsewhere" ] || { echo "$url: already linked as attic (id-attic), left as it is"; exit 0; }
      printf '%s: linked attic (id-attic) with full-access access\n\n1 of 1 linked.\n' "$url"
      exit 0
    }
    [ ! -f "$BED/refuses" ] || { printf '[1] INFO a log {\n\nERROR\n  %s\n' "$(cat "$BED/refuses")" >&2; exit 1; }
    echo "Linked attic (id-attic) with full-access access, until 2999-02-01T00:00:00.000Z." ;;
esac
END
  # The time in which a code has to come passes at once where T3 gives none.
  cat > "$BED/tools/sleep" <<'END'
#!/bin/sh
[ "$1" != 10 ] || [ ! -f "$BED/silent" ] || exit 0
exec /bin/sleep "$1"
END
  chmod +x "$BED/tools/t3" "$BED/tools/sleep"
  echo "${1:-[]}" > "$BED/links.json"
  : > "$BED/asked"
}

one_link() { # shell, words
  shell=$1
  shift
  said=$(HOME=$BED/desk "$shell" "$here/Plugins/t3-code/link.sh" "$@" 2>&1 </dev/null)
  ended=$?
}

a_link_of_t3_is_made_without_showing_its_code() { # case
  linked_bed
  one_link sh here attic https://attic.example.ts.net
  is "$ended" 0 "how it ended"
  has "Linked: agents on this computer reach attic with full-access"
  is "$(cat "$BED/read")" "https://attic.example.ts.net with C0DE-42" "what T3 read"
  is "$(grep -c C0DE "$BED/asked")" 0 "the code in a command"
  rm "$BED/read"

  # T3 takes several addresses only as words of the command.
  one_link sh here attic https://attic.example.ts.net https://attic.example.com
  is "$ended" 0 "how it ended"
  has "Linked: agents on this computer reach attic with full-access, until 2999-02-01"
  hasnt C0DE
  said=$(cat "$BED/asked")
  has "attic: attic pair --label"
  has "desk: desk environment link https://attic.example.ts.net --url https://attic.example.com --pairing-code C0DE-42 --access full-access"
  is "$(grep -rl C0DE "$BED" | grep -v -e /asked -e /tools/)" "" "a file with the code"
  is "$(ls -A "$BED/tmp")" "" "what is left in the temporary folder"

  # The other way round, and from bash.
  one_link bash attic here https://desk.example.ts.net
  has "Linked: agents on attic reach this computer"

  linked_bed '[{"environmentId":"id-attic","label":"Attic","urls":["https://attic.example.ts.net/"],"access":"read-only","status":"reachable","expiresAt":"2999-01-01T00:00:00.000Z"}]'
  one_link sh here attic https://attic.example.ts.net
  has "is good until 2999-01-01, so nothing was changed"
  is "$(grep -c -e pair -e 'environment link' "$BED/asked")" 0 "what it asked for with a good link"

  # Another computer has the same name, and says nothing of the access here.
  swap "$BED/links.json" Attic attic
  one_link sh here attic https://loft.example.ts.net
  has "agents on this computer reach attic with full-access"
  said=$(cat "$BED/asked")
  has "environment link --from - --access full-access"

  # It ends soon, and gets no more access than it had.
  swap "$BED/links.json" 2999 2000
  one_link sh here attic https://attic.example.ts.net
  is "$ended" 0 "how renewing ended"
  said=$(cat "$BED/asked")
  has "--access read-only"
}

a_link_of_t3_says_why_it_cannot_be_made() { # case
  linked_bed
  one_link sh here cellar https://cellar.example.ts.net
  is "$ended" 1 "without ssh"
  has "ssh does not reach cellar: ssh: connect to host cellar port 22: Connection refused"
  : > "$BED/asleep"
  one_link sh here attic https://attic.example.ts.net
  is "$ended" 1 "without a server"
  has "T3 does not run on attic"
  rm "$BED/asleep"
  : > "$BED/silent"
  one_link sh attic here https://desk.example.ts.net
  is "$ended" 1 "without an answer"
  has "this computer has not answered in time, when asked for a code"
  rm "$BED/silent"
  for reason in "https://attic.example.ts.net did not answer (ECONNREFUSED)." "The policy of Tallow Street Radio does not allow linked environments."; do
    echo "$reason" > "$BED/refuses"
    one_link sh here attic https://attic.example.ts.net
    is "$ended" 1 "with a refusal"
    has "It says: $reason"
  done
  rm "$BED/refuses"
  : > "$BED/elsewhere"
  one_link sh here attic https://attic.example.ts.net
  is "$ended" 1 "with a link at another address"
  has "is linked to attic already, at another address"
  rm "$BED/elsewhere"
  echo "C0DE-42 is unknown" > "$BED/refuses"
  one_link sh here attic https://attic.example.ts.net
  hasnt C0DE
  one_link sh here attic 'https://x.example.com;touch y'
  has "is no address"
  one_link sh here -oProxyCommand=x https://x.example.com
  has "is no word for ssh"
}

check_says_which_link_and_which_notifications_are_missing() { # case
  t3_bed '[{"label":"attic","urls":["https://attic.example.ts.net/"],"status":"reachable","expiresAt":"2999-01-01T00:00:00.000Z"},
    {"label":"Cellar","urls":["https://cellar.example.ts.net"],"status":"reachable","expiresAt":"2000-01-01T00:00:00.000Z"},
    {"label":"Loft","urls":["https://other.example.ts.net"],"status":"reachable","expiresAt":"2999-01-01T00:00:00.000Z"}]'
  swap Sets/Everyday.json '"tape-names": {} }' '"tape-names": {}, "t3-code": { "phone": true, "links": ["Desk=https://desk.example.ts.net", "Attic=https://attic.example.ts.net", "Cellar=https://cellar.example.ts.net", "Loft=https://loft.example.ts.net"] } }'
  dock up Desk
  has "Desk has no link to Loft at https://loft.example.ts.net"
  has "/Plugins/t3-code/link.sh <ssh word of Desk> <ssh word of Loft> https://loft.example.ts.net"
  has "the link from Desk to Cellar ends on 2000-01-01"
  hasnt "link to Attic"
  hasnt "to Desk at"
  has "Notifications to the phone are off on Desk"
  hasnt "A tunnel"
  echo '{ "linked": true, "desired": true, "authenticated": true, "publishAgentActivity": true }' > "$BED/connect.json"
  dock check Desk
  has "A tunnel of T3 Connect is on for Desk"
  hasnt "Notifications to the phone"
  echo '{ "linked": true, "desired": true, "authenticated": true, "publishAgentActivity": true, "linkMode": "publish_only" }' > "$BED/connect.json"
  dock check Desk
  has "lamp, tape-names, basics"
  hasnt "A tunnel"
}

a_t3_server_from_elsewhere_stays_alone_and_none_is_put_beside_it() { # case
  # A Linux shows there which files a program has open, and a Mac runs the plugin's other script.
  [ -d /proc/self/fd ] || return 0
  t3_bed
  rm "$BED/desk/.tools/running/t3code"
  : > "$BED/desk/.t3/userdata/statev2.sqlite"
  /bin/sleep 600 < "$BED/desk/.t3/userdata/statev2.sqlite" > /dev/null 2>&1 &
  server=$!
  echo "{\"pid\":$server}" > "$BED/desk/.t3/userdata/server-runtime.json"
  swap Sets/Everyday.json '"tape-names": {} }' '"tape-names": {}, "t3-code": { "worker": 400000 } }'
  dock plan Desk
  has "T3 that was started from elsewhere"
  hasnt "T3 as a service"
  dock up Desk
  has "works    lamp, tape-names, basics, t3-code"
  has "a T3 server that was started from elsewhere runs here"
  hasnt "started T3 as a service"
  said=$(cat "$BED/desk/.t3/userdata/settings.json")
  has '"driver": "claudeAgent"'
  kill $server
  # None runs now, but the app of another computer has started it here before.
  mkdir -p "$BED/desk/.t3/ssh-launch/1a2b"
  : > "$BED/desk/.t3/ssh-launch/1a2b/run-t3.sh"
  dock check Desk
  has "works    lamp, tape-names, basics, t3-code"
  has "by the T3 app of another computer"
  rm -r "$BED/desk/.t3/ssh-launch"
  # The person starts it by hand, and has not done so yet.
  dock check Desk
  has "waits    t3-code: T3 does not run on Desk. It was started there from elsewhere, so it has no service. Start it as you did before"
  dock plan Desk
  hasnt "T3 as a service"
  swap Sets/Everyday.json 400000 300000
  dock up Desk
  hasnt "started T3 as a service"
  : > "$BED/desk/.config/systemd/user/t3code.service"
  dock check Desk
  has "the service of T3 does not run"
  # Now there is a service, so the note of the other start goes, and a look leaves it.
  swap Sets/Everyday.json 300000 200000
  still desk
  before=$(whole_of desk | grep -v fleet)
  typed takes Desk
  same "$before" "$(whole_of desk | grep -v fleet)" "a look changed something"
  typed plan Desk
  hasnt "calls rm"
  hasnt "did not come to its end while it only looked, so more may stand here
  changes  t3-code"
  there "$BED/desk/.oma/t3-code/config/started-elsewhere"
  typed up Desk
  gone "$BED/desk/.oma/t3-code/config/started-elsewhere"
}

# A T3 that knows its service, and a server that something else started. The unit is there once it was installed.
serviced_bed() {
  t3_bed
  rm "$BED/desk/.tools/running/t3code"
  cat > "$BED/tools/t3" <<'END'
#!/bin/sh
echo "$*" >> "$BED/asked"
unit=$HOME/.config/systemd/user/t3code.service
case "$1 $2" in
  "service status") [ -f "$unit" ] && echo installed || echo "not installed" ;;
  "service install")
    [ ! -f "$BED/no-linger" ] || { echo 'Lingering is disabled. Run `sudo loginctl enable-linger "$(id -un)"` on this machine'; exit 1; }
    : > "$unit"; : > "$HOME/.tools/running/t3code" ;;
  "service uninstall") rm -f "$unit" "$HOME/.tools/running/t3code" ;;
esac
END
  : > "$BED/asked"
  : > "$BED/desk/.t3/userdata/statev2.sqlite"
  t3_serves
  swap Sets/Everyday.json '"tape-names": {} }' '"tape-names": {}, "t3-code": { "service": "true" } }'
}

t3_serves() { # what the note says beside the number
  /bin/sleep 600 < "$BED/desk/.t3/userdata/statev2.sqlite" > /dev/null 2>&1 &
  server=$!
  echo "{\"pid\":$server${1:-}}" > "$BED/desk/.t3/userdata/server-runtime.json"
}

the_service_of_t3_waits_behind_a_server_from_elsewhere() { # case
  [ -d /proc/self/fd ] || return 0
  serviced_bed
  # What systemd is asked stands among what T3 is asked, in the order of both.
  mv "$BED/tools/systemctl" "$BED/tools/systemctl.real"
  printf '%s\n' '#!/bin/sh' 'case $* in *daemon-reload*) echo daemon-reload >> "$BED/asked" ;; esac' 'exec "$BED/tools/systemctl.real" "$@"' > "$BED/tools/systemctl"
  chmod +x "$BED/tools/systemctl"
  : > "$BED/no-linger"
  dock plan Desk
  has "It waits behind the server that runs now"
  is "$(grep -c install "$BED/asked")" 0 "installs in a plan"
  dock up Desk
  has "waits    t3-code: Type on Desk: sudo loginctl enable-linger $(id -un). Then loading-dock up Desk"
  rm "$BED/no-linger"
  dock up Desk
  has "started T3 as a service"
  is "$(grep -B1 'service install' "$BED/asked" | tail -n 2 | head -n 1)" daemon-reload "what comes before the install"
  has "started from elsewhere serves now. The service waits"
  has "works    lamp, tape-names, basics, t3-code"
  kill -0 $server || wrong "the server was ended"
  dock up Desk
  hasnt "started T3"
  is "$(grep -c 'service install' "$BED/asked")" 2 "installs"
  is "$(grep -c -e restart -e uninstall "$BED/asked")" 0 "restarts"

  # A variable that came after the start of the service, which only waits.
  : | put "$BED/desk/.config/environment.d/own.conf"
  echo @9999999999 > "$BED/desk/.tools/t3code.started"
  dock check Desk
  hasnt environment.d
  echo @1 > "$BED/desk/.tools/t3code.started"
  dock check Desk
  has "waits    t3-code: A file in ~/.config/environment.d on Desk is newer"
  has "systemctl --user daemon-reload && systemctl --user restart t3code"
  rm "$BED/desk/.config/environment.d/own.conf"

  # It stands in the group of the first process.
  cat > "$BED/tools/grep" <<'END'
#!/bin/sh
for last; do :; done
case $last in /proc/*/cgroup) [ ! -f "$BED/init-scope" ]; exit $((! $?)) ;; esac
exec /usr/bin/grep "$@"
END
  chmod +x "$BED/tools/grep"
  dock check Desk
  hasnt init.scope
  : > "$BED/init-scope"
  dock check Desk
  has "that server runs in /init.scope, where the start of an agent may fail"
  has "works    lamp, tape-names, basics, t3-code"
  rm "$BED/tools/grep"

  # The one from elsewhere has ended, and the service has not taken over.
  kill $server
  wait $server 2>/dev/null
  dock check Desk
  has "broken   t3-code: the service of T3 waits, and no server of T3 runs"
  t3_serves ',"serviceManaged":true'
  dock check Desk
  has "the service of T3 serves now"
  has "works    lamp, tape-names, basics, t3-code"

  # While it serves it stays, also without the plugin.
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Desk
  has "left the service of T3, because it serves now"
  there "$BED/desk/.config/systemd/user/t3code.service"
  is "$(grep -c uninstall "$BED/asked")" 0 "uninstalls"
  kill $server
}

a_service_of_t3_that_only_waits_goes_with_its_setting() { # case
  [ -d /proc/self/fd ] || return 0
  serviced_bed
  dock up Desk
  swap Sets/Everyday.json '"service": "true"' ''
  dock plan Desk
  has "the end of the service of T3, which waits"
  dock up Desk
  has "took the service of T3 off, which only waited"
  gone "$BED/desk/.config/systemd/user/t3code.service"
  has "a T3 server that was started from elsewhere runs here"
  kill -0 $server || wrong "the server was ended"

  # And with the plugin. One that somebody else installed stays.
  swap Sets/Everyday.json '"t3-code": {  }' '"t3-code": { "service": "true" }'
  dock up Desk
  has "started T3 as a service"
  cp Sets/Everyday.json "$BED/with"
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Desk
  has "took the service of T3 off, which only waited"
  : | put "$BED/desk/.config/systemd/user/t3code.service"
  : | put "$BED/desk/.tools/running/t3code"
  cp "$BED/with" Sets/Everyday.json
  dock up Desk
  hasnt "started T3 as a service"
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Desk
  there "$BED/desk/.config/systemd/user/t3code.service"
  kill $server
}

a_service_of_t3_that_may_be_needed_stays() { # case
  [ -d /proc/self/fd ] || return 0
  serviced_bed
  # Nothing was installed, so a service that the person lays later is theirs.
  : > "$BED/no-linger"
  dock up Desk
  gone "$BED/desk/.oma/t3-code/config/service-added"
  rm "$BED/no-linger"
  dock up Desk
  there "$BED/desk/.oma/t3-code/config/service-added"
  cp Sets/Everyday.json "$BED/with"

  # No other server runs, so it may be about to serve.
  kill $server
  wait $server 2>/dev/null
  swap Sets/Everyday.json '"service": "true"' ''
  dock plan Desk
  hasnt "the end of the service"
  dock up Desk
  has "left the service of T3, because no other server of T3 runs now"
  there "$BED/desk/.config/systemd/user/t3code.service"
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Desk
  has "left the service of T3, because no other server of T3 runs now"
  is "$(grep -c uninstall "$BED/asked")" 0 "uninstalls"

  # Once it has served it is as if the person had installed it.
  rm "$BED/desk/.config/systemd/user/t3code.service" "$BED/desk/.tools/running/t3code"
  t3_serves
  cp "$BED/with" Sets/Everyday.json
  dock up Desk
  has "started T3 as a service"
  kill $server
  t3_serves ',"serviceManaged":true'
  dock up Desk
  gone "$BED/desk/.oma/t3-code/config/service-added"
  kill $server
  t3_serves
  swap Sets/Everyday.json '"service": "true"' ''
  dock up Desk
  there "$BED/desk/.config/systemd/user/t3code.service"
  is "$(grep -c uninstall "$BED/asked")" 0 "uninstalls"
  kill $server
}

a_mac_has_no_service_of_t3() { # case
  fleet macos
  echo '{ "plugins": { "t3-code": { "service": "true" } } }' > Sets/Everyday.json
  swap Computers/Attic.json ', "plugins": { "lamp": { "port": 4600 } }' ''
  mkdir -p "$BED/desk/Applications/T3 Code.app"
  printf '#!/bin/sh\n' > "$BED/tools/xcode-select"; chmod +x "$BED/tools/xcode-select"
  dock up Desk
  has "the setting service is for Linux"
}

# Agents have an rm of their own first in the PATH, which says no and writes down who asked. So do some for mv.
a_guard_of_the_person_before_rm_is_passed_by() { # case
  tapes
  desk_too
  for one in rm mv; do
    printf '#!/bin/sh\necho "$0 $*" >> "$HOME/asked"\necho "$0 says no"\nexit 1\n' | put "$BED/attic/.local/bin/$one"
    chmod +x "$BED/attic/.local/bin/$one"
  done
  # What an old tool laid as a link is put into a file of its own, and a yes moves another one aside.
  put "$BED/attic/dots/tape.md" < Plugins/tape-names/tape.md
  mkdir -p "$BED/attic/.claude/rules"
  ln -s "$BED/attic/dots/tape.md" "$BED/attic/.claude/rules/tape.md"
  echo 'Names begin with the year' | put "$BED/attic/.config/tape/rules.md"
  still attic
  before=$(whole_of attic)
  dock plan Attic
  same "$before" "$(whole_of attic)" "a look changed something"
  hasnt "says no"
  typed up Attic $(signs)
  has "works    tape-names, tape-desk"
  hasnt "says no"
  echo 'Say the month.' > Plugins/tape-names/tape.md
  dock up Attic
  is "$(cat "$BED/attic/.claude/rules/tape.md")" "Say the month." "the rule"
  swap Computers/Attic.json '"tape-names": {}, "tape-desk": {}' ''
  dock up Attic
  has "tape-names: gone"
  has "tape-desk: gone"
  hasnt "says no"
  is "$(cat "$BED/attic/.config/tape/rules.md")" "Names begin with the year" "what stood there before"
  gone "$BED/attic/asked"
}

# Desk as a machine of OrbStack, with its root in the bed. uname, systemctl, findmnt and the packages are invented.
orb_machine() {
  fleet
  export ORB_ROOT="$BED/desk/root"
  mkdir -p "$ORB_ROOT/etc" "$ORB_ROOT/proc" "$ORB_ROOT/run" "$ORB_ROOT/usr/local/lib"
  printf 'PATH="/usr/bin"\n' > "$ORB_ROOT/etc/environment"
  : > "$ORB_ROOT/proc/mounts"
  echo '{ "plugins": { "orbstack-machine": { "folders": ["~/Booth"] } } }' > Sets/Everyday.json
  echo '{ "computer": 1, "name": "Desk", "system": "linux", "works_for": ["Own work"], "sets": ["Everyday"] }' > Computers/Desk.json
  on_desk '"orbstack-machine": {}'
  rm Computers/Attic.json
  printf '#!/bin/sh\ncase $1 in -r) echo "%s" ;; -n) echo booth ;; *) echo Linux ;; esac\n' "${1:-7.0.0-orbstack-1}" > "$BED/tools/uname"
  cat > "$BED/tools/systemctl" <<'TOOL'
#!/bin/sh
# Invented: a unit is enabled when its name lies in ~/.tools/enabled.
on=$HOME/.tools/enabled
mkdir -p "$on"
for name; do :; done
case $1 in
  is-enabled) [ -f "$on/$name" ] ;;
  enable) : > "$on/$name" ;;
  disable) rm -f "$on/$name" ;;
  show) echo 65536 ;;
esac
TOOL
  for one in nft unattended-upgrade unshare findmnt apt-get; do printf '#!/bin/sh\n' > "$BED/tools/$one"; done
  for one in nft unattended-upgrade unshare findmnt apt-get uname systemctl; do chmod +x "$BED/tools/$one"; done
}

# What lies in the root of the machine, and its environment.
root_of_it() { (cd "${ORB_ROOT:?}" && find . | sort; cat etc/environment); }

a_machine_of_orbstack_becomes_ready_and_goes_back() { # case
  orb_machine
  echo 'Ask before you push.' > Computers/Desk.md
  before=$(root_of_it)
  dock up
  has "Type on Desk: sudo sh '"
  said=$(HOME="$BED/desk" sh "$BED/desk/.oma/orbstack-machine/program/print.sh" claude)
  has "This is a separate Linux machine in OrbStack"
  has "no screen unless you have the tools"
  has "Ask before you push."
  script=$BED/desk/.oma/loading-dock/data/orbstack-machine/plugin/ready.sh
  HOME="$BED/desk" sh "$script" on > /dev/null
  dock check
  has "works    orbstack-machine"
  swap Sets/Everyday.json '"folders"' '"open": ["8300", "192.0.2.7:631"], "folders"'
  dock up
  has "is not ready yet (the way to the Mac closed). Type on Desk: sudo sh '"
  has "' on 8300 192.0.2.7:631"
  HOME="$BED/desk" sh "$script" on 8300 192.0.2.7:631 > /dev/null
  dock check
  has "works    orbstack-machine"
  said=$(cat "$ORB_ROOT/etc/loading-dock/network.nft")
  has "ip daddr 0.0.0.0/8 tcp dport 8300 accept"
  has "ip daddr 192.0.2.7 tcp dport 631 accept"
  echo "mac /mnt/mac/Users/Shared/Booth virtiofs rw 0 0" > "$ORB_ROOT/proc/mounts"
  dock check
  has "works    orbstack-machine"
  echo "mac /mnt/mac/Users/Shared/Music virtiofs rw 0 0" >> "$ORB_ROOT/proc/mounts"
  dock check
  has "sees more of the Mac than its folders say: /Users/Shared/Music."
  : > "$ORB_ROOT/proc/mounts"
  on_desk ''
  echo '{ "plugins": {} }' > Sets/Everyday.json
  rm Computers/Desk.md
  dock up
  has "sudo sh $ORB_ROOT/usr/local/lib/loading-dock/ready.sh off"
  gone "$BED/desk/.oma/loading-dock/data/machine.md"
  sh "$ORB_ROOT/usr/local/lib/loading-dock/ready.sh" off > /dev/null
  same "$before" "$(root_of_it)" "off did not put back what stood there"
}

on_a_machine_of_orbstack_what_somebody_wrote_stays() { # case
  orb_machine
  mkdir -p "$ORB_ROOT/etc/security/limits.d"
  echo mine > "$ORB_ROOT/etc/security/limits.d/50-loading-dock.conf"
  echo 'SSH_CLIENT=mine' >> "$ORB_ROOT/etc/environment"
  said=$(sh "$here/Plugins/orbstack-machine/ready.sh" on 2>&1)
  has "was left"
  sh "$here/Plugins/orbstack-machine/ready.sh" off > /dev/null
  is "$(cat "$ORB_ROOT/etc/security/limits.d/50-loading-dock.conf")" mine "their file"
  is "$(tail -n 1 "$ORB_ROOT/etc/environment")" 'SSH_CLIENT=mine' "their line"
}

where_there_is_no_orbstack_the_machine_stays_as_it_is() { # case
  orb_machine 6.0.0-generic
  before=$(root_of_it)
  dock up
  has "broken   orbstack-machine: Desk is not a machine of OrbStack"
  gone "$BED/desk/.oma/loading-dock/data/machine.md"
  said=$(sh "$here/Plugins/orbstack-machine/ready.sh" on 2>&1)
  has "Nothing was changed"
  same "$before" "$(root_of_it)" "something changed"
}

devices_of() { # the names in for
  echo "{ \"plugins\": { \"agent-desktops\": { \"for\": [$1] } } }" > Sets/Everyday.json
}

# Desk, a phone with the address $1, and a device that another network shares in under the same name.
network_of() {
  put "$BED/desk/.tools/status.json" <<END
{
  "BackendState": "Running",
  "TailscaleIPs": [
    "192.0.2.1"
  ],
  "Self": {
    "DNSName": "desk.example.ts.net.",
    "TailscaleIPs": [
      "192.0.2.1",
      "2001:db8::1"
    ]
  },
  "Peer": {
    "nodekey:1": {
      "DNSName": "phone.example.ts.net.",
      "TailscaleIPs": [
        "$1",
        "2001:db8::7"
      ]
    },
    "nodekey:2": {
      "DNSName": "phone.example.net.",
      "TailscaleIPs": [
        "192.0.2.99"
      ]
    }
  }
}
END
}

# The same machine with agent-desktops. Its packages are invented, and so are the page of noVNC and its sum.
desktops_machine() {
  orb_machine "$@"
  cp "$here/test/tools/systemctl" "$BED/tools/systemctl"
  devices_of '"Desk", "Phone"'
  network_of 192.0.2.7
  echo '{ "computer": 1, "name": "Desk", "system": "linux", "works_for": ["Own work"], "sets": ["Everyday"] }' > Computers/Desk.json
  on_desk '"agent-desktops": {}'
  for one in Xvnc websockify openbox tint2 xdotool import xprop xwininfo xdpyinfo xmodmap google-chrome-stable; do
    printf '#!/bin/sh\n' > "$BED/tools/$one"; chmod +x "$BED/tools/$one"
  done
  mkdir -p "$ORB_ROOT/usr/bin" "$ORB_ROOT/etc/xdg/openbox" "$BED/web" "$BED/pack/noVNC-1"
  echo '<number>4</number>' > "$ORB_ROOT/etc/xdg/openbox/rc.xml"
  # Invented: the service of the desktops lists what lies in ~/.tools/desktops.
  printf '#!/bin/sh\ncat "$HOME/.tools/desktops" 2>/dev/null || :\n' > "$ORB_ROOT/usr/bin/python3"
  chmod +x "$ORB_ROOT/usr/bin/python3"
  printf '%s\n' '<p id="loading_dock_note">of an earlier version</p>' '    <audio id="noVNC_bell">' > "$BED/pack/noVNC-1/vnc.html"
  tar -czf "$BED/web/v1.6.0.tar.gz" -C "$BED/pack" noVNC-1
  cp "$BED/pack/noVNC-1/vnc.html" "$BED/web/vnc.html"
  printf '#!/bin/sh\necho "5066103959ef4e9b10f37e5a148627360dd8414e4cf8a7db92bdbd022e728aaa  $1"\n' > "$BED/tools/sha256sum"
}

the_desktops_ask_nobody_for_a_password_and_leave_nothing() { # case
  desktops_machine
  dock up
  hasnt "password"
  has "opened port 6080"
  for one in claude codex copilot; do has "gave agent-desktops to $one"; done
  there "$BED/desk/.config/systemd/user/agent-desktops.service"
  dock check
  has "works    basics, agent-desktops"
  there "$BED/desk/.oma/agent-desktops/program/desktops/desktop_mcp.py"
  is "$(grep -c 'can use a sign-in' "$BED/desk/.oma/agent-desktops/program/vnc.html")" 1 "the sentence on the page"
  is "$(grep -c 'of an earlier version' "$BED/desk/.oma/agent-desktops/program/vnc.html")" 0 "the sentence of an earlier version is gone"
  is "$(grep -c '127.0.0.1:6080' "$BED/desk/.config/systemd/user/agent-desktops-page.service")" 1 "the page listens here only"
  is "$(grep -c 'program/page"' "$BED/desk/.config/systemd/user/agent-desktops-page.service")" 1 "the page gives out its own folder"
  same vnc.html "$(ls "$BED/desk/.oma/agent-desktops/program/page")" "the folder of the page holds more than noVNC"
  dock up
  hasnt "agent-desktops:"
  # The file of a password that the person typed for an earlier version.
  echo hidden > "$BED/desk/.oma/agent-desktops/config/vncpasswd"
  dock up
  has "took the old password file of the desktops away"
  gone "$BED/desk/.oma/agent-desktops/config/vncpasswd"
  # A change waits while a desktop is open.
  printf '1\t:101\t5911\tClaude\n' > "$BED/desk/.tools/desktops"
  echo '{ "plugins": { "agent-desktops": { "port": "" } } }' > Sets/Everyday.json
  dock up
  has "a change now would close them: Claude (DISPLAY=:101)"
  there "$BED/desk/.config/systemd/user/agent-desktops.service"
  rm "$BED/desk/.tools/desktops"
  dock up
  has "closed port 6080"
  on_desk ''
  dock up
  has "sudo apt-get remove"
  has "&& sudo apt-get autoremove && sudo rm -f /etc/apt/"
  same "" "$(find "$BED/desk/.oma/agent-desktops" 2>/dev/null)" "something of the desktops is left"
  gone "$BED/desk/.oma/agent-desktops"
  gone "$BED/desk/.config/systemd/user/agent-desktops-page.service"
}

the_desktops_go_only_to_the_programs_that_agents_names() { # case
  desktops_machine
  cp "$BED/tools/more/grok" "$BED/tools/"
  dock up
  has "gave agent-desktops to copilot"
  hasnt "gave agent-desktops to grok"
  echo '{ "plugins": { "agent-desktops": { "for": ["Desk"], "agents": ["claude-code", "codex"] } } }' > Sets/Everyday.json
  dock up
  same "agent-desktops@loading-dock-desktops" "$(cat "$BED/desk/.tools/claude")" "Claude Code lost it"
  same "agent-desktops@loading-dock-desktops" "$(cat "$BED/desk/.tools/codex")" "Codex lost it"
  is "$(grep -c agent-desktops "$BED/desk/.tools/copilot")" 0 "Copilot still has it"
  # Grok Build gets nothing, also when agents names it: nobody has looked how it starts the tools.
  echo '{ "plugins": { "agent-desktops": { "for": ["Desk"], "agents": ["grok"] } } }' > Sets/Everyday.json
  dock up
  is "$ended" 0 "the end of up"
  same "" "$(cat "$BED/desk/.tools/claude" "$BED/desk/.tools/codex" "$BED/desk/.tools/copilot")" "somebody still has it"
  hasnt "gave agent-desktops to grok"
}

the_desktops_open_only_to_the_devices_that_are_named() { # case
  desktops_machine
  list=$BED/desk/.oma/agent-desktops/config/for
  devices_of ''
  dock up
  has 'Under agent-desktops write "for"'
  hasnt "opened port"
  devices_of '"Desk", "Tablet"'
  dock up
  has "has no device Tablet, which for of agent-desktops names. It has: desk, phone"
  hasnt "opened port"
  devices_of '"Desk", "Phone"'
  dock up
  has "opened port 6080"
  same "$(printf '192.0.2.1\n2001:db8::1\n192.0.2.7\n2001:db8::7')" "$(cat "$list")" "the addresses that may ask"
  is "$(grep -c 'door_for.DoorFor' "$BED/desk/.config/systemd/user/agent-desktops-page.service")" 1 "the page asks who it is"
  # Out of the private network the addresses from before stay, for the same names.
  before=$(cat "$list")
  : > "$BED/desk/.tools/away"
  dock up
  has "works    basics, agent-desktops"
  same "$before" "$(cat "$list")" "the addresses from before"
  # For other names the page closes, and so it stays for the first ones again.
  devices_of '"Desk"'
  dock up
  has "waits    agent-desktops: The page of the desktops on Desk is closed for now"
  has "closed port 6080"
  same "" "$(cat "$list")" "somebody may still ask out of the network"
  devices_of '"Desk", "Phone"'
  dock up
  has "is closed for now"
  hasnt "opened port"
  same "" "$(cat "$list")" "somebody may ask by names that nobody looked up"
  rm "$BED/desk/.tools/away"
  dock up
  has "opened port 6080"
  same "$before" "$(cat "$list")" "the addresses, back in the network"
  network_of 192.0.2.8
  dock check
  has "has another address in the private network now"
  # The list holds at once, also while a desktop is open.
  printf '1\t:101\t5911\tClaude\n' > "$BED/desk/.tools/desktops"
  dock up
  is "$(grep -c '192.0.2.8' "$list")" 1 "the new address"
  hasnt "would close them"
  # Also when the port beside it cannot be.
  swap Sets/Everyday.json '"for": \["Desk", "Phone"\]' '"for": ["Desk"], "port": "x"'
  dock up
  has "the setting port cannot be"
  is "$(grep -c '192.0.2.8' "$list")" 0 "the phone may still ask"
  devices_of ''
  dock up
  has "closed port 6080"
  same "" "$(cat "$list")" "somebody may still ask"
}

desktops_name_the_line_for_the_packages_and_stay_off_other_machines() { # case
  desktops_machine
  rm "$BED/tools/Xvnc"
  dock up
  has "(Xvnc). Type on Desk: sudo sh '"
  sed 's/7.0.0-orbstack-1/6.0.0-generic/' "$BED/tools/uname" > "$BED/tools/uname.other"
  cp "$BED/tools/uname.other" "$BED/tools/uname"
  dock up
  has "broken   agent-desktops: Desk is not a machine of OrbStack"
  gone "$BED/desk/.config/systemd/user/agent-desktops.service"
}

an_addition_for_the_machine_needs_the_orbstack_plugin() { # case
  fleet
  echo 'Ask first.' > Computers/Desk.md
  dock plan Desk
  has "Desk has no orbstack-machine that would read it"
}

# Antigravity stands beside the three only here.
with_antigravity() {
  fleet
  cp "$BED/tools/more/agy" "$BED/tools/"
}

antigravity_takes_skills_and_a_plugin_and_off_takes_them_back() { # case
  with_antigravity
  dock up Desk
  there "$BED/desk/.gemini/config/skills/tape-names/SKILL.md"
  is "$(cat "$BED/desk/.tools/agy")" lamp "the plugin of Antigravity"
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Desk
  gone "$BED/desk/.gemini/config/skills/tape-names"
  is "$(cat "$BED/desk/.tools/agy")" "" "the plugin of Antigravity after it went"
}

antigravity_gets_its_fields_and_waits_for_a_sign_in() { # case
  with_antigravity
  swap Sets/Everyday.json '"tape-names": {} }' '"tape-names": {}, "antigravity": { "ask": false } }'
  dock up Desk
  has "waits    antigravity: Type on Desk: agy login --no-browser"
  said=$(cat "$BED/desk/.gemini/antigravity-cli/settings.json")
  has '"toolPermission": "always-proceed"'
  : > "$BED/desk/.tools/signed-in"
  dock up Desk
  has "works    basics, antigravity, lamp, tape-names"
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Desk
  gone "$BED/desk/.gemini/antigravity-cli/settings.json"
}

# Grok Build stands beside the three only here.
with_grok() {
  fleet
  cp "$BED/tools/more/grok" "$BED/tools/"
}

grok_takes_skills_and_a_plugin_and_off_takes_them_back() { # case
  with_grok
  dock up Desk
  there "$BED/desk/.grok/skills/tape-names/SKILL.md"
  is "$(cat "$BED/desk/.tools/grok")" lamp "the plugin of Grok Build"
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Desk
  gone "$BED/desk/.grok/skills/tape-names"
  is "$(cat "$BED/desk/.tools/grok")" "" "the plugin of Grok Build after it went"
}

grok_gets_its_settings_and_waits_for_a_sign_in() { # case
  with_grok
  swap Sets/Everyday.json '"tape-names": {} }' '"tape-names": {}, "grok": { "ask": false, "effort": "high" } }'
  dock up Desk
  has "waits    grok: Type on Desk: grok login --device-auth"
  said=$(cat "$BED/desk/.grok/managed_config.toml")
  has 'permission_mode = "always-approve"'
  has 'default_reasoning_effort = "high"'
  hasnt '[memory]'
  : > "$BED/desk/.tools/signed-in"
  dock up Desk
  has "works    basics, grok, lamp, tape-names"
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Desk
  gone "$BED/desk/.grok/managed_config.toml"
}

# A node that says where its program lies, as the real one does.
fake_node() {
  printf '#!/bin/sh\ncase $1 in -p) echo "$0" ;; *) echo v24.0.0 ;; esac\n' | put "$1"
  chmod +x "$1"
}

# Brings an archive for the node of Loading Dock and names it in the set. "up" lays it only after a yes to its sign.
node_to_come() {
  mkdir -p "$BED/web"
  sums=
  for one in arm64 x64; do
    folder=node-v24.0.0-$(uname -s | tr 'A-Z' 'a-z')-$one
    fake_node "$BED/pack/$folder/bin/node"
    tar -czf "$BED/web/$folder.tar.gz" -C "$BED/pack" "$folder"
    sums="$sums${sums:+, }\"${folder#node-v24.0.0-} $(shasum -a 256 "$BED/web/$folder.tar.gz" | cut -d ' ' -f 1)\""
  done
  swap Sets/Everyday.json '"node": {}, ' ''
  swap Sets/Everyday.json '"plugins": {' "\"plugins\": { \"node\": { \"version\": \"24.0.0\", \"sums\": [$sums] },"
}

# An invented Mail Room. What "status" says is the file ~/.tools/mail-says, and then it ends with the number in mail-ends.
mail_room() {
  mkdir -p "$BED/mail/bin" "$BED/mail/plugin" "$BED/mail/.claude-plugin"
  echo '{ "name": "mail-room-marketplace", "plugins": [ { "name": "mail-room", "source": "./plugin" } ] }' > "$BED/mail/.claude-plugin/marketplace.json"
  put "$BED/mail/bin/mailroom" <<'MAIL'
#!/bin/sh
case $1 in
  status) [ -f "$HOME/.tools/mail-says" ] || exit 0; cat "$HOME/.tools/mail-says"; exit "$(cat "$HOME/.tools/mail-ends")" ;;
  show)
    [ "$*" = "show --off all" ] || exit 1
    if [ -f "$HOME/.tools/shown" ]; then rm "$HOME/.tools/shown"; echo "No longer shown: 8080."; else echo "Nothing is shown."; fi ;;
esac
MAIL
  echo '#!/bin/sh' > "$BED/mail/bin/mailroom-open"
  chmod +x "$BED/mail/bin/"*
  mkdir -p "$BED/mail/src"
  echo first | tee "$BED/mail/src/main.ts" > "$BED/mail/package.json"
  put "$BED/mail/install/up" <<'MAIL'
mark="made by Mail Room"
oma=$HOME/.oma/mail-room
bin=${2:-$HOME/.local/bin}
mkdir -p "$bin" "$oma/program" "$oma/config" "$oma/data" "$HOME/.config/systemd/user"
cp -R "$(dirname "$0")/../bin" "$(dirname "$0")/../src" "$(dirname "$0")/../package.json" "$oma/program/"
echo "$mark: $bin" > "$oma/program/.mail-room"
for one in mailroom mailroom-open; do
  printf '#!/bin/sh\n# %s\nexec "%s" "$@"\n' "$mark" "$oma/program/bin/$one" > "$bin/$one"
  chmod +x "$bin/$one"
done
[ "$1" = laptop ] || exit 0
node=$(command -v node) && node=$("$node" -p process.execPath)
echo 1 >> "$oma/data/installs"
cat > "$HOME/.config/systemd/user/mail-room.service" <<UNIT
# $mark
[Service]
ExecStart="$node" "$oma/program/src/main.ts" laptop
UNIT
systemctl --user restart mail-room
MAIL
  put "$BED/mail/install/off" <<'MAIL'
rm -f "$HOME/.local/bin/mailroom" "$HOME/.local/bin/mailroom-open" "$HOME/.config/systemd/user/mail-room.service"
rm -rf "$HOME/.oma/mail-room/program"
systemctl --user disable --now mail-room
MAIL
  git -C "$BED/mail" init -q
  git -C "$BED/mail" add -A
  git -C "$BED/mail" -c user.name=Maker -c user.email=maker@example.org commit -q -m first
  export GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0="url.$BED/mail.insteadOf" GIT_CONFIG_VALUE_0=https://github.com/krzysztofdudek/MailRoom
  fake_node "$BED/tools/node"
  printf '#!/bin/sh\n' > "$BED/tools/rsync"
  chmod +x "$BED/tools/rsync"
  put Sets/Everyday.json <<MAIL
{ "plugins": { "mail-room": { "version": "$(git -C "$BED/mail" rev-parse HEAD)", "laptop": "Desk", "hosts": ["Attic=attic"] } } }
MAIL
  swap Computers/Attic.json ', "plugins": {.*} }' ' }'
  swap Computers/Attic.json ' }$' ''
  echo '}' >> Computers/Attic.json
}

mail_room_stands_on_both_sides_and_off_leaves_nothing() { # case
  fleet
  mail_room
  dock up
  is "$ended" 0 "the end of up"
  has "works    basics, node, mail-room"
  is "$(cat "$BED/desk/.oma/mail-room/config/laptop.json")" '{"hosts": [{"name": "Attic", "ssh": "attic"}], "box": "~/Box"}' "the settings of Mail Room"
  there "$BED/desk/.tools/running/mail-room"
  said=$(cat "$BED/desk/.config/systemd/user/mail-room.service")
  has "KillMode=process"
  has "WantedBy=graphical-session.target"
  is "$(cat "$BED/desk/.tools/claude" 2>/dev/null)" "" "the agent plugins on desk"
  gone "$BED/desk/.oma/bin/xdg-open"
  gone "$BED/attic/.oma/mail-room/config/laptop.json"
  gone "$BED/attic/.config/systemd/user/mail-room.service"
  there "$BED/attic/.oma/bin/xdg-open"
  is "$(cat "$BED/attic/.tools/claude")" mail-room@mail-room-marketplace "the agent plugin on attic"
  said=$(cat "$BED/attic/.claude/settings.json")
  has "\"BROWSER\": \"$BED/attic/.oma/bin/mailroom-open\""
  : > "$BED/attic/.tools/shown"
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up
  has "No longer shown: 8080."
  gone "$BED/attic/.oma/bin/xdg-open"
  gone "$BED/desk/.tools/running/mail-room"
  said=$(cat "$BED/attic/.claude/settings.json" 2>/dev/null)
  hasnt "BROWSER"
}

mail_room_leaves_an_xdg_open_of_the_computer_in_charge() { # case
  fleet
  mail_room
  printf '#!/bin/sh\n' > "$BED/tools/xdg-open"
  chmod +x "$BED/tools/xdg-open"
  dock up
  has "works    basics, node, mail-room"
  gone "$BED/attic/.oma/bin/xdg-open"
}

mail_room_waits_for_a_host_that_is_off_and_names_one_without_it() { # case
  fleet
  mail_room
  dock up
  printf 'This is the laptop side.\nCannot reach Attic (Connection refused): check that it is on.\n' | put "$BED/desk/.tools/mail-says"
  echo 3 > "$BED/desk/.tools/mail-ends"
  dock check Desk
  has "waits    mail-room: Cannot reach Attic (Connection refused): check that it is on"
  hasnt "broken"
  printf 'This is the laptop side.\nAttic has no Mail Room at ~/x. Install it there.\n' > "$BED/desk/.tools/mail-says"
  echo 1 > "$BED/desk/.tools/mail-ends"
  dock check Desk
  has "broken   mail-room: Attic has no Mail Room at ~/x. To mend it: loading-dock up Attic"
}

mail_room_stops_at_once_when_a_computer_is_taken_out() { # case
  fleet
  mail_room
  swap Sets/Everyday.json '"Attic=attic"' '"Attic=attic", "Booth=booth"'
  dock up Desk
  has "works    basics, node, mail-room"
  dock up Desk
  hasnt "mail-room:"
  swap Sets/Everyday.json ', "Booth=booth"' ''
  mv "$BED/tools/node" "$BED/node"
  dock up Desk
  has "waits    mail-room: It needs node first"
  has "stopped Mail Room, because not every computer"
  gone "$BED/desk/.tools/running/mail-room"
  mv "$BED/node" "$BED/tools/node"
  dock up Desk
  has "started mail-room"
  has "works    basics, node, mail-room"
  said=$(cat "$BED/desk/.oma/mail-room/config/laptop.json") && hasnt booth
}

a_plugin_that_changes_the_system_comes_only_by_the_card() { # case
  fleet
  swap Plugins/tape-names/plugin.json '"what"' '"changes_system": "It turns up the volume of the whole computer", "what"'
  swap Plugins/lamp/plugin.json '"what"' '"needs": ["tape-names"], "what"'
  dock plan Desk
  has 'left out tape-names. It changes the system: It turns up the volume of the whole computer. No set brings such a plugin. To get it, write "tape-names": {} under plugins on the card of Desk'
  dock up Desk
  has "waits    lamp: It needs tape-names. It changes the system:"
  gone "$BED/desk/.oma/loading-dock/data/tape-names"
  on_desk '"tape-names": {}'
  dock plan Desk
  has "* system   tape-names: It turns up the volume of the whole computer"
  dock up Desk
  has "works    tape-names, lamp"
  # As on a computer that got it by a set.
  on_desk ''
  typed up Desk
  has "no plan has shown"
  typed plan Desk
  has '* goes     tape-names. It changes the system: It turns up the volume of the whole computer. No set brings such a plugin. To keep it, write "tape-names": {}'
  there "$BED/desk/.oma/loading-dock/data/tape-names"
  dock up Desk
  gone "$BED/desk/.oma/loading-dock/data/tape-names"
}

a_public_plugin_that_left_its_set_is_named_with_the_way_to_keep_it() { # case
  fleet
  on_desk '"tailscale": {}'
  dock up Desk
  on_desk ''
  dock plan Desk
  has "* goes     tailscale. It changes the system: Tailscale runs as a service of root"
}

# Whoever writes a line with sudo into a public plugin says here whether it changes the system.
a_mail_room_installed_by_hand_is_not_deleted() { # case
  fleet
  mail_room
  put "$BED/desk/.oma/mail-room/program/.mail-room" </dev/null
  put "$BED/desk/.oma/mail-room/config/mine" </dev/null
  dock up Desk
  has "waits    mail-room: On Desk Mail Room was installed by hand, and it is not the version"
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Desk
  has "mail-room: gone. It had only waited"
  there "$BED/desk/.oma/mail-room/program/.mail-room"
  there "$BED/desk/.oma/mail-room/config/mine"
}

a_mail_room_installed_by_hand_is_taken_over_on_both_sides() { # case
  fleet
  mail_room
  echo '{ "box": "~/Box", "hosts": [ { "name": "Attic", "ssh": "attic" } ] }' | put "$BED/desk/.oma/mail-room/config/laptop.json"
  HOME=$BED/desk sh "$BED/mail/install/up" laptop
  HOME=$BED/attic sh "$BED/mail/install/up" host
  echo '{ "env": { "BROWSER": "mailroom-open" } }' | put "$BED/attic/.claude/settings.json"
  dock takes Desk
  same "$(printf 'will\t%s\tmail-room\n' "command	~/.local/bin/mailroom" "command	~/.local/bin/mailroom-open" "service	mail-room" "file	~/.oma/mail-room/program" \
    "field	~/.oma/mail-room/config/laptop.json hosts" "field	~/.oma/mail-room/config/laptop.json box")" "$said" "the things"
  dock plan Desk
  has "takes    mail-room: 6 things stand here already and are the same"
  before=$(hand_made mail-room)
  dock up
  is "$ended" 0 "the end of up"
  dock up
  same "$before" "$(hand_made mail-room)" "something was written anew or started again"
  said=$(cat "$BED/attic/.claude/settings.json")
  has '"BROWSER": "mailroom-open"'
  there "$BED/attic/.oma/mail-room/program/.mail-room"
  # It reads its settings only when it starts.
  swap Sets/Everyday.json '"Attic=attic"' '"Attic=attic", "Booth=booth"'
  dock plan Desk
  has "a new start of Mail Room, which reads its settings only then"
  dock up Desk
  is "$(wc -l < "$BED/desk/.oma/mail-room/data/installs" | tr -d ' ')" 2 "how often it was started"
  said=$(cat "$BED/desk/.oma/mail-room/config/laptop.json") && has Booth
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up
  for one in desk attic; do
    gone "$BED/$one/.local/bin/mailroom"
    gone "$BED/$one/.oma/mail-room/program"
    gone "$BED/$one/.oma/bin/mailroom"
  done
  gone "$BED/desk/.tools/running/mail-room"
}

each_public_plugin_with_sudo_says_whether_it_changes_the_system() { # case
  for one in "$here"/Plugins/*/; do
    grep -qw sudo "$one"*.sh || continue
    name=$(basename "$one")
    # These only install ordinary packages, or let a service of the person go on after they sign out.
    case $name in basics | concierge | mail-room | caretaker | tools | t3-code) continue ;; esac
    grep -q '"changes_system":' "$one/plugin.json" || wrong "$name has a line with sudo, and no changes_system"
  done
  said=$(cat "$here"/Sets/*.json)
  for one in "$here"/Plugins/*/; do
    ! grep -q '"changes_system":' "$one/plugin.json" || hasnt "\"$(basename "$one")\": "
  done
}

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
    'Switched off: reading the disk.' 'Whether the guard stands over ssh is not known. From another computer, `type kill` must answer.' 'Attic does not answer at https://attic.example.net:4747.' > "$BED/desk/.tools/troubles"
  dock check Desk
  has "waits    caretaker: On Desk: Nobody can be told"
  has "broken   caretaker: The disk was last read at 09:05."
  has "broken   caretaker: The service runs, but has written no line yet."
  hasnt "Switched off"
  hasnt "over ssh is not known"
  hasnt "Attic does not answer"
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
case $1 in -p) echo "$0" ;; */pack.mjs) exec sh "$@" ;; *) echo v24.0.0 ;; esac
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

with_bash_as_sh_nothing_is_said_of_a_child_that_was_ended() { # case
  fleet
  ln -s /bin/bash "$BED/tools/sh"
  export SHELL=/bin/bash
  caretaker_maker '"door": "4747", "for": ["Phone"]'
  network_of 192.0.2.7
  dock up Desk
  has "works    basics, node, caretaker"
  has "opened port 4747"
  hasnt "Terminated"
  hasnt "Killed"
}

caretaker_opens_no_port_until_somebody_is_named() { # case
  fleet
  caretaker_maker '"door": "4747"'
  network_of 192.0.2.7
  dock up Desk
  has 'waits    caretaker: Caretaker on Desk answers no other computer yet, and opens no port. Under caretaker write "for"'
  gone "$BED/desk/.tools/doors"
  said=$(cat "$BED/desk/.oma/caretaker/config/settings.json") && has '"door": null'
  dock check Desk
  has 'Under caretaker write "for"'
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

# Desk carries the desk. What Front Desk is, is invented here: two scripts where its programs lie, and a node that runs them.
desk_of_questions() { # the further settings of front-desk, each with a comma before it
  fleet
  mkdir -p "$BED/desk/.oma/front-desk/program/src/programs" Plugins/node
  echo '{ "plugin": 1, "what": "Node" }' > Plugins/node/plugin.json
  : | tee Plugins/node/linux.sh > Plugins/node/mac.sh
  echo '#!/bin/sh
exec sh "$@"' > "$BED/tools/node"
  chmod +x "$BED/tools/node"
  program=$BED/desk/.oma/front-desk/program
  cat > "$program/src/programs/front-desk.ts" <<'END'
older=$HOME/.tools/older
said() { [ -f "$older" ] || echo "Changed: $1"; }
# Writes what comes in to the file, when that is another thing than it holds.
keep() { new=$(cat); if [ "$new" = "$(cat "$1" 2>/dev/null)" ]; then said no; else echo "$new" > "$1"; said yes; fi; }
case $1 in
  status) json=$HOME/.oma/front-desk/data/desk/desk.json
    [ "$2" != --json ] || [ ! -f "$older" ] || { echo 'front-desk status takes no --json.'; exit 2; }
    knows=true shut=no ends=0 page=null
    if [ -f "$HOME/.tools/stranger" ]; then knows=false ends=3
    elif [ -f "$json" ] && ! grep -q no_page_for "$json"; then shut=yes ends=5 page='{"opens_for_nobody":"no-list","not_listed":[]}'
    fi
    file=$HOME/.oma/front-desk/config/computer.json
    over=; [ ! -f "$HOME/.tools/before-talks" ] || ! grep -q '"talks"' "$file" || over='"talks"'
    [ ! -f "$HOME/.tools/no-copy" ] || ends=5
    # As the real one, which says trouble on the other way out.
    [ $ends = 0 ] || exec >&2
    if [ "$2" = --json ]; then
      printf '{"form":1,"computer":{"passed_over":[%s]},"key":{"public":"Bkey"},"desk":{"answers":true,"knows_this_computer":%s},"page":%s}\n' "$over" $knows "$page"
    else
      [ $shut = no ] || echo "The page opens for nobody: this desk has 2 areas."
      if grep -q '"talks": true' "$file"; then echo "The page may talk with the agents of this computer: 2 open threads, not read for the page yet."
      else echo "The page does not talk with the agents of this computer. \"talks\": true in $file lets it."
      fi
      [ ! -f "$HOME/.tools/no-copy" ] || echo "The copy of this desk is too old."
    fi
    exit $ends ;;
  setup) if [ "$2" = --desk ]; then
      mkdir -p "$HOME/.oma/front-desk/config"; file=$HOME/.oma/front-desk/config/computer.json
      if [ -f "$file" ]; then said no
      else printf '{\n  "form": 1,\n  "server": { "address": "%s" },\n  "name": "%s"\n}\n' "$3" "$5" > "$file"; said yes
      fi
    else mkdir -p "$2"
      if [ -f "$2/desk.json" ]; then said no; else printf '{\n  "port": 4600\n}\n' > "$2/desk.json"; said yes; fi
    fi ;;
esac
END
  echo ':' > "$program/src/programs/service.ts"
  git -C "$program" init -q
  git -C "$program" add -A
  git -C "$program" -c user.name=Maker -c user.email=maker@example.org commit -q -m change
  questions_version=$(git -C "$program" rev-parse HEAD)
  echo "$questions_version" > "$program/.git/loading-dock"
  network_of 192.0.2.7
  echo '{ "computer": 1, "name": "Desk", "system": "linux", "works_for": ["Own work"], "sets": ["Everyday"] }' > Computers/Desk.json
  asked "$1"
}

asked() {
  echo "{ \"plugins\": { \"front-desk\": { \"version\": \"$questions_version\", \"page\": \"https://desk.example.ts.net:4600\", \"desk_on\": \"Desk\", \"person\": \"Marta Quill\"$1 } } }" > Sets/Everyday.json
}

the_page_of_questions_is_shut_to_the_named_devices() { # case
  desk_of_questions ''
  json=$BED/desk/.oma/front-desk/data/desk/desk.json
  asked ', "no_page_for": []'
  dock plan Desk
  has "* opens    front-desk: no_page_for is nothing"
  asked ''
  dock plan Desk
  hasnt "computers is nothing"
  has "can open the page and answer in your name"
  dock up Desk
  has "set up the desk"
  has 'Under front-desk write "no_page_for"'
  is "$(grep -c no_page_for "$json")" 0 "a list that nobody wrote"
  dock check Desk
  has 'Under front-desk write "no_page_for"'
  asked ', "no_page_for": ["Phone"]'
  dock up Desk
  has "works    basics, node, front-desk"
  is "$(grep -c '"no_page_for": \["192.0.2.7", "2001:db8::7"\]' "$json")" 1 "the addresses of the phone"
  before=$(all_of desk)
  dock up Desk
  same "$before" "$(all_of desk)" "the second up changed something"
  hasnt "set up"
  : > "$BED/desk/.tools/stranger"
  dock check Desk
  has 'the desk does not know Desk. To mend it: write "Desk=Bkey@Own work" on the card of Desk'
  rm "$BED/desk/.tools/stranger"
  : > "$BED/desk/.tools/older"
  dock check Desk
  has "as with a Front Desk older than 0.1.11"
  dock up Desk
  has "waits    front-desk: On Desk Front Desk is older than 0.1.11. Under front-desk write a commit of 0.1.11 or newer"
  rm "$BED/desk/.tools/older"
  swap "$json" '"192.0.2.7", ' ''
  dock up Desk
  has "somebody has changed the field no_page_for"
  is "$(grep -c '"no_page_for": \["2001:db8::7"\]' "$json")" 1 "the list changed by hand"
  swap "$json" '\["2001:db8::7"\]' '["192.0.2.7", "2001:db8::7"]'
  dock up Desk
  has "works    basics, node, front-desk"
  network_of 192.0.2.8
  dock check Desk
  has "a device of the setting no_page_for has another address"
  asked ', "no_page_for": ["Tablet"]'
  dock up Desk
  has "has no device Tablet, which no_page_for of front-desk names. It has: desk, phone"
  is "$(grep -c '192.0.2.7' "$json")" 1 "the list before stays"
  asked ', "no_page_for": []'
  dock up Desk
  is "$(grep -c '"no_page_for": \[\]' "$json")" 1 "the empty list"
  has "works    basics, node, front-desk"
  is "$(grep -c ^http "$BED/desk/.tools/doors")" 1 "the open ports"
  # Whoever must not see it from now on finds it closed, also when node does not work.
  echo 'check() { [ ! -f "$HOME/no-node" ] || broken "Node fell" "put it up"; }' > Plugins/node/linux.sh
  : > "$BED/desk/no-node"
  asked ', "no_page_for": ["Phone"]'
  dock up Desk
  has "waits    front-desk: It needs node first"
  has "closed port 4600"
  same "" "$(cat "$BED/desk/.tools/doors")" "the page is open"
  rm "$BED/desk/no-node"
  asked ', "no_page_for": ["Phone"], "computers": ["Attic=Akey@Own work", "Booth=Ckey@Own work"]'
  dock up Desk
  has "works    basics, node, front-desk"
  has "opened port 4600"
  # So does a computer whose key the card no longer has. One more closes nothing.
  asked ', "no_page_for": ["Phone"], "computers": ["Attic=Akey@Own work", "Booth=Ckey@Own work", "Den=Dkey@Own work"]'
  dock plan Desk
  has "* opens    front-desk: computers: before"
  dock up Desk
  hasnt "closed port"
  : > "$BED/desk/no-node"
  asked ', "no_page_for": ["Phone"], "computers": ["Attic=Akey@Own work"]'
  dock up Desk
  has "closed port 4600"
  rm "$BED/desk/no-node"
  : > "$BED/desk/.tools/older"
  dock up Desk
  has "waits    front-desk: On Desk Front Desk is older"
  same "" "$(cat "$BED/desk/.tools/doors")" "the page is open and the desk still knows the old key"
  rm "$BED/desk/.tools/older"
  dock up Desk
  has "works    basics, node, front-desk"
  has "opened port 4600"
  # Out of the network the same names stay as they are.
  : > "$BED/desk/.tools/away"
  dock up Desk
  hasnt "closed port"
  is "$(grep -c ^http "$BED/desk/.tools/doors")" 1 "the open ports out of the network"
  # A port that Tailscale does not close is named.
  rm "$BED/desk/.tools/away"
  : > "$BED/desk/.tools/no-network"
  asked ', "no_page_for": ["Phone", "Desk"], "computers": ["Attic=Akey@Own work"]'
  dock up Desk
  has "waits    front-desk: Port 4600 on Desk may still be open to somebody whom the card no longer lets in"
  rm "$BED/desk/.tools/no-network"
  dock up Desk
  has "closed port 4600"
  has "works    basics, node, front-desk"
}

the_page_talks_with_agents_only_while_the_card_says_so() { # case
  desk_of_questions ', "no_page_for": []'
  file=$BED/desk/.oma/front-desk/config/computer.json
  dock up Desk
  has "works    basics, node, front-desk"
  is "$(grep -c talks "$file")" 0 "a field that nobody asked for"
  # A plugin that stands from before the setting was there: nobody is asked for what stays off.
  stood=$BED/desk/.oma/loading-dock/data/front-desk/settings
  cp "$stood" "$BED/stood"
  grep -v '^talks=' "$BED/stood" > "$stood"
  dock plan Desk
  has "changes  front-desk"
  hasnt "front-desk: talks:"
  asked ', "no_page_for": [], "talks": "true"'
  dock plan Desk
  has "* opens    front-desk: talks: before nothing, after \"true\""
  cp "$BED/stood" "$stood"
  dock plan Desk
  has "* opens    front-desk: talks: before \"false\", after \"true\""
  has "* means    front-desk: whoever reaches the page of Front Desk can give orders to the agents"
  dock up Desk
  has "works    basics, node, front-desk"
  is "$(grep -c '"talks": true' "$file")" 1 "the field talks"
  before=$(all_of desk)
  dock up Desk
  same "$before" "$(all_of desk)" "the second up changed something"
  : > "$BED/desk/.tools/no-copy"
  dock check Desk
  has "The copy of this desk is too old. To mend it"
  rm "$BED/desk/.tools/no-copy"
  : > "$BED/desk/.tools/before-talks"
  dock check Desk
  has "Front Desk on Desk is older than 0.1.14, so the page does not talk with its agents"
  rm "$BED/desk/.tools/before-talks"
  : > "$BED/desk/.tools/older"
  dock up Desk
  has "On Desk Front Desk is older than 0.1.14. Under front-desk write a commit of 0.1.14 or newer"
  rm "$BED/desk/.tools/older"
  # Taken away before anything that can fail.
  echo 'check() { [ ! -f "$HOME/no-node" ] || broken "Node fell" "put it up"; }' > Plugins/node/linux.sh
  : > "$BED/desk/no-node"
  asked ', "no_page_for": []'
  dock up Desk
  has "waits    front-desk: It needs node first"
  is "$(grep -c talks "$file")" 0 "the page still talks with the agents"
  rm "$BED/desk/no-node"
  dock up Desk
  has "works    basics, node, front-desk"
  # Nor is the field forgotten in a file that nobody can read.
  asked ', "no_page_for": [], "talks": "true"'
  dock plan Desk
  dock up Desk
  cp "$file" "$BED/whole.json"
  echo ',' >> "$file"
  asked ', "no_page_for": []'
  dock up Desk
  has "computer.json cannot be read"
  cp "$BED/whole.json" "$file"
  dock up Desk
  has "works    basics, node, front-desk"
  is "$(grep -c talks "$file")" 0 "the field talks after the mend"
  # What somebody wrote by hand is neither written over nor taken out.
  swap "$file" '"form": 1,' '"form": 1, "talks": true,'
  dock up Desk
  has "waits    front-desk: On Desk the page of Front Desk may talk with the agents, because somebody wrote"
  dock check Desk
  has "because somebody wrote"
  is "$(grep -c '"talks": true' "$file")" 1 "the field written by hand"
  swap "$file" '"talks": true,' '"talks": false,'
  asked ', "no_page_for": [], "talks": "true"'
  dock up Desk
  has "the field talks in ~/.oma/front-desk/config/computer.json is set already"
  is "$(grep -c '"talks": false' "$file")" 1 "written over"
  swap "$file" '"talks": false,' ''
  asked ', "no_page_for": [], "talks": "yes"'
  dock up Desk
  has 'front-desk takes true or false as talks, and "yes" stands there'
}

an_older_front_desk_keeps_its_files_and_one_installed_by_hand_stays() { # case
  desk_of_questions ', "no_page_for": []'
  place=$BED/desk/.oma/front-desk
  echo theirs | put "$BED/desk/.config/front-desk/computer.json"
  dock up Desk
  has "waits    front-desk: On Desk there is a Front Desk that keeps its files in ~/.config/front-desk, as before 0.1.9"
  is "$(cat "$BED/desk/.config/front-desk/computer.json")" theirs "their settings"
  rm -r "$BED/desk/.config/front-desk"
  dock up Desk
  has "works    basics, node, front-desk"
  echo key | put "$place/config/key"
  echo settings | put "$place/config/computer.json"
  echo asked | put "$place/data/questions.jsonl"
  echo '{}' | put "$place/data/desk.json"
  ln -s "$place/config" "$BED/desk/.config/front-desk"
  dock up Desk
  has "moved the files of Front Desk"
  is "$(cat "$place/data/computer/key")" key "the key of the computer"
  is "$(cat "$place/data/desk/questions.jsonl")" asked "the questions"
  there "$place/data/desk/desk.json"
  gone "$BED/desk/.config/front-desk"
  gone "$place/config/key"
}

# A Front Desk that an older tool of Marta laid: its program in a folder of its own, 0.1.13 where nothing else is said, a command
# and a service that start it, and on the computer of the desk the desk with a door. The program of the card is 0.1.14.
front_desk_by_hand() { # the version that stands there, the further settings of the card
  desk_of_questions ''
  maker=$BED/nowhere/github.com/krzysztofdudek/FrontDesk
  mkdir -p "$BED/nowhere/github.com/krzysztofdudek"
  mv "$program" "$maker"
  rm -r "$BED/desk/.oma/front-desk" "$maker/.git/loading-dock"
  for one in 0.1.13 0.1.14 0.1.15; do
    printf '{ "name": "front-desk", "version": "%s" }\n' $one > "$maker/package.json"
    git -C "$maker" add -A
    git -C "$maker" -c user.name=Maker -c user.email=maker@example.org commit -q -m $one
    [ $one != 0.1.14 ] || questions_version=$(git -C "$maker" rev-parse HEAD)
    [ $one != 0.1.15 ] || newer=$(git -C "$maker" rev-parse HEAD)
  done
  theirs=$BED/desk/.local/share/old\ tool/desk
  mkdir -p "$theirs/src/programs"
  printf '{ "version": "%s" }\n' "${1:-0.1.13}" > "$theirs/package.json"
  : | tee "$theirs/src/programs/service.ts" > "$theirs/src/programs/front-desk.ts"
  printf '#!/bin/sh\nexec node "%s/src/programs/front-desk.ts" "$@"\n' "$theirs" | put "$BED/desk/.local/bin/front-desk"
  chmod +x "$BED/desk/.local/bin/front-desk"
  printf '[Service]\nExecStart=/bin/sh "%s/run" __service\nEnvironment=PATH=%s\n' "$theirs" "$BED/desk/.local/bin:/usr/bin:/bin" | put "$BED/desk/.config/systemd/user/front-desk.service"
  mkdir -p "$BED/desk/.tools/running"
  : > "$BED/desk/.tools/running/front-desk"
  echo 71 > "$BED/desk/.tools/front-desk.number"
  echo "71 node $theirs/src/programs/service.ts" > "$BED/processes"
  echo moved | put "$BED/desk/.config/front-desk"
  place=$BED/desk/.oma/front-desk
  put "$place/config/computer.json" <<'END'
{ "form": 1, "server": { "address": "https://desk.example.ts.net:4600", "key_file": "~/.oma/front-desk/data/computer/key" },
  "name": "Desk", "desk": "ask", "area": "Own work", "lasting": " lead" }
END
  echo '{ "form": 1, "asks": "in the morning" }' > "$place/config/wording.json"
  for one in key asked.jsonl letters.json talks.jsonl; do echo "$one of before" | put "$place/data/computer/$one"; done
  asked "$2"
}

# The same on the computer of the desk, which listens behind its door on another port.
desk_by_hand() {
  front_desk_by_hand "$1" "${2:-, \"no_page_for\": [\"Phone\"], \"computers\": [\"Attic=Akey@Own work\"]}"
  put "$place/data/desk/desk.json" <<'END'
{
  "form": 1, "desk": "ask", "address": "https://desk.example.ts.net:4600", "port": 4610,
  "areas": [{ "name": "Own work", "first": 1 }],
  "computers": [{ "name": "Desk", "key": "Bkey", "area": "Own work" }, { "name": "Attic", "key": "Akey", "area": "Own work" }],
  "people": [{ "name": "Marta Quill", "runs_the_page": true }],
  "answers": ["Attic"],
  "no_page_for": ["2001:db8::7", "192.0.2.7"]
}
END
  for one in questions.jsonl answers.jsonl people.jsonl secrets/call.json files/a; do echo "$one of before" | put "$place/data/desk/$one"; done
  HOME=$BED/desk tailscale serve --bg --https=4600 http://localhost:4610
  echo page | put "$BED/web/127.0.0.1:4610"
}

# What is Marta's: each file of the settings and of the data, byte for byte, without our note of the version.
of_marta() { (cd "$BED/desk/.oma/front-desk" && find ${1:-config data} -type f ! -path 'data/before/*' ! -path data/version -exec cksum {} + | sort -k 3); }

a_front_desk_by_hand_is_taken_over_where_it_stands() { # case
  front_desk_by_hand "" ''
  swap Sets/Everyday.json '"desk_on": "Desk"' '"desk_on": "Attic"'
  still desk
  before=$(whole_of desk)
  typed takes Desk
  same "$before" "$(whole_of desk)" "a look changed something"
  typed plan Desk
  has "same     ~/.oma/front-desk/config/computer.json"
  has "other    command ~/.local/bin/front-desk  ["
  has "other    service front-desk  ["
  has "it is kept, and does not come back when front-desk goes"
  has "In its place comes a link to ours, ~/.oma/bin/front-desk"
  has "a new start of Front Desk, 0.1.14 in place of 0.1.13. No answer comes into a conversation meanwhile"
  hasnt "The page is away"
  hasnt "which stays)"
  given=$(signs)
  is "$(printf '%s\n' "$given" | wc -l | tr -d ' ')" 2 "the signs"
  mine=$(of_marta)
  # Without a yes nothing happens, and with one of the two neither.
  dock up Desk
  has "waits    front-desk: On Desk"
  typed plan Desk
  typed up Desk "$(printf '%s\n' "$given" | sed -n 1p)"
  has "waits    front-desk: On Desk"
  there "$BED/desk/.tools/running/front-desk"
  is "$(grep -c __service "$BED/desk/.config/systemd/user/front-desk.service")" 1 "their service"
  there "$BED/desk/.local/bin/front-desk"
  typed plan Desk
  typed up Desk $given
  has "works    basics, node, front-desk"
  same "$mine" "$(of_marta)" "something of Marta was changed"
  there "$BED/desk/.oma/bin/front-desk"
  is "$(readlink "$BED/desk/.local/bin/front-desk")" "$BED/desk/.oma/bin/front-desk" "the link in the old place"
  there "$BED/desk/.local/bin/front-desk"
  is "$(grep -c '.oma/front-desk/program/src/programs/service.ts' "$BED/desk/.config/systemd/user/front-desk.service")" 1 "our service"
  there "$BED/desk/.tools/running/front-desk"
  gone "$BED/desk/.oma/loading-dock/data/front-desk/moving"
  is "$(cat "$BED/desk/.config/front-desk")" moved "the note of Front Desk"
  typed takes Desk
  has "did	command	~/.local/bin/front-desk	front-desk"
  has "did	service	front-desk	front-desk"
  has "did	file	~/.oma/front-desk/config/computer.json	front-desk"
  before=$(all_of desk)
  dock up Desk
  same "$before" "$(all_of desk)" "the second up changed something"
  dock check Desk
  has "works    basics, node, front-desk"
  # A page that the card moves is no reason to write over what Marta has.
  swap Sets/Everyday.json :4600 :4700
  dock up Desk
  has "server.address other than the card"
  same "$mine" "$(of_marta)" "something of Marta was changed by another page"
  swap Sets/Everyday.json :4700 :4600
  dock up Desk
  has "works    basics, node, front-desk"
  data=$(of_marta data)
  echo '{ "plugins": {} }' > Sets/Everyday.json
  typed plan Desk
  has "* goes     front-desk"
  has "What stood there before does not come back: command ~/.local/bin/front-desk, service front-desk"
  dock up Desk
  has "front-desk: gone. Its data stays"
  has "kept the settings of Front Desk in ~/.oma/front-desk/data/settings"
  has "lies in ~/.oma/front-desk/data/before/"
  gone "$BED/desk/.tools/running/front-desk"
  gone "$BED/desk/.config/systemd/user/front-desk.service"
  gone "$BED/desk/.local/bin/front-desk"
  is "$(ls "$place")" data "what is left"
  same "$data" "$(of_marta data | grep -v ' data/settings/')" "the data"
  is "$(grep -c '"lasting": " lead"' "$place/data/settings/computer.json")" 1 "the settings"
  is "$(find "$place/data/before" -name front-desk.service -exec grep -c __service {} +)" 1 "the kept service"
}

a_link_by_hand_to_our_command_of_front_desk_is_the_same() { # case
  desk_of_questions ', "no_page_for": []'
  mkdir -p "$BED/desk/.local/bin"
  ln -s "$BED/desk/.oma/bin/front-desk" "$BED/desk/.local/bin/front-desk"
  dock up Desk
  has "works    basics, node, front-desk"
  typed plan Desk
  hasnt "other    "
  dock up Desk
  has "works    basics, node, front-desk"
  is "$(readlink "$BED/desk/.local/bin/front-desk")" "$BED/desk/.oma/bin/front-desk" "the link"
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Desk
  has "front-desk: gone. Its data stays"
  [ -L "$BED/desk/.local/bin/front-desk" ] || wrong "the link of the person went"
}

a_link_by_hand_to_our_command_of_front_desk_may_be_taken_away() { # case
  desk_of_questions ', "no_page_for": []'
  mkdir -p "$BED/desk/.local/bin"
  ln -s "$BED/desk/.oma/bin/front-desk" "$BED/desk/.local/bin/front-desk"
  dock up Desk
  rm "$BED/desk/.local/bin/front-desk"
  dock check Desk
  has "works    basics, node, front-desk"
  typed plan Desk
  hasnt "again    front-desk"
  hasnt "touched  front-desk"
  gone "$BED/desk/.local/bin/front-desk"
}

a_desk_that_was_taken_over_never_goes_back_by_itself() { # case
  desk_by_hand
  whole=', "no_page_for": ["Phone"], "computers": ["Attic=Akey@Own work"]'
  unit=$BED/desk/.config/systemd/user/front-desk.service
  older_unit=$(cat "$unit")
  typed plan Desk
  typed up Desk $(signs)
  has "works    basics, node, front-desk"
  # Another tool lays its own again. A yes would bring it back when front-desk goes, so there is no sign.
  echo "$older_unit" > "$unit"
  typed plan Desk
  has "with a yes it would come back when front-desk goes, on newer data"
  is "$(signs)" "" "the signs"
  dock up Desk
  has "waits    front-desk: On Desk another tool has laid its own service front-desk in the place of ours"
  is "$(cat "$unit")" "$older_unit" "the unit of the other tool"
  rm "$unit"
  dock up Desk
  has "works    basics, node, front-desk"
  # One version back is what Front Desk allows, and no more.
  middle=$questions_version
  questions_version=$newer; asked "$whole"
  dock up Desk
  has "works    basics, node, front-desk"
  oldest=$(git -C "$maker" rev-parse "$newer~2")
  questions_version=$oldest; asked "$whole"
  dock up Desk
  has "Front Desk 0.1.15 stands or wrote the data there, which is newer than 0.1.13 of the card"
  is "$(sed -n 's/.*"version": "\([^"]*\)".*/\1/p' "$place/program/package.json")" 0.1.15 "the program that stands"
  dock up Desk
  has "newer than 0.1.13 of the card"
  questions_version=$middle; asked "$whole"
  dock up Desk
  has "works    basics, node, front-desk"
  is "$(cat "$place/data/version")" 0.1.14 "the version that wrote last"
}

the_desk_by_hand_is_taken_over_with_all_its_questions() { # case
  desk_by_hand
  still desk
  before=$(whole_of desk)
  typed takes Desk
  same "$before" "$(whole_of desk)" "a look changed something"
  typed plan Desk
  has "The page is away meanwhile, most often a few seconds"
  has "port 4600"
  mine=$(of_marta)
  doors=$(cat "$BED/desk/.tools/doors")
  typed up Desk $(signs)
  has "works    basics, node, front-desk"
  same "$mine" "$(of_marta)" "something of Marta was changed"
  same "$doors" "$(cat "$BED/desk/.tools/doors")" "the door"
  is "$(grep -c '.oma/front-desk/data/desk"' "$BED/desk/.config/systemd/user/front-desk.service")" 1 "the folder of the desk"
  before=$(all_of desk)
  dock up Desk
  same "$before" "$(all_of desk)" "the second up changed something"
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Desk
  has "front-desk: gone. Its data stays"
  same "" "$(cat "$BED/desk/.tools/doors")" "the page is open"
  same "$(printf '%s\n' "$mine" | grep ' data/')" "$(of_marta data | grep -v ' data/settings/')" "the data"
  # When it comes back, so does what "off" put aside, and it is held against the card again.
  asked ', "no_page_for": ["Phone"], "computers": ["Attic=Akey@Own work"]'
  settings=$place/data/settings/computer.json
  swap "$settings" '"name": "Desk"' '"name": "Den"'
  dock up Desk
  has "name other than the card, in ~/.oma/front-desk/data/settings/computer.json"
  swap "$settings" '"name": "Den"' '"name": "Desk"'
  still desk
  before=$(whole_of desk)
  typed takes Desk
  same "$before" "$(whole_of desk)" "a look changed something"
  typed plan Desk
  has "the settings of Front Desk back out of ~/.oma/front-desk/data/settings"
  typed up Desk
  has "put the settings of Front Desk back"
  has "works    basics, node, front-desk"
  same "$mine" "$(of_marta)" "what came back"
  same "http://127.0.0.1:4610" "$(sed -n 's/.* proxy //p' "$BED/desk/.tools/doors")" "the port behind the door"
}

the_desk_by_hand_on_a_mac_is_taken_over_too() { # case
  desk_by_hand
  swap Computers/Desk.json '"linux"' '"macos"'
  # There the folders of Homebrew come before the invented programs, and one of them may hold a real node.
  mkdir -p "$BED/desk/.local/bin"
  cp "$BED/tools/node" "$BED/desk/.local/bin/node"
  rm "$BED/desk/.config/systemd/user/front-desk.service" "$BED/desk/.tools/front-desk.number"
  : > "$BED/processes"
  printf '#!/bin/sh\n' > "$BED/tools/xcode-select"; chmod +x "$BED/tools/xcode-select"
  plist=$BED/desk/Library/LaunchAgents/front-desk.plist
  put "$plist" <<'END'
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0">
<dict>
  <key>Label</key>
  <string>front-desk</string>
  <key>ProgramArguments</key>
  <array><string>/bin/zsh</string><string>-lc</string><string>exec front-desk-service ~/.oma/front-desk/data/desk</string></array>
</dict>
</plist>
END
  mine=$(of_marta)
  # One of this home, by what a Mac tells of a process, and a line that ours would lack.
  swap "$plist" '<key>Label' '<key>EnvironmentVariables</key><dict><key>NODE_EXTRA_CA_CERTS</key><string>kept quiet</string></dict><key>Label'
  mkdir -p "$BED/desk/a clone"
  echo '{ "version": "0.1.15" }' > "$BED/desk/a clone/package.json"
  echo "72 node src/programs/service.ts" > "$BED/processes"
  echo "node src/programs/service.ts TERM=none HOME=$BED/desk LANG=C" > "$BED/environment"
  echo "$BED/desk/a clone" > "$BED/folder"
  typed plan Desk
  has "it sets NODE_EXTRA_CA_CERTS, and ours would not"
  hasnt "kept quiet"
  has "it is a Front Desk 0.1.15 that would run beside ours: node src/programs/service.ts"
  has "0.1.15 is $newer"
  echo "node src/programs/service.ts HOME=$BED/attic LANG=C" > "$BED/environment"
  swap "$plist" '<key>EnvironmentVariables.*</dict><key>Label' '<key>Label'
  typed plan Desk
  hasnt "beside ours"
  has "0.1.14 in place of 0.1.13"
  typed up Desk $(signs)
  has "works    basics, node, front-desk"
  same "$mine" "$(of_marta)" "something of Marta was changed"
  is "$(grep -c '.oma/front-desk/program/src/programs/service.ts' "$plist")" 1 "our service"
  there "$BED/desk/.tools/running/front-desk"
  gone "$BED/desk/.tools/running/front-desk.ending"
}

a_card_without_an_area_leaves_the_one_that_front_desk_knows() { # case
  desk_by_hand
  swap Computers/Desk.json '"works_for": \["Own work"\], ' ''
  echo mine | put "$BED/desk/.config/areas/Home.json"
  mine=$(of_marta)
  typed plan Desk
  hasnt "field area"
  typed up Desk $(signs)
  has "works    basics, node, front-desk"
  same "$mine" "$(of_marta)" "something of Marta was changed"
  is "$(cat "$BED/desk/.config/areas/Home.json")" mine "the cards of the areas"
  : > "$BED/desk/.tools/stranger"
  dock check Desk
  has 'write "Desk=Bkey@Own work" on the card of Desk'
}

a_front_desk_by_hand_that_says_something_else_waits() { # case
  desk_by_hand
  mine=$(of_marta)
  settings=$place/config/computer.json
  json=$place/data/desk/desk.json
  cp "$settings" "$BED/computer.json"
  cp "$json" "$BED/desk.json"
  while IFS='|' read -r file from into shows say; do
    [ "$file" = desk ] && file=$json || file=$settings
    swap "$file" "$from" "$into"
    mine=$(of_marta)
    typed plan Desk
    has "             other    $shows"
    typed up Desk $(signs)
    has "waits    front-desk: On Desk"
    has "$say"
    same "$mine" "$(of_marta)" "$say: something was changed"
    is "$(grep -c __service "$BED/desk/.config/systemd/user/front-desk.service")" 1 "their service"
    cp "$BED/computer.json" "$settings"
    cp "$BED/desk.json" "$json"
  done <<'END'
computer|"name": "Desk"|"name": "Den"|field name in ~/.oma/front-desk/config/computer.json|name other than the card
computer|"area": "Own work"|"area": "Home"|field area in ~/.oma/front-desk/config/computer.json|area other than the card
computer|desk.example.ts.net|old.example.ts.net|field server.address in ~/.oma/front-desk/config/computer.json|server.address other than the card
computer|"form": 1,|"form": 1, "talks": true,|field talks in ~/.oma/front-desk/config/computer.json|because somebody wrote "talks": true
computer|computer/key"|computer/lost"|~/.oma/front-desk/data/computer/lost|the key by which the desk knows it is not at
desk|Marta Quill|Hanna Wilk|field people in ~/.oma/front-desk/data/desk/desk.json|people other than the card
desk|https://desk.example.ts.net:4600|https://den.example.ts.net:4600|field address in ~/.oma/front-desk/data/desk/desk.json|address other than the card
desk|"key": "Akey"|"key": "Dkey"|field computers in ~/.oma/front-desk/data/desk/desk.json|"computers": ["Attic=Dkey@Own work"]
desk|"form": 1,|"form" 1,|~/.oma/front-desk/data/desk/desk.json|desk.json cannot be read
END
  # Fewer are kept out there than the card says: the field is shown, and a yes replaces that one.
  swap "$json" '"2001:db8::7", "192.0.2.7"' '"192.0.2.7"'
  typed plan Desk
  has "field no_page_for in ~/.oma/front-desk/data/desk/desk.json  ["
  dock up Desk
  has "the field no_page_for in"
  cp "$BED/desk.json" "$json"
  asked ', "computers": ["Attic=Akey@Own work"]'
  dock up Desk
  has "no_page_for other than the card"
  # The card has the desk elsewhere, or the desk lies in another folder.
  asked ', "no_page_for": ["Phone"], "computers": ["Attic=Akey@Own work"]'
  swap Sets/Everyday.json '"desk_on": "Desk"' '"desk_on": "Attic"'
  dock up Desk
  has "there is a desk of Front Desk, and the card names Attic as desk_on"
  swap Sets/Everyday.json '"desk_on": "Attic"' '"desk_on": "Desk"'
  mv "$place/data/desk" "$BED/desk/ask"
  dock up Desk
  has "a Front Desk stands without a desk"
  printf '{ "form": 1, "desk": "%s", "added": null }\n' "$BED/desk/ask" > "$place/data/computer/beside.json"
  dock up Desk
  has "the desk lies in ~/ask"
  rm "$place/data/computer/beside.json"
  mv "$BED/desk/ask" "$place/data/desk"
  # What the service sets for itself ours would drop, and beside another name of the page ours would be a second door.
  theirs_was=$(cat "$BED/desk/.config/systemd/user/front-desk.service")
  doors=$(cat "$BED/desk/.tools/doors")
  { echo "$theirs_was"; echo 'Environment="NODE_EXTRA_CA_CERTS=/etc/kept QUIET=yes.crt" PATH='"$BED/quiet:/usr/bin"; } | put "$BED/desk/.config/systemd/user/front-desk.service"
  echo '#!/bin/sh' | put "$BED/quiet/t3"
  chmod +x "$BED/quiet/t3"
  printf '[Service]\nUser=%s\nEnvironmentFile=/etc/quiet\n' "$(id -un)" | put "$BED/desk/.tools/system/front-desk.service"
  swap "$BED/desk/.tools/status.json" '"desk.example.ts.net."' '"den.example.ts.net."'
  typed plan Desk
  has "it sets EnvironmentFile, NODE_EXTRA_CA_CERTS, PATH, and ours would not"
  # A t3 beside a node that ours names by its whole path is found by ours too.
  echo '#!/bin/sh' | put "$BED/tools/t3"
  chmod +x "$BED/tools/t3"
  typed plan Desk
  has "it sets EnvironmentFile, NODE_EXTRA_CA_CERTS, and ours would not"
  rm "$BED/tools/t3"
  typed plan Desk
  has "the page has the name desk.example.ts.net, and the door would have den.example.ts.net"
  hasnt QUIET
  hasnt quiet
  typed up Desk $(signs)
  has "goes into a file of ~/.config/environment.d"
  has "something else serves the page, such as Caddy"
  hasnt QUIET
  hasnt quiet
  same "$doors" "$(cat "$BED/desk/.tools/doors")" "the door"
  there "$BED/desk/.tools/running/front-desk"
}

# A process that is there, with a home and a working folder, and the line by which the invented ps names it.
runs_there() { # home, folder, line
  (cd "$2" && HOME=$1 exec /bin/sleep 100) &
  sleepers="${sleepers:-} $!"
  echo "$! $3" >> "$BED/processes"
}

a_front_desk_that_somebody_started_counts_in_this_home_alone() { # case
  # What a Linux knows of a process stands there, and a Mac has no such folder.
  [ -d /proc/self/fd ] || return 0
  desk_by_hand
  # As the guide of Front Desk has it: installed by npm, with no unit and no command in the home.
  rm "$BED/desk/.config/systemd/user/front-desk.service" "$BED/desk/.local/bin/front-desk" "$BED/desk/.tools/front-desk.number" "$BED/desk/.tools/running/front-desk" "$BED/processes"
  mkdir -p "$BED/npm/bin" "$BED/npm/lib/src/programs"
  echo '{ "version": "0.1.15" }' > "$BED/npm/lib/package.json"
  : > "$BED/npm/lib/src/programs/service.ts"
  ln -s ../lib/src/programs/service.ts "$BED/npm/bin/front-desk-service"
  installed="node --quiet $BED/npm/bin/front-desk-service"
  runs_there "$BED/attic" "$BED/attic" "$installed .oma/front-desk/data/desk"
  typed plan Desk
  hasnt "beside ours"
  runs_there "$BED/desk" "$BED/desk" "$installed"
  runs_there "$BED/attic" "$BED/desk" "$installed .oma/front-desk/data/desk"
  echo "99999999 $installed" >> "$BED/processes"
  typed plan Desk
  is "$(printf '%s\n' "$said" | grep -c "it is a Front Desk 0.1.15 that would run beside ours: $installed")" 2 "those of this home"
  has "it is a Front Desk 0.1.15, and nobody can tell of which home: $installed"
  has "ours would be the older 0.1.14. 0.1.15 is $newer"
  dock up Desk
  has "whether it uses the files of this account"
  has 'Before that write "stood": "0.1.15" under front-desk'
  # They have ended, and what "up" has seen still holds.
  kill $sleepers
  rm "$BED/processes"
  dock up Desk
  has "Under front-desk write as version $newer"
  rm "$place/data/version"
  dock up Desk
  has "write as stood the version that ran there last"
  more=', "no_page_for": ["Phone"], "computers": ["Attic=Akey@Own work"]'
  asked "$more, \"stood\": \"0.1.15\""
  dock up Desk
  has "Under front-desk write as version $newer"
  asked "$more, \"stood\": \"0.1.13\""
  dock up Desk
  has "works    basics, node, front-desk"
  is "$(cat "$place/data/version")" 0.1.14 "the version that writes now"
}

a_service_by_hand_is_known_through_its_node_and_its_wrapper() { # case
  front_desk_by_hand "" ''
  swap Sets/Everyday.json '"desk_on": "Desk"' '"desk_on": "Attic"'
  ln -s "src/programs/service.ts" "$theirs/front-desk-service"
  rm "$BED/desk/.local/bin/front-desk"
  echo "71 $BED/tools/node $theirs/front-desk-service" > "$BED/processes"
  printf '[Service]\nExecStart=%s "%s/front-desk-service"\n' "$BED/tools/node" "$theirs" | put "$BED/desk/.config/systemd/user/front-desk.service"
  typed plan Desk
  has "0.1.14 in place of 0.1.13"
  # Not running, so that the unit alone tells it.
  rm "$BED/processes"
  typed plan Desk
  has "0.1.14 in place of 0.1.13"
  # The unit names only a program that stays and waits for its child.
  printf '[Service]\nExecStart=/opt/keep\n' | put "$BED/desk/.config/systemd/user/front-desk.service"
  printf '71 /bin/sh /opt/keep\n72 /bin/sh -c more\n73 node %s/src/programs/service.ts\n' "$theirs" > "$BED/processes"
  printf '72 71\n73 72\n' > "$BED/parents"
  typed plan Desk
  hasnt "beside ours"
  has "0.1.14 in place of 0.1.13"
  typed up Desk $(signs)
  has "works    basics, node, front-desk"
}

a_newer_front_desk_by_hand_is_not_replaced_by_an_older_one() { # case
  front_desk_by_hand 0.1.15 ''
  swap Sets/Everyday.json '"desk_on": "Desk"' '"desk_on": "Attic"'
  typed plan Desk
  has "ours would be the older 0.1.14. 0.1.15 is $newer"
  typed up Desk $(signs)
  has "waits    front-desk: On Desk Front Desk 0.1.15 stands or wrote the data there, which is newer than 0.1.14 of the card. Under front-desk write as version $newer"
  there "$BED/desk/.tools/running/front-desk"
  questions_version=$newer
  asked ''
  swap Sets/Everyday.json '"desk_on": "Desk"' '"desk_on": "Attic"'
  typed plan Desk
  typed up Desk $(signs)
  has "works    basics, node, front-desk"
}

a_front_desk_by_hand_of_no_known_version_waits() { # case
  front_desk_by_hand "" ''
  swap Sets/Everyday.json '"desk_on": "Desk"' '"desk_on": "Attic"'
  rm "$theirs/package.json"
  dock up Desk
  has "nobody can tell which version of Front Desk stands there"
}

a_cut_while_the_desk_is_taken_over_is_mended() { # case
  moments before_the_desk cut_the_desk 12
}

before_the_desk() {
  one_agent
  # A fleet of its own is already made by the bed, and the desk is where the person sits.
  desk_by_hand
  mine=$(of_marta)
  typed plan Desk
}

cut_the_desk() {
  export CUT=$1
  typed up Desk $(signs)
  unset CUT
  [ $ended != 0 ] || : > "$all/whole-$1"
  # Without the yes again, once anything of theirs was touched.
  touched=
  there "$BED/desk/.local/bin/front-desk"
  [ ! -L "$BED/desk/.local/bin/front-desk" ] && [ -f "$BED/desk/.tools/running/front-desk" ] || touched=yes
  typed plan Desk
  if [ -n "$touched" ]; then
    is "$(signs | wc -l | tr -d ' ')" "$(printf '%s\n' "$said" | grep -c 'other    port')" "after a cut at $1: signs for what had a yes"
  fi
  typed up Desk $(signs)
  has "works    basics, node, front-desk"
  same "$mine" "$(of_marta)" "after a cut at $1 something of Marta is other"
  is "$(readlink "$BED/desk/.local/bin/front-desk")" "$BED/desk/.oma/bin/front-desk" "after a cut at $1: the link"
  is "$(grep -c '.oma/front-desk/program' "$BED/desk/.config/systemd/user/front-desk.service")" 1 "our service"
  is "$(grep -c ^http "$BED/desk/.tools/doors")" 1 "the open ports"
  is "$(find "$BED/desk/.oma/loading-dock/data/front-desk/before/kept" -name what | wc -l | tr -d ' ')" 2 "after a cut at $1: what is kept"
}

# --- taking over what stands there ------------------------------------------------------------------------------------

# The signs in what was said, and what was said without them.
signs() { printf '%s\n' "$said" | sed -n 's/.*  \[\([0-9a-f]\{6\}\)\]$/\1/p'; }
unsigned() { said=$(printf '%s\n' "$said" | sed 's/  \[[0-9a-f]\{6\}\]$//'); }

# All of a home with its times, so that one write anywhere shows. "still" sets every time back first.
still() { find "$BED/$1" -exec touch -h -t 202001010000 {} +; }
whole_of() { (cd "$BED/$1" && ls -lAinR . && find . -type f -exec cksum {} + | sort); }

# tape-names lays a rule and a skill, and tape-desk one thing of each kind. Both look.
tapes() {
  fleet
  export SHELL=/bin/sh
  put Computers/Attic.json <<'END'
{ "computer": 1, "name": "Attic", "system": "linux", "reach": { "ssh": "attic" }, "plugins": { "tape-names": {} } }
END
  echo '{ "plugin": 1, "looks": true, "what": "How Marta names a recording" }' > Plugins/tape-names/plugin.json
  echo 'up() { lay "$PLUGIN/tape.md" .claude/rules/tape.md; skill tape-names; }' > Plugins/tape-names/linux.sh
  echo 'Say the year.' > Plugins/tape-names/tape.md
  put Plugins/tape-desk/plugin.json <<'END'
{ "plugin": 1, "looks": true, "what": "Keeps Marta's recordings in order", "settings": {
  "level": { "say": "how loud", "is": 4 }, "pass": { "say": "a word", "is": "", "secret": true } } }
END
  put Plugins/tape-desk/linux.sh <<'END'
up() {
  lay "$PLUGIN/rules.md" .config/tape/rules.md
  launcher tape sh "$PLUGIN/tape.sh"
  fields .config/tape.json sound.level "$level"
  item .config/tape.json shelves '"attic"'
  block .profile "export TAPE=1
export TAPE_TOKEN=2"
}
END
  echo 'Names begin with the date' > Plugins/tape-desk/rules.md
  echo 'echo tape' > Plugins/tape-desk/tape.sh
}

desk_too() { swap Computers/Attic.json '"tape-names": {}' '"tape-names": {}, "tape-desk": {}'; }

# What an old tool laid on attic, the same as tape-names lays.
old_tapes() {
  put "$BED/attic/.claude/rules/tape.md" < Plugins/tape-names/tape.md
  for one in claude codex copilot; do
    put "$BED/attic/.$one/skills/tape-names/SKILL.md" < Plugins/tape-names/tape-names/SKILL.md
  done
}

what_is_the_same_is_taken_over_and_not_written_anew() { # case
  tapes
  old_tapes
  still attic
  before=$(whole_of attic)
  dock plan Attic
  has "Attic
  takes    tape-names: 4 things stand here already and are the same

Reached: Attic"
  same "$before" "$(whole_of attic)" "plan changed something"
  before=$(cd "$BED/attic" && ls -lin .claude/rules/tape.md .*/skills/tape-names/SKILL.md)
  dock up Attic
  has "works    tape-names"
  hasnt "tape-names: "
  same "$before" "$(cd "$BED/attic" && ls -lin .claude/rules/tape.md .*/skills/tape-names/SKILL.md)" "a file was written anew"
  dock plan Attic
  has "stays    tape-names"
  swap Computers/Attic.json '"tape-names": {}' ''
  dock plan Attic
  has "* goes     tape-names, with 4 things that stood here before Loading Dock: ~/.claude/rules/tape.md, skill ~/.claude/skills/tape-names, "
  dock up Attic
  gone "$BED/attic/.claude/rules/tape.md"
  gone "$BED/attic/.codex/skills/tape-names"
}

what_is_other_keeps_the_whole_plugin_from_its_first_change() { # case
  tapes
  desk_too
  printf 'Names begin with the year\npassword: tape4711\n' | put "$BED/attic/.config/tape/rules.md"
  echo '{ "sound": { "level": 7 } }' > "$BED/attic/.config/tape.json"
  dock plan Attic
  unsigned
  has "  comes    tape-desk: Keeps Marta's recordings in order
             other    ~/.config/tape/rules.md
                        - Names begin with the year
                        - a line that is not shown
                        + Names begin with the date
             other    field sound.level in ~/.config/tape.json
                        - 7
                        + 4
             new      command ~/.oma/bin/tape, entry in shelves of ~/.config/tape.json, block in ~/.profile
"
  has "What is \"other\" stays, and its plugin waits. Take the old content into the repository, or move it away
Or let the new one stand, where the person says yes to it: loading-dock up Attic <the signs in [ ] behind these>. What stands there now is kept, and comes back when the plugin goes, unless a line above says that it does not

Reached: Attic"
  dock up Attic
  has "works    tape-names"
  has "waits    tape-desk: On Attic ~/.config/tape/rules.md is there already"
  has "waits    tape-desk: On Attic the field sound.level in ~/.config/tape.json is set already"
  is "$(cat "$BED/attic/.config/tape.json")" '{ "sound": { "level": 7 } }' "the settings"
  gone "$BED/attic/.oma/bin/tape"
  gone "$BED/attic/.profile"
  dock check Attic
  has "waits    tape-desk: "
  # The old content goes into the repository.
  cp "$BED/attic/.config/tape/rules.md" "$BED/rules"
  swap "$BED/rules" 'password.*' ''
  cp "$BED/rules" "$BED/attic/.config/tape/rules.md"
  cp "$BED/rules" Plugins/tape-desk/rules.md
  swap Computers/Attic.json '"tape-desk": {}' '"tape-desk": { "level": 7 }'
  dock plan Attic
  unsigned
  has "same     ~/.config/tape/rules.md, field sound.level in ~/.config/tape.json"
  dock up Attic
  has "works    tape-names, tape-desk"
}

# The other tool reads this form, so it is compared whole.
takes_prints_kind_place_and_plugin_and_nothing_else() { # case
  tapes
  desk_too
  old_tapes
  put "$BED/attic/.config/tape/rules.md" < Plugins/tape-desk/rules.md
  echo '{ "sound": { "level": 4 }, "shelves": ["attic"] }' > "$BED/attic/.config/tape.json"
  printf 'export TAPE=1\nexport TAPE_TOKEN=2\n' > "$BED/attic/.profile"
  rows="file ~/.claude/rules/tape.md tape-names
skill ~/.claude/skills/tape-names tape-names
skill ~/.codex/skills/tape-names tape-names
skill ~/.copilot/skills/tape-names tape-names
file ~/.config/tape/rules.md tape-desk
field ~/.config/tape.json sound.level tape-desk
item ~/.config/tape.json shelves tape-desk
line ~/.profile export TAPE=1 tape-desk
line ~/.profile tape-desk"
  still attic
  before=$(whole_of attic)
  dock takes Attic
  is "$ended" 0 "the end of takes"
  is "$(printf '%s\n' "$said" | awk -F '\t' '{ print NF, $1 }' | sort -u)" "4 will" "the columns"
  same "$(printf '%s\n' "$rows" | sed 's/^/will /' | sort)" "$(printf '%s\n' "$said" | tr '\t' ' ' | sort)" "takes before up"
  same "$before" "$(whole_of attic)" "takes changed something"
  dock up Attic
  dock takes Attic
  same "$(printf '%s\n' "$rows" | sed 's/^/did /' | sort)" "$(printf '%s\n' "$said" | tr '\t' ' ' | sort)" "takes after up"
  dock takes
  is "$ended" 2 "takes without a computer"
}

a_link_of_an_old_tool_becomes_our_own_and_its_copy_is_never_touched() { # case
  tapes
  mkdir -p "$BED/attic/old" "$BED/attic/.claude/rules" "$BED/attic/.claude/skills"
  cp -R Plugins/tape-names/tape-names Plugins/tape-names/tape.md "$BED/attic/old/"
  links() {
    rm -rf "$BED/attic/.claude/rules/tape.md" "$BED/attic/.claude/skills/tape-names"
    ln -s "$BED/attic/old/tape.md" "$BED/attic/.claude/rules/tape.md"
    ln -s "$BED/attic/old/tape-names" "$BED/attic/.claude/skills/tape-names"
  }
  links
  still attic
  before=$(cd "$BED/attic/old" && ls -linR)
  dock up Attic
  has "put a file in place of the link ~/.claude/rules/tape.md"
  has "put a folder in place of the link ~/.claude/skills/tape-names"
  [ ! -L "$BED/attic/.claude/skills/tape-names" ] || wrong "the skill is still a link"
  is "$(cat "$BED/attic/.claude/skills/tape-names/SKILL.md")" "Year, place, number." "the skill"
  dock up Attic
  hasnt "tape-names: "
  # The old tool lays its links again. Nobody complains, and nothing is deleted or written through them.
  links
  dock check Attic
  has "works    tape-names"
  echo 'Year, then place.' > Plugins/tape-names/tape-names/SKILL.md
  dock up Attic
  has "waits    tape-names: On Attic somebody has changed ~/.claude/skills/tape-names/SKILL.md"
  swap Computers/Attic.json '"tape-names": {}' ''
  dock up Attic
  has "tape-names: gone"
  same "$before" "$(cd "$BED/attic/old" && ls -linR)" "the copy of the old tool"
  there "$BED/attic/.claude/skills/tape-names/SKILL.md"
}

what_lies_behind_a_linked_folder_is_not_taken_over() { # case
  tapes
  mkdir -p "$BED/attic/old/rules" "$BED/attic/.claude"
  cp Plugins/tape-names/tape.md "$BED/attic/old/rules/"
  ln -s "$BED/attic/old/rules" "$BED/attic/.claude/rules"
  dock plan Attic
  has "it is the same, and lies behind the link ~/.claude/rules, which leads to ~/old/rules"
  dock up Attic
  has "is the same already, but lies behind the link ~/.claude/rules"
  gone "$BED/attic/.claude/skills/tape-names"
  swap Computers/Attic.json '"tape-names": {}' ''
  dock up Attic
  there "$BED/attic/old/rules/tape.md"
}

a_plugin_that_only_waited_deletes_nothing_when_it_goes() { # case
  tapes
  put "$BED/attic/.oma/tape-names/config/theirs" </dev/null
  echo 'Say nothing.' | put "$BED/attic/.claude/rules/tape.md"
  dock up Attic
  has "waits    tape-names:"
  swap Computers/Attic.json '"tape-names": {}' ''
  dock up Attic
  has "tape-names: gone. It had only waited"
  there "$BED/attic/.oma/tape-names/config/theirs"
  is "$(cat "$BED/attic/.claude/rules/tape.md")" "Say nothing." "their rule"
}

a_cut_while_links_are_taken_over_is_mended_by_up() { # case
  linked() {
    tapes
    mkdir -p "$BED/attic/old" "$BED/attic/.claude/rules" "$BED/attic/.claude/skills"
    cp -R Plugins/tape-names/tape-names Plugins/tape-names/tape.md "$BED/attic/old/"
    ln -s ../../old/tape.md "$BED/attic/.claude/rules/tape.md"
    ln -s ../../old/tape-names "$BED/attic/.claude/skills/tape-names"
  }
  cuts linked 5
}

what_changes_the_system_needs_its_yes_also_when_all_is_the_same() { # case
  tapes
  old_tapes
  swap Plugins/tape-names/plugin.json '"what"' '"changes_system": "It hums", "what"'
  typed up Attic
  has "* system   tape-names: It hums"
  hasnt "works"
  dock plan Attic
  has "  takes    tape-names: 4 things stand here already and are the same
* system   tape-names: It hums"
}

a_skill_with_a_further_file_is_other() { # case
  tapes
  old_tapes
  echo mine > "$BED/attic/.codex/skills/tape-names/more.md"
  dock plan Attic
  unsigned
  has "other    skill ~/.codex/skills/tape-names
                        it has a further file, more.md"
  dock takes Attic
  is "$said" "" "what a plugin takes while something is other"
  dock up Attic
  has "waits    tape-names: On Attic the skill ~/.codex/skills/tape-names is there already"
}

check_says_when_somebody_changed_a_file() { # case
  tapes
  dock up Attic
  echo mine > "$BED/attic/.claude/rules/tape.md"
  dock check Attic
  has "waits    tape-names: On Attic somebody has changed ~/.claude/rules/tape.md since Loading Dock wrote it. When another tool still lays it, stop that first. Then loading-dock plan Attic"
  # The same change in the repository settles it.
  echo mine > Plugins/tape-names/tape.md
  dock up Attic
  has "works    tape-names"
}

plan_names_what_a_newer_script_no_longer_makes() { # case
  tapes
  dock up Attic
  swap Plugins/tape-names/linux.sh 'lay [^;]*; ' ''
  dock plan Attic
  has "  changes  tape-names
           its scripts are other ones
             goes     ~/.claude/rules/tape.md"
  dock up Attic
  gone "$BED/attic/.claude/rules/tape.md"
}

a_command_finds_another_one_of_ours_where_nobody_looks_for_them() { # case
  fleet
  echo 'up() { launcher reel sh -c "echo wound"; launcher tape reel; }' > Plugins/tape-names/linux.sh
  dock up Attic
  is "$(env -i HOME="$BED/attic" PATH=/usr/bin:/bin "$BED/attic/.oma/bin/tape")" wound "the command that calls the other"
}

a_field_that_was_taken_over_goes_only_after_a_yes() { # case
  tapes
  echo 'up() { fields .config/tape.json sound.level 4 name "\"reel\""; }' > Plugins/tape-names/linux.sh
  echo '{ "sound": { "level": 4 }, "name": "reel" }' | put "$BED/attic/.config/tape.json"
  dock up Attic
  has "works    tape-names"
  echo 'up() { fields .config/tape.json name "\"reel\""; }' > Plugins/tape-names/linux.sh
  typed up Attic
  has "no plan has shown what stands above with *"
  is "$(grep -c level "$BED/attic/.config/tape.json")" 1 "the field without a yes"
  dock up Attic
  has "took sound.level out of ~/.config/tape.json"
  is "$(grep -c level "$BED/attic/.config/tape.json")" 0 "the field after it"
  dock plan Attic
  hasnt "* goes"
}

# A yes to that is asked for by the name that the person knows, whatever the list of what was made calls it.
each_kind_that_was_taken_over_goes_only_after_a_yes() { # case
  tapes
  echo 'up() { skill tape-names; launcher tape sh /opt/tape.sh; block .profile "export TAPE=1"; item .config/tape.json shelves "\"attic\""; }' > Plugins/tape-names/linux.sh
  dock up Attic
  # Now all of it is somebody's.
  mv "$BED/attic/.oma/loading-dock" "$BED/list"
  mv "$BED/attic/.oma/tape-names" "$BED/folder"
  echo 'Year.' > Plugins/tape-names/tape-names/more.md
  for one in claude codex copilot; do echo 'Year.' > "$BED/attic/.$one/skills/tape-names/more.md"; done
  dock up Attic
  has "works    tape-names"
  # A skill that only loses a file names that file.
  rm Plugins/tape-names/tape-names/more.md
  typed up Attic
  has "* goes     ~/.claude/skills/tape-names/more.md, which stood here before Loading Dock"
  hasnt "* goes     skill"
  echo 'Year.' > Plugins/tape-names/tape-names/more.md
  echo 'up() { :; }' > Plugins/tape-names/linux.sh
  before=$(whole_of attic)
  typed up Attic
  has "no plan has shown what stands above with *"
  same "Attic
$(for one in "skill ~/.claude/skills/tape-names" "skill ~/.codex/skills/tape-names" "skill ~/.copilot/skills/tape-names" "command ~/.oma/bin/tape" "block in ~/.profile" "entry in shelves of ~/.config/tape.json"; do
    echo "* goes     $one, which stood here before Loading Dock and is no longer part of tape-names"
  done | sort)" "$(printf '%s\n' "$said" | grep -v '^\* goes' | head -1; printf '%s\n' "$said" | grep '^\* goes' | sort)" "what needs a yes"
  same "$before" "$(whole_of attic)" "up without a yes changed something"
  dock up Attic
  gone "$BED/attic/.claude/skills/tape-names"
  gone "$BED/attic/.oma/bin/tape"
}

a_command_that_does_the_same_elsewhere_is_named_for_the_old_tool() { # case
  tapes
  echo 'up() { launcher reel sh /opt/reel.sh; launcher tape "$HOME/tape.sh"; launcher awl sh /opt/awl.sh; }' > Plugins/tape-names/linux.sh
  printf 'echo tape\n' > "$BED/attic/tape.sh"
  chmod +x "$BED/attic/tape.sh"
  printf "#!/bin/sh\nexec 'sh' '/opt/reel.sh' \"\$@\"\n" | put "$BED/attic/.local/bin/reel"
  printf 'other\n' | put "$BED/attic/.local/bin/awl"
  chmod +x "$BED/attic/.local/bin/reel" "$BED/attic/.local/bin/awl"
  ln -s ../../tape.sh "$BED/attic/.local/bin/tape"
  dock plan Attic
  has "same     command ~/.local/bin/reel, command ~/.local/bin/tape"
  has "new      command ~/.oma/bin/awl (before the one at ~/.local/bin/awl, which stays)"
  dock up Attic
  dock takes Attic
  has "$(printf 'did\tcommand\t~/.local/bin/tape\ttape-names')"
  swap Computers/Attic.json '"tape-names": {}' ''
  dock plan Attic
  has "* goes     tape-names
"
  dock up Attic
  is "$(ls "$BED/attic/.local/bin" | tr '\n' ' ')" "awl reel tape " "the commands of the old tool"
}

no_difference_shows_a_secret() { # case
  tapes
  desk_too
  swap Computers/Attic.json '"tape-desk": {}' '"tape-desk": { "pass": "velvet" }'
  long=$(printf 'Ab1%.0s' 1 2 3 4 5 6 7 8 9)
  hides() {
    put "$BED/attic/.config/tape/rules.md" < "$BED/rules"
    dock plan Attic
    has "other    ~/.config/tape/rules.md"
    for one in velvet tape4711 "$long"; do hasnt "$one"; done
  }
  printf 'the word is velvet\n' > "$BED/rules"; hides
  printf 'api_token = tape4711\n' > "$BED/rules"; hides
  printf 'password:\n  tape4711\n' > "$BED/rules"; hides
  printf 'password:\ntape4711\n' > "$BED/rules"; hides
  printf 'login:\n  secret:\n    - tape4711\n    - tape4711b\nend\n' > "$BED/rules"; hides
  has "- end"
  printf '"env": {\n  "TAPE": "tape4711"\n}\n' > "$BED/rules"; hides
  printf 'see https://marta:tape4711@example.org/x\n' > "$BED/rules"; hides
  for one in 'DB_PASS=tape4711' 'PGPASS=x tape4711' 'curl -u marta:tape4711 x' 'pin: tape4711'; do
    echo "$one" > "$BED/rules"; hides
  done
  printf 'the reel %s\n' "$long" > "$BED/rules"; hides
  printf -- '-----BEGIN OPENSSH PRIVATE'' KEY-----\ntape4711\n' > "$BED/rules"; hides
  has "what differs is not shown"
  # Nor one that a field holds, or a line for another tool.
  echo 'up() { fields .config/tape.json env.TAPE 1 upload.token 2 whole 3 name 4; }' > Plugins/tape-desk/linux.sh
  echo '{ "env": { "TAPE": "tape4711" }, "upload": { "token": "tape4711" }, "whole": { "x": "tape4711" }, "name": "reel" }' > "$BED/attic/.config/tape.json"
  dock plan Attic
  hasnt tape4711
  is "$(printf '%s\n' "$said" | grep -c 'its value is not shown')" 3 "the values that are not shown"
  has '- "reel"'
  # Nor a script that prints one while it looks.
  echo 'up() { echo "$pass"; echo "$pass" >&2; false; }' > Plugins/tape-desk/linux.sh
  dock plan Attic
  hasnt velvet
  has "unknown  its script did not come to its end while it only looked"
}

a_script_that_changes_something_by_itself_is_stopped_in_a_look() { # case
  tapes
  for line in 'rm -rf "$HOME/tapes"' 'mv "$HOME/tapes" "$CACHE/x"' 'cp "$PLUGIN/tape.md" "$HOME/x"' 'ln -s x "$HOME/x"' \
    'mkdir -p "$HOME/x"' 'touch "$HOME/x"' 'chmod 700 "$HOME/tapes"' 'rm "$CACHE/../../../tapes/reel"' 'undo'; do
    echo reel | put "$BED/attic/tapes/reel"
    echo "up() { $line; }" > Plugins/tape-names/linux.sh
    still attic
    before=$(whole_of attic)
    dock plan Attic
    same "$before" "$(whole_of attic)" "$line changed something"
    [ "$line" = undo ] || has "unknown  script "
  done
  echo 'up() { mkdir -p "$CACHE/a"; touch "$CACHE/a/b"; chmod +x "$CACHE/a/b"; rm -r "$CACHE/a"; act "a reel" reel; }; reel() { touch "$HOME/reel"; did "put a reel"; }' > Plugins/tape-names/linux.sh
  dock plan Attic
  has "new      a reel"
  gone "$BED/attic/reel"
  dock up Attic
  there "$BED/attic/reel"
}

# A computer that an earlier Loading Dock set up knows nothing of "looks", nor what was taken over.
an_upgrade_alone_changes_nothing() { # case
  tapes
  desk_too
  echo '{ "sound": { "level": 4 } }' | put "$BED/attic/.config/tape.json"
  for one in tape-names tape-desk; do swap Plugins/$one/plugin.json '"looks": true, ' ''; done
  dock up Attic
  has "works    tape-names, tape-desk"
  for one in tape-names tape-desk; do swap Plugins/$one/plugin.json '"plugin": 1, ' '"plugin": 1, "looks": true, '; done
  dock plan Attic
  has "Attic
  stays    tape-names, tape-desk
"
  before=$(whole_of attic | grep -v cache)
  dock up Attic
  is "$(printf '%s\n' "$said" | grep -c '^  [a-z-]*: ')" 0 "lines about changes"
  dock takes Attic
  is "$said" "" "what is taken over"
  # The field that held before is still the person's.
  swap Computers/Attic.json ', "tape-desk": {}' ''
  dock up Attic
  is "$(tr -d ' \n' < "$BED/attic/.config/tape.json")" '{"sound":{"level":4}}' "the field of the person"
}

# What the makers of the public plugins give away on git, invented: an agent plugin beside the marketplace, or in a folder.
makers() {
  for one in "HouseRules house-rules ./" "MailRoom mail-room ./plugin" "FrontDesk front-desk ./plugin" "Caretaker caretaker ./plugin" "Concierge concierge ./" "RecordsRoom records-room ./plugin" "Lawcheck lawcheck ./plugin" "Whycheck whycheck ./plugin"; do
    # shellcheck disable=SC2086
    set -- $one
    at=$BED/makers/$1
    mkdir -p "$at/bin" "$at/$3/skills/$2"
    echo "{ \"name\": \"$2-marketplace\", \"plugins\": [ { \"name\": \"$2\", \"source\": \"$3\" } ] }" | put "$at/.claude-plugin/marketplace.json"
    echo "What $2 is for." > "$at/$3/skills/$2/SKILL.md"
    echo ':' > "$at/bin/mailroom"
    git -C "$at" init -q
    git -C "$at" add -A
    git -C "$at" -c user.name=Maker -c user.email=maker@example.org commit -q -m first
  done
  export GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0="url.$BED/makers/.insteadOf" GIT_CONFIG_VALUE_0=https://github.com/krzysztofdudek/
}

made_at() { printf '"version": "%s"' "$(git -C "$BED/makers/$1" rev-parse HEAD)"; }

# Each public plugin, with settings that make it do the most, on a home where much stands already.
a_look_of_each_public_plugin_changes_nothing() { # case
  desktops_machine
  makers
  export SHELL=/bin/bash
  own_settings
  printf 'export A=1\n' > "$BED/desk/.bashrc"
  printf 'export SKILL_CHAR_BUDGET=1\n' > "$BED/desk/.profile"
  echo '{ "model": "old", "approval_policy": "never" }' | put "$BED/desk/.codex/config.toml"
  echo '{ "model": "old" }' | put "$BED/desk/.copilot/settings.json"
  echo '{ "model": "old" }' | put "$BED/desk/.gemini/antigravity-cli/settings.json"
  echo "'suspend'" | put "$BED/desk/.tools/idle"
  echo 10 > "$BED/desk/.tools/sleep"
  : | put "$BED/desk/.config/systemd/user/t3code.service"
  for one in uv unzip xcode-select; do ln -s /bin/true "$BED/tools/$one"; done
  printf '#!/bin/sh\necho v24.24.0\n' > "$BED/tools/node"
  chmod +x "$BED/tools/node"
  for system in linux macos; do
    for one in "$here"/Plugins/*/plugin.json; do
      one=${one%/plugin.json}
      one=${one##*/}
      [ "$system" = linux ] || [ -f "$here/Plugins/$one/mac.sh" ] || continue
      case $one in
        claude-code | codex | grok) given='"ask": false, "model": "new", "effort": "high", "memory": false' ;;
        copilot) given='"ask": false, "model": "new", "context": "default", "skill_room": 40000' ;;
        antigravity) given='"ask": false, "model": "new"' ;;
        git-guard) given='"words": ["velvet"]' ;;
        tailscale) given='"services": ["speech=Desk:8300 Turns text into speech"]' ;;
        agent-desktops) given='"for": ["Phone"]' ;;
        engine-room) given='"version": "0.6.0", "sum": "0000", "queue_on": "Desk", "address": "desk.example.ts.net", "port": "4600", "cores": "4", "group": "mac=10=Desk"' ;;
        caretaker) given="$(made_at Caretaker), \"door\": \"4747\", \"for\": [\"Phone\"], \"more\": [\"tell.pause=false\"]" ;;
        front-desk) given="$(made_at FrontDesk), \"page\": \"https://desk.example.ts.net:4600\", \"desk_on\": \"Desk\", \"person\": \"Marta Quill\", \"no_page_for\": [\"Phone\"]" ;;
        concierge) given="$(made_at Concierge), \"laptop\": \"Desk\", \"hosts\": [\"Attic=attic: garden\"]" ;;
        house-rules) given=$(made_at HouseRules) ;;
        lawcheck) given="\"commit\": \"$(git -C "$BED/makers/Lawcheck" rev-parse HEAD)\"" ;;
        whycheck) given="\"commit\": \"$(git -C "$BED/makers/Whycheck" rev-parse HEAD)\"" ;;
        records-room) given="$(made_at RecordsRoom)$([ $system = macos ] || echo ', "store": "true", "address": "192.0.2.7"')" ;;
        mail-room) given="$(made_at MailRoom), \"laptop\": \"$([ $system = macos ] && echo Desk || echo Attic)\", \"hosts\": [\"Attic=attic\"]" ;;
        t3-code) given='"worker": 200000, "route": "true"' ;;
        *) given= ;;
      esac
      # What it needs is nothing that this test asks for.
      needs=$(sed -n 's/.*"needs": *\[\(.*\)\].*/\1/p' "$here/Plugins/$one/plugin.json" | sed 's/"[^"]*"/&: {}/g')
      put Computers/Desk.json <<END
{ "computer": 1, "name": "Desk", "system": "$system", "plugins": { ${needs:+$needs, }"$one": { $given } } }
END
      still desk
      before=$(whole_of desk | grep -v fleet)
      typed takes Desk
      is "$ended" 0 "the end of takes with $one on $system: $said"
      same "$before" "$(whole_of desk | grep -v fleet)" "a look of $one on $system changed something"
      typed plan Desk
      hasnt "did not come to its end"
      hasnt "calls "
      hasnt "does not say"
      hasnt "git would bring"
      hasnt velvet
      echo "$one on $system" >> "$BED/looked"
    done
  done
  is "$(grep -c linux "$BED/looked")" "$(ls -d "$here"/Plugins/*/ | wc -l | tr -d ' ')" "the plugins that looked on Linux"
}

# tape-press runs a service, opens a port and gives an agent plugin of the maker of the lamp to all agent programs.
press() {
  tapes
  put Computers/Attic.json <<'JSON'
{ "computer": 1, "name": "Attic", "system": "linux", "reach": { "ssh": "attic" }, "plugins": { "tape-press": {} } }
JSON
  echo '{ "plugin": 1, "looks": true, "what": "Prints the labels" }' | put Plugins/tape-press/plugin.json
  put Plugins/tape-press/linux.sh <<SH
up() {
  fetch "$BED/lamp" $first
  service tape-press sh "\$HOME/press.sh"
  door 4600 http://127.0.0.1:4600
  agent_plugin lamp
}
SH
}

# What an old tool set up on attic, the same as tape-press does. Its agent programs have the plugin from another folder.
old_press() {
  press
  put "$BED/attic/.config/systemd/user/tape-press.service" <<UNIT
[Unit]
Description=tape-press

[Service]
Environment="PATH=$BED/attic/.oma/bin:$BED/attic/.local/bin:/usr/local/bin:/usr/bin:/bin"
ExecStart=/usr/bin/env "sh" "$BED/attic/press.sh"
Restart=always
RestartSec=10

[Install]
WantedBy=default.target
UNIT
  put "$BED/attic/.tools/running/tape-press" </dev/null
  HOME=$BED/attic tailscale serve --bg --https=4600 http://127.0.0.1:4600
  cp -R "$BED/lamp" "$BED/old-lamp"
  for one in claude codex copilot; do
    [ ! -f "$BED/tools/$one" ] || has_lamp $one "$BED/old-lamp"
  done
}

has_lamp() { # agent program, folder of the marketplace
  HOME=$BED/attic "$1" plugin marketplace add "$2"
  HOME=$BED/attic "$1" plugin install lamp@lamp-market
}

a_running_service_a_port_and_an_agent_plugin_are_taken_over_as_they_run() { # case
  old_press
  still attic
  before=$(whole_of attic)
  dock plan Attic
  has "Attic
  takes    tape-press: 5 things stand here already and are the same. Its own copy comes to ~/.oma/tape-press
"
  dock takes Attic
  same "$(printf 'will\t%s\ttape-press\n' "service	tape-press" "door	4600" "agent	claude lamp@lamp-market" "agent	codex lamp@lamp-market" "agent	copilot lamp@lamp-market")" "$said" "the things"
  same "$before" "$(whole_of attic)" "a look changed something"
  runs_since() { (cd "$BED/attic" && ls -lin .tools/running/tape-press .config/systemd/user/tape-press.service); }
  before=$(runs_since)
  dock up Attic
  has "works    tape-press"
  hasnt "started"
  hasnt "opened"
  same "$before" "$(runs_since)" "the service was started again"
  for one in claude codex copilot; do
    is "$(cat "$BED/attic/.tools/$one.markets")" "lamp-market	$BED/attic/.oma/tape-press/program" "the marketplace of $one"
  done
  dock up Attic
  same "$before" "$(runs_since)" "the second up started the service again"
  dock takes Attic
  is "$(printf '%s\n' "$said" | grep -c '^did')" 5 "what was taken"
  # A newer version of the script is a reason to start it again.
  swap Plugins/tape-press/linux.sh 'press.sh' 'press-2.sh'
  dock up Attic
  has "started tape-press"
  swap Computers/Attic.json '"tape-press": {}' ''
  dock plan Attic
  has "* goes     tape-press, with 5 things that stood here before Loading Dock: service tape-press, port 4600, agent plugin lamp@lamp-market in claude"
  dock up Attic
  gone "$BED/attic/.config/systemd/user/tape-press.service"
  gone "$BED/attic/.tools/running/tape-press"
  is "$(cat "$BED/attic/.tools/claude")" "" "the agent plugin after it went"
}

a_service_that_was_taken_over_runs_on_while_its_plugin_waits() { # case
  old_press
  swap Plugins/tape-press/linux.sh 'agent_plugin lamp' 'agent_plugin lamp; if [ ! -f "$HOME/ready" ]; then waits "Put the paper in"; return 1; fi'
  runs_since() { (cd "$BED/attic" && ls -lin .tools/running/tape-press); }
  still attic
  before=$(runs_since)
  for time in first second third; do
    dock up Attic
    has "Put the paper in"
    hasnt "started"
    same "$before" "$(runs_since)" "the $time up started the service again"
  done
  : > "$BED/attic/ready"
  dock up Attic
  has "works    tape-press"
  same "$before" "$(runs_since)" "the up that came to its end started the service again"
  swap Plugins/tape-press/linux.sh 'press.sh' 'press-2.sh'
  dock up Attic
  has "started tape-press"
}

a_cut_while_a_service_is_taken_over_is_mended_by_up() { # case
  cuts old_press 5
}

# $1 is what plan has to say, and up has to leave all as it is.
other_press() {
  before=$(theirs)
  dock plan Attic
  unsigned
  has "$1"
  dock up Attic
  has "waits    tape-press: "
  hasnt "works    tape-press"
  same "$before" "$(theirs)" "up changed something of a plugin that waits"
}

theirs() { (cd "$BED/attic" && find . -name .oma -prune -o ! -name . -exec ls -lid {} + | sort; find . -name .oma -prune -o -type f -exec cksum {} + | sort); }

a_service_and_a_port_that_are_other_keep_the_plugin_away() { # case
  old_press
  unit=$BED/attic/.config/systemd/user/tape-press.service
  cp "$unit" "$BED/unit"
  still attic
  rm "$BED/attic/.tools/running/tape-press"
  other_press "other    service tape-press
                        it is set up the same, and does not run"
  : > "$BED/attic/.tools/running/tape-press"
  swap "$unit" RestartSec=10 RestartSec=5
  other_press "other    service tape-press
                        - RestartSec=5
                        + RestartSec=10"
  rm "$unit"
  other_press "it runs, and not out of ~/.config/systemd/user/tape-press.service"
  cp "$BED/unit" "$unit"
  swap "$BED/attic/.tools/doors" 127.0.0.1:4600 127.0.0.1:4700
  other_press "other    port 4600
                        it leads to http://127.0.0.1:4700, and would lead to http://127.0.0.1:4600"
  swap "$BED/attic/.tools/doors" 127.0.0.1:4700 127.0.0.1:4600
  swap "$BED/attic/.tools/doors" "tailnet only" "Funnel on"
  other_press "it leads to something else, and would lead to http://127.0.0.1:4600"
  swap "$BED/attic/.tools/doors" "Funnel on" "tailnet only"
  dock up Attic
  has "works    tape-press"
  hasnt "started"
}

an_agent_plugin_that_is_other_keeps_the_plugin_away() { # case
  old_press
  still attic
  echo second > "$BED/old-lamp/lamp.sh"
  other_press "other    agent plugin lamp@lamp-market in claude
                        in lamp.sh:
                        - second
                        + first"
  echo first > "$BED/old-lamp/lamp.sh"
  rm "$BED/attic/.codex/plugins/cache/lamp-market/lamp/1.0/lamp.sh"
  other_press "other    agent plugin lamp@lamp-market in codex
                        it has no lamp.sh"
  has_lamp codex "$BED/old-lamp"
  # What came from the same marketplace would go with it.
  cp "$BED/attic/.copilot/config.json" "$BED/config"
  swap "$BED/attic/.copilot/config.json" 'Plugins": .' 'Plugins": [ { "name": "wick", "marketplace": "lamp-market", "enabled": true, "cache_path": "/wick" },'
  other_press "its marketplace has brought wick too, which would go with it"
  # Copilot reads a marketplace that is a folder where it lies, and says so in its settings alone.
  rm "$BED/attic/.copilot/config.json"
  echo "{ \"enabledPlugins\": { \"lamp@lamp-market\": false }, \"extraKnownMarketplaces\": { \"lamp-market\": { \"source\": { \"source\": \"directory\", \"path\": \"$BED/old-lamp\" } } } }" > "$BED/attic/.copilot/settings.json"
  other_press "it is switched off"
  swap "$BED/attic/.copilot/settings.json" false true
  dock plan Attic
  has "takes    tape-press: 5 things"
  swap "$BED/attic/.copilot/settings.json" 'lamp-market\(.*\)lamp-market' 'old.market\1old.market'
  other_press "it comes from the marketplace old.market"
  rm "$BED/attic/.copilot/settings.json"
  cp "$BED/config" "$BED/attic/.copilot/config.json"
  # What Claude brought from git lies in its own folder, which may be a link of the person.
  swap "$BED/attic/.claude/plugins/known_marketplaces.json" '"directory"' '"github"'
  dock plan Attic
  has "takes    tape-press: 5 things"
  mv "$BED/attic/.claude/plugins" "$BED/attic/dots"
  ln -s "$BED/attic/dots" "$BED/attic/.claude/plugins"
  other_press "it lies behind the link ~/.claude/plugins"
}

# What plan says is what up does: a sign where a yes settles it, else what to do.
an_agent_plugin_whose_files_cannot_be_told_is_no_riddle() { # case
  old_press
  cache=$BED/attic/.codex/plugins/cache/lamp-market/lamp
  cp -R "$cache/1.0" "$cache/0.9"
  other_press "other    agent plugin lamp@lamp-market in codex
                        Codex has 2 versions of it, and nobody can tell which one it reads"
  has "Take it out of codex, when this one may stand in its place: codex plugin remove lamp@lamp-market"
  mv "$cache" "$BED/cache"
  other_press "other    agent plugin lamp@lamp-market in codex
                        its files are not where Codex keeps them"
  dock plan Attic
  typed up Attic $(signs)
  has "works    tape-press"
  is "$(cat "$BED/attic/.tools/codex.markets")" "lamp-market	$BED/attic/.oma/tape-press/program" "the marketplace of codex"
  # It comes back out of its own folder.
  swap Computers/Attic.json '"tape-press": {}' ''
  dock up Attic
  has "gave codex its own lamp back"
  is "$(cat "$BED/attic/.tools/codex.markets")" "lamp-market	$BED/old-lamp" "the marketplace of codex after it went"

  # Of another marketplace, and for Claude Code and Copilot one whose folder is gone.
  swap Computers/Attic.json '"plugins": { *}' '"plugins": { "tape-press": {} }'
  swap Plugins/tape-press/linux.sh 'service.*' ''
  swap Plugins/tape-press/linux.sh 'door.*' ''
  for one in claude codex copilot; do
    HOME=$BED/attic "$one" plugin uninstall lamp@lamp-market
    HOME=$BED/attic "$one" plugin marketplace remove lamp-market
  done
  cp -R "$BED/old-lamp" "$BED/far-lamp"
  swap "$BED/far-lamp/.claude-plugin/marketplace.json" lamp-market far-market
  for one in claude codex copilot; do
    HOME=$BED/attic "$one" plugin marketplace add "$BED/far-lamp"
    HOME=$BED/attic "$one" plugin install lamp@far-market
  done
  cache=$BED/attic/.codex/plugins/cache/far-market/lamp
  cp -R "$cache/1.0" "$cache/0.9"
  # Copilot says in its settings alone that it has one from a folder.
  echo "{ \"enabledPlugins\": { \"lamp@far-market\": true }, \"extraKnownMarketplaces\": { \"far-market\": { \"source\": { \"source\": \"directory\", \"path\": \"$BED/far-lamp\" } } } }" > "$BED/attic/.copilot/settings.json"
  rm "$BED/attic/.copilot/config.json"
  mv "$BED/far-lamp" "$BED/gone-lamp"
  dock plan Attic
  is "$(signs | wc -l | tr -d ' ')" 3 "the signs"
  unsigned
  has "it comes from the marketplace far-market, and Codex has 2 versions of it, and nobody can tell which one it reads"
  is "$(printf '%s\n' "$said" | grep -c "it comes from the marketplace far-market, and its files are not where its marketplace says")" 2 "the programs whose marketplace is gone"
  hasnt "unknown"
  is "$(printf '%s\n' "$said" | grep -c "it does not come back when tape-press goes: the folder of its marketplace, $BED/far-lamp, is gone")" 3 "the programs that hear it before the yes"

  # Files that nobody can read tell nothing, and then plan says what up would wait for.
  echo '{ "installedPlugins": [' > "$BED/attic/.copilot/config.json"
  rm "$BED/attic/.copilot/settings.json"
  dock plan Attic
  has "agent plugin lamp@lamp-market in copilot, whose files do not tell whether it has one already (if it has, up waits until it is taken out: copilot plugin uninstall lamp@lamp-market)"
}

# Two plugins of Desk, hinge and latch, that lay what "lays" says. hinge comes first.
two_that_lay() { # what hinge lays, what latch lays
  cd "$BED/desk/fleet" || exit 1
  put Computers/Desk.json <<END
{ "computer": 1, "name": "Desk", "system": "linux", "works_for": ["Own work"], "plugins": { "hinge": {}, "latch": {} } }
END
  echo '{ "area": 1, "name": "Own work", "kind": "own" }' | put "Areas/Own work.json"
  for one in hinge latch; do
    echo '{ "plugin": 1, "what": "A part of a door", "looks": true }' | put Plugins/$one/plugin.json
  done
  now_lays hinge "$1"
  now_lays latch "$2"
}

now_lays() { printf 'up() {\n%s\n}\n' "$2" | put "Plugins/$1/linux.sh"; }

what_two_plugins_lay_otherwise_is_named_and_the_later_one_waits() { # case
  each='echo $NAME > "$CACHE/wood"; lay "$CACHE/wood" .config/wood
    link "~/.config/$NAME" .config/way
    launcher knock sh "/opt/$NAME"
    service bell sleep "$NAME"
    fields .config/door.json colour "\"$NAME\""
    skill knocking'
  two_that_lay "$each" "$each"
  for one in hinge latch; do echo "By the $one." | put Plugins/$one/knocking/SKILL.md; done
  typed plan
  for one in '~/.config/wood' 'link ~/.config/way' 'command ~/.oma/bin/knock' 'service bell' 'field colour in ~/.config/door.json' 'skill ~/.claude/skills/knocking'; do
    has "waits    hinge and latch both lay $one, with different content, so latch waits. Take one of the two off the card of Desk, or lay it from one of them alone"
  done
  typed up
  has "works    hinge"
  has "waits    latch: hinge and latch both lay ~/.config/wood, with different content"
  gone "$BED/desk/.oma/latch"
  before=$(all_of desk)
  dock up
  same "$before" "$(all_of desk)" "the second up changed something"
  typed check
  has "The last up waited: hinge and latch both lay"
  # A yes to the content of the one would only have the other one wait.
  typed plan
  hasnt "["
  hasnt "did not write it"
  swap Computers/Desk.json '"hinge": {}, ' ''
  dock up
  has "works    latch"
  is "$(cat "$BED/desk/.config/wood")" latch "what stands there without hinge"
}

a_skill_that_dropped_a_file_is_still_held_by_its_plugin() { # case
  two_that_lay : "skill knocking"
  for one in SKILL.md more.md; do echo "By the latch." | put Plugins/latch/knocking/$one; done
  dock up
  rm Plugins/latch/knocking/more.md
  dock up
  has "deleted ~/.claude/skills/knocking/more.md"
  now_lays hinge "skill knocking"
  echo "By the hinge." | put Plugins/hinge/knocking/SKILL.md
  dock up
  has "works    latch"
  has "waits    hinge: hinge and latch both lay skill ~/.claude/skills/knocking, with different content"
}

what_two_plugins_lay_alike_is_only_named_until_one_of_them_changes() { # case
  each='echo oak > "$CACHE/wood"; lay "$CACHE/wood" .config/wood
    fields .config/door.json colour "\"red\""
    item .config/door.json bells "\"small\""
    skill knocking'
  two_that_lay "$each" "$each
    item .config/door.json bells '\"large\"'"
  for one in hinge latch; do echo "Three times." | put Plugins/$one/knocking/SKILL.md; done
  typed plan
  has "both     hinge and latch lay ~/.config/wood, and it is the same"
  has "both     hinge and latch lay skill ~/.claude/skills/knocking, and it is the same"
  hasnt "lay field"
  hasnt "lay entry"
  hasnt "waits"
  dock up
  has "works    hinge, latch"
  # Whichever of the two changes, the later one waits, and they do not take turns.
  now_lays latch "$(echo "$each" | sed 's/red/blue/')"
  dock up
  has "works    hinge"
  has "waits    latch: hinge and latch both lay field colour in ~/.config/door.json, with different content, so latch waits"
  now_lays latch "$each"
  dock up
  has "works    hinge, latch"
  now_lays hinge "$(echo "$each" | sed 's/oak/pine/')"
  typed plan
  has "* waits    hinge and latch both lay ~/.config/wood, with different content, so latch waits"
  typed up
  has "works    hinge"
  has "waits    latch: hinge and latch both lay ~/.config/wood"
  before=$(all_of desk)
  dock up
  same "$before" "$(all_of desk)" "they take turns"
  is "$(cat "$BED/desk/.config/wood")" pine "what stands there"
}

what_works_goes_on_when_another_plugin_would_lay_the_same_thing() { # case
  two_that_lay ':' 'echo latch > "$CACHE/wood"; lay "$CACHE/wood" .config/wood; launcher knock sh /opt/latch'
  dock up
  has "works    hinge, latch"
  now_lays hinge 'echo hinge > "$CACHE/wood"; lay "$CACHE/wood" .config/wood'
  dock up
  has "works    latch"
  has "waits    hinge: hinge and latch both lay ~/.config/wood, with different content, so hinge waits"
  is "$(cat "$BED/desk/.config/wood")" latch "what stands there"
  # One that asks first gives way by itself.
  now_lays hinge 'launcher ring sh /opt/hinge'
  now_lays latch 'taken ring || launcher ring sh /opt/latch'
  dock up
  has "works    hinge, latch"
  rm -r "$BED/desk/.oma"
  put "$BED/desk/.oma/loading-dock/config/name" <<END
Desk
END
  typed plan
  hasnt "both lay"
  typed up
  has "works    hinge, latch"
}

another_plugin_of_the_same_marketplace_keeps_the_plugin_away() { # case
  press
  swap Plugins/tape-press/linux.sh 'service.*' ''
  swap Plugins/tape-press/linux.sh 'door.*' ''
  still attic
  # Ours is nowhere yet, and the other one is switched off, or stands in one project.
  put "$BED/attic/.claude/plugins/installed_plugins.json" <<'JSON'
{ "version": 2, "plugins": { "wick@lamp-market": [ { "scope": "project", "projectPath": "/reel", "installPath": "/wick", "version": "1.0" } ] } }
JSON
  other_press "other    agent plugin lamp@lamp-market in claude
                        its marketplace has brought wick too, which would go with it"
  has "has something else from the marketplace lamp-market"
  swap "$BED/attic/.claude/plugins/installed_plugins.json" wick lamp
  other_press "it is installed for single projects too, /reel (project)"
  has 'Or name in the setting agents of tape-press only the other programs, and all of claude stays as it is'
  # Also when it stands for the person beside that, and in more than one project.
  put "$BED/attic/.claude/plugins/installed_plugins.json" <<'JSON'
{ "version": 2, "plugins": { "lamp@lamp-market": [ { "scope": "user", "installPath": "/lamp", "version": "1.0" },
  { "scope": "project", "projectPath": "/reel", "installPath": "/lamp", "version": "1.0" },
  { "scope": "local", "projectPath": "/spool", "installPath": "/lamp", "version": "1.0" } ] } }
JSON
  other_press "it is installed for single projects too, /reel (project), /spool (local)"
  has "claude plugin uninstall lamp@lamp-market --keep-data --scope <the word in ( ) behind it>"
  dock plan Attic
  is "$(signs)" "" "a sign for one that stands in projects too"
  # Once the projects have let go of it, that of the person can make way.
  put "$BED/attic/.claude/plugins/installed_plugins.json" <<'JSON'
{ "version": 2, "plugins": { "lamp@lamp-market": [ { "scope": "user", "installPath": "/lamp", "version": "1.0" } ] } }
JSON
  dock plan Attic
  [ -n "$(signs)" ] || wrong "no sign for the one of the person"
  rm "$BED/attic/.claude/plugins/installed_plugins.json"
  echo '{ "installedPlugins": [ { "name": "wick", "marketplace": "lamp-market", "enabled": false, "cache_path": "/wick" } ] }' | put "$BED/attic/.copilot/config.json"
  other_press "other    agent plugin lamp@lamp-market in copilot"
  rm "$BED/attic/.copilot/config.json"
  printf '[plugins."wick@lamp-market"]\nenabled = false\n' | put "$BED/attic/.codex/config.toml"
  other_press "other    agent plugin lamp@lamp-market in codex"
  # One of another marketplace is in nobody's way.
  swap "$BED/attic/.codex/config.toml" lamp-market reel-market
  dock plan Attic
  has "new      agent plugin lamp@lamp-market in claude"
  dock up Attic
  has "works    tape-press"
}

nobody_can_tell_what_git_does_not_bring() { # case
  old_press
  mv "$BED/lamp" "$BED/lamp-away"
  dock plan Attic
  has "same     service tape-press, port 4600
             unknown  what git would bring from $BED/lamp, agent plugin lamp in claude"
  dock takes Attic
  hasnt "agent"
}

a_program_of_the_person_is_used_and_stays() { # case
  tapes
  put Plugins/tape-names/linux.sh <<'SH'
up() { installer sh https://pen.example/install.sh pen; }
off() { undo; brought || return 0; rm "$HOME/.local/bin/pen"; }
SH
  put "$BED/web/install.sh" <<'SH'
mkdir -p ~/.local/bin; echo '#!/bin/sh' > ~/.local/bin/pen; chmod +x ~/.local/bin/pen
SH
  dock plan Attic
  has "new      pen, by the installer from https://pen.example/install.sh"
  # The person puts one just where the installer would.
  (HOME=$BED/attic; . "$BED/web/install.sh")
  dock plan Attic
  has "used     pen at ~/.local/bin/pen. It stays when the plugin goes"
  dock up Attic
  has "works    tape-names"
  dock takes Attic
  is "$said" "" "what is taken over"
  swap Computers/Attic.json '"tape-names": {}' ''
  dock up Attic
  there "$BED/attic/.local/bin/pen"
}

a_node_of_the_person_makes_way_for_ours_only_after_a_yes() { # case
  tapes
  mkdir -p "$BED/web"
  sums=
  for one in arm64 x64; do
    folder=node-v9.9.9-$(uname -s | tr 'A-Z' 'a-z')-$one
    printf '#!/bin/sh\necho v9.9.9\n' | put "$BED/pack/$folder/bin/node"
    chmod +x "$BED/pack/$folder/bin/node"
    tar -czf "$BED/web/$folder.tar.gz" -C "$BED/pack" "$folder"
    sums="$sums${sums:+, }\"${folder#node-v9.9.9-} $(shasum -a 256 "$BED/web/$folder.tar.gz" | cut -d ' ' -f 1)\""
  done
  put Computers/Attic.json <<END
{ "computer": 1, "name": "Attic", "system": "linux", "reach": { "ssh": "attic" }, "plugins": { "basics": {}, "node": { "version": "9.9.9", "sums": [$sums] } } }
END
  for one in node npm npx; do
    printf '#!/bin/sh\necho v9.1.0\n' | put "$BED/attic/.local/bin/$one"
    chmod +x "$BED/attic/.local/bin/$one"
  done
  # Nobody is offered an older one than theirs. The same version is.
  swap "$BED/attic/.local/bin/node" v9.1.0 v10.1.0
  dock plan Attic
  has "             used     command node at ~/.local/bin/node. It stays when the plugin goes"
  is "$(signs)" "" "the signs of an older one"
  hasnt "ours would be"
  dock up Attic
  has "works    basics, node"
  gone "$BED/attic/.oma/bin/node"
  dock plan Attic
  has "stays    basics, node"
  hasnt "Yours, and not renewed here"
  swap "$BED/attic/.local/bin/node" v10.1.0 v9.9.9
  dock plan Attic
  has "node 9.9.9 at ~/.local/bin/node (ours would be 9.9.9, with npm and npx) ["
  rm -r "$BED/attic/.oma"
  swap "$BED/attic/.local/bin/node" v9.9.9 v9.1.0
  dock plan Attic
  has "             used     node 9.1.0 at ~/.local/bin/node (ours would be 9.9.9, with npm and npx)  ["
  has "With the sign behind one, loading-dock up Attic <sign>"
  hasnt 'What is "other"'
  hasnt "~/.oma/bin/node"
  sign=$(signs)
  typed takes Attic "$sign"
  is "$said" "$(for one in node npm npx; do printf 'will\tcommand\t~/.local/bin/%s\tnode\n' $one; done)" "what the old tool may let go"
  typed up Attic
  has "works    basics, node"
  gone "$BED/attic/.oma/bin/node"
  dock plan Attic
  is "$(printf '%s\n' "$said" | grep -c "\[$sign\]")" 1 "the lines with the same sign"
  typed up Attic 000000
  has "stopped  nothing here has the sign 000000"
  typed up Attic "$sign"
  has "works    basics, node"
  is "$("$BED/attic/.oma/bin/node"), $("$BED/attic/.local/bin/node")" "v9.9.9, v9.1.0" "ours and theirs"
  there "$BED/attic/.oma/bin/npx"
  # The yes holds also when somebody deletes ours.
  rm "$BED/attic/.oma/bin/node"
  dock up Attic
  there "$BED/attic/.oma/bin/node"
  swap Computers/Attic.json ', "node": {.*} } }' ' } }'
  dock up Attic
  has "node: gone"
  gone "$BED/attic/.oma/bin/node"
  is "$(ls "$BED/attic/.local/bin" | tr '\n' ' ')" "node npm npx " "the commands of the person"
}

what_somebody_put_into_the_folder_of_a_plugin_stays() { # case
  press
  echo mine | put "$BED/attic/.oma/tape-press/program/notes"
  dock plan Attic
  has "other    folder ~/.oma/tape-press/program
                        it has ~/.oma/tape-press/program/notes, which this plugin does not lay"
  dock up Attic
  has "waits    tape-press: On Attic ~/.oma/tape-press/program is there already"
  swap Computers/Attic.json '"tape-press": {}' ''
  dock up Attic
  is "$(cat "$BED/attic/.oma/tape-press/program/notes")" mine "their notes"
}

a_running_service_of_a_mac_is_taken_over_as_it_runs() { # case
  press
  swap Computers/Attic.json linux macos
  echo '. "$PLUGIN/linux.sh"' > Plugins/tape-press/mac.sh
  unit=$BED/attic/Library/LaunchAgents/tape-press.plist
  dock up Attic
  cp "$unit" "$BED/unit"
  swap Computers/Attic.json '"tape-press": {}' ''
  dock up Attic
  gone "$unit"
  # Now it is somebody's, and set up the same.
  put "$unit" < "$BED/unit"
  rm -f "$BED/attic/.tools/running/tape-press.ending"
  put "$BED/attic/.tools/running/tape-press" </dev/null
  swap Computers/Attic.json 'plugins": {  }' 'plugins": { "tape-press": {} }'
  still attic
  before=$(cd "$BED/attic" && ls -lin .tools/running/tape-press Library/LaunchAgents/tape-press.plist)
  dock plan Attic
  has "same     service tape-press"
  dock up Attic
  has "works    tape-press"
  hasnt "started"
  same "$before" "$(cd "$BED/attic" && ls -lin .tools/running/tape-press Library/LaunchAgents/tape-press.plist)" "the service was started again"
}

# --- the yes to what is other, and the way back -----------------------------------------------------------------------

# What somebody set up on attic, and all of it is other than what the two plugins lay.
other_tapes() {
  tapes
  desk_too
  echo 'Say the month.' | put "$BED/attic/.claude/rules/tape.md"
  echo 'Names begin with the place' | put "$BED/attic/.config/tape/rules.md"
  chmod 750 "$BED/attic/.config/tape/rules.md"
  echo 'Place, year.' | put "$BED/attic/dots/tape-names/SKILL.md"
  echo 'More.' > "$BED/attic/dots/tape-names/more.md"
  mkdir -p "$BED/attic/.claude/skills"
  ln -s ../../dots/tape-names "$BED/attic/.claude/skills/tape-names"
  mkdir -p "$BED/attic/.codex/skills"
  cp -R "$BED/attic/dots/tape-names" "$BED/attic/.codex/skills/tape-names"
  put "$BED/attic/.oma/bin/tape" <<'END'
echo mine
END
  chmod +x "$BED/attic/.oma/bin/tape"
  echo '{ "sound": { "level": 7 }, "name": "reel" }' | put "$BED/attic/.config/tape.json"
  printf 'first\n# >>> loading-dock: tape-desk >>>\nexport TAPE=0\n# <<< loading-dock: tape-desk <<<\nlast\n' > "$BED/attic/.profile"
}

# What is on attic beside the folder of Loading Dock: rights, times, links and contents.
stands() { (cd "$BED/attic" && find . \( -path ./.oma/loading-dock -o -name .tools -o -name cache \) -prune -o ! -type d -exec ls -ln {} + | sed 's/  */ /g' | cut -d ' ' -f 1,5- | sort; find . \( -path ./.oma/loading-dock -o -name .tools -o -name cache \) -prune -o -type f -exec cksum {} + | sort -k 3); }

a_yes_to_each_thing_lets_the_new_one_stand_and_off_puts_the_old_one_back() { # case
  other_tapes
  still attic
  before=$(stands)
  all=$(whole_of attic)
  dock plan Attic
  same "$all" "$(whole_of attic)" "plan changed something"
  has "Or let the new one stand"
  given=$(signs)
  is "$(printf '%s\n' "$given" | wc -l | tr -d ' ')" 7 "the signs"
  dock plan Attic
  same "$given" "$(signs)" "the signs of a second plan"
  # Without the last one its plugin waits whole, and the other plugin does not.
  last=$(printf '%s\n' "$said" | grep 'block in' | sed 's/.*\[\(.*\)\]/\1/')
  dock takes Attic $given
  has "$(printf 'will\tskill\t~/.claude/skills/tape-names\ttape-names')"
  has "$(printf 'will\tfield\t~/.config/tape.json sound.level\ttape-desk')"
  has "$(printf 'will\tblock\t~/.profile export TAPE=0\ttape-desk')"
  dock takes Attic
  is "$said" "" "takes without a sign"
  same "$all" "$(whole_of attic)" "takes changed something"
  dock up Attic $(printf '%s\n' "$given" | grep -vxF "$last")
  has "works    tape-names"
  has "waits    tape-desk: On Attic somebody has changed the block of tape-desk in ~/.profile. Take the change in, or remove the block. Or let the new one stand"
  hasnt "~/.config/tape/rules.md is there already"
  is "$(cat "$BED/attic/.config/tape/rules.md")" "Names begin with the place" "a file of the plugin that waits"
  is "$(cat "$BED/attic/.claude/skills/tape-names/SKILL.md")" "Year, place, number." "the skill"
  gone "$BED/attic/.claude/skills/tape-names/more.md"
  there "$BED/attic/dots/tape-names/more.md"
  # Those that were used fit nothing now.
  typed plan Attic
  typed up Attic $given
  is "$ended" 1 "the end of up with old signs"
  has "nothing here has the sign "
  has "Not reached: Attic: what a sign was given for is not there"
  dock plan Attic
  typed up Attic $(signs)
  has "works    tape-names, tape-desk"
  is "$(cat "$BED/attic/.config/tape/rules.md")" "Names begin with the date" "the file"
  is "$(tr -d ' ' < "$BED/attic/.config/tape.json" | grep -c '"level":4')" 1 "the field"
  has_line() { grep -qxF "$1" "$BED/attic/.profile" || wrong "no line $1"; }
  has_line "export TAPE=1"
  dock up Attic
  has "works    tape-names, tape-desk"
  dock takes Attic
  has "$(printf 'did\tskill\t~/.claude/skills/tape-names\ttape-names')"
  has "$(printf 'did\tblock\t~/.profile export TAPE=0\ttape-desk')"
  hasnt "$(printf '~/.profile\ttape-desk')"
  swap Computers/Attic.json '"plugins": {.*}' '"plugins": {} }'
  dock plan Attic
  has "* goes     tape-names. It puts back what stood there before: ~/.claude/rules/tape.md, skill ~/.claude/skills/tape-names, skill ~/.codex/skills/tape-names"
  dock up Attic
  has "put ~/.config/tape/rules.md back as it was before"
  # A file of which only a part was ours has a new time.
  but_those() { grep -v '^-.*/\(\.profile\|tape\.json\)$'; }
  same "$(printf '%s\n' "$before" | but_those)" "$(stands | but_those)" "what stands there after all is gone"
}

a_cut_after_a_yes_is_mended_and_loses_nothing() { # case
  moments before_a_yes cut_yes 20
}

before_a_yes() {
  one_agent
  other_tapes
  printf '#!/bin/sh\necho 1.0\n' | put "$BED/attic/.local/bin/saw"
  chmod +x "$BED/attic/.local/bin/saw"
  swap Plugins/tape-desk/linux.sh '^  launcher tape' '  if ! taken saw 2.0; then launcher saw sh /opt/saw.sh; fi\
  launcher tape'
  still attic
  before=$(stands | grep -v '^-')
  typed plan Attic
}

cut_yes() {
  export CUT=$1
  typed up Attic $(signs)
  unset CUT
  [ $ended != 0 ] || : > "$all/whole-$1"
  typed plan Attic
  typed up Attic $(signs)
  has "works    tape-names, tape-desk"
  there "$BED/attic/.oma/bin/saw"
  swap Computers/Attic.json '"plugins": {.*}' '"plugins": {} }'
  dock up Attic
  same "$before" "$(stands | grep -v '^-')" "after a cut at $1 not all came back"
}

a_sign_says_nothing_of_a_secret() { # case
  tapes
  echo 'up() { fields .config/tape.json upload.token "\"new\"" upload.env.A "\"new\""; lay "$PLUGIN/tape.md" .config/tape/rules; }' > Plugins/tape-names/linux.sh
  printf 'pass=12\nSay the year.\n' > Plugins/tape-names/tape.md
  echo '{ "upload": { "token": "velvet-1", "env": { "A": "velvet-1" } } }' | put "$BED/attic/.config/tape.json"
  printf 'pass=velvet-1\nSay the month.\n' | put "$BED/attic/.config/tape/rules"
  dock plan Attic
  hasnt velvet
  given=$(signs)
  is "$(printf '%s\n' "$given" | wc -l | tr -d ' ')" 3 "the signs"
  swap "$BED/attic/.config/tape.json" velvet-1 velvet-22
  swap "$BED/attic/.config/tape/rules" velvet-1 velvet-22
  dock plan Attic
  same "$given" "$(signs)" "the signs tell one secret from another"
  # What is shown counts.
  swap "$BED/attic/.config/tape/rules" month day
  typed up Attic $given
  has "nothing here has the sign"
  dock plan Attic
  typed up Attic $(signs)
  has "works    tape-names"
  hasnt velvet
  is "$(find "$BED/attic/.oma/loading-dock/data" -type d ! -perm 700)" "" "folders that others may read"
  swap Computers/Attic.json '"plugins": {.*}' '"plugins": {} }'
  dock up Attic
  hasnt velvet
  is "$(grep -c velvet-22 "$BED/attic/.config/tape.json" "$BED/attic/.config/tape/rules" | sed 's/.*://' | paste -s -d , -)" "1,1" "the secrets that came back"
}

what_cannot_be_put_back_by_loading_dock_has_no_sign() { # case
  other_press_all
  unit=$BED/attic/.config/systemd/user/tape-press.service
  swap "$BED/attic/.tools/doors" "tailnet only" "Funnel on"
  rm "$unit"
  dock plan Attic
  has "it runs, and not out of"
  has "it leads to something else"
  is "$(signs | wc -l | tr -d ' ')" 1 "the signs"
  # Behind a linked folder stands the copy of another tool.
  tapes
  cp "$here/test/tools/codex" "$BED/tools/codex"
  echo 'Say the month.' | put "$BED/attic/dots/rules/tape.md"
  mkdir -p "$BED/attic/dots/skills/tape-names" "$BED/attic/.codex" "$BED/attic/.copilot/skills"
  echo 'Other' > "$BED/attic/dots/skills/tape-names/SKILL.md"
  ln -s "$BED/attic/dots/rules" "$BED/attic/.claude/rules"
  ln -s "$BED/attic/dots/skills" "$BED/attic/.codex/skills"
  dock plan Attic
  has "it lies behind the link ~/.claude/rules, so only the person can take it away"
  has "it lies behind the link ~/.codex/skills, so only the person can take it away"
  is "$(signs)" "" "the signs behind a link"
  hasnt "Or let the new one stand"
}

# A service, a port and an agent plugin that are all other.
other_press_all() {
  old_press
  swap "$BED/attic/.config/systemd/user/tape-press.service" RestartSec=10 RestartSec=5
  swap "$BED/attic/.tools/doors" 127.0.0.1:4600 127.0.0.1:4700
  echo second > "$BED/old-lamp/lamp.sh"
  rm "$BED/tools/codex" "$BED/tools/copilot"
}

a_service_a_port_and_an_agent_plugin_make_way_and_come_back() { # case
  other_press_all
  still attic
  before=$(theirs | grep -v '^[ 0-9]*d')
  unit=$(ls -ln "$BED/attic/.config/systemd/user/tape-press.service")
  market=$(cat "$BED/attic/.tools/claude.markets")
  doors=$(cat "$BED/attic/.tools/doors")
  dock plan Attic
  is "$(signs | wc -l | tr -d ' ')" 3 "the signs"
  typed up Attic $(signs)
  has "started tape-press"
  has "works    tape-press"
  is "$(cat "$BED/attic/.tools/claude.markets")" "lamp-market	$BED/attic/.oma/tape-press/program" "the marketplace"
  is "$(grep -c 127.0.0.1:4600 "$BED/attic/.tools/doors")" 1 "the port"
  is "$(grep -c RestartSec=10 "$BED/attic/.config/systemd/user/tape-press.service")" 1 "the service"
  dock check Attic
  has "works    tape-press"
  swap Computers/Attic.json '"tape-press": {}' ''
  dock plan Attic
  has "* goes     tape-press. It puts back what stood there before: service tape-press, port 4600, agent plugin lamp@lamp-market in claude"
  dock up Attic
  has "started tape-press again as it was"
  has "opened port 4600 again, to http://127.0.0.1:4700"
  has "gave claude its own lamp back"
  same "$unit" "$(ls -ln "$BED/attic/.config/systemd/user/tape-press.service")" "the unit"
  there "$BED/attic/.tools/running/tape-press"
  same "$market" "$(cat "$BED/attic/.tools/claude.markets")" "the marketplace after it went"
  same "$doors" "$(cat "$BED/attic/.tools/doors")" "the ports after it went"
}

what_does_not_come_back_is_said_before_the_yes() { # case
  other_press_all
  swap "$BED/attic/.claude/plugins/known_marketplaces.json" '"directory"' '"github"'
  echo second > "$BED/attic/.claude/plugins/cache/lamp-market/lamp/1.0/lamp.sh"
  dock plan Attic
  has "it does not come back when tape-press goes: its marketplace is no folder of this computer"
  typed up Attic $(signs)
  has "works    tape-press"
  swap Computers/Attic.json '"tape-press": {}' ''
  dock plan Attic
  has "What stood there before does not come back: agent plugin lamp@lamp-market in claude"
}

an_agent_plugin_of_another_marketplace_makes_way_and_comes_back() { # case
  press
  mkdir -p "$BED/reel/.claude-plugin"
  echo '{ "name": "reel-market", "plugins": [ { "name": "lamp", "source": "./" } ] }' > "$BED/reel/.claude-plugin/marketplace.json"
  rm "$BED/tools/codex" "$BED/tools/copilot"
  HOME=$BED/attic claude plugin marketplace add "$BED/reel"
  HOME=$BED/attic claude plugin install lamp@reel-market
  dock plan Attic
  has "it comes from the marketplace reel-market"
  dock takes Attic $(signs)
  has "$(printf 'will\tagent\tclaude lamp@reel-market\ttape-press')"
  dock plan Attic
  typed up Attic $(signs)
  has "works    tape-press"
  is "$(cat "$BED/attic/.tools/claude")" "lamp@lamp-market" "the plugin"
  is "$(grep -c reel-market "$BED/attic/.tools/claude.markets")" 1 "the marketplace of the other one"
  swap Computers/Attic.json '"tape-press": {}' ''
  dock up Attic
  is "$(cat "$BED/attic/.tools/claude")" "lamp@reel-market" "the plugin that came back"
}

a_marketplace_that_leads_elsewhere_is_other_with_nothing_of_it_installed() { # case
  press
  cp -R "$BED/lamp" "$BED/old-lamp"
  HOME=$BED/attic claude plugin marketplace add "$BED/old-lamp"
  HOME=$BED/attic codex plugin marketplace add "$BED/old-lamp"
  echo "{ \"extraKnownMarketplaces\": { \"lamp-market\": { \"source\": { \"source\": \"directory\", \"path\": \"$BED/old-lamp\" } } } }" | put "$BED/attic/.copilot/settings.json"
  dock plan Attic
  for one in claude codex copilot; do has "other    agent plugin lamp@lamp-market in $one"; done
  has "nothing of its marketplace is there, and that leads to $BED/old-lamp"
  rm "$BED/tools/copilot"
  dock up Attic
  has "waits    tape-press: On Attic claude has a marketplace lamp-market already"
  dock plan Attic
  typed up Attic $(signs)
  has "works    tape-press"
  swap Computers/Attic.json '"tape-press": {}' ''
  dock up Attic
  has "gave claude the marketplace lamp-market back"
  for one in claude codex; do
    is "$(cat "$BED/attic/.tools/$one.markets")" "lamp-market	$BED/old-lamp" "the marketplace of $one"
    is "$(cat "$BED/attic/.tools/$one")" "" "the plugins of $one"
  done
}

a_changed_file_of_ours_can_be_written_anew_with_a_yes() { # case
  tapes
  dock up Attic
  echo 'Say the day.' > "$BED/attic/.claude/rules/tape.md"
  dock plan Attic
  has "  again    tape-names: not all of it stands here as it was written"
  typed up Attic $(signs)
  has "works    tape-names"
  is "$(cat "$BED/attic/.claude/rules/tape.md")" "Say the year." "the file"
  dock plan Attic
  has "stays    tape-names"
  # What stood there first comes back, and what a later yes replaces is only kept.
  echo 'Say the hour.' > "$BED/attic/.claude/rules/tape.md"
  dock plan Attic
  has "what stood here before Loading Dock comes back, and not this"
  typed up Attic $(signs)
  is "$(cat "$BED/attic/.oma/loading-dock/data/tape-names/before/kept/2/what")" "Say the hour." "what is kept"
  # Somebody has changed it again, so theirs stays, and the first one is laid beside the data.
  echo 'Say the minute.' > "$BED/attic/.claude/rules/tape.md"
  swap Computers/Attic.json '"tape-names": {}' ''
  dock up Attic
  has "What stood there before lies in ~/.oma/tape-names/data/before"
  is "$(cat "$BED/attic/.claude/rules/tape.md")" "Say the minute." "the file of somebody"
  is "$(cat "$BED/attic/.oma/tape-names/data/before$BED/attic/.claude/rules/tape.md")" "Say the day." "the first one"
}

a_newer_script_puts_back_what_it_no_longer_replaces() { # case
  tapes
  echo 'Say the month.' | put "$BED/attic/.claude/rules/tape.md"
  dock plan Attic
  typed up Attic $(signs)
  has "works    tape-names"
  swap Plugins/tape-names/linux.sh 'lay [^;]*; ' ''
  typed up Attic
  has "no plan has shown what stands above with *"
  dock plan Attic
  has "* goes     ~/.claude/rules/tape.md, which is no longer part of tape-names. What stood there before comes back"
  typed up Attic
  has "works    tape-names"
  is "$(cat "$BED/attic/.claude/rules/tape.md")" "Say the month." "the file"
}

what_was_taken_over_stays_when_no_plan_could_show_that_it_goes() { # case
  tapes
  old_tapes
  dock up Attic
  has "works    tape-names"
  # A look of this one does not come to its end, and "up" does.
  echo 'up() { [ -z "$LOOK" ] || exit 1; }' > Plugins/tape-names/linux.sh
  dock up Attic
  has "kept ~/.claude/rules/tape.md, which it no longer makes. It stood here before Loading Dock, and no plan has shown that it goes"
  has "kept skill ~/.claude/skills/tape-names, which"
  has "works    tape-names"
  there "$BED/attic/.claude/rules/tape.md"
  there "$BED/attic/.codex/skills/tape-names/SKILL.md"
  # One that can tell asks, and only then it goes.
  echo 'up() { :; }' > Plugins/tape-names/linux.sh
  dock plan Attic
  has "* goes     ~/.claude/rules/tape.md, which stood here before Loading Dock"
  typed up Attic
  gone "$BED/attic/.claude/rules/tape.md"
  gone "$BED/attic/.codex/skills/tape-names"
  dock plan Attic
  hasnt "again"
}

a_change_before_a_cut_still_starts_a_service_that_was_taken_over_again() { # case
  old_press
  swap Plugins/tape-press/linux.sh '  service' '  lay "$PLUGIN/ink" .config/ink; if [ -f "$HOME/cut" ]; then exit 1; fi; service'
  echo black > Plugins/tape-press/ink
  : > "$BED/attic/cut"
  dock up Attic
  has "wrote ~/.config/ink"
  hasnt "started"
  rm "$BED/attic/cut"
  dock up Attic
  has "started tape-press"
  has "works    tape-press"
  dock up Attic
  hasnt "started"
}

a_name_with_a_dot_in_it_is_one_name_of_a_field() { # case
  tapes
  echo "up() { fields .config/tape.json 'models.\"x-5.6\".effort' '\"high\"'; codex_fields 'reels.\"x-5.6\".size' 7; }" > Plugins/tape-names/linux.sh
  echo '{ "models": { "x-5": 1, "x-5.6": { "effort": "low" } } }' | put "$BED/attic/.config/tape.json"
  dock plan Attic
  has 'other    field models."x-5.6".effort in ~/.config/tape.json  ['
  typed up Attic $(signs)
  has "works    tape-names"
  is "$(tr -d ' \n' < "$BED/attic/.config/tape.json")" '{"models":{"x-5":1,"x-5.6":{"effort":"high"}}}' "the file"
  is "$(tr -d ' \n' < "$BED/attic/.codex/config.toml")" '{"reels":{"x-5.6":{"size":7}}}' "the config of Codex"
  dock check Attic
  has "works    tape-names"
  swap Computers/Attic.json '"tape-names": {}' ''
  dock up Attic
  is "$(tr -d ' \n' < "$BED/attic/.config/tape.json")" '{"models":{"x-5":1,"x-5.6":{"effort":"low"}}}' "the file after it went"
  gone "$BED/attic/.codex/config.toml"
}

a_service_of_a_mac_makes_way_and_comes_back() { # case
  press
  swap Computers/Attic.json linux macos
  echo '. "$PLUGIN/linux.sh"' > Plugins/tape-press/mac.sh
  unit=$BED/attic/Library/LaunchAgents/tape-press.plist
  printf '<plist><dict><key>Label</key>\n  <string>tape-press</string></dict></plist>\n' | put "$unit"
  put "$BED/attic/.tools/running/tape-press" </dev/null
  cp "$unit" "$BED/unit"
  dock plan Attic
  typed up Attic $(signs)
  has "works    tape-press"
  swap Computers/Attic.json '"tape-press": {}' ''
  dock up Attic
  has "started tape-press again as it was"
  same "$(cat "$BED/unit")" "$(cat "$unit")" "the unit"
  # Under another name the old one would run on beside ours.
  swap "$unit" '<string>tape-press' '<string>old-press'
  swap Computers/Attic.json 'plugins": {  }' 'plugins": { "tape-press": {} }'
  dock plan Attic
  has "it is a service of another name"
  is "$(signs)" "" "the signs"
}

# --- the way back when something goes wrong ---------------------------------------------------------------------------

everything_goes() { swap Computers/Attic.json '"plugins": {.*}' '"plugins": {} }'; }
scripts_make_nothing() { for one in Plugins/tape-*/linux.sh; do echo 'up() { :; }' > "$one"; done; }

# Lets the power go at each moment of the "up" that puts things back. $1 sets attic up, $2 is the change behind the yes.
cuts_back() {
  moments before_a_way_back one_cut_back 16 "$1" "$2"
}

before_a_way_back() {
  one_agent
  $1
  before=$(runs_and_opens)
  typed plan Attic
  typed up Attic $(signs)
  hasnt "waits "
  $2
  typed plan Attic
}

runs_and_opens() { (cd "$BED/attic/.tools" && ls running 2>/dev/null; cat doors claude claude.markets 2>/dev/null); stands | grep -v '^-\| \./\.oma/'; }

one_cut_back() {
  export CUT=$1
  typed up Attic
  unset CUT
  [ $ended != 0 ] || : > "$all/whole-$1"
  dock up Attic
  is "$ended" 0 "the end of up after a cut at $1"
  same "$before" "$(runs_and_opens)" "after a cut at $1 not all is back"
  gone "$BED/attic/.oma/tape-names/data"
  gone "$BED/attic/.oma/tape-desk/data"
}

a_cut_while_a_service_a_port_and_an_agent_plugin_come_back_is_mended() { # case
  cuts_back other_press_all everything_goes
}

a_cut_while_files_come_back_is_mended() { # case
  cuts_back other_tapes everything_goes
}

a_cut_while_a_newer_script_gives_back_is_mended() { # case
  cuts_back other_press_all scripts_make_nothing
}

a_plugin_that_was_cut_while_it_went_can_come_again() { # case
  other_press_all
  dock plan Attic
  typed up Attic $(signs)
  cp Computers/Attic.json "$BED/card"
  everything_goes
  # As far as a cut behind "off" leaves it.
  noted=$BED/attic/.oma/loading-dock/data/tape-press
  : > "$noted/gone"
  for one in taken folders as-it-ran owes; do echo old > "$noted/$one"; done
  cp "$BED/card" Computers/Attic.json
  dock plan Attic
  hasnt "stays    tape-press"
  dock up Attic
  has "works    tape-press"
  for one in taken folders as-it-ran owes; do ! grep -qsx old "$noted/$one" || wrong "$one of the old one still counts"; done
}

# There is room on attic for all that Loading Dock brings, and none for the long files of the person.
limited() {
  export ROOM=204800
  typed "$@"
  unset ROOM
}

long_text() { awk 'BEGIN { for (i = 0; i < 9000; i++) print "Say the month, and then number " i "." }'; }

# What a maker gives away on git, with a long past, and each program that takes it.
lamp_with_a_past() {
  press
  swap Plugins/tape-press/linux.sh 'service.*' ''
  swap Plugins/tape-press/linux.sh 'door.*' ''
  echo second > "$BED/lamp/lamp.sh"
  newer=$(commit_lamp)
  program=$BED/attic/.oma/tape-press/program
  codex=$BED/attic/.codex/plugins/cache/lamp-market/lamp/1.0
  kept=$BED/attic/.oma/loading-dock/cache/git
}

what_comes_from_git_comes_without_its_history() { # case
  lamp_with_a_past
  # Where nothing of Loading Dock stands yet, a look leaves nothing.
  dock plan Attic
  gone "$BED/attic/.oma"
  # Somebody's own backups beside it.
  for one in old new; do echo mine | put "$program.$one/notes"; done
  dock up Attic
  has "works    tape-press"
  is "$(cat "$program.old/notes" "$program.new/notes" | paste -s -d ' ' -)" "mine mine" "the backups of the person"
  gone "$program/.git"
  gone "$codex/.git"
  is "$(cat "$codex/lamp.sh")" first "what Codex has"
  is "$(sed -n 1p "$program.commit")" "$first" "the commit that stands"
  gone "$kept"
  # One that comes is brought once, for all of plan, takes and up.
  swap Plugins/tape-press/linux.sh "$first" "$newer"
  typed plan Attic
  is "$(ls "$kept")" "$newer" "what is kept"
  gone "$kept/$newer/tree/.git"
  is "$(cat "$program/lamp.sh")" first "what stands after a plan"
  mv "$BED/lamp" "$BED/lamp-away"
  typed plan Attic
  hasnt "git would bring"
  typed takes Attic
  typed up Attic
  has "works    tape-press"
  is "$(cat "$program/lamp.sh" "$codex/lamp.sh")" "second
second" "the new version without the address"
  gone "$kept"
  mv "$BED/lamp-away" "$BED/lamp"
  # One that no card names any more goes with the next plan.
  swap Plugins/tape-press/linux.sh "$newer" "$first"
  typed plan Attic
  there "$kept/$first"
  swap Plugins/tape-press/linux.sh "$first" "$newer"
  typed plan Attic
  gone "$kept/$first"
  # What was made beside the files of the maker goes on with the next version, and what the maker dropped does not.
  echo made | put "$program/made/by us"
  git -C "$BED/lamp" mv lamp.sh light.sh
  third=$(commit_lamp)
  swap Plugins/tape-press/linux.sh "$newer" "$third"
  dock up Attic
  is "$(cat "$program/made/by us" "$program/light.sh")" "made
second" "what lies in the program"
  gone "$program/lamp.sh"
  everything_goes
  dock up Attic
  gone "$program.commit"
  gone "$BED/attic/.oma/tape-press"
}

# Gives attic what an older Loading Dock left: the whole repository, and the same in the folder of Codex.
older_lamp() {
  git clone -q "$BED/lamp" "$BED/clone"
  git -C "$BED/clone" checkout -q --detach "$first"
  echo "$first" > "$BED/clone/.git/loading-dock"
  mv "$BED/clone/.git" "$program/.git"
  cp -R "$program/.git" "$codex/.git"
  rm "$program.commit"
}

a_history_that_an_older_loading_dock_brought_goes() { # case
  lamp_with_a_past
  dock up Attic
  older_lamp
  which=$(ls -id "$codex/lamp.sh" "$program/lamp.sh")
  mv "$BED/lamp" "$BED/lamp-away"
  dock plan Attic
  has "stays    tape-press"
  there "$program/.git"
  dock up Attic
  has "works    tape-press"
  gone "$program/.git"
  gone "$codex/.git"
  is "$(ls -id "$codex/lamp.sh" "$program/lamp.sh")" "$which" "the files after it"
  is "$(sed -n 1p "$program.commit")" "$first" "the commit that stands"
  # The same when a newer version comes at once.
  mv "$BED/lamp-away" "$BED/lamp"
  older_lamp
  swap Plugins/tape-press/linux.sh "$first" "$newer"
  dock up Attic
  has "works    tape-press"
  gone "$program/.git"
  gone "$codex/.git"
  is "$(cat "$codex/lamp.sh")" second "what Codex has"
}

a_version_that_git_does_not_give_alone_comes_all_the_same() { # case
  lamp_with_a_past
  git -C "$BED/lamp" tag v2
  for wanted in "$newer" "$(printf %.8s "$newer")" v2; do
    # An address that gives out nothing but its branches.
    rm "$BED/tools/git"
    printf '#!/bin/sh\ncase " $* " in *" --depth "*) echo "not our ref" >&2; exit 128 ;; esac\nexec "%s" "$@"\n' "$git" > "$BED/tools/git"
    chmod +x "$BED/tools/git"
    swap Plugins/tape-press/linux.sh "fetch.*" "fetch \"$BED/lamp\" $wanted"
    dock up Attic
    has "works    tape-press"
    is "$(cat "$program/lamp.sh")" second "the version $wanted"
    gone "$program/.git"
    # It stands, so nobody asks for it again.
    mv "$BED/lamp" "$BED/lamp-away"
    dock up Attic
    has "works    tape-press"
    mv "$BED/lamp-away" "$BED/lamp"
    swap Plugins/tape-press/linux.sh "fetch.*" "fetch \"$BED/lamp\" $first"
    dock up Attic
    is "$(cat "$program/lamp.sh")" first "the way back from $wanted"
  done
}

a_new_version_that_does_not_come_leaves_the_old_one_at_work() { # case
  lamp_with_a_past
  head -c 400000 /dev/zero > "$BED/lamp/long"
  newer=$(commit_lamp)
  dock up Attic
  swap Plugins/tape-press/linux.sh "$first" "$newer"
  mv "$BED/lamp" "$BED/lamp-away"
  dock up Attic
  hasnt "works    tape-press"
  is "$(cat "$program/lamp.sh" "$codex/lamp.sh")" "first
first" "without a network"
  mv "$BED/lamp-away" "$BED/lamp"
  export ROOM=204800
  typed up Attic
  unset ROOM
  hasnt "works    tape-press"
  is "$(cat "$program/lamp.sh" "$codex/lamp.sh")" "first
first" "with a full disk"
  is "$(ls "$kept" 2>/dev/null)" "" "what a full disk left"
  dock up Attic
  has "works    tape-press"
}

a_cut_while_a_new_version_takes_its_place_is_mended() { # case
  moments before_a_new_version cut_new_version 12
}

before_a_new_version() {
  one_agent
  lamp_with_a_past
  dock up Attic
  echo made > "$program/made"
  # What an older one left has more steps.
  codex=$BED/codex
  mkdir "$codex"
  older_lamp
  swap Plugins/tape-press/linux.sh "$first" "$newer"
  typed plan Attic
}

cut_new_version() {
  export CUT=$1
  typed up Attic
  unset CUT
  [ $ended != 0 ] || : > "$all/whole-$1"
  # At each moment one of the two lies there whole.
  whole=$program
  [ -d "$whole" ] || whole=$program.loading-dock-old
  case $(cat "$whole/lamp.sh") in first | second) ;; *) wrong "after a cut at $1 no version is whole" ;; esac
  dock up Attic
  has "works    tape-press"
  is "$(cat "$program/lamp.sh" "$program/made")" "second
made" "the program after a cut at $1"
  is "$(cd "$program/.." && ls -d program* | paste -s -d ' ' -)" "program program.commit" "what lies beside it after a cut at $1"
  gone "$program/.git"
}

what_cannot_be_kept_whole_is_not_replaced() { # case
  tapes
  long_text | put "$BED/attic/.claude/rules/tape.md"
  before=$(cksum < "$BED/attic/.claude/rules/tape.md")
  dock plan Attic
  given=$(signs)
  limited up Attic $given
  has "~/.claude/rules/tape.md could not be kept, so nothing was put in its place"
  is "$(cksum < "$BED/attic/.claude/rules/tape.md")" "$before" "the file of the person"
  dock plan Attic
  typed up Attic $(signs)
  has "works    tape-names"
  # Nor does the only copy go when it cannot be put back.
  everything_goes
  dock plan Attic
  limited up Attic
  has "could not put ~/.claude/rules/tape.md back"
  has "broken   tape-names: it had to go, and is not taken off whole"
  dock up Attic
  has "tape-names: gone"
  is "$(cksum < "$BED/attic/.claude/rules/tape.md")" "$before" "the file that came back"
}

a_settings_file_that_cannot_be_written_whole_stays_as_it_is() { # case
  tapes
  echo 'up() { fields .config/tape.json sound.level 4; block .profile "export TAPE=1"; }' > Plugins/tape-names/linux.sh
  { printf '{ "sound": { "last": 1 }, "long": "'; long_text | tr -d '\n'; echo '" }'; } | put "$BED/attic/.config/tape.json"
  long_text | sed 's/^/# /' > "$BED/attic/.profile"
  before=$(cat "$BED/attic/.config/tape.json" "$BED/attic/.profile" | cksum)
  dock plan Attic
  limited up Attic
  hasnt "works    tape-names"
  has "could not be written, and stays as it was"
  is "$(cat "$BED/attic/.config/tape.json" "$BED/attic/.profile" | cksum)" "$before" "the files of the person"
  is "$(find "$BED/attic" -name '*.new' -size +1)" "" "half a file"
}

a_skill_comes_back_after_one_of_ours_with_folders_in_it() { # case
  tapes
  echo 'Deep.' | put Plugins/tape-names/tape-names/more/deep/one.md
  echo 'Other.' | put "$BED/attic/.claude/skills/tape-names/SKILL.md"
  dock plan Attic
  typed up Attic $(signs)
  there "$BED/attic/.claude/skills/tape-names/more/deep/one.md"
  everything_goes
  dock up Attic
  has "put ~/.claude/skills/tape-names back as it was before"
  is "$(cd "$BED/attic" && find .claude/skills/tape-names | sort | paste -s -d ' ' -)" ".claude/skills/tape-names .claude/skills/tape-names/SKILL.md" "the skill"
  is "$(cat "$BED/attic/.claude/skills/tape-names/SKILL.md")" "Other." "what the skill says"
}

the_old_value_of_what_somebody_changed_later_lies_with_the_data() { # case
  other_tapes
  swap Plugins/tape-desk/linux.sh 'sound.level "$level"' 'sound.level "$level" upload.word 5'
  echo '{ "sound": { "level": 7 }, "upload": { "word": "velvet" } }' > "$BED/attic/.config/tape.json"
  dock plan Attic
  typed up Attic $(signs)
  has "works    tape-names, tape-desk"
  swap "$BED/attic/.config/tape.json" '"word": 5' '"word": 6'
  swap "$BED/attic/.profile" TAPE=1 TAPE=3
  everything_goes
  dock up Attic
  has "What it was before lies in ~/.oma/tape-desk/data/before/fields"
  has "What the block was before lies in ~/.oma/tape-desk/data/before/blocks"
  hasnt velvet
  is "$(cat "$BED/attic/.oma/tape-desk/data/before/fields$BED/attic/.config/tape.json/upload.word")" '"velvet"' "the old value"
  is "$(grep -c TAPE=0 "$BED/attic/.oma/tape-desk/data/before/blocks$BED/attic/.profile")" 1 "the old block"
  is "$(find "$BED/attic/.oma/tape-desk/data/before" -type f -perm -040)" "" "what others may read"
  is "$(grep -c TAPE=3 "$BED/attic/.profile")" 1 "the block of somebody"
}

an_agent_plugin_that_somebody_chose_later_stays() { # case
  other_press_all
  dock plan Attic
  typed up Attic $(signs)
  cp -R "$BED/lamp" "$BED/third-lamp"
  HOME=$BED/attic claude plugin marketplace add "$BED/third-lamp"
  everything_goes
  dock up Attic
  has "left lamp in claude, because its marketplace leads to $BED/third-lamp now"
  has "The one before came from the marketplace lamp-market in $BED/old-lamp"
  has "tape-press: gone"
  is "$(cat "$BED/attic/.tools/claude")" "lamp@lamp-market" "the plugin"
  is "$(cat "$BED/attic/.tools/claude.markets")" "lamp-market	$BED/third-lamp" "the marketplace"
}

a_running_conversation_finds_the_folder_that_it_was_told_of() { # case
  old_press
  echo old > "$BED/attic/note"
  told=$BED/attic/.codex/plugins/cache/lamp-market/lamp
  copilot=$BED/attic/.copilot/installed-plugins/lamp-market/lamp
  echo 2.0 > "$BED/version"
  dock up Attic
  has "works    tape-press"
  is "$(cat "$told/1.0/lamp.sh" "$copilot/lamp.sh")" "first
first" "the folders after the taking over"
  is "$(cat "$BED/attic/.tools/copilot.markets")" "lamp-market	$BED/attic/.oma/tape-press/program" "the marketplace of Copilot"
  # A newer version of ours.
  echo second > "$BED/lamp/lamp.sh"
  newer=$(commit_lamp)
  swap Plugins/tape-press/linux.sh "$first" "$newer"
  echo 3.0 > "$BED/version"
  dock up Attic
  has "works    tape-press"
  is "$(cat "$told/1.0/lamp.sh" "$told/2.0/lamp.sh" "$told/3.0/lamp.sh")" "first
first
second" "the folders after a newer version"
  # Back at an old version and away from it again: its path is told of anew, and has one line.
  swap Plugins/tape-press/linux.sh "$newer" "$first"
  echo 2.0 > "$BED/version"
  dock up Attic
  swap Plugins/tape-press/linux.sh "$first" "$newer"
  echo 3.0 > "$BED/version"
  dock up Attic
  is "$(cut -f 5 "$BED/attic/.oma/loading-dock/told/list" | sort | uniq -d)" "" "paths with two lines"
  there "$told/2.0/lamp.sh"
  # They go after 7 days, unless a conversation is older than that.
  list=$BED/attic/.oma/loading-dock/told/list
  awk -F '\t' -v OFS='\t' '{ $1 -= 8 * 86400; print }' "$list" > "$BED/list" && cp "$BED/list" "$list"
  echo '9-01:02:03 node /opt/bin/codex app-server' > "$BED/processes"
  dock up Attic
  there "$told/1.0/lamp.sh"
  echo '7-01:02:03 node /opt/bin/codex app-server' > "$BED/processes"
  dock up Attic
  has "works    tape-press"
  gone "$told/1.0"
  gone "$told/2.0"
  there "$told/3.0/lamp.sh"
  gone "$BED/attic/.oma/loading-dock/told"
}

copilot_lets_go_of_ours_and_gets_its_own_back() { # case
  old_press
  rm "$BED/tools/copilot" "$BED/tools/codex"
  mv "$BED/tools/claude" "$BED/tools/copilot"
  echo old | tee "$BED/old-lamp/lamp.sh" > "$BED/attic/.copilot/installed-plugins/lamp-market/lamp/lamp.sh"
  dock plan Attic
  typed up Attic $(signs)
  has "works    tape-press"
  is "$(cat "$BED/attic/.tools/copilot.markets")" "lamp-market	$BED/attic/.oma/tape-press/program" "the marketplace of ours"
  everything_goes
  dock up Attic
  has "gave copilot its own lamp back"
  is "$(cat "$BED/attic/.tools/copilot.markets")" "lamp-market	$BED/old-lamp" "the marketplace that came back"
  is "$(cat "$BED/attic/.copilot/installed-plugins/lamp-market/lamp/lamp.sh")" old "the plugin that came back"
}

one_that_is_switched_off_does_not_hide_another_of_its_marketplace() { # case
  old_press
  rm "$BED/tools/copilot" "$BED/tools/codex"
  mv "$BED/tools/claude" "$BED/tools/copilot"
  cat > "$BED/attic/.copilot/settings.json" <<END
{ "extraKnownMarketplaces": { "lamp-market": { "source": { "source": "directory", "path": "$BED/old-lamp" } } },
  "enabledPlugins": { "lamp@lamp-market": false, "shade@lamp-market": true } }
END
  dock plan Attic
  has "its marketplace has brought shade too"
  hasnt "it is switched off"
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

mail_room_that_somebody_renewed_by_hand_is_not_put_back() { # case
  fleet
  mail_room
  HOME=$BED/desk sh "$BED/mail/install/up" laptop
  dock up Desk
  echo second > "$BED/mail/src/main.ts"
  git -C "$BED/mail" -c user.name=Maker -c user.email=maker@example.org commit -q -a -m second
  HOME=$BED/desk sh "$BED/mail/install/up" laptop
  dock up Desk
  dock up Desk
  is "$(cat "$BED/desk/.oma/mail-room/program/src/main.ts")" second "the program"
  has "Write that version for mail-room: $(git -C "$BED/mail" rev-parse HEAD)"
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

mail_room_by_hand_starts_again_on_the_node_that_comes() { # case
  fleet
  mail_room
  HOME=$BED/desk sh "$BED/mail/install/up" laptop
  echo '{ "hosts": [ { "name": "Attic", "ssh": "attic" } ], "box": "~/Box" }' | put "$BED/desk/.oma/mail-room/config/laptop.json"
  HOME=$BED/desk sh "$BED/mail/install/up" laptop
  dock up Desk
  is "$(installs mail-room)" 2 "how often it was started while the node of the person stays"
  rm "$BED/tools/node"
  node_to_come
  dock plan Desk
  has "a new start of Mail Room on the node of Loading Dock"
  has "A sign-in that is open then has to be started again"
  dock up Desk
  is "$(installs mail-room)" 3 "how often it was started"
  ours_in .config/systemd/user/mail-room.service
  dock up Desk
  is "$(installs mail-room)" 3 "how often it was started after that"
}

another_node_is_read_from_the_service_of_a_mac_too() { # case
  printf '#!/bin/sh\necho v24.0.0\n' > "$BED/node"
  mkdir -p "$BED/oma/bin"
  printf '#!/bin/sh\ncase $1 in -p) echo /ours/bin/node ;; *) echo v24.0.0 ;; esac\n# %s\n' "$BED/oma/node/program/bin/node" > "$BED/oma/bin/node"
  chmod +x "$BED/oma/bin/node"
  printf '<key>PATH</key><string>/a/bin/node</string></dict>\n    <string>/theirs/bin/node</string><string>/x.ts</string>\n' > "$BED/theirs"
  printf '    <string>/ours/bin/node</string><string>/x.ts</string>\n' > "$BED/mine"
  said=$(OMA=$BED/oma LOOK=; . "$here/helpers/both.sh"; for one in theirs mine; do ! names_other_node "$BED/$one" || echo $one; done)
  is "$said" theirs "which of the two starts another node"
}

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

# Another tool has laid Concierge into our folder at the commit on the card: program, packages, a browser that runs, a profile
# with a sign-in, settings with hosts, a link as its command and a service "quill-concierge". $1 is the system.
concierge_of_another_tool() {
  fleet "${1:-linux}"
  concierge_maker
  chmod +x "$BED/concierge/bin/concierge.mjs"
  echo node_modules/ > "$BED/concierge/.gitignore"
  echo "Ask concierge" > "$BED/concierge/plugin/skill.md"
  concierge_is 0.5.0 ""
  printf '#!/bin/sh\n' > "$BED/tools/xcode-select"
  chmod +x "$BED/tools/xcode-select"
  place=$BED/desk/.oma/concierge
  config=$place/config/config.json
  tools=$BED/desk/.tools
  attic='"Attic": {"ssh": "attic", "profiles": ["garden"]}'
  booth='"Booth": {"ssh": "booth", "profiles": ["garden"]}'
  both='"Attic=attic: garden", "Booth=booth: garden"'
  limit='{"scripts": {"new-tools": ["days"]}}'
  limited="${booth%\}}, \"may\": $limit}"
  # The sh of a Mac opens braces in a text with quotes inside "$(...)", so this one is put together here.
  settled="{\"language\":\"pl\",\"computers\":{$attic,$limited}}"
  may_card "$both" "$(as_text "Booth=$limit")"
  mkdir -p "$place" "$tools/running"
  lay_program HEAD
  mkdir -p "$place/program/node_modules/playwright-core" "$place/program/browsers/chromium-1/chrome-linux64" "$place/data/local/profiles/garden"
  : > "$place/program/node_modules/playwright-core/cli.js"
  echo '#!/bin/sh' > "$place/program/browsers/chromium-1/chrome-linux64/chrome"
  chmod +x "$place/program/browsers/chromium-1/chrome-linux64/chrome"
  echo signed-in > "$place/data/local/profiles/garden/Cookies"
  echo theirs | put "$place/cache/of-the-tool"
  echo "{ \"language\": \"pl\", \"computers\": {$attic, $limited} }" | put "$config"
  mkdir -p "$BED/desk/.local/bin"
  ln -s "$place/program/bin/concierge.mjs" "$BED/desk/.local/bin/concierge"
  if [ "$SYSTEM" = macos ]; then
    # On a real Mac the node of Homebrew comes before the invented tools.
    cp "$BED/tools/node" "$BED/desk/.local/bin/node"
    their_unit=$BED/desk/Library/LaunchAgents/quill-concierge.plist
    our_unit=$BED/desk/Library/LaunchAgents/concierge.plist
    # Its service starts a program of its own, which starts node on the file itself. Another one looks now and then, by itself.
    their_way="$BED/desk/.local/bin/quill $BED/desk/.nvm/versions/node/v24.1.0/bin/node $place/program/bin/concierge.mjs"
    unit_of quill-concierge "$their_way" serve | put "$their_unit"
    unit_of quill-watch "$BED/desk/.local/bin/caretaker run quill-watch 5m -- node $BED/desk/garden/watch.mjs" | put "$BED/desk/Library/LaunchAgents/quill-watch.plist"
  else
    their_unit=$BED/desk/.config/systemd/user/quill-concierge.service
    our_unit=$BED/desk/.config/systemd/user/concierge.service
    unit_of quill-concierge %h/.local/bin/concierge serve | put "$their_unit"
    unit_of quill-fetch %h/.local/bin/concierge run garden new-tools | put "$BED/desk/.config/systemd/user/quill-fetch.service"
  fi
  : > "$tools/running/quill-concierge"
  echo 4712 > "$tools/quill-concierge.number"
  put "$BED/processes" <<END
4711 $place/program/browsers/chromium-1/chrome-linux64/chrome --user-data-dir=$place/data/local/profiles/garden
4712 node $BED/desk/.local/bin/concierge serve
END
  [ "$SYSTEM" = macos ] || return 0
  # The first number is that of its own program, and the browser has a group for itself.
  echo 4700 > "$tools/quill-concierge.number"
  sed '/^4712/d' "$BED/processes" > "$BED/processes.new"
  printf '4700 %s serve\n4712 %s serve\n' "$their_way" "${their_way#* }" >> "$BED/processes.new"
  mv "$BED/processes.new" "$BED/processes"
  echo "4712 4700" > "$BED/parents"
  printf '4700 4700\n4711 4711\n4712 4700\n' > "$BED/groups"
}

# The file of a service that types these words.
unit_of() { # its name, the words
  name=$1
  shift
  if [ "$SYSTEM" != macos ]; then
    printf '[Service]\nEnvironment="PATH=/usr/bin:/bin" GARDEN_KEY=rosemary\nExecStart=%s\n' "$*"
    return
  fi
  cat <<END
<plist version="1.0"><dict>
  <key>Label</key> <string>$name</string>
  <key>EnvironmentVariables</key> <dict> <key>PATH</key> <string>/usr/bin:/bin</string> <key>GARDEN_KEY</key> <string>rosemary</string> </dict>
  <key>ProgramArguments</key>
  <array>
$(printf '%s\n' $* | sed 's|.*|    <string>&</string>|')
  </array>
  <key>RunAtLoad</key>
  <true/>
  <key>KeepAlive</key>
  <true/>
  <key>AbandonProcessGroup</key>
  <true/>
</dict></plist>
END
}

# The other tool gave Claude Code and Codex the agent plugin too, out of the public repository and not out of a folder.
agents_have_it() {
  for one in claude codex; do
    HOME=$BED/desk $one plugin marketplace add "$BED/concierge"
    HOME=$BED/desk $one plugin install concierge@concierge-marketplace
  done > /dev/null
  swap "$BED/desk/.claude/plugins/known_marketplaces.json" '{ "source": "directory", "path": "[^"]*" }' '{ "source": "github", "repo": "krzysztofdudek/Concierge" }'
  swap "$BED/desk/.codex/config.toml" '^source = .*' 'source = "https://github.com/krzysztofdudek/Concierge.git"'
  swap "$BED/desk/.codex/config.toml" '^source_type = .*' 'source_type = "git"'
}

# The signs of what is other. The node that these tests invent has one that nobody means.
their_signs() { printf '%s\n' "$said" | sed -n 's/^ *other .*  \[\([0-9a-f]\{6\}\)\]$/\1/p'; }

lay_program() { # commit
  rm -rf "$place/program"
  git clone -q "$BED/concierge" "$place/program" 2> /dev/null
  git -C "$place/program" checkout -q "$(git -C "$BED/concierge" rev-parse "$1")" 2> /dev/null
}

# As an "up" from before left it that counted this Concierge as the person's own.
counted_as_theirs() { # what its script had more
  mv "$BED/desk/.local/bin/concierge" "$BED/link"
  printf '#!/bin/sh\necho "concierge 0.5.0 works"\n' > "$BED/desk/.local/bin/concierge"
  chmod +x "$BED/desk/.local/bin/concierge"
  dock up Desk
  rm "$BED/desk/.local/bin/concierge"
  mv "$BED/link" "$BED/desk/.local/bin/concierge"
  there "$BED/desk/.oma/loading-dock/data/concierge/theirs"
  is "$(cat "$BED/desk/.oma/loading-dock/data/concierge/made")" "" "the list of before"
  [ -z "${1:-}" ] || echo "$1" >> "$BED/desk/.oma/loading-dock/data/concierge/plugin/linux.sh"
}

# Which files lie there, and what is in them.
as_it_lies() { (cd "$place" && find program data -name .git -prune -o ! -name serves -exec ls -id {} + | sort -k 2; find program data -name .git -prune -o -type f -exec cksum {} + | sort -k 3); }

taken_over_on() { # system, what the script of before had more
  concierge_of_another_tool "$1"
  agents_have_it
  counted_as_theirs "$2"
  lies=$(as_it_lies)
  before=$(all_of desk)
  typed plan Desk
  same "$before" "$(all_of desk)" "a look changed something"
  has "same     ~/.oma/concierge/program, ~/.oma/concierge/config/config.json"
  has "field computers in ~/.oma/concierge/config/config.json"
  has "other    command ~/.local/bin/concierge  ["
  has "other    service quill-concierge  ["
  has "when ours does not start, the old one is laid back and started"
  has "it sets GARDEN_KEY for itself, and ours would not"
  has "A browser that runs goes on with its sign-ins"
  [ "$1" = macos ] || has "no change to what else calls concierge and goes on: the service quill-fetch"
  has "Booth may ask nothing until"
  hasnt rosemary
  hasnt "which stays)"
  has "waits    Before this up, stop the other tool on Desk from laying Concierge"
  has "agent plugin concierge@concierge-marketplace in claude, agent plugin concierge@concierge-marketplace in codex"
  has "the history in ~/.oma/concierge/program/.git goes"
  given=$(their_signs)
  is "$(printf '%s\n' "$given" | grep -c .)" 2 "the signs"
  if [ "$1" = macos ]; then
    # A browser in the group of the serve ends with it, unless the file says otherwise with true, not with false.
    hasnt quill-watch
    watch=$(ls -l "$BED/desk/Library/LaunchAgents/quill-watch.plist")
    cp "$their_unit" "$BED/unit"
    cp "$BED/groups" "$BED/groups.before"
    swap "$BED/groups" '4711 .*' '4711 4700'
    typed plan Desk
    hasnt "the browser 4711"
    swap "$their_unit" 'AbandonProcessGroup' 'AbandonAll'
    typed plan Desk
    has "other    the browser 4711"
    awk '/AbandonAll/ { sub(/All/, "ProcessGroup"); print; getline; sub(/true/, "false") } { print }' "$their_unit" > "$BED/mended"
    cp "$BED/mended" "$their_unit"
    typed plan Desk
    has "other    the browser 4711"
    cp "$BED/unit" "$their_unit"
    mv "$BED/groups.before" "$BED/groups"
  fi
  # A link to our command, a script of the shell, breaks whoever hands it to node: the serve, and the one that goes on.
  command=$BED/desk/.local/bin/concierge
  for called in quill-concierge quill-fetch; do
    one=$(dirname "$their_unit")/$called.${their_unit##*.}
    words=serve
    [ $called = quill-concierge ] || words="run garden new-tools"
    [ ! -f "$one" ] || cp "$one" "$BED/unit"
    for lead in "$BED/tools/node" "$BED/tools/node --no-warnings"; do
      unit_of $called "$lead" "$command" "$words" > "$one"
      typed plan Desk
      has "other    node in the service $called"
      has "It has to call the command itself, or ~/.oma/concierge/program/bin/concierge.mjs behind node"
    done
    typed up Desk $(their_signs)
    has "waits    concierge: On Desk the service $called starts Concierge with node"
    there "$tools/running/quill-concierge"
    same "$lies" "$(as_it_lies)" "it began before that service was mended"
    for lead in "" "$BED/tools/node"; do
      unit_of $called $lead "$([ -z "$lead" ] && echo "$command" || echo "$place/program/bin/concierge.mjs")" "$words" > "$one"
      typed plan Desk
      hasnt "node in the service"
      [ $called = quill-concierge ] || has "no change to what else calls concierge and goes on: the service quill-fetch"
    done
    if [ -f "$BED/unit" ]; then mv "$BED/unit" "$one"; else rm "$one"; fi
  done
  typed up Desk
  has "waits    concierge: On Desk"
  there "$tools/running/quill-concierge"
  same "$lies" "$(as_it_lies)" "an up without the signs changed something"
  typed plan Desk
  typed up Desk $given
  is "$ended" 0 "the end of up"
  has "works    basics, node, concierge"
  same "$lies" "$(as_it_lies)" "what lay there was written anew"
  is "$(tr -d ' \n' < "$config")" "$(printf '%s' "$settled" | tr -d ' ')" "the settings"
  gone "$tools/running/quill-concierge"
  gone "$their_unit"
  there "$tools/running/concierge"
  there "$our_unit"
  is "$(readlink "$BED/desk/.local/bin/concierge")" "$BED/desk/.oma/bin/concierge" "the link in the place of the command"
  [ "$1" != macos ] || same "$watch" "$(ls -l "$BED/desk/Library/LaunchAgents/quill-watch.plist")" "the service that only looks"
  for one in claude codex; do
    is "$(cat "$tools/$one.markets")" "concierge-marketplace	$place/cache/plugin" "the marketplace of $one"
    there "$tools/$one"
  done
  for one in moving moving.away theirs; do gone "$BED/desk/.oma/loading-dock/data/concierge/$one"; done
  cp "$BED/processes" "$BED/processes.before"
  : > "$BED/processes"
  before=$(all_of desk)
  dock up Desk
  has "works    basics, node, concierge"
  same "$before" "$(all_of desk)" "the second up changed something"
  typed check Desk
  has "works    basics, node, concierge"
  hasnt "installed by hand"
  echo '{ "plugins": {} }' > Sets/Everyday.json
  typed plan Desk
  has "~/.oma/concierge/program"
  has "What stood there before does not come back: command ~/.local/bin/concierge, service quill-concierge"
  hasnt "closes the browser"
  sed '/ serve$/d' "$BED/processes.before" > "$BED/processes"
  typed plan Desk
  has "* means    concierge: closes the browser that runs. A sign-in that lasts only as long as the browser is lost"
  dock up Desk
  has "closed the browser of garden"
  has "concierge: gone. Its data stays"
  gone "$their_unit"
  gone "$our_unit"
  gone "$place/program"
  [ ! -L "$BED/desk/.local/bin/concierge" ] || wrong "the link is still there"
  is "$(cat "$place/data/local/profiles/garden/Cookies")" signed-in "the sign-in"
}

a_concierge_of_another_tool_is_taken_over_as_it_lies() { # case
  taken_over_on linux "# an older script"
}

a_concierge_of_another_tool_is_taken_over_on_a_mac() { # case
  taken_over_on macos "# an older script"
}

# One of another commit, or one that somebody changed, is no reason to stop: a sign lets ours take its place.
other_agent_plugins_of_a_concierge_of_another_tool_make_way_for_a_sign() { # case
  concierge_of_another_tool macos
  agents_have_it
  for one in claude codex; do echo "Ask nobody" > "$BED/desk/.$one/plugins/cache/concierge-marketplace/concierge/1.0/skill.md"; done
  typed plan Desk
  for one in claude codex; do has "other    agent plugin concierge@concierge-marketplace in $one  ["; done
  has "it does not come back when concierge goes: its marketplace is no folder of this computer"
  is "$(their_signs | grep -c .)" 4 "the signs"
  typed up Desk $(their_signs)
  has "works    basics, node, concierge"
  there "$tools/running/concierge"
  gone "$tools/running/quill-concierge"
  for one in claude codex; do
    is "$(cat "$tools/$one.markets")" "concierge-marketplace	$place/cache/plugin" "the marketplace of $one"
    is "$(cat "$BED/desk/.$one/plugins/cache/concierge-marketplace/concierge/1.0/skill.md")" "Ask concierge" "what $one reads"
  done
}

# Nothing but the mark "theirs" says that it is worth a look: script and settings are those of the card.
a_concierge_that_was_counted_as_theirs_is_looked_at_again() { # case
  taken_over_on linux ""
}

a_concierge_of_another_tool_without_command_and_service_needs_no_sign() { # case
  concierge_of_another_tool
  rm "$BED/desk/.local/bin/concierge" "$their_unit" "$tools/running/quill-concierge" "$tools/quill-concierge.number"
  # A serve that nobody knows would run beside ours.
  typed plan Desk
  has "other    the process 4712"
  dock up Desk
  has "waits    concierge: On Desk the process 4712 runs concierge serve"
  gone "$place/program.commit"
  swap "$BED/processes" '4712 .*' ''
  lies=$(as_it_lies)
  dock up Desk
  has "works    basics, node, concierge"
  same "$lies" "$(as_it_lies)" "what lay there was written anew"
  there "$tools/running/concierge"
  there "$place/cache/of-the-tool"
}

concierge_of_another_tool_waits_where_its_config_differs() { # case
  concierge_of_another_tool
  still_theirs() {
    dock up Desk
    has "waits    concierge: "
    has "$1"
    there "$tools/running/quill-concierge"
    gone "$tools/running/concierge"
    gone "$place/program.commit"
    is "$(cat "$config")" "$2" "the settings"
  }
  # A limited computer that is in without its may, one with another may, and a card that has none.
  text="{\"computers\": {$attic, $booth}}"
  echo "$text" > "$config"
  typed plan Desk
  has "other    field computers in ~/.oma/concierge/config/config.json"
  has "lets Booth in without the may that the card gives"
  has "other    service quill-concierge  ["
  still_theirs "lets Booth in without the may that the card gives" "$text"
  text="{\"computers\": {$attic, ${booth%\}}, \"may\": {\"scripts\": {}}}}}"
  echo "$text" > "$config"
  still_theirs "says with may what Booth may ask" "$text"
  text="{\"computers\": {$attic, $limited}}"
  echo "$text" > "$config"
  may_card "$both"
  still_theirs "says with may what Booth may ask" "$text"
  may_card ""
  still_theirs "names who may use the browser" "$text"
  text='{"browser": "elsewhere"}'
  echo "$text" > "$config"
  still_theirs "the field browser" "$text"
  text='{"language": "pl",,}'
  echo "$text" > "$config"
  still_theirs "cannot be read" "$text"
  # Off the card nothing of it goes, and plan says no more than that.
  may_card "$both" "$(as_text "Booth=$limit")"
  dock up Desk
  echo '{ "plugins": {} }' > Sets/Everyday.json
  typed plan Desk
  has "* goes     concierge, of which only a note goes"
  hasnt "which other computers use from here"
  dock up Desk
  there "$place/program/bin/concierge.mjs"
  is "$(cat "$config")" "$text" "the settings after off"
  there "$tools/running/quill-concierge"
}

the_concierge_of_another_tool_comes_back_when_ours_does_not_start() { # case
  for system in linux macos; do
    (
      BED=$BED/$system
      home
      concierge_of_another_tool $system
      unit=$(cat "$their_unit")
      echo concierge > "$tools/dies"
      typed plan Desk
      typed up Desk $(their_signs)
      has "the concierge serve of Loading Dock did not start, and the service quill-concierge of before stands there again as it was"
      there "$tools/running/quill-concierge"
      gone "$tools/running/concierge"
      gone "$our_unit"
      is "$(cat "$their_unit")" "$unit" "their service"
      hasnt '"may"'
      # While it stands there, nothing of it goes with the plugin.
      cp Sets/Everyday.json "$BED/set"
      echo '{ "plugins": {} }' > Sets/Everyday.json
      dock up Desk
      has "is not taken over whole"
      there "$place/program/bin/concierge.mjs"
      cp "$BED/set" Sets/Everyday.json
      rm "$tools/dies"
      typed plan Desk
      has "other    service quill-concierge  ["
      typed up Desk $(their_signs)
      has "works    basics, node, concierge"
      gone "$their_unit"
      there "$tools/running/concierge"
      is "$(tr -d ' \n' < "$config")" "$(printf '%s' "$settled" | tr -d ' ')" "the settings"
    )
    [ ! -f "$BED/$system/wrong" ] || wrong "on $system"
  done
}

a_cut_while_concierge_is_taken_over_leaves_one_serve() { # case
  whole=$(BED=$BED/cut-0; before_taking; typed up Desk $(their_signs); like desk)
  moments before_taking cut_taking 12
}

before_taking() {
  one_agent
  concierge_of_another_tool
  # What an agent program gets says nothing of the serve, and would only add moments.
  swap Sets/Everyday.json '"laptop": "Desk"' '"laptop": "Desk", "agents": ["codex"]'
  typed plan Desk
}

cut_taking() {
  given=$(their_signs)
  export CUT=$1
  typed up Desk $given
  unset CUT
  [ $ended != 0 ] || : > "$all/whole-$1"
  if [ -f "$tools/running/quill-concierge" ] && [ -f "$tools/running/concierge" ]; then wrong "after a cut at $1 two serves run"; fi
  # Its process ended with it.
  [ -f "$tools/running/quill-concierge" ] || swap "$BED/processes" '4712 .*' ''
  is "$(cat "$place/data/local/profiles/garden/Cookies")" signed-in "the sign-in"
  # A cut before the yes was noted needs it again.
  typed plan Desk
  typed up Desk $(their_signs)
  is "$ended" 0 "the end of up after a cut at $1"
  same "$whole" "$(like desk)" "after a cut at $1 it is not whole"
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

an_earlier_concierge_of_another_tool_is_renewed_under_its_browser() { # case
  concierge_of_another_tool
  old=$(git -C "$BED/concierge" rev-parse HEAD)
  echo new > "$BED/concierge/note"
  concierge_is 0.5.1 "$both" "$(as_text "Booth=$limit")"
  new=$(git -C "$BED/concierge" rev-parse HEAD)
  chrome=$(ls -i "$place/program/browsers/chromium-1/chrome-linux64/chrome")
  typed plan Desk
  has "Concierge $new in place of $old, as with every new version. That closes no browser"
  typed up Desk $(their_signs)
  has "works    basics, node, concierge"
  hasnt "closed the browser"
  there "$place/program/note"
  is "$(ls -i "$place/program/browsers/chromium-1/chrome-linux64/chrome")" "$chrome" "the browser"
  is "$(sed -n 1p "$place/program.commit")" "$new" "the commit"
  is "$(cat "$place/data/local/profiles/garden/Cookies")" signed-in "the sign-in"
}

a_newer_or_changed_concierge_of_another_tool_waits() { # case
  concierge_of_another_tool
  cp Sets/Everyday.json "$BED/set"
  echo new > "$BED/concierge/note"
  concierge_is 0.5.1 "$both" "$(as_text "Booth=$limit")"
  new=$(git -C "$BED/concierge" rev-parse HEAD)
  cp "$BED/set" Sets/Everyday.json
  cp -R "$place/program" "$BED/program"
  lay_program HEAD
  typed plan Desk
  has "it is at $new, which is not part of"
  dock up Desk
  has "Write that version for concierge on the card"
  rm -rf "$place/program"
  cp -R "$BED/program" "$place/program"
  echo changed >> "$place/program/package.json"
  typed plan Desk
  has "package.json is not as in"
  dock up Desk
  has "its files are those of no commit of Concierge"
  there "$tools/running/quill-concierge"
  gone "$place/program.commit"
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
    . "$here/helpers/both.sh"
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

no_key_under_a_plugin_is_passed_over() { # case
  may_bed
  may_card "$both"
  dock up Desk
  cp Sets/Everyday.json "$BED/set"
  card='{ "computer": 1, "name": "Desk", "system": "linux", "plugins": { "concierge": { "laptop": "Desk", %s } } }'
  while IFS='|' read -r one says; do
    cp "$BED/set" Sets/Everyday.json
    swap Sets/Everyday.json '"laptop"' "$one, \"laptop\""
    for word in plan up; do
      typed $word Desk
      has "$says"
      computers_are "$attic, $booth" "the config after $word with $one in the set"
    done
    cp "$BED/set" Sets/Everyday.json
    cp Computers/Desk.json "$BED/card"
    # shellcheck disable=SC2059
    printf "$card\n" "$one" > Computers/Desk.json
    for word in plan up; do
      typed $word Desk
      has "$says"
      computers_are "$attic, $booth" "the config after $word with $one on the card"
    done
    cp "$BED/card" Computers/Desk.json
  done <<'END'
"may.Booth": "{}"|a key there holds a dot: plugins.concierge.may.Booth
"may.Booth": {"scripts": {}}|a key there holds a dot: plugins.concierge.may.Booth
"may.1": "Booth={}"|a key there holds a dot: plugins.concierge.may.1
"hosts may": ["Booth={}"]|concierge knows no setting "hosts may"
"May": ["Booth={}"]|concierge knows no setting "May"
"mаy": ["Booth={}"]|concierge knows no setting "mаy"
"may ": ["Booth={}"]|concierge knows no setting "may "
"": ["Booth={}"]|concierge knows no setting ""
"limit": ["Booth={}"]|knows no setting limit
"may": ["Booth={}"], "may": []|plugins.concierge.may stands there twice
END
  printf '%s\n' '{ "plugins": { "concierge": { "may": ["Booth={}"] }, "concierge": { "laptop": "Desk" } } }' > Sets/Everyday.json
  for word in plan up; do
    typed $word Desk
    has "plugins.concierge stands there twice"
  done
  printf '%s\n' '{ "plugins": { "concierge": {} }, "plugins.concierge": { "may": ["Booth={}"] } }' > Sets/Everyday.json
  for word in plan up; do
    typed $word Desk
    has "a key there holds a dot: plugins.concierge"
  done
  computers_are "$attic, $booth" "the config at the end"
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
  # Each start says which program it is that runs.
  put "$BED/tools/systemctl.d" < "$BED/tools/systemctl"
  cat > "$BED/tools/systemctl" <<'END'
#!/bin/sh
sh "$BED/tools/systemctl.d" "$@" || exit
case $* in *restart*concierge*) cp "$HOME/.oma/concierge/program/package.json" "$HOME/.tools/serves" ;; esac
END
  chmod +x "$BED/tools/systemctl"
  cp "$BED/desk/.oma/concierge/program/package.json" "$BED/desk/.tools/serves"
  concierge_is 0.5.0 "$both" "$(as_text "Booth=$limit")"
  typed plan Desk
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

a_plugin_reaches_only_the_agent_programs_that_its_card_names() { # case
  fleet
  swap Sets/Everyday.json '"tape-names": {}' '"tape-names": { "agents": ["claude-code", "codex"] }'
  swap Sets/Everyday.json '"colour"' '"agents": [], "colour"'
  # One of the same name, and other, in a program that is shut out: nobody looks at it.
  echo theirs | put "$BED/desk/.copilot/skills/tape-names/SKILL.md"
  dock up Desk
  has "works    lamp, tape-names"
  there "$BED/desk/.claude/skills/tape-names/SKILL.md"
  there "$BED/desk/.codex/skills/tape-names/SKILL.md"
  is "$(cat "$BED/desk/.copilot/skills/tape-names/SKILL.md")" theirs "the skill of the program that is shut out"
  is "$(cat "$BED/desk/.tools/claude" "$BED/desk/.tools/codex" "$BED/desk/.tools/copilot" 2>/dev/null)" "" "the agent plugins when nobody is named"
  there "$BED/desk/.tools/running/lamp"
  dock check Desk
  has "works    lamp, tape-names"
  swap Sets/Everyday.json '"codex"' '"cursor"'
  dock plan Desk
  has 'tape-names knows no agent program "cursor" in agents. There are claude-code, codex, copilot, antigravity and grok'
}

what_a_program_is_shut_out_of_later_goes_and_what_others_put_there_stays() { # case
  fleet
  for one in lamp tape-names; do swap Plugins/$one/plugin.json '"plugin": 1,' '"plugin": 1, "looks": true,'; done
  dock up Desk
  echo mine | put "$BED/desk/.copilot/skills/mine/SKILL.md"
  HOME=$BED/desk copilot plugin install mine@elsewhere
  swap Sets/Everyday.json '"tape-names": {}' '"tape-names": { "agents": ["claude-code", "codex"] }'
  swap Sets/Everyday.json '"colour"' '"agents": ["claude-code", "codex"], "colour"'
  before=$(all_of desk)
  dock plan Desk
  has "goes     agent plugin lamp@lamp-market in copilot"
  has "goes     ~/.copilot/skills/tape-names/SKILL.md"
  hasnt ".claude/skills"
  same "$before" "$(all_of desk)" "plan changed something"
  dock up Desk
  has "works    lamp, tape-names"
  gone "$BED/desk/.copilot/skills/tape-names"
  there "$BED/desk/.claude/skills/tape-names/SKILL.md"
  there "$BED/desk/.copilot/skills/mine/SKILL.md"
  is "$(cat "$BED/desk/.tools/copilot")" mine@elsewhere "the agent plugins of the program that is shut out"
  is "$(cat "$BED/desk/.tools/codex")" lamp@lamp-market "the agent plugins of one that is named"
}

a_plugin_whose_agent_programs_are_not_here_leaves_the_others_and_works() { # case
  fleet
  for one in lamp tape-names; do swap Plugins/$one/plugin.json '"plugin": 1,' '"plugin": 1, "looks": true,'; done
  dock up Desk
  swap Sets/Everyday.json '"tape-names": {}' '"tape-names": { "agents": ["grok"] }'
  swap Sets/Everyday.json '"colour"' '"agents": ["grok"], "colour"'
  dock plan Desk
  has "goes     ~/.claude/skills/tape-names/SKILL.md"
  dock up Desk
  has "tape-names: no agent program got tape-names, because Desk has none of those that agents names: grok"
  has "works    lamp, tape-names"
  gone "$BED/desk/.claude/skills/tape-names"
  is "$(cat "$BED/desk/.tools/claude" "$BED/desk/.tools/codex" "$BED/desk/.tools/copilot")" "" "the agent plugins of the programs that are shut out"
  there "$BED/desk/.tools/running/lamp"
  dock check Desk
  has "works    lamp, tape-names"
}

mail_room_sets_its_browser_only_in_the_programs_that_are_named() { # case
  fleet
  mail_room
  swap Sets/Everyday.json '"laptop"' '"agents": ["claude-code"], "laptop"'
  dock up
  has "works    basics, node, mail-room"
  said=$(cat "$BED/attic/.claude/settings.json") && has '"BROWSER"'
  is "$(grep -l BROWSER "$BED/attic/.codex/config.toml" "$BED/attic/.copilot/settings.json" 2>/dev/null)" "" "BROWSER in programs that are shut out"
  is "$(cat "$BED/attic/.tools/codex" "$BED/attic/.tools/copilot" 2>/dev/null)" "" "the agent plugins of programs that are shut out"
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

stenographer_of_the_same_release_taken_over_and_cut_goes_on() { # case
  whole=$(BED=$BED/cut-0; stenographer_older_by_hand 0.1.0; dock up Desk; stenographer_left)
  moments stenographer_older_by_hand stenographer_cut 0 0.1.0
}

# A plugin "shelf" on Attic that lays one link, ~/Shelf, to a folder of films.
shelf() {
  fleet
  export SHELL=/bin/sh
  put Computers/Attic.json <<'END'
{ "computer": 1, "name": "Attic", "system": "linux", "reach": { "ssh": "attic" }, "plugins": { "shelf": {} } }
END
  put Plugins/shelf/plugin.json <<'END'
{ "plugin": 1, "looks": true, "what": "The films at hand" }
END
  echo 'up() { link "~/films/Shelf" Shelf; }' | put Plugins/shelf/linux.sh
}

films() { mkdir -p "$BED/attic/films/Shelf"; echo reel > "$BED/attic/films/Shelf/one"; }
shelf_off() { swap Computers/Attic.json '"shelf": {}' ''; dock up Attic; }
leads() { is "$(readlink "$BED/attic/$1")" "$BED/attic/films/Shelf" "where $1 leads"; }
untouched() { is "$(cd "$BED/attic/films/Shelf" && ls -A && cat one)" "one
reel" "the films"; }

a_link_is_laid_checked_and_taken_off() { # case
  shelf
  dock plan Attic
  has "new      link ~/Shelf"
  dock up Attic
  has "shelf: laid the link ~/Shelf to ~/films/Shelf"
  leads Shelf
  # The target was not there yet. Now it is.
  films
  dock up Attic
  hasnt "shelf: "
  dock plan Attic
  has "stays    shelf"
  rm "$BED/attic/Shelf"
  dock check Attic
  has "the link ~/Shelf is gone"
  dock up Attic
  leads Shelf
  rm "$BED/attic/Shelf"
  ln -s films "$BED/attic/Shelf"
  dock check Attic
  has "~/Shelf does not lead where Loading Dock laid it"
  dock plan Attic
  has "other    link ~/Shelf"
  shelf_off
  has "shelf: left ~/Shelf, because somebody has changed it"
  is "$(readlink "$BED/attic/Shelf")" films "their link"
  untouched
}

a_link_moves_with_its_target_and_off_takes_only_the_link() { # case
  shelf
  films
  mkdir -p "$BED/attic/films/Other"
  dock up Attic
  swap Plugins/shelf/linux.sh films/Shelf films/Other
  dock up Attic
  is "$(readlink "$BED/attic/Shelf")" "$BED/attic/films/Other" "the new target"
  gone "$BED/attic/films/Shelf/Other"
  swap Plugins/shelf/linux.sh films/Other films/Shelf
  dock up Attic
  leads Shelf
  shelf_off
  [ ! -L "$BED/attic/Shelf" ] || wrong "the link is still there"
  untouched
}

the_same_link_is_taken_over_and_named_by_takes() { # case
  shelf
  films
  ln -s "$BED/attic/films/Shelf" "$BED/attic/Shelf"
  dock plan Attic
  has "takes    shelf: 1 thing stands here already and is the same"
  dock takes Attic
  has "link"
  has "~/Shelf"
  dock up Attic
  has "works    shelf"
  hasnt "laid the link"
  shelf_off
  has "shelf: deleted the link ~/Shelf"
  untouched
}

what_stands_in_the_place_of_a_link_needs_a_sign_and_comes_back() { # case
  shelf
  films
  for kind in folder file link; do
    case $kind in
      folder) mkdir "$BED/attic/Shelf"; echo mine > "$BED/attic/Shelf/notes" ;;
      file) echo mine > "$BED/attic/Shelf" ;;
      link) mkdir -p "$BED/attic/mine"; echo mine > "$BED/attic/mine/notes"; ln -s "$BED/attic/mine" "$BED/attic/Shelf" ;;
    esac
    before=$(cd "$BED/attic" && ls -lR Shelf mine 2>/dev/null | awk '{ $6 = $7 = $8 = "" } 1')
    dock plan Attic
    sign=$(signs)
    dock up Attic
    has "waits    shelf: On Attic ~/Shelf is there already"
    [ -n "$sign" ] || wrong "no sign for a $kind"
    dock up Attic "$sign"
    has "works    shelf"
    leads Shelf
    untouched
    swap Computers/Attic.json '"shelf": {}' ''
    dock up Attic
    has "put ~/Shelf back as it was before"
    case $kind in
      folder) is "$(cat "$BED/attic/Shelf/notes")" mine "the folder" ;;
      file) is "$(cat "$BED/attic/Shelf")" mine "the file" ;;
      link) is "$(readlink "$BED/attic/Shelf")" "$BED/attic/mine" "their link"; is "$(cat "$BED/attic/mine/notes")" mine "behind their link" ;;
    esac
    untouched
    rm -rf "$BED/attic/Shelf"
    swap Computers/Attic.json '"plugins": {  }' '"plugins": { "shelf": {} }'
  done
}

a_link_behind_a_linked_folder_is_left() { # case
  shelf
  films
  swap Plugins/shelf/linux.sh '" Shelf;' '" desk/Shelf;'
  mkdir -p "$BED/attic/old"
  ln -s "$BED/attic/films/Shelf" "$BED/attic/old/Shelf"
  ln -s "$BED/attic/old" "$BED/attic/desk"
  dock up Attic
  has "is the same already, but lies behind the link ~/desk"
  rm "$BED/attic/desk"
  dock up Attic
  leads desk/Shelf
  mv "$BED/attic/desk" "$BED/attic/moved"
  ln -s "$BED/attic/moved" "$BED/attic/desk"
  shelf_off
  has "shelf: left ~/desk/Shelf, because a link that was not there before leads there now"
  [ -L "$BED/attic/moved/Shelf" ] || wrong "the link behind a link is gone"
  untouched
}

a_cut_while_a_link_is_laid_is_mended_by_up() { # case
  linking() { shelf; films; }
  cuts linking 3
}

shelf_makes() { echo "up() { $1; }" > Plugins/shelf/linux.sh; }
shelf_again() { swap Computers/Attic.json '"plugins": {[^}]*}*' '"plugins": { "shelf": {} }'; }
# plan, and up with a yes to all that it shows a sign for.
agreed() { dock plan Attic; typed up Attic $(signs); }
notes_of() { echo "$BED/attic/.oma/loading-dock/data/$1"; }

nothing_is_deleted_or_written_through_a_link_that_came_later() { # case
  shelf
  echo ours | tee Plugins/shelf/one > Plugins/shelf/two
  body='lay "$PLUGIN/one" Shelf/one; fields Shelf/tape.json level 4; block Shelf/rc "TAPE=1"; item Shelf/tape.json reels 7'
  for how in moved copied by-hand older; do
    shelf_makes "$body"
    dock up Attic
    has "works    shelf"
    mkdir -p "$BED/attic/films"
    [ $how != older ] || rm "$(notes_of shelf)/folders"
    if [ $how = copied ]; then cp -R "$BED/attic/Shelf" "$BED/attic/films/Shelf"; else mv "$BED/attic/Shelf" "$BED/attic/films/Shelf"; fi
    before=$(cd "$BED/attic/films/Shelf" && cksum *)
    if [ $how = by-hand ]; then
      ln -s films/Shelf "$BED/attic/Shelf"
      # Nor is a new version written there.
      echo newer > Plugins/shelf/one
      dock up Attic
      has "waits    shelf: On Attic somebody has changed ~/Shelf/one"
      echo ours > Plugins/shelf/one
      shelf_makes ':'
    else shelf_makes 'link "~/films/Shelf" Shelf'
    fi
    agreed
    has "works    shelf"
    has "shelf: left ~/Shelf/one, because a link that was not there before leads there now"
    # In a file only our own lines go, and the file stays, though it was made for them.
    same "$(printf '%s\n' "$before" | grep ' one$')" "$(cd "$BED/attic/films/Shelf" && cksum one)" "what was $how"
    is "$(cd "$BED/attic/films/Shelf" && cat rc tape.json)" "{}" "what is left in the files, $how"
    ! grep -q "Shelf/" "$(notes_of shelf)/made" || wrong "it is still on the list"
    shelf_off
    is "$(ls "$BED/attic/films/Shelf" | paste -s -d ' ' -)" "one rc tape.json" "what was $how, after off"
    rm -rf "$BED/attic/films" "$BED/attic/Shelf"
    shelf_again
  done
}

our_own_folder_may_lie_behind_a_link_that_came_later() { # case
  shelf
  echo ours > Plugins/shelf/one
  shelf_makes 'lay "$PLUGIN/one" .oma/shelf/program/one; launcher one sh "$PROGRAM/one"'
  dock up Attic
  has "works    shelf"
  # As 0.0.15 left it, no way is noted.
  rm "$(notes_of shelf)/folders"
  mkdir "$BED/attic/dots"
  mv "$BED/attic/.oma" "$BED/attic/dots/oma"
  ln -s dots/oma "$BED/attic/.oma"
  echo newer > Plugins/shelf/one
  dock up Attic
  has "works    shelf"
  is "$(cat "$BED/attic/dots/oma/shelf/program/one")" newer "the program behind the link"
  shelf_off
  gone "$BED/attic/dots/oma/shelf/program/one"
}

what_has_no_way_back_is_told_and_stays_kept() { # case
  shelf
  echo ours > Plugins/shelf/one
  shelf_makes 'lay "$PLUGIN/one" Shelf/one'
  echo mine | put "$BED/attic/Shelf/one"
  dock plan Attic
  dock up Attic $(signs)
  has "works    shelf"
  rm -r "$BED/attic/Shelf"
  echo "a file by now" > "$BED/attic/Shelf"
  everything_goes
  dock plan Attic
  dock up Attic
  hasnt "parameter"
  is "$(cat "$BED/attic/Shelf")" "a file by now" "what stands there now"
  grep -rqx mine "$BED/attic/.oma" || wrong "the first file is nowhere"
}

a_link_of_another_plugin_leads_nothing_of_ours_astray() { # case
  shelf
  echo '{ "plugin": 1, "looks": true, "what": "Notes on the films" }' | put Plugins/notes/plugin.json
  echo ours > Plugins/notes/one
  echo 'up() { lay "$PLUGIN/one" Shelf/one; }' > Plugins/notes/linux.sh
  swap Computers/Attic.json '"shelf": {}' '"notes": {}'
  dock up Attic
  mkdir "$BED/attic/films"
  mv "$BED/attic/Shelf" "$BED/attic/films/Shelf"
  swap Computers/Attic.json '"notes": {}' '"shelf": {}, "notes": {}'
  dock up Attic
  has "works    shelf, notes"
  # Gone behind the link, it is written there only after a yes.
  rm "$BED/attic/films/Shelf/one"
  dock up Attic
  has "~/Shelf/one would now be written behind the link ~/Shelf, which was not there when Loading Dock laid it"
  gone "$BED/attic/films/Shelf/one"
  agreed
  has "works    shelf, notes"
  there "$BED/attic/films/Shelf/one"
  # That yes makes it ours there.
  swap Computers/Attic.json ', "notes": {}' ''
  dock up Attic
  gone "$BED/attic/films/Shelf/one"
  leads Shelf
}

a_folder_comes_back_whole_also_when_something_in_it_was_kept_before() { # case
  shelf
  films
  echo ours > Plugins/shelf/one
  echo mine | put "$BED/attic/Shelf/one"
  echo two > "$BED/attic/Shelf/two"
  shelf_makes 'lay "$PLUGIN/one" Shelf/one'
  agreed
  has "works    shelf"
  shelf_makes 'link "~/films/Shelf" Shelf'
  agreed
  leads Shelf
  # A second yes: that one does not come back, and is laid where the person finds it.
  rm "$BED/attic/Shelf"
  mkdir "$BED/attic/Shelf"
  echo three > "$BED/attic/Shelf/three"
  dock plan Attic
  has "comes back, and not this. This is then laid into ~/.oma/shelf/data/before"
  typed up Attic $(signs)
  leads Shelf
  shelf_off
  is "$(cd "$BED/attic/Shelf" && cat *)" "mine
two" "the folder that came back"
  has "lies in ~/.oma/shelf/data/before$BED/attic/Shelf"
  is "$(cat "$BED/attic/.oma/shelf/data/before$BED/attic/Shelf/three")" three "what the second yes replaced"
  untouched
}

what_a_later_yes_replaced_is_never_deleted() { # case
  shelf
  body='lay "$PLUGIN/one" .one; fields .tape.json level 4; block .rc "TAPE=1"'
  echo ours > Plugins/shelf/one
  shelf_makes "$body"
  for turn in 1 2 3; do
    echo "mine $turn" > "$BED/attic/.one"
    echo "{ \"level\": 1$turn }" > "$BED/attic/.tape.json"
    printf '# >>> loading-dock: shelf >>>\nTAPE=1%s\n# <<< loading-dock: shelf <<<\n' $turn > "$BED/attic/.rc"
    dock plan Attic
    [ $turn = 1 ] || is "$(printf '%s\n' "$said" | grep -c 'and not this')" 3 "the words before yes $turn"
    typed up Attic $(signs)
    has "works    shelf"
  done
  # An older Loading Dock kept them so.
  mkdir -p "$(notes_of shelf)/before/later/files$BED/attic"
  echo older > "$(notes_of shelf)/before/later/files$BED/attic/.one"
  shelf_off
  is "$(cat "$BED/attic/.one")" "mine 1" "the first file"
  is "$(tr -d ' \n' < "$BED/attic/.tape.json")" '{"level":11}' "the first field"
  is "$(grep -c TAPE=11 "$BED/attic/.rc")" 1 "the first block"
  kept=$(cd "$BED/attic/.oma/shelf/data" && find . -type f -exec sh -c 'for one; do cat "$one"; echo; done' sh {} +)
  for one in "mine 2" "mine 3" 12 13 TAPE=12 TAPE=13 older; do
    case "
$kept
" in *"
$one
"*) ;; *) wrong "lost: $one" ;; esac
  done
  is "$(printf '%s\n' "$said" | grep -c 'what a yes replaced.* lies in ~/.oma/shelf/data/before')" 7 "how many off names"
}

a_place_moves_between_a_folder_and_something_in_it() { # case
  shelf
  films
  echo ours > Plugins/shelf/one
  for words in 'link "~/films/Shelf"' 'lay "$PLUGIN/one"'; do
    for round in 1 2; do
      shelf_makes "$words Shelf/deep/films"
      [ $round = 1 ] || rm -rf "$BED/attic/Shelf"
      agreed
      has "works    shelf"
      [ -e "$BED/attic/Shelf/deep/films" ] || wrong "$words does not stand in the folder"
      shelf_makes "$words Shelf"
      case $words in lay*) rm -rf "$BED/attic/Shelf" ;; esac
      agreed
      has "works    shelf"
      [ ! -d "$BED/attic/Shelf" ] || [ -L "$BED/attic/Shelf" ] || wrong "$words does not stand in the place of the folder"
      dock up Attic
      hasnt "shelf: "
    done
    # Back, with nothing moved by hand.
    shelf_makes "$words Shelf/deep/films"
    dock up Attic
    has "works    shelf"
    untouched
    shelf_off
    rm -rf "$BED/attic/Shelf"
    shelf_again
  done
}

from_a_link_to_files() {
  shelf
  films
  echo theirs > "$BED/attic/films/Shelf/notes"
  echo ours > Plugins/shelf/notes
  typed plan Attic
  typed up Attic
  shelf_makes 'lay "$PLUGIN/notes" Shelf/notes; fields Shelf/tape.json level 4'
}

what_a_link_led_to_is_not_written_when_files_take_its_place() { # case
  from_a_link_to_files
  dock plan Attic
  hasnt "other   "
  dock up Attic
  has "works    shelf"
  hasnt "somebody has changed"
  [ ! -L "$BED/attic/Shelf" ] || wrong "the link still stands"
  is "$(cat "$BED/attic/Shelf/notes")" ours "the new file"
  is "$(cd "$BED/attic/films/Shelf" && cat *)" "theirs
reel" "the films"
}

a_cut_while_files_take_the_place_of_a_link_is_mended() { # case
  cuts from_a_link_to_files 3
}

behind_a_link_from_before() {
  shelf
  echo ours > Plugins/shelf/one
  mkdir "$BED/attic/dots"
  ln -s dots "$BED/attic/desk"
  shelf_makes 'lay "$PLUGIN/one" desk/one; fields desk/new/tape.json level 4 speed 7; block desk/rc "TAPE=1"; item desk/more/tape.json reels 7; link films desk/films'
}

a_link_from_before_is_followed_also_after_a_cut() { # case
  cuts behind_a_link_from_before 6
  behind_a_link_from_before
  dock up Attic
  # An older Loading Dock has noted no way.
  rm "$(notes_of shelf)/folders"
  echo newer > Plugins/shelf/one
  swap Plugins/shelf/linux.sh 'level 4' 'level 5'
  dock up Attic
  has "works    shelf"
  is "$(cat "$BED/attic/dots/one")" newer "the file"
  shelf_off
  is "$(find "$BED/attic/dots" ! -type d)" "" "what stays"
}

odd_folder() {
  shelf
  films
  echo ours > Plugins/shelf/one
  mkdir -p "$BED/attic/Shelf/cache/mod"
  echo mine | tee "$BED/attic/Shelf/notes" > "$BED/attic/Shelf/cache/mod/code"
  ln -s ../films/Shelf/one "$BED/attic/Shelf/out"
  ln -s nowhere "$BED/attic/Shelf/broken"
  chmod 555 "$BED/attic/Shelf/cache/mod" "$BED/attic/Shelf/cache" "$BED/attic/Shelf"
}

a_folder_with_links_and_read_only_folders_makes_way_and_comes_back() { # case
  odd_folder
  before=$(cd "$BED/attic" && ls -lR Shelf)
  agreed
  has "works    shelf"
  leads Shelf
  shelf_off
  has "put ~/Shelf back as it was before"
  same "$before" "$(cd "$BED/attic" && ls -lR Shelf)" "the folder"
  gone "$(notes_of shelf)"
  untouched
  # What nobody can keep has no sign and a true reason.
  chmod -R u+w "$BED/attic/Shelf"
  mkfifo "$BED/attic/Shelf/pipe"
  shelf_again
  dock plan Attic
  has "~/Shelf/pipe is a socket, a pipe or a device, which nobody can keep"
  is "$(signs)" "" "the signs"
  rm "$BED/attic/Shelf/pipe"
  chmod -R u+w "$BED/attic"
}

a_link_never_leads_to_itself() { # case
  shelf
  ln -s . "$BED/attic/alias"
  mkdir -p "$BED/attic/Shelf"
  echo mine > "$BED/attic/Shelf/notes"
  for target in "~/alias/Shelf" "~/alias/Shelf/films" "~/Shelf"; do
    shelf_makes "link \"$target\" Shelf"
    agreed
    has "broken   shelf: no link can be laid from \"Shelf\" to \"$target\""
    is "$(cat "$BED/attic/Shelf/notes")" mine "the folder"
  done
  rm -r "$BED/attic/Shelf"
  shelf_makes 'link "~/alias/Shelf" Shelf'
  dock up Attic
  has "no link can be laid"
  [ ! -L "$BED/attic/Shelf" ] || wrong "it leads to itself"
  # On a Mac other capitals are the same name.
  swap Computers/Attic.json linux macos
  echo 'up() { link "~/alias/sHELF" Shelf; }' > Plugins/shelf/mac.sh
  dock up Attic
  has "no link can be laid"
}

in_place_of_a_folder() {
  one_agent
  shelf
  films
  echo ours > Plugins/shelf/one
  echo mine | put "$BED/attic/Shelf/one"
  echo two > "$BED/attic/Shelf/two"
  shelf_makes 'lay "$PLUGIN/one" Shelf/one'
  typed plan Attic
  typed up Attic $(signs)
  shelf_makes 'link "~/films/Shelf" Shelf'
  [ -z "$1" ] || {
    typed plan Attic
    typed up Attic $(signs)
    rm "$BED/attic/Shelf"
    echo three > "$BED/attic/Shelf"
    typed plan Attic
    typed up Attic $(signs)
    swap Computers/Attic.json '"shelf": {}' ''
  }
  typed plan Attic
}

cut_in_place() {
  export CUT=$1
  typed up Attic $(signs)
  unset CUT
  [ $ended != 0 ] || : > "$all/whole-$1"
  agreed
  [ ! -d "$(notes_of shelf)" ] || leads Shelf
  untouched
  shelf_off
  is "$(cat "$BED/attic/Shelf/one" "$BED/attic/Shelf/two" | paste -s -d , -)" "mine,two" "the folder after a cut at $1"
  [ -z "$2" ] || is "$(cat "$BED/attic/.oma/shelf/data/before$BED/attic/Shelf")" three "what a later yes replaced, after a cut at $1"
  gone "$(notes_of shelf)"
}

cut_aside() { cut_in_place "$1" later; }

a_cut_while_a_link_takes_the_place_of_a_folder_loses_nothing() { # case
  moments in_place_of_a_folder cut_in_place 8
}

a_cut_while_what_a_later_yes_replaced_is_laid_aside_loses_nothing() { # case
  moments in_place_of_a_folder cut_aside 8 later
}

what_cannot_be_laid_aside_whole_stays_kept() { # case
  shelf
  echo ours > Plugins/shelf/one
  shelf_makes 'lay "$PLUGIN/one" .one'
  echo first > "$BED/attic/.one"
  agreed
  long_text > "$BED/attic/.one"
  agreed
  swap Computers/Attic.json '"shelf": {}' ''
  dock plan Attic
  limited up Attic
  has "could not lay what stood there before into"
  has "broken   shelf: it had to go, and is not taken off whole"
  dock up Attic
  has "shelf: gone"
  is "$(cat "$BED/attic/.one")" first "the first file"
  same "$(long_text)" "$(cat "$BED/attic/.oma/shelf/data/before$BED/attic/.one")" "the long file"
}

# The command of Marta that is asked before git. It refuses a word, and asks git itself, which must not ask it again.
asking() {
  guarded
  put "$BED/desk/ask" <<END
#!/bin/sh
git rev-parse --git-dir > /dev/null
echo "\$*" >> "$BED/asked"
case " \$* " in *" forbidden "*) echo "Marta says no to that"; exit 1 ;; esac
echo "nobody sees this"
END
  chmod +x "$BED/desk/ask"
  cd "$BED/desk/fleet" || exit 1
  swap Sets/Everyday.json '"ai_signature": false' '"ai_signature": false, "before": "~/ask"'
  dock up Desk
  has "works    basics, git-guard"
  cd "$BED/work" || exit 1
}

the_command_before_git_is_asked_and_may_refuse() { # case
  asking
  guard status --porcelain
  is "$ended" 0 "status: $said"
  is "$said" "" "what status prints"
  guard branch forbidden
  is "$ended" 128 "a refused branch"
  has "Marta says no to that"
  has "git-guard: not run"
  [ -z "$(git branch --list forbidden)" ] || wrong "git ran"
  printf '#!/bin/sh\ngit status > /dev/null\n' > .git/hooks/pre-commit
  chmod +x .git/hooks/pre-commit
  : > "$BED/asked"
  guard add-and-commit notes "one"
  is "$ended" 0 "a commit with a hook: $said"
  is "$(cat "$BED/asked")" "commit -q -m add notes" "what was asked, and not what the hook ran"
  guard -C "$BED/work" log -1 --format=%s
  is "$said" "add notes" "the same words and folder"
  # A program may start git with another home, or with none.
  ( HOME=$BED/nowhere; export HOME; sh "$BED/desk/.oma/bin/git" status --porcelain ) > "$BED/other-home" 2>&1 || wrong "git with another home: $(cat "$BED/other-home")"
  ( unset HOME; sh "$BED/desk/.oma/bin/git" status --porcelain ) > "$BED/other-home" 2>&1 || wrong "git without a home: $(cat "$BED/other-home")"
  echo body | (guard hash-object --stdin; is "$said" "$(echo body | git hash-object --stdin)" "the input of git")
  rm "$BED/desk/ask"
  guard status
  is "$ended" 128 "without the command"
  has "~/ask is not there or may not run"
  dock check Desk
  has "the command of the setting before, ~/ask, is not there or may not run"
  # Loading Dock's own git is not asked about, so "up" goes on.
  cd "$BED/desk/fleet" || exit 1
  echo '{ "plugin": 1, "what": "Asks git" }' | put Plugins/asker/plugin.json
  echo 'up() { git version > "$DATA/version"; }' | put Plugins/asker/linux.sh
  swap Sets/Everyday.json '"git-guard":' '"asker": {}, "git-guard":'
  dock up Desk
  hasnt "git-guard: not run"
  has "asker"
  there "$BED/desk/.oma/asker/data/version"
  swap Sets/Everyday.json ', "before": "~/ask"' ''
  dock up Desk
  gone "$BED/desk/.oma/git-guard/config/before"
  cd "$BED/work" || exit 1
  guard status --porcelain
  is "$ended" 0 "without the setting: $said"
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

# Lawcheck and Whycheck, invented: a repository with the agent plugin for each, and an npm that lays the version that the
# lock names, as a command that says it.
checks_makers() {
  for one in Lawcheck Whycheck; do
    at=$BED/checks/$one
    name=$(echo "$one" | tr 'LW' 'lw')
    source='"./plugin"'
    # The marketplace of the real Lawcheck sends to GitHub for its plugin.
    [ "$one" != Lawcheck ] || source='{ "source": "git-subdir", "url": "https://example.org/x.git", "path": "plugin" }'
    echo "{ \"name\": \"$name-marketplace\", \"plugins\": [ { \"name\": \"$name\", \"source\": $source } ] }" | put "$at/.claude-plugin/marketplace.json"
    echo "What $name is for." | put "$at/plugin/skills/$name/SKILL.md"
    git -C "$at" init -q
    commit_checks "$one" first > /dev/null
  done
  export GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0="url.$BED/checks/.insteadOf" GIT_CONFIG_VALUE_0=https://github.com/krzysztofdudek/
  put "$BED/tools/node" <<'END'
#!/bin/sh
case $1 in --version) echo v24.0.0 ;; *) sh "$@" ;; esac
END
  put "$BED/tools/npm" <<'END'
#!/bin/sh
given=$*
name=$(sed -n -e 's/.*"\(lawcheck\)": "\([^"]*\)".*/\1 \2/p' -e 's/.*"\(whycheck\)": "\([^"]*\)".*/\1 \2/p' package.json)
set -- $name
# What the person has set for their own installs would stop this one without these.
for one in --global=false --location=project --before=null --min-release-age=null; do
  case " $given " in *" $one "*) ;; *) exit 1 ;; esac
done
case $1 in lawcheck) file=bin.cjs ;; *) file=cli.js ;; esac
grep -q "\"node_modules/$1\": { \"version\": \"$2\"" package-lock.json || exit 1
mkdir -p "node_modules/$1/dist"
echo "{ \"name\": \"$1\", \"version\": \"$2\" }" > "node_modules/$1/package.json"
echo "echo $2" > "node_modules/$1/dist/$file"
END
  chmod +x "$BED/tools/node" "$BED/tools/npm"
}

commit_checks() { # maker, what its skill says more
  echo "$2" >> "$BED/checks/$1/plugin/skills/$(echo "$1" | tr 'LW' 'lw')/SKILL.md"
  git -C "$BED/checks/$1" add -A
  git -C "$BED/checks/$1" -c user.name=Maker -c user.email=maker@example.org commit -q -m "$2"
  git -C "$BED/checks/$1" rev-parse HEAD
}

checks_card() { # version
  on_desk "\"lawcheck\": $(checks_given lawcheck Lawcheck "$1"), \"whycheck\": $(checks_given whycheck Whycheck "$1")"
}

checks_given() {
  printf '{ "commit": "%s", "packages": ["%s %s sha512-x", "yaml 2.0.0 sha512-y"] }' "$(git -C "$BED/checks/$2" rev-parse HEAD)" "$1" "$3"
}

# As "npm install -g" lays it with the prefix ~/.local.
by_npm() { # command, its file, version
  at=$BED/desk/.local/lib/node_modules/$1
  echo "{ \"name\": \"$1\", \"version\": \"$3\" }" | put "$at/package.json"
  printf '#!/bin/sh\necho %s\n' "$3" | put "$at/dist/$2"
  chmod +x "$at/dist/$2"
  mkdir -p "$BED/desk/.local/bin"
  ln -sf "../lib/node_modules/$1/dist/$2" "$BED/desk/.local/bin/$1"
}

says_version() { HOME=$BED/desk "$BED/desk/$1" --version; }

lawcheck_and_whycheck_come_stay_are_renewed_and_go() { # case
  fleet
  echo '{ "plugins": {} }' > Sets/Everyday.json
  checks_makers
  checks_card 1.0.0
  dock up Desk
  has "works    basics, node, lawcheck, whycheck"
  is "$(says_version .oma/bin/lawcheck) $(says_version .oma/bin/whycheck)" "1.0.0 1.0.0" "the versions"
  is "$(sort "$BED/desk/.tools/claude" | tr '\n' ' ')" "lawcheck@lawcheck-marketplace whycheck@whycheck-marketplace " "the agent plugins"
  before=$(all_of desk)
  dock up Desk
  same "$before" "$(all_of desk)" "the second up changed something"
  commit_checks Lawcheck second > /dev/null
  commit_checks Whycheck second > /dev/null
  checks_card 1.1.0
  dock up Desk
  is "$(says_version .oma/bin/lawcheck) $(says_version .oma/bin/whycheck)" "1.1.0 1.1.0" "the renewed versions"
  has "lawcheck: gave lawcheck to claude anew"
  on_desk ''
  dock up Desk
  gone "$BED/desk/.oma/bin/lawcheck"
  gone "$BED/desk/.oma/bin/whycheck"
  is "$(cat "$BED/desk/.tools/claude")" "" "the agent plugins after off"
}

lawcheck_and_whycheck_from_npm_are_renewed_and_come_back_or_wait() { # case
  fleet
  echo '{ "plugins": {} }' > Sets/Everyday.json
  checks_makers
  by_npm lawcheck bin.cjs 0.9.0
  by_npm whycheck cli.js 2.0.0
  cp -R "$BED/checks/Lawcheck" "$BED/old-lawcheck"
  swap "$BED/old-lawcheck/.claude-plugin/marketplace.json" '"source": {[^}]*}' '"source": "./plugin"'
  HOME=$BED/desk claude plugin marketplace add "$BED/old-lawcheck"
  HOME=$BED/desk claude plugin install lawcheck@lawcheck-marketplace
  commit_checks Lawcheck second > /dev/null
  checks_card 1.0.0
  dock up Desk
  has "waits    whycheck: On Desk whycheck 2.0.0 at ~/.local/bin/whycheck is newer than 1.0.0"
  is "$(says_version .local/bin/whycheck)" 2.0.0 "the newer one"
  gone "$BED/desk/.oma/bin/whycheck"
  is "$(says_version .local/bin/lawcheck)" 1.0.0 "what the old place says"
  has "works    basics, node, lawcheck"
  grep -q second "$BED/desk/.claude/plugins/cache/lawcheck-marketplace/lawcheck"/*/skills/lawcheck/SKILL.md || wrong "the older agent plugin stays"
  dock up Desk
  is "$(says_version .local/bin/lawcheck)" 1.0.0 "what the old place says after a second up"
  # "npm install -g" of a newer one writes over our link.
  by_npm lawcheck bin.cjs 3.0.0
  dock up Desk
  has "waits    lawcheck: On Desk lawcheck 3.0.0"
  gone "$BED/desk/.oma/bin/lawcheck"
  is "$(says_version .local/bin/lawcheck)" 3.0.0 "theirs, which is newer"
  checks_card 3.0.0
  dock up Desk
  has "works    basics, node, lawcheck"
  is "$(says_version .oma/bin/lawcheck) $(says_version .local/bin/lawcheck)" "3.0.0 3.0.0" "ours is back"
  on_desk ''
  dock up Desk
  is "$(readlink "$BED/desk/.local/bin/lawcheck")" "../lib/node_modules/lawcheck/dist/bin.cjs" "the link of npm after off"
}

lawcheck_and_whycheck_of_the_same_version_from_npm_are_taken_over() { # case
  fleet
  echo '{ "plugins": {} }' > Sets/Everyday.json
  checks_makers
  by_npm lawcheck bin.cjs 1.0.0
  by_npm whycheck cli.js 1.0.0
  checks_card 1.0.0
  before=$(all_of desk)
  dock plan Desk
  same "$before" "$(all_of desk)" "plan changed something"
  has "a link to ours in place of ~/.local/bin/lawcheck, which is lawcheck 1.0.0 from npm"
  hasnt "which stays"
  dock up Desk
  is "$(readlink "$BED/desk/.local/bin/whycheck")" "$BED/desk/.oma/bin/whycheck" "the old place"
  # A cut between the two renamings of a renewal, and an npm that reaches nothing.
  program=$(find "$BED/desk/.oma" -type d -path '*/node_modules/lawcheck' | sed 's|/node_modules/lawcheck$||')
  mv "$program" "$program.old"
  put "$BED/tools/npm" <<'END'
#!/bin/sh
exit 1
END
  dock up Desk
  has "works    basics, node, lawcheck, whycheck"
  is "$(says_version .oma/bin/lawcheck)" 1.0.0 "the program after a cut"
}

lawcheck_link_in_place_of_one_from_npm_stays_off_the_path() { # case
  fleet
  echo '{ "plugins": {} }' > Sets/Everyday.json
  checks_makers
  mkdir -p "$BED/desk/.npm-global/bin" "$BED/desk/.npm-global/lib/node_modules/lawcheck/dist"
  echo '{ "name": "lawcheck", "version": "0.9.0" }' > "$BED/desk/.npm-global/lib/node_modules/lawcheck/package.json"
  printf '#!/bin/sh\necho 0.9.0\n' | put "$BED/desk/.npm-global/lib/node_modules/lawcheck/dist/bin.cjs"
  chmod +x "$BED/desk/.npm-global/lib/node_modules/lawcheck/dist/bin.cjs"
  ln -s ../lib/node_modules/lawcheck/dist/bin.cjs "$BED/desk/.npm-global/bin/lawcheck"
  checks_card 1.0.0
  short=$PATH
  PATH=$BED/desk/.npm-global/bin:$short
  dock up Desk
  is "$(readlink "$BED/desk/.npm-global/bin/lawcheck")" "$BED/desk/.oma/bin/lawcheck" "the link"
  PATH=$short
  dock up Desk
  is "$(readlink "$BED/desk/.npm-global/bin/lawcheck")" "$BED/desk/.oma/bin/lawcheck" "the link on a shorter PATH"
  # A newer one with npm under another prefix, found where the older link is not on the PATH.
  by_npm lawcheck bin.cjs 3.0.0
  dock up Desk
  has "waits    lawcheck: On Desk lawcheck 3.0.0"
  gone "$BED/desk/.oma/bin/lawcheck"
  is "$(readlink "$BED/desk/.npm-global/bin/lawcheck")" "../lib/node_modules/lawcheck/dist/bin.cjs" "the older one of npm is back"
  PATH=$short
}

# The laptop has two copies: "fleet", where the lens comes to Attic and is committed, and "older", a worktree from before that.
two_copies() {
  fleet
  echo '{ "plugin": 1, "what": "A lens" }' | put Plugins/lens/plugin.json
  echo 'up() { launcher lens echo glass; }' | put Plugins/lens/linux.sh
  saved . "the lamp"
  git worktree add -q -b older "$BED/desk/older"
  swap Computers/Attic.json '"plugins": { ' '"plugins": { "lens": {}, '
}

an_older_copy_of_the_repository_changes_nothing() { # case
  two_copies
  saved . "the lens"
  dock up
  has "Reached: Attic, Desk"
  is "$(cat "$BED/attic/.oma/loading-dock/config/commit")" "$(git rev-parse HEAD)" "what attic keeps"
  is "$(grep -rl -e Marta -e "the lens" -e older -e desk/fleet "$BED/attic/.oma/loading-dock/config")" "" "more than the commit"
  git clone -q -b older . "$BED/desk/clone" 2>/dev/null
  before=$(all_of attic)
  for copy in older clone; do
    for word in plan up; do
      in_copy "$BED/desk/$copy" typed $word Attic
      is "$ended" 1 "the end of $word in the $copy"
      has "Not reached: Attic: it was last set up from a commit that this copy of the repository does not have"
      has "Type git pull in $(cd "$BED/desk/$copy" && pwd -P), or merge the main branch there, then loading-dock plan"
      hasnt "lens"
    done
  done
  same "$before" "$(all_of attic)" "an older copy changed attic"
  in_copy "$BED/desk/older" dock check Attic
  hasnt "Not reached"
  main=$(git rev-parse --abbrev-ref HEAD)
  git -C "$BED/desk/older" merge -q "$main"
  in_copy "$BED/desk/older" dock up Attic
  has "works    lamp, tape-names, lens"
}

up_does_nothing_with_what_is_not_committed() { # case
  two_copies
  dock plan Attic
  has "commit   first: Computers/Attic.json. Until that is committed, up does nothing on Attic"
  has "comes    lens"
  before=$(all_of attic)
  typed up Attic
  is "$ended" 1 "the end of up"
  has "Not reached: Attic: not committed yet: Computers/Attic.json. Nothing was done there"
  same "$before" "$(all_of attic)" "what is not committed changed attic"
  # What is not read for Desk keeps nobody there from it.
  dock up Desk
  is "$ended" 0 "up of another computer: $said"
  for one in Sets/Everyday.json Plugins/lens/linux.sh "Areas/Own work.json"; do
    saved . "all"
    echo >> "$one"
    typed plan Attic
    has "commit   first: "
    has "$one"
  done
  saved . "all"
  echo '{ "plugin": 1, "what": "Not named" }' | put Plugins/reel/plugin.json
  dock up Attic
  has "works    lamp, tape-names, lens"
}

up_sees_what_is_ignored_linked_or_leads_out() { # case
  two_copies
  mkdir Shared
  mv Sets/Everyday.json Shared/Everyday.json
  ln -s ../Shared/Everyday.json Sets/Everyday.json
  echo '*.log' > .gitignore
  saved . "the lens"
  # A Mac makes one in each folder that somebody opens, and none of them is sent.
  : > Plugins/lens/.DS_Store
  dock up Attic
  has "works    lamp, tape-names, lens"
  : > Plugins/lens/last.log
  typed plan Attic
  has "commit   first: Plugins/lens/last.log. Until"
  typed up Attic
  has "Not reached: Attic: not committed yet: Plugins/lens/last.log. Nothing was done there"
  rm Plugins/lens/last.log
  echo >> Shared/Everyday.json
  typed up Attic
  has "Not reached: Attic: not committed yet: Shared/Everyday.json. Nothing was done there"
  mv Shared/Everyday.json "$BED/desk/Everyday.json"
  ln -sf ../../Everyday.json Sets/Everyday.json
  saved . "a set from elsewhere"
  typed up Attic
  has "Sets/Everyday.json (it leads out of the repository)"
  rm Sets/Everyday.json
  cp "$BED/desk/Everyday.json" Sets/Everyday.json
  saved . "back"
  # A new folder is named once, and not each file in it.
  mkdir Plugins/lens/more
  : > Plugins/lens/more/one
  : > Plugins/lens/more/two
  typed plan Attic
  has "commit   first: Plugins/lens/more/. Until"
}

a_client_in_a_submodule_is_looked_at_in_there() { # case
  fleet
  client
  radio="Clients/Tallow Street Radio"
  mv "$radio" "$BED/radio"
  saved "$BED/radio" "the mixer"
  git init -q
  git -c protocol.file.allow=always submodule -q add "$BED/radio" "$radio" 2>/dev/null
  saved . "with the client"
  dock up Booth
  has "works    mixer, tape-names"
  echo more >> "$radio/Plugins/mixer/mixing/SKILL.md"
  typed up Booth
  has "Not reached: Booth: not committed yet: $radio/Plugins/mixer/mixing/SKILL.md. Nothing was done there"
  # Committed there, and not yet here.
  saved "$radio" "louder"
  typed plan Booth
  has "commit   first: $radio. Until"
  saved . "with the louder client"
  dock up Booth
  has "works    mixer, tape-names"
  # What nobody reads for Booth keeps nobody from it.
  echo note > "$radio/README.md"
  dock up Booth
  is "$ended" 0 "up beside a note of the client: $said"
}

a_commit_that_comes_while_the_cards_are_read_stops_up() { # case
  two_copies
  saved . "the lens"
  dock up Attic
  noted=$(cat "$BED/attic/.oma/loading-dock/config/commit")
  # In the moment in which the cards have been read, somebody types git pull.
  put "$BED/tools/find" <<'END'
#!/bin/sh
if [ -f "$BED/pulls" ]; then
  /bin/rm "$BED/pulls"
  git -C "$BED/desk/fleet" -c user.name=Marta -c user.email=marta@example.org commit -q --allow-empty -m "from elsewhere"
fi
PATH=/usr/bin:/bin exec find "$@"
END
  chmod +x "$BED/tools/find"
  for word in plan up; do
    : > "$BED/pulls"
    typed $word Attic
    gone "$BED/pulls"
    is "$ended" 1 "the end of $word"
    has "Not reached: Attic: the repository got another commit while it was read here"
  done
  is "$(cat "$BED/attic/.oma/loading-dock/config/commit")" "$noted" "what attic keeps"
  dock up Attic
  is "$ended" 0 "up after it: $said"
}

a_repository_without_a_commit_waits_for_the_first_and_one_without_git_goes_on() { # case
  fleet
  dock up Attic
  is "$ended" 0 "up without git"
  gone "$BED/attic/.oma/loading-dock/config/commit"
  git init -q
  dock up Attic
  has "Not reached: Attic: not committed yet: "
  saved . "the lamp"
  # Attic was set up without a commit, and the first one is noted.
  dock up Attic
  is "$(cat "$BED/attic/.oma/loading-dock/config/commit")" "$(git rev-parse HEAD)" "the first commit"
  mkdir "$BED/desk/unpacked"
  cp -R Areas Computers Plugins Sets "$BED/desk/unpacked"
  in_copy "$BED/desk/unpacked" dock up Attic
  has "this folder has no history, so nobody can tell whether it is older"
}

a_branch_waits_for_a_merge_and_a_way_back_is_a_new_commit() { # case
  two_copies
  saved . "the lens"
  dock up Attic
  echo note > "$BED/desk/older/README.md"
  saved "$BED/desk/older" "another branch"
  in_copy "$BED/desk/older" dock plan Attic
  has "this copy is older, or another branch"
  main=$(git rev-parse --abbrev-ref HEAD)
  git checkout -q --detach HEAD~1
  dock up Attic
  has "Not reached: Attic: it was last set up from a commit"
  git checkout -q "$main"
  git -c user.name=Marta -c user.email=marta@example.org revert --no-edit HEAD > /dev/null
  dock up Attic
  has "works    lamp, tape-names"
  gone "$BED/attic/.oma/bin/lens"
  # The history written anew has no commit that attic knows, and the note goes by hand.
  git checkout -q --orphan anew
  saved . "all anew"
  dock up Attic
  has "Not reached: Attic: it was last set up from a commit"
  rm "$BED/attic/.oma/loading-dock/config/commit"
  dock up Attic
  is "$ended" 0 "up after the note went: $said"
}

a_copy_with_half_a_history_is_told_how_to_get_the_rest() { # case
  two_copies
  saved . "the lens"
  dock up Attic
  saved . "one more"
  git clone -q --depth 1 "file://$BED/desk/fleet" "$BED/desk/short"
  in_copy "$BED/desk/short" dock plan Attic
  has "git fetch --unshallow, typed there, brings the rest"
  git -C "$BED/desk/short" fetch -q --unshallow
  in_copy "$BED/desk/short" dock up Attic
  is "$ended" 0 "up with the whole history: $said"
}

a_client_goes_by_the_history_of_the_whole_repository() { # case
  fleet
  client
  saved . "the mixer"
  git worktree add -q -b older "$BED/desk/older"
  saved . "Marta Quill moves"
  dock up Booth
  has "works    mixer, tape-names"
  is "$(cat "$BED/booth/.oma/loading-dock/config/commit")" "$(git rev-parse HEAD)" "what booth keeps"
  is "$(grep -rl -e "Marta Quill" -e "the mixer" -e example.org -e desk/fleet "$BED/booth/.oma/loading-dock")" "" "files with something of the repository"
  mkdir "$BED/sent"
  tar -xf "$BED/sent-booth.tar" -C "$BED/sent"
  is "$(tr -d '0-9a-f\n' < "$BED/sent/history")" "" "what is sent beside ids"
  in_copy "$BED/desk/older" dock up Booth
  has "Not reached: Booth: it was last set up from a commit"
  echo more >> "Clients/Tallow Street Radio/Plugins/mixer/mixing/SKILL.md"
  dock up Booth
  has "Not reached: Booth: not committed yet: Clients/Tallow Street Radio/Plugins/mixer/mixing/SKILL.md"
}

a_plan_counts_only_for_the_copy_it_was_typed_in() { # case
  two_copies
  saved . "the lens"
  main=$(git rev-parse --abbrev-ref HEAD)
  git -C "$BED/desk/older" merge -q "$main"
  typed plan Attic
  in_copy "$BED/desk/older" typed up Attic
  is "$ended" 1 "up after the plan of another copy"
  has "or only one from another copy of the repository"
  gone "$BED/attic/.oma/bin/lens"
  typed up Attic
  is "$ended" 0 "up after its own plan: $said"
}

several_up_at_once_never_work_side_by_side() { # case
  fleet
  echo 'up() { mkdir "$HOME/inside" || : > "$HOME/together"; skill tape-names; rmdir "$HOME/inside"; }' > Plugins/tape-names/linux.sh
  dock up Desk
  has "works    lamp, tape-names"
  # The lock of one that was cut stands there.
  (exit 0) &
  wait $!
  echo $! | put "$BED/desk/.oma/loading-dock/lock/number"
  for one in 1 2 3 4 5 6; do (typed up Desk; printf '%s\n' "$said" > "$BED/up-$one") & done
  wait
  gone "$BED/desk/together"
  is "$(cat "$BED"/up-* | grep -c -e '^Reached: Desk' -e 'an "up" is still at work there')" 6 "those that did it or were told"
  grep -q '^Reached: Desk' "$BED"/up-* || wrong "nobody got the lock"
  gone "$BED/desk/.oma/loading-dock/lock"
}

a_worktree_is_used_only_while_somebody_stands_in_it() { # case
  two_copies
  noted=$BED/desk/.oma/loading-dock/config/repository
  in_copy "$BED/desk/older" dock up Desk
  is "$(cat "$noted")" "$(pwd -P)" "the copy that is noted after up in a worktree"
  git clone -q . "$BED/desk/clone"
  in_copy "$BED/desk/clone" dock up Desk
  is "$(cat "$noted")" "$(pwd -P)" "the copy that is noted after up in a clone"
  # An older Loading Dock noted the worktree.
  echo "$BED/desk/older" > "$noted"
  in_copy "$BED" dock plan Attic
  has "comes    lens"
  saved . "the lens"
  dock up Desk
  is "$(cat "$noted")" "$(pwd -P)" "the note of before after up"
  rm -rf "$BED/desk/gone"
  echo "$BED/desk/gone" > "$noted"
  dock up Desk
  is "$(cat "$noted")" "$(pwd -P)" "the note after its copy was deleted"
}

what_goes_stands_first_in_plan() { # case
  fleet
  dock up Attic
  echo 0.0.0 > "$BED/attic/.oma/loading-dock/config/version"
  swap Sets/Everyday.json ', "tape-names": {}' ''
  swap Sets/Everyday.json warm cold
  dock plan Attic
  is "$(printf '%s\n' "$said" | sed -n 2p)" "* goes     tape-names" "the first line of Attic"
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

plan_names_who_uses_what_goes() { # case
  fleet
  echo '{ "plugin": 1, "what": "A bell", "settings": { "laptop": { "say": "where" }, "hosts": { "say": "who", "is": [] } } }' | put Plugins/bell/plugin.json
  echo 'up() { launcher bell echo ring; }' | put Plugins/bell/linux.sh
  cp Sets/Everyday.json "$BED/set"
  swap Sets/Everyday.json '"tape-names": {}' '"tape-names": {}, "bell": { "laptop": "Desk", "hosts": ["Attic=attic: garden", "Booth=booth"] }'
  dock up
  cp "$BED/set" Sets/Everyday.json
  dock plan
  has "* goes     bell, which other computers use from here: Attic, Booth"
  is "$(printf '%s\n' "$said" | grep -cxF '* goes     bell')" 1 "the line of the computer that only used it"
}

git_guard_goes_on_without_a_command_that_is_not_there_yet() { # case
  guarded
  cd "$BED/desk/fleet" || exit 1
  # Another plugin lays the file, and needs git-guard.
  echo '{ "plugin": 1, "looks": true, "what": "What is asked before git", "needs": ["git-guard"] }' | put Plugins/asks/plugin.json
  echo 'up() { [ ! -f "$HOME/ready" ] || { cp "$PLUGIN/ask" "$CACHE/ask"; chmod +x "$CACHE/ask"; lay "$CACHE/ask" ask; }; }' | put Plugins/asks/linux.sh
  printf '#!/bin/sh\necho "$*" >> "%s"\n' "$BED/asked" | put Plugins/asks/ask
  swap Sets/Everyday.json '"ai_signature": false } }' '"ai_signature": false, "before": "~/ask" }, "asks": {} }'
  : > "$BED/desk/ready"
  dock plan Desk
  has "~/ask, the command of the setting before, is not there or may not run"
  dock up Desk
  has "waits    git-guard: On Desk ~/ask, the command of the setting before, is not there or may not run, so git-guard does not ask it yet, and git goes on without it"
  has "works    basics, asks"
  hasnt "It needs git-guard first"
  gone "$BED/desk/.oma/git-guard/config/before"
  there "$BED/desk/ask"
  (cd "$BED/work" && guard status --porcelain; is "$ended" 0 "git without the command: $said")
  gone "$BED/asked"
  dock plan Desk
  has "again    git-guard: ~/ask is there now, and its setting comes"
  dock up Desk
  has "works    basics, git-guard, asks"
  (cd "$BED/work" && guard status --porcelain; is "$ended" 0 "git with the command: $said")
  is "$(cat "$BED/asked")" "status --porcelain" "what was asked"
  dock plan Desk
  hasnt "again    git-guard"
  # Another command that is not there leaves the one of before.
  swap Sets/Everyday.json '"~/ask"' '"~/other"'
  dock up Desk
  has "and ~/ask is asked as before"
  is "$(cat "$BED/desk/.oma/git-guard/config/before")" "~/ask" "the command that is asked"
  swap Sets/Everyday.json '"~/other"' '"other"'
  dock up Desk
  has "waits    git-guard: The setting before of git-guard, other, is not a whole path"
  dock check Desk
  hasnt "It needs git-guard first"
  # One that vanishes later still refuses.
  rm "$BED/desk/ask"
  (cd "$BED/work" && guard status; is "$ended" 128 "git after the command vanished")
}

# A plugin of Marta that lays the command ~/<its name>, and needs git-guard.
asker() {
  echo '{ "plugin": 1, "what": "What is asked before git", "needs": ["git-guard"] }' | put "Plugins/$1/plugin.json"
  echo "up() { cp \"\$PLUGIN/ask\" \"\$CACHE/ask\"; chmod +x \"\$CACHE/ask\"; lay \"\$CACHE/ask\" $1; }" | put "Plugins/$1/linux.sh"
  printf '#!/bin/sh\necho "%s $*" >> "%s"\n' "$1" "$BED/asked" | put "Plugins/$1/ask"
}

asks_set() { # before, the plugin that lays it
  lays=
  [ -z "$2" ] || lays=", \"$2\": {}"
  echo "{ \"plugins\": { \"git-guard\": { \"ai_signature\": false, \"before\": \"$1\" }$lays } }" > Sets/Everyday.json
}

git_works() { (cd "$BED/work" && guard status --porcelain; is "$ended" 0 "git $1: $said"); }

git_guard_moves_from_one_command_to_another_in_one_up() { # case
  guarded
  cd "$BED/desk/fleet" || exit 1
  asker first-ask
  asker second-ask
  asks_set "~/first-ask" first-ask
  dock up Desk
  dock up Desk
  has "works    basics, git-guard, first-ask"
  git_works "with the first command"
  is "$(cat "$BED/asked")" "first-ask status --porcelain" "what was asked"
  # The old one goes with its plugin, and the new one comes behind git-guard.
  asks_set "~/second-ask" second-ask
  dock up Desk
  gone "$BED/desk/first-ask"
  there "$BED/desk/second-ask"
  has "works    basics, second-ask"
  has "git-guard: ~/first-ask, which was asked before git, is not there any more or may not run, so nobody asks it"
  has "waits    git-guard: On Desk ~/second-ask, the command of the setting before, is not there or may not run, so git-guard does not ask it yet, and git goes on without it"
  git_works "between the two"
  dock check Desk
  has "waits    git-guard: On Desk ~/second-ask, the command of the setting before, is there now, and git-guard does not ask it yet: git goes on without it. The next loading-dock up Desk takes it"
  dock up Desk
  has "works    basics, git-guard, second-ask"
  git_works "with the second command"
  is "$(tail -1 "$BED/asked")" "second-ask status --porcelain" "what is asked now"
  # Its plugin goes, and the card goes on naming it.
  asks_set "~/second-ask" ""
  dock up Desk
  has "waits    git-guard: On Desk ~/second-ask"
  git_works "after the plugin of the command went"
}

git_guard_lets_go_of_a_command_that_a_later_plugin_takes_away() { # case
  guarded
  cd "$BED/desk/fleet" || exit 1
  asker first-ask
  asks_set "~/first-ask" first-ask
  dock up Desk
  dock up Desk
  has "works    basics, git-guard, first-ask"
  # The plugin stays, and its new script lays another file. git-guard was set up before it.
  swap Plugins/first-ask/linux.sh ' first-ask;' ' other-ask;'
  dock up Desk
  gone "$BED/desk/first-ask"
  there "$BED/desk/other-ask"
  has "works    basics, first-ask"
  is "$(printf '%s\n' "$said" | grep -c '^  waits    git-guard: ')" 1 "the lines of git-guard"
  git_works "after the file moved"
  asks_set "~/other-ask" first-ask
  dock up Desk
  has "works    basics, git-guard, first-ask"
  # Something that git-guard needs does not work, and its command goes.
  put Plugins/basics/plugin.json < "$here/Plugins/basics/plugin.json"
  echo 'check() { waits "Something is missing"; }' | put Plugins/basics/linux.sh
  asks_set "~/other-ask" ""
  dock up Desk
  gone "$BED/desk/other-ask"
  for word in up check; do
    [ $word = up ] || dock check Desk
    has "waits    git-guard: It needs basics first"
    has "waits    git-guard: On Desk ~/other-ask, the command of the setting before, is not there"
  done
  git_works "while basics waits"
}

git_guard_says_how_to_go_on_when_its_command_is_gone() { # case
  guarded
  cd "$BED/desk/fleet" || exit 1
  printf '#!/bin/sh\n' | put "$BED/desk/ask"
  chmod +x "$BED/desk/ask"
  asks_set "~/ask" ""
  dock up Desk
  has "works    basics, git-guard"
  rm "$BED/desk/ask"
  (cd "$BED/work" && guard status; is "$ended" 128 "git without the command")
  dock check Desk
  has "broken   git-guard: the command of the setting before, ~/ask, is not there or may not run, so git-guard runs no git. To mend it: put it there. Or loading-dock up Desk, and git goes on without it"
  has "the person commits it in a terminal of their own"
  dock plan Desk
  has "again    git-guard: ~/ask is not there any more or may not run, and its setting goes until it is"
  dock up Desk
  has "waits    git-guard: On Desk ~/ask"
  git_works "after up"
}

# The files that a page of the texts shows: each in a block of its own, behind a line that holds nothing but its path.
files_of() { # page, the system for the cards
  awk '
    /^```/ { if (inside) { inside = 0; path = "" } else if (path != "") inside = 1; next }
    inside { print path "\t" $0; next }
    /^`(Computers|Sets|Areas|Clients|Plugins)\/[^`]*`$/ { path = substr($0, 2, length($0) - 2); next }
    NF { path = "" }
  ' "$1" > "$BED/blocks"
  cut -f 1 "$BED/blocks" | sort -u > "$BED/paths"
  while IFS= read -r path; do rm -f "$path"; done < "$BED/paths"
  while IFS= read -r line; do
    path=${line%%"$(printf '\t')"*}
    mkdir -p "$(dirname "$path")"
    printf '%s\n' "${line#*"$(printf '\t')"}" >> "$path"
  done < "$BED/blocks"
  for path in Computers/*.json; do [ ! -f "$path" ] || swap "$path" '"system": "[a-z]*"' "\"system\": \"$2\""; done
}

# What the examples need besides: an area, a network, and a Node that Loading Dock brought.
around_an_example() {
  cd "$BED/desk/fleet" || exit 1
  echo '{ "area": 1, "name": "Own work", "kind": "own" }' | put "Areas/Own work.json"
  echo '{ "plugins": {} }' | put Sets/Everyday.json
  for one in basics node tailscale; do
    echo "{ \"plugin\": 1, \"looks\": true, \"what\": \"An invented $one\" }" | put Plugins/$one/plugin.json
    echo ':' | tee Plugins/$one/linux.sh > Plugins/$one/mac.sh
  done
  echo 'up() { launcher node echo the node of Loading Dock; }' | tee Plugins/node/linux.sh > Plugins/node/mac.sh
}

# The second "up" of an example changes nothing, and says nothing.
quiet() {
  before=$(all_of desk; all_of attic)
  dock up
  is "$ended" 0 "the end of the second up"
  is "$(printf '%s\n' "$said" | grep '^  [a-z-]*: ')" "" "lines about changes in the second up"
  same "$before" "$(all_of desk; all_of attic)" "the second up changed something"
}

network_of_attic() { # the names of the others
  mkdir -p "$BED/attic/.tools"
  {
    printf '{\n"Self": {\n"DNSName": "attic.example.ts.net.",\n"TailscaleIPs": [\n"192.0.2.1"\n]\n}'
    at=2
    for one; do
      printf ',\n"%s": {\n"DNSName": "%s.example.ts.net.",\n"TailscaleIPs": [\n"192.0.2.%s"\n]\n}' "$one" "$one" $at
      at=$((at + 1))
    done
    printf '\n}\n'
  } > "$BED/attic/.tools/status.json"
}

tape_desk_on() { # system
  around_an_example
  files_of "$here/skills/write-a-plugin/A service of one's own.md" "$1"
  network_of_attic desk phone
  echo here | put "$BED/web/127.0.0.1:4610"
  dock plan
  is "$ended" 0 "the end of plan"
  has "* opens    tape-desk: The list of your tapes, to the computers that you name in guests"
  has '* opens    tape-desk: guests is "Desk"'
  has "service tape-desk"
  has "port 4610"
  hasnt "unknown"
  dock up
  is "$ended" 0 "the end of up"
  has "opened port 4610 to the private network"
  has "waits    tape-desk: Type on Attic: ~/.oma/bin/tape-desk-key. It asks for the key of the tape archive"
  hasnt "broken"
  is "$(printf '%s\n' "$said" | grep -c '^  waits')" 1 "the lines that wait, and none of Desk"
  is "$(cat "$BED/attic/.oma/tape-desk/config/guests")" 192.0.2.2 "who may ask"
  # The line that check gives, typed on Attic.
  typed_key=$(echo invented-word | HOME=$BED/attic "$BED/attic/.oma/bin/tape-desk-key")
  case $typed_key in *invented-word*) wrong "the key is shown" ;; esac
  key=$BED/attic/.oma/tape-desk/data/local/key
  is "$(cat "$key")" invented-word "the key"
  is "$(ls -l "$key" | cut -c 1-10)" -rw------- "who may read the key"
  dock check
  hasnt "waits"
  hasnt "broken"
  is "$(grep -rl invented-word "$BED/desk" "$BED/attic" | sed "s|$BED/||")" attic/.oma/tape-desk/data/local/key "where the key lies"
  quiet
  hasnt "waits"
  gone "$BED/desk/.tools/running/tape-desk"
  gone "$BED/desk/.tools/doors"

  # What each side calls.
  printf '#!/bin/sh\nfor last; do :; done\necho "$last"\n' > "$BED/tools/curl"
  is "$(HOME=$BED/desk "$BED/desk/.oma/bin/tape-desk")" https://attic.example.ts.net:4610/tapes "what Desk calls"
  is "$(HOME=$BED/attic "$BED/attic/.oma/bin/tape-desk")" http://127.0.0.1:4610/tapes "what Attic calls"

  # A guest comes, and goes.
  swap Sets/Tapes.json '"Desk"\]' '"Desk", "Phone"]'
  dock up
  hasnt "closed port"
  is "$(paste -s -d , "$BED/attic/.oma/tape-desk/config/guests")" 192.0.2.2,192.0.2.3 "who may ask, with the phone"
  swap Sets/Tapes.json ', "Phone"\]' ']'
  dock up
  has "closed port 4610"
  has "opened port 4610"
  is "$(cat "$BED/attic/.oma/tape-desk/config/guests")" 192.0.2.2 "who may ask, without the phone"
  # Desk gets another address.
  network_of_attic phone desk
  dock check
  has "broken   tape-desk: a computer in guests has another address in the private network now"
  dock up
  is "$(cat "$BED/attic/.oma/tape-desk/config/guests")" 192.0.2.3 "the new address"

  for one in Attic Desk; do swap Computers/$one.json ', "Tapes"' ''; done
  dock up
  has "the key of the tape archive stays. To delete it, type on Attic: rm '"
  has "tape-desk: gone"
  gone "$BED/attic/.tools/running/tape-desk"
  is "$(cat "$BED/attic/.tools/doors")" "" "the open ports of attic"
  is "$(find "$BED/desk" "$BED/attic" -path '*tape-desk*' ! -type d ! -path '*/fleet/*' | sed "s|$BED/||")" attic/.oma/tape-desk/data/local/key "what is left"
}

the_service_in_the_text_stands_and_goes() { # case
  tape_desk_on linux
}

the_service_in_the_text_stands_and_goes_on_a_mac() { # case
  tape_desk_on macos
}

# The program of that service itself, with a Node of this computer and an invented archive. Without a Node there is nothing to run.
the_service_in_the_text_lets_in_only_its_guests() { # case
  [ -n "$real_node" ] || { echo "skipped: no Node here"; return 0; }
  cd "$BED/desk/fleet" || exit 1
  files_of "$here/skills/write-a-plugin/A service of one's own.md" linux
  echo 192.0.2.2 > "$BED/guests"
  put "$BED/ask.mjs" <<'END'
import http from "node:http";
import { rmSync, writeFileSync } from "node:fs";
const [program, socket, guests, key] = process.argv.slice(2);
globalThis.fetch = async (to, { headers }) => new Response(`${to} ${headers.authorization}\n`);
// The desk listens on a file in place of its port, so that tests side by side do not meet.
const listen = http.Server.prototype.listen;
const ready = new Promise((done) => {
  http.Server.prototype.listen = function (port, host) {
    console.log(port, host);
    return listen.call(this, socket, () => done(this));
  };
});
process.argv = ["node", program, "4610", guests, key, "https://archive.example/tapes"];
await import(program);
const desk = await ready;
const call = (headers, path = "/tapes") => new Promise((done) => http.get({ socketPath: socket, path, headers, agent: false }, (answer) => {
  let text = "";
  answer.on("data", (part) => { text += part; }).on("end", () => { console.log(answer.statusCode, text.trim()); done(); });
}));
await call({});
writeFileSync(key, "invented-word\n");
await call({});
await call({ "x-forwarded-for": "192.0.2.2" });
await call({ "x-forwarded-for": "192.0.2.9" });
await call({ "x-forwarded-for": ["192.0.2.9", "192.0.2.2"] });
await call({ "x-forwarded-for": "" });
await call({}, "/");
rmSync(guests);
await call({ "x-forwarded-for": "192.0.2.2" });
desk.close();
END
  said=$("$real_node" "$BED/ask.mjs" "$PWD/Plugins/tape-desk/program/desk.mjs" "$BED/s" "$BED/guests" "$BED/key" 2>&1)
  same "4610 127.0.0.1
502 The key is missing, or the archive does not answer.
200 https://archive.example/tapes Bearer invented-word
200 https://archive.example/tapes Bearer invented-word
403 This computer is not in guests.
403 This computer is not in guests.
403 This computer is not in guests.
404 Ask for /tapes.
502 The key is missing, or the archive does not answer." "$said" "what the desk answers"
}

rules_on() { # system
  around_an_example
  files_of "$here/skills/write-a-plugin/Rules, hooks and MCP servers.md" "$1"
  echo "{ \"computer\": 1, \"name\": \"Desk\", \"system\": \"$1\", \"works_for\": [\"Own work\"], \"sets\": [\"Everyday\"] }" > Computers/Desk.json
  client
  rm -r "Clients/Tallow Street Radio/Plugins"
  files_of "$here/skills/write-a-plugin/Rules, hooks and MCP servers.md" "$1"
  swap "Clients/Tallow Street Radio/Computers/Booth.json" '"system": "[a-z]*"' "\"system\": \"$1\""
  dock plan
  is "$ended" 0 "the end of plan"
  has "comes    tape-rules: The rules that every agent keeps"
  has "new      ~/.claude/rules/tapes.md, ~/.codex/AGENTS.md, ~/.copilot/copilot-instructions.md"
  has "(one of your own plugins, which crosses to this client's computer)"
  dock up
  is "$ended" 0 "the end of up"
  hasnt "broken"
  hasnt "waits"
  for file in .claude/rules/tapes.md .codex/AGENTS.md .copilot/copilot-instructions.md; do
    said=$(cat "$BED/attic/$file")
    has "Never play an original twice"
    has "- The harbour tapes are a gift"
    has "## On Attic"
    has "- The tape machine is loud"
    said=$(cat "$BED/desk/$file")
    has "- The harbour tapes are a gift"
    hasnt "## On"
    is "$(cat "$BED/booth/$file")" "$(cat Plugins/tape-rules/everywhere.md)" "the rules of the client's computer"
  done
  # What the page says of a crossing: no setting of Marta, and each file of the folder.
  is "$(grep -rl -e harbour -e 'tape machine' "$BED/booth")" "" "files with private rules at the client"
  echo "not for others" > Plugins/tape-rules/private.md
  dock up Booth
  there "$BED/booth/.oma/loading-dock/data/tape-rules/plugin/private.md"
  rm Plugins/tape-rules/private.md
  dock up
  quiet
  echo '{ "plugins": {} }' > Sets/Everyday.json
  swap Computers/Attic.json '"tape-rules": {.*' '} }'
  dock up
  has "tape-rules: gone"
  is "$(find "$BED/desk" "$BED/attic" -name 'tapes.md' -o -name AGENTS.md -o -name copilot-instructions.md)" "" "rules that are left"
}

the_rules_in_the_text_have_a_part_for_each_computer() { # case
  rules_on linux
}

the_rules_in_the_text_have_a_part_for_each_computer_on_a_mac() { # case
  rules_on macos
}

tools_on() { # system
  around_an_example
  files_of "$here/skills/write-a-plugin/Rules, hooks and MCP servers.md" "$1"
  echo '{ "plugins": { "tape-tools": {}, "tape-prices": {} } }' > Sets/Everyday.json
  swap Computers/Attic.json '"tape-rules": {.*' '"node": {} } }'
  echo '{ "theme": "dark", "hooks": { "SessionStart": [{ "hooks": [] }] } }' | put "$BED/attic/.claude/settings.json"
  dock plan
  is "$ended" 0 "the end of plan"
  has "field mcpServers.tape-prices in ~/.claude.json, field mcpServers.tape-prices in ~/.copilot/mcp-config.json, field mcp_servers.tape-prices.url in ~/.codex/config.toml, entry in hooks.SessionStart of ~/.claude/settings.json"
  hasnt "unknown"
  dock up
  is "$ended" 0 "the end of up"
  hasnt "broken"
  hasnt "waits"
  for one in claude codex copilot; do is "$(cat "$BED/attic/.tools/$one")" tape-tools@marta-tapes "the agent plugin in $one"; done
  there "$BED/attic/.codex/trusted"
  said=$(cat "$BED/attic/.claude.json") && has '"tape-prices": { "type": "http", "url": "https://prices.example/mcp" }'
  said=$(cat "$BED/attic/.copilot/mcp-config.json") && has '"tools": ["*"]'
  said=$(cat "$BED/attic/.codex/config.toml") && has 'https://prices.example/mcp'
  said=$(cat "$BED/attic/.claude/settings.json") && has "Prices are in the tool tape-prices." && has '"theme": "dark"' && has '{ "hooks": [] }'
  program=$BED/attic/.oma/tape-tools/program
  gone "$program/plugin.json"

  # The hook, as each program starts it.
  hook=$(_KEY=hooks.SessionStart.1.hooks.1.command value_at "$program/hooks/start.json")
  is "$(HOME=$BED/attic sh -c "$hook")" "Ask the tool tapes before you name a recording." "what a conversation hears"
  is "$(HOME=$BED/attic COPILOT_PLUGIN_ROOT=x sh -c "$hook")" '{"additionalContext":"Ask the tool tapes before you name a recording."}' "what one of Copilot hears"
  # The entry, with an older Node of the person first on the PATH.
  mkdir "$BED/older"
  printf '#!/bin/sh\necho an older node\n' > "$BED/older/node"
  chmod +x "$BED/older/node"
  entry=$(_KEY=mcpServers.tapes.args.2 value_at "$program/.claude-plugin/plugin.json")
  is "$(HOME=$BED/attic PATH=$BED/older:$PATH sh -c "$entry")" "the node of Loading Dock $program/server.mjs" "the Node that the entry starts"
  is "$(HOME=$BED/attic PATH=$BED/older:$PATH "$BED/attic/.oma/bin/tape-tools")" "an older node" "the Node without the entry's PATH"
  quiet

  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up
  has "tape-tools: gone"
  has "tape-prices: gone"
  is "$(cat "$BED/attic/.tools/claude" "$BED/attic/.tools/codex" "$BED/attic/.tools/copilot")" "" "agent plugins that are left"
  said=$(cat "$BED/attic/.claude/settings.json") && has '"theme": "dark"' && has '{ "hooks": [] }' && hasnt "Prices"
  is "$(grep -rl tape-prices "$BED/attic" "$BED/desk/.claude" "$BED/desk/.codex" "$BED/desk/.copilot" 2>/dev/null)" "" "files with the entry"
}

# A text out of a JSON file, as a program reads it. In _KEY lists count from 1.
value_at() {
  awk -v file="$1" -f "$FIELDS/json.awk" -f - <<'END'
BEGIN {
  while ((getline line < file) > 0) text = text line "\n"
  read_json(text, 1)
  print VALUE[1, ENVIRON["_KEY"]]
}
END
}

the_hook_and_the_servers_in_the_text_come_and_go() { # case
  tools_on linux
}

the_hook_and_the_servers_in_the_text_come_and_go_on_a_mac() { # case
  tools_on macos
}

the_mcp_server_in_the_text_answers() { # case
  [ -n "$real_node" ] || { echo "skipped: no Node here"; return 0; }
  cd "$BED/desk/fleet" || exit 1
  files_of "$here/skills/write-a-plugin/Rules, hooks and MCP servers.md" linux
  said=$("$real_node" Plugins/tape-tools/tools/server.mjs <<'END'
{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-06-18"}}
{"jsonrpc":"2.0","method":"notifications/initialized"}
{"jsonrpc":"2.0","id":2,"method":"tools/list"}
{"jsonrpc":"2.0","id":3,"method":"tools/call","params":{"name":"tapes"}}
{"jsonrpc":"2.0","id":4,"method":"resources/list"}
END
)
  is "$(printf '%s\n' "$said" | wc -l | tr -d ' ')" 4 "the answers"
  has '"id":1,"result":{"protocolVersion":"2025-06-18"'
  has '"name":"tapes"'
  has '1974, Harbour, 3'
  has 'There is no resources/list'
}

no_force_on() { # system
  around_an_example
  files_of "$here/Plugins/git-guard/Agent.md" "$1"
  echo "{ \"computer\": 1, \"name\": \"Desk\", \"system\": \"$1\", \"works_for\": [\"Own work\"], \"sets\": [\"Guards\"] }" | put Computers/Desk.json
  dock up Desk
  is "$ended" 0 "the end of up"
  has "works    no-force, basics, git-guard"
  before=$(all_of desk)
  dock up Desk
  is "$(printf '%s\n' "$said" | grep '^  [a-z-]*: ')" "" "lines about changes in the second up"
  same "$before" "$(all_of desk)" "the second up changed something"
  git init -q "$BED/work"
  git init -q --bare "$BED/tape.git"
  cd "$BED/work" || exit 1
  git remote add origin "$BED/tape.git"
  saved . start
  guard status
  is "$ended" 0 "status: $said"
  hasnt "Marta"
  guard push -q origin HEAD:push
  is "$ended" 0 "a push: $said"
  for one in -f --force; do
    guard push $one origin HEAD:other
    is "$ended" 128 "a forced push"
    has "Nobody pushes by force here. Ask Marta"
    has "git-guard: not run"
  done
  is "$(git -C "$BED/tape.git" for-each-ref --format='%(refname:short)')" push "the branches over there"
  cd "$BED/desk/fleet" || exit 1
  echo '{ "plugins": { "git-guard": {} } }' > Sets/Guards.json
  dock up Desk
  has "no-force: gone"
  gone "$BED/desk/.oma/bin/no-force"
  gone "$BED/desk/.oma/git-guard/config/before"
}

the_command_before_git_in_the_text_refuses_a_forced_push() { # case
  no_force_on linux
}

the_command_before_git_in_the_text_refuses_a_forced_push_on_a_mac() { # case
  no_force_on macos
}

# --- jobs -------------------------------------------------------------------------------------------------------------

# tape-count is set to run at six on Attic, by a plugin that looks.
counted_tapes() { # system
  tapes
  swap Computers/Attic.json '"tape-names": {}' '"tape-count": {}'
  [ "${1:-linux}" = linux ] || swap Computers/Attic.json linux macos
  echo '{ "plugin": 1, "looks": true, "what": "Counts the tapes" }' | put Plugins/tape-count/plugin.json
  counts_at 06:00 'sh "$PLUGIN/count.sh" "it'"'"'s 5%" "\$HOME <&"'
  echo '. "$PLUGIN/linux.sh"' > Plugins/tape-count/mac.sh
  echo 'printf "%s\n" "$@" > "$HOME/counted"; echo "counted $#"; [ ! -f "$HOME/no-tapes" ]' > Plugins/tape-count/count.sh
  units=$BED/attic/.config/systemd/user
  [ "${1:-linux}" = linux ] || units=$BED/attic/Library/LaunchAgents
  set_now=$BED/attic/.tools/running/tape-count
  [ "${1:-linux}" != linux ] || set_now=$set_now.timer
}

counts_at() { echo "up() { job tape-count $1 $2; }" > Plugins/tape-count/linux.sh; }

# The words of the unit that was laid, one a line, as systemd or launchd reads them.
words_of_job() {
  if [ -f "$units/tape-count.plist" ]; then
    sed -n 's/.*<array>\(.*\)<\/array>.*/\1/p' "$units/tape-count.plist" | sed 's/<\/string><string>/\
/g; s/^<string>//; s/<\/string>$//' | sed 's/&lt;/</g; s/&amp;/\&/g'
  else
    sed -n 's/^ExecStart=\/usr\/bin\/env "\(.*\)"$/\1/p' "$units/tape-count.service" | sed 's/" "/\
/g' | sed 's/\$\$/$/g; s/%%/%/g; s/\\\(.\)/\1/g' | sed '1s/^/\/usr\/bin\/env\
/'
  fi
}

run_the_job() {
  words_of_job > "$BED/words"
  set --
  while IFS= read -r word; do set -- "$@" "$word"; done < "$BED/words"
  said=$(HOME=$BED/attic "$@" 2>&1)
  ended=$?
}

a_job_comes_and_goes() { # system
  counted_tapes $1
  dock plan Attic
  has "new      job tape-count"
  hasnt "tape-count.timer"
  gone "$units"
  dock up Attic
  has "tape-count: set tape-count to run at 06:00"
  has "works    tape-count"
  there "$set_now"
  gone "$BED/attic/counted"
  before=$(all_of attic)
  dock up Attic
  hasnt "tape-count: "
  same "$before" "$(all_of attic)" "the second up changed something"
  # Something else of the plugin that changes is no reason to set it anew.
  still attic
  timer=$(ls -lin "$set_now")
  echo '# more' >> Plugins/tape-count/count.sh
  dock up Attic
  hasnt "set tape-count"
  is "$(ls -lin "$set_now")" "$timer" "the timer after another change"
  counts_at 2h 'sh "$PLUGIN/count.sh"'
  dock up Attic
  has "set tape-count to run every 2h"
  gone "$BED/attic/counted"
  dock check Attic
  has "works    tape-count"
  rm "$set_now"
  dock check Attic
  has "broken   tape-count: tape-count is not set to run. To mend it: loading-dock up Attic"
  dock up Attic
  has "works    tape-count"
  there "$set_now"
  swap Computers/Attic.json '"tape-count": {}' ''
  dock plan Attic
  has "* goes     tape-count"
  dock up Attic
  has "tape-count: gone"
  gone "$set_now"
  is "$(ls -A "$units")" "" "what is left of the units"
}

a_job_on_linux_comes_and_goes() { # case
  a_job_comes_and_goes linux
  is "$(find "$BED/attic/.local/share/systemd" -type f)" "" "the stamp of the timer"
}

a_job_on_a_mac_comes_and_goes() { # case
  a_job_comes_and_goes macos
}

a_job_says_its_time_as_each_system_wants_it() { # case
  counted_tapes
  dock up Attic
  has "works    tape-count"
  timer=$units/tape-count.timer
  is "$(grep -c -x -e 'OnCalendar=\*-\*-\* 06:00:00' -e Persistent=true "$timer")" 2 "a time of the day on Linux"
  # What was missed before the timer was made is not made up for.
  there "$BED/attic/.local/share/systemd/timers/stamp-tape-count.timer"
  counts_at 10m true
  dock up Attic
  is "$(grep -c -x -e OnActiveSec=10m -e OnUnitInactiveSec=10m "$timer")" 2 "a wait on Linux"
  is "$(grep -c -e OnCalendar -e Persistent "$timer")" 0 "a time of the day beside a wait"
  same "$(cat "$timer")" "$(cat "$set_now")" "the timer that is set is an old one"
  counted_tapes macos
  counts_at 08:09 true
  dock up Attic
  plist=$units/tape-count.plist
  is "$(grep -c '<key>Hour</key><integer>8</integer><key>Minute</key><integer>9</integer>' "$plist")" 1 "a time of the day on a Mac"
  is "$(grep -c -e RunAtLoad -e KeepAlive "$plist")" 0 "what would start it at once"
  counts_at 2h true
  dock up Attic
  is "$(grep -c '<key>StartInterval</key><integer>7200</integer>' "$plist")" 1 "a wait on a Mac"
  same "$(cat "$plist")" "$(cat "$set_now")" "the agent that is set is an old one"
}

a_job_with_a_wrong_time_or_name_lays_nothing() { # case
  counted_tapes
  before=$(like attic)
  for time in 24:00 6:00 06:60 0m 07m 10 10s 1d '""' '"10m 2h"'; do
    counts_at "$time" true
    dock up Attic
    has "broken   tape-count: the job tape-count cannot run at \"$(echo "$time" | tr -d '"')\". To mend it: in the script of tape-count say a time of the day, as 06:00, or how long to wait, as 10m or 2h"
    gone "$units"
  done
  counts_at 10m ''
  dock up Attic
  has "broken   tape-count: the job tape-count has nothing to start"
  for name in Tape tape.count tape_count '"tape count"' -tape; do
    echo "up() { job $name 10m true; }" > Plugins/tape-count/linux.sh
    dock up Attic
    has "broken   tape-count: a job cannot be named \"$(echo "$name" | tr -d '"')\""
    gone "$units"
  done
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

a_job_whose_last_run_failed_is_broken() { # case
  for system in linux macos; do
    counted_tapes $system
    dock up Attic
    mkdir -p "$BED/attic/.tools/failed" "$BED/attic/.tools/now"
    failed=$BED/attic/.tools/failed/tape-count
    reads="~/.oma/tape-count/cache/tape-count.log"
    [ $system = macos ] || { failed=$failed.service reads="journalctl --user -u tape-count"; }
    echo 1 > "$failed"
    dock check Attic
    has "broken   tape-count: the last run of tape-count failed. To mend it: read why on Attic: $reads"
    hasnt "is not set to run"
    if [ $system = macos ]; then
      : > "$BED/attic/.tools/now/tape-count"
      dock check Attic
      has "works    tape-count"
      rm "$BED/attic/.tools/now/tape-count"
      echo 0 > "$failed"
      dock check Attic
      has "works    tape-count"
      echo 1 > "$failed"
    fi
    # What it runs now has not failed yet.
    counts_at 10m true
    dock up Attic
    has "works    tape-count"
    swap Computers/Attic.json '"tape-count": {}' ''
    dock up Attic
    has "tape-count: gone"
  done
}

a_job_of_a_mac_waits_for_somebody_at_the_screen() { # case
  counted_tapes macos
  mkdir -p "$BED/attic/.tools"
  : > "$BED/attic/.tools/no-screen"
  dock up Attic
  has "waits    tape-count: Sign in at the screen of Attic"
  hasnt broken
  gone "$set_now"
  rm "$BED/attic/.tools/no-screen"
  dock up Attic
  has "works    tape-count"
  there "$set_now"
}

a_job_names_a_program_outside_its_path_by_the_whole_path() { # case
  for system in linux macos; do
    counted_tapes $system
    counts_at 10m 'TAPES=3 wick'
    outside=$PATH
    dock up Attic
    has "broken   tape-count: the job tape-count starts wick, which is found neither in the PATH of a service nor in that of this run"
    wick_in "$BED/nvm/bin"
    dock plan Attic
    has "again    tape-count: it has to name a program by another path now"
    dock up Attic
    has "works    tape-count"
    is "$(words_of_job | tail -n 1)" "$(cd "$BED/nvm/bin" && pwd -P)/wick" "the program"
    is "$(cat "$units"/tape-count.* | grep -c ":/usr/bin:/bin:$(cd "$BED/nvm/bin" && pwd -P)[\"<]")" 1 "the end of its PATH"
    export PATH="$outside"
    dock up Attic
    hasnt "set tape-count"
    swap Computers/Attic.json '"tape-count": {}' ''
    dock up Attic
    rm -r "$BED/nvm"
  done
}

# The same job, which somebody set by hand.
job_by_hand() { # system
  counted_tapes $1
  dock up Attic
  mkdir "$BED/by-hand"
  cp "$units"/tape-count.* "$BED/by-hand"
  loaded=$(cat "$set_now")
  swap Computers/Attic.json '"tape-count": {}' ''
  dock up Attic
  rm -f "$BED/attic/.tools/running/"*.ending
  mkdir -p "$units"
  cp "$BED/by-hand"/* "$units"
  printf '%s\n' "$loaded" > "$set_now"
  swap Computers/Attic.json 'plugins": {  }' 'plugins": { "tape-count": {} }'
}

a_job_that_stands_the_same_is_taken_over() { # case
  for system in linux macos; do
    job_by_hand $system
    still attic
    before=$(whole_of attic)
    dock plan Attic
    has "takes    tape-count: 1 thing stands here already and is the same"
    dock takes Attic
    is "$said" "$(printf 'will\tjob\ttape-count\ttape-count')" "the thing"
    same "$before" "$(whole_of attic)" "a look changed something"
    before=$(ls -lin "$set_now" "$units")
    dock up Attic
    has "works    tape-count"
    hasnt "set tape-count"
    same "$before" "$(ls -lin "$set_now" "$units")" "it was set anew"
    dock takes Attic
    is "$said" "$(printf 'did\tjob\ttape-count\ttape-count')" "what was taken"
    # What stood here goes only after a yes, also when its plugin stays.
    echo 'up() { :; }' > Plugins/tape-count/linux.sh
    typed up Attic
    has "no plan has shown what stands above with *"
    dock plan Attic
    is "$(printf '%s\n' "$said" | grep '^\*')" "* goes     job tape-count, which stood here before Loading Dock and is no longer part of tape-count" "what goes"
    typed up Attic
    gone "$set_now"
    is "$(ls -A "$units")" "" "the units after it went"
    rm -r "$BED/by-hand"
    swap Computers/Attic.json '"tape-count": {}' ''
    dock up Attic
  done
}

# Started by hand, or out of another folder of systemd: no file stands where the job would lie.
a_job_waits_for_a_service_of_its_name_that_runs() { # case
  counted_tapes linux
  mkdir -p "$BED/attic/.tools/running"
  : > "$BED/attic/.tools/running/tape-count"
  dock plan Attic
  has "other    service tape-count"
  has "it runs, and not out of ~/.config/systemd/user/tape-count.service"
  dock up Attic
  has "waits    tape-count: On Attic a service tape-count runs already, and Loading Dock did not start it. Take it off, or give this job another name"
  there "$BED/attic/.tools/running/tape-count"
  gone "$BED/attic/.config/systemd/user/tape-count.timer"
}

a_job_that_is_other_makes_way_and_comes_back() { # case
  for system in linux macos; do
    job_by_hand $system
    rm "$set_now"
    dock plan Attic
    unsigned
    has "other    job tape-count
                        it is set up the same, and is not set to run"
    hasnt "same     job"
    hasnt "new      job"
    dock up Attic
    has "waits    tape-count: On Attic the job tape-count is there already and is not set to run"
    printf '%s\n' "$loaded" > "$set_now"
    one=$units/tape-count.timer
    [ $system = linux ] || one=$units/tape-count.plist
    if [ $system = linux ]; then swap "$one" 06:00 07:00; else swap "$one" '<integer>6<' '<integer>7<'; fi
    cp "$one" "$set_now"
    before=$(cat "$units"/tape-count.*)
    dock plan Attic
    is "$(signs | wc -l | tr -d ' ')" 1 "the signs"
    typed up Attic $(signs)
    has "set tape-count to run at 06:00"
    has "works    tape-count"
    is "$(grep -c -e '06:00' -e '<integer>6<' "$set_now")" 1 "the time that is set"
    swap Computers/Attic.json '"tape-count": {}' ''
    dock plan Attic
    has "It puts back what stood there before: job tape-count"
    dock up Attic
    has "again as it was"
    same "$before" "$(cat "$units"/tape-count.*)" "the units after it went"
    same "$(cat "$one")" "$(cat "$set_now")" "what is set after it went"
    rm -r "$BED/by-hand" "$units" "$set_now"
  done
}

a_service_becomes_a_job_and_a_service_again() { # case
  for system in linux macos; do
    counted_tapes $system
    runs=$BED/attic/.tools/running/tape-count
    echo 'up() { service tape-count sh "$PLUGIN/count.sh"; }' > Plugins/tape-count/linux.sh
    dock up Attic
    there "$runs"
    counts_at 10m true
    dock up Attic
    has "stopped tape-count"
    has "works    tape-count"
    there "$set_now"
    [ $system = macos ] || gone "$runs"
    echo 'up() { service tape-count sh "$PLUGIN/count.sh"; }' > Plugins/tape-count/linux.sh
    dock up Attic
    has "took the job tape-count off"
    has "works    tape-count"
    there "$runs"
    [ $system = macos ] || { gone "$set_now"; gone "$units/tape-count.timer"; }
    dock check Attic
    has "works    tape-count"
    swap Computers/Attic.json '"tape-count": {}' ''
    dock up Attic
    has "tape-count: gone"
  done
}

cut_job() {
  export CUT=$1
  typed up Attic
  unset CUT
  [ $ended != 0 ] || : > "$all/whole-$1"
  dock up Attic
  is "$ended" 0 "the end of up after a cut at $1"
  has "works    tape-count"
  gone "$BED/attic/counted"
  same "$whole" "$(like attic)" "after a cut at $1 it is not whole"
}

before_a_job() { # system, first
  one_agent
  counted_tapes $1
  if [ "$2" = changed ]; then dock up Attic; counts_at 10m true; fi
  typed plan Attic
}

a_cut_while_a_job_is_laid() { # system, new or changed
  whole=$(BED=$BED/cut-0; before_a_job $1 $2; typed up Attic; like attic)
  moments before_a_job cut_job 4 $1 $2
}

a_cut_while_a_job_comes_is_mended_by_up() { # case
  a_cut_while_a_job_is_laid linux new
}

a_cut_while_the_time_of_a_job_changes_is_mended_by_up() { # case
  a_cut_while_a_job_is_laid linux changed
}

a_cut_while_the_time_of_a_job_changes_on_a_mac_is_mended_by_up() { # case
  a_cut_while_a_job_is_laid macos changed
}

# --- what a setting takes ---------------------------------------------------------------------------------------------

# What the script of a plugin would get, or why there is nothing. A card with the settings, put together without a computer.
settings_by() { # plugin, settings, system
  rm -rf "$BED/part" "$BED/at"
  mkdir -p "$BED/part/given" "$BED/at"
  printf '{ "computer": 1, "name": "Desk", "system": "%s", "plugins": { "%s": { %s } } }\n' "${3:-linux}" "$1" "$2" > "$BED/one.json"
  LC_ALL=C awk -v root=. -v own=. -v public="$here" -v card="$BED/one.json" -v out="$BED/part" \
    -f "$here/programs/json.awk" -f "$here/programs/part.awk" > "$BED/part/card" || { sed -n 's/^stop.//p' "$BED/part/card"; return; }
  why=$(LC_ALL=C awk -v file="$here/Plugins/$1/plugin.json" -v given="$BED/part/given/$1" -v out="$BED/at" \
    -f "$here/programs/json.awk" -f "$here/programs/plugin.awk")
  if [ -n "$why" ]; then printf '%s\n' "${why#stop?}"; else cat "$BED/at/settings"; fi
}

a_setting_in_its_new_form_gives_the_very_file_of_the_old_one() { # case
  while IFS='|' read -r plugin old new; do
    case $plugin in
      concierge) more=', "laptop": "Desk"' ;;
      front-desk) more=', "page": "https://desk.example.ts.net:4600", "desk_on": "Desk", "person": "Marta Quill"' ;;
      *) more= ;;
    esac
    before=$(settings_by "$plugin" "$old$more")
    case $before in *=*) ;; *) wrong "$plugin with $old: $before" ;; esac
    same "$before" "$(settings_by "$plugin" "$new$more")" "$plugin with $new"
    key=${old#\"}
    echo "$plugin ${key%%\"*}" >> "$BED/tried"
  done <<'END'
antigravity|"ask": "false"|"ask": false
claude-code|"ask": "false"|"ask": false
claude-code|"memory": "false"|"memory": false
claude-code|"context": "200000"|"context": 200000
claude-code|"effort": "high"|"effort": ["high"]
codex|"ask": "false"|"ask": false
codex|"memory": "false"|"memory": false
codex|"context": "200000"|"context": 200000
copilot|"ask": "false"|"ask": false
copilot|"memory": "false"|"memory": false
copilot|"skill_room": "40000"|"skill_room": 40000
copilot|"effort": "max"|"effort": ["max"]
copilot|"context": "long_context"|"context": ["long_context"]
grok|"ask": "false"|"ask": false
grok|"memory": "false"|"memory": false
caretaker|"door": "4747"|"door": 4747
caretaker|"door_names": "true"|"door_names": true
caretaker|"more": []|"more": {}
caretaker|"more": ["tell.jobs=false", "limits.disk_free_gb=60", "tidy.leave=[\"~/films\", \"~/tapes\"]", "notes={}"]|"more": { "tell": { "jobs": false }, "limits": { "disk_free_gb": 60 }, "tidy": {"leave":["~/films","~/tapes"]}, "notes": { } }
engine-room|"port": "4600"|"port": 4600
engine-room|"cores": "0"|"cores": 0
engine-room|"of_others": "2"|"of_others": 2
engine-room|"last": "true"|"last": true
engine-room|"more": ["name=\"attic\"", "secret_files=[\"~/.netrc\"]", "own_programs=[{\"program\": \"python3.12\", \"memory_gb\": 30}]"]|"more": { "name": "attic", "secret_files": [ "~/.netrc" ], "own_programs": [ { "program": "python3.12", "memory_gb": 30 } ] }
front-desk|"talks": "true"|"talks": true
records-room|"store": "true"|"store": true
concierge|"may": ["Attic={\"sites\": [\"https://garden.example\"], \"scripts\": {\"new-tools\": [\"days\"]}}", "Booth={}"]|"may": { "Attic": { "sites": ["https://garden.example"], "scripts": { "new-tools": ["days"] } }, "Booth": {} }
t3-code|"worker": "400000"|"worker": 400000
t3-code|"route": "true"|"route": true
t3-code|"service": "true"|"service": true
t3-code|"phone": "true"|"phone": true
t3-code|"more": ["workflowsEnabled=false", "environmentName=\"Marta's \\\"Attic\\\", é = 1\"", "providerInstances.codex.config.binaryPath=\"~/.local/bin/codex\"", "providerModelPreferences.codex.\"tape-5.6\".hidden=true"]|"more": { "workflowsEnabled": false, "environmentName": "Marta's \"Attic\", é = 1", "providerInstances": { "codex": { "config": { "binaryPath": "~/.local/bin/codex" } } }, "providerModelPreferences": { "codex": { "tape-5.6": { "hidden": true } } } }
END
  for one in "$here"/Plugins/*/plugin.json; do
    plugin=$(basename "$(dirname "$one")")
    sed -n 's/^ *"\([a-z_]*\)": *{.*"takes":.*/\1/p' "$one" | sed "s/^/$plugin /"
  done | sort > "$BED/typed"
  same "$(cat "$BED/typed")" "$(sort -u "$BED/tried")" "the settings that say what they take, and those tried here"
}

a_public_setting_takes_no_other_value_than_its_script_did() { # case
  while IFS='|' read -r plugin given says; do
    is "$(settings_by "$plugin" "$given")" "$plugin $says stands there" "$plugin with $given"
  done <<'END'
caretaker|"door": "x"|takes a port from 1 to 65535, or nothing, as door, and "x"
caretaker|"door": 0|takes a port from 1 to 65535, or nothing, as door, and "0"
caretaker|"door": 65536|takes a port from 1 to 65535, or nothing, as door, and "65536"
caretaker|"door": [4747, 4748]|takes one value as door, and a list
caretaker|"door_names": ""|takes true or false as door_names, and ""
caretaker|"door_names": 1|takes true or false as door_names, and "1"
claude-code|"ask": "no"|takes false, or nothing, as ask, and "no"
claude-code|"effort": "max"|takes low, medium, high or xhigh, or nothing, as effort, and "max"
claude-code|"context": -1|takes a whole number, or nothing, as context, and "-1"
engine-room|"last": "yes"|takes true or false, or nothing, as last, and "yes"
engine-room|"cores": 1.5|takes a whole number, or nothing, as cores, and "1.5"
records-room|"store": null|takes true or false as store, and "null"
END
  # What was nothing stays nothing.
  for one in 'caretaker|"door": ""' 'caretaker|"door": []' 'engine-room|"last": ""' 'agent-desktops|"port": ""'; do
    case $(settings_by "${one%%|*}" "${one#*|}") in *=*) ;; *) wrong "$one is refused" ;; esac
  done
}

typed_lamp() { # what stands in its plugin.json as settings
  fleet
  echo "{ \"plugin\": 1, \"what\": \"A lamp\", \"settings\": { $1 } }" | put Plugins/lamp/plugin.json
  echo 'up() { printf "%s\n" "$shade" > "$CACHE/shade"; lay "$CACHE/shade" .config/lamp/shade; }' | put Plugins/lamp/linux.sh
  echo '{ "plugins": {} }' > Sets/Everyday.json
}

lamp_with() { swap Computers/Attic.json '"lamp": {.*} } }' "\"lamp\": { $1 } } }"; }

a_wrong_kind_of_value_stops_plan_and_up_before_anything_runs() { # case
  typed_lamp '"shade": { "say": "how dark it is", "takes": "number", "is": 5 }, "rooms": { "say": "their ports", "takes": "port", "is": [] },
    "word": { "say": "a long key", "takes": ["velvet", "tallow"], "is": "", "secret": true }'
  empty=$(all_of attic)
  while IFS='|' read -r given says; do
    lamp_with "$given"
    for word in plan up; do
      typed $word Attic
      is "$ended" 1 "the end of $word with $given"
      has "$says"
      same "$empty" "$(all_of attic)" "$word with $given changed something"
    done
  done <<'END'
"shade": "dark"|lamp takes a whole number as shade, and "dark" stands there
"rooms": [4600, "hall"]|lamp takes a port from 1 to 65535 as rooms, and "hall" stands there
"shade": { "hall": 4 }|lamp takes a text, a number or a list as shade
END
  lamp_with '"word": "linen"'
  typed plan Attic
  has "lamp takes velvet or tallow, or nothing, as word, and something else stands there"
  hasnt linen
  lamp_with '"shade": 7, "rooms": ["4600", 4601], "word": "velvet"'
  dock up Attic
  has "works    lamp"
  is "$(cat "$BED/attic/.config/lamp/shade")" 7 "the number"
  swap Plugins/lamp/plugin.json '"takes": "number"' '"takes": "colour"'
  typed plan Attic
  has 'lamp says that shade takes "colour". There are true or false, number, port, fields, entries, and a list of words'
}

# Its new plugin.json is kept there, and nothing else is other.
laid_on_attic() { all_of attic | grep -v 'data/lamp/plugin/plugin.json:'; }

a_plugin_that_only_says_what_it_takes_is_no_other_one() { # case
  typed_lamp '"shade": { "say": "how dark it is", "is": 5 }, "word": { "say": "a word", "is": "" }, "more": { "say": "further fields", "is": [] }'
  lamp_with '"shade": "7", "more": ["tape.speed=19", "tape.label=\\"A, B\\""]'
  dock up Attic
  has "works    lamp"
  before=$(laid_on_attic)
  swap Plugins/lamp/plugin.json '"say": "how dark it is"' '"say": "how dark it is", "takes": "number"'
  swap Plugins/lamp/plugin.json '"say": "a word"' '"say": "a word", "takes": ["velvet", "tallow"]'
  swap Plugins/lamp/plugin.json '"say": "further fields"' '"say": "further fields", "takes": "fields"'
  dock plan Attic
  has "stays    lamp"
  hasnt changes
  # Nor does the new form on the card change anything.
  lamp_with '"shade": 7, "more": { "tape": { "speed": 19, "label": "A, B" } }'
  dock plan Attic
  has "stays    lamp"
  hasnt changes
  dock up Attic
  same "$before" "$(laid_on_attic)" "the new form changed something"
}

a_setting_in_braces_names_what_it_cannot_take() { # case
  while IFS='|' read -r given says; do
    said=$(settings_by caretaker "$given")
    has "$says"
    hasnt velvet
  done <<'END'
"more": { "a=b": "velvet" }|caretaker has a name in more that is empty, or holds a =, a ", a \ or a control character
"more": { "": "velvet" }|caretaker has a name in more that is empty
"more": { "a": { "b\u001dc": "velvet" } }|a key there holds a control character
"more": { "tell": { "jobs": 1, "jobs": "velvet" } }|plugins.caretaker.more.tell.jobs stands there twice
"more": { "tape": { "apiKey": "velvet" } }|caretaker has tape.apiKey in more, which looks like a password or a key
"more": { "tape": { "authorization": ["velvet"] } }|caretaker has tape.authorization in more, which looks like a password or a key
"more": { "tape": [ { "name": "TAPE_KEY", "value": "velvet" } ] }|caretaker has tape in more, which looks like a password or a key
"more": { "tape": [ { "name": "SHELF", "sensitive": true } ] }|caretaker has tape in more, which looks like a password or a key
"more": { "tape": { "password": 19740312 } }|caretaker has tape.password in more, which looks like a password or a key
"more": ["tell.jobs=false", { "a": "velvet" }]|entry 2 of more stands in { } or [ ]
"then": { "thread": "velvet" }|caretaker takes a text, a number or a list as then
"data": { "a": "velvet" }|caretaker takes a text, a number or a list as data
"shelf": { "a": "velvet" }|caretaker knows no setting shelf
"tell.jobs": { "a": "velvet" }|a key there holds a dot: plugins.caretaker.tell.jobs
END
  has "Write each name by itself"
}

a_card_takes_the_place_of_the_whole_more_of_a_set() { # case
  typed_lamp '"shade": { "say": "further fields", "takes": "fields", "is": [] }'
  echo '{ "plugins": { "lamp": { "shade": ["tape.speed=19", "tape.side=1"] } } }' > Sets/Everyday.json
  lamp_with '"shade": { "tape": { "speed": 38 } }'
  dock up Attic
  is "$(cat "$BED/attic/.config/lamp/shade")" "tape.speed=38" "an object over a list"
  echo '{ "plugins": { "lamp": { "shade": { "tape": { "speed": 19, "side": 1 } } } } }' > Sets/Everyday.json
  lamp_with '"shade": ["tape.speed=38"]'
  dock up Attic
  is "$(cat "$BED/attic/.config/lamp/shade")" "tape.speed=38" "a list over an object"
  lamp_with ''
  dock up Attic
  is "$(cat "$BED/attic/.config/lamp/shade")" "tape.speed=19
tape.side=1" "the object of the set alone"
}
