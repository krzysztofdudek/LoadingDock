# Engine Room lays its own program into ~/.oma/engine-room/program and keeps it there by its own installer. Its agent plugin
# lies in that folder too, and it is all that the helpers read of it.
place=$HOME/.oma/engine-room
program=$place/program
PROGRAM=$program/marketplace
settings=$CONFIG/computer.json
receiver=engine-room.receiver
queue=engine-room.queue
units=${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user
kind=service
archives=linux
their_command=$HOME/.local/bin/lease
# What was brought, to be installed from. "installing" beside it says that an installer was cut off, and at which version.
got=$CACHE/release
installing=$place/cache/installing
# From the moment its installer begins to take it away until Loading Dock has forgotten it: the installer itself, the agent
# plugin, and "queue" where a queue ran.
removing=$place/cache/removing
record_kept=$place/data/record-kept
# What lies here comes back when its installer does not come to its end: services of another tool, each in a folder of its name,
# and the folder of a version in which something is gone. The installer looks at no such name.
set_aside=$place/cache/set-aside
lacking=$program/lacking
# Its settings, its keys and its data are its own, and stay when the plugin goes.
keeps_config

# --- what is taken from Engine Room 0.6.0, each in one place ------------------------------------------------------------
least=0.6.0
release_at() { echo "https://github.com/krzysztofdudek/EngineRoom/releases/download/v$version"; }
# Where the installer lies, in the archive as in the installed version.
inside=install
install_from() { sh "$got/$inside" --from "$got" "$@"; }
remove_with() { sh "$@"; }
remove=--remove
# For an "off" that was cut: whether a computer is rented was asked before the services went, and nobody is left to ask.
remove_on='--remove --nothing-rented'
# With this it ends when nothing was changed and the same may do later.
later=3
ask_whole() { "$program/lease" check --json; }
# ------------------------------------------------------------------------------------------------------------------------

# Engine Room reads these while it runs, so what the card gives less of counts before all else. The door of the queue lets
# nobody in without a key, and a computer loses its key by leaving the queue.
withdraw() {
  comes_back
  [ -f "$settings" ] && whole_number "$cores" && whole_number "$of_others" || return 0
  less cores "$cores"
  less of_others "$of_others"
}

less() {
  [ -n "$2" ] || return 0
  is=$(said_here "$1")
  [ "$is" != "$2" ] || return 0
  [ -z "$is" ] || _listed "field$_tab$settings$_tab$1" || return 0
  fields "$settings" "$1" "$2"
}

up() {
  roles && settings_fit || return 1
  if ! [ "$version" = "$(printf '%s' "$version" | _version_in)" ] || _is_older "$version" "$least"; then
    broken "the version of engine-room cannot be \"$version\"" "write a release of $least or newer, such as \"$least\", and its sum"
    return 1
  fi
  if [ -z "$sum" ]; then broken "engine-room has no sum" "write under engine-room as sum the sha256 of $(release_at)/release, or take version and sum out"; return 1; fi
  # Everything in these is the work of Engine Room, and of whoever wrote its settings.
  knows "$place/cache"
  knows "$place/program"
  if [ -z "$LOOK" ]; then
    record_back
    ! is_untouched || rm -rf "$removing"
    comes_back
    trap 'ended=$?; comes_back failed; exit $ended' EXIT
  fi
  stood=$(version_here)
  took=
  if by_hand; then took=yes; fi
  wanted=$version
  not_newer || return 1
  roles_fit || return 1
  same_queue || return 1
  [ -z "$keeper$member" ] || stays_on || return 1
  # What does not come must not leave a queue taken away, or settings that no longer fit it.
  brought=
  if [ -z "$LOOK" ] && needs_installer; then bring_release || return 1; brought=yes; fi
  if [ -n "$took" ] && [ -n "$stood" ] && [ "$wanted" = "$version" ]; then stands file "$(_short "$program")"; fi
  other_units || return 1
  other_command || return 1
  other_hooks | while IFS= read -r one; do [ -z "$LOOK" ] || see used file "$(_short "$one"), which calls lease by itself, so agents hear of it twice"; done
  # Laid first: by it an "up" that was cut knows its own Engine Room again.
  launcher lease "$program/lease"
  leaves_first || return 1
  lay_settings || return 1
  [ -z "$keeper" ] || own_key || return 1
  install_it || return 1
  [ -n "$LOOK" ] || replaced_for_good || return 1
  [ ! -d "$CACHE/before" ] || EARLIER=$CACHE/before
  # After an "off" that was cut the agent programs still have the plugin, and only the copy says of which marketplace.
  [ -z "$LOOK" ] || [ -d "$PROGRAM" ] || [ ! -d "$removing/marketplace" ] || PROGRAM=$removing/marketplace
  agent_plugin engine-room
  rm -rf "$CACHE/before" "$got"
}

# --- the card ---------------------------------------------------------------------------------------------------------

# Sets keeper or member, or neither where this computer has a line of its own. And called: its name in the queue.
roles() {
  keeper= member=
  called=$COMPUTER
  while IFS= read -r one; do
    case $one in name=\"*\") called=${one#name=\"} called=${called%\"} ;; esac
  done <<LIST
$more
LIST
  [ -n "$queue_on$address$port" ] || return 0
  if [ -z "$address" ] || [ -z "$port" ]; then
    waits "Computers that share a queue need the address and the port of the one that keeps it. Write address and port under engine-room, or take queue_on out"
    return 1
  fi
  if [ "$queue_on" = "$COMPUTER" ]; then keeper=yes; else member=yes; fi
}

whole_number() { case $1 in *[!0-9]*) return 1 ;; esac; }

settings_fit() {
  number cores "$cores" && number of_others "$of_others" && number port "$port" && only last "$last" true false || return 1
  case $address in
    '') ;;
    *[!A-Za-z0-9.:-]* | -*)
      broken "the setting address cannot be \"$address\"" "write the address alone, without https:// and without the port, under engine-room"
      return 1 ;;
    *[!0-9.]*) ;;
    127.* | 10.* | 192.168.* | 172.1[6-9].* | 172.2[0-9].* | 172.3[01].* | 100.6[4-9].* | 100.[7-9][0-9].* | 100.1[01][0-9].* | 100.12[0-7].*) ;;
    *)
      waits "The address $address of engine-room is open to the internet, and Engine Room refuses such a one. Write the address of that computer in the private network"
      return 1 ;;
  esac
  case $group in
    '' | ?*=[0-9]*=?*) ;;
    *) group_wrong; return 1 ;;
  esac
  if [ -n "$group" ]; then
    in_group=${group#*=}
    whole_number "${in_group%%=*}" || { group_wrong; return 1; }
  fi
  further=
  while IFS= read -r one; do
    [ -n "$one" ] || continue
    key=${one%%=*} value=${one#*=}
    printf '{"x": %s}\n' "$value" > "$WORK/value.json"
    is=$(_get field "$WORK/value.json" x 2>/dev/null) || is=
    case $one in *=*) ;; *) is= ;; esac
    case $key in '' | *[!a-z_]*) is= ;; esac
    if [ -z "$is" ] || [ "$(_plain "$is")" != "$(_plain "$value")" ]; then
      waits "The setting more of engine-room has \"$one\", which is not <field>=<value in JSON>"
      return 1
    fi
    case " form server cores last of_others group $further " in
      *" $key "*)
        waits "The setting more of engine-room has \"$one\", and $key is written from the card already. Take it out of more"
        return 1 ;;
    esac
    further="$further $key"
  done <<LIST
