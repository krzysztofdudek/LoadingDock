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

_block() { [ ! -f "$1" ] || sed -n "/^# >>> loading-dock: $_mark >>>\$/,/^# <<< loading-dock: $_mark <<<\$/p" "$1" 2>/dev/null; }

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
  [ -z "$LOOK" ] || set -- "$1" "$(as_said "$2")"
  _entry="$_where$_tab$_to"
  _store=$_copies$_to
  printf '# >>> loading-dock: %s >>>\n%s\n# <<< loading-dock: %s <<<\n' "$_mark" "$2" "$_mark" > "$WORK/block"
  _known=
  ! _listed "$_entry" || _known=yes
  _make_way "$_to" || return 1
  [ -z "$LOOK" ] || _note "$_entry"
  if [ -n "$_clears" ]; then see new block "$(_short "$_to")"; return 0; fi
  _old=
  _lines=
  _away=
  if [ -n "$_known" ] && _led_away "$_to" "$_store" in; then _away=yes; fi
  if [ -n "$(_block "$_to")" ]; then
    _block "$_to" > "$WORK/block.old"
    if cmp -s "$WORK/block.old" "$WORK/block" && [ -n "$_known$LOOK$TAKES" ]; then
      if [ -z "$_known" ]; then
        rows block "$(_short "$_to")" "$2"
        if [ -n "$LOOK" ]; then see same block "$(_short "$_to")"; return 0; fi
        _clear_records "$_store" "$_copies" || return 1
      fi
    elif { [ -z "$_known" ] || ! _block_is_ours "$_to"; } && _agreed block "$(_short "$_to")"; then
      _hold "$WORK/block.old" "${_copies##*/}$_to" && _first_kept "${_copies##*/}$_to" || { _not_kept "$_to"; return 1; }
      [ -f "$_held.at" ] || sed "/^# >>> loading-dock: $_mark >>>\$/,\$d" "$_to" | wc -l | tr -d ' ' > "$_held.at" || { _not_kept "$_to"; return 1; }
      rows block "$(_short "$_to")" "$(sed '1d; $d' "$WORK/block.old")"
      _replaced_block "$(_short "$_to")"
    elif [ -z "$_known" ] || ! _block_is_ours "$_to"; then
      in_the_way "On $COMPUTER somebody has changed the block of $NAME in $(_short "$_to"). Take the change in, or remove the block" \
        block "$(_short "$_to")" || return 1
      differ "$WORK/block.old" "$WORK/block" "$(_short "$_to")"
      _not_this_one "${_copies##*/}$_to"
      _sign "$WORK/block.old" "$WORK/block" "$(_short "$_to")"
      rows block "$(_short "$_to")" "$(sed '1d; $d' "$WORK/block.old")"
    fi
    [ -z "$LOOK" ] || return 0
    _old=yes
    _note "$_entry"
    if _block "$_to" | cmp -s - "$WORK/block" && { [ $_where = block ] || _ends_with_block "$_to"; }; then
      cmp -s "$WORK/block" "$_store" || cp "$WORK/block" "$_store"
      rm -f "$_store.next"
      [ -n "$_away" ] || _note_way "$_to" "" in
      return 0
    fi
  fi
  if [ -n "$_away" ] && [ -z "$_old" ] && ! _agreed block "$(_short "$_to")"; then
    _wants_yes_behind block "$_to" "$(_short "$_to")"
    return
  fi
  if [ -n "$LOOK$TAKES" ] && [ -z "$_old" ] && _has_lines "$_to" "$2"; then
    rows line "$(_short "$_to")" "$2"
    _lines=" (the same stands there already without its marks, and stays)"
  fi
  if [ -n "$LOOK" ]; then see new block "$(_short "$_to")$_lines"; return 0; fi
  _real=$(_behind "$_to")
  mkdir -p "${_real%/*}" && _clear_records "$_store" "$_copies" || return 1
  _note_new "$_to" "$_store.new" "$_store"
  cp "$WORK/block" "$_store.next" && _note "$_entry" || { _not_written "$_to"; return 1; }
  # A file without a block of ours is not put through sed: the sed of a Mac would end its last line.
  : > "$WORK/without"
  if [ -n "$_old" ]; then
    _ends_with_block "$_real" || rm -f "$_store.open"
    _without_block "$_real" > "$WORK/without" || { _not_written "$_to"; return 1; }
  elif [ -f "$_real" ]; then
    rm -f "$_store.open"
    cat "$_real" > "$WORK/without" || { _not_written "$_to"; return 1; }
  fi
  if [ $_where = block ]; then
    cat "$WORK/block" "$WORK/without" > "$WORK/with" || { _not_written "$_to"; return 1; }
  else
    # A last line without its end gets one, and the note "open" takes it back.
    [ -z "$(tail -c 1 "$WORK/without")" ] || { : > "$_store.open"; echo >> "$WORK/without"; }
    cat "$WORK/without" "$WORK/block" > "$WORK/with" || { _not_written "$_to"; return 1; }
  fi
  _note_way "$_to" "" in
  _write_over "$WORK/with" "$_real" || return 1
  mv -f "$_store.next" "$_store"
  did "wrote its block into $(_short "$_to")"
}

# Whether each line of a text stands in a file.
_has_lines() {
  [ -f "$1" ] || return 1
  printf '%s\n' "$2" | while IFS= read -r _text; do grep -qxF -e "$_text" "$1" || exit 1; done
}

