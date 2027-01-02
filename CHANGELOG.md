# Changelog

## 0.0.39 (2027-01-02)

### Before you upgrade

- Records Room starts again with this `up`. On the computer with the archive that may take over 12 minutes. Upgrade that computer first.
- Records Room 0.3.0 can make pictures that agents looked at smaller and delete their originals for good. In an archive that already holds something it does that only after you wrote `smaller` into `~/.oma/records-room/config/pictures.txt` on the computer with the archive. A new one, or one whose passphrase nobody has chosen yet, does it from the start, and `plan` asks for your yes before. To keep all pictures whole there, write `whole` into that file before you choose the passphrase. Nobody can bring the originals back. `loading-dock` never writes that file.
- `front-desk`: its service starts again once on each computer. The way back from Front Desk 0.1.26 leads only to 0.1.25.
- Caretaker starts again once with this `up`.
- `caretaker`: with `caretaker tidy on`, tidying on Linux now also removes a running container in which only `tail -f /dev/null` waits, 12 hours after somebody last entered it and with what is inside. A running one of a dev container or of Compose stays. Images without a name go after 2 days without use. `caretaker tidy` lists first what would go.
- Where `engine-room` stands, the two services of Engine Room start again for a moment. Jobs go on. The computer that keeps the queue goes first.
- `engine-room`: a card with `"rented": true` now lets every command of that area go to a rented computer, also without `"rent": true` in `lease.json`. That can cost more, within your limits. Take `"rented": true` off the card before you upgrade to prevent it. It counts only on a card with `"kind": "own"`.
- `engine-room`: `"rent": false` in the entry `*` of a `lease.json` no longer keeps a project away from rented computers. On a single command it still does. To keep one project away, take it out of `recognise` on that card and give it a card of its own without `rented`.
- `engine-room`: update every computer on which you type commands. Only there is the fault mended by which a job could delete your files through a link.
- `engine-room`: while little memory is free on a computer, no new job starts there for up to 30 minutes. This can no longer be switched off.
- `engine-room`: `lease status` prints a short text now, and the lines of a waiting or a red command have new words. A script that reads them takes `lease status --json` and the exit code.
- `engine-room`: write the new fields `shares` and `cores` into a `lease.json` only when every computer where its commands are typed has the new version. An older `lease` then runs nothing.

### Changed

- `records-room` sets up Records Room 0.3.0:
  - New texts can be counted for the search by meaning on another computer, such as one with a graphics card: `records open meaning at <address> <model>`.
  - A computer that is away for days no longer counts as a fault, as long as there is room for what waits.
  - A computer deletes its own copy of what it brought once a nightly copy of the archive holds it. That frees disk space.
- `front-desk` sets up Front Desk 0.1.26. The page "Computers" says first whether all is well. There you can pause all computers, let one project go first, and give jobs more or fewer cores for a time. It needs the Engine Room of this version for that.
- `caretaker` sets up Caretaker 0.12.0:
  - `caretaker` says how much memory is free, and `caretaker --last 8h --on <computer>` tells the past of another computer.
  - `caretaker queue` shows the processor time that the jobs of each project took.
  - With the guard on, an agent can end one thing that is not its own after your yes on a page. This is off until you name the page.
  - With the guard on, the agent that last started a container may stop or restart it, also when another conversation made it.
  - A `door` without `door_names` no longer tells the names of other machines or which agent a conversation has.
  - After a computer was off or asleep, you no longer hear of jobs whose turn has not come yet.
- `engine-room` sets up Engine Room 0.15.0:
  - A large test can run in shares on several computers at once, and `lease --red <number>` runs only the red ones again.
  - `lease pause` stops new jobs on all computers, `lease first` puts one project before the others, `lease avoid` keeps one off a computer, and `lease full` gives jobs nearly all cores of a computer.
  - A waiting command says in one sentence what it waits for, and when it is likely to begin.
  - One project can fill a computer while nobody else waits for it.
  - When memory and disk of a computer are both nearly full, the job that holds the most memory is ended.
  - A job could delete your files through a link that stood in the place of `node_modules`. That no longer happens.

### Fixed

- `records-room` could not set up Records Room 0.3.0 or newer, because that needs a package from npm before it can be packed. Now `up` brings the package with the npm that belongs to your Node. Nothing of it stays in your home.
- When Records Room could not be packed, `up` named a command that did not show the reason. Now it says whether the source, npm or the packing failed, and names the file with what was said.

## 0.0.38 (2026-12-31)

### Before you upgrade

- `front-desk`: its service starts again once on each computer. The way back from this Front Desk leads only to 0.1.20.
- Where `engine-room` stands, the two services of Engine Room start again for a moment. Jobs go on. The computer that keeps the queue goes first.
- Caretaker starts again once with this `up`.

### Added

- `front-desk` has a setting `yes_everywhere`. With `true` the agents of that computer take your words from the page and from Maya as a yes, also for a client's systems and for a text that goes out in your name. It holds only for the one exact text shown just before. Spoken words are never a yes for deleting for good, for spending money, or for a password or a key. `plan` asks for your yes before it sets this. A card without it changes nothing.

### Changed

- `front-desk` sets up Front Desk 0.1.21.
- `house-rules` sets up House Rules 0.1.2. Your own rules can now let a spoken yes count for a text that goes out in your name, and let a spoken yes or a yes on a page count where a client's system asks for a typed one. Without such a rule nothing changes. A spoken yes never counts for deleting for good, for spending money, or for a password or a key.
- `caretaker` sets up Caretaker 0.7.1. On a computer with many conversations it could hold more memory than its limit of 150 MB for hours, and no longer does. When Docker stops answering, an agent's `docker compose up` ends when Compose ends, and tidying goes on.
- `engine-room` sets up Engine Room 0.8.5:
  - Files and output of a job for a client no longer go missing when fetching them takes long or when the computer where you typed it sleeps meanwhile.
  - Files that jobs leave on the computers that run them and on the one that keeps the queue go sooner, so a day of jobs with large files no longer fills the disk.
  - When a virtual machine is switched off, the computer around it gets back the cores and the memory that the machine had held, after three minutes.
  - A computer that is only away is no longer `unusual` in `lease status`. A job that only it could run says that it starts by itself when that computer is back.

### Fixed

- `up` switched an agent plugin on again that you had switched off in Claude Code, Codex or Copilot, each time it brought a new version. Now it leaves it off and says so.
- After a new version of an agent plugin, `claude plugin list --json` went on naming the old one as `version`, although new conversations already read the new one. Now `up` has Claude Code write down the new version too.
- `up` said that it gave an agent plugin to a program anew without a look at what that program loads. Now it looks first, and says `broken` when the program still loads another version.
- `check` said that a plugin works while Claude Code, Codex or Copilot loaded another version of its agent plugin than the one on the computer, for example when the marketplace led to another folder. Now it says so, and `loading-dock up <computer>` mends it, also when nothing else has changed.
- On a Mac a service that `up` had stopped started again when you signed in the next time. This could happen to `concierge` and `mail-room` while they waited for a mended card or file. Now it stays stopped until an `up` starts it.
- `concierge` and `mail-room`: when a word in your ssh settings began to lead into a virtual machine after the last `up`, `check` said that what looks whether the machine runs is gone, although it had never been there. Now it says that nothing looks yet, and that connecting may start the machine. `loading-dock up <computer>` mends it as before.

