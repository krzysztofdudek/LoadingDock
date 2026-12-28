. "$PLUGIN/linux.sh"

# Only at the screen: over ssh the keychain always looks closed. SecKeychainGetStatus opens no window, and the first
# bit of what it gives says that the keychain is open.
keychain_closed() {
  [ "$(launchctl managername 2>/dev/null)" = Aqua ] || return 1
  [ "$(osascript -l JavaScript -e 'ObjC.import("Security"); var s = Ref(); $.SecKeychainGetStatus($(), s) == 0 && (s[0] & 1) == 0 ? "closed" : "open"' 2>/dev/null)" = closed ]
}

check() {
  have claude || { broken "Claude Code is gone" "loading-dock up $COMPUTER"; return; }
  if keychain_closed; then
    waits "On $COMPUTER the keychain is locked, so Claude Code finds no sign-in. Type in a terminal at its screen: security unlock-keychain"
  else
    signed_in
  fi
}
