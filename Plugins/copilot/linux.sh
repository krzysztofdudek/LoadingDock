up() {
  have copilot || installer bash https://gh.io/copilot-install
  only ask "$ask" false
  only memory "$memory" false
  only effort "$effort" none minimal low medium high xhigh max
  only context "$context" default long_context
  number skill_room "$skill_room"
  set --
  [ -z "$ask" ] || set -- defaultPermissionMode '"allow-all"'
  [ -z "$model" ] || set -- "$@" model "$(quoted "$model")"
  [ -z "$effort" ] || set -- "$@" effortLevel "$(quoted "$effort")"
  [ -z "$context" ] || set -- "$@" contextTier "$(quoted "$context")"
  [ -z "$memory" ] || set -- "$@" memory false
  [ $# = 0 ] || fields .copilot/settings.json "$@"
  [ -z "$skill_room" ] || room
}

# Copilot takes this from its environment alone, so it stands where a shell and a service of the person read theirs.
room() {
  block .profile "export SKILL_CHAR_BUDGET=$skill_room"
  block .bashrc "export SKILL_CHAR_BUDGET=$skill_room"
  echo "SKILL_CHAR_BUDGET=$skill_room" > "$CACHE/room"
  lay "$CACHE/room" .config/environment.d/loading-dock-copilot.conf
}

check() { have copilot || broken "Copilot is gone" "loading-dock up $COMPUTER"; }

off() {
  undo
  brought || return 0
  rm -f "${HOME:?}/.local/bin/copilot"
  did "deleted the program. Its settings and conversations stay in ~/.copilot"
}
