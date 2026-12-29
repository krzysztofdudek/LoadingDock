# Until 0.1.9 Front Desk kept its settings in ~/.config/front-desk, and an older one of this plugin put a link there.
old=$HOME/.config/front-desk
unit=front-desk
unit_file=${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user/front-desk.service
their_command=$HOME/.local/bin/front-desk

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
  if [ "$COMPUTER" = "$desk_on" ] && _listed "door$_tab$(page_port)" && ! dropped computers; then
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
  if in_old_place; then
    waits "On $COMPUTER there is a Front Desk that keeps its files in $(_short "$old"), as before 0.1.9. Renew it in its own way to 0.1.9 or newer and let its service start once, which moves them. Then loading-dock plan $COMPUTER"
    return 1
  fi
  taking=
  if { by_hand && ! is_ours; } || [ -f "$ON/moving" ]; then taking=yes; fi
  fetch https://github.com/krzysztofdudek/FrontDesk "$version"
  if [ -n "$taking" ]; then take_in || return 1; fi
  lay_command
  if is_ours; then computer_fits || return 1
  elif [ -z "$taking" ]; then
    move_old
    changed=
    act "" setup_line --desk "$page" --name "$COMPUTER" --area "$AREA"
    [ -z "$changed" ] || did "set up this computer for the desk at $page"
  fi
  if [ "$talks" = true ]; then
    [ -n "$held" ] || fields "$CONFIG/computer.json" talks true || return 1
  elif says_talks && ! _listed "$talks_field"; then
    waits "$(by_hand_talks)"
    held=yes
  fi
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
desk_port() {
  if [ -n "$taking" ] || is_ours; then _get field "$DATA/desk/desk.json" port; else echo "${page##*:}"; fi
}

# --- one that somebody else put here -----------------------------------------------------------------------------------
# Its settings and its data stay where they lie. Its service and its command go after a yes, are kept, and do not come back
# with "off": what a newer version has written, the older program may not read. "moving" beside the list says until the end of
# "up" to what the yes was, so that a cut in between needs none again.

by_hand() { [ -e "$CONFIG/computer.json" ] && ! _listed "file$_tab$HOME/.oma/bin/front-desk"; }

is_ours() { grep -qsF "file$_tab$(_short "$CONFIG/computer.json")$_tab" "$ON/taken"; }

# Front Desk itself leaves a file under the old name when it has moved.
in_old_place() { [ "$(readlink "$old")" != "$CONFIG" ] && { [ -d "$old" ] || [ -L "$old" ]; }; }

# Changes nothing before all of it fits.
take_in() {
  [ -L "$CONFIG" ] || knows "$CONFIG"
  computer_fits || return 1
  if says_talks && [ "$talks" != true ] && ! _listed "$talks_field"; then
    in_the_way "$(by_hand_talks)" field "$(_short "$CONFIG/computer.json")" talks || return 1
    differs "it is true there, and false on the card"
  fi
  key_fits || return 1
  desk_fits || return 1
  runs_once || return 1
  version_fits || return 1
  [ -n "$LOOK" ] || [ -f "$ON/moving" ] || {
    : > "$ON/moving.new"
    ! _agreed command "$(_short "$their_command")" || echo command >> "$ON/moving.new"
    ! _agreed service "$unit" || echo service >> "$ON/moving.new"
    mv "$ON/moving.new" "$ON/moving"
  } || return 1
  # Behind that note, or after a cut these would pass for taken over already.
  stays "$CONFIG"/*
  stays "$DATA/computer"
  [ "$COMPUTER" != "$desk_on" ] || stays "$DATA/desk"
}

# Without words behind it "plan" does not name it among what goes with the plugin.
stays() {
  for one; do
    [ -e "$one" ] || continue
    if [ -z "$LOOK" ]; then _take_row "file$_tab$(_short "$one")$_tab"; else stands file "$(_short "$one")"; fi
  done
}

# other_there <file> <field> <what it says> <what the card says> <what to do>
other_there() {
  in_the_way "On $COMPUTER the Front Desk that stands there has $2 other than the card, in $(_short "$1"): $3 there, $4 on the card. $5" field "$(_short "$1")" "$2" || return 1
  differs "$3 there, $4 on the card"
}

computer_fits() {
  its=$CONFIG/computer.json
  if ! _get field "$its" form > /dev/null 2>&1; then
    in_the_way "On $COMPUTER $(_short "$its") cannot be read. Mend it with the person" file "$(_short "$its")" || return 1
    differs "it cannot be read"
    return 0
  fi
  one_field server.address "$page" "Write that address as page under front-desk, or have that computer ask at the other desk" || return 1
  one_field name "$COMPUTER" "The desk knows the computer by that name. Give the card the same one" || return 1
  if [ "$COMPUTER" = "$desk_on" ] || [ -n "$(_get field "$its" area)" ]; then
    one_field area "$AREA" "Name that area on the card of $COMPUTER, or mend it there" || return 1
  fi
}

one_field() { # field, what the card says, what to do
  is=$(_plain "$(_get field "$its" "$1")")
  [ "$is" = "$(quoted "$2")" ] || other_there "$its" "$1" "${is:-nothing}" "$(quoted "$2")" "$3"
}

# With another key the desk would not know the computer, and "setup" would make one.
key_fits() {
  key=$(_get field "$CONFIG/computer.json" server.key_file | tr -d '"')
  case $key in
    '~/.config/front-desk/'*) key=$DATA/computer/${key##*/} ;;
    '~/'*) key=$HOME/${key#'~/'} ;;
  esac
  [ ! -f "$key" ] || return 0
  in_the_way "On $COMPUTER the key by which the desk knows it is not at $(_short "$key"), which $(_short "$CONFIG/computer.json") names. Bring it back, or move that file away to begin anew" file "$(_short "$key")" || return 1
  differs "it is not there"
}

