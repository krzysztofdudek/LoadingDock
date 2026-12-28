# Front Desk keeps its settings in ~/.config/front-desk, and not yet in ~/.oma. So a link stands there.
old=$HOME/.config/front-desk

up() {
  if [ ! -e "$old" ] && [ ! -L "$old" ]; then
    mkdir -p "$HOME/.config"
    ln -s "$CONFIG" "$old"
  elif [ "$(readlink "$old")" != "$CONFIG" ]; then
    waits "On $COMPUTER ~/.config/front-desk is there already, from a Front Desk that Loading Dock did not set up. Ask whether it stays or goes"
    return 1
  fi
  fetch https://github.com/krzysztofdudek/FrontDesk "$version"
  launcher front-desk node "$PROGRAM/src/programs/front-desk.ts"
  front-desk setup --desk "$page" --name "$COMPUTER" --area "$AREA" >/dev/null
  if [ "$COMPUTER" = "$desk_on" ]; then desk; else service front-desk node "$PROGRAM/src/programs/service.ts"; fi
  agent_plugin front-desk
}

desk() {
  rm -rf "$CACHE/desk"
  set --
  while IFS= read -r one; do [ -z "$one" ] || set -- "$@" --computer "$one"; done <<END
$computers
END
  front-desk setup "$CACHE/desk" --person "$person" --port "${page##*:}" "$@" >/dev/null
  lay "$CACHE/desk/desk.json" "$DATA/desk.json"
  service front-desk node "$PROGRAM/src/programs/service.ts" "$DATA"
  # It runs a moment before it answers.
  tries=0
  until curl -fs -o /dev/null "http://127.0.0.1:${page##*:}" || [ $tries = 15 ]; do sleep 1; tries=$((tries + 1)); done
  case $page in https:*) door "${page##*:}" "http://127.0.0.1:${page##*:}" ;; esac
}

check() {
  said=$(front-desk status 2>&1)
  ended=$?
  case $said in
    *"does not know this computer"*)
      key=$(printf '%s\n' "$said" | sed -n 's/^The key of this computer.*: //p')
      broken "the desk does not know $COMPUTER" "write \"$COMPUTER=$key@$AREA\" on the card of $desk_on, in the list computers of front-desk. Then loading-dock up $desk_on"
      return ;;
    *"No key of a person counts here"*)
      waits "Type ~/.oma/bin/front-desk trust on $COMPUTER, with --person \"$person\" and the 20 digits that $page shows under More, Your keys. The first time, ~/.oma/bin/front-desk first-key on $desk_on lets your phone in" ;;
  esac
  [ $ended = 0 ] || broken "$(printf '%s\n' "$said" | sed -e '/^The key of this/d' -e '/: questions go to/d' | head -1)" "front-desk status on $COMPUTER says more"
}

off() {
  undo
  [ "$(readlink "$old")" != "$CONFIG" ] || rm "$old"
}
