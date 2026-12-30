# --- jobs -------------------------------------------------------------------------------------------------------------

# tape-count is set to run at six on Attic, by a plugin that looks.
counted_tapes() { # system
  tapes
  swap Computers/Attic.json '"tape-names": {}' '"tape-count": {}'
  [ "${1:-linux}" = linux ] || swap Computers/Attic.json linux macos
  echo '{ "plugin": 1, "looks": true, "what": "Counts the tapes" }' | put Plugins/tape-count/plugin.json
  counts_at 06:00 'sh "$PLUGIN/count.sh" "it'"'"'s 5%" "\$HOME <&"'
  echo '. "$PLUGIN/linux.sh"' > Plugins/tape-count/mac.sh
  echo 'printf "%s\n" "$@" > "$HOME/counted"; echo "counted $#"; [ ! -f "$HOME/no-tapes" ]' > Plugins/tape-count/count.sh
  units=$BED/attic/.config/systemd/user
  [ "${1:-linux}" = linux ] || units=$BED/attic/Library/LaunchAgents
  set_now=$BED/attic/.tools/running/tape-count
  [ "${1:-linux}" != linux ] || set_now=$set_now.timer
}

counts_at() { echo "up() { job tape-count $1 $2; }" > Plugins/tape-count/linux.sh; }

# The words of the unit that was laid, one a line, as systemd or launchd reads them.
words_of_job() {
  if [ -f "$units/tape-count.plist" ]; then
    sed -n 's/.*<array>\(.*\)<\/array>.*/\1/p' "$units/tape-count.plist" | sed 's/<\/string><string>/\
/g; s/^<string>//; s/<\/string>$//' | sed 's/&lt;/</g; s/&amp;/\&/g'
  else
    sed -n 's/^ExecStart=\/usr\/bin\/env "\(.*\)"$/\1/p' "$units/tape-count.service" | sed 's/" "/\
/g' | sed 's/\$\$/$/g; s/%%/%/g; s/\\\(.\)/\1/g' | sed '1s/^/\/usr\/bin\/env\
/'
  fi
}

run_the_job() {
  words_of_job > "$BED/words"
  set --
  while IFS= read -r word; do set -- "$@" "$word"; done < "$BED/words"
  said=$(HOME=$BED/attic "$@" 2>&1)
  ended=$?
}

a_job_comes_and_goes() { # system
  counted_tapes $1
  dock plan Attic
  has "new      job tape-count"
  hasnt "tape-count.timer"
  gone "$units"
  dock up Attic
  has "tape-count: set tape-count to run at 06:00"
  has "works    tape-count"
  there "$set_now"
  gone "$BED/attic/counted"
  before=$(all_of attic)
  dock up Attic
  hasnt "tape-count: "
  same "$before" "$(all_of attic)" "the second up changed something"
  # Something else of the plugin that changes is no reason to set it anew.
  still attic
  timer=$(ls -lin "$set_now")
  echo '# more' >> Plugins/tape-count/count.sh
  dock up Attic
  hasnt "set tape-count"
  is "$(ls -lin "$set_now")" "$timer" "the timer after another change"
  counts_at 2h 'sh "$PLUGIN/count.sh"'
  dock up Attic
  has "set tape-count to run every 2h"
  gone "$BED/attic/counted"
  dock check Attic
  has "works    tape-count"
  rm "$set_now"
  dock check Attic
  has "broken   tape-count: tape-count is not set to run. To mend it: loading-dock up Attic"
  dock up Attic
  has "works    tape-count"
  there "$set_now"
  swap Computers/Attic.json '"tape-count": {}' ''
  dock plan Attic
  has "* goes     tape-count"
  dock up Attic
  has "tape-count: gone"
  gone "$set_now"
  is "$(ls -A "$units")" "" "what is left of the units"
}

a_job_on_linux_comes_and_goes() { # case
  a_job_comes_and_goes linux
  is "$(find "$BED/attic/.local/share/systemd" -type f)" "" "the stamp of the timer"
}

