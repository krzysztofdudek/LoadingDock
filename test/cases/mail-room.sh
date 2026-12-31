# A node that says where its program lies, as the real one does.
fake_node() {
  printf '#!/bin/sh\ncase $1 in -p) echo "$0" ;; *) echo v24.0.0 ;; esac\n' | put "$1"
  chmod +x "$1"
}

# Brings an archive for the node of Loading Dock and names it in the set. "up" lays it only after a yes to its sign.
node_to_come() {
  mkdir -p "$BED/web"
  sums=
  for one in arm64 x64; do
    folder=node-v24.0.0-$(uname -s | tr 'A-Z' 'a-z')-$one
    fake_node "$BED/pack/$folder/bin/node"
    tar -czf "$BED/web/$folder.tar.gz" -C "$BED/pack" "$folder"
    sums="$sums${sums:+, }\"${folder#node-v24.0.0-} $(shasum -a 256 "$BED/web/$folder.tar.gz" | cut -d ' ' -f 1)\""
  done
  swap Sets/Everyday.json '"node": {}, ' ''
  swap Sets/Everyday.json '"plugins": {' "\"plugins\": { \"node\": { \"version\": \"24.0.0\", \"sums\": [$sums] },"
}

# An invented Mail Room. What "status" says is the file ~/.tools/mail-says, and then it ends with the number in mail-ends.
mail_room() {
  mkdir -p "$BED/mail/bin" "$BED/mail/plugin" "$BED/mail/.claude-plugin"
  echo '{ "name": "mail-room-marketplace", "plugins": [ { "name": "mail-room", "source": "./plugin" } ] }' > "$BED/mail/.claude-plugin/marketplace.json"
  put "$BED/mail/bin/mailroom" <<'MAIL'
#!/bin/sh
case $1 in
  status) [ -f "$HOME/.tools/mail-says" ] || exit 0; cat "$HOME/.tools/mail-says"; exit "$(cat "$HOME/.tools/mail-ends")" ;;
  show)
    [ "$*" = "show --off all" ] || exit 1
    if [ -f "$HOME/.tools/shown" ]; then rm "$HOME/.tools/shown"; echo "No longer shown: 8080."; else echo "Nothing is shown."; fi ;;
esac
MAIL
  echo '#!/bin/sh' > "$BED/mail/bin/mailroom-open"
  chmod +x "$BED/mail/bin/"*
  mkdir -p "$BED/mail/src"
  echo first | tee "$BED/mail/src/main.ts" > "$BED/mail/package.json"
  put "$BED/mail/install/up" <<'MAIL'
mark="made by Mail Room"
oma=$HOME/.oma/mail-room
bin=${2:-$HOME/.local/bin}
mkdir -p "$bin" "$oma/program" "$oma/config" "$oma/data" "$HOME/.config/systemd/user"
cp -R "$(dirname "$0")/../bin" "$(dirname "$0")/../src" "$(dirname "$0")/../package.json" "$oma/program/"
echo "$mark: $bin" > "$oma/program/.mail-room"
for one in mailroom mailroom-open; do
  printf '#!/bin/sh\n# %s\nexec "%s" "$@"\n' "$mark" "$oma/program/bin/$one" > "$bin/$one"
  chmod +x "$bin/$one"
done
[ "$1" = laptop ] || exit 0
node=$(command -v node) && node=$("$node" -p process.execPath)
echo 1 >> "$oma/data/installs"
cat > "$HOME/.config/systemd/user/mail-room.service" <<UNIT
# $mark
[Service]
ExecStart="$node" "$oma/program/src/main.ts" laptop
UNIT
systemctl --user restart mail-room
MAIL
  put "$BED/mail/install/off" <<'MAIL'
rm -f "$HOME/.local/bin/mailroom" "$HOME/.local/bin/mailroom-open" "$HOME/.config/systemd/user/mail-room.service"
rm -rf "$HOME/.oma/mail-room/program"
systemctl --user disable --now mail-room
MAIL
  git -C "$BED/mail" init -q
  git -C "$BED/mail" add -A
  git -C "$BED/mail" -c user.name=Maker -c user.email=maker@example.org commit -q -m first
  export GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0="url.$BED/mail.insteadOf" GIT_CONFIG_VALUE_0=https://github.com/krzysztofdudek/MailRoom
  fake_node "$BED/tools/node"
  printf '#!/bin/sh\n' > "$BED/tools/rsync"
  chmod +x "$BED/tools/rsync"
  put Sets/Everyday.json <<MAIL
{ "plugins": { "mail-room": { "version": "$(git -C "$BED/mail" rev-parse HEAD)", "laptop": "Desk", "hosts": ["Attic=attic"] } } }
MAIL
  swap Computers/Attic.json ', "plugins": {.*} }' ' }'
  swap Computers/Attic.json ' }$' ''
  echo '}' >> Computers/Attic.json
}

