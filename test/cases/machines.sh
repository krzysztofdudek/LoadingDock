only_awake() {
  fleet "$1"
  echo '{ "plugins": {} }' > Sets/Everyday.json
  on_desk '"awake": {}'
  swap Computers/Attic.json '"lamp": {[^}]*}' ''
  mkdir -p "$BED/desk/.tools"
}

awake_asks_for_the_lid_of_a_linux_laptop_only() { # case
  only_awake linux
  echo laptop > "$BED/desk/.tools/chassis"
  export AWAKE_ROOT="$BED/desk/root"
  echo "'suspend'" > "$BED/desk/.tools/idle"
  dock up
  has "waits    awake: Type on Desk: sudo sh -c"
  hasnt "Type on Attic"
  is "$(cat "$BED/desk/.tools/idle")" "'nothing'" "GNOME"
  echo ignore > "$BED/desk/.tools/HandleLidSwitchExternalPower"
  dock check Desk
  has "works    awake"
  on_desk ''
  dock up Desk
  is "$(cat "$BED/desk/.tools/idle")" "'suspend'" "GNOME after off"
  hasnt "sudo sh -c"
  on_desk '"awake": {}'
  dock up Desk
  mkdir -p "$AWAKE_ROOT/etc/systemd/logind.conf.d"
  : > "$AWAKE_ROOT/etc/systemd/logind.conf.d/zz-awake.conf"
  on_desk ''
  dock up Desk
  has "type on Desk: sudo sh -c 'rm /etc/systemd/logind.conf.d/zz-awake.conf"
}

awake_asks_until_a_mac_does_not_sleep_on_its_charger() { # case
  only_awake macos
  echo 10 > "$BED/desk/.tools/sleep"
  dock up Desk
  has "waits    awake: Type on Desk: sudo pmset -c sleep 0"
  echo 0 > "$BED/desk/.tools/sleep"
  dock check Desk
  has "works    awake"
  on_desk ''
  dock up Desk
  has "type on Desk: sudo pmset -c sleep 10"
}

# A closed laptop on its charger, with the program loaded into this shell, so that a test takes its looks one by one.
lid() {
  export HOME="$BED/desk" AWAKE_ROOT="$BED/desk/root"
  mkdir -p "$HOME/.tools" "$AWAKE_ROOT/var/run"
  echo Yes > "$HOME/.tools/lid"
  echo AC > "$HOME/.tools/power"
  . "$here/Plugins/awake/lid.sh"
}

# What pmset was told since the last time.
told() { cat "$HOME/.tools/pmset.log" 2>/dev/null; rm -f "$HOME/.tools/pmset.log"; }

awake_keeps_a_closed_mac_up_on_its_charger_alone() { # case
  lid
  step > /dev/null; step > /dev/null; step > /dev/null
  is "$(told)" "-a disablesleep 1
displaysleepnow" "on the charger"
  echo Battery > "$HOME/.tools/power"
  step > /dev/null
  is "$(told)" "-a disablesleep 0
sleepnow" "with the charger pulled"
}

awake_lets_a_hot_closed_mac_sleep() { # case
  lid
  step > /dev/null; step > /dev/null
  told > /dev/null
  echo 3 > "$HOME/.tools/heat"
  step > /dev/null; step > /dev/null
  is "$(told)" "-a disablesleep 0
sleepnow" "when hot"
  echo 0 > "$HOME/.tools/heat"
  step > /dev/null
  is "$(told)" "" "cool for a moment"
}

awake_works_on_a_mac_laptop_only_while_its_program_runs() { # case
  only_awake macos
  echo No > "$BED/desk/.tools/lid"
  export AWAKE_ROOT="$BED/desk/root"
  dock up Desk
  has "waits    awake: Type on Desk: sudo sh '"
  script=$BED/desk/.oma/loading-dock/data/awake/plugin/lid.sh
  copy="$AWAKE_ROOT/Library/Application Support/loading-dock/awake/awake"
  HOME=$BED/desk sh "$script" on > /dev/null
  dock check Desk
  has "works    awake"
  echo '# older' >> "$copy"
  dock check Desk
  has "waits    awake: Type on Desk: sudo sh '"
  on_desk ''
  dock up Desk
  has "type on Desk: sudo sh '$copy' off"
  HOME=$BED/desk sh "$copy" off > /dev/null
  gone "$AWAKE_ROOT/Library/Application Support/loading-dock"
  gone "$AWAKE_ROOT/Library/LaunchDaemons/awake.plist"
  gone "$BED/desk/.tools/held"
}

# Desk as a machine of OrbStack, with its root in the bed. uname, systemctl, findmnt and the packages are invented.
orb_machine() {
  fleet
  export ORB_ROOT="$BED/desk/root"
  mkdir -p "$ORB_ROOT/etc" "$ORB_ROOT/proc" "$ORB_ROOT/run" "$ORB_ROOT/usr/local/lib"
  printf 'PATH="/usr/bin"\n' > "$ORB_ROOT/etc/environment"
  : > "$ORB_ROOT/proc/mounts"
  echo '{ "plugins": { "orbstack-machine": { "folders": ["~/Booth"] } } }' > Sets/Everyday.json
  echo '{ "computer": 1, "name": "Desk", "system": "linux", "works_for": ["Own work"], "sets": ["Everyday"] }' > Computers/Desk.json
  on_desk '"orbstack-machine": {}'
  rm Computers/Attic.json
  printf '#!/bin/sh\ncase $1 in -r) echo "%s" ;; -n) echo booth ;; *) echo Linux ;; esac\n' "${1:-7.0.0-orbstack-1}" > "$BED/tools/uname"
  cat > "$BED/tools/systemctl" <<'TOOL'
#!/bin/sh
# Invented: a unit is enabled when its name lies in ~/.tools/enabled.
on=$HOME/.tools/enabled
mkdir -p "$on"
for name; do :; done
case $1 in
  is-enabled) [ -f "$on/$name" ] ;;
  enable) : > "$on/$name" ;;
  disable) rm -f "$on/$name" ;;
  show) echo 65536 ;;
