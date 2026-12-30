# --- virtual machines of this computer ---------------------------------------------------------------------------------

# booth@orb is a machine of OrbStack on Desk, as its settings of ssh have it. "processes" has what runs on Desk, "machines" what
# orbctl list says, and "calls" each call of ssh that connects, of orbctl and of docker. Whatever would start OrbStack or a machine
# there writes "woke".
orbstack() {
  helper='/Applications/OrbStack.app/Contents/Frameworks/OrbStack Helper.app/Contents/MacOS/OrbStack Helper'
  export helper
  mv "$BED/tools/ssh" "$BED/tools/ssh-there"
  cat > "$BED/tools/ssh" <<'END'
#!/bin/sh
# Invented: "ssh -G" says where a word leads, and connects to nothing.
if [ "$1" = -G ]; then
  for word; do :; done
  case $word in
    *@orb) printf 'user %s\nhostname 127.0.0.1\nport 32222\nproxycommand '\''%s'\'' ssh-proxy-fdpass 501\n' "${word%@orb}" "$helper" ;;
    shed) printf 'user marta\nhostname shed\nport 22\nproxyjump attic,booth@orb\n' ;;
    loft) printf 'user marta\nhostname loft\nport 22\nproxycommand ssh -W %%h:%%p booth@orb\n' ;;
    *) printf 'user marta\nhostname %s\nport 22\n' "$word" ;;
  esac
  exit
fi
for word; do before=$address address=$word; done
echo "ssh $before" >> "$BED/calls"
case $before in *@orb)
  grep -q "vmgr" "$BED/processes" && grep -q '^booth *running' "$BED/machines" || echo woke >> "$BED/calls"
  before=${before%@orb} ;;
esac
exec "$BED/tools/ssh-there" "$before" "$address"
END
  cat > "$BED/tools/pgrep" <<'END'
#!/bin/sh
# Invented: looks through the command lines of the bed with the pattern that it gets.
[ "$1.$3" = -u.-f ] || exit 2
sed 's/^ *[0-9]* //' "$BED/processes" | grep -E -- "$4"
END
  cat > "$BED/tools/orbctl" <<'END'
#!/bin/sh
echo "orbctl $*" >> "$BED/calls"
grep -q vmgr "$BED/processes" || echo woke >> "$BED/calls"
case $1 in list) cat "$BED/machines" ;; default) echo booth ;; esac
END
  cp "$BED/tools/orbctl" "$BED/tools/orb"
  chmod +x "$BED/tools/ssh" "$BED/tools/pgrep" "$BED/tools/orbctl" "$BED/tools/orb"
  orbstack_off
}

# What stays there names vmgr too, and is none.
orbstack_off() {
  : > "$BED/calls"
  printf '%s\n' "71 vim $helper vmgr" "72 /bin/zsh -c pgrep -f '$helper vmgr'" "73 $helper ssh-proxy-fdpass 501" "74 /usr/bin/less /tmp/vmgr" > "$BED/processes"
}

orbstack_on() { # the state of booth
  : > "$BED/calls"
  echo "70 $helper vmgr -build-id 1 -handoff" > "$BED/processes"
  printf 'NAME   STATE    DISTRO  VERSION   ARCH\nattic  running  ubuntu  resolute  arm64\nbooth  %s  ubuntu  resolute  arm64\n' "$1" > "$BED/machines"
}

never_woken() { is "$(grep -c -e woke -e orb "$BED/calls")" 0 "the calls that lead to OrbStack while it is off ($1)"; }

booth_in_orbstack() {
  fleet
  client
  swap "Clients/Tallow Street Radio/Computers/Booth.json" '"booth"' '"booth@orb"'
  orbstack
}

a_machine_that_is_off_is_passed_over_and_not_woken() { # case
  booth_in_orbstack
  swap "Clients/Tallow Street Radio/Computers/Booth.json" '"reach"' '"always_on": true, "reach"'
  for verb in plan up check; do
    typed $verb
    is "$ended" 0 "the end of $verb"
    has "Passed over: Booth is off, and nothing here starts it"
    has "Reached: Attic, Desk"
    hasnt "Not reached"
    hasnt broken
    typed $verb Booth
    is "$ended" 1 "the end of $verb Booth"
    has "Not done: Booth is off, and nothing here starts it"
    has "When it runs, type this again"
    hasnt "Reached"
  done
  typed takes Booth
  is "$ended" 1 "the end of takes Booth"
  has "Not done: Booth is off"
  never_woken "all four"
  gone "$BED/booth/.oma"

  # OrbStack runs, and this machine does not.
  orbstack_on stopped
  typed check
  is "$ended" 0 "the end of check"
  has "Passed over: Booth is off, and nothing here starts it"
  is "$(grep -c -e woke -e booth "$BED/calls")" 0 "the calls that lead to a machine that is off"

  orbstack_on running
  dock up
  is "$ended" 0 "the end of up"
  hasnt "Passed over"
  has "Reached: Attic, Desk, Booth"
  is "$(grep -c woke "$BED/calls")" 0 "what was woken"
}