mail_room_stands_on_both_sides_and_off_leaves_nothing() { # case
  fleet
  mail_room
  dock up
  is "$ended" 0 "the end of up"
  has "works    basics, node, mail-room"
  is "$(cat "$BED/desk/.oma/mail-room/config/laptop.json")" '{"hosts": [{"name": "Attic", "ssh": "attic"}], "box": "~/Box"}' "the settings of Mail Room"
  there "$BED/desk/.tools/running/mail-room"
  said=$(cat "$BED/desk/.config/systemd/user/mail-room.service")
  has "KillMode=process"
  has "WantedBy=graphical-session.target"
  is "$(cat "$BED/desk/.tools/claude" 2>/dev/null)" "" "the agent plugins on desk"
  gone "$BED/desk/.oma/bin/xdg-open"
  gone "$BED/attic/.oma/mail-room/config/laptop.json"
  gone "$BED/attic/.config/systemd/user/mail-room.service"
  there "$BED/attic/.oma/bin/xdg-open"
  is "$(cat "$BED/attic/.tools/claude")" mail-room@mail-room-marketplace "the agent plugin on attic"
  said=$(cat "$BED/attic/.claude/settings.json")
  has "\"BROWSER\": \"$BED/attic/.oma/bin/mailroom-open\""
  : > "$BED/attic/.tools/shown"
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up
  has "No longer shown: 8080."
  gone "$BED/attic/.oma/bin/xdg-open"
  gone "$BED/desk/.tools/running/mail-room"
  said=$(cat "$BED/attic/.claude/settings.json" 2>/dev/null)
  hasnt "BROWSER"
}

mail_room_leaves_an_xdg_open_of_the_computer_in_charge() { # case
  fleet
  mail_room
  printf '#!/bin/sh\n' > "$BED/tools/xdg-open"
  chmod +x "$BED/tools/xdg-open"
  dock up
  has "works    basics, node, mail-room"
  gone "$BED/attic/.oma/bin/xdg-open"
}

mail_room_waits_for_a_host_that_is_off_and_names_one_without_it() { # case
  fleet
  mail_room
  dock up
  printf 'This is the laptop side.\nCannot reach Attic (Connection refused): check that it is on.\n' | put "$BED/desk/.tools/mail-says"
  echo 3 > "$BED/desk/.tools/mail-ends"
  dock check Desk
  has "waits    mail-room: Cannot reach Attic (Connection refused): check that it is on"
  hasnt "broken"
  printf 'This is the laptop side.\nAttic has no Mail Room at ~/x. Install it there.\n' > "$BED/desk/.tools/mail-says"
  echo 1 > "$BED/desk/.tools/mail-ends"
  dock check Desk
  has "broken   mail-room: Attic has no Mail Room at ~/x. To mend it: loading-dock up Attic"
}

mail_room_stops_at_once_when_a_computer_is_taken_out() { # case
  fleet
  mail_room
  swap Sets/Everyday.json '"Attic=attic"' '"Attic=attic", "Booth=booth"'
  dock up Desk
  has "works    basics, node, mail-room"
  dock up Desk
  hasnt "mail-room:"
  swap Sets/Everyday.json ', "Booth=booth"' ''
  mv "$BED/tools/node" "$BED/node"
  dock up Desk
  has "waits    mail-room: It needs node first"
  has "stopped Mail Room, because not every computer"
  gone "$BED/desk/.tools/running/mail-room"
  mv "$BED/node" "$BED/tools/node"
  dock up Desk
  has "started mail-room"
  has "works    basics, node, mail-room"
  said=$(cat "$BED/desk/.oma/mail-room/config/laptop.json") && hasnt booth
}

# Whoever writes a line with sudo into a public plugin says here whether it changes the system.
a_mail_room_installed_by_hand_is_not_deleted() { # case
  fleet
  mail_room
  put "$BED/desk/.oma/mail-room/program/.mail-room" </dev/null
  put "$BED/desk/.oma/mail-room/config/mine" </dev/null
  dock up Desk
  has "waits    mail-room: On Desk Mail Room was installed by hand, and it is not the version"
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Desk
  has "mail-room: gone. It had only waited"
  there "$BED/desk/.oma/mail-room/program/.mail-room"
  there "$BED/desk/.oma/mail-room/config/mine"
}

