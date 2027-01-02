# Caretaker installs itself into ~/.oma/caretaker/program, so what is brought lies elsewhere.
PROGRAM=$CACHE/source
from=https://github.com/krzysztofdudek/Caretaker
# Its own command, which the one in ~/.oma/bin calls. One installed by hand has it elsewhere, and there it stays.
own=$PLACE/cache/bin/caretaker
stamp=$PLACE/cache/installed
settings=$CONFIG/settings.json
unit=caretaker
unit_file=${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user/caretaker.service
unit_word=UNIT

withdraw() {
  made door > /dev/null || return 0
  who_may_ask
  if [ -z "$for" ]; then close_doors "the port closed, because no other computer may ask any more"
  elif [ -n "$shut" ]; then close_doors "the port closed, because nobody can ask for now"
  elif ! made door "$door" || fewer; then close_doors "the port closed first, because not everybody may still ask all that they could"
  fi
}

up() {
  who_may_ask
  less=
  ! fewer || less=yes
  if ! works python3; then
    waits "Install Python 3 on $COMPUTER, with which Caretaker reads the disk"
    return 1
  fi
  stood=$(installed_at)
  installed=${stood:-$own}
  settings_text > "$CACHE/settings.json" || return 1
  add_more "$CACHE/settings.json" || return 1
  # The person's yes to tidying. Nothing here writes it.
  knows "$PLACE/config/tidy.json"
  # Nor the yes to the guard, which the person types as `caretaker guard on`.
  knows "$PLACE/config/guard.json"
  stays_on Caretaker || return 1
  fetch "$from" "$version"
  wanted=$(at_commit)
  now_at=$(cat "$stamp" 2>/dev/null) || now_at=
  if by_hand && ! is_ours; then take_in || return 1
  # Without a note its own install was cut off, and runs again.
  elif by_hand && [ -n "$now_at" ]; then
    own_since "$now_at" Caretaker src package.json || return 1
    now_at=${own_at:-$wanted}
    [ -n "$LOOK" ] || echo "$now_at" > "$stamp"
  fi
  # A file that the person changed stays, and Caretaker goes on with it.
  kept=yes
  lay_settings || kept=no
  # Caretaker puts a script of its guard that no shell can read aside, and only its install lays it anew.
  damaged=
  [ ! -f "$PLACE/guard/shell.sh.damaged" ] || [ -f "$PLACE/guard/shell.sh" ] || damaged=yes
  other=
  ! names_other_node "$installed" "$unit_file" || other=yes
  if [ "$now_at" != "$wanted" ] || [ -n "$damaged" ] || [ -n "$other" ] || [ ! -x "$installed" ] || ! runs "$unit"; then
    comes="Caretaker and its service, by its own install"
    [ -z "$stood" ] || comes="Caretaker at $(seven "$wanted") in place of the one at $(seven "${now_at:-an unknown version}"), by its own install, which starts its service again"
    [ -z "$other" ] || [ "$now_at" != "$wanted" ] ||
      comes="a new start of Caretaker on the node of Loading Dock, by its own install, because it starts another Node. It measures nothing meanwhile, and a tidying under way is cut off"
    act "$comes" install_it || return 1
  fi
  launcher caretaker sh "$installed"
  EARLIER=yes
  agent_plugin caretaker
  # With settings.json as the person changed it somebody may still ask what they no longer may, and then the port stays closed.
  if [ -n "$door" ] && [ -n "$for" ] && [ -z "$shut" ] && { [ -n "$LOOK" ] || ! fewer; }; then
    # One that runs on holds the former list for up to a minute.
    { [ -z "$less" ] && answers; } || act "a new start of Caretaker, which opens its door" anew
    door "$door" "http://127.0.0.1:$door"
  fi
  [ $kept = yes ] && [ -z "$shut" ]
}

seven() { case $1 in *' '*) echo "$1" ;; *) printf '%.7s' "$1" ;; esac; }