a_job_on_a_mac_comes_and_goes() { # case
  a_job_comes_and_goes macos
}

a_job_says_its_time_as_each_system_wants_it() { # case
  counted_tapes
  dock up Attic
  has "works    tape-count"
  timer=$units/tape-count.timer
  is "$(grep -c -x -e 'OnCalendar=\*-\*-\* 06:00:00' -e Persistent=true "$timer")" 2 "a time of the day on Linux"
  # What was missed before the timer was made is not made up for.
  there "$BED/attic/.local/share/systemd/timers/stamp-tape-count.timer"
  counts_at 10m true
  dock up Attic
  is "$(grep -c -x -e OnActiveSec=10m -e OnUnitInactiveSec=10m "$timer")" 2 "a wait on Linux"
  is "$(grep -c -e OnCalendar -e Persistent "$timer")" 0 "a time of the day beside a wait"
  same "$(cat "$timer")" "$(cat "$set_now")" "the timer that is set is an old one"
  counted_tapes macos
  counts_at 08:09 true
  dock up Attic
  plist=$units/tape-count.plist
  is "$(grep -c '<key>Hour</key><integer>8</integer><key>Minute</key><integer>9</integer>' "$plist")" 1 "a time of the day on a Mac"
  is "$(grep -c -e RunAtLoad -e KeepAlive "$plist")" 0 "what would start it at once"
  counts_at 2h true
  dock up Attic
  is "$(grep -c '<key>StartInterval</key><integer>7200</integer>' "$plist")" 1 "a wait on a Mac"
  same "$(cat "$plist")" "$(cat "$set_now")" "the agent that is set is an old one"
}

a_job_with_a_wrong_time_or_name_lays_nothing() { # case
  counted_tapes
  before=$(like attic)
  for time in 24:00 6:00 06:60 0m 07m 10 10s 1d '""' '"10m 2h"'; do
    counts_at "$time" true
    dock up Attic
    has "broken   tape-count: the job tape-count cannot run at \"$(echo "$time" | tr -d '"')\". To mend it: in the script of tape-count say a time of the day, as 06:00, or how long to wait, as 10m or 2h"
    gone "$units"
  done
  counts_at 10m ''
  dock up Attic
  has "broken   tape-count: the job tape-count has nothing to start"
  for name in Tape tape.count tape_count '"tape count"' -tape; do
    echo "up() { job $name 10m true; }" > Plugins/tape-count/linux.sh
    dock up Attic
    has "broken   tape-count: a job cannot be named \"$(echo "$name" | tr -d '"')\""
    gone "$units"
  done
}

a_job_whose_last_run_failed_is_broken() { # case
  for system in linux macos; do
    counted_tapes $system
    dock up Attic
    mkdir -p "$BED/attic/.tools/failed" "$BED/attic/.tools/now"
    failed=$BED/attic/.tools/failed/tape-count
    reads="~/.oma/tape-count/cache/tape-count.log"
    [ $system = macos ] || { failed=$failed.service reads="journalctl --user -u tape-count"; }
    echo 1 > "$failed"
    dock check Attic
    has "broken   tape-count: the last run of tape-count failed. To mend it: read why on Attic: $reads"
    hasnt "is not set to run"
    if [ $system = macos ]; then
      : > "$BED/attic/.tools/now/tape-count"
      dock check Attic
      has "works    tape-count"
      rm "$BED/attic/.tools/now/tape-count"
      echo 0 > "$failed"
      dock check Attic
      has "works    tape-count"
      echo 1 > "$failed"
    fi
    # What it runs now has not failed yet.
    counts_at 10m true
    dock up Attic
    has "works    tape-count"
    swap Computers/Attic.json '"tape-count": {}' ''
    dock up Attic
    has "tape-count: gone"
  done
}