a_machine_whose_state_nobody_can_tell_counts_as_off() { # case
  booth_in_orbstack
  for state in starting '' odd; do
    orbstack_on "$state"
    typed check
    is "$ended" 0 "the end of check"
    has "Passed over: nobody can tell whether Booth runs, so it counts as off, and nothing here starts it"
  done
  echo 'an error' > "$BED/machines"
  typed check
  has "Passed over: nobody can tell whether Booth runs"
  rm "$BED/tools/orbctl"
  typed check
  has "Passed over: nobody can tell whether Booth runs"
  is "$(grep -c -e booth -e woke "$BED/calls")" 0 "the calls that lead to the machine"
}

a_computer_elsewhere_that_is_silent_is_still_not_reached() { # case
  booth_in_orbstack
  rm -r "$BED/attic"
  typed check
  is "$ended" 1 "the end of check"
  has "broken   it is always on, and it does not answer"
  has "Not reached: Attic: it does not answer over ssh"
  has "Passed over: Booth is off"
  never_woken check
}

look_at_machines() { said=$(. "$here/programs/machines.sh"; HOME=$BED/desk; for word; do printf '%s ' "$(machine "$word")"; done); }

a_word_of_ssh_leads_into_a_machine_also_through_others() { # case
  orbstack
  look_at_machines booth@orb marta@booth@orb default@orb shed loft attic
  is "$said" "off off off off off elsewhere " "with OrbStack off"
  never_woken look
  orbstack_on running
  look_at_machines booth@orb marta@booth@orb default@orb shed loft attic cellar@orb
  is "$said" "on on on on on elsewhere unclear " "with OrbStack on"
  is "$(grep -c -v '^orbctl' "$BED/calls")" 0 "what was asked beside orbctl"
}

a_conversation_hears_which_machine_missed_an_up_once_it_runs() { # case
  booth_in_orbstack
  typed plan
  gone "$BED/desk/.oma/loading-dock/missed"
  typed up
  has "It lacks this up, and a conversation that begins here once it runs is told so"
  there "$BED/desk/.oma/loading-dock/missed/Booth"
  # The look of the day is over, so what is heard comes from this moment alone.
  mkdir -p "$BED/desk/.oma/loading-dock/cache"
  date +%Y-%m-%d > "$BED/desk/.oma/loading-dock/cache/look.day"
  : > "$BED/calls"
  said=$(HOME=$BED/desk sh "$here/programs/look" claude)
  is "$said" "" "what a conversation hears while it is off"
  never_woken look
  orbstack_on running
  said=$(HOME=$BED/desk sh "$here/programs/look" claude)
  is "$said" "Loading Dock passed over a computer that was off, and it runs again:
- Booth lacks the up of $(date +%Y-%m-%d)
Say so in one sentence when it fits, and offer to mend it with the skill look-after. Change nothing before they want it." "what it hears once it runs"
  dock up Booth
  has "Reached: Booth"
  gone "$BED/desk/.oma/loading-dock/missed"
  said=$(HOME=$BED/desk sh "$here/programs/look" claude)
  is "$said" "" "what it hears after the up"
  # A card that is gone leaves no note behind.
  orbstack_off
  typed up
  there "$BED/desk/.oma/loading-dock/missed/Booth"
  rm -r Clients
  dock up
  gone "$BED/desk/.oma/loading-dock/missed"
}

a_link_of_t3_wakes_no_machine() { # case
  linked_bed
  orbstack
  one_link sh here booth@orb https://booth.example.ts.net
  is "$ended" 1 "with a machine that is off"
  has "Nothing was linked: booth@orb is off, and nothing here starts it. When it runs, type this again"
  one_link bash booth@orb here https://desk.example.ts.net
  has "Nothing was linked: booth@orb is off"
  never_woken link.sh
  orbstack_on running
  one_link sh here booth@orb https://booth.example.ts.net
  is "$ended" 0 "with a machine that runs"
  has "Linked: agents on this computer reach booth@orb"
  is "$(cat "$BED/read")" "https://booth.example.ts.net with C0DE-42" "what T3 read"
}

