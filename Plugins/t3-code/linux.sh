up() {
  have t3 || installer sh https://t3.codes/install.sh
  case $(t3 service status </dev/null 2>&1) in
    *"not installed"*)
      t3 service install </dev/null > "$CACHE/service.txt" 2>&1 || { cat "$CACHE/service.txt"; return 1; }
      did "started T3 as a service" ;;
  esac
}

check() {
  if ! have t3; then broken "T3 is gone" "loading-dock up $COMPUTER"
  elif ! systemctl --user is-active -q t3code; then broken "the service of T3 does not run" "t3 service restart, and then t3 doctor"
  fi
}

off() {
  undo
  brought || return 0
  ! have t3 || t3 uninstall --yes </dev/null
  did "deleted the program. Its projects and threads stay in ~/.t3"
}
