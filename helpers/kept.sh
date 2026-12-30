# --- what a yes replaces ----------------------------------------------------------------------------------------------
# It is kept in $KEPT/kept first, each thing in a folder of its own with a number, so that a folder and something in it do not
# meet there: "what" is the thing, and "name" says "first" or "later" and what it is of, such as files/home/x or blocks/home/x.
# What stood there first comes back when the thing of ours goes. What a later yes replaces does not, and is laid where the
# person finds it when the plugin goes. Nothing of the person that lies here is ever only deleted. A field has its old value
# beside its record, as every field has. An older Loading Dock kept things under their own paths, in "files", "blocks",
# "ends" and "later", with the paths of the files in "list".

# Each step here is asked for its end: behind "||" the shell goes on after a line that failed, and on a full disk the only
# copy would be lost.

# _keep <path>: a file, a link or a folder, with its times and its right to run. Fails when no whole copy lies there after it.
_keep() {
  _odd=$(_not_to_keep "$1")
  if [ -n "$_odd" ]; then
    broken "$(_short "$_odd") is a socket, a pipe or a device, which nobody can keep, so nothing was put in the place of $(_short "$1")" "move it away, then loading-dock up $COMPUTER"
    return 1
  fi
  _hold "$1" "files$1" || _not_kept "$1"
}

_not_kept() {
  broken "$(_short "$1") could not be kept, so nothing was put in its place" "make room on the disk of $COMPUTER and see that you may read all of it, then loading-dock up $COMPUTER"
  return 1
}

# The first thing at a path or below it that is no file, no folder and no link.
_not_to_keep() { find "$1" ! -type f ! -type d ! -type l 2>/dev/null | sed -n 1p; }

_cannot_be_kept() { # path. Says so in a look
  _odd=$(_not_to_keep "$1")
  [ -n "$_odd" ] || return 1
  differs "$(_short "$_odd") is a socket, a pipe or a device, which nobody can keep, so only the person can take it away"
}

# Never through a link: one that is broken, or leads out of the folder, is the same when it reads the same.
_same_thing() {
  if [ -L "$1" ] || [ -L "$2" ]; then [ -L "$1" ] && [ -L "$2" ] && [ "$(readlink "$1")" = "$(readlink "$2")" ]
  elif [ -d "$1" ]; then
    [ -d "$2" ] && _all_in "$1" > "$WORK/same.1" && _all_in "$2" > "$WORK/same.2" && cmp -s "$WORK/same.1" "$WORK/same.2"
  else [ -f "$1" ] && [ -f "$2" ] && cmp -s "$1" "$2"
  fi
}

_all_in() (
  cd "$1" 2>/dev/null || exit 1
  # Behind a pipe nobody would hear that something could not be read.
  { find . -type d && echo / && find . -type f -exec cksum {} + && echo / && find . -type f -perm -100 && echo / &&
    find . -type l -exec sh -c 'for _one; do printf "%s > %s\n" "$_one" "$(readlink "$_one")"; done' sh {} +; } > "$WORK/all.in" 2>/dev/null &&
    LC_ALL=C sort "$WORK/all.in"
)

# Deletes a folder also where its owner has no right to write in it. Only for our own copies and what was moved to them. It
# goes into no link.
_remove() {
  if [ -d "$1" ] && [ ! -L "$1" ]; then find "$1" -type d ! -perm -700 -exec chmod u+rwx {} \; 2>/dev/null; fi
  rm -rf "${1:?}"
}

