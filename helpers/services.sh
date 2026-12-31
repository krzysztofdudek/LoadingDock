# --- services ---------------------------------------------------------------------------------------------------------

# Only a file counts: a shell would name its own "true" too. LOADING_DOCK_ROOT is empty on a real computer. The tests put
# their folder there, so that no program of the computer they run on counts.
_on_path() ( # name, PATH
  IFS=:
  set -f
  for _folder in $2; do
    _root=
    case $_folder in /usr/* | /bin | /opt/homebrew/*) _root=${LOADING_DOCK_ROOT:-} ;; esac
    case $_folder in
      /*) [ -f "$_root$_folder/$1" ] && [ -x "$_root$_folder/$1" ] && { printf '%s\n' "$_folder/$1"; exit 0; } ;;
    esac
  done
  exit 1
)

# By the folder that it really lies in: fnm names one of its own for each session. A plugin that has cut PATH for a
# moment keeps the one of the run in _searched.
_found_here() {
  _found=$(_on_path "$1" "${_searched:-$PATH}") || return 1
  _folder=$(cd -P "${_found%/*}" 2>/dev/null && pwd -P) || return 1
  printf '%s/%s\n' "$_folder" "${_found##*/}"
}

# _reach <note> <plain PATH> <words…>   A service, and a shell that knows only the system, have a short PATH. Sets _whole
# to the path by which the program has to be named where that PATH does not find it, as with the node of nvm, and
# _at_word to the place of that word. Sets _lacks to the program where nobody finds it. $ON/reached/<note> keeps the name
# and the path, for a later run and for "plan": an empty path where nobody found it.
_reach() {
  _noted=$ON/reached/$1
  _its_path=$2
  shift 2
  _whole= _lacks= _prog= _at_word=0
  for _word; do
    _at_word=$((_at_word + 1))
    case $_word in
      PATH=*) _prog=; break ;;
      *=*) ;;
      *) _prog=$_word; break ;;
    esac
  done
  # A note of before would have "plan" look for a program that is named here no more.
  case $_prog in '' | */* | -*) [ -n "$LOOK" ] || rm -f "$_noted"; return 0 ;; esac
  if ! _on_path "$_prog" "$_its_path" >/dev/null && ! { [ -n "$LOOK" ] && grep -qsxF "$_prog" "$WORK/brings"; }; then
    # The noted one stays: two ways in may find two versions, and each "up" would start the service again.
    if { IFS= read -r _was_name && IFS= read -r _was; } 2>/dev/null < "$_noted" &&
      [ "$_was_name" = "$_prog" ] && [ -f "$_was" ] && [ -x "$_was" ]; then _whole=$_was
    elif ! _whole=$(_found_here "$_prog"); then _whole= _lacks=$_prog
    fi
  fi
  [ -n "$LOOK" ] || {
    if [ -n "$_whole$_lacks" ]; then mkdir -p "$ON/reached" && printf '%s\n' "$_prog" "$_whole" > "$_noted"
    else rm -f "$_noted"
    fi
  }
}

_say_lacks() { # what starts it
  broken "$1 starts $_lacks, which is found neither in the PATH of a service nor in that of this run" "install $_lacks on $COMPUTER, then loading-dock up $COMPUTER"
}

# A note goes with the service or the command that is made no more, or "plan" would look for its program for ever.
_forget_reached() {
  for _file in "$ON/reached"/*; do
    case ${_file##*/} in
      service-*) _line=service$_tab${_file##*/service-} ;;
      job-*) _line=job$_tab${_file##*/job-} ;;
      *) _line=file$_tab$OMA/bin/${_file##*/command-} ;;
    esac
    grep -qxF "$_line" "$ON/made" || rm -f "$_file"
  done
}

