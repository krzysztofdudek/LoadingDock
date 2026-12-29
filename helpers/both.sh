# What the scripts of the plugins may call, the same on both systems. What differs lies in linux.sh and mac.sh.
#
# A plugin's settings are variables here too, with small letters. So every name in this folder that is not a function
# begins with _ or has capitals, or it would overwrite one of them.

_tab=$(printf '\t')

# --- what a script says -----------------------------------------------------------------------------------------------

# CHANGED has a service start again. It is "before" when "up" did not end the last time or has another version now, and
# "yes" when this run has changed something. What a running service cannot have read yet is only told.
did()    { CHANGED=yes; _owe; _told "$1"; }
_told()  { [ -n "$LOOK" ] || printf '  %s: %s\n' "$NAME" "$1"; }
broken() { printf 'broken\t%s. To mend it: %s\n' "$1" "$2" >> "$ANSWER"; }
waits()  { printf 'waits\t%s\n' "$1" >> "$ANSWER"; }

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
    link) _is_our_link "$_thing" ;;
    service) _service_runs "$_thing" ;;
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
  case $_kind in
    file)
      [ -e "$_thing" ] || return 0
      if _came_back "$_thing"; then
        did "left $(_short "$_thing"), because a link that somebody laid leads there now"
      elif _is_ours "$_thing"; then
        rm -f "$_thing"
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
      if ! _is_our_link "$_thing"; then did "left $(_short "$_thing"), because somebody has changed it"
      elif _led_elsewhere "$_thing"; then
        did "left $(_short "$_thing"), because a link that somebody laid leads there now"
        return 0
      else
        # Never with a slash behind it, and never rm -r: what the link leads to is not ours.
        rm -f "$_thing"
        did "deleted the link $(_short "$_thing")"
      fi
      rm -f "$ON/links$_thing" "$ON/links$_thing.next" ;;
    service) _service_off "$_thing"; did "stopped $_thing" ;;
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

undo() {
  _made > "$CACHE/undo"
  while IFS= read -r _line; do _take "$_line"; done < "$CACHE/undo"
}

# --- what a yes replaces ----------------------------------------------------------------------------------------------
# It is kept in $ON/before first, and comes back when the thing of ours goes. What stood there first is what comes back. What
# a later yes replaces is only kept, in before/later. A field has its old value beside its record, as every field has.

# Each step here is asked for its end: behind "||" the shell goes on after a line that failed, and on a full disk the only
# copy would be lost.

# _keep <path>: a file, a link or a folder, with its times and its right to run. Fails when no whole copy lies there after it.
_keep() {
  mkdir -p "$ON/before" &&
    { grep -qsxF "$1" "$ON/before/list" || printf '%s\n' "$1" >> "$ON/before/list"; } &&
    _hold "$1" "files$1" || _not_kept "$1"
}

_not_kept() {
  broken "$(_short "$1") could not be kept, so nothing was put in its place" "make room on the disk of $COMPUTER, then loading-dock up $COMPUTER"
  return 1
}

_same_thing() {
  [ "$(readlink "$1")" = "$(readlink "$2")" ] && { [ -L "$1" ] || diff -r "$1" "$2" >/dev/null 2>&1; }
}

# _whole_copy <from> <to>   fails without a trace at <to>.
_whole_copy() {
  if mkdir -p "$(dirname "$2")" && rm -rf "${2:?}.new" && cp -pPR "$1" "$2.new" 2>/dev/null && _same_thing "$1" "$2.new" &&
    rm -rf "${2:?}" && mv "$2.new" "$2"; then return 0; fi
  rm -rf "${2:?}.new"
  return 1
}

_hold() { # what stands there, its name in before
  _held=$ON/before/$2
  if [ -e "$_held" ] || [ -L "$_held" ]; then
    ! _same_thing "$1" "$_held" || return 0
    _held=$ON/before/later/$2
  fi
  _whole_copy "$1" "$_held"
}

# In one step, because half a folder would look like another one after a cut.
_let_go() {
  rm -rf "$ON/before/done"
  mv "$1" "$ON/before/done"
  rm -rf "$ON/before/done"
}

# _lay_aside <what was kept> <its name>   for what cannot come back, because somebody has made something else of its place.
# It lies with the data of the plugin, which stay. Sets _beside.
_lay_aside() {
  _beside=$PLACE/data/before$2
  while [ -e "$_beside" ] || [ -L "$_beside" ]; do
    ! _same_thing "$1" "$_beside" || return 0
    _beside=$_beside.before
  done
  _whole_copy "$1" "$_beside" || {
    _told "could not lay what stood there before into $(_short "$_beside"). It lies in $(_short "$1")"
    return 1
  }
}