# What desk.json says, a line each: port, address, person, and a computer as the card writes it.
desk_says() {
  cat > "$WORK/desk.awk" <<'END'
{ text = text $0 "\n" }
END {
  if (!read_json(text, 1)) exit 1
  print "port\t" VALUE[1, "port"]
  print "address\t" VALUE[1, "address"]
  for (i = 1; i <= COUNT[1, "people"]; i++) if (VALUE[1, "people." i ".runs_the_page"] == "true") print "person\t" VALUE[1, "people." i ".name"]
  for (i = 1; i <= COUNT[1, "computers"]; i++) {
    at = "computers." i "."
    print "computer\t" VALUE[1, at "name"] "=" VALUE[1, at "key"] "@" VALUE[1, at "area"]
  }
}
END
  LC_ALL=C awk -f "$TOOLS/json.awk" -f "$WORK/desk.awk" "$DATA/desk/desk.json" > "$WORK/desk.says" 2>/dev/null
}

desk_line() { sed -n "s/^$1$_tab//p" "$WORK/desk.says"; }

desk_fits() {
  its=$DATA/desk/desk.json
  beside=$(_get field "$DATA/computer/beside.json" desk 2>/dev/null | tr -d '"') || beside=
  if [ -n "$beside" ] && [ -f "$beside/desk.json" ] && ! [ "$beside" -ef "$DATA/desk" ]; then
    in_the_way "On $COMPUTER the desk lies in $(_short "$beside"), and Loading Dock runs one only out of $(_short "$DATA/desk"). End its service, move the folder there, with all that is in it, and have its service start it there" folder "$(_short "$beside")" || return 1
    differs "the desk would have to lie in $(_short "$DATA/desk")"
    return 0
  fi
  if [ "$COMPUTER" != "$desk_on" ]; then
    [ -e "$its" ] || return 0
    in_the_way "On $COMPUTER there is a desk of Front Desk, and the card names $desk_on as desk_on. Name $COMPUTER there, or move $(_short "$DATA/desk") away when that desk is over" file "$(_short "$its")" || return 1
    differs "the card has the desk on $desk_on"
    return 0
  fi
  if [ ! -e "$its" ]; then
    in_the_way "On $COMPUTER a Front Desk stands without a desk, and the card names $COMPUTER as desk_on. Name the computer of the desk there. When there is none yet, move $(_short "$CONFIG/computer.json") away" file "$(_short "$its")" || return 1
    differs "there is no desk"
    return 0
  fi
  if ! desk_says; then
    in_the_way "On $COMPUTER $(_short "$its") cannot be read. Mend it with the person" file "$(_short "$its")" || return 1
    differs "it cannot be read"
    return 0
  fi
  is=$(desk_line address)
  [ "$is" = "$page" ] || other_there "$its" address "\"$is\"" "\"$page\"" "Write that address as page under front-desk" || return 1
  is=$(desk_line person)
  [ "$is" = "$person" ] || other_there "$its" people "\"$is\"" "\"$person\"" "Write that name as person under front-desk" || return 1
  desk_line computer | _OWN="$COMPUTER=" awk 'index($0, ENVIRON["_OWN"]) != 1' | LC_ALL=C sort > "$WORK/there"
  printf '%s\n' "$computers" | grep . | LC_ALL=C sort > "$WORK/card" || :
  if ! cmp -s "$WORK/there" "$WORK/card"; then
    is=$(while IFS= read -r one; do quoted "$one"; echo; done < "$WORK/there" | paste -s -d , - | sed 's/","/", "/g')
    in_the_way "On $COMPUTER the desk knows other computers than the card names. Under front-desk write \"computers\": [$is]. What shall be other, change once the desk is taken over" field "$(_short "$its")" computers || return 1
    diff "$WORK/there" "$WORK/card" | sed -n 's/^</only there:  /p; s/^>/only on the card: /p' > "$WORK/apart"
    while IFS= read -r one; do differs "$one"; done < "$WORK/apart"
  fi
  case $page in https:*) ;; *) return 0 ;; esac
  [ "$no_page_for" = "not asked" ] || return 0
  is=$(_plain "$(_get field "$its" no_page_for)")
  other_there "$its" no_page_for "${is:-nothing}" "nothing" "Ask which devices must not see the page, and write their names under front-desk as no_page_for, or [] when every one may"
}

