# Loading Dock: how it works

Loading Dock sets up a person's computers for work with coding agents. It is a plugin for their agent program: skills, one small program in plain shell, and a public list of things to set up.

It is for people who may never have programmed. They tell their agent what they want. The agent finds out which computers there are and how to reach them, writes down what each one gets, shows what would change, and does it.

This page is for somebody who wants to change Loading Dock. Why it is so stands in [decisions.md](decisions.md), and what was tried with real programs in [tried.md](tried.md). The forms of the files stand where the agent reads them: the repository in [The repository.md](../skills/set-up/The%20repository.md), a plugin and the helpers that it may call in [write-a-plugin](../skills/write-a-plugin/SKILL.md).

The people here are invented. Marta Quill restores old recordings. Desk is her laptop. Attic is a small computer that is always on. Booth is a virtual machine for one client, Tallow Street Radio.

## Words

| Word | What it is |
|---|---|
| repository | a private one of the person, which says what stands on each computer |
| plugin | a folder that says how one thing is set up: a program, a service, the person's own rules |
| agent plugin | what an agent program such as Claude Code or Codex itself calls a plugin. A plugin may put one there |
| set | plugins with their settings, under one name |
| card | a short file about one computer or one area. An area is work that is kept apart |
| part | what one computer gets: its plugins, their settings, its cards of areas |
| look | a run of a plugin's script that changes nothing and says what it would do |
| sign | six characters behind a thing that is in the way. Typed behind `up`, they are the person's yes to replacing it |

## How it runs

```
Desk                                                         Attic
skills/      the agent reads them
programs/loading-dock
    reads Computers/Attic.json, Sets/, Areas/
    puts the part together            -- tar over ssh -->    run
                                                                plan  runs each script so that it only looks
                                                                up    off for what goes, up for what comes, then check
                                                                check looks
    prints what comes back            <-- text ----------
```

`up` does this on one computer:

1. It takes the lock, and refuses a copy of the repository that is older than the last one used there.
2. It looks. When a line needs a yes and no `plan` has shown it, nothing is done.
3. It takes off what is no longer on the card, but keeps what another plugin that cannot go yet needs.
4. For each plugin, in the order in which they need each other, it calls `withdraw`, which takes away access that the card no longer gives, then `up`, then `check`.

Each plugin ends as one of three. It works. It is **broken**, with what mends it, for the agent. Or it **waits**, with what to do, for the person. A computer that was not reached is named, and never counts as working. Nor does a virtual machine that is off and was passed over. Neither does a script that did not come to its end.

| File | What it does |
|---|---|
| `programs/loading-dock` | the command. Puts the parts together, sends them, says who was reached |
| `programs/part.awk` | the card over the sets, and the order of the plugins |
| `programs/plugin.awk` | the settings of one plugin, or why they do not fit |
| `programs/run` | does the work on each computer |
| `programs/see.sh` | a look: what the helpers say in place of a change, and what `plan` and `takes` print of it |
| `programs/lock.sh` | one `up` at a time on one computer |
| `programs/path.sh` | has agents, ssh and the person's terminal find `~/.oma/bin` |
| `programs/system.sh` | has our scripts call the `rm` and `mv` of the system |
| `programs/machines.sh` | the one place that knows whether a virtual machine of this computer runs, without waking it |
| `programs/json.awk`, `programs/field.awk` | read a JSON file, and change single fields of one |
| `programs/where.awk`, `programs/marketplace.awk`, `programs/codex.awk` | which agent plugins an agent program has, out of its files and out of what Codex answers |
| `programs/difference.awk` | the short difference between two files, without a secret |
| `programs/look` | what a conversation hears when it starts |
| `helpers/` | what the scripts of the plugins may call, one file for each subject. A name with a `_` in front is not for them |
| `helpers/says.sh`, `helpers/list.sh`, `helpers/kept.sh` | what a script says, the list of what it made, and what a yes replaces |
| `helpers/files.sh`, `helpers/links.sh`, `helpers/commands.sh` | files, links, and commands with those of somebody else beside them |
| `helpers/installs.sh`, `helpers/bring.sh` | what a program's own install put there, and what comes from git, from an archive or by an installer |
| `helpers/services.sh`, `helpers/network.sh` | services and jobs, and the private network |
| `helpers/fields.sh`, `helpers/blocks.sh`, `helpers/codex.sh` | single fields of a file, marked blocks and entries of a list, and the config of Codex |
| `helpers/agent-plugins.sh` | agent plugins and skills |
| `helpers/linux.sh`, `helpers/mac.sh` | what differs: services, jobs, sums, Tailscale |
| `helpers/agents.sh` | the one table of agent programs |

