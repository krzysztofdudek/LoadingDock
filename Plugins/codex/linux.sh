up() { have codex || installer sh https://chatgpt.com/codex/install.sh; }

check() {
  have codex || { broken "Codex is gone" "loading-dock up $COMPUTER"; return; }
  codex login status >/dev/null 2>&1 </dev/null || waits "Type on $COMPUTER: codex login --device-auth"
}

off() {
  undo
  brought || return 0
  rm -rf "${HOME:?}/.local/bin/codex" "${HOME:?}/.codex/packages"
  did "deleted the program. Its settings and conversations stay in ~/.codex"
}
