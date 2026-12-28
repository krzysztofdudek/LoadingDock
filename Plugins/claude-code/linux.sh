up() { have claude || installer bash https://claude.ai/install.sh; }

check() {
  have claude || { broken "Claude Code is gone" "loading-dock up $COMPUTER"; return; }
  claude auth status >/dev/null 2>&1 </dev/null || waits "Type on $COMPUTER: claude auth login"
}

off() {
  undo
  brought || return 0
  rm -rf "${HOME:?}/.local/bin/claude" "${HOME:?}/.local/share/claude"
  did "deleted the program. Its settings and conversations stay in ~/.claude"
}
