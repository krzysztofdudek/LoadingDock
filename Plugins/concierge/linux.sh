from=https://github.com/krzysztofdudek/Concierge
quiet=
# Set where the config.json is that of a Concierge which the person installed.
by_hand_only=

# "serve" reads from config.json who may ask, so whoever is no longer in "hosts" loses the browser at once.
withdraw() {
  quiet=yes
  forget_old_serve
  made service concierge || made field "$CONFIG/config.json" computers || return 0
  if unread; then
    # "serve" goes on with what it read last. Where the card names others by now, it would keep in whoever is out.
    if [ -n "$may" ]; then
      stop concierge
      broken "$(short "$CONFIG/config.json") $(why_unread), and the card says with may what a computer may ask, so concierge serve does not run until the file is mended" "mend the file with the person, then loading-dock up $COMPUTER"
    elif made field "$CONFIG/config.json" computers && { ! was hosts >/dev/null || [ "$(was hosts)" != "$hosts" ] || [ "$(was may)" != "$may" ] || [ "$COMPUTER" != "$laptop" ]; }; then
      stop concierge
      broken "$(short "$CONFIG/config.json") $(why_unread), and hosts, may or laptop on the card is another one by now, so concierge serve does not run until the file is mended" "mend the file with the person, then loading-dock up $COMPUTER"
    else unreadable
    fi
    return 1
  fi
  who_may_ask || :
  # Whoever is out loses the browser before the version is looked at: that fetches from git, and may end this.
  if [ -n "$allowed" ]; then let_in; else act "" nobody_asks; fi
  looks_first
}

unread() { ! value_of "$CONFIG/config.json" computers >/dev/null 2>&1; }

why_unread() {
  if value_of "$CONFIG/config.json" x >/dev/null 2>&1; then echo "has a field twice, or text where a field with others in it belongs"; else echo "cannot be read"; fi
}

unreadable() { broken "$(short "$CONFIG/config.json") $(why_unread), so nothing in it was changed" "mend the file with the person, then loading-dock up $COMPUTER"; }

up() {
  refused=
  quiet=
  half_taken || return 1
  if of_another_tool; then another_stands; return; fi
  # One that the person installed themselves stays theirs.
  if taken concierge; then
    theirs
    [ -z "$LOOK" ] || { waits "$(not_by_the_card)"; theirs_is_limited; }
    return 0
  fi
  who_may_ask || refused=yes
  looks_first || return 1
  # What "off" put aside, since the config folder goes with the plugin.
  if [ -f "$DATA/config.json" ] && [ ! -f "$CONFIG/config.json" ]; then act "" config_back; fi
  if [ -z "$LOOK" ] && unread; then unreadable; return 1; fi
  [ -z "$LOOK" ] || unlimited_now
  [ -z "$allowed" ] || let_in || return 1
  [ -z "$refused" ] || return 1
  [ -n "$LOOK" ] || [ -z "$limited" ] || card_knows_may || return 1
  fetch "$from" "$version"
  forget_old_serve
  act "" dependencies || return 1
  [ "$COMPUTER" != "$laptop" ] || act "" chromium || return 1
  launcher concierge node "$PROGRAM/bin/concierge.mjs"
  # The link that versions 0.0.29 to 0.0.31 laid in the place of another command.
  made link > "$WORK/links.laid" || :
  while IFS= read -r one; do ! as_made link "$one" || knows link "$one"; done < "$WORK/links.laid"
  if [ "$COMPUTER" = "$laptop" ]; then on_laptop; else fields "$CONFIG/config.json" browser '"elsewhere"' || return 1; fi
  # Last: on a computer with no agent program yet it fails, and the rest has to stand all the same.
  plugin_for_agents
}

# --- one that another tool laid into our folder -------------------------------------------------------------------------

of_another_tool() {
  [ -f "$PLACE/program/bin/concierge.mjs" ] && [ ! -L "$PLACE/program" ] && ! at_commit "$PLACE/program" >/dev/null || return 1
  its_command=$(command -v concierge) || return 0
  [ "$its_command" -ef "$PLACE/program/bin/concierge.mjs" ] || LC_ALL=C grep -qsF '.oma/concierge/program' "$its_command"
}