## What lies on a computer

`~/.oma/<plugin>/` has `config`, `data`, `cache` and `program`, the same on both systems. A backup is `config` and `data`, without `data/local`, where a plugin keeps sign-ins. Commands lie in `~/.oma/bin`.

Loading Dock keeps its own notes in `~/.oma/loading-dock`:

| | |
|---|---|
| `config/repository` | on the computer where the person sits: the folder of the repository |
| `config/commit` | the commit of the repository that the last `up` worked from |
| `cache/git`, `cache/past` | what came from git, by its commit, and earlier versions to compare with |
| `cache/shown` | what the last plan has shown, and in which folder it was typed |
| `missed/` | on the computer where the person sits: a file for each virtual machine that an `up` passed over, with its word for ssh, the day, the place of its card and the commit |
| `half` | names a file that `up` was writing beside one of the person, so that the next one clears it |
| `told/` | copies of folders that a running conversation still reads |
| `data/<plugin>/` | the script that stands there, and the lists below |

| In `data/<plugin>/` | |
|---|---|
| `made`, `now` | what the plugin made, written down before it is made. `check` sees from it what is missing, and `off` takes it back |
| `taken` | which of it stood there before, or took the place of something |
| `given` | the folder that each agent plugin was given out of. `check` compares with it what a program loads |
| `before/` | what a yes replaced |
| `folders` | where the way to each thing led |
| `worked` | the settings of the last `up` that came to its end |
| `applied` | the settings that `withdraw` was given last |
| `waiting` | why its `off` cannot run yet |
| `machines.sh` | a copy, for a job with `while` and for a program that has a line of `asks_machine` |
| `reached/` | the whole path of a program that the short PATH of a service does not find |

## A virtual machine that is off

On a Mac `ssh booth@orb` starts OrbStack and the machine, whatever it is asked to do there. So nothing connects before `programs/machines.sh` has looked. `machine <word after ssh>` prints one word:

| | How it is known |
|---|---|
| `elsewhere` | `ssh -G` shows no way into a virtual machine of this computer. It connects to nothing, but it runs a `Match exec` of the person's ssh config, as each ssh does. A `ProxyJump` or a `ProxyCommand` with ssh is followed, up to the first computer that is reached from here |
| `off` | the process `vmgr` of OrbStack is not there, or `orbctl list` says `stopped` |
| `on` | the process is there, and `orbctl list` says `running` |
| `unclear` | the process is there, and `orbctl` is not found, does not answer in time or says anything else, or a `ProxyCommand` leads to OrbStack and nobody can tell to which machine. One that is no plain call of ssh is only read: a word behind an `ssh` in it that leads to OrbStack is enough. It counts as off |

Without the process nothing calls `orb` or `orbctl`, because these start OrbStack too. The pattern for `pgrep -f` begins with the path of OrbStack's own program, so an editor or a shell that has the word in its line does not fit.

- **A round over all computers** passes over one that is off, says so in a line `Passed over:`, and does not fail by it. `always_on` makes it no fault.
- **Named by hand,** the command ends with 1 and a line `Not done:`.
- **An `up` that passed over one** leaves a note in `missed/`. Each conversation that begins where the person sits looks at the noted ones, and tells of one that runs again. The agent of that conversation types `plan` and `up`, because the person asked for that `up` already, and asks only about a line with `*`. The program itself lays nothing. Of two conversations that do so at once, the lock lets one through, and the other is told to wait or finds nothing left to do.
- **A note goes** with the next `up` that reaches the machine, or when `plan` or `check` finds it at the present version of Loading Dock, as after an `up` typed over there. Both only when the commit of the missed `up` is in the one that stands there, so an older worktree takes no note away. A commit that no branch has any more keeps none after an `up`. One whose card is gone is not told, and the next `up` in its repository deletes it.
- **A script from before** that asks `docker` itself gets no answer while OrbStack is off, because `programs/run` stands before `docker`. That catches only a script that calls `docker` directly, and not a program that does.
- **A service that connects by itself** gets a line for `sh -c` from the helper `asks_machine`, with the copy of `machines.sh` beside its plugin. It ends with 0 while the machine runs. An `orbctl` that hangs has 4 seconds there and 20 elsewhere, because Concierge and Mail Room wait 10 for the whole line. `concierge` writes it as `there`, and `mail-room` as `look` where Mail Room cannot tell by the word after ssh. Without the copy the machine would look off for ever, so `check` says when it is gone (`still_looks`), and `up` lays it again. Where the word after ssh began to lead into a machine only after the last `up`, no line was written for it, and `check` says that nothing looks yet, also when there is a copy for another word.
- **A computer elsewhere that does not answer** stays `Not reached:`, because nobody can tell a switch from a fault there.

