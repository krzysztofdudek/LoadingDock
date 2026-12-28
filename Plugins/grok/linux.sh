up() {
  if ! have grok; then
    # The installer writes over these, whoever has them. Cursor's command line is also "agent".
    # Looked at as files: "agent" is a function of Loading Dock here.
    for one in agent agent-host; do
      at=$HOME/.local/bin/$one
      [ -e "$at" ] || [ -L "$at" ] || continue
      case $(readlink "$at") in
        "$HOME/.grok/"* | agent-host) ;;
        *)
          waits "On $COMPUTER there is a command $one already, $(_short "$at"), and the installer of Grok Build would write over it. Remove or rename it, or take grok off this computer"
          return 1 ;;
      esac
    done
  fi
  installer bash https://x.ai/cli/unified/install.sh grok
  only ask "$ask" false
  only memory "$memory" false
  # config.toml is written by Grok too, so the settings lie in the layer below it, in a file of their own.
  {
    [ -z "$ask" ] || printf '[ui]\npermission_mode = "always-approve"\n'
    [ -z "$model$effort" ] || echo '[models]'
    [ -z "$model" ] || printf 'default = %s\n' "$(quoted "$model")"
    [ -z "$effort" ] || printf 'default_reasoning_effort = %s\n' "$(quoted "$effort")"
    [ -z "$memory" ] || printf '[memory]\nenabled = false\n[memory_v2]\nenabled = false\n'
  } > "$CACHE/managed_config.toml"
  [ ! -s "$CACHE/managed_config.toml" ] || lay "$CACHE/managed_config.toml" .grok/managed_config.toml
}

check() {
  have grok || { broken "Grok Build is gone" "loading-dock up $COMPUTER"; return; }
  # "whoami" ends well without a sign-in too, so what it says is read.
  grok whoami --format json 2>/dev/null </dev/null | grep -q '"isAuthenticated": *true' \
    || waits "Type on $COMPUTER: grok login --device-auth"
}

off() {
  undo
  brought || return 0
  # Only the links that lead to this program: the same names may be another program's by now.
  for one in agent agent-host grok gork cursor-agent; do
    at=$HOME/.local/bin/$one
    case $(readlink "$at") in
      "$HOME/.grok/bin/$one" | agent-host) rm -f "$at" ;;
    esac
  done
  for one in agent agent-host grok gork; do rm -f "${HOME:?}/.grok/bin/$one"; done
  rm -rf "${HOME:?}"/.grok/downloads/agent-host-* "${HOME:?}/.grok/runtime"
  did "deleted the program. Its settings and conversations stay in ~/.grok"
}
