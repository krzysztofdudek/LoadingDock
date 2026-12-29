# One "up" at a time on one computer. $OWN/lock holds a row of files, "number", "number.1", "number.2" and so on, each with the
# number of one process. The last one has the computer. When it was cut, the next in the row is free, and as a link comes whole
# or not at all, only one of several gets it. Nothing is taken out of the row: who has done its work renames the whole folder.

lock() {
  mkdir -p "$OWN/config" "$OWN/data" "$OWN/cache" "$OMA/areas" "$OWN/lock"
  # One of the same number may have been cut here, and its file may be the same as the one in the row.
  rm -f "$OWN/lock/$$"
  { echo $$ > "$OWN/lock/$$"; } 2>/dev/null
  _row=$OWN/lock/number
  _next=0
  while ! ln "$OWN/lock/$$" "$_row" 2>/dev/null; do
    # No file there means that the one who had it is just leaving, and took ours along.
    if [ ! -f "$_row" ] || is_at_work "$_row"; then
      rm -f "$OWN/lock/$$"
      [ -z "$_by" ] || say_at_work
      exit 4
    fi
    _next=$((_next + 1))
    _row=$OWN/lock/number.$_next
  done
  LOCKED=yes
  for _one in "$OWN"/lock.*; do [ ! -d "$_one" ] || rm -rf "$_one"; done
}

# In one step: from half a folder somebody else could take the lock, and then lose it with the rest.
unlock() { mv "$OWN/lock" "$OWN/lock.$$" 2>/dev/null && rm -rf "$OWN/lock.$$"; }

# Whether the process that a file of the row names is an "up" that still runs. Sets _by to its number.
is_at_work() {
  _by=$(cat "$1" 2>/dev/null)
  if [ -z "$_by" ]; then
    # An older Loading Dock made the file before it wrote into it. One that stays empty was left by a computer that lost its power.
    sleep 1
    _by=$(cat "$1" 2>/dev/null)
  fi
  [ -n "$_by" ] && [ "$_by" != $$ ] && kill -0 "$_by" 2>/dev/null || return 1
  # After a restart another program may have that number. Without ps nobody can tell, and then it counts as ours.
  case $(ps -ww -o args= -p "$_by" 2>/dev/null) in '' | *"/run up"*) return 0 ;; *) return 1 ;; esac
}

say_at_work() {
  echo "  stopped  the process $_by has this computer, as ~/${_row#"$HOME/"} says. To see whether it still runs, type on $COMPUTER: ps -ww -o args= -p $_by. Only when that shows no \"/run up\", delete the folder ~/.oma/loading-dock/lock"
}