install_it() {
  rm -f "$stamp"
  if ! sh "$PROGRAM/install/up" "$(dirname "$installed")" </dev/null > "$CACHE/install.txt" 2>&1; then
    why=$(grep '^settings\.json: ' "$CACHE/install.txt" | head -n 1)
    broken "Caretaker did not install: ${why:-$(grep . "$CACHE/install.txt" | tail -n 1)}" "read $(short "$CACHE/install.txt") on $COMPUTER, then loading-dock up $COMPUTER"
    return 1
  fi
  echo "$wanted" > "$stamp"
  did "installed Caretaker and started it"
}

# --- one that its own install/up put here by hand ---------------------------------------------------------------------
# It stays where it stands, with its command and its service, and is renewed and taken off by its own install.

installed_at() { sed -n 's/^made by Caretaker: //p' "$PLACE/program/.caretaker" 2>/dev/null || :; }

by_hand() { stood=$(installed_at); [ -n "$stood" ] && [ "$stood" != "$own" ]; }

is_ours() { made file "$PLACE/program"; }

take_in() {
  knows "$PLACE/program/.caretaker"
  knows "$PLACE/cache"
  own_program Caretaker src package.json || return 1
  now_at=${own_at:-$wanted}
  own_command "$stood" "made by Caretaker" || return 1
  own_service "$unit" "$unit_file" "$unit_word" || return 1
  [ -n "$LOOK" ] || echo "$now_at" > "$stamp"
  [ -z "$own_at" ] || stands file "$(short "$PLACE/program")"
}

# The settings of one installed by hand stay as they are written. They count as the same when each says what the card says.
lay_settings() {
  if ! by_hand || [ ! -e "$settings" ] || made file "$settings"; then
    lay "$CACHE/settings.json" "$settings"
    return
  fi
  knows "$settings"
  # shellcheck disable=SC1010
  set -- then=null "$(card then)" machines={} "$(card machines)" host=null "$(card host)" \
    look_at={} "$(as_there look_at)" 'container_label="caretaker.conversation"' "$(card container_label)" door=null "$(door_there)"
  # Without a name it is the computer's own.
  [ -z "$(value_of "$settings" name)" ] || set -- name "$(card name)" "$@"
  [ "$agents" = all ] || set -- "$@" tell.agent "$(as_there tell.agent)"
  [ -z "$tidy_copies_in" ] || set -- "$@" tidy.copies_in "$(as_there tidy.copies_in)"
  while IFS= read -r one; do
    [ -z "$one" ] || set -- "$@" "${one%%=*}" "$(as_there "${one%%=*}")"
  done <<END
$more
END
  fields "$settings" "$@"
}

card() { value_of "$CACHE/settings.json" "$1"; }

# Its own text where that holds the same entries in another order.
as_there() {
  theirs=$(value_of "$settings" "$1") || theirs=
  if [ -n "$theirs" ] && [ "$(entries "$theirs")" = "$(entries "$(card "$1")")" ]; then printf '%s' "$theirs"; else card "$1"; fi
}

entries() { plain "$1" | tr -d '[]{}' | tr ',' '\n' | sort; }

door_there() {
  theirs=$(value_of "$settings" door) || theirs=
  case $theirs in
    '{'*)
      if [ -n "$door" ] && [ "$(value_of "$settings" door.port)" = "$door" ] && [ "$(as_there door.for)" = "$(value_of "$settings" door.for)" ]; then
        names=$(value_of "$settings" door.names)
        if [ "${names:-false}" = "$door_names" ]; then printf '%s' "$theirs"; return; fi
      fi ;;
  esac
  card door
}

# Whether somebody may ask by settings.json who may not by the card, or is told more than the card says.
fewer() {
  if [ "$door_names" != true ] && [ "$(value_of "$settings" door.names 2>/dev/null)" = true ]; then return 0; fi
  theirs=$(value_of "$settings" door.for 2>/dev/null) || theirs=
  entries "$allowed" > "$CACHE/for"
  entries "$theirs" | grep . | grep -qvxFf "$CACHE/for"
}

answers() { curl -fs -o /dev/null "http://127.0.0.1:$door/now"; }

# The service reads its settings once a minute, and a look right after "up" would find no door yet.
anew() {
  restart
  tries=0
  until answers || [ $tries = 15 ]; do sleep 1; tries=$((tries + 1)); done
}

