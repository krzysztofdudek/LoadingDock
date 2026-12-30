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

an_older_front_desk_keeps_its_files_and_one_installed_by_hand_stays() { # case
  desk_of_questions ', "no_page_for": []'
  place=$BED/desk/.oma/front-desk
  echo theirs | put "$BED/desk/.config/front-desk/computer.json"
  dock up Desk
  has "waits    front-desk: On Desk there is a Front Desk that keeps its files in ~/.config/front-desk, as before 0.1.9"
  is "$(cat "$BED/desk/.config/front-desk/computer.json")" theirs "their settings"
  rm -r "$BED/desk/.config/front-desk"
  dock up Desk
  has "works    basics, node, front-desk"
  echo key | put "$place/config/key"
  echo settings | put "$place/config/computer.json"
  echo asked | put "$place/data/questions.jsonl"
  echo '{}' | put "$place/data/desk.json"
  ln -s "$place/config" "$BED/desk/.config/front-desk"
  dock up Desk
  has "moved the files of Front Desk"
  is "$(cat "$place/data/computer/key")" key "the key of the computer"
  is "$(cat "$place/data/desk/questions.jsonl")" asked "the questions"
  there "$place/data/desk/desk.json"
  gone "$BED/desk/.config/front-desk"
  gone "$place/config/key"
}

# A Front Desk that an older tool of Marta laid: its program in a folder of its own, 0.1.13 where nothing else is said, a command
# and a service that start it, and on the computer of the desk the desk with a door. The program of the card is 0.1.14.
front_desk_by_hand() { # the version that stands there, the further settings of the card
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
  theirs=$BED/desk/.local/share/old\ tool/desk
  mkdir -p "$theirs/src/programs"
  printf '{ "version": "%s" }\n' "${1:-0.1.13}" > "$theirs/package.json"
  : | tee "$theirs/src/programs/service.ts" > "$theirs/src/programs/front-desk.ts"
  printf '#!/bin/sh\nexec node "%s/src/programs/front-desk.ts" "$@"\n' "$theirs" | put "$BED/desk/.local/bin/front-desk"
  chmod +x "$BED/desk/.local/bin/front-desk"
  printf '[Service]\nExecStart=/bin/sh "%s/run" __service\nEnvironment=PATH=%s\n' "$theirs" "$BED/desk/.local/bin:/usr/bin:/bin" | put "$BED/desk/.config/systemd/user/front-desk.service"
  mkdir -p "$BED/desk/.tools/running"
  : > "$BED/desk/.tools/running/front-desk"
  echo 71 > "$BED/desk/.tools/front-desk.number"
  echo "71 node $theirs/src/programs/service.ts" > "$BED/processes"
  echo moved | put "$BED/desk/.config/front-desk"
  place=$BED/desk/.oma/front-desk
  put "$place/config/computer.json" <<'END'
{ "form": 1, "server": { "address": "https://desk.example.ts.net:4600", "key_file": "~/.oma/front-desk/data/computer/key" },
  "name": "Desk", "desk": "ask", "area": "Own work", "lasting": " lead" }
END
  echo '{ "form": 1, "asks": "in the morning" }' > "$place/config/wording.json"
  for one in key asked.jsonl letters.json talks.jsonl; do echo "$one of before" | put "$place/data/computer/$one"; done
  asked "$2"
}