# Two on the same data: Front Desk ends the later one, and nobody could tell which one that will be.
runs_once() {
  number=$(main_process)
  ps -u "$(id -u)" -ww -o pid= -o args= 2>/dev/null | awk -v main="${number:-0}" '
    $1 != main && $2 ~ /(^|\/)node[^\/]*$/ && (/\/src\/programs\/service\.ts/ || /\/front-desk-service( |$)/) { print $1; exit }' > "$WORK/beside"
  number=$(cat "$WORK/beside")
  [ -n "$number" ] || return 0
  in_the_way "On $COMPUTER a Front Desk runs that the service front-desk of this account did not start: the process $number. End it and what starts it, which may be a service of the whole system" program "the process $number" || return 1
  differs "it is a Front Desk that would run beside ours"
}

main_process() { systemctl --user show -p MainPID --value "$unit" 2>/dev/null || :; }

# The folder of the program that is named in a line of a script or of a process.
program_in() {
  at=$1
  case $at in
    */src/programs/*) at=${at%%/src/programs/*} ;;
    */front-desk-service*)
      at=${at%%/front-desk-service*}
      at=$(_behind "/${at#*/}/front-desk-service")
      at=${at%/src/programs/*} ;;
    *) return 1 ;;
  esac
  while case $at in */*) true ;; *) false ;; esac; do
    at=${at#*/}
    if [ -f "/$at/package.json" ]; then printf '/%s\n' "$at"; return 0; fi
  done
  return 1
}

their_program() {
  number=$(main_process)
  case $number in '' | 0) ;; *) program_in "$(ps -p "$number" -ww -o args= 2>/dev/null)" && return 0 ;; esac
  for one in "$unit_file" "$their_command"; do
    [ -f "$one" ] || continue
    program_in "$(_behind "$one")" && return 0
    LC_ALL=C grep 'src/programs/\|/front-desk-service' "$one" 2>/dev/null > "$WORK/names" || continue
    while IFS= read -r line; do program_in "$line" && return 0; done < "$WORK/names"
  done
  return 1
}

