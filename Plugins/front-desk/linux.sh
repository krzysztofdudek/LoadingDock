# Until 0.1.9 Front Desk kept its settings in ~/.config/front-desk, and this plugin before 0.0.7 put a link there.
old=$HOME/.config/front-desk
from=https://github.com/krzysztofdudek/FrontDesk
unit=front-desk
unit_file=${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user/front-desk.service

# The page has no login, so it is open only while desk.json keeps out everybody that the card keeps out. A computer that the
# card no longer has reaches the desk through the same port, and the desk forgets it only when "up" sets it up anew.
withdraw() {
  left=
  [ "$talks" = true ] || stop_word talks || left=yes
  [ "$yes_everywhere" = true ] || stop_word yes_everywhere || left=yes
  shut_page
  [ -z "$left" ]
}

shut_page() {
  made door > /dev/null || return 0
  if [ "$COMPUTER" = "$desk_on" ] && made door "$(page_port)" && ! dropped computers; then
    if shut_for; then
      ! holds_list || return 0
    # Nobody can look the names up now, and they are those of before.
    elif [ "$(was no_page_for)" = "$no_page_for" ]; then return 0
    fi
  fi
  close_doors "the page closed first, because not everybody is kept from it yet who must not see it"
}

# Takes "talks" or "yes_everywhere" out of computer.json. The service reads the file before each round, and the command each time,
# so nothing needs a new start. One that somebody wrote by hand is not on the list, and stays.
stop_word() {
  made field "$CONFIG/computer.json" "$1" || return 0
  # Front Desk talks with nobody while it cannot read the file, but would again once that is mended.
  if ! value_of "$CONFIG/computer.json" "$1" >/dev/null 2>&1; then
    broken "$(short "$CONFIG/computer.json") cannot be read, so nothing in it was changed" "mend the file with the person, then loading-dock up $COMPUTER"
    return 1
  fi
  act "" undo field "$CONFIG/computer.json" "$1"
}

up() {
  held=
  shut_for || return 1
  if in_old_place; then
    waits "On $COMPUTER there is a Front Desk that keeps its files where one before 0.1.9 did, as $(short "$old") shows. One that Loading Dock set up is renewed by an up of Loading Dock 0.0.33, and until then its page stays closed. Any other one moves them when it is renewed in its own way to 0.1.9 or newer and its service starts once. Then loading-dock plan $COMPUTER"
    return 1
  fi
  case $stood in
    '' | [0-9]*.[0-9]*) ;;
    *) broken "the setting stood cannot be \"$stood\"" "write the version that ran there last, such as \"0.1.17\", under front-desk"; return 1 ;;
  esac
  if of_another_tool; then another_stands; return; fi
  other_service || return 1
  settings_back || return 1
  area_here
  ! is_ours || same_page || return 1
  was_is=
  ! stands_already || was_is=$(version_at "$PROGRAM") || was_is=
  # Read before it takes the place of what stands. In a look it lies aside anyway.
  if [ -n "$LOOK" ]; then
    fetch "$from" "$version"
    comes=$(version_at "$PROGRAM") || comes=
  else
    comes=$(fetch "$from" "$version" aside) || return 1
    comes=$(version_at "$comes") || comes=
  fi
  version_fits || return 1
  [ -n "$LOOK" ] || fetch "$from" "$version"
  launcher front-desk node "$PROGRAM/src/programs/front-desk.ts"
  # The link that versions 0.0.27 to 0.0.33 laid in the place of another command.
  keep_link "$HOME/.local/bin/front-desk"
  if ! is_ours; then
    changed=
    act "" setup_line --desk "$page" --name "$COMPUTER" --area "$AREA"
    [ -z "$changed" ] || did "set up this computer for the desk at $page"
  fi
  if [ "$talks" = true ]; then
    [ -n "$held" ] || fields "$CONFIG/computer.json" talks true || return 1
  elif says_talks && ! made field "$CONFIG/computer.json" talks; then
    waits "$(by_hand_talks)"
    held=yes
  fi
  if [ "$yes_everywhere" = true ] && [ -z "$held" ]; then fields "$CONFIG/computer.json" yes_everywhere true || return 1; fi
  if [ "$COMPUTER" = "$desk_on" ]; then desk; else serve; fi
  agent_plugin front-desk
  [ -z "$held" ] || return 1
  [ -n "$LOOK" ] || rm -f "$ON/moving"
}

# The usual port of https is not written.
page_port() {
  host=${page#*://}
  case $host in *:*) echo "${host##*:}" ;; *) echo 443 ;; esac
}

# Behind the door a desk that was taken over may have another port than its page.
desk_port() { if is_ours; then value_of "$DATA/desk/desk.json" port; else echo "${page##*:}"; fi; }

