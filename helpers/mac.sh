# The helpers that are different on a Mac: services are agents of the person's own launchd.

# A session over ssh lacks the folders of Homebrew.
PATH=$HOME/.oma/bin:$HOME/.local/bin:/opt/homebrew/bin:/usr/local/bin:$PATH
export PATH

_sum_of() { shasum -a 256 "$1" | cut -d ' ' -f 1; }

# The app brings its command along, and does not put it on the PATH.
_tailscale() {
  if have tailscale; then tailscale "$@"
  else /Applications/Tailscale.app/Contents/MacOS/Tailscale "$@"
  fi
}

service() {
  _unit=$1
  if [ -n "$LOOK" ]; then see unknown service "$_unit"; return 0; fi
  shift
  {
    printf '<?xml version="1.0" encoding="UTF-8"?>\n<plist version="1.0"><dict>\n'
    printf '<key>Label</key><string>%s</string>\n' "$_unit"
    printf '<key>EnvironmentVariables</key><dict><key>PATH</key>'
    printf '<string>%s/.oma/bin:%s/.local/bin:/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin</string></dict>\n' "$HOME" "$HOME"
    printf '<key>ProgramArguments</key><array><string>/usr/bin/env</string>'
    for _word; do printf '<string>%s</string>' "$(printf '%s' "$_word" | sed 's/&/\&amp;/g; s/</\&lt;/g')"; done
    printf '</array>\n<key>RunAtLoad</key><true/><key>KeepAlive</key><true/><key>ThrottleInterval</key><integer>10</integer>\n'
    printf '</dict></plist>\n'
  } > "$CACHE/$_unit.plist"
  # "plan" does not say yet whether a service of somebody is the same, so none is taken over.
  _taking=$TAKES
  TAKES=
  lay "$CACHE/$_unit.plist" "Library/LaunchAgents/$_unit.plist"
  TAKES=$_taking
  _note "service$_tab$_unit"
  if [ -z "$CHANGED" ] && _service_runs "$_unit"; then return 0; fi
  ! _service_waits "$_unit" || return 0
  _service_off "$_unit"
  # Shortly after the end of the old one launchd may still refuse the new one.
  _tries=0
  until launchctl bootstrap "gui/$(id -u)" "$HOME/Library/LaunchAgents/$_unit.plist" 2>/dev/null || [ $_tries = 5 ]; do
    sleep 1
    _tries=$((_tries + 1))
  done
  _look_again "$_unit"
}

# Without somebody at the screen there is no gui domain, and nothing can be started in it.
_service_waits() {
  ! launchctl print "gui/$(id -u)" >/dev/null 2>&1 || return 1
  waits "Sign in at the screen of $COMPUTER. A Mac starts $1 only for somebody who is signed in there"
}

_service_runs() { launchctl print "gui/$(id -u)/$1" 2>/dev/null | grep -q 'state = running'; }
_service_off() {
  launchctl bootout "gui/$(id -u)/$1" 2>/dev/null || :
  # It comes back before the service has ended.
  _tries=0
  while launchctl print "gui/$(id -u)/$1" >/dev/null 2>&1 && [ $_tries -lt 15 ]; do
    sleep 1
    _tries=$((_tries + 1))
  done
}
