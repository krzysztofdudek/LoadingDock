# --- what the install of a program itself put here --------------------------------------------------------------------
# Some programs have an install of their own, and a person may have used it by hand. A plugin that finds the same leaves
# all of it as it stands, says so with these, and later renews it and takes it off with that install.

# stands <kind> <place> [key]: this is the same, and no helper lays it. A look says so, and "up" takes it over.
stands() {
  if [ -z "$LOOK" ]; then taken_over "$@"
  elif ! _is_named "$1" "$2${3:+ $3}"; then see same "$@"
  fi
}

# Whether the program's own install put a thing here that is taken over, or in a look is the same.
_is_named() {
  grep -qsF "$1$_tab$2$_tab" "$ON/taken" || { [ -n "$LOOK" ] && grep -qsF "same$_tab$1$_tab$2$_tab" "$WORK/seen"; }
}

# knows <path>: what lies there in the plugin's own folder is answered for, so it does not keep the plugin away.
# knows <kind> <place> [key]: it stays on the list, though no helper lays it in this run.
knows() {
  if [ $# -gt 1 ]; then _line_for "$@"; _note "$_line_is"; return; fi
  # A whole folder counts by its name: what runs out of it may make files in it at any moment. One that is a link does not.
  case $1 in "$PLACE/program" | "$PLACE/config" | "$PLACE/cache")
    if [ ! -L "$1" ]; then [ -z "$LOOK" ] || _note "folder$_tab$1"; return 0; fi ;;
  esac
  [ -z "$LOOK" ] || find "$1" ! -type d 2>/dev/null | while IFS= read -r _one; do _note "file$_tab$_one"; done
}

# own_program <what it is called> <path>…: whether $PLACE/program holds just these paths of the repository in $PROGRAM, as
# they were at the version that lies there or at an earlier one. Sets own_at to that commit.
own_program() {
  _called=$1
  shift
  for _one; do knows "$PLACE/program/$_one"; done
  _where=$(_short "$PLACE/program")
  own_at=$(_commit_with "$PLACE/program" "" HEAD "" "$@") && return 0
  own_at=
  # Without the history nobody can say more than that it is another one.
  past again || return 1
  _later=$(_commit_with "$PLACE/program" "" --all "" "$@") || _later=
  if [ -n "$_later" ]; then _way="Write that version for $NAME: $_later"
  else _way="Take it off with its install/off, when the one of Loading Dock may stand in its place"
  fi
  in_the_way "On $COMPUTER $_called was installed by hand, and it is not the version $version nor an earlier one. $_way" file "$_where" || return 1
  if [ -n "$_later" ]; then differs "it is at $_later, which is not part of $version"
  else
    differs "$(for _one; do
      diff -rq "$PLACE/program/$_one" "$PROGRAM/$_one" >/dev/null 2>&1 || { echo "$_one is as in no version up to $version"; break; }
    done)"
  fi
}

# own_since <commit noted> <what it is called> <path>…: the same for one that was taken over already, which somebody may have
# installed anew by hand since then. One that is still as it was noted may be newer than the card's.
own_since() {
  _noted=$1
  shift
  _called=$1
  shift
  own_at=$_noted
  if [ "$_noted" = "$(at_commit)" ] && _as_brought "$PLACE/program" "" "" "$@"; then return 0; fi
  past || return 1
  _last=$(git --git-dir="$PAST" log -1 --format=%H "$_noted" -- "$@" 2>/dev/null) || _last=
  [ -n "$_last" ] && [ "$(_commit_with "$PLACE/program" "" "$_noted" "" "$@")" = "$_last" ] ||
    own_program "$_called" "$@"
}

# own_command <path> <mark>: whether a command is still the one that the install wrote.
own_command() {
  if [ ! -L "$1" ] && [ -x "$1" ] && grep -qs "$2" "$1"; then stands command "$(_short "$1")"; return; fi
  in_the_way "On $COMPUTER $(_short "$1") is not the command that the install of $NAME put there. Run its install/up again, or take it off with its install/off" \
    command "$(_short "$1")" || return 1
  differs "it is gone, or somebody else wrote it"
}

# own_service <service> <its file> <word>: whether it runs, and its file is as install/up at own_at writes it between the
# lines with that word. What install/up works out itself, behind a $, may be other.
own_service() {
  if ! _of_commit "${own_at:-$(at_commit)}" install/up | awk -v word="$3" -v file="$2" '
    $0 == word { inside = 0 }
    inside { line[++n] = $0 }
    $0 ~ "<<" word "$" { inside = 1 }
    END {
      while ((getline has < file) > 0) {
        want = line[++i]
        at = index(want, "$")
        if (i > n || (at ? substr(has, 1, at - 1) != substr(want, 1, at - 1) : has != want)) exit 1
      }
      exit !(n && i == n)
    }' || ! grep -qsF "$PLACE/program/" "$2"; then
    in_the_way "On $COMPUTER the service $1 is not as the install of $NAME writes it. Run its install/up again, or take it off with its install/off" service "$1" || return 1
    if [ -e "$2" ]; then differs "$(_short "$2") has a line that install/up does not write, or lacks one"
    else differs "there is no $(_short "$2")"
    fi
  elif ! _service_runs "$1"; then
    in_the_way "On $COMPUTER the service $1 of a $NAME installed by hand does not run. Start it, or take it off with its install/off" service "$1" || return 1
    differs "it is set up the same, and does not run"
  else stands service "$1"
  fi
}

# _of_commit <commit> <path>   prints a file as it was at that commit. Only one that is not here is asked for.
_of_commit() {
  if [ "$1" = "$(at_commit)" ]; then cat "$PROGRAM/$2" 2>/dev/null
  else past && git --git-dir="$PAST" show "$1:$2" 2>/dev/null </dev/null
  fi
}

