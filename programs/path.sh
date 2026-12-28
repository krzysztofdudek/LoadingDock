# One folder of commands, ~/.oma/bin. It comes first in what agents run here, also over ssh, and last in the person's own
# terminal, so that nothing of theirs is shadowed there. A card with "terminal": false leaves their terminal as it is. It
# belongs to Loading Dock itself and to no plugin: it is laid with the first command in that folder, and goes with the
# last one. It has a list of its own, as a plugin has, in ~/.oma/loading-dock/shell.

_has_commands() {
  cat "$OWN"/data/*/made "$OWN"/data/*/now 2>/dev/null | grep -qF "file$_tab$OMA/bin/"
}

# What the person's own terminal reads, with bash or zsh. A Mac opens it as a sign-in, and then bash reads the first of
# these three that is there, and not .bashrc.
_terminal_files() {
  case ${SHELL:-} in
    */zsh) echo .zshrc ;;
    */bash)
      echo .bashrc
      if [ -f "$HOME/.bash_profile" ]; then echo .bash_profile
      elif [ -f "$HOME/.bash_login" ]; then echo .bash_login
      else echo .profile
      fi ;;
  esac
}

# What _lay_ways writes for agents here, in one line of "plan".
_plan_agents() {
  _who=
  ! have claude || _who="|Claude Code"
  case ${SHELL:-} in */bash | */zsh) ! have copilot || _who="$_who|Copilot" ;; esac
  ! have codex || _who="$_who|Codex"
  _what=
  [ -z "$_who" ] || _what="an entry in the settings of $(printf '%s' "${_who#|}" | sed 's/|/, of /g; s/\(.*\), of /\1 and of /')"
  ! _reads_shell || [ -z "$(_terminal_files)" ] || _what="${_what:+$_what, and }a line for Cursor or Antigravity at the end of your shell files"
  case ${SHELL:-} in
    */zsh) _what="${_what:+$_what, and }a block in ~/.zshenv" ;;
    */bash) _what="${_what:+$_what, and }a block in ~/.bashrc" ;;
  esac
  [ -n "$_what" ] || return 0
  if [ -f "$OWN/shell/made" ]; then
    [ -n "$_will" ] || echo "  goes     agents: what made them find the commands in ~/.oma/bin first: $_what"
  elif [ -n "$_will" ]; then
    echo "  comes    agents: they find the commands in ~/.oma/bin first, by $_what"
  fi
}

# Cursor and Antigravity take their PATH from a shell of the person, and have no setting for it.
_reads_shell() { have cursor-agent || have agy; }

