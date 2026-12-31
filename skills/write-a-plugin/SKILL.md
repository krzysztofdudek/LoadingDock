---
name: write-a-plugin
description: Writes a plugin for Loading Dock, for what the public list does not have. Use when a person wants a tool, a service, their own rules, a skill or a setting on several of their computers, and after "put this on all my machines" when no plugin does it.
---

# Write a plugin

A plugin is a folder that says how one thing is set up. The person's own lie in `Plugins/<name>/` of their repository. A name has small letters, numbers and hyphens.

First see whether one is needed. What is done once on the computer where the person sits, do by hand. What they want on another one is a plugin. For their own rules and skills the smallest is enough.

## The smallest one

`Plugins/tape-names/plugin.json`

```json
{ "plugin": 1, "looks": true, "what": "How Marta names a recording" }
```

`Plugins/tape-names/linux.sh`

```sh
up() { skill tape-names; }
```

`Plugins/tape-names/mac.sh`, where nothing differs

```sh
. "$PLUGIN/linux.sh"
```

`Plugins/tape-names/tape-names/SKILL.md` is the skill itself.

A program that a skill or a hook names keeps its path in later versions: conversations that already run go on calling it there.

What a plugin lays belongs into its folder or its settings. `plan` sees by these two alone that a plugin has changed: a file that its script reads elsewhere, such as in the repository, may change without a word in `plan`, though `up` lays it.

A skill is read only when it fits the work. A rule that every agent must keep is laid where each program reads at every start, as in `lay "$PLUGIN/rules.md" .claude/rules/tape.md`. Codex reads `.codex/AGENTS.md`, Copilot `.copilot/copilot-instructions.md`. Lay Claude Code's first: at a file of theirs `lay` stops. Put `! reaches claude ||`, `! reaches codex ||` or `! reaches copilot ||` in front of each, so that the card's `agents` holds.

**Three pages beside this one.** Read the one that fits before you write:

- [A service of one's own](A%20service%20of%20one's%20own.md): a program on one computer that another one calls, with a port, a key that the person types there, and who may get in.
- [Rules, hooks and MCP servers](Rules,%20hooks%20and%20MCP%20servers.md): rules with a part for some computers, what of a plugin a client's computer gets to see, and a hook and an MCP server for Claude Code, Codex and Copilot.
- [A program with an install of its own](A%20program%20with%20an%20install%20of%20its%20own.md): the person may have used that install by hand already, or another tool stands in the way, or a program must never read half of its settings.

## Everything a plugin.json can say

```json
{
  "plugin": 1,
  "looks": true,
  "what": "What it is, in one line for the person",
  "opens": "What it opens to other computers, when it does. The person is asked before",
  "costs": "What it costs, when it does. The person is asked before",
  "changes_system": "What of the system it changes. The person is asked before",
  "needs": ["basics", "node"],
  "settings": {
    "version": { "say": "a commit of the tape desk", "is": "4be1c09" },
    "shelf":   { "say": "the folder with the recordings" },
    "rooms":   { "say": "the rooms that have a tape machine", "is": [] },
    "speed":   { "say": "how fast it plays", "takes": ["slow", "fast"], "is": "slow" },
    "guests":  { "say": "the other computers that may play a tape", "is": [], "opens": true }
  }
}
```

`changes_system` has to stand there when the plugin, by its scripts or by a line with `sudo` that it gives the person, changes limits, the firewall, temporary files or sleep, brings a service of root, or touches the files of another user. A line that only installs ordinary packages does not count. It is one sentence that says what changes, without a period at its end. Such a plugin is set up only where the card names it itself, never by a set, and `plan` shows the sentence with a `*`. Nothing but this field tells Loading Dock, so look at each script for it before you leave it out.

