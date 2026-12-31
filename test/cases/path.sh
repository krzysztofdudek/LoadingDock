the_folder_of_commands_comes_first_for_agents_and_goes_with_the_last_command() { # case
  fleet
  export SHELL=/bin/bash
  own_settings
  cp "$BED/desk/.claude/settings.json" "$BED/before"
  echo 'alias ll="ls -l"' > "$BED/desk/.bashrc"
  echo 'echo old' | put "$BED/desk/.local/bin/mine"
  dock up Desk
  has "works    lamp, tape-names"
  said=$(cat "$BED/desk/.claude/settings.json")
  has '"command": "echo \"mine\""'
  has 'CLAUDE_ENV_FILE'
  said=$(cat "$BED/desk/.copilot/settings.json")
  has "\"PATH\": \"$BED/desk/.oma/bin:"
  hasnt "BASH_ENV"
  said=$(env -i HOME="$BED/desk" PATH=/usr/bin:/bin bash -ic 'echo "$PATH"' 2>/dev/null)
  is "$said" "/usr/bin:/bin:$BED/desk/.oma/bin" "the PATH of their own terminal"
  said=$(env -i HOME="$BED/desk" PATH=/usr/bin:/bin bash -lic 'echo "$PATH"' 2>/dev/null)
  case $said in *.oma/bin:*) wrong "a sign-in has the folder before others: $said" ;; *".oma/bin") ;; *) wrong "a sign-in does not find the folder: $said" ;; esac
  for how in -lc -lic; do
    said=$(env -i HOME="$BED/desk" PATH=/usr/bin:/bin OMA_AGENT=yes bash $how 'echo "$PATH"' 2>/dev/null)
    is "${said%%:*}" "$BED/desk/.oma/bin" "the first folder of an agent's bash $how"
  done
  for one in .claude/settings.json .copilot/settings.json .codex/config.toml; do
    # Claude Code gets it by its hook.
    said=$(cat "$BED/desk/$one")
    has "OMA_AGENT"
  done
  said=$(env -i HOME="$BED/desk" SSH_CLIENT=x PATH=/usr/bin:/bin bash -c 'echo "$PATH"')
  has "$BED/desk/.oma/bin:"
  before=$(all_of desk)
  dock up Desk
  same "$before" "$(all_of desk)" "the second up changed something"
  cp "$BED/desk/.bashrc" "$BED/bashrc"
  echo 'PATH=/theirs:$PATH' >> "$BED/desk/.bashrc"
  dock check Desk
  hasnt "over ssh"
  cp "$BED/bashrc" "$BED/desk/.bashrc"
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock plan Desk
  has "  goes     agents: what made them find the commands in ~/.oma/bin first: an entry in the settings of Claude Code, of Copilot and of Codex, and a block in ~/.bashrc"
  dock up Desk
  same "$(cat "$BED/before")" "$(cat "$BED/desk/.claude/settings.json")" "the settings of the person are not as before"
  is "$(cat "$BED/desk/.bashrc")" 'alias ll="ls -l"' ".bashrc"
  is "$(cat "$BED/desk/.local/bin/mine")" "echo old" "a command of the person"
  gone "$BED/desk/.oma/loading-dock/env.sh"
  gone "$BED/desk/.profile"
  said=$(cat "$BED/desk/.claude/settings.json" "$BED/desk/.copilot/settings.json")
  hasnt "OMA_AGENT"
  # Copilot has its marketplaces in there, so the file was not made for this, and stays.
  is "$(tr -d ' \n' < "$BED/desk/.copilot/settings.json")" '{"enabledPlugins":{"lamp@lamp-market":false}}' "the settings of Copilot, which keeps what was uninstalled as switched off"
  gone "$BED/desk/.codex/config.toml"
  is "$(cd "$BED/desk/.oma" && find . -type d -empty)" "" "empty folders of Loading Dock"
}

