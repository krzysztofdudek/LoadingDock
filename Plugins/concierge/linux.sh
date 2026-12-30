computers="field$_tab$CONFIG/config.json${_tab}computers"
from=https://github.com/krzysztofdudek/Concierge
unit_file=$HOME/.config/systemd/user/concierge.service
taking=

# "serve" reads from config.json who may ask, so whoever is no longer in "hosts" loses the browser at once.
withdraw() {
  taking=
  ! in_place || taking=yes
  forget_old_serve
  _listed "service${_tab}concierge" || _listed "$computers" || return 0
  if unread; then
    # "serve" goes on with what it read last. Where the card names others by now, it would keep in whoever is out.
    if [ -n "$may" ]; then
      act "" _service_off concierge
      broken "$(_short "$CONFIG/config.json") $(_why_unread "$CONFIG/config.json"), and the card says with may what a computer may ask, so concierge serve does not run until the file is mended" "mend the file with the person, then loading-dock up $COMPUTER"
    elif _listed "$computers" && { ! was hosts >/dev/null || [ "$(was hosts)" != "$hosts" ] || [ "$(was may)" != "$may" ] || [ "$COMPUTER" != "$laptop" ]; }; then
      act "" _service_off concierge
      broken "$(_short "$CONFIG/config.json") $(_why_unread "$CONFIG/config.json"), and hosts, may or laptop on the card is another one by now, so concierge serve does not run until the file is mended" "mend the file with the person, then loading-dock up $COMPUTER"
    else _unreadable "$CONFIG/config.json"
    fi
    return 1
  fi
  who_may_ask || :
  if [ -n "$allowed" ]; then let_in; else act "" nobody_asks; fi
}

unread() { ! _get field "$CONFIG/config.json" computers >/dev/null 2>&1; }

up() {
  refused=
  taking=
  # One that another tool laid into our own folder is taken over. One that the person installed elsewhere stays theirs.
  if in_place; then taking=yes
  elif taken concierge; then
    theirs
    [ -z "$LOOK" ] || { waits "$(not_by_the_card)"; theirs_is_limited; }
    return 0
  fi
  # What "off" put aside, since the config folder goes with the plugin.
  if [ -f "$DATA/config.json" ] && [ ! -f "$CONFIG/config.json" ]; then act "" config_back; fi
  if [ -z "$LOOK$taking" ] && unread; then _unreadable "$CONFIG/config.json"; return 1; fi
  who_may_ask || refused=yes
  [ -z "$LOOK" ] || unlimited_now
  if [ -n "$taking" ]; then
    if [ -n "$refused" ] || ! take_in; then not_yet; return 1; fi
  fi
  if [ -n "$allowed" ] && { [ -z "$taking" ] || ! unread; }; then
    # A look goes on, so that "plan" says all of it at once.
    let_in || { [ -n "$LOOK" ] && [ -n "$taking" ]; } || return 1
  fi
  [ -z "$refused" ] || return 1
  [ -n "$LOOK" ] || [ -z "$limited" ] || card_knows_may || return 1
  fetch "$from" "$version"
  forget_old_serve
  act "" dependencies || return 1
  [ "$COMPUTER" != "$laptop" ] || act "" chromium || return 1
  lay_command || return 1
  if [ "$COMPUTER" = "$laptop" ]; then on_laptop || return 1; else fields "$CONFIG/config.json" browser '"elsewhere"' || return 1; fi
  # Last: on a computer with no agent program yet it fails, and the rest has to stand all the same.
  plugin_for_agents
  [ -n "$LOOK" ] || rm -f "$ON/moving"
}

# --- one that another tool laid into our folder -------------------------------------------------------------------------
# Its program, packages, browsers and profiles stay as they lie. Its service and its command go after a yes, are kept, and do
# not come back with "off". "moving" beside the list says until the end of "up" to what the yes was, so that a cut needs none
# again, and "moving.away" which service was stopped for ours, so that it is laid back when ours does not start.

is_claimed() { at_commit "$PLACE/program" >/dev/null; }

leads_in() {
  [ "$1" -ef "$PLACE/program/bin/concierge.mjs" ] || { [ -f "$1" ] && LC_ALL=C grep -qsF '.oma/concierge/program' "$1"; }
}

# Whether one stands here, or is half taken over. Sets their_command to its command, or to nothing.
in_place() {
  their_command=$(_on_path concierge "$(printf '%s' "$PATH" | tr ':' '\n' | grep -vxF "$OMA/bin" | paste -s -d : -)") || their_command=
  [ -z "$their_command" ] || leads_in "$their_command" || leads_to_ours "$their_command" concierge || {
    [ -f "$ON/moving" ] || return 1
    their_command=
  }
  # Where the folder is not the person's to write, it leads to the same program anyway.
  if [ -n "$their_command" ] && { leads_to_ours "$their_command" concierge || [ ! -w "${their_command%/*}" ]; }; then their_command=; fi
  [ ! -f "$ON/moving" ] || return 0
  [ -f "$PLACE/program/bin/concierge.mjs" ] && [ ! -L "$PLACE/program" ] && ! is_claimed
}

# Nothing of it is ours yet, so "off" must leave all of it.
not_yet() { [ -n "$LOOK" ] || is_claimed || [ -f "$ON/moving" ] || : > "$ON/never"; }

has_yes() { grep -qsxF "$1" "$ON/moving"; }

# Changes nothing before all of it fits.
take_in() {
  own_at= card_at=
  for one in program config cache; do knows "$PLACE/$one"; done
  is_claimed || program_fits || return 1
  config_fits || return 1
  serve_fits || return 1
  if [ -n "$LOOK" ]; then
    stands file "$(_short "$PLACE/program")"
    [ ! -f "$CONFIG/config.json" ] || stands file "$(_short "$CONFIG/config.json")"
    say_what_comes
    return 0
  fi
  {
    cat "$ON/moving" 2>/dev/null
    [ -z "$their_command" ] || ! _agreed command "$(_short "$their_command")" || echo command
    [ -z "$serve_name" ] || ! _agreed service "$serve_name" || echo service
  } > "$ON/moving.new" && mv -f "$ON/moving.new" "$ON/moving" || return 1
  is_claimed || claim || return 1
  taken_over file "$(_short "$PLACE/program")"
  # Without words behind it "plan" does not name it among what goes with the plugin.
  [ ! -f "$CONFIG/config.json" ] || _take_row "file$_tab$(_short "$CONFIG/config.json")$_tab"
}