`is` is the default. A setting without it has to stand in a set or on a card. `"secret": true` keeps its value out of what `plan` prints. `"means": { "false": "…" }` is a sentence that `plan` shows with a `*` when the setting has that value. `"opens": true` belongs to each setting that decides what is open, or to whom: a port, an address, the names of those who may get in. When its value is another one on a computer where the plugin stands, `plan` shows it with a `*`, before and after, also when it lets fewer in, and `up` does nothing until a plan has shown it. When the plugin comes new, `plan` shows each such setting that has a value, but not one that is `false` by default and stays so: that counts as closed, so word a setting such that `true` opens. Of a secret one it shows a sum in place of the value, so make it a long key. The sentence of the plugin's own `opens` comes back only when its words change, so without this nobody is asked. Take access away in `withdraw`, below. A name has small letters and `_`, and begins with a letter. `data` and `agents` are there for every plugin, and stand in none. `own_at` is refused, because the helpers use it. In a script do not give a variable of your own the name of a setting, nor a `_` in front: those are the helpers'. Call no function with a `_` in front either: it may be another one in the next version. A `~` in your own settings stays a `~`.

`takes` says what a setting takes, and may be left out. When the card has something else, `plan` and `up` stop for that computer with one sentence, before anything runs, so the script need not judge it again.

| `"takes"` | the card may have | the script gets |
|---|---|---|
| `"true or false"` | `true` or `"true"`, `false` or `"false"` | `true` or `false` |
| `"number"` | `19` or `"19"`, no sign and no fraction | `19` |
| `"port"` | the same, from 1 to 65535 | `4600` |
| `["slow", "fast"]` | one of these words | the word |
| `"entries"` | `{ "Attic": { "days": [1, 2] } }`, or the list | `Attic={"days": [1, 2]}`, one line for each name |
| `"fields"` | `{ "tape": { "speed": 19 } }`, or the list | `tape.speed=19`, one line for each field, however deep |

Where `is` is a list, each entry has to fit. An empty value fits where `is` is empty too, and else only with ` or nothing` behind the word, as in `"port or nothing"`. The default is not judged. Take the last two for further settings of a program that you do not name one by one: a value is JSON, so a text keeps its quotes, and a name with a dot in it comes in quotes in `"fields"`. In a list the person writes the lines of the last column. For what no word fits, such as an address, the script judges as before.

`"looks": true` is your word that `up` changes nothing except through the helpers. Then `plan` runs `up` so that they only look, and says what stands there already. Without it `plan` says `unknown`, and nothing is taken over. In such a script

- each change without a helper stands in a function, behind `act`;
- a file that is worked out goes into `$CACHE` first, and from there through `lay`;
- `rm`, `mv`, `cp`, `ln`, `mkdir`, `touch` and `chmod` are for `$CACHE` alone. In a look they refuse other places. A `>` elsewhere, or a program that changes something, nobody stops.

A plugin that installs an agent program says `"agent_program": true`, and then comes before all that is given to agent programs.

`"beside_card": true`: what the person writes into `<computer>.md` beside its card comes to the script as `$PLUGIN/person.md`.

## The script

It has up to four functions. `up` sets the thing up. `check` looks, and may be left out when the list below is enough. `off` takes it away, and without one the program does it with `undo`. `withdraw` takes away what the card no longer allows, and belongs to each plugin with a setting that says `"opens": true`.

What ends together with the plugin, such as conversations that run in it, the plan names when the plugin goes: a line each, printed by a function `off_ends`, or written by `up` into `$ON/ends-work`.

`loading-dock up` calls `withdraw` before all else of a plugin that stands there, also when what it needs does not work. So it uses the helpers alone, and no program that the plugin brings or needs. It only takes away: `up` runs after it and gives. It runs each time, so it changes nothing when nobody has to go. What it says with `waits` or `broken` counts only when it fails, and then `up` does not run.

```sh
withdraw() { ! dropped guests || close_doors "the port closed first, because not every guest may still play"; }
```

**It gets** `sh`, `awk` and what the system brings, and as variables

| | |
|---|---|
| its settings | `$version`, `$shelf`. A list has one entry on each line |
| `$COMPUTER`, `$AREA` | the name of the computer, and of its first area |
| `$PLUGIN` | its own folder, for the files it brings along |
| `$CONFIG`, `$DATA`, `$CACHE`, `$PROGRAM` | its four folders in `~/.oma/<name>/`. The first three are there |

What stands under `needs` works already when `up` begins. It has no rights of an administrator, and nobody answers a question. Its input is empty.

**The helpers.** What they make is written on a list. By it `check` sees by itself what is missing, `undo` takes it off, and `up` takes away what a newer version no longer makes.

