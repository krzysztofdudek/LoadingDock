# What the scripts of the plugins may call, the same on both systems. What differs lies in linux.sh and mac.sh.
#
# A plugin's settings are variables here too, with small letters. So every name in this folder that is not a function
# begins with _ or has capitals, or it would overwrite one of them.
#
# A plugin calls a function without a _ alone. Nothing in this folder and in "programs" calls one of short, value_of, plain, made,
# as_made, says, stop, is_older, stays_on, yes_to and in_time: a script that stands on a computer from before may
# have a function of that name for itself. And each function with a _ that such a script calls keeps its name and its meaning.

_tab=$(printf '\t')
_trial=

# --- what a script says -----------------------------------------------------------------------------------------------

# CHANGED has a service start again. It is "before" when "up" did not end the last time or has another version now, and
# "yes" when this run has changed something. What a running service cannot have read yet is only told.
did()    { CHANGED=yes; _owe; _told "$1"; }
_told()  { [ -n "$LOOK" ] || printf '  %s: %s\n' "$NAME" "$1"; }
says()   { _told "$1"; }
broken() { printf 'broken\t%s. To mend it: %s\n' "$1" "$2" >> "$ANSWER"; }
waits()  { printf 'waits\t%s\n' "$1" >> "$ANSWER"; }

# awaits <file> "<sentence>"   for "up" of a plugin that works without the file, all but one setting. It ends well then, what needs
# the plugin does not wait, and "plan" says when the file is there and may run. "check" of the plugin has to say the sentence too.
awaits() {
  if [ -n "$LOOK" ]; then waits "$2"; else printf '%s\n' "$1" "$2" > "$ON/awaits"; fi
}

# leans_on <file>   for "up": a setting works with this file of somebody else. When the same "up" takes it away, the plugin is
# asked once more, "withdraw" first, and "plan" says when it is gone.
leans_on() { [ -n "$LOOK" ] || printf '%s\n' "$1" > "$ON/leans"; }

# _stops_after_20 <number> [signal]   stops a program that takes too long. Start it in the background. The sleep goes with it, or it
# would stay behind for as long.
_stops_after_20() {
  trap 'kill $_sleeps 2>/dev/null; exit 0' TERM
  sleep 20 &
  _sleeps=$!
  wait $_sleeps
  kill "${2:--TERM}" "$1"
}

# _call_off <number>   ends the one that would have stopped what took too long. The bash of a Mac tells of a child that was
# killed, also in a script, unless somebody waits for it with its errors sent away.
_call_off() {
  kill "$1" 2>/dev/null || :
  wait "$1" 2>/dev/null || :
}

# in_time <program> <words…>   runs a program in the home, and ends it after 20 seconds. Then it returns more than 128.
in_time() {
  (cd "$HOME" && exec "$@") </dev/null &
  _number=$!
  (_stops_after_20 $_number -9) >/dev/null 2>&1 &
  _ended=0
  wait $_number 2>/dev/null || _ended=$?
  _call_off $!
  return $_ended
}

# A service that was taken over goes on as it runs, so a change before it has to be remembered when "up" is cut in between.
# "owes" stands beside the list until "up" comes to its end, with the services that have read all of it by now.
_owe() {
  [ -z "$LOOK" ] || return 0
  [ ! -f "$ON/now" ] || printf '%s\n' ${_passed:-} > "$ON/owes"
}
_owed() { [ -f "$ON/owes" ] && ! grep -qxF "$1" "$ON/owes"; }
_pass() {
  _passed="${_passed:-} $1"
  [ ! -f "$ON/owes" ] || echo "$1" >> "$ON/owes"
}

# In a look also what an earlier plugin, or this one, would bring. An installer brings what was just looked for in vain.
have() {
  if command -v "$1" >/dev/null 2>&1; then return 0; fi
  [ -n "$LOOK" ] || return 1
  _lacked=$1
  grep -qsxF "$1" "$WORK/brings"
}

# act "<what comes>" <function> [words]: a change that no helper makes. A look only names it. One that stays inside the
# plugin's own folder in ~/.oma meets nobody, so its words are empty, and a look says nothing.
act() {
  if [ -n "$LOOK" ]; then
    [ -z "$1" ] || grep -qsF "new$_tab$_tab$1$_tab" "$WORK/seen" || see new "" "$1"
    return 0
  fi
  shift
  "$@"
}

# was <setting>: its value at the last "up" that came to its end. Fails when nobody knows it.
was() (
  _from=$ON/worked
  if [ ! -f "$ON/now" ]; then
    [ -f "$ON/made" ] || exit 1
    _from=$ON/settings
  fi
  [ -f "$_from" ] || exit 1
  unset "$1"
  . "$_from"
  eval "printf '%s\n' \"\${$1-}\""
)

# dropped <setting>: whether an entry that a list had at the last "up" that came to its end is not in it any more.
dropped() {
  was "$1" > "$WORK/was" || return 1
  eval "printf '%s\n' \"\$$1\"" > "$WORK/is"
  awk -v is="$WORK/is" 'BEGIN { while ((getline line < is) > 0) has[line] = 1 } $0 != "" && !($0 in has) { gone = 1 } END { exit !gone }' "$WORK/was"
}

