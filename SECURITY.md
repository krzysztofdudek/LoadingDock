# Security

## Report a fault

Report it privately: [report a vulnerability](https://github.com/krzysztofdudek/LoadingDock/security/advisories/new). Please do not open a public issue for it. Say what you did, what happened, the version and the system, with invented names, addresses and keys.

## What Loading Dock may do on a computer

- It runs as you. It reaches your other computers over your own `ssh`.
- It never asks for the rights of an administrator itself. Where something needs them, it prints the line to type. Where `sudo` on a computer asks for no password, your agent can type such a line, and says so first.
- Some of those lines bring what then runs as root. `awake` does so for a closed Mac laptop.
- The plugins that you write, and those that a client's set names with `"from": "own"`, run as you on the computer they are set up on. So do the plugins in a client's folder, on that client's computers. Read a plugin before you use it.
- It refuses to run when it finds what looks like a password or a key in your repository. The search goes by patterns and can miss one.

## What is pinned, and what is not

A plugin of the public list names what it brings by a commit, or by an archive with its sum. A push to another repository changes no computer by itself.

Not pinned:

- The agent programs, T3 and Tailscale come by their makers' installers, which bring the newest version. They renew themselves or are renewed by their makers' own ways.
- Packages of your system and of Homebrew come as your package manager gives them.

A newer Loading Dock comes through your agent program. It brings newer versions of the public plugins, and they wait until somebody types `up`.