# _begin <path>   sets _half to where its new content is written first, beside it, and nothing stands there then. Of all names
# only this one is ours beside a file of the person, and a link of that name would lead what is written elsewhere. "half" is the
# note by which the next "up" takes away what a cut leaves there. A look writes only into its own folder, which goes with it, so it
# leaves no note: where nothing of Loading Dock stands yet, there is no folder for one either.
_begin() {
  _half=$1.loading-dock-new
  if [ -n "$LOOK" ]; then
    case $1 in "$WORK"/*) _own_aside "$1" && _remove "$_half"; return ;; esac
    see unknown script "writes $(_short "$1") by itself, and nobody knew of it"
    return 1
  fi
  printf '%s\n' "$_half" > "$OWN/half" && _remove "$_half"
}

_clear_half() {
  _half=$(cat "$OWN/half" 2>/dev/null) || return 0
  # A note that was itself cut short names something else.
  case $_half in /*.loading-dock-new) _remove "$_half" ;; esac
  rm -f "$OWN/half"
}

# _whole_copy <from> <to>   fails without a trace at <to>.
_whole_copy() {
  _half=$2.loading-dock-new
  if mkdir -p "$(dirname "$2")" && _begin "$2" && cp -pPR "$1" "$_half" 2>/dev/null && _same_thing "$1" "$_half" &&
    _remove "$2" && mv "$_half" "$2"; then return 0; fi
  _remove "$_half"
  return 1
}

# _first_kept <name>   sets _held to what stood there first. Fails when nothing is kept of it.
_first_kept() {
  for _held in "$KEPT/kept"/*/what; do
    { [ -e "$_held" ] || [ -L "$_held" ]; } && _reads_name "$_held" || continue
    [ "$_which_one $_kept_name" != "first $1" ] || return 0
  done
  case $1 in files/*) grep -qsxF "${1#files}" "$KEPT/list" || return 1 ;; esac
  _held=$KEPT/$1
  [ -e "$_held" ] || [ -L "$_held" ] || return 1
  # An older Loading Dock took the folder around another kept thing for a copy of this one, and put the copy into "later".
  if [ -d "$_held" ] && [ ! -L "$_held" ] && [ -d "$KEPT/later/$1" ] && [ -z "$(find "$_held" ! -type d | sed -n 1p)" ]; then _held=$KEPT/later/$1; fi
}

_reads_name() { { IFS= read -r _which_one && IFS= read -r _kept_name; } 2>/dev/null < "${1%/what}/name"; }

_hold() { # what stands there, its name
  _as_which=first
  if _first_kept "$2"; then
    ! _same_thing "$1" "$_held" || return 0
    _as_which=later
  fi
  _hold_as "$_as_which" "$1" "$2"
}

_hold_as() { # first or later, what stands there, its name
  for _held in "$KEPT/kept"/*/what; do
    if { [ -e "$_held" ] || [ -L "$_held" ]; } && _reads_name "$_held" && [ "$_kept_name" = "$3" ] &&
      { [ "$1" = later ] || [ "$_which_one" = first ]; } && _same_thing "$2" "$_held"; then return 0; fi
  done
  _number=1
  while [ -e "$KEPT/kept/$_number" ]; do _number=$((_number + 1)); done
  _held=$KEPT/kept/$_number/what
  # It has its number only when it is whole.
  _remove "$KEPT/new" && mkdir -p "$KEPT/new" "$KEPT/kept" && _whole_copy "$2" "$KEPT/new/what" &&
    printf '%s\n%s\n' "$1" "$3" > "$KEPT/new/name" && [ "$(sed -n 2p "$KEPT/new/name")" = "$3" ] && mv "$KEPT/new" "$KEPT/kept/$_number"
}

