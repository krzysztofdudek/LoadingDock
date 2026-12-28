# The agent programs that can take an agent plugin and a skill, by the name of their command. To add one, write that name
# into AGENTS and give it these four lines. "add" and "off" get the folder of the agent plugin, its marketplace and its
# name. "there" gets the last two.

AGENTS='claude codex copilot agy grok'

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

    # Antigravity takes the folder of one plugin, not a marketplace.
    agy.skills) echo .gemini/config/skills ;;
    agy.add)    _from=$(_plugin_folder "$3" "$5") && agy plugin install "$_from" ;;
    agy.there)  agy plugin list --json | grep -q "\"name\": *\"$4\"" ;;
    agy.off)    agy plugin uninstall "$5" ;;

    # Grok Build names a marketplace after its folder, so it takes the folder of one plugin too. It copies that
    # folder, and takes a newer one only after the old one is gone.
    grok.skills) echo .grok/skills ;;
    grok.add)    _from=$(_plugin_folder "$3" "$5") && { grok plugin uninstall "$5"; grok plugin install "$_from" --trust; } ;;
    grok.there)  grok plugin list --json | grep -q "\"name\": *\"$4\"" ;;
    grok.off)    grok plugin uninstall "$5" ;;
  esac
}

# _plugin_folder <folder of the marketplace> <name>   where that plugin lies in it. Fails for one that lies elsewhere.
_plugin_folder() {
  _source=$(awk -v file="$1/.claude-plugin/marketplace.json" -v wanted="$2" -f "$TOOLS/json.awk" -f "$TOOLS/marketplace.awk")
  [ -n "$_source" ] || return 1
  printf '%s/%s' "$1" "${_source#./}"
}