# A path the way a person writes it: ~/.config.
_short() {
  case $1 in
    "$HOME"/*) printf '~%s' "${1#"$HOME"}" ;;
    *) printf '%s' "$1" ;;
  esac
}

short() { _short "$1"; }

# Whether a line of the list is there from before, or from this run.
_listed() { grep -qsxF "$1" "$ON/made" "$ON/now"; }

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

# --- a command that another one of the same name stands for ------------------------------------------------------------
# A conversation that runs goes on calling a command where it found it. So a link to ours takes that place.

# link_to_ours <where another one stood> <our command>   over theirs in one step, so that the name is never missing.
link_to_ours() {
  _note "link$_tab$1" && _note_target "$1" "$OMA/bin/$2" && _note_way "$1" &&
    rm -f "$1.loading-dock-new" && ln -s "$OMA/bin/$2" "$1.loading-dock-new" &&
    mv -f "$1.loading-dock-new" "$1" || {
    broken "the link $(_short "$1") could not be laid" "make room on the disk of $COMPUTER and see that its folder can be written, then loading-dock up $COMPUTER"
    return 1
  }
}

# Whether such a link stands there, whoever laid it.
leads_to_ours() { [ -L "$1" ] && { [ "$(readlink "$1")" = "$OMA/bin/$2" ] || [ "$1" -ef "$OMA/bin/$2" ]; }; }

# One that Loading Dock laid stays as long as the plugin. One laid by hand is left to the person.
keep_link() {
  _is_our_link "$1" || return 0
  _note "link$_tab$1"
}

# --- a command from npm -----------------------------------------------------------------------------------------------
# npm_command <command> <its file in its package>   The setting "packages" has a line "name version integrity" for the
# package of that name and for each that it needs, so two computers get the same files. One that the person installed
# with npm, and that is not newer, is renewed by a link to ours where it stood, and comes back when the plugin goes.
npm_command() {
  _wanted=$(printf '%s\n' "$packages" | awk -v name="$1" '$1 == name { print $2 }')
  [ -n "$_wanted" ] || { broken "the setting packages has no line for $1" "write one under $NAME, such as \"$1 1.0.0 sha512-…\""; return 1; }
  _theirs=$(_on_path "$1" "$(printf '%s' "$PATH" | tr ':' '\n' | grep -vxF "$OMA/bin" | paste -s -d : -)") || _theirs=
  _taken_over=
  if [ -z "$_theirs" ]; then _keep_our_links "$1"
  elif leads_to_ours "$_theirs" "$1"; then keep_link "$_theirs"
  else
    _real=$(_behind "$_theirs")
    case $_real in
      */node_modules/"$1"/*)
        # shellcheck disable=SC2295
        _has=$(_get field "${_real%/node_modules/$1/*}/node_modules/$1/package.json" version | tr -d '"')
        [ ! -w "${_theirs%/*}" ] || _taken_over=yes ;;
      *) mkdir -p "$WORK/look"; _has=$(_version_of "$1" "$_theirs") ;;
    esac
    if _is_older "$_wanted" "$_has"; then
      ! _listed "file$_tab$OMA/bin/$1" || act "~/.oma/bin/$1 goes, so that $1 $_has is what runs" _ours_goes "$1" || return 1
      waits "On $COMPUTER $1 $_has at $(_short "$_theirs") is newer than $_wanted of the card, and an older one does not take its place. Under $NAME write the commit and the packages of $_has or newer"
      return 1
    fi
  fi
  act "" _npm_install "$1" || return 1
  if [ -z "$_taken_over" ]; then launcher "$1" node "$PROGRAM/node_modules/$1/$2"; return; fi
  [ -n "$LOOK" ] || _keep "$_theirs" || return 1
  # Else the launcher would say that theirs stays.
  _searched=$PATH; PATH=/usr/bin:/bin
  launcher "$1" node "$PROGRAM/node_modules/$1/$2"
  PATH=$_searched; unset _searched
  act "a link to ours in place of $(_short "$_theirs"), which is $1 $_has from npm, so that open conversations still find it. Theirs comes back when $NAME goes" _link_in_place "$_theirs" "$1" || return 1
  [ -z "$LOOK" ] || _note "link$_tab$_theirs"
}

# The links of the list that lead to our command of that name, wherever they were laid.
_our_links() { # command
  cat "$ON/made" "$ON/now" 2>/dev/null |
    _NAMED=$1 awk -F "$_tab" '$1 == "link" && !seen[$2]++ { n = split($2, part, "/"); if (part[n] == ENVIRON["_NAMED"]) print $2 }' |
    while IFS= read -r _at; do ! leads_to_ours "$_at" "$1" || printf '%s\n' "$_at"; done
}

# On a shorter PATH, such as that of ssh, nobody finds where a link of ours stands. It stays all the same.
_keep_our_links() { # command
  _our_links "$1" > "$WORK/links"
  while IFS= read -r _at; do keep_link "$_at"; done < "$WORK/links"
}

# Our command and the links to it go, and what stood at a link before comes back. The program stays for a later card.
_ours_goes() { # command
  _our_links "$1" > "$WORK/links"
  while IFS= read -r _at; do
    _off "link$_tab$_at" || return 1
    cat "$ON/made" "$ON/now" > "$WORK/stays" 2>/dev/null
    _kept_list=$WORK/stays
    _give_back_file "$_at" || return 1
  done < "$WORK/links"
  _off "file$_tab$OMA/bin/$1"
}

# Takes one thing and its line off both lists.
_off() { # line
  _take "$1" || return 1
  for _list in "$ON/made" "$ON/now"; do
    [ ! -f "$_list" ] || { _LINE=$1 awk '$0 != ENVIRON["_LINE"]' "$_list" > "$_list.new" && mv -f "$_list.new" "$_list"; } || return 1
  done
}

_link_in_place() {
  link_to_ours "$1" "$2" && did "laid the link $(_short "$1") to ~/.oma/bin/$2, in place of the one from npm"
}

# A lock of npm out of the lines of "packages". Without a second word it prints the package.json that belongs to it. All
# of them are named there: npm installs out of the lock alone only what somebody there asks for.
_npm_files() { # command, lock
  printf '%s\n' "$packages" | awk -v command="$1" -v lock="${2:-}" '
    NF == 3 {
      n++; name[n] = $1; version[n] = $2; sum[n] = $3
      needs = needs (needs == "" ? "" : ", ") "\"" $1 "\": \"" $2 "\""
    }
    END {
      root = "\"name\": \"loading-dock-" command "\", \"dependencies\": { " needs " }"
      if (!lock) { print "{ " root " }"; exit }
      printf "{ \"name\": \"loading-dock-%s\", \"lockfileVersion\": 3, \"requires\": true, \"packages\": {\n\"\": { %s }", command, root
      # Without the address npm asks the registry that this computer is set to, and still takes only what has that sum.
      for (i = 1; i <= n; i++) printf ",\n\"node_modules/%s\": { \"version\": \"%s\", \"integrity\": \"%s\" }", name[i], version[i], sum[i]
      print "\n} }"
    }'
}

# Beside the one that stands, so that a failure leaves that one.
_npm_install() { # command
  # A cut between the two renamings below has left the old one aside.
  [ -e "$PROGRAM" ] || [ ! -d "$PROGRAM.old" ] || mv "$PROGRAM.old" "$PROGRAM" || return 1
  _npm_files "$1" lock > "$CACHE/package-lock.json"
  [ ! -d "$PROGRAM/node_modules/$1" ] || ! cmp -s "$CACHE/package-lock.json" "$PROGRAM/package-lock.json" || return 0
  rm -rf "$PROGRAM.new"
  mkdir -p "$PROGRAM.new" && _npm_files "$1" > "$PROGRAM.new/package.json" && cp "$CACHE/package-lock.json" "$PROGRAM.new/" || return 1
  # What the person has set for their own installs stops this one. Their registry and proxy still count.
  if ! (cd "$PROGRAM.new" && npm_config_cache="$CACHE/npm" npm ci --global=false --location=project --before=null --min-release-age=null --omit=dev --ignore-scripts --no-audit --no-fund </dev/null > "$CACHE/npm.txt" 2>&1); then
    broken "npm did not install $1" "read $(_short "$CACHE/npm.txt") on $COMPUTER, then loading-dock up $COMPUTER"
    return 1
  fi
  rm -rf "$PROGRAM.old" && { [ ! -e "$PROGRAM" ] || mv "$PROGRAM" "$PROGRAM.old"; } && mv "$PROGRAM.new" "$PROGRAM" && rm -rf "$PROGRAM.old" || return 1
  did "installed $1 with npm"
}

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

launcher() {
  _name=$1
  shift
  _reach "command-$_name" "$(_plain_path)" "$@"
  [ -z "$_lacks" ] || _say_lacks "the command $_name"
  _lacks=
  {
    echo '#!/bin/sh'
    # Typed with its whole path it may run where nobody looks into this folder, and what it calls may lie here too.
    # The folder of a program that is named whole comes last, for what it starts by itself.
    _beside_it=
    [ -z "$_whole" ] || _beside_it=":'$(printf '%s' "${_whole%/*}" | sed "s/'/'\\\\''/g")'"
    case $1 in */* | sh | env) ;; *) printf 'PATH=$PATH:$HOME/.oma/bin%s\n' "$_beside_it" ;; esac
    printf 'exec'
    _place=0
    for _word; do
      _place=$((_place + 1))
      [ -z "$_whole" ] || [ $_place != $_at_word ] || _word=$_whole
      case $_word in *\'*) _word=$(printf '%s' "$_word" | sed "s/'/'\\\\''/g") ;; esac
      printf " '%s'" "$_word"
    done
    printf ' "$@"\n'
  } > "$CACHE/$_name.launcher"
  chmod +x "$CACHE/$_name.launcher"
  [ -z "$LOOK" ] || echo "$_name" >> "$WORK/brings"
  _beside=
  if [ -n "$LOOK$TAKES" ] && [ ! -e "$OMA/bin/$_name" ]; then
    _at=$(command -v "$_name") || _at=
    case $_at in
      /*)
        _named=
        ! _is_named command "$(_short "$_at")" || _named=yes
        if [ -n "$_named" ] || _does_the_same "$_at" "$@"; then
          if [ -n "$LOOK" ]; then
            [ -n "$_named" ] || see same command "$(_short "$_at")"
            _note "file$_tab$OMA/bin/$_name"
            return 0
          fi
          [ -n "$_named" ] || _take_row "command$_tab$(_short "$_at")$_tab"
        fi
        _beside=" (before the one at $(_short "$_at"), which stays)" ;;
    esac
  fi
  _changed=$CHANGED
  _lay command "$CACHE/$_name.launcher" ".oma/bin/$_name" || return 1
  [ "$_stands" != new ] || CHANGED=$_changed
  _beside=
}

# Whether a command in another folder is our launcher, or leads to a file that it names. Ours is laid beside it.
_does_the_same() {
  _at=$1
  shift
  as_laid "$CACHE/$_name.launcher"
  ! cmp -s "$_at" "$_from" || return 0
  for _word; do
    case $_word in /*) [ ! -f "$_word" ] || [ ! "$_word" -ef "$_at" ] || return 0 ;; esac
  done
  return 1
}

# taken <command> [version of ours] [the commands that come with it]
# Whether this computer has a command of that name from somebody else. With a version, ours could stand in for it: "plan"
# shows a sign, and after a yes it is not taken any more, so the script goes on and lays ours. Theirs stays where it is.
taken() {
  _at=$(command -v "$1") || {
    # What another plugin brings before this one is taken by then.
    [ -z "$LOOK" ] || printf '%s\n' "$1" ${3:-} >> "$WORK/asked"
    return 1
  }
  ! _listed "file$_tab$_at" || return 1
  if [ -n "${2:-}" ] && ! _others_renew "$_at"; then
    _offered "$@"
    return
  fi
  _is_used "$1"
}

_is_used() { [ -z "$LOOK" ] || grep -qsF "used${_tab}command$_tab$1 at " "$WORK/seen" || see used command "$1 at $(_short "$_at")"; }

# Whether the system's packages or Homebrew brought a command, which renew it. Not what npm put beside theirs, nor what
# lies in ~/.oma.
_others_renew() {
  case $1 in "$OMA"/*) return 0 ;; /*) ;; *) return 0 ;; esac
  case $(_behind "$1") in
    */Cellar/* | */Caskroom/* | /nix/*) return 0 ;;
    */node_modules/* | /usr/local/*) return 1 ;;
    /usr/* | /bin/* | /sbin/* | /opt/local/* | /snap/*) return 0 ;;
    *) return 1 ;;
  esac
}

# The yes is noted with the commands before ours is laid, so it holds after a cut too, and "takes" names them.
_offered() { # command, version of ours, the commands that come with it
  _theirs=$(_short "$_at")
  ! grep -qsF "command$_tab$_theirs$_tab" "$ON/taken" || return 1
  if [ -z "$LOOK" ]; then
    # The next "plan" looks here again for the sign, also when nothing else has changed.
    _agreed command "$_theirs" || { : > "$ON/offers"; return 0; }
  else
    ! grep -qsxF "row${_tab}command$_tab$_theirs" "$WORK/seen" || return 1
    _has=$(_version_of "$1" "$_at")
    # Nobody is asked whether agents shall get an older one than the person has.
    if _is_older "$2" "$_has"; then _is_used "$1"; return 0; fi
    _comes="$2${3:+, with $(printf '%s' "$3" | sed 's/ / and /g')}"
    printf 'offer\tcommand\t%s\t%s\n' "$_theirs" "$1${_has:+ $_has} at $_theirs (ours would be $_comes)" >> "$WORK/seen"
    printf '%s\n' "$NAME" "command $_theirs" "$_has" "$_comes" | _signed
    grep -qsxF "$(sed -n "\$s/^sign$_tab//p" "$WORK/seen")" "$PART/signs" || return 0
  fi
  for _one in "$1" ${3:-}; do
    _at=$(command -v "$_one") && ! _listed "file$_tab$_at" && ! _others_renew "$_at" || continue
    if [ -n "$LOOK" ]; then printf 'row\tcommand\t%s\n' "$(_short "$_at")" >> "$WORK/seen"
    else _take_row "command$_tab$(_short "$_at")$_tab"
    fi
  done
  return 1
}

# What a command says of its version, or nothing. It is asked with a home of its own and without what this session knows, so
# it writes nothing here. One in Python would take seconds, and has it beside itself.
_version_of() { # command, path
  _real=$(_behind "$2")
  for _info in "${_real%/bin/*}"/lib/python*/site-packages/"$1"-[0-9]*.dist-info; do
    [ -d "$_info" ] || continue
    _info=${_info##*/"$1"-}
    printf '%s' "${_info%.dist-info}"
    return 0
  done
  case $(head -c 200 "$_real" 2>/dev/null | LC_ALL=C tr -d '\000' | LC_ALL=C sed -n 1p) in '#!'*python*) return 0 ;; esac
  (cd "$WORK/look" && exec env -i HOME="$WORK/look" PATH="$PATH" COREPACK_ENABLE_NETWORK=0 "$2" --version) > "$WORK/version" 2>/dev/null </dev/null &
  _number=$!
  (_stops_after_20 $_number -9) >/dev/null 2>&1 &
  wait $_number 2>/dev/null || :
  _call_off $!
  _version_in < "$WORK/version"
}

# Whether the first version is before the second. What has no numbers is not.
_is_older() {
  awk -v one="$1" -v two="$2" 'BEGIN {
    if (one !~ /^[0-9]/ || two !~ /^[0-9]/) exit 1
    n = split(one, a, "."); m = split(two, b, ".")
    for (i = 1; i <= n || i <= m; i++) if (a[i] + 0 != b[i] + 0) exit !(a[i] + 0 < b[i] + 0)
    exit 1
  }'
}

# is_older <version> <version>   the same, also for a text with a version in it.
is_older() { _is_older "$(_as_version "$1")" "$(_as_version "$2")"; }
_as_version() { case $1 in [0-9]*) printf '%s' "$1" ;; *) printf '%s\n' "$1" | _version_in ;; esac; }

# The first version in a text.
_version_in() { LC_ALL=C awk 'match($0, /[0-9]+\.[0-9]+(\.[0-9]+)*/) { print substr($0, RSTART, RLENGTH); exit }'; }

# The program of the node of Loading Dock, as an install that asks node for its own path writes it. Fails where ours does not
# stand, or is too old for such an install. In a look also where this "up" will lay it.
_our_node() {
  if grep -qsF "$OMA/node/program/bin/node" "$OMA/bin/node"; then
    case $("$OMA/bin/node" --version 2>/dev/null) in v2[4-9].* | v[3-9][0-9].*) "$OMA/bin/node" -p process.execPath 2>/dev/null ;; *) return 1 ;; esac
  elif [ -n "$LOOK" ] && grep -qsxF node "$WORK/brings"; then printf '%s\n' "$OMA/node/program/bin/node"
  else return 1
  fi
}

# names_other_node <file>…: whether a command or a service that such an install wrote starts a node that is not ours. The
# files are noted, so that "plan" looks at the plugin again for them, also when nothing else has changed.
names_other_node() {
  [ -n "$LOOK" ] || printf '%s\n' "$@" > "$ON/node-files"
  _ours=$(_our_node) || return 1
  sed -n -e "s/^node='\(.*\/node\)'\$/\1/p" -e 's/^ExecStart="\([^"]*\/node\)" .*/\1/p' \
    -e 's/.*<string>\([^<]*\/node\)<\/string><string>.*/\1/p' "$@" 2>/dev/null | grep -qvxF "$_ours"
}

# For a program that the person installed themselves and that keeps its own files in ~/.oma/<plugin>. Then "up" lays nothing,
# and all of that folder stays when the plugin goes.
theirs() {
  if [ -n "$LOOK" ]; then : > "$WORK/theirs"; else : > "$ON/theirs"; fi
}

# For a program that keeps its own settings and data in ~/.oma/<plugin>. A script calls it outside its functions, so that it
# holds before anything is made: the settings are no obstacle and stay when the plugin goes, and nobody but the program makes
# "data". What cannot come back is then laid beside that folder.
keeps_config() {
  _keeps=yes
  _aside=$PLACE
  [ -z "$LOOK" ] || _note "folder$_tab$PLACE/config"
}