# From here on it counts as brought by us, at the commit that it has.
claim() {
  [ ! -f "$PLACE/program/node_modules/playwright-core/cli.js" ] || echo "$own_at" > "$CACHE/installed" || return 1
  if [ "$own_at" = "$card_at" ]; then cat "$CACHE/plugin.commit"
  else
    printf '%s\n%s\n' "$own_at" "$own_at"
    git --git-dir="$PAST" -c core.quotePath=off ls-tree -r --name-only "$own_at" 2>/dev/null </dev/null
  fi > "$PLACE/program.commit.half" && [ "$(sed -n '3,$p' "$PLACE/program.commit.half" | grep -c .)" != 0 ] &&
    mv -f "$PLACE/program.commit.half" "$PLACE/program.commit"
}

# Whether the maker's files are those of the commit on the card or of an earlier one. Sets own_at to it.
program_fits() {
  program=$PROGRAM
  PROGRAM=$CACHE/plugin
  ended=0
  fetch "$from" "$version" && at_commit >/dev/null && is_of_the_maker || ended=1
  PROGRAM=$program
  return $ended
}

is_of_the_maker() {
  set --
  for one in "$PROGRAM"/* "$PROGRAM"/.[!.]*; do
    case ${one##*/} in .git | '*' | '.[!.]*') ;; *) set -- "$@" "${one##*/}" ;; esac
  done
  card_at=$(at_commit)
  if own_at=$(_commit_with "$PLACE/program" "" HEAD "" "$@"); then
    # "claim" reads the list of an earlier one out of the history.
    [ "$own_at" = "$card_at" ] || past
    return
  fi
  own_at=
  # Without the history nobody can say more than that it is another one.
  past again || return 1
  later=$(_commit_with "$PLACE/program" "" --all "" "$@") || later=
  if [ -n "$later" ]; then way="its files are those of $later, which is not part of $version. Write that version for concierge on the card"
  else way="its files are those of no commit of Concierge, so somebody has changed them. Put them back as the maker has them, or take that Concierge off the way it came"
  fi
  in_the_way "On $COMPUTER another tool laid a Concierge into $(_short "$PLACE/program"), and $way. Until then it stays as it is, and nothing of the card holds for it" \
    program "$(_short "$PLACE/program")" || return 1
  if [ -n "$later" ]; then differs "it is at $later, which is not part of $version"
  else differs "$(for one; do
      diff -rq "$PLACE/program/$one" "$PROGRAM/$one" >/dev/null 2>&1 || { echo "$one is not as in $version, and all of it together is as in no other commit"; break; }
    done)"
  fi
}

config_fits() {
  its=$(_short "$CONFIG/config.json")
  if unread; then
    in_the_way "On $COMPUTER $its $(_why_unread "$CONFIG/config.json"). Mend it with the person" file "$its" || return 1
    differs "it $(_why_unread "$CONFIG/config.json")"
    return 0
  fi
  [ "$COMPUTER" = "$laptop" ] || return 0
  if [ "$(_plain "$(_get field "$CONFIG/config.json" browser)")" = '"elsewhere"' ]; then
    in_the_way "On $COMPUTER the field browser in $its is \"elsewhere\", and the card names $COMPUTER as laptop, where the browser runs. Take the field out, or name the other computer as laptop" field "$its" browser || return 1
    differs "it is \"elsewhere\" there, and the card has the browser on $COMPUTER"
  fi
  if [ -z "$allowed" ] && by_hand; then
    in_the_way "$(who_is_named). Until then the Concierge that stands there goes on as it is" field "$its" computers || return 1
    differs "it names who may use the browser, and the card names nobody"
  fi
}

# --- its service ---