## A look

`plan` runs the script of a plugin with helpers that only look, so `plan` and `up` go through the same lines. It does so for each plugin whose `plugin.json` says `"looks": true`, unless the plugin stands there already as the part has it. `up` looks first too.

In a look `$CACHE` is a throwaway folder, and `fetch` has a throwaway `$PROGRAM` lead to the version that it brought. `rm`, `mv`, `cp`, `ln`, `mkdir`, `touch` and `chmod` refuse every other place, and so does what the helpers write. A `>` elsewhere, or another program that changes something, is not caught. For the public plugins a test compares the whole home.

A look leaves one thing behind: what comes from git stays in the cache of Loading Dock, where Loading Dock stands already, so that it comes once.

Each helper says one of these words:

| | |
|---|---|
| `same` | stands here just as it would be laid. When nothing else is to be said, the plugin has one line, `takes` |
| `other` | stands here, and is not the same. The difference follows, and a sign when a yes can let the new one stand |
| `new` | comes. What comes into the plugin's own folder is not named |
| `used` | a program of the person. It is never taken over. One that ours could stand in for has both versions and a sign, unless ours is the older one |
| `unknown` | nobody can tell without changing something, as with the agent plugins of Antigravity and Grok Build |
| `goes` | was made here, and is made no longer |
| `means` | what `up` would end. `up` waits until a plan has shown it |
| `follow` | what `up` does only with the sign behind it. Nothing waits for it |

A line with `*` needs a yes: something goes, changes the system, costs money, opens to other computers or lets an agent work without asking.

## Taking over

What is the same is taken over. It is not written anew, is looked after from then on, and goes with the plugin. One thing that is `other`, and the whole plugin waits before its first change. Without `"looks": true` a plugin takes nothing over, because nobody could have shown it.

| Kind | The same |
|---|---|
| file | the same bytes and the same right to run, also through a link. The link becomes a file of its own, and what it led to stays |
| link | it leads to the same place |
| skill | the same files and no further one, also behind a link at its own folder. Behind a link further up it is `other` |
| command | in `~/.oma/bin` as a file. In another folder: our launcher, or a file that it names. One that does something else stays, and ours comes beside it |
| field, entry | the same value |
| block | the same text between our marks. The same lines without the marks stay, and are named |
| service | the same unit file, and it runs. It goes on as it runs, unless something it may have read has changed in this `up` |
| job | the same files, and its timer is set |
| port | it leads to the same address, and to that alone, and only the private network comes in |
| agent plugin | the same name and marketplace, switched on, and all our files are there. `up` points the marketplace at our folder |

What was taken over goes only after a yes, also when its plugin stays and only its script no longer names it. Whatever lies in `~/.oma/<plugin>/config`, `cache` or `program` before the plugin first comes, and is not taken over, is `other`, because `off` deletes these folders.

The install of some programs lays them here itself. How each of them is adopted stands in [decisions.md](decisions.md), under its plugin.

### Signs

```
             other    ~/.config/tape/rules.md  [4f1c09]
                        - Names begin with the place
                        + Names begin with the date
             other    field upload.token in ~/.config/tape.json  [b07e52]
                        its value is not shown
```

`loading-dock up Attic 4f1c09` is a yes to the first one. The sign is a sum (`cksum`) over the plugin, the kind, the place, the old and the new content. So it fits only what `plan` showed. One that fits nothing stops `up` before anything changes. A hidden line counts in the sum only as hidden, or somebody could try out short secrets until the sign fits.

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

### The way back

What a yes replaces is kept in `data/<plugin>/before/` first, each thing in a folder of its own, `kept/<number>/`, that only the person can read. `off` puts it back, and so does an `up` whose script no longer makes the thing.