another_stands() {
  for one in program config cache; do knows "$PLACE/$one"; done
  its_program=$(short "$PLACE/program")
  in_the_way "On $COMPUTER another tool laid a Concierge into $its_program. It goes on as it is, and nothing of the card holds for it. $(stop_it)" program "$its_program" || return 1
  differs "another tool laid it. It goes on as it is, and nothing of the card holds for it"
  differs "$(stop_it)"
}

stop_it() { printf '%s' "To have the one of Loading Dock, close its browsers with concierge close, disable the service that runs its concierge serve, and move its command and what $(short "$PLACE") holds beside data away. The sign-ins in $(short "$DATA") stay"; }

# The versions 0.0.29 to 0.0.31 took such a one over, and left this note until all of it was theirs to run.
half_taken() {
  [ -f "$ON/moving" ] || return 0
  waits "An earlier Loading Dock began to take over the Concierge of another tool on $COMPUTER and did not come to the end. Disable the service of that tool that runs concierge serve, move its file away, then delete $(short "$ON/moving")"
  return 1
}

# --- who may ask --------------------------------------------------------------------------------------------------------

# Sets for config.json: allowed to who may ask, and entries to the same, a line each, behind what a "serve" has to know for it: open for
# nothing, may, or there. limited has the names of those with a "may", inside of those in a virtual machine of this computer, later of both.
# Fails at a line that cannot be, and then the others are in it all the same. Whose "may" cannot be is not in it.
who_may_ask() {
  allowed= entries= limited= inside= later= names= barred= stray=
  [ "$COMPUTER" = "$laptop" ] || return 0
  ended=0
  names=$(printf '%s\n' "$hosts" | sed -n 's/^\([^=][^=]*\)=.*/\1/p')
  read_may || ended=1
  one_computer_once || ended=1
  seen='|'
  while IFS= read -r one; do
    [ -n "$one" ] || continue
    if no_name "$one" "${one%%=*}" || printf '%s\n' "$one" | LC_ALL=C grep -q '[[:cntrl:]]' || ! printf '%s\n' "$one" | LC_ALL=C grep -qE '^[^=]+=[^-: ][^: ]*: *[a-z0-9][a-z0-9-]*( *, *[a-z0-9][a-z0-9-]*)* *$'; then
      name=${one%%=*}
      line="the line for $name"
      ! no_name "$one" "$name" || line="a line"
      broken "$line in the setting hosts is not written as it has to be" "write each as name=the word after ssh: profiles, such as Attic=attic: garden, studio"
      ended=1
      continue
    fi
    name=${one%%=*}
    rest=${one#*=}
    case $seen in *"|$name|"*) broken "the setting hosts names $name twice" "write all its profiles in one line"; ended=1; continue ;; esac
    seen="$seen$name|"
    case $barred in *"|$name|"*) continue ;; esac
    limit=$(may_of "$name")
    [ -n "$limit" ] || [ -z "$stray" ] || continue
    profiles=
    for profile in $(printf '%s\n' "${rest#*:}" | tr ',' ' '); do profiles="$profiles${profiles:+, }$(quoted "$profile")"; done
    if ! there=$(looks_at "${rest%%:*}"); then
      broken "what looks whether $name runs could not be written, so $name does not get in" "make room on the disk of $COMPUTER, then loading-dock up $COMPUTER"
      ended=1
      continue
    fi
    entry="$(quoted "$name"): {\"ssh\": $(quoted "${rest%%:*}"), \"profiles\": [$profiles]${limit:+, \"may\": $limit}${there:+, \"there\": $there}}"
    allowed="$allowed${allowed:+, }$entry"
    lets_in=open
    [ -z "$limit" ] || lets_in=may limited="$limited${limited:+, }$name"
    [ -z "$there" ] || lets_in=there inside="$inside${inside:+, }$name"
    [ $lets_in = open ] || later="$later${later:+, }$name"
    entries="$entries$lets_in $entry
"
  done <<HOSTS
$hosts
HOSTS
  return $ended
}

