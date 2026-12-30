a_computer_in_the_private_network_is_not_asked_to_join() { # case
  fleet
  on_desk '"tailscale": {}'
  dock plan Desk
  has "comes    tailscale"
  hasnt "joins the private network"
  : | put "$BED/desk/.tools/no-network"
  dock plan Desk
  has "* opens    tailscale: The computer joins the private network."
}

only_a_plugin_of_the_public_list_spares_the_yes_of_the_network() { # case
  fleet
  client
  joins='{ "plugin": 1, "what": "A bell", "joins_network": true, "opens": "The bell rings for the network", "changes_system": "It moves the clock" }'
  # A name of the public list makes nothing public.
  for one in Plugins/tailscale "Clients/Tallow Street Radio/Plugins/bell" "$BED/maker/Plugins/chime"; do
    echo "$joins" | put "$one/plugin.json"
    echo 'up() { :; }' | put "$one/linux.sh"
  done
  saved "$BED/maker" first
  on_desk "\"tailscale\": {}, \"chime\": { \"from\": \"$BED/maker\", \"version\": \"$(git -C "$BED/maker" rev-parse HEAD)\" }"
  swap "Clients/Tallow Street Radio/Computers/Booth.json" '"sets"' '"plugins": { "bell": {} }, "sets"'
  dock plan
  for one in tailscale chime bell; do
    has "* opens    $one: The bell rings for the network"
    has "* system   $one: It moves the clock"
  done
}

# A plugin that changes the system stands on the card of Desk itself, never in a set.
on_desk() { # the plugins, as in "awake": {}
  swap Computers/Desk.json '"sets": \["Everyday"\][^}]*}.*' "\"sets\": [\"Everyday\"], \"plugins\": { $1 } }"
}

# What "tailscale status --json" says on a computer: itself, and Attic as its peer. $1 is the day on which its key ends.
network() {
  put "$BED/desk/.tools/status.json" <<END
{
  "BackendState": "Running",
  "Self": {
    "DNSName": "desk.example.ts.net.",
    "Online": true,
    "KeyExpiry": "$1T12:00:00Z"
  },
  "Peer": {
    "nodekey:1": {
      "DNSName": "attic.example.ts.net.",
      "Online": false,
      "KeyExpiry": "2001-01-01T12:00:00Z"
    }
  }
}
END
}

a_service_is_found_by_its_name() { # case
  fleet
  swap Sets/Everyday.json '"tape-names": {}' '"tape-names": {}, "tailscale": { "services": ["speech=Desk:8300 Turns text into speech", "tapes=Attic:8400 Lists the tapes"] }'
  on_desk '"tailscale": {}'
  network 2999-01-01
  : | put "$BED/web/desk.example.ts.net:8300"
  dock up Desk
  has "works    "
  address() { said=$(HOME=$BED/desk "$BED/desk/.oma/bin/address" "$@" 2>&1); ended=$?; }
  address speech
  is "$said" "https://desk.example.ts.net:8300" "the address"
  address tapes
  is "$ended $said" "1 tapes is off: Attic is not on now." "a computer that is off"
  address
  has "speech  answers  https://desk.example.ts.net:8300  Turns text into speech"
  has "tapes  off      (Attic is not on now)  Lists the tapes"
}

a_key_that_ends_and_an_old_name_are_said_in_time() { # case
  fleet
  on_desk '"tailscale": {}'
  network 2999-01-01
  dock up Desk
  hasnt "waits"
  hasnt "broken"
  network 2001-01-01
  echo '    "desk.old.example.ts.net:4600": {' | put "$BED/desk/.tools/serve.json"
  dock check Desk
  has "The key of Desk in the private network ends on 2001-01-01."
  has "still shared under its old name desk.old.example.ts.net"
}
