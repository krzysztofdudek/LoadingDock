`check` gives the person the line to type. Nothing here runs as administrator, and nothing changes on battery.

**Mac.** The line stops the sleep of an idle Mac on its charger, lid open. Closing the lid forces sleep, which no
setting of the charger and no `caffeinate` stops. Apple's way to work with the lid closed needs the charger, an external
screen, keyboard and mouse. Without a screen, leave the lid open. Do not offer `pmset disablesleep`: it holds on battery
too, so the laptop runs on in a closed bag, gets hot and empties.

**Linux.** A closed laptop then stays awake on its charger, and suspends on battery as before. A desktop other than
GNOME, such as KDE, has its own setting for suspend when idle: turn it off there for plugged in only.

**Back again.** `off` gives GNOME its setting back. The rest the person takes back:

- Linux: `sudo sh -c 'rm /etc/systemd/logind.conf.d/zz-awake.conf && systemctl kill -s HUP systemd-logind'`
- Mac: `sudo pmset -c sleep 1`. Before the first line, note the `sleep` under `AC Power` in `pmset -g custom`,
  and use that number.