| Kind | What comes back |
|---|---|
| file, link, command, skill | the same, with its time and its right to run |
| field | the old value, as it was written |
| block | the old text between the marks, behind as many lines as before |
| service | its file, and it runs again when it ran |
| port | the address that it led to |
| agent plugin | installed again out of the folder of its marketplace. Where that is no folder of this computer it cannot come back, and `plan` says so before the yes |

What stood there first is what comes back. What a later yes replaces, or what somebody has changed since, is laid into `~/.oma/<plugin>/data/before/` when the plugin goes, and `off` names the place. An entry of a list is only added, so there is nothing to put back.

Copies are written beside their place, compared and renamed, and no copy goes before the thing is back whole. When that fails, as on a full disk, the plugin is broken and the next `up` goes on. After `off` the mark `gone` stands in `data/<plugin>`: from there on things are only given back, and `off` does not run again.

Beside a file of the person only one name is ours, `<file>.loading-dock-new`. The new content is written there and renamed.

### A link that came later

What was laid before a link stood on its way is the person's from then on. It is neither deleted nor written behind the link, it leaves the list, and a line says so. When it is gone and would be written there anew, that takes a yes. A link that was there from before, such as `~/.claude`, is followed. A block, a field and an entry that still equal their record are ours wherever the way to their file leads.

When a file or a link that a plugin no longer makes stands on the way to something new of it, it is taken off first.

### For an old tool

`loading-dock takes <computer>` prints what another tool can stop laying. Nothing else stands on its output, so a program may read it. Each line has four columns with a tab between: `will` or `did` (taken over before), the kind, the place, the plugin.

```
will	field	~/.config/tape.json sound.level	tape-desk
did	skill	~/.claude/skills/tape-names	tape-names
```

| Kind | Place |
|---|---|
| `file` | its path. A link that a file of ours would replace is a `file` too, and so is the folder of a program that its own install laid |
| `link` | its path |
| `command` | its path, in `~/.oma/bin` or in another folder |
| `skill` | the folder of the skill, one line for each agent program that has it |
| `field` | `<file> <dotted.key>` |
| `item` | `<file> <list>`, for an entry of a list in a JSON file |
| `block` | `<file> <the whole line>`, one line for each line between our marks |
| `line` | the same, where the lines stand without our marks. The person's file keeps them, so the old tool takes them out |
| `service`, `job` | its name |
| `door` | its port |
| `agent` | `<agent program> <agent plugin>@<marketplace>` |

A path in the home begins with `~/`. A line that may hold a secret is not printed: then the file stands alone. A plugin with one thing that is `other` has no `will`. With signs behind the computer, `takes` prints what it would take with these.

## A job

`job <name> <when> <words…>` starts a program again and again. `<when>` is a time of the day, as `06:00`, or how long to wait, as `10m` or `2h`. A plugin that wants anything else writes the files of its system itself.

| | Linux | macOS |
|---|---|---|
| what it lays | `<name>.service` and `<name>.timer`, in `~/.config/systemd/user` | `<name>.plist`, in `~/Library/LaunchAgents` |
| `06:00` | `OnCalendar`, made up for when the computer was off then | `StartCalendarInterval`, made up for when it slept then |
| `10m` | from the end of the last one, the first from when the timer was set | `StartInterval`, from start to start |
| what it prints | the journal: `journalctl --user -u <name>` | `cache/<name>.log` of its plugin, the last run only |

A number is 1 to 9999. A name has small letters, numbers and hyphens, 60 at most. Anything else is `broken`, and nothing is laid.

- **`up` starts no job.** The first run comes at its time. A timer is set anew only when its files change or it is gone. On Linux a run that goes on is not ended by that. On a Mac it is, because launchd reads a changed agent only once the old one is gone.
- **`to-set`** beside the list names a job whose timer has yet to be set, so the next `up` mends a cut in between.
- **Caretaker** hears of each run where it stands. The job looks for `~/.oma/bin/caretaker` each time it starts, and runs without it too.
- **`check`** says `<name> is not set to run` when its timer is gone, and `the last run of <name> failed`, with where to read why and how to start it at once.
- **When the job goes,** a run that goes on ends with it.

**`while <word after ssh>`** before the words has the job run only while that machine does: `job tape-copy 1h while booth@orb sh copy.sh`. The look comes behind `caretaker run`, so while the machine is off Caretaker hears of runs that end well. Nothing is made up for later: the next run goes at its time. A job without the word has the same files as before.

