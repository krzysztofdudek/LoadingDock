#!/bin/sh
# Taken from t3os (MIT, Copyright (c) 2026 T3 Tools Inc., see ../LICENSE.t3os): the list of the screen in
# stick/root/usr/local/lib/t3os/packages.sh, the install of Chrome in stick/root/usr/local/sbin/t3os-desktop-setup, and
# the line for its updates in stick/root/etc/apt/apt.conf.d/53t3os-apps, github.com/pingdotgg/t3os. Changed for
# Loading Dock.
#
# packages.sh look     needs no root: says which programs are missing
# sudo sh packages.sh  installs them. It is all of agent-desktops that needs root.

screen_packages="python3 tigervnc-standalone-server tigervnc-tools websockify openbox tint2 xdotool imagemagick x11-utils
  x11-xserver-utils fonts-noto-core fonts-noto-mono fonts-noto-color-emoji fonts-noto-cjk
  fonts-liberation2 fonts-dejavu-core"
commands="Xvnc vncpasswd websockify openbox tint2 xdotool import xprop xwininfo xdpyinfo xmodmap google-chrome-stable"

if [ "${1:-}" = look ]; then
  for one in $commands; do command -v "$one" >/dev/null 2>&1 || echo "$one"; done
  exit 0
fi

set -e
case $(uname -r) in *orbstack*) ;; *) echo "This is not a machine of OrbStack. Nothing was changed." >&2; exit 1 ;; esac
[ "$(id -u)" = 0 ] || { echo "Type it with sudo." >&2; exit 1; }
export DEBIAN_FRONTEND=noninteractive
apt-get -q update
apt-get -q -y install --no-install-recommends ca-certificates curl
folder=$(mktemp -d)
trap 'rm -rf "${folder:?}"' EXIT
chmod 755 "$folder"
# Google's package adds Google's apt source, from which the daily updates come.
curl -fsSL -o "$folder/chrome.deb" "https://dl.google.com/linux/direct/google-chrome-stable_current_$(dpkg --print-architecture).deb"
# shellcheck disable=SC2086
apt-get -q -y install --no-install-recommends "$folder/chrome.deb" $screen_packages
# Ubuntu's daily updater installs only Ubuntu's own fixes. Let it also update Chrome.
echo 'Unattended-Upgrade::Origins-Pattern:: "site=dl.google.com";' > /etc/apt/apt.conf.d/52agent-desktops-chrome