the_own_terminal_gets_the_folder_last_unless_the_card_refuses() { # case
  fleet
  export SHELL=/bin/zsh
  printf 'alias ll="ls -l"' > "$BED/desk/.zshrc"
  dock plan Desk
  has "  comes    terminal: your own terminal finds the commands in ~/.oma/bin too, after all of yours"
  has "  comes    agents: they find the commands in ~/.oma/bin first, by an entry in the settings of Claude Code, of Copilot and of Codex, and a block in ~/.zshenv"
  dock up Desk
  is "$(tail -n 2 "$BED/desk/.zshrc" | sed -n 1p | grep -c 'PATH="$PATH:$HOME/.oma/bin"')" 1 "the line at the end of .zshrc"
  dock plan Desk
  hasnt "terminal:"
  swap Computers/Desk.json '"sets"' '"terminal": false, "sets"'
  dock plan Desk
  has "  goes     terminal: your own terminal no longer searches ~/.oma/bin"
  dock up Desk
  has "works    lamp, tape-names"
  is "$(cat "$BED/desk/.zshrc"; echo .)" 'alias ll="ls -l".' ".zshrc as it was"
  is "$(grep -c OMA_AGENT "$BED/desk/.zlogin")" 1 "the line for agents in .zlogin"
  there "$BED/desk/.oma/bin/lamp"
  dock plan Desk
  hasnt "terminal:"
}