esac
TOOL
  for one in nft unattended-upgrade unshare findmnt apt-get; do printf '#!/bin/sh\n' > "$BED/tools/$one"; done
  for one in nft unattended-upgrade unshare findmnt apt-get uname systemctl; do chmod +x "$BED/tools/$one"; done
}

# What lies in the root of the machine, and its environment.
root_of_it() { (cd "${ORB_ROOT:?}" && find . | sort; cat etc/environment); }

a_machine_of_orbstack_becomes_ready_and_goes_back() { # case
  orb_machine
  echo 'Ask before you push.' > Computers/Desk.md
  before=$(root_of_it)
  dock up
  has "Type on Desk: sudo sh '"
  said=$(HOME="$BED/desk" sh "$BED/desk/.oma/orbstack-machine/program/print.sh" claude)
  has "This is a separate Linux machine in OrbStack"
  has "no screen unless you have the tools"
  has "Ask before you push."
  script=$BED/desk/.oma/loading-dock/data/orbstack-machine/plugin/ready.sh
  HOME="$BED/desk" sh "$script" on > /dev/null
  dock check
  has "works    orbstack-machine"
  swap Sets/Everyday.json '"folders"' '"open": ["8300", "192.0.2.7:631"], "folders"'
  dock up
  has "is not ready yet (the way to the Mac closed). Type on Desk: sudo sh '"
  has "' on 8300 192.0.2.7:631"
  HOME="$BED/desk" sh "$script" on 8300 192.0.2.7:631 > /dev/null
  dock check
  has "works    orbstack-machine"
  said=$(cat "$ORB_ROOT/etc/loading-dock/network.nft")
  has "ip daddr 0.0.0.0/8 tcp dport 8300 accept"
  has "ip daddr 192.0.2.7 tcp dport 631 accept"
  echo "mac /mnt/mac/Users/Shared/Booth virtiofs rw 0 0" > "$ORB_ROOT/proc/mounts"
  dock check
  has "works    orbstack-machine"
  echo "mac /mnt/mac/Users/Shared/Music virtiofs rw 0 0" >> "$ORB_ROOT/proc/mounts"
  dock check
  has "sees more of the Mac than its folders say: /Users/Shared/Music."
  : > "$ORB_ROOT/proc/mounts"
  on_desk ''
  echo '{ "plugins": {} }' > Sets/Everyday.json
  rm Computers/Desk.md
  dock up
  has "sudo sh $ORB_ROOT/usr/local/lib/loading-dock/ready.sh off"
  gone "$BED/desk/.oma/loading-dock/data/machine.md"
  sh "$ORB_ROOT/usr/local/lib/loading-dock/ready.sh" off > /dev/null
  same "$before" "$(root_of_it)" "off did not put back what stood there"
}

on_a_machine_of_orbstack_what_somebody_wrote_stays() { # case
  orb_machine
  mkdir -p "$ORB_ROOT/etc/security/limits.d"
  echo mine > "$ORB_ROOT/etc/security/limits.d/50-loading-dock.conf"
  echo 'SSH_CLIENT=mine' >> "$ORB_ROOT/etc/environment"
  said=$(sh "$here/Plugins/orbstack-machine/ready.sh" on 2>&1)
  has "was left"
  sh "$here/Plugins/orbstack-machine/ready.sh" off > /dev/null
  is "$(cat "$ORB_ROOT/etc/security/limits.d/50-loading-dock.conf")" mine "their file"
  is "$(tail -n 1 "$ORB_ROOT/etc/environment")" 'SSH_CLIENT=mine' "their line"
}

where_there_is_no_orbstack_the_machine_stays_as_it_is() { # case
  orb_machine 6.0.0-generic
  before=$(root_of_it)
  dock up
  has "broken   orbstack-machine: Desk is not a machine of OrbStack"
  gone "$BED/desk/.oma/loading-dock/data/machine.md"
  said=$(sh "$here/Plugins/orbstack-machine/ready.sh" on 2>&1)
  has "Nothing was changed"
  same "$before" "$(root_of_it)" "something changed"
}

desktops_name_the_line_for_the_packages_and_stay_off_other_machines() { # case
  desktops_machine
  rm "$BED/tools/Xvnc"
  dock up
  has "(Xvnc). Type on Desk: sudo sh '"
  sed 's/7.0.0-orbstack-1/6.0.0-generic/' "$BED/tools/uname" > "$BED/tools/uname.other"
  cp "$BED/tools/uname.other" "$BED/tools/uname"
  dock up
  has "broken   agent-desktops: Desk is not a machine of OrbStack"
  gone "$BED/desk/.config/systemd/user/agent-desktops.service"
}

an_addition_for_the_machine_needs_the_orbstack_plugin() { # case
  fleet
  echo 'Ask first.' > Computers/Desk.md
  dock plan Desk
  has "Desk has no orbstack-machine that would read it"
}