# Sets allowed to the addresses that may ask, as a list of JSON, and shut when nobody can look them up: then no
# port is opened.
who_may_ask() {
  shut=
  allowed="[]"
  # With nobody named only programs of this computer may ask, and no port is opened to the network.
  if [ -z "$door" ] || [ -z "$for" ]; then return 0; fi
  if ! in_network; then
    # Nobody can look the names up, so the addresses from before hold, but only for the same names.
    before=$(value_of "$settings" door.for) || before=
    if [ -n "$before" ] && [ "$(was for)" = "$for" ]; then allowed=$before
    else
      waits "Caretaker on $COMPUTER opens no port for now: $COMPUTER is not in the private network, so nobody can look up who the computers in the setting for are. Once it is, loading-dock up $COMPUTER"
      shut=yes
    fi
  elif said=$(addresses); then
    allowed="[$(printf '%s\n' "$said" | sed 's/.*/"&"/' | paste -s -d , - | sed 's/,/, /g')]"
  else
    waits "$said"
    shut=yes
  fi
}

# The addresses of the devices in the setting for, one on each line. Fails with what the person has to hear.
addresses() {
  addresses_of caretaker for "$for"
}

works() { have "$1"; }

restart() { systemctl --user restart "$unit"; }

settings_text() {
  case $then in
    '') next=null ;;
    elsewhere) next='"elsewhere"' ;;
    thread:?*) next="{ \"thread\": $(quoted "${then#thread:}") }" ;;
    command:?*) next="{ \"command\": $(quoted "${then#command:}") }" ;;
    *) waits "The setting then of caretaker is \"$then\". It is nothing, thread:<title>, command:<a command> or elsewhere"; return 1 ;;
  esac
  case $door in
    '') opened=null ;;
    *) opened="{ \"port\": $door, \"names\": $door_names, \"for\": $allowed }" ;;
  esac
  [ -z "$shut" ] || opened=null
  inside=$(pairs machines "$machines" three) || { waits "$inside"; return 1; }
  asked=$(pairs look_at "$look_at" two) || { waits "$asked"; return 1; }
  if [ -n "$host" ]; then above=$(quoted "$host"); else above=null; fi
  told=
  if [ "$agents" != all ]; then
    between=
    for one in $agents; do
      # Caretaker's own names. It knows Grok Build by its former one.
      case $one in claude-code) one=claude ;; grok) one=cursor ;; esac
      told="$told$between\"$one\""
      between=', '
    done
    told="
  \"tell\": { \"agent\": [$told] },"
  fi
  copies= between=
  while IFS= read -r one; do
    [ -n "$one" ] || continue
    copies="$copies$between$(quoted "$one")"
    between=', '
  done <<END
$tidy_copies_in
END
  [ -z "$copies" ] || told="$told
  \"tidy\": { \"copies_in\": [$copies] },"
  cat <<END
{
  "name": $(quoted "$COMPUTER"),$told
  "then": $next,
  "machines": {$inside},
  "host": $above,
  "look_at": {$asked},
  "door": $opened,
  "container_label": $(quoted "$container_label")
}
END
}

# The further settings, each <key>=<value in JSON>, into the file $1. A key that is written from the card already is refused.
add_more() {
  further=
  while IFS= read -r one; do
    [ -n "$one" ] || continue
    key=${one%%=*} value=${one#*=}
    [ "$key" != "$one" ] || key=
    printf '{"x": %s}\n' "$value" > "$CACHE/value"
    got=$(value_of "$CACHE/value" x 2>/dev/null) || got=
    case $key in '' | .* | *. | *..* | *[!A-Za-z0-9_.-]*) got= ;; esac
    if [ -z "$got" ] || [ "$(plain "$got")" != "$(plain "$value")" ]; then
      waits "The setting more of caretaker has \"$one\", which is not <key>=<value in JSON>"
      return 1
    fi
    # shellcheck disable=SC1010
    for ours in name then machines host look_at door container_label tell.agent tidy.copies_in; do
      case $key. in "$ours".*) taken=yes ;; *) taken= ;; esac
      case $ours. in "$key".*) taken=yes ;; esac
      [ -z "$taken" ] || { waits "The setting more of caretaker has \"$one\", and $ours is written from the card already$(by_setting "$ours"). Take it out of more$(single "$key" "$ours")"; return 1; }
    done
    for ours in $further; do
      case $key. in "$ours".*) taken=yes ;; *) taken= ;; esac
      case $ours. in "$key".*) taken=yes ;; esac
      [ -z "$taken" ] || { waits "The setting more of caretaker has $ours and $key, which set the same thing. Write only one of them"; return 1; }
    done
    further="$further $key"
    fields "$1" "$key" "$value" || return 1
  done <<END
