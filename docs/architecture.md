# Loading Dock: architecture

(not built yet)

This page is for whoever builds Loading Dock. [The design](<design.md>) says what a person sees, [How to write a manifest](<how to write a manifest.md>) what a manifest looks like, and this page how the program makes both come true. The rules in `.lawcheck/` keep it so.

The computers are invented. Desk, a laptop, and Attic, which is always on, hold Marta's map. Loft is another one of hers that does not. Booth works for her client.

## 1. What runs where

```
              the map, branch main                      Manifests/, at the commit
              status/Desk, status/Attic                 that the map names
                 ^            ^                                |
                 |            |                    read by every computer
               Desk         Attic
                 |            |     both write the parts of the others
                 v            v
        small repository "Own work"          small repository "Tallow Street Radio"
          main: the part of Loft               main: the part of Booth
          status/Loft: its look                status/Booth: its look, words and numbers only
                 ^                                          ^
                 |                                          |
               Loft                                       Booth
```

Computers only knock at each other's doors. Everything else passes through git.

| Piece | What it is | How long it lives |
|---|---|---|
| the command `loading-dock` | the person's or an agent's line | for one line |
| the round | the same program, started by a timer five minutes after its last end, and at the start of the computer | until it has done what there is to do |
| the start script | twenty lines of shell that start the version in place (part 9) | a moment |

All of it runs under the person's account. Nothing has administrator's rights, listens at a port or runs all the time.

**What a computer needs:** Linux with systemd and glibc 2.28, or macOS 13.5; `sh`, `curl`, `tar`; and git, which the first step brings. The program is TypeScript on Node 24, which comes in its archive. No package of anybody else is in it.

## 2. The parts of the program

Each part may use the ones above it and none below (`parts-apart`).

| Part | What it knows |
|---|---|
| `map` | reads the map and the cards, looks for keys, saves, writes the small repositories, answers "may this computer have this?" |
| `manifests` | reads the manifest of a version and fills in the values |
| `operations` | the eight operations. Each looks, does and undoes. |
| `checks` | works, broken, waits; the steps; the looks of the others; the knock |
| `rules` | puts the three parts of the rules together and lays them, with the cards |
| `work` | the plan, the order, the record, the way back |
| `tidying` | what may go and what never goes, and deleting for good |
| `watch` | which trouble is told, to whom, once |

The path of a file says its type, and `.lawcheck/law.yaml` says what each type may use.

| Path | Type | What it is |
|---|---|---|
| `src/shared/words/` | `plain-word` | A value that says nothing of anybody's work: a verdict, a count, a moment, a version. |
| `src/<part>/domain/` | `domain` | What the part knows and decides. It reaches nothing. |
| `src/<part>/ports/<port>.ts` | `port` | One thing the part needs from outside, as a type. Beside `Shelf` stands `ShelfLook`, which only reads. |
| `src/<part>/looks/` | `look` | Answers a question and changes nothing. It gets only reading halves. |
| `src/<part>/acts/` | `act` | Changes one thing and returns what came of it, or a refusal. |
| `src/<part>/pages/` | `page` | Makes the printed lines out of a result. |
| `src/<part>/shows.ts`, `offers.ts` | `shows`, `offers` | What other parts may know of this one, and have it do. |
| `src/<part>/adapters/<port>/` | `adapter` | The real side of a port, a file for each system where they differ. |
| `src/<part>/adapters/{clock,chance}/` | `adapter-of-time-and-chance` | The only code that asks for the time or a random number. |
| `src/checks/client-look.ts` | `client-look` | What a client's computer gives out. It has no room for a text. |
| `src/careful/` | `careful` | The one way to start a program and to change a file. |
| `src/app.ts` | `composition` | Puts the program of one computer together from its ports. |
| `src/doors/` | `door` | How a typed line comes in and what goes back. |
| `src/main.ts` | `program` | The command. It hands in the real adapters. |
| `install/install` | `installer` | The script of the first line. |
| `install/start`, `install/{linux,macos}/` | `start-file` | The start script, and what tells the system to run a round. |
| `new-map/` | `new-map` | What `start` writes into a new map. |
| `Manifests/<Brick>/<version>.json` | `manifest` | How one version of a brick is set up. |
| `README.md` and the like | `root-file` | What a repository has at its root. |
| `.devcontainer/` | `dev-container` | The image in which it is worked on. Nothing of it ships. |

