. "$PLUGIN/linux.sh"
unit_file=$HOME/Library/LaunchAgents/concierge.plist

# Chromium and "ps" need nothing of an administrator on a Mac.
system_has_it() { :; }

service_files() { find "$HOME/Library/LaunchAgents" -maxdepth 1 -name '*.plist' 2>/dev/null; }
# A Mac calls a service by its label, whatever its file is called.
service_name() { printf '%s\n' "$(tr -d '\n' < "$1" | sed -n 's/.*<key>Label<\/key>[^<]*<string>\([^<]*\)<\/string>.*/\1/p')"; }
main_process() { launchctl print "gui/$(id -u)/$1" 2>/dev/null | sed -n 's/^[[:space:]]*pid = //p' | sed -n 1p; }

start_theirs() { # service, its file, how it stood
  [ "$3" = runs ] || return 0
  tries=0
  until launchctl bootstrap "gui/$(id -u)" "$2" 2>/dev/null || [ $tries = 5 ]; do
    sleep 1
    tries=$((tries + 1))
  done
  ! _service_runs "$1" || did "started $1 again as it was"
}

# A Mac ends with a service what is still in its group of processes, unless its file says otherwise.
goes_with() {
  main=$(main_process "$1")
  [ -n "$main" ] && [ "$(ps -o pgid= -p "$2" 2>/dev/null | tr -d ' ')" = "$main" ] && ! tr -d ' \t\r\n' < "$serve_file" | grep -qF '<key>AbandonProcessGroup</key><true/>'
}
keep_browser() { printf '%s' "Ask the person when they can sign in again, and close it then with concierge close and the name of its profile"; }

sets_itself() {
  tr '\n' ' ' < "$1" | sed -n '/<key>EnvironmentVariables<\/key>/{ s/.*<key>EnvironmentVariables<\/key>//; s/<\/dict>.*//; p; }' |
    tr '<' '\n' | sed -n 's/^key>//p'
}
