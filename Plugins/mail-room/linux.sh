from=https://github.com/krzysztofdudek/MailRoom
program=$PLACE/program
stamp=$PLACE/cache/installed
# The sum of the settings with which its service started.
read_as=$PLACE/cache/settings
unit=mail-room
unit_file=${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user/mail-room.service
unit_word=UNIT
# Whether Mail Room knows orb and <machine>@orb by themselves and looks. It does on a Mac alone.
knows_orb=

# Mail Room reads its settings only when it starts. So it stops, and "up" starts it again with those of the card.
withdraw() {
  [ "$(was laptop)" = "$COMPUTER" ] || return 0
  if [ "$COMPUTER" != "$laptop" ] || dropped hosts; then
    act "Mail Room stopped first, because not every computer that could open pages here still may" stop_it
  fi
  # Behind it, because it fetches from git, and may end this.
  looks_first
}

stop_it() {
  runs_as=mail-room
  ! by_hand || runs_as=$unit
  runs "$runs_as" || return 0
  stop "$runs_as"
  did "stopped Mail Room, because not every computer that could open pages here still may"
}

up() {
  looks_first || return 1
  if by_hand; then take_in; return; fi
  fetch "$from" "$version"
  launcher mailroom "$PROGRAM/bin/mailroom"
  launcher mailroom-open "$PROGRAM/bin/mailroom-open"
  if [ "$COMPUTER" = "$laptop" ]; then on_laptop; else on_host; fi
}

# Sets inside to the names in hosts that lead into a virtual machine of this computer. A Mail Room from before it could look connects to
# one that is off, and so starts it. A card that asks for such a one is refused before anything is set up. It has the same number as a newer one,
# so its settings tell. Where the version does not come nobody can tell, and "up" ends at that.
looks_first() {
  inside=
  [ "$COMPUTER" = "$laptop" ] || return 0
  while IFS= read -r one; do
    line=$(asks_machine "${one#*=}") || return 1
    [ -z "$line" ] || inside="$inside${inside:+, }${one%%=*}"
  done <<HOSTS
$hosts
HOSTS
  [ -n "$inside" ] || return 0
  comes=$(fetch "$from" "$version" aside 2>/dev/null) || return 0
  if [ ! -f "$comes/src/domain/settings.ts" ] || grep -q look "$comes/src/domain/settings.ts"; then return 0; fi
  broken "hosts names $inside in a virtual machine of $COMPUTER, and the Mail Room that version names would start it while it is off" "take version off the card, or name a newer commit of Mail Room"
  return 1
}

# --- one that its own install/up put here by hand ---------------------------------------------------------------------
# It stays where it stands, with its commands and its service, and is renewed and taken off by its own install. What
# "fetch" brings lies elsewhere then, or it would clear the folder.

by_hand() { [ -f "$program/.mail-room" ]; }

is_ours() { made file "$program"; }

take_in() {
  PROGRAM=$CACHE/source
  bin=$(sed -n 's/^made by Mail Room: //p' "$program/.mail-room")
  side=host
  [ "$COMPUTER" != "$laptop" ] || side=laptop
  restarts=
  [ $side = host ] || restarts=", which starts its service again, so a sign-in that is open then has to be started again"
  if [ $side = laptop ]; then laptop_settings || return 1; else side_of_host || return 1; fi
  fetch "$from" "$version"
  wanted=$(at_commit)
  now_at=$(cat "$stamp" 2>/dev/null) || now_at=
  if ! is_ours; then
    knows "$program/.mail-room"
    knows "$PLACE/cache"
    own_program "Mail Room" bin src package.json || return 1
    now_at=${own_at:-$wanted}
    for one in mailroom mailroom-open; do own_command "$bin/$one" "made by Mail Room" || return 1; done
    [ $side = host ] || own_service "$unit" "$unit_file" "$unit_word" || return 1
    [ -n "$LOOK" ] || { settings_now > "$read_as"; echo "$now_at" > "$stamp"; }
    [ -z "$own_at" ] || stands file "$(short "$program")"
  # Without a note its own install was cut off, and runs again.
  elif [ -n "$now_at" ]; then
    own_since "$now_at" "Mail Room" bin src package.json || return 1
    now_at=${own_at:-$wanted}
    [ -n "$LOOK" ] || echo "$now_at" > "$stamp"
  fi
  # Before the settings: one that starts anew with them must not be the older one, which would start a machine that is off.
  if [ -z "$LOOK" ] && [ $side = laptop ] && [ -n "$inside" ] && [ "$now_at" != "$wanted" ] && [ -f "$CONFIG/laptop.json" ]; then
    install_it || return 1
    now_at=$wanted
  fi
  again= other=
  if [ $side = laptop ]; then
    ! names_other_node "$unit_file" || other=yes
    lay_settings || return 1
    if [ -n "$LOOK" ]; then
      if grep -q "^new${_tab}field$_tab" "$WORK/seen" || would_change; then again=yes; fi
    elif [ "$(settings_now)" != "$(cat "$read_as" 2>/dev/null)" ] || ! runs "$unit"; then again=yes
    fi
  fi
  if [ "$now_at" != "$wanted" ]; then
    act "Mail Room at $(printf %.7s "$wanted") in place of the one at $(printf %.7s "${now_at:-an unknown version}"), by its own install$restarts" install_it || return 1
  elif [ -n "$other" ]; then act "a new start of Mail Room on the node of Loading Dock, by its own install, because its service starts another Node. A sign-in that is open then has to be started again" install_it || return 1
  elif [ -n "$again" ]; then act "a new start of Mail Room, which reads its settings only then" install_it || return 1
  fi
  launcher mailroom "$program/bin/mailroom"
  launcher mailroom-open "$program/bin/mailroom-open"
  [ $side = laptop ] || on_host
}

# Whether laptop.json says something else than the card. A field that is not on the list is told of by itself.
would_change() {
  if made file "$CONFIG/laptop.json"; then ! cmp -s "$CACHE/laptop.json" "$CONFIG/laptop.json"; return; fi
  for one in hosts box; do
    made field "$CONFIG/laptop.json" "$one" || continue
    [ "$(plain "$(value_of "$CONFIG/laptop.json" $one)")" = "$(plain "$(value_of "$CACHE/laptop.json" $one)")" ] || return 0
  done
  return 1
}

settings_now() { [ ! -f "$CONFIG/laptop.json" ] || cksum < "$CONFIG/laptop.json"; }

install_it() {
  rm -f "$stamp"
  # What it says of the hosts at its end "check" says too.
  MAILROOM_WAIT=0 sh "$PROGRAM/install/up" $side "$bin" </dev/null > "$CACHE/install.txt" 2>&1 || :
  if ! diff -r "$PROGRAM/src" "$program/src" >/dev/null 2>&1 || { [ $side = laptop ] && ! runs "$unit"; }; then
    broken "Mail Room did not install: $(grep . "$CACHE/install.txt" | tail -n 1)" "read $(short "$CACHE/install.txt") on $COMPUTER, then loading-dock up $COMPUTER"
    return 1
  fi
  settings_now > "$read_as"
  echo "$wanted" > "$stamp"
  did "installed Mail Room by its own install"
}

# With this file it is set up for the computer where the person sits.
side_of_host() {
  [ -e "$CONFIG/laptop.json" ] || return 0
  in_the_way "On $COMPUTER Mail Room was installed by hand for the computer where you sit, and the card says that you sit at $laptop. Name $COMPUTER as laptop, or take it off with its install/off and delete ~/.oma/mail-room/config/laptop.json" \
    file "$(short "$CONFIG/laptop.json")" || return 1
  knows "$CONFIG/laptop.json"
  differs "Mail Room takes a computer that has it for the one where you sit"
}

# The settings of one installed by hand stay as they are written.
lay_settings() {
  if [ ! -e "$CONFIG/laptop.json" ] || made file "$CONFIG/laptop.json"; then lay "$CACHE/laptop.json" "$CONFIG/laptop.json"; return; fi
  knows "$CONFIG/laptop.json"
  fields "$CONFIG/laptop.json" hosts "$(value_of "$CACHE/laptop.json" hosts)" 'box="~/Box"' "$(quoted "$box")"
}

laptop_settings() {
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
      line=$(looks_at "${one#*=}") || { broken "what looks whether ${one%%=*} runs could not be written" "make room on the disk of $COMPUTER, then loading-dock up $COMPUTER"; return 1; }
      [ -z "$line" ] || line=", \"look\": $(quoted "$line")"
      printf '%s{"name": %s, "ssh": %s%s}' "$between" "$(quoted "${one%%=*}")" "$(quoted "${one#*=}")" "$line"
      between=', '
    done <<HOSTS
$hosts
HOSTS
    printf '], "box": %s}\n' "$(quoted "$box")"
  } > "$CACHE/laptop.json"
}

# The "look" of Mail Room for a word after ssh, where that leads into a virtual machine and Mail Room cannot tell by the word.
looks_at() { knows_word "$1" || asks_machine "$1"; }

knows_word() { case $knows_orb$1 in yesorb | yes*?@orb) ;; *) return 1 ;; esac; }

