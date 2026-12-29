# The command of the setting is another file than git-guard, and may come later than it, or never.
may_run() {
  ask=$1
  case $ask in '~/'*) ask=$HOME/${ask#'~/'} ;; esac
  case $ask in /*) [ -f "$ask" ] && [ -x "$ask" ] ;; *) ask=; return 1 ;; esac
}

asked_now() { sed -n 1p "$CONFIG/before" 2>/dev/null || :; }

not_asked_yet() {
  goes_on="git goes on without it"
  [ -z "$(asked_now)" ] || goes_on="$(asked_now) is asked as before"
  case $before in
    /* | '~/'*) echo "On $COMPUTER $before, the command of the setting before, is not there or may not run, so git-guard does not ask it yet, and $goes_on. Once it is there, loading-dock up $COMPUTER" ;;
    *) echo "The setting before of git-guard, $before, is not a whole path, so nobody is asked by it, and $goes_on. Write it from / or ~/, then loading-dock up $COMPUTER" ;;
  esac
}

up() {
  printf '%s\n' "$words" > "$CACHE/words"
  printf '%s\n' "$allow" > "$CACHE/allow"
  lay "$CACHE/words" "$CONFIG/words"
  lay "$CACHE/allow" "$CONFIG/allow"
  rm "$CACHE/words" "$CACHE/allow"
  if [ -n "$before" ] && [ "$before" != "$(asked_now)" ] && ! may_run "$before"; then
    # Written now, it would refuse every git command, also of whoever has to lay the file.
    awaits "$ask" "$(not_asked_yet)"
    [ -z "$(asked_now)" ] || _note "file$_tab$CONFIG/before"
  elif [ -n "$before" ]; then
    printf '%s\n' "$before" > "$CACHE/before"
    lay "$CACHE/before" "$CONFIG/before"
    rm "$CACHE/before"
  fi
  lay "$PLUGIN/git.sh" "$PROGRAM/git.sh"
  launcher git sh "$PROGRAM/git.sh" "$CONFIG" "$ai_signature"
}

check() {
  now=$(asked_now)
  [ -z "$now" ] || may_run "$now" ||
    broken "the command of the setting before, $now, is not there or may not run, so git-guard runs no git" "put it there, or take before out of the settings and loading-dock up $COMPUTER"
  [ "$before" = "$now" ] || waits "$(not_asked_yet)"
  printf '%s\n' "$allow" | awk -F '|' 'NF && (NF < 3 || $3 ~ /^[ \t]*$/) { exit 1 }' ||
    broken "an exception does not say what, for which repository and why" "write it as: what | owner/name or * | why"
}
