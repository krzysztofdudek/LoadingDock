up() {
  # Somebody's own Node stays in front without a yes. "check" says whether it is new enough.
  if taken node "$version" "npm npx"; then return 0; fi
  case $(uname -m) in arm64 | aarch64) kind=arm64 ;; *) kind=x64 ;; esac
  kind=$(uname -s | tr 'A-Z' 'a-z')-$kind
  archive "https://nodejs.org/dist/v$version/node-v$version-$kind.tar.gz" "$(printf '%s\n' "$sums" | sed -n "s/^$kind //p")"
  launcher node "$PROGRAM/bin/node"
  # What npm installs for all projects would lie in the folder of this version, and go with it.
  launcher npm env "NPM_CONFIG_PREFIX=$HOME/.local" "$PROGRAM/bin/node" "$PROGRAM/lib/node_modules/npm/bin/npm-cli.js"
  launcher npx "$PROGRAM/bin/node" "$PROGRAM/lib/node_modules/npm/bin/npx-cli.js"
}

check() {
  if ! found=$(node --version 2>&1); then
    if taken node; then waits "The node at $(_short "$(command -v node)") on $COMPUTER is not from Loading Dock, and does not start. Mend it, or take it away"
    else broken "Node does not start: $found" "loading-dock up $COMPUTER"
    fi
    return
  fi
  found=${found#v}
  [ "${found%%.*}" -ge "${version%%.*}" ] ||
    waits "$COMPUTER has a Node $found of its own at $(_short "$(command -v node)"), and ${version%%.*} is needed. Renew it the way it came"
}