_make_folders() {
  mkdir -p "$CONFIG" "$CACHE"
  [ -n "$_keeps" ] || mkdir -p "$DATA"
}

# --- what the install of a program itself put here --------------------------------------------------------------------
# Some programs have an install of their own, and a person may have used it by hand. A plugin that finds the same leaves
# all of it as it stands, says so with these, and later renews it and takes it off with that install.

# stands <kind> <place> [key]: this is the same, and no helper lays it. A look says so, and "up" takes it over.
stands() {
  if [ -z "$LOOK" ]; then taken_over "$@"
  elif ! _is_named "$1" "$2${3:+ $3}"; then see same "$@"
  fi
}

# Whether the program's own install put a thing here that is taken over, or in a look is the same.
_is_named() {
  grep -qsF "$1$_tab$2$_tab" "$ON/taken" || { [ -n "$LOOK" ] && grep -qsF "same$_tab$1$_tab$2$_tab" "$WORK/seen"; }
}

# knows <path>: what lies there in the plugin's own folder is answered for, so it does not keep the plugin away.
# knows <kind> <place> [key]: it stays on the list, though no helper lays it in this run.
knows() {
  if [ $# -gt 1 ]; then _line_for "$@"; _note "$_line_is"; return; fi
  # A whole folder counts by its name: what runs out of it may make files in it at any moment. One that is a link does not.
  case $1 in "$PLACE/program" | "$PLACE/config" | "$PLACE/cache")
    if [ ! -L "$1" ]; then [ -z "$LOOK" ] || _note "folder$_tab$1"; return 0; fi ;;
  esac
  [ -z "$LOOK" ] || find "$1" ! -type d 2>/dev/null | while IFS= read -r _one; do _note "file$_tab$_one"; done
}

# own_program <what it is called> <path>…: whether $PLACE/program holds just these paths of the repository in $PROGRAM, as
# they were at the version that lies there or at an earlier one. Sets own_at to that commit.
own_program() {
  _called=$1
  shift
  for _one; do knows "$PLACE/program/$_one"; done
  _where=$(_short "$PLACE/program")
  own_at=$(_commit_with "$PLACE/program" "" HEAD "" "$@") && return 0
  own_at=
  # Without the history nobody can say more than that it is another one.
  past again || return 1
  _later=$(_commit_with "$PLACE/program" "" --all "" "$@") || _later=
  if [ -n "$_later" ]; then _way="Write that version for $NAME: $_later"
  else _way="Take it off with its install/off, when the one of Loading Dock may stand in its place"
  fi
  in_the_way "On $COMPUTER $_called was installed by hand, and it is not the version $version nor an earlier one. $_way" file "$_where" || return 1
  if [ -n "$_later" ]; then differs "it is at $_later, which is not part of $version"
  else
    differs "$(for _one; do
      diff -rq "$PLACE/program/$_one" "$PROGRAM/$_one" >/dev/null 2>&1 || { echo "$_one is as in no version up to $version"; break; }
    done)"
  fi
}

# own_since <commit noted> <what it is called> <path>…: the same for one that was taken over already, which somebody may have
# installed anew by hand since then. One that is still as it was noted may be newer than the card's.
own_since() {
  _noted=$1
  shift
  _called=$1
  shift
  own_at=$_noted
  if [ "$_noted" = "$(at_commit)" ] && _as_brought "$PLACE/program" "" "" "$@"; then return 0; fi
  past || return 1
  _last=$(git --git-dir="$PAST" log -1 --format=%H "$_noted" -- "$@" 2>/dev/null) || _last=
  [ -n "$_last" ] && [ "$(_commit_with "$PLACE/program" "" "$_noted" "" "$@")" = "$_last" ] ||
    own_program "$_called" "$@"
}

# own_command <path> <mark>: whether a command is still the one that the install wrote.
own_command() {
  if [ ! -L "$1" ] && [ -x "$1" ] && grep -qs "$2" "$1"; then stands command "$(_short "$1")"; return; fi
  in_the_way "On $COMPUTER $(_short "$1") is not the command that the install of $NAME put there. Run its install/up again, or take it off with its install/off" \
    command "$(_short "$1")" || return 1
  differs "it is gone, or somebody else wrote it"
}

# own_service <service> <its file> <word>: whether it runs, and its file is as install/up at own_at writes it between the
# lines with that word. What install/up works out itself, behind a $, may be other.
own_service() {
  if ! _of_commit "${own_at:-$(at_commit)}" install/up | awk -v word="$3" -v file="$2" '
    $0 == word { inside = 0 }
    inside { line[++n] = $0 }
    $0 ~ "<<" word "$" { inside = 1 }
    END {
      while ((getline has < file) > 0) {
        want = line[++i]
        at = index(want, "$")
        if (i > n || (at ? substr(has, 1, at - 1) != substr(want, 1, at - 1) : has != want)) exit 1
      }
      exit !(n && i == n)
    }' || ! grep -qsF "$PLACE/program/" "$2"; then
    in_the_way "On $COMPUTER the service $1 is not as the install of $NAME writes it. Run its install/up again, or take it off with its install/off" service "$1" || return 1
    if [ -e "$2" ]; then differs "$(_short "$2") has a line that install/up does not write, or lacks one"
    else differs "there is no $(_short "$2")"
    fi
  elif ! _service_runs "$1"; then
    in_the_way "On $COMPUTER the service $1 of a $NAME installed by hand does not run. Start it, or take it off with its install/off" service "$1" || return 1
    differs "it is set up the same, and does not run"
  else stands service "$1"
  fi
}

# _of_commit <commit> <path>   prints a file as it was at that commit. Only one that is not here is asked for.
_of_commit() {
  if [ "$1" = "$(at_commit)" ]; then cat "$PROGRAM/$2" 2>/dev/null
  else past && git --git-dir="$PAST" show "$1:$2" 2>/dev/null </dev/null
  fi
}

# The path of a folder below $PROGRAM, as git names it. Nothing for $PROGRAM itself.
_below_program() {
  _below=${1#"$PROGRAM"}
  while :; do
    case $_below in
      /*) _below=${_below#/} ;;
      ./*) _below=${_below#./} ;;
      */) _below=${_below%/} ;;
      .) _below= ;;
      *) break ;;
    esac
  done
  printf '%s' "$_below"
}

# _hashes <folder> [path]…   the files there as git names their content, each with its path.
_hashes() (
  cd "$1" 2>/dev/null || exit 1
  shift
  find "$@" -name .git -prune -o -type f ! -name .DS_Store -print 2>/dev/null | sed 's|^\./||' > "$WORK/holds.files"
  # In a folder of a repository git reads a short path from the top of that repository.
  _HERE=$(pwd) awk '{ print ENVIRON["_HERE"] "/" $0 }' "$WORK/holds.files" | git hash-object --no-filters --stdin-paths 2>/dev/null |
    paste - "$WORK/holds.files"
)

# Whether the lines on the input are just those in $WORK/holds. With "yes" that may hold more.
_holds() {
  awk -v more="$1" -v holds="$WORK/holds" '
    BEGIN { while ((getline line < holds) > 0) { has[line] = 1; n++ } }
    !($0 in has) { wrong = 1 }
    END { exit wrong || !NR || (NR != n && !more) }'
}

# _as_brought <folder> <folder below $PROGRAM> <yes when the first may hold more> [path]…   whether the two hold the same files.
# It asks no history.
_as_brought() {
  _here=$1 _below=$2 _more=$3
  shift 3
  _hashes "$_here" "$@" > "$WORK/holds"
  [ -s "$WORK/holds" ] || return 1
  _hashes "$PROGRAM${_below:+/$_below}" "$@" > "$WORK/holds.ours"
  _holds "$_more" < "$WORK/holds.ours"
}

# _commit_with <folder> <folder below $PROGRAM> <HEAD, --all or a commit> <yes when the first folder may hold more> [path]…
# Prints the last commit at which the two hold the same files. HEAD is the one that lies in $PROGRAM, and what came before it.
_commit_with() {
  _here=$1 _below=$2 _which=$3 _more=$4
  shift 4
  [ $# != 0 ] || set -- .
  if [ "$_which" = HEAD ]; then
    _which=$(at_commit) || return 1
    if _as_brought "$_here" "$_below" "$_more" "$@"; then printf '%s' "$_which"; return 0; fi
  else _hashes "$_here" "$@" > "$WORK/holds"
  fi
  [ -s "$WORK/holds" ] && past || return 1
  # The paths are counted from the top of the repository.
  if [ -z "$_below" ]; then git --git-dir="$PAST" log --format=%H "$_which" -- "$@"
  else git --git-dir="$PAST" log --format=%H "$_which" -- "$_below"
  fi > "$WORK/commits" 2>/dev/null </dev/null || return 1
  while IFS= read -r _commit; do
    if git --git-dir="$PAST" -c core.quotePath=off ls-tree -r "$_commit:$_below" -- "$@" 2>/dev/null </dev/null | sed 's/^[^ ]* [^ ]* //' | _holds "$_more"; then
      printf '%s' "$_commit"
      return 0
    fi
  done < "$WORK/commits"
  return 1
}

# --- bringing things --------------------------------------------------------------------------------------------------
# What comes from git lies in $PROGRAM without its history: a maker's may be many times larger than the files, and Codex copies
# the whole folder. Beside it stands $PROGRAM.commit: the commit, the version that was asked for, and each file of the maker, a
# line each. A whole commit id comes alone, for which git has to be 2.5 or newer (2.13 was tried), and the address has to give it out. If not,
# the repository comes whole and is thrown away behind the files.
# It is brought into cache/git/<commit> of Loading Dock first, with "tree" and "commit" in it. A look reads it there, and "up"
# moves it into its place. Where nothing of Loading Dock stands yet, that is a throwaway folder.

# at_commit [folder]   prints the commit that "fetch" laid into $PROGRAM.
at_commit() {
  set -- "${1:-$PROGRAM}"
  [ -d "$1" ] || return 1
  # An older Loading Dock had it in the repository. The last one is where a cut has left it.
  for _one in "$1.commit" "$1/.git/loading-dock" "$1.commit.new"; do
    [ ! -s "$_one" ] || { sed -n 1p "$_one"; return 0; }
  done
  return 1
}

_stands_at() { # folder, version
  _is=$(at_commit "$1") || return 1
  [ "$_is" != "$2" ] || return 0
  if _is_short "$2"; then case $_is in "$2"*) return 0 ;; esac; fi
  if [ -s "$1.commit" ]; then [ "$(sed -n 2p "$1.commit")" = "$2" ]
  else [ -d "$1/.git" ] && [ "$(git -C "$1" rev-parse -q --verify "$2^{commit}" 2>/dev/null)" = "$_is" ]
  fi
}