a_mail_room_installed_by_hand_is_taken_over_on_both_sides() { # case
  fleet
  mail_room
  echo '{ "box": "~/Box", "hosts": [ { "name": "Attic", "ssh": "attic" } ] }' | put "$BED/desk/.oma/mail-room/config/laptop.json"
  HOME=$BED/desk sh "$BED/mail/install/up" laptop
  HOME=$BED/attic sh "$BED/mail/install/up" host
  echo '{ "env": { "BROWSER": "mailroom-open" } }' | put "$BED/attic/.claude/settings.json"
  dock takes Desk
  same "$(printf 'will\t%s\tmail-room\n' "command	~/.local/bin/mailroom" "command	~/.local/bin/mailroom-open" "service	mail-room" "file	~/.oma/mail-room/program" \
    "field	~/.oma/mail-room/config/laptop.json hosts" "field	~/.oma/mail-room/config/laptop.json box")" "$said" "the things"
  dock plan Desk
  has "takes    mail-room: 6 things stand here already and are the same"
  before=$(hand_made mail-room)
  dock up
  is "$ended" 0 "the end of up"
  dock up
  same "$before" "$(hand_made mail-room)" "something was written anew or started again"
  said=$(cat "$BED/attic/.claude/settings.json")
  has '"BROWSER": "mailroom-open"'
  there "$BED/attic/.oma/mail-room/program/.mail-room"
  # It reads its settings only when it starts.
  swap Sets/Everyday.json '"Attic=attic"' '"Attic=attic", "Booth=booth"'
  dock plan Desk
  has "a new start of Mail Room, which reads its settings only then"
  dock up Desk
  is "$(wc -l < "$BED/desk/.oma/mail-room/data/installs" | tr -d ' ')" 2 "how often it was started"
  said=$(cat "$BED/desk/.oma/mail-room/config/laptop.json") && has Booth
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up
  for one in desk attic; do
    gone "$BED/$one/.local/bin/mailroom"
    gone "$BED/$one/.oma/mail-room/program"
    gone "$BED/$one/.oma/bin/mailroom"
  done
  gone "$BED/desk/.tools/running/mail-room"
}

mail_room_that_somebody_renewed_by_hand_is_not_put_back() { # case
  fleet
  mail_room
  HOME=$BED/desk sh "$BED/mail/install/up" laptop
  dock up Desk
  echo second > "$BED/mail/src/main.ts"
  git -C "$BED/mail" -c user.name=Maker -c user.email=maker@example.org commit -q -a -m second
  HOME=$BED/desk sh "$BED/mail/install/up" laptop
  dock up Desk
  dock up Desk
  is "$(cat "$BED/desk/.oma/mail-room/program/src/main.ts")" second "the program"
  has "Write that version for mail-room: $(git -C "$BED/mail" rev-parse HEAD)"
}

mail_room_by_hand_starts_again_on_the_node_that_comes() { # case
  fleet
  mail_room
  HOME=$BED/desk sh "$BED/mail/install/up" laptop
  echo '{ "hosts": [ { "name": "Attic", "ssh": "attic" } ], "box": "~/Box" }' | put "$BED/desk/.oma/mail-room/config/laptop.json"
  HOME=$BED/desk sh "$BED/mail/install/up" laptop
  dock up Desk
  is "$(installs mail-room)" 2 "how often it was started while the node of the person stays"
  rm "$BED/tools/node"
  node_to_come
  dock plan Desk
  has "a new start of Mail Room on the node of Loading Dock"
  has "A sign-in that is open then has to be started again"
  dock up Desk
  is "$(installs mail-room)" 3 "how often it was started"
  ours_in .config/systemd/user/mail-room.service
  dock up Desk
  is "$(installs mail-room)" 3 "how often it was started after that"
}

mail_room_sets_its_browser_only_in_the_programs_that_are_named() { # case
  fleet
  mail_room
  swap Sets/Everyday.json '"laptop"' '"agents": ["claude-code"], "laptop"'
  dock up
  has "works    basics, node, mail-room"
  said=$(cat "$BED/attic/.claude/settings.json") && has '"BROWSER"'
  is "$(grep -l BROWSER "$BED/attic/.codex/config.toml" "$BED/attic/.copilot/settings.json" 2>/dev/null)" "" "BROWSER in programs that are shut out"
  is "$(cat "$BED/attic/.tools/codex" "$BED/attic/.tools/copilot" 2>/dev/null)" "" "the agent plugins of programs that are shut out"
}

