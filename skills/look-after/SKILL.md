---
name: look-after
description: Looks after computers that Loading Dock has set up. Use when something on them is broken or a conversation begins with what Loading Dock found, for a newer version of a plugin and the way back, and when a plugin, a computer or a client goes. For "is everything all right on my computers", "update them", "take this off", "I no longer work for them".
---

# Look after

The program is `sh "<the folder of this file>/../../programs/loading-dock"`, below `loading-dock`. Its words and the form of the repository stand in the skill `set-up`. It finds the person's repository by itself, from any folder. `git pull` before you change it and before `plan`. Commit and push before `up`.

Nothing changes unless the person asks. `loading-dock plan` shows what would come of it, and a line with `*` needs their yes.

## Something is broken

`loading-dock check` says what, and what mends it. Most of the time it is `loading-dock up <computer>`. What waits for somebody else, such as a client's sign-in with their own account, is theirs: say so, and do not ask the person to do it.

- **Cut off before its end:** `up` again. It goes on where it was.
- **A service does not run after `up`:** read why, on that computer. Linux: `journalctl --user -u <name> -n 50`. Mac: `launchctl print gui/$(id -u)/<name>`.
- **Somebody has changed a file:** compare it with its copy in `~/.oma/loading-dock/data/<plugin>/files/`. Ask whose change it is. Take it into the repository, or let ours stand again: `plan` shows the sign for that, as the skill `set-up` says.
- **`Passed over`, or `Not done`, because it is off:** a virtual machine of this computer that the person switched off. That is no fault. Never start it, also not by `ssh`, `orb` or `docker` only to look. Its `up` comes when it runs again: a conversation is told then which one it lacks. That `up` was asked for already, so do it: `plan` that computer, a yes only where a line has `*`, then `up`.
- **Nobody can tell whether it runs:** OrbStack is there, and `orbctl list` has no line with that machine and `running` or `stopped`. Ask the person whether it runs, then read that list. Its name there has to be the one before `@orb` on the card.
- **Set up under another name:** the card was renamed, or ssh leads to the wrong computer. Find out which. After a new name write it into `~/.oma/loading-dock/config/name` there.

## An older copy

Each computer keeps the commit it was last set up from, and `plan` and `up` from a copy without that commit do nothing there. `git pull`. On a branch or in a worktree, merge the main branch. When it is still refused, the commit was never pushed: look in the other copies, and push it from there.

- **Back to an older state:** never check out an old commit. `git revert`, then `up`.
- **The commit is gone,** because the history was written anew or a branch was squashed: compare the card with what stands there (`ls ~/.oma/loading-dock/data`), and tell the person what this copy would take off. After their yes to that computer, type there: `rm ~/.oma/loading-dock/config/commit`. Then `plan`.

## A fault of Loading Dock itself

When it does something else than its texts say, and doing what `loading-dock check` advises does not mend it, report it. Ten lines at most: what you did, what happened, what should have happened, the version, the system, and what `loading-dock check` says. Replace every name, address, path and key by an invented one.

When a conversation called "Loading Dock • Lead" is among this person's, send the report there. Otherwise look whether the fault is known (`gh issue list -R krzysztofdudek/LoadingDock --state all --search "<words>"`, with general words, never a name or a path of the person). When it is not, show the person the exact text, and open the issue only after their yes.

## A newer version

Loading Dock itself comes through the agent program, as every agent plugin does. It brings newer versions of the public plugins along. They wait in `plan` until somebody types `up`.

Look into the changes of each new version for a part "For the agent that updates". It is there only when new files are not enough, and says what to do, when, what restarts and how to check.

For one plugin alone, write the new commit as its `version`. Read what changed there before you offer it, and look for what the person has to do.

Try it on one computer first: put the new version on its card, `up` that one, `check`. Then move it into the set.

**A program that is `used`** in `plan` is the person's, and nothing here renews it. With the sign behind it, `loading-dock up <computer> <sign>` gives agents ours in its place, which is renewed with the card. Theirs is not touched.

**The agent programs** are renewed by their makers' own ways. Loading Dock installs one that is missing, and never renews it, also not one that it installed.

| | By itself | By hand, on that computer |
|---|---|---|
| Claude Code | yes, in the background. The next start has it | `claude update` |
| Copilot | yes, when a conversation starts | `copilot update` |
| Codex | no. In a terminal it only asks at its start, so where it runs under T3 alone nobody is asked | `codex update` |
| T3 | no. The button Update in its window renews it on all linked computers | Linux: `t3 update`. It asks before its restart, which interrupts running work, so ask the person first. Mac: the button |

That button renews the agent programs too. T3 also does that by itself, when the person turns on "Automatically update provider CLIs" in Settings, Providers, Advanced. One that came by Homebrew or the system's packages is renewed there.

**The way back** is the old version and `up`. Data that the new version has changed does not come back with it. Copy `~/.oma/<plugin>/data` away before you try something that changes it.

## A plugin goes

Take it out of the set, or write `false` on the card of one computer. `plan`, a yes, `up`. Its program, settings and services go. Where something of the person stood before and they said yes to the new one, `plan` says "puts back what stood there before", and theirs comes back. It also says what does not come back. When something could not be put back, the plugin stays as broken and the copy stays too: mend what the line names and type `up` again.

When `up` says that it left something as somebody has made it, what stood there first lies in the folder it names. Show the person both, and ask which one they want.

Its data stays, and `up` says how large it is and where. Ask about it separately: say what is in it, and that nothing brings it back. Delete it only after a yes to exactly that.

## Everything off one computer

When the computer stays in the repository and is to have nothing: on its card write `"sets": []`, and take away `plugins`. `plan`, a yes, `up`. Each plugin takes itself off, and its data stays, as above. The cards of areas stay as long as `works_for` names them.

## A computer goes

1. Ask what on it has to be kept, `data` of each plugin included.
2. While it still answers: empty `sets` and `plugins` on its card, `plan`, a yes, `up`.
3. Delete the card. Take the name out of `agents_on` of the areas and out of the settings of other plugins, such as `computers` of `front-desk`.
4. The person takes it out of the private network, and out of the accounts where it was signed in. A lost computer begins here.

## A client goes

The same for each of their computers. What belongs to the client goes back, or is deleted, as was agreed with them. Ask, and do not guess.

Then delete their folder in the repository. The history of the repository keeps it, so tell the person when that matters. The skill `areas` of House Rules says what becomes of the area's card.
