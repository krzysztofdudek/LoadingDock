# --- the list of what was made ----------------------------------------------------------------------------------------
# One line for each thing, such as "service<tab>front-desk". It is written before the thing is made, so a cut leaves
# nothing that is on no list. "now" is the list of this run, "made" that of the runs before.

_note() {
  _list=$ON/now
  [ -z "$LOOK" ] || _list=$WORK/named
  grep -qxF "$1" "$_list" 2>/dev/null || printf '%s\n' "$1" >> "$_list"
}

# _lays <what two plugins may share> <words for the person> <sum of the content>   In a look, for "clashes" in see.sh.
_lays() { [ -z "$LOOK" ] || [ -n "$_withdraws" ] || printf '%s\t%s\t%s\n' "$3" "$2" "$1" >> "$WORK/lays/$NAME"; }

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

# _line_for <kind> <place> [key]   sets _line_is to the line of the list for a thing as a plugin names it.
_line_for() {
  _in_home=$2
  case $1 in
    service | job | door | installer) ;;
    command) _in_home=$OMA/bin/$2 ;;
    *) case $2 in /*) ;; *) _in_home=$HOME/$2 ;; esac ;;
  esac
  case $1 in
    command) _line_is=file$_tab$_in_home ;;
    *) _line_is=$1$_tab$_in_home${3:+$_tab$3} ;;
  esac
}

# made <kind> [place] [key]   whether this plugin made it, now or before, or took over the program that an install of its own
# put there. With the kind alone it prints the places.
made() {
  if [ $# = 1 ]; then
    _made | awk -v kind="$1$_tab" 'index($0, kind) == 1 { print substr($0, length(kind) + 1); found = 1 } END { exit !found }'
    return
  fi
  _line_for "$@"
  ! _listed "$_line_is" || return 0
  # What a helper laid has its copy here, and is on the list as long as it is ours.
  [ "$1" = file ] && [ ! -e "$ON/files$_in_home" ] &&
    _ROW="file$_tab$(_short "$_in_home")$_tab" awk 'index($0, ENVIRON["_ROW"]) == 1 { found = 1 } END { exit !found }' "$ON/taken" 2>/dev/null
}

# as_made <kind> <place> [key]   whether it stands there as this plugin made it.
as_made() {
  _line_for "$@"
  case $1 in file | command) _is_ours "$_in_home" ;; *) _there "$_line_is" ;; esac
}

# Whether a thing of the list is there.
_there() {
  _split "$1"
  case $_kind in
    file) [ -e "$_thing" ] ;;
    link) _is_our_link "$_thing" ;;
    service) _service_runs "$_thing" ;;
    job) _job_is_set "$_thing" ;;
    door) _door_is_open "$_thing" ;;
    agent) ! have "$_thing" || agent "$_thing" there "${_more%"$_tab"*}" "${_more#*"$_tab"}" </dev/null 2>/dev/null ;;
    field | codex) _field_is_ours "$_kind" "$_thing" "$_more" ;;
    block | end) _which "$_kind"; _block_is_ours "$_thing" ;;
    item) [ -e "$_thing" ] && _has_item "$_thing" "${_more%%"$_tab"*}" "${_more#*"$_tab"}" ;;
    *) true ;;
  esac
}

# Takes one thing of the list off. Fails when something that was kept could not be laid aside.
_take() {
  if [ -n "$LOOK" ]; then see unknown script "takes things off by itself"; return 1; fi
  _split "$1"
  if _behind_new_link "$_kind" "$_thing"; then _leave_behind; return; fi
  case $_kind in
    file)
      [ -e "$_thing" ] || return 0
      if _is_ours "$_thing"; then
        rm -f "$_thing"
        # Else the copy of a skill would hold a file that the skill has no more.
        case $_thing in "$HOME"/*/skills/*) rm -f "$ON/files$_thing" ;; esac
        _up=${_thing%/*}
        # Of a skill the folders above go too, once they are empty.
        while rmdir "$_up" 2>/dev/null; do
          _up=${_up%/*}
          case $_up in "$HOME"/*/skills/*) ;; *) break ;; esac
        done
        did "deleted $(_short "$_thing")"
      else
        did "left $(_short "$_thing"), because somebody has changed it"
      fi ;;
    link)
      [ -e "$_thing" ] || [ -L "$_thing" ] || return 0
      if _is_our_link "$_thing"; then
        # Never with a slash behind it, and never rm -r: what the link leads to is not ours.
        rm -f "$_thing"
        did "deleted the link $(_short "$_thing")"
      else did "left $(_short "$_thing"), because somebody has changed it"
      fi ;;
    service) _service_off "$_thing"; did "stopped $_thing" ;;
    job) _job_off "$_thing"; did "took the job $_thing off" ;;
    door)
      # No answer does not say that it is closed.
      if ! _tailscale serve status > "$WORK/doors" 2>/dev/null || _has_door "$_thing" < "$WORK/doors"; then
        ! _door_off "$_thing" || did "closed port $_thing"
      fi ;;
    agent)
      have "$_thing" || return 0
      if _agent_is_theirs "$_thing" "${_more%"$_tab"*}" "${_more#*"$_tab"}"; then
        did "left ${_more#*"$_tab"} in $_thing, because its marketplace leads to $(_short "${_leads:-something else}") now"
        return 0
      fi
      [ "$_thing" != codex ] || _distrust "${_more#*"$_tab"}@${_more%"$_tab"*}"
      if [ -f "$ON/before/agents/$_thing" ] && grep -qxF "name$_tab$_more" "$ON/before/agents/$_thing"; then
        # What the plugin that stood there before has written down is still in its place.
        for _word in drop leave; do agent "$_thing" "$_word" "" "${_more%"$_tab"*}" "${_more#*"$_tab"}" </dev/null >/dev/null 2>&1 || :; done
      else agent "$_thing" off "$PROGRAM" "${_more%"$_tab"*}" "${_more#*"$_tab"}" </dev/null >/dev/null 2>&1 || :
      fi
      did "took ${_more#*"$_tab"} out of $_thing" ;;
    field | codex) _put_back "$_kind" "$_thing" "$_more" ;;
    block | end) _which "$_kind"; _take_block "$_thing" ;;
    item) _take_item "$_thing" "$_more" ;;
  esac
}

# Whether a file or a link of the list is reached by a link that was not there when it was laid, whoever laid that link. What
# lies behind it is the person's: nothing there is deleted or written, and the thing leaves the list. A block, a field and an
# entry are known by themselves, wherever the way to their file leads now, and only they are taken out there.
_behind_new_link() { # kind, thing
  case $1 in
    file) _came_back "$2" ;;
    link) _led_elsewhere "$2" "$ON/targets" ;;
    *) return 1 ;;
  esac
}

_leave_behind() {
  [ -e "$_thing" ] || [ -L "$_thing" ] || return 0
  did "left $(_short "$_thing"), because a link that was not there before leads there now"
}

# What this version no longer makes goes before something new is laid behind it: else that would come into what a link leads
# to. A line is off the list as soon as its thing is gone, so a cut in between takes nothing off twice. In a look it only
# says so in _clears, and then nothing stands in the way yet.
_make_way() { # path
  _clears=
  # "withdraw" comes before "up", so nobody has named yet what stays.
  [ -z "$_withdraws" ] || return 0
  _on_way=${1%/*}
  while case $_on_way in "$HOME"/*) true ;; *) false ;; esac; do
    for _kind in file link; do
      _line="$_kind$_tab$_on_way"
      _is_leaving "$_line" || continue
      if [ -e "$_on_way" ] || [ -L "$_on_way" ]; then
        if [ "$_kind" = link ]; then _is_our_link "$_on_way"; else [ ! -L "$_on_way" ] && _is_ours "$_on_way"; fi || continue
        ! _behind_new_link "$_kind" "$_on_way" || continue
        if [ -n "$LOOK" ]; then _clears=yes; continue; fi
        printf '%s\n' "$_line" > "$WORK/goes"
        _asked=$(_of_taken "$NAME" "$WORK/goes" | sed "s/$_tab.*//")
        if [ -n "$_asked" ] && ! grep -qsxF "$_asked" "$PART/shown"; then
          waits "$(_short "$1") would lie behind $(_short "$_on_way"), which stood on $COMPUTER before Loading Dock. No plan has shown that it goes, so move it away"
          return 1
        fi
        _take "$_line" || return 1
      fi
      [ -n "$LOOK" ] || { _LINE=$_line awk '$0 != ENVIRON["_LINE"]' "$ON/made" > "$ON/made.new" && mv -f "$ON/made.new" "$ON/made"; } || return 1
    done
    _on_way=${_on_way%/*}
  done
}

# Whether this version no longer makes a thing, as far as anybody has named it by now.
_is_leaving() {
  ! grep -qsxF "$1" "$WORK/named" || return 1
  if [ -n "$LOOK" ]; then _listed "$1"; else grep -qsxF "$1" "$ON/made" && ! grep -qsxF "$1" "$ON/now"; fi
}

# undo [kind place [key]]   takes off all, or one thing alone. "undo left", for the function of "one_write", takes off by now
# what this version no longer makes.
undo() {
  case $#.${1:-} in
    0.) ;;
    1.left) take_left; return ;;
    *) _line_for "$@"; _take "$_line_is"; return ;;
  esac
  _made > "$CACHE/undo"
  while IFS= read -r _line; do _take "$_line"; done < "$CACHE/undo"
}
