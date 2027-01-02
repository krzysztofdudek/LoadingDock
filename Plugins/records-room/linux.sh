# Records Room keeps its program, settings and data in this plugin's folder, so what is brought lies in the cache.
PROGRAM=$CACHE/source
from=https://github.com/krzysztofdudek/RecordsRoom
program=$PLACE/program
command=$HOME/.local/bin/records
taker=records-room-taker
keeper=records-room
# Before 0.1.0 it lay here. Its own install moves it.
older_data=$HOME/.local/share/records-room
older_program=$HOME/.local/lib/records-room
# Its settings are its own, and an empty "data" made here would hide from it what an older one of it has.
keeps_config
# One line for each build that was installed from here, with its commit, the last one at the end. A build of 0.1.0 does not say
# its commit itself. It outlasts "off", as the data do, so that no older build comes back to them.
builds=$PLACE/builds.txt
release=$PLACE/cache/release
packing=$PLACE/cache/packing.txt

# Records Room has no command that takes an address back, and its settings are not ours to change.
withdraw() {
  ! open_against_the_card || {
    broken "the archive on $COMPUTER still answers other computers at an address, and the card names none any more" "$(how_to_shut)"
    return 1
  }
}

up() {
  left_alone= told_open=
  trap still_open EXIT
  knows "$program"
  knows "$PLACE/cache"
  what_stands
  settings_fit || return 1
  role_fits || return 1
  [ -z "$left_alone" ] || return 0
  fetch "$from" "$version"
  wanted=$(at_commit) || return 1
  not_newer || return 1
  [ -z "$left_alone" ] || return 0
  if [ -n "$(build_here)" ] && [ ! -f "$ON/by-us" ]; then take_in; fi
  if [ "$stands_at" != "$wanted" ] || [ "$build" = data ]; then
    find_node || return 1
    stays_on "Records Room" || return 1
    comes="Records Room and its services, by its own install"
    [ -z "$stands_at" ] || [ "$build" = data ] || comes="Records Room at $(printf %.7s "$wanted") in place of the one at $(printf %.7s "$stands_at"), by its own install, which starts it again"
    [ -z "$LOOK" ] || ! was_taken_back || see means "" "puts Records Room at $(printf %.7s "$wanted") in place again, after somebody went back from it to the one before. To keep that one, write \"version\": \"$stands_at\" for records-room"
    [ -z "$LOOK" ] || ! begins_smaller "$PROGRAM/package.json" || see means "" "makes pictures smaller that your agents looked at, and deletes their originals for good, because the archive is new"
    act "$comes" renew || return 1
  else
    [ -n "$LOOK" ] || rm -f "$packing"
    if ! is_whole; then
      stays_on "Records Room" || return 1
      act "a new start of Records Room, by its own install" start_again || return 1
    fi
  fi
  [ -n "$LOOK" ] || echo "$(build_here) $wanted" > "$ON/ran"
  somebody_elses_command || launcher records "$command"
  EARLIER=yes
  agent_plugin records-room
}

# --- what stands here -------------------------------------------------------------------------------------------------

holds() { [ -n "$(ls -A "$1" 2>/dev/null)" ]; }

its_data() { if ! holds "$PLACE/data" && [ -d "$older_data" ]; then echo "$older_data"; else echo "$PLACE/data"; fi; }

current() { if [ ! -e "$program/current" ] && [ -e "$older_program/current" ]; then echo "$older_program/current"; else echo "$program/current"; fi; }

