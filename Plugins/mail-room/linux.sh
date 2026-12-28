up() {
  # "fetch" would clear the folder, and a Mail Room that somebody installed by hand lies there too.
  if [ -f "$PROGRAM/.mail-room" ]; then
    waits "On $COMPUTER Mail Room was installed by hand. Take it off with install/off of its repository, then loading-dock up $COMPUTER"
    return 1
  fi
  fetch https://github.com/krzysztofdudek/MailRoom "$version"
  launcher mailroom "$PROGRAM/bin/mailroom"
  launcher mailroom-open "$PROGRAM/bin/mailroom-open"
  if [ "$COMPUTER" = "$laptop" ]; then on_laptop; else on_host; fi
}

on_laptop() {
  if [ -z "$hosts" ]; then
    waits "Say which computers Mail Room reaches from $COMPUTER: the setting hosts, such as Attic=attic"
    return 1
  fi
  {
    printf '{"hosts": ['
    between=
    while IFS= read -r one; do
      case $one in
        '') continue ;;
        ?*=?*) ;;
        *) broken "the setting hosts cannot be \"$one\"" "write each as name=the word after ssh, such as Attic=attic"; return 1 ;;
      esac
      printf '%s{"name": %s, "ssh": %s}' "$between" "$(quoted "${one%%=*}")" "$(quoted "${one#*=}")"
      between=', '
    done <<HOSTS
$hosts
HOSTS
    printf '], "box": %s}\n' "$(quoted "$box")"
  } > "$CACHE/laptop.json"
  lay "$CACHE/laptop.json" "$CONFIG/laptop.json"
  SERVICE_IN_DESKTOP=yes
  service mail-room "$PROGRAM/bin/mailroom" laptop
}

on_host() {
  if ! taken xdg-open; then launcher xdg-open "$PROGRAM/bin/mailroom-open"; fi
  agent_plugin mail-room
  opener=$(quoted "$HOME/.oma/bin/mailroom-open")
  ! have claude || fields .claude/settings.json env.BROWSER "$opener" || :
  ! have copilot || fields .copilot/settings.json env.BROWSER "$opener" || :
  ! have codex || codex_fields shell_environment_policy.set.BROWSER "$opener" || :
}

check() {
  if ! have rsync; then
    if have apt-get; then line="sudo apt-get install -y rsync"
    elif have dnf; then line="sudo dnf install -y rsync"
    elif have pacman; then line="sudo pacman -S --needed rsync"
    else line="what this system uses to install rsync"
    fi
    waits "Type on $COMPUTER: $line"
    return
  fi
  # With this file Mail Room takes a computer for the one where the person sits.
  if [ "$COMPUTER" != "$laptop" ] && [ -e "$CONFIG/laptop.json" ]; then
    waits "Delete ~/.oma/mail-room/config/laptop.json on $COMPUTER: with it Mail Room takes $COMPUTER for the computer where you sit"
    return
  fi
  tries=0
  while :; do
    said=$(mailroom status 2>&1)
    ended=$?
    case $said in *'still connecting'* | *'is not running'*) ;; *) break ;; esac
    [ $tries -lt 15 ] || break
    sleep 1
    tries=$((tries + 1))
  done
  [ $ended != 0 ] || return 0
  last=$(printf '%s\n' "$said" | tail -n 1)
  # 3: a host is only away. Mail Room keeps trying by itself, and only the person can switch a computer on.
  if [ $ended = 3 ]; then
    waits "${last%.}"
    return
  fi
  absent=$(printf '%s\n' "$said" | grep ' has no Mail Room at ')
  if [ -z "$absent" ]; then
    broken "${last%.}" "mailroom status on $COMPUTER says more"
    return
  fi
  printf '%s\n' "$absent" | while IFS= read -r one; do
    broken "${one%. Install it there.}" "loading-dock up ${one%% has no Mail Room at *}"
  done
}

off() {
  # Loading Dock deletes the program and the settings of a plugin that goes, and this one is not from here.
  if [ -f "$PROGRAM/.mail-room" ]; then
    echo "  mail-room: Mail Room was installed by hand on $COMPUTER. Take it off with its install/off first"
    return 1
  fi
  # What an agent showed would stay shared with the private network, with nothing left that ends it.
  if [ "$COMPUTER" != "$laptop" ] && have mailroom; then
    ended=0
    mailroom show --off all > "$CACHE/shown" 2>&1 || ended=1
    while IFS= read -r one; do
      [ "$one" = "Nothing is shown." ] || did "$one"
    done < "$CACHE/shown"
    [ $ended = 0 ] || return 1
  fi
  undo
}