# The path of a folder below $PROGRAM, as git names it. Nothing for $PROGRAM itself.
_below_program() {
  _below=${1#"$PROGRAM"}
  while :; do
    case $_below in
      /*) _below=${_below#/} ;;
      ./*) _below=${_below#./} ;;
      */) _below=${_below%/} ;;
      .) _below= ;;
      *) break ;;
    esac
  done
  printf '%s' "$_below"
}

# _hashes <folder> [path]…   the files there as git names their content, each with its path.
_hashes() (
  cd "$1" 2>/dev/null || exit 1
  shift
  find "$@" -name .git -prune -o -type f ! -name .DS_Store -print 2>/dev/null | sed 's|^\./||' > "$WORK/holds.files"
  # In a folder of a repository git reads a short path from the top of that repository.
  _HERE=$(pwd) awk '{ print ENVIRON["_HERE"] "/" $0 }' "$WORK/holds.files" | git hash-object --no-filters --stdin-paths 2>/dev/null |
    paste - "$WORK/holds.files"
)

# Whether the lines on the input are just those in $WORK/holds. With "yes" that may hold more.
_holds() {
  awk -v more="$1" -v holds="$WORK/holds" '
    BEGIN { while ((getline line < holds) > 0) { has[line] = 1; n++ } }
    !($0 in has) { wrong = 1 }
    END { exit wrong || !NR || (NR != n && !more) }'
}

# _as_brought <folder> <folder below $PROGRAM> <yes when the first may hold more> [path]…   whether the two hold the same files.
# It asks no history.
_as_brought() {
  _here=$1 _below=$2 _more=$3
  shift 3
  _hashes "$_here" "$@" > "$WORK/holds"
  [ -s "$WORK/holds" ] || return 1
  _hashes "$PROGRAM${_below:+/$_below}" "$@" > "$WORK/holds.ours"
  _holds "$_more" < "$WORK/holds.ours"
}

# _commit_with <folder> <folder below $PROGRAM> <HEAD, --all or a commit> <yes when the first folder may hold more> [path]…
# Prints the last commit at which the two hold the same files. HEAD is the one that lies in $PROGRAM, and what came before it.
_commit_with() {
  _here=$1 _below=$2 _which=$3 _more=$4
  shift 4
  [ $# != 0 ] || set -- .
  if [ "$_which" = HEAD ]; then
    _which=$(at_commit) || return 1
    if _as_brought "$_here" "$_below" "$_more" "$@"; then printf '%s' "$_which"; return 0; fi
  else _hashes "$_here" "$@" > "$WORK/holds"
  fi
  [ -s "$WORK/holds" ] && past || return 1
  # The paths are counted from the top of the repository.
  if [ -z "$_below" ]; then git --git-dir="$PAST" log --format=%H "$_which" -- "$@"
  else git --git-dir="$PAST" log --format=%H "$_which" -- "$_below"
  fi > "$WORK/commits" 2>/dev/null </dev/null || return 1
  while IFS= read -r _commit; do
    if git --git-dir="$PAST" -c core.quotePath=off ls-tree -r "$_commit:$_below" -- "$@" 2>/dev/null </dev/null | sed 's/^[^ ]* [^ ]* //' | _holds "$_more"; then
      printf '%s' "$_commit"
      return 0
    fi
  done < "$WORK/commits"
  return 1
}

# The program of the node of Loading Dock, as an install that asks node for its own path writes it. Fails where ours does not
# stand, or is too old for such an install. In a look also where this "up" will lay it.
_our_node() {
  if grep -qsF "$OMA/node/program/bin/node" "$OMA/bin/node"; then
    case $("$OMA/bin/node" --version 2>/dev/null) in v2[4-9].* | v[3-9][0-9].*) "$OMA/bin/node" -p process.execPath 2>/dev/null ;; *) return 1 ;; esac
  elif [ -n "$LOOK" ] && grep -qsxF node "$WORK/brings"; then printf '%s\n' "$OMA/node/program/bin/node"
  else return 1
  fi
}

# names_other_node <file>…: whether a command or a service that such an install wrote starts a node that is not ours. The
# files are noted, so that "plan" looks at the plugin again for them, also when nothing else has changed.
names_other_node() {
  [ -n "$LOOK" ] || printf '%s\n' "$@" > "$ON/node-files"
  _ours=$(_our_node) || return 1
  sed -n -e "s/^node='\(.*\/node\)'\$/\1/p" -e 's/^ExecStart="\([^"]*\/node\)" .*/\1/p' \
    -e 's/.*<string>\([^<]*\/node\)<\/string><string>.*/\1/p' "$@" 2>/dev/null | grep -qvxF "$_ours"
}

# For a program that the person installed themselves and that keeps its own files in ~/.oma/<plugin>. Then "up" lays nothing,
# and all of that folder stays when the plugin goes.
theirs() {
  if [ -n "$LOOK" ]; then : > "$WORK/theirs"; else : > "$ON/theirs"; fi
}

# For a program that keeps its own settings and data in ~/.oma/<plugin>. A script calls it outside its functions, so that it
# holds before anything is made: the settings are no obstacle and stay when the plugin goes, and nobody but the program makes
# "data". What cannot come back is then laid beside that folder.
keeps_config() {
  _keeps=yes
  _aside=$PLACE
  [ -z "$LOOK" ] || _note "folder$_tab$PLACE/config"
}

_make_folders() {
  mkdir -p "$CONFIG" "$CACHE"
  [ -n "$_keeps" ] || mkdir -p "$DATA"
}
