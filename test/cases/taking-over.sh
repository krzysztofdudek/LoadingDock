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

another_node_is_read_from_the_service_of_a_mac_too() { # case
  printf '#!/bin/sh\necho v24.0.0\n' > "$BED/node"
  mkdir -p "$BED/oma/bin"
  printf '#!/bin/sh\ncase $1 in -p) echo /ours/bin/node ;; *) echo v24.0.0 ;; esac\n# %s\n' "$BED/oma/node/program/bin/node" > "$BED/oma/bin/node"
  chmod +x "$BED/oma/bin/node"
  printf '<key>PATH</key><string>/a/bin/node</string></dict>\n    <string>/theirs/bin/node</string><string>/x.ts</string>\n' > "$BED/theirs"
  printf '    <string>/ours/bin/node</string><string>/x.ts</string>\n' > "$BED/mine"
  said=$(OMA=$BED/oma LOOK=; read_helpers; for one in theirs mine; do ! names_other_node "$BED/$one" || echo $one; done)
  is "$said" theirs "which of the two starts another node"
}
