. "$PLUGIN/common.sh"

up() {
  installer sh https://t3.codes/install.sh t3
  # Its own program writes this unit, and it stays T3's.
  [ -e "$HOME/.config/systemd/user/t3code.service" ] || act "T3 as a service, by t3 service install" t3_service
  t3_settings
}

t3_service() {
  case $(t3_do service status 2>&1) in
    *"not installed"*)
      t3_do service install > "$CACHE/service.txt" 2>&1 || { cat "$CACHE/service.txt"; return 1; }
      did "started T3 as a service" ;;
  esac
}

check() {
  if ! have t3; then broken "T3 is gone" "loading-dock up $COMPUTER"
  elif ! systemctl --user is-active -q t3code; then broken "the service of T3 does not run" "t3 service restart, and then t3 doctor"
  else t3_look
  fi
}

off() {
  undo
  no_stub
  brought || return 0
  ! have t3 || t3_do uninstall --yes
  did "deleted the program. Its projects and threads stay in ~/.t3"
}