# --- one of another tool ------------------------------------------------------------------------------------------------
# It goes on as it is, and nothing of it is written to: of two on the same data Front Desk ends one, and nobody can tell which.

stands_already() { made command front-desk; }

# One of another tool that Loading Dock 0.0.27 to 0.0.33 has taken over. It keeps the name and the port that it had.
is_ours() { [ -n "${aside:-}" ] || made file "$CONFIG/computer.json"; }

of_another_tool() {
  ! stands_already && ! is_ours || return 1
  [ ! -e "$CONFIG/computer.json" ] || return 0
  [ -n "$(find "$DATA/desk" "$DATA/computer" -type f 2>/dev/null | sed -n 1p)" ] || return 1
  { [ -z "$(noted)" ] && [ -z "$stood" ]; } || one_runs
}

# Any of this account counts, because nobody can tell of each which data it uses.
one_runs() {
  ps -u "$(id -u)" -ww -o pid= -o args= 2>/dev/null |
    awk '/[ \/]node[^\/ ]* / && (/[ \/]src\/programs\/service\.ts( |$)/ || /\/front-desk-service( |$)/) { found = 1 } END { exit !found }'
}

another_stands() {
  for one in program config cache; do knows "$PLACE/$one"; done
  ! foreign_unit || { knows file "$unit_file"; knows service "$unit"; }
  stop="To have the one of Loading Dock, end it and what starts it, and move $(short "$PLACE") away. Its questions and answers lie in there"
  [ -e "$CONFIG/computer.json" ] || stop="$stop. Data that this plugin made can stay when no Front Desk runs any more: then write under front-desk as stood the version that ran there last, such as \"0.1.17\""
  in_the_way "On $COMPUTER in $(short "$PLACE") lies a Front Desk that Loading Dock did not set up. It goes on as it is, and nothing of the card holds for it. $stop. Then loading-dock up $COMPUTER" program "$(short "$PLACE")" || return 1
  differs "Loading Dock did not set it up. It goes on as it is, and nothing of the card holds for it"
  differs "$stop"
}

foreign_unit() { { [ -e "$unit_file" ] || [ -L "$unit_file" ]; } && ! made file "$unit_file"; }

# Sets other_unit in a look, where all else is looked at too.
other_service() {
  other_unit=
  if [ ! -e "$unit_file" ] && [ ! -L "$unit_file" ]; then return 0; fi
  if made file "$unit_file" && as_made file "$unit_file"; then return 0; fi
  other_unit="Stop the tool that laid it, end that service, and move $(short "$unit_file") away"
  in_the_way "On $COMPUTER stands a service front-desk that is not the one of Loading Dock. It goes on as it is. $other_unit. Then loading-dock up $COMPUTER" service "$unit" || return 1
  differs "it is not the one of Loading Dock, and goes on as it is. $other_unit"
  knows file "$unit_file"
  knows service "$unit"
}

# What the last "off" put aside, since the config folder goes with the plugin. A look reads it where it lies.
settings_back() {
  aside=
  one=$DATA/settings
  tries=1
  while [ -e "$one" ]; do aside=$one; tries=$((tries + 1)); one=$DATA/settings.$tries; done
  ! stands_already && [ -n "$aside" ] && [ -f "$aside/computer.json" ] && [ -z "$(find "$CONFIG" ! -type d 2>/dev/null | sed -n 1p)" ] || { aside=; return 0; }
  # A field that stands there twice cannot be read either, and Front Desk would take one of them.
  for one in talks yes_everywhere; do
    if ! value_of "$aside/computer.json" $one >/dev/null 2>&1; then
      waits "On $COMPUTER $(short "$aside/computer.json") cannot be read, so the settings of Front Desk were not put back. Mend the file with the person. Then loading-dock up $COMPUTER"
      return 1
    fi
  done
  if [ -n "$LOOK" ] && [ "$yes_everywhere" != true ] && [ "$(value_of "$aside/computer.json" yes_everywhere)" = true ]; then
    see means "" "brings yes_everywhere back with the settings of Front Desk, though the card does not say it: the agents on $COMPUTER take your words from the page and from Maya as a yes everywhere. To be without it, take yes_everywhere out of $(short "$aside/computer.json") before the up"
  fi
  act "the settings of Front Desk back out of $(short "$aside"), where they were kept" config_back
  [ -z "$LOOK" ] || CONFIG=$aside
}

config_back() {
  stands file "$(short "$CONFIG/computer.json")"
  [ ! -d "$CONFIG" ] || rmdir "$CONFIG"
  mv "$aside" "$CONFIG"
  did "put the settings of Front Desk back"
}

in_old_place() {
  if [ "$(readlink "$old")" = "$CONFIG" ] && is_ours; then return 1; fi
  [ -d "$old" ] || [ -L "$old" ] || [ -f "$DATA/desk.json" ]
}

