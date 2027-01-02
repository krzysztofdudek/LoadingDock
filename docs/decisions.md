# Loading Dock: what was decided, and why

How it works stands in [design.md](design.md), and what was tried with real programs in [tried.md](tried.md). The words are explained in design.md.

## The core

### How it works with the person

**The agent leads, and the program does what repeats.** No single command does everything. What an agent finds out and does by itself is not built. The skills hold what it cannot know, and each line that the program prints says what to do next.

**Nothing changes unless the person asks.** There is no timer and no service of Loading Dock. The first conversation of a day where the person sits looks at all computers in the background, and the next one begins with what is broken.

**No program of ours starts a virtual machine that is off.** The person decided so. When it is there, all works, and when it is not, it is left in peace. So each look comes before the connection, and what is unclear counts as off, because a machine that was passed over once too often is mended by one more `up`. `orb status` is not asked: nobody has seen what it does while OrbStack is off. The program lays nothing by itself, also not what a machine missed. It tells the next conversation, and the agent there types `plan` and `up` without asking again: the person asked for that `up` when it was typed. Only a line with `*` waits for their yes.

**A plan before each change.** It names first what goes, so that nobody reads past it. A yes is needed only at a line with `*`, and each such line names its plugin, so a yes for one never passes for another.

**A setting that decides who gets in says `"opens": true`.** Each change of it needs a yes, because the program cannot tell a wider list from a narrower one. A new plugin shows each such setting that has a value, but not one that is `false` by default and stays so. In place of a secret value stands a sum of the name and the value. Somebody could try out a short secret until the sum fits, so such a setting is for a long key.

**A set never changes the system.** A plugin that changes limits, the firewall, temporary files or sleep, brings a service of root or touches the files of another user says so in `changes_system`. It is set up only where the card of that computer names it itself. So nobody gets such a change because a set grew. A line that installs ordinary packages is no such change.

**Root only where nothing else does it.** Loading Dock asks for no right of an administrator. It gives the person the line to type.

**The person says which agent programs a plugin reaches.** Every plugin takes `agents`, and without it all programs of the computer get it. So a program that the person needs every day can stay free of what nobody has tried in it. The setting only narrows: a script that names fewer programs keeps to them.

**Where an agent program takes less,** a plugin is given to it in the smallest way it has, and no plugin of the list changes for it.

### Access and secrets

**Access goes first.** What takes access away must not wait for what may fail. So `withdraw` runs before all else of a plugin, also when something it needs does not work. When nobody can read the script of the card, the one that stands there does it, with the settings of the card. It uses no program that the plugin brings or needs. When it fails, nothing else of the plugin is done. After a cut, going back to what the card said before needs a yes too, which `plan` sees by `applied`.

**One computer reaches the others.** The part of Attic is put together on Desk, sent over ssh and run there. Attic needs neither the repository, nor a sign-in to the git host, nor Loading Dock. Booth therefore cannot read what else Marta has.

**A wall around each client.** A computer in a client's folder is put together from that folder and the public list. The person's things are not within its reach, so nothing has to search for them. One plugin of the person crosses when the client's set names it with `"from": "own"`, and `plan` says so. Nothing is set up where the person sits before somebody has said which computer that is, so a client's part cannot land there by a guess.

**No password and no key in the repository.** A program that needs one asks for it on its own computer. Loading Dock refuses to run while it finds one, and names the line without showing it.

**A difference never shows a secret.** `plan` prints at most six lines of one, and hides each line that may hold a password or a key. When in doubt it hides too much. It knows the value of a secret setting also as JSON, a shell, XML or a unit of systemd writes it.

### What stands there already

**It is judged on the computer itself.** Few computers are empty. `plan` and `up` go through the same script, so they cannot disagree. A list of what a plugin lays, written beside its script, would sooner or later say something else.

**Nothing of the person is overwritten without a yes to exactly that, and nothing that was moved aside is ever deleted.** What cannot go back to its place is laid where the person finds it. Nothing about a yes to a sign is stored, but for a move that a cut may leave half done and for the programs below.

**No plugin takes over the service or the install of another tool.** That tool would lay it again, and to end a service of somebody else safely takes more than all the rest of a plugin. So it is `other`, with one sentence on how to stop it by hand, and the plugin waits. What is the same is taken over thing by thing, and so is what the program's own install put there. A computer on which 0.0.27 to 0.0.33 did take one over goes on as it is, and what was kept then stays kept.