build_here() {
  [ -e "$(current)" ] || return 0
  name=$(readlink "$(current)") || name=
  name=${name##*/}
  echo "${name:-unknown}"
}

# From 0.1.1 on a build says itself of which commit it is.
its_commit() {
  commit=$(value_of "$(current)/release.json" commit.id 2>/dev/null | tr -d '"')
  printf '%s\n' "$commit" | grep -xE '[0-9a-f]{40}|[0-9a-f]{64}'
}

commit_of() { awk -v build="$1" '$1 == build { commit = $2 } END { print commit }' "$builds" 2>/dev/null; }

# Sets build to what stands here, "data" when only its data are left, and stands_at to its commit when anybody knows it.
# asks is the word for it in the setting stood: a word for one build says nothing of another one.
what_stands() {
  build=$(build_here)
  asks=$build
  stands_at=
  if [ -n "$build" ]; then stands_at=$(its_commit) || stands_at=$(commit_of "$build") || stands_at=
  elif holds "$(its_data)"; then
    build=data
    asks=$(awk '{ last = $1 } END { print last }' "$builds" 2>/dev/null) || asks=
    asks=${asks:-data}
    stands_at=$(awk '{ commit = $2 } END { print commit }' "$builds" 2>/dev/null) || stands_at=
  else return 0
  fi
  [ -n "$stands_at" ] || case $stood in "$asks="?*) stands_at=${stood#*=} ;; esac
}

# Whether the one of the card ran here after the last "up", and another one runs now: its install has a way back, "--back".
was_taken_back() {
  [ "$build" != data ] && read -r ran ran_at 2>/dev/null < "$ON/ran" && [ "$ran_at" = "$wanted" ] && [ "$ran" != "$build" ]
}

# joined, when it brings to another computer. keeps, when the archive is here. brings, when it belongs to none yet.
role() {
  at=$(its_data)
  if [ -s "$at/store.pem" ] && ! sed -n 1p "$at/store.pem" | grep -q '^-----BEGIN '; then echo joined
  elif [ -f "$HOME/.config/systemd/user/$keeper.service" ] || [ -e "$at/archive" ] || [ -L "$at/archive" ] || [ -s "$CONFIG/archive.txt" ]; then echo keeps
  elif holds "$at" || [ -f "$program/started.json" ]; then echo brings
  fi
}

# From 0.3.0 on Records Room writes its own yes to smaller pictures when the first passphrase is chosen for an archive in which
# nothing lies yet. A word that stands in the file before stays.
begins_smaller() { # the file that names its version
  [ "$store" = true ] && [ ! -e "$CONFIG/pictures.txt" ] || return 1
  lies=$(its_data)/archive
  if [ -s "$CONFIG/archive.txt" ]; then
    lies=$(sed -n '1{s/^[[:space:]]*//;s/[[:space:]]*$//;p;}' "$CONFIG/archive.txt")
    # Its disk may be away.
    [ -d "$lies" ] || return 1
  fi
  ! holds "$lies/areas" || return 1
  its_version=$(value_of "$1" version 2>/dev/null | tr -d '"') || its_version=
  [ -z "$its_version" ] || ! is_older "$its_version" 0.3.0
}

address_file() { if [ "$(its_data)" = "$older_data" ]; then echo "$older_data/archive/address.txt"; else echo "$CONFIG/address.txt"; fi; }

address_there() { cat "$(address_file)" 2>/dev/null || :; }

address_asked() { case $address in *:*) echo "[$address]" ;; *) echo "$address" ;; esac; }

open_against_the_card() { [ -z "$address" ] && [ "$(role)" = keeps ] && [ -n "$(address_there)" ]; }

how_to_shut() {
  echo "to shut it, type on $COMPUTER: rm $(short "$(address_file)") && systemctl --user restart $keeper. To keep it open, write it as address on the card. Then loading-dock up $COMPUTER"
}

is_open_otherwise() {
  [ "$(role)" = keeps ] && runs $keeper now && [ -n "$(address_there)" ] && [ "$(address_there)" != "$(address_asked)" ]
}

# Said at the end of each "up", wherever it stopped. In a look only what stays needs it: all else is about to change.
still_open() {
  [ -z "$told_open" ] && { [ -z "$LOOK" ] || [ -n "$left_alone" ]; } && is_open_otherwise || return 0
  waits "The archive on $COMPUTER still answers other computers at the address that it had before, and not as the card says. If it must not: $(how_to_shut)"
}

# What stands here goes on as it is, and somebody has to decide. A look ends with it, and so does "up".
leave() { # sentence, what "plan" says behind it
  left_alone=yes
  in_the_way "$1" file "$(short "$program")" || return 1
  differs "$2"
}