**Everything outside stands behind a port:** the clock and chance; the map's folder and the git host; the manifests; the folders of the bricks, files, services, doors, the agent programs and the bricks' commands; the private network and room on the computer; the record; working copies, containers and temporary files; the person at the terminal; the two commands of `tell`.

"It says no", "it does not answer" and "I could not ask" are three answers with three names. A failure inside an adapter is thrown or becomes `could not ask` (`faults-reach-the-door`).

- **`src/careful/programs.ts`** starts a program with a list of arguments, never a line for a shell. Its input is one given text or nothing, and its time is limited.
- **`src/careful/files.ts`** writes beside the file, brings it and its folder to the disk and renames it. It deletes one named thing by its whole path, follows no link out of the folder, and refuses a home folder and the root of a disk.

## 3. The map

The map is the branch `main` of a private repository. Its history is the only history.

**A new state counts only when it contains the old one.** This one rule holds for the map and for the parts of part 4.

- **A round fetches,** and takes `origin/main` when that contains the commit under `refs/loading-dock/map`. Then it moves this ref there. It reads the map, the cards and the answers out of that commit and never out of the files in `~/Map`, so nothing unsaved there changes or stops a round.
- **A part names the commit of the map that it was made from.** A holder writes it only when its own state contains that commit. It writes also when nothing but the commit differs. Otherwise an older holder could open a door again that the newer one had found closed.
- **When somebody has rewritten the history,** the computer stays as it is and says so. `loading-dock start <address>` on a holder takes the new one, brings the files to it, and writes the parts anew, whatever they name. When something in `~/Map` is not saved, it refuses and names it. Without the map it is `join` again.

**Only `plan`, `do` and `start` touch the files in `~/Map`.** They bring each file that changed on the host to its new text by itself, and merge it where somebody has edited it (`git merge-file`). Where both changed one line, both texts stand in the file, and there is no plan until one of them is gone. The branch moves last, and nothing is ever stashed, so a cut hides no edit.

**`do` holds every changed line against the known forms of keys.** Then it makes its commit beside the files (`git commit-tree`) and pushes it. The knock does the same. When git refuses the push, or the program is cut before it, nothing was decided.

**`Answers.json`** lies in the map beside `Map.json`. `do` writes it with a yes and its letters, and the knock takes a door out of it (part 10):

```json
{ "form": 1, "answers": [
  { "at": "2027-03-02T10:51", "computer": "Attic", "door": 4600 },
  { "at": "2027-03-10T09:31", "computer": "Attic", "path": "~/.config/front-desk/computer.json", "sum": "9f2c41d07be3a856", "answer": "replace" },
  { "at": "2027-04-01T17:20", "brick": "front-desk", "version": "0.4.0", "agreed": "loses" }
] }
```

- **A missing answer stops the brick before anything changes,** like a missing value: for a new door, for a version with `asks_first`, and for something that is not Loading Dock's. So a push into the map without Loading Dock brings nothing that needs a yes.
- **An answer about a file counts once,** and only while the file has the same sum. The record notes which one was used.
- **When the answer for a door is gone, the door closes,** also on a computer that waits for its turn.
- **`keep` is offered** only on a computer that holds the map and has the file, because the text has to get from one into the other.
- **`do` drops an answer when no look names what it is about any more.** Until then the way back may need it. `--because` goes into the message of the commit.
- **On a computer without the map** `plan` shows what was found there, and `do yes` writes the answers into its record.

**The two marks of a plan** (design, part 6) have four characters each. The first is git's sum over the files of `~/Map`. `do` reads them once, compares the sum and commits just those, so what another agent writes meanwhile is not saved and stays in its file. The second is a sum over what waits for the yes, with its letters and without times. So a computer that has gone to sleep since changes neither. A mark counts only while there is something for it, and the same line typed again does nothing.

