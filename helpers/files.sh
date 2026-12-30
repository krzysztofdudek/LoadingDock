# --- files ------------------------------------------------------------------------------------------------------------
# Beside the list lies a copy of every file as it was written. A file that differs from its copy is somebody else's by now.

_is_ours() {
  cmp -s "$1" "$ON/files$1" || cmp -s "$1" "$ON/files$1.next"
}

# _led_elsewhere <path> <its copy> [in]   whether a link leads to a thing that was not there when the thing was laid. With "in"
# only something in the file is ours, and the file itself may be the link. A link from before, such as ~/.claude, is the
# person's, and is followed. "folders" says where the way led then. For what an older Loading Dock laid it says nothing: there
# a link counts as new when it is younger than the copy, which was written together with the thing.
_led_elsewhere() {
  # That folder is made for this and holds nothing of the person that equals ours, wherever they keep it.
  case $1 in "$OMA"/*) return 1 ;; esac
  _links=$(_links_to "$@")
  case $1 in "$HOME"/*) [ -n "$_links" ] || return 1 ;; esac
  # An old tool lays a skill as a link, and behind it lies its own copy.
  if [ -z "${3:-}" ]; then
    for _one in $AGENTS; do
      _top=$HOME/$(agent "$_one" skills)
      _up=${1%/*}
      while case $_up in "$_top"/*) true ;; *) false ;; esac; do
        [ ! -L "$_up" ] || return 0
        _up=${_up%/*}
      done
    done
  fi
  _was=$(_way_noted "$@")
  if [ -n "$_was" ]; then [ "$_was" != "$(_way_of "$@")" ]; return; fi
  [ -n "$_links" ] || return 1
  _copied=$2
  [ -e "$_copied" ] || _copied=$2.next
  [ -e "$_copied" ] || return 0
  [ -n "$(printf '%s\n' "$_links" | while IFS= read -r _up; do find "$_up" -prune -newer "$_copied"; done)" ]
}

# Each link on the way from the home to a thing, a line each.
_links_to() { # path, its copy, in
  _up=$1
  [ -n "${3:-}" ] || _up=${_up%/*}
  while case $_up in "$HOME"/*) true ;; *) false ;; esac; do
    [ ! -L "$_up" ] || printf '%s\n' "$_up"
    _up=${_up%/*}
  done
}

_folder_of() { (cd "${1%/*}" 2>/dev/null && pwd -P); }

_way_of() {
  if [ -z "${3:-}" ]; then _folder_of "$1"; return; fi
  _real=$(_behind "$1")
  printf '%s/%s' "$(_folder_of "$_real")" "${_real##*/}"
}

_way_noted() { _FILE="${3:+in }$1" awk -F "$_tab" '$1 == ENVIRON["_FILE"] { was = $2 } END { print was }' "$ON/folders" 2>/dev/null; }

# Before the thing is written: after a cut the copy tells, or nothing was written yet.
_note_way() {
  _way=$(_way_of "$@")
  # Without its folder it leads nowhere yet, and who writes makes that first.
  case $_way in '' | "/${1##*/}") return 0 ;; esac
  [ "$(_way_noted "$@")" = "$_way" ] || printf '%s\t%s\n' "${3:+in }$1" "$_way" >> "$ON/folders"
}

# The note ".new" beside the record of a thing in a file says that the file was made for it, and where. An older Loading Dock
# left it empty. The file goes when nothing else is in it, and a link of the person that leads to it stays.
_note_new() { # file, note, the copy of the thing
  if [ ! -e "$1" ]; then _way_of "$1" "" in > "$2"
  elif [ -f "$2" ] && [ ! -s "$2" ] && _led_elsewhere "$1" "$3" in; then rm -f "$2"
  fi
}
_was_new() {
  [ -f "$2" ] || return 1
  if [ -s "$2" ]; then [ "$(cat "$2")" = "$(_way_of "$1" "" in)" ]; else ! _led_elsewhere "$1" "$3" in; fi
}

_came_back() { [ -L "$1" ] || _led_elsewhere "$1" "$ON/files$1"; }

# The same for what would be written now. When neither its way nor its copy is there, a cut came before it was ever written.
# No plan shows the entries of Loading Dock itself, so nobody could say yes to one, and in a file it is written anew.
_led_away() {
  [ -z "${3:-}" ] || [ "$ON" != "$OWN/shell" ] || return 1
  [ -n "$(_way_noted "$@")" ] || [ -e "$2" ] || [ -e "$2.next" ] || return 1
  _led_elsewhere "$@"
}

