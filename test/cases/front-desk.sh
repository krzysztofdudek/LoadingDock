devices_of() { # the names in for
  echo "{ \"plugins\": { \"agent-desktops\": { \"for\": [$1] } } }" > Sets/Everyday.json
}

# Desk, a phone with the address $1, and a device that another network shares in under the same name.
network_of() {
  put "$BED/desk/.tools/status.json" <<END
{
  "BackendState": "Running",
  "TailscaleIPs": [
    "192.0.2.1"
  ],
  "Self": {
    "DNSName": "desk.example.ts.net.",
    "TailscaleIPs": [
      "192.0.2.1",
      "2001:db8::1"
    ]
  },
  "Peer": {
    "nodekey:1": {
      "DNSName": "phone.example.ts.net.",
      "TailscaleIPs": [
        "$1",
        "2001:db8::7"
      ]
    },
    "nodekey:2": {
      "DNSName": "phone.example.net.",
      "TailscaleIPs": [
        "192.0.2.99"
      ]
    }
  }
}
END
}

# The same machine with agent-desktops. Its packages are invented, and so are the page of noVNC and its sum.
desktops_machine() {
  orb_machine "$@"
  cp "$here/test/tools/systemctl" "$BED/tools/systemctl"
  devices_of '"Desk", "Phone"'
  network_of 192.0.2.7
  echo '{ "computer": 1, "name": "Desk", "system": "linux", "works_for": ["Own work"], "sets": ["Everyday"] }' > Computers/Desk.json
  on_desk '"agent-desktops": {}'
  for one in Xvnc websockify openbox tint2 xdotool import xprop xwininfo xdpyinfo xmodmap google-chrome-stable; do
    printf '#!/bin/sh\n' > "$BED/tools/$one"; chmod +x "$BED/tools/$one"
  done
  mkdir -p "$ORB_ROOT/usr/bin" "$ORB_ROOT/etc/xdg/openbox" "$BED/web" "$BED/pack/noVNC-1"
  echo '<number>4</number>' > "$ORB_ROOT/etc/xdg/openbox/rc.xml"
  # Invented: the service of the desktops lists what lies in ~/.tools/desktops.
  printf '#!/bin/sh\ncat "$HOME/.tools/desktops" 2>/dev/null || :\n' > "$ORB_ROOT/usr/bin/python3"
  chmod +x "$ORB_ROOT/usr/bin/python3"
  printf '%s\n' '<p id="loading_dock_note">of an earlier version</p>' '    <audio id="noVNC_bell">' > "$BED/pack/noVNC-1/vnc.html"
  tar -czf "$BED/web/v1.6.0.tar.gz" -C "$BED/pack" noVNC-1
  cp "$BED/pack/noVNC-1/vnc.html" "$BED/web/vnc.html"
  printf '#!/bin/sh\necho "5066103959ef4e9b10f37e5a148627360dd8414e4cf8a7db92bdbd022e728aaa  $1"\n' > "$BED/tools/sha256sum"
}

the_desktops_ask_nobody_for_a_password_and_leave_nothing() { # case
  desktops_machine
  dock up
  hasnt "password"
  has "opened port 6080"
  for one in claude codex copilot; do has "gave agent-desktops to $one"; done
  there "$BED/desk/.config/systemd/user/agent-desktops.service"
  dock check
  has "works    basics, agent-desktops"
  there "$BED/desk/.oma/agent-desktops/program/desktops/desktop_mcp.py"
  is "$(grep -c 'can use a sign-in' "$BED/desk/.oma/agent-desktops/program/vnc.html")" 1 "the sentence on the page"
  is "$(grep -c 'of an earlier version' "$BED/desk/.oma/agent-desktops/program/vnc.html")" 0 "the sentence of an earlier version is gone"
  is "$(grep -c '127.0.0.1:6080' "$BED/desk/.config/systemd/user/agent-desktops-page.service")" 1 "the page listens here only"
  is "$(grep -c 'program/page"' "$BED/desk/.config/systemd/user/agent-desktops-page.service")" 1 "the page gives out its own folder"
  same vnc.html "$(ls "$BED/desk/.oma/agent-desktops/program/page")" "the folder of the page holds more than noVNC"
  dock up
  hasnt "agent-desktops:"
  # The file of a password that the person typed for an earlier version.
  echo hidden > "$BED/desk/.oma/agent-desktops/config/vncpasswd"
  dock up
  has "took the old password file of the desktops away"
  gone "$BED/desk/.oma/agent-desktops/config/vncpasswd"
  # A change waits while a desktop is open.
  printf '1\t:101\t5911\tClaude\n' > "$BED/desk/.tools/desktops"
  echo '{ "plugins": { "agent-desktops": { "port": "" } } }' > Sets/Everyday.json
  dock up
  has "a change now would close them: Claude (DISPLAY=:101)"
  there "$BED/desk/.config/systemd/user/agent-desktops.service"
  rm "$BED/desk/.tools/desktops"
  dock up
  has "closed port 6080"
  on_desk ''
  dock up
  has "sudo apt-get remove"
  has "&& sudo apt-get autoremove && sudo rm -f /etc/apt/"
  same "" "$(find "$BED/desk/.oma/agent-desktops" 2>/dev/null)" "something of the desktops is left"
  gone "$BED/desk/.oma/agent-desktops"
  gone "$BED/desk/.config/systemd/user/agent-desktops-page.service"
}

