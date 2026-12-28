up() {
  have cursor-agent || installer bash https://cursor.com/install
  only ask "$ask" false
  [ -z "$ask" ] || fields .cursor/cli-config.json 'approvalMode="allowlist"' '"unrestricted"'
}

# "status" ends well also when nobody is signed in, so its words are read.
check() {
  have cursor-agent || { broken "the agent of Cursor is gone" "loading-dock up $COMPUTER"; return; }
  cursor-agent status --format json </dev/null 2>/dev/null | grep -q '"isAuthenticated": *true' ||
    waits "Type on $COMPUTER: NO_OPEN_BROWSER=1 cursor-agent login"
}

off() {
  undo
  brought || return 0
  # Other programs call their command "agent" too.
  case $(readlink "$HOME/.local/bin/agent" 2>/dev/null) in
    */cursor-agent/*) rm -f "${HOME:?}/.local/bin/agent" ;;
  esac
  rm -rf "${HOME:?}/.local/bin/cursor-agent" "${HOME:?}/.local/share/cursor-agent"
  did "deleted the program. Its settings and conversations stay in ~/.cursor"
}
