# --- virtual machines of this computer ---------------------------------------------------------------------------------

# booth@orb is a machine of OrbStack on Desk, as its settings of ssh have it. "processes" has what runs on Desk, "machines" what
# orbctl list says, and "calls" each call of ssh that connects, of orbctl and of docker. Whatever would start OrbStack or a machine
# there writes "woke".
orbstack() {
  helper='/Applications/OrbStack.app/Contents/Frameworks/OrbStack Helper.app/Contents/MacOS/OrbStack Helper'
  export helper
  mv "$BED/tools/ssh" "$BED/tools/ssh-there"
  sed "s|HELPER|$helper|" > "$BED/ssh-config" <<'END'
Host orb
  HostName 127.0.0.1
  Port 32222
  User default
  ProxyCommand 'HELPER' ssh-proxy-fdpass 501
  ProxyUseFdpass yes
Host boothalias
  HostName orb
  User booth
  ProxyCommand 'HELPER' ssh-proxy-fdpass 501
Host by-port
  HostName 127.0.0.1
  Port 32222
  User booth
Host jumps
  ProxyJump booth@orb,attic
Host jumps-by-port
  ProxyJump booth@127.0.0.1:32222
Host jumps-as-somebody
  ProxyJump marta@booth@orb:22
Host by-ssh
  ProxyCommand ssh -W %h:%p booth@orb
Host by-alias
  ProxyCommand exec /usr/bin/ssh -qW [%h]:%p "boothalias" 2>/dev/null
Host by-login
  ProxyCommand ssh -l booth orb nc %h %p
Host by-orb
  ProxyCommand orb -m booth nc %h %p
Host by-orbctl
  ProxyCommand /usr/local/bin/orbctl run nc %h %p
Host by-shell
  ProxyCommand sh -c 'ssh booth@orb nc %h %p; true'
Host by-port-and-nc
  HostName 127.0.0.1
  Port 32222
  ProxyCommand nc %h %p
Host by-a-key
  ProxyCommand ssh -i $HOME/.ssh/k -W %h:%p boothalias
Host by-stdin
  ProxyCommand ssh boothalias nc %h %p </dev/stdin
Host by-quotes
  ProxyCommand sh -c 'ssh boothalias nc %h %p'
Host by-env
  ProxyCommand env LC_ALL=C timeout 9 ssh boothalias nc %h %p
Host by-either
  ProxyCommand nc %h %p || touch "$BED/ran" $(touch "$BED/ran") || /usr/bin/ssh -W %h:%p boothalias
Host alias
  HostName tapes
  ProxyJump booth%n
Host tapes
  HostName alias
  ProxyJump booth%h
Host round-*
  ProxyCommand sh -c 'ssh round-a round-b round-c nc %h %p'
Host othermac-by-env
  HostName 127.0.0.1
  ProxyCommand env LC_ALL=C ssh othermac nc %h %p
Host othermac-booth
  HostName 127.0.0.1
  Port 32222
  User booth
  ProxyJump othermac
Host othermac-by-ssh
  HostName 127.0.0.1
  Port 32222
  ProxyCommand ssh -W %h:%p othermac
Host attic-first
  ProxyJump attic,booth@orb
Host by-nc
  ProxyCommand nc -x orbit.example.com:1080 %h %p 2>/dev/null
END
  cat > "$BED/tools/ssh" <<'END'
#!/bin/sh
# "ssh -G" is the real one, with the settings of the bed. It connects to nothing. All else is invented.
[ "$1" != -G ] || exec /usr/bin/ssh -F "$BED/ssh-config" "$@"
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
  has "Attic
  broken   it is always on, and it does not answer"
  has "Not reached: Attic: it does not answer over ssh"
  has "Passed over: Booth is off"
  never_woken check
}

look_at_machines() { said=$(. "$here/programs/machines.sh"; HOME=$BED/desk; for word; do printf '%s ' "$(machine "$word")"; done); }

