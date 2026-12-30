# What the scripts of the plugins may call, the same on both systems. What differs lies in linux.sh and mac.sh.
#
# A plugin's settings are variables here too, with small letters. So every name in this folder that is not a function
# begins with _ or has capitals, or it would overwrite one of them.
#
# A plugin calls a function without a _ alone. Nothing in this folder and in "programs" calls one of short, value_of, plain, made,
# as_made, says, stop, is_older, stays_on, yes_to and in_time: a script that stands on a computer from before may
# have a function of that name for itself. And each function with a _ that such a script calls keeps its name and its meaning.

_tab=$(printf '\t')
_trial=

# --- what a script says -----------------------------------------------------------------------------------------------

# CHANGED has a service start again. It is "before" when "up" did not end the last time or has another version now, and
# "yes" when this run has changed something. What a running service cannot have read yet is only told.
did()    { CHANGED=yes; _owe; _told "$1"; }
_told()  { [ -n "$LOOK" ] || printf '  %s: %s\n' "$NAME" "$1"; }
says()   { _told "$1"; }
broken() { printf 'broken\t%s. To mend it: %s\n' "$1" "$2" >> "$ANSWER"; }
waits()  { printf 'waits\t%s\n' "$1" >> "$ANSWER"; }

# awaits <file> "<sentence>"   for "up" of a plugin that works without the file, all but one setting. It ends well then, what needs
# the plugin does not wait, and "plan" says when the file is there and may run. "check" of the plugin has to say the sentence too.
awaits() {
  if [ -n "$LOOK" ]; then waits "$2"; else printf '%s\n' "$1" "$2" > "$ON/awaits"; fi
}

# leans_on <file>   for "up": a setting works with this file of somebody else. When the same "up" takes it away, the plugin is
# asked once more, "withdraw" first, and "plan" says when it is gone.
leans_on() { [ -n "$LOOK" ] || printf '%s\n' "$1" > "$ON/leans"; }

# _stops_after_20 <number> [signal]   stops a program that takes too long. Start it in the background. The sleep goes with it, or it
# would stay behind for as long.
_stops_after_20() {
  trap 'kill $_sleeps 2>/dev/null; exit 0' TERM
  sleep 20 &
  _sleeps=$!
  wait $_sleeps
  kill "${2:--TERM}" "$1"
}

# _call_off <number>   ends the one that would have stopped what took too long. The bash of a Mac tells of a child that was
# killed, also in a script, unless somebody waits for it with its errors sent away.
_call_off() {
  kill "$1" 2>/dev/null || :
  wait "$1" 2>/dev/null || :
}

# in_time <program> <words…>   runs a program in the home, and ends it after 20 seconds. Then it returns more than 128.
in_time() {
  (cd "$HOME" && exec "$@") </dev/null &
  _number=$!
  (_stops_after_20 $_number -9) >/dev/null 2>&1 &
  _ended=0
  wait $_number 2>/dev/null || _ended=$?
  _call_off $!
  return $_ended
}

# A service that was taken over goes on as it runs, so a change before it has to be remembered when "up" is cut in between.
# "owes" stands beside the list until "up" comes to its end, with the services that have read all of it by now.
_owe() {
  [ -z "$LOOK" ] || return 0
  [ ! -f "$ON/now" ] || printf '%s\n' ${_passed:-} > "$ON/owes"
}
_owed() { [ -f "$ON/owes" ] && ! grep -qxF "$1" "$ON/owes"; }
_pass() {
  _passed="${_passed:-} $1"
  [ ! -f "$ON/owes" ] || echo "$1" >> "$ON/owes"
}

# In a look also what an earlier plugin, or this one, would bring. An installer brings what was just looked for in vain.
have() {
  if command -v "$1" >/dev/null 2>&1; then return 0; fi
  [ -n "$LOOK" ] || return 1
  _lacked=$1
  grep -qsxF "$1" "$WORK/brings"
}

# act "<what comes>" <function> [words]: a change that no helper makes. A look only names it. One that stays inside the
# plugin's own folder in ~/.oma meets nobody, so its words are empty, and a look says nothing.
act() {
  if [ -n "$LOOK" ]; then
    [ -z "$1" ] || grep -qsF "new$_tab$_tab$1$_tab" "$WORK/seen" || see new "" "$1"
    return 0
  fi
  shift
  "$@"
}

# was <setting>: its value at the last "up" that came to its end. Fails when nobody knows it.
was() (
  _from=$ON/worked
  if [ ! -f "$ON/now" ]; then
    [ -f "$ON/made" ] || exit 1
    _from=$ON/settings
  fi
  [ -f "$_from" ] || exit 1
  unset "$1"
  . "$_from"
  eval "printf '%s\n' \"\${$1-}\""
)

# dropped <setting>: whether an entry that a list had at the last "up" that came to its end is not in it any more.
dropped() {
  was "$1" > "$WORK/was" || return 1
  eval "printf '%s\n' \"\$$1\"" > "$WORK/is"
  awk -v is="$WORK/is" 'BEGIN { while ((getline line < is) > 0) has[line] = 1 } $0 != "" && !($0 in has) { gone = 1 } END { exit !gone }' "$WORK/was"
}

# A path the way a person writes it: ~/.config.
_short() {
  case $1 in
    "$HOME"/*) printf '~%s' "${1#"$HOME"}" ;;
    *) printf '%s' "$1" ;;
  esac
}

short() { _short "$1"; }

# Whether a line of the list is there from before, or from this run.
_listed() { grep -qsxF "$1" "$ON/made" "$ON/now"; }

# --- what a setting may say -------------------------------------------------------------------------------------------
# only <setting> <value> <word>…     the value is empty or one of the words
# number <setting> <value>           the value is empty or a whole number

only() {
  _setting=$1
  _given=$2
  shift 2
  [ -n "$_given" ] || return 0
  for _word; do [ "$_given" != "$_word" ] || return 0; done
  broken "the setting $_setting cannot be \"$_given\"" "leave it empty, or write one of: $*"
  return 1
}

number() {
  case $2 in *[!0-9]*) broken "the setting $1 cannot be \"$2\"" "write a whole number, or leave it empty"; return 1 ;; esac
}
