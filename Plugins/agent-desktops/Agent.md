**Only in a machine of OrbStack**, beside `orbstack-machine`. An agent there gets the tools `desktop`: a window of its
own, and a link at which the person watches it, and takes over the mouse, in any browser. Claude Code only, for now.

**Before.** The line with `sudo` that `check` gives. Where `sudo -n true` works, say so and type it yourself. Without
`tailscale` on the card the link needs `ssh -L`.

**Who may open the page** stands in `for`: `"for": ["Desk", "Phone"]`, the names that `tailscale status` shows. Ask the
person which of their devices these are, and leave out those that others use. Empty opens the page to no device. All
others are refused, a browser on this computer too when it takes the network's link. When `check` says that a device has
another address, `up` takes it in.

**The password** is the person's alone: they type `vncpasswd ~/.oma/agent-desktops/config/vncpasswd` on that computer,
in their own terminal. Never ask for it, type it or read its file. All else is set up without it, and no desktop opens
before it. Once it is typed, call the tool again: no `up` is needed.

**It is no wall.** All agents on a computer run as the same user: each can read the password file, and see and use every
open desktop. So a sign-in that the person makes is given to all agents of that computer. Say so before the first one.

**When a desktop goes:** 30 minutes after its conversation ended, or after 2 hours without a desktop tool call, and up to
2 hours later while the person has it open in a browser. More than three that wait go earlier, the oldest first. With it
go its programs, its browser profile and every sign-in made there. Downloads and other files stay.
