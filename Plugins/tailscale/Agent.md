What only the person can do, in this order. `check` says which is still missing.

1. Make one account for all their computers and the phone. The free one is enough for a person at home.
2. Install Tailscale on each computer and sign in there. It needs an administrator, so Loading Dock never does it.
3. Sign in on the phone, in the app Tailscale, with the same account.
4. For a page or service with https: open https://login.tailscale.com/admin/dns, and turn on MagicDNS and HTTPS Certificates.
5. For a computer that is always on: open https://login.tailscale.com/admin/machines, and choose Disable key expiry.
   Else it drops out after some months.

The network's name of a computer has to be the name of its card, in small letters, with a hyphen for a space. It can be
changed on the same page of machines. The full name, as in attic.example.ts.net, is the first `DNSName` in
`tailscale status --json`.

A service in `services` has to be reachable from the network: it listens on all addresses, or a `door` leads to it.
`address <name>` prints where it answers now, and `address` lists all. Put that in scripts, never a fixed address.
