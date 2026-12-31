# lamp has its service start a program that lies where only the PATH of the person leads, as node does with nvm.
wick_fleet() { # system
  fleet $1
  swap Plugins/lamp/linux.sh 'service lamp lamp' 'service lamp LAMP=warm wick'
  # Only the script of one that looks runs in a "plan".
  swap Plugins/lamp/plugin.json '"plugin": 1,' '"plugin": 1, "looks": true,'
  outside=$PATH
  unit_of_lamp=$BED/desk/.config/systemd/user/lamp.service
  [ "$1" != macos ] || unit_of_lamp=$BED/desk/Library/LaunchAgents/lamp.plist
}

wick_in() { echo '#!/bin/sh' | put "$1/wick"; chmod +x "$1/wick"; export PATH="$1:$outside"; }

starts() { # the word by which the unit has to name wick
  case $unit_of_lamp in
    *.plist) is "$(grep -c "<string>LAMP=warm</string><string>$1</string>" "$unit_of_lamp")" 1 "the program of the service" ;;
    *) is "$(grep -c "^ExecStart=/usr/bin/env \"LAMP=warm\" \"$1\" " "$unit_of_lamp")" 1 "the program of the service" ;;
  esac
}

ends_with() { # the folder that the PATH of the unit ends with
  case $unit_of_lamp in
    *.plist) is "$(grep -c ":/usr/bin:/bin:$1</string></dict>" "$unit_of_lamp")" 1 "the end of the PATH of the service" ;;
    *) is "$(grep -c ":/usr/bin:/bin:$1\"$" "$unit_of_lamp")" 1 "the end of the PATH of the service" ;;
  esac
}

# A lamp that its script stops as long as it is dark.
a_stopped_service_stays_stopped_after_a_sign_in_on_a_mac() { # case
  fleet macos
  swap Plugins/lamp/linux.sh '^up() {' 'withdraw() { if [ "$colour" = dark ]; then stop lamp; fi; }\
up() {\
  if [ "$colour" = dark ]; then waits "It is dark"; return 1; fi'
  agent=$BED/desk/Library/LaunchAgents/lamp.plist
  dock up Desk
  has "works    lamp, tape-names"
  wrote=$(cat "$agent")
  cp Sets/Everyday.json "$BED/light"
  swap Sets/Everyday.json '"colour": "[^}]*"' '"colour": "dark"'
  dock up Desk
  has "waits    lamp: It is dark"
  sign_in_again
  gone "$BED/desk/.tools/running/lamp"
  # Nothing is left behind that would keep it from a start.
  cp "$BED/light" Sets/Everyday.json
  dock up Desk
  has "works    lamp, tape-names"
  there "$BED/desk/.tools/running/lamp"
  same "$wrote" "$(cat "$agent")" "the file of the service"
  sign_in_again
  there "$BED/desk/.tools/running/lamp"
  # One that somebody changed is theirs.
  echo '<!-- mine -->' >> "$agent"
  swap Sets/Everyday.json '"colour": "[^}]*"' '"colour": "dark"'
  dock up Desk
  has "waits    lamp: It is dark"
  there "$agent"
  printf '%s\n' "$wrote" > "$agent"
  dock up Desk
  gone "$agent"
  swap Sets/Everyday.json '"lamp": {[^}]*}, ' ''
  dock up Desk
  has "lamp: gone"
}

a_service_file_of_an_own_install_is_kept_before_it_leaves_on_a_mac() { # case
  fleet macos
  agent=$BED/desk/Library/LaunchAgents/lamp.plist
  dock up Desk
  has "works    lamp, tape-names"
  # As one that the program's own install wrote: on the list, and without a copy of ours.
  rm "$BED/desk/.oma/loading-dock/data/lamp/files$BED/desk/Library/LaunchAgents/lamp.plist"
  echo '<!-- mine -->' >> "$agent"
  mine=$(cat "$agent")
  swap Plugins/lamp/linux.sh '^up() {' 'withdraw() { if [ "$colour" = dark ]; then stop lamp; fi; }\
up() {\
  if [ "$colour" = dark ]; then waits "It is dark"; return 1; fi'
  swap Sets/Everyday.json '"colour": "[^}]*"' '"colour": "dark"'
  dock up Desk
  has "waits    lamp: It is dark"
  has "lamp: kept ~/Library/LaunchAgents/lamp.plist in ~/.oma/lamp/data/before/"
  gone "$agent"
  same "$mine" "$(find "$BED/desk/.oma/lamp/data/before" -name lamp.plist -exec cat {} +)" "the kept file"
  sign_in_again
  gone "$BED/desk/.tools/running/lamp"
}

