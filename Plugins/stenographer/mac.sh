# Stenographer lays its own program into ~/.oma/stenographer/program and swaps it there, so its release lies elsewhere.
PROGRAM=$CACHE/release
place=$HOME/.oma/stenographer
own=$place/program/stenographer
stamp=$place/cache/installed
# Loading Dock deletes the settings of a plugin that goes. Its meetings stay, and without the settings they are no use.
# So the whole folder takes another name beside its place: one step, that is done or not, and never half a copy.
kept=$place/config-kept
job=$HOME/Library/LaunchAgents/oma.stenographer.plist

up() {
  if [ "$(uname -m)" != arm64 ]; then
    waits "Stenographer needs a Mac with Apple silicon. Take stenographer off the card of $COMPUTER"
    return 1
  fi
  # One in another folder stays the person's.
  if in_another_folder; then theirs; return 0; fi
  took=
  if by_hand; then
    took=look
    for one in program config cache; do knows "$place/$one"; done
  fi
  if left_by_hand; then
    aside="mv config config-kept"
    [ ! -e "$kept" ] || aside="mv config-kept config-older-$$ && $aside"
    holds_files "$place/config" || aside=:
    waits "On $COMPUTER lies what a Stenographer that was installed by hand left. To go on with its settings, type there: cd ~/.oma/stenographer && $aside && rm -rf cache (its models come again). Then loading-dock up $COMPUTER"
    return 1
  fi
  if ! launchctl print "gui/$(id -u)" >/dev/null 2>&1; then
    waits "Sign in at the screen of $COMPUTER. A Mac starts Stenographer only for somebody who is signed in there"
    return 1
  fi
  # In a look too it brings the release, with which the one that stands here is compared.
  archive "$(address "$version")" "$sum" $took
  now_at=$(cat "$stamp" 2>/dev/null) || now_at=
  if [ -n "$took" ]; then take_in || return 1
  elif [ "$now_at" != "$sum" ]; then not_newer || return 1
  fi
  # Laid first: by it an "up" that was cut knows its own Stenographer again.
  launcher stenographer "$own"
  # After the launcher: settings put back beside no launcher would look like those of a hand install.
  if [ -d "$kept" ] && ! holds_files "$CONFIG"; then act "" config_back; fi
  if [ "$now_at" != "$sum" ]; then
    comes="Stenographer $version, its models and its service, by its own up"
    case $now_at in *.*) comes="Stenographer $version in place of $now_at, by its own up, which starts it again" ;; esac
    act "$comes" install_it || return 1
  # Its own up may start it again, so one that is taken over just now is left as it runs. "check" says what it lacks.
  elif [ -z "$took" ] && ! "$own" check >/dev/null 2>&1; then
    act "" install_it again || return 1
  fi
  for one in "$place/cache/before" "$CACHE/before"; do [ ! -d "$one" ] || EARLIER=$one; done
  agent_plugin stenographer
  rm -rf "$CACHE/before" "$CACHE/before.tar.gz"
}

address() { echo "https://github.com/krzysztofdudek/Stenographer/releases/download/v$1/stenographer-$1-macos-arm64.tar.gz"; }

listed_here() { _listed "file$_tab$HOME/.oma/bin/stenographer"; }

holds_files() { [ -n "$(find "$1" ! -type d ! -name .DS_Store 2>/dev/null | head -n 1)" ]; }

# The folder that launchd starts Stenographer from, when it is another one than here.
elsewhere() {
  sed -n 's|.*<string>\(.*\)/program/Stenographer\.app/Contents/MacOS/Stenographer</string>.*|\1|p' "$job" 2>/dev/null | grep -vxF "$place" | head -n 1
}

in_another_folder() {
  other=$(elsewhere) || :
  [ -n "$other" ] && [ -e "$other/program/stenographer" ] || return 1
  own=$other/program/stenographer
}

is_ours() { grep -qsF "file$_tab$(_short "$place/program")$_tab" "$ON/taken"; }

# One that its own "up" put here, and that no "up" of Loading Dock has taken over yet.
by_hand() { [ -e "$own" ] && ! listed_here && ! is_ours; }

# --- one that the person installed here -------------------------------------------------------------------------------
# It stays where it stands and as it runs. It is a release when its files are those that the release lists in SHA256SUMS. The
# list is not in what was installed, so the archive of that version is brought once more, to be read and never run.