# In one step, because half a folder would look like another one after a cut. Of what is kept its number goes too.
_let_go() {
  _goes=$1
  case $_goes in "$KEPT/kept"/*/what) _goes=${_goes%/what} ;; esac
  mkdir -p "$KEPT" && _remove "$KEPT/done" || return 1
  # A folder moves only when its owner may write in it.
  [ ! -d "$_goes" ] || [ -L "$_goes" ] || [ -w "$_goes" ] || chmod u+rwx "$_goes" || return 1
  mv "$_goes" "$KEPT/done" && _remove "$KEPT/done"
}

# The same for what stands in the place of ours, once a whole copy of it is kept.
_moves_away() {
  _let_go "$1" || {
    broken "$(_short "$1") could not be moved out of the way, so nothing was put in its place. A copy of it is kept" "see that you may move it, then loading-dock plan $COMPUTER"
    return 1
  }
}

# _lay_aside <what was kept> <its name>   for what cannot come back, because somebody has made something else of its place.
# It lies with the data of the plugin, which stay. Sets _beside. What lies there from before is neither written over nor
# written into: then it is before.2.
_lay_aside() {
  _root=${_aside:-$PLACE/data}/before
  _number=1
  while :; do
    _beside=$_root$2
    if _only_folders_to "$_root" "$_beside"; then
      [ -e "$_beside" ] || [ -L "$_beside" ] || break
      ! _same_thing "$1" "$_beside" || return 0
    fi
    _number=$((_number + 1))
    _root=${_aside:-$PLACE/data}/before.$_number
  done
  _whole_copy "$1" "$_beside" || {
    _told "could not lay what stood there before into $(_short "$_beside"). It lies in $(_short "$1")"
    return 1
  }
}

_only_folders_to() { # folder, path below it
  _up=${2%/*}
  while [ "$_up" != "${1%/*}" ]; do
    [ ! -L "$_up" ] && { [ ! -e "$_up" ] || [ -d "$_up" ]; } || return 1
    _up=${_up%/*}
  done
}

# All that is still kept when the plugin goes, and what an older Loading Dock kept under its own path.
_lay_the_rest_aside() {
  for _held in "$KEPT/kept"/*/what; do
    { [ -e "$_held" ] || [ -L "$_held" ]; } && _reads_name "$_held" || continue
    case $_kept_name in files/*) _named=${_kept_name#files} ;; *) _named=/$_kept_name ;; esac
    _lay_aside "$_held" "$_named" || return 1
    case $_kept_name in
      files/*) _named=$(_short "$_named") ;;
      blocks/* | ends/*) _named="the block in $(_short "/${_kept_name#*/}")" ;;
      doors/*) _named="port ${_kept_name#*/}" ;;
      agents/*) _named="the agent plugin ${_kept_name#*/}" ;;
      fields/*) _named="the field ${_kept_name##*/} in $(_short "$(dirname "${_kept_name#fields}")")" ;;
    esac
    did "what a yes replaced at $_named does not come back, and lies in $(_short "$_beside")"
    _let_go "$_held" || return 1
  done
  for _held in files blocks ends later; do
    _held=$KEPT/$_held
    [ -d "$_held" ] && [ -n "$(find "$_held" ! -type d | sed -n 1p)" ] || continue
    _lay_aside "$_held" "/${_held##*/}" || return 1
    did "what a yes replaced and does not come back lies in $(_short "$_beside")"
    _let_go "$_held" || return 1
  done
}

# In a look: when a thing stood here before ours, that one comes back, and not what stands here now.
_not_this_one() {
  ! _first_kept "$1" || _says_not_this_one
}

_says_not_this_one() {
  differs "when $NAME goes, what stood here before Loading Dock comes back, and not this. This is then laid into $(_short "${_aside:-$PLACE/data}/before")"
}

# give_back <list>   puts back what stood there before a yes, unless the thing of ours is on that list. What was kept goes only
# after its thing is back. Fails when one is not, and after a cut it goes on where it was.
# Without a list the plugin goes, and then nothing is left here.
give_back() {
  _kept_list=$1
  _all_back=yes
  # A folder comes back before something in it.
  { cat "$KEPT/list" 2>/dev/null
    for _held in "$KEPT/kept"/*/what; do ! _reads_name "$_held" || printf '%s\n' "$_which_one $_kept_name"; done | sed -n 's/^first files//p'
  } | LC_ALL=C sort -u > "$WORK/kept.paths" || return 1
  while IFS= read -r _path; do _give_back_file "$_path" || _all_back=; done < "$WORK/kept.paths"
  for _held in "$ON/before/doors"/*; do
    [ ! -f "$_held" ] || _give_back_door "${_held##*/}" || _all_back=
  done
  for _held in "$ON/before/agents"/*; do
    [ ! -f "$_held" ] || _give_back_agent "${_held##*/}" || _all_back=
  done
  [ -n "$_all_back" ] || return 1
  [ "$_kept_list" != /dev/null ] || _lay_the_rest_aside
}