$more
END
}

by_setting() {
  case $1 in
    tell.agent) echo ", by the setting agents" ;;
    tidy.copies_in) echo ", by the setting tidy_copies_in" ;;
  esac
}

# A whole object would write over the one key in it that comes from the card.
single() { case $2 in "$1".*) echo ", and write each other key of $1 by itself, as $1.<key>=<value in JSON>" ;; esac; }

# The entries of a list, <name>=<address> or <name>=<address>=<program>, as the inside of a JSON object. Prints why not.
pairs() {
  between=
  while IFS= read -r one; do
    [ -n "$one" ] || continue
    name=${one%%=*} rest=${one#*=}
    case $3.$one in
      two.?*=?*) entry="$(quoted "$rest")" ;;
      three.?*=?*=?*) entry="{ \"address\": $(quoted "${rest%=*}"), \"program\": $(quoted "${rest##*=}") }" ;;
      *) echo "The setting $1 of caretaker has \"$one\", which is not of its form"; return 1 ;;
    esac
    printf '%s %s: %s' "$between" "$(quoted "$name")" "$entry"
    between=,
  done <<END
$2
END
}

check() {
  if [ -n "$door" ] && [ -n "$for" ] && in_network; then
    if ! said=$(addresses); then waits "$said"
    elif [ "$(printf '%s\n' "$said" | sed 's/.*/"&"/' | sort)" != "$(entries "$(value_of "$settings" door.for)")" ]; then
      broken "a computer of the setting for has another address in the private network now" "loading-dock up $COMPUTER"
    fi
  fi
  # It says what does not work, one sentence a line.
  if said=$("$HOME/.oma/bin/caretaker" check 2>&1); then
    printf '%s\n' "$said" | while IFS= read -r why; do
      case $why in 'Since '*' an agent may end one thing that is not its own, '*) page_of_a_yes ;; esac
    done
    return 0
  fi
  printf '%s\n' "${said:-caretaker check failed and said nothing}" | while IFS= read -r why; do
    # shellcheck disable=SC1112
    case $why in
      'Nobody can be told'* | 'Nobody can ask for /state'* | *'has not been reached'* | *'no computer asked for it'*) waits "On $COMPUTER: $why" ;;
      'Docker is set to start with this computer, and does not run'*) waits "On $COMPUTER: ${why%.}. Type there: sudo systemctl start docker, or for a Docker of your own user: systemctl --user start docker" ;;
      'Since '*' an agent may end one thing that is not its own, '*) page_of_a_yes ;;
      # What it says behind the troubles, and also when all works.
      'The guard’s shell.sh was damaged'*) broken "$why" "loading-dock up $COMPUTER" ;;
      '' | 'Whether the guard '* | 'Switched off: '* | 'That is over its limit '* | 'The door answers no other computer: '* | *' does not answer at '* | *' has not answered once since '* | *': no computer has asked for it since '* | 'What the host has left '* | 'Notes cannot reach '* | 'What '*' takes is not shown as its own: '*) ;;
      *) broken "$why" "\`caretaker check\` on $COMPUTER says more" ;;
    esac
  done
}

# One that the card does not name may be the work of an agent, so the person hears of it.
page_of_a_yes() {
  while IFS= read -r one; do
    case $one in guard.once=* | guard=*'"once"'*) return 0 ;; esac
  done <<END
$more
END
  waits "On $COMPUTER: $why"
}

