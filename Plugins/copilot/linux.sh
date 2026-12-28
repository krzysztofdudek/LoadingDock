up() { have copilot || installer bash https://gh.io/copilot-install; }

check() { have copilot || broken "Copilot is gone" "loading-dock up $COMPUTER"; }

off() {
  undo
  brought || return 0
  rm -f "${HOME:?}/.local/bin/copilot"
  did "deleted the program. Its settings and conversations stay in ~/.copilot"
}
