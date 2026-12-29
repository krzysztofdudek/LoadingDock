. "$PLUGIN/linux.sh"

stays_on() {
  launchctl print "gui/$(id -u)" >/dev/null 2>&1 && return 0
  waits "Sign in at the screen of $COMPUTER. A Mac starts Records Room only for somebody who is signed in there"
  return 1
}