# _lay_unit <file> <where> [job]: the file of the service or the job $_unit. One of somebody is the same only while it runs, or
# is set to run. Sets _was_theirs to yes when it was, and then nothing but a change of this run has it start again.
_lay_unit() {
  _was_theirs=
  _sort=${3:-service}
  _is_there="is there already and does not run" _stopped="does not run" _runs_now="runs already, and Loading Dock did not start it" _goes_by=runs _begin_it="Start it"
  if [ $_sort = job ]; then
    _is_there="is there already and is not set to run" _stopped="is not set to run" _runs_now="is set to run already, and Loading Dock did not set it" _goes_by="is set to run" _begin_it="Set it to run"
  fi
  ! grep -qsxF "$_unit" "$ON/as-it-ran" || _was_theirs=yes
  if ! _listed "$_sort$_tab$_unit" && ! _listed "file$_tab$HOME/$2"; then
    # A yes sees what stands there written anew and started, as with one that is not the same.
    if _agreed $_sort "$_unit" && cmp -s "$1" "$HOME/$2"; then
      _keep_service "$HOME/$2" $_sort && _keep "$HOME/$2" && _replaced $_sort "$_unit" || return 1
    elif [ ! -e "$HOME/$2" ] && [ ! -L "$HOME/$2" ]; then
      # A job would end a service of its name, wherever the file of that one lies.
      if [ $_sort = job ] && ! _is_going && ! _listed "service$_tab$_unit" && _service_runs "$_unit"; then
        in_the_way "On $COMPUTER a service $_unit runs already, and Loading Dock did not start it. Take it off, or give this job another name" service "$_unit" || return 1
        differs "it runs, and not out of $(_short "$HOME/$2")"
        return 0
      fi
      if _is_going; then
        in_the_way "On $COMPUTER a $_sort $_unit $_runs_now. Take it off, or give this one another name" $_sort "$_unit" || return 1
        differs "it $_goes_by, and not out of $(_short "$HOME/$2")"
        return 0
      fi
    elif as_laid "$1" && cmp -s "$_from" "$HOME/$2"; then
      _was_theirs=yes
      if ! _is_going && ! _service_waits "$_unit"; then
        in_the_way "On $COMPUTER the $_sort $_unit $_is_there, and Loading Dock did not write it. $_begin_it, or take it off" $_sort "$_unit" || return 1
        differs "it is set up the same, and $_stopped"
        if _above=$(_link_above "$HOME/$2"); then _no_yes_behind_a_link; else _sign "$HOME/$2" "$_from" "$_unit"; fi
        return 0
      fi
      # Until an "up" comes to its end the next one has to know this too, or it starts the service again each time.
      [ -n "$LOOK" ] || [ -z "$TAKES" ] || [ $_sort = job ] || grep -qsxF "$_unit" "$ON/as-it-ran" || echo "$_unit" >> "$ON/as-it-ran"
    fi
  fi
  _lay $_sort "$1" "$2" "$_unit"
}

_is_going() { if [ $_sort = job ]; then _job_is_set "$_unit"; else _service_runs "$_unit"; fi; }

# Whether a service may go on as it runs.
_goes_on() {
  if [ -n "$_was_theirs" ]; then { [ "$CHANGED" != yes ] && ! _owed "$_unit"; } || return 1; else [ -z "$CHANGED" ] || return 1; fi
  _service_runs "$_unit" || return 1
  _pass "$_unit"
}

# How the service that a yes replaces stands, before anything of it is touched.
_keep_service() {
  [ ! -f "$ON/before/services/$_unit" ] || return 0
  mkdir -p "$ON/before/services" &&
    printf '%s\n%s\n' "$1" "$(_state_of "$1" "${2:-service}")" > "$ON/before/services/$_unit.new" &&
    mv -f "$ON/before/services/$_unit.new" "$ON/before/services/$_unit" || _not_kept "$1"
}

# What a timer starts is not started when it comes back: its timer is.
_state_of() { # file, kind
  _state_now=$(_service_state "$_unit")
  [ "$2" != job ] || [ ! -e "${1%.*}.timer" ] || [ "$1" = "${1%.*}.timer" ] || _state_now=${_state_now%runs}
  printf '%s' "$_state_now"
}

# runs <service> [address]   whether it runs, and answers at that address within 15 seconds. A look says yes. With "now" in
# place of the address it says how it is at this moment, a look too.
runs() {
  if [ "${2:-}" = now ]; then _service_runs "$1"; return; fi
  [ -z "$LOOK" ] || return 0
  _service_runs "$1" || return 1
  [ -n "${2:-}" ] || return 0
  _tries=0
  until curl -s -o /dev/null "$2" </dev/null; do
    [ $_tries -lt 15 ] || return 1
    sleep 1
    _tries=$((_tries + 1))
  done
}

