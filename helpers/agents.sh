# The agent programs that can take an agent plugin and a skill, by the name of their command. To add one, write that name
# into AGENTS and give it these five lines. "add" and "off" get the folder of the agent plugin, its marketplace and its
# name. "there", "where" and "state" get the last two. "where" reads only files, because a program that is asked may write or
# download: it prints what programs/where.awk says, and fails when nobody can tell.

AGENTS='claude codex copilot agy grok'

# What a card calls a program in the setting "agents": the name of its plugin in the public list. plugin.awk holds the same names.
_listed_as() {
  case $1 in claude) echo claude-code ;; agy) echo antigravity ;; *) echo "$1" ;; esac
}

# Whether the setting "agents" lets the plugin reach a program, there or not. Without the setting it is "all".
reaches() {
  [ "$agents" != all ] || return 0
  case " $agents " in *" $(_listed_as "$1") "*) return 0 ;; esac
  return 1
}

# "drop", "leave", "market" and "install" take out and put in a plugin and a marketplace alone, for what a yes replaces and
# for its way back. "state" prints whether the program has a plugin on or off, and the folder that it reads. Only a program whose
# files tell what it has needs them.
agent() {
  case $1.$2 in
    # Without --keep-data it deletes what the plugin has written down for the person.
    claude.drop)     claude plugin uninstall "$5@$4" --keep-data || claude plugin uninstall "$5@$4" ;;
    codex.drop)      codex plugin remove "$5@$4" ;;
    copilot.drop)    copilot plugin uninstall "$5@$4" ;;
    codex.install)   codex plugin add "$5@$4" ;;
    *.install)       "$1" plugin install "$5@$4" ;;
    # It still counts what came from the marketplace before that was led to ours. By force it lets go of all, so not when
    # somebody has brought another plugin out of it.
    copilot.leave)
      copilot plugin marketplace remove "$4" || {
        _ours_there=$5
        # shellcheck disable=SC2143
        [ -n "$5" ] && [ -z "$(_where copilot "$4" "$5" | sed -n 3p | grep brought)" ] && copilot plugin marketplace remove "$4" --force
      } ;;
    *.leave)         "$1" plugin marketplace remove "$4" ;;
    *.market)        "$1" plugin marketplace add "$3" ;;

    claude.skills) echo .claude/skills ;;
    # It reads our folder where it lies. But one that is installed keeps its old version in "claude plugin list --json" until
    # an update.
    claude.add)    claude plugin marketplace add "$3"; claude plugin install "$5@$4"; claude plugin update "$5@$4" ;;
    claude.there)  claude plugin list --json | grep -q "\"$4@$3\"" ;;
    claude.where)  _where claude "$3" "$4" ;;
    claude.state | copilot.state) _where "$1" "$3" "$4" state ;;
    claude.off)    claude plugin uninstall "$5@$4"; claude plugin marketplace remove "$4" ;;

    codex.skills) echo .codex/skills ;;
    # It takes no marketplace from a second folder under the same name.
    codex.add)
      codex plugin marketplace add "$3" || { codex plugin marketplace remove "$4"; codex plugin marketplace add "$3"; }
      codex plugin add "$5@$4" ;;
    codex.there)  codex plugin list --json | grep -q "\"$4@$3\"" ;;
    codex.where)  _one_version "$(_where codex "$3" "$4")" ;;
    # Of several versions nobody can tell which one it reads.
    codex.state)
      _found=$(_where codex "$3" "$4" state) || return 1
      [ -n "$_found" ] || return 0
      _count_versions "$(printf '%s\n' "$_found" | sed -n 2p)"
      [ $_versions -le 1 ] || return 1
      printf '%s\n' "$_found" | sed -n 1p
      printf '%s\n' "$_version" ;;
    codex.off)    codex plugin remove "$5@$4"; codex plugin marketplace remove "$4" ;;

    copilot.skills) echo .copilot/skills ;;
    # Nor does Copilot. To take the old one off deletes its folder, out of which a conversation may run something right now. In
    # its settings the marketplace is led to ours, and then the old folder stays until the plugin goes.
    copilot.add)
      copilot plugin marketplace add "$3" || grep -qsF "\"$3\"" "$HOME/.copilot/settings.json" ||
        _edit set "$HOME/.copilot/settings.json" "extraKnownMarketplaces.\"$4\".source" "{ \"source\": \"directory\", \"path\": $(quoted "$3") }" "$WORK/parents" ||
        { copilot plugin uninstall "$5@$4"; copilot plugin marketplace remove "$4"; copilot plugin marketplace add "$3"; }
      copilot plugin install "$5@$4" ;;
    copilot.there)  copilot plugin list --json | grep -q "\"$4\"" ;;
    copilot.where)  _where copilot "$3" "$4" ;;
    copilot.off)    copilot plugin uninstall "$5@$4"; agent copilot leave "" "$4" "$5" ;;

    # Antigravity takes the folder of one plugin, not a marketplace. Nobody has seen yet how it writes down its plugins,
    # but without its folder it has none.
    agy.skills) echo .gemini/config/skills ;;
    agy.add)    _from=$(_plugin_folder "$3" "$5") && agy plugin install "$_from" ;;
    agy.there)  agy plugin list --json | grep -q "\"name\": *\"$4\"" ;;
    agy.where)  [ ! -e "$HOME/.gemini" ] ;;
    agy.off)    agy plugin uninstall "$5" ;;

    # Grok Build names a marketplace after its folder, so it takes the folder of one plugin too. It copies that
    # folder, and takes a newer one only after the old one is gone. How it writes them down, nobody has seen either.
    grok.skills) echo .grok/skills ;;
    grok.add)    _from=$(_plugin_folder "$3" "$5") && { grok plugin uninstall "$5"; grok plugin install "$_from" --trust; } ;;
    grok.there)  grok plugin list --json | grep -q "\"name\": *\"$4\"" ;;
    grok.where)  [ ! -e "$HOME/.grok" ] ;;
    grok.off)    grok plugin uninstall "$5" ;;
  esac
}

