# ready.sh on [open…]     typed once with sudo, inside a machine of OrbStack: makes it ready
# ready.sh off            takes that away
# ready.sh look [open…]   needs no root: says what is missing, what waits for a restart, and what the person has to decide
#
# "open" is what this machine may reach on the Mac or beside it: a port of the Mac, or address:port of another device.
#
# The /tmp unit, the tailscaled drop-in, the limit of open files, the switch for updates and the idea of these checks
# come from t3os (MIT, Copyright (c) 2026 T3 Tools Inc., see LICENSE.t3os): github.com/pingdotgg/t3os, and the folder
# for OrbStack in the fork by Krzysztof Dudek, github.com/krzysztofdudek/t3os.
#
# Never a sysctl: all OrbStack machines on a Mac share one kernel.
# Nothing that somebody else wrote is written over. "made" lists what "on" made, and "off" takes only that.

# Empty on a real machine. The tests put their throwaway folder here, and sudo does not hand it on.
top=${ORB_ROOT:-}
lib=$top/usr/local/lib/loading-dock
made=$lib/made
verb=${1:-}
[ $# = 0 ] || shift
open=$*

has_line() { grep -qsxF "$1" "$made"; }
note() { has_line "$1" || echo "$1" >> "$made"; }

folder() {
  [ ! -d "$1" ] || return 0
  folder "${1%/*}"
  mkdir "$1"
  note "dir ${1#"$top"}"
}

# file <path> <name for the person>, with the text on its input.
file() {
  at=$top$1
  text=$(cat)
  if [ -e "$at" ] || [ -L "$at" ]; then
    if [ "$(cat "$at" 2>/dev/null)" = "$text" ]; then return 0; fi
    if ! has_line "file $1" || ! cmp -s "$at" "$lib/ours$1"; then
      echo "person $1 is not as Loading Dock writes it, and was left. Move it away, or keep it and go without: $2"
      return 0
    fi
  fi
  if [ "$verb" = look ]; then echo "missing $2"; return 0; fi
  folder "${at%/*}"
  mkdir -p "$lib/ours${1%/*}"
  note "file $1"
  printf '%s\n' "$text" > "$lib/ours$1"
  printf '%s\n' "$text" > "$at"
  echo "wrote $1"
}

# A unit that is masked is a link to nothing.
mask() {
  at=$top$1
  if [ -L "$at" ] && [ "$(readlink "$at")" = /dev/null ]; then return 0; fi
  if [ -e "$at" ] || [ -L "$at" ]; then
    echo "person $1 is there already, and was left. So a program may wait for a keyring"
    return 0
  fi
  if [ "$verb" = look ]; then echo "missing no keyring"; return 0; fi
  folder "${at%/*}"
  note "link $1"
  ln -s /dev/null "$at"
}

# unit <name> <name for the person>
unit() {
  ! systemctl is-enabled -q "$1" 2>/dev/null || return 0
  if [ "$verb" = look ]; then echo "missing $2"; return 0; fi
  note "unit $1"
  systemctl daemon-reload
  systemctl enable -q "$1"
}

packages() {
  want=
  command -v nft >/dev/null 2>&1 || want=nftables
  command -v unattended-upgrade >/dev/null 2>&1 || want="$want unattended-upgrades"
  [ -n "$want" ] || return 0
  if [ "$verb" = look ]; then echo "missing the packages"; return 0; fi
  export DEBIAN_FRONTEND=noninteractive
  apt-get -q update
  # shellcheck disable=SC2086
  apt-get -q -y install $want
}

# Commands over ssh read no .bashrc on their own. With SSH_CLIENT set, bash reads it.
environment() {
  at=$top/etc/environment
  ! grep -qs '^SSH_CLIENT=' "$at" || return 0
  if [ "$verb" = look ]; then echo "missing the commands over ssh"; return 0; fi
  [ -f "$at" ] || { : > "$at"; note "new /etc/environment"; }
  [ -z "$(tail -c 1 "$at")" ] || echo >> "$at"
  note "environment /etc/environment"
  echo 'SSH_CLIENT=orbstack' >> "$at"
}

# The rules of what the card opens.
opened() {
  for one in $open; do
    case $one in
      *:*) echo "    ip daddr ${one%:*} tcp dport ${one##*:} accept" ;;
      *) echo "    ip daddr 0.0.0.0/8 tcp dport $one accept" ;;
    esac
  done
}