_is_whole() { case $1 in *[!0-9a-f]*) return 1 ;; esac; [ ${#1} = 40 ] || [ ${#1} = 64 ]; }
_is_short() { case $1 in *[!0-9a-f]*) return 1 ;; esac; [ ${#1} -ge 7 ]; }

# fetch <address> <version> [aside]   with "aside" it only brings it, and prints the folder in which it can be read before it
# takes its place.
fetch() {
  if [ "${3:-}" = aside ]; then
    if _stands_at "$PROGRAM" "$2"; then printf '%s\n' "$PROGRAM"; return 0; fi
    _bring_commit "$1" "$2" && printf '%s\n' "$_kept/tree"
    return
  fi
  _address=$1
  if [ -n "$LOOK" ]; then _fetch_aside "$1" "$2"; return 0; fi
  _after_a_cut || return 1
  if _stands_at "$PROGRAM" "$2"; then
    # Where the disk is full it goes the next time.
    _without_history "$2" || :
    _laid_at=$PROGRAM
    return 0
  fi
  _first=
  [ -e "$PROGRAM" ] || _first=yes
  _from_beside "$2" || _bring_commit "$1" "$2" || return 1
  _into_place || { _told "could not lay $1 at $2 into $(_short "$PROGRAM")"; return 1; }
  _laid_at=$PROGRAM
  # Where nothing lay before, nothing that runs has read it.
  if [ -n "$_first" ]; then _told "brought $1 at $2"; else did "brought $1 at $2"; fi
}

# In a look PROGRAM is a link in a throwaway folder that leads to what was brought. Nobody sees a question of git there.
_fetch_aside() {
  if _stands_at "$PROGRAM" "$2"; then _laid_at=$PROGRAM; return 0; fi
  : > "$WORK/own-copy"
  mkdir -p "$WORK/aside"
  export GIT_TERMINAL_PROMPT=0
  # The cache of a look is empty, and the real one may hold it.
  _tree=$PROGRAM
  case $PROGRAM in "$CACHE"/*) _tree=$PLACE/cache/${PROGRAM#"$CACHE"/} ;; esac
  if ! _stands_at "$_tree" "$2"; then
    if ! _from_beside "$2" && ! _bring_commit "$1" "$2"; then
      rm -rf "$WORK/aside/$NAME" "$WORK/aside/$NAME.commit"
      see unknown program "what git would bring from $1"
      will_bring
      return 0
    fi
    _tree=$_kept/tree
  fi
  _is=$(at_commit "$_tree" || sed -n 1p "$_kept/commit")
  rm -rf "$WORK/aside/$NAME"
  ln -s "$_tree" "$WORK/aside/$NAME"
  printf '%s\n%s\n' "$_is" "$2" > "$WORK/aside/$NAME.commit"
  stands_aside
}

# In a look the folder of what was brought is only a link. Whoever writes there gets a copy of their own first.
_own_aside() { # path that will be written
  case $1 in "$WORK/aside/$NAME"/*) ;; *) return 0 ;; esac
  [ -L "$WORK/aside/$NAME" ] || return 0
  "$_system_cp" -R "$WORK/aside/$NAME/." "$WORK/aside/$NAME.own" && "$_system_rm" "$WORK/aside/$NAME" &&
    "$_system_mv" "$WORK/aside/$NAME.own" "$WORK/aside/$NAME"
}

# _bring_commit <address> <version>   sets _kept to the folder with "tree" and "commit". Fails without a trace.
_bring_commit() {
  _fetched_into
  # Another word than a commit id may lead elsewhere the next time, so what it brought counts for this run alone.
  if _is_short "$2"; then set -- "$1" "$2" "$2"
  else set -- "$1" "$2" "$(_WANTED="$1$_tab$2$_tab" awk 'index($0, ENVIRON["_WANTED"]) == 1 { found = substr($0, length(ENVIRON["_WANTED"]) + 1) } END { print found }' "$WORK/brought" 2>/dev/null)"
  fi
  if [ -n "$3" ]; then
    for _kept in "$WORK/fetched/$3"* "$OWN/cache/git/$3"*; do
      [ ! -d "$_kept/tree" ] || [ ! -s "$_kept/commit" ] || return 0
    done
  fi
  "$_system_rm" -rf "${_new:?}"
  if "$_system_mkdir" -p "$_new" && _files_of_commit "$1" "$2" "$_new/tree" && _keep_new; then
    printf '%s\t%s\t%s\n' "$1" "$2" "$_is" >> "$WORK/brought"
    return 0
  fi
  "$_system_rm" -rf "${_new:?}"
  return 1
}

_fetched_into() {
  _in=$WORK/fetched
  [ ! -d "$OWN/data" ] || _in=$OWN/cache/git
  _new=$_in/new.$$
}

_files_of_commit() { # address, version, folder
  # With its address as origin, as a clone has it: by that git-lfs finds what it brings.
  if ! { _is_whole "$2" && git init -q "$3" && git -C "$3" remote add origin "$1" &&
    git -C "$3" -c protocol.version=2 fetch -q --depth 1 --no-tags origin "$2" </dev/null &&
    git -C "$3" checkout -q --force --detach "$2" </dev/null; } 2>/dev/null; then
    "$_system_rm" -rf "${3:?}"
    git clone -q --no-checkout "$1" "$3" </dev/null || return 1
  fi
  _is=$(git -C "$3" rev-parse -q --verify "$2^{commit}") || { echo "$1 has no $2" >&2; return 1; }
  git -C "$3" checkout -q --force --detach "$_is" </dev/null && _note_commit "$3" "$2" "${3%/*}/commit" && "$_system_rm" -rf "$3/.git"
}

# _note_commit <repository> <version> <file>
_note_commit() { { git -C "$1" rev-parse HEAD && printf '%s\n' "$2" && git -C "$1" -c core.quotePath=off ls-files; } > "$3" 2>/dev/null; }

_keep_new() {
  _kept=$_in/$_is
  # Another "plan" may have brought it meanwhile. One that lacks something is what a cut has left.
  if [ -d "$_kept/tree" ] && [ -s "$_kept/commit" ]; then "$_system_rm" -rf "${_new:?}"; return 0; fi
  "$_system_rm" -rf "${_kept:?}" && "$_system_mv" "$_new" "$_kept"
}

# What this script has already laid elsewhere is not asked for twice: the maker's files are copied from there, and not what
# was made beside them. Sets _kept as above.
_from_beside() { # version
  [ -n "${_laid_at:-}" ] && [ "$_laid_at" != "$PROGRAM" ] && [ -s "$_laid_at.commit" ] && _stands_at "$_laid_at" "$1" || return 1
  _fetched_into
  "$_system_rm" -rf "${_new:?}"
  sed '1,2d; s|^|./|' "$_laid_at.commit" > "$WORK/listed"
  if "$_system_mkdir" -p "$_new/tree" && (cd "$_laid_at" && COPYFILE_DISABLE=1 tar -cf "$_new/tar" -T "$WORK/listed") 2>/dev/null &&
    tar -xf "$_new/tar" -C "$_new/tree" && "$_system_rm" -f "$_new/tar" && "$_system_cp" "$_laid_at.commit" "$_new/commit" && _keep_new; then return 0; fi
  "$_system_rm" -rf "${_new:?}"
  return 1
}

# The new one takes the place of the old one by renaming, so that a cut leaves one of them whole. What lies beside the old one:
#   .loading-dock-old and .commit.old   the old one, while the new one takes its place
#   .commit.new            the note of the new one. Without a .commit the new one is in its place already
_into_place() {
  # Nothing is lost when it fails before the old one is moved.
  if [ -s "$PROGRAM/.git/loading-dock" ]; then _without_history "" || return 1; fi
  mkdir -p "$(dirname "$PROGRAM")" && rm -rf "$PROGRAM.loading-dock-new" && mv "$_kept/tree" "$PROGRAM.loading-dock-new" && cp "$_kept/commit" "$PROGRAM.commit.half" || return 1
  if [ -e "$PROGRAM" ] && [ -s "$PROGRAM.commit" ]; then
    mv "$PROGRAM.commit.half" "$PROGRAM.commit.new" && mv "$PROGRAM" "$PROGRAM.loading-dock-old" && mv "$PROGRAM.commit" "$PROGRAM.commit.old" || return 1
  else
    rm -rf "$PROGRAM" "$PROGRAM.commit" && mv "$PROGRAM.commit.half" "$PROGRAM.commit.new" || return 1
  fi
  mv "$PROGRAM.loading-dock-new" "$PROGRAM" && _from_the_old || return 1
  rm -rf "$_kept"
}

_after_a_cut() {
  if [ ! -e "$PROGRAM" ] && [ -d "$PROGRAM.loading-dock-old" ]; then
    [ ! -f "$PROGRAM.commit.old" ] || mv "$PROGRAM.commit.old" "$PROGRAM.commit" || return 1
    mv "$PROGRAM.loading-dock-old" "$PROGRAM" || return 1
  elif [ -e "$PROGRAM" ] && [ ! -s "$PROGRAM.commit" ] && [ -s "$PROGRAM.commit.new" ]; then
    _from_the_old || return 1
  fi
  rm -rf "$PROGRAM.loading-dock-old" "$PROGRAM.loading-dock-new" "$PROGRAM.commit.old" "$PROGRAM.commit.new" "$PROGRAM.commit.half"
}

# What the plugin has made beside the maker's files goes on: what npm brought, or a browser.
_from_the_old() {
  if [ -d "$PROGRAM.loading-dock-old" ]; then
    (cd "$PROGRAM.loading-dock-old" && find . ! -name .) | sed 's|^\./||' | _LIST=$PROGRAM.commit.old LC_ALL=C awk '
      BEGIN {
        while ((getline line < ENVIRON["_LIST"]) > 0) if (++n > 2) {
          has[line]
          while (sub(/\/[^\/]*$/, "", line)) has[line]
        }
      }
      last != "" && index($0, last "/") == 1 { next }
      !($0 in has) { last = $0; print }' > "$WORK/beside" || return 1
    while IFS= read -r _one; do
      [ ! -e "$PROGRAM/$_one" ] && [ ! -L "$PROGRAM/$_one" ] && [ -e "$PROGRAM.loading-dock-old/$_one" ] || continue
      mkdir -p "$(dirname "$PROGRAM/$_one")" && mv "$PROGRAM.loading-dock-old/$_one" "$PROGRAM/$_one" || return 1
    done < "$WORK/beside"
  fi
  mv "$PROGRAM.commit.new" "$PROGRAM.commit" && rm -rf "$PROGRAM.loading-dock-old" "$PROGRAM.commit.old"
}

# What an older Loading Dock brought has its whole history in it.
_without_history() { # version
  [ -d "$PROGRAM/.git" ] || return 0
  if [ ! -s "$PROGRAM.commit" ]; then
    [ -s "$PROGRAM/.git/loading-dock" ] && _note_commit "$PROGRAM" "$1" "$PROGRAM.commit.half" && mv "$PROGRAM.commit.half" "$PROGRAM.commit" || return 1
  fi
  rm -rf "$PROGRAM/.git"
}

# past [again]   sets PAST to a repository with the commits and the trees behind what "fetch" brought, for those who compare what
# stands here with an earlier version. A file comes only when it is asked for, where the address can do that. "again" has it ask
# for what is new there. Fails, and says so, when git does not bring it.
past() {
  _stood=$(at_commit) || return 1
  PAST=$WORK/past/$NAME
  [ ! -d "$OWN/data" ] || PAST=$OWN/cache/past/$NAME
  if [ "$(git --git-dir="$PAST" config remote.origin.url 2>/dev/null)" != "$_address" ]; then
    _new=$PAST.new.$$
    "$_system_rm" -rf "${_new:?}" "${PAST:?}"
    "$_system_mkdir" -p "$(dirname "$PAST")"
    if { git clone -q --bare --filter=blob:none "$_address" "$_new" || { "$_system_rm" -rf "$_new"; git clone -q --bare "$_address" "$_new"; }; } </dev/null 2>/dev/null &&
      "$_system_mv" "$_new" "$PAST"; then : > "$WORK/past.$NAME"
    else
      "$_system_rm" -rf "${_new:?}"
      _no_past
      return 1
    fi
  fi
  if ! _has_past || { [ "${1:-}" = again ] && [ ! -f "$WORK/past.$NAME" ]; }; then
    git --git-dir="$PAST" fetch -q origin "+refs/heads/*:refs/heads/*" --tags </dev/null 2>/dev/null && : > "$WORK/past.$NAME"
  fi
  # A commit may be on no branch.
  _has_past || git --git-dir="$PAST" fetch -q origin "$_stood" </dev/null 2>/dev/null
  _has_past || { _no_past; return 1; }
}

_has_past() { GIT_NO_LAZY_FETCH=1 git --git-dir="$PAST" cat-file -e "$_stood^{commit}" 2>/dev/null; }

_no_past() { waits "git does not bring the history of $_address, so nobody can tell which version stands on $COMPUTER. See that $COMPUTER reaches it, then loading-dock up $COMPUTER"; }

# In a look nothing comes, unless a third word says that the look has to read it.
archive() {
  [ -n "$2" ] || { broken "nobody wrote down the sum of $1" "add it to the settings of $NAME"; return 1; }
  [ "$(cat "$PROGRAM/.archive" 2>/dev/null)" != "$2" ] || return 0
  if [ -n "$LOOK" ]; then
    if [ -z "${3:-}" ]; then will_bring; return 0; fi
    : > "$WORK/own-copy"
    mkdir -p "$WORK/aside"
    stands_aside
  fi
  _first=
  [ -e "$PROGRAM" ] || _first=yes
  curl -fsSL "$1" -o "$CACHE/archive" </dev/null
  _sum=$(_sum_of "$CACHE/archive")
  if [ "$_sum" != "$2" ]; then
    printf '  %s: the sum of what came is "%s", and "%s" was written down\n' "$NAME" "$_sum" "$2"
    broken "$1 is not the file it should be" "leave it, and tell the person that this address gives out something else than before"
    return 1
  fi
  rm -rf "$PROGRAM.loading-dock-new" "$PROGRAM.loading-dock-open"
  mkdir -p "$PROGRAM.loading-dock-open"
  case $1 in
    *.zip) unzip -q "$CACHE/archive" -d "$PROGRAM.loading-dock-open" </dev/null ;;
    *) tar -xzf "$CACHE/archive" -C "$PROGRAM.loading-dock-open" ;;
  esac
  # Some makers put all into one folder, and some do not.
  _only=$(ls -A "$PROGRAM.loading-dock-open")
  if [ -d "$PROGRAM.loading-dock-open/$_only" ]; then mv "$PROGRAM.loading-dock-open/$_only" "$PROGRAM.loading-dock-new"; rmdir "$PROGRAM.loading-dock-open"
  else mv "$PROGRAM.loading-dock-open" "$PROGRAM.loading-dock-new"
  fi
  echo "$2" > "$PROGRAM.loading-dock-new/.archive"
  rm -rf "$PROGRAM" "$PROGRAM.commit" "$CACHE/archive"
  mv "$PROGRAM.loading-dock-new" "$PROGRAM"
  if [ -n "$_first" ]; then _told "brought $1"; else did "brought $1"; fi
}

# bring <folder> [.]   copies a folder of the plugin into $PROGRAM, or with a point its content alone.
bring() {
  _into=$PROGRAM/$1
  [ "${2:-}" != . ] || _into=$PROGRAM
  if diff -r "$PLUGIN/$1" "$_into" >/dev/null 2>&1; then return 0; fi
  if [ -n "$LOOK" ]; then
    : > "$WORK/own-copy"
    if [ "${2:-}" = . ]; then stands_aside; _into=$PROGRAM; fi
    case $_into in "$WORK"/*) _own_aside "$_into" ;; *) will_bring; return 0 ;; esac
  fi
  _first=
  [ -e "$_into" ] || _first=yes
  rm -rf "${_into:?}"
  mkdir -p "${_into%/*}"
  cp -R "$PLUGIN/$1" "$_into"
  if [ -n "$_first" ]; then _told "brought its folder $1"; else did "brought its folder $1"; fi
}

# installer <shell> <address> <command>   runs it when there is no such command. One that somebody else has put there is
# used, and stays theirs, wherever it lies: "off" takes away only what this plugin brought.
installer() {
  if [ -n "${3:-}" ] && _at=$(command -v "$3"); then
    [ -z "$LOOK" ] || brought || see used program "$3 at $(_short "$_at")"
    return 0
  fi
  if [ -n "$LOOK" ]; then
    if [ -n "${3:-}" ]; then
      ! have "$3" || return 0
      see new program "$3, by the installer from $2"
    else see unknown program "what the installer from $2 brings"
    fi
    _lacked=${3:-${_lacked:-}}
    [ -z "$_lacked" ] || echo "$_lacked" >> "$WORK/brings"
    return 0
  fi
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

# Only a file counts: a shell would name its own "true" too. LOADING_DOCK_ROOT is empty on a real computer. The tests put
# their folder there, so that no program of the computer they run on counts.
_on_path() ( # name, PATH
  IFS=:
  set -f
  for _folder in $2; do
    _root=
    case $_folder in /usr/* | /bin | /opt/homebrew/*) _root=${LOADING_DOCK_ROOT:-} ;; esac
    case $_folder in
      /*) [ -f "$_root$_folder/$1" ] && [ -x "$_root$_folder/$1" ] && { printf '%s\n' "$_folder/$1"; exit 0; } ;;
    esac
  done
  exit 1
)

# By the folder that it really lies in: fnm names one of its own for each session. A plugin that has cut PATH for a
# moment keeps the one of the run in _searched.
_found_here() {
  _found=$(_on_path "$1" "${_searched:-$PATH}") || return 1
  _folder=$(cd -P "${_found%/*}" 2>/dev/null && pwd -P) || return 1
  printf '%s/%s\n' "$_folder" "${_found##*/}"
}

# _reach <note> <plain PATH> <words…>   A service, and a shell that knows only the system, have a short PATH. Sets _whole
# to the path by which the program has to be named where that PATH does not find it, as with the node of nvm, and
# _at_word to the place of that word. Sets _lacks to the program where nobody finds it. $ON/reached/<note> keeps the name
# and the path, for a later run and for "plan": an empty path where nobody found it.
_reach() {
  _noted=$ON/reached/$1
  _its_path=$2
  shift 2
  _whole= _lacks= _prog= _at_word=0
  for _word; do
    _at_word=$((_at_word + 1))
    case $_word in
      PATH=*) _prog=; break ;;
      *=*) ;;
      *) _prog=$_word; break ;;
    esac
  done
  # A note of before would have "plan" look for a program that is named here no more.
  case $_prog in '' | */* | -*) [ -n "$LOOK" ] || rm -f "$_noted"; return 0 ;; esac
  if ! _on_path "$_prog" "$_its_path" >/dev/null && ! { [ -n "$LOOK" ] && grep -qsxF "$_prog" "$WORK/brings"; }; then
    # The noted one stays: two ways in may find two versions, and each "up" would start the service again.
    if { IFS= read -r _was_name && IFS= read -r _was; } 2>/dev/null < "$_noted" &&
      [ "$_was_name" = "$_prog" ] && [ -f "$_was" ] && [ -x "$_was" ]; then _whole=$_was
    elif ! _whole=$(_found_here "$_prog"); then _whole= _lacks=$_prog
    fi
  fi
  [ -n "$LOOK" ] || {
    if [ -n "$_whole$_lacks" ]; then mkdir -p "$ON/reached" && printf '%s\n' "$_prog" "$_whole" > "$_noted"
    else rm -f "$_noted"
    fi
  }
}

_say_lacks() { # what starts it
  broken "$1 starts $_lacks, which is found neither in the PATH of a service nor in that of this run" "install $_lacks on $COMPUTER, then loading-dock up $COMPUTER"
}

# A note goes with the service or the command that is made no more, or "plan" would look for its program for ever.
_forget_reached() {
  for _file in "$ON/reached"/*; do
    case ${_file##*/} in
      service-*) _line=service$_tab${_file##*/service-} ;;
      job-*) _line=job$_tab${_file##*/job-} ;;
      *) _line=file$_tab$OMA/bin/${_file##*/command-} ;;
    esac
    grep -qxF "$_line" "$ON/made" || rm -f "$_file"
  done
}

