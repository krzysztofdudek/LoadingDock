# The guards

(not built yet)

The guards are a brick that lives in this repository, under `bricks/guards/`. They stand between an agent and four mistakes:

- deleting what somebody may miss;
- ending a program that somebody else started;
- removing what Docker still needs;
- a commit or a push that breaks a rule.

They have an ordinary manifest, and who does not want them leaves them out of the map. They are built last. The people and computers here are the invented ones of the [design](<design.md>).

**They stop a mistake.** An agent that means to get round them can.

## What the agent sees

The refusal stands where the output of the command would be. It says what was found, that nothing was done, and what to do instead:

```
$ rm -rf ~/Work/hum-filter
Refused by guards: ~/Work/hum-filter has 3 changed files that lie nowhere else: filter.ts, notes.md, take1.wav.
Nothing was deleted.
Instead: commit and push them, then type it again. Or put the folder aside: guards aside ~/Work/hum-filter
If this is wrong, Marta Quill can type it in a window of their own.
```

| Command | It is refused when |
|---|---|
| `rm` | something in it lies nowhere else: changes, commits, ignored files |
| `kill`, `pkill` | it would end a program that this conversation did not start |
| `docker` | it would remove a volume, or a container in which something was written |
| `git commit`, `git push` | the message or the change breaks a rule or has a private word |

## When a guard is wrong

- **The work goes on at once.** What stands behind `Instead` takes nothing from anybody, so the agent may do it alone. A folder that was put aside lies in `~/.local/state/guards/aside/` until Marta deletes it.
- **Only Marta lets the command itself through.** She types it in a window of her own, where no agent program asks the guard. Git asks it there too, and she answers yes or no for this one commit.
- **An agent has no word for it.** It tells Marta which command it was, why the guard seems wrong, and what it did instead.
- **The second time it is a rule.** A folder that may always go is added to the value `may_go` in the map, such as `~/Work/*/out`.

## Whose rules they apply

The brick holds no rule of a person or a client. They are values in the map, and each computer gets only its own:

| Value | Which computers get it |
|---|---|
| `git_rules`, for all commits and pushes | all |
| `git_rules` of one client, under `values_on` | the client's |
| `private_words`, which may not leave Marta's computers | every one that works for no client, whole, with the names of the clients |

So on a client's computer the guard does not know the private words, and cannot stop an agent there from writing one.

**The list is printed nowhere.** When it changes, the plan says `guards has another value for: private_words`, and no more. A refusal names the one word that stopped the commit or the push. `guards check` names none. The list lies in `~/.config/guards.json`, which only Marta's account can read.

## Its manifest

There is no version yet, so this is an example:

```json
"everywhere": {
  "settings": { "~/.config/guards.json": { "git_rules": "{git_rules}", "private_words": "{private_words?}", "may_go": "{may_go?}" } },
  "commands": ["git", "guards"],
  "plugin": { "folder": "plugin", "into": ["claude-code", "codex", "copilot"] },
  "check": ["guards", "check"],
  "leftovers": { "asks": { "~/.local/state/guards/aside": "folders that an agent has put aside" } }
}
```

- **`rm`, `kill` and `docker`** are guarded by a hook in the plugin, which the agent program asks before each command. A program in front of them would not do, because `kill` is built into the shell.
- **`git`** in `~/.local/bin` stands before the real one, for scripts and for Marta too. Whoever types the whole path of the real one goes past it.

## How it is built

- A guard is asked before every command, so it is one short program.
- Before it may refuse anything, its tests run it over a long list of ordinary commands and count what it would have stopped by mistake.
- When it cannot find out something, such as whether a folder is kept elsewhere, it says so and refuses.
- Loading Dock starts the real git by its whole path, so no guard stands before it.
- The brick uses nothing of the program, and the program nothing of the brick.

| Path | Type | What it is |
|---|---|---|
| `bricks/*/bin/`, `bricks/*/lib/` | `shipped-brick` | the commands of the brick |
| `test/bricks/` | `brick-test` | runs them in folders made for the test |
