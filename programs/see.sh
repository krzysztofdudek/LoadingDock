# A look: "up" of a plugin runs, and its helpers say what they would meet here, and change nothing. So "plan" and "up" go
# through the same lines and cannot disagree. Its verdicts, one a line in $WORK/seen, with tabs:
#   same      stands here already just as it would be laid, and "up" takes it over
#   other     stands here, and is not the same. Its plugin waits before its first change
#   new       comes
#   used      somebody else's, relied on and left alone
#   offer     the same, and ours could stand in for it. Without its sign it is as "used", and nothing waits
#   unknown   nobody can tell without changing something
#   means     what "up" ends or lets out, in the words for the person. "up" does it only when a plan has shown it
#   follow    what "up" does only with its sign, and waits for nothing without it
#   row       a line of a block that is the same, or of the person's own that a block repeats, for "takes" alone
# Behind it the kind, the place as "takes" prints it, and the words for "plan". Lines with "differs" belong to the one before.

# LOOK is set while a plugin only looks. TAKES is "all" when "up" may take over what is the same, and "files" where fields
# and entries that hold already stay the person's: in a plugin that was set up when that was the rule.
LOOK=
TAKES=

# see <verdict> <kind> <place> [key in it]
see() {
  _say "$2" "$3" "${4:-}"
  printf '%s\t%s\t%s\t%s\n' "$1" "$2" "$3${4:+ $4}" "$_words" >> "$WORK/seen"
}

# Sets _words to what a person calls a thing.
_say() {
  case $1 in
    '' | file | program) _words=$2 ;;
    field | codex) _words="field ${3:+$3 }in $2" ;;
    item) _words="entry in ${3:+$3 of }$2" ;;
    block) _words="block in $2" ;;
    door) _words="port $2" ;;
    agent) _words="agent plugin ${2#* } in ${2%% *}" ;;
    *) _words="$1 $2" ;;
  esac
}

# What stands in the way: a verdict in a look, else a sentence for the person and the end of "up".
in_the_way() { # sentence, and what "see" gets behind "other"
  if [ -z "$LOOK" ]; then
    waits "$1"
    return 1
  fi
  printf 'waits\t%s\n' "$1" >> "$WORK/look.waits"
  shift
  see other "$@"
  _other="$1$_tab$2${3:+ $3}"
}

# --- the yes to one thing that is other -------------------------------------------------------------------------------
# A sign stands behind it in "plan": the sum over the plugin, the kind, the place, and the old and the new content. So it fits
# only what "plan" showed, and nothing has to be stored. What is not shown is left out of it. What has none can get no yes.

# _sign <old file> <new file> <its name, which may tell that it is a secret>
_sign() { { printf '%s\n%s\n' "$NAME" "$_other"; _veiled "$@"; } | _signed; }

_signed() { cksum | awk '{ printf "sign\t%06x\n", $1 % 16777216 }' >> "$WORK/seen"; }

_veiled() {
  for _one in "$1" "$2"; do
    readlink "$_one" || :
    [ ! -x "$_one" ] || echo "may run"
    # Of what is no text awk may read only the beginning.
    [ ! -f "$_one" ] || LC_ALL=C tr -d '\000' < "$_one" | cmp -s - "$_one" || cksum < "$_one"
    echo "and"
  done
  _OLD=$1 _NEW=$2 _NAME=$3 _SECRETS=$WORK/secrets LC_ALL=C awk -v op=veil -f "$TOOLS/difference.awk" </dev/null
}

# The same for two folders. With "ours" what the old one has beside is left out.
_sign_folder() { # old, new, ours
  {
    printf '%s\n%s\n' "$NAME" "$_other"
    { [ -n "${3:-}" ] || _files_in "$1"; _files_in "$2"; } | grep -v '^\./\.git/' | sort -u | while IFS= read -r _file; do
      if cmp -s "$1/$_file" "$2/$_file" && _same_right "$1/$_file" "$2/$_file"; then continue; fi
      echo "$_file"
      _veiled "$1/$_file" "$2/$_file" "$_file"
    done
  } | _signed
}

# Reads what a look has seen: the things whose sign was given come into $WORK/yes. Fails when one that is other has none,
# and when another plugin lays one of them otherwise: no sign helps there, or the two would take turns.
agree() {
  _agree -v waits=/dev/null > "$WORK/yes" && [ ! -s "$WORK/clash" ]
}

