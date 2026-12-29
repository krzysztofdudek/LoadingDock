. "$PLUGIN/linux.sh"
unit_file=$HOME/Library/LaunchAgents/front-desk.plist

main_process() { launchctl print "gui/$(id -u)/$unit" 2>/dev/null | sed -n 's/^[[:space:]]*pid = //p' | sed -n 1p; }

lost_names() {
  their_unit || return 0
  tr '\n' ' ' < "$unit_file" | sed -n '/<key>EnvironmentVariables<\/key>/{ s/.*<key>EnvironmentVariables<\/key>//; s/<\/dict>.*//; p; }' |
    tr '<' '\n' | sed -n 's/^key>//p'
  # Ours starts without the shell that reads the profile.
  ! grep -q '<string>-[a-z]*l[a-z]*</string>' "$unit_file" ||
    ! grep -qs '^[^#]*NODE_EXTRA_CA_CERTS=' "$HOME/.zprofile" || echo NODE_EXTRA_CA_CERTS
}

keep_names() {
  printf '%s' "A program that only their PATH finds, such as t3, gets a link in ~/.local/bin, and then that line can go. A certificate of your own has no such place on a Mac: leave front-desk off the card of $COMPUTER as long as the page needs it"
}

its_root() { :; }
its_folder() { PATH=$PATH:/usr/sbin lsof -a -p "$1" -d cwd -Fn 2>/dev/null | sed -n 's/^n//p' | sed -n 1p; }
its_home() {
  ps -E -ww -p "$1" -o command= 2>/dev/null | awk '
    {
      at = index($0, " HOME=")
      if (!at) next
      home = substr($0, at + 6)
      if (match(home, / [A-Za-z_][A-Za-z0-9_]*=/)) home = substr(home, 1, RSTART - 1)
      print home
      exit
    }'
}
