---
name: set-up
description: Sets up a person's computers for work with coding agents, the first time and for each computer, client or tool that comes later. Use for "set up my computers", "I want agents on my laptop and on my server", "I have a new client", "add this computer", "put the same on all my machines", and when somebody has installed Loading Dock and asks what now.
---

# Set up

The person in front of you may never have programmed. They say what they want, and you do the rest. Tell them what they get, not which file you write.

**How it works.** One private repository of the person says what stands on each of their computers. You work on the computer where they sit. From there one program sets up all the others over ssh. The others need no copy of the repository.

**The program** lies beside the skills: `sh "<the folder of this file>/../../programs/loading-dock"`. Below it is called `loading-dock`. Type it in the repository.

| | |
|---|---|
| `loading-dock plan [computer]` | shows what would change, and changes nothing |
| `loading-dock up [computer]` | does it, and says of each plugin: works, broken or waits |
| `loading-dock check [computer]` | looks, and changes nothing |
| `loading-dock up <computer> <signs>` | also puts the new thing in the place of what `plan` calls `other` with these signs |
| `loading-dock takes <computer> [signs]` | for a tool that laid the same things there before: what Loading Dock takes over, one thing a line |

## 1. Look, before you ask

- `~/.oma/loading-dock/config/repository` names the person's repository, when there is one already. Then go on with it, and skip what is settled.
- This computer: its system, its agent programs, whether they are signed in, rules that somebody wrote (`~/.claude/CLAUDE.md`, `~/.codex/AGENTS.md`), cards in `~/.config/areas`.
- Others: `~/.ssh/config`, `~/.ssh/known_hosts`, `tailscale status`. Try each with `ssh -o BatchMode=yes <name> uname -a`. That starts a virtual machine that is off, as one of OrbStack (`ssh -G <name>` names it), so ask before you try such a one.

## 2. Ask what no computer shows

Two rounds, each one message with at most two questions, and with what you would do. Ask both, also when a file seems to answer.

1. **First:** Which computers are there, and which one is always on? Whose work is done on each? A client's work whose things must stay apart needs a computer of its own. A virtual machine is enough.
2. **Second, before you write or plan anything:**
   - What must every agent of theirs know or keep to, beside what you found in their files (say what that is)? Does it go to a client's computer too?
   - What else should Loading Dock bring? Give this short list in plain words, with your advice at each. The person picks.
     - one page where agents put their questions, and the person answers when they like. From the phone too, when a computer is always on
     - a common way of working (House Rules): whose work is whose, what was decided, a yes before others see a text. Advise it when a client's work is kept apart
     - Mail Room, when agents work on another computer than theirs: a page or a sign-in opened there comes up where they sit, and files go both ways
     - T3 Code, one window for the agents on all computers
     - other agent programs, such as Codex and Copilot, when they use or pay for one
     - the commands that agents look for, on each computer, with PDF and Office files as text and a look at Docker. Advise it
     - a private network between their computers and phone (Tailscale)

Every plugin takes `agents`, the agent programs it reaches. Offer it when one of their programs is in daily use and a plugin was never tried in it, or when they want something in one program only.

The agent programs can also be set: work without asking, model, effort, conversation length, memory. Ask only when the person says what they want of them, or a computer is to work with nobody at it.

"I left out", said after a plan, never takes the place of asking. A question that they pass over is named at the end, with what you left out for it.

## 3. Open the way to each computer

Take the first that works. For a client's computer, ask in the same message whose account its agent program uses there.

1. **A sign-in over ssh that exists.** Virtual machines often bring one.
2. **The private network.** With Tailscale on both, the other computer has a name. It still needs the key, by 3 or 4. Tailscale can sign in by itself (`--ssh`), but asks in the browser again and again, and then nothing here gets through.
3. **T3 on both.** An agent there writes the public key of this computer into `~/.ssh/authorized_keys`. Ask the person first.
4. **One line** that the person pastes there:
   `mkdir -p -m 700 ~/.ssh && echo '<the public key>' >> ~/.ssh/authorized_keys && chmod 600 ~/.ssh/authorized_keys`

- No key here yet: `ssh-keygen -t ed25519 -N '' -f ~/.ssh/id_ed25519`. The program cannot type a password for a key, so it has none, or lies in an ssh agent.
- Give the computer a short name in `~/.ssh/config`, and write that name on its card as `reach`.
- Type `ssh -o StrictHostKeyChecking=accept-new <name> true` once. The program refuses a computer that ssh has never seen.
- A separate machine for agents in OrbStack on a Mac is made and set up as `Plugins/orbstack-machine/Agent.md` says.
- A Mac lets nobody in before the person turns on Remote Login, in System Settings, General, Sharing.

**When none works,** an agent on that computer does the work, with Loading Dock and a copy of the repository there. For a client's computer copy only the client's folder. Leave `reach` off its card. Here it is then named as not reached. Say so, and never that it works.

## 4. Write the repository

[The repository.md](The%20repository.md) shows every file whole, and the list of what can be set up. Read it before you write one.