the_desktops_go_only_to_the_programs_that_agents_names() { # case
  desktops_machine
  cp "$BED/tools/more/grok" "$BED/tools/"
  dock up
  has "gave agent-desktops to copilot"
  hasnt "gave agent-desktops to grok"
  echo '{ "plugins": { "agent-desktops": { "for": ["Desk"], "agents": ["claude-code", "codex"] } } }' > Sets/Everyday.json
  dock up
  same "agent-desktops@loading-dock-desktops" "$(cat "$BED/desk/.tools/claude")" "Claude Code lost it"
  same "agent-desktops@loading-dock-desktops" "$(cat "$BED/desk/.tools/codex")" "Codex lost it"
  is "$(grep -c agent-desktops "$BED/desk/.tools/copilot")" 0 "Copilot still has it"
  # Grok Build gets nothing, also when agents names it: nobody has looked how it starts the tools.
  echo '{ "plugins": { "agent-desktops": { "for": ["Desk"], "agents": ["grok"] } } }' > Sets/Everyday.json
  dock up
  is "$ended" 0 "the end of up"
  same "" "$(cat "$BED/desk/.tools/claude" "$BED/desk/.tools/codex" "$BED/desk/.tools/copilot")" "somebody still has it"
  hasnt "gave agent-desktops to grok"
}

the_desktops_open_only_to_the_devices_that_are_named() { # case
  desktops_machine
  list=$BED/desk/.oma/agent-desktops/config/for
  devices_of ''
  dock up
  has 'Under agent-desktops write "for"'
  hasnt "opened port"
  devices_of '"Desk", "Tablet"'
  dock up
  has "has no device Tablet, which for of agent-desktops names. It has: desk, phone"
  hasnt "opened port"
  devices_of '"Desk", "Phone"'
  dock up
  has "opened port 6080"
  same "$(printf '192.0.2.1\n2001:db8::1\n192.0.2.7\n2001:db8::7')" "$(cat "$list")" "the addresses that may ask"
  is "$(grep -c 'door_for.DoorFor' "$BED/desk/.config/systemd/user/agent-desktops-page.service")" 1 "the page asks who it is"
  # Out of the private network the addresses from before stay, for the same names.
  before=$(cat "$list")
  : > "$BED/desk/.tools/away"
  dock up
  has "works    basics, agent-desktops"
  same "$before" "$(cat "$list")" "the addresses from before"
  # For other names the page closes, and so it stays for the first ones again.
  devices_of '"Desk"'
  dock up
  has "waits    agent-desktops: The page of the desktops on Desk is closed for now"
  has "closed port 6080"
  same "" "$(cat "$list")" "somebody may still ask out of the network"
  devices_of '"Desk", "Phone"'
  dock up
  has "is closed for now"
  hasnt "opened port"
  same "" "$(cat "$list")" "somebody may ask by names that nobody looked up"
  rm "$BED/desk/.tools/away"
  dock up
  has "opened port 6080"
  same "$before" "$(cat "$list")" "the addresses, back in the network"
  network_of 192.0.2.8
  dock check
  has "has another address in the private network now"
  # The list holds at once, also while a desktop is open.
  printf '1\t:101\t5911\tClaude\n' > "$BED/desk/.tools/desktops"
  dock up
  is "$(grep -c '192.0.2.8' "$list")" 1 "the new address"
  hasnt "would close them"
  # Also when the port beside it cannot be.
  swap Sets/Everyday.json '"for": \["Desk", "Phone"\]' '"for": ["Desk"], "port": "x"'
  dock up
  has "the setting port cannot be"
  is "$(grep -c '192.0.2.8' "$list")" 0 "the phone may still ask"
  devices_of ''
  dock up
  has "closed port 6080"
  same "" "$(cat "$list")" "somebody may still ask"
}

# Desk carries the desk. What Front Desk is, is invented here: two scripts where its programs lie, and a node that runs them.
desk_of_questions() { # the further settings of front-desk, each with a comma before it
  fleet
  mkdir -p "$BED/desk/.oma/front-desk/program/src/programs" Plugins/node
  echo '{ "plugin": 1, "what": "Node" }' > Plugins/node/plugin.json
  : | tee Plugins/node/linux.sh > Plugins/node/mac.sh
  echo '#!/bin/sh
exec sh "$@"' > "$BED/tools/node"
  chmod +x "$BED/tools/node"
  program=$BED/desk/.oma/front-desk/program
  cat > "$program/src/programs/front-desk.ts" <<'END'
older=$HOME/.tools/older
said() { [ -f "$older" ] || echo "Changed: $1"; }
# Writes what comes in to the file, when that is another thing than it holds.
keep() { new=$(cat); if [ "$new" = "$(cat "$1" 2>/dev/null)" ]; then said no; else echo "$new" > "$1"; said yes; fi; }
case $1 in
  status) json=$HOME/.oma/front-desk/data/desk/desk.json
    [ "$2" != --json ] || [ ! -f "$older" ] || { echo 'front-desk status takes no --json.'; exit 2; }
    knows=true shut=no ends=0 page=null
    if [ -f "$HOME/.tools/stranger" ]; then knows=false ends=3
    elif [ -f "$json" ] && ! grep -q no_page_for "$json"; then shut=yes ends=5 page='{"opens_for_nobody":"no-list","not_listed":[]}'
    fi
    file=$HOME/.oma/front-desk/config/computer.json
    over=; [ ! -f "$HOME/.tools/before-talks" ] || ! grep -q '"talks"' "$file" || over='"talks"'
    [ ! -f "$HOME/.tools/before-yes" ] || ! grep -q '"yes_everywhere"' "$file" || over='"yes_everywhere"'
    [ ! -f "$HOME/.tools/no-copy" ] || ends=5
    # As the real one, which says trouble on the other way out.
    [ $ends = 0 ] || exec >&2
    if [ "$2" = --json ]; then
      printf '{"form":1,"computer":{"passed_over":[%s]},"key":{"public":"Bkey"},"desk":{"answers":true,"knows_this_computer":%s},"page":%s}\n' "$over" $knows "$page"
    else
      [ $shut = no ] || echo "The page opens for nobody: this desk has 2 areas."
      if grep -q '"talks": true' "$file"; then echo "The page may talk with the agents of this computer: 2 open threads, not read for the page yet."
      else echo "The page does not talk with the agents of this computer. \"talks\": true in $file lets it."
      fi
      [ ! -f "$HOME/.tools/no-copy" ] || echo "The copy of this desk is too old."
    fi
    exit $ends ;;
  setup) if [ "$2" = --desk ]; then
      mkdir -p "$HOME/.oma/front-desk/config"; file=$HOME/.oma/front-desk/config/computer.json
      if [ -f "$file" ]; then said no
      else printf '{\n  "form": 1,\n  "server": { "address": "%s" },\n  "name": "%s"\n}\n' "$3" "$5" > "$file"; said yes
      fi
    else mkdir -p "$2"
      if [ -f "$2/desk.json" ]; then said no; else printf '{\n  "port": 4600\n}\n' > "$2/desk.json"; said yes; fi
    fi ;;