_to_do_without() { printf 'To do without it, delete %s' "$(_short "${1%/what}")"; }

# A folder of ours in which no file is left is nobody's.
_clear_empty() {
  [ -d "$1" ] && [ ! -L "$1" ] && [ -z "$(find "$1" ! -type d | head -1)" ] || return 0
  find "$1" -depth -type d -exec rmdir {} \;
}

_give_back_file() {
  _first_kept "files$1" || return 0
  # Also when something else of ours lies in the folder now that has come into its place, or ours stands in the place of the
  # folder around it: that one comes back first.
  ! _PLACE=$1 awk -F "$_tab" '
    BEGIN { place = ENVIRON["_PLACE"] }
    ($1 == "file" || $1 == "link") && index(place "/", $2 "/") == 1 || $1 ~ /^(file|link|field|codex|block|end|item)$/ && index($2, place "/") == 1 { found = 1 }
    END { exit !found }' "$_kept_list" || return 0
  _above=$(_link_above "$1") || _clear_empty "$1"
  # A folder that came back may hold a file of ours, which stood in it when it was kept.
  if [ -z "$_above" ] && { { [ ! -e "$1" ] && [ ! -L "$1" ]; } || { [ -f "$1" ] && [ ! -L "$1" ] && _is_ours "$1" && ! cmp -s "$1" "$_held"; }; }; then
    _whole_copy "$_held" "$1" || {
      _told "could not put $(_short "$1") back. It lies in $(_short "$_held"). $(_to_do_without "$_held")"
      return 1
    }
    did "put $(_short "$1") back as it was before"
  elif ! _same_thing "$1" "$_held"; then
    _lay_aside "$_held" "$1" || return 1
    did "left $(_short "$1") as somebody has made it. What stood there before lies in $(_short "$_beside")"
    _let_go "$_held" && _clear_empty "$KEPT/files$1"
    return
  fi
  _unit=${1##*/}
  case $_unit in *.timer) ;; *) _unit=${_unit%.*} ;; esac
  if [ "$(sed -n 1p "$ON/before/services/$_unit" 2>/dev/null)" = "$1" ]; then _start_again "$_unit" "$(sed -n 2p "$ON/before/services/$_unit")"; fi
  _let_go "$_held" && _clear_empty "$KEPT/files$1"
}

# The first address of a port lies in "doors". That of a later yes is only kept.
_hold_door() {
  if [ ! -f "$KEPT/doors/$1" ]; then _whole_copy "$WORK/door.leads" "$KEPT/doors/$1"
  else cmp -s "$WORK/door.leads" "$KEPT/doors/$1" || _hold_as later "$WORK/door.leads" "doors/$1"
  fi
}

_give_back_door() {
  _held=$ON/before/doors/$1
  ! grep -qsxF "door$_tab$1" "$_kept_list" || return 0
  _led=$(cat "$_held")
  if _door_is_open "$1"; then
    [ "$(_tailscale serve status 2>/dev/null | _door_leads "$1")" = "$_led" ] || did "left port $1, because somebody has opened it. Before, it led to $_led"
  elif _open_door "$1" "$_led"; then did "opened port $1 again, to $_led"
  else
    _told "could not open port $1 again, which led to $_led. $(_to_do_without "$_held")"
    return 1
  fi
  rm -f "$_held"
}

