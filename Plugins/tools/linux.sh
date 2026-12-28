. "$PLUGIN/common.sh"
managers='apt-get dnf pacman'
without_manager="Install on $COMPUTER with what this system uses to install:"

check() { _tools; }