esac
END
  echo ':' > "$program/src/programs/service.ts"
  git -C "$program" init -q
  git -C "$program" add -A
  git -C "$program" -c user.name=Maker -c user.email=maker@example.org commit -q -m change
  questions_version=$(git -C "$program" rev-parse HEAD)
  echo "$questions_version" > "$program/.git/loading-dock"
  network_of 192.0.2.7
  echo '{ "computer": 1, "name": "Desk", "system": "linux", "works_for": ["Own work"], "sets": ["Everyday"] }' > Computers/Desk.json
  asked "$1"
}

asked() {
  echo "{ \"plugins\": { \"front-desk\": { \"version\": \"$questions_version\", \"page\": \"https://desk.example.ts.net:4600\", \"desk_on\": \"Desk\", \"person\": \"Marta Quill\"$1 } } }" > Sets/Everyday.json
}

the_page_of_questions_is_shut_to_the_named_devices() { # case
  desk_of_questions ''
  json=$BED/desk/.oma/front-desk/data/desk/desk.json
  asked ', "no_page_for": []'
  dock plan Desk
  has "* opens    front-desk: no_page_for is nothing"
  asked ''
  dock plan Desk
  hasnt "computers is nothing"
  has "can open the page and answer in your name"
  dock up Desk
  has "set up the desk"
  has 'Under front-desk write "no_page_for"'
  is "$(grep -c no_page_for "$json")" 0 "a list that nobody wrote"
  dock check Desk
  has 'Under front-desk write "no_page_for"'
  asked ', "no_page_for": ["Phone"]'
  dock up Desk
  has "works    basics, node, front-desk"
  is "$(grep -c '"no_page_for": \["192.0.2.7", "2001:db8::7"\]' "$json")" 1 "the addresses of the phone"
  before=$(all_of desk)
  dock up Desk
  same "$before" "$(all_of desk)" "the second up changed something"
  hasnt "set up"
  : > "$BED/desk/.tools/stranger"
  dock check Desk
  has 'the desk does not know Desk. To mend it: write "Desk=Bkey@Own work" on the card of Desk'
  rm "$BED/desk/.tools/stranger"
  : > "$BED/desk/.tools/older"
  dock check Desk
  has "as with a Front Desk older than 0.1.11"
  dock up Desk
  has "waits    front-desk: On Desk Front Desk is older than 0.1.11. Under front-desk write a commit of 0.1.11 or newer"
  rm "$BED/desk/.tools/older"
  swap "$json" '"192.0.2.7", ' ''
  dock up Desk
  has "somebody has changed the field no_page_for"
  is "$(grep -c '"no_page_for": \["2001:db8::7"\]' "$json")" 1 "the list changed by hand"
  swap "$json" '\["2001:db8::7"\]' '["192.0.2.7", "2001:db8::7"]'
  dock up Desk
  has "works    basics, node, front-desk"
  network_of 192.0.2.8
  dock check Desk
  has "a device of the setting no_page_for has another address"
  asked ', "no_page_for": ["Tablet"]'
  dock up Desk
  has "has no device Tablet, which no_page_for of front-desk names. It has: desk, phone"
  is "$(grep -c '192.0.2.7' "$json")" 1 "the list before stays"
  asked ', "no_page_for": []'
  dock up Desk
  is "$(grep -c '"no_page_for": \[\]' "$json")" 1 "the empty list"
  has "works    basics, node, front-desk"
  is "$(grep -c ^http "$BED/desk/.tools/doors")" 1 "the open ports"
  # Whoever must not see it from now on finds it closed, also when node does not work.
  echo 'check() { [ ! -f "$HOME/no-node" ] || broken "Node fell" "put it up"; }' > Plugins/node/linux.sh
  : > "$BED/desk/no-node"
  asked ', "no_page_for": ["Phone"]'
  dock up Desk
  has "waits    front-desk: It needs node first"
  has "closed port 4600"
  same "" "$(cat "$BED/desk/.tools/doors")" "the page is open"
  rm "$BED/desk/no-node"
  asked ', "no_page_for": ["Phone"], "computers": ["Attic=Akey@Own work", "Booth=Ckey@Own work"]'
  dock up Desk
  has "works    basics, node, front-desk"
  has "opened port 4600"
  # So does a computer whose key the card no longer has. One more closes nothing.
  asked ', "no_page_for": ["Phone"], "computers": ["Attic=Akey@Own work", "Booth=Ckey@Own work", "Den=Dkey@Own work"]'
  dock plan Desk
  has "* opens    front-desk: computers: before"
  dock up Desk
  hasnt "closed port"
  : > "$BED/desk/no-node"
  asked ', "no_page_for": ["Phone"], "computers": ["Attic=Akey@Own work"]'
  dock up Desk
  has "closed port 4600"
  rm "$BED/desk/no-node"
  : > "$BED/desk/.tools/older"
  dock up Desk
  has "waits    front-desk: On Desk Front Desk is older"
  same "" "$(cat "$BED/desk/.tools/doors")" "the page is open and the desk still knows the old key"
  rm "$BED/desk/.tools/older"
  dock up Desk
  has "works    basics, node, front-desk"
  has "opened port 4600"
  # Out of the network the same names stay as they are.
  : > "$BED/desk/.tools/away"
  dock up Desk
  hasnt "closed port"
  is "$(grep -c ^http "$BED/desk/.tools/doors")" 1 "the open ports out of the network"
  # A port that Tailscale does not close is named.
  rm "$BED/desk/.tools/away"
  : > "$BED/desk/.tools/no-network"
  asked ', "no_page_for": ["Phone", "Desk"], "computers": ["Attic=Akey@Own work"]'
  dock up Desk
  has "waits    front-desk: Port 4600 on Desk may still be open to somebody whom the card no longer lets in"
  rm "$BED/desk/.tools/no-network"
  dock up Desk
  has "closed port 4600"
  has "works    basics, node, front-desk"
}