# In a look: when a thing stood here before ours, that one comes back, and not what stands here now.
_not_this_one() {
  if [ -e "$ON/before/$1" ] || [ -L "$ON/before/$1" ]; then
    differs "when $NAME goes, what stood here before Loading Dock comes back, and not this"
  fi
}

# give_back <list>   puts back what stood there before a yes, unless the thing of ours is on that list. What was kept goes only
# after its thing is back. Fails when one is not, and after a cut it goes on where it was.
give_back() {
  _kept_list=$1
  _all_back=yes
  if [ -f "$ON/before/list" ]; then
    while IFS= read -r _path; do _give_back_file "$_path" || _all_back=; done < "$ON/before/list"
  fi
  for _held in "$ON/before/doors"/*; do
    [ ! -f "$_held" ] || _give_back_door "${_held##*/}" || _all_back=
  done
  for _held in "$ON/before/agents"/*; do
    [ ! -f "$_held" ] || _give_back_agent "${_held##*/}" || _all_back=
  done
  [ -n "$_all_back" ]
}

_to_do_without() { printf 'To do without it, delete %s' "$(_short "$1")"; }

# A folder of ours in which no file is left is nobody's.
_clear_empty() {
  [ -d "$1" ] && [ ! -L "$1" ] && [ -z "$(find "$1" ! -type d | head -1)" ] || return 0
  find "$1" -depth -type d -exec rmdir {} \;
}

