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
  : > "$BED/copies"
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

copilot_reads_its_own_folder_again_when_ours_goes() { # case
  old_press
  rm "$BED/tools/copilot" "$BED/tools/codex"
  mv "$BED/tools/claude" "$BED/tools/copilot"
  echo old > "$BED/old-lamp/lamp.sh"
  dock plan Attic
  typed up Attic $(signs)
  has "works    tape-press"
  is "$(cat "$BED/attic/.tools/copilot.markets")" "lamp-market	$BED/attic/.oma/tape-press/program" "the marketplace of ours"
  everything_goes
  dock up Attic
  has "gave copilot its own lamp back"
  is "$(cat "$BED/attic/.tools/copilot.markets")" "lamp-market	$BED/old-lamp" "the marketplace that came back"
  is "$(grep -c '"lamp@lamp-market": true' "$BED/attic/.copilot/settings.json")" 1 "the plugin that came back"
}

copilot_lets_go_of_ours_and_gets_its_own_back() { # case
  : > "$BED/copies"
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