## 0.0.37 (2026-12-31)

### Before you upgrade

- `concierge` on the computer with the browser: `concierge serve` starts again. The browsers go on and keep their sign-ins. A command that another computer runs through it at that moment ends and has to be asked again.
- `mail-room` on the computer where you sit: its service starts again. A sign-in that is open at that moment has to be started again.
- `concierge` and `mail-room`: when your card names a `version` and `hosts` names a machine of OrbStack on the same computer, `plan` and `up` refuse a version that would start the machine. Take `version` off the card, or name Concierge 0.6.0 or newer, or for Mail Room the commit that this version brings. Until then no other version is set up there. A computer that you took out of `hosts` loses its access all the same, and Mail Room then stops for all computers until `version` is mended. Without such a machine an older version works as before.
- Caretaker starts again once with this `up`.

### Added

- For those who write plugins: the helper `asks_machine` gives a program that connects by itself a command to ask before, whether a virtual machine of this computer runs.

### Changed

- `concierge` sets up Concierge 0.6.0 and no longer starts a machine of OrbStack that is off. The plugin writes into `config.json` how to look whether the machine runs, and you set nothing. While it is off, `concierge status` says so, and `check` counts that as no fault. When the machine starts, it takes a minute or more until it is connected.
- `concierge`: a schedule of yours can have `"needs": "Booth"`, the name of such a machine in `hosts`. While the machine is off the run is left out without an alarm, and it runs once when the machine is back.
- `mail-room` sets up a newer Mail Room, which no longer starts a machine of OrbStack that is off and connects by itself when it runs. This also holds for a machine that you reach by another name in your ssh config.
- `caretaker` sets up Caretaker 0.7.0. A job can say that what it needs is away, such as a disk or a machine that is switched off: `caretaker run --away <code> <job> <every> -- <command>`. `caretaker jobs` then shows it as `waits`, with why and since when, and nobody is told. On a Mac `caretaker guard on machines` keeps agents from starting OrbStack while it is off. A plain `caretaker guard on` leaves this rule out.
- `caretaker` on Linux: `check` now says when Docker is set to start with the computer and does not run, and what to type then. It no longer counts as a fault that the computer that fetches the words for your next in line is away.

### Fixed

- `concierge`: when somebody had changed the field `computers` in its `config.json`, the sign that `plan` showed for it had no effect, and `up` waited again with the same sentence. Now `loading-dock up <computer> <sign>` writes the field from the card and keeps the old value.
- `front-desk`: where `no_page_for` names a device, `check` right after an `up` could say that the last call came without the address of its device. That call was the look of Loading Dock itself, and it no longer asks for the page.
- `caretaker` no longer starts Docker's program while no Docker runs. On a Mac that could wake an application for virtual machines that you had switched off.
- Loading Dock now sees more ways in the settings of ssh that lead to a machine of OrbStack, such as a `ProxyCommand` with `sh -c` or `env`, and does not start that machine when it is off.
- `plan` or `up` from an older copy of your repository no longer makes Loading Dock forget that a machine missed a newer `up`.
- `docker` on a Mac: with both `DOCKER_HOST` and `DOCKER_CONTEXT` set, Loading Dock now goes by `DOCKER_HOST`, as Docker does.

## 0.0.36 (2026-12-30)

### Before you upgrade

- Where `engine-room` stands, the two services of Engine Room start again for a moment. Jobs go on. The computer that keeps the queue goes first.

### Added

- A job of your own plugin can run only while a virtual machine runs: `job tape-copy 1h while booth@orb sh copy.sh`. While the machine is off each run ends well and does nothing.
- Two helpers for your own plugins, `machine` and `docker_machine`, say whether a virtual machine of this computer runs. They do not start it.

### Changed

- Loading Dock no longer starts a machine of OrbStack that is off. `plan`, `up` and `check` over all computers name it as `Passed over` and go on. For one that you name yourself they say `Not done`.
- When an `up` passed over a machine, each new conversation is told so once the machine runs again, and its agent catches up. What needs your yes still waits for it.
- `docker` on a Mac no longer asks the Docker of OrbStack while OrbStack is off. The plugin waits and says so.
- The script that links two T3 no longer starts a machine of OrbStack that is off. It says so and links nothing.
- `engine-room` sets up Engine Room 0.8.2. `lease` no longer waits for ever without a word in a folder below another Git repository or for a program that Git had started, and it says after a minute why a job is not handed in yet. `--now` gives up after five minutes.

### Fixed

- `check` now names a computer that is always on and does not answer. Before, a conversation could begin with that fault under the name of another computer.

## 0.0.35 (2026-12-30)

### Changed

- `caretaker` sets up Caretaker 0.6.0. A program on the same computer can ask its door for `/state`: whether the programs that you list still answer and, on a Mac, how long nobody has touched the computer and whether its screen is locked. Nothing is asked until you list something, as `"more": { "answers": [ … ] }` with a `door`. It never says which key was pressed or which program is open.
- `caretaker`: with a `door` and nobody in `for`, programs on the same computer may ask Caretaker now, and no port is opened to the network. Before, the plugin waited until somebody was named.

## 0.0.34 (2026-12-30)

### Before you upgrade

- `engine-room` no longer takes over a service or a command `lease` of another tool. `plan` names each service that starts Engine Room and that its installer did not write as `other`, says how to stop it by hand, and the plugin waits. An Engine Room that you put there with its own installer is still taken over. Where 0.0.27 to 0.0.33 has taken a service over, it goes on as it is.
- `front-desk` no longer takes over a Front Desk that another tool or you set up. `plan` names it as `other` and says how to stop it by hand, and the plugin waits and writes nothing there. Where 0.0.27 to 0.0.33 has taken one over, it goes on as it is.
- A `front-desk` that Loading Dock before 0.0.7 set up, and that no later one has renewed, still has its files in `~/.config/front-desk`, and the plugin waits. Type `loading-dock up` with 0.0.33 for that computer first, which moves them, and then take this version.
- `engine-room` asks for Engine Room 0.7.8 or newer. A card that names an older one waits, and `up` says what to write there. What stands goes on as it runs. Without a version on the card nothing has to be done.
- Where `engine-room` stands, the two services of Engine Room start again for a moment. Jobs go on. The computer that keeps the queue goes first.
- `engine-room`: the key of a renting service now lies in a file of its own that only your account can read. If you made copies of the state of the queue, delete them: the key is in them.

### Changed