_give_back_file() {
  _held=$ON/before/files$1
  [ -e "$_held" ] || [ -L "$_held" ] || return 0
  ! _FILE="file$_tab$1" _LINK="link$_tab$1" awk '$0 == ENVIRON["_LINK"] || $0 == ENVIRON["_FILE"] || index($0, ENVIRON["_FILE"] "/") == 1 { found = 1 } END { exit !found }' "$_kept_list" || return 0
  _clear_empty "$1"
  if [ ! -e "$1" ] && [ ! -L "$1" ] && ! _link_above "$1" >/dev/null; then
    _whole_copy "$_held" "$1" || {
      _told "could not put $(_short "$1") back. It lies in $(_short "$_held"). $(_to_do_without "$_held")"
      return 1
    }
    did "put $(_short "$1") back as it was before"
  elif ! _same_thing "$1" "$_held"; then
    _lay_aside "$_held" "$1" || return 1
    did "left $(_short "$1") as somebody has made it. What stood there before lies in $(_short "$_beside")"
    _let_go "$_held"
    return 0
  fi
  _unit=${1##*/}
  _unit=${_unit%.*}
  if [ "$(sed -n 1p "$ON/before/services/$_unit" 2>/dev/null)" = "$1" ]; then _start_again "$_unit" "$(sed -n 2p "$ON/before/services/$_unit")"; fi
  _let_go "$_held"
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
  [ "$_leads" != "$PROGRAM" ] && ! [ "$_leads" -ef "$PROGRAM" ]
}

# --- files ------------------------------------------------------------------------------------------------------------
# Beside the list lies a copy of every file as it was written. A file that differs from its copy is somebody else's by now.

_is_ours() {
  cmp -s "$1" "$ON/files$1" || cmp -s "$1" "$ON/files$1.next"
}

# Whether the folder of a file is reached by a link that was not there when the file was laid. An old tool that lays a
# skill as a link does that, and behind it lies its own copy. A link further up, such as ~/.claude, is the person's.
_led_elsewhere() {
  for _one in $AGENTS; do
    _top=$HOME/$(agent "$_one" skills)
    _up=${1%/*}
    while case $_up in "$_top"/*) true ;; *) false ;; esac; do
      [ ! -L "$_up" ] || return 0
      _up=${_up%/*}
    done
  done
  _was=$(_FILE=$1 awk -F "$_tab" '$1 == ENVIRON["_FILE"] { was = $2 } END { print was }' "$ON/folders" 2>/dev/null) || return 1
  [ -n "$_was" ] && [ "$_was" != "$(_folder_of "$1")" ]
}

_folder_of() { (cd "${1%/*}" 2>/dev/null && pwd -P); }

_came_back() { [ -L "$1" ] || _led_elsewhere "$1"; }

_same_right() {
  if [ -x "$1" ]; then [ -x "$2" ]; else [ ! -x "$2" ]; fi
}

# How what lies at $2 stands to the file $1, into _stands: new, ours, old (ours, of an earlier version), changed (ours, and
# somebody changed it), same or other (somebody else's).
_stand() {
  if [ ! -e "$2" ] && [ ! -L "$2" ]; then _stands=new
  elif [ -f "$2" ] && cmp -s "$1" "$2"; then
    if _listed "file$_tab$2"; then _stands=ours
    elif _same_right "$1" "$2"; then _stands=same
    else _stands=other
    fi
  elif ! _listed "file$_tab$2"; then _stands=other
  elif [ -f "$2" ] && _is_ours "$2" && ! _led_elsewhere "$2"; then _stands=old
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

# _lay <kind> <file> <where> [name]. The kind is what a person calls it: file, command, part, for a file of a skill, or
# service, which has a name.
_lay() {
  _to=$3
  case $_to in /*) ;; *) _to=$HOME/$_to ;; esac
  _place=${4:-$(_short "$_to")}
  if ! as_laid "$2"; then
    see unknown "$1" "$_place"
    _note "file$_tab$_to"
    return 0
  fi
  _stand "$_from" "$_to"
  [ -z "$LOOK" ] || _note "file$_tab$_to"
  _yes=
  case $_stands in
    changed | other)
      if _agreed "$1" "$_place"; then
        _yes=yes
        [ "$1" != service ] || _keep_service "$_to" || return 1
        _keep "$_to" || return 1
        if [ "$1" = part ]; then _replaced file "$_place"; else _replaced "$1" "$_place"; fi || return 1
      else
        if [ $_stands = other ]; then _not_ours "$1" || return 1
        else in_the_way "On $COMPUTER somebody has changed $(_short "$_to"). Take the change in, or move the file away" "$1" "$_place" || return 1
        fi
        differ "$_to" "$_from" "$(_short "$_to")"
        if _above=$(_link_above "$_to"); then _no_yes_behind_a_link
        elif [ "$1" = service ] && ! _is_unit "$_to" "$_unit"; then differs "it is a service of another name, so only the person can take it away"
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
    cmp -s "$2" "$_copy" || { mkdir -p "${_copy%/*}" && cp "$2" "$_copy.next" && mv -f "$_copy.next" "$_copy"; } || return 1
    rm -f "$_copy.next"
    return 0
  fi
  # The copy comes first and under a second name, so that a cut leaves a file that equals one of the two.
  mkdir -p "${_to%/*}" "${_copy%/*}" && cp "$2" "$_copy.next" && cp "$2" "$_to.new" &&
    { [ ! -x "$2" ] || chmod +x "$_to.new"; } && mv -f "$_to.new" "$_to" && mv -f "$_copy.next" "$_copy" || { _not_written "$_to"; return 1; }
  did "wrote $(_short "$_to")"
}

# What stands there stays as it is, and half a file beside it goes.
_not_written() {
  rm -f "$1.new"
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
  _row="$_to$_tab$(_folder_of "$_to")"
  grep -qsxF "$_row" "$ON/folders" || printf '%s\n' "$_row" >> "$ON/folders"
  [ -L "$_to" ] || return 0
  cp -p "$_to" "$_to.new" && mv -f "$_to.new" "$_to" || { _not_written "$_to"; return 1; }
  _told "put a file in place of the link $(_short "$_to")"
}

# --- links ------------------------------------------------------------------------------------------------------------
# link <target> <where>: a symbolic link in the home. A target that is not there yet is no reason to wait: the link is right
# as soon as the thing comes, such as a disk that is connected, and nothing is written through it before. Beside the list lies
# the target of each link as it was laid.

_is_our_link() {
  [ -L "$1" ] || return 1
  _reads=$(readlink "$1")
  [ "$_reads" = "$(cat "$ON/links$1" 2>/dev/null)" ] || [ "$_reads" = "$(cat "$ON/links$1.next" 2>/dev/null)" ]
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

_row_folder() {
  _row="$1$_tab$(_folder_of "$1")"
  [ "$(_FILE=$1 awk -F "$_tab" '$1 == ENVIRON["_FILE"] { was = $0 } END { print was }' "$ON/folders" 2>/dev/null)" = "$_row" ] ||
    printf '%s\n' "$_row" >> "$ON/folders"
}

link() {
  _target=$(_from_home "$(as_said "$1")")
  _to=$(_from_home "$2")
  case $_target/ in "$_to"/*) _to= ;; esac
  case $HOME/ in "$_to"/*) _to= ;; esac
  case $_to/ in */./* | */../*) _to= ;; esac
  if [ -z "$_target" ] || [ -z "$_to" ]; then
    broken "no link can be laid from \"$2\" to \"$1\"" "name a target, and a place of its own in the home that does not hold the target"
    return 1
  fi
  _place=$(_short "$_to")
  _entry="link$_tab$_to"
  if [ ! -e "$_to" ] && [ ! -L "$_to" ]; then _stands=new
  elif [ -L "$_to" ] && [ "$(readlink "$_to")" = "$_target" ]; then
    if _listed "$_entry"; then _stands=ours; else _stands=same; fi
  elif ! _listed "$_entry"; then _stands=other
  elif _is_our_link "$_to" && ! _led_elsewhere "$_to"; then _stands=old
  else _stands=changed
  fi
  [ -z "$LOOK" ] || _note "$_entry"
  case $_stands in
    changed | other)
      if _agreed link "$_place"; then
        _keep "$_to" && _replaced link "$_place" || return 1
        # In one step: a folder half deleted would be another one after a cut.
        if [ -d "$_to" ] && [ ! -L "$_to" ]; then _let_go "$_to"; fi
      else
        if [ $_stands = other ]; then _not_ours link || return 1
        else in_the_way "On $COMPUTER somebody has put something else at $_place, where Loading Dock laid a link. Move it away" link "$_place" || return 1
        fi
        if [ -L "$_to" ]; then differs "it leads to $(_short "$(readlink "$_to")"), and would lead to $(_short "$_target")"
        elif [ -d "$_to" ]; then differs "a folder stands there"
        else differs "a file stands there"
        fi
        if _above=$(_link_above "$_to"); then _no_yes_behind_a_link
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
  _record=$ON/links$_to
  case $_stands in
    ours | same)
      [ "$_target" = "$(cat "$_record" 2>/dev/null)" ] || { mkdir -p "${_record%/*}" && printf '%s' "$_target" > "$_record"; } || return 1
      rm -f "$_record.next"
      _row_folder "$_to"
      return 0 ;;
  esac
  # The target is written down first, so that a cut leaves a link that is known as ours.
  mkdir -p "${_to%/*}" "${_record%/*}" && printf '%s' "$_target" > "$_record.next" &&
    { [ -d "$_to" ] && [ ! -L "$_to" ] || rm -f "$_to"; } &&
    [ ! -e "$_to" ] && [ ! -L "$_to" ] && ln -s "$_target" "$_to" && mv -f "$_record.next" "$_record" || {
    broken "the link $_place could not be laid" "make room on the disk of $COMPUTER and see that its folder can be written, then loading-dock up $COMPUTER"
    return 1
  }
  _row_folder "$_to"
  did "laid the link $_place to $(_short "$_target")"
}

launcher() {
  _name=$1
  shift
  {
    echo '#!/bin/sh'
    # Typed with its whole path it may run where nobody looks into this folder, and what it calls may lie here too.
    case $1 in */* | sh | env) ;; *) echo 'PATH=$PATH:$HOME/.oma/bin' ;; esac
    printf 'exec'
    for _word; do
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
  _at=$(command -v "$1") || return 1
  ! _listed "file$_tab$_at" || return 1
  if [ -n "${2:-}" ] && ! _others_renew "$_at"; then
    _offered "$@"
    return
  fi
  [ -z "$LOOK" ] || grep -qsF "used${_tab}command$_tab$1 at " "$WORK/seen" || see used command "$1 at $(_short "$_at")"
}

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
    _comes="$(_is_older "$2" "$_has" && echo 'the older ')$2${3:+, with $(printf '%s' "$3" | sed 's/ / and /g')}"
    printf 'offer\tcommand\t%s\t%s\n' "$_theirs" "$1${_has:+ $_has} at $_theirs (ours would be $_comes)" >> "$WORK/seen"
    printf '%s\n' "$NAME" "command $_theirs" "$_has" "$_comes" | _signed
    grep -qsxF "$(sed -n "\$s/^sign$_tab//p" "$WORK/seen")" "$part/signs" || return 0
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
  (sleep 20; kill -9 $_number) >/dev/null 2>&1 &
  wait $_number 2>/dev/null || :
  kill $! 2>/dev/null || :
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