$more
LIST
}

group_wrong() { broken "the setting group cannot be \"$group\"" "write <name>=<cores of all of them together>=<computer>, such as mac=10=Desk, under engine-room"; }

server_address() { case $address in *:*) echo "[$address]:$port" ;; *) echo "$address:$port" ;; esac; }

# --- what stands here -------------------------------------------------------------------------------------------------

version_here() { readlink "$program/current" 2>/dev/null | _version_in; }

is_whole() {
  [ -n "$(version_here)" ] && [ -x "$program/current/node" ] && [ -d "$program/current/src" ] && [ -x "$program/start" ] && [ -x "$program/lease" ] &&
    [ -f "$PROGRAM/.claude-plugin/marketplace.json" ] && [ ! -d "$program/before" ] && [ ! -d "$removing" ] && has_its_files
}

# A version names its own files in "files".
has_its_files() {
  [ -f "$program/current/files" ] || return 0
  while IFS= read -r one; do [ -e "$program/current/$one" ] || return 1; done < "$program/current/files"
}

# Whether what stands here and runs is not all that the card asks for.
needs_installer() {
  [ "$stood" = "$wanted" ] && is_whole && [ ! -f "$installing" ] || return 0
  [ -z "$keeper" ] || queue_as_asked || return 0
  [ -z "$keeper$member" ] || receiver_as_asked || return 0
  return 1
}

queue_as_asked() { unit_there "$queue" && ! is_strange "$queue" && [ "$(door_of "$queue")" = "$address $port" ] && _service_runs "$queue"; }
receiver_as_asked() { unit_there "$receiver" && ! is_strange "$receiver" && _service_runs "$receiver"; }

listed_here() { _listed "file$_tab$HOME/.oma/bin/lease"; }
is_ours() { grep -qsF "file$_tab$(_short "$program")$_tab" "$ON/taken"; }
holds_files() { [ -n "$(find "$1" ! -type d ! -name .DS_Store 2>/dev/null | head -n 1)" ]; }

# One that its own installer put here, and that no "up" of Loading Dock has taken over yet. Settings alone may be left of one
# that went.
by_hand() { holds_files "$program" && ! listed_here && ! is_ours; }

# A field of computer.json as it is written there, a text without its quotes.
said_here() { _get field "$settings" "$1" 2>/dev/null | sed 's/^"\(.*\)"$/\1/'; }

unit_there() { [ -e "$units/$1.$kind" ]; }

# The address and the port of the queue that a service starts, as far as they can be read.
door_of() {
  # As its installer writes it, where a folder may have a space in its name. Then without the quotes.
  is=$(sed -n "s/.*program\/start' queue '[^']*engine-room\/data\/queue' \([^ \"<']*\) \([0-9]*\).*/\1 \2/p" "$units/$1.$kind" 2>/dev/null | head -n 1)
  if [ -n "$is" ]; then echo "$is"; return; fi
  # In a file of a Mac each word may stand on a line of its own.
  grep -v '^Description=' "$units/$1.$kind" 2>/dev/null |
    { [ $kind != plist ] || tr '\n' ' '; [ $kind = plist ] || cat; } | sed 's/<\/string>[[:space:]]*<string>/ /g' |
    sed -n "s/.*[/ ]queue\(\.ts\)\{0,1\}[\"']* \{1,\}[\"']*[^ \"']*engine-room\/data\/queue[\"']* \{1,\}[\"']*\([^ \"'<]*\)[\"']* \{1,\}[\"']*\([0-9]\{1,\}\).*/\2 \3/p" | head -n 1
}

# The address and the port of a queue that runs while no service that starts one does. A script may stand between the two, and
# then only the queue itself shows.
queue_by_itself() {
  { ! unit_there "$queue" || echo "$queue"; strange_units; } > "$WORK/all-units"
  while IFS= read -r one; do
    ! starts_queue "$one" || ! _service_runs "$one" || return 0
  done < "$WORK/all-units"
  ps -xwwo command= 2>/dev/null | _AS=$program/ _ITS=$(cd "$HOME" && pwd -P)/.oma/engine-room/program/ awk '
    (index($0, ENVIRON["_ITS"]) == 1 || index($0, ENVIRON["_AS"]) == 1) && /\/src\/programs\/queue\.ts / && $NF ~ /^[0-9]+$/ { print $(NF - 1), $NF; exit }'
}

# Without a name in the file Engine Room takes that of the system.
name_there() {
  is=$(said_here name)
  [ -n "$is" ] || is=$(uname -n | cut -d . -f 1)
  printf '%s' "$is"
}

# Somebody may have renewed it by hand since the last "up". The way back to an older one goes through the card.
not_newer() {
  [ -n "$stood" ] && _is_older "$version" "$stood" || return 0
  # What our own "up" laid goes back by the card, also before an "up" has come to its end.
  [ -n "$took" ] || { [ "$stood" != "$(was version)" ] && [ "$stood" != "$(cat "$ON/laid" 2>/dev/null)" ] &&
    [ "$stood" != "$(cat "$installing" 2>/dev/null)" ]; } || return 0
  in_the_way "On $COMPUTER stands Engine Room $stood, which is newer than $version of the card, and it stays. Write under engine-room the version \"$stood\", and as sum the sha256 of $(version=$stood; release_at)/release" file "$(_short "$program")" || return 1
  differs "it is at $stood, which is newer than $version"
  wanted=$stood
}

