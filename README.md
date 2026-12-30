# Loading Dock

Tell your coding agent which computers you have, and it sets them up for work with agents: your laptop, the small computer that is always on, a virtual machine for a client.

Install it in your agent program on the computer where you sit.

Claude Code:

```
claude plugin marketplace add krzysztofdudek/LoadingDock
claude plugin install loading-dock@loading-dock-marketplace
```

Codex. Afterwards type `/hooks` in it once, and trust the plugin:

```
codex plugin marketplace add krzysztofdudek/LoadingDock
codex plugin add loading-dock@loading-dock-marketplace
```

Copilot:

```
copilot plugin marketplace add krzysztofdudek/LoadingDock
copilot plugin install loading-dock@loading-dock-marketplace
```

Then start a new conversation and say: **Set up my computers.**

The agent looks at what is there and asks you what it cannot see. It keeps the answers in a private git repository of yours. It shows you what would change before it changes anything. What only you can do, such as signing in, it hands to you one step at a time.

- **What it can set up:** Claude Code, Codex, Copilot, T3 Code (with a second Claude profile for child threads, links between your computers and notifications on your phone), Tailscale, House Rules, Front Desk, Lawcheck, Whycheck, Caretaker, Mail Room, Engine Room (heavy commands of agents take turns, on one computer or several), Concierge (also for agents on your other computers), Records Room, the command-line tools that agents look for, a guard that stops a key on its way to a public repository, a separate Linux machine for agents on your Mac, in OrbStack, and whatever you add yourself.
- **Your files stay yours.** It never writes over a file that it did not make. It takes off what it set up, and leaves your data until you say otherwise.
- **A client's computer stays the client's.** Nothing of yours goes there unless you name it.
- **No passwords, no keys.** It refuses to run when it finds what looks like one in your repository.

## A card, and its plan

Your repository has one card for each computer. This is `Computers/Desk.json` of Marta Quill, who is invented:

```json
{ "computer": 1, "name": "Desk", "system": "linux", "works_for": ["Own work"], "sets": ["agent-programs"],
  "plugins": { "house-rules": {}, "git-guard": {} } }
```

The set `agent-programs` is Claude Code, Codex and Copilot. `Own work` has a short card of its own in `Areas/`. Before anything changes, the agent runs `loading-dock plan`. On a Desk with none of this yet it says, with the lines of Codex and Copilot cut:

```
Desk
  comes    basics: git and curl, with which the others are fetched
  comes    claude-code: Claude Code, the agent program of Anthropic
             new      claude, by the installer from https://claude.ai/install.sh
  …
  comes    house-rules: Agents keep the work of different people apart, write down what was decided, and show you a text before others read it
             new      agent plugin house-rules@house-rules-marketplace in claude, agent plugin house-rules@house-rules-marketplace in codex, agent plugin house-rules@house-rules-marketplace in copilot
  comes    git-guard: Stops an agent that is about to push a key or something private to a public repository. It guards against mistakes, not against somebody who means to get round it
             new      command ~/.oma/bin/git (before the one at /usr/bin/git, which stays)

Reached: Desk
Nothing has changed. A line with * needs the person's yes first. To do it: loading-dock up
```

## Taking it off

Tell your agent: **Take everything off Desk.** It writes `"sets": []` on the card, takes away `plugins`, shows the plan, and after your yes each plugin takes itself off.

What stays:

- The data of each plugin, until you say to delete it.
- The settings and conversations of the agent programs, and what these programs keep for themselves: `~/.claude`, `~/.codex`, `~/.copilot` and `~/.cache`.
- The cards of your areas, as long as `works_for` of the computer names them.
- What was set up with `sudo`, until you type the line that undoes it. Loading Dock prints that line.
- The folder `~/.oma/loading-dock` with what Loading Dock notes about the computer.

Loading Dock itself is a plugin of your agent program on the computer where you sit. Remove it there:

```
claude plugin uninstall loading-dock@loading-dock-marketplace
codex plugin remove loading-dock@loading-dock-marketplace
copilot plugin uninstall loading-dock@loading-dock-marketplace
```

## Where it stands

This is a prototype. Its tests run on Linux and on GitHub's Macs. So far its maker alone uses it, on a Mac and three computers with Linux.

How it works: [docs/design.md](docs/design.md). To report a fault or send a change: [CONTRIBUTING.md](CONTRIBUTING.md). To report a security fault: [SECURITY.md](SECURITY.md).