# The "there" of Concierge for a word after ssh: a command that ends with 0 while that virtual machine of this computer runs, and does
# not start it. Nothing for a computer elsewhere, and in a Concierge of the person, whose config.json is theirs.
looks_at() {
  [ -z "$by_hand_only" ] || return 0
  line=$(asks_machine "$1") || return 1
  [ -z "$line" ] || printf '["/bin/sh", "-c", %s]' "$(quoted "$line")"
}

# A "serve" from before Concierge 0.6.0 connects to a virtual machine that is off, and so starts it. A card that asks for one beside such
# a machine is refused once "withdraw" has shut out who is out, and before anything else. Where the version does not come nobody can tell, and "up" ends at that.
looks_first() {
  [ -n "$inside" ] || return 0
  comes=$(fetch "$from" "$version" aside 2>/dev/null) || return 0
  has_there "$comes" || {
    broken "hosts names $inside in a virtual machine of $COMPUTER, and the Concierge ${has:-without a version} that version names would start it while it is off" "take version off the card, or name a commit of Concierge 0.6.0 or newer"
    return 1
  }
}

# Sets barred to the computers whose "may" cannot be, and stray when nobody can tell for whom one is meant.
read_may() {
  wrong=0
  barred='|'
  told='|'
  [ -n "$may" ] || return 0
  while IFS= read -r one; do
    name=${one%%=*}
    ! no_name "$one" "$name" || name=
    if [ -z "$name" ]; then
      broken "an entry of the setting may does not begin with the name of a computer and =, so no computer without a may of its own gets in" "write it as Booth={\"scripts\": {\"new-tools\": []}}"
      stray=yes
    elif ! printf '%s\n' "$names" | grep -qxF -- "$name"; then
      broken "the setting may names $name, and hosts does not. Another computer may be meant, so none without a may of its own gets in" "write the name as in hosts, or take the entry out of may"
      stray=yes
    else
      case $told in *"|$name|"*) broken "the setting may names $name twice, so $name does not get in" "write all that it may in one entry"; barred="$barred$name|"; wrong=1; continue ;; esac
      told="$told$name|"
      can_be_may "${one#*=}" && continue
      barred="$barred$name|"
    fi
    wrong=1
  done <<MAY
$may
MAY
  return $wrong
}

