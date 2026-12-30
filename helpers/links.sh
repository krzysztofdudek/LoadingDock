# --- links ------------------------------------------------------------------------------------------------------------
# link <target> <where>: a symbolic link in the home. A target that is not there yet is no reason to wait: the link is right
# as soon as the thing comes, such as a disk that is connected, and nothing is written through it before. "targets" beside the
# list has a row for each link with its target. Files under the paths of the links would meet, when a link takes the place of
# a folder with another one in it.

_is_our_link() { [ -L "$1" ] && grep -qsxF "$1$_tab$(readlink "$1")" "$ON/targets"; }

# Only this target of a link is ours. While a new one is laid both are.
_note_target() { # link, target
  { [ ! -f "$ON/targets" ] || _FILE=$1 awk -F "$_tab" '$1 != ENVIRON["_FILE"]' "$ON/targets"; } > "$ON/targets.new" &&
    printf '%s\t%s\n' "$1" "$2" >> "$ON/targets.new" && grep -qxF "$1$_tab$2" "$ON/targets.new" && mv -f "$ON/targets.new" "$ON/targets"
}

# Whether two paths name one place, also when one goes over a link or, on a Mac, is written with other capitals.
_one_place() {
  [ "$1" != "$2" ] || return 0
  if [ -e "$2" ] && [ ! -L "$2" ] && [ "$1" -ef "$2" ]; then return 0; fi
  [ "${1%/*}/" -ef "${2%/*}/" ] || return 1
  if [ "$SYSTEM" = mac ]; then [ "$(printf '%s' "${1##*/}" | tr '[:upper:]' '[:lower:]')" = "$(printf '%s' "${2##*/}" | tr '[:upper:]' '[:lower:]')" ]
  else [ "${1##*/}" = "${2##*/}" ]
  fi
}

# Whether a link at $2 would lead to itself or into the folder that it replaces: over the path of the target as it is
# written, and as it is without its links.
_leads_to_itself() { # target, link
  _up=$1
  while [ ! -d "$_up/" ]; do _up=${_up%/*}; done
  _real=$(cd "$_up/" && pwd -P)${1#"$_up"}
  for _up in "$1" "$_real"; do
    while [ -n "$_up" ]; do
      ! _one_place "$_up" "$2" || return 0
      _up=${_up%/*}
    done
  done
  return 1
}

# A path from the home, without a slash at its end: with one, the shell would look behind a link and not at it.
_from_home() {
  _path=$1
  case $_path in
    '') return ;;
    '~/'*) _path=$HOME/${_path#'~/'} ;;
    /*) ;;
    *) _path=$HOME/$_path ;;
  esac
  while case $_path in ?*/) true ;; *) false ;; esac; do _path=${_path%/}; done
  printf '%s' "$_path"
}

# Over all that a yes would replace, without following a link, and over the target.
_sign_link() { # what stands there, target
  {
    printf '%s\n%s\n%s\n' "$NAME" "$_other" "$2"
    if [ -L "$1" ]; then readlink "$1"
    elif [ -d "$1" ]; then
      (cd "$1" && find . | sort | while IFS= read -r _file; do
        echo "$_file"
        if [ -L "$_file" ]; then readlink "$_file"; elif [ -f "$_file" ]; then cksum < "$_file"; fi
      done)
    else cksum < "$1"
    fi
  } | _signed
}

link() {
  _target=$(_from_home "$(as_said "$1")")
  _to=$(_from_home "$2")
  case $HOME/ in "$_to"/*) _to= ;; esac
  case $_to/ in */./* | */../*) _to= ;; esac
  [ -z "$_target" ] || [ -z "$_to" ] || ! _leads_to_itself "$_target" "$_to" || _to=
  if [ -z "$_target" ] || [ -z "$_to" ]; then
    broken "no link can be laid from \"$2\" to \"$1\"" "name a target, and a place of its own in the home that is not the target and does not hold it"
    return 1
  fi
  _place=$(_short "$_to")
  _entry="link$_tab$_to"
  _lays "at$_tab$_to" "link $_place" "link $_target"
  _make_way "$_to" || return 1
  if [ -n "$_clears" ]; then _stands=new
  elif [ ! -e "$_to" ] && [ ! -L "$_to" ]; then
    _stands=new
    if _listed "$_entry" && _moved "$_to" "$ON/targets"; then _stands=moved; fi
  elif [ -L "$_to" ] && [ "$(readlink "$_to")" = "$_target" ]; then
    if _listed "$_entry"; then _stands=ours; else _stands=same; fi
  elif ! _listed "$_entry"; then _stands=other
  elif _is_our_link "$_to" && ! _led_elsewhere "$_to" "$ON/targets"; then _stands=old
  else _stands=changed
  fi
  [ -z "$LOOK" ] || _note "$_entry"
  case $_stands in
    moved) _agreed link "$_place" || { _wants_yes_behind link "$_to" "$_place"; return; } ;;
    changed | other)
      if _agreed link "$_place"; then
        _keep "$_to" && _replaced link "$_place" || return 1
        # In one step: a folder half deleted would be another one after a cut.
        if [ -d "$_to" ] && [ ! -L "$_to" ]; then
          _moves_away "$_to" || return 1
        fi
      else
        if [ $_stands = other ]; then _not_ours link || return 1
        else in_the_way "On $COMPUTER somebody has put something else at $_place, where Loading Dock laid a link. Move it away" link "$_place" || return 1
        fi
        if [ -L "$_to" ]; then differs "it leads to $(_short "$(readlink "$_to")"), and would lead to $(_short "$_target")"
        elif [ -d "$_to" ]; then differs "a folder stands there"
        else differs "a file stands there"
        fi
        if _above=$(_link_above "$_to"); then _no_yes_behind_a_link
        elif _cannot_be_kept "$_to"; then :
        elif [ -L "$_to" ] || [ -r "$_to" ]; then
          _not_this_one "files$_to"
          _sign_link "$_to" "$_target"
        fi
        return 0
      fi ;;
    same)
      if _above=$(_link_above "$_to"); then _behind_a_link link "$_to" "$_place"; return; fi
      if [ -n "$LOOK" ]; then see same link "$_place"; return 0; fi
      [ -n "$TAKES" ] || _not_ours link || return 1
      taken_over link "$_place" ;;
  esac
  if [ -n "$LOOK" ]; then
    case $_stands.$_to in new."$PLACE"/*) ;; new.*) see new link "$_place" ;; esac
    return 0
  fi
  _note "$_entry" || return 1
  _row="$_to$_tab$_target"
  case $_stands in
    ours | same)
      _note_target "$_to" "$_target" || return 1
      [ $_stands = ours ] && _led_elsewhere "$_to" "$ON/targets" || _note_way "$_to"
      return 0 ;;
  esac
  # The target is written down first, so that a cut leaves a link that is known as ours.
  mkdir -p "${_to%/*}" && printf '%s\n' "$_row" >> "$ON/targets" && grep -qxF "$_row" "$ON/targets" && _note_way "$_to" &&
    { [ -d "$_to" ] && [ ! -L "$_to" ] || rm -f "$_to"; } &&
    [ ! -e "$_to" ] && [ ! -L "$_to" ] && ln -s "$_target" "$_to" && _note_target "$_to" "$_target" || {
    broken "the link $_place could not be laid" "make room on the disk of $COMPUTER and see that its folder can be written, then loading-dock up $COMPUTER"
    return 1
  }
  did "laid the link $_place to $(_short "$_target")"
}
