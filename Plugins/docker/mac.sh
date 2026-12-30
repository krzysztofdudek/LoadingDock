check() {
  if ! have docker; then waits "There is no Docker on $COMPUTER. Install Docker Desktop or OrbStack there"
  elif [ "$(docker_machine)" = off ]; then waits "OrbStack is off on $COMPUTER, and Docker with it. Nothing here starts it. Open OrbStack there when you need Docker"
  elif ! docker info >/dev/null 2>&1 </dev/null; then waits "Docker does not answer on $COMPUTER. Start its app there"
  fi
}
