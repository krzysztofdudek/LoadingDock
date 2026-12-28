**Only in a machine of OrbStack**, beside `orbstack-machine`. An agent there gets the tools `desktop`: a window of its
own, and a link at which the person watches it in any browser. Claude Code, Codex and Copilot get them, as far as the
setting `agents` lets them. Nobody has tried it with a real Copilot yet, so look at its first desktop yourself.

**Codex and Copilot ask the person before a desktop tool runs,** unless their own plugin has `"ask": false`. A yes goes
far: the tools run outside the sandbox of Codex, and `launch` starts any command there. When Codex keeps its sandbox and
is told never to ask, it refuses them. With the sandbox of Copilot on, they may not reach the desktops at all. Do not
turn a sandbox off for it without the person's word.

**In Codex a helper gets a desktop of its own,** and does not see that of its conversation. **In Copilot** a
conversation that began with `/clear`, or by a switch in the same window, may still have the desktop of the one before,
with its sign-ins. For an empty one close Copilot and start it again.

**Before.** The line with `sudo` that `check` gives. Where `sudo -n true` works, say so and type it yourself. Without
`tailscale` on the card the link needs `ssh -L`.

**Who may open the page** stands in `for`: `"for": ["Desk", "Phone"]`, the names that `tailscale status` shows. Ask the
person which of their devices these are, and leave out those that others use. Empty opens the page to no device. All
others are refused, a browser on this computer too when it takes the network's link. When `check` says that a device has
another address, `up` takes it in.

**Nobody types a password.** The link of a desktop is all that a named device, or the computer itself, needs. So give
it to the person alone, and whole. `screen_info` gives two: the short one to look, and the one that ends in `/hands`
for when the person has to sign in or click. Looking is only how the first page starts, and can be turned off there. A
conversation that began before an `up` from an older version gets no new desktop, and says so: start a new conversation.

**It is no wall.** All agents on a computer run as the same user: each can see and use every open desktop. So a sign-in
that the person makes is given to all agents of that computer. Say so before the first one.

**A sign-in through a page of questions,** such as Front Desk: ask with the kind `steps`. The link with `/hands` goes
into `open` of a step, or into `links`, and not into the text. The text says that every agent on this computer can use
the sign-in while the desktop is open.

**On a phone held upright** the page shows a part of the desktop in full size, and a finger moves it. To type, the
person opens the bar at the left edge and taps the keyboard there. On its side the phone shows the whole desktop.

**When a desktop goes:** 30 minutes after its conversation ended (in Codex: after it was archived or Codex was closed),
or after 2 hours without a desktop tool call, and up to 2 hours later while the person has it open in a browser. More
than three that wait go earlier, the oldest first. With it
go its programs, its browser profile and every sign-in made there. Downloads and other files stay.
