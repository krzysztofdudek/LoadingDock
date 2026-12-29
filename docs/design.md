# Loading Dock: design

Loading Dock sets up a person's computers for work with coding agents. It is a plugin for their agent program. It holds skills, one small program in plain shell, and a public list of things to set up.

It is for people. Whoever installs it may never have programmed, and knows nothing of it but two lines in the README. They tell their agent what they want. The agent finds out which computers there are and how to get to them, writes down what each one gets, shows what would change, and does it.

The people here are invented. Marta Quill restores old recordings. Desk is her laptop. Attic is a small computer that is always on. Booth is a virtual machine for one client, Tallow Street Radio.

| Word | What it is |
|---|---|
| repository | a private one of the person, which says what stands on each computer |
| plugin | a folder that says how one thing is set up: a program, a service, the person's own rules |
| agent plugin | what an agent program such as Claude Code or Codex itself calls a plugin. A plugin may put one there |
| set | plugins with their settings, under one name |
| card | a short file about one computer or one area. An area is work that is kept apart |
| part | what one computer gets: its plugins, the settings for them, its cards of areas |

The forms of all files stand where the agent reads them: the repository in [The repository.md](../skills/set-up/The%20repository.md), a plugin in [write-a-plugin](../skills/write-a-plugin/SKILL.md). This page says how it works, and why.

## What was decided, and why

**The agent leads, and the program does what repeats.** No single command does everything. What an agent finds out and does by itself is not built. The skills hold what it cannot know, and each line that the program prints says what to do next.

**Nothing changes unless the person asks.** There is no timer and no service of Loading Dock. The first conversation of a day where she sits looks at all computers in the background, and the next one begins with what is broken, if anything is.

**A plan before each change.** Of each computer it names first what goes, so that nobody reads past it. A yes is needed only where something goes, changes the system, costs money, opens to other computers or lets an agent work without asking. `up` does none of that before a plan has shown it. A setting that decides who gets in says `"opens": true`, and each change of it counts as one that opens: the program cannot tell a wider list from a narrower one. A plugin that comes new shows each such setting that has a value. Each of these lines names its plugin, so a yes for one never passes for another. In place of a secret value stands a sum (`cksum`) of the setting's name and the value, so a yes holds for that value alone. Somebody could try out a short secret until the sum fits, so such a setting is for a long key. What somebody else wrote or set up is never overwritten without a yes to exactly that, and never taken off: the plugin waits in front of it.

**Access goes first.** What takes access away must not wait for what may fail. A script says in `withdraw` how it takes away what the card no longer allows, and `up` calls that for each plugin that stands here before all else of it: also when something it needs does not work, and when nobody can read the script of the card. Then the script that stands here does it, with the settings of the card. `withdraw` uses no program that the plugin brings or needs. When it fails, nothing else of the plugin is done. When it changed nothing, it leaves no trace. The settings of the last `up` that came to its end stay in `data/<plugin>/worked` until the next one does, so a script can ask what a setting was, with `was` and `dropped`. `caretaker` and `front-desk` close their port, `agent-desktops` writes its list anew, `concierge` its field `computers`, and `mail-room`, which reads its settings only at its start, stops. What `open` of `orbstack-machine` no longer names stays open until the person types the line with `sudo`.

**A set never changes the system.** A plugin that changes limits, the firewall, temporary files or sleep, brings a service of root or touches the files of another user says so in `changes_system`, one sentence for the person. It is set up only where the card of that computer names it itself. A set may still give its settings. So nobody gets such a change because a set grew, and the person reads each one by name. Where a set brought one before, the plan names it as going and says how to keep it. A line that installs ordinary packages is no such change.

**What stands there already is judged on the computer itself.** Few computers are empty. `plan` lets the script of a plugin run with helpers that only look, so `plan` and `up` go through the same lines and cannot disagree. A list of what a plugin lays, written beside its script, would sooner or later say something else than the script.

**What is the same is taken over.** It is not written anew, is looked after from then on, and goes with the plugin. A link that an old tool laid becomes a file or a folder of its own, and what lies behind the link is never written nor deleted. One thing that is other, and the whole plugin waits before its first change.

**A difference never shows a secret.** `plan` prints at most six lines of one, and hides each line that may hold a password or a key. When in doubt it hides too much.

**One computer reaches the others.** The part of Attic is put together on Desk, sent over ssh and run there. Attic needs neither the repository, nor a sign-in to the git host, nor Loading Dock. Booth therefore cannot read what else Marta has.

**A wall around each client.** A computer in a client's folder is put together from that folder and the public list. The person's things are not within its reach, so nothing has to search for them. One plugin of the person crosses when the client's set names it with `"from": "own"`, and `plan` says so in the line of that computer. Nothing is set up where the person sits before somebody has said which computer that is, so a client's part cannot land there by a guess.

**No password and no key in the repository.** A program that needs one asks for it on its own computer. Loading Dock refuses to run while it finds one, and names the line without showing it.

**What comes from git comes without its history.** A maker's history may be many times larger than the files, and Codex copies the folder of a marketplace with all that is in it. So a whole commit id is asked for alone (`git fetch --depth 1`). An address that does not give it out, and a version that is a short id, a tag or a branch, brings the whole repository, and only the files of that version stay. `program` has no `.git`. Beside it `program.commit` holds the commit, the version that was asked for and the list of the maker's files. The new version is brought and laid out whole first and then renamed into its place, so that without a network, on a full disk or after a cut the old one goes on. Only between two renames does neither stand in its place, and the next `up` puts one there. What a plugin made beside the maker's files, such as `node_modules`, moves over. A history that an older Loading Dock left goes at the next `up` without a yes, also out of the folder of Codex.

The history comes only where what stands here is compared with earlier versions, and is not just the version on the card: a Caretaker, a Mail Room or a Front Desk that somebody installed, and an agent plugin of an earlier commit. It lies in `cache/past` of Loading Dock, with the commits and the lists of files. A file of an earlier version comes when it is read. When it cannot be brought, the plugin waits and says so.

By its own notes git brings a commit alone from 2.5 on, and a history without the files from 2.17 on. An older one brings more, and all else is the same. 2.13 was tried on GitHub: the commit came alone, and the history with its files.

**Exact versions.** A plugin names a commit, or an archive with its sum. No computer changes because somebody pushed. The agent programs, T3 and Tailscale are the exception: their makers' installers bring the newest, and they renew themselves.

**Each plugin takes itself off.** The helpers write down what they make before they make it. From that list `check` sees what is missing, and `off` takes everything back. Loading Dock looks whether anything stayed, and deletes `config`, `cache` and `program`. The person's `data` stays until they say otherwise.