# What the queue or the other computers would lose, only the card or the person can settle. In a look "differing" keeps the fields
# and "told" the services of which that was said, so that no sign is offered for them.
roles_fit() {
  differing=
  strange_units > "$WORK/units"
  : > "$WORK/told"
  { ! unit_there "$queue" || is_strange "$queue" || echo "$queue"; while IFS= read -r unit; do ! starts_queue "$unit" || echo "$unit"; done < "$WORK/units"; } > "$WORK/queues"
  while IFS= read -r unit; do
    door=$(door_of "$unit")
    if [ -z "$keeper" ]; then
      echo "$unit" >> "$WORK/told"
      in_the_way "On $COMPUTER runs the queue of Engine Room${door:+ at $door}, and the card does not name $COMPUTER as queue_on. Write queue_on, address and port as they are there. To keep the queue elsewhere, let first each other computer leave it, take engine-room off $COMPUTER, and set it up anew" service "$unit" || return 1
      differs "it keeps the queue, and the card has none here"
    elif [ "$door" != "$address $port" ] && { [ -n "$took" ] || is_strange "$unit"; }; then
      echo "$unit" >> "$WORK/told"
      if [ -n "$door" ]; then
        in_the_way "On $COMPUTER the queue of Engine Room is at $door, and the card says $address $port. Write what is there. What shall be other, change once Engine Room is taken over" service "$unit" || return 1
        differs "it is at $door, and would be at $address $port"
      else
        in_the_way "On $COMPUTER the service $unit starts a queue of Engine Room, and nobody can read where, or it keeps its jobs in another folder than ~/.oma/engine-room/data/queue. Let the tool that laid it move it there first" service "$unit" || return 1
        differs "its queue would not go on"
      fi
    fi
  done < "$WORK/queues"
  door=$(queue_by_itself)
  if [ -n "$door" ]; then
    in_the_way "On $COMPUTER runs a queue of Engine Room at $door, and no service that names it runs, so nobody can tell what starts it. Find that and end it, if need be with the tool that laid it. Then loading-dock up $COMPUTER" program "the queue of Engine Room at $door" || return 1
    differs "it runs, and nobody can tell what starts it"
  fi
  asks=$(said_here server.address)
  [ -n "$asks" ] || return 0
  if [ -z "$keeper$member" ] && ! _listed "field$_tab$settings${_tab}server.address"; then
    in_the_way "On $COMPUTER Engine Room asks the queue at $asks, and the card names none. Write queue_on, address and port under engine-room, or type lease leave there first" field "$(_short "$settings")" server.address || return 1
    differs "it asks the queue at $asks, and would ask none"
  elif [ -n "$took" ] && [ "$asks" != "$(server_address)" ]; then
    in_the_way "On $COMPUTER Engine Room asks the queue at $asks, and the card says $(server_address). Write what is there. What shall be other, change once Engine Room is taken over" field "$(_short "$settings")" server.address || return 1
    differs "it asks the queue at $asks, and would ask the one at $(server_address)"
    differing="$differing server.address"
  fi
  if [ -n "$took" ] && [ "$(name_there)" != "$called" ]; then
    in_the_way "On $COMPUTER the queue knows this computer as $(name_there), and its key goes with that name. Write under engine-room \"more\": [\"name=\\\"$(name_there)\\\"\"]" field "$(_short "$settings")" name || return 1
    differs "it is $(name_there) there, and would be $called"
    differing="$differing name"
  fi
}

# --- what another tool laid beside it -----------------------------------------------------------------------------------

# The names of services that start Engine Room and that its installer did not write.
strange_units() {
  for one in "$units"/*."$kind"; do
    [ -f "$one" ] || continue
    unit=${one##*/}
    unit=${unit%".$kind"}
    ! is_strange "$unit" || echo "$unit"
  done
}

is_strange() {
  case $1 in
    "$receiver") ! grep -qF "/.oma/engine-room/program/start' receiver" "$units/$1.$kind" ;;
    "$queue") ! grep -qF "/.oma/engine-room/program/start' queue " "$units/$1.$kind" ;;
    *) grep -qF ".oma/engine-room/program/" "$units/$1.$kind" ;;
  esac
}

starts_queue() {
  [ "$1" = "$queue" ] || grep -vE '^(Description=|#|;)' "$units/$1.$kind" | grep -qE "[/ >\"']queue(\.ts)?([ <\"']|\$)"
}

other_units() {
  while IFS= read -r unit; do
    ! grep -qxF "$unit" "$WORK/told" || continue
    file=$units/$unit.$kind
    if starts_queue "$unit"; then
      its=$(version_of "$unit")
      sum_of="as sum the sha256 of $(version=$its; release_at)/release"
      if [ -n "$its" ] && _is_older "$wanted" "$its"; then
        in_the_way "On $COMPUTER the service $unit keeps the queue with $its, which is newer than $wanted of the card, and the older one may not read what it wrote. Write under engine-room the version \"$its\", and $sum_of. Then loading-dock up $COMPUTER" service "$unit" || return 1
        differs "it keeps the queue with $its, which is newer than $wanted"
        continue
      fi
      # Only for a queue of its own does the installer keep the state as the older version left it.
      if [ -z "$its" ] || _is_older "$its" "$wanted"; then
        alone=
        if [ -n "$its" ] && [ "$its" = "$(version_here)" ] && ! _is_older "$its" "$least"; then
          alone=". When the tool that laid it is gone, write under engine-room the version \"$its\", and $sum_of, type up with the sign that plan shows then, and raise the card after that"
        fi
        in_the_way "On $COMPUTER the service $unit keeps the queue with ${its:-a version that nobody can read}, and the card says $wanted. What a newer one writes the older one may not read, so there would be no way back. Let whoever laid that service bring Engine Room to $wanted first. Then loading-dock up $COMPUTER$alone" service "$unit" || return 1
        differs "it keeps the queue with ${its:-a version that nobody can read}, and has to be at $wanted before it is taken over"
        continue
      fi
    fi
    if _agreed service "$unit"; then put_away "$unit" "$file" || return 1; continue; fi
    in_the_way "On $COMPUTER the service $unit starts Engine Room, and Engine Room did not write it. Stop the tool that laid it, and take it away" service "$unit" || return 1
    differs "Engine Room brings the services that it needs, and beside them this one would be in the way"
    differs "it is kept, and does not come back when engine-room goes"
    if _above=$(_link_above "$file"); then _no_yes_behind_a_link
    elif ! _cannot_be_kept "$file"; then
      : > "$WORK/look/none"
      _sign "$file" "$WORK/look/none" "$unit"
    fi
  done < "$WORK/units"
}

# The version that a service starts: the one in its path, or the one that "current" leads to.
version_of() {
  is=$(sed -n 's/.*engine-room\/program\/\([0-9][0-9.]*\)\/.*/\1/p' "$units/$1.$kind" | head -n 1)
  echo "${is:-$(version_here)}"
}

put_away() { # service, its file
  at=$set_aside/$1
  own=$receiver
  ! starts_queue "$1" || own=$queue
  rm -rf "$at.new"
  mkdir -p "$at.new" && _service_state "$1" > "$at.new/state" && echo "$own" > "$at.new/own" || { _not_kept "$2"; return 1; }
  if [ "$1" != "$own" ] && unit_there "$own"; then
    if _service_runs "$own"; then : > "$at.new/both"
    else cp -p "$units/$own.$kind" "$at.new/ours" && _service_state "$own" > "$at.new/ours-state" || { _not_kept "$units/$own.$kind"; return 1; }
    fi
  fi
  rm -rf "$at" && mv "$at.new" "$at" || return 1
  _service_off "$1"
  if _service_runs "$1"; then
    broken "the service $1 on $COMPUTER does not end" "end it, then loading-dock up $COMPUTER"
    return 1
  fi
  mv "$2" "$at/unit" || return 1
}

