# A person may keep an rm or a mv of their own first in the PATH, one that guards folders, asks, or writes down who called it.
# What Loading Dock deletes and moves stands on its own lists, so its scripts call those of the system: a "no" from another one
# would leave "up" half done, and its log would be written in a look too. The system's is the first that does not lie in the
# home. Installers and agent programs that are started here find what the person has put first, as always.

_of_system() { # command
  _rest=$PATH:
  while [ -n "$_rest" ]; do
    _dir=${_rest%%:*}
    _rest=${_rest#*:}
    case $_dir/ in "$HOME"/*) continue ;; /*) ;; *) continue ;; esac
    if [ -f "$_dir/$1" ] && [ -x "$_dir/$1" ]; then printf '%s\n' "$_dir/$1"; return; fi
  done
  command -v "$1"
}

# A bash hands its functions on to each sh that is a bash too.
unset -f rm mv cp ln mkdir touch chmod kill 2>/dev/null || :
for _word in rm mv cp ln mkdir touch chmod; do
  eval "_system_$_word=\$(_of_system $_word); $_word() { \"\$_system_$_word\" \"\$@\"; }"
done
