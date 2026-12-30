# Whether a virtual machine of this computer runs, asked without waking it. The person decides when one is off, and a connection
# would start it: ssh to a machine of OrbStack starts OrbStack and the machine, and so do "orb" and "orbctl".
#
# This is the one place that knows how to look. It is read by loading-dock, look, run and link.sh, and a job with "while" has a
# copy beside its plugin, and so has a program that "asks_machine" gives a line to. So it needs nothing but the system. For another program of virtual machines: a line in _seen_in, which
# tells by what ssh says that a word leads there, and a function _<program>_is, which prints on, off or unclear.

# machine <word after ssh>   prints
#   elsewhere   it leads into no virtual machine of this computer
#   on          it does, and that machine runs
#   off         it does not run
#   unclear     nobody can tell without waking it, so it counts as off
machine() {
  _into=$(_leads_to 1 -- "$1")
  case $_into in
    in\ *) _into=${_into#in }; "_${_into%% *}_is" "${_into#* }" ;;
    *) echo elsewhere ;;
  esac
}

# _leads_to <hop> <words for ssh>   prints "in <program> <machine>", the machine empty when nobody can tell which, or nothing.
# -G only says what ssh would do. It connects to nothing.
_leads_to() (
  _hop=$1
  shift
  [ "$_hop" -lt 9 ] || exit 0
  _seen=$(ssh -G "$@" 2>/dev/null </dev/null | _seen_in)
  case $_seen in
    in\ *) printf '%s\n' "$_seen" ;;
    jump\ *) _by_jump "$_hop" "${_seen#jump }" ;;
    by\ *) _by_command "$_hop" "${_seen#by }" ;;
  esac
)

# Out of "ssh -G": "in <program> <machine>", "jump <the first computer it goes through>", "by <command it goes through>", or nothing.
_seen_in() {
  awk '
    function put(text, sign, value,   at, out) {
      while (at = index(text, sign)) { out = out substr(text, 1, at - 1) value; text = substr(text, at + length(sign)) }
      return out text
    }
    # An older ssh does not say which word was typed.
    function filled(text) {
      text = put(put(text, "%h", has["hostname"]), "%n", "host" in has ? has["host"] : has["hostname"])
      return put(put(text, "%p", has["port"]), "%r", has["user"])
    }
    { key = $1; sub(/^[^ ]+ /, ""); has[key] = $0 }
    END {
      jump = has["proxyjump"] == "none" ? "" : has["proxyjump"]
      by = has["proxycommand"] == "none" ? "" : has["proxycommand"]
      # Only the first of several is reached from here, and what the settings say of the others does not count.
      sub(/,.*/, "", jump)
      # OrbStack takes the machine as the user, also as <user>@<machine>. Its own settings of ssh name its helper, and its port. The
      # same port behind another computer is one over there.
      if (tolower(by) ~ /orbstack helper/ || (jump by == "" && has["port"] == 32222 && has["hostname"] ~ /^(127\.0\.0\.1|localhost|::1)$/)) {
        sub(/^.*@/, "", has["user"])
        print "in orbstack " has["user"]
      }
      else if (jump != "") print "jump " filled(jump)
      else if (by != "") {
        # Where the command writes says nothing of where it leads.
        gsub(/[0-9]*>+&?[ ]*[^ ]+/, "", by)
        print "by " filled(by)
      }
    }'
}

# With the user and the port apart, as ssh itself does it: it takes no address with two @ and a port in one word.
_by_jump() (
  _way=${2#ssh://} _port=
  _at=${_way##*@}
  case $_at in *]) ;; *:*) _port=${_at##*:} _at=${_at%:*} ;; esac
  _at=${_at#[}
  _at=${_at%]}
  set -- $(($1 + 1))
  case $_way in *@*) set -- "$@" -l "${_way%@*}" ;; esac
  [ -z "$_port" ] || set -- "$@" -p "$_port"
  _leads_to "$@" -- "$_at"
)

