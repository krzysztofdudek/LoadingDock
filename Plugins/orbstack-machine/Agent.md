**The machine is made once, by hand, on the Mac.** The person installs OrbStack. Read its terms with them: work for a
client may need a paid licence. Then one command, here for a machine called `booth`:

```
orb create --isolated --isolate-network --memory 8G --cpus 4 --disk 64G --mount '~/Shared/Booth' ubuntu:resolute booth
```

- Ask which folders of the Mac (default none, and then leave `--mount` out; agents can write in them) and how much of
  the Mac (all machines together at most half). OrbStack's own memory limit holds above this one. Write the folders into
  the setting `folders` too.
- The card has `"reach": { "ssh": "booth@orb" }` and the usual sets. `tailscale` gives the name in the private network.
  There the machine may reach the person's other computers, so ask before a client's machine joins.
- Folders later: `orb config set machine.booth.mounts '~/a,~/b'`, then a restart. `orb` wakes an OrbStack that was
  stopped, so never call it only to look.
- `orb delete booth` deletes everything on it. Only after a yes to exactly that.

**The line with `sudo`.** `check` gives it. Where `sudo -n true` works on the machine, say so and type it yourself. A
restart that it asks for stops all work there, so ask first.

**What is only inside is no wall.** Agents in the machine have `sudo` and can undo all of it. What keeps them away from
the Mac is what the Mac holds: isolation, folders, network. All machines share one kernel.

**`docker build` fails at `RUN`** with "operation not permitted": Loading Dock does not set Docker's storage. Try again
with the newest OrbStack. If it still fails, and the machine has no `/etc/docker/daemon.json` and no image, ask the
person, then write `{ "features": { "containerd-snapshotter": true }, "storage-driver": "native" }` there and restart
Docker. It copies the whole image at each start of a container. With a file or an image there, tell the person instead.

**Back again.** `off` takes the note and the hook away, and names `sudo sh /usr/local/lib/loading-dock/ready.sh off`.
Packages and the machine stay.
