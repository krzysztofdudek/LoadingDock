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
