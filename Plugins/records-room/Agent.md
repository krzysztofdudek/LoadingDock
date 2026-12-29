In plain words: Records Room keeps what the person and their agents said at work, on one of the person's own computers, and finds it again. That computer keeps the archive. Every other one brings to it what is said there, and asks it.
Only conversations of T3 (0.1.18 or later) and of Claude Code are brought. Those that somebody has with Codex or Copilot outside T3 are not. Both can still ask the archive.
The computer with the archive runs Linux and is always on: `"store": "true"` on its card alone, never in a set. `address` there, one of its own addresses in numbers, lets the others reach it. Write either only when the person has said so. A client's computer gets neither.
Set up and renew the computer with the archive first, then the others. An older archive does not know all that a newer computer asks.
`up` there may take over 12 minutes, and longer when the build before has to come back. Run it in the background and let it end.
Only the person can do this, in a terminal of their own on the computer with the archive, not through you: `records open`. The first time they choose the passphrase there, and nothing is taken in before. Later it shows them what waits for their yes. Never ask for the passphrase, take it, keep it or pass it on, and never run `records open` for them.
Who may bring and read an area stands on its card in the areas (`agents_on`, `read_by`), and a new right counts only after the person's yes in `records open`. Those cards are theirs to decide.
Another computer joins when the person wants it to. You may type these lines for them, they hold no secret: `records join` there prints a line `records computers add <name> <key>`. Type that on the computer with the archive. It answers with a line `records join <computer> <address> <key>` for the new one. Never add `--anew`, and never join a computer that belongs to an archive already, without the person's word for exactly that.
For the search by meaning the archive fetches a model of 1.2 GB once, by itself, when it has something to count. Without OpenSSL 3 and libgomp it searches by words alone.
Each night it makes a copy on the same disk, which does not outlive that disk.
`stood`: when `plan` finds a Records Room whose commit nobody has written down, it goes on as it runs. Find out the commit it was packed from, from whoever installed it. Do not guess: an older build put over a newer one may not read its data. When the build has gone and only its data are left, `plan` calls it `data`.
From bringing to keeping the archive, or to the archive of another computer, is a decision of the person. `plan` gives the line to type after it.
Taken off, its settings, keys and the archive stay in `~/.oma/records-room`. Never delete `config` or `data` there to mend something: nobody can bring them back.
`records check` says how it is. An agent is not told names of folders, the person in their own terminal is.
Leave the setting `data` alone: Records Room always uses its own folder.
