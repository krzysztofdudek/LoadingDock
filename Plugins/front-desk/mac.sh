. "$PLUGIN/linux.sh"
unit_file=$HOME/Library/LaunchAgents/front-desk.plist

main_process() { launchctl print "gui/$(id -u)/$unit" 2>/dev/null | sed -n 's/^[[:space:]]*pid = //p' | sed -n 1p; }