| | |
|---|---|
| `fetch <git address> <commit>` | brings the files of a repository at that commit into `$PROGRAM`, without its history: there is no `.git`. What the script makes beside them stays with a newer version. Name the whole commit id, or the whole repository has to come. With `aside` behind the commit it only brings them, and prints the folder where they can be read before they take their place |
| `at_commit` | prints the commit that `fetch` brought |
| `archive <https address of a .tar.gz or .zip> <sha256>` | unpacks it into `$PROGRAM`, without its outermost folder, when it has one. A look brings nothing, unless `look` stands behind it: then `plan` can read what is in it |
| `bring <folder>` | copies a folder of the plugin into `$PROGRAM`, or with a `.` behind it only what the folder holds |
| `installer <sh or bash> <https address> <command>` | runs the maker's own installer when there is no such command. One that the person has already is used and stays. `off` has to take away what that made. `brought` says whether this plugin ran it |
| `npm_command <command> <file>` | installs a command from npm, as the setting `packages` names it and what it needs, a line each as `name version integrity`, and makes it a command as `launcher` does. `<file>` is what `node` starts, inside the package. An older one that the person installed with npm is renewed, a newer one makes it wait. `lawcheck` shows how |
| `lay <file> <where>` | writes a file, as in `lay "$PLUGIN/rules.md" .config/tape/rules.md`. It never writes over one of somebody else. With `looks` the same file is taken over |
| `link <target> <where>` | lays a symbolic link, as in `link "$shelf" Shelf`. Both paths count from the home. A target that is not there yet does not make it wait. Like `lay` it never writes over what is somebody else's, and `off` takes only the link away, never what is behind it |
| `launcher <name> <words…>` | makes the command `<name>` in `~/.oma/bin`, which comes first in what agents run, also over ssh with bash or zsh. The person's own terminal searches it last, unless their card says `"terminal": false`. A program named bare is treated as in `service` |
| `service <name> <words…>` | keeps a program running, also after a restart. With `SERVICE_IN_DESKTOP=yes` before it, a Linux service runs with the person's desktop and sees its screen, and what it opened stays when it ends. The service has a short `PATH` of its own. A program named bare that this does not find, such as the `node` of nvm, is written into the service with its whole path, and `up` renews that when it moves. `plan` can tell only for a plugin that `looks` |
| `unit <name> <file>` | on Linux alone: does with a systemd user unit file of your own what `service` does with the one it writes, as `<name>.service`. The file needs `WantedBy=` under `[Install]`, to start again with the computer. One for the desktop has `graphical-session.target` there and `SERVICE_IN_DESKTOP=yes` before `unit`, which then does not ask to stay on after a sign-out |
| `job <name> <when> <words…>` | starts a program again and again, as in `job tape-count 06:00 sh "$PLUGIN/count.sh"`. `<when>` is a time of the day or how long to wait, as `10m` or `2h`. `up` never starts it: the first run comes at its time. To try it now, type `systemctl --user start <name>` there, or on a Mac `launchctl kickstart gui/$(id -u)/<name>`. Where Caretaker stands it reports there by itself, so do not write `caretaker run` before the words. It runs without Caretaker too, but then nobody hears of a failure before the next `check`: name `caretaker` under `needs` when the person wants to hear. It has the short `PATH` of a service. `check` says when it is not set or its last run failed. With `while booth@orb` before the words it runs only while that virtual machine does, as "A virtual machine that may be off" below says |
| `runs <service> [address]` | whether it runs, and answers there within 15 seconds. In a look: yes. With `now` in place of the address: whether it runs at this moment, in a look too |
| `machine <word after ssh>` | prints `on`, `off` or `unclear` for a virtual machine of this computer, and `elsewhere` for any other. It wakes none |
| `asks_machine <word after ssh>` | for a program that connects by itself: prints a command that it can run before, as "A virtual machine that may be off" below says. Prints nothing for a computer elsewhere |
| `still_looks <name> <word after ssh>` | for `check` of such a plugin: says `broken` when what that command reads is gone, because the program would then take the machine for one that is off, or when the word leads into a machine only since the last `up`, so that nothing looks yet |
| `docker_machine` | prints the same for the machine in which the Docker of a Mac works |
| `stop <service>` | stops it without a word, and it stays stopped when the computer starts again. The next `service` starts it |
| `stays_on "<what it is>"` | whether services go on here when nobody is signed in, and on a Mac, whether one can be started now. Else it says what the person has to do. On a Mac it fails then. On Linux it does not, and the script goes on: the services run as long as the person is signed in |
| `door <port> <local address>` | opens a port with https to the private network. A service that trusts only its own computer may refuse what comes through it, so try a real call |
| `close_doors "<why>"` | closes each port that this plugin opened. `up` opens it again with `door` |
| `was <setting>` | prints the value at the last `up` that came to its end. Fails when nobody knows it |
| `dropped <setting>` | whether an entry that a list had then is no longer in it |
| `addresses_of <plugin> <setting> <names>` | prints the addresses that devices have in the private network, named as `tailscale status` names them, one name on each line. Fails with a sentence for `waits` |
| `agent_plugin <name>` | gives the agent plugin that lies in `$PROGRAM` to every agent program here that `agents` lets through, and lets Codex trust its hooks |
| `skill <folder>` | gives a skill from `$PLUGIN` to the same programs |
| `reaches <claude, codex, copilot, agy or grok>` | whether `agents` lets the plugin reach that program. For what you write into its files yourself: `! reaches codex \|\| codex_fields …` |
| `fields <file> <key> <value>…` | sets single fields of a JSON file that others write too, as in `fields .config/tape.json sound.level 4 name "$(quoted "$name")"`. A field that somebody set differently makes it wait. `level=4` as key says that the program leaves the field out when it is 4. A name that holds a dot itself stands in quotes: `'models."x-5.6".effort'`. In a file in `$CACHE` it sets what you give, and an empty value takes the field out. There `level=4` does not work as key: it would be the name of the field |
| `value_of <file> <key>` | prints the value of a field as it stands in a JSON file, or in `.codex/config.toml`, or nothing. A text comes with its quotes. Fails when the file cannot be read |
| `plain <value>` | prints a JSON value on one line without spaces, to compare two of them |
| `block <file> <text>` | puts a marked block at the top of a shell file of the person. One for each plugin and file |
| `codex_fields <key> <value>…` | the same in the config of Codex, through Codex itself |
| `item <file> <key> <value>` | adds one entry to a list in a JSON file |
| `made <kind> [place] [key]` | whether this plugin made that, now or before, as in `made service tape-desk` or `made field .config/tape.json name`. The kinds are `file`, `command`, `link`, `service`, `job`, `door`, `field`, `codex` and `block`. With the kind alone it prints the places, for `item` too |
| `as_made <kind> <place> [key]` | whether that still stands there as the plugin made it. Not for an `item` |
| `short <path>` | prints a path with `~` for the home, for a sentence |
| `is_older <version> <version>` | whether the first is the older one. Each may be a text with a version in it that has a dot, such as what `--version` says. A number alone has no letter in front: `24`, not `v24` |
| `in_time <program> <words…>` | runs a program in the home and ends it after 20 seconds. Then it returns more than 128 |
| `in_network` | whether Tailscale runs here |
| `have <command>` | whether it is there. `taken <command>` says whether it is somebody else's. `taken saw 2.1 "file rasp"` also has `plan` show a sign, when yours, of version 2.1 and with those commands, could stand in for it. After a yes it is no longer taken, so the script goes on and lays yours |
| `theirs` | for a program that the person installed themselves and that keeps its files in `~/.oma/<name>`: `up` says it and lays nothing, and all of that folder stays when the plugin goes |
| `keeps_config` | for a program that keeps its own settings and data in `~/.oma/<name>`: its `config` does not keep the plugin away and stays when it goes, and Loading Dock makes no `data` there. Call it at the top of the script, outside the functions |
| `act "<what comes>" <function>` | makes a change for which there is no helper: calls the function, and in a look only names it. The function says `did`. One that stays inside `~/.oma/<plugin>` meets nobody: leave the words empty, and a look says nothing |
| `awaits <file> "<sentence>"` | for `up`, when all but one setting works without a file that may come later. The script goes on without that setting, what needs the plugin does not wait, and `plan` says when the file is there. `check` says the sentence with `waits` |
| `leans_on <file>` | for `up`, when a setting works with a file that another plugin may take away. When the same `up` does, `withdraw` and `up` of this plugin run once more at its end, and `plan` says when the file is gone |
| `did "<what>"`, `says "<what>"` | says a change that the script made without a helper, or anything else. In a look neither says a thing |
| `undo [<kind> <place> [key]]` | takes off all that the helpers made, or one thing alone, but no single `item` |