**`git-guard` never locks git out by a setting.** The command in `before` may be a file that another plugin lays later in the same `up`. While it is not there, or cannot be run, `up` leaves out that one setting, and the plugin waits with what is missing. It works all the same, so what needs it does not wait (`awaits`). What was asked before goes on being asked, but only while it is there itself: `withdraw` lets go of a command that is gone, so also when something that `git-guard` needs does not work. A plugin that is set up behind `git-guard` may take the file away after that. So a script notes with `leans_on` which file a setting works with, and at the end of `up` each plugin whose file went is asked once more. When the file is there, `check` says that the next `up` takes the setting, and `plan` says `again`. When the file vanishes between two `up`, the guard refuses every git until the file is back or somebody types `up`. While git runs without the command of the person, `up` and `check` say so.

**Everything in one folder.** `~/.oma/<plugin>/` with `config`, `data`, `cache` and `program`, the same on both systems. A backup is `config` and `data`, without `data/local`, where a plugin keeps sign-ins.

**One folder of commands.** What a plugin makes a command lies in `~/.oma/bin`. It comes first in what agents run, and over ssh with bash or zsh too, unless the person's own file puts another folder before it there. It comes last in the person's own terminal, so that nothing of theirs is shadowed there. Whoever does not want that says so on the card of the computer. Each agent program is told in its own way. A shell that signs in reads the person's files anew, and on a Mac path_helper, which put other folders first. So with bash or zsh Claude Code, Codex and Copilot also get the word `OMA_AGENT`, and the end of the file that such a shell reads last puts the folder first where that word is: `.zlogin` with zsh, and with bash the first of `.bash_profile`, `.bash_login` and `.profile`. A file that ends early never comes to it, and then the plugin waits. Antigravity has no setting for it, and Grok Build none in a file that Loading Dock can write, so both find the folder as the person's terminal does, last. A dash reads nothing for a command over ssh, so there the whole path is typed.

**The person says which agent programs a plugin reaches.** Every plugin takes `agents`, as it takes `data`: a list with the names of the agent programs' plugins, and without it all of the computer. A program that works for the person every day can so stay free of what nobody has tried in it. It only narrows: a script that names fewer programs keeps to them. What the helpers give, and what a script writes into a program's files behind `reaches`, goes to those alone, so what a program shut out later has from the plugin is on no list of the new run, and goes as any such thing does. Caretaker's own setting of whom it writes to follows the same list: without its hook a program gets no note anyway, and two settings could only disagree.

**Where an agent program takes less.** A plugin is given to it in the smallest way it has, and no plugin of the list changes for it. Antigravity installs the folder of a plugin, and runs no hook of the open form. Grok Build installs the folder too, and reads nothing that a hook says at the start of a conversation.

**Three answers.** A plugin works, is broken, or waits. Broken comes with what mends it, and is for the agent. Waits comes with what to do, and is for the person. A computer that was not reached is named, and never counts as working. Neither does a script that did not come to its end.

**Root only where nothing else does it.** Loading Dock itself asks for no right of an administrator: it gives the person the line to type. A closed Mac laptop stays awake only by a program that runs as root, so `awake` brings one. The person types one line, what runs from then on is a copy that only root can write, and a second job gives sleep back when the program is silent. To stay awake on battery is not offered.

**A separate machine in OrbStack is one plugin.** `orbstack-machine` stands in the machine and nothing stands on the Mac: making the machine is one command, which the agent types by hand. All that needs root is in `ready.sh`, typed once. Since `sudo` there asks for no password, only what the Mac holds is a wall: its folders and its own `localhost`. The Mac's programs, the home network and the private network are closed from inside, but for what the card opens. All machines share one kernel, so it never sets a `sysctl`. It does not set Docker's storage.

**A desktop for each agent is taken from t3os.** `agent-desktops` works in a machine of OrbStack only. Its programs lie in `desktops/` and stay in Python, under their own names, so that a newer t3os can be compared with them. One page, noVNC, serves every desktop behind one door, and a random word in the link picks the desktop. Nobody chooses or types a password: one that is chosen for this and typed once is forgotten before the first desktop is watched. A private network often holds devices of other people too, so `for` names the devices that may open the page. A password stays inside the computer, against its other programs and users, who reach the VNC port without the page: the daemon makes a random one for each desktop and keeps it for this user alone. The link that an agent gives holds no password, because a link that goes through a page of questions or a chat must not look as if it carried one: it is `/s/<word>` to watch and `/s/<word>/hands` with the person's mouse and keyboard. Our lines in front of websockify (below) check `for` and answer it with a small page of ours that holds noVNC in a frame, so the address bar keeps the short link and noVNC stays as it comes. The password stands in that page, which another site can neither read nor put into a frame of its own, with nothing cached and no referrer. On a phone held upright the whole desktop would be too small to read, so there the page lets noVNC show a part of it in full size, which a finger moves, and leaves room for the phone's keyboard. The size of the desktop never changes, because the agent works by its pixels. So on this computer the word alone opens a desktop, and it is 128 random bits. A word of no open desktop gets a page that says so and nothing else. Watching only is how the page starts, not a wall: the person can turn it off there. websockify gives the asked address to no plugin, so those lines put themselves in front of its handling of a GET. The desktops are no wall between agents: all run as one user. `tailscale serve` writes the caller's address into `X-Forwarded-For`, and a few lines of our own Python in `desktops/`, which websockify asks before each file and websocket, hold it against that list. A call without the header comes from the computer itself, as over `ssh -L`, and is let in. The same lines refuse a websocket that the page of another site opened in the person's browser: its `Origin` is not the `Host` that was called. websockify's `ExpectOrigin` does not serve, because it needs the addresses written down, and they differ between the private network and `ssh -L`.

**Each agent program tells in its own way whose desktop it is.** All three read the same `.claude-plugin/plugin.json` and start `desktop_mcp.py` from it. A desktop belongs to one server process, and the key of the conversation only gives it back to a conversation that returns within 30 minutes. Claude Code gives the key as `CLAUDE_CODE_SESSION_ID`.

*Codex, seen with 0.180.0 and an invented model:* one server for each conversation, also for two in one folder, for a fork and for a helper, although its feature `mcp_connection_sharing` is on. So a helper has a desktop of its own, and the tools say so to Codex. The environment names no conversation, but each call brings `_meta.threadId`. Should two ever share a server, the second is refused rather than given the desktop of the first. The server runs outside Codex's sandbox, so it reaches the socket in `/tmp` and the display also with `read-only` and `workspace-write`. Codex asks before each tool. With `ask` false it does not, and with the sandbox on and `approval_policy` `never` it refuses the call. We set no approval of our own for these tools, because `launch` would then be a way out of the sandbox that nobody was asked about. The picture goes into the next request to the model. The server ends when the conversation is archived or Codex ends, also when it is killed, and not when a client only stops to listen: then the 2 hours count.

