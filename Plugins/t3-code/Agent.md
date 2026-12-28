On a Mac it is an app with a window. On a Linux it is a service, and the person opens it from the Mac or the phone.
Where a T3 server runs already without a service, or the T3 app of another computer starts it over ssh, no service is
added and that server stays. Never run `t3 service install` there: it would be a second server.
To let a device in, the person types `t3 pair --tailscale` on the Linux, within five minutes scans the code with the phone, or
opens the link on the Mac. This opens T3 to their private network, so say so before. The code is for them alone.
`t3 status` shows whether other devices can reach it. "works" does not say that any has been let in.
Links, for `links` (one way, 30 days; for both ways do it twice). Full access lets the agents of one computer run anything
on the other, so ask first. The code is a password: keep it in a variable, never in a file or an answer. From where you sit, both
in one command of your shell, because the next one no longer knows the variable:
`code=$(ssh <to> 'cd ~ && ~/.local/bin/t3 pair --label <from> --ttl 5m' | sed -n 's/^Token: //p') &&
ssh <from> "cd ~ && ~/.local/bin/t3 environment link <address> --pairing-code $code --access full-access"; unset code`.
On a Mac the command is `~/.t3/bin/t3`. The other T3 must answer at the address: `t3 pair --tailscale` publishes it so.
Notifications, for `phone`, on the computer itself: `t3 connect login --headless` prints a link that the person approves
within 10 minutes; keep it running meanwhile. Then `t3 connect publish`. It holds after a restart of the server
(`t3 service restart`, on a Mac quit and open the app; where there is no service, what started the server restarts it),
which ends all running work: ask before.
Never `t3 connect link`, also when `t3 connect status` proposes it: it opens a tunnel.
In auto mode Claude Code may refuse a call that the hook of `route` has changed; then name the profile in the call.