**`check` says nothing when all works.** Else it says one of these, and each becomes a line for the agent or the person:

```sh
check() {
  tape-desk status >/dev/null 2>&1 || broken "the tape desk does not answer" "tape-desk repair on $COMPUTER"
  [ -d "$shelf" ] || waits "Connect the disk with the recordings to $COMPUTER"
}
```

**An `off` that cannot go yet** (a job runs, others still use it, the person has to do something first) takes nothing away, says `waits "<why, and what to do then>"` and returns 1. `up` then says that the plugin waits, and `check` repeats it. What has to be typed there is `loading-dock plan` and then `up`. An `off` that fails in any other way counts as broken.

```sh
off() {
  if tape-desk busy; then waits "A tape is running on $COMPUTER. When it has ended, loading-dock plan $COMPUTER, then loading-dock up $COMPUTER takes it off"; return 1; fi
  undo
}
```

`broken` is for an agent, `waits` for the person. `up` may say them too, and then returns 1. When it only waited, `check` is asked until the next `up`, also
where `up` never made a thing, and only its `waits` count.

**It has to**

- do no harm when it runs again, also after a cut. Every `up` runs it;
- say each change in one line, and nothing when nothing changed;
- never print a password or a key, nor write one where others can read it. The person types it into the program itself, on that computer;
- leave `$DATA` alone when it goes, and keep nothing outside its four folders but what the helpers make or `off` takes away.

