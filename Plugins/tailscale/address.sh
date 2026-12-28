#!/bin/sh
# address.sh <list> [name]   where a service of the private network answers now

name=$2
tailscale=$(command -v tailscale) || tailscale=/Applications/Tailscale.app/Contents/MacOS/Tailscale
status=$("$tailscale" status --json 2>/dev/null)
case $status in
  *'"BackendState": "Running"'*) ;;
  *) echo "This computer is not in the private network: sign in to Tailscale on it." >&2; exit 1 ;;
esac

# Sets url, or why there is none.
find_it() {
  node=$(printf '%s\n' "$status" | awk -F '"' -v want="$1" '
    BEGIN { want = tolower(want); gsub(/[^a-z0-9]+/, "-", want) }
    $2 == "DNSName" { host = $4; sub(/\.$/, "", host) }
    $2 == "Online" { split(host, label, "."); if (label[1] == want) { print host, ($3 ~ /true/); exit } }')
  [ -n "$node" ] || { why="no computer $1 is in the private network"; return 1; }
  [ "${node#* }" = 1 ] || { why="$1 is not on now"; return 1; }
  # https first, and with time: the first visit waits for a certificate, and an https port answers plain http too.
  for scheme in https http; do
    url=$scheme://${node% *}:$2
    ! curl -s -o /dev/null --max-time 30 "$url" 2>/dev/null || return 0
  done
  why="nothing answers on port $2 of $1"
  return 1
}

found=
while IFS= read -r line; do
  [ -n "$line" ] || continue
  service=${line%%=*}
  [ -z "$name" ] || [ "$name" = "$service" ] || continue
  found=yes
  rest=${line#*=}
  computer=${rest%%:*}
  rest=${rest#*:}
  port=${rest%% *}
  what=${rest#"$port"}
  if find_it "$computer" "$port" </dev/null; then
    if [ -n "$name" ]; then echo "$url"; else echo "$service  answers  $url $what"; fi
  elif [ -n "$name" ]; then
    echo "$service is off: $why." >&2
    exit 1
  else
    echo "$service  off      ($why) $what"
  fi
done < "$1"
[ -z "$name" ] || [ -n "$found" ] || { echo "No service $name is named for this computer. address alone lists them." >&2; exit 1; }
