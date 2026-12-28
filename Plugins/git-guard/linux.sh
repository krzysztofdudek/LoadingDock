up() {
  printf '%s\n' "$words" > "$CACHE/words"
  printf '%s\n' "$allow" > "$CACHE/allow"
  lay "$CACHE/words" "$CONFIG/words"
  lay "$CACHE/allow" "$CONFIG/allow"
  rm "$CACHE/words" "$CACHE/allow"
  lay "$PLUGIN/git.sh" "$PROGRAM/git.sh"
  launcher git sh "$PROGRAM/git.sh" "$CONFIG" "$ai_signature"
}

check() {
  printf '%s\n' "$allow" | awk -F '|' 'NF && (NF < 3 || $3 ~ /^[ \t]*$/) { exit 1 }' ||
    broken "an exception does not say what, for which repository and why" "write it as: what | owner/name or * | why"
}