service_files() { find "$HOME/.config/systemd/user" -maxdepth 1 -name '*.service' 2>/dev/null; }
service_name() { one_name=${1##*/}; printf '%s\n' "${one_name%.service}"; }
main_process() { systemctl --user show -p MainPID --value "$1" 2>/dev/null || :; }
start_theirs() { _start_again "$1" "$3"; }
# Whether a browser ends when the service does. Without KillMode=process systemd ends all that the service ever started.
goes_with() { # service, number of the browser
  LC_ALL=C grep -qsF "/$1.service" "/proc/$2/cgroup" && [ "$(systemctl --user show -p KillMode --value "$1" 2>/dev/null)" != process ]
}
keep_browser() { printf '%s' "Put KillMode=process under [Service] in $(_short "$1") and type systemctl --user daemon-reload. That closes nothing"; }

# The words of a unit or a plist on one line, without what stands around them.
words_of() {
  tr '\n\t' '  ' < "$1" 2>/dev/null | _HOME=$HOME LC_ALL=C awk '{
    gsub(/<[^>]*>/, " "); gsub(/["\047]/, " ")
    n = split("%h ${HOME} $HOME", form, " ")
    for (i = 1; i <= n; i++) while ((at = index($0, form[i])) > 0) $0 = substr($0, 1, at - 1) ENVIRON["_HOME"] substr($0, at + length(form[i]))
    while ((at = index($0, " ~/")) > 0) $0 = substr($0, 1, at) ENVIRON["_HOME"] substr($0, at + 2)
    gsub(/  +/, " ")
    print
  }'
}

# Every service of somebody else that runs "concierge serve" out of our folder: its name and its file, a line each. The names
# of those that call another word of it come into "callers", and of both those that a link to our command would break into "by-node".
their_serves() {
  : > "$WORK/callers"
  : > "$WORK/by-node"
  service_files > "$WORK/units"
  while IFS= read -r file; do
    ! _listed "file$_tab$file" || continue
    called=$(words_of "$file" | called_by ' serve')
    if [ -z "$called" ]; then
      called=$(words_of "$file" | called_by '')
      [ -n "$called" ] && is_this_one "$called" || continue
      service_name "$file" >> "$WORK/callers"
      ! breaks_by_link "$file" || service_name "$file" >> "$WORK/by-node"
      continue
    fi
    is_this_one "$called" || continue
    ! breaks_by_link "$file" || service_name "$file" >> "$WORK/by-node"
    printf '%s\t%s\n' "$(service_name "$file")" "$file"
  done < "$WORK/units" > "$WORK/serves"
}

called_by() { LC_ALL=C sed -nE "s#(^|.*[ =])([^ =]*concierge(\.mjs)?)$1( .*)?\$#\2#p"; }
is_this_one() { case $1 in concierge) ;; /*) leads_in "$1" ;; *) false ;; esac; }

# Whether a service hands the command to node. Ours is a script of the shell, which node cannot read. The program itself goes on.
breaks_by_link() {
  case $called in "$PLACE/program"/*) return 1 ;; /*) [ -w "${called%/*}" ] || return 1 ;; *) return 1 ;; esac
  words_of "$1" | _CALLED=$called LC_ALL=C awk '{
    for (i = 2; i <= NF; i++) if ($i == ENVIRON["_CALLED"]) {
      at = i - 1
      while (at > 1 && $at ~ /^-/) at--
      if ($at ~ /(^|\/)node[^\/]*$/) found = 1
    }
  } END { exit !found }'
}

# The browsers that run out of our folder, a number each. Their helpers carry --type=, or no profile.
browsers_run() {
  ps -u "$(id -u)" -ww -o pid= -o ppid= -o args= 2>/dev/null | _IN=$PLACE/program/browsers/ awk 'index($0, ENVIRON["_IN"]) && / --user-data-dir=/ && !/ --type=/ { print $1 }'
}

# A "concierge serve" out of our folder that neither their service nor ours started, a line each. One that names its program
# by a short path counts too, because nobody can tell whose it is.
serves_beside() {
  ps -u "$(id -u)" -ww -o pid= -o ppid= -o args= 2>/dev/null |
    awk -v main="$(main_process concierge)" -v other="$([ -z "$serve_name" ] || main_process "$serve_name")" '
      { above[$1] = $2 }
      {
        at = $4 == "serve" ? 3 : ($5 == "serve" && $3 ~ /(^|\/)node[^\/]*$/) ? 4 : 0
        if (at && $at ~ /(^|\/)concierge(\.mjs)?$/) { number[++n] = $1; path[n] = $at }
      }
      END {
        for (i = 1; i <= n; i++) {
          at = number[i]
          own = 0
          for (steps = 0; at > 1 && steps < 50; steps++) { if (at == main || at == other) own = 1; at = above[at] }
          if (!own) print number[i] "\t" path[i]
        }
      }' > "$WORK/beside"
  while IFS=$_tab read -r number path; do
    # Its command may be gone by now while it runs.
    case $path in
      "$HOME"/*) [ ! -e "$path" ] || leads_in "$path" || continue ;;
      /*) leads_in "$path" || continue ;;
    esac
    printf '%s\t%s\n' "$number" "$path"
  done < "$WORK/beside"
}

# Sets serve_name and serve_file to their service, or to nothing.
serve_fits() {
  serve_name= serve_file=
  their_serves
  while IFS= read -r one; do
    in_the_way "On $COMPUTER the service $one starts Concierge with node in front of its command. That place gets a link to ours, a script of the shell, which node cannot read. Have that service call the command without node, or name $(_short "$PLACE/program/bin/concierge.mjs") behind node. Let the browser run meanwhile" program "node in the service $one" || return 1
    differs "it would break, because the command becomes a script of the shell. It has to call the command itself, or $(_short "$PLACE/program/bin/concierge.mjs") behind node"
  done < "$WORK/by-node"
  if [ "$(grep -c . "$WORK/serves")" -gt 1 ]; then
    names=$(cut -f 1 "$WORK/serves" | paste -s -d , - | sed 's/,/, /g')
    in_the_way "On $COMPUTER more than one service runs concierge serve: $names. Leave the one that runs, and take the others off" program "concierge serve" || return 1
    differs "these services start it: $names"
    return 0
  fi
  IFS=$_tab read -r serve_name serve_file < "$WORK/serves" || :
  serves_beside > "$WORK/alone"
  if [ -s "$WORK/alone" ]; then
    IFS=$_tab read -r number path < "$WORK/alone"
    in_the_way "On $COMPUTER the process $number runs concierge serve, and no service that Loading Dock knows started it. End it and what starts it. Browsers go on without it" program "the process $number" || return 1
    differs "it is a concierge serve that would run beside ours: $path"
  fi
  [ -n "$serve_name" ] || return 0
  if [ "$COMPUTER" != "$laptop" ]; then
    in_the_way "On $COMPUTER the service $serve_name runs concierge serve, and the card names $laptop as laptop, the only computer where it runs. Name $COMPUTER there, or take that service off" program "concierge serve of $serve_name" || return 1
    differs "the card has the browser on $laptop"
  fi
  for one in CONCIERGE_HOME CONCIERGE_BROWSERS; do
    # shellcheck disable=SC1087
    is=$(words_of "$serve_file" | sed -n "s/.*$one[ =]*\([^ ]*\).*/\1/p")
    want=$PLACE
    [ $one = CONCIERGE_HOME ] || want=$PLACE/program/browsers
    if [ -n "$is" ] && [ "$is" != "$want" ] && ! [ "$is" -ef "$want" ]; then
      in_the_way "On $COMPUTER the service $serve_name works with another folder than ours, because it sets $one. Take that line out, or take concierge off the card" program "$one of $serve_name" || return 1
      differs "it is $(_short "$is"), and ours is $(_short "$want")"
    fi
  done
  if [ "$serve_file" = "$unit_file" ] && [ -d "$serve_file.d" ]; then
    in_the_way "On $COMPUTER further lines for the service $serve_name lie in $(_short "$serve_file.d"), and would count for ours too. Move that folder away" folder "$(_short "$serve_file.d")" || return 1
    differs "its lines would count for our service too"
  fi
  browsers_stay
}

browsers_stay() {
  for number in $(browsers_run); do
    goes_with "$serve_name" "$number" || continue
    in_the_way "On $COMPUTER the browser $number would close with the service $serve_name, and a sign-in could be lost. $(keep_browser "$serve_file"). Then loading-dock plan $COMPUTER" program "the browser $number" || return 1
    differs "it would close with the service $serve_name, which started it. $(keep_browser "$serve_file")"
  done
}

# Only the names: a value may be a secret.
sets_itself() {
  sed -n 's/^[[:space:]]*Environment[[:space:]]*=//p; s/^[[:space:]]*\(EnvironmentFile\)[[:space:]]*=.*/\1=/p' "$1" | tr -d "\"'" | tr ' ' '\n' |
    sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=.*/\1/p'
}

say_what_comes() {
  waits "Before this up, stop the other tool on $COMPUTER from laying Concierge, its command and its service, or it puts them back. Leave its service and the browser running"
  if [ -n "$(browsers_run)" ]; then goes_on="A browser that runs goes on with its sign-ins"; else goes_on="No browser runs now"; fi
  act "no change to node_modules, browsers and data, which stay as they lie. $goes_on" :
  [ ! -d "$PROGRAM/.git" ] || act "the history in $(_short "$PROGRAM/.git") goes. The note of the commit beside the program takes its place" :
  [ "$own_at" = "$card_at" ] || act "Concierge $version in place of $own_at, as with every new version. That closes no browser: one that runs goes on, and has the new version when it is opened again" :
  callers=$(paste -s -d , "$WORK/callers" | sed 's/,/, /g')
  [ -z "$callers" ] || act "no change to what else calls concierge and goes on: the service $callers" :
  [ -z "$limited" ] || act "$limited may ask nothing until the concierge serve of Loading Dock runs, which keeps to may" :
}

# Takes theirs away, once all else is ready. Then "up" starts ours right behind it.
serve_goes() {
  if [ -n "$LOOK" ]; then
    if ! has_yes service; then
      in_the_way "On $COMPUTER the service $serve_name runs the concierge serve that stood there before" service "$serve_name"
      differs "it would go, and ours comes in its place. That is the last step, when all else is ready. What another computer asks in these seconds fails, and browsers go on"
      differs "when ours does not start, the old one is laid back and started"
      differs "it is kept, and does not come back when concierge goes"
      loses=$(sets_itself "$serve_file" | grep -vx PATH | LC_ALL=C sort -u | paste -s -d , - | sed 's/,/, /g')
      [ -z "$loses" ] || differs "it sets $loses for itself, and ours would not"
      differs "ours finds programs, such as one that alarm names, only in $(_plain_path | sed "s|$HOME|~|g; s/:/, /g")"
      if _above=$(_link_above "$serve_file"); then _no_yes_behind_a_link
      elif ! _cannot_be_kept "$serve_file"; then _sign_link "$serve_file" nothing
      fi
    fi
    return 0
  fi
  has_yes service || return 1
  ! _service_waits concierge || return 1
  browsers_stay || return 1
  _hold_as later "$serve_file" "files$serve_file" || { _not_kept "$serve_file"; return 1; }
  # One that a cut has left stopped still counts as it stood before.
  [ -f "$ON/moving.away" ] || {
    printf '%s\n' "$serve_name" "$serve_file" "$(_service_state "$serve_name")" "$_held" > "$ON/moving.new" && mv -f "$ON/moving.new" "$ON/moving.away"
  } || return 1
  _lost=lost
  _replaced service "$serve_name"
  _lost=
  _service_off "$serve_name"
  if _service_runs "$serve_name"; then
    broken "the service $serve_name that stood on $COMPUTER does not end, so ours was not started beside it" "end it, then loading-dock up $COMPUTER"
    return 1
  fi
  rm -f "$serve_file" || return 1
  did "took away $(_short "$serve_file"), which stood here before. It is kept, and does not come back by itself"
}

# Ours does not run, so theirs comes back, and the next "plan" asks for the yes to it anew.
serve_comes_back() {
  { IFS= read -r back_name && IFS= read -r back_file && IFS= read -r back_state && IFS= read -r back_kept; } < "$ON/moving.away" || return 1
  _service_off concierge
  [ ! -f "$unit_file" ] || rm -f "$unit_file"
  for list in "$ON/now" "$ON/made"; do
    [ ! -f "$list" ] || { _A="service${_tab}concierge" _B="file$_tab$unit_file" awk '$0 != ENVIRON["_A"] && $0 != ENVIRON["_B"]' "$list" > "$list.new" && mv -f "$list.new" "$list"; }
  done
  if ! _whole_copy "$back_kept" "$back_file"; then
    broken "the concierge serve of Loading Dock did not start, and the service $back_name of before could not be laid back. It lies in $(_short "$back_kept")" "copy it to $(_short "$back_file") and start it, or loading-dock up $COMPUTER"
    return 1
  fi
  start_theirs "$back_name" "$back_file" "$back_state"
  _ROW="service$_tab$back_name$_tab" awk 'index($0, ENVIRON["_ROW"]) != 1' "$ON/taken" > "$ON/taken.new" && mv -f "$ON/taken.new" "$ON/taken"
  { grep -vx service "$ON/moving" || :; } > "$ON/moving.new" && mv -f "$ON/moving.new" "$ON/moving"
  rm -f "$ON/moving.away"
  again="the service $back_name of before stands there again as it was"
  case $back_state in *runs*) _service_runs "$back_name" || again="the service $back_name of before is laid back, and does not start either" ;; esac
  broken "the concierge serve of Loading Dock did not start, and $again${limited:+. $limited may ask nothing until ours runs}" "read why ours stopped, then loading-dock plan $COMPUTER, which shows the sign for $back_name again"
}

# --- its command ---

lay_command() {
  set -- concierge node "$PROGRAM/bin/concierge.mjs"
  # Else a look would say that theirs stays.
  if [ -n "$LOOK" ] && [ -n "$their_command" ]; then (_searched=$PATH; PATH=/usr/bin:/bin; launcher "$@"); else launcher "$@"; fi
  _made | sed -n "s/^link$_tab//p" > "$WORK/links.laid"
  while IFS= read -r one; do
    if [ -n "$LOOK" ]; then _note "link$_tab$one"; else keep_link "$one"; fi
  done < "$WORK/links.laid"
  [ -n "$taking" ] && [ -n "$their_command" ] || return 0
  its=$(_short "$their_command")
  if [ -z "$LOOK" ]; then
    has_yes command || return 0
    _hold_as later "$their_command" "files$their_command" || { _not_kept "$their_command"; return 1; }
    _lost=lost
    _replaced command "$its"
    _lost=
    link_to_ours "$their_command" concierge || return 1
    did "laid the link $its to ~/.oma/bin/concierge in the place of the command that stood here before, which is kept and does not come back by itself"
    return
  fi
  if has_yes command; then _note "link$_tab$their_command"; return; fi
  in_the_way "On $COMPUTER $its starts the Concierge that stood there before" command "$its"
  differs "it would go. In its place comes a link to ours, ~/.oma/bin/concierge, so that open conversations still find it"
  differs "it is kept, and does not come back when concierge goes"
  if _above=$(_link_above "$their_command"); then _no_yes_behind_a_link
  elif ! _cannot_be_kept "$their_command"; then _sign_link "$their_command" nothing
  fi
}

# --- who may ask --------------------------------------------------------------------------------------------------------

# Sets for config.json: allowed to who may ask, open to those of them without a "may", and limited to the names of the others.
# Fails at a line that cannot be, and then the others are in it all the same. Whose "may" cannot be is not in it.
who_may_ask() {
  allowed= open= limited= names= barred= stray=
  [ "$COMPUTER" = "$laptop" ] || return 0
  ended=0
  names=$(printf '%s\n' "$hosts" | sed -n 's/^\([^=][^=]*\)=.*/\1/p')
  read_may || ended=1
  one_computer_once || ended=1
  seen='|'
  while IFS= read -r one; do
    [ -n "$one" ] || continue
    if no_name "$one" "${one%%=*}" || printf '%s\n' "$one" | LC_ALL=C grep -q '[[:cntrl:]]' || ! printf '%s\n' "$one" | LC_ALL=C grep -qE '^[^=]+=[^-: ][^: ]*: *[a-z0-9][a-z0-9-]*( *, *[a-z0-9][a-z0-9-]*)* *$'; then
      name=${one%%=*}
      line="the line for $name"
      ! no_name "$one" "$name" || line="a line"
      broken "$line in the setting hosts is not written as it has to be" "write each as name=the word after ssh: profiles, such as Attic=attic: garden, studio"
      ended=1
      continue
    fi
    name=${one%%=*}
    rest=${one#*=}
    case $seen in *"|$name|"*) broken "the setting hosts names $name twice" "write all its profiles in one line"; ended=1; continue ;; esac
    seen="$seen$name|"
    case $barred in *"|$name|"*) continue ;; esac
    limit=$(may_of "$name")
    [ -n "$limit" ] || [ -z "$stray" ] || continue
    profiles=
    for profile in $(printf '%s\n' "${rest#*:}" | tr ',' ' '); do profiles="$profiles${profiles:+, }$(quoted "$profile")"; done
    entry="$(quoted "$name"): {\"ssh\": $(quoted "${rest%%:*}"), \"profiles\": [$profiles]${limit:+, \"may\": $limit}}"
    allowed="$allowed${allowed:+, }$entry"
    if [ -n "$limit" ]; then limited="$limited${limited:+, }$name"; else open="$open${open:+, }$entry"; fi
  done <<HOSTS
$hosts
HOSTS
  return $ended
}

