# --- single fields of a file that the program and the person write too ------------------------------------------------
# fields <file> <key> <value>… sets fields of a JSON file. A key is a path such as permissions.defaultMode, and a value
# is written as it stands in JSON; "quoted" makes one of a text. A key written as name=value says that the program
# leaves the field out when it holds that value, so a missing one counts as that. A name in the path that holds a . itself
# stands in "", as in models."x-5.6".effort. codex_fields does the same with the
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
  case $_file in "$CACHE"/* | "$WORK"/*) _set_throwaway "$@"; return ;; esac
  _make_way "$_file" || return 1
  _judge "$@" || return 1
  [ -z "$LOOK" ] || return 0
  _write "$@"
}

# A file of the plugin's own that only goes on to another place is on no list, and a look writes it too. Here a key has no "=",
# and an empty value takes the field out.
_set_throwaway() {
  _real=$_file
  while [ $# -ge 2 ]; do
    _op=set
    [ -n "$2" ] || _op=del
    _changed "$_file" $_op "$1" "$2" "$WORK/no.parents" && cat "$WORK/field" > "$_file" || return 1
    rm -f "$WORK/no.parents"
    shift 2
  done
}

# Before anything is written: when one field has to wait, none is set.
_judge() {
  while [ $# -ge 2 ]; do
    if ! _look "$_how" "$_file" "$1"; then
      if [ -z "$LOOK" ]; then _unreadable "$_file"; return 1; fi
      see unknown $_how "$(_short "$_file"), which cannot be read"
      return 0
    fi
    _new=$(_plain "$(as_said "$2")")
    _entry="$_how$_tab$_file$_tab$_key"
    _known=
    ! _listed "$_entry" || _known=yes
    [ -z "$LOOK" ] || _note "$_entry"
    _lays "field$_tab$_file$_tab$_key" "field $_key in $(_short "$_file")" "value $(printf '%s' "$_new" | cksum)"
    if [ -n "$_clears" ]; then see new field "$(_short "$_file")" "$_key"
    elif [ -n "$_raw" ] && [ "$_now" = "$_new" ]; then
      [ -n "$_known" ] || [ -z "$LOOK" ] || see same field "$(_short "$_file")" "$_key"
    elif [ "$_now" = "$_new" ]; then :
    elif [ -n "$_known" ] && [ -z "$_raw" ] && _field_led_away; then
      _agreed field "$(_short "$_file")" "$_key" || _wants_yes_behind field "$_file" "$(_short "$_file")" "$_key" || return 1
    elif [ -z "$_now" ] || [ "$_now" = "$(_plain "$_default")" ]; then
      [ -z "$LOOK" ] || see new field "$(_short "$_file")" "$_key"
    elif _agreed field "$(_short "$_file")" "$_key"; then :
    elif [ -z "$_known" ]; then
      in_the_way "On $COMPUTER the field $_key in $(_short "$_file") is set already, and Loading Dock did not set it. Take its value into the settings, or remove it" \
        field "$(_short "$_file")" "$_key" || return 1
      differ_value "$_key" "$_now" "$_new"
    elif ! _was_set; then
      in_the_way "On $COMPUTER somebody has changed the field $_key in $(_short "$_file"). Take the change in, or remove the field" \
        field "$(_short "$_file")" "$_key" || return 1
      differ_value "$_key" "$_now" "$_new"
      [ ! -s "$_record.before" ] || [ "$_raw" = "$(cat "$_record.before")" ] || _says_not_this_one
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
      # What holds already goes with the plugin when "plan" could show that. Else it is somebody else's, and stays.
      if [ "$_now" = "$_new" ]; then
        if [ "$TAKES" != all ] || [ -z "$_raw" ]; then shift 2; continue; fi
        taken_over field "$(_short "$_file")" "$_key"
        _raw=
      fi
      mkdir -p "${_record%/*}" && printf '%s' "$_raw" > "$_record.before" && printf '%s' "$_default" > "$_record.default" &&
        [ "$_raw" = "$(cat "$_record.before")" ] || { _not_kept "$_file"; return 1; }
      # Codex keeps a table that it had to make for a field, also when the field is gone. Which ones those are.
      [ "$_how" != codex ] || _no_tables "$_file" "$_key" > "$_record.tables"
    elif [ -n "$_default" ]; then printf '%s' "$_default" > "$_record.default" || return 1
    fi
    if [ -n "$_raw" ] && [ "$_now" != "$_new" ] && _agreed field "$(_short "$_file")" "$_key"; then
      if [ ! -s "$_record.before" ]; then
        printf '%s' "$_raw" > "$_record.before" && [ "$_raw" = "$(cat "$_record.before")" ] || { _not_kept "$_file"; return 1; }
      elif [ "$_raw" != "$(cat "$_record.before")" ]; then
        printf '%s' "$_raw" > "$WORK/field.later"
        _hold_as later "$WORK/field.later" "$(_field_name "$_file" "$_key")" || { _not_kept "$_file"; return 1; }
      fi
      _replaced field "$(_short "$_file")" "$_key" || return 1
    fi
    _note "$_entry" || return 1
    if [ "$_now" = "$_new" ]; then
      _field_led_away || _note_way "$_file" "" in
      # A cut may have left the record beside its place. In one step, or a full disk would leave none.
      [ "$_now" = "$(cat "$_record.ours" 2>/dev/null)" ] ||
        { printf '%s' "$_new" > "$_record.next" && [ "$_new" = "$(cat "$_record.next")" ] && mv -f "$_record.next" "$_record.ours"; } || return 1
      rm -f "$_record.next"
    else
      _real=$(_behind "$_file")
      { [ -n "$_trial" ] || mkdir -p "${_real%/*}"; } && { [ "$_how" = codex ] || _note_new "$_file" "$ON/fields$_file/.new" "$_record.ours"; } &&
        _note_way "$_file" "" in || { _not_written "$_file"; return 1; }
      printf '%s' "$_new" > "$_record.next"
      _put "$_how" "$_file" "$_key" "$2" || return 1
      _once_written ours "$_record"
      did "set $_key in $(_short "$_file")"
    fi
    shift 2
  done
}

_field_led_away() { _led_away "$_file" "$_record.ours" in; }

# What the old value of a field is called where it is kept.
_field_name() { printf 'fields%s/%s' "$1" "$(printf '%s' "$2" | tr / _)"; }

# The name around the last one of a key, or nothing.
_outer() {
  case $1 in *.\"*\") printf '%s' "${1%.\"*}" ;; *.*\") ;; *.*) printf '%s' "${1%.*}" ;; esac
}

# The tables around a key that are not there, the inner one first.
_no_tables() {
  _around=$2
  while _around=$(_outer "$_around") && [ -n "$_around" ]; do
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
  _VALUE=$1 LC_ALL=C awk -v op=plain -f "$TOOLS/json.awk" -f "$TOOLS/field.awk"
}

plain() { _plain "$1"; }

# value_of <file> <key>   the value of a field as it stands there, or nothing. Fails when the file cannot be read.
value_of() {
  case $1 in
    "$HOME/.codex/config.toml" | .codex/config.toml) _get codex "$HOME/.codex/config.toml" "$2" ;;
    /*) _get field "$1" "$2" ;;
    *) _get field "$HOME/$1" "$2" ;;
  esac
}

# The value of a field, or nothing. Fails when the file cannot be read.
_get() {
  _source=$2
  if [ "$1" = codex ]; then
    # In a look Codex may be yet to come, and then its config is not there, or nobody can read it.
    if [ -n "$LOOK" ] && ! command -v codex >/dev/null 2>&1; then [ ! -e "$2" ]; return; fi
    _codex_config || return 1
    _source=$WORK/codex.json
  fi
  if [ -n "${_one_file:-}" ] && [ "$1" = field ] && [ "$(_behind "$2")" = "$_one_file" ]; then _source=$WORK/one.new; fi
  _value_in "$_source" "$3"
}

_value_in() { [ ! -e "$1" ] || _FILE=$1 _KEY=$2 LC_ALL=C awk -v op=get -f "$TOOLS/json.awk" -f "$TOOLS/field.awk"; }

# An empty value takes the field away.
_put() {
  if [ "$1" = codex ]; then
    _codex config/batchWrite "{\"edits\":[{\"keyPath\":\"$(printf '%s' "$3" | sed 's/"/\\"/g')\",\"value\":${4:-null},\"mergeStrategy\":\"replace\"}]}" > "$WORK/codex.said" || {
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

# _edit <op> <file> <key> <value> <where it says what was made around it>. A program may save the file meanwhile, and then it is
# read anew.
_edit() {
  _real=$(_behind "$2")
  if [ "$_real" = "${_one_file:-}" ]; then
    _edits=$((_edits + 1))
    printf '%s' "$1" > "$WORK/one.edits/$_edits.op" && printf '%s' "$3" > "$WORK/one.edits/$_edits.key" &&
      printf '%s' "$4" > "$WORK/one.edits/$_edits.value" && printf '%s' "$5" > "$WORK/one.edits/$_edits.parents" &&
      _changed "$WORK/one.new" "$1" "$3" "$4" "$5" && mv -f "$WORK/field" "$WORK/one.new"
    return
  fi
  mkdir -p "${_real%/*}"
  for _time in 1 2 3 4 5; do
    _as_read "$_real" "$WORK/one.old" || { _not_written "$_real"; return 1; }
    _changed "$WORK/one.old" "$1" "$3" "$4" "$5" || return 1
    _ended=0
    _write_over "$WORK/field" "$_real" "$WORK/one.old" || _ended=$?
    [ $_ended = 3 ] || return $_ended
  done
  _always_other "$_real"
}

# Writes the file $1 with one field changed into $WORK/field.
_changed() {
  _ends=yes
  [ ! -s "$1" ] || [ -z "$(tail -c 1 "$1")" ] || _ends=
  _FILE=$1 _KEY=$3 _VALUE=$4 _ENDS=$_ends _PARENTS=$5 LC_ALL=C \
    awk -v op="$2" -f "$TOOLS/json.awk" -f "$TOOLS/field.awk" > "$WORK/field" || {
    _twice=$(sed -n '1s/^twice: //p' "$WORK/field")
    if [ -n "$_twice" ]; then _has_twice "$_real" "$_twice"
    elif _is_json "$1"; then _not_written "$_real"
    fi
    return 1
  }
  # A file that was cut short is no JSON any more.
  _is_json "$WORK/field" || { _not_written "$_real"; return 1; }
}

_has_twice() {
  _told "$(_short "$1") has the field $2 twice, so nothing in it was changed"
  broken "$(_short "$1") has the field $2 twice, so nothing in it was changed" "mend the file with the person, then loading-dock up $COMPUTER"
}

_as_read() { rm -f "$2" && { [ ! -e "$1" ] || cat "$1" > "$2"; }; }

_is_as_read() { if [ -e "$2" ]; then cmp -s "$1" "$2"; else [ ! -e "$1" ]; fi; }

_always_other() {
  broken "$(_short "$1") was saved by its program again and again, so nothing in it was changed" "wait until nobody changes its settings, then loading-dock up $COMPUTER"
  return 1
}

# one_write <file> <function> <last>: the fields that the function sets and takes in that JSON file come into it at once, so
# its program never reads half of them. <last> gets the file as it would be and as it is, may change more in the first, and fails
# when it must not stand. What a cut leaves is as before or as after: the records of a field follow behind the file.
# In a look the function looks, and then <last> gets the file as it would be with a yes to all that is other.
one_write() {
  if [ -n "$LOOK" ]; then
    "$2" || return 1
    _begin_one "$1" "$3" && _tries "$2" > /dev/null || :
    _one_file=
    "$_one_last" "$WORK/one.new" "$WORK/one.old"
    return
  fi
  _begin_one "$1" "$3" || return 1
  if "$2" > "$WORK/one.said" && _write_whole; then _ended=0; else _ended=1; fi
  _one_file=
  # Of a file that was not written nothing may be told.
  if [ $_ended = 0 ]; then cat "$WORK/one.said"; else grep -vF " $(_short "$1")" "$WORK/one.said" || :; fi
  return $_ended
}

_begin_one() { # file, last
  case $1 in /*) _one_named=$1 ;; *) _one_named=$HOME/$1 ;; esac
  _one_file=$(_behind "$_one_named") _one_last=$2 _edits=0
  rm -rf "$WORK/one.edits" && mkdir "$WORK/one.edits" && : > "$WORK/one.records" && _as_read "$_one_file" "$WORK/one.old" && _as_read "$WORK/one.old" "$WORK/one.new" && _as_read "$WORK/one.old" "$WORK/one.first" || {
    _not_written "$_one_file"
    _one_file=
    return 1
  }
}

# What "up" would make of the file, in $WORK/one.new. All that it writes down beside that goes into a throwaway folder, and of
# what this plugin made it knows only the fields of this file, so nothing else is taken off.
_tries() ( # function
  rm -rf "$WORK/try"
  mkdir -p "$WORK/try/on/fields${_one_named%/*}" "$WORK/try/own"
  [ ! -d "$ON/fields$_one_named" ] || cp -R "$ON/fields$_one_named" "$WORK/try/on/fields$_one_named"
  [ ! -f "$ON/folders" ] || cat "$ON/folders" > "$WORK/try/on/folders"
  _START="field$_tab$_one_named$_tab" awk 'index($0, ENVIRON["_START"]) == 1' "$ON/made" 2>/dev/null > "$WORK/try/made" || :
  LOOK= _trial=yes ANSWER=$WORK/try/answer OWN=$WORK/try/own ON=$WORK/try/on KEPT=$WORK/try/kept _aside=$WORK/try/aside
  cat "$WORK/try/made" > "$ON/made"
  : > "$ON/now"
  "$1"
)

# "take_left" calls it, before what it took is on no list any more.
_write_whole() {
  [ -n "${_one_file:-}" ] && [ -z "$_trial" ] || return 0
  for _time in 1 2 3 4 5; do
    "$_one_last" "$WORK/one.new" "$WORK/one.old" || return 1
    _ended=0
    if ! _is_as_read "$WORK/one.new" "$WORK/one.old"; then
      mkdir -p "${_one_file%/*}"
      _write_over "$WORK/one.new" "$_one_file" "$WORK/one.old" || _ended=$?
    fi
    if [ $_ended = 0 ]; then
      _one_file=
      while IFS=$_tab read -r _kind_of _of _in; do _once_written "$_kind_of" "$_of" "$_in"; done < "$WORK/one.records"
      return 0
    fi
    [ $_ended = 3 ] || return 1
    _as_read "$_one_file" "$WORK/one.old" && _as_read "$WORK/one.old" "$WORK/one.new" || { _not_written "$_one_file"; return 1; }
    _real=$_one_file
    _one=0
    while [ $_one -lt $_edits ]; do
      _one=$((_one + 1))
      # What somebody has set there meanwhile is not written over.
      _is_as_first "$(cat "$WORK/one.edits/$_one.key")" || { _always_other "$_one_file"; return 1; }
      _changed "$WORK/one.new" "$(cat "$WORK/one.edits/$_one.op")" "$(cat "$WORK/one.edits/$_one.key")" "$(cat "$WORK/one.edits/$_one.value")" \
        "$(cat "$WORK/one.edits/$_one.parents")" && mv -f "$WORK/field" "$WORK/one.new" || return 1
    done
  done
  _always_other "$_one_file"
}

_is_as_first() {
  _first_was=$(_value_in "$WORK/one.first" "$1") && _is_now=$(_value_in "$WORK/one.old" "$1") && [ "$(_plain "$_first_was")" = "$(_plain "$_is_now")" ]
}

# What the records of a field become once its file is written: "ours", or gone with the field.
_once_written() { # ours, or the kind of what was taken; the record; the file
  if [ -n "${_one_file:-}" ] && [ "$1" != codex ]; then printf '%s\t%s\t%s\n' "$1" "$2" "${3:-}" >> "$WORK/one.records"
  elif [ "$1" = ours ]; then [ ! -e "$2.next" ] || mv -f "$2.next" "$2.ours"
  else
    [ "$1" != field ] || _drop_new "$3" "$2.ours"
    rm -f "$2.tables" "$2.before" "$2.default" "$2.ours" "$2.next" "$2.parents"
  fi
}

_is_json() { _FILE=$1 _KEY=x LC_ALL=C awk -v op=get -f "$TOOLS/json.awk" -f "$TOOLS/field.awk" >/dev/null; }

# A link to a file stays a link: what is renamed is the file behind it.
_behind() {
  _at=$1
  while [ -L "$_at" ]; do
    _next=$(readlink "$_at")
    case $_next in /*) _at=$_next ;; *) _at=${_at%/*}/$_next ;; esac
  done
  printf '%s' "$_at"
}

_why_unread() { if _is_json "$1" 2>/dev/null; then echo "has a field twice, or text where a field with others in it belongs"; else echo "cannot be read"; fi; }

_unreadable() {
  broken "$(_short "$1") $(_why_unread "$1"), so nothing in it was changed" "mend the file with the person, then loading-dock up $COMPUTER"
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
    # Without Codex its config stays for good as it is, and the notes on it go with the plugin.
    if ! _field_is_unread "$@" && [ -s "$_record.before" ]; then
      _lay_aside "$_record.before" "/$(_field_name "$2" "$3")" || return 1
      _told "what $3 was before lies in $(_short "$_beside")"
    fi
    return 0
  fi
  _before=$(cat "$_record.before" 2>/dev/null || :)
  if [ -n "$_now" ] && _was_set; then
    if [ -n "$_raw$_before" ]; then
      _put "$1" "$2" "$3" "$_before" || return 0
      if [ -n "$_before" ]; then did "put $3 in $(_short "$2") back to what it was before"
      else did "took $3 out of $(_short "$2")"
      fi
    fi
  elif [ "$_now" != "$(_plain "$_before")" ]; then
    if [ -n "$_before" ]; then
      _lay_aside "$_record.before" "/$(_field_name "$2" "$3")" || return 1
      did "left $3 in $(_short "$2"), because somebody has changed it. What it was before lies in $(_short "$_beside")"
    elif [ -n "$_raw" ]; then did "left $3 in $(_short "$2"), because somebody has changed it"
    fi
  fi
  _drop_around "$1" "$2" "$3"
  _once_written "$1" "$_record" "$2"
}

# What was made around a field goes once it is empty. While another field of ours stands in it, that one takes over the note, in
# "tables": which of them goes last, a newer version may have changed.
_drop_around() { # kind, file, key
  {
    cat "$_record.tables" 2>/dev/null || :
    _around=$3
    _left=$(cat "$_record.parents" 2>/dev/null) || :
    while [ "${_left:-0}" -gt 0 ]; do
      _around=$(_outer "$_around")
      printf '%s\n' "$_around"
      _left=$((_left - 1))
    done
  } | LC_ALL=C sort -ru > "$WORK/around"
  # The inner one first.
  while IFS= read -r _around; do
    [ -n "$_around" ] || continue
    _holds=$(_get "$1" "$2" "$_around") || return 0
    [ -n "$_holds" ] || continue
    if [ "$(_plain "$_holds")" = "{}" ]; then
      _put "$1" "$2" "$_around" "" || :
      continue
    fi
    for _heir in "$ON/fields$2"/*.ours; do
      _heir=${_heir%.ours}
      [ "$_heir" != "$_record" ] || continue
      case ${_heir#"$ON/fields$2/"} in "$_around".*) printf '%s\n' "$_around" >> "$_heir.tables"; break ;; esac
    done
  done < "$WORK/around"
}