**The installers of the programs stay as they are.** One common form of `install/up` and `install/off` for all of them was designed and counted: the code would only have moved from the plugins into the programs, and not become less.

**The core knows no plugin by its name.** What one of the list needs from it, each plugin can say: `beside_card` in `plugin.json`, `off_ends` and `ends-work` for what a plugin ends when it goes. Two words count only for the public list: `joins_network`, which spares a yes, and `older`, by which a present plugin speaks for an older one of it. Which plugin is a public one is decided where the part is put together, because a folder could say anything of itself. Only the helper `job` names Caretaker, because it reports there.

**One contract for every plugin.** A plugin calls only functions without a `_`, the public ones too, and the skill write-a-plugin names them, with the page beside it for programs with an install of their own. So what is good enough for the public list is there for everybody. A test names each script that calls more. A computer keeps the script of a plugin from its last `up`, and `off` and `withdraw` run that one with the helpers of the new version. So a function that such a script calls keeps its name and its meaning, with a `_` or without, and a test compares them with the scripts since 0.0.27. The helpers themselves never call one of the names that came later, because an old script may have a function of that name for itself.

**Each plugin takes itself off.** The helpers write down what they make before they make it. After `off` Loading Dock looks whether anything stayed, and deletes `config`, `cache` and `program`. The person's `data` stays until they say otherwise.

**What takes a plugin off is the script that stands there,** as old as the last `up` with it, because only that one surely fits what it made. A newer `off` may count on what only its own `up` makes. The one exception is a public plugin with `"off": true` behind `older`, as `records-room` has it (below).

**What a plugin needs stays as long as the plugin.** A plugin that cannot go yet waits: its `off` takes nothing, says why, and returns 1.

**What exists once never goes by the card alone.** A card may be wrong, or lack a line. `records-room` waits on the computer that keeps the archive, and `engine-room` while others have a key of its queue. `front-desk`, `mail-room` and `concierge` go after a yes, and their data stay. Where other computers use the one that goes, `plan` names them. `stenographer` and `caretaker` keep what they recorded and measured, and each refuses while something runs through it.

**Two plugins that lay the same thing do not take turns.** When their content differs, the one whose content stands there keeps it, else the first in the order has it. The other one waits before its first change and names both.

**A program that stood there before stays the person's,** whoever installed it. `off` takes away only what the plugin brought.

**Ours can stand in for such a program, after a yes.** Loading Dock never renews a program of the person, and who leaves an older way of setting up a computer would keep an old uv for good. So `node`, `documents` and `tools` offer theirs with a sign. Ours is then laid into `~/.oma/bin`, where agents find it first. Theirs is not touched, and the person's own terminal still finds it first. Nobody is offered an older version than their own. What comes out of one archive has one sign, such as node with npm and npx. What the system's packages or Homebrew brought has no sign, because they renew it. A program is asked for its version with an empty home and an empty environment, so that it writes nothing. The yes is noted in `taken` before ours is laid, so a cut does not undo it.

**Nothing is taken over by a newer Loading Dock alone.** A plugin that stands here from before keeps an older rule until it changes: a field that held already is the person's.

**Agent programs are not asked in a look; their files are read.** `claude plugin list` downloads and writes settings, and `copilot plugin list` unpacks itself. Codex is asked about a copy of its config, because it writes beside the real one. When the files leave open what a program reads, the agent plugin is `other`, with a sign. When they cannot be read at all it is `unknown`.

**An agent program lets go of a marketplace only with all its plugins.** So an agent plugin gets no sign when its marketplace has brought another one, also a plugin that is switched off or stands in a single project.

**A second folder for a marketplace.** Codex and Copilot refuse one of the same name. In Codex the old one goes first. In Copilot its settings are led to the new folder, and the old plugin stays where it lies until ours goes.

**Claude Code and Copilot read our folder where it lies, and Codex copies it.** So a new version reaches the first two with the folder alone, and Codex only when it is given the plugin again. `claude plugin list --json` still names the old `version` until `claude plugin update`, although `folderVersion` beside it is what a conversation reads. `up` types that update, so that both say the same. Copilot before 1.0.81 copied too, and `copilot plugin install` renews its copy.

**An agent plugin that the person switched off is left alone.** Each program would switch it on again with what gives it anew. When it is on again, Claude Code and Copilot read the present folder at once, and Codex still has its old copy, which `check` names.

**`check` compares files, not versions.** A commit may change a plugin and leave its number. It reads where a program would load the plugin from, and asks no program for that. Only files that both sides have count, and of these the maker's, because what runs in our folder may write there too. Of Antigravity and Grok Build it says nothing, because nobody knows their files.