# Whether what stands before the first = of an entry is no name. With the = forgotten, that one may stand inside an address,
# and nobody is to read an address in a sentence.
no_name() { # entry, what stands before its =
  case $1 in *=*) ;; *) return 0 ;; esac
  case $2 in '' | *[\{\"/\\]*) return 0 ;; esac
  printf '%s\n' "$2" | LC_ALL=C grep -q '[[:cntrl:]]'
}

# Two names with the same word after ssh are one computer, whatever user stands before it, and it would ask by the one without a "may".
one_computer_once() {
  _MAY=$may _HOSTS=$hosts awk 'BEGIN {
    n = split(ENVIRON["_MAY"], line, "\n")
    for (i = 1; i <= n; i++) if ((at = index(line[i], "=")) > 1) has[substr(line[i], 1, at - 1)] = 1
    n = split(ENVIRON["_HOSTS"], line, "\n")
    for (i = 1; i <= n; i++) {
      if ((at = index(line[i], "=")) < 2) continue
      name = substr(line[i], 1, at - 1)
      if (name ~ /[{"\/\\]/) continue
      word = substr(line[i], at + 1)
      sub(/:.*/, "", word)
      sub(/^.*@/, "", word)
      sub(/\.+$/, "", word)
      word = tolower(word)
      if (name in has) narrow[word] = 1; else wide[word] = 1
      names[word] = names[word] "|" name
    }
    for (word in narrow) if (word in wide) print names[word]
  }' > "$CACHE/shared"
  while IFS= read -r one; do
    pair=$(printf '%s\n' "${one#|}" | sed 's/|/ and /g')
    broken "the setting hosts gives $pair the same computer after ssh, and not each of them has a may, so none of them gets in" "name that computer once in hosts, or give each name its may"
    barred="$barred${one#|}|"
  done < "$CACHE/shared"
  [ ! -s "$CACHE/shared" ]
}

may_of() {
  while IFS= read -r one; do
    case $one in "$1="*) printf '%s\n' "${one#*=}"; break ;; esac
  done <<MAY
$may
MAY
}

# Whether Concierge would take it. It lets a computer ask nothing by one that it cannot read, and this says so before.
can_be_may() {
  printf '%s\n' "$1" > "$CACHE/may.json"
  if ! value_of "$CACHE/may.json" x >/dev/null 2>&1; then
    broken "what the setting may says for $name is no JSON object, so $name does not get in" "write it as $name={\"scripts\": {\"new-tools\": []}}"
    return 1
  fi
  label='[A-Za-z0-9_-]+'
  port='(:([0-9]{1,4}|[1-5][0-9]{4}|6[0-4][0-9]{3}|65[0-4][0-9]{2}|655[0-2][0-9]|6553[0-5]))?'
  octet='(25[0-5]|2[0-4][0-9]|1[0-9][0-9]|[1-9]?[0-9])'
  site="\"https?://(\\*\\.)?$label(\\.$label)*$port/?\""
  word='"[A-Za-z0-9_][A-Za-z0-9_.-]*"'
  script="\"[^/\"\\\\]+\":\\[($word(,$word)*)?\\]"
  sites="\"sites\":\\[($site(,$site)*)?\\]"
  scripts="\"scripts\":\\{($script(,$script)*)?\\}"
  plain "$1" > "$CACHE/may.json"
  # What ends in a number is an address of four numbers, or none.
  sed -E "s#\"https?://$octet(\\.$octet){3}$port/?\"#\"https://garden.example\"#g" "$CACHE/may.json" > "$CACHE/may.names"
  if ! LC_ALL=C grep -q '[[:cntrl:]]' "$CACHE/may.json" && LC_ALL=C grep -qE "^\\{($sites(,$scripts)?|$scripts(,$sites)?)?\\}\$" "$CACHE/may.json" &&
    ! LC_ALL=C grep -qE '[[,]"(out|wait|most|reads|asked-from-far|asked-from-far-may)"[],]|"\.\.?":\[' "$CACHE/may.json" &&
    ! LC_ALL=C grep -qiE '//([^"]*\.)?([0-9]+|0x[0-9a-f]*)(:[0-9]+)?/?"' "$CACHE/may.names" &&
    ! LC_ALL=C grep -qiE '//\*\.([^."]*|(ac|co|com|edu|gov|net|org)\.[a-z][a-z](:[0-9]+)?)/?"' "$CACHE/may.json"; then return 0; fi
  broken "Concierge would not take what the setting may says for $name, so $name does not get in" "write only \"sites\", each as https://garden.example or https://*.garden.example, and \"scripts\", each with the names of its arguments, [] for none"
  return 1
}

# A "serve" from before Concierge 0.5.0 passes over "may", and would let the computer ask all that its profiles show. One from before
# 0.6.0 passes over "there", and would start the machine. So whoever has one is let in only while our own service runs and was started
# from a newer one, which "knows-may" and "knows-there" say.
let_in() {
  everybody=$(as_it_stands "{$allowed}")
  if by_hand; then
    if [ "$(plain "$everybody")" != "$standing" ]; then can_replace || return 1
    else
      { knows_may && knows_those_inside; } || ! made service concierge || stop concierge
      fields "$CONFIG/config.json" computers "$everybody" || return 1
      # Before "up" takes it over it is still theirs.
      if [ -n "$LOOK" ] || ! as_made field "$CONFIG/config.json" computers; then return 0; fi
    fi
  fi
  known=' open '
  if [ -z "$limited" ] || knows_may; then known="${known}may "
  elif [ -z "$quiet" ] && made service concierge; then says "$limited may ask nothing until a concierge serve that knows may has started"
  fi
  if knows_those_inside; then known="${known}there "
  elif [ -z "$quiet" ] && made service concierge; then says "$inside is connected only once concierge serve has started again with Concierge 0.6.0 or newer"
  fi
  [ "$known" = ' open may there ' ] || everybody="{$(printf '%s' "$entries" | _KNOWN=$known awk '
    index(ENVIRON["_KNOWN"], " " $1 " ") { sub(/^[^ ]* /, ""); printf "%s%s", comma, $0; comma = ", " }')}"
  fields "$CONFIG/config.json" computers "$everybody"
}

knows_may() { [ -n "$LOOK" ] || { [ -f "$CACHE/knows-may" ] && has_may "$PROGRAM" && runs concierge now; }; }

knows_there() { [ -n "$LOOK" ] || { [ -f "$CACHE/knows-there" ] && has_there "$PROGRAM" && runs concierge now; }; }

knows_those_inside() { [ -z "$inside" ] || knows_there; }

forget_old_serve() {
  [ -z "$LOOK" ] || return 0
  has_may "$PROGRAM" || rm -f "$CACHE/knows-may"
  has_there "$PROGRAM" || rm -f "$CACHE/knows-there"
}

has_may()   { is_from "$1" 0.5.0; }
has_there() { is_from "$1" 0.6.0; }

# Whether the Concierge in a folder is of that version or newer. Sets has to its version.
is_from() {
  has=$(value_of "$1/package.json" version 2>/dev/null | tr -d '"')
  [ -n "$has" ] && ! is_older "$has" "$2"
}

# Before an older one takes the place of one that keeps to "may".
card_knows_may() {
  comes=$(fetch "$from" "$version" aside) || return 1
  has_may "$comes" || {
    broken "the setting may needs Concierge 0.5.0 or newer, and version on the card names an older one" "take version off the card, or name a newer commit"
    return 1
  }
}

# Whether the field that stands is one that somebody else wrote or changed. Sets standing to it.
by_hand() {
  standing=$(plain "$(value_of "$CONFIG/config.json" computers)")
  [ -n "$standing" ] && ! as_made field "$CONFIG/config.json" computers
}

holds_may() { case $standing in *'"'[mM][aA][yY]'":'* | *\\u*) ;; *) return 1 ;; esac; }