**A program that the person installed themselves counts as there.** Set in it only what the card says. Do not bring a second one, renew theirs or take it off; `brought` tells the two apart.

`up` stops at the first line that fails, and then the plugin is broken. So it must not end with a question whose answer may be no: write `if have x; then …`, and not `have x && …`.

## A virtual machine that may be off

The person decides when a virtual machine is off. On a Mac `ssh booth@orb true`, `orb`, `orbctl` and OrbStack's `docker` all start OrbStack or the machine, also with a time limit. So look before you connect, and leave alone what is off:

```sh
case $(machine booth@orb) in
  on | elsewhere) ssh -o BatchMode=yes booth@orb tape-desk status ;;
esac
```

`unclear` counts as off. What the machine missed comes at the next run, so write the script such that it catches up. In a job one word does the look:

```sh
job tape-copy 1h while booth@orb sh "$PLUGIN/copy.sh"
```

While Booth is off each run ends well and does nothing, and Caretaker hears no fault. Behind `while` stands what you type after ssh, not the bare name of the machine: `booth` alone counts as a computer elsewhere, and the job would wake it. For a machine that is often off say how long to wait, and not a time of the day: a run at 06:00 that finds it off comes again only the next day.

A script that runs without the helpers, such as the program of a service, cannot call `machine`. Give it to a job with `while`. A program that connects again and again, and that can run a command of yours before, gets the look from `asks_machine`:

```sh
look=$(asks_machine booth@orb)
[ -z "$look" ] || fields .config/tape.json booth.look "$(quoted "$look")"
```

In `check` write `still_looks Booth booth@orb`.

It is one line for `sh -c`. It ends with 0 while the machine runs, and with anything else while nobody may connect. It works with the short `PATH` of a service, and stays where it is until the plugin goes. Start the program that knows the setting first, and write the machine into its settings after that: an older one would pass over the look and connect.

## Hints for the agent

`Agent.md` in the folder, a few lines: what the person needs before, what only they can do, and what no command shows. Agents read it before they set the plugin up.

## Try it

On one computer that can be spared, a virtual machine if there is one. Put the plugin on its card alone.

1. `loading-dock plan <computer>`: it names all that the plugin lays. A line `unknown  script` names a change that needs `act`.
2. `loading-dock up <computer>`: it says "works".
3. The same again: not one line about a change.
4. `false` on the card, `plan` and `up`: nothing is left but `data`.
5. Back again, and only then into a set. One with `changes_system` stays on the cards.

The public plugins beside this skill, in `../../Plugins`, are examples: `house-rules` for an agent plugin, `node` for an archive, `claude-code` for an installer, `front-desk` for a service with a page.