settings_fit() {
  wrong=
  if [ "$store" = true ] && [ "$SYSTEM" = mac ]; then wrong="Only a computer with Linux keeps the archive of Records Room. Take store off the card of $COMPUTER"; fi
  if [ "$store" != true ] && [ -n "$address" ]; then wrong="Only the computer that keeps the archive has an address. Take address off the card of $COMPUTER, or write \"store\": \"true\" beside it"; fi
  case $address in *[!0-9a-fA-F.:]*) wrong="The setting address of records-room is an address in numbers, never a name" ;; esac
  [ -n "$wrong" ] || return 0
  if [ -n "$build" ]; then leave "$wrong" "the card does not fit"; else waits "$wrong"; return 1; fi
}

role_fits() {
  [ -z "$left_alone" ] || return 0
  case $store.$(role) in
    true.joined)
      leave "On $COMPUTER Records Room brings to the archive of another computer, so it keeps none itself. Take store off the card of $COMPUTER" "it brings to another computer" ;;
    true.brings)
      leave "On $COMPUTER Records Room stands already and only brings and asks. Whether $COMPUTER shall keep the archive has to be decided. After that yes type there: sh $(short "$(current)")/install --store. Until then take store off the card" "it keeps no archive so far" ;;
    false.keeps)
      leave "$COMPUTER keeps an archive of Records Room, and its card does not say so. Write \"store\": \"true\" for records-room on the card of $COMPUTER. It goes on as it runs" "it keeps the archive" ;;
    *)
      ! open_against_the_card || {
        told_open=yes
        leave "The archive on $COMPUTER answers other computers at an address that the card does not name: $(how_to_shut)" "it answers other computers"
      } ;;
  esac
}

# The install of 0.1.0 compares nothing, and would put an older build over a newer one without a word. A later one refuses.
not_newer() {
  [ -n "$build" ] || return 0
  if [ -z "$stands_at" ]; then
    called="stands already as the build $build"
    [ "$build" != data ] || called="has left its data, without a program,"
    leave "On $COMPUTER Records Room $called and nobody has written down its commit, so nobody can tell whether the card names a newer one. It stays as it is. Somebody who knows the commit writes for records-room: \"stood\": \"$asks=<commit>\". Then loading-dock up $COMPUTER" "its commit is not known"
    return
  fi
  [ "$stands_at" != "$wanted" ] || return 0
  past || return 1
  if ! known=$(git --git-dir="$PAST" rev-parse -q --verify "$stands_at^{commit}" 2>/dev/null </dev/null); then
    leave "On $COMPUTER stands Records Room of the commit $stands_at, which its repository does not have. It stays as it is. Mend stood on the card, when it says so" "its repository has no $stands_at"
    return
  fi
  stands_at=$known
  if [ "$stands_at" = "$wanted" ] || git --git-dir="$PAST" merge-base --is-ancestor "$stands_at" "$wanted" 2>/dev/null </dev/null; then return 0; fi
  leave "On $COMPUTER stands Records Room of the commit $stands_at, and the $wanted that the card names is no later one. An older build may not read what a newer one has written, so it stays. Write that version for records-room, or a later one" "it is at $stands_at, which is not part of $wanted"
}

take_in() {
  stands file "$(short "$program")"
  for one in $taker $keeper; do ! runs $one now || stands service $one; done
  [ -n "$LOOK" ] || [ "$build" = unknown ] || [ "$(commit_of "$build")" = "$stands_at" ] || remember "$build" "$stands_at"
}

is_whole() {
  grep -qs "\"release\":\"$build\"" "$program/started.json" && runs $taker now && [ -e "$command" ] || return 1
  [ "$store" != true ] || runs $keeper now || return 1
  [ -z "$address" ] || [ "$(address_there)" = "$(address_asked)" ]
}

somebody_elses_command() { [ -e "$command" ] && ! grep -qs 'The command of Records Room' "$command"; }

# --- its own install --------------------------------------------------------------------------------------------------