**A conversation that runs keeps the paths it was told of.** Codex deletes the folder of a plugin at each new version, and Copilot when a plugin is taken off. So the folder is copied into `told/` first, and a link to the copy takes its place. Both go after 7 days, once no older process of that program runs. Claude Code keeps an old folder by itself.

### Versions

**Exact versions.** A plugin names a commit, or an archive with its sum. No computer changes because somebody pushed. The agent programs, T3 and Tailscale are the exception: their makers' installers bring the newest, and they renew themselves.

**What comes from git comes without its history.** A history may be many times larger than the files, and Codex copies the folder of a marketplace with all that is in it. So a whole commit id is asked for alone. A short id, a tag, a branch, or an address that does not give a commit out alone brings the whole repository, and only the files stay. The new version is laid out whole and then renamed into its place, so without a network, on a full disk or after a cut the old one goes on. The history comes only where what stands here has to be compared with earlier versions.

**An earlier version is no difference.** Where the files are just those of an earlier commit of the one on the card, nobody has changed anything that could be lost. It is taken over and renewed in one `up`. Files that no commit up to the card's has are `other`: somebody changed them, or they are newer, and an older version may not read what a newer one has written.

**An older copy of the repository is refused.** Two agents may each work in a copy of it, and the older card would take off what the newer one has just brought. The computer itself compares, under its lock, so nobody comes in between. Only ids of commits go there: no name, message or address. No option passes over a refusal, because an agent would soon type it each time.

**What is not committed stops `up`.** To remember a sum of it was left out: nobody could tell from it whether a later copy holds the same.

**The lock of a cut `up` is not taken away,** because two could do that at once. The next one stands behind it in the row.

### Files and commands

**Everything in one folder,** `~/.oma/<plugin>/`, the same on both systems.

**One folder of commands,** `~/.oma/bin`. It comes first in what agents run, and over ssh with bash or zsh. It comes last in the person's own terminal, so that nothing of theirs is shadowed there. Whoever does not want that says so on the card.

A shell that signs in reads the person's files anew, and on a Mac path_helper puts other folders first. So Claude Code, Codex and Copilot also get the word `OMA_AGENT`, and the end of the file that such a shell reads last puts the folder first where that word is. A file that ends early never comes to it, and then the plugin waits. Antigravity has no setting for it, and Grok Build none in a file that Loading Dock can write, so both find the folder last. A dash reads nothing for a command over ssh, so there the whole path is typed.

**Only `up` has the person sign in, and only once.** Their login file may start something each time, or take long. With Copilot, or with Codex under zsh, that shell is an interactive one, so a login file that ends early only for others is not noticed then.

**Our scripts call the `rm` and `mv` of the system.** A person may keep their own first in the `PATH`, to guard folders from their agents. A "no" of that one would leave `up` half done. What Loading Dock deletes stands on its lists. The makers' installers and the agent programs find what the person has put there.

**No type where a wrong value works today.** What the scripts judged later or not at all has no type: a path, an address and the name of a computer. No public setting refuses each wrong one today, so a type would refuse what works. `port` of `agent-desktops` keeps its check in the script. A set may give it to a computer that leaves the plugin out, and a wrong one there must not keep a device in that the card has just taken out.

**A setting never changes the program.** The settings of a plugin are variables in the shell in which the helpers run, and their names begin with a small letter. So the core and the helpers give their own names capitals or a `_` in front, and a test names each one that does not. A list of names that are refused would miss the next one. The core and the helpers read four settings by name: `agents`, `data`, `packages` and `version`. `own_at` tells a script something, so it is refused as a setting.

**A job reports through Caretaker without naming it in the unit.** With the words `caretaker run` there, Caretaker's own `install/off` would refuse to go.

**A service that `stop` stopped stays stopped after the next sign-in.** On Linux it is disabled. On a Mac its file leaves `~/Library/LaunchAgents`, because launchd starts what lies there. The next `service`, or the program's own install, writes it again. `launchctl disable` was left out: launchd keeps that word when the file and the plugin are gone, and an older Loading Dock that comes back does not know that it has to take it away, so its service would never start. The file goes before the service ends, so after a cut in between the next `up` finds nothing that starts by itself. One of ours that somebody has changed stays, and starts again at a sign-in. Of one from the program's own install there is no copy to compare, so nobody can tell whether it was changed. It is kept in `data/before` of the plugin before it goes, and `up` says so.