the_page_talks_with_agents_only_while_the_card_says_so() { # case
  desk_of_questions ', "no_page_for": []'
  file=$BED/desk/.oma/front-desk/config/computer.json
  dock up Desk
  has "works    basics, node, front-desk"
  is "$(grep -c talks "$file")" 0 "a field that nobody asked for"
  # A plugin that stands from before the setting was there: nobody is asked for what stays off.
  stood=$BED/desk/.oma/loading-dock/data/front-desk/settings
  cp "$stood" "$BED/stood"
  grep -v '^talks=' "$BED/stood" > "$stood"
  dock plan Desk
  has "changes  front-desk"
  hasnt "front-desk: talks:"
  asked ', "no_page_for": [], "talks": "true"'
  dock plan Desk
  has "* opens    front-desk: talks: before nothing, after \"true\""
  cp "$BED/stood" "$stood"
  dock plan Desk
  has "* opens    front-desk: talks: before \"false\", after \"true\""
  has "* means    front-desk: whoever reaches the page of Front Desk can give orders to the agents"
  dock up Desk
  has "works    basics, node, front-desk"
  is "$(grep -c '"talks": true' "$file")" 1 "the field talks"
  before=$(all_of desk)
  dock up Desk
  same "$before" "$(all_of desk)" "the second up changed something"
  : > "$BED/desk/.tools/no-copy"
  dock check Desk
  has "The copy of this desk is too old. To mend it"
  rm "$BED/desk/.tools/no-copy"
  : > "$BED/desk/.tools/before-talks"
  dock check Desk
  has "Front Desk on Desk is older than 0.1.14, so the page does not talk with its agents"
  rm "$BED/desk/.tools/before-talks"
  : > "$BED/desk/.tools/older"
  dock up Desk
  has "On Desk Front Desk is older than 0.1.14. Under front-desk write a commit of 0.1.14 or newer"
  rm "$BED/desk/.tools/older"
  # Taken away before anything that can fail.
  echo 'check() { [ ! -f "$HOME/no-node" ] || broken "Node fell" "put it up"; }' > Plugins/node/linux.sh
  : > "$BED/desk/no-node"
  asked ', "no_page_for": []'
  dock up Desk
  has "waits    front-desk: It needs node first"
  is "$(grep -c talks "$file")" 0 "the page still talks with the agents"
  rm "$BED/desk/no-node"
  dock up Desk
  has "works    basics, node, front-desk"
  # Nor is the field forgotten in a file that nobody can read.
  asked ', "no_page_for": [], "talks": "true"'
  dock plan Desk
  dock up Desk
  cp "$file" "$BED/whole.json"
  echo ',' >> "$file"
  asked ', "no_page_for": []'
  dock up Desk
  has "computer.json cannot be read"
  cp "$BED/whole.json" "$file"
  dock up Desk
  has "works    basics, node, front-desk"
  is "$(grep -c talks "$file")" 0 "the field talks after the mend"
  # What somebody wrote by hand is neither written over nor taken out.
  swap "$file" '"form": 1,' '"form": 1, "talks": true,'
  dock up Desk
  has "waits    front-desk: On Desk the page of Front Desk may talk with the agents, because somebody wrote"
  dock check Desk
  has "because somebody wrote"
  is "$(grep -c '"talks": true' "$file")" 1 "the field written by hand"
  swap "$file" '"talks": true,' '"talks": false,'
  asked ', "no_page_for": [], "talks": "true"'
  dock up Desk
  has "the field talks in ~/.oma/front-desk/config/computer.json is set already"
  is "$(grep -c '"talks": false' "$file")" 1 "written over"
  swap "$file" '"talks": false,' ''
  asked ', "no_page_for": [], "talks": "yes"'
  dock up Desk
  has 'front-desk takes true or false as talks, and "yes" stands there'
}