# Mail Room as it was before it could look, and after, by what its settings know. Its commit is on the card with these hosts.
mail_room_is() { # what stands in the settings of the program, hosts
  echo "$1" | put "$BED/mail/src/domain/settings.ts"
  git -C "$BED/mail" add -A
  git -C "$BED/mail" -c user.name=Maker -c user.email=maker@example.org commit -q --allow-empty -m "$1"
  put Sets/Everyday.json <<MAIL
{ "plugins": { "mail-room": { "version": "$(git -C "$BED/mail" rev-parse HEAD)", "laptop": "Desk", "hosts": [$2] } } }
MAIL
}

mail_room_never_starts_a_machine_that_is_off() { # case
  fleet
  mail_room
  orbstack
  settings=$BED/desk/.oma/mail-room/config/laptop.json
  mail_room_is "name ssh" '"Attic=attic"'
  dock up Desk
  has "works    basics, node, mail-room"
  before=$(all_but_notes)
  mail_room_is "name ssh" '"Attic=attic", "Booth=boothalias"'
  refused="hosts names Booth in a virtual machine of Desk, and the Mail Room that version names would start it while it is off. To mend it: take version off the card, or name a newer commit of Mail Room"
  typed plan Desk
  has "$refused"
  typed up Desk
  has "broken   mail-room: $refused"
  same "$before" "$(all_but_notes)" "an up that was refused changed something"
  there "$BED/desk/.tools/running/mail-room"
  mail_room_is "name ssh look" '"Attic=attic", "Booth=boothalias"'
  dock up Desk
  has "works    basics, node, mail-room"
  line=". '$BED/desk/.oma/loading-dock/data/mail-room/machines.sh' \&\& _is_there 'boothalias'"
  is "$(sed "s|$line|<line>|" "$settings")" '{"hosts": [{"name": "Attic", "ssh": "attic"}, {"name": "Booth", "ssh": "boothalias", "look": "<line>"}], "box": "~/Box"}' "the settings with a look"
  ran=$(sed -n 's/.*"look": "\([^"]*\)".*/\1/p' "$settings")
  ! (cd / && HOME=$BED/desk /bin/sh -c "$ran") || wrong "it runs while OrbStack is off"
  never_woken look
  printf 'This is the laptop side.\nBooth: not running. Mail Room leaves it off, and connects by itself when it runs.\n' > "$BED/desk/.tools/mail-says"
  echo 0 > "$BED/desk/.tools/mail-ends"
  dock check Desk
  has "works    basics, node, mail-room"
  orbstack_on running
  (cd / && HOME=$BED/desk /bin/sh -c "$ran") || wrong "it does not run while the machine does"
}

mail_room_shuts_out_who_is_off_the_card_before_it_refuses_a_version() { # case
  fleet
  mail_room
  orbstack
  mail_room_is "name ssh" '"Attic=attic", "Shed=shed"'
  dock up Desk
  has "works    basics, node, mail-room"
  there "$BED/desk/.tools/running/mail-room"
  mail_room_is "name ssh" '"Shed=shed", "Booth=boothalias"'
  dock up Desk
  has "stopped Mail Room, because not every computer that could open pages here still may"
  has "the Mail Room that version names would start it while it is off"
  gone "$BED/desk/.tools/running/mail-room"
  ! grep -q booth "$BED/desk/.oma/mail-room/config/laptop.json" || wrong "Booth is in the settings"
  mail_room_is "name ssh look" '"Shed=shed", "Booth=boothalias"'
  dock up Desk
  has "works    basics, node, mail-room"
  there "$BED/desk/.tools/running/mail-room"
  never_woken "an older version"
  rm "$BED/desk/.oma/loading-dock/data/mail-room/machines.sh"
  dock check Desk
  has "broken   mail-room: what looks whether Booth runs is gone, so Booth is not connected. To mend it: loading-dock up Desk"
  hasnt "whether Shed runs"
  dock up Desk
  dock check Desk
  has "works    basics, node, mail-room"
}