# Fails where a "may" stands in the field of somebody else, or on the card: neither is ever dropped, and no yes to a sign
# does it. "serve" ends when it could let somebody ask more than the card says.
can_replace() {
  holds_may || [ -n "$may" ] || return 0
  unlike= without=
  while IFS= read -r one; do
    [ -n "$one" ] || continue
    there=$(plain "$(value_of "$CONFIG/config.json" "computers.\"$one\".may" 2>/dev/null)")
    limit=$(plain "$(may_of "$one")")
    if [ -n "$there" ]; then [ "$there" = "$limit" ] || unlike="$unlike${unlike:+, }$one"
    elif [ -n "$limit" ] && [ -n "$(value_of "$CONFIG/config.json" "computers.\"$one\"" 2>/dev/null)" ]; then without="$without${without:+, }$one"
    fi
  done <<NAMES
$names
NAMES
  until=
  if [ -n "$may" ] || ! knows_may; then
    until=". Until then Loading Dock starts no concierge serve"
    if made service concierge; then
      stop concierge
      until=". Until then concierge serve does not run"
    fi
  fi
  field="On $COMPUTER the field computers in $(short "$CONFIG/config.json")"
  [ -z "$without" ] || waits "$field lets $without in without the may that the card gives, and Loading Dock did not write it so. Take the field out, then loading-dock up $COMPUTER writes it from the card$until"
  if [ -n "$unlike" ] || { [ -z "$without" ] && holds_may; }; then
    waits "$field says with may what ${unlike:-one of its computers} may ask. Loading Dock did not write it, and the card says something else. Copy what stands there behind \"may\" into the setting may on the card, as name={…}, and see that hosts names the same computers and profiles. Or take the field out$until"
  elif [ -z "$without" ]; then
    waits "$field is not what hosts and may on the card say, and Loading Dock did not write it. Take the field out, then loading-dock up $COMPUTER writes it from the card$until"
  fi
  return 1
}

