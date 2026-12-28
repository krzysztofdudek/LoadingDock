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

# With SERVICE_IN_DESKTOP=yes the service belongs to the person's desktop: it has its environment, and what it opened there
# stays when the service ends.
service() {
  _unit=$1
  if [ -n "$LOOK" ]; then see unknown service "$_unit"; return 0; fi
  shift
  _target=default.target
  [ -z "${SERVICE_IN_DESKTOP:-}" ] || _target=graphical-session.target
  {
    printf '[Unit]\nDescription=%s\n' "$_unit"
    [ -z "${SERVICE_IN_DESKTOP:-}" ] || printf 'After=%s\nPartOf=%s\n' "$_target" "$_target"
    printf '\n[Service]\n'
    # Not the PATH of this session: it differs from one way in to the next, and each time the unit would be a new one.
    printf 'Environment="PATH=%s/.oma/bin:%s/.local/bin:/usr/local/bin:/usr/bin:/bin"\n' "$(_for_systemd "$HOME")" "$(_for_systemd "$HOME")"
    printf 'ExecStart=/usr/bin/env'
    for _word; do printf ' "%s"' "$(_for_systemd "$_word" | sed 's/\$/$$/g')"; done
    [ -z "${SERVICE_IN_DESKTOP:-}" ] || printf '\nKillMode=process'
    printf '\nRestart=always\nRestartSec=10\n\n[Install]\nWantedBy=%s\n' "$_target"
  } > "$CACHE/$_unit.service"
  # "plan" does not say yet whether a service of somebody is the same, so none is taken over.
  _taking=$TAKES
  TAKES=
  lay "$CACHE/$_unit.service" ".config/systemd/user/$_unit.service"
  TAKES=$_taking
  _note "service$_tab$_unit"
  # Without this the service ends when the person signs out, and does not start with the computer.
  if [ -z "${SERVICE_IN_DESKTOP:-}" ] && [ "$(loginctl show-user "$(id -un)" -p Linger --value 2>/dev/null)" != yes ]; then
    loginctl enable-linger 2>/dev/null || waits "Type on $COMPUTER: sudo loginctl enable-linger $(id -un)"
  fi
  if [ -z "$CHANGED" ] && _service_runs "$_unit"; then return 0; fi
  systemctl --user daemon-reload
  systemctl --user enable -q "$_unit"
  systemctl --user restart "$_unit"
  _look_again "$_unit"
}

_service_waits() { false; }
_service_runs() { systemctl --user is-active -q "$1"; }
_service_off()  { systemctl --user disable -q --now "$1" 2>/dev/null || :; }