# Sets barred to the computers whose "may" cannot be, and stray when nobody can tell for whom one is meant.
read_may() {
  wrong=0
  barred='|'
  told='|'
  [ -n "$may" ] || return 0
  while IFS= read -r one; do
    name=${one%%=*}
    ! no_name "$one" "$name" || name=
    if [ -z "$name" ]; then
      broken "an entry of the setting may does not begin with the name of a computer and =, so no computer without a may of its own gets in" "write it as Booth={\"scripts\": {\"new-tools\": []}}"
      stray=yes
    elif ! printf '%s\n' "$names" | grep -qxF -- "$name"; then
      broken "the setting may names $name, and hosts does not. Another computer may be meant, so none without a may of its own gets in" "write the name as in hosts, or take the entry out of may"
      stray=yes
    else
      case $told in *"|$name|"*) broken "the setting may names $name twice, so $name does not get in" "write all that it may in one entry"; barred="$barred$name|"; wrong=1; continue ;; esac
      told="$told$name|"
      can_be_may "${one#*=}" && continue
      barred="$barred$name|"
    fi
    wrong=1
  done <<MAY
$may
MAY
  return $wrong
}

# Whether what stands before the first = of an entry is no name. With the = forgotten, that one may stand inside an address,
# and nobody is to read an address in a sentence.
no_name() { # entry, what stands before its =
  case $1 in *=*) ;; *) return 0 ;; esac
  case $2 in '' | *[\{\"/\\]*) return 0 ;; esac
  printf '%s\n' "$2" | LC_ALL=C grep -q '[[:cntrl:]]'
}

# Two names with the same word after ssh are one computer, whatever user stands before it, and it would ask by the one without a "may".
one_computer_once() {
  _MAY=$may _HOSTS=$hosts awk 'BEGIN {
    n = split(ENVIRON["_MAY"], line, "\n")
    for (i = 1; i <= n; i++) if ((at = index(line[i], "=")) > 1) has[substr(line[i], 1, at - 1)] = 1
    n = split(ENVIRON["_HOSTS"], line, "\n")
    for (i = 1; i <= n; i++) {
      if ((at = index(line[i], "=")) < 2) continue
      name = substr(line[i], 1, at - 1)
      if (name ~ /[{"\/\\]/) continue
      word = substr(line[i], at + 1)
      sub(/:.*/, "", word)
      sub(/^.*@/, "", word)
      sub(/\.+$/, "", word)
      word = tolower(word)
      if (name in has) narrow[word] = 1; else wide[word] = 1
      names[word] = names[word] "|" name
    }
    for (word in narrow) if (word in wide) print names[word]
  }' > "$CACHE/shared"
  while IFS= read -r one; do
    pair=$(printf '%s\n' "${one#|}" | sed 's/|/ and /g')
    broken "the setting hosts gives $pair the same computer after ssh, and not each of them has a may, so none of them gets in" "name that computer once in hosts, or give each name its may"
    barred="$barred${one#|}|"
  done < "$CACHE/shared"
  [ ! -s "$CACHE/shared" ]
}

may_of() {
  while IFS= read -r one; do
    case $one in "$1="*) printf '%s\n' "${one#*=}"; break ;; esac
  done <<MAY
$may
MAY
}

# Whether Concierge would take it. It lets a computer ask nothing by one that it cannot read, and this says so before.
can_be_may() {
  printf '%s\n' "$1" > "$CACHE/may.json"
  if ! _is_json "$CACHE/may.json" 2>/dev/null; then
    broken "what the setting may says for $name is no JSON object, so $name does not get in" "write it as $name={\"scripts\": {\"new-tools\": []}}"
    return 1
  fi
  label='[A-Za-z0-9_-]+'
  port='(:([0-9]{1,4}|[1-5][0-9]{4}|6[0-4][0-9]{3}|65[0-4][0-9]{2}|655[0-2][0-9]|6553[0-5]))?'
  octet='(25[0-5]|2[0-4][0-9]|1[0-9][0-9]|[1-9]?[0-9])'
  site="\"https?://(\\*\\.)?$label(\\.$label)*$port/?\""
  word='"[A-Za-z0-9_][A-Za-z0-9_.-]*"'
  script="\"[^/\"\\\\]+\":\\[($word(,$word)*)?\\]"
  sites="\"sites\":\\[($site(,$site)*)?\\]"
  scripts="\"scripts\":\\{($script(,$script)*)?\\}"
  _plain "$1" > "$CACHE/may.json"
  # What ends in a number is an address of four numbers, or none.
  sed -E "s#\"https?://$octet(\\.$octet){3}$port/?\"#\"https://garden.example\"#g" "$CACHE/may.json" > "$CACHE/may.names"
  if ! LC_ALL=C grep -q '[[:cntrl:]]' "$CACHE/may.json" && LC_ALL=C grep -qE "^\\{($sites(,$scripts)?|$scripts(,$sites)?)?\\}\$" "$CACHE/may.json" &&
    ! LC_ALL=C grep -qE '[[,]"(out|wait|most|reads|asked-from-far|asked-from-far-may)"[],]|"\.\.?":\[' "$CACHE/may.json" &&
    ! LC_ALL=C grep -qiE '//([^"]*\.)?([0-9]+|0x[0-9a-f]*)(:[0-9]+)?/?"' "$CACHE/may.names" &&
    ! LC_ALL=C grep -qiE '//\*\.([^."]*|(ac|co|com|edu|gov|net|org)\.[a-z][a-z](:[0-9]+)?)/?"' "$CACHE/may.json"; then return 0; fi
  broken "Concierge would not take what the setting may says for $name, so $name does not get in" "write only \"sites\", each as https://garden.example or https://*.garden.example, and \"scripts\", each with the names of its arguments, [] for none"
  return 1
}

# A "serve" from before Concierge 0.5.0 passes over "may", and would let the computer ask all that its profiles show. So
# whoever has one is let in only while our own service runs and was started from a newer one, which "knows-may" says.
let_in() {
  everybody=$(as_it_stands "{$allowed}")
  if by_hand; then
    if [ "$(_plain "$everybody")" != "$standing" ]; then can_replace || return 1
    else
      knows_may || ! _listed "service${_tab}concierge" || act "" _service_off concierge
      fields "$CONFIG/config.json" computers "$everybody" || return 1
      # Before "up" takes it over it is still theirs.
      if [ -n "$LOOK" ] || ! _there "$computers"; then return 0; fi
    fi
  fi
  if [ -n "$limited" ] && ! knows_may; then
    everybody="{$open}"
    [ -n "$_withdraws" ] || ! _listed "service${_tab}concierge" || _told "$limited may ask nothing until a concierge serve that knows may has started"
  fi
  fields "$CONFIG/config.json" computers "$everybody"
}

knows_may() { [ -n "$LOOK" ] || { [ -f "$CACHE/knows-may" ] && has_may "$PROGRAM" && _service_runs concierge; }; }

forget_old_serve() { [ -n "$LOOK" ] || has_may "$PROGRAM" || rm -f "$CACHE/knows-may"; }

has_may() {
  has=$(_get field "$1/package.json" version 2>/dev/null | tr -d '"')
  [ -n "$has" ] && ! _is_older "$has" 0.5.0
}

# Before an older one takes the place of one that keeps to "may".
card_knows_may() {
  comes=$PROGRAM
  if ! _stands_at "$PROGRAM" "$version"; then
    _bring_commit "$from" "$version" || return 1
    comes=$_kept/tree
  fi
  has_may "$comes" || {
    broken "the setting may needs Concierge 0.5.0 or newer, and version on the card names an older one" "take version off the card, or name a newer commit"
    return 1
  }
}

# Whether the field that stands is one that somebody else wrote or changed. Sets standing to it.
by_hand() {
  standing=$(_plain "$(_get field "$CONFIG/config.json" computers)")
  [ -n "$standing" ] && ! _there "$computers"
}

holds_may() { case $standing in *'"'[mM][aA][yY]'":'* | *\\u*) ;; *) return 1 ;; esac; }