# _lay_unit <file> <where> [job]: the file of the service or the job $_unit. One of somebody is the same only while it runs, or
# is set to run. Sets _was_theirs to yes when it was, and then nothing but a change of this run has it start again.
_lay_unit() {
  _was_theirs=
  _sort=${3:-service}
  _is_there="is there already and does not run" _stopped="does not run" _runs_now="runs already, and Loading Dock did not start it" _goes_by=runs _begin_it="Start it"
  if [ $_sort = job ]; then
    _is_there="is there already and is not set to run" _stopped="is not set to run" _runs_now="is set to run already, and Loading Dock did not set it" _goes_by="is set to run" _begin_it="Set it to run"
  fi
  ! grep -qsxF "$_unit" "$ON/as-it-ran" || _was_theirs=yes
  if ! _listed "$_sort$_tab$_unit" && ! _listed "file$_tab$HOME/$2"; then
    # A yes sees what stands there written anew and started, as with one that is not the same.
    if _agreed $_sort "$_unit" && cmp -s "$1" "$HOME/$2"; then
      _keep_service "$HOME/$2" $_sort && _keep "$HOME/$2" && _replaced $_sort "$_unit" || return 1
    elif [ ! -e "$HOME/$2" ] && [ ! -L "$HOME/$2" ]; then
      # A job would end a service of its name, wherever the file of that one lies.
      if [ $_sort = job ] && ! _is_going && ! _listed "service$_tab$_unit" && _service_runs "$_unit"; then
        in_the_way "On $COMPUTER a service $_unit runs already, and Loading Dock did not start it. Take it off, or give this job another name" service "$_unit" || return 1
        differs "it runs, and not out of $(_short "$HOME/$2")"
        return 0
      fi
      if _is_going; then
        in_the_way "On $COMPUTER a $_sort $_unit $_runs_now. Take it off, or give this one another name" $_sort "$_unit" || return 1
        differs "it $_goes_by, and not out of $(_short "$HOME/$2")"
        return 0
      fi
    elif as_laid "$1" && cmp -s "$_from" "$HOME/$2"; then
      _was_theirs=yes
      if ! _is_going && ! _service_waits "$_unit"; then
        in_the_way "On $COMPUTER the $_sort $_unit $_is_there, and Loading Dock did not write it. $_begin_it, or take it off" $_sort "$_unit" || return 1
        differs "it is set up the same, and $_stopped"
        if _above=$(_link_above "$HOME/$2"); then _no_yes_behind_a_link; else _sign "$HOME/$2" "$_from" "$_unit"; fi
        return 0
      fi
      # Until an "up" comes to its end the next one has to know this too, or it starts the service again each time.
      [ -n "$LOOK" ] || [ -z "$TAKES" ] || [ $_sort = job ] || grep -qsxF "$_unit" "$ON/as-it-ran" || echo "$_unit" >> "$ON/as-it-ran"
    fi
  fi
  _lay $_sort "$1" "$2" "$_unit"
}

_is_going() { if [ $_sort = job ]; then _job_is_set "$_unit"; else _service_runs "$_unit"; fi; }

# Whether a service may go on as it runs.
_goes_on() {
  if [ -n "$_was_theirs" ]; then { [ "$CHANGED" != yes ] && ! _owed "$_unit"; } || return 1; else [ -z "$CHANGED" ] || return 1; fi
  _service_runs "$_unit" || return 1
  _pass "$_unit"
}

# How the service that a yes replaces stands, before anything of it is touched.
_keep_service() {
  [ ! -f "$ON/before/services/$_unit" ] || return 0
  mkdir -p "$ON/before/services" &&
    printf '%s\n%s\n' "$1" "$(_state_of "$1" "${2:-service}")" > "$ON/before/services/$_unit.new" &&
    mv -f "$ON/before/services/$_unit.new" "$ON/before/services/$_unit" || _not_kept "$1"
}

