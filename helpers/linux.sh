# The helpers that are different on Linux: services are units of the person's own systemd.

PATH=$HOME/.oma/bin:$HOME/.local/bin:$PATH
# A session over ssh may lack the address of the person's systemd.
XDG_RUNTIME_DIR=${XDG_RUNTIME_DIR:-/run/user/$(id -u)}
export PATH XDG_RUNTIME_DIR

_sum_of()    { sha256sum "$1" | cut -d ' ' -f 1; }
_tailscale() { tailscale "$@"; }

# In a unit \, " and % have a meaning also between quotes, and a line that ends would begin a new setting.
_for_systemd() {
  printf '%s\n' "$1" | sed 's/[\\"]/\\&/g; s/%/%%/g' | awk 'NR > 1 { printf "\\n" } { printf "%s", $0 }'
}

_plain_path() { printf '%s' "$HOME/.oma/bin:$HOME/.local/bin:/usr/local/bin:/usr/bin:/bin"; }

# With SERVICE_IN_DESKTOP=yes the service belongs to the person's desktop: it has its environment, and what it opened there
# stays when the service ends.
service() {
  _unit=$1
  shift
  _target=default.target
  [ -z "${SERVICE_IN_DESKTOP:-}" ] || _target=graphical-session.target
  _reach "service-$_unit" "$(_plain_path)" "$@"
  [ -z "$LOOK" ] || [ -z "$_lacks" ] || _say_lacks "the service $_unit"
  # Behind all others, so that what the program starts by itself is found beside it, and nothing is found elsewhere.
  _beside_it=${_whole:+:${_whole%/*}}
  {
    printf '[Unit]\nDescription=%s\n' "$_unit"
    [ -z "${SERVICE_IN_DESKTOP:-}" ] || printf 'After=%s\nPartOf=%s\n' "$_target" "$_target"
    printf '\n[Service]\n'
    _path_line
    printf 'ExecStart=/usr/bin/env'
    _named_whole "$@"
    [ -z "${SERVICE_IN_DESKTOP:-}" ] || printf '\nKillMode=process'
    printf '\nRestart=always\nRestartSec=10\n\n[Install]\nWantedBy=%s\n' "$_target"
  } > "$CACHE/$_unit.service"
  _keep_unit "$CACHE/$_unit.service"
}

# Not the PATH of this session: it differs from one way in to the next, and each time the unit would be a new one.
_path_line() {
  printf 'Environment="PATH=%s/.oma/bin:%s/.local/bin:/usr/local/bin:/usr/bin:/bin%s"\n' "$(_for_systemd "$HOME")" "$(_for_systemd "$HOME")" "$(_for_systemd "$_beside_it")"
}

_in_a_unit() { for _word; do printf ' "%s"' "$(_for_systemd "$_word" | sed 's/\$/$$/g')"; done; }

# The words of the plugin, with the program that "_reach" found by its whole path.
_named_whole() {
  _place=0
  for _word; do
    _place=$((_place + 1))
    [ -z "$_whole" ] || [ $_place != $_at_word ] || _word=$_whole
    _in_a_unit "$_word"
  done
}

# For a unit file that the plugin writes itself. One for the desktop says so in the file, and takes SERVICE_IN_DESKTOP=yes too.
unit() {
  _unit=$1
  _lacks=
  # In a look, a file out of what was not brought is unknown and not missing.
  if { [ ! -f "$2" ] || [ ! -s "$2" ]; } && { [ -z "$LOOK" ] || ! _is_stale "$2"; }; then
    broken "the unit file of $_unit is missing or empty: $(_short "$2")" "mend the plugin, then loading-dock up $COMPUTER"
    return 1
  fi
  # A service of the same name may have left the note of its program here.
  [ -n "$LOOK" ] || rm -f "$ON/reached/service-$_unit"
  _keep_unit "$2"
}

# What follows the writing of the file of $_unit.
_keep_unit() {
  _was_no "job$_tab$_unit" || return 1
  _lay_unit "$1" ".config/systemd/user/$_unit.service" || return 1
  _note "service$_tab$_unit"
  [ -n "${SERVICE_IN_DESKTOP:-}" ] || _stays_on
  [ -z "$LOOK" ] || return 0
  if _goes_on; then
    [ -z "$_was_theirs" ] || systemctl --user enable -q "$_unit" || :
    return 0
  fi
  systemctl --user daemon-reload
  systemctl --user enable -q "$_unit"
  systemctl --user restart "$_unit"
  _look_again "$_unit"
}

# The files of the job $_unit, out of $_when and $_every ("job" in services.sh).
_write_job() {
  _beside_it=${_whole:+:${_whole%/*}}
  {
    printf '[Unit]\nDescription=%s\n\n[Service]\nType=oneshot\n' "$_unit"
    _path_line
    printf 'ExecStart=/usr/bin/env'
    _in_a_unit sh -c "$(_job_script)" "$_unit" "$_every"
    _named_whole "$@"
    printf '\n'
  } > "$CACHE/$_unit.service"
  {
    printf '[Unit]\nDescription=%s\n\n[Timer]\n' "$_unit"
    case $_when in
      *:*) printf 'OnCalendar=*-*-* %s:00\nPersistent=true\n' "$_when" ;;
      # The first alone counts from the timer: before a run has ended there is no end to count from.
      *) printf 'OnActiveSec=%s\nOnUnitInactiveSec=%s\n' "$_when" "$_when" ;;
    esac
    printf 'AccuracySec=1s\n\n[Install]\nWantedBy=timers.target\n'
  } > "$CACHE/$_unit.timer"
}

_job_stands() {
  cmp -s "$CACHE/$_unit.service" "$HOME/.config/systemd/user/$_unit.service" && cmp -s "$CACHE/$_unit.timer" "$HOME/.config/systemd/user/$_unit.timer"
}

_lay_job() {
  # A yes to one of the two files keeps both, or the one that comes back would have nothing to start.
  if _agreed job "$_unit" || _agreed job "$_unit.timer"; then _keep_job || return 1; fi
  _lay_unit "$CACHE/$_unit.service" ".config/systemd/user/$_unit.service" job || return 1
  _job=$_unit
  # Kept and given back under its whole name, beside the service of the same name.
  _unit=$_job.timer
  _lay job "$CACHE/$_unit" ".config/systemd/user/$_unit" "$_unit" || { _unit=$_job; return 1; }
  _unit=$_job
  _stays_on
}

_keep_job() {
  _job=$_unit
  for _one in "$_job.service" "$_job.timer"; do
    _at=$HOME/.config/systemd/user/$_one
    [ -e "$_at" ] || [ -L "$_at" ] || continue
    case $_one in *.timer) _unit=$_one ;; *) _unit=$_job ;; esac
    _keep_service "$_at" job && _keep "$_at" && _replaced job "$_job" || { _unit=$_job; return 1; }
  done
  _unit=$_job
}

_stamp_of() { printf '%s' "$HOME/.local/share/systemd/timers/stamp-$1.timer"; }

# systemd makes up at once for a time that has passed since the stamp or since the end of the last run, also when the timer
# was only changed. So the stamp says now, and both units are forgotten with their last run, because nothing holds a timer
# that is disabled. A run that goes on is not touched.
_set_job() {
  systemctl --user disable -q --now "$1.timer" 2>/dev/null || :
  # A run of ours is never "active", so this is a service that stood under the name.
  ! _service_runs "$1" || _service_off "$1"
  systemctl --user reset-failed "$1.service" 2>/dev/null || :
  systemctl --user daemon-reload
  case $_when in
    *:*) mkdir -p "$HOME/.local/share/systemd/timers" && touch "$(_stamp_of "$1")" || return 1 ;;
  esac
  systemctl --user enable -q "$1.timer" || :
  systemctl --user start "$1.timer" || :
}

_job_is_set() { systemctl --user is-active -q "$1.timer"; }
_job_failed() { systemctl --user is-failed -q "$1.service"; }
_job_says()   { printf 'journalctl --user -u %s' "$1"; }
_job_now()    { printf 'systemctl --user start %s' "$1"; }
_job_off() {
  systemctl --user disable -q --now "$1.timer" 2>/dev/null || :
  systemctl --user stop "$1.service" 2>/dev/null || :
  systemctl --user reset-failed "$1.service" 2>/dev/null || :
  rm -f "$(_stamp_of "$1")"
}

# Without this a service ends when the person signs out, and does not start with the computer.
_stays_on() {
  [ "$(loginctl show-user "$(id -un)" -p Linger --value 2>/dev/null)" = yes ] ||
    act "services that go on when nobody is signed in (loginctl enable-linger)" _linger
}

stays_on() { _stays_on; }

_linger() { loginctl enable-linger 2>/dev/null || waits "Type on $COMPUTER: sudo loginctl enable-linger $(id -un)"; }

# What a unit file is called is the name of its service.
_is_unit() { :; }

# How a service of somebody else stands, and that again.
_service_state() {
  ! systemctl --user is-enabled -q "$1" 2>/dev/null || printf 'on '
  ! _service_runs "$1" || printf runs
}

_start_again() {
  systemctl --user daemon-reload || :
  case $2 in *on*) systemctl --user enable -q "$1" 2>/dev/null || : ;; esac
  case $2 in *runs*) ;; *) return 0 ;; esac
  systemctl --user restart "$1" 2>/dev/null || :
  if _service_runs "$1"; then did "started $1 again as it was"; else did "could not start $1 again as it was"; fi
}

_service_waits() { false; }
_service_runs() { systemctl --user is-active -q "$1"; }
_stays_off() { :; }
_service_off()  { systemctl --user disable -q --now "$1" 2>/dev/null || :; }