not_by_the_card() {
  printf '%s' "On $COMPUTER Concierge was installed by hand, with the command $(short "$(command -v concierge)"), and stays as it is. Nothing of the card holds for it, neither hosts nor may, and Loading Dock starts no concierge serve"
}

# For a Concierge that the person installed, whose config.json is theirs. "status" says its version.
theirs_is_limited() {
  [ "$COMPUTER" = "$laptop" ] && [ -n "$may" ] || return 0
  by_hand_only=yes
  who_may_ask || :
  open_there=
  has=$(concierge status 2>&1 | LC_ALL=C grep -oE '[0-9]+\.[0-9]+(\.[0-9]+)*' | sed -n 1p) || has=
  while IFS= read -r one; do
    limit=$(plain "$(may_of "$one")")
    [ -n "$limit" ] || continue
    if is_older "${has:-0}" 0.5.0 || [ "$limit" != "$(plain "$(value_of "$CONFIG/config.json" "computers.\"$one\".may" 2>/dev/null)")" ]; then open_there="$open_there${open_there:+, }$one"; fi
  done <<NAMES
$names
NAMES
  [ -z "$open_there" ] ||
    waits "On $COMPUTER Concierge was installed by hand, so Loading Dock does not apply may for $open_there. Write it as \"may\" into the entry under computers in $(short "$CONFIG/config.json"), with Concierge 0.5.0 or newer, and start its concierge serve again. Until then that file alone says what $open_there may ask"
}

