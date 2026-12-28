# Caretaker installs itself into ~/.oma/caretaker/program, so what is brought lies elsewhere.
PROGRAM=$CACHE/source
# Its own command, which the one in ~/.oma/bin calls.
installed=$CACHE/bin/caretaker
unit=caretaker

up() {
  if ! have python3; then
    waits "Install Python 3 on $COMPUTER, with which Caretaker reads the disk"
    return 1
  fi
  by_hand || return 1
  settings_text > "$CACHE/settings.json" || return 1
  # A file that the person changed stays, and Caretaker goes on with it.
  kept=yes
  lay "$CACHE/settings.json" "$CONFIG/settings.json" || kept=no
  stays_on || return 1
  fetch https://github.com/krzysztofdudek/Caretaker "$version"
  wanted=$(git -C "$PROGRAM" rev-parse HEAD)
  if [ "$(cat "$CACHE/installed" 2>/dev/null)" != "$wanted" ] || [ ! -x "$installed" ] || ! runs; then
    rm -f "$CACHE/installed"
    if ! sh "$PROGRAM/install/up" "$CACHE/bin" </dev/null > "$CACHE/install.txt" 2>&1; then
      broken "Caretaker did not install: $(grep . "$CACHE/install.txt" | tail -n 1)" "read $(_short "$CACHE/install.txt") on $COMPUTER, then loading-dock up $COMPUTER"
      return 1
    fi
    echo "$wanted" > "$CACHE/installed"
    did "installed Caretaker and started it"
  fi
  launcher caretaker sh "$installed"
  agent_plugin caretaker
  if [ -n "$door" ]; then
    answers || anew
    door "$door" "http://127.0.0.1:$door"
  fi
  [ $kept = yes ]
}

answers() { curl -fs -o /dev/null "http://127.0.0.1:$door/now"; }

# The service reads its settings once a minute, and a look right after "up" would find no door yet.
anew() {
  restart
  tries=0
  until answers || [ $tries = 15 ]; do sleep 1; tries=$((tries + 1)); done
}

# One that somebody installed by hand has its command elsewhere, and stays as it is.
by_hand() {
  theirs=$(sed -n 's/^made by Caretaker: //p' "$HOME/.oma/caretaker/program/.caretaker" 2>/dev/null)
  [ -z "$theirs" ] || [ "$theirs" = "$installed" ] && return 0
  waits "On $COMPUTER Caretaker is installed already, with its command at $(_short "$theirs"), and Loading Dock did not install it. Take it off with its install/off, when this one may stand in its place"
  return 1
}

# Without lingering the service ends when the person signs out.
stays_on() {
  [ "$(loginctl show-user "$(id -un)" -p Linger --value 2>/dev/null)" = yes ] ||
    loginctl enable-linger 2>/dev/null || waits "Type on $COMPUTER: sudo loginctl enable-linger $(id -un)"
}

runs() { systemctl --user is-active -q "$unit"; }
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
    *[!0-9]*) waits "The setting door of caretaker is a port, and \"$door\" is none"; return 1 ;;
    *) opened="{ \"port\": $door, \"names\": $door_names }" ;;
  esac
  case $door_names in true | false) ;; *) waits "The setting door_names of caretaker is true or false"; return 1 ;; esac
  inside=$(pairs machines "$machines" three) || { waits "$inside"; return 1; }
  asked=$(pairs look_at "$look_at" two) || { waits "$asked"; return 1; }
  if [ -n "$host" ]; then above=$(quoted "$host"); else above=null; fi
  cat <<END
{
  "name": $(quoted "$COMPUTER"),
  "then": $next,
  "machines": {$inside},
  "host": $above,
  "look_at": {$asked},
  "door": $opened,
  "container_label": $(quoted "$container_label")
}
END
}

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
  # It says what does not work, one sentence a line.
  if said=$("$HOME/.oma/bin/caretaker" check 2>&1); then return 0; fi
  why=$(printf '%s\n' "$said" | head -n 1)
  case $why in
    'Nobody can be told'* | *'has not been reached'* | *'no computer asked for it'*) waits "On $COMPUTER: $why" ;;
    *) broken "$why" "\`caretaker check\` on $COMPUTER says more" ;;
  esac
}

off() {
  # Loading Dock takes the program and the settings of a plugin that goes. Of one installed by hand it takes neither.
  if ! by_hand 2>/dev/null; then
    echo "  caretaker: Caretaker was installed by hand on $COMPUTER. Take it off with its install/off first"
    return 1
  fi
  undo
  # What is left is not from here, and the folder goes.
  if [ -f "$CONFIG/settings.json" ]; then
    mkdir -p "$DATA"
    mv "$CONFIG/settings.json" "$DATA/settings.json"
    did "kept settings.json, which somebody else wrote, in $(_short "$DATA")"
  fi
  # Only what was installed from here is taken off. Its settings go with the plugin, and what it measured stays.
  [ "$(sed -n 's/^made by Caretaker: //p' "$HOME/.oma/caretaker/program/.caretaker" 2>/dev/null)" = "$installed" ] || return 0
  fetch https://github.com/krzysztofdudek/Caretaker "$version"
  sh "$PROGRAM/install/off" </dev/null >/dev/null
  did "stopped Caretaker and took its program away"
}
