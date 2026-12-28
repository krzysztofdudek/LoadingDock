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

- **What it can set up:** Claude Code, Codex, Copilot, T3 Code (with a second Claude profile for child threads, links between your computers and notifications on your phone), Tailscale, House Rules, Front Desk, the command-line tools that agents look for, a guard that stops a key on its way to a public repository, a closed machine in OrbStack for agents (parts of it from [t3os](https://github.com/pingdotgg/t3os) by T3 Tools Inc., MIT, and from [the fork](https://github.com/krzysztofdudek/t3os) by Krzysztof Dudek), and whatever you add yourself.
- **Your files stay yours.** It never writes over a file that it did not make. It takes off what it set up, and leaves your data until you say otherwise.
- **A client's computer stays the client's.** Nothing of yours goes there unless you name it.
- **No passwords, no keys.** It refuses to run when it finds what looks like one in your repository.

This is a prototype. Its tests run on Linux and on GitHub's Macs. Nobody has yet used it on a Mac of their own.

How it works: [docs/design.md](docs/design.md).