_take_block() {
  _real=$(_behind "$1")
  _first_kept "${_copies##*/}$1" || _held=$WORK/none
  if ! _block_is_ours "$1"; then
    _block "$1" > "$WORK/block.old"
    if [ -f "$_held" ] && ! cmp -s "$WORK/block.old" "$_held"; then
      _lay_aside "$_held" "/${_copies##*/}$1" || return 1
      did "left $(_short "$1"), because somebody has changed its block there. What the block was before lies in $(_short "$_beside")"
    elif [ ! -f "$_held" ] && [ -s "$WORK/block.old" ]; then
      did "left its block in $(_short "$1"), because somebody has changed it"
      return 0
    fi
  elif [ -f "$_held" ]; then
    # Ours stands at one end of the file. The old one goes back behind as many lines as it had above it.
    _without_block "$_real" > "$WORK/without" && _HELD=$_held awk -v lines="$(cat "$_held.at" 2>/dev/null || echo 0)" '
      function held(   line) { while ((getline line < ENVIRON["_HELD"]) > 0) print line; done = 1 }
      NR == lines + 1 { held() }
      { print }
      END { if (!done) held() }' "$WORK/without" > "$WORK/with" && _write_over "$WORK/with" "$_real" || return 0
    did "put the block in $(_short "$1") back as it was before"
  else
    _without_block "$_real" > "$WORK/without" || return 0
    if [ -f "$_copies$1.open" ] && _ends_with_block "$_real"; then
      _all=$(cat "$WORK/without")
      printf '%s' "$_all" > "$WORK/without" || return 0
    fi
    _write_over "$WORK/without" "$_real" || return 0
    did "took its block out of $(_short "$1")"
  fi
  [ -s "$_real" ] || ! _was_new "$1" "$_copies$1.new" "$_copies$1" || rm -f "$_real"
  [ ! -f "$_held" ] || { rm -f "$_held.at"; _let_go "$_held"; } || return 1
  rm -f "$_copies$1" "$_copies$1.next" "$_copies$1.new" "$_copies$1.open"
}

# Puts a new content into a file that keeps its rights. When it cannot be written whole, the old one stays.
# Ends with 3 and writes nothing when a third one is given, the file as it was read, and it is another one by now.
_write_over() { # content, file
  _begin "$2" && { [ ! -f "$2" ] || cp -p "$2" "$_half"; } && cat "$1" > "$_half" || { _not_written "$2"; return 1; }
  if [ -n "${3:-}" ] && ! _is_as_read "$2" "$3"; then rm -f "$_half"; return 3; fi
  mv -f "$_half" "$2" || { _not_written "$2"; return 1; }
}

# --- one entry of a list in a file that others write too --------------------------------------------------------------
# item <file> <key> <value>: the list under that key holds this value too. What else it holds stays.

_has_item() { _FILE=$1 _KEY=$2 _VALUE=$3 LC_ALL=C awk -v op=has -f "$TOOLS/json.awk" -f "$TOOLS/field.awk"; }

item() {
  _file=$1
  case $_file in /*) ;; *) _file=$HOME/$_file ;; esac
  _make_way "$_file" || return 1
  _value=$(as_said "$3")
  _entry="item$_tab$_file$_tab$2$_tab$_value"
  _found=0
  [ ! -e "$_file" ] && _found=1 || _has_item "$_file" "$2" "$_value" || _found=$?
  _known=
  ! _listed "$_entry" || _known=yes
  [ -z "$LOOK" ] || _note "$_entry"
  if [ -n "$_clears" ]; then see new item "$(_short "$_file")" "$2"; return 0; fi
  _away=
  if [ -n "$_known" ] && _led_away "$_file" "$ON/items$_file" in; then _away=yes; fi
  case $_found in
    0)
      if [ -n "$LOOK" ]; then
        [ -n "$_known" ] || see same item "$(_short "$_file")" "$2"
        return 0
      fi
      if [ -z "$_known" ]; then
        [ "$TAKES" = all ] || return 0
        taken_over item "$(_short "$_file")" "$2"
      fi
      [ -n "$_away" ] || _note_way "$_file" "" in
      _note "$_entry"
      return 0 ;;
    1)
      if [ -n "$_away" ] && ! _agreed item "$(_short "$_file")" "$2"; then
        _wants_yes_behind item "$_file" "$(_short "$_file")" "$2"
        return
      fi
      if [ -n "$LOOK" ]; then see new item "$(_short "$_file")" "$2"; return 0; fi ;;
    *)
      if [ -n "$LOOK" ]; then see unknown item "$(_short "$_file"), which cannot be read"; return 0; fi
      _unreadable "$_file"
      return 1 ;;
  esac
  mkdir -p "$ON/items$_file"
  _note "$_entry"
  _real=$(_behind "$_file")
  mkdir -p "${_real%/*}" && _note_new "$_file" "$ON/items$_file/.new" "$ON/items$_file" && _note_way "$_file" "" in ||
    { _not_written "$_file"; return 1; }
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
  _drop_new "$1" "$ON/items$1"
}

# A file that was made for what is now gone again, and holds nothing else. A field and an entry may stand in the same one.
_drop_new() { # file, the copy of the thing
  for _made_for in "$ON/fields$1/.new" "$ON/items$1/.new"; do
    _was_new "$1" "$_made_for" "$2" && [ -f "$1" ] && [ "$(tr -d ' \t\r\n' < "$1")" = "{}" ] || continue
    rm -f "$(_behind "$1")" "$_made_for"
  done
}
