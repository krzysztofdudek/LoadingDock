check() {
  [ -d "/Applications/T3 Code.app" ] || [ -d "$HOME/Applications/T3 Code.app" ] ||
    waits "On $COMPUTER install the app T3 Code from https://t3.codes, and open it"
}