# Whether a thing of the list is gone, and would now be laid behind a link that came later. That takes a yes.
_moved() { ! [ -e "$1" ] && ! [ -L "$1" ] && _led_away "$@"; }

_wants_yes_behind() { # kind, path, place, key
  _own_kind=folder
  _above=$(_link_above "$2") || { _above=$2 _own_kind=file; }
  in_the_way "On $COMPUTER ${4:+$4 in }$(_short "$2") would now be written behind the link $(_short "$_above"), which was not there when Loading Dock laid it. Make $(_short "$_above") a $_own_kind of its own" \
    "$1" "$3" "${4:-}" || return 1
  differs "it is not there, and would be written behind the link $(_short "$_above"), which leads to $(_short "$(readlink "$_above")")"
  printf '%s\n%s\n%s\n' "$NAME" "$_other" "$(readlink "$_above")" | _signed
}

_same_right() {
  if [ -x "$1" ]; then [ -x "$2" ]; else [ ! -x "$2" ]; fi
}

# How what lies at $2 stands to the file $1, into _stands: new, ours, old (ours, of an earlier version), changed (ours, and
# somebody changed it), same, other (somebody else's) or moved (gone, and a link has come on its way).
_stand() {
  if [ -n "$_clears" ]; then _stands=new
  elif [ ! -e "$2" ] && [ ! -L "$2" ]; then
    _stands=new
    if _listed "file$_tab$2" && _moved "$2" "$ON/files$2"; then _stands=moved; fi
  elif [ -f "$2" ] && cmp -s "$1" "$2"; then
    if _listed "file$_tab$2"; then _stands=ours
    elif _same_right "$1" "$2"; then _stands=same
    else _stands=other
    fi
  elif ! _listed "file$_tab$2"; then _stands=other
  elif [ -f "$2" ] && _is_ours "$2" && ! _came_back "$2"; then _stands=old
  else _stands=changed
  fi
}