# All that needs root, the same list for "on" and "look".
each() {
  packages

  file /etc/loading-dock/network.nft "the way to the Mac closed" <<NFT
# This machine reaches the internet through the Mac, and so would reach as the Mac does: the Mac itself, under a name of
# OrbStack also what listens there on localhost alone, the other machines, the home network and Tailscale. All of it lies
# in ranges that are private by a standard, or in the first one, where OrbStack has its own addresses. They are refused on
# the way out through OrbStack, for containers too. By IPv6 the Mac and the devices at home have public addresses, which
# nothing here can tell from the internet, so all of it is refused, and IPv4 leads there. A Tailscale inside this machine has its own interface. What it sends
# out itself bears its mark, and may go straight to the person's computers.
table inet loading_dock
delete table inet loading_dock
table inet loading_dock {
  chain out { type filter hook output priority filter; policy accept; jump closed; }
  chain containers { type filter hook forward priority filter; policy accept; jump closed; }
  chain closed {
    oifname != "eth0" return
    ct state established,related accept
    meta mark and 0xff0000 == 0x80000 accept
    meta l4proto ipv6-icmp accept
    udp dport 67 accept
    ip daddr 0.0.0.0/8 meta l4proto { tcp, udp } th dport 53 accept
$(opened)
    ip daddr { 0.0.0.0/8, 10.0.0.0/8, 100.64.0.0/10, 169.254.0.0/16, 172.16.0.0/12, 192.168.0.0/16 } jump refused
    meta nfproto ipv6 jump refused
  }
  chain refused {
    meta l4proto tcp reject with tcp reset
    reject
  }
}
NFT
  file /etc/systemd/system/loading-dock-network.service "the way to the Mac closed" <<'UNIT'
[Unit]
Description=Loading Dock: the way to the Mac and through it closed
After=nftables.service
PartOf=nftables.service

[Service]
Type=oneshot
RemainAfterExit=yes
ExecStart=/usr/sbin/nft -f /etc/loading-dock/network.nft
ExecStop=/usr/sbin/nft delete table inet loading_dock

[Install]
WantedBy=multi-user.target
UNIT
  unit loading-dock-network.service "the way to the Mac closed"

  # It deletes what lies in /tmp, so it may run only while the machine starts. Whatever is started later asks systemd for
  # sysinit.target, and that for this unit again. The file in /run, which "on" makes, holds it back until the restart.
  file /etc/systemd/system/loading-dock-tmp.service "/tmp on the disk" <<'UNIT'
# /tmp on the disk. OrbStack mounts a RAM disk there before systemd starts, so masking tmp.mount has no effect here.
[Unit]
Description=Loading Dock: /tmp on the disk and not in memory
DefaultDependencies=no
After=local-fs.target
Before=systemd-tmpfiles-setup.service sysinit.target shutdown.target
Conflicts=shutdown.target
ConditionPathIsMountPoint=/tmp
ConditionPathExists=!/run/loading-dock-tmp-later

[Service]
Type=oneshot
RemainAfterExit=yes
# "-l", because something may hold a file there already.
ExecStart=/usr/bin/umount -l /tmp
ExecStart=/usr/bin/chmod 1777 /tmp
# A restart empties a RAM disk, and a disk keeps what was there.
ExecStart=/usr/bin/find /tmp -xdev -mindepth 1 -delete

[Install]
WantedBy=sysinit.target
UNIT
  unit loading-dock-tmp.service "/tmp on the disk"

  for one in system user; do
    file /etc/systemd/$one.conf.d/50-loading-dock.conf "more open files" <<'CONF'
[Manager]
DefaultLimitNOFILE=65536:1048576
DefaultLimitCORE=0
CONF
  done
  file /etc/security/limits.d/50-loading-dock.conf "no memory dumps" <<'CONF'
* hard core 0
CONF

  for one in service socket; do mask /etc/systemd/user/gnome-keyring-daemon.$one; done
  for one in org.freedesktop.secrets org.gnome.keyring; do
    file /usr/local/share/dbus-1/services/$one.service "no keyring" <<DBUS
[D-BUS Service]
Name=$one
Exec=/bin/false
DBUS
  done

  file /etc/systemd/system/tailscaled.service.d/50-loading-dock.conf "names after a hard stop" <<'CONF'
# Tailscale replaces OrbStack's link /etc/resolv.conf with a file of its own, and puts the link
# back only at a clean stop. After any other stop it finds its own file, and then only names on
# the tailnet resolve. So give it the link of OrbStack at every start.
[Service]
ExecStartPre=/bin/sh -c '[ -L /etc/resolv.conf ] || ! grep -q "generated by tailscale" /etc/resolv.conf || \
  for file in /run/orbstack/resolv.conf /opt/orbstack-guest/etc/resolv.conf; do \
    if [ -e "$$file" ]; then ln -sfn "$$file" /etc/resolv.conf; break; fi; done'
CONF

  environment

  file /etc/apt/apt.conf.d/52loading-dock-upgrades "security updates" <<'CONF'
APT::Periodic::Update-Package-Lists "1";
APT::Periodic::Unattended-Upgrade "1";
CONF
}

