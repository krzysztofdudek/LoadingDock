# The helpers that are different on a Mac: services are agents of the person's own launchd.

# A session over ssh lacks the folders of Homebrew.
PATH=$HOME/.oma/bin:$HOME/.local/bin:${LOADING_DOCK_ROOT:-}/opt/homebrew/bin:${LOADING_DOCK_ROOT:-}/usr/local/bin:$PATH
export PATH

_sum_of() { shasum -a 256 "$1" | cut -d ' ' -f 1; }

# The app brings its command along, and does not put it on the PATH.
_tailscale() {
  if have tailscale; then tailscale "$@"
  else /Applications/Tailscale.app/Contents/MacOS/Tailscale "$@"
  fi
}

_plain_path() { printf '%s' "$HOME/.oma/bin:$HOME/.local/bin:/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin"; }

service() {
  _unit=$1
  shift
  _short_path=$(_plain_path)
  _reach "service-$_unit" "$_short_path" "$@"
  [ -z "$LOOK" ] || [ -z "$_lacks" ] || _say_lacks "the service $_unit"
  # Behind all others, so that what the program starts by itself is found beside it, and nothing is found elsewhere.
  [ -z "$_whole" ] || _short_path=$_short_path:${_whole%/*}
  {
    _begin_plist
    _named_whole "$@"
    printf '</array>\n<key>RunAtLoad</key><true/><key>KeepAlive</key><true/><key>ThrottleInterval</key><integer>10</integer>\n'
    # What it opened on the desktop goes on when the service ends.
    [ -z "${SERVICE_IN_DESKTOP:-}" ] || printf '<key>AbandonProcessGroup</key><true/>\n'
    printf '</dict></plist>\n'
  } > "$CACHE/$_unit.plist"
  _was_no "job$_tab$_unit" || return 1
  _lay_unit "$CACHE/$_unit.plist" "Library/LaunchAgents/$_unit.plist" || return 1
  _note "service$_tab$_unit"
  [ -z "$LOOK" ] || return 0
  if _goes_on; then return 0; fi
  ! _service_waits "$_unit" || return 0
  _service_off "$_unit"
  _bootstrap "$_unit"
  _look_again "$_unit"
}

# All of an agent up to the words of the plugin.
_begin_plist() {
  printf '<?xml version="1.0" encoding="UTF-8"?>\n<plist version="1.0"><dict>\n'
  printf '<key>Label</key><string>%s</string>\n' "$_unit"
  printf '<key>EnvironmentVariables</key><dict><key>PATH</key>'
  _in_a_plist "$_short_path"
  printf '</dict>\n<key>ProgramArguments</key><array><string>/usr/bin/env</string>'
}

_in_a_plist() { for _word; do printf '<string>%s</string>' "$(printf '%s' "$_word" | sed 's/&/\&amp;/g; s/</\&lt;/g')"; done; }

# The words of the plugin, with the program that "_reach" found by its whole path.
_named_whole() {
  _place=0
  for _word; do
    _place=$((_place + 1))
    [ -z "$_whole" ] || [ $_place != $_at_word ] || _word=$_whole
    _in_a_plist "$_word"
  done
}

# launchd keeps nothing of what a job prints. So the job writes it into this file, that of its last run alone.
_job_log() { printf '%s' "$PLACE/cache/$1.log"; }

# The file of the job $_unit, out of $_when and $_every ("job" in services.sh).
_write_job() {
  _short_path=$(_plain_path)
  [ -z "$_whole" ] || _short_path=$_short_path:${_whole%/*}
  {
    _begin_plist
    _in_a_plist sh -c '_log=$1; shift; { true > "$_log"; } 2>/dev/null && exec > "$_log" 2>&1; '"$(_job_script)" "$_unit" "$(_job_log "$_unit")" "$_every"
    _named_whole "$@"
    printf '</array>\n'
    case $_when in
      *:*)
        # Without its zero in front, or it would be no number.
        _hour=${_when%:*} _minute=${_when#*:}
        printf '<key>StartCalendarInterval</key><dict><key>Hour</key><integer>%s</integer><key>Minute</key><integer>%s</integer></dict>\n' "${_hour#0}" "${_minute#0}" ;;
      *m) printf '<key>StartInterval</key><integer>%s</integer>\n' $((${_when%m} * 60)) ;;
      *) printf '<key>StartInterval</key><integer>%s</integer>\n' $((${_when%h} * 3600)) ;;
    esac
    printf '</dict></plist>\n'
  } > "$CACHE/$_unit.plist"
}

_job_stands() { cmp -s "$CACHE/$_unit.plist" "$HOME/Library/LaunchAgents/$_unit.plist"; }
_lay_job() { _lay_unit "$CACHE/$_unit.plist" "Library/LaunchAgents/$_unit.plist" job; }

# launchd reads a changed agent only when the old one is gone, and a run that goes on ends with that.
_set_job() {
  _service_off "$1"
  _bootstrap "$1"
}

_job_is_set() { launchctl print "gui/$(id -u)/$1" >/dev/null 2>&1; }
_job_failed() {
  launchctl print "gui/$(id -u)/$1" 2>/dev/null | awk '
    /^[ \t]*state = running/ { runs = 1 }
    /^[ \t]*last exit code = [0-9]/ && $5 + 0 != 0 { failed = 1 }
    /^[ \t]*last terminating signal = / { failed = 1 }
    END { exit runs || !failed }'
}
_job_says() { _short "$(_job_log "$1")"; }
_job_now() { printf 'launchctl kickstart gui/%s/%s' "$(id -u)" "$1"; }
_job_off() {
  _service_off "$1"
  rm -f "$(_job_log "$1")"
}

# Shortly after the end of the old one launchd may still refuse the new one.
_bootstrap() {
  _tries=0
  until launchctl bootstrap "gui/$(id -u)" "$HOME/Library/LaunchAgents/$1.plist" 2>/dev/null || [ $_tries = 5 ]; do
    sleep 1
    _tries=$((_tries + 1))
  done
}

# A Mac calls a service by its label, and under another one the old one would go on beside ours.
_is_unit() { tr -d ' \t\n' < "$1" 2>/dev/null | grep -qF "<key>Label</key><string>$2</string>"; }

# How a service of somebody else stands, and that again.
_service_state() { ! launchctl print "gui/$(id -u)/$1" >/dev/null 2>&1 || printf runs; }

_start_again() {
  [ "$2" = runs ] || return 0
  _bootstrap "$1"
  if launchctl print "gui/$(id -u)/$1" >/dev/null 2>&1; then did "started $1 again as it was"; else did "could not start $1 again as it was"; fi
}

# Without somebody at the screen there is no gui domain, and nothing can be started in it.
_service_waits() {
  ! launchctl print "gui/$(id -u)" >/dev/null 2>&1 || return 1
  waits "Sign in at the screen of $COMPUTER. A Mac starts $1 only for somebody who is signed in there"
}

stays_on() { ! _service_waits "$1"; }

_service_runs() { launchctl print "gui/$(id -u)/$1" 2>/dev/null | grep -q 'state = running'; }

# launchd starts at the next sign-in whatever lies in its folder. So the file goes until "service", or the program's own install,
# writes it again. "launchctl disable" would outlive all of this, and an older Loading Dock could not start the service any more. A
# file of ours that somebody has changed stays. Of one from the program's own install nobody can tell that, so it is kept first.
_stays_off() {
  _file_of=$HOME/Library/LaunchAgents/$1.plist
  [ -f "$_file_of" ] && ! _came_back "$_file_of" || return 0
  if [ -e "$ON/files$_file_of" ]; then _is_ours "$_file_of" || return 0
  else
    _listed "service$_tab$1" && _lay_aside "$_file_of" "$_file_of" || return 0
    did "kept $(_short "$_file_of") in $(_short "$_beside"), because it leaves its place and nobody can tell whether somebody has changed it"
  fi
  rm -f "$_file_of"
}

_service_off() {
  launchctl bootout "gui/$(id -u)/$1" 2>/dev/null || :
  # It comes back before the service has ended.
  _tries=0
  while launchctl print "gui/$(id -u)/$1" >/dev/null 2>&1 && [ $_tries -lt 15 ]; do
    sleep 1
    _tries=$((_tries + 1))
  done
}
