. "$PLUGIN/linux.sh"
unit=dev.oma.caretaker
unit_file=$HOME/Library/LaunchAgents/$unit.plist
unit_word=PLIST

# Without somebody at the screen nothing can be started there, and /usr/bin/python3 alone only opens a window.
works() {
  case $(command -v "$1") in
    /usr/bin/*) xcode-select -p >/dev/null 2>&1 ;;
    *) have "$1" ;;
  esac
}

restart() { launchctl kickstart -k "gui/$(id -u)/$unit"; }
