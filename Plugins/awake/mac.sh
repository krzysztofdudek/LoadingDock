# Where lid.sh puts the copy that runs as root.
_copy="${AWAKE_ROOT:-}/Library/Application Support/loading-dock/awake/awake"

# The minutes of idle sleep on a Mac charger, as pmset says them.
_minutes() {
  pmset -g custom 2>/dev/null | awk '/^[^ \t]/ { ac = /^AC Power:/ } ac && $1 == "sleep" { print $2 }'
}

# What stood there before the person typed the line for a desktop, for "off".
up() {
  [ -z "$(ioreg -r -k AppleClamshellState -d 1 2>/dev/null)" ] || return 0
  case $(_minutes) in
    '' | 0) ;;
    *) act "a note of the minutes after which this Mac sleeps on its charger now" note_minutes ;;
  esac
}

note_minutes() { _minutes > "$CONFIG/sleep"; }

# A laptop has a lid, and only its own program as root keeps it awake closed. disablesleep by hand is never asked for:
# it holds on battery too, also in a closed bag.
check() {
  if [ -n "$(ioreg -r -k AppleClamshellState -d 1 2>/dev/null)" ]; then
    cmp -s "$PLUGIN/lid.sh" "$_copy" && launchctl print system/awake 2>/dev/null | grep -q 'state = running' &&
      launchctl print system/awake-guard >/dev/null 2>&1 ||
      waits "Type on $COMPUTER: sudo sh '$PLUGIN/lid.sh' on   (it then stays awake on its charger with the lid closed; do not put it into a bag while it is plugged in)"
    return 0
  fi
  if pmset -g 2>/dev/null | grep -q 'SleepDisabled[[:space:]]*1'; then
    waits "$COMPUTER never sleeps, also on battery in a bag. Type on it: sudo pmset -a disablesleep 0"
  fi
  case $(_minutes) in
    '' | 0) ;;
    *) waits "Type on $COMPUTER: sudo pmset -c sleep 0" ;;
  esac
}

off() {
  [ ! -f "$_copy" ] || did "the program for the closed lid stays until you type on $COMPUTER: sudo sh '$_copy' off"
  [ ! -f "$CONFIG/sleep" ] || [ "$(_minutes)" != 0 ] ||
    did "the idle Mac still does not sleep on its charger. To undo that, type on $COMPUTER: sudo pmset -c sleep $(cat "$CONFIG/sleep")"
  undo
}