a_word_of_ssh_leads_into_a_machine_also_through_others() { # case
  orbstack
  leads="booth@orb marta@booth@orb orb boothalias by-port ssh://booth@127.0.0.1:32222 jumps jumps-by-port jumps-as-somebody by-ssh by-alias by-login by-orb alias tapes"
  unnamed="by-orbctl by-shell by-port-and-nc by-a-key by-stdin by-quotes by-env by-either"
  others="attic othermac-booth othermac-by-ssh attic-first by-nc othermac-by-env round-a"
  for word in $leads $unnamed; do look_at_machines $word; is "$said" "off " "$word with OrbStack off"; done
  for word in $others; do look_at_machines $word; is "$said" "elsewhere " "$word with OrbStack off"; done
  never_woken look
  orbstack_on running
  # The usual machine is another one, and it does not run: nothing but "orb" alone goes by it.
  echo 'shed stopped' >> "$BED/machines"
  sed 's/echo booth/echo shed/' "$BED/tools/orbctl" > "$BED/swapped" && cat "$BED/swapped" > "$BED/tools/orbctl"
  for word in $leads; do
    look_at_machines $word
    [ $word != orb ] || { is "$said" "off " "the usual machine"; continue; }
    is "$said" "on " "$word with OrbStack on"
  done
  for word in $unnamed cellar@orb; do look_at_machines $word; is "$said" "unclear " "$word with OrbStack on"; done
  for word in $others; do look_at_machines $word; is "$said" "elsewhere " "$word with OrbStack on"; done
  is "$(grep -c -v '^orbctl' "$BED/calls")" 0 "what was asked beside orbctl"
  gone "$BED/ran"
}

# A gate that the person wrote themselves above the settings of OrbStack: it asks a look of their own, and ends each ssh while the
# machine is off. ssh itself runs that look, also for -G.
a_gate_of_the_person_in_their_ssh_settings_hides_no_machine() { # case
  orbstack
  put "$BED/their-look" <<'END'
#!/bin/sh
echo "$1" >> "$BED/their-calls"
grep -q ' vmgr' "$BED/processes" && ! grep -q '^71 vim' "$BED/processes" && grep -q "^${1##*@} *running" "$BED/machines"
END
  chmod +x "$BED/their-look"
  {
    printf 'Match originalhost orb !exec "%s %%r"\n' "$BED/their-look"
    printf "  ProxyCommand /bin/sh -c 'echo \"OrbStack or the machine is off, and nothing here starts it\" >&2; exit 1'\n"
    cat "$BED/ssh-config"
  } > "$BED/gated" && mv "$BED/gated" "$BED/ssh-config"
  look_at_machines me@Booth@orb
  is "$said" "off " "the machine with OrbStack off"
  never_woken "a look behind a gate"
  is "$(sort -u "$BED/their-calls")" me@Booth "what their look was asked"
  orbstack_on running
  look_at_machines me@Booth@orb
  is "$said" "unclear " "a machine that OrbStack does not name"
  echo 'Booth running' >> "$BED/machines"
  look_at_machines me@Booth@orb
  is "$said" "on " "the machine with OrbStack on"
  is "$(. "$here/programs/machines.sh"; HOME=$BED/desk _leads_to 1 -- me@Booth@orb)" "in orbstack Booth" "the name out of the user"
  is "$(grep -c -v '^orbctl' "$BED/calls")" 0 "what was asked beside orbctl"
}

an_orbctl_that_hangs_is_ended_and_no_sleep_stays() { # case
  orbstack
  orbstack_on running
  cat > "$BED/tools/sleep" <<'END'
#!/bin/sh
echo $$ >> "$BED/naps"
echo "$1" > "$BED/patience"
[ ! -f "$BED/short" ] || exec /bin/sleep 1
exec /bin/sleep "$1"
END
  rounds=0
  while [ $rounds -lt 40 ]; do
    look_at_machines booth@orb
    is "$said" "on " "the machine"
    rounds=$((rounds + 1))
  done
  while read -r nap; do ! kill -0 "$nap" 2>/dev/null || wrong "a sleep stayed behind"; done < "$BED/naps"
  : > "$BED/short"
  # It does not listen to TERM, and its child keeps what it writes to open.
  cat > "$BED/tools/orbctl" <<'END'
#!/bin/sh
trap '' TERM
echo $$ > "$BED/hangs"
/bin/sleep 30 &
echo $! > "$BED/child"
while :; do /bin/sleep 1; done
END
  begun=$(date +%s)
  look_at_machines booth@orb
  is "$said" "unclear " "one that hangs"
  [ $(($(date +%s) - begun)) -lt 15 ] || wrong "it waited for the child"
  ! kill -0 "$(cat "$BED/hangs")" 2>/dev/null || wrong "orbctl still runs"
  is "$(cat "$BED/patience")" 20 "the seconds that orbctl has"
  kill "$(cat "$BED/child")"
  # Concierge and Mail Room end the look after 10 seconds, and "ssh orb" asks twice.
  ! (. "$here/programs/machines.sh"; HOME=$BED/desk; _is_there booth@orb) || wrong "one that hangs counts as there"
  is "$(cat "$BED/patience")" 4 "the seconds that orbctl has for another program"
  kill "$(cat "$BED/child")"
  is "$(ls -A "$BED/tmp")" "" "what is left in the temporary folder"
}

