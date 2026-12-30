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

# There when the service came by the setting of that name, beside a server that something else starts.
_added=$CONFIG/service-added

# T3 says in the note of its process whether the service started it.
service_serves() { t3_runs && [ "$(_get field "$HOME/.t3/userdata/server-runtime.json" serviceManaged 2>/dev/null)" = true ]; }
waits_behind() { t3_runs && ! service_serves; }

up() {
  only service "$service" true
  installer sh https://t3.codes/install.sh t3
  # The service that has served is from then on as if the person had installed it.
  if [ -f "$_added" ] && { [ ! -e "$_unit_file" ] || service_serves; }; then act "" rm -f "$_added"; fi
  # Its own program writes this unit, and it stays T3's.
  if [ -z "$service" ] && [ -f "$_added" ] && waits_behind; then
    act "the end of the service of T3, which waits" service_goes
  elif [ -z "$service" ] && [ -f "$_added" ] && [ -e "$_unit_file" ]; then
    _told "left the service of T3, because no other server of T3 runs now. An up while one runs takes it off"
  elif [ ! -e "$_unit_file" ]; then
    if [ -n "$service" ] && t3_elsewhere; then
      if t3_runs; then act "T3 as a service, by t3 service install. It waits behind the server that runs now, and serves when that one ends" service_beside
      else act "T3 as a service, by t3 service install. The T3 app of another computer uses it from then on" service_beside
      fi
    elif ! t3_elsewhere; then act "T3 as a service, by t3 service install" t3_service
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
      # The launcher takes its environment at its start, so environment.d is read anew first. This restarts nothing.
      systemctl --user daemon-reload 2>/dev/null || :
      if ! t3_do service install > "$CACHE/service.txt" 2>&1; then
        if grep -q enable-linger "$CACHE/service.txt"; then waits "Type on $COMPUTER: sudo loginctl enable-linger $(id -un). Then loading-dock up $COMPUTER"
        else cat "$CACHE/service.txt"
        fi
        return 1
      fi
      did "started T3 as a service" ;;
  esac
}

# Written before, or a cut would leave a service of which nobody knows that it came from here.
service_beside() {
  : > "$_added"
  t3_service || { rm -f "$_added"; return 1; }
}

# Only one that waits. T3 stops it by that, and one that serves has work running in it.
service_goes() {
  t3_do service uninstall > "$CACHE/service.txt" 2>&1 || { cat "$CACHE/service.txt"; return 1; }
  rm -f "$_added"
  did "took the service of T3 off, which only waited"
}

# The launcher keeps the environment of its start, and hands it to the server when it takes over. It is not restarted from here:
# the server from elsewhere may end at any moment, and then it serves.
t3_lacks() {
  _started=$(systemctl --user show -p ExecMainStartTimestamp --value --timestamp=unix t3code 2>/dev/null)
  _started=${_started#@}
  case $_started in '' | *[!0-9]*) return 0 ;; esac
  for _file in "$HOME"/.config/environment.d/*.conf; do
    [ -f "$_file" ] && [ "$(date -r "$_file" +%s)" -gt "$_started" ] || continue
    waits "A file in ~/.config/environment.d on $COMPUTER is newer than the start of the service of T3, which still waits, so its server will lack what is new there. Type there: systemctl --user daemon-reload && systemctl --user restart t3code. The server that runs now goes on"
    return 0
  done
}

# With the setting: which of the two serves now.
look_at_service() {
  if [ ! -e "$_unit_file" ]; then broken "the service of T3 is gone" "loading-dock up $COMPUTER"
  elif ! systemctl --user is-active -q t3code; then broken "the service of T3 does not run" "t3 service restart on $COMPUTER. A server of T3 that runs there goes on"
  else
    # Right after its start T3 has not written its note yet.
    _waited=0
    until t3_runs || [ $_waited = 15 ]; do sleep 1; _waited=$((_waited + 1)); done
    if service_serves; then _told "the service of T3 serves now"
    elif t3_runs; then
      _told "a T3 server that was started from elsewhere serves now. The service waits, and takes over within a minute or two after that one ends"
      ! grep -q '/init\.scope$' "/proc/$_pid/cgroup" 2>/dev/null ||
        _told "that server runs in /init.scope, where the start of an agent may fail (\"exited with code 1 before it started\"). This ends when the service takes over, at the next start of T3"
      t3_lacks
    else broken "the service of T3 waits, and no server of T3 runs" "wait two minutes, then loading-dock check $COMPUTER. When it says the same: t3 service restart there, and then t3 doctor"
    fi
  fi
}

check() {
  if ! have t3; then broken "T3 is gone" "loading-dock up $COMPUTER"
  elif [ -n "$service" ]; then
    look_at_service
    t3_look
  elif systemctl --user is-active -q t3code; then
    ! waits_behind || t3_lacks
    t3_look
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
  one_write "$_settings" undo no_stub
  if ! brought; then
    if [ ! -f "$_added" ] || [ ! -e "$_unit_file" ]; then :
    elif service_serves; then did "left the service of T3, because it serves now. To take it off, which ends all work that runs in T3, type: t3 service uninstall"
    elif t3_runs; then service_goes
    else did "left the service of T3, because no other server of T3 runs now. To take it off, type: t3 service uninstall"
    fi
    return 0
  fi
  ! have t3 || t3_do uninstall --yes
  did "deleted the program. Its projects and threads stay in ~/.t3"
}