**A job looks for its machine behind Caretaker, not before it.** Before it, Caretaker would hear nothing and call the job stopped. The machine is named by what one types after ssh, because the job connects with that word too, and the same word may lead to a computer elsewhere on another card.

**`up` starts no job,** because it may cost something or write to somebody, and `up` runs often. systemd would make up at once for a time that has passed, so `up` sets the stamp of the timer to now.

**What the install of a program itself put here is adopted where it stands.** Caretaker, Mail Room and Stenographer have an install that a person may have typed. Nothing of it is moved. From then on its own `install/up` renews it and its own `install/off` takes it off, so there are never two of it.

**Their install writes down the whole path of the Node it finds.** When the node of Loading Dock stands here and one of these files names another, `up` runs their install once more, or they would stay on an older Node that may be removed. `plan` says so, and what the new start cuts off.

## agent-desktops

**It is taken from t3os,** and works in a machine of OrbStack only. Its programs lie in `desktops/` and stay in Python, under their own names, so that a newer t3os can be compared with them.

**One page serves every desktop,** noVNC behind one door, and a random word of 128 bits in the link picks the desktop. `/s/<word>` watches and `/s/<word>/hands` has the person's mouse and keyboard. Watching only is how the page starts, not a wall: the person can turn it off there.

**Nobody chooses or types a password.** One that is chosen for this and typed once is forgotten before the first desktop is watched. The daemon makes a random one for each desktop, against other programs and users of the computer, who reach the VNC port without the page. The link does not hold it, because a link that goes through a chat must not look as if it carried one.

**`for` names the devices that may open the page,** because a private network often holds devices of other people. `tailscale serve` writes the caller's address into `X-Forwarded-For`, and `desktops/door_for.py` holds it against that list before each file and websocket. A call without the header comes from the computer itself, as over `ssh -L`, and is let in. A websocket that the page of another site opened is refused by its `Origin`. websockify's own `ExpectOrigin` needs the addresses written down, and they differ between the private network and `ssh -L`.

**noVNC stays as it comes,** in a frame of a small page of ours. On a phone held upright that page shows a part of the desktop in full size. The size of the desktop never changes, because the agent works by its pixels.

**The desktops are no wall between agents:** all run as one user.

**A desktop belongs to one server process.** The key of the conversation only gives it back to a conversation that returns within 30 minutes. Claude Code gives that key as `CLAUDE_CODE_SESSION_ID`, and Copilot as `COPILOT_AGENT_SESSION_ID`. Codex names the conversation in each call, and a second one that came to the same server is refused.

**We set no approval of our own for the tools in Codex,** because `launch` would then be a way out of its sandbox that nobody was asked about.

**For Copilot** `wait` ends after 25 seconds, because a call has 30. The field `tools` of the server is left out: by its changelog all tools count without it.

**Antigravity and Grok Build get no desktop,** because nobody has looked how they start the tools.

## antigravity and grok

Antigravity installs the folder of a plugin, and runs no hook of the open form. Grok Build installs the folder too, and reads nothing that a hook says at the start of a conversation. What their plugin commands write nobody has seen, so in a look their agent plugins are `unknown`.

## awake

**A closed Mac laptop stays awake only by a program that runs as root,** so `awake` brings one. The person types one line, what runs from then on is a copy that only root can write, and a second job gives sleep back when the program is silent. To stay awake on battery is not offered.

## caretaker

**A new setting of Caretaker needs no new release.** `more` holds `<key>=<value in JSON>`. A key that the card's own settings write is refused, and so is `tell` or `tidy` as a whole. Which keys exist only Caretaker knows, and `check` passes on what it says. Whom it writes to follows `agents`, because without its hook a program gets no note anyway.

**The yes to its guard and to tidying is the person's alone.** The person types `caretaker guard on`, and no script here writes `config/guard.json` or `config/tidy.json`. Taking `caretaker` off takes the yes to the guard back. Where a shell has run the guard, `~/.oma/caretaker/guard` stays and only passes commands on, because open shells still find it first.

**It answers only the computers that are named.** With a `door` and nobody in `for`, only programs on the same computer may ask, and no port is opened to the network. Out of the private network nobody can look the names up. Then the addresses of before hold as long as `for` is unchanged, and with another `for` the port is closed.

**Its `install/off` runs before anything of ours is taken off.** While a job runs through Caretaker it refuses, and then the plugin stays whole. When only the script for the lines in the start files could not run, the plugin goes all the same.

## concierge

