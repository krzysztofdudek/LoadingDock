up() {
  npm_command whycheck dist/cli.js || return 1
  program=$PROGRAM
  PROGRAM=$CACHE/plugin
  fetch https://github.com/krzysztofdudek/Whycheck "$commit"
  EARLIER=yes
  agent_plugin whycheck
  PROGRAM=$program
}

check() {
  whycheck --version >/dev/null 2>&1 || broken "whycheck does not start" "loading-dock up $COMPUTER"
}