_by_command() (
  _hop=$1 _command=$2
  set -f
  set --
  # Words alone are taken apart here. What a shell would run while it reads them stays unread.
  case $_command in
    *[\$\`\;\|\&\(\)\<\>]*) ;;
    *) ! (eval "set -- $_command") >/dev/null 2>&1 || eval "set -- $_command" ;;
  esac
  [ "${1:-}" != exec ] || shift
  _called=${1:-}
  case ${_called##*/} in
    ssh)
      shift
      _leads_to $((_hop + 1)) "$@" ;;
    orb | orbctl)
      _name=
      _before=
      for _word; do
        case $_before in -m | --machine) _name=$_word; break ;; esac
        case $_word in
          --machine=*) _name=${_word#*=}; break ;;
          -m?*) _name=${_word#-m}; break ;;
        esac
        _before=$_word
      done
      echo "in orbstack $_name" ;;
    *) ! _names_a_machine || echo "in orbstack " ;;
  esac
)

# Whether a $_command that is not taken apart may lead there: by the name or the port of OrbStack, or by any word behind an ssh in it.
# Nothing of it is run. Such a word is followed one step, or a setting for all computers would lead round in circles.
_names_a_machine() {
  ! printf '%s\n' "$_command" |
    grep -qiE '(^|[^a-z0-9_.-])orb(ctl)?([^a-z0-9_.-]|$)|orbstack|(127\.0\.0\.1|localhost|::1)[]: ]+32222' || return 0
  [ "$_hop" -lt 8 ] || return 1
  _behind=
  for _word in $(printf '%s\n' "$_command" | tr "\"'\`\$;|&()<>{}" ' '); do
    case $_behind$_word in
      ssh | */ssh) _behind=yes ;;
      yes-*) ;;
      yes*) [ -z "$(_leads_to 8 -- "$_word")" ] || return 0 ;;
    esac
  done
  return 1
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

# Only once OrbStack runs, because any call of orbctl starts it. The PATH of a hook or of a service may lack its folder. One that
# hangs is ended after 20 seconds, or those in _patience, or when the look itself is cut. It answers into a file: a child of it could
# hold a pipe open.
_ask_orbctl() (
  exec 2>/dev/null
  _orbctl=
  for _one in "$(command -v orbctl)" "$HOME/.orbstack/bin/orbctl" "${LOADING_DOCK_ROOT:-}/usr/local/bin/orbctl" "${LOADING_DOCK_ROOT:-}/opt/homebrew/bin/orbctl"; do
    if [ -f "$_one" ] && [ -x "$_one" ]; then _orbctl=$_one; break; fi
  done
  [ -n "$_orbctl" ] && _heard=$(mktemp -d) || exit 1
  _naps= _asked=
  # The plain rm may be one that refuses in a look.
  trap '[ -s "$_heard/ended" ] || kill -9 "$(cat "$_heard/number")" $_naps || :; wait $_asked || :; command -p rm -rf "${_heard:?}"' EXIT
  trap 'exit 1' HUP INT TERM
  # Whoever answers ends the sleep, so none stays behind.
  sleep "${_patience:-20}" >/dev/null &
  _naps=$!
  (
    "$_orbctl" "$@" </dev/null > "$_heard/said" &
    echo $! > "$_heard/number"
    _asked_ended=0
    wait $! || _asked_ended=$?
    echo $_asked_ended > "$_heard/ended"
    kill $_naps || :
  ) >/dev/null &
  _asked=$!
  wait $_naps || :
  [ -s "$_heard/ended" ] || exit 1
  cat "$_heard/said"
  exit "$(cat "$_heard/ended")"
)

# docker_machine   the same four words for the virtual machine in which the docker of this computer works, by the context that is
# chosen, and without one by whose docker it is. OrbStack may start with any call that leads to it, so docker itself is not asked.
docker_machine() {
  # "run" has a function of that name.
  _at=$(unset -f docker 2>/dev/null; command -v docker) || { echo elsewhere; return; }
  # In the order in which docker itself goes by them.
  case ${DOCKER_HOST:-} in
    '') _context=${DOCKER_CONTEXT:-$(sed -n 's/.*"currentContext" *: *"\([^"]*\)".*/\1/p' "${DOCKER_CONFIG:-$HOME/.docker}/config.json" 2>/dev/null | sed -n 1p)} ;;
    */.orbstack/*) _context=orbstack ;;
    unix:///var/run/docker.sock) _context=default ;;
    *) _context=other ;;
  esac
  case $_context in
    orbstack) ;;
    '' | default)
      _hops=0
      while [ -L "$_at" ] && [ $_hops -lt 9 ]; do
        _hops=$((_hops + 1))
        _to=$(readlink "$_at")
        case $_to in /*) _at=$_to ;; *) _at=${_at%/*}/$_to ;; esac
      done
      case $_at in */OrbStack.app/* | */.orbstack/*) ;; *) echo elsewhere; return ;; esac ;;
    *) echo elsewhere; return ;;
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

# _is_there <word after ssh>   for the line that "asks_machine" gives to another program: fails while nobody may connect. Concierge and
# Mail Room wait 10 seconds for it, and end it hard then, so two calls of an orbctl that hangs have to fit in.
_is_there() {
  _patience=4
  case $(machine "$1") in on | elsewhere) ;; *) return 1 ;; esac
}

# _while_on <word after ssh> <words…>   what a job with "while" runs.
_while_on() {
  _state=$(machine "$1")
  case $_state in
    on | elsewhere) shift; exec /usr/bin/env "$@" ;;
  esac
  echo "Nothing ran: $(_left_alone "$_state" "$1")"
}