*Copilot, read and not tried* ([its changelog](https://github.com/github/copilot-cli/blob/main/changelog.md) up to 1.0.129, and its reference for plugins and commands): it reads `mcpServers` out of `.claude-plugin/plugin.json` (1.0.10), starts local servers once for each session (1.0.106), gives them `COPILOT_AGENT_SESSION_ID` (1.0.29), ends them with the session (1.0.43), and hands the pictures of tools to a model that can see. It asks before a tool unless it was allowed. `/clear` keeps the servers (1.0.12), a switch of the session does not start them anew (1.0.78), and nothing says that a call names its session. So there the desktop belongs to the server process, and may go on into the next conversation of the same window. With its sandbox on, local servers run inside it and may not reach the socket. Its reference calls the field `tools` of a server required, its changelog says that all tools count without it (0.0.404), so we leave it out. A call has 30 seconds, so `wait` ends after 25. What a helper gets is not written there.

Antigravity and Grok Build get no desktop, because nobody has looked how they start the tools.

**Front Desk asks nobody who they are.** Its page is open to whoever reaches it, and answers there in the person's name. A desk with several areas opens for nobody until `desk.json` says which devices must not see it, so `front-desk` has the setting `no_page_for`. It names devices as `for` of `agent-desktops` does, and one helper turns both into addresses. `[]` says that every device may, and nobody gets it without writing it: a setting left out is another thing than an empty list. `front-desk setup` writes `desk.json` from the card, with `--exactly`, and keeps what else stands there. The list `no_page_for` is still set as a single field, not with `--no-page-for`, which would write over a list that somebody changed by hand and leave `off` nothing to put back. `up` reads the `Changed:` line of `setup`, and `check` reads `status --json`, so the version has to be a commit of Front Desk 0.1.11 or newer. The setting `talks` becomes the field `talks` of `computer.json`, which `setup` does not change once the file stands, so it is set as a single field, and `withdraw` takes it away before all else. The service reads the file before each round, so it needs no new start. A `talks` that somebody wrote by hand is neither written over nor taken out: the plugin waits in front of it. With `talks` the version has to be 0.1.14 or newer, which `check` sees by `passed_over`. A desk set up with an older version had its settings and journals in `~/.config/front-desk` (a link) and in the plugin's `data`. `up` ends the service and moves them to `data/computer` and `data/desk`, the link last, so that a cut is mended by the next `up`. One that somebody installed by hand is taken over, as said below.

**Mail Room is one plugin with two sides.** The setting `laptop` names the computer where the person sits, as `desk_on` does for Front Desk. There it is a service, which belongs to the desktop because it opens a browser. Every other computer gets `xdg-open`, `BROWSER` for the agents and the agent plugin. A Mac can only be the first side.

**A new setting of Caretaker needs no new release.** `more` holds `<key>=<value in JSON>`, written field by field beside what the card's own settings write. A key that one of those writes is refused, and so is `tell` or `tidy` as a whole, which holds one: `tell.agent` comes from `agents`, `tidy.copies_in` from `tidy_copies_in`. Which keys exist only Caretaker knows, and `check` passes on what it says of another. The person's yes to tidying, `config/tidy.json`, is never written from a card.

**The yes to Caretaker's guard is the person's alone.** Caretaker's `install/up` lays the files of the guard and switches nothing on. The person types `caretaker guard on`, and no script here writes `config/guard.json`. Taking `caretaker` off takes the yes back. Caretaker's `install/off` takes its lines out of the start files and names those that it could not, and Loading Dock passes each on. It also ends with 1 when all is off but the script for those lines could not run: then `caretaker` goes all the same. Where a shell has run the guard, `~/.oma/caretaker/guard` stays and only passes commands on, because shells that are open still find it first.

**Caretaker answers only the computers that are named.** `for` names them as in `agent-desktops`, and becomes `door.for` of Caretaker. With a `door` and nobody in `for`, Caretaker is set up without its door, no port is opened, and the plugin waits with what to write. Out of the private network nobody can look the names up. Then the addresses of before hold as long as `for` is as at the last `up` that came to its end. With another `for` the port is closed and the plugin waits. `door_names` from true to false closes the port first, as fewer names in `for` do.

**Engine Room is laid by its own installer.** `engine-room` pins one file of a release, `release`, which holds the sums of the archives, and the installer comes out of the archive that fits. That installer brings the version, starts the services and carries the queue over, and nothing here does the same a second time. The script writes `computer.json`, gives the agent plugin, looks, and takes over. All that it takes from a release stands in one block at the top of `linux.sh`. `check` asks `lease check --json` and never `lease status`, which would start a receiver. While the receiver is silent, as it is for some seconds after an installation, it asks again for about 20 seconds. `more` works as for Caretaker. Renting and the guard are the person's: no script types `lease rent` or `lease guard`, and neither has a setting.

**The key of a computer goes past Loading Dock.** Each computer that shares a queue has 32 random bytes, which lie on it and on the one that keeps the queue. Loading Dock reaches one computer after another and carries nothing between them, so `check` prints one line of shell, and the agent types it after the person's yes. The line refuses where either side has a key already. Both sides of the key of the computer that keeps the queue lie on that computer, so `up` makes that one. An agent on one computer cannot see the other side. What `lease check` says of a refused key tells that one is missing there, and on the computer that keeps the queue `lease check --json` lists whom it has a key of.

**A queue is not left by accident.** `up` lets a computer leave its queue before it goes to another one, and `off` before the program goes. The computer that keeps the queue stays as long as another has a key there. `off` waits for a job, and keeps the keys, the settings that were not from the card, and the record, although the installer deletes the last. A computer that left needs a new key. Before the installer takes the program away, a copy of it and a note lie in the cache, so an `off` that was cut goes on without asking a program that is gone. The note counts only once a service or a file that it lists is gone. Until then the next run drops it, and `off` asks about jobs as if for the first time.

**What exists once never goes by the card alone.** A card may be wrong, or lack a line. `off` of `records-room` waits on the computer that keeps the archive, everything there goes on, and the person types the line of its own install, which asks. `engine-room` stays while others have a key of its queue. `front-desk`, `mail-room` and `concierge` go after a yes, and their data stay. Where other computers use the one that goes, `plan` names them in its line. `stenographer` and `caretaker` keep what they recorded and measured, no other computer lives on them, and each refuses while something runs through it.

**No sign ends a queue.** Another tool may have laid the service that keeps the queue. It gets a sign only where the card makes this computer the keeper, at the same address and with the same jobs. What the installer needs is brought before anything is changed, so a download that fails leaves the queue and its settings as they were. The service that a yes takes away lies in the cache until the installer has come to its end. When that fails, or `up` was cut, the service comes back and runs as before, and only a success puts it among what was replaced. After a cut in which the new queue runs already, that one stays, so there are never two. In the same way the folder of a version in which a file is missing lies aside, because services may run out of it. A service that the other tool has written anew meanwhile is kept, and one of Engine Room itself that lay there stopped comes back stopped. A script may stand between a service and the queue. Then no service that names Engine Room runs, only the process does, and `up` and `off` wait without a sign until somebody has found what starts it.

**An older queue of another tool is not taken over.** A newer version may write the state of the queue so that the older one cannot read it. The installer keeps the state as it was only for a service of its own, so nothing would lead back. `up` waits without a sign until whoever laid that service has brought Engine Room to the version of the card. With the same version it is taken over after a yes. A client's computer has no `queue_on`, so with another address `up` waits until the person has said whether the queue moved.

**Records Room is put here by its own install, and its commit is noted here.** It has no release to download, so the files of one commit are packed on the computer itself, with the Node of Loading Dock, which needs no library of the system. They are packed only as the maker gave them out: after a change or with a further file in between they are brought anew. A pack that fails leaves nothing. The install is never cut off, because an archive has 12 minutes for its start, and the same again when the build before has to come back. That it ended with 0 says little, so `check` asks `records check`, and asks again when Records Room has only just started or is silent for a moment.

The name of a build holds a sum over its Node too, and its version has not changed so far, so neither says which of two is newer. `builds.txt`, beside `config` and `data`, has a line for each build with its commit. It outlasts `off`, as the data do. The history of the repository then tells whether the card's commit is a later one. An older one waits, also in front of the data that a newer one has left. A build with no line there goes on as it runs and waits until somebody says its commit as `stood`, which counts for that build alone. `off` notes such a build without a commit before it goes, so that its data ask for the same word. One that was never taken over is not taken off. One from before 0.1.0, which lies in other folders, is such a build too, and its own install moves its data. An empty `data`, which Loading Dock makes for every other plugin, would hide them from it. So the script calls `keeps_config` where it is read, before anything is made, and then nobody but Records Room makes that folder.

Its role never changes by a card alone: from bringing to keeping the archive, and back, a person decides, and an agent types the line. `store` and `address` are empty unless the person sets them. Records Room has no command that takes an address back, so `withdraw` cannot shut it. It is broken then, with the line that does. Wherever `up` stops while the archive still answers at another address than the card names, it says so. `config`, `data` and the archive are never written, moved or deleted here: `off` calls its install with `--remove` and no terminal, and Loading Dock leaves `config`. What a yes replaced and cannot come back lies in `before` beside `data` here. What the install and `records check` print may name folders, computers and keys, so none of it is passed on or kept. Loading Dock says the few cases that it knows in its own words, and for all others names the command that says more. The passphrase, `records open` and the cards are the person's, and no script here runs `records join` or `records computers add`.

**Concierge is one plugin with two sides too.** The setting `laptop` names the computer where the person signs in. It gets Chromium and `concierge serve` as a service of the desktop, also with no `hosts`: the person may name a schedule in `config.json` at any time. Every other computer gets the command, the agent plugin and `"browser": "elsewhere"`. `hosts` is the whole list of who may use which profiles: `up` writes it into the field `computers` of Concierge's `config.json` and touches no other: `schedules` and `alarm` are the person's. A computer with the browser that sleeps makes the others wait, and is not broken.

## How it runs

```
Desk                                                         Attic
skills/      the agent reads them
programs/loading-dock
    reads Computers/Attic.json, Sets/, Areas/
    puts the part together            -- tar over ssh -->    run
                                                                plan  runs each script so that it only looks, changes nothing
                                                                up    off for what goes, up for what comes, then check
                                                                check looks
    prints what comes back            <-- text ----------
```

| File | What it does |
|---|---|
| `programs/loading-dock` | the command. Puts the parts together, sends them, says who was reached |
| `programs/part.awk` | the card over the sets, the plugins in the order in which they need each other |
| `programs/plugin.awk` | the settings of one plugin, or why they do not fit |
| `programs/run` | does the work on each computer |
| `programs/see.sh` | a look: what the helpers say in place of a change, and what `plan` and `takes` print of it |
| `programs/lock.sh` | one `up` at a time on one computer |
| `programs/system.sh` | has our scripts call the `rm` and `mv` of the system, and not one that the person keeps before them |
| `programs/where.awk` | where an agent program has an agent plugin, out of the files of that program |
| `programs/difference.awk` | the short difference between two files, without a secret |
| `programs/look` | what a conversation hears when it starts |
| `helpers/both.sh` | what the scripts of the plugins may call |
| `helpers/linux.sh`, `helpers/mac.sh` | what differs: services, sums, Tailscale |
| `helpers/agents.sh` | the one table of agent programs |

## Taking over

A plugin whose `plugin.json` says `"looks": true` is looked at by `plan`, unless it stands here already as the part has it. Its `up` runs with a throwaway `$CACHE`, and `fetch` has a throwaway `$PROGRAM` lead to the version that it brought. Each helper says one of these words:

| | |
|---|---|
| `same` | stands here just as it would be laid. When nothing else is to be said, the plugin has one line, `takes` |
| `other` | stands here, and is not the same. The difference follows, and behind the name a sign, when a yes can let the new one stand |
| `new` | comes. What comes into the plugin's own folder is not named |
| `used` | a command of somebody else that the script asked for with `taken`, or a program that `installer` would have brought. It is never taken over. One that ours could stand in for has its version, that of ours, and a sign, unless ours is the older one |
| `unknown` | nobody can tell without changing something: the agent plugins of Antigravity and Grok Build, whose files nobody has seen yet, one of another program whose files cannot be read, and what would come out of an archive or a repository that cannot be read |
| `goes` | was made here, and is made no longer |

| Kind | The same |
|---|---|
| file | the same bytes and the same right to run, also through a link |
| skill | the same files and no further one, also behind a link at its own folder. What is the same behind a link further up is `other`, so that nothing there is written or deleted later |
| command | in `~/.oma/bin` as a file. In another folder: our launcher, or a file that it names. Ours is laid beside it. One that does something else is no `other`, because nothing of it changes |
| field, entry | the same value |
| block | the same text between our marks. The same lines without the marks stay, and are named |
| service | the same unit file, and it runs. It goes on as it runs, unless something it may have read has changed in this `up`. Until an `up` comes to its end, two notes beside the list tell the next one: `as-it-ran` that the service was taken over, and `owes` that something it may have read has changed since its last start |
| port | it leads to the same address, and to that alone, and only the private network comes in |
| agent plugin | the same name and marketplace, switched on, and all our files are there. The program may have further ones. `up` points the marketplace at our folder |

**What the install of a program itself put here is adopted where it stands.** Caretaker and Mail Room have an `install/up` that a person may have typed. Such a program is the same when its files are those of the version on the card, its service has the lines that its `install/up` writes, and runs, its commands are the ones it wrote, and each setting holds what the card says. Then nothing of it is moved, written or started again. Beside it come our command in `~/.oma/bin`, a copy of its repository in `cache/source`, from which its agent plugin is read, and the lists. From then on its own `install/up` renews it, into the same folder for its commands, and its own `install/off` takes it off with its commands and its service. So there are never two of it, and no second way to install it. Settings that the card does not have stay in the file, and `off` puts them into `data`. Caretaker's `install/off` runs before anything of ours is taken off: while a job runs through Caretaker it refuses, and then the plugin stays whole.

**A service has a short PATH of its own, and a command of `launcher` may be started by a shell that has no more,** the same on every way in, so that its file does not change from one to the next. A program that this PATH does not find, such as the Node of nvm, is named by its whole path, found by the PATH of the run and with its folder followed to where it really lies. A program that the PATH of the service finds keeps its bare name, in the unit and in the command alike. The path is noted beside the plugin's list, and it stays while that file can be run, also when a run finds another version, or else two ways in would restart the service in turns. A service that stops right after its start loses its note, so the next `up` searches anew. `plan` says `again` when the noted one is gone or the PATH of the service finds the program. Where nobody finds it, the plugin is broken and names the program, and the note keeps the name without a path, so that `plan` says `again` until that is settled. A `unit` of the same name takes the note away. The folder of a program that is named whole stands at the end of the PATH of that unit or command, so that what it starts by itself, such as `t3` installed beside that Node, is found too, and nothing that was found before is found elsewhere. What lies in yet another folder is not.

**Their install writes down the whole path of the Node it finds,** into Caretaker's command and into the service of each. When the node of Loading Dock stands here and one of these files names another, `up` runs their own install once, so that they do not stay on an older Node that may be removed. `plan` says so, also when nothing else of the plugin has changed, and what the new start cuts off. Without our node nothing changes, whatever the `PATH` holds. A yes to the sign for node is not yet known to the `plan` before it, so the skill of node says it.

**An earlier version is no difference there,** as long as its files are just those of an earlier commit of the one on the card. Then nobody has changed anything that could be lost, and the plugin would renew its own in the same way. It is taken over and renewed in one `up`, and `plan` says from which commit to which, and that its service starts again. Files that no commit up to the card's has are `other`: somebody changed them, or the hand install is newer, and an older version may not read what it has measured. Then `plan` names its commit, for the card. An agent plugin of an earlier commit counts the same way.

**Stenographer is adopted by its release, not by a commit.** It comes as an archive with a list of its files and their sums, `SHA256SUMS`, and its `up` leaves that list out of what it installs. So the archive of the version that stands there is brought once more, also in a look, and only read: the one on the card by its sum there, an earlier one from the same address. The installed program and its app have to hold just the files of that list. The app of a working copy is another one than that of the release, also from the same source, so it is `other`. The service has to start the app in this folder, and run. Its other lines are not compared, because its own `up` writes them anew each time. One of the same version is not touched, not even by its own `up`, which could start it again. One that somebody renewed by hand to a newer version than the card asks for stays, also after it was taken over. Its settings are never compared with the card, which has none of them.

**A Front Desk of an older tool keeps its data and its settings, and gets our program and our service.** Its repository has no install that writes a service, so nobody can say how one laid by hand looks, and its unit is always `other`. The unit and `~/.local/bin/front-desk` each need a sign. They are kept as something that does not come back: after `off` an older program would run on what a newer one has written, and Front Desk goes back one version only. In the place of their command comes a link to ours, `~/.oma/bin/front-desk`, moved over it in one step, because a conversation that was open then has no `~/.oma/bin` in its `PATH`. The link stays as long as the plugin, and `off` takes it away. One that somebody laid there by hand to our command counts as the same and needs no sign, but it stays theirs: it is not on the list, `off` leaves it, and nothing is said when they take it away. Where nothing lies in that place any more, nothing is laid. For the same reason a version newer than the card's waits, with its commit. The version is read from the `package.json` of the program that the service runs, or that the unit or the command names, and of each Front Desk that somebody else started in this home: the guide of Front Desk has a service of the whole system, which leaves nothing in the home. The newest one counts. No command of theirs is run. `data/version` keeps the version that wrote the data last. `up` writes it when it starts ours, and already when it meets a process and waits, for nobody could tell it once that has ended. It outlasts `off`, so an older version does not come back to the data of a newer one either. Where data stands and nobody can tell its version, the plugin waits until the card says it as `stood`. That setting never lowers what is known.

`computer.json` and `desk.json` are compared with the card and not written, and where a field is other the plugin waits with its name. After that `front-desk setup --desk` is no longer called there, because it refuses a desk with a name of its own. The port behind the door is that of `desk.json`. `no_page_for` alone has a sign: the desk may know a device by fewer addresses. `up` stops the old service only when all else is ready. The yes is noted in `moving` before anything changes and holds until the end of `up`, so after a cut the next `up` finishes without the signs of the unit and the command. `off` moves the settings into `data/settings` and leaves `desk.json` as it is, with its list of who must not see the page. When the plugin comes back, `up` puts them back first and then compares them with the card as those of any older tool. A look reads them where they lie. The plugin waits where the desk lies in another folder than `data/desk`, where a second Front Desk runs, and where the files still lie in `~/.config/front-desk`.

It also waits where ours would do less or more than theirs. A service that sets variables, such as `NODE_EXTRA_CA_CERTS`, is named with their names alone, and its lines are not shown beside ours, because a value may be a secret. A page whose name is not that of this computer in the private network is served by something else, and our door would be a second one.

**A second Front Desk counts only when it uses this home.** That is told by the folder of the desk in its line and by the home in its environment, both seen from its own root, so one in a container counts by the folder that it really has. On a Mac `ps -E` and `lsof` tell the same. One that the service started through a program of its own that stays is known by its parents. Where nobody can tell the home, the plugin waits with the number and the whole line, and does not say that it is this home's.

**A program that stood there before stays the person's,** whoever installed it, also where our `installer` would put it. The same holds for apps such as T3 and Tailscale. `off` takes away only what the plugin brought, and `takes` does not name it.

**Ours can stand in for such a program, after a yes.** Loading Dock never renews a program of the person, and who leaves an older way of setting up a computer would keep an old uv for good. So `node`, `documents` and the releases of `tools` give `taken` the version that ours would be, and `plan` puts a sign behind the program. It stays `used`: without the sign nothing waits. Nobody is offered an older one than theirs: then it is `used` and no more. The same version keeps its sign, because ours is renewed with the card. With it ours is laid into `~/.oma/bin`, by the version on the card, and is ours like any other. Theirs is not touched. Agents find ours first, and the person's own terminal still finds theirs. Off goes ours alone, so nothing has to be put back. What comes out of one archive has one sign: node with npm and npx, uv with uvx, bun with bunx. The yes is noted in `taken` before ours is laid, so a cut does not undo it, and `takes` names their commands, which the old tool may stop laying.

What the system's packages or Homebrew brought has no sign, because they renew it: a path in `/usr`, but not in `/usr/local` nor below a `node_modules`, and one that leads into Homebrew's `Cellar`. That holds for a `gh` from apt too, also when our release is newer. Whoever wants ours takes the package off, and the next `up` brings it. A program is asked for its version with an empty home and an empty environment, so that it writes nothing. An `up` that leaves such a program notes that in `offers`. So `plan` looks at that plugin again, also when it stays, and says all of them in one line.

**A T3 server that runs without a service stays,** and no second one is put beside it. The same holds where the T3 app of another computer starts it over ssh: none may run at the moment, and still no service is added. One that the person starts by hand is noted once it was seen, and when it is down `check` says `waits`.

**Nothing of somebody else goes with a plugin.** `off` deletes `program`, `config` and `cache` in `~/.oma/<plugin>`. So whatever lies in them before the plugin first comes, and is not taken over, is `other`. An agent program lets go of a marketplace only with all its plugins, so an agent plugin is `other` when its marketplace has brought another one, also one that is switched off or stands in a single project, and also when ours is not there yet. In Claude Code this holds for the same plugin in a single project too, beside one for the person: seen with 2.1.358, it has one marketplace of a name for all scopes. When that is led to another folder, the projects read that folder from then on, and when it is removed, theirs are uninstalled. So neither gets a sign, and `plan` names the projects and what the person can do. A marketplace of the same name that leads elsewhere is `other` too, with nothing of it installed.

**Agent programs are not asked in a look; their files are read** (`where` in `helpers/agents.sh`), because `claude plugin list` downloads and writes settings, and `copilot plugin list` unpacks itself. A marketplace that is a folder of the computer Claude Code and Copilot read where it lies, and one from git out of a copy. Codex always has a copy. When there is no version of it or more than one, or the folder of a marketplace is gone, nobody can tell what the program reads: then the agent plugin is `other`, with a sign. When the files cannot be read at all it is `unknown`, and `plan` says what `up` waits for if the program has one, and the line that takes it out. Codex and Copilot refuse a second folder for a marketplace of the same name. In Codex the old one goes first. In Copilot its settings are led to the new folder, and the old plugin stays where it lies until ours goes. A marketplace that leads into `~/.oma/<plugin>` is ours, also when it is not `program`: `off` takes the plugin out, and what an earlier `off` left there without its files is given anew with no yes.

**A conversation that runs keeps the paths it was told of.** Codex deletes the folder of a plugin at each new version, and Copilot when a plugin is taken off. So the folder is copied into `~/.oma/loading-dock/told/` first, and where it is gone afterwards a link to the copy takes its place. Codex passes over such a link. An `up` clears both away once 7 days have gone by and no process of that program is older than the link. Claude Code keeps an old folder by itself. What Claude Code and Copilot read out of `~/.oma/<plugin>/program` changes in its place with a new version: a file that the maker has dropped is gone at once.

`up` looks first, too. What it takes over stands on the list of what was made, and beside that in `taken`. Without `looks` a plugin takes nothing over: nobody could have shown it, so it waits at the first thing of somebody else.

A plugin that stands here from before keeps an older rule until it changes: a field that held already is the person's. So a newer Loading Dock alone changes nothing.

**A look writes nothing outside its own folder,** not even a note for Loading Dock itself: on a computer where nothing of it stands yet, there is no folder for one. One exception is `cache` in `~/.oma/loading-dock`, where Loading Dock stands already: what comes from git is kept there under its commit, so that `plan`, `takes` and `up` bring it once. `up` moves it into its place. One that no card names any more goes at the end of the next of the three. A second exception: the look at the beginning of `up` notes the version of a Front Desk that runs, in the data that stands there. In a look `rm`, `mv`, `cp`, `ln`, `mkdir`, `touch` and `chmod` refuse every place but the throwaway one, and so does what the helpers write into a file. A `>` elsewhere, or another program that changes something, is not caught. For the public plugins a test compares the whole home. Codex is asked about a copy of its config, because it writes beside the real one. A script that stops early has not said what in `~/.oma/<plugin>` it would take over. Then `plan` says that, and not to move it away.

**Our scripts call the `rm` of the system.** A person may keep an `rm` or a `mv` of their own first in the `PATH`, to guard folders from their agents. What Loading Dock deletes stands on its lists, and it has looks and yeses of its own for that. A "no" of the other one would leave `up` half done, and what it writes down would be written in a look too. So the seven above are the first ones in the `PATH` that do not lie in the home. The makers' installers and the agent programs that `up` starts find what the person has put there.

**What was taken over goes only after a yes,** also when its plugin stays and only its script no longer names it. When no look could tell that before, `up` keeps the thing, says so, and notes it in `kept`, so that the next `plan` looks again.

**A yes to one thing** is its sign behind `up`: `loading-dock up Attic 4f1c09`.

```
             other    ~/.config/tape/rules.md  [4f1c09]
                        - Names begin with the place
                        + Names begin with the date
             other    field upload.token in ~/.config/tape.json  [b07e52]
                        its value is not shown
```

The sign is the sum (`cksum`) over the plugin, the kind, the place, the old and the new content. So it fits only what `plan` showed, and nothing about a yes is stored. One that fits nothing stops `up` before anything changes. One `other` without its sign, and the whole plugin still waits. For each line that is hidden the sum has only the word that it is hidden: with the secret in it, somebody could try out short ones until the sign fits. So the sign stays when only the secret changes.

No sign, so only the person can take it away or take it in:

| | Why |
|---|---|
| what lies behind a linked folder | a yes would write into the copy of another tool |
| what somebody put into `~/.oma/<plugin>` | it would go with the plugin |
| a folder where a file is to come, and a file that cannot be read | nobody has seen what is in it |
| a socket, a pipe or a device, also in a folder | nobody could keep it |
| a service that runs out of another file, or on a Mac has another label | the old one would go on, or its file is the system's |
| a port behind which more or less than one address stands, or that is open to the internet | nobody could put it back |
| an agent plugin that is switched off, or whose marketplace has brought others, or the same one for single projects | the person switched it off, and the others would go too |

A program of the person is `used` and never `other`, so no plugin waits for a yes to it.

**The way back.** What a yes replaces is kept in `data/<plugin>/before/` first, in folders that only the person can read. `off` puts it back, and so does an `up` whose script no longer makes the thing. `plan` says which.

| Kind | What comes back |
|---|---|
| file, command, skill | the same, with its time and its right to run. A link comes back as that link |
| field | the old value, as it was written. It lies beside the record of the field, in `fields/` |
| block | the old text between the marks, behind as many lines as before |
| service | its file, and it runs again when it ran |
| port | the address that it led to |
| agent plugin | installed again out of the folder of its marketplace. One whose marketplace is no folder of this computer cannot come back, and `plan` says so before the yes. One from a marketplace of another name keeps that, and is installed again from it |

An entry of a list is only added, so it is never `other`. What stood there first is what comes back. What a later yes replaces does not come back, and `plan` says so. It is kept like the first until the plugin goes, and is then laid into `~/.oma/<plugin>/data/before/`, and `off` says where. When somebody has changed the new thing by the time it goes, theirs stays, and the old one is laid into `~/.oma/<plugin>/data/before/`. That holds for a field and a block too: the place is named, and the value is not printed. An agent plugin whose marketplace somebody has led elsewhere since stays as well.

**Nothing of the person that was moved aside is ever deleted.** Each kept thing lies in a folder of its own, `before/kept/<number>/`, with a note of what it is, because under their own paths a folder and something in it would be one. What an older Loading Dock kept under paths, in `files/`, `blocks/`, `ends/` and `later/`, is read as before, and what is left of it when the plugin goes is laid into `data/before/` too. A copy is compared without following a link, so a link that is broken or leads out of a folder is no difference. A socket, a pipe or a device cannot be kept, so what holds one gets no sign.

**A file or a folder behind a link that came later is left alone.** What was laid before a link stood on its way, whoever laid that link, is neither deleted nor written behind it: what lies there is the person's. It leaves the list, and a line says so. When it is gone and would be written there anew, that takes a yes. A link that was there from before, such as `~/.claude`, is followed. `folders` beside the list says for each thing where its way led. What an older Loading Dock laid has no such row, so there a link counts as new when it is younger than the copy of the thing. A block, a field and an entry are known by themselves: one that still equals its record is ours wherever the way to its file leads now, and is renewed and taken off there, because only our own lines change. One that is gone there takes a yes, but for those of Loading Dock itself, which no plan shows. A file that was made for one goes when it is empty, never behind a link that came later, and a link of the person to it stays.

**Beside a file of the person only one name is ours,** `<file>.loading-dock-new`. The new content is written there and renamed. What lies under that name before goes first, so nothing is written through a link. `half` in `~/.oma/loading-dock` names it, and the next `up` clears what a cut left.

**Only `up` has the person sign in, and only once.** Their login file may start something each time, or take long. Out of that one shell come the whole `PATH` for Copilot and Codex, and whether an agent's sign-in finds our folder first. `check` repeats the second as long as the login file is the same. With Copilot, or with Codex under zsh, that shell is an interactive one, so a login file that ends early only for others is not noticed then. A zsh is asked for its `ZDOTDIR` with `-c`, which reads `.zshenv` alone of the person's files, and gets no block where nobody may write.

**What goes makes way first.** When a file or a link that a plugin no longer makes stands on the way to something new of it, it is taken off before that is laid, and off the list in the same step. Else the new thing would come into what the link leads to.

**Nothing is replaced before its copy is whole, and no copy goes before the thing is back whole.** Copies are written beside their place, compared and renamed. When that fails, as on a full disk, the plugin is broken, `data/<plugin>` stays, and the next `up` goes on. Behind `||` the shell no longer stops at a line that fails, so each step of keeping and writing is asked for its end. After `off` the mark `gone` stands in `data/<plugin>`: from there on things are only given back, and `off` does not run again.

**For an old tool** that laid the same things, `loading-dock takes <computer>` prints what it can stop laying. Nothing else stands on its output, so another program may read it. Each line has four columns with a tab between: `will` or `did` (taken over before), the kind, the place, the plugin.

```
will	field	~/.config/tape.json sound.level	tape-desk
did	skill	~/.claude/skills/tape-names	tape-names
```

| Kind | Place |
|---|---|
| `file` | its path. A link that a file of ours would replace is a `file` too, and so is the folder of a program that its own install laid |
| `command` | its path, in `~/.oma/bin` or in another folder |
| `skill` | the folder of the skill, one line for each agent program that has it |
| `field` | `<file> <dotted.key>` |
| `item` | `<file> <list>`, for an entry of a list in a JSON file |
| `block` | `<file> <the whole line>`, one line for each line between our marks |
| `line` | the same, where the lines stand without our marks. The person's file keeps them, so the old tool takes them out |
| `service` | its name |
| `door` | its port |
| `agent` | `<agent program> <agent plugin>@<marketplace>` |

A path in the home begins with `~/`. A line that may hold a secret is not printed: then the file stands alone. A plugin with one thing that is other has no `will`, because it takes nothing. `loading-dock takes <computer> <signs>` prints what it would take with these signs. What a yes replaced is a `did` like all others, a block with its old lines, and an agent plugin of another marketplace under both names.

**What a plugin needs stays as long as the plugin.** When one cannot be taken off, all that it needs, directly or through another, stays too, and `up` names it. The next `up` tries again.

**A plugin that cannot go yet waits.** Its `off` takes nothing, says why with `waits` and returns 1. That is no fault: `up` says `waits` with that reason and notes it in `data/<plugin>/waiting`, from which `check` says it again until the plugin has gone or is named again. Every other end of `off` but success is `broken`, so a script that says nothing of this reads as before.

**What takes a plugin off is the script that stands there,** as old as the last `up` with it, because only that one surely fits what it made. For `records-room` alone the present script is sent along, in `leaving/`, and its `off` is used: an older one takes the archive off by the card alone. It fits there, because that `off` has changed in nothing but what it refuses, and reads no setting. It is used only where the script that stands there brings Records Room from the same address, so a plugin of the person with that name keeps its own. It is sent to each computer, a client's too: all of it is in the public list. For all plugins this was left out: a newer `off` may count on what only its own `up` makes, and that would have to be tried for each one.

**A cut** leaves a plugin marked as unfinished. `up` does it again, and every script has to bear that. Where it was only waiting for the person, `check` asks the plugin anew, and says the old reason only as what the last `up` waited for. The way back to an older version of a plugin is no command: the agent writes that version into the repository and types `up`.

**An older copy of the repository is refused.** Two agents may each work in a copy of it, a clone or a worktree, and the older card would take off what the newer one has just brought. So `up` writes the id of the commit that it works from into `config/commit` of that computer, before it changes anything. `plan` and `up` bring the ids of all commits in the history of their copy along, and where the noted one is not among them nothing is done there. The computer itself compares, under its lock, so nobody comes in between. Only ids go there, and only the one stays: no name, message or address of the repository.

So that the commit holds all that was set up, `up` does nothing on a computer while something that it reads for it is not committed: its card, its sets, and the plugins and areas named there. `plan` works, and says it in a line. What is not committed elsewhere in the repository stops nobody. A file that git ignores counts, because it is sent all the same, but for `.DS_Store`, which is not. Behind a link both the link and what it leads to have to be committed, and a link that leads out of the repository cannot be. What lies in a repository of its own, such as a submodule, has to be committed there, and its new commit here. The commit is read before the cards and compared after them, so a `git pull` in between stops `plan` and `up`. The other way, to remember a sum of what was not committed, was left out: nobody could tell from it whether a later copy holds the same, so it would refuse too often or too seldom.

| | |
|---|---|
| no git | goes on as ever, and nothing is noted. Where a commit is noted already it is refused, because nobody can tell how old it is. Two such folders can still undo each other's work |
| git without a commit | `up` asks for the first one |
| two branches | the second is refused until it has merged the first |
| a revert | is a new commit, and passes. An old commit that somebody checked out does not |
| a history written anew, a branch that was squashed | is refused, because the noted commit is gone. The person says that this copy holds, and the note on that computer is deleted by hand. No option does it: an agent would soon type it each time |
| a client's part | goes by the history of the whole repository. A copy of the client's folder alone, used on the computer itself, has a history of its own or none |
| set up by an older Loading Dock | nothing is noted, so the first `up` passes from any copy, and notes its commit |

`check` and `takes` change nothing and refuse nothing. A version of Loading Dock itself is not compared.

**A worktree is used only while somebody stands in it.** `config/repository` on the laptop names the copy that is used from any other folder. The first one that sets something up is noted and stays, as long as it has cards. For a worktree its main copy is noted, and one that an older Loading Dock noted leads there too.

**Two at once:** the second one is told that somebody else is at work on that computer. The lock is a file that carries the number of its process from the first moment, so of two that come together one gets it. When that process was cut, the lock is not taken away, because two could do that at once: the next one lays a second file behind it, `number.1`, and only one of several can. So the last in the row has the computer, and who has done its work renames the whole folder in one step. A process counts as cut when it does not run, when `ps` shows another program under its number, or when the file stays empty for a second. Without `ps` a number that runs counts as an `up`, and the sentence says how to look. Where `up` was before, it takes the lock before it compares anything. Where it comes for the first time, a look must leave no folder, so it takes it after that, and stops when another one has been there meanwhile. What a plan has shown counts for the copy it was typed in: `cache/shown` names that folder in its first line. Two agents in one folder are one for it: they have the same cards.

**A new agent program** takes five lines in `helpers/agents.sh`: where its skills lie, how it takes, shows and gives back an agent plugin, and where its files say that it has one. One whose files can be read takes four more words, for what a yes replaces: `drop`, `leave`, `market` and `install`. A plugin in the public list installs it.

## What it leaves out

- Guards on `git`, watching at night, tidying. Each may come as a plugin.
- Windows.
- A place for keys.
- `plan` does not look at what makes agents and the person's terminal find `~/.oma/bin`. `up` leaves what somebody set there.
- Between two looks nobody hears of a fault.

## What has run, and what has not

| | |
|---|---|
| **For real, on Linux** | `test/real`: ssh between three users of one container, systemd, the makers' installers, Claude Code, Codex, Copilot, T3, House Rules, Front Desk with a page on its own computer, a cut, another version and back, a restart |
| **With invented tools** | `test/run`: everything else, on dash, bash, and the awk of BSD and of busybox |
| **For real, on GitHub's Macs** | `test/mac`: the same between two users of one Mac, with launchd in place of systemd, and without T3, a client's computer, a cut and a restart |
| **By hand, on a throwaway machine** | `orbstack-machine` in OrbStack 2.3: a new machine, a restart, a build with Docker, and all of it off again |
| **By hand, in a throwaway container** | Caretaker and Mail Room installed by their own `install/up`, with systemd and Claude Code: taken over as they ran, Caretaker renewed from 0.1.0, and both taken off |
| **By hand, in a throwaway container** | Engine Room built from its source as 0.6.0 and 0.6.1, from a folder in place of the web, with systemd, ssh and Claude Code: two computers with one queue, the line of the key, a job that ran on the other computer and went on while the queue was renewed, one installed by hand taken over with its queue running, and all taken off and named again. Then the releases 0.6.0 and 0.6.1 from the web: up, a second up that changed nothing, check and off, an installer that failed after a yes, and an off that was cut before the installer began, with a job after it |
| **In throwaway homes, with invented services and ssh** | `mail-room` with the real program: both sides up, connected, and off again. `front-desk` with the real program on `localhost`: 0.1.18 of an older tool taken over by 0.1.19 with a question that waits, and off again |
| **Never, with the real program** | `records-room`: only an invented install and an invented `records` |
| **Without a sign-in** | The installers of Antigravity and Grok Build, and their commands for plugins, on Linux |
| **Never** | Anything of Antigravity after a sign-in: whether a conversation finds the skills and keeps the settings |
| | Anything of Grok Build after a sign-in: whether a conversation finds the skills, keeps the settings and runs a hook |
| | The program of `awake` for a closed Mac laptop. A Mac that somebody uses, and the windows that macOS opens for a person |
| | T3's profile of `claudeWorker` and its hook, a link between two of its computers, and notifications on a phone |
| | A real private network, and so a second computer that asks on Front Desk |
| | Taking over a Caretaker, Mail Room, Stenographer or Front Desk that somebody installed by hand on a Mac |
| | Engine Room from a release, because there is none yet, on a real Mac, and between two real computers |
| | A conversation that starts with what the daily look found |
