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

# The functions of the core, and those that some scripts call: "<file> <function>" a line. Text between quotes counts too, because
# a script may stand in it.
functions_in() { sed -n 's/^ *\([a-z_][a-z_0-9]*\)() .*/\1/p' "$@" | sort -u; }

called_in() { # a file with the functions, the scripts
  known=$1
  shift
  awk -v from="$known" '
    BEGIN { while ((getline one < from) > 0) known[one] = 1 }
    /^[ \t]*#/ { next }
    {
      line = $0
      while (match(line, /[A-Za-z0-9_]+/)) {
        word = substr(line, RSTART, RLENGTH)
        before = RSTART > 1 ? substr(line, RSTART - 1, 1) : " "
        line = substr(line, RSTART + RLENGTH)
        if ((word in known) && before !~ /[$={.\/-]/ && line !~ /^[=.\/-]/) print FILENAME, word
      }
    }' "$@" | sort -u
}

# What a plugin may call is the same for a plugin of the list and for one of the person. This list only gets shorter.
no_plugin_calls_an_inner_function_of_the_core() { # case
  of_the_core > "$BED/core"
  functions_in "$BED/core" | grep '^_' > "$BED/inner"
  (cd "$here/Plugins" && called_in "$BED/inner" $(find . -name '*.sh' | sed 's|^\./||' | sort)) > "$BED/calls"
  # Both are to be built anew, and then these go.
  cat > "$BED/still" <<'END'
engine-room/linux.sh _cannot_be_kept
engine-room/linux.sh _edit
engine-room/linux.sh _hold_as
engine-room/linux.sh _link_above
engine-room/linux.sh _no_yes_behind_a_link
engine-room/linux.sh _not_kept
engine-room/linux.sh _replaced
engine-room/linux.sh _service_state
engine-room/linux.sh _sign
engine-room/linux.sh _start_again
engine-room/linux.sh _sum_of
engine-room/linux.sh _version_in
front-desk/linux.sh _behind
front-desk/linux.sh _cannot_be_kept
front-desk/linux.sh _door_leads
front-desk/linux.sh _hold_as
front-desk/linux.sh _link_above
front-desk/linux.sh _no_yes_behind_a_link
front-desk/linux.sh _not_kept
front-desk/linux.sh _on_path
front-desk/linux.sh _plain_path
front-desk/linux.sh _reach
front-desk/linux.sh _replaced
front-desk/linux.sh _sign_link
front-desk/linux.sh _tailscale
front-desk/linux.sh _take_row
front-desk/linux.sh _unreadable
END
  while read -r one name; do
    grep -qxF "$one $name" "$BED/still" || wrong "Plugins/$one calls $name, which is for the core alone. The skill write-a-plugin names what a plugin may call"
  done < "$BED/calls"
  while read -r one name; do
    grep -qxF "$one $name" "$BED/calls" || wrong "Plugins/$one no longer calls $name. Take that line off the list in this test"
  done < "$BED/still"
}

# "off" and "withdraw" of a plugin run the script that its last "up" left, with the helpers of today.
scripts_of_before_find_each_function_that_they_call() { # case
  of_the_core > "$BED/core"
  functions_in "$BED/core" > "$BED/functions"
  # What the scripts of 0.0.27 to 0.0.31 call, for a copy without the history.
  cat > "$BED/called" <<'END'
_agreed _behind _bring_commit _call_off _cannot_be_kept _commit_with _door_leads _edit _get _hold_as _is_as_read _is_json
_is_older _is_ours _is_whole _lay_aside _link_above _listed _look _made _no_yes_behind_a_link _not_kept _note _on_path _our_node
_own_aside _plain _plain_path _put _put_back _reach _replaced _service_off _service_runs _service_state _service_waits _short
_sign _sign_link _stands_at _start_again _stays_on _stops_after_20 _sum_of _tailscale _take _take_row _there _told _unreadable
_version_in _was_set _whole_copy _why_unread act addresses_of agent agent_plugin archive at_commit awaits bare block bring broken
brought check close_doors codex_fields did differs door dropped fetch fields have in_network in_the_way installer item job
keep_link keeps_config knows lacks launcher lay leads_to_ours leans_on leave link link_to_ours look_at names_other_node
npm_command number off one_write only others own_command own_program own_service own_since past quoted reaches runs see service
skill stands state take_left taken taken_over theirs undo unit up waits was whole
END
  tr ' ' '\n' < "$BED/called" | sed 's/^/before /' > "$BED/calls"
  for tag in $("$git" -C "$here" tag -l 'v0.0.*' 2>/dev/null); do
    [ "${tag##*.}" -ge 27 ] || continue
    mkdir "$BED/$tag"
    "$git" -C "$here" archive "$tag" programs helpers Plugins | tar -xf - -C "$BED/$tag"
    cat "$BED/$tag"/programs/run "$BED/$tag"/programs/*.sh "$BED/$tag"/helpers/*.sh > "$BED/core.then"
    functions_in "$BED/core.then" > "$BED/then"
    (cd "$BED/$tag" && called_in "$BED/then" $(find Plugins -name '*.sh')) | sed "s/^/$tag:/" >> "$BED/calls"
  done
  while read -r one name; do
    grep -qxF "$name" "$BED/functions" || wrong "$one calls $name, and the core has it no more"
  done < "$BED/calls"
}

# A script of before may have a function of its own with a name that came later, and it would stand in the place of ours.
the_core_calls_no_helper_that_came_after_the_scripts_of_before() { # case
  for one in "$here"/programs/run "$here"/programs/*.sh "$here"/helpers/*.sh; do
    grep -v '^ *#' "$one" | grep -nE '(^|[;&|({!]|then|do|else|if|while|until) *(short|value_of|plain|made|as_made|says|stop|is_older|stays_on|yes_to|in_time)( |;|\)|$)' |
      grep -vE '[|] while ' > "$BED/calls" && wrong "${one##*/} calls one: $(cat "$BED/calls")"
  done
  true
}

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