# launchd starts what lies in its folder.
sign_in_again() {
  rm -rf "$BED/desk/.tools/running"
  for one in "$BED/desk/Library/LaunchAgents"/*.plist; do
    [ ! -f "$one" ] || HOME=$BED/desk launchctl bootstrap gui/0 "$one"
  done
}

a_program_outside_the_path_of_a_service() { # system
  wick_fleet $1
  wick_in "$BED/nvm/v24/bin"
  old=$(cd "$BED/nvm/v24/bin" && pwd -P)/wick
  dock up Desk
  has "works    lamp, tape-names"
  starts "$old"
  ends_with "${old%/*}"
  dock plan Desk
  hasnt "again    lamp"
  # A way in that does not find it keeps what another one found.
  export PATH="$outside"
  dock plan Desk
  hasnt "again    lamp"
  dock up Desk
  hasnt "lamp: started lamp"
  starts "$old"
  # fnm leads there by a folder of its own for each session.
  ln -s "$BED/nvm/v24" "$BED/session"
  export PATH="$BED/session/bin:$outside"
  dock plan Desk
  hasnt "again    lamp"
  # Another version that this way in finds changes nothing while the noted one is there.
  wick_in "$BED/nvm/v25/bin"
  dock plan Desk
  hasnt "again    lamp"
  dock up Desk
  hasnt "lamp: started lamp"
  starts "$old"
  # But not for ever: after a stop the next "up" searches anew.
  echo lamp | put "$BED/desk/.tools/dies"
  rm "$BED/desk/.tools/running/lamp"
  dock up Desk
  has "lamp stopped right after its start"
  rm "$BED/desk/.tools/dies"
  dock up Desk
  starts "$(cd "$BED/nvm/v25/bin" && pwd -P)/wick"
  rm -r "$BED/nvm/v24" "$BED/nvm/v25"
  wick_in "$BED/nvm/v26/bin"
  dock plan Desk
  has "again    lamp: it has to name a program by another path now"
  dock up Desk
  has "started lamp"
  starts "$(cd "$BED/nvm/v26/bin" && pwd -P)/wick"
  # Where the short PATH finds it too, "plan" says so before "up" writes the bare name.
  echo '#!/bin/sh' | put "$BED/desk/.local/bin/wick"
  chmod +x "$BED/desk/.local/bin/wick"
  dock plan Desk
  has "again    lamp: it has to name a program by another path now"
  dock up Desk
  starts wick
  dock plan Desk
  hasnt "again    lamp"
  rm "$BED/desk/.local/bin/wick"
  export PATH="$BED/nvm/v26/bin:$outside"
  dock up Desk
  rm -r "$BED/nvm/v26"
  export PATH="$outside"
  lacks="the service lamp starts wick, which is found neither in the PATH of a service nor in that of this run"
  dock plan Desk
  has "again    lamp: it has to name a program by another path now"
  has "$lacks"
  dock up Desk
  has "broken   lamp: $lacks"
  hasnt "stopped right after its start"
  # It is noted as lacking, so that "plan" sees it come back.
  wick_in "$BED/nvm/v27/bin"
  dock plan Desk
  has "again    lamp"
  hasnt "found neither"
  export PATH="$outside"
  # What the plugin makes no more is not looked for.
  swap Plugins/lamp/linux.sh 'service lamp' ': service lamp'
  dock up Desk
  dock plan Desk
  hasnt "again    lamp"
}

a_service_on_linux_names_a_program_outside_its_path_by_the_whole_path() { # case
  a_program_outside_the_path_of_a_service linux
}

a_service_of_a_mac_names_a_program_outside_its_path_by_the_whole_path() { # case
  a_program_outside_the_path_of_a_service macos
}

a_service_that_names_its_program_whole_itself_keeps_no_note() { # case
  wick_fleet linux
  wick_in "$BED/nvm/v24/bin"
  dock up Desk
  there "$BED/desk/.oma/loading-dock/data/lamp/reached/service-lamp"
  swap Plugins/lamp/linux.sh 'service lamp LAMP=warm wick' 'service lamp LAMP=warm /bin/sh'
  rm -r "$BED/nvm/v24"
  export PATH="$outside"
  dock up Desk
  gone "$BED/desk/.oma/loading-dock/data/lamp/reached/service-lamp"
  dock plan Desk
  hasnt "again    lamp"
}

a_service_that_becomes_a_unit_names_no_program_any_more() { # case
  wick_fleet linux
  wick_in "$BED/nvm/v24/bin"
  dock up Desk
  put Plugins/lamp/lamp.service <<'END'
[Service]
ExecStart=/bin/true
END
  swap Plugins/lamp/linux.sh 'service lamp LAMP=warm wick' 'unit lamp "$PLUGIN/lamp.service"; :'
  rm -r "$BED/nvm/v24"
  export PATH="$outside"
  dock up Desk
  gone "$BED/desk/.oma/loading-dock/data/lamp/reached/service-lamp"
  dock plan Desk
  hasnt "again    lamp"
}

a_service_keeps_the_bare_name_of_a_program_that_its_path_finds() { # case
  wick_fleet linux
  wick_in "$BED/nvm/v24/bin"
  echo '#!/bin/sh' | put "$BED/desk/.local/bin/wick"
  chmod +x "$BED/desk/.local/bin/wick"
  dock up Desk
  same "[Unit]
Description=lamp

[Service]
Environment=\"PATH=$BED/desk/.oma/bin:$BED/desk/.local/bin:/usr/local/bin:/usr/bin:/bin\"
ExecStart=/usr/bin/env \"LAMP=warm\" \"wick\" \"$BED/desk/.oma/lamp/data\"
Restart=always
RestartSec=10

[Install]
WantedBy=default.target" "$(cat "$unit_of_lamp")" "the unit of Linux"
  dock plan Desk
  hasnt "again    lamp"
}

a_service_of_a_mac_keeps_the_bare_name_of_a_program_that_its_path_finds() { # case
  wick_fleet macos
  wick_in "$BED/desk/.local/bin"
  dock up Desk
  same "<?xml version=\"1.0\" encoding=\"UTF-8\"?>
<plist version=\"1.0\"><dict>
<key>Label</key><string>lamp</string>
<key>EnvironmentVariables</key><dict><key>PATH</key><string>$BED/desk/.oma/bin:$BED/desk/.local/bin:/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin</string></dict>
<key>ProgramArguments</key><array><string>/usr/bin/env</string><string>LAMP=warm</string><string>wick</string><string>$BED/desk/.oma/lamp/data</string></array>
<key>RunAtLoad</key><true/><key>KeepAlive</key><true/><key>ThrottleInterval</key><integer>10</integer>
</dict></plist>" "$(cat "$unit_of_lamp")" "the unit of a Mac"
}

a_service_counts_a_program_that_this_up_brings_as_found() { # case
  wick_fleet linux
  swap Plugins/lamp/linux.sh 'service lamp' 'launcher wick true; service lamp'
  dock plan Desk
  hasnt "found neither"
  dock up Desk
  starts wick
}

# lamp has a command start such a program.
a_command_names_a_program_outside_the_plain_path_by_its_whole_path() { # system
  wick_fleet $1
  swap Plugins/lamp/linux.sh 'launcher lamp sh "$PROGRAM/lamp.sh"' 'launcher lamp wick "$PROGRAM/lamp.sh"'
  swap Plugins/lamp/linux.sh 'service lamp LAMP=warm wick' 'service lamp lamp'
  command=$BED/desk/.oma/bin/lamp
  runs_by() { is "$(grep -c "^exec '$1' " "$command")" 1 "the program of the command"; }
  wick_in "$BED/nvm/v24/bin"
  old=$(cd "$BED/nvm/v24/bin" && pwd -P)/wick
  dock up Desk
  has "works    lamp, tape-names"
  runs_by "$old"
  is "$(sed -n 2p "$command")" "PATH=\$PATH:\$HOME/.oma/bin:'${old%/*}'" "the PATH of the command"
  # What the program starts by itself lies beside it.
  echo '#!/bin/sh' | put "${old%/*}/sibling"
  chmod +x "${old%/*}/sibling"
  echo 'command -v sibling >/dev/null' >> "$old"
  # A shell without the PATH of the person.
  HOME=$BED/desk PATH=/usr/bin:/bin "$command" || wrong "the command does not start"
  export PATH="$outside"
  dock plan Desk
  hasnt "again    lamp"
  rm -r "$BED/nvm/v24"
  wick_in "$BED/nvm/v26/bin"
  dock plan Desk
  has "again    lamp: it has to name a program by another path now"
  dock up Desk
  runs_by "$(cd "$BED/nvm/v26/bin" && pwd -P)/wick"
  rm -r "$BED/nvm/v26"
  export PATH="$outside"
  lacks="the command lamp starts wick, which is found neither in the PATH of a service nor in that of this run"
  dock plan Desk
  has "again    lamp"
  has "$lacks"
  dock up Desk
  has "broken   lamp: $lacks"
  # Found again where a plain shell looks, the name is enough, and nothing is noted any more.
  wick_in "$BED/desk/.local/bin"
  dock up Desk
  runs_by wick
  is "$(sed -n 2p "$command")" 'PATH=$PATH:$HOME/.oma/bin' "the PATH of a command that names it bare"
  gone "$BED/desk/.oma/loading-dock/data/lamp/reached/command-lamp"
}

a_command_on_linux_names_a_program_outside_the_plain_path_by_its_whole_path() { # case
  a_command_names_a_program_outside_the_plain_path_by_its_whole_path linux
}

a_command_of_a_mac_names_a_program_outside_the_plain_path_by_its_whole_path() { # case
  a_command_names_a_program_outside_the_plain_path_by_its_whole_path macos
}

a_service_that_dies_at_once_is_broken() { # case
  fleet
  echo lamp | put "$BED/desk/.tools/dies"
  dock up Desk
  has "broken   lamp: lamp stopped right after its start"
  hasnt "lamp: started lamp"
  rm "$BED/desk/.tools/dies"
  dock up Desk
  has "works    lamp, tape-names"
}

# lamp writes its own unit file instead of asking "service" for one.
own_unit() {
  fleet
  put Plugins/lamp/lamp.service <<'UNIT'
[Service]
Environment=LAMP=warm
ExecStart=/usr/bin/env lamp

[Install]
WantedBy=default.target
UNIT
  echo 'up() { unit lamp "$PLUGIN/lamp.service"; }' | put Plugins/lamp/linux.sh
}

a_unit_of_the_plugin_is_laid_runs_on_and_goes_with_it() { # case
  own_unit
  lamp_unit=$BED/desk/.config/systemd/user/lamp.service
  runs_since() { (cd "$BED/desk" && ls -lin .tools/running/lamp .config/systemd/user/lamp.service); }
  dock up Desk
  has "started lamp"
  same "$(cat Plugins/lamp/lamp.service)" "$(cat "$lamp_unit")" "the unit"
  before=$(runs_since)
  dock up Desk
  hasnt "lamp: "
  same "$before" "$(runs_since)" "the second up started the service again"
  swap Plugins/lamp/lamp.service warm bright
  dock up Desk
  has "started lamp"
  is "$(grep -c LAMP=bright "$lamp_unit")" 1 "the changed line"
  : > Plugins/lamp/lamp.service
  before=$(runs_since)
  dock up Desk
  has "broken   lamp: the unit file of lamp is missing or empty"
  same "$before" "$(runs_since)" "an empty file changed something"
  rm Plugins/lamp/lamp.service
  dock up Desk
  has "broken   lamp: the unit file of lamp is missing or empty"
  same "$before" "$(runs_since)" "a missing file changed something"
  swap Sets/Everyday.json '"lamp": {[^}]*},' ''
  dock up Desk
  gone "$lamp_unit"
  gone "$BED/desk/.tools/running/lamp"
}

a_standing_unit_of_the_plugin_is_taken_over_as_it_runs() { # case
  own_unit
  swap Plugins/lamp/plugin.json '"plugin": 1,' '"plugin": 1, "looks": true,'
  put "$BED/desk/.config/systemd/user/lamp.service" < Plugins/lamp/lamp.service
  : | put "$BED/desk/.tools/running/lamp"
  runs_since() { (cd "$BED/desk" && ls -lin .tools/running/lamp .config/systemd/user/lamp.service); }
  before=$(runs_since)
  dock up Desk
  has "works    "
  hasnt "started lamp"
  same "$before" "$(runs_since)" "the service was started again"
  swap Sets/Everyday.json '"lamp": {[^}]*},' ''
  dock up Desk
  gone "$BED/desk/.config/systemd/user/lamp.service"
  gone "$BED/desk/.tools/running/lamp"
}
