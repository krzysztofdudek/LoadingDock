check() {
  in_network || waits "On $COMPUTER install the app from https://tailscale.com/download, open it and sign in"
}
