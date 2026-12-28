_power=org.gnome.settings-daemon.plugins.power
_idle=sleep-inactive-ac-type
_lid=${AWAKE_ROOT:-}/etc/systemd/logind.conf.d/zz-awake.conf

# GNOME suspends an idle computer by itself. This setting is the person's own, so no administrator is needed.
up() {
  now=$(gsettings get $_power $_idle 2>/dev/null) || return 0
  [ "$now" != "'nothing'" ] || return 0
  [ ! -f "$CONFIG/idle" ] || [ "$now" = "$(cat "$CONFIG/idle")" ] || return 0
  act "GNOME no longer suspends on the charger" stay_awake
}

stay_awake() {
  echo "$now" > "$CONFIG/idle"
  gsettings set $_power $_idle "'nothing'"
  did "told GNOME not to suspend on the charger"
}

check() {
  if now=$(gsettings get $_power $_idle 2>/dev/null) && [ "$now" != "'nothing'" ]; then
    waits "GNOME on $COMPUTER suspends on the charger again. In its Settings, under Power, turn automatic suspend off for plugged in"
  fi
  case $(hostnamectl chassis 2>/dev/null) in laptop | convertible | tablet) ;; *) return 0 ;; esac
  power=$(logind HandleLidSwitchExternalPower)
  [ "$power" != ignore ] || return 0
  [ -n "$power" ] || [ "$(logind HandleLidSwitch)" != ignore ] || return 0
  waits "Type on $COMPUTER: sudo sh -c 'mkdir -p /etc/systemd/logind.conf.d && printf \"[Login]\\nHandleLidSwitchExternalPower=ignore\\n\" > /etc/systemd/logind.conf.d/zz-awake.conf && systemctl kill -s HUP systemd-logind'"
}

# What logind goes by now, whichever file said it.
logind() {
  busctl get-property org.freedesktop.login1 /org/freedesktop/login1 org.freedesktop.login1.Manager "$1" 2>/dev/null |
    cut -d '"' -f 2
}

off() {
  if [ -f "$CONFIG/idle" ] && [ "$(gsettings get $_power $_idle 2>/dev/null)" = "'nothing'" ]; then
    gsettings set $_power $_idle "$(cat "$CONFIG/idle")"
    did "gave GNOME its suspend on the charger back"
  fi
  [ ! -f "$_lid" ] ||
    did "a closed laptop still stays awake on its charger. To undo that, type on $COMPUTER: sudo sh -c 'rm /etc/systemd/logind.conf.d/zz-awake.conf && systemctl kill -s HUP systemd-logind'"
  undo
}
