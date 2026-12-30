. "$PLUGIN/common.sh"

up() {
  if [ -n "$service" ]; then
    broken "the setting service is for Linux. On a Mac T3 is an app, and serves while it is open" "take service of t3-code off the card of $COMPUTER"
    return 1
  fi
  t3_settings
}

# The app is the person's own, also the one with "(Beta)" in its name. It is never installed, renewed or taken off here.
app_there() {
  # shellcheck disable=SC2165,SC2167
  for app in /Applications "$HOME/Applications"; do
    for app in "$app/T3 Code"*.app; do [ ! -d "$app" ] || return 0; done
  done
  return 1
}

check() {
  if ! app_there; then
    waits "On $COMPUTER install the app T3 Code from https://t3.codes, and open it"
  else
    t3_look
  fi
}

off() {
  one_write "$_settings" undo no_stub
}