**One plugin with two sides.** `laptop` names the computer where the person signs in. It gets Chromium and `concierge serve` as a service of the desktop, also with no `hosts`, because the person may name a schedule in `config.json` at any time. Every other computer gets the command and the agent plugin. A computer with the browser that sleeps makes the others wait, and is not broken.

**`hosts` is the whole list of who may use which profiles.** `up` writes it into the field `computers` of `config.json` and touches no other. `schedules` and `alarm` are the person's.

**`may` narrows one computer to some sites and scripts.** Whatever is wrong with one shuts out the computer that it is for, and where nobody can tell which one that is, all without a `may` of their own. `plan` names each computer of `hosts` that has none. Two names with one word after `ssh` are one computer, so either each has a `may` or none gets in.

**A `concierge serve` from before 0.5.0 passes over `may`.** So whoever has one is let in only while our own service runs and was started from a newer one. An older version never takes the place of a newer one while the card has a `may`.

**The field may let in more than the card, so `concierge serve` ends** while somebody else has changed it and the card has a `may`, and while nobody can read the file. A `may` that somebody else wrote is never written over, also not after a yes.

**A computer of `hosts` that is a virtual machine of this one gets `there`.** The plugin writes it, because the person should not have to know which of their computers a connection starts. It is the look that a job with `while` has, with the same copy of it. Whether the machine runs changes nothing of what is written.

**A `concierge serve` from before 0.6.0 passes over `there` and starts the machine.** So such an entry goes the way of `may`: it stands in `config.json` only while our own service runs and was started from 0.6.0 or newer. Before that the machine is not in the file at all, also when an older `serve` had it there. While a version is refused no newer `serve` is started, so a machine can enter `config.json` only beside a `serve` of 0.6.0 or newer that runs already. A cut leaves it out, and the next `up` writes it.

**An older version on the card is refused beside such a machine, once whoever is out has lost their access** and before anything is set up. Access goes first, because the look at the version fetches from git, and a refusal must keep nobody in. Concierge writes who may still ask, without the machine. Mail Room reads its settings only when it starts, so it stops, and starts again with the `up` that has a version it can take. To take the machine out by itself would be a change that nobody asked for. Where the version cannot be brought nobody can tell, so what goes away still goes, and `up` ends when it cannot bring it.

**A `there` that somebody else wrote is part of the field `computers`,** and that field waits as a whole when it is not as the plugin wrote it. The same command in another order is the same.

**One that the person installed elsewhere keeps its own `config.json`.** The plugin says that neither `hosts` nor `may` holds for it, and starts no service.

**One that another tool laid into our folder stays, and the plugin waits.** `plan` says how to stop it by hand. The versions 0.0.29 to 0.0.31 took it over, with a sign for its command and one for its service, and where they did that all goes on as it is. An `up` that was cut in the middle of it leaves a note, and the plugin waits until the other service is off, because two `serve` never work at once.

- The command and the service each need a sign, and do not come back with `off`, because they lead into a folder that goes.
- When ours does not start, theirs is laid back and started.
- On Linux systemd ends with a service all that it started, unless the unit says `KillMode=process`. Where a browser hangs on theirs, `up` waits until that line is there.
- `up` also waits for a `serve` that no known service started, and for a service that hands the command to `node`, which cannot read the shell script that takes its place.
- The installer of Chromium would delete a version that nothing names any more, so while a browser runs it is told not to.

## docker

**The context that is chosen wins over whose `docker` it is.** With `desktop-linux` the `docker` that OrbStack brings speaks to the socket of Docker Desktop, so it is asked as before. This rests on what Docker says of contexts, and on `docker` being the usual command also where OrbStack brings it. Nobody has tried it with OrbStack off. Only where no context is chosen the place of the command decides.

## engine-room

**It is laid by its own installer.** The card pins one file of a release, which holds the sums of the archives. The installer brings the version, starts the services, makes the key of the keeper of the queue and carries the queue over, and nothing here does the same a second time.

**`check` asks `lease check --json` and never `lease status`,** which would start a receiver. What is wrong it says in the words of Engine Room, but where a card, `up` or a line of ours mends it.

**0.7.8 is the oldest that a card may name,** because it makes that key and has those words. An older one that stands goes on as it runs, and `up` waits.

**One that somebody renewed by hand waits until the card names it.** An older version of the card goes in only where our own `up` brought the newer one.

**Renting and the guard are the person's.** No script types `lease rent` or `lease guard`, and neither has a setting. `more` works as for Caretaker.