# What a timer starts is not started when it comes back: its timer is.
_state_of() { # file, kind
  _state_now=$(_service_state "$_unit")
  [ "$2" != job ] || [ ! -e "${1%.*}.timer" ] || [ "$1" = "${1%.*}.timer" ] || _state_now=${_state_now%runs}
  printf '%s' "$_state_now"
}

# runs <service> [address]   whether it runs, and answers at that address within 15 seconds. A look says yes. With "now" in
# place of the address it says how it is at this moment, a look too.
runs() {
  if [ "${2:-}" = now ]; then _service_runs "$1"; return; fi
  [ -z "$LOOK" ] || return 0
  _service_runs "$1" || return 1
  [ -n "${2:-}" ] || return 0
  _tries=0
  until curl -s -o /dev/null "$2" </dev/null; do
    [ $_tries -lt 15 ] || return 1
    sleep 1
    _tries=$((_tries + 1))
  done
}

# stop <service>   without a word, and it stays on the list. A look stops nothing.
stop() { [ -n "$LOOK" ] || _service_off "$1"; }

# One that dies at once runs for a moment too, and its system starts it again and again.
_look_again() {
  if [ -n "${_lacks:-}" ]; then _say_lacks "the service $1"; _lacks=; return 0; fi
  sleep 3
  if _service_runs "$1"; then _pass "$1"; _told "started $1"; CHANGED=yes
  else
    # The noted program may be what no longer does, so the next "up" searches anew.
    rm -f "$ON/reached/service-$1"
    broken "$1 stopped right after its start" "read why, as the skill look-after says"
  fi
}

# --- jobs -------------------------------------------------------------------------------------------------------------

# job <name> <when> <words…>   starts a program again and again: at a time of the day, as 06:00, or so long after the last one,
# as 10m or 2h. Only its own change sets the timer anew, and nothing here starts the job.
job() {
  _unit=${1:-} _when=${2:-}
  # Caretaker keeps no log of a longer name.
  if ! printf '%s\n' "$_unit" | awk 'NR > 1 || length($0) > 60 || !/^[abcdefghijklmnopqrstuvwxyz0123456789][abcdefghijklmnopqrstuvwxyz0123456789-]*$/ { wrong = 1 } END { exit wrong }'; then
    broken "a job cannot be named \"$_unit\"" "in the script of $NAME give it a name of small letters, numbers and hyphens, 60 at most"
    return 1
  fi
  if ! printf '%s\n' "$_when" | awk 'NR > 1 || !/^(([01][0-9]|2[0-3]):[0-5][0-9]|[1-9][0-9]?[0-9]?[0-9]?[mh])$/ { wrong = 1 } END { exit wrong }'; then
    broken "the job $_unit cannot run at \"$_when\"" "in the script of $NAME say a time of the day, as 06:00, or how long to wait, as 10m or 2h"
    return 1
  fi
  if [ $# -lt 3 ]; then
    broken "the job $_unit has nothing to start" "in the script of $NAME write the program behind $_when"
    return 1
  fi
  shift 2
  case $_when in *:*) _every=1d ;; *) _every=$_when ;; esac
  _reach "job-$_unit" "$(_plain_path)" "$@"
  [ -z "$_lacks" ] || _say_lacks "the job $_unit"
  _lacks=
  _write_job "$@"
  if [ -n "$LOOK" ]; then
    _lay_job || return 1
    _note "job$_tab$_unit"
    _seen_as_one
    return 0
  fi
  _was_no "service$_tab$_unit" || return 1
  # After a cut the files may be new already, and the timer that is set still the old one.
  _job_stands && _job_is_set "$_unit" || grep -qsxF "$_unit" "$ON/to-set" || echo "$_unit" >> "$ON/to-set" || return 1
  _lay_job || return 1
  _note "job$_tab$_unit"
  grep -qsxF "$_unit" "$ON/to-set" || return 0
  ! _service_waits "$_unit" || return 0
  _set_job "$_unit"
  if ! _job_is_set "$_unit"; then
    broken "$_unit could not be set to run" "read what stands above, then loading-dock up $COMPUTER"
    return 0
  fi
  case $_when in *:*) did "set $_unit to run at $_when" ;; *) did "set $_unit to run every $_when" ;; esac
  _LINE=$_unit awk '$0 != ENVIRON["_LINE"]' "$ON/to-set" > "$ON/to-set.new" && mv -f "$ON/to-set.new" "$ON/to-set"
}

# Where a service becomes a job, or a job a service, the old one goes first: both have the same file, and on a Mac the same
# name, so what goes later would take the new one along.
_was_no() { [ -n "$LOOK" ] || ! _is_leaving "$1" || _off "$1"; }

# What the job runs, behind sh -c, with its name, what Caretaker hears as its interval, and the words. The unit must not have
# "caretaker run" in it: Caretaker would not go while one has, and this job runs without it too. Both know the job by the one
# name, so it stands in the log of Caretaker once. Through env, because the first word may set a variable.
_job_script() {
  printf '%s' '_every=$1; shift; _by=$HOME/.oma/bin/caretaker; [ ! -x "$_by" ] || exec "$_by" run "$0" "$_every" -- /usr/bin/env "$@"; exec /usr/bin/env "$@"'
}

# In a look the timer of a job is no thing of its own, unless it is other. A job of which one file is other is not the same.
_seen_as_one() {
  _JOB=$_unit awk -F "$_tab" '
    BEGIN { name = ENVIRON["_JOB"] }
    { line[NR] = $0; its[NR] = $2 == "job" && ($3 == name || $3 == name ".timer") && ($1 == "same" || $1 == "new") }
    $1 == "other" && $2 == "job" && ($3 == name || $3 == name ".timer") { other = 1 }
    its[NR] && $1 == "new" { comes = 1 }
    END {
      for (i = 1; i <= NR; i++) {
        if (!its[i]) print line[i]
        else if (!other && !told++) print (comes ? "new" : "same") "\tjob\t" name "\tjob " name
      }
    }' "$WORK/seen" > "$WORK/seen.one" && cat "$WORK/seen.one" > "$WORK/seen"
}

# --- agent programs ---------------------------------------------------------------------------------------------------

_some_agent() {
  _named=
  for _agent in $AGENTS; do
    reaches "$_agent" || continue
    if have "$_agent"; then return 0; fi
    _named="$_named, $(_listed_as "$_agent")"
  done
  # Whom the setting "agents" shuts out must lose what they had, so the script goes on when it leaves nobody here.
  if [ "$agents" != all ]; then
    [ -z "$_named" ] || _told "no agent program got $1, because $COMPUTER has none of those that agents names: ${_named#, }"
    return 0
  fi
  if [ -n "$LOOK" ]; then see unknown "" "$1, because there is no agent program yet that could take it"; return 0; fi
  waits "There is no agent program on $COMPUTER yet that could take $1. When its sets name one, see first what that waits for. Else name one, such as claude-code"
  return 1
}

# With EARLIER=yes before it, one with the files of an earlier commit is the same too, and "up" renews it. With a folder in
# EARLIER it is one with the files of the release in that folder.
agent_plugin() {
  _market=
  [ ! -f "$PROGRAM/.claude-plugin/marketplace.json" ] ||
    _market=$(LC_ALL=C awk -v file="$PROGRAM/.claude-plugin/marketplace.json" -f "$TOOLS/json.awk" -f "$TOOLS/marketplace.awk")
  _some_agent "$1"
  for _agent in $AGENTS; do
    reaches "$_agent" && have "$_agent" || continue
    _line="agent$_tab$_agent$_tab$_market$_tab$1"
    _was_theirs=
    if ! _listed "$_line"; then
      _agent_stands "$1"
      if [ $_stands = other ] && _agreed agent "$_agent $1@$_market"; then _give_way "$1" || return 1
      elif [ $_stands = other ]; then
        _has_plugin || return 1
        _show_agent "$1"
        [ "$_whose" = "$_market" ] || printf 'row\tagent\t%s\n' "$_agent $1@$_whose" >> "$WORK/seen"
      elif [ -n "$LOOK" ] && [ -n "$_untold" ] && [ -n "$_market" ]; then
        printf 'unknown\tagent\t%s\t%s\n' "$_agent $1@$_market" \
          "agent plugin $1@$_market in $_agent, whose files do not tell whether it has one already (if it has, up waits until it is taken out: $(_out_of "$_agent" "$1" "$_market"))" >> "$WORK/seen"
      elif [ -n "$LOOK" ]; then see $_stands agent "$_agent $1${_market:+@$_market}"
      elif [ $_stands = same ]; then
        [ -n "$TAKES" ] || _has_plugin || return 1
        taken_over agent "$_agent $1@$_market"
        _was_theirs=yes
      elif [ -z "$_was_theirs" ] && _there "$_line"; then
        _has_plugin
        return 1
      fi
    fi
    _note "$_line"
    [ -z "$LOOK" ] || continue
    [ "$_agent" != codex ] || _shrink_codex "$1"
    if [ -z "$CHANGED$_was_theirs" ] && _there "$_line"; then
      [ "$_agent" != codex ] || _trust "$1@$_market"
      continue
    fi
    _again=
    ! _there "$_line" || _again=yes
    # One that is taken over is the same, but the program still reads its marketplace elsewhere.
    _remember_told "$_agent" "$_market" "$1"
    agent "$_agent" add "$PROGRAM" "$_market" "$1" </dev/null > "$CACHE/$_agent.txt" 2>&1 || :
    _still_found "$_agent" "$_market" "$1"
    if _there "$_line"; then
      if [ -n "$_was_theirs" ]; then _told "$_agent has the agent plugin $1 from $(_short "$PROGRAM") now"
      elif [ -n "$_again" ]; then _told "gave $1 to $_agent anew"
      else did "gave $1 to $_agent"
      fi
      [ "$_agent" != codex ] || _trust "$1@$_market"
    else
      broken "$_agent did not take the agent plugin $1" "read $(_short "$CACHE/$_agent.txt") on $COMPUTER"
    fi
  done
}

