up() {
  npm_command lawcheck dist/bin.cjs || return 1
  program=$PROGRAM
  PROGRAM=$CACHE/plugin
  fetch https://github.com/krzysztofdudek/Lawcheck "$commit"
  # Its own marketplace sends the agent programs to GitHub for the plugin. Ours gives them the folder that was brought.
  market=$PROGRAM/.claude-plugin/marketplace.json
  if grep -qs git-subdir "$market"; then
    # A look has only a link to what was brought, until a helper or a word such as this one is to change it.
    touch "$market"
    echo '{ "name": "lawcheck-marketplace", "owner": { "name": "Loading Dock" }, "plugins": [ { "name": "lawcheck", "source": "./plugin" } ] }' > "$market"
  fi
  EARLIER=yes
  agent_plugin lawcheck
  PROGRAM=$program
}

check() {
  lawcheck --version >/dev/null 2>&1 || broken "lawcheck does not start" "loading-dock up $COMPUTER"
}