# Fails where a "may" stands in the field of somebody else, or on the card: neither is ever dropped, and no yes to a sign
# does it. "serve" ends when it could let somebody ask more than the card says.
can_replace() {
  holds_may || [ -n "$may" ] || return 0
  unlike= without=
  while IFS= read -r one; do
    [ -n "$one" ] || continue
    there=$(_plain "$(_get field "$CONFIG/config.json" "computers.\"$one\".may" 2>/dev/null)")
    limit=$(_plain "$(may_of "$one")")
    if [ -n "$there" ]; then [ "$there" = "$limit" ] || unlike="$unlike${unlike:+, }$one"
    elif [ -n "$limit" ] && [ -n "$(_get field "$CONFIG/config.json" "computers.\"$one\"" 2>/dev/null)" ]; then without="$without${without:+, }$one"
    fi
  done <<NAMES
$names
NAMES
  until=
  if [ -n "$taking" ] && ! _listed "service${_tab}concierge"; then until=". Until then the Concierge that stands there goes on as it is"
  elif [ -n "$may" ] || ! knows_may; then
    until=". Until then Loading Dock starts no concierge serve"
    if _listed "service${_tab}concierge"; then
      act "" _service_off concierge
      until=". Until then concierge serve does not run"
    fi
  fi
  field="On $COMPUTER the field computers in $(_short "$CONFIG/config.json")"
  [ -z "$without" ] || refuses "$field lets $without in without the may that the card gives, and Loading Dock did not write it so. Take the field out, then loading-dock up $COMPUTER writes it from the card$until"
  if [ -n "$unlike" ] || { [ -z "$without" ] && holds_may; }; then
    refuses "$field says with may what ${unlike:-one of its computers} may ask. Loading Dock did not write it, and the card says something else. Copy what stands there behind \"may\" into the setting may on the card, as name={…}, and see that hosts names the same computers and profiles. Or take the field out$until"
  elif [ -z "$without" ]; then
    refuses "$field is not what hosts and may on the card say, and Loading Dock did not write it. Take the field out, then loading-dock up $COMPUTER writes it from the card$until"
  fi
  return 1
}