# comes_back [failed]   after an "up" that was cut, and with the word at the end of one that failed. After a cut the services
# of Engine Room itself may run already, and then they stay.
comes_back() {
  if [ -d "$lacking" ]; then
    for at in "$lacking"/*; do
      [ -d "$at" ] || continue
      # Its installer gives a folder this name only when it is whole.
      if [ -d "$program/${at##*/}" ]; then rm -rf "$at"; else mv "$at" "$program/"; fi
    done
    rmdir "$lacking" 2>/dev/null || :
  fi
  [ -d "$set_aside" ] || return 0
  for at in "$set_aside"/*; do
    [ -f "$at/own" ] || continue
    case $at in *.new) continue ;; esac
    unit=${at##*/}
    own=$(cat "$at/own")
    if [ ! -f "$at/both" ] && [ -f "$at/unit" ] && unit_there "$own" && ! is_strange "$own"; then
      if [ -z "${1:-}" ] && _service_runs "$own"; then goes_for_good "$at" || :; continue; fi
      _service_off "$own"
      rm -f "$units/$own.$kind"
    fi
    if [ -f "$at/ours" ] && [ -f "$at/unit" ] && ! unit_there "$own"; then
      cp -p "$at/ours" "$at/ours.new" && mv "$at/ours.new" "$units/$own.$kind"
      _start_again "$own" "$(cat "$at/ours-state")"
    fi
    # Whoever laid it may have written it anew meanwhile.
    if [ -f "$at/unit" ] && unit_there "$unit"; then
      _service_runs "$unit" || _start_again "$unit" "$(cat "$at/state")"
      goes_for_good "$at" "kept the service $unit as it was written anew since. The one from before is kept too, and does not come back by itself" || :
      continue
    fi
    if [ -f "$at/unit" ] && ! mv "$at/unit" "$units/$unit.$kind"; then
      broken "the service $unit on $COMPUTER is not back in its place" "move $(_short "$at/unit") to $(_short "$units/$unit.$kind") and start it"
      continue
    fi
    did "laid the service $unit back"
    _service_runs "$unit" || _start_again "$unit" "$(cat "$at/state")"
    rm -rf "$at"
  done
  rmdir "$set_aside" 2>/dev/null || :
}

replaced_for_good() {
  [ -d "$set_aside" ] || return 0
  again=
  for at in "$set_aside"/*; do
    [ -f "$at/unit" ] || continue
    unit=${at##*/}
    if unit_there "$unit" && is_strange "$unit"; then
      again="${again:+$again, }$unit"
      goes_for_good "$at" "kept the file of the service $unit as it was before" || return 1
    else goes_for_good "$at" || return 1
    fi
  done
  rm -rf "$set_aside"
  [ -n "$again" ] || return 0
  waits "On $COMPUTER another tool has laid $again again while Engine Room was installed, so two may start a queue there. Stop that tool. Then loading-dock up $COMPUTER"
  return 1
}