# A line "name" for each plugin of ours, then what stood there: its marketplace, the folder of that, and its name or nothing.
_give_back_agent() {
  _agent=$1
  _all=yes
  cp "$ON/before/agents/$_agent" "$WORK/agents" || return 1
  : > "$WORK/agents.stay" || return 1
  while IFS=$_tab read -r _word _mine _our_name _whose _from _name; do
    _row="$_mine$_tab$_our_name"
    if grep -qsxF "agent$_tab$_agent$_tab$_row" "$_kept_list" || { [ "$_word" = back ] && ! _back_in_agent; }; then
      printf '%s\n' "$_row" >> "$WORK/agents.stay"
    fi
  done < "$WORK/agents"
  # Both lines of one that is back go. The others stay.
  awk -F "$_tab" -v stay="$WORK/agents.stay" 'BEGIN { while ((getline line < stay) > 0) has[line] = 1 } ($2 "\t" $3) in has' "$WORK/agents" > "$WORK/agents.new" || return 1
  if [ -s "$WORK/agents.new" ]; then _whole_copy "$WORK/agents.new" "$ON/before/agents/$_agent" || return 1
  else rm -f "$ON/before/agents/$_agent"
  fi
  [ -n "$_all" ]
}

_back_in_agent() {
  _origin="the marketplace $_whose$([ "$_from" = - ] || printf ' in %s' "$(_short "$_from")")"
  if ! have "$_agent"; then
    did "could not give $_agent its own back, because $_agent is gone. It came from $_origin"
    return 0
  fi
  if _agent_is_theirs "$_agent" "$_mine" "$_our_name" && [ "$_leads" != "$_from" ]; then
    did "left the agent plugin $_our_name in $_agent, because somebody has chosen it. The one before came from $_origin"
    return 0
  fi
  [ "$_from" = - ] || agent "$_agent" market "$_from" </dev/null >/dev/null 2>&1 || :
  [ "$_name" = - ] || agent "$_agent" install "" "$_whose" "$_name" </dev/null >/dev/null 2>&1 || :
  if ! _leads_back; then :
  elif [ "$_name" = - ]; then
    if _agent_is_theirs "$_agent" "$_mine" "$_our_name"; then did "gave $_agent the marketplace $_whose back"; return 0; fi
  elif agent "$_agent" there "$_whose" "$_name" </dev/null 2>/dev/null; then did "gave $_agent its own $_name back"; return 0
  fi
  _told "could not give $_agent its own back. It came from $_origin. $(_to_do_without "$ON/before/agents/$_agent")"
  _all=
  return 1
}

# A program that did not let go of ours would bring the plugin out of our folder.
_leads_back() {
  [ "$_from" = - ] && return 0
  _leads=$(agent "$_agent" where "$_whose" "$([ "$_name" = - ] && echo "$_our_name" || echo "$_name")" 2>/dev/null | sed -n 4p)
  [ "$_leads" = "$_from" ] || [ "$_leads" -ef "$_from" ]
}

# Whether $1 has the marketplace $2 from another folder than ours by now, with or without the plugin $3. Sets _leads to it.
_agent_is_theirs() {
  _leads=
  _is_at=$(agent "$1" where "$2" "$3" 2>/dev/null) || return 1
  [ "$(printf '%s\n' "$_is_at" | sed -n 2p)" = "$2" ] && [ "$(printf '%s\n' "$_is_at" | sed -n 5p)" = known ] || return 1
  _leads=$(printf '%s\n' "$_is_at" | sed -n 4p)
  ! _in_our_place "$_leads" && ! [ "$_leads" -ef "$PROGRAM" ]
}

# Some plugins give the agent programs a folder of their own, beside their program.
_in_our_place() {
  case $1 in "$PLACE"/* | "$(cd "$PLACE" 2>/dev/null && pwd -P)"/?*) return 0 ;; *) return 1 ;; esac
}
