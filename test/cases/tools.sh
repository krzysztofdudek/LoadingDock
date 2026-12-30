# The real lists name what this computer has, so these two cases give their own.
only_tools() { # packages releases
  put Sets/Everyday.json <<SET
{ "plugins": { "tools": { "packages": [$1], "releases": [$2], "with": ["glue"] } } }
SET
  swap Computers/Attic.json '"lamp": {[^}]*}' ''
}

each_package_manager_gets_its_own_line() { # case
  fleet
  only_tools '"saw sawapt sawdnf sawpac sawbrew", "plane - planednf planepac planebrew"' ''
  dock up Desk
  has "Install on Desk with what this system uses to install: saw plane glue"
  for one in "apt-get:sudo apt-get update && sudo apt-get install -y sawapt glue" \
    "dnf:sudo dnf install -y sawdnf planednf glue" "pacman:sudo pacman -S --needed sawpac planepac glue"; do
    printf '#!/bin/sh\nexit 1\n' > "$BED/tools/${one%%:*}"
    chmod +x "$BED/tools/${one%%:*}"
    dock check Desk
    has "waits    tools: Type on Desk: ${one#*:}"
    rm "$BED/tools/${one%%:*}"
  done

  swap Computers/Desk.json '"linux"' '"macos"'
  printf '#!/bin/sh\nexit 0\n' | put "$BED/tools/xcode-select"
  # A Mac searches the folders of Homebrew first, so the invented one lies before them.
  printf '#!/bin/sh\nexit 1\n' | put "$BED/desk/.local/bin/brew"
  chmod +x "$BED/tools/xcode-select" "$BED/desk/.local/bin/brew"
  dock up Desk
  has "waits    tools: Type on Desk: brew install sawbrew planebrew glue"
}

a_command_of_somebody_stays_and_off_takes_only_what_it_brought() { # case
  fleet
  mkdir -p "$BED/web" "$BED/pack/lathe-1/bin"
  printf '#!/bin/sh\necho turned "$@"\n' > "$BED/pack/lathe-1/bin/lathe"
  chmod +x "$BED/pack/lathe-1/bin/lathe"
  tar -czf "$BED/web/lathe.tar.gz" -C "$BED/pack" lathe-1
  sum=$(shasum -a 256 "$BED/web/lathe.tar.gz" | cut -d ' ' -f 1)
  : > "$BED/pack/lathe-1/more"
  tar -czf "$BED/web/rasp.tar.gz" -C "$BED/pack" lathe-1
  rasp=$(shasum -a 256 "$BED/web/rasp.tar.gz" | cut -d ' ' -f 1)
  releases=
  for one in lathe awl gouge rasp; do
    for system in "$(uname -s | tr 'A-Z' 'a-z')-x64" "$(uname -s | tr 'A-Z' 'a-z')-arm64"; do
      from="$sum https://lathe.example/v2.4.0/lathe.tar.gz"
      [ $one != rasp ] || from="$rasp https://lathe.example/v3.1.0/rasp.tar.gz"
      releases="$releases\"$one $system $from bin/lathe $one\","
    done
  done
  only_tools '"chisel - - - - oldchisel"' "${releases%,}"
  for one in awl gouge oldchisel; do
    printf '#!/bin/sh\necho mine\n[ "$1" != --version ] || { echo "of 1.2.0 (2020)"; : > "$HOME/asked"; }\n' | put "$BED/desk/.local/bin/$one"
    chmod +x "$BED/desk/.local/bin/$one"
  done
  # What the packages of the system brought they renew, also behind a link.
  ln -s /bin/cat "$BED/desk/.local/bin/rasp"
  dock up Desk
  is "$("$BED/desk/.oma/bin/lathe" wood)" "turned lathe wood" "the command that came"
  is "$("$BED/desk/.oma/bin/chisel")" mine "the other name"
  is "$("$BED/desk/.local/bin/awl")" mine "the command of somebody"
  before=$(all_of desk)
  dock up Desk
  same "$before" "$(all_of desk)" "the second up changed something"
  # A plugin that stays has one line for the programs that ours could stand in for, and one sign for all of an archive.
  dock plan Desk
  sign=$(printf '%s\n' "$said" | sed -n 's/^  used     awl 1\.2\.0 at ~\/\.local\/bin\/awl (ours would be 2\.4\.0, with gouge) \[\([0-9a-f]*\)\]\. Yours.*/\1/p')
  is "${#sign}" 6 "the length of the sign in: $said"
  gone "$BED/desk/asked"
  theirs=$(ls -l "$BED/desk/.local/bin")
  dock up Desk "$sign"
  is "$("$BED/desk/.oma/bin/awl" wood), $("$BED/desk/.oma/bin/gouge" wood)" "turned awl wood, turned gouge wood" "ours in the place of theirs"
  gone "$BED/desk/.oma/bin/rasp"
  dock takes Desk
  has "$(printf 'did\tcommand\t~/.local/bin/awl\ttools\ndid\tcommand\t~/.local/bin/gouge\ttools')"
  hasnt rasp
  before=$(all_of desk)
  dock up Desk
  same "$before" "$(all_of desk)" "an up without the sign changed something"
  dock plan Desk
  hasnt "used  "
  # Ours is renewed with the card.
  for one in x64 arm64; do swap Sets/Everyday.json 'bin/lathe awl' 'bin/lathe new awl'; done
  dock up Desk
  is "$("$BED/desk/.oma/bin/awl" wood)" "turned new awl wood" "ours after a new card"
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Desk
  has "tools: gone"
  gone "$BED/desk/.oma/bin/awl"
  same "$theirs" "$(ls -l "$BED/desk/.local/bin")" "a command of somebody is not as it was"
}
