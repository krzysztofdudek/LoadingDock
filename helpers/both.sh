# What the scripts of the plugins may call, the same on both systems. What differs lies in linux.sh and mac.sh.
#
# A plugin's settings are variables here too, with small letters. So every name in this folder that is not a function
# begins with _ or has capitals, or it would overwrite one of them.

_tab=$(printf '\t')

# --- what a script says -----------------------------------------------------------------------------------------------

did()    { CHANGED=yes; printf '  %s: %s\n' "$NAME" "$1"; }
broken() { printf 'broken\t%s. To mend it: %s\n' "$1" "$2" >> "$ANSWER"; }
waits()  { printf 'waits\t%s\n' "$1" >> "$ANSWER"; }
have()   { command -v "$1" >/dev/null 2>&1; }

# A path the way a person writes it: ~/.config.
_short() {
  case $1 in
    "$HOME"/*) printf '~%s' "${1#"$HOME"}" ;;
    *) printf '%s' "$1" ;;
  esac
}

# Whether a line of the list is there from before, or from this run.
_listed() { grep -qsxF "$1" "$ON/made" "$ON/now"; }

# --- the list of what was made ----------------------------------------------------------------------------------------
# One line for each thing, such as "service<tab>front-desk". It is written before the thing is made, so a cut leaves
# nothing that is on no list. "now" is the list of this run, "made" that of the runs before.

_note() {
  grep -qxF "$1" "$ON/now" 2>/dev/null || printf '%s\n' "$1" >> "$ON/now"
}

_made() {
  cat "$ON/now" "$ON/made" 2>/dev/null | awk '!seen[$0]++ { line[++n] = $0 } END { while (n) print line[n--] }'
}

_split() {
  _kind=${1%%"$_tab"*}
  _thing=${1#*"$_tab"}
  case $_thing in
    *"$_tab"*) _more=${_thing#*"$_tab"}; _thing=${_thing%%"$_tab"*} ;;
    *) _more= ;;
  esac
}

# Whether a thing of the list is there.
_there() {
  _split "$1"
  case $_kind in
    file) [ -e "$_thing" ] ;;
    service) _service_runs "$_thing" ;;
    door) _door_is_open "$_thing" ;;
    agent) ! have "$_thing" || agent "$_thing" there "${_more%"$_tab"*}" "${_more#*"$_tab"}" </dev/null 2>/dev/null ;;
    field | codex) _field_is_ours "$_kind" "$_thing" "$_more" ;;
    block | end) _which "$_kind"; _block_is_ours "$_thing" ;;
    item) [ -e "$_thing" ] && _has_item "$_thing" "${_more%%"$_tab"*}" "${_more#*"$_tab"}" ;;
    *) true ;;
  esac
}

# Takes one thing of the list off.
_take() {
  _split "$1"
  case $_kind in
    file)
      [ -e "$_thing" ] || return 0
      if _is_ours "$_thing"; then
        rm -f "$_thing"
        rmdir "$(dirname "$_thing")" 2>/dev/null || :
        did "deleted $(_short "$_thing")"
      else
        did "left $(_short "$_thing"), because somebody has changed it"
      fi ;;
    service) _service_off "$_thing"; did "stopped $_thing" ;;
    door) ! _door_is_open "$_thing" || { _door_off "$_thing"; did "closed port $_thing"; } ;;
    agent)
      have "$_thing" || return 0
      [ "$_thing" != codex ] || _distrust "${_more#*"$_tab"}@${_more%"$_tab"*}"
      agent "$_thing" off "$PROGRAM" "${_more%"$_tab"*}" "${_more#*"$_tab"}" </dev/null >/dev/null 2>&1 || :
      did "took ${_more#*"$_tab"} out of $_thing" ;;
    field | codex) _put_back "$_kind" "$_thing" "$_more" ;;
    block | end) _which "$_kind"; _take_block "$_thing" ;;
    item) _take_item "$_thing" "$_more" ;;
  esac
}

undo() {
  _made > "$CACHE/undo"
  while IFS= read -r _line; do _take "$_line"; done < "$CACHE/undo"
}

# --- files ------------------------------------------------------------------------------------------------------------
# Beside the list lies a copy of every file as it was written. A file that differs from its copy is somebody else's by now.

_is_ours() {
  cmp -s "$1" "$ON/files$1" || cmp -s "$1" "$ON/files$1.next"
}

lay() {
  _to=$2
  case $_to in /*) ;; *) _to=$HOME/$_to ;; esac
  if [ -e "$_to" ] || [ -L "$_to" ]; then
    if ! _listed "file$_tab$_to"; then
      waits "On $COMPUTER $(_short "$_to") is there already, and Loading Dock did not write it. Take it in, or move it away"
      return 1
    elif ! _is_ours "$_to"; then
      waits "On $COMPUTER somebody has changed $(_short "$_to"). Take the change in, or move the file away"
      return 1
    fi
  fi
  _note "file$_tab$_to"
  _copy=$ON/files$_to
  if [ -f "$_to" ] && cmp -s "$1" "$_to"; then
    [ ! -f "$_copy.next" ] || { cp "$1" "$_copy"; rm "$_copy.next"; }
    return 0
  fi
  # The copy comes first and under a second name, so that a cut leaves a file that equals one of the two.
  mkdir -p "$(dirname "$_to")" "$(dirname "$_copy")"
  cp "$1" "$_copy.next"
  cp "$1" "$_to.new"
  [ ! -x "$1" ] || chmod +x "$_to.new"
  mv -f "$_to.new" "$_to"
  mv -f "$_copy.next" "$_copy"
  did "wrote $(_short "$_to")"
}

launcher() {
  _name=$1
  shift
  {
    echo '#!/bin/sh'
    printf 'exec'
    for _word; do printf " '%s'" "$(printf '%s' "$_word" | sed "s/'/'\\\\''/g")"; done
    printf ' "$@"\n'
  } > "$CACHE/$_name.launcher"
  chmod +x "$CACHE/$_name.launcher"
  lay "$CACHE/$_name.launcher" ".oma/bin/$_name"
}

# Whether this computer has a command of that name from somebody else.
taken() {
  _at=$(command -v "$1") || return 1
  ! _listed "file$_tab$_at"
}

# --- bringing things --------------------------------------------------------------------------------------------------

fetch() {
  if [ ! -d "$PROGRAM/.git" ]; then
    rm -rf "$PROGRAM" "$PROGRAM.new"
    git clone -q "$1" "$PROGRAM.new" </dev/null
    mv "$PROGRAM.new" "$PROGRAM"
  fi
  if ! git -C "$PROGRAM" cat-file -e "$2^{commit}" 2>/dev/null; then
    git -C "$PROGRAM" fetch -q "$1" "+refs/heads/*:refs/remotes/origin/*" --tags </dev/null
  fi
  _wanted=$(git -C "$PROGRAM" rev-parse "$2^{commit}")
  if [ "$(cat "$PROGRAM/.git/loading-dock" 2>/dev/null)" != "$_wanted" ]; then
    git -C "$PROGRAM" checkout -q --force --detach "$_wanted"
    echo "$_wanted" > "$PROGRAM/.git/loading-dock"
    did "brought $1 at $2"
  fi
}

archive() {
  [ -n "$2" ] || { broken "nobody wrote down the sum of $1" "add it to the settings of $NAME"; return 1; }
  [ "$(cat "$PROGRAM/.archive" 2>/dev/null)" != "$2" ] || return 0
  curl -fsSL "$1" -o "$CACHE/archive" </dev/null
  _sum=$(_sum_of "$CACHE/archive")
  if [ "$_sum" != "$2" ]; then
    printf '  %s: the sum of what came is "%s", and "%s" was written down\n' "$NAME" "$_sum" "$2"
    broken "$1 is not the file it should be" "leave it, and tell the person that this address gives out something else than before"
    return 1
  fi
  rm -rf "$PROGRAM.new" "$PROGRAM.open"
  mkdir -p "$PROGRAM.open"
  case $1 in
    *.zip) unzip -q "$CACHE/archive" -d "$PROGRAM.open" </dev/null ;;
    *) tar -xzf "$CACHE/archive" -C "$PROGRAM.open" ;;
  esac
  # Some makers put all into one folder, and some do not.
  _only=$(ls -A "$PROGRAM.open")
  if [ -d "$PROGRAM.open/$_only" ]; then mv "$PROGRAM.open/$_only" "$PROGRAM.new"; rmdir "$PROGRAM.open"
  else mv "$PROGRAM.open" "$PROGRAM.new"
  fi
  echo "$2" > "$PROGRAM.new/.archive"
  rm -rf "$PROGRAM" "$CACHE/archive"
  mv "$PROGRAM.new" "$PROGRAM"
  did "brought $1"
}

installer() {
  curl -fsSL "$2" -o "$CACHE/installer" </dev/null
  _note installer
  if ! "$1" "$CACHE/installer" </dev/null > "$CACHE/installer.txt" 2>&1; then
    broken "the installer from $2 failed" "read $(_short "$CACHE/installer.txt") on $COMPUTER, then loading-dock up $COMPUTER"
    return 1
  fi
  did "ran the installer from $2"
}

# Whether this plugin ran an installer. What was there before it stays when the plugin goes.
brought() { _listed installer; }

# --- services ---------------------------------------------------------------------------------------------------------

# One that dies at once runs for a moment too, and its system starts it again and again.
_look_again() {
  sleep 3
  if _service_runs "$1"; then did "started $1"
  else broken "$1 stopped right after its start" "read why, as the skill look-after says"
  fi
}

# --- agent programs ---------------------------------------------------------------------------------------------------

_some_agent() {
  for _agent in $AGENTS; do
    if have "$_agent"; then return 0; fi
  done
  waits "There is no agent program on $COMPUTER yet that could take $1. When its sets name one, see first what that waits for. Else name one, such as claude-code"
  return 1
}

agent_plugin() {
  _market=$(awk -v file="$PROGRAM/.claude-plugin/marketplace.json" -f "$TOOLS/json.awk" -f "$TOOLS/marketplace.awk")
  _some_agent "$1"
  for _agent in $AGENTS; do
    have "$_agent" || continue
    _line="agent$_tab$_agent$_tab$_market$_tab$1"
    if ! _listed "$_line" && _there "$_line"; then
      waits "On $COMPUTER $_agent has the agent plugin $1 already, and Loading Dock did not put it there. Take it out of $_agent, when this one may stand in its place"
      return 1
    fi
    _note "$_line"
    if [ -z "$CHANGED" ] && _there "$_line"; then
      [ "$_agent" != codex ] || _trust "$1@$_market"
      continue
    fi
    agent "$_agent" add "$PROGRAM" "$_market" "$1" </dev/null > "$CACHE/$_agent.txt" 2>&1 || :
    if _there "$_line"; then
      did "gave $1 to $_agent"
      [ "$_agent" != codex ] || _trust "$1@$_market"
    else
      broken "$_agent did not take the agent plugin $1" "read $(_short "$CACHE/$_agent.txt") on $COMPUTER"
    fi
  done
}

skill() {
  _some_agent "$1"
  for _agent in $AGENTS; do
    have "$_agent" || continue
    (cd "$PLUGIN" && find "$1" -type f) > "$CACHE/skill"
    while IFS= read -r _file; do lay "$PLUGIN/$_file" "$(agent "$_agent" skills)/$_file"; done < "$CACHE/skill"
  done
}

# --- single fields of a file that the program and the person write too ------------------------------------------------
# fields <file> <key> <value>… sets fields of a JSON file. A key is a path such as permissions.defaultMode, and a value
# is written as it stands in JSON; "quoted" makes one of a text. A key written as name=value says that the program
# leaves the field out when it holds that value, so a missing one counts as that. codex_fields does the same with the
# config of Codex, through Codex itself.
# On the list stands "field<tab>file<tab>key". Beside the list lies what stood there before, and what was set.

quoted() { printf '"%s"' "$(printf '%s' "$1" | sed 's/[\\"]/\\&/g')"; }

fields()       { _set field "$@"; }
codex_fields() { _set codex .codex/config.toml "$@"; }

_set() {
  _how=$1
  _file=$2
  case $_file in /*) ;; *) _file=$HOME/$_file ;; esac
  shift 2
  _judge "$@" || return 1
  _write "$@"
}

# Before anything is written: when one field has to wait, none is set.
_judge() {
  while [ $# -ge 2 ]; do
    _look "$_how" "$_file" "$1" || { _unreadable "$_file"; return 1; }
    _new=$(_plain "$2")
    if [ -z "$_now" ] || [ "$_now" = "$_new" ] || [ "$_now" = "$(_plain "$_default")" ]; then
      :
    elif ! _listed "$_how$_tab$_file$_tab$_key"; then
      waits "On $COMPUTER the field $_key in $(_short "$_file") is set already, and Loading Dock did not set it. Take its value into the settings, or remove it"
      return 1
    elif ! _was_set; then
      waits "On $COMPUTER somebody has changed the field $_key in $(_short "$_file"). Take the change in, or remove the field"
      return 1
    fi
    shift 2
  done
}

_write() {
  while [ $# -ge 2 ]; do
    _look "$_how" "$_file" "$1"
    _new=$(_plain "$2")
    _entry="$_how$_tab$_file$_tab$_key"
    if ! _listed "$_entry"; then
      # What holds already is somebody else's, and stays when the plugin goes.
      if [ "$_now" = "$_new" ]; then shift 2; continue; fi
      mkdir -p "${_record%/*}"
      printf '%s' "$_raw" > "$_record.before"
      printf '%s' "$_default" > "$_record.default"
      # Codex keeps a table that it had to make for a field, also when the field is gone. Which ones those are.
      [ "$_how" != codex ] || _no_tables "$_file" "$_key" > "$_record.tables"
      [ -e "$_file" ] || : > "${_record%/*}/.new"
    fi
    _note "$_entry"
    if [ "$_now" = "$_new" ]; then
      [ "$_now" = "$(cat "$_record.ours" 2>/dev/null)" ] || printf '%s' "$_new" > "$_record.ours"
    else
      printf '%s' "$_new" > "$_record.next"
      _put "$_how" "$_file" "$_key" "$2" || return 1
      mv -f "$_record.next" "$_record.ours"
      did "set $_key in $(_short "$_file")"
    fi
    shift 2
  done
}

# The tables around a key that are not there, the inner one first.
_no_tables() {
  _around=$2
  while :; do
    case $_around in *.*) _around=${_around%.*} ;; *) return 0 ;; esac
    [ -n "$(_get codex "$1" "$_around")" ] || echo "$_around"
  done
}

# Sets _key, _default, _record, _raw (what stands there) and _now (the same on one line, or the default).
_look() {
  _key=${3%%=*}
  _default=
  case $3 in *=*) _default=${3#*=} ;; esac
  _record=$ON/fields$2/$_key
  [ -n "$_default" ] || _default=$(cat "$_record.default" 2>/dev/null || :)
  _raw=$(_get "$1" "$2" "$_key") || return 1
  if [ -n "$_raw" ]; then _now=$(_plain "$_raw")
  else _now=$(_plain "$_default")
  fi
}

# Whether what stands there is what was set here. "next" is what a cut may have left.
_was_set() {
  [ "$_now" = "$(cat "$_record.ours" 2>/dev/null)" ] || [ "$_now" = "$(cat "$_record.next" 2>/dev/null)" ]
}

_plain() {
  [ -n "$1" ] || return 0
  _VALUE=$1 awk -v op=plain -f "$TOOLS/json.awk" -f "$TOOLS/field.awk"
}

# The value of a field, or nothing. Fails when the file cannot be read.
_get() {
  _source=$2
  if [ "$1" = codex ]; then
    _codex_config || return 1
    _source=$WORK/codex.json
  fi
  [ -e "$_source" ] || return 0
  _FILE=$_source _KEY=$3 LC_ALL=C awk -v op=get -f "$TOOLS/json.awk" -f "$TOOLS/field.awk"
}

# An empty value takes the field away.
_put() {
  if [ "$1" = codex ]; then
    _codex config/batchWrite "{\"edits\":[{\"keyPath\":\"$3\",\"value\":${4:-null},\"mergeStrategy\":\"replace\"}]}" > "$WORK/codex.said" || {
      broken "Codex did not take $3" "read what it says: $(cat "$WORK/codex.said" 2>/dev/null)"
      return 1
    }
    rm -f "$WORK/codex.json"
    return 0
  fi
  _op=set
  [ -n "$4" ] || _op=del
  _edit $_op "$2" "$3" "$4" "$ON/fields$2/$3.parents"
}

# _edit <op> <file> <key> <value> <where it says what was made around it>
_edit() {
  _real=$(_behind "$2")
  _ends=yes
  [ ! -s "$_real" ] || [ -z "$(tail -c 1 "$_real")" ] || _ends=
  mkdir -p "$(dirname "$_real")"
  _FILE=$_real _KEY=$3 _VALUE=$4 _ENDS=$_ends _PARENTS=$5 LC_ALL=C \
    awk -v op="$1" -f "$TOOLS/json.awk" -f "$TOOLS/field.awk" > "$WORK/field" || return 1
  [ ! -f "$_real" ] || cp -p "$_real" "$_real.new"
  cat "$WORK/field" > "$_real.new"
  mv -f "$_real.new" "$_real"
}

# A link to a file stays a link: what is renamed is the file behind it.
_behind() {
  _at=$1
  while [ -L "$_at" ]; do
    _next=$(readlink "$_at")
    case $_next in /*) _at=$_next ;; *) _at=$(dirname "$_at")/$_next ;; esac
  done
  printf '%s' "$_at"
}

_unreadable() {
  broken "$(_short "$1") cannot be read, so nothing in it was changed" "mend the file with the person, then loading-dock up $COMPUTER"
}

_field_is_ours() {
  _look "$1" "$2" "$3" 2>/dev/null || return 1
  [ -n "$_now" ] && _was_set
}

# Whether a field was set here, and its file cannot be read now. Without Codex its config does nothing.
_field_is_unread() {
  [ "$1" = field ] || have codex || return 1
  ! _look "$1" "$2" "$3" 2>/dev/null && [ -f "$_record.ours" ]
}

# What "check" says of a field that does not hold what was set.
_field_is_off() {
  if ! _look "$1" "$2" "$3"; then _unreadable "$2"
  elif [ -z "$_now" ]; then broken "the field $3 in $(_short "$2") is gone" "loading-dock up $COMPUTER"
  else waits "On $COMPUTER somebody has changed the field $3 in $(_short "$2"). Take the change in, or remove the field"
  fi
}

_put_back() {
  if ! _look "$1" "$2" "$3"; then
    did "left $3 in $(_short "$2"), because the file cannot be read"
    return 0
  fi
  _before=$(cat "$_record.before" 2>/dev/null || :)
  if [ -n "$_now" ] && _was_set; then
    if [ -n "$_raw$_before" ]; then
      _put "$1" "$2" "$3" "$_before" || return 0
      did "put $3 in $(_short "$2") back"
    fi
  elif [ -n "$_raw" ] && [ "$_now" != "$(_plain "$_before")" ]; then
    did "left $3 in $(_short "$2"), because somebody has changed it"
  fi
  [ "$1" != field ] || _drop_new "$2" "${_record%/*}/.new"
  if [ -f "$_record.tables" ]; then
    while IFS= read -r _around; do
      [ "$(_plain "$(_get codex "$2" "$_around")")" != "{}" ] || _put codex "$2" "$_around" "" || :
    done < "$_record.tables"
  fi
  rm -f "$_record.tables"
  rm -f "$_record.before" "$_record.default" "$_record.ours" "$_record.next" "$_record.parents"
}

# --- marked blocks in a shell file of the person ----------------------------------------------------------------------
# block <file> <text> puts it at the top: a shell file may return early, and what the person says further down holds over
# it. With "end" behind the text it goes to the end, for what has to come after all that the person says. Each plugin has
# its own marks, and nothing outside of them is touched. Beside the list lies the block as it was written.

# Sets _mark and _copies for the kind "block" or "end".
_which() {
  case $1 in
    end) _mark="$NAME, at the end" _copies=$ON/ends ;;
    *) _mark=$NAME _copies=$ON/blocks ;;
  esac
}

_block() { sed -n "/^# >>> loading-dock: $_mark >>>\$/,/^# <<< loading-dock: $_mark <<<\$/p" "$1" 2>/dev/null; }

_without_block() { sed "/^# >>> loading-dock: $_mark >>>\$/,/^# <<< loading-dock: $_mark <<<\$/d" "$1"; }

_ends_with_block() { [ "$(tail -n 1 "$1")" = "# <<< loading-dock: $_mark <<<" ]; }

_block_is_ours() {
  _block "$1" | cmp -s - "$_copies$1" || _block "$1" | cmp -s - "$_copies$1.next"
}

block() {
  _to=$1
  case $_to in /*) ;; *) _to=$HOME/$_to ;; esac
  _where=block
  [ "${3:-}" != end ] || _where=end
  _which $_where
  _entry="$_where$_tab$_to"
  _store=$_copies$_to
  printf '# >>> loading-dock: %s >>>\n%s\n# <<< loading-dock: %s <<<\n' "$_mark" "$2" "$_mark" > "$WORK/block"
  _old=
  if [ -n "$(_block "$_to")" ]; then
    if ! _listed "$_entry" || ! _block_is_ours "$_to"; then
      waits "On $COMPUTER somebody has changed the block of $NAME in $(_short "$_to"). Take the change in, or remove the block"
      return 1
    fi
    _old=yes
    _note "$_entry"
    if _block "$_to" | cmp -s - "$WORK/block" && { [ $_where = block ] || _ends_with_block "$_to"; }; then
      cmp -s "$WORK/block" "$_store" || cp "$WORK/block" "$_store"
      rm -f "$_store.next"
      return 0
    fi
  fi
  _real=$(_behind "$_to")
  mkdir -p "$(dirname "$_store")" "$(dirname "$_real")"
  [ -e "$_real" ] || : > "$_store.new"
  cp "$WORK/block" "$_store.next"
  _note "$_entry"
  # A file without a block of ours is not put through sed: the sed of a Mac would end its last line.
  : > "$WORK/without"
  if [ -n "$_old" ]; then
    _ends_with_block "$_real" || rm -f "$_store.open"
    _without_block "$_real" > "$WORK/without"
  elif [ -f "$_real" ]; then
    rm -f "$_store.open"
    cat "$_real" > "$WORK/without"
  fi
  [ ! -f "$_real" ] || cp -p "$_real" "$_real.new"
  if [ $_where = block ]; then
    cat "$WORK/block" "$WORK/without" > "$_real.new"
  else
    # A last line without its end gets one, and the note "open" takes it back.
    [ -z "$(tail -c 1 "$WORK/without")" ] || { : > "$_store.open"; echo >> "$WORK/without"; }
    cat "$WORK/without" "$WORK/block" > "$_real.new"
  fi
  mv -f "$_real.new" "$_real"
  mv -f "$_store.next" "$_store"
  did "wrote its block into $(_short "$_to")"
}

_take_block() {
  _real=$(_behind "$1")
  if [ -n "$(_block "$1")" ]; then
    if ! _block_is_ours "$1"; then
      did "left its block in $(_short "$1"), because somebody has changed it"
      return 0
    fi
    cp -p "$_real" "$_real.new"
    _without_block "$_real" > "$_real.new"
    if [ -f "$_copies$1.open" ] && _ends_with_block "$_real"; then
      _all=$(cat "$_real.new")
      printf '%s' "$_all" > "$_real.new"
    fi
    mv -f "$_real.new" "$_real"
    did "took its block out of $(_short "$1")"
  fi
  [ ! -f "$_copies$1.new" ] || [ -s "$_real" ] || rm -f "$_real"
  rm -f "$_copies$1" "$_copies$1.next" "$_copies$1.new" "$_copies$1.open"
}

# --- one entry of a list in a file that others write too --------------------------------------------------------------
# item <file> <key> <value>: the list under that key holds this value too. What else it holds stays.

_has_item() { _FILE=$1 _KEY=$2 _VALUE=$3 LC_ALL=C awk -v op=has -f "$TOOLS/json.awk" -f "$TOOLS/field.awk"; }

item() {
  _file=$1
  case $_file in /*) ;; *) _file=$HOME/$_file ;; esac
  _entry="item$_tab$_file$_tab$2$_tab$3"
  _found=0
  [ ! -e "$_file" ] && _found=1 || _has_item "$_file" "$2" "$3" || _found=$?
  case $_found in
    0) ! _listed "$_entry" || _note "$_entry"; return 0 ;;
    1) ;;
    *) _unreadable "$_file"; return 1 ;;
  esac
  mkdir -p "$ON/items$_file"
  [ -e "$_file" ] || : > "$ON/items$_file/.new"
  _note "$_entry"
  _edit append "$_file" "$2" "$3" "$ON/items$_file/$2.parents" || return 1
  did "added to $2 in $(_short "$_file")"
}

# $2 is the key and the value, with a tab between.
_take_item() {
  _list=${2%%"$_tab"*}
  _value=${2#*"$_tab"}
  if [ -e "$1" ] && _has_item "$1" "$_list" "$_value"; then
    _edit drop "$1" "$_list" "$_value" "$ON/items$1/$_list.parents" || return 0
    did "took its entry out of $_list in $(_short "$1")"
  fi
  _drop_new "$1" "$ON/items$1/.new"
}

# A file that was made for what is now gone again, and holds nothing else.
_drop_new() {
  [ ! -f "$2" ] || [ ! -f "$1" ] || [ "$(tr -d ' \t\r\n' < "$1")" != "{}" ] || rm -f "$1"
}

# --- Codex, spoken to as its own window speaks to it ------------------------------------------------------------------
# "codex app-server" reads and writes its config and keeps what the person wrote there, comments too.

_codex() {
  have codex || return 1
  rm -f "$WORK/in" "$WORK/out"
  mkfifo "$WORK/in" "$WORK/out"
  (
    trap '' PIPE
    cd "$HOME" || exit 1
    codex app-server < "$WORK/in" > "$WORK/out" 2>/dev/null &
    _server=$!
    exec 3> "$WORK/in" 4< "$WORK/out"
    (sleep 20; kill $_server) >/dev/null 2>&1 3>&- 4<&- &
    _guard=$!
    printf '{"id":1,"method":"initialize","params":{"clientInfo":{"name":"loading-dock","version":"1"}}}\n' >&3
    _answer 1 >/dev/null || exit 1
    printf '{"method":"initialized"}\n{"id":2,"method":"%s","params":%s}\n' "$1" "$2" >&3
    _ended=0
    _answer 2 || _ended=1
    exec 3>&-
    kill $_guard 2>/dev/null || :
    wait $_server 2>/dev/null || :
    exit $_ended
  )
}

# The line with the answer of that number. Fails when it is an error, or none comes.
_answer() {
  while IFS= read -r _said <&4; do
    case $_said in
      *'"method":'*) ;;
      *'"id":'"$1"[,}]*)
        printf '%s\n' "$_said"
        case $_said in *'"result":'*) return 0 ;; *) return 1 ;; esac ;;
    esac
  done
  return 1
}

_codex_config() {
  [ ! -f "$WORK/codex.json" ] || return 0
  _codex config/read '{"includeLayers":true}' > "$WORK/codex.read" || return 1
  _FILE=$WORK/codex.read LC_ALL=C awk -v op=layer -f "$TOOLS/json.awk" -f "$TOOLS/codex.awk" > "$WORK/codex.json"
}

# Codex runs a hook of a plugin only after somebody trusted it, and asks again when the hook changes. What Loading Dock
# gave it, the person has named already.
_hooks() {
  _codex hooks/list "{\"cwds\":[$(quoted "$HOME")]}" > "$WORK/codex.hooks" || return 1
  _FILE=$WORK/codex.hooks _PLUGIN=$2 LC_ALL=C awk -v op="$1" -f "$TOOLS/json.awk" -f "$TOOLS/codex.awk"
}

_trust() {
  if _untrusted=$(_hooks untrusted "$1"); then
    [ -n "$_untrusted" ] || return 0
    if _codex config/batchWrite "{\"edits\":[{\"keyPath\":\"hooks.state\",\"value\":{$_untrusted},\"mergeStrategy\":\"upsert\"}]}" >/dev/null; then
      rm -f "$WORK/codex.json"
      did "trusted the hooks of ${1%@*} in codex"
      return 0
    fi
  fi
  waits "On $COMPUTER type /hooks in Codex, and trust the plugin ${1%@*}"
}

_distrust() {
  have codex || return 0
  _edits=$(_hooks forget "$1") || return 0
  [ -z "$_edits" ] || _codex config/batchWrite "{\"edits\":[$_edits]}" >/dev/null || :
  rm -f "$WORK/codex.json"
}

# --- what a setting may say -------------------------------------------------------------------------------------------
# only <setting> <value> <word>…     the value is empty or one of the words
# number <setting> <value>           the value is empty or a whole number

only() {
  _setting=$1
  _given=$2
  shift 2
  [ -n "$_given" ] || return 0
  for _word; do [ "$_given" != "$_word" ] || return 0; done
  broken "the setting $_setting cannot be \"$_given\"" "leave it empty, or write one of: $*"
  return 1
}

number() {
  case $2 in *[!0-9]*) broken "the setting $1 cannot be \"$2\"" "write a whole number, or leave it empty"; return 1 ;; esac
}

# --- the private network ----------------------------------------------------------------------------------------------

in_network() { _tailscale status >/dev/null 2>&1; }

# addresses_of <plugin> <setting> <names, one on each line>
# The addresses of those devices of the private network, one on each line. Fails with what the person has to hear.
addresses_of() {
  # A device that another network shares into this one may have the same name, so only names of this network count.
  _tailscale status --json 2>/dev/null | _WANT=$3 awk -F '"' -v computer="$COMPUTER" -v plugin="$1" -v setting="$2" '
    $2 == "DNSName" {
      dot = index($4, ".")
      if (domain == "") domain = substr($4, dot)
      device = dot && substr($4, dot) == domain ? substr($4, 1, dot - 1) : ""
      if (device != "") there = there (there == "" ? "" : ", ") device
    }
    $2 == "TailscaleIPs" && /\[[ \t]*$/ { inside = 1; next }
    inside && /\]/ { inside = 0; device = "" }
    inside && device != "" { at[device] = at[device] $2 "\n" }
    END {
      count = split(ENVIRON["_WANT"], wanted, "\n")
      for (i = 1; i <= count; i++) {
        name = tolower(wanted[i])
        gsub(/[^a-z0-9]+/, "-", name)
        if (name in at) out = out at[name]
        else missing = missing (missing == "" ? "" : ", ") wanted[i]
      }
      if (missing == "") { printf "%s", out; exit }
      printf "The private network of %s has no device %s, which %s of %s names. It has: %s\n", computer, missing, setting, plugin, there
      exit 1
    }'
}

door() {
  if ! _listed "door$_tab$1" && _door_is_open "$1"; then
    waits "On $COMPUTER port $1 is open already, and Loading Dock did not open it. Close it, or choose another one"
    return 1
  fi
  _note "door$_tab$1"
  ! _door_is_open "$1" || return 0
  if ! in_network; then
    waits "$COMPUTER is not in the private network yet, so nobody else reaches port $1"
    return 0
  fi
  # Where the network does not allow this yet, Tailscale shows a link and waits for good.
  _tailscale serve --bg --https="$1" "$2" </dev/null > "$CACHE/door.txt" 2>&1 &
  _number=$!
  (sleep 20; kill $_number) >/dev/null 2>&1 &
  wait $_number 2>/dev/null || :
  kill $! 2>/dev/null || :
  if _door_is_open "$1"; then did "opened port $1 to the private network. Its first visit can take a minute, for the certificate"
  elif grep -qi 'denied' "$CACHE/door.txt"; then waits "Type on $COMPUTER: sudo tailscale set --operator=$(id -un). Then loading-dock up $COMPUTER"
  else waits "Tailscale has not opened port $1 on $COMPUTER. It says: $(tr -s '\n\t ' ' ' < "$CACHE/door.txt")"
  fi
}

# Only the lines that begin a share: what stands under them names the local port. The usual port of https is not written.
_door_is_open() {
  _port=":$1"
  [ "$1" != 443 ] || _port="(:443)?"
  _tailscale serve status 2>/dev/null | grep -qE "^(\|-- )?(https|tcp)://[^ /:]+$_port([ /]|\$)"
}
_door_off()     { _tailscale serve --https="$1" off </dev/null >/dev/null 2>&1; }
