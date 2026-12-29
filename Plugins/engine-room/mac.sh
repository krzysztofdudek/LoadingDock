. "$PLUGIN/linux.sh"
units=$HOME/Library/LaunchAgents
kind=plist
archives=macos

# Its installer starts nothing on a Mac where nobody is signed in at the screen.
stays_on() {
  launchctl print "gui/$(id -u)" >/dev/null 2>&1 && return 0
  waits "Sign in at the screen of $COMPUTER. A Mac starts Engine Room only for somebody who is signed in there"
  return 1
}

restart() { launchctl kickstart -k "gui/$(id -u)/$1"; }