goes_for_good() { # its folder, what is said of it
  unit=${1##*/}
  _hold_as later "$1/unit" "files$units/$unit.$kind" || { _not_kept "$1/unit"; return 1; }
  _lost=lost
  _replaced service "$unit"
  _lost=
  did "${2:-took away the service $unit, which another tool had laid. It is kept, and does not come back by itself}"
  rm -rf "$1"
}

# Its installer lays the link where nothing stands, and leaves what somebody else put there.
other_command() {
  link_at=$(cd "$HOME" && pwd -P)/.oma/engine-room/program/lease
  if ! _listed "link$_tab$their_command"; then
    [ -e "$their_command" ] || [ -L "$their_command" ] || return 0
    [ "$(readlink "$their_command")" != "$link_at" ] || return 0
    if [ -e "$program/lease" ] && [ "$their_command" -ef "$program/lease" ]; then return 0; fi
  fi
  link "$link_at" "$their_command"
}

# Files of agent programs with a hook that tells of the queue. The agent plugin has the same one.
other_hooks() {
  for one in .claude/settings.json .codex/hooks.json .codex/config.toml .copilot/config.json .copilot/settings.json .copilot/hooks/*.json; do
    # Where Codex notes which hooks it trusts, it names them by their agent plugin.
    ! grep -v 'engine-room@engine-room-marketplace' "$HOME/$one" 2>/dev/null | grep -qE 'lease"? hook|lease help agents|hooks/engine-room\.sh' || echo "$HOME/$one"
  done
}

# --- its settings and its key -----------------------------------------------------------------------------------------

# A computer leaves its queue before it goes to another one, or to none.
leaves_first() {
  _listed "field$_tab$settings${_tab}server.address" && [ -n "$(said_here server.address)" ] || return 0
  if [ -n "$keeper$member" ]; then
    is=$(was queue_on) || return 0
    [ "$is" != "$queue_on" ] && [ "$(was address)" != "$address" ] || return 0
  fi
  act "it leaves the queue at $(said_here server.address) (lease leave), and its key counts there no more" leave && return 0
  waits "$COMPUTER did not leave its queue, so nothing of Engine Room was changed there: $why. Then loading-dock up $COMPUTER"
  return 1
}

# Where the card names no queue_on, as on a client's computer, nobody can tell a queue that moved from another one.
same_queue() {
  [ -n "$member" ] && [ -z "$queue_on" ] && _listed "field$_tab$settings${_tab}server.address" || return 0
  is=$(was queue_on) && [ -z "$is" ] && [ "$(was address)" != "$address" ] || return 0
  asks=$(said_here server.address)
  [ -n "$asks" ] && [ "$asks" != "$(server_address)" ] || return 0
  in_the_way "On $COMPUTER Engine Room asks the queue at $asks, and the card says $(server_address). When it is another queue, type on $COMPUTER: lease leave. When the same queue has moved, write $(server_address) as address under server in $(_short "$settings") there. Then loading-dock up $COMPUTER" field "$(_short "$settings")" server.address || return 1
  differs "nobody can tell whether the queue at $asks has moved or this is another one"
  differing="$differing server.address"
}

# Without a key it was never let in, and there is nothing to leave. Sets why when it fails.
leave() {
  key=$(key_file)
  [ -f "$key" ] || return 0
  if "$program/lease" leave </dev/null > "$WORK/leave" 2>&1; then
    did "left the queue. The key stays in $(_short "$key"), and the queue does not take it any more"
    return 0
  fi
  why=$(grep . "$WORK/leave" | head -n 1 | sed 's/^lease: //; s/\.$//' | with_tilde)
  why=${why:-lease leave failed and said nothing}
  return 1
}

key_file() {
  is=$(said_here server.key_file)
  case $is in
    '') echo "$CONFIG/key" ;;
    '~/'*) echo "$HOME/${is#'~/'}" ;;
    *) echo "$is" ;;
  esac
}

lay_settings() {
  set --
  if [ -n "$keeper$member" ]; then
    # One that was taken over may go by the name of the system, and that was looked at.
    if [ -n "$(said_here name)" ] || [ "$(name_there)" != "$called" ] || { [ -z "$took" ] && ! is_ours; }; then
      case " $further$differing " in *" name "*) ;; *) set -- "$@" name "$(quoted "$called")" ;; esac
    fi
    case " $differing " in *" server.address "*) ;; *) set -- "$@" server.address "$(quoted "$(server_address)")" ;; esac
    if [ -z "$(said_here server.key_file)" ] || _listed "field$_tab$settings${_tab}server.key_file"; then
      set -- "$@" server.key_file '"~/.oma/engine-room/config/key"'
    fi
  fi
  [ -z "$cores" ] || set -- "$@" cores "$cores"
  if [ "$last" = true ] || [ "$(said_here last)" = true ] || _listed "field$_tab$settings${_tab}last"; then set -- "$@" last=false "${last:-false}"; fi
  [ -z "$of_others" ] || set -- "$@" of_others "$of_others"
  if [ -n "$group" ]; then
    in_group=${group#*=}
    set -- "$@" group "{ \"name\": $(quoted "${group%%=*}"), \"cores\": ${in_group%%=*}, \"alone\": $(quoted "${in_group#*=}") }"
  fi
  while IFS= read -r one; do
    [ -z "$one" ] || set -- "$@" "${one%%=*}" "${one#*=}"
  done <<LIST
$more
LIST
  if [ -z "$keeper$member" ] && [ -n "$(said_here server)" ] && [ -z "$(said_here server.address)" ]; then
    act "$(_short "$settings") without its server, which names no queue. A copy of the file is kept" drop_server || return 1
  fi
  [ $# != 0 ] || return 0
  fields "$settings" "$@"
}

# Engine Room installs nothing beside a server without an address. What a person wrote there stays in the copy.
drop_server() {
  if [ "$(said_here server | tr -d ' ')" != '{}' ]; then
    _hold_as later "$settings" "files$settings" || { _not_kept "$settings"; return 1; }
    did "kept a copy of $(_short "$settings") in $(_short "$_held")"
  fi
  _edit del "$settings" server "" "$WORK/none" || return 1
  did "took server out of $(_short "$settings"), because it names no queue"
}

# The computer that keeps the queue takes part in it too, and both sides of its key lie on it. Those of the others Loading Dock
# never makes: it hands nothing from one computer to another.
own_key() {
  mine=$(key_file)
  its=$CONFIG/keys/$called
  half=$CONFIG/keys/.new-key
  if [ ! -f "$half" ]; then
    [ ! -e "$mine" ] && [ ! -e "$its" ] || return 0
  fi
  act "a key for $COMPUTER itself, on both sides of its own queue" make_own_key
}

# The new one lies whole under its first name before it has the others, so that a cut leaves no key on one side only.
make_own_key() {
  mkdir -p "$CONFIG/keys" && chmod 700 "$CONFIG" "$CONFIG/keys" || return 1
  if ! is_key "$half"; then
    [ ! -e "$mine" ] && [ ! -e "$its" ] || { rm -f "$half"; return 0; }
    rm -f "$half"
    (umask 077; head -c 32 /dev/urandom > "$half") && is_key "$half" || {
      rm -f "$half"
      broken "the key of $COMPUTER could not be written" "make room on its disk, then loading-dock up $COMPUTER"
      return 1
    }
  fi
  [ -e "$mine" ] || { cp -p "$half" "$mine.new" && mv "$mine.new" "$mine"; } || return 1
  if [ -e "$its" ]; then rm -f "$half"; else mv "$half" "$its"; fi
  did "made the key of $COMPUTER for its own queue"
}

is_key() { [ -f "$1" ] && [ ! -L "$1" ] && [ "$(wc -c < "$1" | tr -d ' ')" = 32 ]; }

# --- its own installer -------------------------------------------------------------------------------------------------

install_it() {
  comes=
  door=
  if [ "$stood" != "$wanted" ]; then
    comes="Engine Room $wanted, by its own installer"
    [ -z "$stood" ] || comes="Engine Room $wanted in place of $stood, by its own installer. Jobs go on meanwhile"
    [ -z "$stood" ] || [ -z "$keeper" ] || comes="$comes, and the queue is away for up to 2 minutes"
  elif ! is_whole || [ -f "$installing" ]; then comes="what is missing of Engine Room $wanted, by its own installer"
  fi
  if [ -n "$keeper" ] && ! queue_as_asked; then
    door=yes
    comes="${comes:+$comes. And }the queue at $(server_address)"
    ! unit_there "$queue" || comes="$comes, which starts again"
  fi
  if [ -n "$keeper$member" ]; then
    if ! receiver_as_asked; then comes="${comes:+$comes. And }the service $receiver"; fi
  fi
  if [ -n "$took" ]; then
    for one in "$receiver" "$queue"; do if unit_there "$one" && _service_runs "$one" && ! grep -qxF "$one" "$WORK/units"; then stands service "$one"; fi; done
  fi
  [ -z "$comes" ] || act "$comes" run_installer
}

run_installer() {
  [ -n "$brought" ] || bring_release || return 1
  # Agent programs that keep a copy still have the plugin of before.
  if [ ! -f "$installing" ]; then
    rm -rf "$CACHE/before"
    [ ! -d "$PROGRAM" ] || cp -R "$PROGRAM" "$CACHE/before"
  fi
  # Its installer takes each folder of a version for a whole one, also when something in it is gone.
  if [ -d "$program/$version" ] && lacks_files; then
    # Services may run out of it, so it stays until there is another one.
    mkdir -p "$lacking" && mv "$program/$version" "$lacking/" || return 1
  fi
  cut_off=
  [ ! -f "$installing" ] || cut_off=yes
  echo "$version" > "$installing"
  ended=0
  if [ -n "$door" ]; then install_from --queue "$address" "$port"; else install_from; fi </dev/null > "$CACHE/installer.txt" 2>&1 || ended=$?
  # Also from an installer that failed after it had brought the version.
  [ "$(version_here)" != "$version" ] || echo "$version" > "$ON/laid"
  if [ $ended != 0 ]; then
    rm -f "$installing"
    why=$(sed -n 's/^Engine Room: //p' "$CACHE/installer.txt" | tail -n 1)
    [ -n "$why" ] || why=$(grep . "$CACHE/installer.txt" | tail -n 1)
    # It speaks of itself alone. The settings were written before it.
    why=$(printf '%s\n' "$why" | with_tilde | sed 's/\.* *Nothing changed\.*$//; s/\. Type the command again$//')
    why=${why:-its installer ended with $ended and said nothing}
    case $ended.$why in
      "$later".* | *.'it needs '*) waits "On $COMPUTER Engine Room was not installed: ${why%.}. Then loading-dock up $COMPUTER" ;;
      *) broken "Engine Room was not installed: ${why%.}" "read $(_short "$CACHE/installer.txt") on $COMPUTER, then loading-dock up $COMPUTER" ;;
    esac
    return 1
  fi
  if [ "$(version_here)" != "$version" ]; then
    broken "the installer of Engine Room came to its end, and $version does not stand there" "read $(_short "$CACHE/installer.txt") on $COMPUTER"
    return 1
  fi
  # The installer that was cut off may have brought the version and not have come to the service, which then still runs the old one.
  if [ -n "$cut_off" ] && unit_there "$receiver"; then restart "$receiver"; fi
  rm -rf "$installing" "$removing" "$lacking"
  if [ -z "$stood" ]; then did "installed Engine Room $version"
  elif [ "$stood" = "$version" ]; then did "completed Engine Room $version by its own installer"
  else did "installed Engine Room $version in place of $stood"
  fi
}

lacks_files() {
  tar -tzf "$got/$archive" > "$WORK/files" || return 1
  while IFS= read -r one; do [ -e "$program/$version/$one" ] || return 0; done < "$WORK/files"
  return 1
}

# What a program says may name folders of this account. Behind a link its home has two names, and one may lie within the other,
# as on a Mac /var in /private/var.
with_tilde() {
  _HOME=$HOME _ITS=$(cd "$HOME" && pwd -P) awk 'BEGIN { n = 2; home[1] = ENVIRON["_HOME"]; home[2] = ENVIRON["_ITS"]
      if (length(home[2]) > length(home[1])) { home[1] = home[2]; home[2] = ENVIRON["_HOME"] } }
    { for (i = 1; i <= n; i++) while (home[i] != "" && (at = index($0, home[i]))) $0 = substr($0, 1, at - 1) "~" substr($0, at + length(home[i])); print }'
}

# Brings the file with the sums, which the card vouches for, then the archive for this computer, which that file vouches for.
# The installer comes out of the archive, and installs from here.
bring_release() {
  case $(uname -m) in
    x86_64) archive=engine-room-$archives-x64.tar.gz ;;
    aarch64 | arm64) archive=engine-room-$archives-arm64.tar.gz ;;
    *) waits "There is no Engine Room for the processor of $COMPUTER, $(uname -m). Take engine-room off its card"; return 1 ;;
  esac
  rm -rf "$got"
  mkdir -p "$got"
  curl -fsSL "$(release_at)/release" -o "$got/release" </dev/null || { did_not_come release; return 1; }
  is=$(_sum_of "$got/release")
  if [ "$is" != "$sum" ]; then
    _told "the sum of what came is \"$is\", and \"$sum\" was written down"
    broken "$(release_at)/release is not the file it should be" "leave it, and tell the person that this address gives out something else than the card says"
    return 1
  fi
  if [ "$(sed -n 's/^version //p' "$got/release")" != "$version" ]; then
    broken "the sum on the card belongs to Engine Room $(sed -n 's/^version //p' "$got/release"), and its version is $version" "write the two of one release"
    return 1
  fi
  is=$(sed -n "s/^\([0-9a-f]*\)  $archive\$/\1/p" "$got/release")
  if [ -z "$is" ]; then waits "Engine Room $version has no $archive, so it cannot stand on $COMPUTER"; return 1; fi
  curl -fsSL "$(release_at)/$archive" -o "$got/$archive" </dev/null || { did_not_come "$archive"; return 1; }
  if [ "$(_sum_of "$got/$archive")" != "$is" ]; then
    broken "$archive did not arrive whole" "loading-dock up $COMPUTER"
    return 1
  fi
  for one in "./$inside" "$inside"; do
    ! tar -xzf "$got/$archive" -C "$got" "$one" 2>/dev/null || break
  done
  [ -f "$got/$inside" ] || { broken "$archive holds no installer" "tell the person that Engine Room $version cannot be set up this way"; return 1; }
}

did_not_come() {
  rm -rf "$got"
  waits "$1 of Engine Room $version did not come to $COMPUTER from $(release_at). Is its network up? Then loading-dock up $COMPUTER"
}

stays_on() { _stays_on; }

restart() { systemctl --user restart "$1"; }

# --- whether it works --------------------------------------------------------------------------------------------------
# It looks and starts nothing. "lease status" would start a receiver.

check() {
  roles || return 0
  said_key=
  [ -z "$keeper$member" ] || keys_say
  if [ -x "$program/lease" ]; then engine_says; else broken "Engine Room does not stand there" "loading-dock up $COMPUTER"; fi
  [ -z "$keeper$member" ] || cards_say
  other_hooks | while IFS= read -r one; do
    waits "On $COMPUTER $(_short "$one") calls lease by itself, and the agent plugin does the same, so agents hear of it twice. Take that hook out, or stop the tool that lays it"
  done
}

# The line that makes the key of a computer, with the names to be put in place of KEEPER and COMPUTER. Agent.md has it too.
key_line() {
  sed "s/@NAME@/$(printf '%s' "$called" | sed "s/'/'\\\\''/g" | sed 's/[\\&/]/\\&/g')/g" <<'LINE'
ssh KEEPER 'cd ~/.oma/engine-room/config && if test -e "keys/@NAME@"; then echo "The queue has a key of @NAME@ already"; false; fi' && ssh COMPUTER 'cd ~/.oma/engine-room/config && umask 077 && if test -e key; then echo "@NAME@ has a key already" >&2; false; else head -c 32 /dev/urandom > key.new && cat key.new; fi' | ssh KEEPER 'cd ~/.oma/engine-room/config && umask 077 && mkdir -p keys && cat > "keys/.@NAME@" && if test $(wc -c < "keys/.@NAME@") -eq 32; then mv "keys/.@NAME@" "keys/@NAME@"; else rm -f "keys/.@NAME@"; false; fi' && ssh COMPUTER 'cd ~/.oma/engine-room/config && mv key.new key'
LINE
}

keys_say() {
  mine=$(key_file)
  said_key=yes
  if [ -n "$keeper" ]; then
    its=$CONFIG/keys/$called
    if [ ! -e "$mine" ] && [ ! -e "$its" ]; then broken "$COMPUTER has no key for its own queue" "loading-dock up $COMPUTER"; return 0; fi
    if [ ! -e "$its" ]; then
      broken "the key of $COMPUTER is there on one side only: $(_short "$mine") is there, and $(_short "$its") is not" "type on $COMPUTER: mkdir -p -m 700 $(_short "$CONFIG/keys") && cp -p $(_short "$mine") \"\$HOME${its#"$HOME"}\""
      return 0
    fi
    if [ ! -e "$mine" ]; then
      broken "the key of $COMPUTER is there on one side only: $(_short "$its") is there, and $(_short "$mine") is not" "type on $COMPUTER: cp -p \"\$HOME${its#"$HOME"}\" $(_short "$mine")"
      return 0
    fi
    if ! cmp -s "$mine" "$its"; then broken "$COMPUTER has two keys for its own queue that are not the same, $(_short "$mine") and $(_short "$its")" "ask the person which one may go, and copy the other one over it"; return 0; fi
  elif [ ! -e "$mine" ]; then
    broken "$COMPUTER has no key for the queue yet" "with the person's yes to let $COMPUTER into the queue, type this one line where you sit, with what you type after ssh in place of KEEPER, the computer that keeps the queue, and of COMPUTER, which is $COMPUTER. For the one where you sit write sh -c in place of ssh and its word. The key is not shown: $(key_line)"
    return 0
  fi
  if ! is_key "$mine"; then broken "$(_short "$mine") on $COMPUTER is no key: it has to be a file of 32 bytes" "ask the person whether it may go. Then delete it there and in config/keys of the computer that keeps the queue, and loading-dock check $COMPUTER prints the line for a new one"; return 0; fi
  case $(ls -ld "$mine") in
    -???------*) said_key= ;;
    *) broken "$(_short "$mine") on $COMPUTER is open to other accounts, and Engine Room does not take it" "type on $COMPUTER: chmod 600 $(_short "$mine")" ;;
  esac
}

engine_says() {
  # For some seconds after an installation its receiver is silent.
  tries=0
  while :; do
    ended=0
    ask_whole </dev/null > "$WORK/check.json" 2> "$WORK/check.txt" || ended=$?
    [ $ended != 0 ] && [ $tries -lt 7 ] && grep -q '"receiver-silent"' "$WORK/check.json" || break
    tries=$((tries + 1))
    sleep 3
  done
  [ $ended != 0 ] || return 0
  cat > "$WORK/check.awk" <<'AWK'
{ text = text $0 "\n" }
END {
  if (text == "" || !read_json(text, 1)) exit 1
  for (i = 1; i <= COUNT[1, "computers"]; i++) why[VALUE[1, "computers." i ".name"]] = VALUE[1, "computers." i ".why"]
  for (i = 1; i <= COUNT[1, "wrong"]; i++) { of = VALUE[1, "wrong." i ".of"]; if (of == "null") of = ""; print VALUE[1, "wrong." i ".code"] "\t" of "\t" why[of] }
}
AWK
  LC_ALL=C awk -f "$TOOLS/json.awk" -f "$WORK/check.awk" "$WORK/check.json" > "$WORK/check.wrong" 2>/dev/null || : > "$WORK/check.wrong"
  if [ ! -s "$WORK/check.wrong" ]; then
    is=$(cat "$WORK/check.txt" "$WORK/check.json" | grep . | head -n 1 | with_tilde)
    is=${is#Engine Room: }
    broken "lease check ended with $ended${is:+ and says: ${is%.}}" "loading-dock up $COMPUTER, and if that does not help, lease check there"
    return 0
  fi
  while IFS=$_tab read -r code of why; do wrong_with "$code" "$of" "$why"; done < "$WORK/check.wrong"
}

wrong_with() {
  mend="loading-dock up $COMPUTER"
  case $1 in
    not-installed | program-incomplete) broken "Engine Room does not stand there whole" "$mend" ;;
    receiver-service-*) broken "the service $receiver is ${1##*-}" "$mend" ;;
    queue-service-*) broken "the service $queue is ${1##*-}" "$mend" ;;
    receiver-silent) broken "the receiver of Engine Room does not answer" "$mend, and if that does not help, read the end of $(_short "$place/data/receiver.log") there" ;;
    receiver-cannot-begin) broken "the receiver of Engine Room cannot begin" "read the end of $(_short "$place/data/receiver.log") there" ;;
    receiver-other-version) broken "the receiver of Engine Room still runs another version" "wait until its jobs are over, then look again. If it stays so, restart $receiver there" ;;
    settings-wrong) broken "${2:-something} in $(_short "$settings") is wrong" "mend it on the card of $COMPUTER, or in that file when the card does not write it, then $mend" ;;
    key-absent | key-open-to-others | key-wrong | key-unread) [ -n "$said_key" ] || broken "Engine Room cannot use its key: $1" "look at $(_short "$(key_file)") on $COMPUTER" ;;
    key-refused) [ -n "$said_key" ] || broken "the key of $COMPUTER is there on one side only: the queue has none of it, or another one" "see in Agent.md of engine-room what to do with a key on one side only" ;;
    other-name) broken "the queue knows the key of $COMPUTER by another name than $called" "write that name under engine-room, as \"more\": [\"name=\\\"…\\\"\"]. It is the name of its file in config/keys of the computer that keeps the queue" ;;
    too-far-apart) broken "Engine Room on $COMPUTER and on the computer that keeps the queue are too far apart to understand each other" "bring both to one version, the one that keeps the queue first" ;;
    queue-silent)
      if [ -n "$keeper" ]; then broken "the queue on $COMPUTER does not answer" "$mend, and if that does not help, read the end of $(_short "$place/data/queue.log") there"
      # Without a key it never asks.
      elif [ -z "$said_key" ]; then waits "$COMPUTER does not reach the computer that keeps the queue, and goes on with a line of its own. Is that one on, and are both in the private network?"
      fi ;;
    keys-open-to-others) broken "$(_short "$CONFIG/keys") is open to other accounts, and Engine Room takes no key from it" "type on $COMPUTER: chmod 700 $(_short "$CONFIG") $(_short "$CONFIG/keys")" ;;
    computer-key-unusable) broken "the queue cannot use the key of ${2:-a computer}, in $(_short "$CONFIG/keys")${3:+: $3}" "it has to be a file of 32 bytes that only its owner can read, and no two may be the same. lease check there says which it is" ;;
    *) broken "Engine Room says $1${2:+ of $2}" "lease check on $COMPUTER says more" ;;
  esac
}

# The cards of the areas are the person's. As long as none says a word of it, no job leaves the computer where it was typed.
cards_say() {
  for one in "$HOME/.oma/areas"/*.json "$HOME/.config/areas"/*.json; do
    [ -f "$one" ] || continue
    [ -z "$(_get field "$one" heavy_on 2>/dev/null)" ] || return 0
    case $(_get field "$one" stays 2>/dev/null) in *'"*"'*) return 0 ;; esac
  done
  waits "No card of an area on $COMPUTER says on which computers its heavy commands may run, so each one typed there runs there, and the queue is of no use to it. Write into the card of the area \"heavy_on\", with the names of those computers, or [] when they shall stay"
}

# --- taking it off -----------------------------------------------------------------------------------------------------

off() {
  roles 2>/dev/null || :
  comes_back
  # What goes with a plugin would take the program of one that was not taken over.
  if by_hand; then
    waits "Engine Room was installed by hand on $COMPUTER. Take it off with its installer first"
    return 1
  fi
  if holds_files "$program" || [ -d "$removing" ]; then
    strange_units > "$WORK/units"
    if [ -s "$WORK/units" ]; then
      waits_as "another tool starts it by the service $(paste -s -d , - < "$WORK/units" | sed 's/,/, /g'). Stop that tool and take the service away first. Then loading-dock plan $COMPUTER, then loading-dock up $COMPUTER"
      return 1
    fi
    ! is_untouched || rm -rf "$removing"
    keeps_for_others || return 1
    if [ -d "$removing" ]; then rests_if_asked; else leaves_and_rests; fi || return 1
    remove_it || return 1
    rm -f "$ON/laid"
  fi
  record_back
  if holds_files "$place/data/record" || holds_files "$place/data/queue/record"; then did "kept the record of ended jobs in $(_short "$place/data")"; fi
  if [ -d "$CONFIG/keys" ] || [ -e "$CONFIG/key" ]; then did "kept its keys, and the settings that were not from the card, in $(_short "$CONFIG")"; fi
  # Its installer takes the cache away too.
  mkdir -p "$CACHE"
  undo
  # One that names no queue any more is no server, and Engine Room would refuse the file.
  if [ -n "$(said_here server)" ] && [ -z "$(said_here server.address)" ]; then
    if [ "$(said_here server | tr -d ' ')" = '{}' ]; then drop_server
    else did "left server in $(_short "$settings"), because Loading Dock did not write all of it. Its address is gone, and the installer of Engine Room refuses it so when it is typed by hand"
    fi
  fi
}

stays_as() { echo "  engine-room: Engine Room on $COMPUTER stays as it is: $1"; }

# For what only has to be waited for, or done by the person: all of it stays and works.
waits_as() { waits "Engine Room on $COMPUTER stays as it is: $1"; }

keeps_for_others() {
  door=$(queue_by_itself)
  if [ -n "$door" ]; then
    waits_as "a queue runs there at $door, and no service that names it runs, so nobody can tell what starts it. Find that and end it, if need be with the tool that laid it. Then loading-dock plan $COMPUTER, then loading-dock up $COMPUTER"
    return 1
  fi
  unit_there "$queue" || return 0
  names=$(ls "$place/config/keys" 2>/dev/null | grep -vxF "$(name_there)" | paste -s -d , - | sed 's/,/, /g')
  [ -n "$names" ] || return 0
  waits_as "it keeps the queue for $names. Take engine-room off those first. One that is gone for good leaves with lease leave \"<its name>\", typed on $COMPUTER. Then loading-dock plan $COMPUTER, then loading-dock up $COMPUTER"
  return 1
}

leaves_and_rests() {
  alone=yes
  if ! unit_there "$queue" && [ -n "$(said_here server.address)" ]; then
    alone=
    rests || return 1
    if ! leave; then stays_as "$why. Then loading-dock plan $COMPUTER, then loading-dock up $COMPUTER"; return 1; fi
    alone=yes
  fi
  rests
}

# Its installer has begun, and was let do so. When the program can still be asked, a job may have come since.
rests_if_asked() {
  "$program/lease" status --json </dev/null >/dev/null 2>&1 || return 0
  alone=yes
  rests
}

# Whether no job runs or waits. In the queue of another computer only those count that were typed here or run here.
rests() {
  if ! "$program/lease" status --json </dev/null > "$WORK/status.json" 2> "$WORK/status.txt"; then
    is=$(cat "$WORK/status.txt" "$WORK/status.json" | grep . | head -n 1 | sed 's/^lease: //' | with_tilde)
    stays_as "nobody can tell whether a job runs, because lease status fails${is:+ and says: ${is%.}}. Name engine-room on the card again, then loading-dock plan $COMPUTER and loading-dock up $COMPUTER, which mends it, then take it off"
    return 1
  fi
  cat > "$WORK/status.awk" <<'AWK'
{ text = text $0 "\n" }
END {
  if (!read_json(text, 1)) { print "unread"; exit }
  who = ENVIRON["_WHO"]
  for (i = 1; i <= PATHS[1]; i++) {
    path = PATH_AT[1, i]
    if (path ~ /^(groups\.[0-9]+\.runs|rented\.runs|waiting)\.[0-9]+\.number$/) {
      sub(/number$/, "", path)
      if (who == "" || VALUE[1, path "on"] == who || VALUE[1, path "typed_on"] == who) n++
    }
    else if (who == "" && path ~ /^(groups\.[0-9]+\.hidden\.jobs|rented\.hidden\.jobs|waiting_hidden)$/) n += VALUE[1, path]
  }
  # What was typed here and is not in the queue yet stands only in this list.
  print (COUNT[1, "own"] > n ? COUNT[1, "own"] : n) + 0
}
AWK
  who=
  [ -n "$alone" ] || who=$(name_there)
  open=$(_WHO=$who LC_ALL=C awk -f "$TOOLS/json.awk" -f "$WORK/status.awk" "$WORK/status.json") || open=unread
  case $open in
    0) return 0 ;;
    1) waits_as "a job runs or waits there. When it is over, loading-dock plan $COMPUTER, then loading-dock up $COMPUTER takes it off" ;;
    unread) stays_as "lease status says something that nobody here can read, so a job may run there" ;;
    *) waits_as "$open jobs run or wait there. When they are over, loading-dock plan $COMPUTER, then loading-dock up $COMPUTER takes it off" ;;
  esac
  return 1
}

remove_it() {
  [ -d "$removing" ] || begin_removing || return 1
  record_aside || { stays_as "there is no room to keep its record"; return 1; }
  how=$remove
  if [ -f "$removing/queue" ] && ! unit_there "$queue"; then how=$remove_on; fi
  ended=0
  remove_with "$removing/install" $how </dev/null > "$WORK/engine-room.off" 2>&1 || ended=$?
  if [ $ended != 0 ]; then
    record_back
    why=$(sed -n 's/^Engine Room: //p' "$WORK/engine-room.off" | tail -n 1)
    [ -n "$why" ] || why=$(grep . "$WORK/engine-room.off" | tail -n 1)
    why=$(printf '%s\n' "$why" | with_tilde)
    # Then it has changed nothing, and a job may run by the next time.
    ! is_untouched || rm -rf "$removing"
    stays_as "${why:-its installer ended with $ended and said nothing}"
    return 1
  fi
  # The agent programs need the folder of the marketplace once more.
  mkdir -p "$program"
  [ ! -d "$removing/marketplace" ] || cp -R "$removing/marketplace" "$PROGRAM"
  did "took Engine Room away with its own installer"
  [ ! -f "$removing/queue" ] || did "the queue went with it, and with it the limits of renting and the key of the renting service, when there were any"
}

# Whether the note lies there, and nothing is taken away yet. Its installer takes the services first, and then the program.
is_untouched() {
  [ -d "$removing" ] || return 1
  while read -r one is; do
    unit_there "$one" || return 1
    # It shuts a service off a moment before it takes the file.
    case " $(_service_state "$one") " in *" ${is%% *} "*) ;; *) return 1 ;; esac
  done < "$removing/services"
  while IFS= read -r one; do [ -e "$program/$one" ] || [ -L "$program/$one" ] || return 1; done < "$removing/files"
}

# What is needed when the program is gone already. It has its name only when it is whole.
begin_removing() {
  with=$program/current/$inside
  if [ ! -f "$with" ]; then
    if [ -z "$version" ] || [ -z "$sum" ] || ! bring_release; then stays_as "its installer, which takes it off, is not there"; return 1; fi
    with=$got/$inside
  fi
  rm -rf "$removing.new"
  mkdir -p "$removing.new" && cp "$with" "$removing.new/install" || return 1
  [ ! -d "$PROGRAM" ] || cp -R "$PROGRAM" "$removing.new/marketplace" || return 1
  ! unit_there "$queue" || : > "$removing.new/queue"
  for one in "$receiver" "$queue"; do ! unit_there "$one" || echo "$one $(_service_state "$one")"; done > "$removing.new/services" || return 1
  (cd "$program" && find . ! -type d) > "$removing.new/files" || return 1
  mv "$removing.new" "$removing"
}

# Its installer deletes the record of ended jobs, so a copy waits beside it.
record_aside() {
  record_back
  rm -rf "$record_kept.new"
  mkdir -p "$record_kept.new" || return 1
  [ ! -d "$place/data/record" ] || cp -pR "$place/data/record" "$record_kept.new/own" || return 1
  [ ! -d "$place/data/queue/record" ] || cp -pR "$place/data/queue/record" "$record_kept.new/queue" || return 1
  mv "$record_kept.new" "$record_kept"
}

# After a cut some of it may still lie in its place, and only what is missing there comes back.
record_back() {
  [ -d "$record_kept" ] || return 0
  back_into own "$place/data/record" && back_into queue "$place/data/queue/record" && rm -rf "$record_kept"
}

back_into() {
  [ -d "$record_kept/$1" ] || return 0
  (cd "$record_kept/$1" && find . -type f) | while IFS= read -r one; do
    [ ! -e "$2/$one" ] || continue
    mkdir -p "$(dirname "$2/$one")" && mv "$record_kept/$1/$one" "$2/$one" || exit 1
  done
}
