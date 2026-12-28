# Until 0.1.9 Front Desk kept its settings in ~/.config/front-desk, and an older one of this plugin put a link there.
old=$HOME/.config/front-desk

# The page has no login, so it is open only while desk.json keeps out everybody that the card keeps out. A computer that the
# card no longer has reaches the desk through the same port, and the desk forgets it only when "up" sets it up anew.
withdraw() {
  left=
  [ "$talks" = true ] || stop_talks || left=yes
  shut_page
  [ -z "$left" ]
}

shut_page() {
  _made | grep -q "^door$_tab" || return 0
  if [ "$COMPUTER" = "$desk_on" ] && _listed "door$_tab${page##*:}" && ! dropped computers; then
    if shut_for; then
      ! holds_list || return 0
    # Nobody can look the names up now, and they are those of before.
    elif [ "$(was no_page_for)" = "$no_page_for" ]; then return 0
    fi
  fi
  close_doors "the page closed first, because not everybody is kept from it yet who must not see it"
}

# The field by which the page talks with the agents here. The service reads computer.json before each round, so it needs no
# new start. One that somebody wrote by hand is not on the list, and stays.
stop_talks() {
  _listed "$talks_field" || return 0
  # Front Desk talks with nobody while it cannot read the file, but would again once that is mended.
  if ! says_what >/dev/null 2>&1; then _unreadable "$CONFIG/computer.json"; return 1; fi
  act "" _take "$talks_field"
}

up() {
  held=
  case $talks in
    true | false) ;;
    *) broken "the setting talks cannot be \"$talks\"" "write \"true\" or \"false\" under front-desk"; return 1 ;;
  esac
  shut_for || return 1
  if by_hand; then
    waits "On $COMPUTER there is a Front Desk already, which Loading Dock did not set up. Ask whether it stays or goes"
    return 1
  fi
  fetch https://github.com/krzysztofdudek/FrontDesk "$version"
  launcher front-desk node "$PROGRAM/src/programs/front-desk.ts"
  move_old
  changed=
  act "" setup_line --desk "$page" --name "$COMPUTER" --area "$AREA"
  [ -z "$changed" ] || did "set up this computer for the desk at $page"
  if [ "$talks" = true ]; then
    [ -n "$held" ] || fields "$CONFIG/computer.json" talks true || return 1
  elif says_talks && ! _listed "$talks_field"; then
    waits "$(by_hand_talks)"
    held=yes
  fi
  if [ "$COMPUTER" = "$desk_on" ]; then desk; else service front-desk node "$PROGRAM/src/programs/service.ts"; fi
  agent_plugin front-desk
  [ -z "$held" ]
}

talks_field="field$_tab$CONFIG/computer.json${_tab}talks"

says_what() { _get field "$CONFIG/computer.json" talks; }
says_talks() { [ "$(says_what 2>/dev/null)" = true ]; }

by_hand_talks() { printf '%s' "On $COMPUTER the page of Front Desk may talk with the agents, because somebody wrote \"talks\": true into $(_short "$CONFIG/computer.json"), and the card does not say so. Remove it there, or write \"talks\": \"true\" under front-desk"; }

# Older than 0.1.14 it passes over the field talks.
least() { if [ "$talks" = true ]; then echo 0.1.14; else echo 0.1.11; fi; }

# A line that front-desk refuses changes nothing. The service still has to run, so up goes on and fails at its end.
# Sets changed to yes when front-desk says that it wrote something, also when it ends with a failure.
setup_line() {
  ended=0
  said=$(front-desk setup "$@" 2>&1) || ended=$?
  case "
$said
" in *"
Changed: yes
"*) changed=yes ;; esac
  if [ $ended != 0 ]; then
    waits "On $COMPUTER Front Desk did not take the settings. It says: $(printf '%s\n' "$said" | grep -v '^Changed: ' | tr '\n' ' ')"
  elif ! printf '%s\n' "$said" | grep -q '^Changed: '; then
    waits "On $COMPUTER Front Desk is older than $(least). Under front-desk write a commit of $(least) or newer as version, or take version away"
  else
    return 0
  fi
  held=yes
}

desk() {
  file=$DATA/desk/desk.json
  if [ -z "$held" ]; then
    set --
    while IFS= read -r one; do [ -z "$one" ] || set -- "$@" --computer "$one"; done <<END
$computers
END
    changed=
    act "" setup_line "$DATA/desk" --person "$person" --port "${page##*:}" --exactly "$@"
    [ -z "$changed" ] || did "set up the desk"
    # Not --no-page-for of setup: it writes over a list that somebody changed by hand, and off could not put it back.
    [ -z "$shut" ] || [ ! -f "$file" ] || fields "$file" no_page_for "$shut" || held=yes
  fi
  # The desk reads desk.json only when it starts. What was said above with did has it start again.
  service front-desk node "$PROGRAM/src/programs/service.ts" "$DATA/desk"
  # It runs a moment before it answers.
  runs front-desk "http://127.0.0.1:${page##*:}" || :
  if will_hold_list && { [ -z "$held" ] || ! dropped computers; }; then door "${page##*:}" "http://127.0.0.1:${page##*:}"; fi
}

holds_list() {
  [ -n "$shut" ] && [ -f "$DATA/desk/desk.json" ] &&
    [ "$(_plain "$shut")" = "$(_plain "$(_get field "$DATA/desk/desk.json" no_page_for)")" ]
}

# In a look desk.json is not written yet.
will_hold_list() { if [ -n "$LOOK" ]; then [ -n "$shut" ]; else holds_list; fi; }