a_yes_counts_everywhere_only_while_the_card_says_so() { # case
  desk_of_questions ', "no_page_for": []'
  file=$BED/desk/.oma/front-desk/config/computer.json
  dock up Desk
  has "works    basics, node, front-desk"
  is "$(grep -c yes_everywhere "$file")" 0 "a field that nobody asked for"
  # A plugin that stands from before the setting was there.
  stood=$BED/desk/.oma/loading-dock/data/front-desk/settings
  cp "$stood" "$BED/stood"
  grep -v '^yes_everywhere=' "$BED/stood" > "$stood"
  dock plan Desk
  has "changes  front-desk"
  hasnt "* opens    front-desk: yes_everywhere"
  cp "$BED/stood" "$stood"
  asked ', "no_page_for": [], "yes_everywhere": true'
  dock plan Desk
  has "* opens    front-desk: yes_everywhere: before \"false\", after \"true\""
  has "* means    front-desk: the agents on this computer take your words from the page of Front Desk and from Maya as a yes, also for a client's systems"
  dock up Desk
  has "works    basics, node, front-desk"
  is "$(grep -c '"yes_everywhere": true' "$file")" 1 "the field yes_everywhere"
  is "$(grep -c talks "$file")" 0 "the page talks with the agents, which nobody asked for"
  before=$(all_of desk)
  dock up Desk
  same "$before" "$(all_of desk)" "the second up changed something"
  : > "$BED/desk/.tools/before-yes"
  dock check Desk
  has "Front Desk on Desk is older than 0.1.21, so its agents do not take your words as a yes everywhere. To mend it: under front-desk write a commit of 0.1.21 or newer as version, or take version away"
  rm "$BED/desk/.tools/before-yes"
  # Taken away before anything that can fail.
  echo 'check() { [ ! -f "$HOME/no-node" ] || broken "Node fell" "put it up"; }' > Plugins/node/linux.sh
  : > "$BED/desk/no-node"
  asked ', "no_page_for": []'
  dock up Desk
  has "waits    front-desk: It needs node first"
  is "$(grep -c yes_everywhere "$file")" 0 "a yes still counts everywhere"
  rm "$BED/desk/no-node"
  # One that somebody wrote by hand is left alone.
  swap "$file" '"form": 1,' '"form": 1, "yes_everywhere": true,'
  dock up Desk
  has "works    basics, node, front-desk"
  is "$(grep -c '"yes_everywhere": true' "$file")" 1 "the field written by hand"
}

a_yes_everywhere_does_not_come_back_with_the_settings() { # case
  desk_by_hand
  file=$BED/desk/.oma/front-desk/config/computer.json
  kept=$BED/desk/.oma/front-desk/data/settings/computer.json
  older || return 0
  typed plan Desk
  typed up Desk $(signs)
  rm "$BED/processes"
  today
  asked "$whole, \"yes_everywhere\": true"
  dock up Desk
  has "works    basics, node, front-desk"
  is "$(grep -c '"yes_everywhere": true' "$file")" 1 "the field yes_everywhere"
  # In a file that nobody can read nobody can take it out.
  cp "$file" "$BED/whole.json"
  echo '{ "form": 1, "yes_everywhere": true, ' > "$file"
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Desk
  has "Left Front Desk on Desk, because ~/.oma/front-desk/config/computer.json cannot be read, and yes_everywhere would stay in it"
  there "$file"
  # Nor one that stands there twice.
  swap "$BED/whole.json" '"yes_everywhere": true' '"yes_everywhere": true, "yes_everywhere": true'
  cp "$BED/whole.json" "$file"
  dock up Desk
  has "Left Front Desk on Desk, because ~/.oma/front-desk/config/computer.json cannot be read, and yes_everywhere would stay in it"
  there "$file"
  swap "$file" '"yes_everywhere": true, "yes_everywhere": true' '"yes_everywhere": true'
  dock up Desk
  has "front-desk: gone. Its data stays"
  is "$(grep -c yes_everywhere "$kept")" 0 "a yes in the settings that were put aside"
  asked "$whole"
  dock plan Desk
  hasnt yes_everywhere
  dock up Desk
  has "works    basics, node, front-desk"
  is "$(grep -c yes_everywhere "$file")" 0 "a yes that came back"
  # One that somebody wrote by hand is theirs, and it comes back only after a "plan" that has shown it.
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Desk
  asked "$whole"
  dock plan Desk
  swap "$kept" '"form": 1,' '"form": 1, "yes_everywhere": true, "yes_everywhere": true,'
  typed up Desk
  has "On Desk ~/.oma/front-desk/data/settings/computer.json cannot be read, so the settings of Front Desk were not put back. Mend the file with the person. Then loading-dock up Desk"
  gone "$file"
  swap "$kept" '"yes_everywhere": true, "yes_everywhere": true' '"yes_everywhere": true'
  typed up Desk
  has "waits    front-desk: "
  gone "$file"
  typed plan Desk
  has "* means    front-desk: brings yes_everywhere back with the settings of Front Desk, though the card does not say it: the agents on Desk take your words from the page and from Maya as a yes everywhere. To be without it, take yes_everywhere out of ~/.oma/front-desk/data/settings/computer.json before the up"
  typed up Desk
  has "works    basics, node, front-desk"
  is "$(grep -c '"yes_everywhere": true' "$file")" 1 "the field written by hand"
}

a_yes_everywhere_of_an_ordinary_desk_goes_with_it() { # case
  front_desk_of_the_maker ', "no_page_for": [], "yes_everywhere": true'
  dock up Desk
  has "works    basics, node, front-desk"
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Desk
  has "front-desk: gone. Its data stays"
  is "$(grep -rl yes_everywhere "$BED/desk/.oma/front-desk")" "" "a yes that stays"
  asked ', "no_page_for": []'
  dock plan Desk
  hasnt yes_everywhere
  dock up Desk
  has "works    basics, node, front-desk"
  is "$(grep -c yes_everywhere "$BED/desk/.oma/front-desk/config/computer.json")" 0 "a yes that came back"
}

a_front_desk_with_its_files_in_the_old_place_waits() { # case
  desk_of_questions ', "no_page_for": []'
  place=$BED/desk/.oma/front-desk
  echo theirs | put "$BED/desk/.config/front-desk/computer.json"
  dock up Desk
  has "waits    front-desk: On Desk there is a Front Desk that keeps its files where one before 0.1.9 did, as ~/.config/front-desk shows"
  is "$(cat "$BED/desk/.config/front-desk/computer.json")" theirs "their settings"
  rm -r "$BED/desk/.config/front-desk"
  dock up Desk
  has "works    basics, node, front-desk"
  # What this plugin before 0.0.7 left: the settings behind a link, and the desk loose in data.
  echo '{}' | put "$place/data/desk.json"
  ln -s "$place/config" "$BED/desk/.config/front-desk"
  before=$(all_of desk | grep -v '/loading-dock/data/')
  dock up Desk
  has "One that Loading Dock set up is renewed by an up of Loading Dock 0.0.33"
  same "$before" "$(all_of desk | grep -v '/loading-dock/data/')" "one that waits"
}

