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
  has "Attic
  broken   it is always on, and it does not answer"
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