a_job_runs_only_while_its_machine_does() { # case
  for system in linux macos; do
    [ $system = linux ] || mv "$BED/tools/ssh-there" "$BED/tools/ssh"
    counted_tapes $system
    dock up Attic
    plain=$(cat "$units"/tape-count.*)
    counts_at 06:00 'while booth@orb sh "$PLUGIN/count.sh" "it'"'"'s 5%" "\$HOME <&"'
    dock up Attic
    has "set tape-count to run at 06:00"
    has "works    tape-count"
    orbstack
    run_the_job
    is "$ended" 0 "the end of a run while it is off"
    [ $system = linux ] || said=$(cat "$BED/attic/.oma/tape-count/cache/tape-count.log")
    has "Nothing ran: booth@orb is off, and nothing here starts it"
    gone "$BED/attic/counted"
    never_woken "the job"
    # Caretaker hears of that run too, as of one that ended well.
    put "$BED/attic/.oma/bin/caretaker" <<'END'
#!/bin/sh
echo "$2 $3" >> "$BED/heard"
shift 4
"$@"
echo "ended $?" >> "$BED/heard"
END
    chmod +x "$BED/attic/.oma/bin/caretaker"
    rm -f "$BED/heard"
    run_the_job
    is "$(cat "$BED/heard")" "tape-count 1d
ended 0" "what Caretaker hears"
    rm "$BED/attic/.oma/bin/caretaker"
    orbstack_on running
    run_the_job
    [ $system = macos ] || has "counted 2"
    is "$(cat "$BED/attic/counted")" "it's 5%
\$HOME <&" "the words"
    rm "$BED/attic/counted"
    counts_at 06:00 'sh "$PLUGIN/count.sh" "it'"'"'s 5%" "\$HOME <&"'
    orbstack_off
    dock up Attic
    same "$plain" "$(cat "$units"/tape-count.*)" "the units without the word"
    counts_at 10m 'while booth@orb TAPES=3 wick'
    outside=$PATH
    wick_in "$BED/nvm/bin"
    dock up Attic
    is "$(words_of_job | tail -n 1)" "$(cd "$BED/nvm/bin" && pwd -P)/wick" "a program outside its path"
    export PATH="$outside"
    rm -r "$BED/nvm"
    for wrong_word in '' '"booth orb"' -x; do
      counts_at 10m "while $wrong_word"
      dock up Attic
      has "broken   tape-count: the job tape-count cannot run while \"$(echo "$wrong_word" | tr -d '"')\" does. To mend it: in the script of tape-count write behind while what you type after ssh, as booth@orb"
    done
    counts_at 10m 'while booth@orb'
    dock up Attic
    has "broken   tape-count: the job tape-count has nothing to start"
    swap Computers/Attic.json '"tape-count": {}' ''
    dock up Attic
    has "tape-count: gone"
    gone "$BED/attic/.oma/loading-dock/data/tape-count"
  done
}

docker_of_orbstack_is_not_asked_while_it_is_off() { # case
  only_awake macos
  on_desk '"docker": {}'
  orbstack
  mkdir -p "$BED/desk/.orbstack/bin"
  printf '#!/bin/sh\necho "docker $*" >> "$BED/calls"\n' > "$BED/desk/.orbstack/bin/docker"
  chmod +x "$BED/desk/.orbstack/bin/docker"
  ln -s "$BED/desk/.orbstack/bin/docker" "$BED/tools/docker"
  dock up Desk
  has "waits    docker: OrbStack is off on Desk, and Docker with it. Nothing here starts it. Open OrbStack there when you need Docker"
  is "$(grep -c docker "$BED/calls")" 0 "the calls of docker"
  orbstack_on running
  dock check Desk
  has "works    docker"
  # Another docker is asked as before.
  orbstack_off
  rm "$BED/tools/docker"
  cp "$BED/desk/.orbstack/bin/docker" "$BED/tools/docker"
  dock check Desk
  has "works    docker"
  mkdir -p "$BED/desk/.docker"
  echo '{ "currentContext": "orbstack" }' > "$BED/desk/.docker/config.json"
  dock check Desk
  has "waits    docker: OrbStack is off on Desk"
}