take_in() {
  now_at=$(version_here)
  release=$PROGRAM
  if [ "$now_at" != "$version" ]; then
    release=$CACHE/before
    rm -rf "$release"
    mkdir -p "$release"
    if [ -z "$now_at" ]; then
      changed "it does not say its version"
      return
    fi
    if ! curl -fsSL "$(address "$now_at")" -o "$CACHE/before.tar.gz" </dev/null || ! tar -xzf "$CACHE/before.tar.gz" -C "$release" --strip-components 1; then
      in_the_way "On $COMPUTER stands Stenographer $now_at, installed by hand, and its release could not be brought to compare it with. It stays as it is. Is the network up? Then loading-dock up $COMPUTER. When there is no release $now_at, it was built from a working copy" \
        file "$(_short "$place/program")" || return 1
      differs "the release $now_at did not come"
      now_at=$sum
      return
    fi
  fi
  differing=$(unlike "$release")
  if [ -n "$differing" ]; then
    changed "$differing is not as in the release $now_at"
    return
  fi
  if [ "$now_at" != "$version" ] && ! earlier "$now_at" "$version"; then newer; return; fi
  if ! grep -qsF "<string>$place/program/Stenographer.app/Contents/MacOS/Stenographer</string>" "$job" || ! _service_runs oma.stenographer; then
    in_the_way "On $COMPUTER the Stenographer that was installed by hand does not run. Type there: $(_short "$own") up. Then loading-dock up $COMPUTER" service oma.stenographer || return 1
    now_at=$sum
    differs "it does not run"
    return
  fi
  [ "$now_at" != "$version" ] || now_at=$sum
  # The note comes before the list: a cut in between has all of this done again.
  [ -n "$LOOK" ] || echo "$now_at" > "$stamp"
  stands service oma.stenographer
  stands file "$(_short "$place/program")"
}

version_here() { sed -n 's/^ *"version": *"\([0-9][0-9.]*\)".*/\1/p' "$place/program/current/package.json" 2>/dev/null | head -n 1; }

earlier() {
  awk -v one="$1" -v two="$2" 'BEGIN {
    split(one, a, "."); split(two, b, ".")
    for (i = 1; i <= 3; i++) if (a[i] + 0 != b[i] + 0) exit !(a[i] + 0 < b[i] + 0)
    exit 1
  }'
}

