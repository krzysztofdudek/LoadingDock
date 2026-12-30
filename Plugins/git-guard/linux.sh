# The command of the setting is another file than git-guard, and may come later than it, or never.
may_run() {
  ask=$1
  case $ask in '~/'*) ask=$HOME/${ask#'~/'} ;; esac
  case $ask in /*) [ -f "$ask" ] && [ -x "$ask" ] ;; *) ask=; return 1 ;; esac
}

asked_now() { sed -n 1p "$CONFIG/before" 2>/dev/null || :; }

not_asked_yet() {
  goes_on="git goes on without it"
  now=$(asked_now)
  if [ -n "$now" ] && may_run "$now"; then goes_on="$now is asked as before"; fi
  case $before in
    /* | '~/'*)
      if may_run "$before"; then echo "On $COMPUTER $before, the command of the setting before, is there now, and git-guard does not ask it yet: $goes_on. The next loading-dock up $COMPUTER takes it"
      else echo "On $COMPUTER $before, the command of the setting before, is not there or may not run, so git-guard does not ask it yet, and $goes_on. Once it is there, loading-dock up $COMPUTER"
      fi ;;
    *) echo "The setting before of git-guard, $before, is not a whole path, so nobody is asked by it, and $goes_on. Write it from / or ~/, then loading-dock up $COMPUTER" ;;
  esac
}

# own_places [-v]   the entries of the setting own that are the name of a host, or with -v the others.
own_places() { printf '%s\n' "$own" | grep . | LC_ALL=C grep ${1:+"$1"} -xE '[A-Za-z0-9._][A-Za-z0-9._-]*'; }

# A command that is gone would have every git refused, also that of whoever has to bring it back. It is let go here and not in
# "up", because this comes first, also when something that git-guard needs does not work.
withdraw() {
  if dropped own; then undo file "$CONFIG/own"; fi
  now=$(asked_now)
  if [ -z "$now" ] || may_run "$now"; then return 0; fi
  rm -f "$CONFIG/before"
  did "$now, which was asked before git, is not there any more or may not run, so nobody asks it"
  [ -n "$before" ] || return 0
  may_run "$before" || :
  awaits "$ask" "$(not_asked_yet)"
}

up() {
  printf '%s\n' "$words" > "$CACHE/words"
  printf '%s\n' "$allow" > "$CACHE/allow"
  lay "$CACHE/words" "$CONFIG/words"
  lay "$CACHE/allow" "$CONFIG/allow"
  rm "$CACHE/words" "$CACHE/allow"
  if own_places > "$CACHE/own"; then lay "$CACHE/own" "$CONFIG/own"; fi
  rm "$CACHE/own"
  if [ -z "$before" ]; then :
  elif may_run "$before"; then
    leans_on "$ask"
    printf '%s\n' "$before" > "$CACHE/before"
    lay "$CACHE/before" "$CONFIG/before"
    rm "$CACHE/before"
  else
    # Written now, it would refuse every git command, also of whoever has to lay the file.
    awaits "$ask" "$(not_asked_yet)"
    now=$(asked_now)
    if [ -n "$now" ] && may_run "$now"; then
      leans_on "$ask"
      knows file "$CONFIG/before"
    fi
  fi
  lay "$PLUGIN/git.sh" "$PROGRAM/git.sh"
  launcher git sh "$PROGRAM/git.sh" "$CONFIG" "$ai_signature"
}

check() {
  now=$(asked_now)
  if [ -n "$now" ] && ! may_run "$now"; then
    broken "the command of the setting before, $now, is not there or may not run, so git-guard runs no git" "put it there. Or loading-dock up $COMPUTER, and git goes on without it. When up wants something committed first, and git-guard stands in front of that git too, the person commits it in a terminal of their own"
  elif [ "$before" != "$now" ]; then waits "$(not_asked_yet)"
  fi
  others=$(own_places -v | paste -sd , -)
  [ -z "$others" ] ||
    broken "the setting own has what is no name of a host, and it does not count: $others" "write only the host, as in attic for attic:tapes.git, without a user, a port, a path or a pattern"
  printf '%s\n' "$allow" | awk -F '|' 'NF && (NF < 3 || $3 ~ /^[ \t]*$/) { exit 1 }' ||
    broken "an exception does not say what, for which repository and why" "write it as: what | owner/name or * | why"
}
