# lid.sh on|off       typed once with sudo: brings the program for a closed Mac laptop, or takes it away
# lid.sh run|guard    what launchd starts as root, out of the copy that "on" made
#
# Only "pmset disablesleep" keeps a closed Mac awake. It holds on battery too and outlives a restart, so the program
# sets it on the charger alone, and a second job takes it back when the program says nothing any more.

# Empty on a real Mac. The tests put their throwaway folder here, and sudo does not hand it on.
top=${AWAKE_ROOT:-}
# Only root can write into these folders and those above them, so what root runs there is nobody else's.
home="$top/Library/Application Support/loading-dock/awake"
jobs=$top/Library/LaunchDaemons
log=$top/Library/Logs/awake.log
# /var/run is empty after a restart.
beat=$top/var/run/awake.beat
hot=0 cool=0 warm= dark= alone=0

domain() { ioreg -r -k AppleClamshellState -d 1 | sed -n "s/.*\"$1\" = //p" | head -1; }
on_charger() { pmset -g batt | head -1 | grep -q 'AC Power'; }
lid_closed() { [ "$(domain AppleClamshellState)" = Yes ]; }
screen() { ioreg -rc DCPAVServiceProxy -d 1 | grep -q '"Location" = "External"'; }
# Closed, with no other screen that somebody could be working at.
closed_alone() { lid_closed && { [ "$(domain AppleClamshellCausesSleep)" = Yes ] || ! screen; }; }
held() { [ "$(domain SleepDisabled)" = Yes ]; }
say() { echo "$(date '+%Y-%m-%d %H:%M:%S') $*"; }

# The first scale says 2 also in ordinary work of a laptop without a fan, so there the second one is asked too.
serious() {
  case $(notifyutil -g com.apple.system.thermalpressurelevel | awk '{ print $2 }') in
    3 | 4) return 0 ;;
    2) case $(osascript -l JavaScript -e 'ObjC.import("Foundation"); $.NSProcessInfo.processInfo.thermalState' 2>/dev/null) in
      2 | 3) return 0 ;;
    esac ;;
  esac
  return 1
}

# Lets the Mac sleep again. A lid that was closed before does not send it to sleep by itself.
release() {
  pmset -a disablesleep 0
  say "normal sleep"
  sleep 2
  ! closed_alone || pmset sleepnow
}

# One look, every five seconds.
step() {
  touch "$beat"
  if serious; then hot=$((hot + 1)) cool=0; else hot=0 cool=$((cool + 1)); fi
  # Once too hot, it stays let go until the lid opens or it has been cool for ten minutes.
  if [ $hot -ge 2 ] && closed_alone; then warm=yes
  elif [ $cool -ge 120 ] || ! lid_closed; then warm=
  fi
  if [ -z "$warm" ] && on_charger; then
    held || { pmset -a disablesleep 1; say awake; }
    # Two looks in a row, because a screen can be gone for a moment.
    if closed_alone; then
      alone=$((alone + 1))
      if [ $alone -ge 2 ] && [ -z "$dark" ]; then pmset displaysleepnow; dark=yes; fi
    else
      alone=0
      lid_closed || dark=
    fi
  else
    alone=0 dark=
    ! held || release
  fi
}

# Also at a shutdown, so a Mac on its charger is not sent to sleep here: that could hold the shutdown up.
stop() {
  pmset -a disablesleep 0
  say stopped
  if ! on_charger && lid_closed; then pmset sleepnow; fi
  exit 0
}

run() {
  trap stop TERM INT HUP
  while :; do
    step
    sleep 5 &
    wait $!
  done
}

guard() {
  [ -z "$(find "$beat" -mmin -2 2>/dev/null)" ] || return 0
  ! held || release
}

# job <name> <word for this script> <how launchd runs it>
job() {
  cat > "$jobs/$1.plist" <<END
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
<key>Label</key><string>$1</string>
<key>ProgramArguments</key><array><string>/bin/sh</string><string>$home/awake</string><string>$2</string></array>
<key>StandardOutPath</key><string>$log</string>
<key>StandardErrorPath</key><string>$log</string>
$3
</dict></plist>
END
  chmod 644 "$jobs/$1.plist"
  launchctl bootstrap system "$jobs/$1.plist"
}

# The guard goes first, so that it does not act while the program ends.
unload() {
  for one in awake-guard awake; do
    launchctl bootout "system/$one" 2>/dev/null || :
    tries=0
    while launchctl print "system/$one" >/dev/null 2>&1 && [ $tries -lt 15 ]; do
      sleep 1
      tries=$((tries + 1))
    done
  done
}

on() {
  set -e
  umask 022
  mkdir -p "$home" "$jobs" "${log%/*}" "${beat%/*}"
  chmod 755 "${home%/*}" "$home"
  # What stood there before the first time, for "off".
  [ -f "$home/before" ] || { if held; then echo 1; else echo 0; fi > "$home/before"; }
  unload
  rm -f "$home/awake"
  cp "$1" "$home/awake"
  chmod 755 "$home/awake"
  job awake run '<key>RunAtLoad</key><true/><key>KeepAlive</key><true/><key>ThrottleInterval</key><integer>10</integer>'
  job awake-guard guard '<key>StartInterval</key><integer>60</integer>'
  echo "The Mac now stays awake on its charger, lid closed. Do not put it into a bag while it is plugged in."
}

off() {
  unload
  before=$(cat "$home/before" 2>/dev/null || echo 0)
  pmset -a disablesleep "$before"
  rm -f "$jobs/awake.plist" "$jobs/awake-guard.plist" "$beat" "$log" "$home/awake" "$home/before"
  rmdir "$home" "${home%/*}" 2>/dev/null || :
  echo "The program for the closed lid is gone."
  [ "$before" != 1 ] || echo "This Mac never slept before it came, and does not now, also on battery. To let it sleep, type: sudo pmset -a disablesleep 0"
}

case ${1:-} in
  on) on "$0" ;;
  off | run | guard) "$1" ;;
esac