a_job_of_a_mac_waits_for_somebody_at_the_screen() { # case
  counted_tapes macos
  mkdir -p "$BED/attic/.tools"
  : > "$BED/attic/.tools/no-screen"
  dock up Attic
  has "waits    tape-count: Sign in at the screen of Attic"
  hasnt broken
  gone "$set_now"
  rm "$BED/attic/.tools/no-screen"
  dock up Attic
  has "works    tape-count"
  there "$set_now"
}

a_job_names_a_program_outside_its_path_by_the_whole_path() { # case
  for system in linux macos; do
    counted_tapes $system
    counts_at 10m 'TAPES=3 wick'
    outside=$PATH
    dock up Attic
    has "broken   tape-count: the job tape-count starts wick, which is found neither in the PATH of a service nor in that of this run"
    wick_in "$BED/nvm/bin"
    dock plan Attic
    has "again    tape-count: it has to name a program by another path now"
    dock up Attic
    has "works    tape-count"
    is "$(words_of_job | tail -n 1)" "$(cd "$BED/nvm/bin" && pwd -P)/wick" "the program"
    is "$(cat "$units"/tape-count.* | grep -c ":/usr/bin:/bin:$(cd "$BED/nvm/bin" && pwd -P)[\"<]")" 1 "the end of its PATH"
    export PATH="$outside"
    dock up Attic
    hasnt "set tape-count"
    swap Computers/Attic.json '"tape-count": {}' ''
    dock up Attic
    rm -r "$BED/nvm"
  done
}

