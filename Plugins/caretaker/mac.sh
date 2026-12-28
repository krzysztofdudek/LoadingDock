. "$PLUGIN/linux.sh"

# Without somebody at the screen nothing can be started there, and /usr/bin/python3 alone only opens a window.
have() {
  case $1.$(command -v "$1") in
    python3./usr/bin/*) xcode-select -p >/dev/null 2>&1 ;;
    *) command -v "$1" >/dev/null 2>&1 ;;
  esac
}

stays_on() {
  launchctl print "gui/$(id -u)" >/dev/null 2>&1 && return 0
  waits "Sign in at the screen of $COMPUTER. A Mac starts Caretaker only for somebody who is signed in there"
  return 1
}

restart() { launchctl kickstart -k "gui/$(id -u)/dev.oma.caretaker"; }
runs() { launchctl print "gui/$(id -u)/dev.oma.caretaker" 2>/dev/null | grep -q 'state = running'; }
