# --- bringing things --------------------------------------------------------------------------------------------------
# What comes from git lies in $PROGRAM without its history: a maker's may be many times larger than the files, and Codex copies
# the whole folder. Beside it stands $PROGRAM.commit: the commit, the version that was asked for, and each file of the maker, a
# line each. A whole commit id comes alone, for which git has to be 2.5 or newer (2.13 was tried), and the address has to give it out. If not,
# the repository comes whole and is thrown away behind the files.
# It is brought into cache/git/<commit> of Loading Dock first, with "tree" and "commit" in it. A look reads it there, and "up"
# moves it into its place. Where nothing of Loading Dock stands yet, that is a throwaway folder.

# at_commit [folder]   prints the commit that "fetch" laid into $PROGRAM.
at_commit() {
  set -- "${1:-$PROGRAM}"
  [ -d "$1" ] || return 1
  # An older Loading Dock had it in the repository. The last one is where a cut has left it.
  for _one in "$1.commit" "$1/.git/loading-dock" "$1.commit.new"; do
    [ ! -s "$_one" ] || { sed -n 1p "$_one"; return 0; }
  done
  return 1
}

_stands_at() { # folder, version
  _is=$(at_commit "$1") || return 1
  [ "$_is" != "$2" ] || return 0
  if _is_short "$2"; then case $_is in "$2"*) return 0 ;; esac; fi
  if [ -s "$1.commit" ]; then [ "$(sed -n 2p "$1.commit")" = "$2" ]
  else [ -d "$1/.git" ] && [ "$(git -C "$1" rev-parse -q --verify "$2^{commit}" 2>/dev/null)" = "$_is" ]
  fi
}

