The person needs one account for all their computers and the phone. The free one is enough for a person at home.
Signing in is theirs. On the phone they install the app Tailscale and sign in with the same account.
A page with https needs two switches of the network: open https://login.tailscale.com/admin/dns, and turn on MagicDNS
and HTTPS Certificates. The name of a computer, as in attic.example.ts.net, is the first `DNSName` in `tailscale status --json`.
Loading Dock never installs or removes Tailscale itself, because both need an administrator.
