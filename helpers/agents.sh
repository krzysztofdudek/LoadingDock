# The agent programs that can take an agent plugin and a skill, by the name of their command. To add one, write that name
# into AGENTS and give it these four lines. "add" and "off" get the folder of the agent plugin, its marketplace and its
# name. "there" gets the last two.

AGENTS='claude codex copilot cursor-agent agy'

agent() {
  case $1.$2 in
    claude.skills) echo .claude/skills ;;
    claude.add)    claude plugin marketplace add "$3"; claude plugin install "$5@$4" ;;
    claude.there)  claude plugin list --json | grep -q "\"$4@$3\"" ;;
    claude.off)    claude plugin uninstall "$5@$4"; claude plugin marketplace remove "$4" ;;

    codex.skills) echo .codex/skills ;;
    codex.add)    codex plugin marketplace add "$3"; codex plugin add "$5@$4" ;;
    codex.there)  codex plugin list --json | grep -q "\"$4@$3\"" ;;
    codex.off)    codex plugin remove "$5@$4"; codex plugin marketplace remove "$4" ;;

    copilot.skills) echo .copilot/skills ;;
    copilot.add)    copilot plugin marketplace add "$3"; copilot plugin install "$5@$4" ;;
    copilot.there)  copilot plugin list --json | grep -q "\"$4\"" ;;
    copilot.off)    copilot plugin uninstall "$5@$4"; copilot plugin marketplace remove "$4" ;;

    # Cursor's command has no way to install one. It reads the folders that lie here, but not links to elsewhere.
    cursor-agent.skills) echo .cursor/skills ;;
    cursor-agent.add)    _copy_plugin "$3" "$5" "$HOME/.cursor/plugins/local" ;;
    cursor-agent.there)  [ -d "$HOME/.cursor/plugins/local/$4" ] ;;
    cursor-agent.off)    rm -rf "${HOME:?}/.cursor/plugins/local/${5:?}" ;;

    # Antigravity takes the folder of one plugin, not a marketplace.
    agy.skills) echo .gemini/config/skills ;;
    agy.add)    _from=$(_plugin_folder "$3" "$5") && agy plugin install "$_from" ;;
    agy.there)  agy plugin list --json | grep -q "\"name\": *\"$4\"" ;;
    agy.off)    agy plugin uninstall "$5" ;;
  esac
}

# _plugin_folder <folder of the marketplace> <name>   where that plugin lies in it. Fails for one that lies elsewhere.
_plugin_folder() {
  _source=$(awk -v file="$1/.claude-plugin/marketplace.json" -v wanted="$2" -f "$TOOLS/json.awk" -f "$TOOLS/marketplace.awk")
  [ -n "$_source" ] || return 1
  printf '%s/%s' "$1" "${_source#./}"
}

_copy_plugin() {
  _from=$(_plugin_folder "$1" "$2") || return 1
  rm -rf "${3:?}/${2:?}"
  mkdir -p "$3"
  cp -R "$_from" "$3/$2"
  rm -rf "${3:?}/$2/.git"
}
