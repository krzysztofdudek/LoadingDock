check() {
  # --operator lets the person open and close a port later without sudo.
  if ! have tailscale; then
    waits "Type on $COMPUTER: curl -fsSL https://tailscale.com/install.sh | sh && sudo tailscale up --operator=$(id -un). Then open the link it shows, and sign in"
  elif ! in_network; then
    waits "Type on $COMPUTER: sudo tailscale up --operator=$(id -un). Then open the link it shows, and sign in"
  fi
}