# The field as it stands, when it says the same in another order. Else what is given. With the same length and all that
# is given in it, there is room for nothing else.
as_it_stands() {
  stands=$(value_of "$CONFIG/config.json" computers) || :
  was=$(plain "$stands")
  other=$(plain "$1")
  if [ ${#was} = ${#other} ] && [ "$was" != "$other" ]; then
    printf '{"computers": %s}\n' "$1" > "$CACHE/computers.json"
    while IFS= read -r one; do
      [ -n "$one" ] || continue
      # A name that cannot be asked for would be nothing on both sides.
      [ -n "$(value_of "$CONFIG/config.json" "computers.\"$one\".ssh" 2>/dev/null)" ] || stands=
      for key in ssh profiles may there; do
        key="computers.\"$one\".$key"
        [ "$(plain "$(value_of "$CONFIG/config.json" "$key" 2>/dev/null)")" = "$(plain "$(value_of "$CACHE/computers.json" "$key" 2>/dev/null)")" ] || stands=
      done
    done <<NAMES
$names
NAMES
  elif [ "$was" != "$other" ]; then stands=
  fi
  printf '%s\n' "${stands:-$1}"
}

# "plan" shows what stands on the card, and a may that is gone looks there like something that goes. So it names who has none.
unlimited_now() {
  while IFS= read -r one; do
    [ -n "$one" ] && [ -z "$(may_of "$one")" ] || continue
    case $allowed in *"$(quoted "$one"): {"*) act "$one without a may, so it may ask all that its profiles show" : ;; esac
  done <<NAMES
$names
NAMES
}

# "serve" reads config.json again and again, so it goes on without the field. A field that somebody else wrote there
# stays, and only the end of the service shuts out who it names.
nobody_asks() {
  ! as_made field "$CONFIG/config.json" computers || undo field "$CONFIG/config.json" computers
  [ -z "$(value_of "$CONFIG/config.json" computers)" ] || stop concierge
}

# "serve" connects out to the others and runs the person's schedules. It runs without either, because they may name a
# schedule in config.json at any time. "schedules" and "alarm" there are theirs.
on_laptop() {
  if [ -z "$allowed" ] && named_by_hand; then return 0; fi
  # A window to sign in needs the desktop, and a browser goes on when the service ends.
  SERVICE_IN_DESKTOP=yes
  late=
  # Only one that starts now is surely the new one.
  if ! knows_may && has_may "$PROGRAM" && { [ -n "$limited" ] || [ "$CHANGED" = yes ]; }; then late=yes; fi
  if ! knows_there && has_there "$PROGRAM" && { [ -n "$inside" ] || [ "$CHANGED" = yes ]; }; then late=yes; fi
  [ -z "$late" ] || CHANGED=yes
  service concierge node "$PROGRAM/bin/concierge.mjs" serve
  [ -n "$late" ] || return 0
  if ! runs concierge; then
    [ -z "$later" ] || waits "$later may ask nothing yet, because the concierge serve of Loading Dock does not run on $COMPUTER. End another one that runs there, or sign in to its desktop, then loading-dock up $COMPUTER"
    return 0
  fi
  : > "$CACHE/knows-may"
  ! has_there "$PROGRAM" || : > "$CACHE/knows-there"
  [ -z "$later" ] || let_in
}

# Whether somebody else wrote who may ask into config.json, and says so.
named_by_hand() {
  by_hand || return 1
  with=
  ! holds_may || with=", and copy what stands there behind \"may\" into the setting may, as name={…}"
  waits "On $COMPUTER the field computers in $(short "$CONFIG/config.json") names who may use the browser, and Loading Dock did not write it. Name them in hosts on the card$with, or take the field out. Until then concierge serve does not run"
}

config_back() {
  mv "$DATA/config.json" "$CONFIG/config.json"
  did "put config.json back"
}

dependencies() {
  wanted=$(at_commit)
  [ "$(cat "$CACHE/installed" 2>/dev/null)" != "$wanted" ] || [ ! -d "$PROGRAM/node_modules" ] || return 0
  rm -f "$CACHE/installed"
  if ! (cd "$PROGRAM" && npm_config_cache="$CACHE/npm" npm ci --omit=dev --no-audit --no-fund </dev/null > "$CACHE/npm.txt" 2>&1); then
    broken "npm did not install what Concierge needs" "read $(short "$CACHE/npm.txt") on $COMPUTER, then loading-dock up $COMPUTER"
    return 1
  fi
  echo "$wanted" > "$CACHE/installed"
  did "installed what Concierge needs"
}

# The browsers that run out of our folder, a number each. Their helpers carry --type=, or no profile.
browsers_run() {
  ps -u "$(id -u)" -ww -o pid= -o ppid= -o args= 2>/dev/null | _IN=$PLACE/program/browsers/ awk 'index($0, ENVIRON["_IN"]) && / --user-data-dir=/ && !/ --type=/ { print $1 }'
}

# Fetched now and not at the first command, so that "check" can see whether the system has what it needs.
chromium() {
  # The installer deletes each Chromium that no installed version names. One that still runs goes with a later "up".
  spare=
  [ -z "$(browsers_run)" ] || spare=1
  before=$(ls "$PROGRAM/browsers" 2>/dev/null || :)
  if ! PLAYWRIGHT_SKIP_BROWSER_GC=$spare PLAYWRIGHT_BROWSERS_PATH="$PROGRAM/browsers" node "$PROGRAM/node_modules/playwright-core/cli.js" install --no-shell chromium </dev/null > "$CACHE/chromium.txt" 2>&1; then
    broken "Chromium did not come" "read $(short "$CACHE/chromium.txt") on $COMPUTER, then loading-dock up $COMPUTER"
    return 1
  fi
  [ "$(ls "$PROGRAM/browsers" 2>/dev/null || :)" = "$before" ] || did "fetched Chromium"
}

# An agent program copies the whole folder of a plugin, and here that is the whole repository. So it gets a checkout
# of its own, without Chromium and the packages.
plugin_for_agents() {
  program=$PROGRAM
  PROGRAM=$CACHE/plugin
  fetch "$from" "$version"
  agent_plugin concierge
  PROGRAM=$program
}

# What only an administrator installs.
system_has_it() {
  missing=
  have ps || missing=ps
  for chrome in "$PROGRAM"/browsers/chromium-*/chrome-linux*/chrome; do
    [ -x "$chrome" ] || continue
    ! ldd "$chrome" 2>/dev/null | grep -q 'not found' || missing=libraries
  done
  [ -n "$missing" ] || return 0
  line="sudo $(short "$(command -v node)") $(short "$PROGRAM")/node_modules/playwright-core/cli.js install-deps chromium"
  # The package is called procps wherever there is apt-get, and install-deps knows no other system.
  have ps || line="sudo apt-get install -y procps && $line"
  waits "Type on $COMPUTER: $line"
  return 1
}

# On another computer "status" says whether the one with the browser answers. One that sleeps only waits.
check() {
  if [ "$COMPUTER" = "$laptop" ] && ! taken concierge; then
    while IFS= read -r one; do
      rest=${one#*=}
      [ -z "$one" ] || still_looks "${one%%=*}" "${rest%%:*}"
    done <<HOSTS
$hosts
HOSTS
  fi
  [ "$COMPUTER" != "$laptop" ] || system_has_it || return 0
  if [ "$COMPUTER" = "$laptop" ] && [ -z "$hosts" ] && ! taken concierge && named_by_hand; then return 0; fi
  if taken concierge; then
    says "$(not_by_the_card)"
    theirs_is_limited
  fi
  ended=0
  said=$(concierge status 2>&1) || ended=$?
  # Its own words name sites.
  case $ended.$said in 1.*'ask nothing'*)
    whom=$COMPUTER
    if [ "$COMPUTER" = "$laptop" ]; then whom=$(printf '%s\n' "$said" | sed -n '1s/^[^"]*the computer "\([^"]*\)" may ask nothing.*/\1/p'); fi
    broken "On $laptop Concierge lets ${whom:-a computer} ask nothing, because of what stands in config.json there" "see hosts and may on the card of $laptop, then loading-dock up $laptop"
    return ;;
  esac
  # Since the last "up" the settings of ssh lead into a virtual machine, or the field was changed.
  case $ended.$said in 1.*'put "there" into its entry'*)
    if [ "$COMPUTER" = "$laptop" ] && ! taken concierge; then
      broken "Concierge does not connect to a virtual machine of $COMPUTER, because its entry in config.json does not say yet how to look whether it runs" "loading-dock up $COMPUTER"
      return
    fi ;;
  esac
  case $ended in
    0) ;;
    3)
      # Its own words name config.json, which is written from the card.
      case $said in *'"computers"'*)
        waits "No computer with a browser has reached $COMPUTER yet. On the card of $laptop, under concierge, hosts has to name it: $COMPUTER=the word after ssh: profiles. Then loading-dock up $laptop. When it stands there already, see that $laptop is awake"
        return ;;
      esac
      waits "On $COMPUTER Concierge ${said#concierge * }" ;;
    *) broken "$(printf '%s\n' "$said" | head -n 1)" "concierge status on $COMPUTER says it again, with what mends it" ;;
  esac
}