- `caretaker` sets up Caretaker 0.5.9. On a day when it removes many things from the disk, its own program takes less of the processor.
- `engine-room` sets up Engine Room 0.8.1:
  - A command with other words each time, such as the tests of one file, now gets the cores and the memory that the last runs under its entry in `lease.json` needed.
  - `lease status` says when more programs want the processors of a computer than those can serve, and when little memory is free on one.
  - Several commands of which nobody knows how much memory they take no longer start at once into the same free gigabytes.
  - With `lease guard` on, a test run that starts a browser or a server for itself ends after its minute of processor time too.
  - `check` says of more things what is wrong in the words of Engine Room, with what to do.
  - On a Mac jobs step back behind your own programs, so a long one can take longer there.
  - A job on the graphics card counts with the cores that it uses.

## 0.0.33 (2026-12-30)

### Before you upgrade

- `concierge` no longer takes over a Concierge that another tool laid into `~/.oma/concierge/program`. `plan` names it as `other` and says how to stop it by hand, and the plugin waits. Where 0.0.29 to 0.0.32 has taken one over, it goes on as it is.

### Added

- For those who write plugins: the helpers that only the public plugins could use are there for every plugin now, and the skill `write-a-plugin` names them. New are `value_of`, `plain`, `made`, `as_made`, `says`, `short`, `stop`, `is_older`, `stays_on`, `in_time` and `yes_to`. Do not call a function of Loading Dock that begins with `_`: it may change with each version.
- One more word for `plugin.json`, which only public plugins could use before: with `"beside_card": true` the script reads what stands in `<computer>.md` beside the card.
- `git-guard` has a setting `own` for hosts of your own in a private network, such as `"own": ["attic"]`. A push there over ssh may carry the words of your list, home folders and private addresses. Keys are still refused.

## 0.0.32 (2026-12-30)

### Before you upgrade

- A setting of a public plugin with a value of the wrong kind, such as `"door": "x"` or `"effort": "hihg"`, now stops `plan` and `up` for that computer with one sentence, before anything runs. Before, only that plugin said so, during `up`, and the others went on. Mend the card where `plan` says so.

### Added

- `more` of `caretaker`, `engine-room` and `t3-code`, and `may` of `concierge`, can be written as an object: `"more": { "tell": { "jobs": false } }` in place of `["tell.jobs=false"]`. The list still works and means the same.
- A plugin can say with `"takes"` in its `plugin.json` what a setting takes: true or false, a number, a port, one of several words, or an object. It is optional.

## 0.0.31 (2026-12-30)

### Before you upgrade

- `engine-room`: going back to a version of Engine Room before 0.7.6 is safe only when `lease status` shows no job that runs or waits. The older version cannot read files that are still on their way back, and their job would never end.
- Where `engine-room` stands, the two services of Engine Room start again for a moment. Jobs go on. The computer that keeps the queue goes first.

### Added

- A plugin can start a program again and again with `job <name> <when> <words…>`, at a time of the day such as `06:00` or every `10m` or `2h`, on Linux and on a Mac. `check` says when it is not set to run or its last run failed. Where Caretaker stands, the job reports to it.
- The skill `write-a-plugin` shows two whole examples: a service of your own with a key and a port for named computers, and rules, hooks and MCP servers for Claude Code, Codex and Copilot. It also says what a client's computer gets to see of a plugin that crosses.
- `git-guard` says what the command in `before` is given and what its answer does, with an example.

### Changed

- `caretaker` sets up Caretaker 0.5.8. On a Mac a virtual machine that an agent's program starts counts to that agent's conversation. The guard no longer stops an agent's script from removing or moving the temporary folder that it made itself. `caretaker --disk` shows the last size it read when the computer is busy, instead of "not known".
- `engine-room` sets up Engine Room 0.7.7. A folder of many small files that a job on another computer brought back no longer takes minutes, once all computers of the queue have it, and a job on a rented computer no longer loses its files when that computer has just started. The files that jobs brought home now keep to 3 GB together, and the oldest go first.

### Fixed

- When two plugins of one computer lay the same file, link, command, service, field or skill with different content, `plan` names both and the thing, and the later one waits. Before, `plan` showed it as new for both, `up` said that Loading Dock had not written it, and a sign let the two replace each other in turn. Where the content is the same, `plan` only names it.
- `plan` no longer shows a line `* opens` for a setting that is off by default and stays off, when its plugin comes new. That was `door_names` of `caretaker` and `talks` of `front-desk`.

## 0.0.30 (2026-12-30)

### Before you upgrade

- A text on a card or in a set may no longer hold a control character, such as `\r` or `\u001b`. `plan` names the setting and stops for that computer. Take it out.
- A plugin of your own can no longer have a setting named `own_at`, because the helpers use that name. `plan` says so. Give it another name.

### Fixed

- `plan` could show the value of a setting with `"secret": true`, when the setting was named `part`. A setting may now have any other allowed name without changing what Loading Dock itself works with.
- `plan` could also show a secret when another setting before it ended with `\`, and when a file held the secret with its `"`, `\`, `'`, `&`, `<`, `%` or `$` written in the way of that file. If a `plan` has shown one of yours, make a new one.
- `\r`, `\b` and `\f` in a JSON file were read as the letters r, b and f.
- On a Mac, `plan` could stop at a letter written as two codes, such as `"\ud83d\ude00"`, and at a long text with letters such as é.

## 0.0.29 (2026-12-30)

### Before you upgrade

- `concierge`: where another tool laid Concierge into `~/.oma/concierge/program`, `plan` now offers to take it over, with a sign for its command and one for its service. Stop that tool from laying them first. Until you give the signs, that Concierge goes on as it is and the plugin waits.

### Added

- `concierge` takes over a Concierge that another tool laid into the same folder, while its browser runs. The program, the browsers and the sign-ins stay as they lie, and no browser is closed. `plan` names each service that would no longer find Concierge, and waits until it is mended. If the new `concierge serve` does not start, the old service comes back.

### Changed

- `concierge`: for a Concierge that you installed elsewhere, `plan`, `up` and `check` now say that `hosts` and `may` on the card do not hold for it, and that Loading Dock starts no `concierge serve`.
- `concierge`: when the plugin leaves the card while a browser runs, `plan` says that `up` closes it, and that a sign-in which lasts only as long as the browser is lost.
- `concierge`: a new version no longer deletes the Chromium of a browser that still runs.
- `records-room` sets up Records Room 0.2.1. `records check` no longer calls a computer broken because of long results that came in whole.

### Fixed

- `plan` said that other computers use a plugin from here when all that would go was a note about a program that you installed yourself.

## 0.0.28 (2026-12-30)

### Before you upgrade

- Where `engine-room` stands, the two services of Engine Room start again for a moment. Jobs go on. The computer that keeps the queue goes first.

### Changed