What they want on another computer, a rule above all, becomes a plugin of theirs (skill `write-a-plugin`). Never write it there by hand. A rules file that they have stays as it is.

Make it a git repository in the person's home, such as `~/Dock`, and a private one on their git host when they have an account there. It holds no password and no key. `loading-dock` refuses to run while it finds one. When git knows no name, give this folder alone one (`git config user.name` and `user.email`, without `--global`).

The first time it asks which computer you are on, and prints the line to type. Type it only when the name is right: whatever that card says, a client's too, is then set up here.

When the computer where they sit is not to be set up, nothing writes down where the repository is. Do it yourself, typed in the repository: `mkdir -p ~/.oma/loading-dock/config && pwd > ~/.oma/loading-dock/config/repository`.

## 5. One plan, one yes

Read `Plugins/<name>/Agent.md` of each plugin that you chose. It lies beside `programs/`, and says what the person needs before, such as an account.

A plugin that changes the system never comes with a set: `tailscale`, `docker`, `watched-files`, `awake`, `orbstack-machine`, `agent-desktops`, and any that says `changes_system`. Offer it for one computer, say what it changes, and after a yes write it on that card under `plugins`, as `"docker": {}`. `plan` names each one that a set holds and that it leaves out.

`git pull` first, when it has a host. Type `loading-dock plan`, and tell them in plain words what comes on which computer. The first time ask one yes for the whole. Later a yes is needed only at a line with `*`: something goes, changes the system, costs money, opens to other computers or lets an agent work without asking. `up` refuses to do that before a `plan` has shown it.

Their own terminal on each computer will find the commands of Loading Dock too, after their own: say so, and that they can refuse it.

What stands there already, `plan` calls `same` or `other`. What is the same is taken over: Loading Dock looks after it, and takes it away with the plugin. Say so. What is other stays, and its whole plugin waits. A program that they installed is `used`: it stays theirs, also when the plugin goes, and is not renewed here. With a sign behind it, ours can stand in for it: offer that when they leave the tool that brought it. Theirs stays, and their own terminal still finds it first. A service that is the same goes on without a new start.

**For each thing that is `other`** tell the person in plain words what they have there now, what would come, and what differs. Then they choose:

- **Keep theirs:** take the old content into the repository, and `plan` calls it the same.
- **Take the new one:** behind the name stands a sign, such as `[4f1c09]`. Type `loading-dock up <computer> 4f1c09`, with the sign of each thing they said yes to and no other. Theirs is kept on that computer, and comes back when the plugin goes. Where it cannot come back, `plan` says so: tell them before they answer.
- **No sign:** Loading Dock does not touch it. `plan` says why. Move it away with them, or leave the plugin out.

"Its value is not shown" means a password or a key may be in it. Say that it would be replaced, and never print it to compare. A sign fits only what `plan` showed. When `up` says that nothing has it, something has changed since: `plan` again, and ask again about what is new.

**When another tool laid it,** such as a script for dotfiles, two would write the same files. Keep this order for each computer:

1. `loading-dock plan <computer>`, until nothing is `other` that should come over, but for what the person said yes to.
2. `loading-dock takes <computer>`, with the signs of those: that is what the other tool has to let go. Each line has `will` or `did`, the kind, the place and the plugin.
3. Make the other tool stop laying these **without taking them off**. Many delete what they no longer lay, or stop its service: read how it does that before you change it. A `line` is one that it wrote without the marks of Loading Dock, and that one it does take out.
4. `loading-dock up <computer>`.
5. One run of the other tool, then `loading-dock check <computer>`. "Somebody has changed" or "is gone" means that it still lays or deletes something.

Cards of areas in `~/.config/areas` move to `~/.oma/areas` when the repository has the same ones. Different ones stay, and `plan` and `up` name them. When the card of the computer names no area, all stay as they are.

## 6. Do it

Commit the repository, and push it when it has a host: `up` does nothing with what is not committed. Then `loading-dock up`. The first time it fetches large programs, some minutes for each computer, so start it in the background if your tool stops long commands. After a cut type it again.

**`broken`** is for you. The line says what mends it.

**`waits`** is for the person, most of the time. A step that somebody else has to do, such as a client signing in with their own account, is told as theirs. Give the person one step at a time, the private network first, and look with `loading-dock check` after each.

- They type on another computer from where they sit: `ssh -t attic '~/.local/bin/claude auth login'`. Over ssh the folder `~/.local/bin` is not searched, so write it out.
- Where `ssh attic sudo -n true` works, you can type a line with `sudo` yourself. Say so before.
- Never let a password, a key or a code into the talk. Ask for one only in a private window of T3, or give the person one line for their own terminal.
- On a Mac new terminals may not find what lies in `~/.local/bin`. Then the person's `~/.zprofile` needs the line `export PATH="$HOME/.local/bin:$PATH"`.

Speak of git only when something could be lost. Tell the person what works, what still waits for them, and which computer was not reached. The first conversation of each day here looks at all computers, and the next one hears of it when something is broken.