**One function answers for the wall:** may this computer have this thing of this area? It says yes, no because of this line on this card, or "the card does not say". The last two stop the plan. Everything that goes to a computer without the map is also searched for the names, `words` and `repositories` of the clients that it does not work for.

**One value is an exception, by its name: `private_words`** (design, part 4). A computer that works for no client gets it whole, with or without the map. One that works for a client gets nothing of it, and the plan then names the value and not its lines.

**What prints never gets this list.** A part hands on only the name of the value and whether it differs. So no plan, look, message or refusal can show a word of it, also when the file was changed by hand. The list lies in files that only this account can read: the settings of the guards and the record. `~/Map` and the copy of a small repository are folders that only this account can open.

## 4. The computers without the map

`held_by` names the computers that hold the map. When it names one that works for a client, there is no plan. All others read a small private repository, one for each set of areas. One for each single area would leak: a computer that works for two would bring the names of one into the repository of the other.

**On `main` lies a part for each computer:** its card, the cards and rules of its areas, the person's rules, its bricks with their versions and values, its answers, the version of Loading Dock and the commit of the manifests. In the repository of the computers that work for no client the values hold `private_words`, clients' names included. Each holder works the parts out in every round. Commits here and in the looks carry the name and address of Loading Dock, never those from the settings of git.

**Whose turn it is** (part 6) a holder decides for the computers without the map, because they cannot see each other's looks across repositories. Until then their part keeps the whole old entry of a brick: version, values and manifest. What a part names already is never taken back for another computer's sake.

**When a computer is taken out of the map,** its part stays and says that nothing stands there. Once its look says so too, the part goes, and the step to delete the small repository opens.

**These repositories guard against a mistake** (design, part 4). The host gives rights to a whole repository, so Loft can push into `main` and change a neighbour, until the next round of a holder puts the map's text back. Booth has a key for its one repository and no other sign-in.

## 5. The look

Each computer pushes what it saw to the branch `status/<Computer>`, in the map for a holder and in its small repository for all others. The branch always holds one commit without a parent. It is pushed when it says something new, and once an hour.

A look names the commit it goes by, and for each brick its version, its word, its open steps, the version that failed there (part 6), also while its change is open, and what somebody changed by hand. That is the path, a sum, and the names of the fields of the manifest that differ, never a text or a value. Beside that stand the open doors, the room on the disk and what knocking at the others brought.

**The look of a client's computer is another type,** `client-look`: words from a closed list, versions, counts, sizes and times. Names in it are looked up in its part before anybody sees them (`client-look-holds-no-text`).

`plan` holds the map against the last look of each computer.

## 6. A round

Only one run works at a time on a computer. A second one waits for a minute and then says who is there. A run that has died holds nobody up.

1. Fetch (part 3). When the host does not answer, go by the last state.
2. Finish what the record holds open.
3. Look at everything. Where something differs from what this computer should have now, change it (part 7), brick by brick.
4. Check, knock, and once a day tidy.
5. Tell what has to be told, and push the look. A holder writes the parts of the others.

`do` saves the map and then does the same. Then it ends its run, and only prints what the others report until all that are awake are done. Closing the terminal stops nothing.

**The order of the computers:** first those with a role that says `first`, then the ones without, a computer where the person sits before one that is always on, and last those with a role that says `last`. The next one begins when the look of the one before names the new version. An open step holds up nobody, because a step on the first may need the last. Neither does a computer that lacks an answer, or that the private network calls offline.

**A version that failed on one computer of the map begins nowhere else.** Only a change can make it fail. Either it goes back there or went back, or it stays although no step is open and its check does not pass after the change. The second kind ends when it works there. A version whose check fails later is broken on that computer, and holds up nobody. A laptop whose part names it already may still try it once when it wakes.

**Until its turn, and after a failure, a computer is held against what its record says it has.** What is missing of that is put back, and `check` calls it by its own word.

## 7. Changing one brick