- `records-room` sets up Records Room 0.2.0. Where the computer of the archive counts new texts for the search by meaning itself, that takes one processor core at most, and on an ordinary day about half of one.
- `engine-room` sets up Engine Room 0.7.5. A computer no longer stands empty for a job with `--alone` that could not begin there, because work outside the queue left it too few cores, while other jobs waited.

### Fixed

- `records-room`: after an install that stopped with the new build already in place, `up` and `check` named an installer in a folder that was gone.
- `records-room`: when a new Records Room did not start, nothing said that each further `up` stops the archive and tries it again unless the card names the commit that runs.
- `engine-room`: an Engine Room that Loading Dock had installed could not go back to an older version of the card while the plugin was not finished.

## 0.0.27 (2026-12-30)

### Before you upgrade

- `records-room`: the first `up` on the computer that keeps a large archive takes some minutes longer, once, because Records Room reads the archive through. Let it come to its end.
- Where `engine-room` stands, the two services of Engine Room start again for a moment. Jobs go on. The computer that keeps the queue goes first.

### Changed

- `records-room` sets up Records Room 0.1.1. The last line of `records check` names its commit, and a Records Room that names its commit needs no `stood` on the card.
- `records-room`: when Records Room is in place but does not work, `up` says so and what mends it, and does not install it again.
- `records-room`: you can go back to the Records Room before the last update with its own `--back`. While the card still names the newer one, `up` puts that one in place again only after `plan` has shown it.
- `engine-room` sets up Engine Room 0.7.3. `lease status` now shows the title of every job on the computer where it was typed. A job that names `docker` waits up to about ten seconds for Docker, and then goes back into the queue instead of ending red.

## 0.0.26 (2026-12-30)

### Before you upgrade

- Caretaker starts again once with this `up`.
- Lawcheck 0.2.0 stops on the keys that 0.3.0 adds: `data` at the top of the law, `reviewer` on a rule and `reviewers` in `.lawcheck/config.yaml`. Update Lawcheck on each computer and in CI before you write one of them.
- In a repository with pnpm, `lawcheck check` can now stop a change that passed with 0.2.0. Run it once on your repository after the upgrade.

### Changed

- `lawcheck` sets up Lawcheck 0.3.0. It adds `lawcheck guard` for a git hook or a CI job, several reviewer models under names, and a setup for a project with no code yet.
- `caretaker` sets up Caretaker 0.5.6. `caretaker jobs --json` gives a program every job, or one by name, and Caretaker no longer stops with an error when `systemctl`, `launchctl` or Docker gives an empty or half answer.

### Fixed

- `t3-code`: a service of T3 that waits could lack variables of `~/.config/environment.d` that were laid before it took over, and nobody said so.
- `t3-code`: a value that T3 itself keeps with `~/`, written the same way under `more`, showed as a change and could not be written.
- `t3-code`: with `route`, a child thread that named this computer itself did not go to `claudeWorker`.

## 0.0.25 (2026-12-30)

### Before you upgrade

- Where `concierge` stands, `concierge serve` starts again once with this `up`. Browsers and their sign-ins stay. A command that another computer runs through it ends and has to be asked again.
- An entry of a list on a card or in a set that stands in `{ }` or `[ ]`, or is empty, stops `plan` and `up` now. So does an empty text in place of a list. Before, it was passed over and nobody told you. Write each entry as one text, with a `\` before each `"` inside it, and `[]` for an empty list.
- A key with a dot in it, a key that stands twice, and a setting of an unknown name with a blank in it stop `plan` and `up` now, on a card and in a set. Before, some of them were passed over and nobody told you.
- A JSON file in which `up` sets a field, such as the settings of an agent program, counts as unreadable when that field, or one around it, stands there twice. `up` also takes no field out while another one beside it stands there twice. Take one of them out.

### Added

- **`t3-code`** takes further settings of T3 under `more`, each as `<field>=<value in JSON>`. `~/` at the beginning of a text becomes the home of each computer. T3 judges its settings first, and nothing is written that it would reject or cannot judge. `plan` names each field, and shows its value only when that is a number, true or false.
- With `route_to` in `t3-code`, a child thread for another computer goes to `claudeWorker` there. In it you name those of your `links` that have the profile.
- Your agent makes or renews a link between T3 on two computers with one line, and the code for it is never shown. `check` prints that line when a link is missing, or when nobody has used it for about three weeks and it soon ends. Your agent still asks you before a new link.
- With `service` in `t3-code`, T3 comes up as a service also on a computer where the T3 app of another one starts it today.
- `concierge` has a setting `may`. It says for a computer in `hosts` which sites it may open in your browser, and which scripts it may run with which arguments. You are asked before each change of it. Without a `may` a computer may ask what it could before. A `may` that cannot be read keeps its computer out. For a Concierge that you installed yourself, `may` is not applied, and you are told so.

### Changed

- `whycheck` sets up Whycheck 0.2.1. `whycheck accept` takes `--shown 2,5,7`, the numbers of the stories you saw, and `--except` now stops with exit 2 and writes nothing when you give it a word, an empty value or a number of no waiting story. Remove them from your scripts.
- A new `claudeWorker` has the same home, sign-in, environment and hidden models as `claudeAgent`. When you change `claudeAgent` later, `plan` and `check` say so, and `claudeWorker` follows once you say yes. What you set in `claudeWorker` yourself stays. A secret variable you type into both, and `check` tells you when one is missing.
- `concierge` sets up Concierge 0.5.0. `concierge check` works from your other computers now. Before, it always failed there.

### Fixed

- A change of `claudeWorker` ended the child threads that ran in it, and no plan said so. `plan` now says it, and without that `up` waits.
- When `worker` was taken off a card, T3 could briefly reject its settings and run on its defaults. They now change in one step.
- What T3 saved while `up` wrote into the same file could be lost. `up` now reads the file again.
- A password or key inside a quoted text on a card is now found, also in a variable such as `OPENAI_KEY`, and nothing is sent to a computer.
- In auto mode Claude Code could refuse a child thread that the hook of `route` had changed. The hook now leaves the call alone there.
- On a Mac, `check` asked an old `t3` command when one was left on the `PATH`. It now asks the one that the app keeps.
- After an `up` that did not come to its end, a setting could open again to what it was before without being shown to you.

## 0.0.24 (2026-12-29)

### Before you upgrade

- Commit the repository of your computers before `up`, and push it when it has a host. `up` now does nothing on a computer while something that it reads for it is not committed. `plan` says what. A file that git ignores in the folder of a plugin counts too, because it is sent all the same, and so does what a link leads to. A set or a card behind a link that leads out of the repository has to move into it.
- Do you work with two copies of that repository, clones or worktrees? Type `git pull` in each before `plan`. From the first `up` on, a computer refuses a copy that lacks the commit it was last set up from. That first `up` still passes from any copy, so type it in the newest one.
- Renew Loading Dock on every computer from which you type `up`. An older one does not look at that commit.
- A plan now counts only for the copy it was typed in. Type `plan` once more after the upgrade.