_agree() {
  awk -F "$_tab" -v signs="$PART/signs" "$@" '
    BEGIN { while ((getline line < signs) > 0) given[line] = 1 }
    function decide() {
      if (!open) return
      if (open != "other") {
        if (sign != "" && (sign in given) && waits == "/dev/null") print place
        return
      }
      sentence = ""
      getline sentence < waits
      if (sign != "" && (sign in given)) { if (waits == "/dev/null") print place }
      else {
        lacking = 1
        if (sentence != "") print sentence (sign == "" ? "" : ". Or let the new one stand: plan shows the sign for it")
      }
    }
    $1 == "other" || $1 == "offer" || $1 == "follow" { decide(); open = $1; place = $2 "\t" $3; sign = "" }
    $1 == "sign" { sign = $2 }
    END { decide(); exit lacking }' "$WORK/seen"
}

# Whether the person has said yes to this one. Only "up" asks, after its look.
_agreed() {
  [ -z "$_trial" ] || return 0
  [ -z "$LOOK" ] && grep -qsxF "$1$_tab$2${3:+ $3}" "$WORK/yes"
}

# yes_to <kind> <place>   whether the person has said yes to letting go what "in_the_way" named so.
# yes_to <kind> <place> "<sentence>" <file before> <file after>   for a change that nothing waits for: a look says the sentence
# with a sign over the two files, and "up" makes the change only when this one says yes.
yes_to() {
  if [ $# = 5 ]; then
    [ -z "$_trial" ] || return 1
    if [ -n "$LOOK" ]; then
      printf 'follow\t%s\t%s\t%s\n' "$1" "$2" "$3" >> "$WORK/seen"
      _other="$1$_tab$2"
      _sign "$4" "$5" "$2"
    fi
  fi
  _agreed "$1" "$2"
}

# Of the signs that were given those that fit nothing, a line each. Looks at every plugin before anything changes.
unfitting() {
  : > "$WORK/signs"
  rm -f "$WORK/brings"
  while IFS= read -r _each; do
    into_part "$_each" >/dev/null 2>&1 || continue
    look_through "$_each"
    sed -n "s/^sign$_tab//p" "$WORK/seen" >> "$WORK/signs"
  done < "$PART/order"
  rm -f "$WORK/brings"
  awk -v fits="$WORK/signs" 'BEGIN { while ((getline line < fits) > 0) fit[line] = 1 } !($0 in fit)' "$PART/signs"
}

# What was there before Loading Dock and is looked after from now on: the kind and the place as "takes" prints them, and
# the words for "plan" when it goes. What stays then has none. Written before the thing is touched. The
# timer and the service of a job are one thing.
taken_over() { # kind, place, key in it
  [ "$1" != job ] || set -- job "${2%.timer}"
  _say "$1" "$2" "${3:-}"
  _take_row "$1$_tab$2${3:+ $3}$_tab$_words"
}

# What a yes replaces: "takes" names it for the old tool as well, and "plan" says that it comes back.
_replaced() { # kind, place, key in it. _lost says that it cannot come back
  [ "$1" != job ] || set -- job "${2%.timer}"
  _say "$1" "$2" "${3:-}"
  _take_row "$1$_tab$2${3:+ $3}$_tab$_words$_tab${_lost:-back}"
}

_replaced_block() { _take_row "block$_tab$1${_tab}block in $1${_tab}back"; }

_take_row() { grep -qsxF "$1" "$ON/taken" || printf '%s\n' "$1" >> "$ON/taken"; }

# rows <block or line> <file> <text>: one for each line, because the old tool may have laid several into one file. For one
# that may hold a secret, or has a tab, the file alone.
rows() {
  printf '%s\n' "$3" > "$WORK/rows"
  _OLD=/dev/null _NEW=$WORK/rows _NAME= _SECRETS=$WORK/secrets LC_ALL=C awk -v op=lines -f "$TOOLS/difference.awk" </dev/null > "$WORK/rows.shown"
  while IFS= read -r _text; do
    case $_text in *"$_tab"*) _text= ;; esac
    _row="$1$_tab$2${_text:+ $_text}"
    if [ -n "$LOOK" ]; then printf 'row\t%s\n' "$_row" >> "$WORK/seen"
    elif [ "$1" = block ]; then _take_row "$_row${_tab}block in $2"
    else _take_row "$_row$_tab"
    fi
  done < "$WORK/rows.shown"
}

# --- differences ------------------------------------------------------------------------------------------------------

differs() { printf 'differs\t%s\n' "$1" >> "$WORK/seen"; }

