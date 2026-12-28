Only on the computer where the person sits; `laptop` names it, as for `mail-room`.
Only the person signs in. `concierge sign-in <profile> <address>` opens a window on their screen, so ask them before.
One profile for each area of work, named like the area, in small letters with dashes for spaces.
Learned scripts go into the folder that `scripts` in `~/.oma/concierge/config/config.json` names, or `profiles.<name>.scripts` for one profile; best a private repository of the person.
`~/.oma/concierge/data/local` holds the sign-ins: keep it out of every backup, sync and tidying.
Taken off, `~/.oma/concierge/data` stays, with the sign-ins. `concierge forget <profile> --yes` deletes one before that.
A browser that cannot start for lack of a sandbox says so at the first command, not in `check`, with what mends it.
