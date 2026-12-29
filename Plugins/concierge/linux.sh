computers="field$_tab$CONFIG/config.json${_tab}computers"

# "serve" reads from config.json who may ask, so whoever is no longer in "hosts" loses the browser at once.
withdraw() {
  _listed "service${_tab}concierge" || _listed "$computers" || return 0
  if unread; then
    # "serve" goes on with what it read last. Where the card names others by now, it would keep in whoever is out.
    if _listed "$computers" && { ! was hosts >/dev/null || [ "$(was hosts)" != "$hosts" ] || [ "$(was may)" != "$may" ] || [ "$COMPUTER" != "$laptop" ]; }; then
      act "" _service_off concierge
      broken "$(_short "$CONFIG/config.json") cannot be read, and hosts, may or laptop on the card is another one by now, so concierge serve does not run until the file is mended" "mend the file with the person, then loading-dock up $COMPUTER"
    else _unreadable "$CONFIG/config.json"
    fi
    return 1
  fi
  who_may_ask || :
  if [ -n "$allowed" ]; then let_in; else act "" nobody_asks; fi
}

unread() { ! _get field "$CONFIG/config.json" computers >/dev/null 2>&1; }

up() {
  refused=
  # One that the person installed themselves stays theirs.
  if taken concierge; then theirs; return 0; fi
  # What "off" put aside, since the config folder goes with the plugin.
  if [ -f "$DATA/config.json" ] && [ ! -f "$CONFIG/config.json" ]; then act "" config_back; fi
  if [ -z "$LOOK" ] && unread; then _unreadable "$CONFIG/config.json"; return 1; fi
  who_may_ask || refused=yes
  [ -z "$LOOK" ] || unlimited_now
  [ -z "$allowed" ] || let_in || return 1
  [ -z "$refused" ] || return 1
  [ -n "$LOOK" ] || [ -z "$limited" ] || card_knows_may || return 1
  fetch https://github.com/krzysztofdudek/Concierge "$version"
  act "" dependencies || return 1
  [ "$COMPUTER" != "$laptop" ] || act "" chromium || return 1
  launcher concierge node "$PROGRAM/bin/concierge.mjs"
  if [ "$COMPUTER" = "$laptop" ]; then on_laptop; else fields "$CONFIG/config.json" browser '"elsewhere"' || return 1; fi
  # Last: on a computer with no agent program yet it fails, and the rest has to stand all the same.
  plugin_for_agents
}

# Sets for config.json: allowed to who may ask, open to those of them without a "may", and limited to the names of the others.
# Fails at a line that cannot be, and then the others are in it all the same. Whose "may" cannot be is not in it.
who_may_ask() {
  allowed= open= limited= names= barred= stray=
  [ "$COMPUTER" = "$laptop" ] || return 0
  ended=0
  names=$(printf '%s\n' "$hosts" | sed -n 's/^\([^=][^=]*\)=.*/\1/p')
  read_may || ended=1
  seen='|'
  while IFS= read -r one; do
    [ -n "$one" ] || continue
    if ! printf '%s\n' "$one" | LC_ALL=C grep -qE '^[^=]+=[^-: ][^: ]*: *[a-z0-9][a-z0-9-]*( *, *[a-z0-9][a-z0-9-]*)* *$'; then
      broken "the setting hosts cannot be \"$one\"" "write each as name=the word after ssh: profiles, such as Attic=attic: garden, studio"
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
    entry="$(quoted "$name"): {\"ssh\": $(quoted "${rest%%:*}"), \"profiles\": [$profiles]${limit:+, \"may\": $limit}}"
    allowed="$allowed${allowed:+, }$entry"
    if [ -n "$limit" ]; then limited="$limited${limited:+, }$name"; else open="$open${open:+, }$entry"; fi
  done <<HOSTS
$hosts
HOSTS
  return $ended
}

# Sets barred to the computers whose "may" cannot be, and stray when nobody can tell for whom one is meant.
read_may() {
  wrong=0
  barred='|'
  told='|'
  while IFS= read -r one; do
    [ -n "$one" ] || continue
    name=${one%%=*}
    case $one in
      =* | [\{\[]*) name= ;;
      *=*) ;;
      *) name= ;;
    esac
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
  if ! _is_json "$CACHE/may.json" 2>/dev/null; then
    broken "what the setting may says for $name is no JSON object, so $name does not get in" "write it as $name={\"scripts\": {\"new-tools\": []}}"
    return 1
  fi
  site='"https?://(\*\.)?[^][:space:][/?#@*\"<>^|%:]+(:[0-9]{1,5})?/?"'
  word='"[A-Za-z0-9_][A-Za-z0-9_.-]*"'
  script="\"[^/\"\\\\]+\":\\[($word(,$word)*)?\\]"
  sites="\"sites\":\\[($site(,$site)*)?\\]"
  scripts="\"scripts\":\\{($script(,$script)*)?\\}"
  _plain "$1" > "$CACHE/may.json"
  if LC_ALL=C grep -qE "^\\{($sites(,$scripts)?|$scripts(,$sites)?)?\\}\$" "$CACHE/may.json" &&
    ! LC_ALL=C grep -qE '[[,]"(out|wait|most|reads|asked-from-far|asked-from-far-may)"[],]|"\.\.?":\[' "$CACHE/may.json" &&
    ! LC_ALL=C grep -qiE '//\*\.([^."]*|[0-9.]+(:[0-9]+)?|(ac|co|com|edu|gov|net|org)\.[a-z][a-z](:[0-9]+)?|\.[^"]*|[^"]*\.\.[^"]*|[^"]*\.(:[0-9]+)?)/?"' "$CACHE/may.json"; then return 0; fi
  broken "Concierge would not take what the setting may says for $name, so $name does not get in" "write only \"sites\", each as https://garden.example or https://*.garden.example, and \"scripts\", each with the names of its arguments, [] for none"
  return 1
}