# What "plan" says when the plugin is to go.
off_ends() {
  [ -n "$(browsers_run)" ] || return 0
  echo "closes the browser that runs. A sign-in that lasts only as long as the browser is lost"
}

off() {
  half_taken || return 1
  if taken concierge; then
    # Loading Dock deletes the settings and the program folder of a plugin that goes, and these serve one from elsewhere.
    if [ -f "$CONFIG/config.json" ] || [ -d "$PROGRAM/browsers" ]; then
      waits "Concierge was installed by hand on $COMPUTER. Take it off the way it came first"
      return 1
    fi
    undo
    return 0
  fi
  # First: the service stops, and config.json is as before, so that "close" works here on any computer.
  undo
  close_browsers || return 1
  if [ -f "$CONFIG/config.json" ]; then
    mv "$CONFIG/config.json" "$DATA/config.json"
    did "kept config.json in $(short "$DATA")"
  fi
  [ ! -d "$DATA/local" ] || did "the profiles with their sign-ins stay in $(short "$DATA")/local"
}

# A browser outlives every command, and would go on without its program.
close_browsers() {
  [ -d "$PROGRAM/node_modules" ] || return 0
  for folder in "$DATA"/local/profiles/*/; do
    [ -d "$folder" ] || continue
    profile=$(basename "$folder")
    if ! said=$(node "$PROGRAM/bin/concierge.mjs" close "$profile" --wait 1 2>&1); then
      echo "  concierge: the browser of $profile did not close: $said"
      return 1
    fi
    case $said in *'is closed'*) did "closed the browser of $profile" ;; esac
  done
}