**Before anything changes,** the values are filled in and the answers are there. At an update a missing value stops the brick here, and so does a changed value that `stays`. At a first setup a missing value is an open step, and what needs it waits.

**The order of work:** `files`; what a part that goes runs `before_removal`; what goes, backwards; what comes: `settings`, the switch of `current`, `services`, `commands`, `doors`, `plugin`; the check. A folder goes last. So at any moment what stands there has what it needs.

**When an operation fails itself:**

| What | What happens |
|---|---|
| `files` | Nothing has changed yet. A download that broke off is tried again. A wrong sum or a missing commit is noted as a version that failed. |
| `settings`, `services`, `commands`, `doors` | the same as a check that does not pass |
| any of these four on the way back | The change stays at `going back`, and the next round goes on there. |
| `plugin`, coming or going | When the agent program refuses, the rest goes on. The brick is called broken there, and the next round tries again. No version goes back or counts as failed for it. When the program has the plugin and names an error in it, that is a check that does not pass. |
| a command of `before_removal` | The removal stops before anything went, and waits. A letter lets it go on without the command. |
| anything else in a removal | tried again |

### The record

It lies in `~/.local/state/loading-dock/`, one file for each brick, and only this account can read it. Every act is on the disk here before it is done.

| Line | What it says |
|---|---|
| `open` | to what, with its manifest filled in, and whether the check passed before |
| an act | on what, what stood there, what comes, and the answer that allowed it |
| a second line for a restart, for `before_removal` and for its `undo` | It is done. These acts leave nothing to look at. Without this line they are done again. |
| `going back` | The new version did not prove itself. A run goes back, and not forward, until the map names something else and it is this computer's turn for that. |
| `done` | what stands there now, thing by thing, and its manifest; what failed here; what stood there before each thing of Loading Dock's; the oldest version that can read the data; everything any version named under `asks` |

**After a cut** the next run reads the lines since the last `done` and looks at every operation again. A restart is owed while a line about settings, the switch or a service stands behind the last one that says it was done.

- **The way back leads to the first line about each thing,** and a removal to what `done` keeps. So a door is closed at the number with which it was opened, also when the map names another one by then.
- **When the map names something else by then,** the change goes on to that, also from the way back. It keeps what `open` said about the check, because a look at a half-changed brick says "broken".
- **When a part that ran `before_removal` stays after all,** its `undo` runs as soon as the settings are back.
- **What failed here** is not tried again until the computer has seen the map say something else. For the same number once more, name the old one, wait until the computer where it failed has been awake for a round, and name it again.
- **The oldest version that can read the data** counts from the switch on, also when the change was cut. When the map names an older one, `plan` refuses it, and a round keeps what it has. This ends when the brick has left and nothing is there any more that stood under `asks`.
- **What any version named under `asks`** never goes with a folder above it.

Some room is kept aside on the disk, so that the record can be written and `tidy` can begin when the disk is full.

### The way back

After the change the check has two minutes, counted in tries, five seconds apart. A computer that sleeps makes none, so sleep does not count.

What stood there before comes back when the check passed before and does not pass now, when the new version opened no step, and when the old one is not older than `back_to`. All operations go back together. It is the same when the old thing came from another installer, except that it has no number, so with `back_to` it does not come back. Data is never put back.

**Then the old version is checked too.** If that fails as well, the version was not the reason, such as when the network is away. So nothing is marked as failed, and the next round takes the new version again. By then the check did not pass before, and in that case the new version stays, also when it is broken.

### Cut off anywhere

`test/model/` holds small models of these rules (`model-test`). One follows an invented computer through changes and removals, missing answers and operations that fail. It cuts them before, during and after every act, by killing the program or by taking the power away, and then cuts the next run once more. Each has to end as without the cut, and a second run has to do nothing. Another has four computers, two of them with the map, and lids that close (parts 3 and 6). A third has the marks of a plan, with two agents at one map, and the wall with its exception (part 3). Each rule is also left out once, and a walk ends wrongly each time.

```
node --test "test/model/*.test.ts"
```