# differ <what stands here> <what would come> <its name, which may tell that it is a secret>
differ() {
  if [ -d "$1" ]; then differs "a folder stands there"
  elif [ ! -e "$1" ]; then differs "a link stands there that leads nowhere"
  elif [ ! -r "$1" ]; then differs "it cannot be read"
  elif [ ! -f "$1" ]; then differs "it is no file"
  elif cmp -s "$1" "$2"; then differs "the content is the same, and the right to run it is not"
  else
    diff "$1" "$2" 2>/dev/null |
      _OLD=$1 _NEW=$2 _NAME=$3 _WHAT=${_what:-} _SECRETS=$WORK/secrets LC_ALL=C awk -f "$TOOLS/difference.awk" |
      while IFS= read -r _words; do differs "$_words"; done
  fi
}

differ_value() { # key, what is set, what would be set
  # Under these every name may stand for a secret, and so may what a whole object holds.
  # shellcheck disable=SC1083
  case .$1.$2 in
    *.env.* | .shell_environment_policy.* | *.headers.* | .*.[{[]*) differs "its value is not shown"; _named=secret ;;
    *) _named=$1 ;;
  esac
  printf '%s\n' "$2" > "$WORK/value.old"
  printf '%s\n' "$3" > "$WORK/value.new"
  _sign "$WORK/value.old" "$WORK/value.new" "$_named"
  [ "$_named" = "$1" ] || return 0
  _what="its value"
  differ "$WORK/value.old" "$WORK/value.new" "$1"
  _what=
}

# --- the paths of a look ----------------------------------------------------------------------------------------------

# $1 with one path in place of another, in each line.
_with_path() {
  _FROM=$2 _INTO=$3 LC_ALL=C awk '{
    out = ""
    while ((at = index($0, ENVIRON["_FROM"])) > 0) {
      out = out substr($0, 1, at - 1) ENVIRON["_INTO"]
      $0 = substr($0, at + length(ENVIRON["_FROM"]))
    }
    print out $0
  }' "$1"
}

# Sets _from to the file as "up" would lay it: a look has its cache and the folder of the plugin elsewhere. Fails when
# nobody can tell, because it comes out of what was not brought.
as_laid() {
  _from=$1
  [ -n "$LOOK" ] || return 0
  [ -f "$1" ] && ! _is_stale "$1" || return 1
  grep -qF "$WORK/" "$1" || grep -qF "$PLUGIN" "$1" || return 0
  _from=$WORK/as-laid
  _with_path "$1" "$WORK/aside/$NAME" "${_program:-}" > "$_from.2"
  _with_path "$_from.2" "$CACHE" "$PLACE/cache" > "$_from.1"
  _with_path "$_from.1" "$PLUGIN" "$ON/plugin" > "$_from"
  if [ -x "$1" ]; then chmod +x "$_from"; else chmod -x "$_from"; fi
}

# The same for a text.
as_said() {
  if [ -z "$LOOK" ]; then printf '%s' "$1"; return; fi
  printf '%s\n' "$1" > "$WORK/said"
  as_laid "$WORK/said"
  cat "$_from"
}

# "archive" brings nothing in a look. When what lies in $PROGRAM is not the version it was asked for, nobody can tell what
# will lie there.
will_bring() {
  : > "$WORK/own-copy"
  printf '%s\n' "$PROGRAM" >> "$WORK/stale"
}

# What "fetch" and "bring" would lay into $PROGRAM lies in a throwaway folder now, and is read there.
stands_aside() {
  [ "$PROGRAM" = "$WORK/aside/$NAME" ] || _program=$PROGRAM
  PROGRAM=$WORK/aside/$NAME
}

