# One folder of commands, ~/.oma/bin, comes first in what agents run here, also over ssh. In the person's own terminal
# nothing changes. It belongs to Loading Dock itself and to no plugin: it is laid with the first command in that folder,
# and goes with the last one. It has a list of its own, as a plugin has, in ~/.oma/loading-dock/shell.

_has_commands() {
  cat "$OWN"/data/*/made "$OWN"/data/*/now 2>/dev/null | grep -qF "file$_tab$OMA/bin/"
}

# Each program's own way. A new agent program gets its lines here.
_lay_ways() {
  echo 'export PATH="$HOME/.oma/bin:$PATH"' > "$CACHE/env.sh"
  lay "$CACHE/env.sh" .oma/loading-dock/env.sh
  _env=$(quoted "$OWN/env.sh")
  if have claude; then
    read -r _hook <<'END'
{"hooks": [{"type": "command", "command": "[ -z \"$CLAUDE_ENV_FILE\" ] || echo 'export PATH=$HOME/.oma/bin:$PATH' >> \"$CLAUDE_ENV_FILE\""}]}
END
    item .claude/settings.json hooks.SessionStart "$_hook" || :
  fi
  if have copilot; then fields .copilot/settings.json bashEnv true env.BASH_ENV "$_env" || :; fi
  if have codex; then
    case ${SHELL:-} in
      # zsh reads no BASH_ENV, so Codex gets the whole PATH as a zsh that signs in has it now.
      */zsh)
        _path=$(env -i HOME="$HOME" PATH=/usr/bin:/bin "$SHELL" -lc 'print -r -- $PATH' 2>/dev/null | tail -n 1)
        codex_fields shell_environment_policy.set.PATH "$(quoted "$OMA/bin:${_path:-/usr/bin:/bin}")" || : ;;
      *) codex_fields shell_environment_policy.set.BASH_ENV "$_env" || : ;;
    esac
  fi
  # A command over ssh, which no program of an agent starts. A dash reads nothing then, and there the path is typed.
  case ${SHELL:-} in
    */zsh) block .zshenv '[[ -o interactive ]] || [[ -z $SSH_CONNECTION$SSH_CLIENT ]] || path=($HOME/.oma/bin $path)' ;;
    */bash) block .bashrc 'case $- in *i*) ;; *) [ -z "$SSH_CONNECTION$SSH_CLIENT" ] || PATH="$HOME/.oma/bin:$PATH" ;; esac' ;;
  esac
}

# Asks a shell that is started as ssh starts it. The bash of a Mac cannot be asked like this.
_ask_ssh() {
  case ${SHELL:-}.$SYSTEM in
    */zsh.*) _rc=.zshenv _got=$(env -i HOME="$HOME" SSH_CONNECTION=x PATH=/usr/bin:/bin "$SHELL" -c 'print -r -- $PATH' 2>/dev/null | tail -n 1) ;;
    */bash.linux) _rc=.bashrc _got=$(env -i HOME="$HOME" SSH_CLIENT=x PATH=/usr/bin:/bin "$SHELL" -c 'echo "$PATH"' 2>/dev/null </dev/null | tail -n 1) ;;
    *) return 0 ;;
  esac
  case $_got in
    "$OMA/bin":*) ;;
    *) waits "On $COMPUTER a command over ssh does not look into ~/.oma/bin first. See what in ~/$_rc changes PATH after the first lines" ;;
  esac
}

shell_path() (
  NAME=loading-dock
  ON=$OWN/shell
  CACHE=$ON/cache
  ANSWER=$WORK/answers/.shell
  CHANGED=
  : > "$ANSWER"
  if [ "$verb" = up ]; then
    [ -d "$ON" ] || _has_commands || exit 0
    mkdir -p "$CACHE"
    [ ! -f "$ON/now" ] || cat "$ON/now" >> "$ON/made"
    : > "$ON/now"
    if _has_commands; then
      _lay_ways
      take_left
      mv -f "$ON/now" "$ON/made"
      _ask_ssh
    else
      undo
      rm -rf "${ON:?}" "${OWN:?}/env.sh"
    fi
  elif [ -f "$ON/made" ] && _has_commands; then
    look_at_list
    _ask_ssh
  fi
  sort -u "$ANSWER" | sed "s/^broken$_tab/  broken   $NAME: /; s/^waits$_tab/  waits    $NAME: /" >> "$WORK/rest"
)

