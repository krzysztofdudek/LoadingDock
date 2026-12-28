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
  # One that the person installed themselves stays theirs, wherever it lies.
  if by_hand; then theirs; return 0; fi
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
  archive "https://github.com/krzysztofdudek/Stenographer/releases/download/v$version/stenographer-$version-macos-arm64.tar.gz" "$sum"
  # Laid first: by it an "up" that was cut knows its own Stenographer again.
  launcher stenographer "$own"
  # After the launcher: settings put back beside no launcher would look like those of a hand install.
  if [ -d "$kept" ] && ! holds_files "$CONFIG"; then act "" config_back; fi
  if [ "$(cat "$stamp" 2>/dev/null)" != "$sum" ]; then
    act "Stenographer $version, its models and its service, by its own up" install_it || return 1
  elif ! "$own" check >/dev/null 2>&1; then
    act "" install_it again || return 1
  fi
  agent_plugin stenographer
}

listed_here() { _listed "file$_tab$HOME/.oma/bin/stenographer"; }

holds_files() { [ -n "$(find "$1" ! -type d ! -name .DS_Store 2>/dev/null | head -n 1)" ]; }

# The folder that launchd starts Stenographer from, when it is another one than here.
elsewhere() {
  sed -n 's|.*<string>\(.*\)/program/Stenographer\.app/Contents/MacOS/Stenographer</string>.*|\1|p' "$job" 2>/dev/null | grep -vxF "$place" | head -n 1
}

by_hand() {
  other=$(elsewhere) || :
  if [ -n "$other" ] && [ -e "$other/program/stenographer" ]; then own=$other/program/stenographer; return 0; fi
  [ -e "$own" ] && ! listed_here
}

# After its own off the settings lie where Loading Dock would call them in the way, and say to move them anywhere.
left_by_hand() { ! listed_here && [ -f "$place/.stenographer" ] && { holds_files "$place/config" || [ -d "$place/cache/models" ]; }; }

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
  if by_hand; then mend="stenographer up, by its own command at $(_short "$own")"; fi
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
  # One installed by hand that no "up" has seen yet: what goes with a plugin would take its program. One in another
  # folder is not in the way, and ours goes as always.
  if by_hand && [ "$own" = "$place/program/stenographer" ]; then
    echo "  stenographer: Stenographer was installed by hand on $COMPUTER. Take it off the way it came first"
    return 1
  fi
  if [ -e "$place/program/current/off" ]; then
    ended=0
    said=$(bash "$place/program/current/off" 2>&1 </dev/null) || ended=$?
    if [ $ended != 0 ]; then
      # Nothing went, and nothing of it is moved.
      [ $ended != 75 ] || said="$said When the meeting is over, loading-dock up $COMPUTER takes it off"
      echo "  stenographer: $said"
      return 1
    fi
    did "stopped Stenographer and took its program away"
  fi
  keep_config
  undo
}