**It proves the rules and not the program.** The tests of the program take its place when there is one.

## 8. The operations on the two systems

A look comes before each act, and nothing is done where nothing differs.

- **`files`** go into a folder beside the versions, are held against their commit or sum, and are renamed into place. `npm` runs without the packages' own scripts.
- **`start`** lies in each brick's folder. It reads `current` once and starts the program of that version, so no program mixes two. Commands and services go through it, and it passes all further words on.
- **`services`** on Linux are units of the person's systemd with `Restart=always`, and `loginctl enable-linger` lets them start with the computer. On macOS they are agents of launchd that start when the person signs in.
- **`doors`** are `tailscale serve --bg --https=<port> <address>`, looked at with `tailscale serve status --json` and closed with `off`. A port that leads elsewhere is never touched. A door without `to` belongs to the brick, and Loading Dock cannot close it.
- **`settings` with `fields`** sets single fields of a JSON file. Codex and git are asked through their own commands, because their files are not JSON. The record keeps what stood in each field, or that there was none.
- **`needs`**: one table says which line brings what is missing, for `apt` and for macOS. For other package managers it prints the names.

**A plugin** is copied into `~/.local/share/loading-dock/plugins/`, with one marketplace file named `loading-dock`. So no agent program fetches a brick by itself. One table holds all that is special about an agent program: its commands, its files and where it reads rules.

| | Add | Look | After a new version | What removing leaves, and Loading Dock deletes |
|---|---|---|---|---|
| Claude Code | `claude plugin marketplace add <folder>`, `claude plugin install <name>@loading-dock --scope user` | `claude plugin list --json` | nothing, it reads the folder | its copy under `~/.claude/plugins/cache/loading-dock/`, and `plugins/data/` |
| Codex | `codex plugin marketplace add <folder>`, `codex plugin add <name>@loading-dock` | `codex plugin list --json` | `add` again, then trust its hooks through `codex app-server` | the trust in its hooks, and `~/.codex/plugins/data/` |
| Copilot | `copilot plugin marketplace add <folder>`, `copilot plugin install <name>@loading-dock` | `enabled` in `copilot plugin list --json` | nothing, it reads the folder | its line in `~/.copilot/settings.json`, and `~/.copilot/plugin-data/` |
| Cursor | a copy in `~/.cursor/plugins/local/<name>` | compare the folder | copy again | nothing |
| Antigravity | `agy plugin install <folder>` | `agy plugin list --json` | uninstall and install | nothing known |

**The program holds the name of no brick** (`knows-no-brick-by-name`, which reads the names from `Manifests/`). What is special about one stands in its manifest.

**The rules for agents** are one text, written once and placed whole into the file of each agent program that is there: `~/.claude/CLAUDE.md`, `~/.codex/AGENTS.md`, `~/.copilot/copilot-instructions.md`. Two equal headings are shown in the plan that changes one of the texts.

## 9. Loading Dock becomes newer

The map names the number. `Manifests/Loading Dock/<version>.json` names the four archives with their sums. The version in place lays the new one beside itself. Then it lays `try1`, `try2`, `try3` and `tried` with the new number and `former` with its own, and `current` last, each on the disk first and then renamed. The next round starts through this script, which no version ever brings:

```sh
#!/bin/sh
root=${0%/*}
if [ "$1" = round ] && [ -s "$root/former" ]; then
  rm "$root/try1" 2>/dev/null || rm "$root/try2" 2>/dev/null || rm "$root/try3" 2>/dev/null || {
    mv -f "$root/tried" "$root/failed" 2>/dev/null
    mv -f "$root/former" "$root/current"
  }
fi
version=$(cat "$root/current")
[ "$1" = round ] || exec "$root/$version/node" "$root/$version/main.ts" "$@"
"$root/$version/node" "$root/$version/main.ts" round &
round=$!
(sleep "${LIMIT:-1800}"; kill -9 "$round") >/dev/null 2>&1 &
watch=$!
wait "$round"; code=$?
kill "$watch" 2>/dev/null
exit "$code"
```