_is_whole() { case $1 in *[!0-9a-f]*) return 1 ;; esac; [ ${#1} = 40 ] || [ ${#1} = 64 ]; }
_is_short() { case $1 in *[!0-9a-f]*) return 1 ;; esac; [ ${#1} -ge 7 ]; }

# fetch <address> <version> [aside]   with "aside" it only brings it, and prints the folder in which it can be read before it
# takes its place.
fetch() {
  if [ "${3:-}" = aside ]; then
    if _stands_at "$PROGRAM" "$2"; then printf '%s\n' "$PROGRAM"; return 0; fi
    _bring_commit "$1" "$2" && printf '%s\n' "$_kept/tree"
    return
  fi
  _address=$1
  if [ -n "$LOOK" ]; then _fetch_aside "$1" "$2"; return 0; fi
  _after_a_cut || return 1
  if _stands_at "$PROGRAM" "$2"; then
    # Where the disk is full it goes the next time.
    _without_history "$2" || :
    _laid_at=$PROGRAM
    return 0
  fi
  _first=
  [ -e "$PROGRAM" ] || _first=yes
  _from_beside "$2" || _bring_commit "$1" "$2" || return 1
  _into_place || { _told "could not lay $1 at $2 into $(_short "$PROGRAM")"; return 1; }
  _laid_at=$PROGRAM
  # Where nothing lay before, nothing that runs has read it.
  if [ -n "$_first" ]; then _told "brought $1 at $2"; else did "brought $1 at $2"; fi
}

# In a look PROGRAM is a link in a throwaway folder that leads to what was brought. Nobody sees a question of git there.
_fetch_aside() {
  if _stands_at "$PROGRAM" "$2"; then _laid_at=$PROGRAM; return 0; fi
  : > "$WORK/own-copy"
  mkdir -p "$WORK/aside"
  export GIT_TERMINAL_PROMPT=0
  # The cache of a look is empty, and the real one may hold it.
  _tree=$PROGRAM
  case $PROGRAM in "$CACHE"/*) _tree=$PLACE/cache/${PROGRAM#"$CACHE"/} ;; esac
  if ! _stands_at "$_tree" "$2"; then
    if ! _from_beside "$2" && ! _bring_commit "$1" "$2"; then
      rm -rf "$WORK/aside/$NAME" "$WORK/aside/$NAME.commit"
      see unknown program "what git would bring from $1"
      will_bring
      return 0
    fi
    _tree=$_kept/tree
  fi
  _is=$(at_commit "$_tree" || sed -n 1p "$_kept/commit")
  rm -rf "$WORK/aside/$NAME"
  ln -s "$_tree" "$WORK/aside/$NAME"
  printf '%s\n%s\n' "$_is" "$2" > "$WORK/aside/$NAME.commit"
  stands_aside
}

# In a look the folder of what was brought is only a link. Whoever writes there gets a copy of their own first.
_own_aside() { # path that will be written
  case $1 in "$WORK/aside/$NAME"/*) ;; *) return 0 ;; esac
  [ -L "$WORK/aside/$NAME" ] || return 0
  "$_system_cp" -R "$WORK/aside/$NAME/." "$WORK/aside/$NAME.own" && "$_system_rm" "$WORK/aside/$NAME" &&
    "$_system_mv" "$WORK/aside/$NAME.own" "$WORK/aside/$NAME"
}

# _bring_commit <address> <version>   sets _kept to the folder with "tree" and "commit". Fails without a trace.
_bring_commit() {
  _fetched_into
  # Another word than a commit id may lead elsewhere the next time, so what it brought counts for this run alone.
  if _is_short "$2"; then set -- "$1" "$2" "$2"
  else set -- "$1" "$2" "$(_WANTED="$1$_tab$2$_tab" awk 'index($0, ENVIRON["_WANTED"]) == 1 { found = substr($0, length(ENVIRON["_WANTED"]) + 1) } END { print found }' "$WORK/brought" 2>/dev/null)"
  fi
  if [ -n "$3" ]; then
    for _kept in "$WORK/fetched/$3"* "$OWN/cache/git/$3"*; do
      [ ! -d "$_kept/tree" ] || [ ! -s "$_kept/commit" ] || return 0
    done
  fi
  "$_system_rm" -rf "${_new:?}"
  if "$_system_mkdir" -p "$_new" && _files_of_commit "$1" "$2" "$_new/tree" && _keep_new; then
    printf '%s\t%s\t%s\n' "$1" "$2" "$_is" >> "$WORK/brought"
    return 0
  fi
  "$_system_rm" -rf "${_new:?}"
  return 1
}

_fetched_into() {
  _in=$WORK/fetched
  [ ! -d "$OWN/data" ] || _in=$OWN/cache/git
  _new=$_in/new.$$
}

_files_of_commit() { # address, version, folder
  # With its address as origin, as a clone has it: by that git-lfs finds what it brings.
  if ! { _is_whole "$2" && git init -q "$3" && git -C "$3" remote add origin "$1" &&
    git -C "$3" -c protocol.version=2 fetch -q --depth 1 --no-tags origin "$2" </dev/null &&
    git -C "$3" checkout -q --force --detach "$2" </dev/null; } 2>/dev/null; then
    "$_system_rm" -rf "${3:?}"
    git clone -q --no-checkout "$1" "$3" </dev/null || return 1
  fi
  _is=$(git -C "$3" rev-parse -q --verify "$2^{commit}") || { echo "$1 has no $2" >&2; return 1; }
  git -C "$3" checkout -q --force --detach "$_is" </dev/null && _note_commit "$3" "$2" "${3%/*}/commit" && "$_system_rm" -rf "$3/.git"
}

# _note_commit <repository> <version> <file>
_note_commit() { { git -C "$1" rev-parse HEAD && printf '%s\n' "$2" && git -C "$1" -c core.quotePath=off ls-files; } > "$3" 2>/dev/null; }

_keep_new() {
  _kept=$_in/$_is
  # Another "plan" may have brought it meanwhile. One that lacks something is what a cut has left.
  if [ -d "$_kept/tree" ] && [ -s "$_kept/commit" ]; then "$_system_rm" -rf "${_new:?}"; return 0; fi
  "$_system_rm" -rf "${_kept:?}" && "$_system_mv" "$_new" "$_kept"
}

# What this script has already laid elsewhere is not asked for twice: the maker's files are copied from there, and not what
# was made beside them. Sets _kept as above.
_from_beside() { # version
  [ -n "${_laid_at:-}" ] && [ "$_laid_at" != "$PROGRAM" ] && [ -s "$_laid_at.commit" ] && _stands_at "$_laid_at" "$1" || return 1
  _fetched_into
  "$_system_rm" -rf "${_new:?}"
  sed '1,2d; s|^|./|' "$_laid_at.commit" > "$WORK/listed"
  if "$_system_mkdir" -p "$_new/tree" && (cd "$_laid_at" && COPYFILE_DISABLE=1 tar -cf "$_new/tar" -T "$WORK/listed") 2>/dev/null &&
    tar -xf "$_new/tar" -C "$_new/tree" && "$_system_rm" -f "$_new/tar" && "$_system_cp" "$_laid_at.commit" "$_new/commit" && _keep_new; then return 0; fi
  "$_system_rm" -rf "${_new:?}"
  return 1
}

# The new one takes the place of the old one by renaming, so that a cut leaves one of them whole. What lies beside the old one:
#   .loading-dock-old and .commit.old   the old one, while the new one takes its place
#   .commit.new            the note of the new one. Without a .commit the new one is in its place already
_into_place() {
  # Nothing is lost when it fails before the old one is moved.
  if [ -s "$PROGRAM/.git/loading-dock" ]; then _without_history "" || return 1; fi
  mkdir -p "$(dirname "$PROGRAM")" && rm -rf "$PROGRAM.loading-dock-new" && mv "$_kept/tree" "$PROGRAM.loading-dock-new" && cp "$_kept/commit" "$PROGRAM.commit.half" || return 1
  if [ -e "$PROGRAM" ] && [ -s "$PROGRAM.commit" ]; then
    mv "$PROGRAM.commit.half" "$PROGRAM.commit.new" && mv "$PROGRAM" "$PROGRAM.loading-dock-old" && mv "$PROGRAM.commit" "$PROGRAM.commit.old" || return 1
  else
    rm -rf "$PROGRAM" "$PROGRAM.commit" && mv "$PROGRAM.commit.half" "$PROGRAM.commit.new" || return 1
  fi
  mv "$PROGRAM.loading-dock-new" "$PROGRAM" && _from_the_old || return 1
  rm -rf "$_kept"
}

_after_a_cut() {
  if [ ! -e "$PROGRAM" ] && [ -d "$PROGRAM.loading-dock-old" ]; then
    [ ! -f "$PROGRAM.commit.old" ] || mv "$PROGRAM.commit.old" "$PROGRAM.commit" || return 1
    mv "$PROGRAM.loading-dock-old" "$PROGRAM" || return 1
  elif [ -e "$PROGRAM" ] && [ ! -s "$PROGRAM.commit" ] && [ -s "$PROGRAM.commit.new" ]; then
    _from_the_old || return 1
  fi
  rm -rf "$PROGRAM.loading-dock-old" "$PROGRAM.loading-dock-new" "$PROGRAM.commit.old" "$PROGRAM.commit.new" "$PROGRAM.commit.half"
}

# What the plugin has made beside the maker's files goes on: what npm brought, or a browser.
_from_the_old() {
  if [ -d "$PROGRAM.loading-dock-old" ]; then
    (cd "$PROGRAM.loading-dock-old" && find . ! -name .) | sed 's|^\./||' | _LIST=$PROGRAM.commit.old LC_ALL=C awk '
      BEGIN {
        while ((getline line < ENVIRON["_LIST"]) > 0) if (++n > 2) {
          has[line]
          while (sub(/\/[^\/]*$/, "", line)) has[line]
        }
      }
      last != "" && index($0, last "/") == 1 { next }
      !($0 in has) { last = $0; print }' > "$WORK/beside" || return 1
    while IFS= read -r _one; do
      [ ! -e "$PROGRAM/$_one" ] && [ ! -L "$PROGRAM/$_one" ] && [ -e "$PROGRAM.loading-dock-old/$_one" ] || continue
      mkdir -p "$(dirname "$PROGRAM/$_one")" && mv "$PROGRAM.loading-dock-old/$_one" "$PROGRAM/$_one" || return 1
    done < "$WORK/beside"
  fi
  mv "$PROGRAM.commit.new" "$PROGRAM.commit" && rm -rf "$PROGRAM.loading-dock-old" "$PROGRAM.commit.old"
}

# What an older Loading Dock brought has its whole history in it.
_without_history() { # version
  [ -d "$PROGRAM/.git" ] || return 0
  if [ ! -s "$PROGRAM.commit" ]; then
    [ -s "$PROGRAM/.git/loading-dock" ] && _note_commit "$PROGRAM" "$1" "$PROGRAM.commit.half" && mv "$PROGRAM.commit.half" "$PROGRAM.commit" || return 1
  fi
  rm -rf "$PROGRAM/.git"
}

# past [again]   sets PAST to a repository with the commits and the trees behind what "fetch" brought, for those who compare what
# stands here with an earlier version. A file comes only when it is asked for, where the address can do that. "again" has it ask
# for what is new there. Fails, and says so, when git does not bring it.
past() {
  _stood=$(at_commit) || return 1
  PAST=$WORK/past/$NAME
  [ ! -d "$OWN/data" ] || PAST=$OWN/cache/past/$NAME
  if [ "$(git --git-dir="$PAST" config remote.origin.url 2>/dev/null)" != "$_address" ]; then
    _new=$PAST.new.$$
    "$_system_rm" -rf "${_new:?}" "${PAST:?}"
    "$_system_mkdir" -p "$(dirname "$PAST")"
    if { git clone -q --bare --filter=blob:none "$_address" "$_new" || { "$_system_rm" -rf "$_new"; git clone -q --bare "$_address" "$_new"; }; } </dev/null 2>/dev/null &&
      "$_system_mv" "$_new" "$PAST"; then : > "$WORK/past.$NAME"
    else
      "$_system_rm" -rf "${_new:?}"
      _no_past
      return 1
    fi
  fi
  if ! _has_past || { [ "${1:-}" = again ] && [ ! -f "$WORK/past.$NAME" ]; }; then
    git --git-dir="$PAST" fetch -q origin "+refs/heads/*:refs/heads/*" --tags </dev/null 2>/dev/null && : > "$WORK/past.$NAME"
  fi
  # A commit may be on no branch.
  _has_past || git --git-dir="$PAST" fetch -q origin "$_stood" </dev/null 2>/dev/null
  _has_past || { _no_past; return 1; }
}

_has_past() { GIT_NO_LAZY_FETCH=1 git --git-dir="$PAST" cat-file -e "$_stood^{commit}" 2>/dev/null; }

_no_past() { waits "git does not bring the history of $_address, so nobody can tell which version stands on $COMPUTER. See that $COMPUTER reaches it, then loading-dock up $COMPUTER"; }

# In a look nothing comes, unless a third word says that the look has to read it.
archive() {
  [ -n "$2" ] || { broken "nobody wrote down the sum of $1" "add it to the settings of $NAME"; return 1; }
  [ "$(cat "$PROGRAM/.archive" 2>/dev/null)" != "$2" ] || return 0
  if [ -n "$LOOK" ]; then
    if [ -z "${3:-}" ]; then will_bring; return 0; fi
    : > "$WORK/own-copy"
    mkdir -p "$WORK/aside"
    stands_aside
  fi
  _first=
  [ -e "$PROGRAM" ] || _first=yes
  curl -fsSL "$1" -o "$CACHE/archive" </dev/null
  _sum=$(_sum_of "$CACHE/archive")
  if [ "$_sum" != "$2" ]; then
    printf '  %s: the sum of what came is "%s", and "%s" was written down\n' "$NAME" "$_sum" "$2"
    broken "$1 is not the file it should be" "leave it, and tell the person that this address gives out something else than before"
    return 1
  fi
  rm -rf "$PROGRAM.loading-dock-new" "$PROGRAM.loading-dock-open"
  mkdir -p "$PROGRAM.loading-dock-open"
  case $1 in
    *.zip) unzip -q "$CACHE/archive" -d "$PROGRAM.loading-dock-open" </dev/null ;;
    *) tar -xzf "$CACHE/archive" -C "$PROGRAM.loading-dock-open" ;;
  esac
  # Some makers put all into one folder, and some do not.
  _only=$(ls -A "$PROGRAM.loading-dock-open")
  if [ -d "$PROGRAM.loading-dock-open/$_only" ]; then mv "$PROGRAM.loading-dock-open/$_only" "$PROGRAM.loading-dock-new"; rmdir "$PROGRAM.loading-dock-open"
  else mv "$PROGRAM.loading-dock-open" "$PROGRAM.loading-dock-new"
  fi
  echo "$2" > "$PROGRAM.loading-dock-new/.archive"
  rm -rf "$PROGRAM" "$PROGRAM.commit" "$CACHE/archive"
  mv "$PROGRAM.loading-dock-new" "$PROGRAM"
  if [ -n "$_first" ]; then _told "brought $1"; else did "brought $1"; fi
}

# bring <folder> [.]   copies a folder of the plugin into $PROGRAM, or with a point its content alone.
bring() {
  _into=$PROGRAM/$1
  [ "${2:-}" != . ] || _into=$PROGRAM
  if diff -r "$PLUGIN/$1" "$_into" >/dev/null 2>&1; then return 0; fi
  if [ -n "$LOOK" ]; then
    : > "$WORK/own-copy"
    if [ "${2:-}" = . ]; then stands_aside; _into=$PROGRAM; fi
    case $_into in "$WORK"/*) _own_aside "$_into" ;; *) will_bring; return 0 ;; esac
  fi
  _first=
  [ -e "$_into" ] || _first=yes
  rm -rf "${_into:?}"
  mkdir -p "${_into%/*}"
  cp -R "$PLUGIN/$1" "$_into"
  if [ -n "$_first" ]; then _told "brought its folder $1"; else did "brought its folder $1"; fi
}

# installer <shell> <address> <command>   runs it when there is no such command. One that somebody else has put there is
# used, and stays theirs, wherever it lies: "off" takes away only what this plugin brought.
installer() {
  if [ -n "${3:-}" ] && _at=$(command -v "$3"); then
    [ -z "$LOOK" ] || brought || see used program "$3 at $(_short "$_at")"
    return 0
  fi
  if [ -n "$LOOK" ]; then
    if [ -n "${3:-}" ]; then
      ! have "$3" || return 0
      see new program "$3, by the installer from $2"
    else see unknown program "what the installer from $2 brings"
    fi
    _lacked=${3:-${_lacked:-}}
    [ -z "$_lacked" ] || echo "$_lacked" >> "$WORK/brings"
    return 0
  fi
  curl -fsSL "$2" -o "$CACHE/installer" </dev/null
  _note installer
  if ! "$1" "$CACHE/installer" </dev/null > "$CACHE/installer.txt" 2>&1; then
    broken "the installer from $2 failed" "read $(_short "$CACHE/installer.txt") on $COMPUTER, then loading-dock up $COMPUTER"
    return 1
  fi
  did "ran the installer from $2"
}

# Whether this plugin ran an installer. What was there before it stays when the plugin goes.
brought() { _listed installer; }
