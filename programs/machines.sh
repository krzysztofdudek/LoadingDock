# Whether a virtual machine of this computer runs, asked without waking it. The person decides when one is off, and a connection
# would start it: ssh to a machine of OrbStack starts OrbStack and the machine, and so do "orb" and "orbctl".
#
# This is the one place that knows how to look. It is read by loading-dock, look, run and link.sh, and a job with "while" has a
# copy beside its plugin, so it needs nothing but the system. For another program of virtual machines: a line in _seen_in, which
# tells by what ssh says that a word leads there, and a function _<program>_is, which prints on, off or unclear.

# machine <word after ssh>   prints
#   elsewhere   it leads into no virtual machine of this computer
#   on          it does, and that machine runs
#   off         it does not run
#   unclear     nobody can tell without waking it, so it counts as off
machine() {
  _program= _name= _ways=$1 _hops=0
  # Through another computer first, as with ProxyJump, it may lead there too.
  while [ -n "$_ways" ] && [ -z "$_program" ] && [ $_hops -lt 9 ]; do
    _hops=$((_hops + 1))
    _way=${_ways%%,*}
    case $_ways in *,*) _ways=${_ways#*,} ;; *) _ways= ;; esac
    _way=${_way#ssh://}
    _way=${_way%:[0-9]*}
    # -G only says what ssh would do. It connects to nothing.
    _seen=$(ssh -G -- "$_way" 2>/dev/null </dev/null | _seen_in)
    case $_seen in
      in\ *) _seen=${_seen#in }; _program=${_seen%% *} _name=${_seen#* } ;;
      ?*) _ways=$_seen${_ways:+,$_ways} ;;
    esac
  done
  if [ -n "$_program" ]; then "_${_program}_is" "$_name"; else echo elsewhere; fi
}

# Out of "ssh -G": "in <program> <machine>", or the words that ssh goes through, with commas.
_seen_in() {
  awk '
    { key = $1; sub(/^[^ ]+ /, ""); has[key] = $0 }
    END {
      # OrbStack takes the machine as the user, also as <user>@<machine>. Its own settings of ssh name its helper, and its port.
      name = has["user"]
      sub(/^.*@/, "", name)
      if (tolower(has["proxycommand"]) ~ /orbstack/ || (has["port"] == 32222 && has["hostname"] ~ /^(127\.0\.0\.1|localhost|::1)$/)) {
        print "in orbstack " name
        exit
      }
      jumps = has["proxyjump"] == "none" ? "" : has["proxyjump"]
      # As in "ssh -W %h:%p booth@orb".
      n = split(has["proxycommand"], word, " ")
      for (i = 1; i <= n; i++) if (word[i] ~ /(^|[@\/])orb$/) {
        sub(/^.*\//, "", word[i])
        jumps = jumps (jumps == "" ? "" : ",") word[i]
      }
      print jumps
    }'
}

# The process in which all machines of OrbStack run is its helper with the word vmgr. The pattern begins with the path of the
# program, and that path has no blank before OrbStack.app, so an editor or a shell with the same words behind it does not fit.
_orbstack_runs() {
  pgrep -u "$(id -u)" -f '^/[^ ]*/OrbStack\.app/Contents/Frameworks/OrbStack Helper\.app/Contents/MacOS/OrbStack Helper vmgr( |$)' >/dev/null 2>&1
}

_orbstack_is() { # machine
  if ! _orbstack_runs; then echo off; return; fi
  _name=$1
  # "ssh orb" leads to the machine that the person has made the usual one.
  [ "$_name" != default ] || _name=$(_ask_orbctl default) || _name=
  _ask_orbctl list | _MACHINE=$_name awk '
    $1 == ENVIRON["_MACHINE"] && $1 != "" { state = tolower($2) }
    END { print (state == "running" ? "on" : state == "stopped" ? "off" : "unclear") }'
}

# Only once OrbStack runs, because any call of orbctl starts it. One that hangs is ended after 20 seconds. The PATH of a hook or
# of a service may lack its folder.
_ask_orbctl() {
  _orbctl=
  for _one in "$(command -v orbctl)" "$HOME/.orbstack/bin/orbctl" "${LOADING_DOCK_ROOT:-}/usr/local/bin/orbctl" "${LOADING_DOCK_ROOT:-}/opt/homebrew/bin/orbctl"; do
    if [ -f "$_one" ] && [ -x "$_one" ]; then _orbctl=$_one; break; fi
  done
  [ -n "$_orbctl" ] || return 1
  {
    "$_orbctl" "$@" </dev/null &
    _asked=$!
    (
      trap 'kill $_naps; exit 0' TERM
      sleep 20 &
      _naps=$!
      wait $_naps
      kill $_asked
    ) >/dev/null &
    _watch=$!
    _asked_ended=0
    wait $_asked || _asked_ended=$?
    kill $_watch || :
    wait $_watch || :
  } 2>/dev/null
  return $_asked_ended
}

# docker_machine   the same four words for the virtual machine in which the docker of this computer works. The docker that OrbStack
# brings may start it at any call, so docker itself is not asked.
docker_machine() {
  _at=$(command -v docker) || { echo elsewhere; return; }
  _hops=0
  while [ -L "$_at" ] && [ $_hops -lt 9 ]; do
    _hops=$((_hops + 1))
    _to=$(readlink "$_at")
    case $_to in /*) _at=$_to ;; *) _at=${_at%/*}/$_to ;; esac
  done
  case "$_at ${DOCKER_HOST:-} ${DOCKER_CONTEXT:-}" in
    */OrbStack.app/* | */.orbstack/* | *\ orbstack) ;;
    *) grep -qs '"currentContext": *"orbstack"' "${DOCKER_CONFIG:-$HOME/.docker}/config.json" || { echo elsewhere; return; } ;;
  esac
  if _orbstack_runs; then echo on; else echo off; fi
}

# _left_alone <off or unclear> <name>   the sentence for one that is passed over.
_left_alone() {
  case $1 in
    off) printf '%s is off, and nothing here starts it' "$2" ;;
    *) printf 'nobody can tell whether %s runs, so it counts as off, and nothing here starts it' "$2" ;;
  esac
}

# _while_on <word after ssh> <words…>   what a job with "while" runs.
_while_on() {
  _state=$(machine "$1")
  case $_state in
    on | elsewhere) shift; exec /usr/bin/env "$@" ;;
  esac
  echo "Nothing ran: $(_left_alone "$_state" "$1")"
}
