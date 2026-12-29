# One folder of commands, ~/.oma/bin. It comes first in what agents run here, also over ssh, and last in the person's own
# terminal, so that nothing of theirs is shadowed there. A card with "terminal": false leaves their terminal as it is. It
# belongs to Loading Dock itself and to no plugin: it is laid with the first command in that folder, and goes with the
# last one. It has a list of its own, as a plugin has, in ~/.oma/loading-dock/shell.

_has_commands() {
  cat "$OWN"/data/*/made "$OWN"/data/*/now 2>/dev/null | grep -qF "file$_tab$OMA/bin/"
}

# The folder in which a zsh looks for .zshrc and .zlogin, or nothing when nobody can write there. $ZDOTDIR names it, mostly out of
# ~/.zshenv, and a zsh that neither signs in nor talks to anybody reads no other file of the person. One that does not answer
# leaves it at what was found before.
_zsh_folder() {
  if [ ! -f "$WORK/zsh.folder" ]; then
    _ask_shell -c
    _folder=$(sed -n 's/^ZDOTDIR is //p' "$WORK/shell.said" | tail -n 1)
    [ -n "$_folder" ] || _folder=$(sed -n "s|^end$_tab\(.*\)/\.zlogin\$|\1|p" "$OWN/shell/made" 2>/dev/null | tail -n 1)
    _folder=${_folder:-$HOME}
    while case $_folder in ?*/) true ;; *) false ;; esac; do _folder=${_folder%/}; done
    case $_folder in
      "$HOME" | "$HOME"/*) ;;
      /*) [ -d "$_folder" ] && [ -w "$_folder" ] || _folder= ;;
      *) _folder= ;;
    esac
    printf '%s\n' "$_folder" > "$WORK/zsh.folder"
  fi
  cat "$WORK/zsh.folder"
}

# What a bash or zsh that signs in reads last. A bash reads the first of these three that is there.
_login_file() {
  case ${SHELL:-} in
    */zsh)
      _folder=$(_zsh_folder)
      [ -z "$_folder" ] || printf '%s\n' "$_folder/.zlogin" ;;
    */bash)
      if [ -f "$HOME/.bash_profile" ]; then echo "$HOME/.bash_profile"
      elif [ -f "$HOME/.bash_login" ]; then echo "$HOME/.bash_login"
      else echo "$HOME/.profile"
      fi ;;
  esac
}

# What the person's own terminal reads, with bash or zsh, a line each. A Mac opens it as a sign-in, and then bash reads not .bashrc.
_terminal_files() {
  case ${SHELL:-} in
    */zsh)
      _folder=$(_zsh_folder)
      [ -z "$_folder" ] || printf '%s\n' "$_folder/.zshrc" ;;
    */bash)
      echo "$HOME/.bashrc"
      _login_file ;;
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
  _login=$(_login_file)
  _login=${_login:+" and in $(_short "$_login")"}
  case ${SHELL:-} in
    */zsh) _what="${_what:+$_what, and }a block in ~/.zshenv$_login" ;;
    */bash) _what="${_what:+$_what, and }a block in ~/.bashrc$_login" ;;
  esac
  [ -n "$_what" ] || return 0
  if [ -f "$OWN/shell/made" ]; then
    [ -n "$_will" ] || echo "  goes     agents: what made them find the commands in ~/.oma/bin first: $_what"
  elif [ -n "$_will" ]; then
    echo "  comes    agents: they find the commands in ~/.oma/bin first, by $_what"
  fi
  # An older Loading Dock laid nothing for a shell of an agent that signs in.
  if [ -f "$OWN/shell/made" ] && [ -n "$_will" ] && [ -n "$(_login_file)" ] && ! grep -rqs OMA_AGENT "$OWN/shell/ends"; then
    echo "  comes    agents: a shell of theirs that signs in finds the commands in ~/.oma/bin first too, by $_what"
  fi
}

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
  if grep -rqsF 'PATH="$PATH:$HOME/.oma/bin"' "$OWN/shell/ends"; then
    [ -n "$_will" ] || echo "  goes     terminal: your own terminal no longer searches ~/.oma/bin"
  elif [ -n "$_will" ]; then
    echo "  comes    terminal: your own terminal finds the commands in ~/.oma/bin too, after all of yours"
  fi
}