# What the maker gives out: 0.1.13, 0.1.14, which the card names, and 0.1.15. Nothing of it stands here yet.
front_desk_of_the_maker() { # the further settings of the card
  desk_of_questions ''
  maker=$BED/nowhere/github.com/krzysztofdudek/FrontDesk
  mkdir -p "$BED/nowhere/github.com/krzysztofdudek"
  mv "$program" "$maker"
  rm -r "$BED/desk/.oma/front-desk" "$maker/.git/loading-dock"
  for one in 0.1.13 0.1.14 0.1.15; do
    printf '{ "name": "front-desk", "version": "%s" }\n' $one > "$maker/package.json"
    git -C "$maker" add -A
    git -C "$maker" -c user.name=Maker -c user.email=maker@example.org commit -q -m $one
    [ $one != 0.1.14 ] || questions_version=$(git -C "$maker" rev-parse HEAD)
    [ $one != 0.1.15 ] || newer=$(git -C "$maker" rev-parse HEAD)
  done
  place=$BED/desk/.oma/front-desk
  asked "$1"
}

# A desk that an older tool of Marta laid: its program 0.1.13 in a folder of its own, a command and a service that start it, and
# a door. It listens behind that on another port.
desk_by_hand() {
  whole=', "no_page_for": ["Phone"], "computers": ["Attic=Akey@Own work"]'
  front_desk_of_the_maker "$whole"
  theirs=$BED/desk/.local/share/old\ tool/desk
  mkdir -p "$theirs/src/programs"
  echo '{ "version": "0.1.13" }' > "$theirs/package.json"
  : | tee "$theirs/src/programs/service.ts" > "$theirs/src/programs/front-desk.ts"
  printf '#!/bin/sh\nexec node "%s/src/programs/front-desk.ts" "$@"\n' "$theirs" | put "$BED/desk/.local/bin/front-desk"
  chmod +x "$BED/desk/.local/bin/front-desk"
  printf '[Service]\nExecStart=/bin/sh "%s/run" __service\nEnvironment=PATH=%s\n' "$theirs" "$BED/desk/.local/bin:/usr/bin:/bin" | put "$BED/desk/.config/systemd/user/front-desk.service"
  mkdir -p "$BED/desk/.tools/running"
  : > "$BED/desk/.tools/running/front-desk"
  echo 71 > "$BED/desk/.tools/front-desk.number"
  echo "71 node $theirs/src/programs/service.ts" > "$BED/processes"
  echo moved | put "$BED/desk/.config/front-desk"
  put "$place/config/computer.json" <<'END'
{ "form": 1, "server": { "address": "https://desk.example.ts.net:4600", "key_file": "~/.oma/front-desk/data/computer/key" },
  "name": "Desk", "desk": "ask", "area": "Own work", "lasting": " lead" }
END
  echo '{ "form": 1, "asks": "in the morning" }' > "$place/config/wording.json"
  for one in key asked.jsonl letters.json talks.jsonl; do echo "$one of before" | put "$place/data/computer/$one"; done
  put "$place/data/desk/desk.json" <<'END'
{
  "form": 1, "desk": "ask", "address": "https://desk.example.ts.net:4600", "port": 4610,
  "areas": [{ "name": "Own work", "first": 1 }],
  "computers": [{ "name": "Desk", "key": "Bkey", "area": "Own work" }, { "name": "Attic", "key": "Akey", "area": "Own work" }],
  "people": [{ "name": "Marta Quill", "runs_the_page": true }],
  "answers": ["Attic"],
  "no_page_for": ["2001:db8::7", "192.0.2.7"]
}
END
  for one in questions.jsonl answers.jsonl people.jsonl secrets/call.json files/a; do echo "$one of before" | put "$place/data/desk/$one"; done
  HOME=$BED/desk tailscale serve --bg --https=4600 http://localhost:4610
  echo page | put "$BED/web/127.0.0.1:4610"
}

# What is Marta's: each file of the settings and of the data, byte for byte, without our note of the version.
of_marta() { (cd "$BED/desk/.oma/front-desk" && find ${1:-config data} -type f ! -path 'data/before/*' ! -path data/version -exec cksum {} + | sort -k 3); }