# stop <service>   without a word, and it stays on the list. A look stops nothing.
stop() { [ -n "$LOOK" ] || { _stays_off "$1"; _service_off "$1"; }; }

# One that dies at once runs for a moment too, and its system starts it again and again.
_look_again() {
  if [ -n "${_lacks:-}" ]; then _say_lacks "the service $1"; _lacks=; return 0; fi
  sleep 3
  if _service_runs "$1"; then _pass "$1"; _told "started $1"; CHANGED=yes
  else
    # The noted program may be what no longer does, so the next "up" searches anew.
    rm -f "$ON/reached/service-$1"
    broken "$1 stopped right after its start" "read why, as the skill look-after says"
  fi
}

# --- jobs -------------------------------------------------------------------------------------------------------------

# job <name> <when> <words…>   starts a program again and again: at a time of the day, as 06:00, or so long after the last one,
# as 10m or 2h. Only its own change sets the timer anew, and nothing here starts the job. With "while <word after ssh>" before the
# words it does nothing as long as that is a virtual machine of this computer that is off, and ends well ("machine" in machines.sh).
job() {
  _unit=${1:-} _when=${2:-}
  # Caretaker keeps no log of a longer name.
  if ! printf '%s\n' "$_unit" | awk 'NR > 1 || length($0) > 60 || !/^[abcdefghijklmnopqrstuvwxyz0123456789][abcdefghijklmnopqrstuvwxyz0123456789-]*$/ { wrong = 1 } END { exit wrong }'; then
    broken "a job cannot be named \"$_unit\"" "in the script of $NAME give it a name of small letters, numbers and hyphens, 60 at most"
    return 1
  fi
  if ! printf '%s\n' "$_when" | awk 'NR > 1 || !/^(([01][0-9]|2[0-3]):[0-5][0-9]|[1-9][0-9]?[0-9]?[0-9]?[mh])$/ { wrong = 1 } END { exit wrong }'; then
    broken "the job $_unit cannot run at \"$_when\"" "in the script of $NAME say a time of the day, as 06:00, or how long to wait, as 10m or 2h"
    return 1
  fi
  shift 2
  _machine=
  if [ "${1:-}" = while ]; then
    _machine=${2:-}
    case $_machine in
      '' | -* | *[!A-Za-z0-9._@-]*)
        broken "the job $_unit cannot run while \"$_machine\" does" "in the script of $NAME write behind while what you type after ssh, as booth@orb"
        return 1 ;;
    esac
    shift 2
  fi
  if [ $# = 0 ]; then
    broken "the job $_unit has nothing to start" "in the script of $NAME write the program behind $_when"
    return 1
  fi
  case $_when in *:*) _every=1d ;; *) _every=$_when ;; esac
  _reach "job-$_unit" "$(_plain_path)" "$@"
  [ -z "$_lacks" ] || _say_lacks "the job $_unit"
  _lacks=
  if [ -n "$_machine" ]; then
    _machines_beside || return 1
    _at_word=$((_at_word + 5))
    set -- sh -c '. "$0" && _while_on "$@"' "$OWN/data/$NAME/machines.sh" "$_machine" "$@"
  fi
  _write_job "$@"
  if [ -n "$LOOK" ]; then
    _lay_job || return 1
    _note "job$_tab$_unit"
    _seen_as_one
    return 0
  fi
  _was_no "service$_tab$_unit" || return 1
  # After a cut the files may be new already, and the timer that is set still the old one.
  _job_stands && _job_is_set "$_unit" || grep -qsxF "$_unit" "$ON/to-set" || echo "$_unit" >> "$ON/to-set" || return 1
  _lay_job || return 1
  _note "job$_tab$_unit"
  grep -qsxF "$_unit" "$ON/to-set" || return 0
  ! _service_waits "$_unit" || return 0
  _set_job "$_unit"
  if ! _job_is_set "$_unit"; then
    broken "$_unit could not be set to run" "read what stands above, then loading-dock up $COMPUTER"
    return 0
  fi
  case $_when in *:*) did "set $_unit to run at $_when" ;; *) did "set $_unit to run every $_when" ;; esac
  _LINE=$_unit awk '$0 != ENVIRON["_LINE"]' "$ON/to-set" > "$ON/to-set.new" && mv -f "$ON/to-set.new" "$ON/to-set"
}