# While something is still to be taken over the plugin waits before its first change.
refuses() {
  [ -n "$LOOK" ] && [ -n "$taking" ] || { waits "$1"; return 0; }
  in_the_way "$1" field "$(_short "$CONFIG/config.json")" computers
  differs "$1"
}

not_by_the_card() {
  printf '%s' "On $COMPUTER Concierge was installed by hand, with the command $(_short "$(command -v concierge)"), and stays as it is. Nothing of the card holds for it, neither hosts nor may, and Loading Dock starts no concierge serve"
}

# For a Concierge that the person installed, whose config.json is theirs. "status" says its version.
theirs_is_limited() {
  [ "$COMPUTER" = "$laptop" ] && [ -n "$may" ] || return 0
  who_may_ask || :
  open_there=
  has=$(concierge status 2>&1 | _version_in)
  while IFS= read -r one; do
    limit=$(_plain "$(may_of "$one")")
    [ -n "$limit" ] || continue
    if _is_older "${has:-0}" 0.5.0 || [ "$limit" != "$(_plain "$(_get field "$CONFIG/config.json" "computers.\"$one\".may" 2>/dev/null)")" ]; then open_there="$open_there${open_there:+, }$one"; fi
  done <<NAMES
$names
NAMES
  [ -z "$open_there" ] ||
    waits "On $COMPUTER Concierge was installed by hand, so Loading Dock does not apply may for $open_there. Write it as \"may\" into the entry under computers in $(_short "$CONFIG/config.json"), with Concierge 0.5.0 or newer, and start its concierge serve again. Until then that file alone says what $open_there may ask"
}