# The packed release takes this Node along, so it has to run without the libraries of this computer.
find_node() {
  # In a look the one of Loading Dock may be yet to come.
  if [ -n "$LOOK" ] && have node && ! command -v node >/dev/null; then return 0; fi
  node=$(node -p 'const its = process.config.variables; Number(process.versions.node.split(".")[0]) >= 24 && !Object.keys(its).some((one) => /^node_shared/.test(one) && its[one] === true) ? process.execPath : ""' 2>/dev/null </dev/null) || node=
  [ -z "$node" ] || return 0
  waits "Records Room takes its Node along, and the one on $COMPUTER is older than 24 or needs libraries of this computer. Take that node off, or say yes to its sign in plan when there is one, so that the one of Loading Dock comes. Then loading-dock up $COMPUTER"
  return 1
}

# A build says its commit only when it was packed in a clone, and "fetch" leaves no history in $PROGRAM. Nobody has changed
# anything in this one either.
as_a_clone() {
  rm -rf "$WORK/clone"
  { git init -q "$WORK/clone" && git -C "$WORK/clone" fetch -q --depth 1 --no-tags "$from" "$wanted" &&
    git -C "$WORK/clone" checkout -q --force --detach "$wanted"; } </dev/null
}

# The commit goes first, or a cut in the middle would leave half a release that counts as whole.
forget_packed() {
  rm -f "$release.commit"
  rm -rf "$release"
}

pack() {
  if [ "$(cat "$release.commit" 2>/dev/null)" = "$wanted" ] && [ -f "$release/release.json" ]; then rm -f "$packing"; return 0; fi
  forget_packed
  again="Mend that, then loading-dock up $COMPUTER"
  if ! as_a_clone > "$packing" 2>&1; then
    not_packed "its source did not come" "see that $COMPUTER reaches github.com"
    return 1
  fi
  packages || return 1
  if ! "$node" "$WORK/clone/install/pack.mjs" "$release" </dev/null > "$packing" 2>&1 || [ ! -f "$release/release.json" ]; then
    rm -rf "$release"
    not_packed "its own packer stopped" "see that $COMPUTER reaches github.com and has 1 GB free on its disk"
    return 1
  fi
  rm -f "$packing"
  echo "$wanted" > "$release.commit"
}

# What git, npm and the packer say may name folders and a registry with its key, so it stays in a file there.
not_packed() { # why, what to see first
  broken "Records Room could not be packed, because $1" "$2. What was said lies on $COMPUTER in $(short "$packing"). $again"
}

