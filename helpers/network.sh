# --- the private network ----------------------------------------------------------------------------------------------

in_network() { _tailscale status >/dev/null 2>&1; }

# addresses_of <plugin> <setting> <names, one on each line>
# The addresses of those devices of the private network, one on each line. Fails with what the person has to hear.
addresses_of() {
  # A device that another network shares into this one may have the same name, so only names of this network count.
  _tailscale status --json 2>/dev/null | _WANT=$3 awk -F '"' -v computer="$COMPUTER" -v plugin="$1" -v setting="$2" '
    $2 == "DNSName" {
      dot = index($4, ".")
      if (domain == "") domain = substr($4, dot)
      device = dot && substr($4, dot) == domain ? substr($4, 1, dot - 1) : ""
      if (device != "") there = there (there == "" ? "" : ", ") device
    }
    $2 == "TailscaleIPs" && /\[[ \t]*$/ { inside = 1; next }
    inside && /\]/ { inside = 0; device = "" }
    inside && device != "" { at[device] = at[device] $2 "\n" }
    END {
      count = split(ENVIRON["_WANT"], wanted, "\n")
      for (i = 1; i <= count; i++) {
        name = tolower(wanted[i])
        gsub(/[^a-z0-9]+/, "-", name)
        if (name in at) out = out at[name]
        else missing = missing (missing == "" ? "" : ", ") wanted[i]
      }
      if (missing == "") { printf "%s", out; exit }
      printf "The private network of %s has no device %s, which %s of %s names. It has: %s\n", computer, missing, setting, plugin, there
      exit 1
    }'
}

# Says it when Tailscale refused to open a port because this user may not.
_may_not_open() {
  grep -qsi 'denied' "$CACHE/door.txt" || return 1
  waits "Type on $COMPUTER: sudo tailscale set --operator=$(id -un). Then loading-dock up $COMPUTER"
}

door() {
  # When nobody says which ports are open, this one may be somebody's.
  if ! _tailscale serve status > "$WORK/doors" 2>/dev/null && ! _listed "door$_tab$1" && in_network; then
    if [ -n "$LOOK" ]; then see unknown door "$1"; _note "door$_tab$1"; return 0; fi
    waits "Tailscale on $COMPUTER does not say which ports are open. Type tailscale serve status there, and read what it says"
    return 1
  fi
  if ! _listed "door$_tab$1" && _has_door "$1" < "$WORK/doors"; then
    _leads=$(_door_leads "$1" < "$WORK/doors") || :
    if [ -n "$_leads" ] && _agreed door "$1"; then
      echo "$_leads" > "$WORK/door.leads" && _hold_door "$1" || { _not_kept "port $1"; return 1; }
      _replaced door "$1"
      _door_off "$1" || :
      did "closed port $1, which led to $_leads"
      _tailscale serve status > "$WORK/doors" 2>/dev/null || :
    elif [ "$_leads" != "$2" ] || [ -z "$LOOK$TAKES" ]; then
      in_the_way "On $COMPUTER port $1 is open already, and Loading Dock did not open it. Close it, or choose another one" door "$1" || return 1
      differs "it leads to ${_leads:-something else}, and would lead to $2"
      [ -z "$_leads" ] || [ ! -f "$KEPT/doors/$1" ] || _says_not_this_one
      # When more or less than one address stands behind it, or the internet comes in, nobody could put it back.
      [ -z "$_leads" ] || printf '%s\n%s\n%s\n%s\n' "$NAME" "$_other" "$_leads" "$2" | _signed
      return 0
    elif [ -n "$LOOK" ]; then see same door "$1"
    else taken_over door "$1"
    fi
  elif [ -n "$LOOK" ] && ! _listed "door$_tab$1"; then see new door "$1"
  fi
  _note "door$_tab$1"
  [ -z "$LOOK" ] || return 0
  ! _has_door "$1" < "$WORK/doors" || return 0
  if ! in_network; then
    waits "$COMPUTER is not in the private network yet, so nobody else reaches port $1"
    return 0
  fi
  if _open_door "$1" "$2"; then did "opened port $1 to the private network. Its first visit can take a minute, for the certificate"
  elif _may_not_open; then :
  else waits "Tailscale has not opened port $1 on $COMPUTER. It says: $(tr -s '\n\t ' ' ' < "$CACHE/door.txt")"
  fi
}

# Where the network does not allow this yet, Tailscale shows a link and waits for good.
_open_door() {
  _tailscale serve --bg --https="$1" "$2" </dev/null > "$CACHE/door.txt" 2>&1 &
  _number=$!
  (_stops_after_20 $_number) >/dev/null 2>&1 &
  wait $_number 2>/dev/null || :
  _call_off $!
  _door_is_open "$1"
}

# Only the lines that begin a share: what stands under them names the local port. The usual port of https is not written.
_door_is_open() { _tailscale serve status 2>/dev/null | _has_door "$1"; }
_has_door() {
  _port=":$1"
  [ "$1" != 443 ] || _port="(:443)?"
  grep -qE "^(\|-- )?(https|tcp)://[^ /:]+$_port([ /]|\$)"
}

# Where a port leads, when all of it leads to one address and only the private network comes in.
_door_leads() {
  awk -v port="$1" '
    /^(\|-- )?(https|tcp):\/\// {
      host = $0
      sub(/^(\|-- )?(https|tcp):\/\//, "", host)
      sub(/[ \/].*/, "", host)
      here = (host ~ /:/ ? substr(host, index(host, ":") + 1) : "443") == port
      if (here && $0 !~ /^https:.* \(tailnet only\)$/) wrong = 1
      next
    }
    here && NF { count++; line = $0 }
    END {
      if (wrong || count != 1 || !sub(/^\|-- \/ +proxy /, "", line)) exit 1
      print line
    }'
}

# close_doors "<why>"   closes each port that this plugin has opened. For "withdraw". No service starts again for that.
close_doors() { ! _made | grep -q "^door$_tab" || act "$1" _close_doors; }
_close_doors() {
  _made | grep "^door$_tab" > "$WORK/closing"
  while IFS= read -r _line; do
    _take "$_line"
    # Without Tailscale no port of it is open. One that is there and gives no answer may open it again when it runs.
    if { have tailscale || [ -x /Applications/Tailscale.app/Contents/MacOS/Tailscale ]; } && { ! _tailscale serve status > "$WORK/doors" 2>/dev/null || _has_door "$_thing" < "$WORK/doors"; }; then
      waits "Port $_thing on $COMPUTER may still be open to somebody whom the card no longer lets in, because Tailscale did not close it. See that Tailscale runs there, then loading-dock up $COMPUTER"
      return 1
    fi
  done < "$WORK/closing"
}

_door_off()     { _tailscale serve --https="$1" off </dev/null >/dev/null 2>&1; }
