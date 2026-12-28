check() {
  # /usr/bin/git is there on every Mac. Without these tools it only opens a window.
  xcode-select -p >/dev/null 2>&1 || waits "Type on $COMPUTER: xcode-select --install. Then click Install in the window that opens"
}