# A copy of machines.sh beside the plugin, because Loading Dock itself does not stand on every computer. It goes with the plugin.
_machines_beside() {
  [ -z "$LOOK" ] && ! cmp -s "$PART/machines.sh" "$ON/machines.sh" || return 0
  cp "$PART/machines.sh" "$ON/machines.sh.new" && mv -f "$ON/machines.sh.new" "$ON/machines.sh"
}

# asks_machine <word after ssh>   for a program that connects by itself and can ask a command before: prints a line for "sh -c" that
# ends with 0 while that virtual machine of this computer runs, and wakes none. Prints nothing for a computer elsewhere.
asks_machine() {
  case $(_leads_to 1 -- "$1") in in\ *) ;; *) return 0 ;; esac
  _machines_beside || return 1
  printf '. %s && _is_there %s' "$(_in_quotes "$OWN/data/$NAME/machines.sh")" "$(_in_quotes "$1")"
}

# still_looks <name> <word after ssh>   for "check": says when the copy is gone that the line of "asks_machine" reads. To the program that
# has the line the machine would look off for ever. Without the line in what this plugin wrote the word has begun to lead into a
# machine since, and the program connects to it without a look. There may be a copy all the same, for another word.
still_looks() {
  case $(_leads_to 1 -- "$2") in in\ *) ;; *) return 0 ;; esac
  if grep -rqsF "_is_there $(_in_quotes "$2")" "$ON/files" "$ON/fields"; then
    [ -s "$ON/machines.sh" ] || broken "what looks whether $1 runs is gone, so $1 is not connected" "loading-dock up $COMPUTER"
  else broken "$1 now leads to a virtual machine of $COMPUTER, which it did not at the last up. Nothing looks yet whether that machine runs, so connecting to it may start it" "loading-dock up $COMPUTER"
  fi
}

_in_quotes() { printf "'%s'" "$(printf '%s' "$1" | sed "s/'/'\\\\''/g")"; }

# Where a service becomes a job, or a job a service, the old one goes first: both have the same file, and on a Mac the same
# name, so what goes later would take the new one along.
_was_no() { [ -n "$LOOK" ] || ! _is_leaving "$1" || _off "$1"; }

# What the job runs, behind sh -c, with its name, what Caretaker hears as its interval, and the words. The unit must not have
# "caretaker run" in it: Caretaker would not go while one has, and this job runs without it too. Both know the job by the one
# name, so it stands in the log of Caretaker once. Through env, because the first word may set a variable.
_job_script() {
  printf '%s' '_every=$1; shift; _by=$HOME/.oma/bin/caretaker; [ ! -x "$_by" ] || exec "$_by" run "$0" "$_every" -- /usr/bin/env "$@"; exec /usr/bin/env "$@"'
}

# In a look the timer of a job is no thing of its own, unless it is other. A job of which one file is other is not the same.
_seen_as_one() {
  _JOB=$_unit awk -F "$_tab" '
    BEGIN { name = ENVIRON["_JOB"] }
    { line[NR] = $0; its[NR] = $2 == "job" && ($3 == name || $3 == name ".timer") && ($1 == "same" || $1 == "new") }
    $1 == "other" && $2 == "job" && ($3 == name || $3 == name ".timer") { other = 1 }
    its[NR] && $1 == "new" { comes = 1 }
    END {
      for (i = 1; i <= NR; i++) {
        if (!its[i]) print line[i]
        else if (!other && !told++) print (comes ? "new" : "same") "\tjob\t" name "\tjob " name
      }
    }' "$WORK/seen" > "$WORK/seen.one" && cat "$WORK/seen.one" > "$WORK/seen"
}