# The same job, which somebody set by hand.
job_by_hand() { # system
  counted_tapes $1
  dock up Attic
  mkdir "$BED/by-hand"
  cp "$units"/tape-count.* "$BED/by-hand"
  loaded=$(cat "$set_now")
  swap Computers/Attic.json '"tape-count": {}' ''
  dock up Attic
  rm -f "$BED/attic/.tools/running/"*.ending
  mkdir -p "$units"
  cp "$BED/by-hand"/* "$units"
  printf '%s\n' "$loaded" > "$set_now"
  swap Computers/Attic.json 'plugins": {  }' 'plugins": { "tape-count": {} }'
}

a_job_that_stands_the_same_is_taken_over() { # case
  for system in linux macos; do
    job_by_hand $system
    still attic
    before=$(whole_of attic)
    dock plan Attic
    has "takes    tape-count: 1 thing stands here already and is the same"
    dock takes Attic
    is "$said" "$(printf 'will\tjob\ttape-count\ttape-count')" "the thing"
    same "$before" "$(whole_of attic)" "a look changed something"
    before=$(ls -lin "$set_now" "$units")
    dock up Attic
    has "works    tape-count"
    hasnt "set tape-count"
    same "$before" "$(ls -lin "$set_now" "$units")" "it was set anew"
    dock takes Attic
    is "$said" "$(printf 'did\tjob\ttape-count\ttape-count')" "what was taken"
    # What stood here goes only after a yes, also when its plugin stays.
    echo 'up() { :; }' > Plugins/tape-count/linux.sh
    typed up Attic
    has "no plan has shown what stands above with *"
    dock plan Attic
    is "$(printf '%s\n' "$said" | grep '^\*')" "* goes     job tape-count, which stood here before Loading Dock and is no longer part of tape-count" "what goes"
    typed up Attic
    gone "$set_now"
    is "$(ls -A "$units")" "" "the units after it went"
    rm -r "$BED/by-hand"
    swap Computers/Attic.json '"tape-count": {}' ''
    dock up Attic
  done
}

# Started by hand, or out of another folder of systemd: no file stands where the job would lie.
a_job_waits_for_a_service_of_its_name_that_runs() { # case
  counted_tapes linux
  mkdir -p "$BED/attic/.tools/running"
  : > "$BED/attic/.tools/running/tape-count"
  dock plan Attic
  has "other    service tape-count"
  has "it runs, and not out of ~/.config/systemd/user/tape-count.service"
  dock up Attic
  has "waits    tape-count: On Attic a service tape-count runs already, and Loading Dock did not start it. Take it off, or give this job another name"
  there "$BED/attic/.tools/running/tape-count"
  gone "$BED/attic/.config/systemd/user/tape-count.timer"
}

a_job_that_is_other_makes_way_and_comes_back() { # case
  for system in linux macos; do
    job_by_hand $system
    rm "$set_now"
    dock plan Attic
    unsigned
    has "other    job tape-count
                        it is set up the same, and is not set to run"
    hasnt "same     job"
    hasnt "new      job"
    dock up Attic
    has "waits    tape-count: On Attic the job tape-count is there already and is not set to run"
    printf '%s\n' "$loaded" > "$set_now"
    one=$units/tape-count.timer
    [ $system = linux ] || one=$units/tape-count.plist
    if [ $system = linux ]; then swap "$one" 06:00 07:00; else swap "$one" '<integer>6<' '<integer>7<'; fi
    cp "$one" "$set_now"
    before=$(cat "$units"/tape-count.*)
    dock plan Attic
    is "$(signs | wc -l | tr -d ' ')" 1 "the signs"
    typed up Attic $(signs)
    has "set tape-count to run at 06:00"
    has "works    tape-count"
    is "$(grep -c -e '06:00' -e '<integer>6<' "$set_now")" 1 "the time that is set"
    swap Computers/Attic.json '"tape-count": {}' ''
    dock plan Attic
    has "It puts back what stood there before: job tape-count"
    dock up Attic
    has "again as it was"
    same "$before" "$(cat "$units"/tape-count.*)" "the units after it went"
    same "$(cat "$one")" "$(cat "$set_now")" "what is set after it went"
    rm -r "$BED/by-hand" "$units" "$set_now"
  done
}

a_service_becomes_a_job_and_a_service_again() { # case
  for system in linux macos; do
    counted_tapes $system
    runs=$BED/attic/.tools/running/tape-count
    echo 'up() { service tape-count sh "$PLUGIN/count.sh"; }' > Plugins/tape-count/linux.sh
    dock up Attic
    there "$runs"
    counts_at 10m true
    dock up Attic
    has "stopped tape-count"
    has "works    tape-count"
    there "$set_now"
    [ $system = macos ] || gone "$runs"
    echo 'up() { service tape-count sh "$PLUGIN/count.sh"; }' > Plugins/tape-count/linux.sh
    dock up Attic
    has "took the job tape-count off"
    has "works    tape-count"
    there "$runs"
    [ $system = macos ] || { gone "$set_now"; gone "$units/tape-count.timer"; }
    dock check Attic
    has "works    tape-count"
    swap Computers/Attic.json '"tape-count": {}' ''
    dock up Attic
    has "tape-count: gone"
  done
}

cut_job() {
  export CUT=$1
  typed up Attic
  unset CUT
  [ $ended != 0 ] || : > "$all/whole-$1"
  dock up Attic
  is "$ended" 0 "the end of up after a cut at $1"
  has "works    tape-count"
  gone "$BED/attic/counted"
  same "$whole" "$(like attic)" "after a cut at $1 it is not whole"
}

before_a_job() { # system, first
  one_agent
  counted_tapes $1
  if [ "$2" = changed ]; then dock up Attic; counts_at 10m true; fi
  typed plan Attic
}

a_cut_while_a_job_is_laid() { # system, new or changed
  whole=$(BED=$BED/cut-0; before_a_job $1 $2; typed up Attic; like attic)
  moments before_a_job cut_job 4 $1 $2
}

a_cut_while_a_job_comes_is_mended_by_up() { # case
  a_cut_while_a_job_is_laid linux new
}

a_cut_while_the_time_of_a_job_changes_is_mended_by_up() { # case
  a_cut_while_a_job_is_laid linux changed
}

a_cut_while_the_time_of_a_job_changes_on_a_mac_is_mended_by_up() { # case
  a_cut_while_a_job_is_laid macos changed
}