# The field as it stands, when it says the same in another order. Else what is given. With the same length and all that
# is given in it, there is room for nothing else.
as_it_stands() {
  stands=$(_get field "$CONFIG/config.json" computers) || :
  was=$(_plain "$stands")
  other=$(_plain "$1")
  if [ ${#was} = ${#other} ] && [ "$was" != "$other" ]; then
    printf '{"computers": %s}\n' "$1" > "$CACHE/computers.json"
    while IFS= read -r one; do
      [ -n "$one" ] || continue
      # A name that cannot be asked for would be nothing on both sides.
      [ -n "$(_get field "$CONFIG/config.json" "computers.\"$one\".ssh" 2>/dev/null)" ] || stands=
      for key in ssh profiles may; do
        key="computers.\"$one\".$key"
        [ "$(_plain "$(_get field "$CONFIG/config.json" "$key" 2>/dev/null)")" = "$(_plain "$(_get field "$CACHE/computers.json" "$key" 2>/dev/null)")" ] || stands=
      done
    done <<NAMES
$names
NAMES
  elif [ "$was" != "$other" ]; then stands=
  fi
  printf '%s\n' "${stands:-$1}"
}

# "plan" shows what stands on the card, and a may that is gone looks there like something that goes. So it names who has none.
unlimited_now() {
  while IFS= read -r one; do
    [ -n "$one" ] && [ -z "$(may_of "$one")" ] || continue
    case $open in *"$(quoted "$one"): {"*) act "$one without a may, so it may ask all that its profiles show" : ;; esac
  done <<NAMES
$names
NAMES
}

# "serve" reads config.json again and again, so it goes on without the field. A field that somebody else wrote there
# stays, and only the end of the service shuts out who it names.
nobody_asks() {
  ! _there "$computers" || _take "$computers"
  [ -z "$(_get field "$CONFIG/config.json" computers)" ] || _service_off concierge
}

# "serve" connects out to the others and runs the person's schedules. It runs without either, because they may name a
# schedule in config.json at any time. "schedules" and "alarm" there are theirs.
on_laptop() {
  if [ -z "$allowed" ] && named_by_hand; then return 0; fi
  # A window to sign in needs the desktop, and a browser goes on when the service ends.
  SERVICE_IN_DESKTOP=yes
  late=
  # Only one that starts now is surely the new one.
  if ! knows_may && has_may "$PROGRAM" && { [ -n "$limited" ] || [ "$CHANGED" = yes ]; }; then late=yes CHANGED=yes; fi
  if [ -n "$taking" ] && [ -n "$serve_name" ]; then
    serve_goes || return 1
    if [ -n "$LOOK" ] && { [ "$serve_file" = "$unit_file" ] || [ "$serve_name" = concierge ]; }; then
      _note "file$_tab$unit_file"
      _note "service${_tab}concierge"
      ! has_yes service || see new service concierge
      return 0
    fi
  fi
  if [ -z "$LOOK" ] && [ -f "$ON/moving.away" ]; then
    service concierge node "$PROGRAM/bin/concierge.mjs" serve || :
    runs concierge || { serve_comes_back || :; return 1; }
    rm -f "$ON/moving.away"
  else service concierge node "$PROGRAM/bin/concierge.mjs" serve
  fi
  [ -n "$late" ] || return 0
  if ! runs concierge; then
    [ -z "$limited" ] || waits "$limited may ask nothing yet, because the concierge serve of Loading Dock does not run on $COMPUTER. End another one that runs there, or sign in to its desktop, then loading-dock up $COMPUTER"
    return 0
  fi
  : > "$CACHE/knows-may"
  [ -z "$limited" ] || let_in
}

# Whether somebody else wrote who may ask into config.json, and says so.
named_by_hand() {
  by_hand || return 1
  waits "$(who_is_named). Until then concierge serve does not run"
}

who_is_named() {
  with=
  ! holds_may || with=", and copy what stands there behind \"may\" into the setting may, as name={…}"
  printf '%s' "On $COMPUTER the field computers in $(_short "$CONFIG/config.json") names who may use the browser, and Loading Dock did not write it. Name them in hosts on the card$with, or take the field out"
}

config_back() {
  mv "$DATA/config.json" "$CONFIG/config.json"
  did "put config.json back"
}

dependencies() {
  wanted=$(at_commit)
  [ "$(cat "$CACHE/installed" 2>/dev/null)" != "$wanted" ] || [ ! -d "$PROGRAM/node_modules" ] || return 0
  rm -f "$CACHE/installed"
  if ! (cd "$PROGRAM" && npm_config_cache="$CACHE/npm" npm ci --omit=dev --no-audit --no-fund </dev/null > "$CACHE/npm.txt" 2>&1); then
    broken "npm did not install what Concierge needs" "read $(_short "$CACHE/npm.txt") on $COMPUTER, then loading-dock up $COMPUTER"
    return 1
  fi
  echo "$wanted" > "$CACHE/installed"
  did "installed what Concierge needs"
}

# Fetched now and not at the first command, so that "check" can see whether the system has what it needs.
chromium() {
  # The installer deletes each Chromium that no installed version names. One that still runs goes with a later "up".
  spare=
  [ -z "$(browsers_run)" ] || spare=1
  before=$(ls "$PROGRAM/browsers" 2>/dev/null || :)
  if ! PLAYWRIGHT_SKIP_BROWSER_GC=$spare PLAYWRIGHT_BROWSERS_PATH="$PROGRAM/browsers" node "$PROGRAM/node_modules/playwright-core/cli.js" install --no-shell chromium </dev/null > "$CACHE/chromium.txt" 2>&1; then
    broken "Chromium did not come" "read $(_short "$CACHE/chromium.txt") on $COMPUTER, then loading-dock up $COMPUTER"
    return 1
  fi
  [ "$(ls "$PROGRAM/browsers" 2>/dev/null || :)" = "$before" ] || did "fetched Chromium"
}

# An agent program copies the whole folder of a plugin, and here that is the whole repository. So it gets a checkout
# of its own, without Chromium and the packages.
plugin_for_agents() {
  program=$PROGRAM
  PROGRAM=$CACHE/plugin
  fetch "$from" "$version"
  agent_plugin concierge
  PROGRAM=$program
}

# What only an administrator installs.
system_has_it() {
  missing=
  have ps || missing=ps
  for chrome in "$PROGRAM"/browsers/chromium-*/chrome-linux*/chrome; do
    [ -x "$chrome" ] || continue
    ! ldd "$chrome" 2>/dev/null | grep -q 'not found' || missing=libraries
  done
  [ -n "$missing" ] || return 0
  line="sudo $(_short "$(command -v node)") $(_short "$PROGRAM")/node_modules/playwright-core/cli.js install-deps chromium"
  # The package is called procps wherever there is apt-get, and install-deps knows no other system.
  have ps || line="sudo apt-get install -y procps && $line"
  waits "Type on $COMPUTER: $line"
  return 1
}

# On another computer "status" says whether the one with the browser answers. One that sleeps only waits.
check() {
  [ "$COMPUTER" != "$laptop" ] || system_has_it || return 0
  if [ "$COMPUTER" = "$laptop" ] && [ -z "$hosts" ] && ! taken concierge && named_by_hand; then return 0; fi
  if taken concierge; then
    _told "$(not_by_the_card)"
    theirs_is_limited
  fi
  ended=0
  said=$(concierge status 2>&1) || ended=$?
  # Its own words name sites.
  case $ended.$said in 1.*'ask nothing'*)
    whom=$COMPUTER
    if [ "$COMPUTER" = "$laptop" ]; then whom=$(printf '%s\n' "$said" | sed -n '1s/^[^"]*the computer "\([^"]*\)" may ask nothing.*/\1/p'); fi
    broken "On $laptop Concierge lets ${whom:-a computer} ask nothing, because of what stands in config.json there" "see hosts and may on the card of $laptop, then loading-dock up $laptop"
    return ;;
  esac
  case $ended in
    0) ;;
    3)
      # Its own words name config.json, which is written from the card.
      case $said in *'"computers"'*)
        waits "No computer with a browser has reached $COMPUTER yet. On the card of $laptop, under concierge, hosts has to name it: $COMPUTER=the word after ssh: profiles. Then loading-dock up $laptop. When it stands there already, see that $laptop is awake"
        return ;;
      esac
      waits "On $COMPUTER Concierge ${said#concierge * }" ;;
    *) broken "$(printf '%s\n' "$said" | head -n 1)" "concierge status on $COMPUTER says it again, with what mends it" ;;
  esac
}

