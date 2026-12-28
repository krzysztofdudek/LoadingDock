computers="field$_tab$CONFIG/config.json${_tab}computers"

# "serve" reads from config.json who may ask, so whoever is no longer in "hosts" loses the browser at once.
withdraw() {
  _listed "service${_tab}concierge" || _listed "$computers" || return 0
  if unread; then
    # "serve" goes on with what it read last. Where the card names others by now, it would keep in whoever is out.
    if _listed "$computers" && { ! was hosts >/dev/null || [ "$(was hosts)" != "$hosts" ] || [ "$COMPUTER" != "$laptop" ]; }; then
      act "" _service_off concierge
      broken "$(_short "$CONFIG/config.json") cannot be read, and hosts or laptop on the card is another one by now, so concierge serve does not run until the file is mended" "mend the file with the person, then loading-dock up $COMPUTER"
    else _unreadable "$CONFIG/config.json"
    fi
    return 1
  fi
  who_may_ask || :
  if [ -n "$allowed" ]; then fields "$CONFIG/config.json" computers "{$allowed}"; else act "" nobody_asks; fi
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
  [ -z "$allowed" ] || fields "$CONFIG/config.json" computers "{$allowed}" || return 1
  [ -z "$refused" ] || return 1
  fetch https://github.com/krzysztofdudek/Concierge "$version"
  act "" dependencies || return 1
  [ "$COMPUTER" != "$laptop" ] || act "" chromium || return 1
  launcher concierge node "$PROGRAM/bin/concierge.mjs"
  if [ "$COMPUTER" = "$laptop" ]; then on_laptop; else fields "$CONFIG/config.json" browser '"elsewhere"' || return 1; fi
  # Last: on a computer with no agent program yet it fails, and the rest has to stand all the same.
  plugin_for_agents
}

# Sets allowed to who may ask, for config.json. Fails at a line that cannot be, and then the others are in it all the same.
who_may_ask() {
  allowed=
  [ "$COMPUTER" = "$laptop" ] || return 0
  ended=0
  names='|'
  while IFS= read -r one; do
    [ -n "$one" ] || continue
    if ! printf '%s\n' "$one" | LC_ALL=C grep -qE '^[^=]+=[^-: ][^: ]*: *[a-z0-9][a-z0-9-]*( *, *[a-z0-9][a-z0-9-]*)* *$'; then
      broken "the setting hosts cannot be \"$one\"" "write each as name=the word after ssh: profiles, such as Attic=attic: garden, studio"
      ended=1
      continue
    fi
    name=${one%%=*}
    rest=${one#*=}
    case $names in *"|$name|"*) broken "the setting hosts names $name twice" "write all its profiles in one line"; ended=1; continue ;; esac
    names="$names$name|"
    profiles=
    for profile in $(printf '%s\n' "${rest#*:}" | tr ',' ' '); do profiles="$profiles${profiles:+, }$(quoted "$profile")"; done
    allowed="$allowed${allowed:+, }$(quoted "$name"): {\"ssh\": $(quoted "${rest%%:*}"), \"profiles\": [$profiles]}"
  done <<HOSTS
$hosts
HOSTS
  return $ended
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
  service concierge node "$PROGRAM/bin/concierge.mjs" serve
}

# Whether somebody else wrote who may ask into config.json, and says so.
named_by_hand() {
  [ -n "$(_get field "$CONFIG/config.json" computers)" ] && ! _there "$computers" || return 1
  waits "On $COMPUTER the field computers in $(_short "$CONFIG/config.json") names who may use the browser, and Loading Dock did not write it. Name them in hosts on the card, or take the field out. Until then concierge serve does not run"
}

config_back() {
  mv "$DATA/config.json" "$CONFIG/config.json"
  did "put config.json back"
}

dependencies() {
  wanted=$(git -C "$PROGRAM" rev-parse HEAD)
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