# What a session has before any shell reads a file. A Linux may have it in /etc/environment, where Ubuntu does.
_first_path() {
  _base=$(sed -n 's/^PATH="\{0,1\}\([^"]*\)"\{0,1\}$/\1/p' /etc/environment 2>/dev/null | tail -n 1)
  printf '%s' "${_base:-/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin}"
}

# _ask_shell <how it starts> [<name>=<value>]   what a shell of the person says of itself, into "shell.said". What stands in its
# files may print, end early, or never end. Fails when it had to be stopped.
_ask_shell() {
  env -i HOME="$HOME" PATH="$(_first_path)" ${2:+"$2"} "$SHELL" "$1" 'echo "PATH is $PATH"; echo "ZDOTDIR is ${ZDOTDIR:-$HOME}"' > "$WORK/shell.said" 2>/dev/null </dev/null &
  _number=$!
  (sleep 20; kill -9 $_number) >/dev/null 2>&1 &
  _ended=0
  wait $_number 2>/dev/null || _ended=$?
  kill $! 2>/dev/null || :
  [ $_ended != 137 ]
}

_said_path() { sed -n 's/^PATH is //p' "$WORK/shell.said" | tail -n 1; }

# Has the person sign in once, as an agent. The files that are read then may start something each time, or take long, so this
# answers for all that one "up" wants to know. Behind the first word the shell reads .bashrc or .zshrc too, where many tools add
# their folder, and one that starts something else for whoever talks to it is asked again without that.
_sign_in() { # -lic or -lc
  if ! _ask_shell "$1" OMA_AGENT=yes; then : > "$WORK/shell.said"
  elif [ "$1" = -lic ] && [ -z "$(_said_path)" ]; then _ask_shell -lc OMA_AGENT=yes || : > "$WORK/shell.said"
  fi
  _signed_in=$(_said_path)
}

# The folder of commands, and behind it the PATH of the shell that signed in. For an agent program that can only be given the
# whole of it. What our own lines added to it is taken out.
_whole_path() {
  _path=${_signed_in#"$OMA/bin:"}
  _path=${_path%":$OMA/bin"}
  quoted "$OMA/bin:${_path:-$(_first_path)}"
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
{"hooks": [{"type": "command", "command": "[ -z \"$CLAUDE_ENV_FILE\" ] || echo 'export PATH=$HOME/.oma/bin:$PATH OMA_AGENT=yes' >> \"$CLAUDE_ENV_FILE\""}]}
END
    item .claude/settings.json hooks.SessionStart "$_hook" || :
  fi
  # The word by which a shell that signs in knows an agent. The person's own files, or path_helper of a Mac, have put
  # other folders first by then, and the last lines of the file that it reads last take ours to the front again.
  case ${SHELL:-} in
    */bash | */zsh)
      ! have copilot || fields .copilot/settings.json env.OMA_AGENT '"yes"' || :
      ! have codex || codex_fields shell_environment_policy.set.OMA_AGENT '"yes"' || : ;;
  esac
  case ${SHELL:-} in
    # It reads no BASH_ENV.
    */zsh) ;;
    *) ! have codex || codex_fields shell_environment_policy.set.BASH_ENV "$_env" || : ;;
  esac
  # A command over ssh, which no program of an agent starts. A dash reads nothing then, and there the path is typed.
  case ${SHELL:-} in
    */zsh) block .zshenv '[[ -o interactive ]] || [[ -z $SSH_CONNECTION$SSH_CLIENT ]] || path=($HOME/.oma/bin $path)' ;;
    */bash) block .bashrc 'case $- in *i*) ;; *) [ -z "$SSH_CONNECTION$SSH_CLIENT" ] || PATH="$HOME/.oma/bin:$PATH" ;; esac' ;;
  esac
  # In the person's own terminal the folder comes last, and in an agent's shell that signs in first. One file may need
  # both, in one block. .profile is read by a dash too.
  _last='case $- in *i*) case ":$PATH:" in *":$HOME/.oma/bin:"*) ;; *) PATH="$PATH:$HOME/.oma/bin" ;; esac ;; esac'
  _first='[ -z "${OMA_AGENT:-}" ] || { case $PATH in "$HOME/.oma/bin":*) ;; *) PATH="$HOME/.oma/bin:$PATH" ;; esac; export PATH OMA_BIN_FIRST=yes; }'
  _login=$(_login_file)
  _both=$_first
  if [ "$TERMINAL" != false ]; then
    _terminal_files > "$WORK/terminal"
    while IFS= read -r _rc; do
      if [ "$_rc" != "$_login" ]; then block "$_rc" "$_last" end || :
      else _both="$_last
