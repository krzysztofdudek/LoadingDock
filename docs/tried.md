# Loading Dock: what was tried

This page is there so that nobody tries the same again, and so that everybody sees what nobody has tried. Why something was decided stands in [decisions.md](decisions.md).

## What the tests run

| | |
|---|---|
| `test/run` | everything, with invented tools. `test/desktops` holds the tests in Python for the desktops |
| `test/real` | the real thing on Linux: ssh between three users of one container, systemd, the makers' installers, Claude Code, Codex, Copilot, T3, House Rules, Front Desk with a page on its own computer, the release of Engine Room with a queue on its own computer, a job, a cut, another version and back, a restart |
| `test/mac` | the same between two users of one Mac of GitHub, with launchd, and without T3, a client's computer, a cut and a restart |

## Tried by hand

Each of these ran once, with the version named. None of them is in a test with the real program.

### T3 0.1.18, in a throwaway container

- **Links.** Two servers, and `link.sh` with an invented ssh between them. A link was made, and a good one was left alone. Named with a reason: a T3 that does not run, an address or a computer that does not answer, a policy that forbids links.
- **`t3 pair --tailscale`,** with an invented Tailscale. It calls `tailscale serve --bg --https=443`, and the port stays after a restart. It refuses a port behind which something else answers, and takes one behind which nothing does.
- **`t3 service install` beside a server that ran,** with systemd and the launch script of the T3 app. The server went on. After a restart the service served in its own cgroup, and the script used it. The source says the same (`packages/ssh/src/tunnel.ts`, `apps/server/src/serviceLauncher.ts`): the launcher asks every 30 seconds whether the other server is gone.
- **`claudeWorker`,** with an invented `claude` in a real thread. Its process went on through an `up` that changed nothing, one after a change of `claudeAgent`, and one without a plan. It ended with each `up` that a plan had announced so.
- **`more`.** T3 rejected three wrong fields.

### Agent programs

- **Claude Code 2.1.358** has one marketplace of a name for all scopes. When that is led to another folder, the projects read that folder from then on. When it is removed, the plugins of the projects are uninstalled.
- **A new version of an agent plugin,** without a sign-in, in throwaway homes. The plugin of a marketplace folder went from one version to the next as `fetch` renews it, and House Rules from 0.1.1 to 0.1.2 through `up`. What was looked at is what the next conversation loaded: what its hook printed, and for Copilot also what an invented model was told.
  - Claude Code 2.1.240, 2.1.331 and 2.1.358 and Copilot 1.0.129 loaded the new version as soon as the folder had it, before any command. Copilot did so also in a new conversation of a process that ran from before.
  - `claude plugin install` left the old version in `installed_plugins.json` and in the field `version` of `claude plugin list --json`. `claude plugin update` renewed it.
  - Copilot 1.0.40 had a copy, and `copilot plugin install` renewed it. 1.0.129 passes over such a copy.
  - Codex 0.180.0 listed the old version until `codex plugin add`, which also renews a copy of the same version, and passes over a link beside it.
  - `claude plugin install`, `copilot plugin install` and `codex plugin add` each switched on a plugin that was switched off.
  - `copilot plugin uninstall` leaves the plugin in its settings as switched off.
- **Codex 0.180.0, with an invented model and `agent-desktops`:**
  - It starts one server for each conversation, also for two in one folder, for a fork and for a helper, although its feature `mcp_connection_sharing` is on. So a helper has a desktop of its own.
  - The environment names no conversation. Each call brings `_meta.threadId`.
  - The server runs outside the sandbox, and reaches the socket in `/tmp` and the display also with `read-only` and `workspace-write`.
  - Codex asks before each tool, and with `ask` false it does not. With the sandbox on and `approval_policy` `never` it refuses the call.
  - The picture goes into the next request to the model.
  - The server ends when the conversation is archived or Codex ends, also when it is killed. It does not end when a client only stops to listen. Then the 2 hours without a call count.
- **Antigravity and Grok Build, without a sign-in, on Linux:** their installers, and their commands for plugins.

### Plugins with the real program

