`check` gives the person the line to type. On Linux and on a desktop Mac nothing of Loading Dock runs as administrator.

**Mac laptop.** The person types the line once, with `sudo`, in their own terminal (over ssh with `ssh -t`). It copies a
program into `/Library/Application Support/loading-dock/awake`, which only root can write, and launchd runs it as root.
On the charger the Mac then works on with the lid closed and no screen, and its own screen is off. On battery it sleeps
as before. With the lid closed and serious heat it is let sleep. After an update `check` may give the line again.
While it is plugged in, the Sleep menu does nothing.

**Say the danger:** plugged in, for one to a power bank, it runs on in a closed bag and gets hot. The heat guard
helps, and nobody has seen it work on a real Mac yet. Never type `pmset disablesleep` by hand instead: it holds on
battery too.

**Desktop Mac.** The line stops the sleep of the idle Mac.

**Linux.** A closed laptop then stays awake on its charger, and suspends on battery as before. A desktop other than
GNOME, such as KDE, has its own setting for suspend when idle: turn it off there for plugged in only.

**Back again.** `off` gives GNOME its setting back, and names the line for what the person typed and still holds:

- Linux: `sudo sh -c 'rm /etc/systemd/logind.conf.d/zz-awake.conf && systemctl kill -s HUP systemd-logind'`
- Mac laptop: `sudo sh '/Library/Application Support/loading-dock/awake/awake' off`. It puts the Mac's own sleep back.
- Desktop Mac: `sudo pmset -c sleep 1`. Before the first line, note the `sleep` under `AC Power` in `pmset -g custom`,
  and use that number.