# The same on the computer of the desk, which listens behind its door on another port.
desk_by_hand() {
  front_desk_by_hand "$1" "${2:-, \"no_page_for\": [\"Phone\"], \"computers\": [\"Attic=Akey@Own work\"]}"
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

a_front_desk_by_hand_is_taken_over_where_it_stands() { # case
  front_desk_by_hand "" ''
  swap Sets/Everyday.json '"desk_on": "Desk"' '"desk_on": "Attic"'
  still desk
  before=$(whole_of desk)
  typed takes Desk
  same "$before" "$(whole_of desk)" "a look changed something"
  typed plan Desk
  has "same     ~/.oma/front-desk/config/computer.json"
  has "other    command ~/.local/bin/front-desk  ["
  has "other    service front-desk  ["
  has "it is kept, and does not come back when front-desk goes"
  has "In its place comes a link to ours, ~/.oma/bin/front-desk"
  has "a new start of Front Desk, 0.1.14 in place of 0.1.13. No answer comes into a conversation meanwhile"
  hasnt "The page is away"
  hasnt "which stays)"
  given=$(signs)
  is "$(printf '%s\n' "$given" | wc -l | tr -d ' ')" 2 "the signs"
  mine=$(of_marta)
  # Without a yes nothing happens, and with one of the two neither.
  dock up Desk
  has "waits    front-desk: On Desk"
  typed plan Desk
  typed up Desk "$(printf '%s\n' "$given" | sed -n 1p)"
  has "waits    front-desk: On Desk"
  there "$BED/desk/.tools/running/front-desk"
  is "$(grep -c __service "$BED/desk/.config/systemd/user/front-desk.service")" 1 "their service"
  there "$BED/desk/.local/bin/front-desk"
  typed plan Desk
  typed up Desk $given
  has "works    basics, node, front-desk"
  same "$mine" "$(of_marta)" "something of Marta was changed"
  there "$BED/desk/.oma/bin/front-desk"
  is "$(readlink "$BED/desk/.local/bin/front-desk")" "$BED/desk/.oma/bin/front-desk" "the link in the old place"
  there "$BED/desk/.local/bin/front-desk"
  is "$(grep -c '.oma/front-desk/program/src/programs/service.ts' "$BED/desk/.config/systemd/user/front-desk.service")" 1 "our service"
  there "$BED/desk/.tools/running/front-desk"
  gone "$BED/desk/.oma/loading-dock/data/front-desk/moving"
  is "$(cat "$BED/desk/.config/front-desk")" moved "the note of Front Desk"
  typed takes Desk
  has "did	command	~/.local/bin/front-desk	front-desk"
  has "did	service	front-desk	front-desk"
  has "did	file	~/.oma/front-desk/config/computer.json	front-desk"
  before=$(all_of desk)
  dock up Desk
  same "$before" "$(all_of desk)" "the second up changed something"
  dock check Desk
  has "works    basics, node, front-desk"
  # A page that the card moves is no reason to write over what Marta has.
  swap Sets/Everyday.json :4600 :4700
  dock up Desk
  has "server.address other than the card"
  same "$mine" "$(of_marta)" "something of Marta was changed by another page"
  swap Sets/Everyday.json :4700 :4600
  dock up Desk
  has "works    basics, node, front-desk"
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
  is "$(ls "$place")" data "what is left"
  same "$data" "$(of_marta data | grep -v ' data/settings/')" "the data"
  is "$(grep -c '"lasting": " lead"' "$place/data/settings/computer.json")" 1 "the settings"
  is "$(find "$place/data/before" -name front-desk.service -exec grep -c __service {} +)" 1 "the kept service"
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

a_desk_that_was_taken_over_never_goes_back_by_itself() { # case
  desk_by_hand
  whole=', "no_page_for": ["Phone"], "computers": ["Attic=Akey@Own work"]'
  unit=$BED/desk/.config/systemd/user/front-desk.service
  older_unit=$(cat "$unit")
  typed plan Desk
  typed up Desk $(signs)
  has "works    basics, node, front-desk"
  # Another tool lays its own again. A yes would bring it back when front-desk goes, so there is no sign.
  echo "$older_unit" > "$unit"
  typed plan Desk
  has "with a yes it would come back when front-desk goes, on newer data"
  is "$(signs)" "" "the signs"
  dock up Desk
  has "waits    front-desk: On Desk another tool has laid its own service front-desk in the place of ours"
  is "$(cat "$unit")" "$older_unit" "the unit of the other tool"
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

the_desk_by_hand_is_taken_over_with_all_its_questions() { # case
  desk_by_hand
  still desk
  before=$(whole_of desk)
  typed takes Desk
  same "$before" "$(whole_of desk)" "a look changed something"
  typed plan Desk
  has "The page is away meanwhile, most often a few seconds"
  has "port 4600"
  mine=$(of_marta)
  doors=$(cat "$BED/desk/.tools/doors")
  typed up Desk $(signs)
  has "works    basics, node, front-desk"
  same "$mine" "$(of_marta)" "something of Marta was changed"
  same "$doors" "$(cat "$BED/desk/.tools/doors")" "the door"
  is "$(grep -c '.oma/front-desk/data/desk"' "$BED/desk/.config/systemd/user/front-desk.service")" 1 "the folder of the desk"
  before=$(all_of desk)
  dock up Desk
  same "$before" "$(all_of desk)" "the second up changed something"
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Desk
  has "front-desk: gone. Its data stays"
  same "" "$(cat "$BED/desk/.tools/doors")" "the page is open"
  same "$(printf '%s\n' "$mine" | grep ' data/')" "$(of_marta data | grep -v ' data/settings/')" "the data"
  # When it comes back, so does what "off" put aside, and it is held against the card again.
  asked ', "no_page_for": ["Phone"], "computers": ["Attic=Akey@Own work"]'
  settings=$place/data/settings/computer.json
  swap "$settings" '"name": "Desk"' '"name": "Den"'
  dock up Desk
  has "name other than the card, in ~/.oma/front-desk/data/settings/computer.json"
  swap "$settings" '"name": "Den"' '"name": "Desk"'
  still desk
  before=$(whole_of desk)
  typed takes Desk
  same "$before" "$(whole_of desk)" "a look changed something"
  typed plan Desk
  has "the settings of Front Desk back out of ~/.oma/front-desk/data/settings"
  typed up Desk
  has "put the settings of Front Desk back"
  has "works    basics, node, front-desk"
  same "$mine" "$(of_marta)" "what came back"
  same "http://127.0.0.1:4610" "$(sed -n 's/.* proxy //p' "$BED/desk/.tools/doors")" "the port behind the door"
}

the_desk_by_hand_on_a_mac_is_taken_over_too() { # case
  desk_by_hand
  swap Computers/Desk.json '"linux"' '"macos"'
  # There the folders of Homebrew come before the invented programs, and one of them may hold a real node.
  mkdir -p "$BED/desk/.local/bin"
  cp "$BED/tools/node" "$BED/desk/.local/bin/node"
  rm "$BED/desk/.config/systemd/user/front-desk.service" "$BED/desk/.tools/front-desk.number"
  : > "$BED/processes"
  printf '#!/bin/sh\n' > "$BED/tools/xcode-select"; chmod +x "$BED/tools/xcode-select"
  plist=$BED/desk/Library/LaunchAgents/front-desk.plist
  put "$plist" <<'END'
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0">
<dict>
  <key>Label</key>
  <string>front-desk</string>
  <key>ProgramArguments</key>
  <array><string>/bin/zsh</string><string>-lc</string><string>exec front-desk-service ~/.oma/front-desk/data/desk</string></array>
</dict>
</plist>
END
  mine=$(of_marta)
  # One of this home, by what a Mac tells of a process, and a line that ours would lack.
  swap "$plist" '<key>Label' '<key>EnvironmentVariables</key><dict><key>NODE_EXTRA_CA_CERTS</key><string>kept quiet</string></dict><key>Label'
  mkdir -p "$BED/desk/a clone"
  echo '{ "version": "0.1.15" }' > "$BED/desk/a clone/package.json"
  echo "72 node src/programs/service.ts" > "$BED/processes"
  echo "node src/programs/service.ts TERM=none HOME=$BED/desk LANG=C" > "$BED/environment"
  echo "$BED/desk/a clone" > "$BED/folder"
  typed plan Desk
  has "it sets NODE_EXTRA_CA_CERTS, and ours would not"
  hasnt "kept quiet"
  has "it is a Front Desk 0.1.15 that would run beside ours: node src/programs/service.ts"
  has "0.1.15 is $newer"
  echo "node src/programs/service.ts HOME=$BED/attic LANG=C" > "$BED/environment"
  swap "$plist" '<key>EnvironmentVariables.*</dict><key>Label' '<key>Label'
  typed plan Desk
  hasnt "beside ours"
  has "0.1.14 in place of 0.1.13"
  typed up Desk $(signs)
  has "works    basics, node, front-desk"
  same "$mine" "$(of_marta)" "something of Marta was changed"
  is "$(grep -c '.oma/front-desk/program/src/programs/service.ts' "$plist")" 1 "our service"
  there "$BED/desk/.tools/running/front-desk"
  gone "$BED/desk/.tools/running/front-desk.ending"
}

a_card_without_an_area_leaves_the_one_that_front_desk_knows() { # case
  desk_by_hand
  swap Computers/Desk.json '"works_for": \["Own work"\], ' ''
  echo mine | put "$BED/desk/.config/areas/Home.json"
  mine=$(of_marta)
  typed plan Desk
  hasnt "field area"
  typed up Desk $(signs)
  has "works    basics, node, front-desk"
  same "$mine" "$(of_marta)" "something of Marta was changed"
  is "$(cat "$BED/desk/.config/areas/Home.json")" mine "the cards of the areas"
  : > "$BED/desk/.tools/stranger"
  dock check Desk
  has 'write "Desk=Bkey@Own work" on the card of Desk'
}

a_front_desk_by_hand_that_says_something_else_waits() { # case
  desk_by_hand
  mine=$(of_marta)
  settings=$place/config/computer.json
  json=$place/data/desk/desk.json
  cp "$settings" "$BED/computer.json"
  cp "$json" "$BED/desk.json"
  while IFS='|' read -r file from into shows say; do
    [ "$file" = desk ] && file=$json || file=$settings
    swap "$file" "$from" "$into"
    mine=$(of_marta)
    typed plan Desk
    has "             other    $shows"
    typed up Desk $(signs)
    has "waits    front-desk: On Desk"
    has "$say"
    same "$mine" "$(of_marta)" "$say: something was changed"
    is "$(grep -c __service "$BED/desk/.config/systemd/user/front-desk.service")" 1 "their service"
    cp "$BED/computer.json" "$settings"
    cp "$BED/desk.json" "$json"
  done <<'END'
computer|"name": "Desk"|"name": "Den"|field name in ~/.oma/front-desk/config/computer.json|name other than the card
computer|"area": "Own work"|"area": "Home"|field area in ~/.oma/front-desk/config/computer.json|area other than the card
computer|desk.example.ts.net|old.example.ts.net|field server.address in ~/.oma/front-desk/config/computer.json|server.address other than the card
computer|"form": 1,|"form": 1, "talks": true,|field talks in ~/.oma/front-desk/config/computer.json|because somebody wrote "talks": true
computer|computer/key"|computer/lost"|~/.oma/front-desk/data/computer/lost|the key by which the desk knows it is not at
desk|Marta Quill|Hanna Wilk|field people in ~/.oma/front-desk/data/desk/desk.json|people other than the card
desk|https://desk.example.ts.net:4600|https://den.example.ts.net:4600|field address in ~/.oma/front-desk/data/desk/desk.json|address other than the card
desk|"key": "Akey"|"key": "Dkey"|field computers in ~/.oma/front-desk/data/desk/desk.json|"computers": ["Attic=Dkey@Own work"]
desk|"form": 1,|"form" 1,|~/.oma/front-desk/data/desk/desk.json|desk.json cannot be read
END
  # Fewer are kept out there than the card says: the field is shown, and a yes replaces that one.
  swap "$json" '"2001:db8::7", "192.0.2.7"' '"192.0.2.7"'
  typed plan Desk
  has "field no_page_for in ~/.oma/front-desk/data/desk/desk.json  ["
  dock up Desk
  has "the field no_page_for in"
  cp "$BED/desk.json" "$json"
  asked ', "computers": ["Attic=Akey@Own work"]'
  dock up Desk
  has "no_page_for other than the card"
  # The card has the desk elsewhere, or the desk lies in another folder.
  asked ', "no_page_for": ["Phone"], "computers": ["Attic=Akey@Own work"]'
  swap Sets/Everyday.json '"desk_on": "Desk"' '"desk_on": "Attic"'
  dock up Desk
  has "there is a desk of Front Desk, and the card names Attic as desk_on"
  swap Sets/Everyday.json '"desk_on": "Attic"' '"desk_on": "Desk"'
  mv "$place/data/desk" "$BED/desk/ask"
  dock up Desk
  has "a Front Desk stands without a desk"
  printf '{ "form": 1, "desk": "%s", "added": null }\n' "$BED/desk/ask" > "$place/data/computer/beside.json"
  dock up Desk
  has "the desk lies in ~/ask"
  rm "$place/data/computer/beside.json"
  mv "$BED/desk/ask" "$place/data/desk"
  # What the service sets for itself ours would drop, and beside another name of the page ours would be a second door.
  theirs_was=$(cat "$BED/desk/.config/systemd/user/front-desk.service")
  doors=$(cat "$BED/desk/.tools/doors")
  { echo "$theirs_was"; echo 'Environment="NODE_EXTRA_CA_CERTS=/etc/kept QUIET=yes.crt" PATH='"$BED/quiet:/usr/bin"; } | put "$BED/desk/.config/systemd/user/front-desk.service"
  echo '#!/bin/sh' | put "$BED/quiet/t3"
  chmod +x "$BED/quiet/t3"
  printf '[Service]\nUser=%s\nEnvironmentFile=/etc/quiet\n' "$(id -un)" | put "$BED/desk/.tools/system/front-desk.service"
  swap "$BED/desk/.tools/status.json" '"desk.example.ts.net."' '"den.example.ts.net."'
  typed plan Desk
  has "it sets EnvironmentFile, NODE_EXTRA_CA_CERTS, PATH, and ours would not"
  # A t3 beside a node that ours names by its whole path is found by ours too.
  echo '#!/bin/sh' | put "$BED/tools/t3"
  chmod +x "$BED/tools/t3"
  typed plan Desk
  has "it sets EnvironmentFile, NODE_EXTRA_CA_CERTS, and ours would not"
  rm "$BED/tools/t3"
  typed plan Desk
  has "the page has the name desk.example.ts.net, and the door would have den.example.ts.net"
  hasnt QUIET
  hasnt quiet
  typed up Desk $(signs)
  has "goes into a file of ~/.config/environment.d"
  has "something else serves the page, such as Caddy"
  hasnt QUIET
  hasnt quiet
  same "$doors" "$(cat "$BED/desk/.tools/doors")" "the door"
  there "$BED/desk/.tools/running/front-desk"
}

# A process that is there, with a home and a working folder, and the line by which the invented ps names it.
runs_there() { # home, folder, line
  (cd "$2" && HOME=$1 exec /bin/sleep 100) &
  sleepers="${sleepers:-} $!"
  echo "$! $3" >> "$BED/processes"
}

a_front_desk_that_somebody_started_counts_in_this_home_alone() { # case
  # What a Linux knows of a process stands there, and a Mac has no such folder.
  [ -d /proc/self/fd ] || return 0
  desk_by_hand
  # As the guide of Front Desk has it: installed by npm, with no unit and no command in the home.
  rm "$BED/desk/.config/systemd/user/front-desk.service" "$BED/desk/.local/bin/front-desk" "$BED/desk/.tools/front-desk.number" "$BED/desk/.tools/running/front-desk" "$BED/processes"
  mkdir -p "$BED/npm/bin" "$BED/npm/lib/src/programs"
  echo '{ "version": "0.1.15" }' > "$BED/npm/lib/package.json"
  : > "$BED/npm/lib/src/programs/service.ts"
  ln -s ../lib/src/programs/service.ts "$BED/npm/bin/front-desk-service"
  installed="node --quiet $BED/npm/bin/front-desk-service"
  runs_there "$BED/attic" "$BED/attic" "$installed .oma/front-desk/data/desk"
  typed plan Desk
  hasnt "beside ours"
  runs_there "$BED/desk" "$BED/desk" "$installed"
  runs_there "$BED/attic" "$BED/desk" "$installed .oma/front-desk/data/desk"
  echo "99999999 $installed" >> "$BED/processes"
  typed plan Desk
  is "$(printf '%s\n' "$said" | grep -c "it is a Front Desk 0.1.15 that would run beside ours: $installed")" 2 "those of this home"
  has "it is a Front Desk 0.1.15, and nobody can tell of which home: $installed"
  has "ours would be the older 0.1.14. 0.1.15 is $newer"
  dock up Desk
  has "whether it uses the files of this account"
  has 'Before that write "stood": "0.1.15" under front-desk'
  # They have ended, and what "up" has seen still holds.
  kill $sleepers
  rm "$BED/processes"
  dock up Desk
  has "Under front-desk write as version $newer"
  rm "$place/data/version"
  dock up Desk
  has "write as stood the version that ran there last"
  more=', "no_page_for": ["Phone"], "computers": ["Attic=Akey@Own work"]'
  asked "$more, \"stood\": \"0.1.15\""
  dock up Desk
  has "Under front-desk write as version $newer"
  asked "$more, \"stood\": \"0.1.13\""
  dock up Desk
  has "works    basics, node, front-desk"
  is "$(cat "$place/data/version")" 0.1.14 "the version that writes now"
}

a_service_by_hand_is_known_through_its_node_and_its_wrapper() { # case
  front_desk_by_hand "" ''
  swap Sets/Everyday.json '"desk_on": "Desk"' '"desk_on": "Attic"'
  ln -s "src/programs/service.ts" "$theirs/front-desk-service"
  rm "$BED/desk/.local/bin/front-desk"
  echo "71 $BED/tools/node $theirs/front-desk-service" > "$BED/processes"
  printf '[Service]\nExecStart=%s "%s/front-desk-service"\n' "$BED/tools/node" "$theirs" | put "$BED/desk/.config/systemd/user/front-desk.service"
  typed plan Desk
  has "0.1.14 in place of 0.1.13"
  # Not running, so that the unit alone tells it.
  rm "$BED/processes"
  typed plan Desk
  has "0.1.14 in place of 0.1.13"
  # The unit names only a program that stays and waits for its child.
  printf '[Service]\nExecStart=/opt/keep\n' | put "$BED/desk/.config/systemd/user/front-desk.service"
  printf '71 /bin/sh /opt/keep\n72 /bin/sh -c more\n73 node %s/src/programs/service.ts\n' "$theirs" > "$BED/processes"
  printf '72 71\n73 72\n' > "$BED/parents"
  typed plan Desk
  hasnt "beside ours"
  has "0.1.14 in place of 0.1.13"
  typed up Desk $(signs)
  has "works    basics, node, front-desk"
}

a_newer_front_desk_by_hand_is_not_replaced_by_an_older_one() { # case
  front_desk_by_hand 0.1.15 ''
  swap Sets/Everyday.json '"desk_on": "Desk"' '"desk_on": "Attic"'
  typed plan Desk
  has "ours would be the older 0.1.14. 0.1.15 is $newer"
  typed up Desk $(signs)
  has "waits    front-desk: On Desk Front Desk 0.1.15 stands or wrote the data there, which is newer than 0.1.14 of the card. Under front-desk write as version $newer"
  there "$BED/desk/.tools/running/front-desk"
  questions_version=$newer
  asked ''
  swap Sets/Everyday.json '"desk_on": "Desk"' '"desk_on": "Attic"'
  typed plan Desk
  typed up Desk $(signs)
  has "works    basics, node, front-desk"
}

a_front_desk_by_hand_of_no_known_version_waits() { # case
  front_desk_by_hand "" ''
  swap Sets/Everyday.json '"desk_on": "Desk"' '"desk_on": "Attic"'
  rm "$theirs/package.json"
  dock up Desk
  has "nobody can tell which version of Front Desk stands there"
}

a_cut_while_the_desk_is_taken_over_is_mended() { # case
  moments before_the_desk cut_the_desk 12
}
