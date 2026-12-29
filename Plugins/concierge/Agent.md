Put it on the computer where the person sits, which `laptop` names, and on each computer whose agents should use its browser, with the same `laptop`.
`hosts`, for the first one, says who may ask and for which profiles, as `Attic=attic: garden`. Without a line there nobody may. Ask the person for each profile: that computer reads whatever its pages show.
Where Concierge asks for `"computers"` in `config.json`, `hosts` on the card of `laptop` is the place: `up` writes the field from it. Never write it there by hand, or `up` stops at it.
`may`, beside `hosts`, narrows what one of them may ask: `Attic={"sites": ["https://garden.example"], "scripts": {"new-tools": ["days"]}}`, with a `\` before each `"` inside the text of the card. Behind the `=` stands what Concierge calls `"may"`, and `concierge help` there explains it. Without an entry a computer may ask all that its profiles show, so offer one for each computer of a client. The person reads the sites and scripts and says yes to them, also when an entry goes. Take it out together with its line in `hosts`. Write both on the card of `laptop`, not in a set: the other computers would get the sites to read.
`ssh` from there to each has to work with a key, without a password, also as a service starts it. Both sides need Concierge 0.3.0 or newer, and the one with the browser 0.5.0 for `may`.
While the computer with the browser sleeps, the others wait for it.
On the computer with the browser `concierge serve` always runs as a service. `schedules` and `alarm` in `~/.oma/concierge/config/config.json` are the person's to write, and Loading Dock leaves them: scripts that run by themselves, and the command that hears of a fault. `concierge schedules` shows them.
Only the person signs in, on the computer where they sit. `concierge sign-in <profile> <address>` opens a window on their screen, so ask them before.
One profile for each area of work, named like the area, in small letters with dashes for spaces.
Learned scripts go into the folder that `scripts` in `~/.oma/concierge/config/config.json` names, or `profiles.<name>.scripts` for one profile; best a private repository of the person.
`~/.oma/concierge/data/local` holds the sign-ins: keep it out of every backup, sync and tidying.
Taken off, `~/.oma/concierge/data` stays, with the sign-ins. `concierge forget <profile> --yes` deletes one before that.
A browser that cannot start for lack of a sandbox says so at the first command, not in `check`, with what mends it.