# The look of the day is over, or one would run behind the test. Each "up" has it begin anew.
look_now() {
  mkdir -p "$BED/desk/.oma/loading-dock/cache"
  date +%Y-%m-%d > "$BED/desk/.oma/loading-dock/cache/look.day"
  said=$(HOME=$BED/desk sh "$here/programs/look" claude)
}

a_conversation_hears_which_machine_missed_an_up_once_it_runs() { # case
  booth_in_orbstack
  typed plan
  gone "$BED/desk/.oma/loading-dock/missed"
  typed up
  has "It lacks this up, and a conversation that begins here once it runs is told so"
  there "$BED/desk/.oma/loading-dock/missed/Booth"
  : > "$BED/calls"
  look_now
  is "$said" "" "what a conversation hears while it is off"
  never_woken look
  orbstack_on running
  look_now
  is "$said" "Loading Dock passed over a computer that was off, and it runs again:
- Booth lacks the up of $(date +%Y-%m-%d)
The person asked for this already. Catch up with the skill look-after: plan that computer, then up. Only a line with * needs their yes first. Where another agent looks after the computers, tell that one instead." "what it hears once it runs"
  dock up Booth
  has "Reached: Booth"
  gone "$BED/desk/.oma/loading-dock/missed"
  look_now
  is "$said" "" "what it hears after the up"
  # A card that is gone leaves no note behind.
  orbstack_off
  typed up
  there "$BED/desk/.oma/loading-dock/missed/Booth"
  rm -r Clients
  dock up
  gone "$BED/desk/.oma/loading-dock/missed"
}


a_look_that_is_cut_leaves_no_orbctl_behind() { # case
  orbstack
  orbstack_on running
  mkfifo "$BED/hangs"
  cat > "$BED/tools/orbctl" <<'END'
#!/bin/sh
trap '' TERM
echo $$ > "$BED/hangs"
exec /bin/sleep 60
END
  # INT is not in it: a shell has what it starts behind itself pass over that one.
  for signal in TERM HUP; do
    sh -c '. "$0"; _ask_orbctl list' "$here/programs/machines.sh" &
    read -r hangs < "$BED/hangs"
    # The part that waits for orbctl, so the parent of its parent.
    looks=$(/bin/ps -A -o pid= -o ppid= | awk -v one="$hangs" '{ above[$1] = $2 } END { print above[above[one]] }')
    kill -$signal "$looks"
    wait $! 2>/dev/null
    ! kill -0 "$hangs" 2>/dev/null || wrong "orbctl still runs after $signal"
    is "$(ls -A "$BED/tmp")" "" "what is left in the temporary folder after $signal"
  done
}

a_note_of_a_missed_up_goes_when_it_is_not_true_any_more() { # case
  booth_in_orbstack
  saved "$BED/desk/fleet" first
  note=$BED/desk/.oma/loading-dock/missed/Booth
  orbstack_on running
  dock up Booth
  echo '# more' >> Plugins/tape-names/linux.sh
  saved "$BED/desk/fleet" second
  orbstack_off
  typed up
  there "$note"
  # It runs again, and stands at an older commit.
  orbstack_on running
  typed check
  there "$note"
  # Somebody types "up" on Booth itself, out of a copy there.
  cp -Rp "$BED/desk/fleet" "$BED/booth/fleet"
  mkdir -p "$BED/booth/.oma/loading-dock/config"
  echo Booth > "$BED/booth/.oma/loading-dock/config/name"
  (cd "$BED/booth/fleet" && HOME=$BED/booth sh "$here/programs/loading-dock" plan Booth && HOME=$BED/booth sh "$here/programs/loading-dock" up Booth) > "$BED/over-there" 2>&1 </dev/null
  there "$note"
  typed check
  gone "$note"

  # An "up" in another repository leaves the note alone, also with a card of the same name.
  orbstack_off
  typed up
  orbstack_on running
  mkdir -p "$BED/desk/second/Computers"
  echo '{ "computer": 1, "name": "Desk", "system": "linux", "sets": [] }' > "$BED/desk/second/Computers/Desk.json"
  saved "$BED/desk/second" first
  in_copy "$BED/desk/second" typed up Loft
  there "$note"
  look_now
  has "- Booth lacks the up of"

  # Renamed, it is not told of, and the next "up" in its own repository takes the note away.
  mv "Clients/Tallow Street Radio/Computers/Booth.json" "Clients/Tallow Street Radio/Computers/Kiosk.json"
  look_now
  is "$said" "" "what is heard of a card that is gone"
  typed up Desk
  gone "$note"
}

