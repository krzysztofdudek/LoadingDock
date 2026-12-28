# disablesleep is never asked for: it holds on battery too, also in a closed bag.
check() {
  if pmset -g 2>/dev/null | grep -q 'SleepDisabled[[:space:]]*1'; then
    waits "$COMPUTER never sleeps, also on battery in a bag. Type on it: sudo pmset -a disablesleep 0"
  fi
  minutes=$(pmset -g custom 2>/dev/null | awk '/^[^ \t]/ { ac = /^AC Power:/ } ac && $1 == "sleep" { print $2 }')
  case $minutes in
    '' | 0) ;;
    *) waits "Type on $COMPUTER: sudo pmset -c sleep 0" ;;
  esac
}