# The first version in a text.
_version_in() { LC_ALL=C awk 'match($0, /[0-9]+\.[0-9]+(\.[0-9]+)*/) { print substr($0, RSTART, RLENGTH); exit }'; }

# For a program that the person installed themselves and that keeps its own files in ~/.oma/<plugin>. Then "up" lays nothing,
# and all of that folder stays when the plugin goes.
theirs() {
  if [ -n "$LOOK" ]; then : > "$WORK/theirs"; else : > "$ON/theirs"; fi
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
knows() {
  [ -z "$LOOK" ] || find "$1" ! -type d 2>/dev/null | while IFS= read -r _one; do _note "file$_tab$_one"; done
}

# own_program <what it is called> <path>…: whether $PLACE/program holds just these paths of the repository in $PROGRAM, as
# they were at the version that lies there or at an earlier one. Sets own_at to that commit.
own_program() {
  _called=$1
  shift
  for _one; do knows "$PLACE/program/$_one"; done
  _where=$(_short "$PLACE/program")
  own_at=$(_commit_with "$PLACE/program" "$PROGRAM" HEAD "" "$@") && return 0
  own_at=
  _later=$(_commit_with "$PLACE/program" "$PROGRAM" --all "" "$@") || _later=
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
  _last=$(git -C "$PROGRAM" log -1 --format=%H "$_noted" -- "$@" 2>/dev/null) || _last=
  [ -n "$_last" ] && [ "$(_commit_with "$PLACE/program" "$PROGRAM" "$_noted" "" "$@")" = "$_last" ] ||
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
  if ! git -C "$PROGRAM" show "${own_at:-HEAD}:install/up" 2>/dev/null | awk -v word="$3" -v file="$2" '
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

# _commit_with <folder> <folder in a repository> <which commits> <yes when the first folder may hold more> [path]…
# Prints the last commit at which the two hold the same files.
_commit_with() {
  _here=$1 _there=$2 _which=$3 _more=$4
  shift 4
  [ $# != 0 ] || set -- .
  (
    cd "$_here" 2>/dev/null || exit 1
    find "$@" -type f ! -name .DS_Store 2>/dev/null | sed 's|^\./||' > "$WORK/holds.files"
    # In a folder of a repository git reads a short path from the top of that repository.
    _HERE=$(pwd) awk '{ print ENVIRON["_HERE"] "/" $0 }' "$WORK/holds.files" | git hash-object --no-filters --stdin-paths |
      paste - "$WORK/holds.files" > "$WORK/holds"
  ) 2>/dev/null && [ -s "$WORK/holds" ] || return 1
  { [ "$_which" != HEAD ] || git -C "$_there" rev-parse HEAD; git -C "$_there" log --format=%H "$_which" -- "$@"; } 2>/dev/null > "$WORK/commits"
  while IFS= read -r _commit; do
    if git -C "$_there" -c core.quotePath=off ls-tree -r "$_commit" -- "$@" | sed 's/^[^ ]* [^ ]* //' |
      awk -v more="$_more" -v holds="$WORK/holds" '
        BEGIN { while ((getline line < holds) > 0) { has[line] = 1; n++ } }
        !($0 in has) { wrong = 1 }
        END { exit wrong || !NR || (NR != n && !more) }'; then
      printf '%s' "$_commit"
      return 0
    fi
  done < "$WORK/commits"
  return 1
}

# --- bringing things --------------------------------------------------------------------------------------------------

fetch() {
  if [ -n "$LOOK" ]; then _fetch_aside "$1" "$2"; return 0; fi
  _first=
  if [ ! -d "$PROGRAM/.git" ]; then
    [ -e "$PROGRAM" ] || _first=yes
    rm -rf "$PROGRAM" "$PROGRAM.new"
    # What the look before "up" has brought is not asked for twice.
    if [ "$(git -C "$WORK/aside/$NAME" config remote.origin.url 2>/dev/null)" = "$1" ]; then mv "$WORK/aside/$NAME" "$PROGRAM.new"
    else git clone -q "$1" "$PROGRAM.new" </dev/null
    fi
    mv "$PROGRAM.new" "$PROGRAM"
  fi
  if ! git -C "$PROGRAM" cat-file -e "$2^{commit}" 2>/dev/null; then
    git -C "$PROGRAM" fetch -q "$1" "+refs/heads/*:refs/remotes/origin/*" --tags </dev/null
  fi
  _wanted=$(git -C "$PROGRAM" rev-parse "$2^{commit}")
  if [ "$(cat "$PROGRAM/.git/loading-dock" 2>/dev/null)" != "$_wanted" ]; then
    git -C "$PROGRAM" checkout -q --force --detach "$_wanted"
    echo "$_wanted" > "$PROGRAM/.git/loading-dock"
    # Where nothing lay before, nothing that runs has read it.
    if [ -n "$_first" ]; then _told "brought $1 at $2"; else did "brought $1 at $2"; fi
  fi
}

# In a look it comes into a throwaway folder, and PROGRAM is that one. Nobody sees a question of git there.
_fetch_aside() {
  [ "$(cat "$PROGRAM/.git/loading-dock" 2>/dev/null)" != "$2" ] || return 0
  : > "$WORK/own-copy"
  mkdir -p "$WORK/aside"
  rm -rf "$WORK/aside/$NAME"
  if [ -d "$PROGRAM/.git" ] && git -C "$PROGRAM" cat-file -e "$2^{commit}" 2>/dev/null; then
    git clone -q --shared --no-checkout "$PROGRAM" "$WORK/aside/$NAME"
  else GIT_TERMINAL_PROMPT=0 git clone -q "$1" "$WORK/aside/$NAME" </dev/null
  fi && git -C "$WORK/aside/$NAME" checkout -q --force --detach "$2^{commit}" || {
    see unknown program "what git would bring from $1"
    will_bring
    return 0
  }
  stands_aside
}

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
    case $_into in "$WORK"/*) ;; *) will_bring; return 0 ;; esac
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

# _lay_unit <file> <where>: the file of the service $_unit. One of somebody is the same only while it runs. Sets _was_theirs to
# yes when it was, and then nothing but a change of this run has it start again.
_lay_unit() {
  _was_theirs=
  ! grep -qsxF "$_unit" "$ON/as-it-ran" || _was_theirs=yes
  if ! _listed "service$_tab$_unit" && ! _listed "file$_tab$HOME/$2"; then
    # A yes sees what stands there written anew and started, as with one that is not the same.
    if _agreed service "$_unit" && cmp -s "$1" "$HOME/$2"; then
      _keep_service "$HOME/$2" && _keep "$HOME/$2" && _replaced service "$_unit" || return 1
    elif [ ! -e "$HOME/$2" ] && [ ! -L "$HOME/$2" ]; then
      if _service_runs "$_unit"; then
        in_the_way "On $COMPUTER a service $_unit runs already, and Loading Dock did not start it. Take it off, or give this one another name" service "$_unit" || return 1
        differs "it runs, and not out of $(_short "$HOME/$2")"
        return 0
      fi
    elif as_laid "$1" && cmp -s "$_from" "$HOME/$2"; then
      _was_theirs=yes
      if ! _service_runs "$_unit" && ! _service_waits "$_unit"; then
        in_the_way "On $COMPUTER the service $_unit is there already and does not run, and Loading Dock did not write it. Start it, or take it off" service "$_unit" || return 1
        differs "it is set up the same, and does not run"
        if _above=$(_link_above "$HOME/$2"); then _no_yes_behind_a_link; else _sign "$HOME/$2" "$_from" "$_unit"; fi
        return 0
      fi
      # Until an "up" comes to its end the next one has to know this too, or it starts the service again each time.
      [ -n "$LOOK" ] || [ -z "$TAKES" ] || grep -qsxF "$_unit" "$ON/as-it-ran" || echo "$_unit" >> "$ON/as-it-ran"
    fi
  fi
  _lay service "$1" "$2" "$_unit"
}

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
    printf '%s\n%s\n' "$1" "$(_service_state "$_unit")" > "$ON/before/services/$_unit.new" &&
    mv -f "$ON/before/services/$_unit.new" "$ON/before/services/$_unit" || _not_kept "$1"
}

# runs <service> [address]   whether it runs, and answers at that address within 15 seconds. A look says yes.
runs() {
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

# One that dies at once runs for a moment too, and its system starts it again and again.
_look_again() {
  sleep 3
  if _service_runs "$1"; then _pass "$1"; _told "started $1"; CHANGED=yes
  else broken "$1 stopped right after its start" "read why, as the skill look-after says"
  fi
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
    _market=$(awk -v file="$PROGRAM/.claude-plugin/marketplace.json" -f "$TOOLS/json.awk" -f "$TOOLS/marketplace.awk")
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
      elif [ -n "$LOOK" ]; then see $_stands agent "$_agent $1${_market:+@$_market}"
      elif [ $_stands = same ]; then
        [ -n "$TAKES" ] || _has_plugin || return 1
        taken_over agent "$_agent $1@$_market"
        _was_theirs=yes
      elif _there "$_line"; then
        _has_plugin
        return 1
      fi
    fi
    _note "$_line"
    [ -z "$LOOK" ] || continue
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

_has_plugin() {
  _way="On $COMPUTER $_agent has the agent plugin ${_line##*"$_tab"} already, and Loading Dock did not put it there. Take it out of $_agent, when this one may stand in its place"
  if [ -z "${_at:-}" ] && [ -n "${_can:-}" ]; then
    _way="On $COMPUTER $_agent has a marketplace $_market already, and it is not the one of ${_line##*"$_tab"}. Take it out of $_agent, or leave ${_line##*"$_tab"} out"
  elif [ -z "${_at:-}" ] && [ -n "${_why:-}" ]; then
    _way="On $COMPUTER $_agent has something else from the marketplace $_market, and it would go when ${_line##*"$_tab"} goes. Take it out of $_agent, or leave ${_line##*"$_tab"} out"
  fi
  in_the_way "$_way" agent "$_agent ${_line##*"$_tab"}@$_market"
}

# How the agent plugin $1 stands in $_agent, into _stands: new, same, other, or unknown. Where it lies comes into _at, its
# marketplace into _whose, the folder of that into _source, and why it is other into _why, when it is not for its files. With
# _can a yes may take it out: all that goes with it is seen.
_agent_stands() {
  _stands=unknown
  _at= _why= _can= _source=
  _ours_there=$(cat "$ON/made" "$ON/now" 2>/dev/null | awk -F "$_tab" -v agent="$_agent" '$1 == "agent" && $2 == agent { print $4 }')
  _found=$(agent "$_agent" where "$_market" "$1" 2>/dev/null) || return 0
  if [ -z "$_found" ]; then _stands=new; return 0; fi
  { IFS= read -r _at; IFS= read -r _whose || :; IFS= read -r _why || :; IFS= read -r _source || :; } <<END
$_found
END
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
  if [ -n "$_why" ]; then _stands=other
  elif [ -z "$_ours" ]; then :
  elif _file=$(_same_plugin_files "$_ours" "$_at"); then _stands=same
  elif [ -d "${EARLIER:-}" ] && _before=$(_plugin_folder "$EARLIER" "$1") && _same_plugin_files "$_before" "$_at" >/dev/null; then _stands=same
  elif [ "${EARLIER:-}" = yes ] && _commit_with "$_at" "$_ours" HEAD yes >/dev/null; then _stands=same
  else _stands=other _can=yes
  fi
}

# Takes what stands in the place of the agent plugin $1 out of $_agent, and writes down how it comes back. Its own marketplace
# stays when it is another one: more may have come from it.
_give_way() {
  mkdir -p "$ON/before/agents" || return 1
  _from=$_source _name=$1 _lost=
  if [ -z "$_at" ]; then _name=-; fi
  if [ "$_whose" = "$_market" ]; then [ -n "$_source" ] || _lost=lost; else _from=; fi
  _held=$ON/before/agents/$_agent
  _line_of="$_market$_tab$1"
  if ! grep -qsxF "name$_tab$_line_of" "$_held"; then
    { [ -n "$_lost" ] || printf 'back\t%s\t%s\t%s\t%s\n' "$_line_of" "$_whose" "${_from:--}" "$_name" >> "$_held"; } &&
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
  [ "$_whose" != "$_market" ] || [ -n "$_source" ] ||
    differs "it does not come back when $NAME goes: its marketplace is no folder of this computer"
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
          else
            _not_this_one "files$_folder"
            _sign_folder "$_folder" "$PLUGIN/$1"
          fi
          return 0
        fi
        _keep "$_folder" && _replaced skill "$(_short "$_folder")" || return 1
        rm -rf "${_folder:?}"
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
  while IFS= read -r _file; do _lay $_as "$PLUGIN/$_file" "${2%"$1"}$_file" || return 1; done < "$WORK/skill"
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
  _judge "$@" || return 1
  [ -z "$LOOK" ] || return 0
  _write "$@"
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
    if [ -n "$_raw" ] && [ "$_now" = "$_new" ]; then
      [ -n "$_known" ] || [ -z "$LOOK" ] || see same field "$(_short "$_file")" "$_key"
    elif [ "$_now" = "$_new" ]; then :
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
      [ -e "$_file" ] || : > "${_record%/*}/.new"
    fi
    if [ "$_now" != "$_new" ] && _agreed field "$(_short "$_file")" "$_key"; then
      if [ ! -s "$_record.before" ]; then
        printf '%s' "$_raw" > "$_record.before" && [ "$_raw" = "$(cat "$_record.before")" ] || { _not_kept "$_file"; return 1; }
      elif [ "$_raw" != "$(cat "$_record.before")" ]; then
        printf '%s' "$_raw" > "$WORK/field.later"
        _whole_copy "$WORK/field.later" "$ON/before/later/fields$_file/$(printf '%s' "$_key" | tr / _)" || { _not_kept "$_file"; return 1; }
      fi
      _replaced field "$(_short "$_file")" "$_key" || return 1
    fi
    _note "$_entry" || return 1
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
    case $_around in *.\"*\") _around=${_around%.\"*} ;; *.*\") return 0 ;; *.*) _around=${_around%.*} ;; *) return 0 ;; esac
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
    # In a look Codex may be yet to come, and then its config is not there, or nobody can read it.
    if [ -n "$LOOK" ] && ! command -v codex >/dev/null 2>&1; then [ ! -e "$2" ]; return; fi
    _codex_config || return 1
    _source=$WORK/codex.json
  fi
  [ -e "$_source" ] || return 0
  _FILE=$_source _KEY=$3 LC_ALL=C awk -v op=get -f "$TOOLS/json.awk" -f "$TOOLS/field.awk"
}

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

# _edit <op> <file> <key> <value> <where it says what was made around it>
_edit() {
  _real=$(_behind "$2")
  _ends=yes
  [ ! -s "$_real" ] || [ -z "$(tail -c 1 "$_real")" ] || _ends=
  mkdir -p "${_real%/*}"
  _FILE=$_real _KEY=$3 _VALUE=$4 _ENDS=$_ends _PARENTS=$5 LC_ALL=C \
    awk -v op="$1" -f "$TOOLS/json.awk" -f "$TOOLS/field.awk" > "$WORK/field" || {
    ! _is_json "$_real" || _not_written "$_real"
    return 1
  }
  # A file that was cut short is no JSON any more.
  _is_json "$WORK/field" &&
    { [ ! -f "$_real" ] || cp -p "$_real" "$_real.new"; } && cat "$WORK/field" > "$_real.new" && mv -f "$_real.new" "$_real" ||
    { _not_written "$_real"; return 1; }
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
      if [ -n "$_before" ]; then did "put $3 in $(_short "$2") back to what it was before"
      else did "took $3 out of $(_short "$2")"
      fi
    fi
  elif [ "$_now" != "$(_plain "$_before")" ]; then
    if [ -n "$_before" ]; then
      _lay_aside "$_record.before" "/fields$2/$(printf '%s' "$3" | tr / _)" || return 1
      did "left $3 in $(_short "$2"), because somebody has changed it. What it was before lies in $(_short "$_beside")"
    elif [ -n "$_raw" ]; then did "left $3 in $(_short "$2"), because somebody has changed it"
    fi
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
  [ -z "$LOOK" ] || _note "$_entry"
  _old=
  _lines=
  if [ -n "$(_block "$_to")" ]; then
    _block "$_to" > "$WORK/block.old"
    if cmp -s "$WORK/block.old" "$WORK/block" && [ -n "$_known$LOOK$TAKES" ]; then
      if [ -z "$_known" ]; then
        rows block "$(_short "$_to")" "$2"
        if [ -n "$LOOK" ]; then see same block "$(_short "$_to")"; return 0; fi
        mkdir -p "${_store%/*}"
      fi
    elif { [ -z "$_known" ] || ! _block_is_ours "$_to"; } && _agreed block "$(_short "$_to")"; then
      _hold "$WORK/block.old" "${_copies##*/}$_to" || { _not_kept "$_to"; return 1; }
      _held=$ON/before/${_copies##*/}$_to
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
      return 0
    fi
  fi
  if [ -n "$LOOK$TAKES" ] && [ -z "$_old" ] && _has_lines "$_to" "$2"; then
    rows line "$(_short "$_to")" "$2"
    _lines=" (the same stands there already without its marks, and stays)"
  fi
  if [ -n "$LOOK" ]; then see new block "$(_short "$_to")$_lines"; return 0; fi
  _real=$(_behind "$_to")
  mkdir -p "${_store%/*}" "${_real%/*}"
  [ -e "$_real" ] || : > "$_store.new"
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
  _held=$ON/before/${_copies##*/}$1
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
  [ ! -f "$_copies$1.new" ] || [ -s "$_real" ] || rm -f "$_real"
  rm -f "$_held" "$_held.at" "$_copies$1" "$_copies$1.next" "$_copies$1.new" "$_copies$1.open"
}

# Puts a new content into a file that keeps its rights. When it cannot be written whole, the old one stays.
_write_over() { # content, file
  { [ ! -f "$2" ] || cp -p "$2" "$2.new"; } && cat "$1" > "$2.new" && mv -f "$2.new" "$2" || { _not_written "$2"; return 1; }
}

# --- one entry of a list in a file that others write too --------------------------------------------------------------
# item <file> <key> <value>: the list under that key holds this value too. What else it holds stays.

_has_item() { _FILE=$1 _KEY=$2 _VALUE=$3 LC_ALL=C awk -v op=has -f "$TOOLS/json.awk" -f "$TOOLS/field.awk"; }

item() {
  _file=$1
  case $_file in /*) ;; *) _file=$HOME/$_file ;; esac
  _value=$(as_said "$3")
  _entry="item$_tab$_file$_tab$2$_tab$_value"
  _found=0
  [ ! -e "$_file" ] && _found=1 || _has_item "$_file" "$2" "$_value" || _found=$?
  _known=
  ! _listed "$_entry" || _known=yes
  [ -z "$LOOK" ] || _note "$_entry"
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
      _note "$_entry"
      return 0 ;;
    1) if [ -n "$LOOK" ]; then see new item "$(_short "$_file")" "$2"; return 0; fi ;;
    *)
      if [ -n "$LOOK" ]; then see unknown item "$(_short "$_file"), which cannot be read"; return 0; fi
      _unreadable "$_file"
      return 1 ;;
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
      echo "$_leads" > "$WORK/door.leads" && _whole_copy "$WORK/door.leads" "$ON/before/doors/$1" || { _not_kept "port $1"; return 1; }
      _replaced door "$1"
      _door_off "$1" || :
      did "closed port $1, which led to $_leads"
      _tailscale serve status > "$WORK/doors" 2>/dev/null || :
    elif [ "$_leads" != "$2" ] || [ -z "$LOOK$TAKES" ]; then
      in_the_way "On $COMPUTER port $1 is open already, and Loading Dock did not open it. Close it, or choose another one" door "$1" || return 1
      differs "it leads to ${_leads:-something else}, and would lead to $2"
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
  (sleep 20; kill $_number) >/dev/null 2>&1 &
  wait $_number 2>/dev/null || :
  kill $! 2>/dev/null || :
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
