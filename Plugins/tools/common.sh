# The two lists are settings, so that one line of plugin.json adds a command.

wanted() { ! printf '%s\n' "$without" | grep -qxF "$1"; }

find_manager() {
  for _one in $managers; do
    if have "$_one"; then echo "$_one"; return; fi
  done
}

kind_of_computer() {
  case $(uname -m) in arm64 | aarch64) _cpu=arm64 ;; x86_64 | amd64) _cpu=x64 ;; *) _cpu=other ;; esac
  echo "$(uname -s | tr 'A-Z' 'a-z')-$_cpu"
}

is_present() {
  case $own in
    *:*) "${own%:*}" -c "import ${own#*:}" >/dev/null 2>&1 </dev/null ;;
    '') have "$cmd" ;;
    *) have "$cmd" || have "$own" ;;
  esac
}

is_installed() {
  case $manager in
    apt-get) [ "$(dpkg-query -W -f '${db:Status-Status}' "$1" 2>/dev/null)" = installed ] ;;
    dnf) rpm -q "$1" >/dev/null 2>&1 ;;
    pacman) pacman -Q "$1" >/dev/null 2>&1 ;;
    brew) brew list "$1" >/dev/null 2>&1 </dev/null ;;
    *) have "$1" ;;
  esac
}

missing() {
  while read -r cmd for_apt for_dnf for_pacman for_brew own; do
    [ -n "$cmd" ] && wanted "$cmd" || continue
    case $manager in
      apt-get) package=$for_apt ;;
      dnf) package=$for_dnf ;;
      pacman) package=$for_pacman ;;
      brew) package=$for_brew ;;
      *) package=$cmd ;;
    esac
    [ "$package" != - ] || continue
    is_present || echo "$package"
  done <<LIST
$packages
LIST
  for package in $with; do
    is_installed "$package" || echo "$package"
  done
}

# The commands behind $cmd in the list that come out of the same archive.
beside_it() {
  printf '%s\n' "$releases" | awk -v cmd="$cmd" -v here="$here" -v sum="$sum" '
    $2 == here && $3 == sum { if (found) print $1; if ($1 == cmd) found = 1 }' |
    while read -r _other; do ! wanted "$_other" || echo "$_other"; done | paste -s -d ' ' -
}

up() {
  here=$(kind_of_computer)
  : > "$CACHE/kept"
  stays=
  while read -r cmd system sum address inside words; do
    [ "$system" = "$here" ] && wanted "$cmd" || continue
    ours=$(echo "${address#*://*/}" | LC_ALL=C grep -oE '[0-9]+\.[0-9]+(\.[0-9]+)*' | sed -n 1p)
    [ -n "$ours" ] || ours="the one on the card"
    # Without it the next "up" brings these, once the person has typed the line that names it.
    case $address in *.zip) have unzip || ours= ;; esac
    # The sign of uv is that of uvx too.
    case " $stays " in *" $sum "*) ours= ;; esac
    if taken "$cmd" "$ours" "$(beside_it)"; then
      stays="$stays $sum"
      continue
    fi
    case $address in *.zip) have unzip || continue ;; esac
    folder=$(printf '%.12s' "$sum")
    (PROGRAM=$PROGRAM/$folder; archive "$address" "$sum")
    echo "$folder" >> "$CACHE/kept"
    launcher "$cmd" "$PROGRAM/$folder/$inside" $words
  done <<LIST
$releases
LIST
  for old in "$PROGRAM"/*; do
    [ -d "$old" ] || continue
    grep -qxF "${old##*/}" "$CACHE/kept" || act "an archive in ~/.oma/tools that nothing uses goes" drop_archive
  done
  # Ubuntu calls fd and bat otherwise, and python is often there only as python3.
  while read -r cmd for_apt for_dnf for_pacman for_brew own; do
    case $own in '' | *:*) continue ;; esac
    wanted "$cmd" || continue
    if ! taken "$cmd" && found=$(command -v "$own"); then launcher "$cmd" "$found"; fi
  done <<LIST
$packages
LIST
}

drop_archive() {
  rm -rf "${old:?}"
  did "deleted an archive that nothing uses"
}

look_at_tools() {
  manager=$(find_manager)
  line=$(missing | awk '!seen[$0]++' | paste -s -d ' ' -)
  if [ -n "$line" ]; then
    case $manager in
      apt-get) waits "Type on $COMPUTER: sudo apt-get update && sudo apt-get install -y $line" ;;
      dnf) waits "Type on $COMPUTER: sudo dnf install -y $line" ;;
      pacman) waits "Type on $COMPUTER: sudo pacman -S --needed $line" ;;
      brew) waits "Type on $COMPUTER: brew install $line" ;;
      *) waits "$without_manager $line" ;;
    esac
  fi

  here=$(kind_of_computer)
  while read -r cmd system sum address inside words; do
    [ "$system" = "$here" ] && wanted "$cmd" || continue
    ! taken "$cmd" || continue
    case $address in
      *.zip)
        if ! have unzip; then
          case " $line " in
            *" unzip "*) ;;
            *) waits "$cmd on $COMPUTER needs unzip. Once that is there: loading-dock up $COMPUTER" ;;
          esac
          continue
        fi ;;
    esac
    [ -x "$PROGRAM/$(printf '%.12s' "$sum")/$inside" ] && have "$cmd" || broken "$cmd is not there" "loading-dock up $COMPUTER"
  done <<LIST
$releases
LIST
  printf '%s\n' "$releases" | awk -v here="$here" '{ all[$1] = 1 } $2 == here { fits[$1] = 1 } END { for (name in all) if (!(name in fits)) print name }' > "$CACHE/unfit"
  while read -r cmd; do
    [ -n "$cmd" ] && wanted "$cmd" && ! have "$cmd" || continue
    waits "No release of $cmd in the list is for $COMPUTER, which is $here"
  done < "$CACHE/unfit"

  while read -r cmd for_apt for_dnf for_pacman for_brew own; do
    case $own in '' | *:*) continue ;; esac
    wanted "$cmd" && ! have "$cmd" && have "$own" || continue
    broken "$own is there, and not yet under the name $cmd" "loading-dock up $COMPUTER"
  done <<LIST
$packages
LIST
}