# A card that works for no area says nothing of it. Then the one that Front Desk knows here holds.
area_here() { [ -n "$AREA" ] || AREA=$(value_of "$CONFIG/computer.json" area 2>/dev/null | tr -d '"') || AREA=; }

same_page() {
  is=$(value_of "$CONFIG/computer.json" server.address 2>/dev/null | tr -d '"') || is=
  [ "$is" != "$page" ] || return 0
  in_the_way "On $COMPUTER Front Desk asks the desk at ${is:-nothing}, and the card says $page. Write that address as page under front-desk, or mend $(short "$CONFIG/computer.json") with the person" field "$(short "$CONFIG/computer.json")" server.address || return 1
  differs "\"$is\" there, \"$page\" on the card"
}

version_at() { value_of "$1/package.json" version 2>/dev/null | tr -d '"'; }

# The version that wrote the data last. It stays with them when the plugin goes.
wrote=$DATA/version

noted() { sed -n 1p "$wrote" 2>/dev/null || :; }
note_version() { [ -z "$1" ] || [ "$(noted)" = "$1" ] || echo "$1" > "$wrote"; }

newest_of() { [ -z "$1" ] || { [ -n "$newest" ] && ! is_older "$newest" "$1"; } || newest=$1; }

# Front Desk goes back one version only, so an older one never comes in the place of a newer, nor on data that a newer one
# has written.
version_fits() {
  newest=$(noted)
  newest_of "$was_is"
  # What this plugin itself set up may go back the one version that Front Desk allows.
  if [ -n "$was_is" ] && [ "$newest" = "$was_is" ] && one_back "$comes" "$was_is"; then return 0; fi
  newest_of "$stood"
  [ -n "$newest" ] && is_older "$comes" "$newest" || return 0
  in_the_way "On $COMPUTER Front Desk $newest stands or wrote the data there, which is newer than $comes of the card. Under front-desk write as version a commit of $newest or newer" program "Front Desk $newest" || return 1
  differs "ours would be the older $comes"
}

one_back() {
  awk -v to="$1" -v from="$2" 'BEGIN {
    split(to, a, "."); split(from, b, ".")
    exit !(a[1] == b[1] && a[2] == b[2] && a[3] + 1 == b[3])
  }'
}

# serve [folder of the desk]
serve() {
  [ -z "$other_unit" ] || return 0
  [ -n "$LOOK" ] || note_version "$(version_at "$PROGRAM")"
  service front-desk node "$PROGRAM/src/programs/service.ts" "$@"
}

says_talks() { [ "$(value_of "$CONFIG/computer.json" talks 2>/dev/null)" = true ]; }

by_hand_talks() { printf '%s' "On $COMPUTER the page of Front Desk may talk with the agents, because somebody wrote \"talks\": true into $(short "$CONFIG/computer.json"), and the card does not say so. Remove it there, or write \"talks\": \"true\" under front-desk"; }

# An older one passes over the field.
least() {
  if [ "$yes_everywhere" = true ]; then echo 0.1.21
  elif [ "$talks" = true ]; then echo 0.1.14
  else echo 0.1.11
  fi
}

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
  port=$(desk_port)
  if [ -z "$held" ]; then
    set --
    while IFS= read -r one; do [ -z "$one" ] || set -- "$@" --computer "$one"; done <<END
$computers
END
    changed=
    act "" setup_line "$DATA/desk" --person "$person" --port "$port" --exactly "$@"
    [ -z "$changed" ] || did "set up the desk"
    # Not --no-page-for of setup: it writes over a list that somebody changed by hand, and off could not put it back.
    # One that holds already in a desk that was taken over stays the person's.
    [ -z "$shut" ] || [ ! -f "$file" ] || { is_ours && ! made field "$DATA/desk/desk.json" no_page_for && holds_list; } || fields "$file" no_page_for "$shut" || held=yes
  fi
  # The desk reads desk.json only when it starts. What was said above with did has it start again.
  serve "$DATA/desk"
  # It runs a moment before it answers. Front Desk notes a call for the page that comes without the address of a device, and "status" calls
  # that a fault. This one door is no part of the page.
  runs front-desk "http://127.0.0.1:$port/health" || :
  if will_hold_list && { [ -z "$held" ] || ! dropped computers; }; then door "$(page_port)" "http://127.0.0.1:$port"; fi
}

holds_list() {
  [ -n "$shut" ] && [ -f "$DATA/desk/desk.json" ] &&
    [ "$(plain "$shut")" = "$(plain "$(value_of "$DATA/desk/desk.json" no_page_for)")" ]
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
  # Its own text where that holds the same addresses in another order.
  there=$(value_of "$DATA/desk/desk.json" no_page_for 2>/dev/null) || there=
  if [ -n "$there" ] && [ "$(entries "$there")" = "$(entries "$shut")" ]; then shut=$there; fi
}

