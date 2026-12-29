up() {
  printf '%s\n' "$words" > "$CACHE/words"
  printf '%s\n' "$allow" > "$CACHE/allow"
  lay "$CACHE/words" "$CONFIG/words"
  lay "$CACHE/allow" "$CONFIG/allow"
  rm "$CACHE/words" "$CACHE/allow"
  if [ -n "$before" ]; then
    printf '%s\n' "$before" > "$CACHE/before"
    lay "$CACHE/before" "$CONFIG/before"
    rm "$CACHE/before"
  fi
  lay "$PLUGIN/git.sh" "$PROGRAM/git.sh"
  launcher git sh "$PROGRAM/git.sh" "$CONFIG" "$ai_signature"
}

check() {
  case $before in
    '') ;;
    /* | '~/'*)
      ask=$before
      case $ask in '~/'*) ask=$HOME/${ask#'~/'} ;; esac
      [ -f "$ask" ] && [ -x "$ask" ] ||
        broken "the command of the setting before, $before, is not there or may not run, so git-guard runs no git" "put it there, or take before out of the settings and loading-dock up $COMPUTER" ;;
    *) broken "the setting before is not a whole path, so git-guard runs no git" "write it from / or ~/, or take it out, and loading-dock up $COMPUTER" ;;
  esac
  printf '%s\n' "$allow" | awk -F '|' 'NF && (NF < 3 || $3 ~ /^[ \t]*$/) { exit 1 }' ||
    broken "an exception does not say what, for which repository and why" "write it as: what | owner/name or * | why"
}