look() {
  each
  systemctl is-active -q loading-dock-network.service ||
    [ ! -f "$top/etc/systemd/system/loading-dock-network.service" ] || echo "missing the way to the Mac closed"
  # What counts only after a restart.
  [ "$(findmnt -no FSTYPE /tmp 2>/dev/null)" != tmpfs ] || echo "restart /tmp on the disk"
  [ "$(systemctl show -p DefaultLimitNOFILESoft --value 2>/dev/null)" = 65536 ] || echo "restart more open files"
  case $(cat "$top/proc/sys/kernel/core_pattern" 2>/dev/null) in
    '|/bin/false'* | '|/dev/null'*) ;;
    '|'*) echo "person the kernel hands memory dumps to a program, so no limit stops them. Its cure holds for all machines of the Mac: decide with your agent" ;;
  esac
  watched=$(cat "$top/proc/sys/fs/inotify/max_user_watches" 2>/dev/null)
  [ "${watched:-524288}" -ge 524288 ] || echo "person only $watched files can be watched, fewer than large projects need. Loading Dock does not change the kernel"
  unshare -Ur true 2>/dev/null || echo "person the sandbox of browsers does not work. Loading Dock does not change the kernel"
}

on() {
  set -e
  umask 022
  case $(uname -r) in *orbstack*) ;; *) echo "This is not a machine of OrbStack. Nothing was changed." >&2; exit 1 ;; esac
  [ -n "$top" ] || [ "$(id -u)" = 0 ] || { echo "Type it with sudo." >&2; exit 1; }
  mkdir -p "$lib"
  cp "$1" "$lib/ready.sh.new"
  mv -f "$lib/ready.sh.new" "$lib/ready.sh"
  : > "$top/run/loading-dock-tmp-later"
  each
  systemctl daemon-reload
  systemctl restart -q loading-dock-network.service
  echo "Ready. /tmp and the limit of open files count after a restart, on the Mac: orb restart $(uname -n)"
}

off() {
  [ -f "$made" ] || { echo "Nothing here was made by ready.sh."; return 0; }
  [ -n "$top" ] || [ "$(id -u)" = 0 ] || { echo "Type it with sudo." >&2; exit 1; }
  # Backwards, so that a folder is empty when its turn comes.
  awk '{ line[NR] = $0 } END { for (n = NR; n; n--) print line[n] }' "$made" > "$lib/back"
  while read -r kind what; do
    at=$top${what:?}
    case $kind in
      unit)
        [ "$what" != loading-dock-network.service ] || systemctl stop -q "$what" || :
        systemctl disable -q "$what" || : ;;
      file)
        if cmp -s "$at" "$lib/ours$what"; then rm -f "$at"
        elif [ -e "$at" ]; then echo "left $what, because somebody has changed it"
        fi ;;
      link) [ "$(readlink "$at")" != /dev/null ] || rm -f "$at" ;;
      environment)
        grep -vxF 'SSH_CLIENT=orbstack' "$at" > "$lib/environment" || :
        cat "$lib/environment" > "$at" ;;
      new) [ -s "$at" ] || rm -f "$at" ;;
      dir) rmdir "$at" 2>/dev/null || : ;;
    esac
  done < "$lib/back"
  systemctl daemon-reload
  rm -f "$top/run/loading-dock-tmp-later"
  rm -rf "${lib:?}"
  echo "What ready.sh made is gone. The packages stay. A restart brings back /tmp and the old limits."
}

case $verb in
  on) on "$0" ;;
  off) off ;;
  look) look ;;
esac