entries() { plain "$1" | tr -d '[]' | tr ',' '\n' | LC_ALL=C sort; }

check() {
  if not_asked; then ask; return; fi
  ended=0
  front-desk status --json > "$WORK/front-desk.json" 2> "$WORK/front-desk.trouble" || ended=$?
  # When it ends with more than 1 it says all of it on the other way out.
  [ -s "$WORK/front-desk.json" ] || sed -n '/^{/p' "$WORK/front-desk.trouble" > "$WORK/front-desk.json"
  if [ "$(status_field form)" != 1 ]; then
    broken "front-desk status --json on $COMPUTER gives nothing to read, as with a Front Desk older than $(least)" "under front-desk write a commit of $(least) or newer as version, or take version away. front-desk status on $COMPUTER says more"
    return
  fi
  if [ "$(status_field desk.knows_this_computer)" = false ]; then
    key=$(status_field key.public | tr -d '"')
    area_here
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
  elif says_talks && ! made field "$CONFIG/computer.json" talks; then
    waits "$(by_hand_talks)"
  fi
  if [ "$yes_everywhere" = true ]; then
    case $(status_field computer.passed_over) in
      *'"yes_everywhere"'*) broken "Front Desk on $COMPUTER is older than 0.1.21, so its agents do not take your words as a yes everywhere" "under front-desk write a commit of 0.1.21 or newer as version, or take version away" ;;
    esac
  fi
  [ $ended = 0 ] || broken "$(front-desk status 2>&1 | sed -e '/^The key of this/d' -e '/: questions go to/d' -e '/^The desk answers\.$/d' -e '/^Warning:/d' -e '/^The page does not talk with the agents/d' -e '/^The page may talk with the agents/d' -e '/^The page talks with the thread/d' -e 's/\.$//' | head -1)" "front-desk status on $COMPUTER says more"
  if shut_for && [ -n "$shut" ] && ! holds_list; then
    broken "a device of the setting no_page_for has another address in the private network now" "loading-dock up $COMPUTER"
  fi
}

# Nothing for a field that is not there, such as one under a null.
status_field() { value_of "$WORK/front-desk.json" "$1" 2>/dev/null || :; }

off() {
  # Loading Dock deletes config behind this, and with it the settings of a Front Desk that is not its own.
  if [ -e "$CONFIG/computer.json" ] && ! stands_already && ! is_ours; then
    waits "Left $(short "$PLACE"), which holds a Front Desk that Loading Dock did not set up. Move it away, or keep front-desk on the card"
    return 1
  fi
  taking=
  ! is_ours || taking=yes
  # It reads the settings that would go. An earlier Loading Dock that was cut may have left it.
  if { [ -n "$taking" ] && foreign_unit; } || { [ -f "$unit_file" ] && made file "$unit_file" && ! as_made file "$unit_file"; }; then
    waits "Left Front Desk on $COMPUTER, because the service of another tool still runs it. Stop that tool, end that service, and move $(short "$unit_file") away. Then loading-dock up $COMPUTER"
    return 1
  fi
  # The settings of a desk that was taken over are kept and come back, and a yes of ours must not come back with them.
  if [ -n "$taking" ] && made field "$CONFIG/computer.json" yes_everywhere; then
    if ! value_of "$CONFIG/computer.json" yes_everywhere >/dev/null 2>&1; then
      waits "Left Front Desk on $COMPUTER, because $(short "$CONFIG/computer.json") cannot be read, and yes_everywhere would stay in it. Mend the file with the person. Then loading-dock up $COMPUTER"
      return 1
    fi
    stop_word yes_everywhere || return 1
  fi
  # In a desk that was taken over the list of who must not see the page stays, whoever wrote it, and so does all else.
  [ -z "$taking" ] || for one in "$ON/made" "$ON/now"; do
    [ ! -f "$one" ] || { grep -v "^field$_tab" "$one" > "$one.new" || :; mv "$one.new" "$one"; }
  done
  undo
  [ "$(readlink "$old")" != "$CONFIG" ] || rm "$old"
  [ -n "$taking" ] || return 0
  rm -f "$ON/moving"
  [ -d "$CONFIG" ] || return 0
  aside=$DATA/settings
  tries=1
  while [ -e "$aside" ]; do tries=$((tries + 1)); aside=$DATA/settings.$tries; done
  mkdir -p "$DATA"
  mv "$CONFIG" "$aside"
  did "kept the settings of Front Desk in $(short "$aside"). Its key, its questions and its answers stay in $(short "$DATA")"
}