a_desk_of_another_tool_goes_on_and_ours_waits() { # case
  desk_by_hand
  mine=$(of_marta)
  waits_beside() { # what it says
    still desk
    before=$(whole_of desk)
    typed takes Desk
    same "$before" "$(whole_of desk)" "a look changed something"
    typed plan Desk
    has "other    ~/.oma/front-desk"
    is "$(signs)" "" "a sign for the desk of another tool"
    typed up Desk
    has "waits    front-desk: On Desk in ~/.oma/front-desk lies a Front Desk that Loading Dock did not set up. It goes on as it is"
    has "$1"
    same "$mine" "$(of_marta "$2")" "something of Marta was changed"
    is "$(cat "$BED/desk/.tools/front-desk.number")" 71 "the process of their service"
    there "$BED/desk/.tools/running/front-desk"
    gone "$BED/desk/.oma/bin/front-desk"
  }
  waits_beside "To have the one of Loading Dock, end it and what starts it, and move ~/.oma/front-desk away"
  # Off the card it stays too.
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Desk
  same "$mine" "$(of_marta)" "what goes with a plugin that only waited"
  asked "$whole"
  # Only its data is there, and it still runs.
  rm -r "$place/config"
  mine=$(of_marta data)
  waits_beside 'write under front-desk as stood the version that ran there last, such as "0.1.17"' data
  asked "$whole, \"stood\": \"0.1.13\""
  waits_beside "no Front Desk runs any more" data
  # Its service would come back.
  rm "$BED/processes"
  dock up Desk
  has "waits    front-desk: On Desk stands a service front-desk that is not the one of Loading Dock"
  same "$mine" "$(of_marta data)" "the data beside a service of another tool"
  asked "$whole, \"stood\": \"0.1.15\""
  rm "$BED/desk/.config/systemd/user/front-desk.service" "$BED/desk/.tools/running/front-desk"
  dock up Desk
  has "Front Desk 0.1.15 stands or wrote the data there, which is newer than 0.1.14 of the card"
  gone "$place/program"
  asked "$whole, \"stood\": \"0.1.13\""
  HOME=$BED/desk tailscale serve --https=4600 off
  dock up Desk
  has "works    basics, node, front-desk"
  is "$(cat "$place/data/version")" 0.1.14 "the version that writes now"
}

a_service_front_desk_of_another_tool_on_a_mac_waits() { # case
  desk_of_questions ', "no_page_for": []'
  swap Computers/Desk.json '"linux"' '"macos"'
  mkdir -p "$BED/desk/.local/bin"
  cp "$BED/tools/node" "$BED/desk/.local/bin/node"
  printf '#!/bin/sh\n' > "$BED/tools/xcode-select"
  chmod +x "$BED/tools/xcode-select"
  plist=$BED/desk/Library/LaunchAgents/front-desk.plist
  echo '<string>exec front-desk-service</string>' | put "$plist"
  typed plan Desk
  has "other    service front-desk"
  is "$(signs)" "" "a sign for the service of another tool"
  typed up Desk
  has "move ~/Library/LaunchAgents/front-desk.plist away"
  is "$(cat "$plist")" '<string>exec front-desk-service</string>' "the service of the other tool"
  gone "$BED/desk/.oma/bin/front-desk"
  rm "$plist"
  dock up Desk
  has "works    basics, node, front-desk"
}

# Loading Dock up to 0.0.33 put its own in the place of a desk of another tool.
a_desk_that_an_earlier_version_took_over_goes_on() { # case
  desk_by_hand
  mine=$(of_marta)
  older || return 0
  typed plan Desk
  typed up Desk $(signs)
  has "works    basics, node, front-desk"
  is "$(readlink "$BED/desk/.local/bin/front-desk")" "$BED/desk/.oma/bin/front-desk" "the link that an older Loading Dock laid"
  # Their process ended with their service.
  rm "$BED/processes"
  today
  doors=$(cat "$BED/desk/.tools/doors")
  typed plan Desk
  has "its scripts are other ones"
  hasnt "other    "
  hasnt "goes     "
  typed up Desk
  has "works    basics, node, front-desk"
  before=$(all_of desk)
  typed plan Desk
  typed up Desk
  same "$before" "$(all_of desk)" "the second up changed something"
  same "$mine" "$(of_marta)" "something of Marta was changed"
  same "$doors" "$(cat "$BED/desk/.tools/doors")" "the door"
  is "$(readlink "$BED/desk/.local/bin/front-desk")" "$BED/desk/.oma/bin/front-desk" "the link"
  dock check Desk
  has "works    basics, node, front-desk"
  # A page that the card moves is no reason to write over what Marta has.
  swap Sets/Everyday.json :4600 :4700
  dock up Desk
  has "asks the desk at https://desk.example.ts.net:4600, and the card says https://desk.example.ts.net:4700"
  same "$mine" "$(of_marta)" "something of Marta was changed by another page"
  swap Sets/Everyday.json :4700 :4600
  data=$(of_marta data)
  echo '{ "plugins": {} }' > Sets/Everyday.json
  typed plan Desk
  has "* goes     front-desk"
  has "What stood there before does not come back: command ~/.local/bin/front-desk, service front-desk"
  dock up Desk
  has "front-desk: gone. Its data stays"
  has "kept the settings of Front Desk in ~/.oma/front-desk/data/settings"
  has "lies in ~/.oma/front-desk/data/before/"
  gone "$BED/desk/.tools/running/front-desk"
  gone "$BED/desk/.config/systemd/user/front-desk.service"
  gone "$BED/desk/.local/bin/front-desk"
  same "" "$(cat "$BED/desk/.tools/doors")" "the page is open"
  is "$(ls "$place")" data "what is left"
  same "$data" "$(of_marta data | grep -v ' data/settings/')" "the data"
  is "$(find "$place/data/before" -name front-desk.service -exec grep -c __service {} +)" 1 "the kept service"
  # When it comes back, so does what "off" put aside.
  asked "$whole"
  still desk
  before=$(whole_of desk)
  typed takes Desk
  same "$before" "$(whole_of desk)" "a look changed something"
  typed plan Desk
  has "the settings of Front Desk back out of ~/.oma/front-desk/data/settings"
  is "$(signs)" "" "a sign for what is its own"
  typed up Desk
  has "put the settings of Front Desk back"
  has "works    basics, node, front-desk"
  same "$mine" "$(of_marta)" "what came back"
  same "http://127.0.0.1:4610" "$(sed -n 's/.* proxy //p' "$BED/desk/.tools/doors")" "the port behind the door"
  before=$(all_of desk)
  dock up Desk
  same "$before" "$(all_of desk)" "the second up after it came back"
  # A card that works for no area leaves the one that Front Desk knows.
  swap Computers/Desk.json '"works_for": \["Own work"\], ' ''
  dock up Desk
  same "$mine" "$(of_marta)" "without an area on the card"
  : > "$BED/desk/.tools/stranger"
  dock check Desk
  has 'write "Desk=Bkey@Own work" on the card of Desk'
}