## The PATH of a service

A service has a short PATH of its own, the same on every way in, so that its file does not change from one to the next. The same holds for a command of `launcher`. A program that this PATH does not find, such as the Node of nvm, is named by its whole path. The path is noted in `reached/` and stays while the file can be run. The program's folder stands at the end of the PATH, so that what it starts beside itself is found too.

A service that stops right after its start loses its note, and the next `up` searches anew. `plan` says `again` when the noted program is gone. Where nobody finds the program, the plugin is broken and names it.

## Who may change a computer, and from what

**One at a time.** The lock is a file with the number of its process. A second `up` is told that somebody else is at work there. When that process was cut, the next one lays a second file behind it, `number.1`, and the last in the row has the computer. A process counts as cut when it does not run, when `ps` shows another program under its number, or when the file stays empty for a second.

**Only what is committed.** `up` does nothing on a computer while its card, its sets, or a plugin or area named there is not committed. A file that git ignores counts, but for `.DS_Store`, because it is sent all the same. A link and what it leads to both have to be committed, and so does the new commit of a submodule. `plan` works, and says it in a line.

**No older copy.** `plan` and `up` bring the ids of all commits in the history of their copy along. Where the one in `config/commit` is not among them, nothing is done there.

| | |
|---|---|
| no git | goes on, and nothing is noted. Where a commit is noted already it is refused |
| git without a commit | `up` asks for the first one |
| two branches | the second is refused until it has merged the first |
| a revert | is a new commit, and passes. An old commit that somebody checked out does not |
| a history written anew, a branch that was squashed | is refused. The person says that this copy holds, and the note on that computer is deleted by hand |
| a client's part | goes by the history of the whole repository |

`check` and `takes` change nothing and refuse nothing. A version of Loading Dock itself is not compared.

**A worktree is used only while somebody stands in it.** For all other folders `config/repository` names the main copy.

**A cut** leaves a plugin marked as unfinished. `up` does it again, and every script has to bear that. To go back to an older version of a plugin, the agent writes that version into the repository and types `up`.

## What a setting takes

**A wrong value stops the computer in `plan`.** `"takes"` in a `plugin.json` says what a setting takes, and `programs/plugin.awk` holds the card against it when it puts the part together. A value that does not fit stops `plan` and `up` for that computer with one sentence, as a setting that nobody knows does, before anything goes there. So nothing is withdrawn there either until the card is mended. The word is optional, and a plugin without it works as before.

| `takes` | |
|---|---|
| `"true or false"`, `"number"`, `"port"` | one of the two words, digits alone, 1 to 65535. On a card with or without quotes: the script gets the same text |
| `["low", "high"]` | one of these words |
| `"entries"`, `"fields"` | a list of `<name>=<value in JSON>`, or `{ }` in place of it |

- Nothing, `""` or `[]`, fits where the default is nothing too, or where `takes` ends with ` or nothing`. Of a list each entry is judged. The default itself is not.
- `{ }` becomes the list that a person would have written, always with one space behind each `,` and `:`, so scripts, `plan` and the sum of a secret know one form alone. An entry of a list stays as it is written. So who moves one with other spaces, such as `x={"a":1}`, to `{ }` sees it as changed in `plan`, and what the program gets says the same. `"entries"` makes one entry for each name, as `may` of `concierge` and `more` of `engine-room` read them. `"fields"` makes one for each field, however deep it lies: `{ "tell": { "jobs": false } }` is `tell.jobs=false`, for `more` of `caretaker` and `t3-code`. A list, and an object with nothing in it, is one value. What is written as `tidy={…}` in a list replaces the whole object, and has no form in `{ }`.
- The card still takes the place of the whole setting of a set, in either form. To join the two would let in by a set whom the card does not name.
- A name in `{ }` may hold a dot, and no `=`, `"`, `\` or control character. What looks like a password there is refused again after it was taken apart, because the look through the files goes line by line.
- That a setting `takes` something is left out when `plan` compares two versions of a plugin, as `looks` is.

## A new agent program

It takes five lines in `helpers/agents.sh`: where its skills lie, how it takes, shows and gives back an agent plugin, and where its files say that it has one. One whose files can be read takes five more words: `state`, for what it loads the next time, and for what a yes replaces `drop`, `leave`, `market` and `install`. A plugin in the public list installs the program.
