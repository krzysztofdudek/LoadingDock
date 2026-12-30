# --- Codex, spoken to as its own window speaks to it ------------------------------------------------------------------
# "codex app-server" reads and writes its config and keeps what the person wrote there, comments too.

_codex() {
  have codex || return 1
  rm -f "$WORK/codex.in" "$WORK/codex.out"
  if [ -n "$LOOK" ]; then
    # It writes databases beside its config when it is only asked, so a look asks it about a copy.
    mkdir -p "$WORK/codex.home"
    [ ! -f "$HOME/.codex/config.toml" ] || cp "$HOME/.codex/config.toml" "$WORK/codex.home/config.toml"
  fi
  mkfifo "$WORK/codex.in" "$WORK/codex.out"
  (
    trap '' PIPE
    cd "$HOME" || exit 1
    if [ -n "$LOOK" ]; then
      CODEX_HOME=$WORK/codex.home
      export CODEX_HOME
    fi
    codex app-server < "$WORK/codex.in" > "$WORK/codex.out" 2>/dev/null &
    _server=$!
    exec 3> "$WORK/codex.in" 4< "$WORK/codex.out"
    (_stops_after_20 $_server) >/dev/null 2>&1 3>&- 4<&- &
    _guard=$!
    # However this ends, also with no answer: with bash as sh the one that waits holds open what the caller reads of us.
    trap '_call_off $_guard' EXIT
    printf '{"id":1,"method":"initialize","params":{"clientInfo":{"name":"loading-dock","version":"1"}}}\n' >&3
    _answer 1 >/dev/null || exit 1
    printf '{"method":"initialized"}\n{"id":2,"method":"%s","params":%s}\n' "$1" "$2" >&3
    _ended=0
    _answer 2 || _ended=1
    exec 3>&-
    wait $_server 2>/dev/null || :
    exit $_ended
  )
}

# The line with the answer of that number. Fails when it is an error, or none comes.
_answer() {
  while IFS= read -r _said <&4; do
    # shellcheck disable=SC1083
    case $_said in
      *'"method":'*) ;;
      *'"id":'"$1"[,}]*)
        printf '%s\n' "$_said"
        case $_said in *'"result":'*) return 0 ;; *) return 1 ;; esac ;;
    esac
  done
  return 1
}

_codex_config() {
  [ ! -f "$WORK/codex.json" ] || return 0
  _codex config/read '{"includeLayers":true}' > "$WORK/codex.read" || return 1
  _FILE=$WORK/codex.read LC_ALL=C awk -v op=layer -f "$TOOLS/json.awk" -f "$TOOLS/codex.awk" > "$WORK/codex.json"
}

# Codex runs a hook of a plugin only after somebody trusted it, and asks again when the hook changes. What Loading Dock
# gave it, the person has named already.
_hooks() {
  _codex hooks/list "{\"cwds\":[$(quoted "$HOME")]}" > "$WORK/codex.hooks" || return 1
  _FILE=$WORK/codex.hooks _PLUGIN=$2 LC_ALL=C awk -v op="$1" -f "$TOOLS/json.awk" -f "$TOOLS/codex.awk"
}

_trust() {
  if _untrusted=$(_hooks untrusted "$1"); then
    [ -n "$_untrusted" ] || return 0
    if _codex config/batchWrite "{\"edits\":[{\"keyPath\":\"hooks.state\",\"value\":{$_untrusted},\"mergeStrategy\":\"upsert\"}]}" >/dev/null; then
      rm -f "$WORK/codex.json"
      did "trusted the hooks of ${1%@*} in codex"
      return 0
    fi
  fi
  waits "On $COMPUTER type /hooks in Codex, and trust the plugin ${1%@*}"
}

_distrust() {
  have codex || return 0
  _edits=$(_hooks forget "$1") || return 0
  [ -z "$_edits" ] || _codex config/batchWrite "{\"edits\":[$_edits]}" >/dev/null || :
  rm -f "$WORK/codex.json"
}
