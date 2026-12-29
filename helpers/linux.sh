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
    # Not the PATH of this session: it differs from one way in to the next, and each time the unit would be a new one.
    printf 'Environment="PATH=%s/.oma/bin:%s/.local/bin:/usr/local/bin:/usr/bin:/bin%s"\n' "$(_for_systemd "$HOME")" "$(_for_systemd "$HOME")" "$(_for_systemd "$_beside_it")"
    printf 'ExecStart=/usr/bin/env'
    _place=0
    for _word; do
      _place=$((_place + 1))
      [ -z "$_whole" ] || [ $_place != $_at_word ] || _word=$_whole
      printf ' "%s"' "$(_for_systemd "$_word" | sed 's/\$/$$/g')"
    done
    [ -z "${SERVICE_IN_DESKTOP:-}" ] || printf '\nKillMode=process'
    printf '\nRestart=always\nRestartSec=10\n\n[Install]\nWantedBy=%s\n' "$_target"
  } > "$CACHE/$_unit.service"
  _keep_unit "$CACHE/$_unit.service"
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

# Without this a service ends when the person signs out, and does not start with the computer.
_stays_on() {
  [ "$(loginctl show-user "$(id -un)" -p Linger --value 2>/dev/null)" = yes ] ||
    act "services that go on when nobody is signed in (loginctl enable-linger)" _linger
}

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
_service_off()  { systemctl --user disable -q --now "$1" 2>/dev/null || :; }
