# What the scripts of the plugins may call, the same on both systems. What differs lies in linux.sh and mac.sh.
#
# A plugin's settings are variables here too, with small letters. So every name in this folder that is not a function
# begins with _ or has capitals, or it would overwrite one of them.

_tab=$(printf '\t')

# --- what a script says -----------------------------------------------------------------------------------------------

did()    { CHANGED=yes; printf '  %s: %s\n' "$NAME" "$1"; }
broken() { printf 'broken\t%s. To mend it: %s\n' "$1" "$2" >> "$ANSWER"; }
waits()  { printf 'waits\t%s\n' "$1" >> "$ANSWER"; }
have()   { command -v "$1" >/dev/null 2>&1; }

# A path the way a person writes it: ~/.config.
_short() {
  case $1 in
    "$HOME"/*) printf '~%s' "${1#"$HOME"}" ;;
    *) printf '%s' "$1" ;;
  esac
}

# Whether a line of the list is there from before, or from this run.
_listed() { grep -qsxF "$1" "$ON/made" "$ON/now"; }

# --- the list of what was made ----------------------------------------------------------------------------------------
# One line for each thing, such as "service<tab>front-desk". It is written before the thing is made, so a cut leaves
# nothing that is on no list. "now" is the list of this run, "made" that of the runs before.

_note() {
  grep -qxF "$1" "$ON/now" 2>/dev/null || printf '%s\n' "$1" >> "$ON/now"
}

_made() {
  cat "$ON/now" "$ON/made" 2>/dev/null | awk '!seen[$0]++ { line[++n] = $0 } END { while (n) print line[n--] }'
}

_split() {
  _kind=${1%%"$_tab"*}
  _thing=${1#*"$_tab"}
  case $_thing in
    *"$_tab"*) _more=${_thing#*"$_tab"}; _thing=${_thing%%"$_tab"*} ;;
    *) _more= ;;
  esac
}

# Whether a thing of the list is there.
_there() {
  _split "$1"
  case $_kind in
    file) [ -e "$_thing" ] ;;
    service) _service_runs "$_thing" ;;
    door) _door_is_open "$_thing" ;;
    agent) ! have "$_thing" || agent "$_thing" there "${_more%"$_tab"*}" "${_more#*"$_tab"}" </dev/null 2>/dev/null ;;
    *) true ;;
  esac
}

# Takes one thing of the list off.
_take() {
  _split "$1"
  case $_kind in
    file)
      [ -e "$_thing" ] || return 0
      if _is_ours "$_thing"; then
        rm -f "$_thing"
        rmdir "$(dirname "$_thing")" 2>/dev/null || :
        did "deleted $(_short "$_thing")"
      else
        did "left $(_short "$_thing"), because somebody has changed it"
      fi ;;
    service) _service_off "$_thing"; did "stopped $_thing" ;;
    door) ! _door_is_open "$_thing" || { _door_off "$_thing"; did "closed port $_thing"; } ;;
    agent)
      have "$_thing" || return 0
      agent "$_thing" off "$PROGRAM" "${_more%"$_tab"*}" "${_more#*"$_tab"}" </dev/null >/dev/null 2>&1 || :
      did "took ${_more#*"$_tab"} out of $_thing" ;;
  esac
}

undo() {
  _made > "$CACHE/undo"
  while IFS= read -r _line; do _take "$_line"; done < "$CACHE/undo"
}

# --- files ------------------------------------------------------------------------------------------------------------
# Beside the list lies a copy of every file as it was written. A file that differs from its copy is somebody else's by now.

_is_ours() {
  cmp -s "$1" "$ON/files$1" || cmp -s "$1" "$ON/files$1.next"
}

lay() {
  _to=$2
  case $_to in /*) ;; *) _to=$HOME/$_to ;; esac
  if [ -e "$_to" ] || [ -L "$_to" ]; then
    if ! _listed "file$_tab$_to"; then
      waits "On $COMPUTER $(_short "$_to") is there already, and Loading Dock did not write it. Take it in, or move it away"
      return 1
    elif ! _is_ours "$_to"; then
      waits "On $COMPUTER somebody has changed $(_short "$_to"). Take the change in, or move the file away"
      return 1
    fi
  fi
  _note "file$_tab$_to"
  _copy=$ON/files$_to
  if [ -f "$_to" ] && cmp -s "$1" "$_to"; then
    [ ! -f "$_copy.next" ] || { cp "$1" "$_copy"; rm "$_copy.next"; }
    return 0
  fi
  # The copy comes first and under a second name, so that a cut leaves a file that equals one of the two.
  mkdir -p "$(dirname "$_to")" "$(dirname "$_copy")"
  cp "$1" "$_copy.next"
  cp "$1" "$_to.new"
  [ ! -x "$1" ] || chmod +x "$_to.new"
  mv -f "$_to.new" "$_to"
  mv -f "$_copy.next" "$_copy"
  did "wrote $(_short "$_to")"
}

launcher() {
  _name=$1
  shift
  {
    echo '#!/bin/sh'
    printf 'exec'
    for _word; do printf " '%s'" "$(printf '%s' "$_word" | sed "s/'/'\\\\''/g")"; done
    printf ' "$@"\n'
  } > "$CACHE/$_name.launcher"
  chmod +x "$CACHE/$_name.launcher"
  lay "$CACHE/$_name.launcher" ".local/bin/$_name"
}

# Whether this computer has a command of that name from somebody else.
taken() {
  _at=$(command -v "$1") || return 1
  ! _listed "file$_tab$_at"
}

# --- bringing things --------------------------------------------------------------------------------------------------

fetch() {
  if [ ! -d "$PROGRAM/.git" ]; then
    rm -rf "$PROGRAM" "$PROGRAM.new"
    git clone -q "$1" "$PROGRAM.new" </dev/null
    mv "$PROGRAM.new" "$PROGRAM"
  fi
  if ! git -C "$PROGRAM" cat-file -e "$2^{commit}" 2>/dev/null; then
    git -C "$PROGRAM" fetch -q "$1" "+refs/heads/*:refs/remotes/origin/*" --tags </dev/null
  fi
  _wanted=$(git -C "$PROGRAM" rev-parse "$2^{commit}")
  if [ "$(cat "$PROGRAM/.git/loading-dock" 2>/dev/null)" != "$_wanted" ]; then
    git -C "$PROGRAM" checkout -q --force --detach "$_wanted"
    echo "$_wanted" > "$PROGRAM/.git/loading-dock"
    did "brought $1 at $2"
  fi
}

archive() {
  [ -n "$2" ] || { broken "nobody wrote down the sum of $1" "add it to the settings of $NAME"; return 1; }
  [ "$(cat "$PROGRAM/.archive" 2>/dev/null)" != "$2" ] || return 0
  curl -fsSL "$1" -o "$CACHE/archive" </dev/null
  _sum=$(_sum_of "$CACHE/archive")
  if [ "$_sum" != "$2" ]; then
    printf '  %s: the sum of what came is "%s", and "%s" was written down\n' "$NAME" "$_sum" "$2"
    broken "$1 is not the file it should be" "leave it, and tell the person that this address gives out something else than before"
    return 1
  fi
  rm -rf "$PROGRAM.new" "$PROGRAM.open"
  mkdir -p "$PROGRAM.open"
  case $1 in
    *.zip) unzip -q "$CACHE/archive" -d "$PROGRAM.open" </dev/null ;;
    *) tar -xzf "$CACHE/archive" -C "$PROGRAM.open" ;;
  esac
  # Some makers put all into one folder, and some do not.
  _only=$(ls -A "$PROGRAM.open")
  if [ -d "$PROGRAM.open/$_only" ]; then mv "$PROGRAM.open/$_only" "$PROGRAM.new"; rmdir "$PROGRAM.open"
  else mv "$PROGRAM.open" "$PROGRAM.new"
  fi
  echo "$2" > "$PROGRAM.new/.archive"
  rm -rf "$PROGRAM" "$CACHE/archive"
  mv "$PROGRAM.new" "$PROGRAM"
  did "brought $1"
}

installer() {
  curl -fsSL "$2" -o "$CACHE/installer" </dev/null
  _note installer
  if ! "$1" "$CACHE/installer" </dev/null > "$CACHE/installer.txt" 2>&1; then
    broken "the installer from $2 failed" "read $(_short "$CACHE/installer.txt") on $COMPUTER, then loading-dock up $COMPUTER"
    return 1
  fi
  did "ran the installer from $2"
}

# Whether this plugin ran an installer. What was there before it stays when the plugin goes.
brought() { _listed installer; }

# --- services ---------------------------------------------------------------------------------------------------------

# One that dies at once runs for a moment too, and its system starts it again and again.
_look_again() {
  sleep 3
  if _service_runs "$1"; then did "started $1"
  else broken "$1 stopped right after its start" "read why, as the skill look-after says"
  fi
}

# --- agent programs ---------------------------------------------------------------------------------------------------

_some_agent() {
  for _agent in $AGENTS; do
    if have "$_agent"; then return 0; fi
  done
  waits "There is no agent program on $COMPUTER that could take $1. Name one in its sets, such as claude-code"
  return 1
}

agent_plugin() {
  _market=$(awk -v file="$PROGRAM/.claude-plugin/marketplace.json" -f "$TOOLS/json.awk" -f "$TOOLS/marketplace.awk")
  _some_agent "$1"
  for _agent in $AGENTS; do
    have "$_agent" || continue
    _line="agent$_tab$_agent$_tab$_market$_tab$1"
    if ! _listed "$_line" && _there "$_line"; then
      waits "On $COMPUTER $_agent has the agent plugin $1 already, and Loading Dock did not put it there. Take it out of $_agent, when this one may stand in its place"
      return 1
    fi
    _note "$_line"
    if [ -z "$CHANGED" ] && _there "$_line"; then continue; fi
    agent "$_agent" add "$PROGRAM" "$_market" "$1" </dev/null > "$CACHE/$_agent.txt" 2>&1 || :
    if _there "$_line"; then
      did "gave $1 to $_agent"
    else
      broken "$_agent did not take the agent plugin $1" "read $(_short "$CACHE/$_agent.txt") on $COMPUTER"
    fi
  done
}

skill() {
  _some_agent "$1"
  for _agent in $AGENTS; do
    have "$_agent" || continue
    (cd "$PLUGIN" && find "$1" -type f) > "$CACHE/skill"
    while IFS= read -r _file; do lay "$PLUGIN/$_file" "$(agent "$_agent" skills)/$_file"; done < "$CACHE/skill"
  done
}

# --- the private network ----------------------------------------------------------------------------------------------

in_network() { _tailscale status >/dev/null 2>&1; }

door() {
  if ! _listed "door$_tab$1" && _door_is_open "$1"; then
    waits "On $COMPUTER port $1 is open already, and Loading Dock did not open it. Close it, or choose another one"
    return 1
  fi
  _note "door$_tab$1"
  ! _door_is_open "$1" || return 0
  if ! in_network; then
    waits "$COMPUTER is not in the private network yet, so nobody else reaches port $1"
    return 0
  fi
  # Where the network does not allow this yet, Tailscale shows a link and waits for good.
  _tailscale serve --bg --https="$1" "$2" </dev/null > "$CACHE/door.txt" 2>&1 &
  _number=$!
  (sleep 20; kill $_number) >/dev/null 2>&1 &
  wait $_number 2>/dev/null || :
  kill $! 2>/dev/null || :
  if _door_is_open "$1"; then did "opened port $1 to the private network. Its first visit can take a minute, for the certificate"
  elif grep -qi 'denied' "$CACHE/door.txt"; then waits "Type on $COMPUTER: sudo tailscale set --operator=$(id -un). Then loading-dock up $COMPUTER"
  else waits "Tailscale has not opened port $1 on $COMPUTER. It says: $(tr -s '\n\t ' ' ' < "$CACHE/door.txt")"
  fi
}

# Only the lines that begin a share: what stands under them names the local port. The usual port of https is not written.
_door_is_open() {
  _port=":$1"
  [ "$1" != 443 ] || _port="(:443)?"
  _tailscale serve status 2>/dev/null | grep -qE "^(\|-- )?(https|tcp)://[^ /:]+$_port([ /]|\$)"
}
_door_off()     { _tailscale serve --https="$1" off </dev/null >/dev/null 2>&1; }
