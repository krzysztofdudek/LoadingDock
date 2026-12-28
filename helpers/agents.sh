# The agent programs that can take an agent plugin and a skill. To add one, write its name into AGENTS and give it these four lines.
# "add" and "off" get the folder of the agent plugin, its marketplace and its name. "there" gets the last two.

AGENTS='claude codex copilot'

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
  esac
}