# Prints the first file by which what stands here is not the release in the folder $1. Its "up" copies a part of the release.
unlike() {
  for one in current/. ./Stenographer.app; do
    (cd "$place/program/${one%/*}" 2>/dev/null && find "${one##*/}" ! -type d ! -name .DS_Store ! -path '*/__pycache__/*' -exec shasum -a 256 {} +) || :
  done | awk -v list="$1/SHA256SUMS" '
    BEGIN { while ((getline line < list) > 0) sum[substr(line, 67)] = substr(line, 1, 64) }
    {
      file = substr($0, 67)
      sub(/^\.\//, "", file)
      has[file] = 1
      if (!(file in sum) || sum[file] != substr($0, 1, 64)) { print file; wrong = 1; exit }
    }
    END {
      if (wrong) exit
      for (file in sum) if (file ~ /^(src|speech|Stenographer\.app)\// || file ~ /^(package\.json|up|check|off)$/)
        if (!(file in has)) { print file; exit }
    }'
}

# What stands in the way. A look goes on behind it, and names no renewal of what stays.
changed() {
  in_the_way "On $COMPUTER Stenographer was installed by hand, and it is no release as its maker gave it out: it was built from a working copy, or somebody changed it. To let the one of Loading Dock stand in its place, type there: bash ~/.oma/stenographer/program/current/off. Settings and meetings stay. Then loading-dock up $COMPUTER, which says how the settings come along. To keep yours, take stenographer off the card" \
    file "$(_short "$place/program")" || return 1
  now_at=$sum
  differs "$1"
}

newer() {
  in_the_way "On $COMPUTER stands Stenographer $(version_here), installed by hand, and the card names the earlier $version. Write for stenographer the version $(version_here) and the sum that its release names" \
    file "$(_short "$place/program")" || return 1
  now_at=$sum
  differs "it is at $(version_here), which is newer than $version"
}

# One of ours that somebody has renewed by hand since the last "up". The way back to an older version goes through the card.
not_newer() {
  there=$(version_here)
  [ -n "$there" ] && earlier "$version" "$there" && [ "$there" != "$(was version)" ] || return 0
  newer
}

# After its own off the settings lie where Loading Dock would call them in the way, and say to move them anywhere.
left_by_hand() { [ ! -e "$own" ] && ! listed_here && ! is_ours && [ -f "$place/.stenographer" ] && { holds_files "$place/config" || [ -d "$place/cache/models" ]; }; }

config_back() {
  # What Loading Dock made is empty here.
  rm -f "$CONFIG/.DS_Store"
  [ ! -d "$CONFIG" ] || rmdir "$CONFIG"
  mv "$kept" "$CONFIG"
  did "put the settings back"
}

keep_config() {
  holds_files "$CONFIG" || return 0
  # Older ones are not written over. They are there only when somebody laid new settings by hand.
  if [ -e "$kept" ]; then
    n=1
    while [ -e "$kept-$n" ]; do n=$((n + 1)); done
    mv "$kept" "$kept-$n"
  fi
  mv "$CONFIG" "$kept"
  did "kept the settings in $(_short "$kept")"
}

# It finishes what was cut, and leaves alone what is up to date. With "again" it is the "up" of what stands here: the person
# may have brought a newer one by now, which stays until the card names another version.
install_it() {
  ended=0
  from=$PROGRAM/up
  [ -z "${1:-}" ] || [ ! -e "$place/program/current/up" ] || [ ! -e "$place/program/Stenographer.app/Contents/MacOS/Stenographer" ] || from=$place/program/current/up
  said=$(bash "$from" 2>&1 </dev/null) || ended=$?
  last=$(printf '%s\n' "$said" | awk 'NF { line = $0 } END { print line }')
  case $ended in
    0) ;;
    75)
      waits "On $COMPUTER a meeting is being recorded or written down, so Stenographer stays as it is. When it is over, loading-dock up $COMPUTER"
      return 1 ;;
    *)
      broken "${last:-its up ended with $ended and said nothing}" "what this line names, then loading-dock up $COMPUTER"
      return 1 ;;
  esac
  echo "$sum" > "$stamp"
  case $said in
    *"Stenographer is running."*)
      if [ "$from" = "$PROGRAM/up" ]; then did "installed Stenographer $version and started it"; else did "started Stenographer"; fi ;;
  esac
}

# It prints a line for each thing. FAIL is for an agent, YOU for the person.
check() {
  mend="loading-dock up $COMPUTER"
  if in_another_folder || by_hand; then mend="stenographer up, by its own command at $(_short "$own")"; fi
  ended=0
  said=$("$own" check 2>&1) || ended=$?
  [ $ended != 0 ] || return 0
  if [ $ended != 1 ] && [ $ended != 3 ]; then
    broken "stenographer check ended with $ended" "$mend"
    return 0
  fi
  printf '%s\n' "$said" | while IFS= read -r line; do
    case $line in
      # Only the person can do that, in its window.
      "FAIL  failed meetings"*) waits "On $COMPUTER, for Stenographer, ${line#FAIL  }" ;;
      "FAIL  "*) broken "${line#FAIL  }" "stenographer check on $COMPUTER says it again. Where it names up: $mend" ;;
      "YOU   "*) waits "On $COMPUTER, for Stenographer, ${line#YOU   }. Where it names up: $mend" ;;
    esac
  done
}

off() {
  # What goes with a plugin would take the program of one that was not taken over.
  if by_hand; then
    waits "Stenographer was installed by hand on $COMPUTER. Take it off the way it came first"
    return 1
  fi
  if [ -e "$place/program/current/off" ]; then
    ended=0
    said=$(bash "$place/program/current/off" 2>&1 </dev/null) || ended=$?
    if [ $ended != 0 ]; then
      # Nothing went, and nothing of it is moved.
      if [ $ended = 75 ]; then waits "$said When the meeting is over, loading-dock plan $COMPUTER, then loading-dock up $COMPUTER takes it off"
      else echo "  stenographer: $said"
      fi
      return 1
    fi
    did "stopped Stenographer and took its program away"
  fi
  keep_config
  undo
}
