up() {
  have agy || installer bash https://antigravity.google/cli/install.sh
  only ask "$ask" false
  set --
  [ -z "$ask" ] || set -- 'toolPermission="request-review"' '"always-proceed"' agentMode '"accept-edits"' allowNonWorkspaceAccess=false true
  [ -z "$model" ] || set -- "$@" model "$(quoted "$model")"
  [ $# = 0 ] || fields .gemini/antigravity-cli/settings.json "$@"
}

check() {
  have agy || { broken "Antigravity is gone" "loading-dock up $COMPUTER"; return; }
  agy login --status >/dev/null 2>&1 </dev/null || waits "Type on $COMPUTER: agy login --no-browser"
}

off() {
  undo
  brought || return 0
  rm -rf "${HOME:?}/.local/bin/agy" "${HOME:?}/.cache/antigravity"
  did "deleted the program. Its settings and conversations stay in ~/.gemini"
}