### Added

- `plan` names the other computers that use a Front Desk, Mail Room or Concierge that goes.

### Changed

- `records-room` sets up a later commit of Records Room.
- What goes stands first in `plan`, for each computer.

### Fixed

- An `up` from an older copy of the repository took off what a newer copy had just set up. It is refused now, and says what to do.
- An `up` typed in a worktree made that worktree the copy that every later `loading-dock` used from other folders, even when it was old or soon deleted. Now the first copy stays, and for a worktree its main copy counts.
- A plan that one agent had seen let the `up` of another agent through, from another copy of the repository.
- Two `up` that began on one computer in the same moment could both go on. Now only one does, also when they find what a cut `up` has left.
- After a restart, or when the power went, `up` could say for ever that another one is still at work. Now it looks whether that is so, and when it stops it names the process and the file that says so.
- `records-room` went from the computer that keeps the archive when its card no longer named it. Now it stays and goes on, and names the line with which you end it yourself. That holds from the first `up` with this version, also where an older one set it up.
- `git-guard` refused every git command when the command in `before` was not there yet, for example because another plugin was to bring it in the same `up`. Now `up` leaves that setting out, says what is missing, and the next `up` takes it once the file is there. What needs `git-guard` no longer waits for that.
- `git-guard` went on asking a command that an `up` had taken away, and then refused every git command. Now `up` lets go of a command in `before` that is gone. While git runs without your command, `up` and `check` say so.
- `up` deleted a card of an area that another tool had laid into `~/.oma/areas`, when it had the field `here`. Now only the cards that Loading Dock wrote itself go.
- A plugin that left the card and cannot go yet, such as `engine-room` while a job runs, no longer reads as broken once this version has set it up: `up` says that it waits and why, `check` goes on saying so, the reason names `plan` before `up`, and what "still there" lists names each field, once.
- `lawcheck` and `whycheck`: a newer version that you install with npm is now the one that agents run, an `up` over ssh leaves your links alone, a cut renewal mends itself, and `global`, `before` and `min-release-age` in your npm settings no longer stop the install.

## 0.0.23 (2026-12-29)

### Added

- `lawcheck` sets up Lawcheck 0.2.0, the command and its agent plugin. One that you installed with npm is renewed, unless it is newer.
- `whycheck` sets up Whycheck 0.2.0, the command and its agent plugin. One that you installed with npm is renewed, unless it is newer.

### Fixed

- `records-room` sets up a later commit of Records Room. In the earlier one, questions were slow and the copy made each night could be cut off.

## 0.0.22 (2026-12-29)

### Before you upgrade

- Where `engine-room` stands, the two services of Engine Room start again for a moment. Jobs go on. The computer that keeps the queue goes first.
- In Codex, trust the hooks of Engine Room once more with `/hooks`.

### Changed

- `engine-room` sets up Engine Room 0.7.1. On a Mac, an agent in Claude Code or GitHub Copilot CLI now hears that `lease guard` has ended its command, why, and what to type in its place.

## 0.0.21 (2026-12-29)

### Before you upgrade

- Caretaker and Stenographer start again once with this `up`. Stenographer is not renewed while it records a meeting.

### Added

