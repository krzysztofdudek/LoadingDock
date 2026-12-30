. "$PLUGIN/linux.sh"
units=$HOME/Library/LaunchAgents
kind=plist
archives=macos

restart() { launchctl kickstart -k "gui/$(id -u)/$1"; }