# A "serve" from before Concierge 0.5.0 passes over "may", and would let the computer ask all that its profiles show. So
# whoever has one is let in only once a newer one was started, which "knows-may" says.
let_in() {
  everybody=$(as_it_stands "{$allowed}")
  if limits_by_hand; then
    stopped=
    if ! knows_may && _listed "service${_tab}concierge"; then
      act "" _service_off concierge
      stopped=". Until then concierge serve does not run, because the one here is older than may"
    fi
    if [ "$(_plain "$everybody")" != "$standing" ]; then
      waits "On $COMPUTER the field computers in $(_short "$CONFIG/config.json") says with may what ${whose:-one of its computers} may ask. Loading Dock did not write it, and the card says something else. Copy what stands there behind \"may\" into the setting may on the card, as name={…}, and see that hosts names the same computers and profiles. Or take the field out$stopped"
      return 1
    fi
  elif [ -n "$limited" ] && ! knows_may && { _listed "service${_tab}concierge" || _service_runs concierge; }; then
    everybody="{$open}"
    [ -n "$_withdraws" ] || _told "$limited may ask nothing until a concierge serve that knows may has started"
  fi
  fields "$CONFIG/config.json" computers "$everybody"
}

knows_may() {
  [ -z "$LOOK" ] || return 0
  if ! has_may "$PROGRAM"; then rm -f "$CACHE/knows-may"; fi
  [ -f "$CACHE/knows-may" ]
}

has_may() {
  has=$(_get field "$1/package.json" version 2>/dev/null | tr -d '"')
  [ -n "$has" ] && ! _is_older "$has" 0.5.0
}

# Before an older one takes the place of one that keeps to "may".
card_knows_may() {
  comes=$PROGRAM
  if ! _stands_at "$PROGRAM" "$version"; then
    _bring_commit https://github.com/krzysztofdudek/Concierge "$version" || return 1
    comes=$_kept/tree
  fi
  has_may "$comes" || {
    broken "the setting may needs Concierge 0.5.0 or newer, and version on the card names an older one" "take version off the card, or name a newer commit"
    return 1
  }
}

# Whether somebody else wrote a "may" into config.json. Sets standing to the field, and whose to those of hosts whose "may"
# there is not the one of the card.
limits_by_hand() {
  standing=$(_plain "$(_get field "$CONFIG/config.json" computers)")
  case $standing in *'"'[mM][aA][yY]'":'* | *\\u*) ;; *) return 1 ;; esac
  ! _there "$computers" || return 1
  whose=
  while IFS= read -r one; do
    there=$(_plain "$(_get field "$CONFIG/config.json" "computers.\"$one\".may" 2>/dev/null)")
    [ -z "$there" ] || [ "$there" = "$(_plain "$(may_of "$one")")" ] || whose="$whose${whose:+, }$one"
  done <<NAMES
$names
NAMES
}