not_asked() { [ "$COMPUTER" = "$desk_on" ] && [ "$no_page_for" = "not asked" ] && case $page in https:*) ;; *) false ;; esac; }

ask() {
  waits "On $COMPUTER the page of Front Desk opens for nobody until you say which computers must not see it, such as a client's or another person's. Under front-desk write \"no_page_for\": their names as tailscale status gives them, such as [\"Booth\"], or [] when every computer may see it. Then loading-dock up $COMPUTER"
}

# Sets shut to the list for desk.json, or to nothing while the person was not asked. A page at localhost takes no list.
shut_for() {
  shut=
  [ "$COMPUTER" = "$desk_on" ] && [ "$no_page_for" != "not asked" ] || return 0
  case $page in https:*) ;; *) return 0 ;; esac
  if [ -z "$no_page_for" ]; then shut="[]"; return 0; fi
  if ! in_network; then
    waits "$COMPUTER is not in the private network yet, so the devices of no_page_for have no addresses there"
    return 1
  fi
  if ! said=$(addresses_of front-desk no_page_for "$no_page_for"); then waits "$said"; return 1; fi
  shut="[$(printf '%s\n' "$said" | awk 'NF { printf "%s\"%s\"", sep, $0; sep = ", " }')]"
}

# A Front Desk that somebody installed: a folder or a note at the old place, or settings that no run of this plugin wrote.
by_hand() {
  [ "$(readlink "$old")" != "$CONFIG" ] || return 1
  [ -e "$old" ] || [ -L "$old" ] || { [ -e "$CONFIG/computer.json" ] && ! _listed "file$_tab$HOME/.oma/bin/front-desk"; }
}

# What an older version of this plugin left: the files of the computer behind the link, and those of the desk loose in
# data. The link goes last, so that the next up finishes what a cut left.
move_old() {
  linked=
  [ "$(readlink "$old")" != "$CONFIG" ] || linked=yes
  loose=
  for one in "$DATA"/*; do
    case ${one##*/} in desk | computer) ;; *) [ ! -e "$one" ] || loose=yes ;; esac
  done
  [ -z "$linked$loose" ] || act "the files of Front Desk where its new version keeps them" move_files
}

move_files() {
  _service_off front-desk
  if [ -n "$linked" ]; then
    mkdir -p "$PLACE/data"
    mkdir -p -m 700 "$PLACE/data/computer"
    for one in "$CONFIG"/*; do
      case ${one##*/} in computer.json | wording.json) ;; *) [ ! -e "$one" ] || mv "$one" "$PLACE/data/computer/" ;; esac
    done
  fi
  if [ -n "$loose" ]; then
    mkdir -p -m 700 "$DATA/desk"
    for one in "$DATA"/*; do
      case ${one##*/} in desk | computer) ;; *) mv "$one" "$DATA/desk/" ;; esac
    done
  fi
  [ -z "$linked" ] || rm "$old"
  did "moved the files of Front Desk to where its new version keeps them"
}

check() {
  if not_asked; then ask; return; fi
  ended=0
  front-desk status --json > "$WORK/front-desk.json" 2>/dev/null || ended=$?
  if [ "$(status_field form)" != 1 ]; then
    broken "front-desk status --json on $COMPUTER gives nothing to read, as with a Front Desk older than $(least)" "under front-desk write a commit of $(least) or newer as version, or take version away. front-desk status on $COMPUTER says more"
    return
  fi
  if [ "$(status_field desk.knows_this_computer)" = false ]; then
    key=$(status_field key.public | tr -d '"')
    broken "the desk does not know $COMPUTER" "write \"$COMPUTER=$key@$AREA\" on the card of $desk_on, in the list computers of front-desk. Then loading-dock up $desk_on"
    return
  fi
  if [ "$(status_field page.opens_for_nobody)" = '"no-list"' ]; then
    [ "$COMPUTER" != "$desk_on" ] || ask
    return
  fi
  if [ "$talks" = true ]; then
    case $(status_field computer.passed_over) in
      *'"talks"'*) broken "Front Desk on $COMPUTER is older than 0.1.14, so the page does not talk with its agents" "under front-desk write a commit of 0.1.14 or newer as version, or take version away" ;;
    esac
  elif says_talks && ! _listed "$talks_field"; then
    waits "$(by_hand_talks)"
  fi
  [ $ended = 0 ] || broken "$(front-desk status 2>&1 | sed -e '/^The key of this/d' -e '/: questions go to/d' -e '/^The desk answers\.$/d' -e '/^Warning:/d' -e '/^The page does not talk with the agents/d' -e '/^The page may talk with the agents/d' -e '/^The page talks with the thread/d' -e 's/\.$//' | head -1)" "front-desk status on $COMPUTER says more"
  if shut_for && [ -n "$shut" ] && ! holds_list; then
    broken "a device of the setting no_page_for has another address in the private network now" "loading-dock up $COMPUTER"
  fi
}

# Nothing for a field that is not there, such as one under a null.
status_field() { _get field "$WORK/front-desk.json" "$1" 2>/dev/null || :; }

off() {
  # Loading Dock deletes config behind this, and with it the settings of a Front Desk that is not its own.
  if ! _listed "file$_tab$HOME/.oma/bin/front-desk" && [ -e "$CONFIG/computer.json" ]; then
    did "left $(_short "$PLACE"), which holds a Front Desk that Loading Dock did not set up. Move it away, or keep front-desk on the card"
    return 1
  fi
  undo
  [ "$(readlink "$old")" != "$CONFIG" ] || rm "$old"
}
