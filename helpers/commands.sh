# --- a command that another one of the same name stands for ------------------------------------------------------------
# A conversation that runs goes on calling a command where it found it. So a link to ours takes that place.

# link_to_ours <where another one stood> <our command>   over theirs in one step, so that the name is never missing.
link_to_ours() {
  _note "link$_tab$1" && _note_target "$1" "$OMA/bin/$2" && _note_way "$1" &&
    rm -f "$1.loading-dock-new" && ln -s "$OMA/bin/$2" "$1.loading-dock-new" &&
    mv -f "$1.loading-dock-new" "$1" || {
    broken "the link $(_short "$1") could not be laid" "make room on the disk of $COMPUTER and see that its folder can be written, then loading-dock up $COMPUTER"
    return 1
  }
}

# Whether such a link stands there, whoever laid it.
leads_to_ours() { [ -L "$1" ] && { [ "$(readlink "$1")" = "$OMA/bin/$2" ] || [ "$1" -ef "$OMA/bin/$2" ]; }; }

# One that Loading Dock laid stays as long as the plugin. One laid by hand is left to the person.
keep_link() {
  _is_our_link "$1" || return 0
  _note "link$_tab$1"
}

# --- a command from npm -----------------------------------------------------------------------------------------------
# npm_command <command> <its file in its package>   The setting "packages" has a line "name version integrity" for the
# package of that name and for each that it needs, so two computers get the same files. One that the person installed
# with npm, and that is not newer, is renewed by a link to ours where it stood, and comes back when the plugin goes.
npm_command() {
  _wanted=$(printf '%s\n' "$packages" | awk -v name="$1" '$1 == name { print $2 }')
  [ -n "$_wanted" ] || { broken "the setting packages has no line for $1" "write one under $NAME, such as \"$1 1.0.0 sha512-…\""; return 1; }
  _theirs=$(_on_path "$1" "$(printf '%s' "$PATH" | tr ':' '\n' | grep -vxF "$OMA/bin" | paste -s -d : -)") || _theirs=
  _taken_over=
  if [ -z "$_theirs" ]; then _keep_our_links "$1"
  elif leads_to_ours "$_theirs" "$1"; then keep_link "$_theirs"
  else
    _real=$(_behind "$_theirs")
    case $_real in
      */node_modules/"$1"/*)
        # shellcheck disable=SC2295
        _has=$(_get field "${_real%/node_modules/$1/*}/node_modules/$1/package.json" version | tr -d '"')
        [ ! -w "${_theirs%/*}" ] || _taken_over=yes ;;
      *) mkdir -p "$WORK/look"; _has=$(_version_of "$1" "$_theirs") ;;
    esac
    if _is_older "$_wanted" "$_has"; then
      ! _listed "file$_tab$OMA/bin/$1" || act "~/.oma/bin/$1 goes, so that $1 $_has is what runs" _ours_goes "$1" || return 1
      waits "On $COMPUTER $1 $_has at $(_short "$_theirs") is newer than $_wanted of the card, and an older one does not take its place. Under $NAME write the commit and the packages of $_has or newer"
      return 1
    fi
  fi
  act "" _npm_install "$1" || return 1
  if [ -z "$_taken_over" ]; then launcher "$1" node "$PROGRAM/node_modules/$1/$2"; return; fi
  [ -n "$LOOK" ] || _keep "$_theirs" || return 1
  # Else the launcher would say that theirs stays.
  _searched=$PATH; PATH=/usr/bin:/bin
  launcher "$1" node "$PROGRAM/node_modules/$1/$2"
  PATH=$_searched; unset _searched
  act "a link to ours in place of $(_short "$_theirs"), which is $1 $_has from npm, so that open conversations still find it. Theirs comes back when $NAME goes" _link_in_place "$_theirs" "$1" || return 1
  [ -z "$LOOK" ] || _note "link$_tab$_theirs"
}

# The links of the list that lead to our command of that name, wherever they were laid.
_our_links() { # command
  cat "$ON/made" "$ON/now" 2>/dev/null |
    _NAMED=$1 awk -F "$_tab" '$1 == "link" && !seen[$2]++ { n = split($2, part, "/"); if (part[n] == ENVIRON["_NAMED"]) print $2 }' |
    while IFS= read -r _at; do ! leads_to_ours "$_at" "$1" || printf '%s\n' "$_at"; done
}

# On a shorter PATH, such as that of ssh, nobody finds where a link of ours stands. It stays all the same.
_keep_our_links() { # command
  _our_links "$1" > "$WORK/links"
  while IFS= read -r _at; do keep_link "$_at"; done < "$WORK/links"
}

# Our command and the links to it go, and what stood at a link before comes back. The program stays for a later card.
_ours_goes() { # command
  _our_links "$1" > "$WORK/links"
  while IFS= read -r _at; do
    _off "link$_tab$_at" || return 1
    cat "$ON/made" "$ON/now" > "$WORK/stays" 2>/dev/null
    _kept_list=$WORK/stays
    _give_back_file "$_at" || return 1
  done < "$WORK/links"
  _off "file$_tab$OMA/bin/$1"
}

# Takes one thing and its line off both lists.
_off() { # line
  _take "$1" || return 1
  for _list in "$ON/made" "$ON/now"; do
    [ ! -f "$_list" ] || { _LINE=$1 awk '$0 != ENVIRON["_LINE"]' "$_list" > "$_list.new" && mv -f "$_list.new" "$_list"; } || return 1
  done
}

_link_in_place() {
  link_to_ours "$1" "$2" && did "laid the link $(_short "$1") to ~/.oma/bin/$2, in place of the one from npm"
}

# A lock of npm out of the lines of "packages". Without a second word it prints the package.json that belongs to it. All
# of them are named there: npm installs out of the lock alone only what somebody there asks for.
_npm_files() { # command, lock
  printf '%s\n' "$packages" | awk -v command="$1" -v lock="${2:-}" '
    NF == 3 {
      n++; name[n] = $1; version[n] = $2; sum[n] = $3
      needs = needs (needs == "" ? "" : ", ") "\"" $1 "\": \"" $2 "\""
    }
    END {
      root = "\"name\": \"loading-dock-" command "\", \"dependencies\": { " needs " }"
      if (!lock) { print "{ " root " }"; exit }
      printf "{ \"name\": \"loading-dock-%s\", \"lockfileVersion\": 3, \"requires\": true, \"packages\": {\n\"\": { %s }", command, root
      # Without the address npm asks the registry that this computer is set to, and still takes only what has that sum.
      for (i = 1; i <= n; i++) printf ",\n\"node_modules/%s\": { \"version\": \"%s\", \"integrity\": \"%s\" }", name[i], version[i], sum[i]
      print "\n} }"
    }'
}

# Beside the one that stands, so that a failure leaves that one.
_npm_install() { # command
  # A cut between the two renamings below has left the old one aside.
  [ -e "$PROGRAM" ] || [ ! -d "$PROGRAM.old" ] || mv "$PROGRAM.old" "$PROGRAM" || return 1
  _npm_files "$1" lock > "$CACHE/package-lock.json"
  [ ! -d "$PROGRAM/node_modules/$1" ] || ! cmp -s "$CACHE/package-lock.json" "$PROGRAM/package-lock.json" || return 0
  rm -rf "$PROGRAM.new"
  mkdir -p "$PROGRAM.new" && _npm_files "$1" > "$PROGRAM.new/package.json" && cp "$CACHE/package-lock.json" "$PROGRAM.new/" || return 1
  # What the person has set for their own installs stops this one. Their registry and proxy still count.
  if ! (cd "$PROGRAM.new" && npm_config_cache="$CACHE/npm" npm ci --global=false --location=project --before=null --min-release-age=null --omit=dev --ignore-scripts --no-audit --no-fund </dev/null > "$CACHE/npm.txt" 2>&1); then
    broken "npm did not install $1" "read $(_short "$CACHE/npm.txt") on $COMPUTER, then loading-dock up $COMPUTER"
    return 1
  fi
  rm -rf "$PROGRAM.old" && { [ ! -e "$PROGRAM" ] || mv "$PROGRAM" "$PROGRAM.old"; } && mv "$PROGRAM.new" "$PROGRAM" && rm -rf "$PROGRAM.old" || return 1
  did "installed $1 with npm"
}

launcher() {
  _name=$1
  shift
  _reach "command-$_name" "$(_plain_path)" "$@"
  [ -z "$_lacks" ] || _say_lacks "the command $_name"
  _lacks=
  {
    echo '#!/bin/sh'
    # Typed with its whole path it may run where nobody looks into this folder, and what it calls may lie here too.
    # The folder of a program that is named whole comes last, for what it starts by itself.
    _beside_it=
    [ -z "$_whole" ] || _beside_it=":'$(printf '%s' "${_whole%/*}" | sed "s/'/'\\\\''/g")'"
    case $1 in */* | sh | env) ;; *) printf 'PATH=$PATH:$HOME/.oma/bin%s\n' "$_beside_it" ;; esac
    printf 'exec'
    _place=0
    for _word; do
      _place=$((_place + 1))
      [ -z "$_whole" ] || [ $_place != $_at_word ] || _word=$_whole
      case $_word in *\'*) _word=$(printf '%s' "$_word" | sed "s/'/'\\\\''/g") ;; esac
      printf " '%s'" "$_word"
    done
    printf ' "$@"\n'
  } > "$CACHE/$_name.launcher"
  chmod +x "$CACHE/$_name.launcher"
  [ -z "$LOOK" ] || echo "$_name" >> "$WORK/brings"
  _beside=
  if [ -n "$LOOK$TAKES" ] && [ ! -e "$OMA/bin/$_name" ]; then
    _at=$(command -v "$_name") || _at=
    case $_at in
      /*)
        _named=
        ! _is_named command "$(_short "$_at")" || _named=yes
        if [ -n "$_named" ] || _does_the_same "$_at" "$@"; then
          if [ -n "$LOOK" ]; then
            [ -n "$_named" ] || see same command "$(_short "$_at")"
            _note "file$_tab$OMA/bin/$_name"
            return 0
          fi
          [ -n "$_named" ] || _take_row "command$_tab$(_short "$_at")$_tab"
        fi
        _beside=" (before the one at $(_short "$_at"), which stays)" ;;
    esac
  fi
  _changed=$CHANGED
  _lay command "$CACHE/$_name.launcher" ".oma/bin/$_name" || return 1
  [ "$_stands" != new ] || CHANGED=$_changed
  _beside=
}

# Whether a command in another folder is our launcher, or leads to a file that it names. Ours is laid beside it.
_does_the_same() {
  _at=$1
  shift
  as_laid "$CACHE/$_name.launcher"
  ! cmp -s "$_at" "$_from" || return 0
  for _word; do
    case $_word in /*) [ ! -f "$_word" ] || [ ! "$_word" -ef "$_at" ] || return 0 ;; esac
  done
  return 1
}

# taken <command> [version of ours] [the commands that come with it]
# Whether this computer has a command of that name from somebody else. With a version, ours could stand in for it: "plan"
# shows a sign, and after a yes it is not taken any more, so the script goes on and lays ours. Theirs stays where it is.
taken() {
  _at=$(command -v "$1") || {
    # What another plugin brings before this one is taken by then.
    [ -z "$LOOK" ] || printf '%s\n' "$1" ${3:-} >> "$WORK/asked"
    return 1
  }
  ! _listed "file$_tab$_at" || return 1
  if [ -n "${2:-}" ] && ! _others_renew "$_at"; then
    _offered "$@"
    return
  fi
  _is_used "$1"
}

_is_used() { [ -z "$LOOK" ] || grep -qsF "used${_tab}command$_tab$1 at " "$WORK/seen" || see used command "$1 at $(_short "$_at")"; }

# Whether the system's packages or Homebrew brought a command, which renew it. Not what npm put beside theirs, nor what
# lies in ~/.oma.
_others_renew() {
  case $1 in "$OMA"/*) return 0 ;; /*) ;; *) return 0 ;; esac
  case $(_behind "$1") in
    */Cellar/* | */Caskroom/* | /nix/*) return 0 ;;
    */node_modules/* | /usr/local/*) return 1 ;;
    /usr/* | /bin/* | /sbin/* | /opt/local/* | /snap/*) return 0 ;;
    *) return 1 ;;
  esac
}

# The yes is noted with the commands before ours is laid, so it holds after a cut too, and "takes" names them.
_offered() { # command, version of ours, the commands that come with it
  _theirs=$(_short "$_at")
  ! grep -qsF "command$_tab$_theirs$_tab" "$ON/taken" || return 1
  if [ -z "$LOOK" ]; then
    # The next "plan" looks here again for the sign, also when nothing else has changed.
    _agreed command "$_theirs" || { : > "$ON/offers"; return 0; }
  else
    ! grep -qsxF "row${_tab}command$_tab$_theirs" "$WORK/seen" || return 1
    _has=$(_version_of "$1" "$_at")
    # Nobody is asked whether agents shall get an older one than the person has.
    if _is_older "$2" "$_has"; then _is_used "$1"; return 0; fi
    _comes="$2${3:+, with $(printf '%s' "$3" | sed 's/ / and /g')}"
    printf 'offer\tcommand\t%s\t%s\n' "$_theirs" "$1${_has:+ $_has} at $_theirs (ours would be $_comes)" >> "$WORK/seen"
    printf '%s\n' "$NAME" "command $_theirs" "$_has" "$_comes" | _signed
    grep -qsxF "$(sed -n "\$s/^sign$_tab//p" "$WORK/seen")" "$PART/signs" || return 0
  fi
  for _one in "$1" ${3:-}; do
    _at=$(command -v "$_one") && ! _listed "file$_tab$_at" && ! _others_renew "$_at" || continue
    if [ -n "$LOOK" ]; then printf 'row\tcommand\t%s\n' "$(_short "$_at")" >> "$WORK/seen"
    else _take_row "command$_tab$(_short "$_at")$_tab"
    fi
  done
  return 1
}

# What a command says of its version, or nothing. It is asked with a home of its own and without what this session knows, so
# it writes nothing here. One in Python would take seconds, and has it beside itself.
_version_of() { # command, path
  _real=$(_behind "$2")
  for _info in "${_real%/bin/*}"/lib/python*/site-packages/"$1"-[0-9]*.dist-info; do
    [ -d "$_info" ] || continue
    _info=${_info##*/"$1"-}
    printf '%s' "${_info%.dist-info}"
    return 0
  done
  case $(head -c 200 "$_real" 2>/dev/null | LC_ALL=C tr -d '\000' | LC_ALL=C sed -n 1p) in '#!'*python*) return 0 ;; esac
  (cd "$WORK/look" && exec env -i HOME="$WORK/look" PATH="$PATH" COREPACK_ENABLE_NETWORK=0 "$2" --version) > "$WORK/version" 2>/dev/null </dev/null &
  _number=$!
  (_stops_after_20 $_number -9) >/dev/null 2>&1 &
  wait $_number 2>/dev/null || :
  _call_off $!
  _version_in < "$WORK/version"
}

# Whether the first version is before the second. What has no numbers is not.
_is_older() {
  awk -v one="$1" -v two="$2" 'BEGIN {
    if (one !~ /^[0-9]/ || two !~ /^[0-9]/) exit 1
    n = split(one, a, "."); m = split(two, b, ".")
    for (i = 1; i <= n || i <= m; i++) if (a[i] + 0 != b[i] + 0) exit !(a[i] + 0 < b[i] + 0)
    exit 1
  }'
}

# is_older <version> <version>   the same, also for a text with a version in it.
is_older() { _is_older "$(_as_version "$1")" "$(_as_version "$2")"; }
_as_version() { case $1 in [0-9]*) printf '%s' "$1" ;; *) printf '%s\n' "$1" | _version_in ;; esac; }

# The first version in a text.
_version_in() { LC_ALL=C awk 'match($0, /[0-9]+\.[0-9]+(\.[0-9]+)*/) { print substr($0, RSTART, RLENGTH); exit }'; }