# The field as it stands, when it says the same in another order. Else what is given. With the same length and all that
# is given in it, there is room for nothing else.
as_it_stands() {
  stands=$(_get field "$CONFIG/config.json" computers) || :
  one=$(_plain "$stands")
  other=$(_plain "$1")
  if [ ${#one} = ${#other} ] && [ "$one" != "$other" ]; then
    printf '{"computers": %s}\n' "$1" > "$CACHE/computers.json"
    while IFS= read -r one; do
      for key in ssh profiles may.sites may.scripts; do
        key="computers.\"$one\".$key"
        [ "$(_plain "$(_get field "$CONFIG/config.json" "$key" 2>/dev/null)")" = "$(_plain "$(_get field "$CACHE/computers.json" "$key" 2>/dev/null)")" ] || stands=
      done
    done <<NAMES
$names
NAMES
  elif [ "$one" != "$other" ]; then stands=
  fi
  printf '%s\n' "${stands:-$1}"
}

# "plan" shows each change of the setting may as one that opens. Whose "may" goes altogether it names too.
unlimited_now() {
  while IFS= read -r one; do
    [ -n "$one" ] && [ -z "$(may_of "$one")" ] && [ -n "$(_get field "$CONFIG/config.json" "computers.\"$one\".may" 2>/dev/null)" ] || continue
    case $allowed in *"$(quoted "$one"): {"*) act "$one without a may, so it may ask all that its profiles show" : ;; esac
  done <<NAMES
$names
NAMES
}

# "serve" reads config.json again and again, so it goes on without the field. A field that somebody else wrote there
# stays, and only the end of the service shuts out who it names.
nobody_asks() {
  ! _there "$computers" || _take "$computers"
  [ -z "$(_get field "$CONFIG/config.json" computers)" ] || _service_off concierge
}

# "serve" connects out to the others and runs the person's schedules. It runs without either, because they may name a
# schedule in config.json at any time. "schedules" and "alarm" there are theirs.
on_laptop() {
  if [ -z "$allowed" ] && named_by_hand; then return 0; fi
  # A window to sign in needs the desktop, and a browser goes on when the service ends.
  SERVICE_IN_DESKTOP=yes
  late=
  # Only one that starts now is surely the new one.
  if ! knows_may && has_may "$PROGRAM" && { [ -n "$limited" ] || [ "$CHANGED" = yes ]; }; then late=yes CHANGED=yes; fi
  service concierge node "$PROGRAM/bin/concierge.mjs" serve
  [ -n "$late" ] || return 0
  if ! runs concierge; then
    [ -z "$limited" ] || waits "$limited may ask nothing yet, because concierge serve did not start on $COMPUTER. Sign in to its desktop, then loading-dock up $COMPUTER"
    return 0
  fi
  : > "$CACHE/knows-may"
  [ -z "$limited" ] || let_in
}

# Whether somebody else wrote who may ask into config.json, and says so.
named_by_hand() {
  [ -n "$(_get field "$CONFIG/config.json" computers)" ] && ! _there "$computers" || return 1
  with=
  ! limits_by_hand || with=", and copy what stands there behind \"may\" into the setting may, as name={…}"
  waits "On $COMPUTER the field computers in $(_short "$CONFIG/config.json") names who may use the browser, and Loading Dock did not write it. Name them in hosts on the card$with, or take the field out. Until then concierge serve does not run"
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
    broken "npm did not install what Concierge needs" "read $(_short "$CACHE/npm.txt") on $COMPUTER, then loading-dock up $COMPUTER"
    return 1
  fi
  echo "$wanted" > "$CACHE/installed"
  did "installed what Concierge needs"
}

# Fetched now and not at the first command, so that "check" can see whether the system has what it needs.
chromium() {
  before=$(ls "$PROGRAM/browsers" 2>/dev/null || :)
  if ! PLAYWRIGHT_BROWSERS_PATH="$PROGRAM/browsers" node "$PROGRAM/node_modules/playwright-core/cli.js" install --no-shell chromium </dev/null > "$CACHE/chromium.txt" 2>&1; then
    broken "Chromium did not come" "read $(_short "$CACHE/chromium.txt") on $COMPUTER, then loading-dock up $COMPUTER"
    return 1
  fi
  [ "$(ls "$PROGRAM/browsers" 2>/dev/null || :)" = "$before" ] || did "fetched Chromium"
}

# An agent program copies the whole folder of a plugin, and here that is the whole repository. So it gets a checkout
# of its own, without Chromium and the packages.
plugin_for_agents() {
  program=$PROGRAM
  PROGRAM=$CACHE/plugin
  fetch https://github.com/krzysztofdudek/Concierge "$version"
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
  line="sudo $(_short "$(command -v node)") $(_short "$PROGRAM")/node_modules/playwright-core/cli.js install-deps chromium"
  # The package is called procps wherever there is apt-get, and install-deps knows no other system.
  have ps || line="sudo apt-get install -y procps && $line"
  waits "Type on $COMPUTER: $line"
  return 1
}

# On another computer "status" says whether the one with the browser answers. One that sleeps only waits.
check() {
  [ "$COMPUTER" != "$laptop" ] || system_has_it || return 0
  if [ "$COMPUTER" = "$laptop" ] && [ -z "$hosts" ] && ! taken concierge && named_by_hand; then return 0; fi
  ended=0
  said=$(concierge status 2>&1) || ended=$?
  # Its own words name sites.
  case $ended.$said in 1.*'ask nothing'*)
    broken "On $laptop Concierge lets $([ "$COMPUTER" = "$laptop" ] && echo "a computer" || echo "$COMPUTER") ask nothing, because of what stands in config.json there" "see hosts and may on the card of $laptop, then loading-dock up $laptop"
    return ;;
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

off() {
  if taken concierge; then
    # Loading Dock deletes the settings and the program folder of a plugin that goes, and these serve one from elsewhere.
    if [ -f "$CONFIG/config.json" ] || [ -d "$PROGRAM/browsers" ]; then
      echo "  concierge: Concierge was installed by hand on $COMPUTER. Take it off the way it came first"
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
    did "kept config.json in $(_short "$DATA")"
  fi
  [ ! -d "$DATA/local" ] || did "the profiles with their sign-ins stay in $(_short "$DATA")/local"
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