codex_gets_its_field_back_before_its_program_goes() { # case
  fleet
  export SHELL=/bin/bash
  put "$BED/web/install.sh" <<'END'
mkdir -p ~/.local/bin; cp "$BED/codex" ~/.local/bin/codex
END
  mv "$BED/tools/codex" "$BED/codex"
  put Plugins/codex/plugin.json <<'END'
{ "plugin": 1, "what": "Codex", "agent_program": true }
END
  put Plugins/codex/linux.sh <<'END'
up() { have codex || installer sh https://codex.example/install.sh; }
off() { undo; brought || return 0; rm "$HOME/.local/bin/codex"; }
END
  swap Sets/Everyday.json '"tape-names": {} }' '"tape-names": {}, "codex": {} }'
  dock up Desk
  said=$(cat "$BED/desk/.codex/config.toml")
  has "BASH_ENV"
  swap Sets/Everyday.json ', "codex": {}' ''
  dock up Desk
  gone "$BED/desk/.local/bin/codex"
  said=$(cat "$BED/desk/.codex/config.toml")
  hasnt "BASH_ENV"
}

a_field_in_a_file_that_cannot_be_read_is_not_gone() { # case
  fleet
  export SHELL=/bin/bash
  swap Sets/Everyday.json '"tape-names": {} }' '"tape-names": {}, "claude-code": { "ask": false } }'
  dock up Desk
  echo '// mine' >> "$BED/desk/.claude/settings.json"
  swap Sets/Everyday.json ', "claude-code": { "ask": false }' ''
  dock up Desk
  has "claude-code: still there: field"
  hasnt "claude-code: gone"
  # The same when it is Codex that does not answer while "up" goes over its field: it stays on the list.
  cp "$BED/tools/codex" "$BED/codex.real"
  swap "$BED/tools/codex" '= app-server \]; then' '= app-server ]; then exit 1;'
  swap Sets/Everyday.json 'warm' 'cold'
  dock up Desk
  has "config.toml cannot be read"
  cp "$BED/codex.real" "$BED/tools/codex"
  dock up Desk
  is "$(grep -c BASH_ENV "$BED/desk/.oma/loading-dock/shell/made")" 1 "BASH_ENV on the list once Codex answers again"
}

a_sign_in_of_an_agent_has_the_folder_first_and_the_persons_own_does_not() { # case
  fleet
  export SHELL=/bin/bash
  printf '. "$HOME/.profile"\nPATH=/own/bin:$PATH\n' > "$BED/desk/.bash_profile"
  echo 'PATH=/more/bin:$PATH' > "$BED/desk/.profile"
  dock up Desk
  # Only the folders of this test: the system's own files add others.
  signs_in() {
    env -i HOME="$BED/desk" PATH=/usr/bin:/bin "$@" 2>/dev/null </dev/null | while IFS= read -r line; do
      printf '%s\n' "$line" | tr ':' '\n' | grep -E '^(/venv|/own|/more)/bin$|/\.oma/bin$' | tr '\n' ' '
      echo
    done
  }
  said=$(signs_in OMA_AGENT=yes bash -lc 'echo "$PATH"; PATH=/venv/bin:$PATH BASH_ENV=$HOME/.oma/loading-dock/env.sh bash -c "echo \$PATH"')
  is "$said" "$BED/desk/.oma/bin /own/bin /more/bin 
/venv/bin $BED/desk/.oma/bin /own/bin /more/bin " "an agent's sign-in and a venv in it"
  is "$(signs_in bash -lc 'echo "$PATH"')" "/own/bin /more/bin " "the person's sign-in without -i"
  is "$(signs_in OMA_AGENT=yes dash -c '. "$HOME/.profile"; echo "$PATH"')" "/more/bin " "a dash that reads .profile alone"
  # The card refuses the person's terminal, and agents keep theirs.
  swap Computers/Desk.json '"sets"' '"terminal": false, "sets"'
  dock up Desk
  hasnt "waits"
  is "$(signs_in bash -lic 'echo "$PATH"')" "/own/bin /more/bin " "their terminal with terminal false"
  is "$(signs_in OMA_AGENT=yes bash -lic 'echo "$PATH"')" "$BED/desk/.oma/bin /own/bin /more/bin " "an agent's with terminal false"
  # A file that ends early never comes to the block.
  { echo 'return 0'; cat "$BED/desk/.bash_profile"; } > "$BED/early"
  cp "$BED/early" "$BED/desk/.bash_profile"
  said_so="a shell of an agent that signs in does not look into ~/.oma/bin first. See what ends ~/.bash_profile early"
  # "up" signs in once, and "check" never does: it says what was found, as long as the file is the same.
  { echo 'echo x >> "$HOME/ran"'; cat "$BED/early"; } > "$BED/desk/.bash_profile"
  dock up Desk
  has "$said_so"
  dock check Desk
  has "$said_so"
  is "$(cat "$BED/desk/ran")" x "how often it signed in"
  sed '/^return 0$/d' "$BED/desk/.bash_profile" > "$BED/early"
  cp "$BED/early" "$BED/desk/.bash_profile"
  dock check Desk
  hasnt "waits"
  dock up Desk
  hasnt "waits"
}

a_zsh_gets_its_blocks_where_it_reads() { # case
  fleet
  put "$BED/zsh" <<'EOF'
#!/bin/sh
# Invented: a zsh whose .zshenv sets ZDOTDIR. It puts the folder first when its .zlogin says so.
folder=$(cat "$BED/zdotdir")
echo "ZDOTDIR is $folder"
[ "$1" != -c ] || { echo "PATH is /usr/bin:$HOME/.oma/bin:/bin"; exit; }
! grep -qs OMA_AGENT "$folder/.zlogin" || { echo "PATH is $HOME/.oma/bin:/usr/bin"; exit; }
echo "PATH is /usr/bin"
EOF
  # It runs with an empty environment.
  swap "$BED/zsh" '\$BED' "$BED"
  chmod +x "$BED/zsh"
  export SHELL=$BED/zsh
  mine="$BED/desk/.config/my zsh"
  echo "$mine/" > "$BED/zdotdir"
  echo 'alias a=b' | put "$mine/.zshrc"
  dock plan Desk
  has "a block in ~/.zshenv and in ~/.config/my zsh/.zlogin"
  dock up Desk
  hasnt "waits"
  is "$(cat "$mine/.zshrc" "$mine/.zlogin" | grep -c '^# >>>')" 2 "the blocks"
  gone "$BED/desk/.zlogin"
  gone "$BED/desk/.zshrc"
  # In a folder where nobody may write nothing is laid, and nothing waits for good.
  echo /dev/null/zsh > "$BED/zdotdir"
  dock up Desk
  hasnt "waits"
  hasnt "broken"
  is "$(cat "$mine/.zshrc")" 'alias a=b' "the person's .zshrc"
  gone "$mine/.zlogin"
}

older_install_with_links() { # before, after or again: when the links were laid
  fleet
  export SHELL=/bin/bash
  mkdir -p "$BED/desk/dots" "$BED/desk/.claude" "$BED/desk/.codex"
  echo 'alias a=b' > "$BED/desk/.bashrc"
  echo 'export TAPE=1' > "$BED/desk/.profile"
  echo '{ "model": "x" }' | tee "$BED/desk/.claude/settings.json" > "$BED/desk/.codex/config.toml"
  become_links() {
    for one in .bashrc .profile .claude .codex; do
      [ -L "$BED/desk/$one" ] || mv "$BED/desk/$one" "$BED/desk/dots/$one"
      ln -sfn "dots/$one" "$BED/desk/$one"
    done
  }
  [ $1 = after ] || become_links
  dock up Desk
  has "works    lamp, tape-names"
  # As 0.0.15 left it: no way noted, the block without the line for agents, and what was made around a field noted elsewhere.
  made=$BED/desk/.oma/loading-dock/shell
  mv "$made/folders" "$BED/folders"
  for one in "$BED/desk/.profile" "$made/ends$BED/desk/.profile"; do
    grep -v OMA_AGENT "$one" > "$BED/older"
    cat "$BED/older" > "$one"
  done
  env=$made/fields$BED/desk/.copilot/settings.json/env
  mv "$env.OMA_AGENT.parents" "$env.PATH.parents"
  set=$made/fields$BED/desk/.codex/config.toml/shell_environment_policy.set
  mv "$set.OMA_AGENT.tables" "$set.BASH_ENV.tables"
  find "$made" -exec touch -t 202601010000 {} +
  [ $1 = before ] || become_links
  dock up Desk
  has "works    lamp, tape-names"
  hasnt "waits"
  is "$(grep -c OMA_AGENT "$BED/desk/.profile")" 1 "the renewed block"
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Desk
  is "$(cat "$BED/desk/.bashrc" "$BED/desk/.profile" "$BED/desk/.claude/settings.json" "$BED/desk/.codex/config.toml")" 'alias a=b
export TAPE=1
{ "model": "x" }
{ "model": "x" }' "the files of the person"
  is "$(tr -d ' \n' < "$BED/desk/.copilot/settings.json")" '{"enabledPlugins":{"lamp@lamp-market":false}}' "the settings of Copilot, which keeps what was uninstalled as switched off"
  for one in .bashrc .profile .claude .codex; do is "$(readlink "$BED/desk/$one")" "dots/$one" "the link"; done
}

a_block_at_the_end_goes_and_the_one_it_replaced_comes_back() { # case
  shelf
  shelf_makes 'block Shelf/rc "TAPE=1" end'
  dock up Attic
  dock up Attic
  has "works    shelf"
  shelf_off
  has "shelf: gone"
  gone "$BED/attic/Shelf/rc"
  gone "$(notes_of shelf)"
  # One of the person under our marks, which a yes replaces, and a file that a yes moves aside.
  printf '%s\n' first '# >>> loading-dock: shelf, at the end >>>' TAPE=9 '# <<< loading-dock: shelf, at the end <<<' last > "$BED/attic/Shelf/rc"
  echo mine > "$BED/attic/Shelf/one"
  before=$(cat "$BED/attic/Shelf/rc" "$BED/attic/Shelf/one")
  echo ours > Plugins/shelf/one
  shelf_makes 'block Shelf/rc "TAPE=1" end; lay "$PLUGIN/one" Shelf/one'
  shelf_again
  agreed
  has "works    shelf"
  is "$(tail -n 2 "$BED/attic/Shelf/rc" | head -n 1)" TAPE=1 "the block at the end"
  shelf_off
  has "shelf: gone"
  same "$before" "$(cat "$BED/attic/Shelf/rc" "$BED/attic/Shelf/one")" "the files of the person are not as before"
  gone "$(notes_of shelf)"
}

an_older_install_behind_links_is_renewed_and_taken_off() { # case
  older_install_with_links before
}

an_older_install_whose_files_became_links_is_renewed_and_taken_off() { # case
  older_install_with_links after
}

an_older_install_whose_links_were_laid_again_is_renewed_and_taken_off() { # case
  older_install_with_links again
}

beside_a_file_of_the_person_only_our_own_name_is_written() { # case
  shelf
  echo ours > Plugins/shelf/one
  shelf_makes 'lay "$PLUGIN/one" Shelf/one; fields Shelf/a.json level 4; item Shelf/b.json reels 7; block Shelf/rc "TAPE=1"'
  mkdir -p "$BED/attic/Shelf"
  echo keep > "$BED/attic/target"
  echo '{ "mine": 1 }' | tee "$BED/attic/Shelf/a.json" > "$BED/attic/Shelf/b.json"
  echo mine > "$BED/attic/Shelf/rc"
  for one in one a.json b.json rc; do
    case $one in one | rc) echo keep > "$BED/attic/Shelf/$one.new" ;; *) ln -s ../target "$BED/attic/Shelf/$one.new" ;; esac
    ln -s ../target "$BED/attic/Shelf/$one.loading-dock-new"
  done
  theirs_too() {
    is "$(cat "$BED/attic/target" "$BED/attic/Shelf/"*.new | paste -s -d ' ' -)" "keep keep keep keep keep" "$1"
    is "$(find "$BED/attic" -name '*.loading-dock-new' -o -name half)" "" "what is left beside them, $1"
  }
  dock up Attic
  has "works    shelf"
  theirs_too "after up"
  echo newer > Plugins/shelf/one
  # What a cut left goes with the next "up", also where that writes nothing. A note that was cut short takes nothing away.
  echo half > "$BED/attic/Shelf/gone.loading-dock-new"
  echo "$BED/attic/Shelf/gone.loading-dock-new" > "$BED/attic/.oma/loading-dock/half"
  dock up Attic
  theirs_too "after a newer one"
  printf '%s' "$BED/attic/Shelf/rc" > "$BED/attic/.oma/loading-dock/half"
  shelf_off
  theirs_too "after off"
  is "$(cat "$BED/attic/Shelf/a.json" "$BED/attic/Shelf/b.json" "$BED/attic/Shelf/rc" | paste -s -d ' ' -)" '{ "mine": 1 } { "mine": 1 } mine' "their files"
}