# The lines of "plan". A plugin whose scripts call "launcher" will have a command.
plan_terminal() {
  _will=
  while IFS= read -r _name; do
    _folder=$part/plugins/$_name/plugin
    [ -d "$_folder" ] || _folder=$OWN/data/$_name/plugin
    ! cat "$_folder"/*.sh 2>/dev/null | grep -qE '(^|[;&| ])launcher ' || _will=yes
  done < "$part/order"
  _plan_agents
  [ "$TERMINAL" != false ] && [ -n "$(_terminal_files)" ] || _will=
  if grep -rqsF '*":$HOME/.oma/bin:"*' "$OWN/shell/ends"; then
    [ -n "$_will" ] || echo "  goes     terminal: your own terminal no longer searches ~/.oma/bin"
  elif [ -n "$_will" ]; then
    echo "  comes    terminal: your own terminal finds the commands in ~/.oma/bin too, after all of yours"
  fi
}

# The PATH of a shell of the person that is started like this, or nothing. What stands in its files may print, end early,
# or never end.
_path_of() {
  env -i HOME="$HOME" PATH=/usr/bin:/bin "$SHELL" "$1" 'echo "PATH is $PATH"' > "$WORK/path" 2>/dev/null </dev/null &
  _number=$!
  (sleep 20; kill -9 $_number) >/dev/null 2>&1 &
  wait $_number 2>/dev/null || :
  kill $! 2>/dev/null || :
  sed -n 's/^PATH is //p' "$WORK/path" | tail -n 1
}

# The folder of commands, and behind it the PATH of a shell that signs in, as it is now. For an agent program that can
# only be given the whole of it.
_whole_path() {
  # With -i it reads .bashrc or .zshrc too, where many tools add their folder. The line of Loading Dock there is taken out.
  _path=$(_path_of -lic)
  [ -n "$_path" ] || _path=$(_path_of -lc)
  _path=${_path%":$OMA/bin"}
  quoted "$OMA/bin:${_path:-/usr/bin:/bin}"
}

# Each program's own way. A new agent program gets its lines here.
_lay_ways() {
  # Once for each shell of an agent: a bash that it starts, in a venv for one, keeps the PATH that it was given.
  # One that signs in has read the person's files anew, and they may have put a folder before it.
  cat > "$CACHE/env.sh" <<'END'
! shopt -q login_shell 2>/dev/null || OMA_BIN_FIRST=
case ${OMA_BIN_FIRST:-}:":$PATH:" in
  yes:*":$HOME/.oma/bin:"*) ;;
  *) export OMA_BIN_FIRST=yes PATH="$HOME/.oma/bin:$PATH" ;;
esac
END
  lay "$CACHE/env.sh" .oma/loading-dock/env.sh
  _env=$(quoted "$OWN/env.sh")
  if have claude; then
    read -r _hook <<'END'
{"hooks": [{"type": "command", "command": "[ -z \"$CLAUDE_ENV_FILE\" ] || echo 'export PATH=$HOME/.oma/bin:$PATH' >> \"$CLAUDE_ENV_FILE\""}]}
END
    item .claude/settings.json hooks.SessionStart "$_hook" || :
  fi
  # Copilot sets BASH_ENV itself and reads no file of ours, but gives each process it starts what "env" says, word for word.
  case ${SHELL:-} in
    */bash | */zsh) ! have copilot || fields .copilot/settings.json env.PATH "$(_whole_path)" || : ;;
  esac
  if have codex; then
    case ${SHELL:-} in
      # zsh reads no BASH_ENV.
      */zsh) codex_fields shell_environment_policy.set.PATH "$(_whole_path)" || : ;;
      *) codex_fields shell_environment_policy.set.BASH_ENV "$_env" || : ;;
    esac
  fi
  # A command over ssh, which no program of an agent starts. A dash reads nothing then, and there the path is typed.
  case ${SHELL:-} in
    */zsh) block .zshenv '[[ -o interactive ]] || [[ -z $SSH_CONNECTION$SSH_CLIENT ]] || path=($HOME/.oma/bin $path)' ;;
    */bash) block .bashrc 'case $- in *i*) ;; *) [ -z "$SSH_CONNECTION$SSH_CLIENT" ] || PATH="$HOME/.oma/bin:$PATH" ;; esac' ;;
  esac
  # In the person's own terminal the folder comes last. .profile is read by a dash too.
  _line=
  [ "$TERMINAL" = false ] || _line='case $- in *i*) case ":$PATH:" in *":$HOME/.oma/bin:"*) ;; *) PATH="$PATH:$HOME/.oma/bin" ;; esac ;; esac'
  # Behind it, so first: the shell in which Cursor or Antigravity asks for the PATH is known by the command it was given.
  ! _reads_shell || _line="${_line:+$_line
}"'case ${BASH_EXECUTION_STRING:-}${ZSH_EXECUTION_STRING:-} in *dump_bash_state* | *dump_zsh_state* | *__ANTIGRAVITY_LOGIN_PATH__*) PATH="$HOME/.oma/bin:$PATH" ;; esac'
  [ -z "$_line" ] || for _rc in $(_terminal_files); do
    block "$_rc" "$_line" end || :
  done
}

# Asks a shell that is started as ssh starts it. The bash of a Mac cannot be asked like this.
_ask_ssh() {
  case ${SHELL:-}.$SYSTEM in
    */zsh.*) _rc=.zshenv _got=$(env -i HOME="$HOME" SSH_CONNECTION=x PATH=/usr/bin:/bin "$SHELL" -c 'print -r -- $PATH' 2>/dev/null | tail -n 1) ;;
    */bash.linux) _rc=.bashrc _got=$(env -i HOME="$HOME" SSH_CLIENT=x PATH=/usr/bin:/bin "$SHELL" -c 'echo "$PATH"' 2>/dev/null </dev/null | tail -n 1) ;;
    *) return 0 ;;
  esac
  # What the person's own file puts before it holds, as in their terminal. Only a PATH without it is a fault.
  case :$_got: in
    *:"$OMA/bin":*) ;;
    *) waits "On $COMPUTER a command over ssh does not look into ~/.oma/bin. See what in ~/$_rc sets PATH anew after the first lines" ;;
  esac
}

# Codex alone takes its own field back, so that happens while the program is still there.
forget_codex() (
  NAME=loading-dock
  ON=$OWN/shell
  CACHE=$ON/cache
  ANSWER=$WORK/answers/.shell
  for _list in "$ON/made" "$ON/now"; do
    [ -f "$_list" ] || continue
    grep "^codex$_tab" "$_list" > "$WORK/forget"
    while IFS= read -r _line; do _take "$_line"; done < "$WORK/forget"
    grep -v "^codex$_tab" "$_list" > "$_list.new"
    mv -f "$_list.new" "$_list"
  done
)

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

