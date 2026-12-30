address_command() {
  [ -n "$services" ] || return 0
  while IFS= read -r one; do
    case $one in
      '' | ?*=?*:[0-9]*) ;;
      *) broken "services has \"$one\"" "write it as name=Computer:port and a sentence, then loading-dock up $COMPUTER"; return 1 ;;
    esac
  done <<END
$services
END
  printf '%s\n' "$services" > "$CACHE/services"
  lay "$CACHE/services" "$CONFIG/services"
  lay "$PLUGIN/address.sh" "$PROGRAM/address.sh"
  launcher address sh "$PROGRAM/address.sh" "$CONFIG/services"
}

up() { address_command; }

check() {
  # --operator lets the person open and close a port later without sudo.
  if ! have tailscale; then
    waits "Type on $COMPUTER: curl -fsSL https://tailscale.com/install.sh | sh && sudo tailscale up --operator=$(id -un). Then open the link it shows, and sign in"
  elif ! in_network; then
    waits "Type on $COMPUTER: sudo tailscale up --operator=$(id -un). Then open the link it shows, and sign in"
  else
    ahead "or type on it, not over the private network: sudo tailscale up --force-reauth --operator=$(id -un)"
  fi
}

ask_tailscale() { tailscale "$@"; }

# What works today and will not for long. $1 is the other way to a new key.
ahead() {
  status=$(ask_tailscale status --json 2>/dev/null) || :

  ends=$(printf '%s\n' "$status" | awk -F '"' -v today="$(date -u +%Y-%m-%d)" '
    function day(date,   p) {
      split(date, p, "-")
      if (p[2] < 3) { p[1]--; p[2] += 12 }
      return 365 * p[1] + int(p[1] / 4) - int(p[1] / 100) + int(p[1] / 400) + int((153 * p[2] - 457) / 5) + p[3]
    }
    $2 == "Self" { self = 1 }
    $2 == "Peer" { exit }
    self && $2 == "KeyExpiry" && day(substr($4, 1, 10)) - day(today) < 30 { print substr($4, 1, 10) }')
  [ -z "$ends" ] || waits "The key of $COMPUTER in the private network ends on $ends. Open https://login.tailscale.com/admin/machines and choose Disable key expiry for it, $1"

  # After the network got another name, serve keeps the old one, and nothing answers there.
  now=$(printf '%s\n' "$status" | awk -F '"' '$2 == "DNSName" { sub(/\.$/, "", $4); print $4; exit }')
  old=$(ask_tailscale serve status --json 2>/dev/null | awk -F '"' -v now="$now" '
    now != "" && $2 ~ /^[a-z0-9.-]+\.[a-z]+:[0-9]+$/ { host = $2; sub(/:.*/, "", host); if (host != now) { print host; exit } }')
  [ -z "$old" ] || broken "ports on $COMPUTER are still shared under its old name $old" "ask the person, because this also ends what they shared by hand, then type tailscale serve reset on $COMPUTER and loading-dock up $COMPUTER"
}