_is_stale() {
  [ -f "$WORK/stale" ] || return 1
  while IFS= read -r _brought; do
    case $1 in "$_brought"/*) return 0 ;; esac
  done < "$WORK/stale"
  return 1
}

# --- what a script does by itself -------------------------------------------------------------------------------------

# In a look these refuse every place but the throwaway one. A ">" elsewhere and other programs are not caught, so "looks"
# in plugin.json is the word of its writer.
refuse_changes() {
  for _word in rm mv cp ln mkdir touch chmod; do
    eval "$_word() { _harmless $_word \"\$@\" && \"\$_system_$_word\" \"\$@\"; }"
  done
}

_harmless() {
  _word=$1
  shift
  _last=
  for _arg; do
    case $_word.$_arg in *.-* | chmod.[ugoa+=]* | chmod.[0-7][0-7][0-7]* | mkdir.[0-7][0-7][0-7]*) continue ;; esac
    _last=$_arg
    case $_word in cp | ln) ;; *) _throwaway "$_arg" || return 1 ;; esac
  done
  _throwaway "$_last"
}

_throwaway() {
  case $1 in
    *..*) ;;
    "$WORK"/*) _own_aside "$1"; return ;;
  esac
  see unknown script "calls $_word by itself, and nobody knew of it"
  return 1
}

# --- one look ---------------------------------------------------------------------------------------------------------

# "withdraw" and "up" go through much of the same, so a look may meet one thing twice. The one that "up" met stays, with
# what belongs to it.
said_once() {
  [ -f "$WORK/look.waits" ] || : > "$WORK/look.waits"
  # Each "other" has its sentence in the other file, in the same order.
  awk -F "$_tab" -v waits="$WORK/look.waits" -v kept="$WORK/once.waits" '
    BEGIN { printf "" > kept }
    $1 != "differs" && $1 != "sign" {
      head[++n] = $0
      last[$0] = n
      if ($1 == "other") { line = ""; told[n] = (getline line < waits) > 0; sentence[n] = line }
      next
    }
    { body[n] = body[n] $0 "\n" }
    END {
      for (i = 1; i <= n; i++) if (last[head[i]] == i) {
        printf "%s\n%s", head[i], body[i]
        if (told[i]) print sentence[i] > kept
      }
    }' "$WORK/seen" > "$WORK/once" && cat "$WORK/once" > "$WORK/seen" && cat "$WORK/once.waits" > "$WORK/look.waits"
}

looks() { [ "$(about "$PART/plugins/$1" looks)" = true ]; }

# The values of the secret settings, the old ones too, one a line. No line that holds one is ever shown.
_secrets() {
  for _at in "$PART/plugins/$NAME" "$ON"; do
    [ ! -f "$_at/settings" ] || (
      . "$_at/settings"
      for _word in $(about "$_at" secret); do eval "printf '%s\n' \"\$$_word\""; done
    )
  done
}

# Lets a plugin of the part look. What it prints is not shown: nobody has read it for secrets.
# Call it on a line of its own, as "whole".
look_through() {
  rm -rf "$WORK/seen" "$WORK/named" "$WORK/stale" "$WORK/own-copy" "$WORK/look" "$WORK/look.waits" "$WORK/look.answer" "$WORK/seen.whole" "$WORK/theirs" "$WORK/asked" "$WORK/clash" "$WORK/shared" "$WORK/lays/$1"
  : > "$WORK/seen"
  if ! looks "$1"; then
    printf 'unknown\t\t\tits plugin.json does not say "looks": true, so nobody can tell what it would meet here\n' > "$WORK/seen"
    return 0
  fi
  mkdir "$WORK/look"
  : > "$WORK/look.answer"
  look_alone "$1" > "$WORK/look/said" 2>&1
  [ ! -f "$WORK/whole" ] || : > "$WORK/seen.whole"
  look_at_place "$1"
  said_once
  if [ ! -f "$WORK/seen.whole" ] && [ ! -s "$WORK/look.answer" ]; then
    printf 'unknown\t\t\tits script did not come to its end while it only looked, so more may stand here\n' >> "$WORK/seen"
  fi
  clashes "$1"
  # What Codex said in a look came from a copy of its config.
  rm -rf "$WORK/codex.json" "$WORK/codex.home" "$WORK/value.old" "$WORK/value.new"
}

# The folder ~/.oma/<plugin> goes with the plugin, all but its data. So what somebody else has put there before it first
# came keeps it away, unless it is taken over with the rest.
look_at_place() (
  [ ! -d "$OWN/data/$1" ] || [ -f "$OWN/data/$1/never" ] || exit 0
  [ ! -f "$WORK/theirs" ] || exit 0
  LOOK=yes
  for _one in program config cache; do
    _at=$OMA/$1/$_one
    ! grep -qsxF "folder$_tab$_at" "$WORK/named" || continue
    [ ! -f "$_at/.git/loading-dock" ] && [ ! -f "$_at.commit" ] && [ ! -f "$_at/.archive" ] || continue
    if [ -L "$_at" ]; then _file=$_at
    else _file=$(find "$_at" ! -type d ! -name .DS_Store 2>/dev/null | sort | while IFS= read -r _file; do
      grep -qsxF "file$_tab$_file" "$WORK/named" || { printf '%s\n' "$_file"; break; }
    done)
    fi
    [ -n "$_file" ] || continue
    # A script that stopped before it came to this folder has not said what in it is its own.
    if [ ! -f "$WORK/seen.whole" ]; then
      in_the_way "On $COMPUTER $(_short "$_at") is there already. Leave it there: whether $1 takes it over can be told only once what else is said of $1 is settled" folder "$(_short "$_at")"
      differs "its script stopped before it looked there"
      continue
    fi
    in_the_way "On $COMPUTER $(_short "$_at") is there already, and Loading Dock did not put it there. It would go with $1. Move it away" folder "$(_short "$_at")"
    differs "it has $(_short "$_file"), which this plugin does not lay"
  done
)

look_alone() (
  LOOK=yes
  _state=$(state "$1")
  _stood=
  ! stands_here "$1" || _stood=yes
  enter "$1"
  [ "$_state" = same ] || CHANGED=before
  _secrets | grep . > "$WORK/secrets"
  refuse_changes
  # "up" begins with it, and says again what still holds.
  if [ -n "$_stood" ] && command -v withdraw >/dev/null; then
    _withdraws=yes
    whole withdraw
    _withdraws=
    : > "$ANSWER"
  fi
  whole up
)

# --- two plugins that lay the same thing -------------------------------------------------------------------------------
# Each look leaves what its plugin would lay in $WORK/lays/<plugin>. Of a plugin that nobody looked at counts what it laid.
# The one whose content stands there keeps it. Where that is so for both, or for none, the first in the order has it.

_sum_file() { cksum < "$1"; }

_sum_folder() { (cd "$1" 2>/dev/null && find . -type f ! -name .DS_Store | sort | while IFS= read -r _file; do echo "$_file"; cksum < "$_file"; done) | cksum; }

# The sum of what a plugin laid there.
_laid_sum() ( # plugin, thing
  ON=$OWN/data/$1
  _split "$2"
  case $_kind in
    skill) [ -d "$ON/files$_thing" ] && _sum_folder "$ON/files$_thing" ;;
    field) [ -f "$ON/fields$_thing/$_more.ours" ] && printf 'value %s' "$(cksum < "$ON/fields$_thing/$_more.ours")" ;;
    *)
      if _listed "link$_tab$_thing"; then _FILE=$_thing awk -F "$_tab" '$1 == ENVIRON["_FILE"] { to = $2 } END { if (to == "") exit 1; print "link " to }' "$ON/targets"
      else _sum_file "$ON/files$_thing"
      fi ;;
  esac
) 2>/dev/null

# Whether what stands there is what a plugin laid.
_holds_it() ( # plugin, thing
  stands_here "$1" || exit 1
  ON=$OWN/data/$1
  _split "$2"
  case $_kind in
    skill) [ -d "$ON/files$_thing" ] && _same_skill "$ON/files$_thing" "$_thing" >/dev/null ;;
    field)
      if _listed "field$_tab$_thing$_tab$_more"; then _field_is_ours field "$_thing" "$_more"
      else _listed "codex$_tab$_thing$_tab$_more" && _field_is_ours codex "$_thing" "$_more"
      fi ;;
    *)
      if _listed "link$_tab$_thing"; then _is_our_link "$_thing"
      else _listed "file$_tab$_thing" && _is_ours "$_thing"
      fi ;;
  esac
)

# The things of a plugin that others lay too, a line each: before or behind it in the order, the other one, both sums (that of
# one that nobody looked at is empty), the words and the thing.
_met() {
  awk -F "$_tab" -v name="$1" -v lays="$WORK/lays" -v data="$OWN/data" '
    function thing_of(line,   i) { for (i = 1; i <= 2; i++) line = substr(line, index(line, "\t") + 1); return line }
    function meet(thing, sum) {
      if (thing in mine && !((other, thing) in said)) print where "\t" other "\t" mine[thing] "\t" sum "\t" words[thing] "\t" thing
      said[other, thing] = 1
    }
    BEGIN {
      while ((getline line < (lays "/" name)) > 0) {
        split(line, part, "\t")
        mine[thing_of(line)] = part[1]
        words[thing_of(line)] = part[2]
        if (part[3] == "skill") skill[part[4]] = 1
        any = 1
      }
      if (!any) exit
      where = "before"
    }
    any {
      other = $0
      if (other == name) { where = "behind"; next }
      file = lays "/" other
      if (where == "before") {
        looked = 0
        while ((getline line < file) > 0) { split(line, part, "\t"); looked = 1; meet(thing_of(line), part[1]) }
        close(file)
        if (looked) next
      }
      for (i = 1; i <= 2; i++) {
        file = data "/" other "/" (i == 1 ? "made" : "now")
        while ((getline line < file) > 0) {
          split(line, part, "\t")
          if (part[1] == "file") for (one in skill) if (index(part[2], one "/") == 1) meet("skill\t" one, "")
          if (part[1] == "file" || part[1] == "link") meet("at\t" part[2], "")
          if (part[1] == "field" || part[1] == "codex") meet("field\t" part[2] "\t" part[3], "")
        }
        close(file)
      }
    }' "$PART/order"
}

# Writes into $WORK/clash the words for each thing for which this plugin has to wait, and the sentence into the answer of the
# look. $WORK/shared gets the lines for "plan" that stop nothing here.
clashes() (
  LOOK=yes
  [ -s "$WORK/lays/$1" ] || exit 0
  _met "$1" > "$WORK/met"
  while IFS= read -r _line; do
    _where=${_line%%"$_tab"*} _line=${_line#*"$_tab"}
    _with=${_line%%"$_tab"*} _line=${_line#*"$_tab"}
    _mine=${_line%%"$_tab"*} _line=${_line#*"$_tab"}
    _other_sum=${_line%%"$_tab"*} _line=${_line#*"$_tab"}
    _called=${_line%%"$_tab"*} _met_thing=${_line#*"$_tab"}
    if [ -z "$_other_sum" ]; then
      stands_here "$_with" && _other_sum=$(_laid_sum "$_with" "$_met_thing") || continue
    fi
    if [ "$_where" = before ]; then _both="$_with and $1"; else _both="$1 and $_with"; fi
    if [ "$_mine" = "$_other_sum" ]; then
      case $_met_thing in field*) ;; *) echo "  both     $_both lay $_called, and it is the same" >> "$WORK/shared" ;; esac
      continue
    fi
    _loser=
    if _holds_it "$1" "$_met_thing"; then
      [ "$_where" != before ] || ! _holds_it "$_with" "$_met_thing" || _loser=$1
    elif [ "$_where" = before ] || _holds_it "$_with" "$_met_thing"; then _loser=$1
    fi
    # One behind this one that has not changed is not looked at by itself.
    [ -n "$_loser" ] || [ "$_where" = before ] || [ "$(state "$_with")" != same ] || _loser=$_with
    [ -n "$_loser" ] || continue
    _said="$_both both lay $_called, with different content, so $_loser waits. Take one of the two off the card of $COMPUTER, or lay it from one of them alone"
    if [ "$_loser" = "$1" ]; then
      printf 'waits\t%s\n' "$_said" >> "$WORK/look.answer"
      printf '%s\n' "$_called" >> "$WORK/clash"
    else echo "* waits    $_said" >> "$WORK/shared"
    fi
  done < "$WORK/met"
  [ -s "$WORK/clash" ] || exit 0
  # Whose it is stands in the sentence, so it is not somebody's, and has no sign.
  awk -F "$_tab" -v clash="$WORK/clash" -v waits="$WORK/look.waits" -v kept="$WORK/clash.waits" '
    BEGIN { printf "" > kept; while ((getline line < clash) > 0) met[line] = 1 }
    $1 != "differs" && $1 != "sign" { out = $1 == "other" && ($4 in met) }
    $1 == "other" { if ((getline line < waits) > 0 && !out) print line > kept }
    !out' "$WORK/seen" > "$WORK/clash.seen" && cat "$WORK/clash.seen" > "$WORK/seen" && cat "$WORK/clash.waits" > "$WORK/look.waits"
)

show_shared() {
  [ -f "$WORK/shared" ] || return 0
  while IFS= read -r _line; do
    grep -qsxF "$_line" "$WORK/shared.said" || { printf '%s\n' "$_line"; printf '%s\n' "$_line" >> "$WORK/shared.said"; }
  done < "$WORK/shared"
}

# --- what "plan" and "takes" print of it ------------------------------------------------------------------------------

# How many things are the same, when nothing else is to be said of the plugin.
all_the_same() {
  [ -f "$WORK/seen.whole" ] && [ ! -s "$WORK/look.answer" ] || return 1
  awk -F "$_tab" '$1 == "row" { next } $1 == "same" { n++; next } { more = 1 } END { if (n && !more) print n; else exit 1 }' "$WORK/seen"
}

# What was made and is not named any more, when a whole look can tell.
_gone() {
  [ -f "$WORK/seen.whole" ] || return 0
  cat "$OWN/data/$1/made" "$OWN/data/$1/now" 2>/dev/null | awk '!seen[$0]++' | while IFS= read -r _line; do
    ! grep -qsxF "$_line" "$WORK/named" || continue
    grep -q "^unknown$_tab${_line%%"$_tab"*}$_tab" "$WORK/seen" || printf '%s\n' "$_line"
  done
}

would_go() {
  _gone "$1" | while IFS= read -r _line; do
    _split "$_line"
    case $_kind in
      installer) ;;
      field | codex) see goes field "$(_short "$_thing")" "$_more" ;;
      item) see goes item "$(_short "$_thing")" "${_more%%"$_tab"*}" ;;
      block | end) see goes block "$(_short "$_thing")" ;;
      agent) see goes agent "$_thing ${_more#*"$_tab"}@${_more%"$_tab"*}" ;;
      *) see goes "$_kind" "$(_short "$_thing")" ;;
    esac
  done
}

# What stood here before Loading Dock, or took its place, and goes though its plugin stays: it needs the yes of the person.
show_taken_goes() {
  _gone "$1" > "$WORK/gone"
  _of_taken "$1" "$WORK/gone" | awk -F "$_tab" '!said[$1]++ { print $1 }'
}

# Of a file with lines of the list of what was made: those that stood here before. In front of each the line for "plan" and
# what a person calls the thing. "taken" has a skill, a command, a service and a job by names of their own, and a block line by line.
_of_taken() { # plugin, file
  [ -f "$OWN/data/$1/taken" ] || return 0
  awk -F "$_tab" -v name="$1" -v taken="$OWN/data/$1/taken" -v named="$WORK/named" -v home="$HOME" '
    BEGIN {
      while ((getline line < taken) > 0) {
        split(line, row, "\t")
        if (row[3] == "") continue
        words = row[3]
        if (row[4] != "" || !(words in back)) back[words] = row[4]
        if (row[1] == "skill") {
          whole = row[2] "/"
          sub(/^~/, "", whole)
          skill[whole] = words
        }
        else if (row[1] == "block") has["block\t" words] = words
        else has[(row[1] == "command" ? "file" : row[1]) "\t" row[2]] = words
      }
      while ((getline line < named) > 0) for (one in skill) if (index(line, "file\t" home one) == 1) stays[one] = 1
    }
    function say(words, how) {
      if (how == "") how = ", which stood here before Loading Dock and is no longer part of " name
      else how = ", which is no longer part of " name ". What stood there before " (how == "back" ? "comes back" : "does not come back")
      print "* goes     " words how "\t" words "\t" $0
    }
    {
      kind = $1 == "codex" ? "field" : $1 == "end" ? "block" : $1
      place = index($2, home "/") == 1 ? "~" substr($2, length(home) + 1) : $2
      if (kind == "agent") place = place " " $4 "@" $3
      if (kind == "field" || kind == "item") place = place " " $3
      if (kind == "block") place = "block in " place
      if (kind == "file" && place ~ /\/(systemd\/user|LaunchAgents)\/[^\/]*$/) {
        unit = place
        sub(/^.*\//, "", unit)
        sub(/\.(service|timer|plist)$/, "", unit)
        if (("job\t" unit) in has) { kind = "job"; place = unit }
        if (("service\t" unit) in has) { kind = "service"; place = unit }
      }
      if ((kind "\t" place) in has) { say(has[kind "\t" place], back[has[kind "\t" place]]); next }
      if (kind != "file") next
      for (one in skill) if (index(place, "~" one) == 1) {
        # Of a skill that took the place of another one a single file was never theirs.
        if (!(one in stays)) say(skill[one], back[skill[one]])
        else if (back[skill[one]] == "") say(place, "")
      }
    }' "$2"
}

show_seen() {
  awk -F "$_tab" '
    function say(verdict, words) { printf "             %-8s %s\n", verdict, words }
    $1 == "differs" { sub(/^differs\t/, ""); told[others] = told[others] "                        " $0 "\n"; next }
    $1 == "other" { other[++others] = $4; offered = 0; next }
    $1 == "offer" { offer[++offers] = $4; offered = 1; next }
    $1 == "sign" { if (offered == 2) next; if (offered) offer[offers] = offer[offers] "  [" $2 "]"; else sign[others] = "  [" $2 "]"; next }
    $1 == "row" || $1 == "means" || $1 == "follow" { offered = 2; next }
    { list[$1] = list[$1] (n[$1]++ ? ", " : "") $4 }
    END {
      if (n["same"]) say("same", list["same"])
      for (i = 1; i <= others; i++) { say("other", other[i] sign[i]); printf "%s", told[i] }
      if (n["new"]) say("new", list["new"])
      if (n["used"]) say("used", list["used"] (n["used"] == 1 ? ". It stays when the plugin goes" : ". They stay when the plugin goes"))
      for (i = 1; i <= offers; i++) say("used", offer[i])
      if (n["goes"]) say("goes", list["goes"])
      if (n["unknown"]) say("unknown", list["unknown"])
    }' "$WORK/seen"
  [ ! -s "$WORK/look.answer" ] || sort -u "$WORK/look.answer" | awk -F "$_tab" '{ printf "             %-8s %s\n", $1, $2 }'
  ! grep -q "^other$_tab" "$WORK/seen" || : > "$WORK/some-other"
  ! awk -F "$_tab" '$1 == "other" { other = 1 } $1 == "offer" { other = 0 } $1 == "sign" && other { found = 1 } END { exit !found }' "$WORK/seen" ||
    : > "$WORK/some-sign"
  ! grep -q "^offer$_tab" "$WORK/seen" || : > "$WORK/some-offer"
}

# The lines with * for "means" and "follow".
show_told() {
  awk -F "$_tab" -v name="$1" '
    $1 == "means" { print "* means    " name ": " $4 }
    $1 == "follow" { follows = $4; next }
    $1 == "sign" && follows != "" { print "* waits    " name ": " follows "  [" $2 "]" }
    { follows = "" }' "$WORK/seen"
}

# In "up": whether a plan has shown each of the lines "means". What it has not shown the plugin waits for.
told_what_ends() {
  awk -F "$_tab" '$1 == "means" { print $4 }' "$WORK/seen" > "$WORK/means"
  _unsaid=
  while IFS= read -r _words; do
    grep -qsxF "* means    $1: $_words" "$PART/shown" && continue
    printf 'waits\tNo plan has shown that this %s. Type loading-dock plan %s, show it to the person, and then loading-dock up %s\n' "$_words" "$COMPUTER" "$COMPUTER" >> "$WORK/look.answer"
    _unsaid=yes
  done < "$WORK/means"
  [ -z "$_unsaid" ]
}

# Of a plugin that stays, and has nothing else to say: the programs of the person that ours could stand in for.
offers_of() {
  look_through "$1"
  awk -F "$_tab" '$1 == "offer" { words = $4 } $1 == "sign" && words != "" { print words " [" $2 "]"; words = "" }' "$WORK/seen" >> "$WORK/offers"
}

# For an old tool that laid the same: what Loading Dock has taken over or would take over, as kind, place and plugin.
show_takes() {
  for _list in "$OWN"/data/*/taken; do
    [ -f "$_list" ] || continue
    _name=${_list%/taken}
    # A block that a yes replaced has a row for each of its lines, and one more that only says that it comes back.
    awk -v name="${_name##*/}" -F "$_tab" '!($1 == "block" && $4 != "") { print "did\t" $1 "\t" $2 "\t" name }' "$_list" | awk '!said[$0]++'
  done > "$WORK/did"
  cat "$WORK/did"
  while IFS= read -r _each; do
    into_part "$_each" >/dev/null 2>&1 || continue
    [ "$(state "$_each")" != same ] || continue
    look_through "$_each"
    # One thing that is other and has no yes, and the plugin takes nothing.
    agree || continue
    awk -F "$_tab" -v name="$_each" -v did="$WORK/did" 'BEGIN { while ((getline line < did) > 0) has[line] = 1 }
      # A block has a row for each of its lines.
      $1 == "row" || (($1 == "same" || $1 == "other") && $2 != "block") {
        # One changed file of a skill has no word of its own.
        row = ($2 == "part" ? "file" : $2) "\t" $3 "\t" name
        if (!(("did\t" row) in has)) print "will\t" row
      }' "$WORK/seen"
  done < "$PART/order"
}

# Behind a plugin that goes: what of it stood here before Loading Dock and goes too. A command elsewhere and a line of the
# person do not.
taken_before() {
  [ -f "$OWN/data/$1/taken" ] || return 0
  awk -F "$_tab" '
    $3 == "" { next }
    !($3 in how) { names[++n] = $3; how[$3] = "" }
    $4 != "" { how[$3] = $4 }
    END {
      for (i = 1; i <= n; i++) {
        word = how[names[i]]
        list[word] = list[word] (count[word]++ ? ", " : "") names[i]
      }
      if (count[""]) printf ", with %d %s that stood here before Loading Dock: %s", count[""], (count[""] == 1 ? "thing" : "things"), list[""]
      if (count["back"]) printf ". It puts back what stood there before: %s", list["back"]
      if (count["lost"]) printf ". What stood there before does not come back: %s", list["lost"]
    }' "$OWN/data/$1/taken"
}
