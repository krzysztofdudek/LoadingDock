. "$PLUGIN/common.sh"

_unit_file=$HOME/.config/systemd/user/t3code.service

# T3 notes its process there while it serves, and holds its files open. That tells it from a number that the system has given
# out again. Another user's server and that of a git copy note theirs elsewhere.
t3_runs() {
  _pid=$(_get field "$HOME/.t3/userdata/server-runtime.json" pid 2>/dev/null) && [ -n "$_pid" ] &&
    _files=$(cd "$HOME/.t3/userdata" && pwd -P) && ls -l "/proc/$_pid/fd" 2>/dev/null | grep -qF " $_files/"
}

# A T3 app that reaches this computer over ssh starts the server itself, and leaves its starter here.
t3_app_starts() {
  for _starter in "$HOME"/.t3/ssh-launch/*/run-t3.sh; do [ ! -f "$_starter" ] || return 0; done
  return 1
}

# One that the person starts by hand is only seen while it runs, so "up" writes down that there was one.
_seen=$CONFIG/started-elsewhere
t3_elsewhere() { t3_runs || t3_app_starts || [ -f "$_seen" ]; }

up() {
  installer sh https://t3.codes/install.sh t3
  # Its own program writes this unit, and it stays T3's.
  if [ ! -e "$_unit_file" ]; then
    if ! t3_elsewhere; then act "T3 as a service, by t3 service install" t3_service
    elif [ -n "$LOOK" ]; then see used program "T3 that was started from elsewhere, so no service of it is added"
    elif t3_runs; then : > "$_seen"
    fi
  else act "" rm -f "$_seen"
  fi
  t3_settings
}

t3_service() {
  case $(t3_do service status 2>&1) in
    *"not installed"*)
      t3_do service install > "$CACHE/service.txt" 2>&1 || { cat "$CACHE/service.txt"; return 1; }
      did "started T3 as a service" ;;
  esac
}

check() {
  if ! have t3; then broken "T3 is gone" "loading-dock up $COMPUTER"
  elif systemctl --user is-active -q t3code; then t3_look
  elif t3_runs; then
    _told "a T3 server that was started from elsewhere runs here. It stays, and no service of T3 is added"
    t3_look
  elif [ ! -e "$_unit_file" ] && t3_app_starts; then
    _told "T3 is started here from elsewhere, by the T3 app of another computer, and stays so. No service of T3 is added"
    t3_look
  elif [ ! -e "$_unit_file" ] && [ -f "$_seen" ]; then
    waits "T3 does not run on $COMPUTER. It was started there from elsewhere, so it has no service. Start it as you did before. For a service that starts it always, type there: t3 service install"
  else broken "the service of T3 does not run" "t3 service restart, and then t3 doctor"
  fi
}

off() {
  undo
  no_stub
  brought || return 0
  ! have t3 || t3_do uninstall --yes
  did "deleted the program. Its projects and threads stay in ~/.t3"
}