what_the_core_knew_of_a_public_plugin_each_plugin_can_say() { # case
  fleet
  echo '{ "plugin": 1, "what": "A lamp", "beside_card": true, "joins_network": true, "settings": {},
    "opens": "The lamp joins the network." }' | put Plugins/lamp/plugin.json
  put Plugins/lamp/linux.sh <<'END'
up() { cp "$PLUGIN/person.md" "$CACHE/word"; lay "$CACHE/word" .config/lamp/word; echo "ends the light in the attic" > "$ON/ends-work"; }
END
  echo '{ "plugins": {} }' > Sets/Everyday.json
  swap Computers/Attic.json '"lamp": {.*} } }' '"lamp": {} } }'
  echo 'Dim after ten.' > Computers/Attic.md
  dock plan Attic
  hasnt "The lamp joins the network"
  dock up Attic
  is "$(cat "$BED/attic/.config/lamp/word")" "Dim after ten." "what stands beside the card"
  rm Computers/Attic.md
  swap Computers/Attic.json '"lamp": {} }' '}'
  dock plan Attic
  has "* means    lamp: ends the light in the attic"
}

no_public_plugin_is_known_by_its_name_in_the_core() { # case
  for one in "$here"/Plugins/*/; do basename "$one"; done > "$BED/names"
  # Words of the core too, programs of others that a helper runs, and the agent programs that it brings things to.
  grep -vxE 'claude-code|antigravity|grok|node|docker|codex|copilot|tools|basics|documents|awake|tailscale' "$BED/names" > "$BED/asked"
  sed '/^[[:space:]]*#/d' "$here"/programs/* "$here"/helpers/* | grep -F -f "$BED/asked" | grep -vF 'bin/caretaker' > "$BED/known" || :
  is "$(cat "$BED/known")" "" "what the core says of a public plugin"
}