mail_room_says_when_a_word_leads_into_a_machine_only_since_the_last_up() { # case
  fleet
  mail_room
  orbstack
  mail_room_is "name ssh look" '"Booth=laterbooth"'
  dock up Desk
  dock check Desk
  has "works    basics, node, mail-room"
  printf 'Host laterbooth\n  HostName orb\n  User booth\n  ProxyCommand '"'%s'"' ssh-proxy-fdpass 501\n' "$helper" >> "$BED/ssh-config"
  dock check Desk
  has "broken   mail-room: Booth now leads to a virtual machine of Desk, which it did not at the last up. Nothing looks yet whether that machine runs, so connecting to it may start it. To mend it: loading-dock up Desk"
  hasnt "is gone"
  dock up Desk
  dock check Desk
  has "works    basics, node, mail-room"
  rm "$BED/desk/.oma/loading-dock/data/mail-room/machines.sh"
  dock check Desk
  has "what looks whether Booth runs is gone, so Booth is not connected"
  # One word had its look at the last "up", and only the other one begins to lead there.
  mail_room_is "name ssh look" '"Shed=boothalias", "Booth=secondbooth"'
  dock up Desk
  dock check Desk
  has "works    basics, node, mail-room"
  printf 'Host secondbooth\n  HostName orb\n  User booth\n  ProxyCommand '"'%s'"' ssh-proxy-fdpass 501\n' "$helper" >> "$BED/ssh-config"
  dock check Desk
  has "broken   mail-room: Booth now leads to a virtual machine of Desk"
  hasnt "Shed now leads"
  dock up Desk
  dock check Desk
  has "works    basics, node, mail-room"
  never_woken "a word that leads there since"
}

check_sees_what_a_mail_room_by_hand_gave_to_the_agent_programs() { # case
  fleet
  mail_room
  echo first > "$BED/mail/plugin/tells.md"
  mail_room_is "name ssh" '"Attic=attic"'
  HOME=$BED/attic sh "$BED/mail/install/up" host
  dock up
  dock check Attic
  has "works    basics, node, mail-room"
  cp -R "$BED/attic/.oma/mail-room/cache/source" "$BED/old-mail"
  echo other > "$BED/old-mail/plugin/tells.md"
  HOME=$BED/attic claude plugin marketplace add "$BED/old-mail"
  dock check Attic
  has "claude loads another version of the agent plugin mail-room than the one that stands here. To mend it: loading-dock up Attic"
}

# On a Mac Mail Room knows the words of OrbStack by itself.
mail_room_on_a_mac_gets_a_look_only_for_an_alias() { # case
  orbstack
  for word in orb booth@orb marta@booth@orb attic boothalias; do
    line=$(SYSTEM=macos COMPUTER=Desk laptop=Desk LOOK=yes OWN=$BED/own NAME=mail-room PLUGIN=$here/Plugins/mail-room PLACE=$BED/place HOME=$BED/desk PART=$here/programs
      read_helpers
      . "$here/programs/machines.sh"
      . "$here/Plugins/mail-room/mac.sh"
      looks_at $word)
    case $word in
      boothalias) is "$line" ". '$BED/own/data/mail-room/machines.sh' && _is_there 'boothalias'" "the look of $word" ;;
      *) is "$line" "" "the look of $word" ;;
    esac
  done
}

# Its own install starts it, so the new one has to stand there before the settings name a machine.
a_mail_room_by_hand_is_renewed_before_it_hears_of_a_machine() { # case
  fleet
  mail_room
  orbstack
  mail_room_is "name ssh" '"Attic=attic"'
  HOME=$BED/desk sh "$BED/mail/install/up" laptop
  echo '{"hosts": [{"name": "Attic", "ssh": "attic"}], "box": "~/Box"}' > "$BED/desk/.oma/mail-room/config/laptop.json"
  dock up Desk
  has "works    basics, node, mail-room"
  # Each start says which program finds which settings.
  put "$BED/tools/systemctl.d" < "$BED/tools/systemctl"
  cat > "$BED/tools/systemctl" <<'END'
#!/bin/sh
sh "$BED/tools/systemctl.d" "$@" || exit
case $* in *restart*mail-room*) echo "$(cat "$HOME/.oma/mail-room/program/src/domain/settings.ts"), $(grep -c Booth "$HOME/.oma/mail-room/config/laptop.json")" >> "$BED/starts" ;; esac
END
  chmod +x "$BED/tools/systemctl"
  mail_room_is "name ssh look" '"Attic=attic", "Booth=boothalias"'
  dock up Desk
  has "works    basics, node, mail-room"
  is "$(cat "$BED/starts")" "name ssh look, 0
name ssh look, 1" "the starts"
  before=$(all_of desk)
  dock up Desk
  same "$before" "$(all_of desk)" "the second up changed something"
}