**The key of a computer goes past Loading Dock.** Computers that share a queue each have a key, which lies on them and on the keeper of the queue. Loading Dock carries nothing between computers, so `check` prints one line of shell, and the agent types it after the person's yes. The line refuses where either side has a key already.

**A queue is not left by accident.** `up` lets a computer leave its queue before it goes to another one, and `off` before the program goes. The keeper stays as long as another computer has a key there. `off` waits for a job, and keeps the keys, the settings that were not from the card, and the record. A computer that left needs a new key. A copy of the installer and a note lie in the cache before the program goes, so an `off` that was cut goes on without it.

**A queue of another tool never runs beside ours,** because both would run the same jobs. `up` and `off` wait for every service that starts Engine Room and that its installer did not write, also one that stands still, and for a queue that runs without a service of its own. An Engine Room that its own installer put there by hand is taken over: that is the same install, and only the door, the address and the name are held against the card. A `cache/set-aside` holds the file of a service that a Loading Dock before this one was replacing when it was cut. Nothing else has that file, so the plugin waits until the person has moved it.

**A queue that moved.** A client's computer has no `queue_on`, so with another address `up` waits until the person has said whether the queue moved.

## front-desk

**It asks nobody who they are.** Its page is open to whoever reaches it, and answers there in the person's name. So its page opens to the network only once `no_page_for` names the devices that must not see it. `[]` says that every device may, and nobody gets it without writing it.

**`front-desk setup` writes `desk.json` from the card,** and keeps what else stands there. `no_page_for`, `talks` and `yes_everywhere` are set as single fields. `setup --no-page-for` would write over a list that somebody changed by hand, and `setup` does not change `computer.json` once it stands. `withdraw` takes `talks` away before all else. A `talks` that somebody wrote by hand is left, and the plugin waits. The version has to be 0.1.11 or newer, and with `talks` 0.1.14. `yes_everywhere` goes the same way and needs 0.1.21, which `check` says when a card names an older one. But one written by hand is only left alone: before the setting was there, by hand was the only way, and nobody loses it with an update. The settings of a desk that an earlier version took over are kept when the plugin goes. So `off` takes the field of the card out of them first, and waits when the file cannot be read. One by hand stays in them, and `up` puts them back only after a `plan` that has shown it. A field that stands there twice counts as a file that cannot be read.

**One that this plugin did not set up is never written to.** Front Desk brings no install that writes a service, so nobody can say how one laid by hand looks, and of two on the same data it ends one. So where `computer.json` stands, or data whose version this plugin did not note, or data while any Front Desk of this account runs, the plugin waits. Data that it made itself comes back into use when the card says as `stood` which version ran there last. A service `front-desk` that is not ours as we wrote it waits too, and has no sign: with a yes it would come back when the plugin goes, on newer data.

**A desk that 0.0.27 to 0.0.33 took over** is known by `computer.json` in `taken`.

- `computer.json` is not written, `front-desk setup --desk` is not run, because the desk has a name of its own there, and the port comes from `desk.json`. Another address on the card waits.
- A link to ours stands in the place of the old command, because a conversation that was open then has no `~/.oma/bin` in its `PATH`. One that somebody laid there by hand stays theirs.
- `off` moves the settings into `data/settings`, and `up` puts them back when the plugin comes again.

**Front Desk goes back one version only.** `data/version` keeps the version that wrote the data last, and outlasts `off`. What comes is read before it takes the place of what stands. `stood` never lowers what is known.

**Settings in `~/.config/front-desk`,** where Front Desk before 0.1.9 and this plugin before 0.0.7 had them, wait. An `up` of 0.0.33 moves those of the plugin.

## git-guard

**It never locks git out by a setting.** The command in `before` may be a file that another plugin lays later in the same `up`. While it is not there, `up` leaves out that one setting, and the plugin waits with what is missing. It works all the same, so what needs it does not wait (`awaits`). `withdraw` lets go of a command that is gone.

**A plugin behind it may take that file away.** So a script notes with `leans_on` which file a setting works with, and at the end of `up` each plugin whose file went is asked once more. When the file vanishes between two `up`, the guard refuses every git until the file is back or somebody types `up`.

**A place of the person's own counts by where ssh leads, not by its name.** An alias may lead to a public host, and no list of public hosts is ever whole, so `own` counts only where `ssh -G` ends at a name or an address of a private network, and what nobody can tell stays public.

## mail-room

**One plugin with two sides.** `laptop` names the computer where the person sits. There it is a service, which belongs to the desktop because it opens a browser. Every other computer gets `xdg-open`, `BROWSER` for the agents and the agent plugin. A Mac can only be the first side. It reads its settings only at its start, so `withdraw` stops it.

