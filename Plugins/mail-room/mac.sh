. "$PLUGIN/linux.sh"

on_host() {
  waits "A Mac can only be the computer where you sit, for Mail Room. Take mail-room off the card of $COMPUTER"
  return 1
}
