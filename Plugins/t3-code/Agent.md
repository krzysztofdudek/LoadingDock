On a Mac it is an app with a window. On a Linux it is a service, and the person opens it from the Mac or the phone.
Where a T3 server runs already without a service, or the T3 app of another computer starts it over ssh, no service is
added and that server stays. With `"service": "true"` one is added there too: it waits while the other server runs, and takes over
when that one ends, at the latest with the next start of the computer. The T3 app of the other computer then uses it. Propose it
where agents fail with "exited with code 1 before it started": a server that an app started over ssh may run in /init.scope.
The service takes only PATH from `~/.profile`. Any other variable that agents need, such as BROWSER, belongs into a file
`~/.config/environment.d/<name>.conf`, as NAME=value, and counts from the next start of the computer. Leave the unit of T3 as it is.
To let a device in, the person types `t3 pair --tailscale` on the Linux, within five minutes scans the code with the phone, or
opens the link on the Mac. This opens T3 to their private network, so say so before. The code is for them alone.
`t3 status` shows whether other devices can reach it. "works" does not say that any has been let in.
That is also how T3 gets into the private network where its server listens on 127.0.0.1 only, so there is no setting for it. It
is a port of Tailscale, 443 or the one behind `--tailscale-serve-port`, and stays after a restart. An agent may type it after
the person's yes, with `>/dev/null`, because it prints a code. Type it again when the network got another name. It takes a
port of something that is off just then, so look at `tailscale serve status` before.
Links, for `links` (one way, 30 days; for both ways do it twice). Full access lets the agents of one computer run anything
on the other, so ask the person before each new one. From the computer where they sit, in the folder of Loading Dock:
`sh Plugins/t3-code/link.sh <from> <to> <address>`. <from> and <to> are the words behind `ssh` on the cards, or `here` for the
computer where you type. The address is that of <to> in `links`, and T3 must answer there. The script makes a link, or renews
one that ends within 10 days with the access that it had, and leaves any other alone. It never shows the code. `check` prints
the line for each link that is missing or ends within 7 days.
Nothing renews a link by itself. When the person wants that, let them have a scheduled task of T3 on the computer where they
sit: once a week an agent types that line for each link they named, and tells them only what failed.
For `route_to`, `up` asks T3 which link is which computer. So link first, then `loading-dock up`.
Notifications, for `phone`, on the computer itself: `t3 connect login --headless` prints a link that the person approves
within 10 minutes; keep it running meanwhile. Then `t3 connect publish`. It holds after a restart of the server
(`t3 service restart`, on a Mac quit and open the app; where there is no service, what started the server restarts it),
which ends all running work: ask before.
Never `t3 connect link`, also when `t3 connect status` proposes it: it opens a tunnel.
In auto mode Claude Code may refuse a changed call, so the hook of `route` leaves it alone there: name the profile in the call.
claudeWorker follows claudeAgent at each `up`: its home, sign-in, environment and hidden models. A field that somebody sets in
claudeWorker by hand stays theirs. A secret variable T3 keeps for each profile alone, so the person types it into both.
For `more`: `t3 policy settings` names most fields with their defaults. T3 leaves out a field that has its default, and that counts
as set. After a change of `providerInstances` look into T3 whether the provider still answers.
