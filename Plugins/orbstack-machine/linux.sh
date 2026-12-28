# Only a machine of OrbStack. ready.sh holds all that needs root, and the person, or their agent, types its line.
# ORB_ROOT is empty on a real machine. The tests put their throwaway folder there, and sudo does not hand it on.
_lib=${ORB_ROOT:-}/usr/local/lib/loading-dock

up() {
  orbstack || { not_orbstack; return 1; }
  cp "$PLUGIN/note.md" "$CACHE/note"
  if [ -f "$PLUGIN/person.md" ]; then
    printf '\n**From the person**\n\n' >> "$CACHE/note"
    cat "$PLUGIN/person.md" >> "$CACHE/note"
  fi
  lay "$CACHE/note" .oma/loading-dock/data/machine.md
  if ! diff -r "$PLUGIN/hook" "$PROGRAM" >/dev/null 2>&1; then
    rm -rf "${PROGRAM:?}"
    cp -R "$PLUGIN/hook" "$PROGRAM"
  fi
  agent_plugin orbstack-machine
}

check() {
  orbstack || { not_orbstack; return 0; }
  extra=$(mounted)
  if [ -d "${ORB_ROOT:-}/mnt/mac/Applications" ]; then
    waits "$COMPUTER is no separate machine: it sees all files of the Mac, and can start programs there. On the Mac: orb config set machine.$(uname -n).isolated true, then orb restart $(uname -n), which stops all work there"
  elif [ -n "$extra" ]; then
    waits "$COMPUTER sees more of the Mac than its folders say: $extra. On the Mac: orb config set machine.$(uname -n).mounts '<the folders, with commas>', then orb restart $(uname -n). Or add them to the setting folders"
  fi
  opened=$(printf '%s\n' "$open" | tr '\n' ' ' | sed 's/ *$//')
  # It goes into a line for root.
  case $opened in *[!0-9.:\ ]*) broken "the setting open cannot be \"$opened\"" "write each as a port of the Mac, or as address:port"; return ;; esac
  # shellcheck disable=SC2086
  found=$(sh "$PLUGIN/ready.sh" look $opened)
  missing=$(printf '%s\n' "$found" | sed -n 's/^missing //p' | awk '!seen[$0]++' | tr '\n' ',' | sed 's/,$//; s/,/, /g')
  [ -z "$missing" ] ||
    waits "$COMPUTER is not ready yet ($missing). Type on $COMPUTER: sudo sh '$PLUGIN/ready.sh' on${opened:+ $opened}"
  again=$(printf '%s\n' "$found" | sed -n 's/^restart //p' | tr '\n' ',' | sed 's/,$//; s/,/, /g')
  [ -z "$again" ] || [ -n "$missing" ] ||
    waits "Restart $COMPUTER, on the Mac: orb restart $(uname -n). It stops all work there. Only then these count: $again"
  printf '%s\n' "$found" | sed -n 's/^person //p' > "$CACHE/person"
  while IFS= read -r line; do waits "On $COMPUTER $line"; done < "$CACHE/person"
}

off() {
  [ ! -f "$_lib/ready.sh" ] ||
    did "what was set as administrator stays. To undo that, type on $COMPUTER: sudo sh $_lib/ready.sh off"
  undo
}

orbstack() { case $(uname -r) in *orbstack*) ;; *) return 1 ;; esac; }

not_orbstack() { broken "$COMPUTER is not a machine of OrbStack, so nothing was changed" "take orbstack-machine off its card"; }

# The folders of the Mac that are mounted here and are not in the setting, nor inside one that is.
mounted() {
  awk '$2 == "/mnt/mac" || index($2, "/mnt/mac/") == 1 { print $2 }' "${ORB_ROOT:-}/proc/mounts" 2>/dev/null |
    sed 's/\\040/ /g' |
    while IFS= read -r at; do
      at=${at#/mnt/mac}
      printf '%s\n' "$folders" | {
        while IFS= read -r one; do
          one=${one%/}
          case $one in
            '') continue ;;
            '~/'*) case $at in /Users/*/"${one#??}" | /Users/*/"${one#??}"/*) exit 0 ;; esac ;;
            *) case $at in "$one" | "$one"/*) exit 0 ;; esac ;;
          esac
        done
        printf '%s\n' "${at:-all of it}"
      }
    done | tr '\n' ' ' | sed 's/ $//'
}