version_at() { _get field "$1/package.json" version 2>/dev/null | tr -d '"'; }

# Front Desk goes back one version only, so an older one never comes in the place of a newer.
version_fits() {
  ours_is=$(version_at "$PROGRAM")
  theirs_is=
  # After a yes that a cut left behind nobody may ask again, and what stands here may be ours by now.
  [ ! -f "$ON/moving" ] || return 0
  their_unit || their_file || return 0
  if ! where=$(their_program) || ! theirs_is=$(version_at "$where") || [ -z "$theirs_is" ]; then
    in_the_way "On $COMPUTER nobody can tell which version of Front Desk stands there, and an older one must not come in the place of a newer. Start its service front-desk, then loading-dock plan $COMPUTER" program "Front Desk" || return 1
    differs "its version is not to be found"
    return 0
  fi
  _is_older "$ours_is" "$theirs_is" || return 0
  commit=$(commit_of "$theirs_is")
  in_the_way "On $COMPUTER Front Desk $theirs_is stands, which is newer than $ours_is of the card. Under front-desk write as version ${commit:-a commit of $theirs_is or newer}" program "Front Desk $theirs_is" || return 1
  differs "ours would be the older $ours_is${commit:+. $theirs_is is $commit}"
}

commit_of() {
  past again || return 0
  git --git-dir="$PAST" log --all --format=%H -- package.json 2>/dev/null > "$WORK/commits" </dev/null || :
  while IFS= read -r one; do
    git --git-dir="$PAST" show "$one:package.json" > "$WORK/package.json" 2>/dev/null </dev/null || continue
    if [ "$(_get field "$WORK/package.json" version 2>/dev/null)" = "\"$1\"" ]; then echo "$one"; return; fi
  done < "$WORK/commits"
}

their_unit() { [ -n "$taking" ] && { [ -e "$unit_file" ] || [ -L "$unit_file" ]; } && ! _listed "file$_tab$unit_file"; }
their_file() { [ -n "$taking" ] && { [ -e "$their_command" ] || [ -L "$their_command" ]; }; }

has_yes() { grep -qsxF "$1" "$ON/moving"; }

# put_away <service or command> <its name in "plan"> <its file>
put_away() {
  _hold_as later "$3" "files$3" || { _not_kept "$3"; return 1; }
  _lost=lost
  _replaced "$1" "$2"
  _lost=
  if [ "$1" = service ]; then
    _service_off "$unit"
    if _service_runs "$unit"; then
      broken "the service front-desk that stood on $COMPUTER does not end, so ours was not started beside it" "end it, then loading-dock up $COMPUTER"
      return 1
    fi
  fi
  rm -f "$3" || return 1
  did "took away $(_short "$3"), which stood here before. It is kept, and does not come back by itself"
}

lay_command() {
  set -- front-desk node "$PROGRAM/src/programs/front-desk.ts"
  if ! their_file; then launcher "$@"; return; fi
  if [ -z "$LOOK" ]; then
    launcher "$@"
    has_yes command || return 0
    put_away command "$(_short "$their_command")" "$their_command"
    return
  fi
  # Else it would say that the other one stays.
  (PATH=/usr/bin:/bin; launcher "$@")
  has_yes command && return 0
  in_the_way "On $COMPUTER $(_short "$their_command") starts the Front Desk that stood there before" command "$(_short "$their_command")"
  differs "it would go, because it starts the program of before. Ours is $(_short "$HOME/.oma/bin/front-desk")"
  differs "it is kept, and does not come back when front-desk goes"
  if _above=$(_link_above "$their_command"); then _no_yes_behind_a_link
  elif ! _cannot_be_kept "$their_command"; then _sign_link "$their_command" nothing
  fi
}

