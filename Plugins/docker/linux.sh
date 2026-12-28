_bring() {
  me=$(id -un)
  join="sudo usermod -aG docker $me"
  if have apt-get; then
    # Debian calls the compose package otherwise than Ubuntu.
    if apt-cache show docker-compose-v2 >/dev/null 2>&1; then compose=docker-compose-v2; else compose=docker-compose; fi
    echo "sudo apt-get update && sudo apt-get install -y docker.io $compose docker-buildx && $join"
  elif have dnf; then echo "sudo dnf install -y moby-engine docker-compose docker-buildx && sudo systemctl enable --now docker && $join"
  elif have pacman; then echo "sudo pacman -S --needed docker docker-compose docker-buildx && sudo systemctl enable --now docker && $join"
  else echo "install Docker with its compose and buildx from the packages of this system, then $join"
  fi
}

_in_group() {
  case " $1 " in *" docker "*) ;; *) return 1 ;; esac
}

check() {
  if ! have docker; then
    waits "There is no Docker on $COMPUTER. Type there, and sign out and in: $(_bring). Who is in the group docker can do all that an administrator can"
    return 0
  fi
  ! docker info >/dev/null 2>&1 </dev/null || return 0
  me=$(id -un)
  if ! _in_group "$(id -nG "$me")"; then
    waits "Docker on $COMPUTER is not open to $me. Type there: sudo usermod -aG docker $me, then sign out and in. Who is in the group docker can do all that an administrator can"
  elif ! _in_group "$(id -nG)"; then
    waits "Sign out of $COMPUTER and in again, or restart it, so that $me can use Docker"
  else
    waits "Docker does not answer on $COMPUTER. Type there: sudo systemctl enable --now docker"
  fi
}