- **`orbstack-machine`, OrbStack 2.3,** on a throwaway machine: a new machine, a restart, a build with Docker, and all of it off again.
- **`caretaker` and `mail-room`,** installed by their own `install/up` in a container with systemd and Claude Code. They were taken over as they ran, Caretaker was renewed from 0.1.0, and both were taken off.
- **`mail-room`,** in throwaway homes with invented services and ssh: both sides up, connected, and off again.
- **`engine-room`, 0.6.0 and 0.6.1,** in a container with systemd, ssh and Claude Code.
  - Built from source: two computers with one queue, and the line of the key. A job ran on the other computer and went on while the queue was renewed. One installed by hand was taken over with its queue running. All were taken off and named again.
  - From the releases on the web: up, a second up that changed nothing, check and off. An off was cut before the installer began, with a job after it.
- **`records-room`, 0.1.0 and 0.1.1,** in a container with systemd and an empty archive. 0.1.0 of an older Loading Dock was renewed to 0.1.1, which waited for the passphrase. A second up changed nothing, and off was refused. After its own `--back` to 0.1.0, `up` waited for a plan. 0.3.0 was packed on Linux, in an empty home with the Node 24 of nodejs.org and its npm: 8 seconds, 172 MB, its commit in the build, and nothing of npm left in the home. 0.2.1 was packed the same way without reaching a registry. With a registry that does not answer npm gave up after 73 seconds. Its real writer, started alone in an empty home, wrote `smaller` at the first passphrase, and left a `whole` that stood there before. Nobody has packed 0.3.0 on a Mac, or installed what was packed here.

### git

git 2.13 was tried on GitHub: a commit came alone, and a history came with its files. By its own notes git brings a commit alone from 2.5 on, and a history without the files from 2.17 on. An older one brings more, and all else is the same.

## Read, and not tried

**Copilot and the tools of `agent-desktops`,** from [its changelog](https://github.com/github/copilot-cli/blob/main/changelog.md) up to 1.0.129 and its reference for plugins and commands:

- It reads `mcpServers` out of `.claude-plugin/plugin.json` (1.0.10) and starts local servers once for each session (1.0.106). It gives them `COPILOT_AGENT_SESSION_ID` (1.0.29) and ends them with the session (1.0.43).
- It hands the pictures of tools to a model that can see. It asks before a tool unless that was allowed.
- `/clear` keeps the servers (1.0.12), and a switch of the session does not start them anew (1.0.78). Nothing says that a call names its session, so a desktop may go on into the next conversation of the same window.
- With its sandbox on, local servers run inside it and may not reach the socket.
- Its reference calls the field `tools` of a server required. Its changelog says that all tools count without it (0.0.404).
- A call has 30 seconds. What a helper gets is not written there.

**`programs/machines.sh`, from what others saw on a Mac:** the process `vmgr` is gone once the person has switched OrbStack off, and `orbctl list` says which machine runs. The tests have an invented `pgrep` and `orbctl`, and the real `ssh -G` with settings like those of OrbStack.

## Never tried

- The look at a machine of OrbStack on a real Mac: the whole command line of `vmgr`, what `ssh -G booth@orb` shows, the columns of `orbctl list`, and what `orbctl default` prints.
- Concierge and Mail Room beside a machine of OrbStack that is off, on a real Mac: that `there` and `look` say the truth from their services, and that nothing wakes the machine for a day.
- OrbStack's `docker` with the context `desktop-linux` while OrbStack is off: whether it starts OrbStack.
- Antigravity after a sign-in: whether a conversation finds the skills and keeps the settings.
- Grok Build after a sign-in: whether a conversation finds the skills, keeps the settings and runs a hook.
- `agent-desktops` with a real Copilot.
- The program of `awake` for a closed Mac laptop.
- A Mac that somebody uses, and the windows that macOS opens for a person.
- `claudeWorker` and its hook in a real child thread, a link of T3 between two real computers, and notifications on a phone.
- A real private network, and so a second computer that asks on Front Desk.
- Taking over a Caretaker, Mail Room or Stenographer that somebody installed by hand on a Mac.
- Engine Room on a real Mac, and between two real computers. `test/real` has one computer with the release of the public list.
- A conversation that starts with what the daily look found.
