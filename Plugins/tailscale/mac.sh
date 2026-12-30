. "$PLUGIN/linux.sh"
app=/Applications/Tailscale.app/Contents/MacOS/Tailscale

ask_tailscale() { if have tailscale; then tailscale "$@"; else "$app" "$@"; fi; }

up() {
  # The app brings its command along, and does not put it on the PATH.
  if [ -x "$app" ] && ! taken tailscale; then launcher tailscale "$app"; fi
  address_command
}

check() {
  if ! in_network; then
    waits "On $COMPUTER install the app from https://tailscale.com/download, open it and sign in"
  else
    ahead "or sign out and in again in the app"
  fi
}