**It looks by itself only where the word after ssh says OrbStack,** as `booth@orb` does on a Mac. For an alias of the ssh config the plugin writes the `look`.

**A version that cannot look is refused beside a virtual machine of this computer.** Mail Room has had one number for all versions, so its own settings tell whether it knows `look`. One that its own install put there is renewed before its settings change, or the older one could start with a machine that it would wake.

## orbstack-machine

**It stands in the machine, and nothing stands on the Mac.** Making the machine is one command, which the agent types by hand. All that needs root is in `ready.sh`, typed once.

**Only what the Mac holds is a wall,** since `sudo` in the machine asks for no password: the Mac's folders and its own `localhost`. The Mac's programs, the home network and the private network are closed from inside, but for what the card opens. What `open` no longer names stays open until the person types the line with `sudo`.

**It never sets a `sysctl`,** because all machines share one kernel. It does not set Docker's storage.

## records-room

**It is put here by its own install.** It has no release to download, so the files of one commit are packed on the computer itself, in a throwaway clone: only there does a build write its commit into itself. They are packed with a Node that needs no library of the system, as that of Loading Dock does not. The install is never cut off, because an archive has 12 minutes for its start, the same again when the build before has to come back, and two more until its state is known.

| The install ends with | `up` |
|---|---|
| 0, or 4: it waits for the person | It is installed, and `check` says what waits |
| 3, and its services run | It is installed. `up` says what mends it, and the next `up` installs nothing |
| 3, and a service does not start | It is in place and broken. The next `up` starts it from there |
| 3, and the build before does not start either | Broken. The next `up` installs anew |
| 1 | It was not done, and `up` says why. The install of 0.1.0 has only 0 and 1 |

**What it needs from npm comes into the same throwaway clone.** From 0.3.0 on a release takes a package along. When the commit has a lock file and names `dependencies`, `npm ci` runs there first, without the packages for developing and without any script of a package. An older commit asks no npm and no registry. It is the npm in the folder of the Node that packs, else the one that a shell finds, and without either `up` waits. npm reads the person's `~/.npmrc`, because a registry or a proxy of theirs stands there. Its cache and its logs lie in the folder of this run and go with it, so nothing of it stays in the home. The packer compares what came with sums of its own.

**Why it was not packed lies in a file.** `up` says which of the three steps failed: the source, npm or the packer. What was said is in `cache/packing.txt`, because it may name folders and a registry with its key. The next packing writes over it, and it goes as soon as it says nothing true any more. The commit stands beside what was packed only while that is whole, so it comes last and goes first. A release that lies packed in `cache/release`, with its commit in `release.commit`, is installed as it is.

**The yes to smaller pictures is the person's.** From 0.3.0 on Records Room deletes the originals of pictures for good while `smaller` stands in its `config/pictures.txt`. It writes that word itself when the person chooses the first passphrase of an archive in which nothing lies yet, which is after the `up`. So the script says it with `means` before it installs 0.3.0 or newer for such an archive, and `up` waits until a plan has shown it. The sentence does not stand in `plugin.json`: a text that changes there would ask for a new yes on each computer whose archive stands already. Any word that is in the file before stays, so `whole`, written before the passphrase is chosen, keeps all pictures. `check` and `up` say so as long as the passphrase is not chosen, and nothing once the file is there. An archive whose passphrase is chosen and in which nothing lies yet gets the line of `plan` too, though its pictures stay whole: the passphrase lies in a database that a shell cannot read. It stays so, because one line too many costs a look, and one too few costs the originals. Deleting the file right after the `up` would not help, because it is not written yet. No script here writes or takes away that file, and no setting of the card names it.

**Nobody goes back by the card.** What an older build cannot read is for the person to weigh, so no script here types `--older` or `--back`. `up` notes in `ran` which build it left running. When another one runs later and the card still names the first, somebody has gone back, and `up` waits until a `plan` has shown that it puts the newer one in place again.

**The commit says which build is newer.** The name of a build holds a sum over its Node too, and many commits have one version. The commit is looked for in `release.json` of the build, then in `builds.txt`, then in `stood` on the card. The first counts most because it was written when the build was packed. `builds.txt` outlasts `off`, so an older build does not come back to the data of a newer one either.

**A build whose commit nobody knows goes on as it runs,** and waits until somebody says the commit as `stood`. One that was never taken over is not taken off.