off() {
  # Loading Dock takes the program and the settings of a plugin that goes. Of one that it did not take over it takes neither.
  if by_hand && ! is_ours; then
    waits "Caretaker was installed by hand on $COMPUTER. Take it off with its install/off first"
    return 1
  fi
  # Its own install takes off what it made, and what Caretaker measured stays. It goes first: while a job runs through
  # Caretaker it refuses and changes nothing, and then nothing here may change either.
  stopped= held=
  # Before its install/off, which takes the rules away.
  ! guard_held || held=yes
  if [ -n "$(installed_at)" ] || guard_left; then
    fetch "$from" "$version"
    # Outside the cache, which its install/off removes.
    if ! sh "$PROGRAM/install/off" </dev/null > "$WORK/caretaker.off" 2>&1 && ! all_but_the_lines; then
      stays
      return 1
    fi
    guard_says
    stopped=yes
    # Its install/off takes the cache, and what comes off below needs the copy of the repository.
    mkdir -p "$CACHE"
    fetch "$from" "$version"
  fi
  undo
  # The yes to the guard goes with it: a later install starts without one.
  rm -f "$CONFIG/guard.json" "$PLACE/data/guard/rules"
  # What its install/off leaves of the guard only passes commands on, for shells that still find it first. Where no shell
  # ever ran the guard, there is none.
  if [ -f "$PLACE/guard/off" ]; then
    if [ -z "$held" ]; then rm -rf "${PLACE:?}/guard"
    else did "kept $(short "$PLACE/guard") for the shells that are open, where it only passes commands on. It can go once $COMPUTER has started anew"
    fi
  fi
  # What is left is not from here, and the folder goes.
  if [ -f "$settings" ] && [ "$(tr -d ' \t\r\n' < "$settings")" != "{}" ]; then
    mkdir -p "$DATA"
    mv "$settings" "$DATA/settings.json"
    did "kept in $(short "$DATA/settings.json") what else stood in settings.json"
  fi
  if [ -f "$CONFIG/tidy.json" ]; then
    mkdir -p "$DATA"
    mv "$CONFIG/tidy.json" "$DATA/tidy.json"
    did "kept in $(short "$DATA/tidy.json") what you had said yes to tidying"
  fi
  [ -z "$stopped" ] || did "stopped Caretaker and took its program away"
}

# The guard stands and its install/off has not been through it, whatever became of the program.
guard_left() { [ -d "$PLACE/guard" ] && [ ! -f "$PLACE/guard/off" ]; }

guard_held() { [ -e "$PLACE/data/guard/rules" ] || [ -n "$(ls "$PLACE/data/guard/seen" 2>/dev/null)" ]; }

# Its install/off also ends with 1 when all is off and only the script for the start files could not run.
all_but_the_lines() {
  [ -z "$(installed_at)" ] && ! guard_left && grep -q "^The guard's start-files.sh could not run" "$WORK/caretaker.off"
}

# What its install/off says of the guard's lines that are left to the person, each in one line.
guard_says() {
  while IFS= read -r said; do
    case $said in
      *' is a link, so it was not changed. '*) left_lines "${said%% so it was not changed.*} so it was not changed" ;;
      *' could not be written. These lines have to be taken out of it by hand:') left_lines "${said%% These lines have to be*}" ;;
      "The guard's "*) did "$said" ;;
    esac
  done < "$WORK/caretaker.off"
}

left_lines() {
  did "${1%.}. Take the guard's 3 lines, from \"# >>> caretaker guard >>>\" to \"# <<< caretaker guard <<<\", out of it yourself"
}

stays() {
  jobs=$(sed -n 's/.*install\/off again:\(.*\)\. Nothing was changed\.$/\1/p' "$WORK/caretaker.off")
  if [ -n "$jobs" ]; then
    waits "Caretaker on $COMPUTER stays as it runs, because it names jobs that run through it: take \`caretaker run\` out of these, then loading-dock plan $COMPUTER, then loading-dock up $COMPUTER:$jobs"
  else echo "  caretaker: the install/off of Caretaker failed on $COMPUTER: $(grep . "$WORK/caretaker.off" | tail -n 1)"
  fi
}