- **The first round that has looked at the whole computer ends the trial.** The new version takes `former` away. Until then it changes nothing.
- **After three rounds that did not,** the script puts the former version back and notes the other in `failed`. The former one does not take that number again until the map names another.
- **It only deletes and renames,** so it works on a full disk too. It counts rounds and reads no clock. A line that a person types is not counted. A round that finds the place taken lays its try again, so a long `do` uses none up.
- **The command in `~/.local/bin` is a line that names this script by its whole path.** A link would lead `root` astray.
- **Every version finds its number.** `loading-dock` and `manifests` stand at the same place in every form of the map and of a part, and the manifest of Loading Dock keeps form 1 for good. A version reads the records of all before it. When another `form` is newer than it knows, it changes nothing but itself, and says so.

If all this fails, the line of the installer puts a whole version in place and keeps the map and the record.

## 10. Looking, knocking, telling

**The number of things comes from the map** before anybody looks. `src/shared/words/verdict.ts` is the only file that says "works" (`decided-in-one-place`). It goes through what was expected, so a missing answer is broken.

**The knock.** After a look names a changed door, and once a day, a holder on another computer asks each address under `stranger`, without a key. It goes by the manifest of the version in the look, and it follows no redirect. When a stranger got in, it takes the answer for that door out of `Answers.json` and pushes. The computer then closes the door in its next round, and opening it again needs a yes.

**A computer that is always on is silent** when the private network calls it offline for 45 minutes, or when it is online and its look is older than two hours. The second is a sign-in at the git host that has run out.

**What is told,** to whom and after how long, is one table in `src/watch/domain/`, and the design has it in part 11. The first holder that is always on tells for Marta's computers, and another holder watches it. Its look says what was told. The commands under `tell` in the map get the message on their input and end with 0 when they have taken it. When the lead's command fails, the person's is used. When that fails too, `check` says so.

**A client's computer** tells its own faults with the commands of its own area.

**Whose work a program is** (design, part 11) its group says, and for a program in a container the labels of that container. On Linux the group stands in `/proc/<number>/cgroup`. On a Mac it is the coalition of a service of launchd.

**The person at a terminal.** Deleting for good asks for four signs together: a terminal at both ends, none of the names that agent programs leave in the environment, no agent program among the programs above this one, and a chain that ends at a sign-in or a terminal program.

**Tidying** asks of everything: is it kept somewhere else, is it in use, how old is it, whose is it? What carries the mark of a brick that stands on this computer is the brick's. Without an answer to each, it stays, and it asks again in the moment before the thing goes. On a day when the clock jumped by over an hour, nothing goes.

## 11. Invented computers and the tests

The whole program runs in one process on computers that do not exist. The simulator gives each the invented side of every port, and no code of the program can tell the difference (`app-does-not-know-the-simulator`).

| Path | Type | What it is |
|---|---|---|
| `sim/ports/<part>/<port>.ts` | `simulated-side` | the invented side of a port |
| `sim/things/` | `invented-thing` | what several of them share: a computer, the git host, the private network, the person |
| `sim/bricks/` | `invented-brick` | manifests with programs that are functions, good ones and faulty ones |
| `sim/worlds/` | `world` | a world as a description. One is Marta's, from the design. |
| `sim/pace.ts` | `pace` | how long an operation takes, and holding one halfway |
| `sim/*.ts` | `simulator` | opens a world, moves its clock, watches what must always hold |
| `sim/main.ts` | `simulator-program` | opens a world in a terminal |
| `test/behaviour/` | `behaviour-test` | the program in invented worlds, with every change |
| `test/design/` | `design-test` | plays the design part by part and compares what is printed with the page |
| `test/contracts/<part>/<port>.test.ts` | `contract` | what a port promises, on the invented side with every change, and on the real side when asked |
| `test/whole/` | `whole-test` | a few runs of what ships, from outside: the installer, the start script, a round |
| `test/model/` | `model-test` | the rules of parts 3, 6 and 7, without the program |
| `test/driver/` | `driver` | starts a real program for the tests |
| `test/saved/` | `saved` | records as released versions wrote them, never edited |
| `test/*.mjs` | `test-tool` | runs the tests, and plants faults to prove them |

