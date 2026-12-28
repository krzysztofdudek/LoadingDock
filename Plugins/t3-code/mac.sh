. "$PLUGIN/common.sh"

up() { t3_settings; }

check() {
  if [ ! -d "/Applications/T3 Code.app" ] && [ ! -d "$HOME/Applications/T3 Code.app" ]; then
    waits "On $COMPUTER install the app T3 Code from https://t3.codes, and open it"
  else
    t3_look
  fi
}

off() {
  undo
  no_stub
}