an_older_copy_takes_no_note_of_a_newer_up_away() { # case
  booth_in_orbstack
  saved "$BED/desk/fleet" first
  note=$BED/desk/.oma/loading-dock/missed/Booth
  orbstack_on running
  dock up Booth
  git worktree add -q -b old "$BED/desk/old" 2>/dev/null
  echo '# more' >> Plugins/tape-names/linux.sh
  saved "$BED/desk/fleet" second
  orbstack_off
  typed up
  there "$note"
  # It misses one from the older copy too, and the newer one still counts.
  in_copy "$BED/desk/old" typed up Booth
  is "$(sed -n 4p "$note")" "$(git rev-parse HEAD)" "the commit in the note"
  orbstack_on running
  for verb in plan check up; do
    in_copy "$BED/desk/old" typed $verb Booth
    is "$ended" 0 "the end of $verb"
    there "$note"
  done
  dock up Booth
  gone "$note"
  # The history is written anew, so the commit of the note never comes.
  orbstack_off
  typed up
  git -c user.name=Marta -c user.email=marta@example.org commit -q --amend -m again
  orbstack_on running
  rm "$BED/booth/.oma/loading-dock/config/commit"
  dock up Booth
  gone "$note"
}

two_conversations_that_catch_up_at_once_do_no_harm() { # case
  booth_in_orbstack
  typed up
  orbstack_on running
  look_now
  has "- Booth lacks the up of"
  look_now
  has "- Booth lacks the up of"
  typed plan Booth
  typed plan Booth
  typed up Booth
  is "$ended" 0 "the first up"
  before=$(all_of booth)
  typed up Booth
  is "$ended" 0 "the second up"
  has "works    mixer, tape-names"
  hasnt "tape-names: "
  same "$before" "$(all_of booth)" "the second up changed something"
  gone "$BED/desk/.oma/loading-dock/missed"
  # At the very same time.
  orbstack_off
  typed up
  orbstack_on running
  typed plan Booth
  for one in 1 2 3 4; do (typed up Booth; printf '%s\n' "$said" > "$BED/up-$one") & done
  wait
  is "$(cat "$BED"/up-* | grep -c -e '^Reached: Booth' -e 'an "up" is still at work there')" 4 "those that did it or were told to wait"
  same "$before" "$(all_of booth)" "what stands there after all of them"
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
  # The context wins over whose docker it is.
  echo '{ "currentContext": "desktop-linux" }' > "$BED/desk/.docker/config.json"
  ln -sf "$BED/desk/.orbstack/bin/docker" "$BED/tools/docker"
  dock check Desk
  has "works    docker"
  # docker goes by DOCKER_HOST before DOCKER_CONTEXT, and by that before its config.
  docker_is() { said=$(. "$here/programs/machines.sh"; HOME=$BED/desk; export "$@"; docker_machine); }
  docker_is DOCKER_CONTEXT=orbstack
  is "$said" off "the context of the environment"
  docker_is DOCKER_CONTEXT=default
  is "$said" off "no context, with the docker of OrbStack"
  docker_is DOCKER_CONTEXT=orbstack DOCKER_HOST=tcp://attic.example.com:2375
  is "$said" elsewhere "a host and a context"
  docker_is DOCKER_CONTEXT=desktop-linux "DOCKER_HOST=unix://$BED/desk/.orbstack/run/docker.sock"
  is "$said" off "the host of OrbStack and another context"
}

a_script_from_before_starts_no_orbstack_by_docker() { # case
  only_awake macos
  on_desk '"dock-watch": {}'
  orbstack
  echo '{ "plugin": 1, "what": "Asks docker as an older script does" }' | put Plugins/dock-watch/plugin.json
  echo 'check() { if ! have docker; then waits "there is no docker"; elif ! docker info >/dev/null 2>&1; then waits "docker does not answer"; fi; }' > Plugins/dock-watch/mac.sh
  dock up Desk
  has "waits    dock-watch: there is no docker"
  mkdir -p "$BED/desk/.orbstack/bin"
  printf '#!/bin/sh\necho "docker $*" >> "$BED/calls"\n' > "$BED/desk/.orbstack/bin/docker"
  chmod +x "$BED/desk/.orbstack/bin/docker"
  ln -s "$BED/desk/.orbstack/bin/docker" "$BED/tools/docker"
  dock check Desk
  has "waits    dock-watch: docker does not answer"
  is "$(grep -c docker "$BED/calls")" 0 "the calls of docker while OrbStack is off"
  orbstack_on running
  dock check Desk
  has "works    dock-watch"
  is "$(grep -c 'docker info' "$BED/calls")" 1 "the calls of docker while it runs"
  # A docker that has nothing to do with OrbStack keeps its path.
  rm "$BED/tools/docker"
  cp "$BED/desk/.orbstack/bin/docker" "$BED/tools/docker"
  echo 'check() { waits "docker lies at $(command -v docker)"; }' > Plugins/dock-watch/mac.sh
  dock up Desk
  has "docker lies at $BED/tools/docker"
}