**An invented computer can** fall asleep or lose its power at any operation, be changed by hand, run out of disk, have a clock that jumps, and have a name such as `Räume/Ton 1`. The invented git host can be away, refuse the second push and hold a rewritten history.

**What is checked in every world, after every move:**

- `plan`, `check` and every look change nothing. A second run does nothing.
- The marked words in Booth's files are nowhere else. No computer outside `held_by` has the map or another area's words. The one exception is `private_words`: whole on every computer that works for no client and in the small repository of those, nowhere on Booth, and printed nowhere.
- No door is open, and nothing that was not Loading Dock's is gone, without its answer in the map.
- Nothing is deleted for good without a person at that computer.
- Every computer ends as the map says, or says why not.

## 12. The law

Two types are for documents: `law-document` for this page and the law itself, `design` for everything else in `docs/`. [The guards](<guards.md>) have `shipped-brick` and `brick-test`.

| Rule | What it stops |
|---|---|
| `manifest-is-fixed` | A manifest that names no commit or sum, or `npm` without a day. Whoever writes into the place it names would reach every computer, and nobody would see it here. Also an operation outside the eight, a door that nobody is told to try, and `asks` under `goes`. |
| `client-look-holds-no-text` | room for a free text in what a client's computer gives out, or in the plain words that it is made of |
| `looks-change-nothing` | a look that can change something |
| `decided-in-one-place` | "works", and each of the four reasons for a yes, said anywhere but in its one file |
| `programs-start-in-one-place`, `files-change-in-one-place` | a program or a file touched past `src/careful/` |
| `faults-reach-the-door` | a failure that looks like an answer |
| `parts-apart`, `knows-no-brick-by-name` | parts and bricks that grow into each other |
| `nothing-from-outside`, `time-and-chance-through-ports`, `port-has-two-sides`, `app-does-not-know-the-simulator`, `tests-never-wait`, `tests-start-nothing` | whatever could not be played on invented computers |
| `installer-runs-whole` | a first line that runs half a script when the download breaks off |
| `fit-to-publish` | a real address, path, key or token in this public repository, and text that is not English |
| `document-names-the-law` | a type or a rule that this page does not name |

**Each rule has been broken on purpose.** `node .lawcheck/faults/plant.mjs` plants mistakes among small correct files. The law has to catch every one and leave the correct ones alone. A new rule or type brings its own.

## 13. What was tried, and what was not

**In throwaway folders on Linux:** the rule of part 3 with real git, and the start script, both cut at every step; adding, updating and removing a plugin in Claude Code, Codex and Copilot.

**Never on a Mac:** all of it. Whether services want a program of their own before macOS asks for permissions under one name is open.

**Never at all:**

- a real loss of power or a real sleep in the middle of a change;
- several computers asking one git host every five minutes for days;
- the lines of the programs of others on a computer that has nothing yet;
- whether Codex renews its background program by itself. Its maker names typing the installer's line again as the way to a newer version;
- a message to a lead from a timer;
- Cursor and Antigravity, which were only read about.

**To try when it is built:**

- Claude Code 2.1.358 keeps the old number under `version` in its list after the folder has changed. The new one stands under `folderVersion`, and errors stand under `errors`. Whoever reads `version` calls every updated plugin broken.
- What Codex and Copilot say about a plugin with an error.
- What T3's door refuses a stranger. Its manifest names only the page, which anybody may see.
- Two agents add the same brick at two places of `Map.json`. Git merges that, and the last one counts. The program should refuse a name that stands twice.
- An edit in the moment between reading a file of the map and replacing it.
- `start <address>` on the first day, with an empty repository and a map that is not saved yet. There it must not refuse.
- After a client has left, the card of the area still names Booth under `agents_on`. That is no card that disagrees.
- A `do` that hangs keeps the place, and the rounds lay their try again without end.
- How a program learns the coalition of another on a Mac.