a_link_that_led_nowhere_stays_when_the_file_made_there_goes() { # case
  shelf
  shelf_makes 'fields .a level 4; item .b reels 7; block .c "TAPE=1"'
  for one in a b c; do ln -s "dots/$one" "$BED/attic/.$one"; done
  dock up Attic
  has "works    shelf"
  is "$(ls "$BED/attic/dots" | paste -s -d ' ' -)" "a b c" "the files behind the links"
  shelf_off
  is "$(ls "$BED/attic/dots")" "" "what is left behind the links"
  for one in a b c; do is "$(readlink "$BED/attic/.$one")" "dots/$one" "the link"; done
}

the_block_of_an_older_loading_dock_gets_the_line_for_agents() { # case
  fleet
  export SHELL=/bin/bash
  echo 'export TAPE=1' > "$BED/desk/.profile"
  dock up Desk
  made=$BED/desk/.oma/loading-dock/shell
  # As 0.0.15 left it: the line for the terminal alone.
  for one in "$BED/desk/.profile" "$made/ends$BED/desk/.profile"; do
    grep -v OMA_AGENT "$one" > "$BED/older"
    cp "$BED/older" "$one"
  done
  dock plan Desk
  has "  comes    agents: a shell of theirs that signs in finds the commands in ~/.oma/bin first too"
  hasnt "somebody has changed"
  dock up Desk
  is "$(sed -n 1p "$BED/desk/.profile")" "export TAPE=1" "the line of the person"
  is "$(grep -c '^# >>> loading-dock: loading-dock, at the end' "$BED/desk/.profile")" 1 "one block at the end"
  is "$(grep -c OMA_AGENT "$BED/desk/.profile")" 1 "the line for agents"
  dock plan Desk
  hasnt "that signs in"
}