- **`engine-room`** sets up [Engine Room](https://github.com/krzysztofdudek/EngineRoom): heavy commands of your agents take turns, on one computer or on several that share a queue. One that stands already is taken over with its queue, keys and open jobs. Nobody has tried it on a real queue yet.

### Changed

- `caretaker` sets up Caretaker 0.5.4. A pause can now stop any job of the queue, whatever runs in it, not only one with a test runner or a compiler. The limit for Caretaker's own program is now 4 % of a processor core, not 2 %, because a healthy one takes up to 2.6 % on a busy computer.

### Fixed

- **`stenographer`** sets up Stenographer 0.1.1. A transcription no longer takes more and more memory. It took at most 5.5 GB for 30 minutes of speech.

## 0.0.20 (2026-12-29)

### Before you upgrade

- Front Desk, Concierge and Caretaker start again once with this `up`. The page of Front Desk is away for a moment then.

### Added

- **`records-room`** sets up Records Room, an archive of what you and your agents said at work, and gives its plugin to Claude Code, Codex and Copilot. One computer with Linux keeps the archive when its card says `"store": "true"`. All others bring to it and ask it. Nobody has tried it on a real archive yet.
- A Records Room that you installed yourself is not replaced before you say which commit it is. An older build never replaces a newer one.
- For whoever writes a plugin: on Linux, `unit <name> <file>` runs a service from a systemd user unit file of your own, and `off` takes it away like one of `service`.

### Fixed

- Taking over a Front Desk put away its command `~/.local/bin/front-desk`, so conversations of agents that were open then no longer found `front-desk`. A link to the new command now takes its place, until the plugin goes.
- The page of Front Desk, `concierge serve`, other services and commands such as `front-desk` did not start when their program was only in your own `PATH`, such as a Node from nvm. They now name it by its whole path and keep that path while the program is there. `up` searches again after it has moved, or after a service that uses it stopped right after its start. A program that nobody finds is named. For a plugin of your own, `plan` says this only when the plugin `looks`.
- **`concierge`** sets up Concierge 0.4.2. On a Mac, each browser of Concierge put two icons into the menu bar, also without a window. They stay until that browser starts anew.
- **`caretaker`** sets up Caretaker 0.5.3. On a Linux computer with some hundreds of programs it took more than the 2 % of a processor core that it promises to stay under. It now takes about half as much.

## 0.0.19 (2026-12-29)

### Before you upgrade

- For whoever writes a plugin: `$PROGRAM` is no git repository any more. A script of yours that calls `git` in it has to use `at_commit` instead.
- Front Desk, Concierge and Mail Room start again once with this `up`. A sign-in that Mail Room has open then has to be started again.

### Changed

- Plugins from git come without their history, and `plan`, `takes` and `up` fetch a version once. What an earlier version left shrinks at the next `up`, in Codex's folder too.

### Fixed

- When a Claude Code plugin is also installed for single projects, `plan` names them and says what you can do.
- A Front Desk that stands already could not be taken over on a computer whose card names no `works_for`. Its area now stays as Front Desk knows it.
- What waits for a program that does not answer goes away together with it, and no longer stays behind for up to 20 seconds.

## 0.0.18 (2026-12-29)

### Before you upgrade

- `front-desk reply <number> "..."` now needs `--waits` or `--settled`. Without one it sends nothing. A script that calls it has to say which.
- A computer of another area on whose card `talks` is `"true"` shows its agents on the page of Front Desk after this. Take the word out first if you do not want that.
- Front Desk goes back one version only, from 0.1.20 to 0.1.19. To go back to Loading Dock 0.0.17, name a commit of Front Desk 0.1.19 as `version` first.

### Added

- A Front Desk that another tool set up is taken over with its key, questions and answers. `plan` names what differs, and its service and command are replaced only after a yes. One that is newer than the card's is never replaced by an older one.
- **`front-desk`** has a new setting `stood`: the version that ran there last, when `plan` cannot find it out.

### Changed

- `front-desk` sets up Front Desk 0.1.20. Type `up` for the computer of the desk first, then for the others. It now calls your devices at any hour, so use the night mode of your phone.
- `caretaker` sets up Caretaker 0.5.2.

### Fixed

- `plan` no longer stops at `t3-code` with "script calls rm by itself" when T3's service is there already.
- Loading Dock uses the system's own `rm`, `mv` and the like, also when a command of yours with that name comes first.
- `plan` writes nothing outside its own temporary folder. A Caretaker installed by hand is taken over again. Since 0.0.16, `plan` could call its settings different or say that they could not be written.
- The setting `more` of Caretaker says which settings it cannot hold, and which setting to use instead.
- `plan` says when an agent program already has a plugin from another marketplace, and offers to replace it or says how to take it out. Before, it said "unknown" and `up` waited for ever.
- Loading Dock no longer offers to replace your Node, or another program, with an older one.
- `up` no longer prints "Terminated: 15" lines on a Mac.
- Taking Concierge off also takes its plugin out of Claude Code, Codex and Copilot. What an earlier version left there no longer blocks a new install.
- `check` now says what is wrong with Front Desk where it used to call it too old.
- Caretaker and Mail Room move to the Node of Loading Dock once it is there, and `plan` says that they start again. Before, they kept an older one until their next version.
- With `before` of `git-guard` set to a path that begins with `~/`, every git command failed in a program that has a home folder of its own or none.
- On a Mac, a Codex that does not answer no longer holds up each question to it for 20 seconds.

## 0.0.17 (2026-12-29)

### Before you upgrade

- `house-rules` sets up House Rules 0.1.1. A Workspace you already have does not take rules of a project until it gets the new pattern. Your agent tells you that there is a newer one, and changes it only after your yes.

### Changed

- `house-rules` sets up House Rules 0.1.1. You can give one project rules of its own, for everybody, for the lead or for the workers, each with an end if you like.
- `caretaker` sets up Caretaker 0.5.0. It brings a guard for agents, off until you type `caretaker guard on`. Taking `caretaker` off takes that yes back, and names each start file from which you have to take the guard's 3 lines yourself.
- `concierge` sets up Concierge 0.4.1.

## 0.0.16 (2026-12-29)

### Added

- A plugin of your own can lay a symbolic link with `link <target> <where>`. It never writes over what is yours without your yes, and taking the plugin off removes only the link.
- **`git-guard`** has a setting `before`: a command of your own that is asked before each git command of an agent, and can refuse it. If that command is missing, no git command of an agent runs, and the message names what is missing.

### Changed

- `caretaker` sets up Caretaker 0.4.1.

### Fixed

- A file of yours named like one that Loading Dock writes, with `.new` at its end, was overwritten or deleted, and if it was a link, the file it led to was overwritten.
- What a second yes replaced was deleted when the plugin went. It is now laid into `~/.oma/<plugin>/data/before/`, and `up` says where.
- A skill folder that a yes replaced could come back empty.
- When you had moved a folder and put a link in its place, taking a plugin off could delete its files in the moved folder.
- A login shell that an agent starts, with bash or zsh, finds the commands in `~/.oma/bin` first, also when your own files or a Mac put other folders in front. Conversations that already run get this after a restart.

## 0.0.15 (2026-12-29)

### Before you upgrade

- Codex and Copilot get the desktop tools at the next `up`. If you do not want that, set `"agents": ["claude-code"]` under `agent-desktops`.
- A Stenographer that you built yourself or changed now makes its plugin wait. It goes on running. To keep it, take `stenographer` off the card.

### Added

- **`agent-desktops`** gives Codex and Copilot a desktop too, as far as `agents` lets them. In Codex each helper gets one of its own. Nobody has tried it with a real Copilot yet.
- A Stenographer that you installed by hand in its usual folder is taken over where it stands. Your meetings, voices and settings stay, and it records calls by itself only if it did before. An older release is renewed, but not while a meeting is being recorded.
- A Stenographer that was built from a working copy, was changed, or is newer than the card asks for stays as it is. `loading-dock plan` says why.
- **`git-guard`** stops a private key in the form of a JWK. In `words`, `=word` is the word only as it stands, and `word*` every word that begins with it. Capital and small letters now count as the same in Latin, Greek and Cyrillic writing.
- With `ai_signature` false, **`git-guard`** also refuses a push when a commit that no remote has is signed by an AI or a `[bot]`, also after a merge or a rebase. What others have committed is not looked at. The line `signature | owner/name | why` in `allow` lets a repository through.
- **`loading-dock plan`** marks a Node, uv, gh, yq, pnpm, bun or markitdown that you installed yourself. If you say yes to it, agents use the one of Loading Dock instead, which is renewed with your card. Yours stays where it is. What your system's packages or Homebrew brought is not marked.
- The skill `look-after` says how Claude Code, Codex, Copilot and T3 are renewed.

### Changed

- `caretaker` sets up Caretaker 0.4.0. You, or the conversation that you named for it, also hear when an agent stands still, such as at a limit that is used up. `"more": ["tell.agents=false"]` turns this off.
- `front-desk` sets up Front Desk 0.1.17.

### Fixed

- Out of the private network, the page of the desktops stays open to the devices named before, and closes when other names are on the card.
- `plan` names something that you changed by hand once, not twice.
- A setting whose file cannot be read during `up`, such as one of Codex, stays on Loading Dock's list.

## 0.0.14 (2026-12-29)

### Before you upgrade

- **`concierge`** needs Concierge 0.3.0 or newer. If your set names a `version` of its own, take it out or name a newer commit.

### Added

- **`stenographer`** sets up [Stenographer](https://github.com/krzysztofdudek/Stenographer), which records your meetings on the Mac where you hold them and writes down who said what. Name it on the card of that Mac. The others in a talk have to be told that it is recorded. Nobody has tried it through Loading Dock on a real Mac yet.
- **`concierge`:** scripts that you name under `schedules` in its `config.json` run by themselves on the computer where you sit. `check` tells when one has an open fault.
- **`front-desk`** sets up Front Desk 0.1.16 and has the new setting `talks`. With `"true"` its page talks with the agents of that computer: whoever reaches the page can then give them orders and read their answers. It is off until you set it.

### Changed

- **`concierge serve`** keeps running on the computer where you sit, also when `hosts` names nobody.
- `caretaker` sets up Caretaker 0.3.0. It pauses nothing and sets no limit unless you say so in `more`. While memory is short, it asks the queue `lease`, where you use it, to start no new job.

## 0.0.13 (2026-12-28)

### Before you upgrade

- **`concierge`** needs Concierge 0.2.1 or newer on every computer that has it. If your set names a `version` of its own, change it.
- After the update **Caretaker** also tells you, or the conversation that you named for it, about jobs that fail or stop by themselves, also about ones that failed before. `"more": ["tell.jobs=false"]` under `caretaker` turns this off.

### Added

- **`concierge`** can go on your other computers too. Their agents use the signed-in browser of the computer where you sit, to read. You name who may, and which profiles, in the new setting `hosts`, such as `Attic=attic: garden`. `plan` marks it with a `*` and asks first. Nobody has tried it on a Mac yet.
- **Caretaker 0.2.1:** it tells you when a job that runs by itself fails or stops, and lists what could go from your disk. It removes nothing until you say yes. The new setting `tidy_copies_in` names the folders of your working copies, and `more` takes any other setting of Caretaker.
- For whoever writes a plugin: `"opens": true` at a setting that decides who may get in. `plan` shows its value and each change of it with a `*`. The new function `withdraw` in a script takes away what the card no longer allows, before all else.

### Changed

- On a phone held upright, a desktop of `agent-desktops` is large enough to read, and you move it with a finger. To type there, open the bar at the left edge and tap the keyboard. Nobody has tried typing on an iPhone yet.

### Fixed

- `plan` marks each change of who may get in with a `*`, and `up` waits until a plan has shown it. Before, a computer that was added later to `for` of `agent-desktops` or `caretaker` came in without a question. Each such line now also names its plugin.
- Whoever you take out of a list of who may get in loses access first, also when the rest of `up` fails or something the plugin needs is broken. This holds for `agent-desktops`, `caretaker`, `front-desk` and `mail-room`.
- When a plugin cannot be taken off, what it needs stays too. Before, `node` could go and leave a program that did not start again.
- `check` shows everything that is wrong with `caretaker`, not only the first thing.
- `caretaker` cannot be taken off while a job of yours runs through it, because the job would stop without a word. `up` names the job and leaves everything as it is.
- The address bar no longer shows the password of a desktop. It keeps the short link.

## 0.0.12 (2026-12-28)

### Changed

- The link to a desktop of `agent-desktops` is short and holds no password. One form is for watching, and one, which ends in `/hands`, is for signing in or clicking there yourself. An agent can send both through Front Desk.
- `front-desk` sets up Front Desk 0.1.12.

## 0.0.11 (2026-12-28)

### Before you upgrade

- For whoever writes a plugin: `agents` is now a setting of every plugin. If yours has a setting of that name, give it another one first, or `plan` stops for that computer.

### Added

- Every plugin takes `agents`, a list of the agent programs that get it, such as `["claude-code", "codex"]`. Without it all of the computer's agent programs get the plugin, as before. What a program got earlier and is no longer on the list goes at the next `up`.

### Changed

- `caretaker` sets up Caretaker 0.1.3. With `agents` on the card it writes only to the agent programs that you name.
- `front-desk` sets up Front Desk 0.1.11. A card that names its own `version` needs a commit of 0.1.11 or newer. With an older one `up` waits and says so.

## 0.0.10 (2026-12-28)

### Changed

- The desktops of `agent-desktops` need no password that you type. The devices that you name in `for` open the link and see the desktop.

## 0.0.9 (2026-12-28)

### Before you upgrade

- `caretaker` opens its door only to the computers that you name in the new setting `for`, such as `["Desk"]`. Without it the door closes until you write them down.

### Added

- You can say yes to one single difference. `loading-dock plan` puts a sign behind each thing that is different, and `loading-dock up <computer> <signs>` lets the new one stand for exactly those. What stood there before is kept, and comes back when the plugin goes. Where it cannot come back, `plan` says so before.
- The key of a setting may hold a dot, for whoever writes a plugin: `fields <file> 'models."x-5.6".effort' '"high"'`.
- A Caretaker or Mail Room that you installed with its own `install/up` is taken over where it stands. It goes on running, and its settings and data stay.

### Changed

- Where such an install holds an earlier version than your repository names, `loading-dock plan` says that it is renewed, and that its service starts again.

### Fixed

- `t3-code` would have started a second T3 server beside one that the T3 app of another computer had started over ssh. Now it leaves that server alone and adds no service.
- `t3-code` called notifications on your phone a tunnel, and told you to type a line that ends them. Now it speaks only of a real tunnel.
- When nobody could look at a plugin, `loading-dock up` could take off something that it had taken over before, without your yes. Now it keeps it and says so.
- On a full disk, `loading-dock up` could leave half of a settings file or a shell file of yours. Now it replaces a file only when the new one is written whole.
- When a new version of an agent plugin came, or one was taken over, a conversation of Codex or Copilot that was running lost the plugin's old folder. Now it finds it for at least 7 days.
- When Tailscale gave no answer, a port that had to be closed stayed open, and `loading-dock up` counted it as closed.

## 0.0.8 (2026-12-28)

### Added

- **`concierge`:** sets up Concierge on the computer where you sit: a signed-in browser for agents, for pages that have no API. You sign in yourself. Taken off, your sign-ins stay until you delete them. Nobody has tried it on a Mac yet.
- `loading-dock plan` now also looks at services, ports and the agent plugins of Claude Code, Codex and Copilot. What is the same is taken over, and a running service is not started again for it. `loading-dock takes` lists them too. All plugins of the public list can be looked at.

### Changed

- `loading-dock plan` needs the network and takes longer, because it fetches what a plugin would bring into a throwaway folder.

### Fixed

- When Tailscale did not let your user open a port, `check` told you to type `loading-dock up` again, which could not help. Now it gives you the line with `sudo` that does.
- `agent-desktops` went to Codex and Copilot too, where it does not work yet. Now only Claude Code gets it.
- A setting that Loading Dock had taken over went without your yes when its plugin no longer named it. Now `loading-dock plan` shows it with a `*`.
- `loading-dock up` said that it had put a setting back when it had removed it.

## 0.0.7 (2026-12-28)

### Before you upgrade

- `front-desk` brings Front Desk 0.1.10, which has no login. Whoever is in your private network can open its page and answer in your name, but for the devices that you name in the new setting `no_page_for`, such as `["Booth"]`. The page closes until you write them down, or `[]` when every device may see it. Your questions, answers and the keys of your computers stay. Type `loading-dock up` for the other computers first and for the computer of the desk last.
- A file, command, skill or setting that stood on a computer before and is the same as what a plugin brings goes with the plugin from now on, when you take the plugin off. `loading-dock plan` names it before, and it goes only after your yes. A program that you installed yourself stays.

### Added

- `loading-dock plan` looks at the computer itself. It says of each file, command, skill and setting whether it is there already and the same, is different, or comes new. A plugin that finds everything the same takes it over and changes nothing. What is different stays, and its plugin waits. For services, ports, agent plugins and programs `plan` says `unknown` so far.
- `loading-dock takes <computer>` lists what a plugin would take over, for another tool that has laid it until now.

### Changed

- `agent-desktops` stands before you have typed its password. No desktop opens until then, and afterwards no second `loading-dock up` is needed.

### Fixed

- `~/.oma/bin/front-desk` did not find Node when you typed it with its whole path in your own terminal.

## 0.0.6 (2026-12-28)

### Before you upgrade

- A set no longer brings a plugin that changes the system: `tailscale`, `docker`, `awake`, `orbstack-machine`, `agent-desktops`, `watched-files`. `loading-dock plan` shows those that a set brought as going. To keep one, write its name on the card of the computer, such as `"tailscale": {}`. Tailscale and Docker themselves stay installed either way.
- `agent-desktops` opens its page only to the devices that you name in the new setting `for`, such as `["Desk", "Phone"]`. Without it the page closes until you write them down.

### Added

- **`caretaker`:** sees which conversation takes too much of a computer, and tells its agent to end what it no longer needs. You hear of it when that does not help.
- **`mail-room`:** the pages and sign-ins that agents open on other computers come up where you sit, and files go both ways. Loading Dock has not set it up between two real computers yet.

### Changed

- The limit of watched files is no part of `tools` any more. The plugin `watched-files` gives the line for it.

### Fixed

- Every computer in your private network could open the page of the desktops, and only the password stood before them.

## 0.0.5 (2026-12-28)

### Added

- **`agent-desktops`:** gives each agent a desktop of its own in a separate Linux machine of OrbStack. The agent opens programs there and clicks. You open its link in your browser, type one password, watch, take over the mouse and sign in where the agent needs it. The link answers only in your private network. A desktop goes 30 minutes after its conversation, or after 2 hours without use, later while you look at it and earlier when more than three wait, and its sign-ins go with it. Other agents on that computer can use a sign-in while the desktop is open. So far for Claude Code. The programs come from [t3os](https://github.com/pingdotgg/t3os) by T3 Tools Inc.
- **`grok`:** sets up Grok Build, formerly Cursor, the agent program of xAI, with your model, how hard it thinks, whether it asks for permission, and whether it keeps a memory. It takes the skills of your plugins. What a plugin such as House Rules says at the start of a conversation does not reach it. Nobody has tried it signed in.

### Fixed

- `check` went on giving the reason why the last `up` had stopped, also when that was settled. Now it asks the plugin again.

## 0.0.4 (2026-12-28)

### Added

- **`antigravity`:** sets up Antigravity CLI, the agent program of Google, with your model and whether it asks for permission. It takes the skills of your plugins. What a plugin such as House Rules says at the start of a conversation does not reach it. Nobody has tried it signed in.

### Fixed

- `orbstack-machine` left the way to your Mac open on a machine that was made without `--isolate-network`. From there, programs on your Mac could be reached at `host.orb.internal`, also those that listen on `localhost` alone, and so could devices in your home network. Now all of that is refused, but for what you write into the new setting `open`. The machine reaches the internet by IPv4 only. A machine made with the command that the plugin gives was closed towards the Mac before. Type the line with `sudo` again that `loading-dock check` gives you.
- The PATH in `~/.copilot/settings.json` lacked folders of the system, such as `/usr/local/bin`.

## 0.0.3 (2026-12-28)

### Before you upgrade

- Loading Dock now gives Copilot the whole PATH in `~/.copilot/settings.json`, as your shell has it when you type `loading-dock up`. After you add a folder to your PATH, type `up` again.

### Added

- **`orbstack-machine`:** makes a separate Linux machine in OrbStack ready for agents. Temporary files lie on its disk, security updates come by themselves, and the way through the Mac into your private network is closed, until somebody with `sudo` opens it again. Agents there are told what kind of computer they are on. Parts of it come from [t3os](https://github.com/pingdotgg/t3os) by T3 Tools Inc.
- `loading-dock plan` says when another version of Loading Dock set up the computer before.

### Changed

- `loading-dock plan` names what makes agents find the commands in `~/.oma/bin`: the settings of Claude Code, Copilot and Codex, and the block in `~/.bashrc` or `~/.zshenv`.
- `tailscale` no longer asks for a yes on a computer that is in the private network already.

### Fixed

- Codex put `~/.local/bin` before `~/.oma/bin` in some of its shells.
- Copilot did not look into `~/.oma/bin` first.
- `check` went on saying that a command over ssh does not look into `~/.oma/bin` first when your own `.bashrc` puts another folder before it.
- `loading-dock up` on a Mac printed a warning of `tar` for each file it sent to a Linux computer.
- When everything was taken off, an empty table stayed in the config of Codex and empty folders in `~/.oma`.

## 0.0.2 (2026-12-28)

### Before you upgrade

- Commands that Loading Dock makes, such as `front-desk`, move from `~/.local/bin` to `~/.oma/bin`. Agents look there first. Your own terminal looks there last, once `loading-dock up` has run. A script of yours that names the old path needs the new one.
- `loading-dock up` writes a marked block into the file that your shell reads, such as `.zshrc` or `.bashrc`, and `~/.oma/bin` into the settings of Claude Code, Codex and Copilot. `"terminal": false` on the card of a computer leaves your own terminal as it is.

### Added

- **`claude-code`, `codex`, `copilot`:** you can set the model, how hard it thinks, how long a conversation may grow, whether it asks for permission, and whether it keeps a memory of its own.
- **`t3-code`:** a second Claude profile for child threads. `check` also says when a link between two of your computers is missing or about to end, and when notifications on your phone are off.
- **`tools`, `documents`, `docker`:** the command-line tools that agents look for, PDF and Office files as text, and a check that Docker works for you.
- **`git-guard`:** stops an agent that is about to push a key, a private address, a home folder or a word of your list to a public repository. If you want, it also refuses commits that an AI has signed.
- **`address <name>`,** from `tailscale`, prints where a service in your private network answers now.
- **`awake`:** a computer on its charger does not go to sleep. For a closed Mac laptop it brings a program that you switch on yourself with one line. Nobody has tried that program on a real laptop yet.
- `tailscale` warns 30 days before the key of a computer ends.
- `archive`, for plugins you write yourself, also unpacks a `.zip`.

### Changed

- Codex trusts the hooks of a plugin that Loading Dock gave it. You no longer type `/hooks` for House Rules.
- When the card of a computer names no area, Loading Dock leaves the cards in `~/.config/areas` alone.

### Fixed

- `check` said that a plugin's port 443 was closed while it was open.

### For the agent that updates

- **Why:** the commands change their folder, and conversations that run already still look into the old one.
- **Do:** `loading-dock plan`, tell the person about the lines for their terminal, and after their yes `loading-dock up`.
- **Only when:** Loading Dock 0.0.1 has set up a computer.
- **Restarts:** the services of Loading Dock on that computer, such as Front Desk. Begin new conversations of the agent programs afterwards.
- **Check:** `loading-dock check`, and in a new conversation `command -v <a command of a plugin>` prints a path in `~/.oma/bin`.