a_link_by_hand_to_our_command_of_front_desk_is_the_same() { # case
  desk_of_questions ', "no_page_for": []'
  mkdir -p "$BED/desk/.local/bin"
  ln -s "$BED/desk/.oma/bin/front-desk" "$BED/desk/.local/bin/front-desk"
  dock up Desk
  has "works    basics, node, front-desk"
  typed plan Desk
  hasnt "other    "
  dock up Desk
  has "works    basics, node, front-desk"
  is "$(readlink "$BED/desk/.local/bin/front-desk")" "$BED/desk/.oma/bin/front-desk" "the link"
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Desk
  has "front-desk: gone. Its data stays"
  [ -L "$BED/desk/.local/bin/front-desk" ] || wrong "the link of the person went"
}

a_link_by_hand_to_our_command_of_front_desk_may_be_taken_away() { # case
  desk_of_questions ', "no_page_for": []'
  mkdir -p "$BED/desk/.local/bin"
  ln -s "$BED/desk/.oma/bin/front-desk" "$BED/desk/.local/bin/front-desk"
  dock up Desk
  rm "$BED/desk/.local/bin/front-desk"
  dock check Desk
  has "works    basics, node, front-desk"
  typed plan Desk
  hasnt "again    front-desk"
  hasnt "touched  front-desk"
  gone "$BED/desk/.local/bin/front-desk"
}

front_desk_never_goes_back_by_itself() { # case
  whole=', "no_page_for": []'
  front_desk_of_the_maker "$whole"
  unit=$BED/desk/.config/systemd/user/front-desk.service
  dock up Desk
  has "works    basics, node, front-desk"
  # Another tool lays its own over ours.
  echo '[Service]
ExecStart=/opt/keep' > "$unit"
  other=$(cat "$unit")
  typed plan Desk
  has "it is not the one of Loading Dock, and goes on as it is"
  is "$(signs)" "" "the signs"
  dock up Desk
  has "waits    front-desk: On Desk stands a service front-desk that is not the one of Loading Dock"
  is "$(cat "$unit")" "$other" "the unit of the other tool"
  # Nor does taking the plugin off stop it.
  cp Sets/Everyday.json "$BED/set"
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Desk
  has "because the service of another tool still runs it"
  is "$(cat "$unit")" "$other" "the unit of the other tool after that"
  there "$BED/desk/.tools/running/front-desk"
  cp "$BED/set" Sets/Everyday.json
  rm "$unit"
  dock up Desk
  has "works    basics, node, front-desk"
  # One version back is what Front Desk allows, and no more.
  middle=$questions_version
  questions_version=$newer; asked "$whole"
  dock up Desk
  has "works    basics, node, front-desk"
  oldest=$(git -C "$maker" rev-parse "$newer~2")
  questions_version=$oldest; asked "$whole"
  dock up Desk
  has "Front Desk 0.1.15 stands or wrote the data there, which is newer than 0.1.13 of the card"
  is "$(sed -n 's/.*"version": "\([^"]*\)".*/\1/p' "$place/program/package.json")" 0.1.15 "the program that stands"
  dock up Desk
  has "newer than 0.1.13 of the card"
  questions_version=$middle; asked "$whole"
  dock up Desk
  has "works    basics, node, front-desk"
  is "$(cat "$place/data/version")" 0.1.14 "the version that wrote last"
}

# Loading Dock 0.0.31 was cut at each moment while it put its own in the place of a desk of another tool, and that of today goes on.
before_the_desk() {
  one_agent
  desk_by_hand
  mine=$(of_marta)
  older
  typed plan Desk
}

cut_the_desk() {
  export CUT=$1
  typed up Desk $(signs)
  unset CUT
  [ $ended != 0 ] || : > "$all/whole-$1"
  today
  unit=$BED/desk/.config/systemd/user/front-desk.service
  dock up Desk
  same "$mine" "$(of_marta)" "after a cut at $1 something of Marta is other"
  if grep -qs __service "$unit"; then
    : > "$all/waited"
    has "waits    front-desk: On Desk"
    # As it says, the person ends it.
    rm "$unit"
    rm -f "$BED/desk/.tools/running/front-desk" "$BED/processes"
    dock up Desk
    same "$mine" "$(of_marta)" "after a cut at $1 and without the other service something of Marta is other"
  fi
  # The port still leads where the other tool had it, by another word for the same place, and that needs the yes to its sign.
  case $said in *"port 4600 is open already"*) typed plan Desk; typed up Desk $(signs) ;; esac
  same "$mine" "$(of_marta)" "after a cut at $1 and a yes to the port something of Marta is other"
  case $said in
    *"works    basics, node, front-desk"*) is "$(grep -c '.oma/front-desk/program' "$unit")" 1 "after a cut at $1: our service" ;;
    *) has "lies a Front Desk that Loading Dock did not set up"; gone "$unit" ;;
  esac
}

a_cut_while_an_earlier_version_took_the_desk_over_loses_nothing() { # case
  older || return 0
  today
  moments before_the_desk cut_the_desk 12
  there "$BED/waited"
}

# The real one notes each call for the page without the address of a device, and "status" calls it a fault. /health alone does not count.
the_look_at_front_desk_is_no_call_for_its_page() { # case
  desk_of_questions ', "no_page_for": ["Phone"]'
  cat > "$BED/tools/curl" <<'END'
#!/bin/sh
for word; do :; done
echo "$word" >> "$BED/asked-of-the-desk"
END
  dock up Desk
  has "front-desk: started front-desk"
  is "$(sort -u "$BED/asked-of-the-desk")" "http://127.0.0.1:4600/health" "what was asked of the desk"
}