on_laptop() {
  laptop_settings || return 1
  lay "$CACHE/laptop.json" "$CONFIG/laptop.json"
  SERVICE_IN_DESKTOP=yes
  service mail-room "$PROGRAM/bin/mailroom" laptop
}

on_host() {
  if by_hand && [ ! -L "$bin/xdg-open" ] && grep -qs "made by Mail Room" "$bin/xdg-open"; then stands command "$(short "$bin/xdg-open")"
  elif ! taken xdg-open; then launcher xdg-open "$program/bin/mailroom-open"
  fi
  EARLIER=
  ! by_hand || EARLIER=yes
  agent_plugin mail-room
  ! reaches claude || ! have claude || fields .claude/settings.json env.BROWSER "$(opener .claude/settings.json env.BROWSER)" || :
  ! reaches copilot || ! have copilot || fields .copilot/settings.json env.BROWSER "$(opener .copilot/settings.json env.BROWSER)" || :
  ! reaches codex || ! have codex || codex_fields shell_environment_policy.set.BROWSER "$(opener .codex/config.toml shell_environment_policy.set.BROWSER)" || :
}

# What BROWSER has to be: where Mail Room was installed by hand, the command of that install does as well.
opener() {
  if by_hand; then
    said=$(value_of "$1" "$2" 2>/dev/null) || said=
    case $said in "\"mailroom-open\"" | "\"$bin/mailroom-open\"") printf '%s' "$said"; return ;; esac
  fi
  quoted "$HOME/.oma/bin/mailroom-open"
}

check() {
  if [ "$COMPUTER" = "$laptop" ]; then
    while IFS= read -r one; do
      [ -z "$one" ] || knows_word "${one#*=}" || still_looks "${one%%=*}" "${one#*=}"
    done <<HOSTS
$hosts
HOSTS
  fi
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
  # Loading Dock deletes the program and the settings of a plugin that goes, and one that it did not take over is not from here.
  if by_hand && ! is_ours; then
    waits "Mail Room was installed by hand on $COMPUTER. Take it off with its install/off first"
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
  by_hand || return 0
  if [ -f "$CONFIG/laptop.json" ] && [ "$(tr -d ' \t\r\n' < "$CONFIG/laptop.json")" != "{}" ]; then
    mkdir -p "$DATA"
    mv "$CONFIG/laptop.json" "$DATA/laptop.json"
    did "kept in $(short "$DATA/laptop.json") what else stood in laptop.json"
  fi
  PROGRAM=$CACHE/source
  fetch "$from" "$version"
  sh "$PROGRAM/install/off" </dev/null >/dev/null
  did "took Mail Room off with its own install"
}
