**The machine is made once, by hand, on the Mac.** The person installs OrbStack. Read its terms with them: work for a
client may need a paid licence. Then one command, here for a machine called `booth`:

```
orb create --isolated --isolate-network --memory 8G --cpus 4 --disk 64G --mount '~/Shared/Booth' ubuntu:resolute booth
```

- Ask which folders of the Mac (default none, and then leave `--mount` out; agents can write in them) and how much of
  the Mac (all machines together at most half). OrbStack's own memory limit holds above this one. Write the folders into
  the setting `folders` too.
- The card has `"reach": { "ssh": "booth@orb" }` and the usual sets. `tailscale`, named on the card, gives the name in the private network.
  There the machine may reach the person's other computers, so ask before a client's machine joins.
- Folders later: `orb config set machine.booth.mounts '~/a,~/b'`, then a restart. `orb`, `orbctl` and
  `ssh booth@orb` wake an OrbStack that was stopped, so never call them only to look. `loading-dock check` looks without that.
- A machine that exists already: `orb config set machine.booth.isolated true` and `machine.booth.isolate_network true`,
  then a restart, which stops all work there.
- `orb delete booth` deletes everything on it. Only after a yes to exactly that.

**A new machine has no git.** Type first, on the Mac: `orb -m booth sudo apt-get update`, then
`orb -m booth sudo apt-get install -y git`. With an agent program in its sets one `up` then does the rest.

**The line with `sudo`.** `check` gives it. Where `sudo -n true` works on the machine, say so and type it yourself. A
restart that it asks for stops all work there, so ask first.

**What is only inside is no wall.** Agents in the machine have `sudo` and can undo all of it. What keeps them away from
the Mac is what the Mac holds: its folders, and that its own `localhost` stays closed. All machines share one kernel.

**What is closed only from inside.** `--isolate-network` keeps the machine from the Mac and the home network, and not from
the other computers of the private network, which it reaches as the Mac does. The line with `sudo` closes that. On a
machine made without `--isolate-network` it closes the Mac and the home network too, which would else be open: also
programs that listen on the Mac's `localhost` alone, by the name `host.orb.internal`. An agent with `sudo` can open again
what was closed from inside. Say so before a machine for a client's work is made.

**What the machine needs from there** goes into `open`, such as `"open": ["8300", "192.0.2.7:631"]`: a port of the Mac,
and a printer at home. Then `check` gives the line with `sudo` again. It works only without `--isolate-network`, for which
OrbStack knows no exception: `orb config set machine.booth.isolate_network false`, and a restart. A service that has a name in the private network is
reached with the machine's own `tailscale`, and needs no entry.

**`docker build` fails at `RUN`** with "operation not permitted": Loading Dock does not set Docker's storage. Try again
with the newest OrbStack. If it still fails, and the machine has no `/etc/docker/daemon.json` and no image, ask the
person, then write `{ "features": { "containerd-snapshotter": true }, "storage-driver": "native" }` there and restart
Docker. It copies the whole image at each start of a container. With a file or an image there, tell the person instead.

**`systemctl --failed` is not empty** on a new machine, because OrbStack allows no `sys-kernel-config.mount`,
`sys-kernel-debug.mount` and `netplan-configure.service`. That is no fault.

**Back again.** `off` takes the note and the hook away, and names `sudo sh /usr/local/lib/loading-dock/ready.sh off`.
Packages and the machine stay.
