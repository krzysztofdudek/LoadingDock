up() {
  here || return 1
  # One that the person installed themselves stays theirs.
  if taken concierge; then theirs; return 0; fi
  # What "off" put aside, since the config folder goes with the plugin.
  if [ -f "$DATA/config.json" ] && [ ! -f "$CONFIG/config.json" ]; then act "" config_back; fi
  fetch https://github.com/krzysztofdudek/Concierge "$version"
  act "" dependencies || return 1
  act "" chromium || return 1
  launcher concierge node "$PROGRAM/bin/concierge.mjs"
  plugin_for_agents
}

config_back() {
  mv "$DATA/config.json" "$CONFIG/config.json"
  did "put config.json back"
}

here() {
  [ "$COMPUTER" != "$laptop" ] || return 0
  waits "Concierge stands only on the computer where you sit, for now. Take concierge off the card of $COMPUTER"
  return 1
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

check() {
  here || return 0
  system_has_it || return 0
  ended=0
  said=$(concierge status 2>&1) || ended=$?
  case $ended in
    0) ;;
    3) waits "On $COMPUTER Concierge ${said#concierge * }" ;;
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
  close_browsers || return 1
  if [ -f "$CONFIG/config.json" ]; then
    mv "$CONFIG/config.json" "$DATA/config.json"
    did "kept config.json in $(_short "$DATA")"
  fi
  undo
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