# Codex copies the folder of a marketplace with all that is in it. An older Loading Dock gave it one with its history, and that
# goes without giving the plugin anew: conversations read out of that folder.
_shrink_codex() {
  _copied=$(agent codex where "$_market" "$1" 2>/dev/null | sed -n 1p)
  [ -s "$_copied/.git/loading-dock" ] || return 0
  case $_copied in "$HOME/.codex"/*) ;; *) return 0 ;; esac
  ! _link_above "$_copied/.git" >/dev/null || return 0
  # In one step, or a cut would leave half of it without the mark that it is ours.
  _remove "$OWN/cache/gone-history"
  mkdir -p "$OWN/cache" && mv "$_copied/.git" "$OWN/cache/gone-history" && _remove "$OWN/cache/gone-history" || :
}

_has_plugin() {
  _way="On $COMPUTER $_agent has the agent plugin ${_line##*"$_tab"} already, and Loading Dock did not put it there. Take it out of $_agent, when this one may stand in its place: $(_out_of "$_agent" "${_line##*"$_tab"}" "${_whose:-$_market}")"
  case ${_why:-} in *"for single projects"*) _projects=yes ;; *) _projects= ;; esac
  if [ -n "$_projects" ]; then
    _way="On $COMPUTER $_agent has the agent plugin ${_line##*"$_tab"} for single projects, and $_why. Either take it out of each: in its folder, $(_out_of "$_agent" "${_line##*"$_tab"}" "$_market") --keep-data --scope <the word in ( ) behind it>. One for the person counts in every folder. Or name in the setting agents of $NAME only the other programs, and all of $_agent stays as it is"
  elif [ -z "${_at:-}" ] && [ -n "${_can:-}" ]; then
    _way="On $COMPUTER $_agent has a marketplace $_market already, and it is not the one of ${_line##*"$_tab"}. Take it out of $_agent, or leave ${_line##*"$_tab"} out"
  elif [ -z "${_at:-}" ] && [ -n "${_why:-}" ]; then
    _way="On $COMPUTER $_agent has something else from the marketplace $_market, and it would go when ${_line##*"$_tab"} goes. Take it out of $_agent, or leave ${_line##*"$_tab"} out"
  fi
  in_the_way "$_way" agent "$_agent ${_line##*"$_tab"}@$_market"
}

# The line that takes an agent plugin out of a program by hand.
_out_of() { # program, plugin, marketplace
  case $1 in
    codex) echo "codex plugin remove $2@$3" ;;
    claude | copilot) echo "$1 plugin uninstall $2@$3" ;;
    *) echo "$1 plugin uninstall $2" ;;
  esac
}

# How the agent plugin $1 stands in $_agent, into _stands: new, same, other, or unknown. Where it lies comes into _at, its
# marketplace into _whose, the folder of that into _source, and why it is other into _why, when it is not for its files. With
# _can a yes may take it out: all that goes with it is seen. _was_theirs becomes yes for what is given anew. _untold says that the files of the program do not tell.
_agent_stands() {
  _stands=unknown
  _at= _why= _can= _source= _whose= _unread= _untold=yes _gone_from=
  _ours_there=$(cat "$ON/made" "$ON/now" 2>/dev/null | awk -F "$_tab" -v agent="$_agent" '$1 == "agent" && $2 == agent { print $4 }')
  _found=$(agent "$_agent" where "$_market" "$1" 2>/dev/null) || return 0
  _untold=
  if [ -z "$_found" ]; then _stands=new; return 0; fi
  { IFS= read -r _at; IFS= read -r _whose || :; IFS= read -r _why || :; IFS= read -r _source || :; IFS= read -r _known || :; IFS= read -r _unread || :; } <<END
$_found
END
  if [ -n "$_unread" ]; then
    # What an "off" of ours has left behind: its folder is gone, or this run has brought it anew. Nobody else uses our cache.
    if [ "$_whose" = "$_market" ] && _in_our_place "$_source"; then
      case $([ -d "$_source" ] || echo gone).$_source in gone.* | ."$PLACE"/cache/*) _stands=new _was_theirs=yes; return 0 ;; esac
    fi
    _can=yes
    [ "$_whose" = "$_market" ] || _why="it comes from the marketplace $_whose, and $_why"
  fi
  _ours=
  if [ -n "$_market" ] && ! _is_stale "$PROGRAM/."; then _ours=$(_plugin_folder "$PROGRAM" "$1") || _ours=; fi
  if [ -z "$_at" ]; then
    [ -n "$_why" ] || { _can=yes _why="nothing of its marketplace is there, and that leads to $(_short "${_source:-something that is no folder of this computer}")"; }
  elif [ -z "$_why" ]; then
    # What the program copied into its own folder it deletes there.
    case $_at in
      "$HOME/$(dirname "$(agent "$_agent" skills)")"/*) ! _above=$(_link_above "$_at") || _why="it lies behind the link $(_short "$_above")" ;;
    esac
    if [ -z "$_why" ] && [ -n "$_market" ] && [ "$_whose" != "$_market" ]; then
      _why="it comes from the marketplace ${_whose:-of nobody}"
      [ -z "$_whose" ] || _can=yes
    fi
  fi
  # Out of a folder that is gone nothing comes back.
  [ -z "$_source" ] || [ -d "$_source" ] || { _gone_from=$_source _source=; }
  if [ -n "$_why" ]; then _stands=other
  elif [ -z "$_ours" ]; then :
  elif _file=$(_same_plugin_files "$_ours" "$_at"); then _stands=same
  elif [ -d "${EARLIER:-}" ] && _before=$(_plugin_folder "$EARLIER" "$1") && _same_plugin_files "$_before" "$_at" >/dev/null; then _stands=same
  elif [ "${EARLIER:-}" = yes ] && _commit_with "$_at" "$(_below_program "$_ours")" HEAD yes >/dev/null; then _stands=same
  else _stands=other _can=yes
  fi
}

# Takes what stands in the place of the agent plugin $1 out of $_agent, and writes down how it comes back. Its own marketplace
# stays when it is another one: more may have come from it.
_give_way() {
  mkdir -p "$ON/before/agents" || return 1
  _from=$_source _name=$1 _lost=
  if [ -z "$_at" ]; then _name=-; fi
  if [ "$_whose" = "$_market" ]; then [ -n "$_source" ] || _lost=lost; else _from=; [ -z "$_gone_from" ] || _lost=lost; fi
  _held=$ON/before/agents/$_agent
  _line_of="$_market$_tab$1"
  _origin=$(printf 'back\t%s\t%s\t%s\t%s' "$_line_of" "$_whose" "${_from:--}" "$_name")
  if grep -qsxF "name$_tab$_line_of" "$_held"; then
    # After a cut it may be the same one.
    if [ -z "$_lost" ] && ! grep -qxF "$_origin" "$_held"; then
      printf 'agent program: %s\nagent plugin: %s\nmarketplace: %s\nits folder: %s\n' "$_agent" "$_name" "$_whose" "${_from:--}" > "$WORK/agent.later" &&
        _hold_as later "$WORK/agent.later" "agents/$_agent $1@$_market" || { _not_kept "$_held"; return 1; }
    fi
  else
    { [ -n "$_lost" ] || printf '%s\n' "$_origin" >> "$_held"; } &&
      printf 'name\t%s\n' "$_line_of" >> "$_held" || { _not_kept "$_held"; return 1; }
  fi
  _replaced agent "$_agent $1@$_market" || return 1
  [ "$_whose" = "$_market" ] || _take_row "agent$_tab$_agent $1@$_whose$_tab"
  _lost=
  # Copilot's is led to ours as it stands.
  if [ "$_agent" != copilot ] || [ "$_whose" != "$_market" ] || [ "$_name" = - ]; then
    _remember_told "$_agent" "$_whose" "$1"
    [ "$_name" = - ] || agent "$_agent" drop "" "$_whose" "$1" </dev/null >/dev/null 2>&1 || :
    [ "$_whose" != "$_market" ] || agent "$_agent" leave "" "$_whose" "$1" </dev/null >/dev/null 2>&1 || :
    _still_found "$_agent" "$_whose" "$1"
  fi
  did "took $([ "$_name" = - ] && echo "the marketplace $_whose" || echo "its own $1") out of $_agent"
}

# A conversation that runs was told of paths in the folder of an agent plugin. Codex deletes that folder with each new version,
# and Copilot when a plugin is taken out. So its content is kept in $OWN/told, and a link stands at the old path. Codex passes
# over a link when it looks which version it has. "list" there: when, program, marketplace, plugin, path, copy.

_remember_told() { # program, marketplace, plugin
  _told_at=$(agent "$1" where "$2" "$3" 2>/dev/null | sed -n 1p) || _told_at=
  # What lies elsewhere the program does not delete, and Claude Code keeps an old folder for 7 days by itself.
  case $1.$_told_at in codex."$HOME/.codex"/* | copilot."$HOME/.copilot"/*) ;; *) _told_at= ;; esac
  [ -n "$_told_at" ] || return 0
  _told_copy=$OWN/told/$1-$(printf '%s' "$_told_at" | cksum | tr ' ' -)
  _whole_copy "$_told_at" "$_told_copy" || {
    _told_at=
    _told "could not keep the folder that conversations of $1 may still use"
  }
}

_still_found() {
  if [ -n "$_told_at" ]; then
    # An earlier line of this path names the same copy, and would clear it too early.
    if [ -f "$OWN/told/list" ]; then
      _PATH=$_told_at awk -F "$_tab" '$5 != ENVIRON["_PATH"]' "$OWN/told/list" > "$OWN/told/list.new" && mv -f "$OWN/told/list.new" "$OWN/told/list" || return 1
      [ -s "$OWN/told/list" ] || rm -f "$OWN/told/list"
    fi
    if [ -e "$_told_at" ]; then
      rm -rf "${_told_copy:?}"
      rmdir "$OWN/told" 2>/dev/null || :
    else printf '%s\t%s\t%s\t%s\t%s\t%s\n' "$(date +%s)" "$1" "$2" "$3" "$_told_at" "$_told_copy" >> "$OWN/told/list"
    fi
  fi
  [ -f "$OWN/told/list" ] || return 0
  while IFS=$_tab read -r _when _program _of _plugin _path _copy; do
    [ "$_program.$_of.$_plugin" = "$1.$2.$3" ] && [ ! -e "$_path" ] && [ -d "$_copy" ] || continue
    rm -f "$_path"
    mkdir -p "$(dirname "$_path")" && ln -s "$_copy" "$_path" || :
  done < "$OWN/told/list"
}

# Nobody needs one any more when 7 days have gone by, as Claude Code counts too, and no process of its program is older than it.
clear_told() {
  [ -f "$OWN/told/list" ] || return 0
  for _one in "$OWN/told"/*/.git; do [ ! -s "$_one/loading-dock" ] || _remove "$_one"; done
  ps -A -o etime= -o args= > "$WORK/processes" 2>/dev/null || return 0
  _today=$(date +%s)
  : > "$WORK/told"
  while IFS=$_tab read -r _when _program _of _plugin _path _copy; do
    _age=$((_today - _when))
    if [ $_age -lt 604800 ] || awk -v age=$_age -v program="$_program" '
      $0 ~ "(^|[ /])" program "([ /]|$)" {
        n = split($1, part, /[-:]/)
        for (i = n; i < 4; i++) $1 = "0:" $1
        split($1, part, /[-:]/)
        if (((part[1] * 24 + part[2]) * 60 + part[3]) * 60 + part[4] >= age) found = 1
      }
      END { exit !found }' "$WORK/processes"; then printf '%s\t%s\t%s\t%s\t%s\t%s\n' "$_when" "$_program" "$_of" "$_plugin" "$_path" "$_copy" >> "$WORK/told"
    else
      [ "$(readlink "$_path")" != "$_copy" ] || { rm -f "$_path"; rmdir "$(dirname "$_path")" 2>/dev/null || :; }
      case $_copy in "$OWN/told"/*) rm -rf "$_copy" ;; esac
    fi
  done < "$OWN/told/list"
  if [ -s "$WORK/told" ]; then cp "$WORK/told" "$OWN/told/list.new" && mv -f "$OWN/told/list.new" "$OWN/told/list"
  else rm -rf "${OWN:?}/told"
  fi
}

# Fails with the first of our files that is not there as it is here. The programs lay some of their own beside them.
_same_plugin_files() {
  _files_in "$1" | grep -v '^\./\.git/' | while IFS= read -r _file; do
    [ ! -f "$1/$_file" ] || cmp -s "$1/$_file" "$2/$_file" || { printf '%s' "${_file#./}"; exit 1; }
  done
}

_show_agent() {
  if [ -n "$_why" ]; then differs "$_why"
  else
    _theirs=$_file
    _show_skill "$_ours" "$_at"
    _theirs=
  fi
  [ -n "$_can" ] || return 0
  ! grep -qsxF "name$_tab$_market$_tab$1" "$KEPT/agents/$_agent" || _says_not_this_one
  if [ -n "$_gone_from" ]; then differs "it does not come back when $NAME goes: the folder of its marketplace, $(_short "$_gone_from"), is gone"
  elif [ "$_whose" = "$_market" ] && [ -z "$_source" ]; then
    differs "it does not come back when $NAME goes: its marketplace is no folder of this computer"
  fi
  if [ -n "$_why" ]; then { printf '%s\n%s\n%s\n' "$NAME" "$_other" "$_why"; } | _signed; else _sign_folder "$_at" "$_ours" ours; fi
}

skill() {
  _some_agent "$1"
  for _agent in $AGENTS; do
    reaches "$_agent" && have "$_agent" || continue
    _skill "$1" "$HOME/$(agent "$_agent" skills)/$1"
  done
}

# A skill is one thing. One of somebody is the same only when it has the same files, and no further one.
_skill() {
  (cd "$PLUGIN" && find "$1" -type f) > "$WORK/skill"
  _folder=$2
  [ -z "$LOOK" ] || _lays "skill$_tab$_folder" "skill $(_short "$_folder")" "$(_sum_folder "$PLUGIN/$1")"
  _as=file
  if ! cat "$ON/made" "$ON/now" 2>/dev/null | grep -qF "file$_tab$_folder/"; then
    _as=part
    if [ -L "$_folder" ] || { [ -e "$_folder" ] && [ -n "$(_files_in "$_folder")" ]; }; then
      if ! _theirs=$(_same_skill "$PLUGIN/$1" "$_folder"); then
        if ! _agreed skill "$(_short "$_folder")"; then
          in_the_way "On $COMPUTER the skill $(_short "$_folder") is there already, and Loading Dock did not write it. Take it in, or move it away" \
            skill "$(_short "$_folder")" || return 1
          _show_skill "$PLUGIN/$1" "$_folder"
          if _above=$(_link_above "$_folder"); then _no_yes_behind_a_link
          elif _cannot_be_kept "$_folder"; then :
          else
            _not_this_one "files$_folder"
            _sign_folder "$_folder" "$PLUGIN/$1"
          fi
          return 0
        fi
        _keep "$_folder" && _replaced skill "$(_short "$_folder")" || return 1
        _moves_away "$_folder" || return 1
      elif _above=$(_link_above "$_folder"); then _behind_a_link skill "$_folder"; return
      elif [ -n "$LOOK" ]; then see same skill "$(_short "$_folder")"; _note_skill "${2%"$1"}"; return 0
      elif [ -z "$TAKES" ]; then
        waits "On $COMPUTER the skill $(_short "$_folder") is there already, and Loading Dock did not write it. Take it in, or move it away"
        return 1
      else
        taken_over skill "$(_short "$_folder")"
        [ ! -L "$_folder" ] || _no_link "${2%"$1"}" || return 1
      fi
    elif [ -n "$LOOK" ]; then see new skill "$(_short "$_folder")"; _note_skill "${2%"$1"}"; return 0
    fi
  fi
  while IFS= read -r _file; do _lay $_as "$PLUGIN/$_file" "${2%"$1"}$_file" "" skill || return 1; done < "$WORK/skill"
}

_note_skill() {
  while IFS= read -r _file; do _note "file$_tab$1$_file"; done < "$WORK/skill"
}

_files_in() { (cd "$1" 2>/dev/null && find . ! -type d ! -name .DS_Store | sort); }

# Fails with the first file that is not the same.
_same_skill() {
  { _files_in "$1"; _files_in "$2"; } | sort -u | while IFS= read -r _file; do
    [ -f "$1/$_file" ] && [ -f "$2/$_file" ] && cmp -s "$1/$_file" "$2/$_file" && _same_right "$1/$_file" "$2/$_file" ||
      { printf '%s' "${_file#./}"; exit 1; }
  done
}

_show_skill() {
  if [ ! -d "$2" ]; then differs "no folder stands there"
  elif [ ! -e "$2/$_theirs" ] && [ ! -L "$2/$_theirs" ]; then differs "it has no $_theirs"
  elif [ ! -e "$1/$_theirs" ]; then differs "it has a further file, $_theirs"
  else
    differs "in $_theirs:"
    differ "$2/$_theirs" "$1/$_theirs" "$_theirs"
  fi
}

# A folder in place of a link to one, with the same files and their times. The old tool's copy behind it is not touched.
# On the list before the files come back: what a cut leaves out is then written anew.
_no_link() {
  rm -rf "$WORK/behind"
  mkdir "$WORK/behind"
  cp -RpL "$_folder/." "$WORK/behind" || { _not_written "$_folder"; return 1; }
  rm -f "$_folder"
  _note_skill "$1"
  mkdir -p "$_folder"
  cp -Rp "$WORK/behind/." "$_folder" || { _not_written "$_folder"; return 1; }
  _told "put a folder in place of the link $(_short "$_folder")"
}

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

# --- Codex, spoken to as its own window speaks to it ------------------------------------------------------------------
# "codex app-server" reads and writes its config and keeps what the person wrote there, comments too.

_codex() {
  have codex || return 1
  rm -f "$WORK/codex.in" "$WORK/codex.out"
  if [ -n "$LOOK" ]; then
    # It writes databases beside its config when it is only asked, so a look asks it about a copy.
    mkdir -p "$WORK/codex.home"
    [ ! -f "$HOME/.codex/config.toml" ] || cp "$HOME/.codex/config.toml" "$WORK/codex.home/config.toml"
  fi
  mkfifo "$WORK/codex.in" "$WORK/codex.out"
  (
    trap '' PIPE
    cd "$HOME" || exit 1
    if [ -n "$LOOK" ]; then
      CODEX_HOME=$WORK/codex.home
      export CODEX_HOME
    fi
    codex app-server < "$WORK/codex.in" > "$WORK/codex.out" 2>/dev/null &
    _server=$!
    exec 3> "$WORK/codex.in" 4< "$WORK/codex.out"
    (_stops_after_20 $_server) >/dev/null 2>&1 3>&- 4<&- &
    _guard=$!
    # However this ends, also with no answer: with bash as sh the one that waits holds open what the caller reads of us.
    trap '_call_off $_guard' EXIT
    printf '{"id":1,"method":"initialize","params":{"clientInfo":{"name":"loading-dock","version":"1"}}}\n' >&3
    _answer 1 >/dev/null || exit 1
    printf '{"method":"initialized"}\n{"id":2,"method":"%s","params":%s}\n' "$1" "$2" >&3
    _ended=0
    _answer 2 || _ended=1
    exec 3>&-
    wait $_server 2>/dev/null || :
    exit $_ended
  )
}

# The line with the answer of that number. Fails when it is an error, or none comes.
_answer() {
  while IFS= read -r _said <&4; do
    # shellcheck disable=SC1083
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

# Says it when Tailscale refused to open a port because this user may not.
_may_not_open() {
  grep -qsi 'denied' "$CACHE/door.txt" || return 1
  waits "Type on $COMPUTER: sudo tailscale set --operator=$(id -un). Then loading-dock up $COMPUTER"
}

door() {
  # When nobody says which ports are open, this one may be somebody's.
  if ! _tailscale serve status > "$WORK/doors" 2>/dev/null && ! _listed "door$_tab$1" && in_network; then
    if [ -n "$LOOK" ]; then see unknown door "$1"; _note "door$_tab$1"; return 0; fi
    waits "Tailscale on $COMPUTER does not say which ports are open. Type tailscale serve status there, and read what it says"
    return 1
  fi
  if ! _listed "door$_tab$1" && _has_door "$1" < "$WORK/doors"; then
    _leads=$(_door_leads "$1" < "$WORK/doors") || :
    if [ -n "$_leads" ] && _agreed door "$1"; then
      echo "$_leads" > "$WORK/door.leads" && _hold_door "$1" || { _not_kept "port $1"; return 1; }
      _replaced door "$1"
      _door_off "$1" || :
      did "closed port $1, which led to $_leads"
      _tailscale serve status > "$WORK/doors" 2>/dev/null || :
    elif [ "$_leads" != "$2" ] || [ -z "$LOOK$TAKES" ]; then
      in_the_way "On $COMPUTER port $1 is open already, and Loading Dock did not open it. Close it, or choose another one" door "$1" || return 1
      differs "it leads to ${_leads:-something else}, and would lead to $2"
      [ -z "$_leads" ] || [ ! -f "$KEPT/doors/$1" ] || _says_not_this_one
      # When more or less than one address stands behind it, or the internet comes in, nobody could put it back.
      [ -z "$_leads" ] || printf '%s\n%s\n%s\n%s\n' "$NAME" "$_other" "$_leads" "$2" | _signed
      return 0
    elif [ -n "$LOOK" ]; then see same door "$1"
    else taken_over door "$1"
    fi
  elif [ -n "$LOOK" ] && ! _listed "door$_tab$1"; then see new door "$1"
  fi
  _note "door$_tab$1"
  [ -z "$LOOK" ] || return 0
  ! _has_door "$1" < "$WORK/doors" || return 0
  if ! in_network; then
    waits "$COMPUTER is not in the private network yet, so nobody else reaches port $1"
    return 0
  fi
  if _open_door "$1" "$2"; then did "opened port $1 to the private network. Its first visit can take a minute, for the certificate"
  elif _may_not_open; then :
  else waits "Tailscale has not opened port $1 on $COMPUTER. It says: $(tr -s '\n\t ' ' ' < "$CACHE/door.txt")"
  fi
}

# Where the network does not allow this yet, Tailscale shows a link and waits for good.
_open_door() {
  _tailscale serve --bg --https="$1" "$2" </dev/null > "$CACHE/door.txt" 2>&1 &
  _number=$!
  (_stops_after_20 $_number) >/dev/null 2>&1 &
  wait $_number 2>/dev/null || :
  _call_off $!
  _door_is_open "$1"
}

# Only the lines that begin a share: what stands under them names the local port. The usual port of https is not written.
_door_is_open() { _tailscale serve status 2>/dev/null | _has_door "$1"; }
_has_door() {
  _port=":$1"
  [ "$1" != 443 ] || _port="(:443)?"
  grep -qE "^(\|-- )?(https|tcp)://[^ /:]+$_port([ /]|\$)"
}

# Where a port leads, when all of it leads to one address and only the private network comes in.
_door_leads() {
  awk -v port="$1" '
    /^(\|-- )?(https|tcp):\/\// {
      host = $0
      sub(/^(\|-- )?(https|tcp):\/\//, "", host)
      sub(/[ \/].*/, "", host)
      here = (host ~ /:/ ? substr(host, index(host, ":") + 1) : "443") == port
      if (here && $0 !~ /^https:.* \(tailnet only\)$/) wrong = 1
      next
    }
    here && NF { count++; line = $0 }
    END {
      if (wrong || count != 1 || !sub(/^\|-- \/ +proxy /, "", line)) exit 1
      print line
    }'
}

# close_doors "<why>"   closes each port that this plugin has opened. For "withdraw". No service starts again for that.
close_doors() { ! _made | grep -q "^door$_tab" || act "$1" _close_doors; }
_close_doors() {
  _made | grep "^door$_tab" > "$WORK/closing"
  while IFS= read -r _line; do
    _take "$_line"
    # Without Tailscale no port of it is open. One that is there and gives no answer may open it again when it runs.
    if { have tailscale || [ -x /Applications/Tailscale.app/Contents/MacOS/Tailscale ]; } && { ! _tailscale serve status > "$WORK/doors" 2>/dev/null || _has_door "$_thing" < "$WORK/doors"; }; then
      waits "Port $_thing on $COMPUTER may still be open to somebody whom the card no longer lets in, because Tailscale did not close it. See that Tailscale runs there, then loading-dock up $COMPUTER"
      return 1
    fi
  done < "$WORK/closing"
}

_door_off()     { _tailscale serve --https="$1" off </dev/null >/dev/null 2>&1; }
