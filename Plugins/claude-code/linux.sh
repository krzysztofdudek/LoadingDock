up() {
  have claude || installer bash https://claude.ai/install.sh
  only ask "$ask" false
  only memory "$memory" false
  only effort "$effort" low medium high xhigh
  number context "$context"
  set --
  [ -z "$ask" ] || set -- permissions.defaultMode '"bypassPermissions"' skipDangerousModePermissionPrompt true
  [ -z "$model" ] || set -- "$@" model "$(quoted "$model")"
  [ -z "$effort" ] || set -- "$@" effortLevel "$(quoted "$effort")"
  [ -z "$context" ] || set -- "$@" autoCompactWindow "$context"
  [ -z "$memory" ] || set -- "$@" autoMemoryEnabled false
  [ $# = 0 ] || fields .claude/settings.json "$@"
}

signed_in() {
  claude auth status >/dev/null 2>&1 </dev/null || waits "Type on $COMPUTER: claude auth login"
}

check() {
  have claude || { broken "Claude Code is gone" "loading-dock up $COMPUTER"; return; }
  signed_in
}

off() {
  undo
  brought || return 0
  rm -rf "${HOME:?}/.local/bin/claude" "${HOME:?}/.local/share/claude"
  did "deleted the program. Its settings and conversations stay in ~/.claude"
}