# _plugin_folder <folder of the marketplace> <name>   where that plugin lies in it. Fails for one that lies elsewhere.
_plugin_folder() {
  _source=$(LC_ALL=C awk -v file="$1/.claude-plugin/marketplace.json" -v wanted="$2" -f "$TOOLS/json.awk" -f "$TOOLS/marketplace.awk")
  [ -n "$_source" ] || return 1
  printf '%s/%s' "$1" "${_source#./}"
}

_where() {
  _ASKED=${4:-} _PROGRAM=$1 _HOME=$HOME _MARKET=$2 _NAME=$3 _OURS=${_ours_there:-} _LEADS=$PLACE/program LC_ALL=C awk -f "$TOOLS/json.awk" -f "$TOOLS/where.awk" </dev/null
}

_count_versions() {
  _versions=0 _version=
  for _one in "$1"/*/; do
    # A link is an old version that is kept for the conversations that run.
    [ -L "${_one%/}" ] || [ ! -d "$_one" ] || { _versions=$((_versions + 1)); _version=${_one%/}; }
  done
}

# What _where prints, with the folder of the one version in it. When there is not one, nobody can tell what Codex reads.
_one_version() {
  [ -n "$1" ] || return 0
  _cached=$(printf '%s\n' "$1" | sed -n 1p)
  if [ -z "$_cached" ]; then printf '%s\n' "$1"; return 0; fi
  _count_versions "$_cached"
  if [ $_versions = 1 ]; then
    printf '%s\n' "$_version"
    printf '%s\n' "$1" | sed 1d
  elif [ -n "$(printf '%s\n' "$1" | sed -n 3p)" ]; then printf '%s\n' "$1"
  else
    _said="its files are not where Codex keeps them"
    [ $_versions = 0 ] || _said="Codex has $_versions versions of it, and nobody can tell which one it reads"
    printf '%s\n' "$1" | awk -v said="$_said" 'NR == 1 { $0 = "-" } NR == 3 { $0 = said } { print } END { print "unread" }'
  fi
}
