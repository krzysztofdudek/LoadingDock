up() {
  have codex || installer sh https://chatgpt.com/codex/install.sh
  only ask "$ask" false
  only memory "$memory" false
  number context "$context"
  set --
  [ -z "$ask" ] || set -- approval_policy '"never"' sandbox_mode '"danger-full-access"'
  [ -z "$model" ] || set -- "$@" model "$(quoted "$model")"
  [ -z "$effort" ] || set -- "$@" model_reasoning_effort "$(quoted "$effort")"
  [ -z "$context" ] || set -- "$@" model_auto_compact_token_limit "$context"
  [ -z "$memory" ] || set -- "$@" features.memories false
  [ $# = 0 ] || codex_fields "$@"
}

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