the_folder_comes_first_once_and_a_venv_stays_before_it() { # case
  fleet
  export SHELL=/bin/bash
  dock up Desk
  env_sh=$BED/desk/.oma/loading-dock/env.sh
  said=$(env -i HOME="$BED/desk" PATH=/usr/bin:/bin:"$BED/desk/.oma/bin" BASH_ENV="$env_sh" bash -c 'echo "$PATH"; PATH=/venv/bin:$PATH bash -c "echo \$PATH"')
  is "$said" "$BED/desk/.oma/bin:/usr/bin:/bin:$BED/desk/.oma/bin
/venv/bin:$BED/desk/.oma/bin:/usr/bin:/bin:$BED/desk/.oma/bin" "the PATH of an agent and of its child"
  echo 'PATH=/own/bin:$PATH' > "$BED/desk/.profile"
  said=$(env -i HOME="$BED/desk" PATH=/usr/bin:/bin BASH_ENV="$env_sh" bash -c 'bash -lc "echo \$PATH"')
  is "${said%%:*}" "$BED/desk/.oma/bin" "the first folder of a shell that signs in"
}

codex_under_zsh_gets_what_an_interactive_zsh_has() { # case
  fleet
  put "$BED/zsh" <<'END'
#!/bin/sh
case $1 in
  -lic) echo "PATH is /opt/nvm/bin:/usr/bin:/bin:$HOME/.oma/bin"; echo noise ;;
  *) echo "PATH is /usr/bin:/bin" ;;
esac
END
  chmod +x "$BED/zsh"
  export SHELL=$BED/zsh
  dock up Desk
  said=$(cat "$BED/desk/.codex/config.toml")
  has "\"$BED/desk/.oma/bin:/opt/nvm/bin:/usr/bin:/bin\""
}
