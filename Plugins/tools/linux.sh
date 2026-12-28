. "$PLUGIN/common.sh"
managers='apt-get dnf pacman'
without_manager="Install on $COMPUTER with what this system uses to install:"

# A container has the limits of the computer around it, and cannot raise them.
_in_container() {
  if have systemd-detect-virt; then systemd-detect-virt -cq
  else [ -f /.dockerenv ] || [ -f /run/.containerenv ]
  fi
}

# Debian keeps sysctl in a folder that a person's PATH does not have.
_limit() { PATH=$PATH:/usr/sbin:/sbin sysctl -n "fs.inotify.$1" 2>/dev/null; }

_watched_files() {
  ! _in_container || return 0
  files=$(_limit max_user_watches) && watchers=$(_limit max_user_instances) || return 0
  [ "$files" -lt 524288 ] || [ "$watchers" -lt 512 ] || return 0
  waits "So that browsers and dev servers can watch enough files, type on $COMPUTER: printf 'fs.inotify.max_user_watches=1048576\nfs.inotify.max_user_instances=1024\n' | sudo tee /etc/sysctl.d/60-watched-files.conf && sudo sysctl --system"
}

check() {
  _tools
  _watched_files
}