# Prints the link on the way from the home to a thing, when there is one. What lies behind it is another tool's or the
# person's own copy, so it is never taken over: a newer version would write there, and "off" would delete there.
_link_above() {
  _up=${1%/*}
  while case $_up in "$HOME"/*) true ;; *) false ;; esac; do
    if [ -L "$_up" ]; then printf '%s' "$_up"; return 0; fi
    _up=${_up%/*}
  done
  return 1
}

_behind_a_link() { # kind, path, and the place when it is another
  in_the_way "On $COMPUTER $(_short "$2") is the same already, but lies behind the link $(_short "$_above"), so it is not taken over. Make $(_short "$_above") a folder of its own, or take the thing away behind it" \
    "$1" "${3:-$(_short "$2")}" || return 1
  differs "it is the same, and lies behind the link $(_short "$_above"), which leads to $(_short "$(readlink "$_above")")"
}

# There a yes would write into the copy of another tool, so there is none.
_no_yes_behind_a_link() { differs "it lies behind the link $(_short "$_above"), so only the person can take it away"; }

lay() { _lay file "$1" "$2"; }

# _lay <kind> <file> <where> [name] [skill]. The kind is what a person calls it: file, command, part, for a file of a skill, or
# service or job, which have a name. The last word stands behind each file of a skill.
_lay() {
  _to=$3
  case $_to in /*) ;; *) _to=$HOME/$_to ;; esac
  _place=${4:-$(_short "$_to")}
  if ! as_laid "$2"; then
    see unknown "$1" "$_place"
    _note "file$_tab$_to"
    return 0
  fi
  if [ -n "$LOOK" ] && [ -z "${5:-}" ] && ! { [ "$1" = command ] && grep -qsxF "${_to##*/}" "$WORK/asked"; }; then
    _say "$1" "$_place"
    _lays "at$_tab$_to" "$_words" "$(_sum_file "$_from")"
  fi
  _make_way "$_to" || return 1
  _stand "$_from" "$_to"
  [ -z "$LOOK" ] || _note "file$_tab$_to"
  _yes=
  case $_stands in
    moved)
      if ! _agreed "$1" "$_place"; then _wants_yes_behind "$1" "$_to" "$_place"; return; fi ;;
    changed | other)
      if _agreed "$1" "$_place"; then
        _yes=yes
        case $1 in service | job) _keep_service "$_to" "$1" || return 1 ;; esac
        _keep "$_to" || return 1
        if [ "$1" = part ]; then _replaced file "$_place"; else _replaced "$1" "$_place"; fi || return 1
      else
        if [ $_stands = other ]; then _not_ours "$1" || return 1
        else in_the_way "On $COMPUTER somebody has changed $(_short "$_to"). Take the change in, or move the file away" "$1" "$_place" || return 1
        fi
        differ "$_to" "$_from" "$(_short "$_to")"
        if _above=$(_link_above "$_to"); then _no_yes_behind_a_link
        elif { [ "$1" = service ] || [ "$1" = job ]; } && ! _is_unit "$_to" "$_unit"; then differs "it is a service of another name, so only the person can take it away"
        elif _cannot_be_kept "$_to"; then :
        elif [ ! -d "$_to" ] && { [ -r "$_to" ] || [ ! -e "$_to" ]; }; then
          _not_this_one "files$_to"
          _sign "$_to" "$_from" "$(_short "$_to")"
        fi
        return 0
      fi ;;
    same)
      if _above=$(_link_above "$_to"); then _behind_a_link "$1" "$_to" "$_place"; return; fi
      if [ -n "$LOOK" ]; then see same "$1" "$_place"; return 0; fi
      [ -n "$TAKES" ] || _not_ours "$1" || return 1
      _take_over "$1" || return 1 ;;
  esac
  if [ -n "$LOOK" ]; then
    # What comes into the plugin's own folder meets nobody.
    case $_stands.$_to in new."$PLACE"/*) ;; new.*) see new "$1" "$_place${_beside:-}" ;; esac
    return 0
  fi
  _note "file$_tab$_to" || return 1
  _copy=$ON/files$_to
  if [ -z "$_yes" ] && [ -f "$_to" ] && cmp -s "$2" "$_to"; then
    cmp -s "$2" "$_copy" || { _clear_records "$_copy" "$ON/files" && cp "$2" "$_copy.next" && mv -f "$_copy.next" "$_copy"; } || return 1
    rm -f "$_copy.next"
    [ "$_stands" != ours ] || _came_back "$_to" || _note_way "$_to"
    return 0
  fi
  # The copy comes first and under a second name, so that a cut leaves a file that equals one of the two.
  mkdir -p "${_to%/*}" && _clear_records "$_copy" "$ON/files" && _note_way "$_to" && cp "$2" "$_copy.next" && _begin "$_to" && cp "$2" "$_half" &&
    { [ ! -x "$2" ] || chmod +x "$_half"; } && mv -f "$_half" "$_to" && mv -f "$_copy.next" "$_copy" || { _not_written "$_to"; return 1; }
  did "wrote $(_short "$_to")"
}

# _clear_records <copy> <folder of the copies>   makes the folder for a copy. Where a file has become a folder since, or a folder
# a file, the copies of what stood there are in the way. Nothing of those can still stand.
_clear_records() {
  if [ -d "$1" ]; then rm -rf "${1:?}" || return 1; fi
  _up=${1%/*}
  while [ "$_up" != "$2" ]; do
    [ ! -f "$_up" ] || rm -f "$_up" || return 1
    _up=${_up%/*}
  done
  mkdir -p "${1%/*}"
}

# What stands there stays as it is, and half a file beside it goes.
_not_written() {
  [ "${_half:-}" != "$1.loading-dock-new" ] || _remove "$_half"
  _told "$(_short "$1") could not be written, and stays as it was"
  broken "$(_short "$1") could not be written, and stays as it was" "make room on the disk of $COMPUTER, then loading-dock up $COMPUTER"
}

_not_ours() {
  in_the_way "On $COMPUTER $(_short "$_to") is there already, and Loading Dock did not write it. Take it in, or move it away" "$1" "$_place"
}

# What is the same stays as it lies, with its time. A link becomes a file of its own, and what it led to is not touched.
# All this comes before the file is on the list, so after a cut it is still somebody's, and taken over again.
_take_over() {
  [ "$1" = part ] || taken_over "$1" "$_place"
  _note_way "$_to"
  [ -L "$_to" ] || return 0
  _begin "$_to" && cp -p "$_to" "$_half" && mv -f "$_half" "$_to" || { _not_written "$_to"; return 1; }
  _told "put a file in place of the link $(_short "$_to")"
}