**`keeps_config` leaves its folders to it.** An empty `data`, which Loading Dock makes for every other plugin, would hide the data of a build from before 0.1.0.

**Its role never changes by a card alone:** from bringing to keeping the archive, and back, a person decides, and an agent types the line. The passphrase, `records open` and the cards are the person's.

**It has no command that takes an address back,** so `withdraw` cannot shut it. The plugin is broken then, with the line that does.

**What the install and `records check` print is not passed on,** because it may name folders, computers and keys. Loading Dock says the few cases that it knows in its own words, and for all others names the command that says more.

**Its present `off` is sent along,** in `leaving/`, to each computer that has it not on its card. The `off` of an older script takes the archive off by the card alone. It is used only where the script that stands there brings Records Room from the same address. So a plugin of the person with that name keeps its own, unless it is a copy of the public one.

## stenographer

**It is adopted by its release, not by a commit.** It comes as an archive with the sums of its files, `SHA256SUMS`, and does not install that list. So the archive of the version that stands there is brought once more and only read. The app of a working copy is another one than that of the release, so it is `other`. The service has to start the app in this folder. Its other lines are not compared, because its own `up` writes them anew each time.

**One of the same version is not touched,** not even by its own `up`, which could start it again. One that somebody renewed to a newer version than the card's stays. Its settings are never compared, because the card has none of them.

## t3-code

**A T3 server that runs without a service stays,** and no second one is put beside it. The same holds where the T3 app of another computer starts it over ssh.

**With `service` the service of T3 comes beside such a server.** While another server holds `~/.t3`, the service waits, and serves once that one is gone. A unit that stands is never touched. The launcher takes its environment at its start, so `up` has systemd read `environment.d` anew right before the install. When a file there is newer than a launcher that only waits, `check` gives the line that starts it anew. `up` does not type it, because the launcher may serve at any moment. When the setting goes, the service goes only while another server is seen serving. Otherwise its end could end all work in it.

**T3 names its own defaults.** T3 leaves a field out of `settings.json` whose value is its default. `up` reads the defaults from `t3 policy settings` each time, so no list of ours can grow old.

**`more` holds `<field>=<value in JSON>`** and says `opens`, because a few fields of T3 let others in. A text that begins with `~/` gets the home of the computer, so one set fits several. A value may be a secret under a name that nobody knows, so `plan` shows one only where T3 names a number, true or false as the default and the value is one too. A field whose name sounds like a secret is refused.

**T3 judges its settings before they are written.** With a file that it rejects T3 runs on its defaults, without the profiles of the person, and saves nothing any more. So `up` asks `t3 doctor --dry-run` about the file as it would be, in a throwaway folder. Its exit is 1 for a good file too, so silence proves nothing: it is first asked about a profile without a driver, which it surely rejects. A T3 that cannot judge gets no change from `more`. All fields come in one write, because T3 reads the file at each change. It does not judge the `config` of a profile.

**Work ends only when a plan has said so.** T3 stops what runs in a profile when its driver, environment, config or switch changes, or its models together with its usage access. `plan` names each such profile with `means`, and `up` looks again right before it writes.

**`claudeWorker` begins as a copy of `claudeAgent`, and follows after a sign.** One that followed by itself would end child threads in an `up` that was meant for something else. A field that is other and not set by `up` is the person's. T3 keeps the value of a secret variable under the name of its profile, so an environment with one is not copied, and `check` says what the person has to type.

**A child thread for another computer goes to `claudeWorker` only where `route_to` says so.** `up` finds the ids in the list of T3 and lays them beside the hook. When T3 does not answer, the ids from before stay. In auto mode the hook does nothing.

**A link of T3 is made by `link.sh`, which the agent types, and by nothing else.** It gives full access, so the person is asked before. It runs where the person sits, because only from there ssh reaches both. A link is known by its address, because two computers may have the same name. A renewed link keeps its access: a yes to reading is none to the rest.

**The code of a link goes through a pipe where T3 reads it from one.** Where a link that still holds is renewed, or has more than one address, the code stands in the arguments of `t3` for the seconds of that call, where other users of that computer can read it. It is good once, and for 5 minutes.

**T3 opens its own port.** `t3 pair --tailscale` does what `door` does. A setting would be a second way to the same port, so there is none.

## What it leaves out

- Windows.
- A place for keys.
- What somebody set themselves for where agents and the terminal find `~/.oma/bin`. `up` leaves it, and `plan` does not tell of it.
- Word of a fault between two looks. Only a job tells of one, through Caretaker.