$_first"
      fi
    done < "$WORK/terminal"
  fi
  [ -z "$_login" ] || block "$_login" "$_both" end || :
  # Copilot sets BASH_ENV itself and reads no file of ours, but gives each process it starts what "env" says, word for word.
  _by_path=
  case ${SHELL:-} in
    */bash) ! have copilot || _by_path=copilot ;;
    */zsh)
      ! have copilot || _by_path=copilot
      ! have codex || _by_path="$_by_path codex" ;;
    *) return 0 ;;
  esac
  _signed_in=
  if [ -n "$_by_path" ]; then _sign_in -lic; elif [ -n "$_login" ]; then _sign_in -lc; fi
  for _one in $_by_path; do
    case $_one in
      copilot) fields .copilot/settings.json env.PATH "$(_whole_path)" || : ;;
      codex) codex_fields shell_environment_policy.set.PATH "$(_whole_path)" || : ;;
    esac
  done
  _note_sign_in
}

# What came of the sign-in, for this "up" and for each "check" behind it: the file that is read last, its sum, and whether our
# folder comes first. A shell that said nothing, or that looks for its files in another folder by the end, tells nothing.
_note_sign_in() {
  rm -f "$ON/login"
  [ -n "$_login" ] && [ -n "$_signed_in" ] || return 0
  case ${SHELL:-} in
    */zsh)
      _folder=$(sed -n 's/^ZDOTDIR is //p' "$WORK/shell.said" | tail -n 1)
      [ "${_folder:-${_login%/*}}/" -ef "${_login%/*}/" ] || return 0 ;;
  esac
  _found=late
  case $_signed_in: in "$OMA/bin":*) _found=first ;; esac
  printf '%s\n%s\n%s\n' "$_login" "$(cksum < "$_login" 2>/dev/null)" "$_found" > "$ON/login"
}

# A file that ends early never comes to our lines. Only "up" signs in. Once the file is another one, nobody knows.
_say_sign_in() {
  { IFS= read -r _login && IFS= read -r _sum && IFS= read -r _found; } 2>/dev/null < "$ON/login" || return 0
  [ "$_found" = late ] && [ "$(cksum < "$_login" 2>/dev/null)" = "$_sum" ] || return 0
  case ${SHELL:-} in */bash) [ "$_login" = "$(_login_file)" ] || return 0 ;; esac
  waits "On $COMPUTER a shell of an agent that signs in does not look into ~/.oma/bin first. See what ends $(_short "$_login") early, or stands behind the block of Loading Dock there, then loading-dock up $COMPUTER"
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
  KEPT=$ON/before PLACE=$OWN
  CACHE=$ON/cache
  ANSWER=$WORK/answers/.shell
  for _list in "$ON/made" "$ON/now"; do
    [ -f "$_list" ] || continue
    # The newest first: the first field made the table that both stand in, and it can go only once that is empty.
    grep "^codex$_tab" "$_list" | awk '{ line[NR] = $0 } END { for (n = NR; n; n--) print line[n] }' > "$WORK/forget"
    while IFS= read -r _line; do _take "$_line"; done < "$WORK/forget"
    awk '!/^codex\t/' "$_list" > "$_list.new" || return 1
    mv -f "$_list.new" "$_list"
  done
)

shell_path() (
  NAME=loading-dock
  ON=$OWN/shell
  KEPT=$ON/before PLACE=$OWN
  CACHE=$ON/cache
  ANSWER=$WORK/answers/.shell
  CHANGED=
  : > "$ANSWER"
  if [ "$verb" = up ]; then
    [ -d "$ON" ] || _has_commands || exit 0
    mkdir -p "$CACHE"
    [ ! -f "$ON/now" ] || cat "$ON/now" >> "$ON/made" || exit 1
    : > "$ON/now"
    if _has_commands; then
      _lay_ways
      take_left
      mv -f "$ON/now" "$ON/made"
      _ask_ssh
      _say_sign_in
    else
      undo
      rm -rf "${ON:?}" "${OWN:?}/env.sh"
    fi
  elif [ -f "$ON/made" ] && _has_commands; then
    look_at_list
    _ask_ssh
    _say_sign_in
  fi
  sort -u "$ANSWER" | sed "s/^broken$_tab/  broken   $NAME: /; s/^waits$_tab/  waits    $NAME: /" >> "$WORK/rest"
)