# What "plan" says when the plugin is to go.
off_ends() {
  ! in_place && [ -n "$(browsers_run)" ] || return 0
  echo "closes the browser that runs. A sign-in that lasts only as long as the browser is lost"
}

off() {
  if in_place; then
    their_serves
    if ! is_claimed || [ -s "$WORK/serves" ]; then
      waits "The Concierge of another tool on $COMPUTER is not taken over whole, and its service still runs out of this folder. Put concierge back on the card and finish that, or take the other tool's Concierge off the way it came"
      return 1
    fi
  fi
  if taken concierge; then
    # Loading Dock deletes the settings and the program folder of a plugin that goes, and these serve one from elsewhere.
    if [ -f "$CONFIG/config.json" ] || [ -d "$PROGRAM/browsers" ]; then
      waits "Concierge was installed by hand on $COMPUTER. Take it off the way it came first"
      return 1
    fi
    undo
    return 0
  fi
  # First: the service stops, and config.json is as before, so that "close" works here on any computer.
  undo
  close_browsers || return 1
  if [ -f "$CONFIG/config.json" ]; then
    mv "$CONFIG/config.json" "$DATA/config.json"
    did "kept config.json in $(_short "$DATA")"
  fi
  [ ! -d "$DATA/local" ] || did "the profiles with their sign-ins stay in $(_short "$DATA")/local"
}

# A browser outlives every command, and would go on without its program.
close_browsers() {
  [ -d "$PROGRAM/node_modules" ] || return 0
  for folder in "$DATA"/local/profiles/*/; do
    [ -d "$folder" ] || continue
    profile=$(basename "$folder")
    if ! said=$(node "$PROGRAM/bin/concierge.mjs" close "$profile" --wait 1 2>&1); then
      echo "  concierge: the browser of $profile did not close: $said"
      return 1
    fi
    case $said in *'is closed'*) did "closed the browser of $profile" ;; esac
  done
}
