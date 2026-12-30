. "$PLUGIN/linux.sh"
unit=dev.oma.mail-room
unit_file=$HOME/Library/LaunchAgents/$unit.plist
unit_word=PLIST
knows_orb=yes

on_host() {
  waits "A Mac can only be the computer where you sit, for Mail Room. Take mail-room off the card of $COMPUTER"
  return 1
}