# From 0.3.0 on the packer takes a package along that npm has to bring first. npm reads the person's own settings, for a registry
# or a proxy of theirs, and what it keeps and logs goes away with this run.
packages() {
  [ -f "$WORK/clone/package-lock.json" ] || return 0
  case $(value_of "$WORK/clone/package.json" dependencies | tr -d ' \n') in '' | '{}' | null) return 0 ;; esac
  npm=${node%/*/*}/lib/node_modules/npm/bin/npm-cli.js
  if [ -f "$npm" ]; then set -- "$node" "$npm"
  elif command -v npm >/dev/null; then set -- npm
  else
    rm -f "$packing"
    waits "Records Room is packed with npm, and the Node on $COMPUTER has none. Put npm beside that Node, or take that Node off, or say yes to its sign in plan when there is one, so that the one of Loading Dock comes with its npm. Then loading-dock up $COMPUTER"
    return 1
  fi
  (cd "$WORK/clone" && NODE_DISABLE_COMPILE_CACHE=1 exec "$@" ci --omit=dev --ignore-scripts --dry-run=false --global=false --no-audit --no-fund --no-update-notifier \
    --cache="$WORK/npm" --logs-dir="$WORK/npm/logs") </dev/null > "$packing" 2>&1 || {
    not_packed "npm did not bring the package that it takes along" "see that $COMPUTER reaches the registry of npm, or the one that the person's own ~/.npmrc names"
    return 1
  }
}

remember() { # build, commit
  { ! [ -f "$builds" ] || awk -v build="$1" '$1 != build' "$builds"; echo "$1 $2"; } > "$builds.new" && mv -f "$builds.new" "$builds"
}

renew() {
  pack || return 1
  made=$(value_of "$release/release.json" version | tr -d '"')-$(value_of "$release/release.json" sum | tr -d '"' | cut -c 1-12)
  # Before it runs: whatever a cut leaves here is known then.
  remember "$made" "$wanted" || return 1
  : > "$ON/by-us"
  if ! run_install "$release"; then
    # In place it may be all the same, and is started from there the next time.
    [ "$(build_here)" != "$made" ] || forget_packed
    return 1
  fi
  forget_packed
  did "installed Records Room at $(printf %.7s "$wanted") and started it"
}

start_again() {
  run_install "$(current)" || return 1
  did "started Records Room by its own install"
}

# What it prints may name folders, addresses and keys, so it is read here and goes away with this run. Nothing cuts it off: a
# store has 12 minutes for its start, and the same again when the one before has to come back. Up to two more go by until it
# knows whether all of it works.
# It ends with 0 when it works, 4 when it waits for the person, which "check" says, 3 when it is in place and does not work, and
# 1 when it was not done. That of 0.1.0 has only 0, in place, and 1, all else.
run_install() {
  folder=$1
  set --
  if [ "$store" = true ]; then
    set -- --store
    says "the archive starts, which may take over 12 minutes. Let it come to its end"
  fi
  if [ -n "$address" ] && [ "$(address_there)" != "$(address_asked)" ]; then set -- "$@" --address "$address"; fi
  ended=0
  sh "$folder/install" "$@" </dev/null > "$WORK/records-room" 2>&1 || ended=$?
  # What "records check" says stands behind what the install itself says.
  sed '/^records check says:$/,$d' "$WORK/records-room" > "$WORK/its-own"
  said=$(sed '1,/^records check says:$/d' "$WORK/records-room" | sed -n 1p)
  case $ended.$(cat "$WORK/its-own") in
    0.* | 4.*) what_it_says ;;
    3.*'did not start on'* | 3.*'has none that starts'* | 3.*'Nothing was started, because'* | [!3]*) did_not_install "$folder"; return 1 ;;
    *)
      what_it_says
      # It ends with 3 for these too, and "check" says the second.
      if [ -s "$ANSWER" ] || somebody_elses_command; then return 0; fi
      says "Records Room is in place on $COMPUTER and does not work yet. What mends it stands below"
      is_broken ;;
  esac
}

# Something of this may be so at each end that leaves it in place.
what_it_says() {
  while IFS= read -r one; do
    case $one in
      *'does not answer at'*) broken "the archive on $COMPUTER runs, and does not answer at the address on its card" "see which program has port 7373 there: ss -ltnp 'sport = :7373'. End it when the person agrees, then on $COMPUTER: systemctl --user restart $keeper" ;;
      *'The search by meaning does not start here'*) says "the archive searches by words alone, because the search by meaning lacks OpenSSL 3 or libgomp on $COMPUTER. On Debian and Ubuntu an administrator installs them: apt install libssl3 libgomp1" ;;
      *'Records Room stays in'*) says "its data stay in the older folder $(short "$older_data"), where they could not be moved from. Nothing is lost" ;;
    esac
  done < "$WORK/its-own"
}

did_not_install() {
  again="then loading-dock up $COMPUTER"
  its_log="journalctl --user --unit $keeper --unit $taker on $COMPUTER, or on a Mac the log in $(short "$program")"
  case $ended.$(cat "$WORK/its-own") in
    *'is newer than this one'*) waits "The Records Room on $COMPUTER is newer than the one that the card names, so the installer changed nothing. Write that newer version for records-room, or a later one, $again. Going back to an older one is for the person to decide" ;;
    *'goes on with the one before'*)
      # Each further "up" would stop the archive and try the new one again.
      runs="the commit that runs now"
      [ "$(build_here)" != "$build" ] || [ -z "$stands_at" ] || runs="$stands_at, $runs"
      broken "the new Records Room did not start, and the one before runs again" "read why it did not start: $its_log. Until the reason is known, write as version for records-room on the card of $COMPUTER $runs, $again" ;;
    *'has none that starts'*) broken "neither the new Records Room nor the one before starts on $COMPUTER" "read why: $its_log. Mend that, $again" ;;
    *'has two names'*) waits "$COMPUTER has two names, one in ~/.oma/areas/This computer.txt and another in ~/.config/areas/This computer.txt. Write the right one into both, $again" ;;
    *'is no address of this computer'*) waits "The address for records-room on the card of $COMPUTER is none of that computer. Write one that it has, $again" ;;
    *'Another program has port'*) broken "another program has port 7373, on which the archive answers" "find it on $COMPUTER with: ss -ltnp 'sport = :7373', and end it when the person agrees, $again" ;;
    # On a Mac, and where services need an administrator's word, "stays_on" has said what to type.
    *'Nothing was started, because'*) waits "On $COMPUTER no service can start while nobody is signed in there. Sign in there, $again" ;;
    3.*) broken "Records Room is in place on $COMPUTER and does not start" "read why: $its_log. Mend that, $again, which starts it and installs nothing anew" ;;
    *)
      from_there=$1
      # What was packed goes away when its build is the one in place.
      [ "$(build_here)" != "${made-}" ] || from_there=$(current)
      broken "the install of Records Room ended with $ended" "type on $COMPUTER: sh $(short "$from_there")/install$([ "$store" != true ] || echo ' --store'), which says why. Mend that, $again" ;;
  esac
}

# --- how it is --------------------------------------------------------------------------------------------------------

# "records check" says it in words that may name folders and computers, so only what is known of them is said here.
check() {
  # What "up" waited for is said by Loading Dock, and must not go under in what else waits.
  if [ -f "$ON/now" ]; then
    # Of several sentences only the first one would be said again.
    ! is_open_otherwise || sed -n "s/^waits$_tab//p" "$ON/why" | while IFS= read -r one; do waits "$one"; done
    return 0
  fi
  if [ -z "$(build_here)" ]; then broken "Records Room is not there" "loading-dock up $COMPUTER"; return; fi
  if somebody_elses_command; then
    waits "On $COMPUTER ~/.local/bin/records belongs to another program, so the command of Records Room is missing. Move it away, delete nothing of Records Room, then loading-dock up $COMPUTER"
    return
  fi
  [ -e "$command" ] || { broken "the command records is gone" "loading-dock up $COMPUTER"; return; }
  tries=0 once=
  while :; do
    ended=0
    said=$("$command" check 2>/dev/null </dev/null) || ended=$?
    # Each finding names itself in its first line, and the worst one comes first. The others are not what is said here.
    said=$(printf '%s\n' "$said" | sed -n 1p)
    case $ended.$said in
      1.*'has just started'*) [ $tries -lt 12 ] || break; tries=$((tries + 1)); sleep 10 ;;
      # Seen once on a computer that worked, and gone 20 seconds later.
      1.*'does not answer'*) [ -z "$once" ] || break; once=yes; sleep 25 ;;
      *) break ;;
    esac
  done
  case $ended in
    0) ;;
    1) is_broken ;;
    4) waits_for_a_person ;;
    5) waits "$COMPUTER belongs to no archive yet, and what is said there waits there. Once you want it to, an agent types on $COMPUTER: records join. That prints the line for the computer that keeps the archive, which answers with the line for $COMPUTER. No passphrase is needed for these" ;;
    *) broken "records check ended with $ended" "type it on $COMPUTER, it says more" ;;
  esac
}

is_broken() {
  more="records check on $COMPUTER says more"
  case $said in
    *'has just started'*) broken "Records Room has been starting for two minutes" "loading-dock check $COMPUTER in some minutes. If it says the same, $more" ;;
    *'archive.txt names'*) waits "The disk with the archive of $COMPUTER is not there. Connect it. Never set up a new archive in its place" ;;
    *'The archive stands still'*) waits "The archive on $COMPUTER stands still, because a file of its own cannot be read. In a terminal of your own on $COMPUTER type: records open" ;;
    *'is too old for the archive'*) broken "Records Room on $COMPUTER is older than the archive needs" "a newer version on the card of $COMPUTER, then loading-dock up $COMPUTER" ;;
    *'is too old for Records Room'*) broken "the archive is older than Records Room on $COMPUTER needs" "loading-dock up for the computer that keeps the archive, with the version of $COMPUTER" ;;
    *'does not know this computer yet'*) broken "the archive does not know $COMPUTER yet" "records check on $COMPUTER prints the line for the computer that keeps the archive. Type it there once the person wants $COMPUTER to join" ;;
    *'does not answer'*) broken "Records Room on $COMPUTER does not answer" "type there: sh $(short "$(current)")/install. For the archive that may take over 12 minutes" ;;
    *) broken "Records Room says that something is broken" "$more" ;;
  esac
}

waits_for_a_person() {
  own="On $COMPUTER, in a terminal of your own, type:"
  case $said in
    *'Nobody has chosen a passphrase'*)
      keeps_whole=
      ! begins_smaller "$(current)/release.json" || keeps_whole=". A new archive makes pictures smaller that your agents looked at, and deletes their originals for good. To keep them, write \`whole\` into ~/.oma/records-room/config/pictures.txt there before you choose the passphrase"
      waits "$own records open. There you choose the passphrase of the archive, which no agent may do or see. Until then the archive takes nothing in$keeps_whole" ;;
    *'records open state'*) waits "$own records open state. It shows what waits for your yes" ;;
    *'records open waiting'* | *'nobody knows whose'*) waits "$own records open waiting. There you say whose the conversations are that no card names" ;;
    *'does not let'*) waits "The archive does not let $COMPUTER bring all of its conversations. In a terminal of your own, on the computer that keeps the archive, type: records open. If it asks for no yes, the card there does not name $COMPUTER under agents_on" ;;
    *takes_the_rest*) waits "On $COMPUTER more than one card has takes_the_rest, so none of them counts. Leave it on one" ;;
    *'has not answered since'*) waits "The computer that keeps the archive has not answered $COMPUTER for long. Switch it on" ;;
    *'is no number'*) waits "On $COMPUTER nothing comes in from the older archive, because ~/.oma/records-room/config/older-floor.txt holds no number. Write into it how many GiB have to stay free on the disk, such as 45, and nothing else" ;;
    *'no more room'* | *'older archive'*) waits "Records Room on $COMPUTER needs more room on the disk. Make some there" ;;
    *) waits "$own records check. It says what waits for you" ;;
  esac
}

is_ours() { [ -f "$ON/by-us" ] || made file "$program"; }

off() {
  if [ -e "$(current)/install" ] && ! is_ours; then
    waits "Records Room was installed by hand on $COMPUTER. Take it off with its own install first: sh $(short "$(current)")/install --remove, and press Enter at its question, so that settings and data stay"
    return 1
  fi
  if [ -e "$(current)/install" ] && [ "$(role)" = keeps ]; then
    waits "$COMPUTER keeps the archive of Records Room, and no card alone ends that. It goes on as it runs. When it is to stay, name records-room on the card of $COMPUTER again, with \"store\": \"true\". When it is to go, only the person can end it, in a terminal of their own on $COMPUTER: sh $(short "$(current)")/install --remove, which asks before. Then loading-dock plan $COMPUTER, then loading-dock up $COMPUTER"
    return 1
  fi
  if [ -e "$(current)/install" ]; then
    # One that somebody has laid over ours since. Its data stay, and must not pass for those of ours.
    build=$(build_here)
    commit=$(its_commit) || commit=$(commit_of "$build") || commit=
    # The last line is what the data were left by, also after somebody went back to an earlier one.
    remember "$build" "$commit"
    # Its install takes the cache away, and the agent programs let go of a marketplace only while its folder is there.
    rm -rf "$WORK/source"
    [ ! -d "$PROGRAM" ] || cp -Rp "$PROGRAM" "$WORK/source"
    ended=0
    sh "$(current)/install" --remove </dev/null > "$WORK/records-room" 2>&1 || ended=$?
    if [ ! -d "$PROGRAM" ] && [ -d "$WORK/source" ]; then
      mkdir -p "$CACHE"
      cp -Rp "$WORK/source" "$PROGRAM"
    fi
    if [ $ended != 0 ]; then
      echo "  records-room: Records Room on $COMPUTER did not let itself be taken off. Type there: sh $(short "$(current)")/install --remove </dev/null. It says why"
      return 1
    fi
    did "stopped Records Room and took its programs away. Settings, keys, what was not brought yet and an archive stay in $(short "$PLACE") or where they lay, and so do the cards and This computer.txt"
  fi
  mkdir -p "$CACHE"
  undo
}