# serve [folder of the desk]: our service, in the place of theirs.
serve() {
  set -- front-desk node "$PROGRAM/src/programs/service.ts" "$@"
  if ! their_unit; then service "$@"; return; fi
  # As long as anything waits, the old one goes on.
  [ -z "$held" ] || return 1
  if [ -d "$unit_file.d" ]; then
    in_the_way "On $COMPUTER further lines for the service front-desk lie in $(_short "$unit_file.d"), and would count for ours too. Move that folder away" folder "$(_short "$unit_file.d")" || return 1
    differs "its lines would count for our service too"
  fi
  if [ -z "$LOOK" ]; then
    ! has_yes service || put_away service "$unit" "$unit_file" || return 1
    service "$@"
    return
  fi
  if has_yes service; then
    _note "file$_tab$unit_file"
    _note "service$_tab$unit"
    see new service "$unit"
  else
    service "$@"
    [ -z "$theirs_is" ] || differs "it starts Front Desk $theirs_is in $(_short "$where"), and ours would start ${ours_is:-the version of the card} in $(_short "$PLACE/program")"
    differs "the old one is kept, and does not come back when front-desk goes"
  fi
  away="No answer comes into a conversation meanwhile"
  [ "$COMPUTER" != "$desk_on" ] || away="The page is away meanwhile, most often a few seconds. up waits 15 for it, and says so when it is not back"
  act "a new start of Front Desk, ${ours_is:-the version of the card}${theirs_is:+ in place of $theirs_is}. $away. Settings, key, questions and answers stay as they are" :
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
    [ -z "$shut" ] || [ ! -f "$file" ] || { { [ -n "$taking" ] || is_ours; } && ! _listed "$shut_field" && holds_list; } || fields "$file" no_page_for "$shut" || held=yes
  fi
  # The desk reads desk.json only when it starts. What was said above with did has it start again.
  serve "$DATA/desk"
  # It runs a moment before it answers.
  if ! runs front-desk "http://127.0.0.1:$port" && [ -n "$taking" ]; then
    broken "the page did not answer within 15 seconds after the new start of Front Desk" "front-desk status on $COMPUTER says more"
    held=yes
  fi
  leads=http://127.0.0.1:$port
  # The same place, as another tool may have written it.
  [ -z "$taking" ] || [ "$(_tailscale serve status 2>/dev/null | _door_leads "$(page_port)")" != "http://localhost:$port" ] || leads=http://localhost:$port
  if will_hold_list && { [ -z "$held" ] || ! dropped computers; }; then door "$(page_port)" "$leads"; fi
}

shut_field="field$_tab$DATA/desk/desk.json${_tab}no_page_for"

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
  # Its own text where that holds the same addresses in another order.
  there=$(_get field "$DATA/desk/desk.json" no_page_for 2>/dev/null) || there=
  if [ -n "$there" ] && [ "$(entries "$there")" = "$(entries "$shut")" ]; then shut=$there; fi
}

entries() { _plain "$1" | tr -d '[]' | tr ',' '\n' | LC_ALL=C sort; }

# What an older version of this plugin left: the files of the computer behind the link, and those of the desk loose in
# data. The link goes last, so that the next up finishes what a cut left.
move_old() {
  linked=
  [ "$(readlink "$old")" != "$CONFIG" ] || linked=yes
  loose=
  for one in "$DATA"/*; do
    case ${one##*/} in desk | computer | before | before.* | settings | settings.*) ;; *) [ ! -e "$one" ] || loose=yes ;; esac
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
      case ${one##*/} in desk | computer | before | before.* | settings | settings.*) ;; *) mv "$one" "$DATA/desk/" ;; esac
    done
  fi
  [ -z "$linked" ] || rm "$old"
  did "moved the files of Front Desk to where its new version keeps them"
}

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
  if by_hand && ! is_ours; then
    did "left $(_short "$PLACE"), which holds a Front Desk that Loading Dock did not set up. Move it away, or keep front-desk on the card"
    return 1
  fi
  taking=
  ! is_ours || taking=yes
  # A cut left theirs running, and it reads the settings that would go.
  if [ -f "$ON/moving" ] && their_unit; then
    did "left Front Desk on $COMPUTER, because it was taken over only in part. Keep front-desk on the card, loading-dock up $COMPUTER, and take it out then"
    return 1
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
  did "kept the settings of Front Desk in $(_short "$aside"). Its key, its questions and its answers stay in $(_short "$DATA")"
}
