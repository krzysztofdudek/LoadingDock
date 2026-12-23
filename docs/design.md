# Loading Dock: design

(not built yet)

Loading Dock sets up your computers from a map and keeps them working. The map is a private repository of yours. It says which computers you have, what stands on each of them and whose work is done there. Loading Dock is a program for the terminal. It has no window of its own.

It is for somebody with more than one computer. With it you can:

- set up a new computer from nothing;
- see what will change before it changes, and go back afterwards;
- find everything that only you can do in one list, and have the rest go on without you;
- ask whether everything works, and be told what nobody could look at;
- keep a client's work on the client's computer, and have that tried from outside;
- hear of a fault without having to ask.

Everybody on this page is invented, and so is what happens to them. Marta Quill restores old sound recordings. She has a laptop, `Desk`, and a small computer that is always on, `Attic`. In March a client comes, Tallow Street Radio, and with it a third computer, `Booth`. Edwin Thistle is a friend of hers with computers of his own. `example.com`, `example.net` and `example.org` stand for real addresses.

Marta asks an agent for almost everything and reads what it shows her. The agent types the commands. It cannot type a password, click in a window or sign in anywhere. Each output is written for both of them, and there is no second form for programs.

## Contents

1. [The words and the commands](#1-the-words-and-the-commands)
2. [The first five minutes](#2-the-first-five-minutes)
3. [A new computer from nothing](#3-a-new-computer-from-nothing)
4. [The map](#4-the-map)
5. [A client comes](#5-a-client-comes)
6. [What a plan promises](#6-what-a-plan-promises)
7. [Works, broken, waits](#7-works-broken-waits)
8. [Something was changed by hand](#8-something-was-changed-by-hand)
9. [Newer versions, a failure halfway, and the way back](#9-newer-versions-a-failure-halfway-and-the-way-back)
10. [A computer falls asleep in the middle](#10-a-computer-falls-asleep-in-the-middle)
11. [Day by day](#11-day-by-day)
12. [Making room](#12-making-room)
13. [Something leaves](#13-something-leaves)
14. [A second person](#14-a-second-person)
15. [What else it may say](#15-what-else-it-may-say)

How to write a brick is a page of its own: [For the author of a brick](<for the author of a brick.md>).

---

## 1. The words and the commands

| Word | What it is |
|---|---|
| map | Your private repository with the cards. |
| card | One file about one computer, or about one area. |
| area | Work that is kept apart from the work of others: your own, or that of a client. |
| brick | Something that is set up on a computer. A brick says itself how that is done and how to see that it works. |
| lead | A standing conversation with an agent that looks after one area. |
| role | What a brick does on this computer. One keeps the copies, another sends them. |
| plan | A list of what will change, with a number. Making one changes nothing. |
| step | Something that only you can do. It has a number too. |
| door | A place where a brick lets other computers in. |
| wall | What a computer has when its doors refuse everybody who may not come in. Another computer has to try it. |

The command is `loading-dock`. `dock` would be shorter, but on a Mac that is the bar with the icons, and it looks like `docker`.

There are ten commands. This is what it prints without any:

```
$ loading-dock
Loading Dock 1.0.0 sets up your computers from your map and keeps them working.

Look
  check [computer]     what works, what is broken, what waits for you
  step [number]        what only you can do; with a number, do it now
Plan: these change nothing and end with a number
  plan [computer]      what has to change so that the computers are as the map says
  refresh [brick]      newer versions
  back [number]        versions, settings and rules as they were before a plan
  tidy [computer]      what can go to make room
Do
  do <number>          do that plan
Begin
  start [address]      a new map, or the one you already have
  join                 let a computer into a map; "step" gives you the whole line
For the author of a brick
  brick <folder>       is this brick right?
```

There are no options. When a plan leaves something to you, it gives it a letter, and the answer goes with the number: `loading-dock do 5 A=keep`.

Every command ends with one of four numbers, so that an agent notices even when it skips the text:

| Ends with | Means |
|---|---|
| 0 | Done, or everything works. A plan that was made ends with 0 too. |
| 1 | Something is broken, or a plan was not done to its end. |
| 2 | Nothing is broken. A thing or a step waits for you. |
| 3 | Refused. Nothing was changed. |

---

## 2. The first five minutes

Tuesday, 2 March 2027. Marta works on Desk with Claude Code. She has no map, and Loading Dock is not there.

> **Marta:** I'd like Loading Dock to look after my computers. The page is example.com/loading-dock.
>
> **Agent:** I'm putting it on this Mac now. It changes nothing else until you have seen what it would do.

```
$ curl -fsSL https://example.com/loading-dock/install | sh
Loading Dock 1.0.0 is in ~/.local/bin. One line in ~/.zshrc lets new windows find it. Nothing else has changed.
Next: ~/.local/bin/loading-dock start

$ ~/.local/bin/loading-dock start
There was no map on this computer, so there is a new one: ~/Map, for Marta Quill.

  Map.json                   which bricks, and in which version
  Computers/Desk.json        this Mac
  Areas/Own work/Area.json   your own work: agents work on it on Desk, and nobody else sees it

Next, to see what Desk would get: loading-dock plan
```

In every new window the name alone is enough.

`start` asks no questions. It writes what it can see: the name of the Mac, its system, and the name on the account. The agent corrects what is wrong. The new map names Claude Code as the agent program. If you use another one, put its brick in place of `claude-code` in `Map.json` before the first yes.

```
$ loading-dock plan
Plan 1 · Tuesday 2 March 2027, 10:09 · Desk
Map: 3 files, new and not saved yet. They are saved when you do this plan.
  Map.json, Areas/Own work/Area.json, Computers/Desk.json

Desk
  changes   claude-code 2.1.340 -> 2.1.355    it was here already, set up by hand
  new       house-rules 1.1.0
  new       lawcheck 0.2.0
  new       rules for agents, 3 parts: House Rules, Loading Dock, Lawcheck. With A=keep 4: Marta Quill
  new       cards on it: Own work
  new       1 background job: tidy, every day at 04:00 or when Desk wakes. Its first run only makes a list.
  new       a small app, Loading Dock in ~/Applications, because macOS takes notifications only from an app
  new       Loading Dock looks at Desk every 10 minutes, with the rights of your account

You choose
  A  ~/.claude/CLAUDE.md is here already: 14 lines, written by hand.
     Claude Code on Desk is to read one file, put together from the parts.
       A=keep      the 14 lines become your own part, Person/Rules.md in the map, and go to all your computers
       A=replace   the 14 lines go; for 30 days they lie in the folder of this plan
     Without an answer the file stays as it is, and the new rules do not reach Claude Code.

Only you can do this, after your yes
  1  give the map a private place
  2  say whether a message reaches you

Waits for your yes: it has a choice (A) and two steps for you.
Nothing has changed yet. The plan is good until tomorrow, 10:09.
To do it: loading-dock do 1 A=keep   or   loading-dock do 1 A=replace
```

House Rules tells agents how to work, and says what stands on a card. Lawcheck holds the files of a repository against the rules written down in it.

> **Marta:** Yes. And keep my lines, I need them.

```
$ loading-dock do 1 A=keep
Plan 1 · Desk

  10:12  The map   saved, 4 files
  10:12  Desk      claude-code 2.1.340 -> 2.1.355     works
  10:13  Desk      house-rules 1.1.0                  works
  10:13  Desk      lawcheck 0.2.0                     works
  10:13  Desk      rules for agents, 4 parts          works, read by Claude Code
  10:13  Desk      background job: tidy               works; 12 things are on its list, 19 GB. Nothing went.

Plan 1 is done. 6 of 9 things work, 0 are broken, 3 wait for you:
the two steps below, and the wall of Desk, which nobody can try until a second computer joins.
Tidying at night begins on Desk after your yes to its list: loading-dock tidy Desk

Only you can do this
  1  The map: give it a private place
     The map is only on Desk. If Desk is lost, the map is lost with it.
     Make an empty private repository where you keep your code, and give this key the right to read and write it:
       ssh-ed25519 AAAAC3NzExampleOnlyDesk Loading Dock on Desk
     Then type, with its address:
       loading-dock step 1 <address>
     Done when the map is there and nobody can read it without a key.
     Waits for it: a second computer.

  2  On Desk: say whether a message reaches you
     macOS asks whether Loading Dock may show notifications. Allow it. A notification then shows one word.
       loading-dock step 2 <word>
     Done when the word is right.
     Waits for it: nothing. Until then you hear of a fault only when you ask.
```

Marta does both and tells the agent the word.

```
$ loading-dock step 1 git.example.com/marta/map
The map is at git.example.com/marta/map. It was asked for without a key and refused, as it should be.

$ loading-dock step 2 pelican
That is the word. A message from Desk reaches you.
```

If anybody can read that repository, step 1 refuses, and the map stays on Desk.

---

## 3. A new computer from nothing

### What has to be there first

Your computers have to reach each other wherever they are. For that you need a private network, one that gives each computer a name, with a certificate so that a browser trusts it, and lets nobody else in. Loading Dock does not make one and does not choose one for you. You put the network's own program on each computer, and you let each of them in on the network's own page. Your phone needs it too, because Front Desk, the page where agents ask you, opens only inside that network. With one computer you need none of this.

Marta has such a network, with Desk and her phone in it. There Attic will be `attic.example.com`.

> **Marta:** Now the little computer in the attic. It has a fresh Linux on it and nothing else. I want to see questions from you on my phone, and my recordings and notes should be copied there at night. And one conversation there should look after my own work.
>
> **Agent:** That is Front Desk on Attic, Night Copy between Desk and Attic, and a lead for Own work. I'm writing it into the map.

Front Desk is a page where agents put their questions to you, and where you answer them. Night Copy copies folders to another computer. It is invented for this page, and so is the brick `virtual-machines` further down.

```
$ loading-dock plan
Plan 2 · Tuesday 2 March 2027, 10:46 · Attic, Desk
Map: 4 files changed since plan 1 and not saved yet. They are saved when you do this plan.
  Map.json, Areas/Own work/Area.json, Computers/Attic.json, Computers/Desk.json

Attic     has not joined yet, so nobody has looked at it. This plan takes it for empty.
          What is found there stays as it is, and the next plan asks you about it.
  new       Loading Dock as a service of the system. It keeps all rights on Attic after you have typed your password.
            It answers only the computers that work for you alone, and looks at Attic every 10 minutes.
  new       your whole map, with the cards of all areas; for agents there, the card of Own work
  new       claude-code 2.1.355
  new       front-desk 1.4.0    serves    opens door 7400, for you
  new       house-rules 1.1.0
  new       lawcheck 0.2.0
  new       night-copy 1.3.0    keeps     opens door 7410, for Desk
  new       rules for agents, 6 parts: House Rules, Loading Dock, Front Desk, Lawcheck, Night Copy, Marta Quill
  new       2 background jobs: tidy, at 04:00; night-copy reading back, at 05:00

Desk
  new       night-copy 1.3.0    sends     ~/Recordings and ~/Notes
  changes   rules for agents, 4 parts -> 5: Night Copy is new
  new       1 background job: night-copy sending, at 02:00 or when Desk wakes
  new       Loading Dock on Desk answers Attic, inside your private network. Until now it answered nobody.

Only you can do this, after your yes
  3  let Attic into your private network
  4  let Attic join: paste one line there and type your password on Attic
  5  give Attic a key to your map at git.example.com
  6  sign in to Claude Code on Attic
  7  the key of your storage at example.net, for night-copy on Attic
  8  open the first message on Front Desk

Waits for your yes: it has six steps for you, opens two doors and keeps all rights on Attic.
Nothing has changed yet. The plan is good until tomorrow, 10:46.
To do it: loading-dock do 2
```

Every plan has these `Map:` lines and the last two. From here on this page leaves them out. The line above the two says whether the plan waits for a yes (part 6).

One yes is enough for a new computer. What waits for a step goes on by itself when the step is done. A plan is done when each of its lines is done. A step that holds up none of them may still be open then.

```
$ loading-dock do 2
Plan 2 · Attic, Desk

  10:49  The map   saved, 4 files
  10:49  Attic     has not joined yet. Everything on it waits for steps 3 and 4.
  10:49  Desk      night-copy 1.3.0, sends             waits for night-copy on Attic

Plan 2 is not done yet. It goes on by itself after step 4.

Only you can do this: 2 now, 4 when Attic has joined
  3  On Attic: let it into your private network
     Put your network's program on Attic and sign in there, as you did on Desk. Its name there has to be: attic
     Done when Attic answers to that name.
     Waits for it: step 4.

  4  On Attic: let it join
     Sit down at Attic, or open a terminal on it the way you do today, and paste this line:
       curl -fsSL https://example.com/loading-dock/install | sh -s -- join Attic desk.example.com 7QK4-M2XD
     It asks for your password on Attic.
     The line works once, until 11:49. For a new one: loading-dock step 4
     Done when Attic has joined.
     Waits for it: everything on Attic, and night-copy on Desk.
```

This is what Marta sees on Attic:

```
$ curl -fsSL https://example.com/loading-dock/install | sh -s -- join Attic desk.example.com 7QK4-M2XD
Loading Dock 1.0.0 is in ~/.local/bin. One line in ~/.profile lets new windows find it.
This computer: Linux, 4 cores, 8 GB of memory, 412 GB free. Nothing was found that the plan does not know.
Your password on Attic, nothing is shown while you type:
Attic has joined the map of Marta Quill. The rest goes on by itself. You can close this window.
```

Loading Dock keeps the password nowhere. What stays is the service that the plan named.

### Only you can do this

`loading-dock step` shows the one list there is. It covers all computers.

```
$ loading-dock step
Only you can do this: 4 things. Everything else goes on without you.

  5  At git.example.com: give Attic a key to your map
     Let this key read and write git.example.com/marta/map:
       ssh-ed25519 AAAAC3NzExampleOnlyAttic Loading Dock on Attic
     Done when Attic has read the map there.
     Waits for it: the map on Attic.

  6  On Attic: sign in to Claude Code
     Open https://example.com/activate in any browser and type RWPB-6142.
     The code works until 11:13. For a new one: loading-dock step 6
     Done when Claude Code on Attic answers.
     Waits for it: agents on Attic, and the look whether they read the rules.

  7  For Attic: the key of your storage at example.net
     Open a terminal window of your own on Desk. Do not let an agent type this:
       loading-dock step 7
     It asks for the key and sends it straight to Attic.
     Done when example.net accepts the key.
     Waits for it: the second copy of your recordings. The first one works without it.

  8  On your phone or on Desk: open the first message on Front Desk
     Open https://attic.example.com:7400. The message says "Loading Dock reaches you here".
     Done when you have opened it.
     Waits for it: nothing. Until then messages come as notifications on Desk.
```

Loading Dock looks every minute whether a step is done, so nobody has to tell it. Some steps leave nothing to see, such as ending a key at somebody else's. Those end with a line for saying so, `loading-dock step 12 done`, and the answer is `Written down: step 12 was done on 5 April.`

A sign-in whose page opens in the browser on Desk also works when the program runs on Attic. Loading Dock brings the browser's answer back to Attic.

### A secret when an agent types the commands

The agent tries step 7:

```
$ loading-dock step 7
Refused: this asks for a secret, and an agent typed it. The agent would see the answer. Nothing was asked.
Ask Marta Quill to open a terminal window on Desk and type there: loading-dock step 7
```

In Marta's own window:

```
$ loading-dock step 7
The key of your storage at example.net, for night-copy on Attic.
You find it there under Account, Keys.
Key, nothing is shown while you type or paste:
example.net accepts it. The key is on Attic, and only night-copy can read it there.
It is not on Desk and not in the map.
```

Loading Dock refuses when it sees an agent, and when it cannot tell. It cannot always see one: an agent that runs under your account can open a window for itself, and then it looks like you. This stops an agent's mistake. An agent that wants to get round it can. If you are refused yourself, open a new window by hand and type the line there.

No output repeats a key. If Marta pastes one into the conversation by mistake, the agent tells her that it has seen it and that she needs a new one. To replace a key she types `loading-dock step 7` again.

### Afterwards

The storage key came last, at 11:06. With it plan 2 was done, and 19 of 19 things worked. Then Marta opened a conversation on Attic with the title `Own work • Lead`, the one that the card names. `loading-dock check` shows all computers (part 7). With a name it shows every thing on that one:

```
$ loading-dock check Attic
Tuesday 2 March 2027, 11:21 · looked at 9 of 9 things
Attic, as plan 2 left it, 2 March. The map has not changed since.

  claude-code 2.1.355           works   3 of 3 looks
  front-desk 1.4.0     serves   works   4 of 4 looks
  house-rules 1.1.0             works   2 of 2 looks
  lawcheck 0.2.0                works   2 of 2 looks
  night-copy 1.3.0     keeps    works   3 of 3 looks; a copy was read back at 10:57
  rules for agents              works   6 parts, read by Claude Code on 2 March
  background jobs               works   2 of 2: tidy, night-copy reading back
  room                          works   391 GB free, the card asks for 30; nothing clogs it
  the wall                      works   2 of 2 doors, tried from Desk at 11:06

9 work, 0 are broken, 0 wait for you.
```

Typed again, `plan` says `Nothing to do. Looked at 19 of 19 things: Attic and Desk are as the map says.` A second run changes nothing.

### By kind of computer

| Computer | Only you can do this |
|---|---|
| A server | Let it into your network, paste the line, type your password once, give it a key to the map. |
| A Mac | The same, sitting at it. Then click what macOS asks. Each window is a step that names the button (part 14). |
| A virtual machine on one of your computers | Let it into your network. The brick `virtual-machines` puts the network's program on it, and the page of that brick names the networks it knows. Then it joins by itself, however long you took (part 5). |
| A computer that was used before | The same. What is found there becomes the next plan (part 14). |
| An account without an administrator's rights | The same, without a password. What fits into the account works: Claude Code, House Rules, Lawcheck, the rules, and jobs while you are signed in. A brick for the whole system does not, and the plan says so: `left out   front-desk: it needs an administrator`. |

Signing in to a program comes on top wherever a brick asks for it. Somebody else's computer gets a map of its own (part 14). Loading Dock does not put an operating system on a computer, and it does not support Windows.

**With whose rights.** Loading Dock works under your account as long as that is enough, as on Desk. When a brick belongs to the whole system, it asks for your password once and leaves a service with all rights, and the plan says so. From then on a plan changes the system there without your password.

---

## 4. The map

This is Marta's map on 8 March, with the client of part 5 in it. In `~/Map` lie:

- `Map.json`;
- `Computers/Attic.json`, a card for each computer. `Booth.md` beside Booth's card is that computer's part of the rules. Attic and Desk have none;
- `Areas/<name>/Area.json`, a card for each area. `Rules.md` beside it is the area's part of the rules;
- `Person/Rules.md`, Marta's own part.

`Map.json` names the bricks, where they come from and their versions:

```json
{
  "map": 1,
  "owner": "Marta Quill",
  "kept_at": "git.example.com/marta/map",
  "network": "example.com",
  "tell": ["front-desk", "Desk"],
  "loading-dock": "1.0.0",
  "with_agents": ["claude-code", "house-rules", "lawcheck"],
  "bricks": {
    "claude-code": { "from": "example.com/bricks/claude-code", "version": "2.1.355" },
    "front-desk": { "from": "example.com/bricks/front-desk", "version": "1.4.0" },
    "house-rules": { "from": "example.com/bricks/house-rules", "version": "1.1.0" },
    "lawcheck": { "from": "example.com/bricks/lawcheck", "version": "0.2.0" },
    "night-copy": {
      "from": "example.com/bricks/night-copy",
      "version": "1.3.0",
      "settings": { "Desk": { "folders": ["~/Recordings", "~/Notes"] } }
    },
    "virtual-machines": {
      "from": "example.com/bricks/virtual-machines",
      "version": "2.0.1",
      "settings": { "Desk": { "Booth": { "cores": 4, "memory_gb": 8, "disk_gb": 60 } } }
    }
  }
}
```

`network` is what the names in your private network end with. `tell` says where messages to you go (part 11). The computers it names are the ones you sit at. A door that is for you opens to them and to your phone, and to no other computer of yours. `with_agents` names the bricks that every computer gets on which agents work. They do not stand on the cards.

`Computers/Attic.json`:

```json
{
  "computer": 1,
  "name": "Attic",
  "reach": { "tailnet": "attic" },
  "system": "linux",
  "always_on": true,
  "works_for": ["Own work"],
  "holds": [],
  "reaches": ["Desk"],
  "bricks": {
    "front-desk": ["serves"],
    "night-copy": ["keeps"]
  },
  "limits": { "disk_free_gb": 30 }
}
```

The other cards have the same form. Booth's says `"reach": { "on": "Desk", "tailnet": "booth" }`, because it lives on Desk, and it works for Tallow Street Radio. Desk's says `"holds": ["Tallow Street Radio"]`, so that a file of theirs that turns up there is known as theirs.

`Areas/Tallow Street Radio/Area.json`:

```json
{
  "area": 1,
  "name": "Tallow Street Radio",
  "kind": "client",
  "recognise": {
    "computers": ["Booth"],
    "repositories": ["git.example.org/tallow/*"],
    "words": ["tallow"]
  },
  "agents_on": ["Booth"],
  "send_to": ["git.example.org/tallow/*"],
  "seen_outside": "nothing",
  "read_by": ["owner", "Booth"],
  "front_desk": "Booth"
}
```

House Rules says what all fields of a card mean: `example.com/house-rules`. Loading Dock reads these:

| Field | What Loading Dock does with it |
|---|---|
| `reach` | Finds the computer by it. `tailnet` is its name in your private network. `on` names the computer a virtual machine lives on. |
| `system`, `bricks` | Sets up these bricks in these roles, and refuses one that does not know the system. |
| `always_on` | Decides what silence means: `true`, and it is broken; `false`, and it waits. |
| `works_for`, `holds` | Brings the cards of these areas to `~/.config/areas` on the computer, each marked `works for` or `holds` in the field `here`. Beside them it writes `This computer.txt`, with the computer's name, and `Rules in place.txt`, with the rules file of each agent program, so that House Rules does not give an agent the same rules twice. |
| `lead` | Gives a fault first to the conversation with this title (part 11). On the card of Own work it is `Own work • Lead`. |
| `limits.disk_free_gb` | Warns when less is free. |
| `reaches`, `agents_on`, `read_by`, `front_desk` | Compares the cards with one another, and tries the doors from outside. |
| `seen_outside` | With `nothing`, what is inside the area's files, and their names, stays on its own computer. |
| `recognise.words` | Keeps your own lines with such a word away from the computers of other areas (part 5). |

**Where the map lies.** A computer that works for you alone may hold the whole map, and the plan that brings it says so. A client's computer never does. It gets the card of its own area.

**No password or key stands in the map.** Loading Dock looks for one each time it saves the map. It knows the usual forms of keys and can miss one. When it finds one, there is no plan:

```
$ loading-dock plan
Refused: Map.json, line 17, looks like a key. The map was not saved or sent anywhere, and there is no plan.
Take it out. A brick asks for its key in a step, and the key goes straight to the computer that needs it.
```

**A change in the map does nothing by itself.** It becomes true with the next plan, and doing a plan saves the map first. So what is on a computer can always be found in the saved map. `check` says which plan left a computer as it is, and whether the map has changed since.

---

## 5. A client comes

Monday, 8 March.

> **Marta:** Tallow Street Radio has hired me to clean up their old broadcasts. Give them a computer of their own on Desk, set up like Attic: questions, and copies at night.
>
> **Agent:** I'm writing a card for the station and one for Booth, a virtual machine.

### Two cards disagree, and one lacks something

```
$ loading-dock plan
Refused: the cards do not fit together. There is no plan, and nothing has changed on any computer.

1  Two cards disagree about who may have the things of Tallow Street Radio.
     Computers/Booth.json                   "night-copy": ["sends"]
       Booth would send copies of its folders to Attic, where night-copy keeps them.
     Areas/Tallow Street Radio/Area.json    "read_by": ["owner", "Booth"]
       Attic is not among those who may have them.
   Which of the two is right?
     The copies may go to Attic:   add "Attic" to "read_by" of the area, and the area to "holds" in Computers/Attic.json
     They may not:                 take "night-copy" out of Computers/Booth.json

2  A card lacks something: it does not say where the questions of Tallow Street Radio are kept.
     Areas/Tallow Street Radio/Area.json    there is no "front_desk"
       Front Desk is to serve on Booth.
     Add the computer that keeps them, for example "front_desk": "Booth"

Then again: loading-dock plan
```

> **Agent:** Night copies from the station would lie on Attic, among your own things. May they go there? If not, there is no copy at night.
>
> **Marta:** No. Their recordings stay on their machine.
>
> **Agent:** Then Booth gets no Night Copy, and their questions stay there too.

```
$ loading-dock plan
Plan 3 · Monday 8 March 2027, 14:20 · Booth, Desk

Desk
  new       virtual-machines 2.0.1    hosts
  new       Booth, a virtual machine: Linux, 4 cores, 8 GB of memory, at most 60 GB of the disk of Desk
  new       cards on it: Tallow Street Radio, which Desk only holds

Booth
  new       the program of your private network, so that Booth can come in
  new       Loading Dock as a service of the system, with all rights on Booth. Your map does not go there.
  new       claude-code 2.1.355
  new       front-desk 1.4.0    serves    opens door 7400, for you
  new       house-rules 1.1.0
  new       lawcheck 0.2.0
  new       rules for agents, 7 parts: House Rules, Loading Dock, Front Desk, Lawcheck, Booth, Tallow Street Radio,
            Marta Quill
  new       cards on it: Tallow Street Radio
  new       1 background job: tidy, every day at 04:00 or when Booth wakes

The wall
  Booth works for Tallow Street Radio alone. Attic must be refused on Booth, and Booth on Attic.
  Both are tried when the plan is done.

Two parts of the rules on Booth have the heading "Questions". They may contradict each other:
  Front Desk:            "Put every question to the owner on Front Desk. Do not ask in the conversation."
  Tallow Street Radio:   "Questions about a broadcast go to the editor on duty. Write down what you asked."
Loading Dock compares headings. It does not understand what the parts say, and two that say opposite things under
different headings are not found here. Have an agent read all 7 parts before you agree:
  ~/.local/state/loading-dock/plans/3/Rules for agents on Booth.md

Only you can do this, after your yes
   9  let Booth into your private network
  10  sign in to Claude Code on Booth

Waits for your yes: it has two steps for you, opens a door and keeps all rights on Booth.
```

### When two parts of the rules contradict each other

The rules for agents on a computer are one file, put together from parts in a fixed order: House Rules, Loading Dock, the bricks on this computer by the alphabet, the computer, its area, the person. A part without rules is left out. The first lines name the parts and say what holds: "When two parts say different things, the later one holds. What any part forbids stays forbidden until Marta Quill decides. Tell Marta Quill when you find such a pair."

A program cannot read what prose means. Loading Dock notices only that two parts have the same heading. The plan shows both texts, whether they contradict each other or not, and shows them again only when one of them has changed. The agent reads the rest before it shows Marta the plan:

> **Agent:** Here is plan 3. Front Desk sends all questions to you, and the station wants those about a broadcast to go to their editor. I would write into the station's part: those to the editor, all others to you.
>
> And one thing the plan could not find. Your own part says, under "Recordings": "Never delete an original. Work on a copy." The station's part says, under "After a broadcast": "Keep the finished programme and delete everything else that belongs to it." What one part forbids holds until you decide, so no original goes. Shall it stay so for theirs?
>
> **Marta:** Yes. Originals always stay. For the questions: as you say.

The agent mends both places in the station's part. With that the map has changed, and `do 3` answers:

```
Refused: plan 3 is no longer true. Nothing was done.
  The map changed at 14:36: Areas/Tallow Street Radio/Rules.md
Next: loading-dock plan
```

Plan 4, from 14:41, reads like plan 3 with the new text under "Questions". If nobody reads the parts, nobody finds a pair like the second one. The prohibition holds all the same, and no original goes.

**Your own lines and a client.** Your part goes to every computer. Before it reaches a client's, Loading Dock holds it against `words` on the cards of all other areas. Had Marta's card for her own work named the word "reel index", plan 3 would have said:

```
  left out  your own part of the rules, all 14 lines. Agents on Booth will not know any of them.
            Line 9 of Person/Rules.md has "reel index", a word of Own work:
              "Enter every finished tape in the reel index."
            Write the line without it, or keep it in Areas/Own work/Rules.md.
```

It finds the words on the cards and no others.

### The new computer, and the wall

`do 4` makes Booth, ends with 2 and names the first step:

```
  9  Let Booth into your private network
     Booth has the network's program, and the program gives this address: https://example.com/enter/R4TN
     Open it in any browser and sign in. If the page of your network then asks about "booth", allow it.
     For a new address: loading-dock step 9
     Done when Booth answers to that name.
     Waits for it: everything on Booth.
```

Marta lets Booth in and signs in to Claude Code there. Typed a second time, `do` shows where a plan stands and starts nothing again:

```
$ loading-dock do 4
Plan 4 · Booth, Desk

  14:44  The map   saved, 6 files
  14:44  Desk      virtual-machines 2.0.1, hosts      works
  14:46  Desk      Booth, a virtual machine           works, Booth has joined after step 9 at 14:49
  14:50  Booth     front-desk 1.4.0, serves           works
  14:50  Booth     house-rules 1.1.0, lawcheck 0.2.0  work
  14:51  Booth     background job: tidy               works; its list is empty
  14:55  Booth     claude-code 2.1.355                works, after step 10
  14:55  Booth     rules for agents, 7 parts          works, read by Claude Code

The wall, tried from outside at 14:56
  front-desk on Attic    you, from Desk: let in      Booth: refused     Desk without your key: refused
  night-copy on Attic    Desk: let in                Booth: refused     Desk without its key: refused
  front-desk on Booth    you, from Desk: let in      Attic: refused     Desk without your key: refused

Plan 4 is done. 28 of 28 things work, 0 are broken, 0 wait for you.
```

**How the wall is tried.** After each plan, and once a day, Loading Dock knocks from another computer at each door that a brick has named. It knocks at its own service on each computer in the same way. That one is not counted among the doors, and it is named when something is wrong. When a computer or a door is new or has changed, `do` prints each trial. Otherwise one line is enough: `The wall, tried at 16:14: 3 of 3 doors as they should be.`

1. Somebody who may come in tries first and has to be let in. Without that, a dead connection would look like a good wall.
2. Each computer that may not come in tries with a key of its own and has to be refused.
3. A computer tries without any key and has to be refused, also when its address is a known one.

For a trial a computer gets an address and no name. It throws away what it is given and writes down only that it was let in. It tries these doors inside your private network. It does not search for others, and it does not try from the internet.

| What happened | What it says |
|---|---|
| Somebody got in who may not | broken. The door is closed at once, and Marta gets a message at once (part 11). |
| Nobody could be let in, not even who may | broken: `front-desk on Attic answers nobody, so the wall was not tried` |
| A brick's program listens at a door that the brick did not name | broken: `night-copy listens at door 7411 and did not name it. Tell the author of night-copy.` Loading Dock looks for this on the computer itself, after each set-up. |
| No computer that could try answers, or there is none | waits: `not tried since 14:56: neither Booth nor Desk answers` |

**What Booth tells the others.** The bricks' doors on Booth refuse Attic. Loading Dock's own service there does answer Marta's computers, because they have to give it a plan and ask how it is. Its answers are words and numbers: works, broken or waits, versions, sizes, counts, times. It sends no name of a file, nothing from inside one, and no sentence of a brick. When a brick there is broken, Desk shows which look failed, and `What mends it is shown on Booth alone: loading-dock check`. The one exception is the window in which you delete Booth for good (part 13). So Attic learns that Booth works, and nothing of the station's. Booth itself may ask no other computer anything, and `loading-dock check` shows Booth alone there.

---

## 6. What a plan promises

**It is made from a look.** Loading Dock asks each computer before it writes the plan. If one does not answer, the plan says from when its knowledge is: `Desk does not answer. This plan takes it as it was at 17:50.`

**It names everything that comes, changes or goes:** programs with their versions, files, background jobs, doors, keys, cards, rules, rights that stay, and what stops for a moment. The whole of a long text lies in the folder of the plan, `~/.local/state/loading-dock/plans/<number>`. Each brick says what it would change, and the plan is only as true as that. It does not name what a brick's program does later, once it runs.

**It holds for a day,** and only while nothing has changed. Before Loading Dock touches a computer, it looks again. If the map has changed before the first computer is touched, nothing is done, as with plan 3. If something on one computer has changed, it stays as it is, the rest goes on, and its line says `not touched: it was changed by hand after the plan was made`.

**It says whether it waits for your yes.** One line in every plan says so and why, so that the agent does not have to judge:

| The line begins | When |
|---|---|
| `Waits for your yes:` | The plan has a choice with a letter or a step for you. Or it opens a door, brings rights that stay or a new cost, lets something go for good, or brings a version that turns data into a form the former one cannot read. |
| `Needs no yes:` | It holds only newer versions, or repairs back to what the map says. Where a version has no way back, the plan says that too. |
| `Needs no yes if you asked for exactly this:` | The map says something new, and nothing of the first row is in it. Loading Dock cannot know what you asked for. The agent does. |

When no yes is needed, the agent does the plan and tells Marta in one sentence what it did. When one is, Marta can type `loading-dock do 4` herself, or the agent does it after her yes, and the number says what she agreed to. Every plan is kept, and what stands behind its number never changes.

The numbers of plans and of steps count for the whole map. A computer that cannot reach the place of the map puts its own name into both, so no other plan and no other step has the same: `loading-dock do Desk-13`, `loading-dock step Desk-16`.

Loading Dock cannot see whether Marta read the plan or said yes. It writes down who typed `do`. What it asks of agents stands in its own part of the rules, whole:

```markdown
## Loading Dock

Loading Dock sets up this computer from the map of its owner. Do not install programs, background jobs or settings by hand. Change the map and make a plan. Without a map here, tell the owner what is missing.

- When a plan says `Waits for your yes`, show it to the owner as it was printed, whole. Type `loading-dock do <number>` only after their yes to that plan.
- When it says `Needs no yes`, do it, and tell the owner in one sentence what you did. If it goes on `if you asked for exactly this` and the owner did not, show it and wait.
- Where the plan says "You choose", ask. Never answer for them.
- Before you show or do a plan, read the rules it calls new or changed beside the other parts, and any part it leaves out. Say which two cannot both be followed, and what is lost with a part that is left out.
- Pass on every step under "Only you can do this", with all its lines.
- Secrets and deleting for good are never yours. Give the owner the line to type in a window of their own. If they paste a secret into the conversation, say that they need a new one.
- If you are the lead of an area, faults on its computers come to you first. Mend them with plans that need no yes. Tell the owner of the others at once.
- When a command ends with 1, 2 or 3, tell the owner why before you go on.
```

**Without an answer nothing is lost.** A letter that Marta did not answer leaves the thing as it is, and `check` goes on saying so.

**Deleting for good is a step.** `A=delete` deletes nothing yet. The rest of the plan is done, and the deletion goes into the list of things that only you can do. Marta types it in a window of her own, as with a secret, and sees there what goes, piece by piece (part 12). A setting that lets a brick delete its data by itself, such as how many copies stay, is taken only there too. Apart from what such a setting allows, none of it happens later, when she is not looking.

**One plan at a time on a computer.** A second one is refused and says who is there: `Attic is busy with plan 6 since 16:10, started on Desk. Nothing was changed. Try again when it is done.` A plan that only waits, for a step or for a computer that does not answer, is not busy. The next one can be made and done, and says what is still open. What an earlier plan has not finished goes on after its step, or when the computer answers again, unless the map says something else about it by then.

---

## 7. Works, broken, waits

`check` looks at everything and says one of three words about each thing.

| Word | Means | Beside it stands |
|---|---|---|
| works | Somebody looked, and it does what it is for. | how many looks |
| broken | It does not do it, or its check brought no answer. | what mends it |
| waits | It needs you, and nothing is wrong. | what to do |

A thing is a brick on a computer. Each computer has four more: the rules for agents, the background jobs, room, and the wall. The background jobs work when each began on time and `tidy` came to its end. How the job of a brick ended is a look of that brick. The map has two: that it lies in a private place, and that messages are taken. On 8 March Marta has 28: 2 of the map, 9 on Attic (claude-code, front-desk, house-rules, lawcheck, night-copy and the four), 8 on Booth (without night-copy) and 9 on Desk (without front-desk, with virtual-machines).

**The number comes from the map,** so something that is missing is missed. The three numbers at the end always add up to it. An open step that belongs to no thing, such as ending a key at somebody else's, is not in them. `check` names it on one more line, `Still open: step 12`, and ends with 2. A brick says beforehand how many looks its check has. If a look brings no answer, the brick does not work.

### When nobody could look

"I could not look" is never `works`. It is one of the other two:

| What happened | Word | What it says |
|---|---|---|
| A computer that should always be on does not answer. | broken | `Attic does not answer since 09:12, so all 9 things on it count as broken. It should always be on. Look whether it has power and a network, or whether it waits for its password after a restart.` |
| A computer that may sleep does not answer. | waits | `Desk does not answer since 17:58. 9 things were not looked at; at 17:50 all 9 worked. Open Desk.` Loading Dock cannot tell sleep from loss. |
| The check of a brick stops, or takes longer than a minute. | broken | `its check stopped after 1 of 3 looks: "a copy was read back" brought no answer. Tell the author of night-copy.` |
| Something outside does not answer, asked three times. | broken | `the key is there, but example.net does not answer. Nothing to do here. It is looked at again in 10 minutes.` |
| A sign-in has run out. | waits | `Claude Code is signed out. loading-dock step` |

### All three words in one check

Wednesday, 10 March:

```
$ loading-dock check
Wednesday 10 March 2027, 09:20 · looked at 28 of 28 things

  The map   2 work
  Attic     8 work, 1 waits        as plan 2 left it, 2 March, apart from what was changed by hand
              night-copy 1.3.0    keeps     waits    a setting was changed by hand on 9 March, 21:14
                                                     What to do: loading-dock plan Attic
  Booth     8 work                 as plan 4 left it, 8 March
  Desk      8 work, 1 is broken    as plan 4 left it, 8 March
              night-copy 1.3.0    sends     broken   last night's copy stopped: ~/Notes is not there any more
                                                     What mends it: put the folder back, or take it out of
                                                     "folders" for Desk in Map.json

26 work, 1 is broken, 1 waits for you.
```

The command ends with 1.

**What a check costs.** It changes nothing that stays. It tries the thing itself where a minute is enough. What takes longer is a background job, and the check gives its last result with the hour: `a copy was read back at 05:00`. Only one look costs money: whether Claude Code reads the rules. That is one short question on Marta's account, once for each new version of the rules or of the program. In between, Loading Dock compares the files, and the line gives the date: `read by Claude Code on 2 March`. If the account has nothing left, the line says `not asked yet` and waits.

---

## 8. Something was changed by hand

The evening before, Marta had changed a setting on Attic itself, because the morning copy made her calls stutter. She had also moved her notes into `~/Recordings`. The agent takes the folder `~/Notes` out of the map and makes a plan:

```
$ loading-dock plan
Plan 5 · Wednesday 10 March 2027, 09:26 · Attic, Desk

Desk
  changes   night-copy 1.3.0    sends     folders: ~/Recordings, ~/Notes -> ~/Recordings

You choose
  A  night-copy on Attic: a setting was changed by hand on Tuesday 9 March, 21:14.
       mb_per_second    night-copy comes with 100, Attic has 20
       A=keep      the map gets 20 for Attic
       A=replace   Attic gets 100 again
     Without an answer Attic keeps 20, and "check" goes on saying so.

Waits for your yes: it has a choice (A).
```

Marta says that the 20 was her, and the agent types `loading-dock do 5 A=keep`. At 09:52 a new copy is on Attic, and all 28 things work.

The same happens with every file, job or program that Loading Dock put on a computer. `keep` takes the changed thing into the map as that computer's own. If it looks like a password or a key, `keep` is refused. When a new version of the brick would change it, the plan asks again.

**On a client's computer** what somebody changed may hold the client's words. Where the card says `"seen_outside": "nothing"`, a plan on Marta's computers names the brick and how much was changed: `front-desk on Booth: 1 setting was changed by hand. What it says is shown on Booth alone.` There `keep` takes only a number, or yes or no, that the brick lists as a setting. A text, such as the name of a folder, and a changed file can only be replaced or left as they are.

Two programs can write into one file. Claude Code, for one, also writes its own settings. There Loading Dock watches only the lines it wrote itself.

---

## 9. Newer versions, a failure halfway, and the way back

Nothing becomes newer by itself. The map names one version of each brick, and all computers have that one. When a program updates itself, its brick switches that off.

Friday, 12 March:

> **Marta:** Is there anything new?

```
$ loading-dock refresh
Newer versions: 2 of 6 bricks. Loading Dock 1.0.0 is the newest.

  night-copy 1.4.0, out since 11 March. You chose 1.3.0 on 2 March.
    New: the copies take a third less room.
  virtual-machines 2.1.0, out since 9 March. You chose 2.0.1 on 8 March.
    New: a machine starts in half the time.

Plan 6 · Friday 12 March 2027, 16:05 · Attic, Desk

The map
  changes   night-copy 1.3.0 -> 1.4.0
  changes   virtual-machines 2.0.1 -> 2.1.0

Attic     goes first. Desk follows when it works there.
  changes   night-copy 1.3.0 -> 1.4.0          keeps     way back: until the first night
Desk
  changes   night-copy 1.3.0 -> 1.4.0          sends     way back: until the first night
  changes   virtual-machines 2.0.1 -> 2.1.0    hosts     Booth is away for about a minute

Waits for your yes: after the first night the copies are in a form that night-copy 1.3.0 cannot read.
For one brick alone: loading-dock refresh <brick>
```

`virtual-machines` alone would need no yes: the agent would do it and tell her.

### A failure halfway

Marta says yes to plan 6.

```
$ loading-dock do 6
Plan 6 · Attic, Desk

  16:10  The map   saved, 1 file
  16:10  Attic     night-copy 1.3.0 -> 1.4.0, keeps          works
  16:11  Desk      night-copy 1.3.0 -> 1.4.0, sends          works
  16:12  Desk      virtual-machines 2.0.1 -> 2.1.0, hosts    broken: Booth does not start with it
  16:13  Desk      virtual-machines 2.1.0 -> 2.0.1, hosts    put back, works; Booth is running again
  16:13  The map   saved, 1 file: virtual-machines is 2.0.1 again

The wall, tried at 16:14: 3 of 3 doors as they should be.

Plan 6 was NOT done to its end: 2 of 3 changes are done, 1 was put back.
28 of 28 things work, 0 are broken, 0 wait for you. You need not do anything.
The author of virtual-machines should know: a machine made with 2.0.1 does not start with 2.1.0.
```

The command ends with 1, although everything works again, because Marta did not get what she agreed to. From now on `refresh` says that 2.1.0 broke on Desk, and makes a plan with it only when she names it.

These rules hold in every plan:

- **One brick on one computer changes in one move.** The old one stays whole until the new one is there and works.
- **A new version goes to one computer first.** The others follow when it works there.
- **A version that fails is put back, and so is its line in the map.** When it worked on the first computer and fails on the second, it is put back on both.
- **Before it puts one back, Loading Dock asks the brick whether the former version can take over.** If not, the new one is stopped and called broken, and its data is left alone. If that leaves two versions, `check` names both.
- **What does not hang on the failure goes on.** Night Copy did not wait for the virtual machines.

Loading Dock itself becomes newer in the same way. The old version asks the new one for a check, and takes over again when no good answer comes.

A brick that is new on a computer has no former version. If it cannot be set up, what came of it goes away again, its line stays in the map, and `check` calls it broken: `could not be set up on 2 March: the download arrived incomplete, 3 times. What mends it: loading-dock plan Attic`.

### The way back

On Monday Marta has a line put into her own part of the rules: "When a recording is finished, send me a message." That is plan 7. By Tuesday evening she has eleven messages and wants the line out again.

```
$ loading-dock back
Plans of the last 30 days that changed versions, settings or rules:

  7   16 March 08:32   Attic, Booth, Desk   rules: Marta Quill
  6   12 March 16:14   Attic, Desk          night-copy 1.3.0 -> 1.4.0     no way back since 13 March
  5   10 March 09:52   Attic, Desk          night-copy: settings

Plans 1, 2 and 4 brought a computer. A computer leaves through the map, not by "back".
To see what going back would change: loading-dock back <number>

$ loading-dock back 7
Plan 8 · Tuesday 16 March 2027, 17:40 · Attic, Booth, Desk · takes plan 7 back

The map
  changes   Person/Rules.md, as it was before plan 7: 1 line less
Attic, Booth, Desk
  changes   rules for agents: the part of Marta Quill

Needs no yes if you asked for exactly this: 1 line less in the rules.

$ loading-dock back 6
Refused: night-copy cannot go back to 1.3.0. Nothing was changed.
  In the author's words: since the first night the copies are in a new form, which 1.3.0 cannot read.
```

The list asks each brick first.

Marta asked for exactly this, so the agent does plan 8 and tells her: "The line about finished recordings is out of your rules on all three computers. That was plan 8."

---

## 10. A computer falls asleep in the middle

Plan 7, a day earlier: Monday, 15 March. It holds only the line she asked for, so the agent does it without waiting. Marta closes the lid of Desk and takes the train. Booth lives on Desk, so both are gone. In the evening she asks the lead on Attic from her phone:

```
$ loading-dock check
Monday 15 March 2027, 20:04 · looked at 10 of 28 things

  The map   2 work
  Attic     8 work, 1 waits        as plan 7 left it, 15 March
              the wall                      waits    not tried since 09:12: neither Booth nor Desk answers
  Booth     8 wait                 does not answer since 17:58, it lives on Desk. At 17:50 all 8 worked.
  Desk      9 wait                 does not answer since 17:58. At 17:50 all 9 worked.

10 work, 0 are broken, 18 wait for you: open Desk.
Plan 7 is not done yet: the new rules are on Attic, not on Booth and Desk. It goes on by itself when Desk answers.
```

On Tuesday morning she opens Desk. The conversation from yesterday is still there, and the command has gone on:

```
$ loading-dock do 7
Plan 7 · Attic, Booth, Desk

  17:57  The map   saved, 1 file
  17:57  Attic     rules for agents, 6 parts          works, read by Claude Code
  17:58  Booth     rules for agents, 7 parts          stopped: Booth and Desk do not answer. The old rules are whole.
  08:31  Desk answers. The map and the computers are as they were, so plan 7 goes on.
  08:31  Booth     rules for agents, 7 parts          works, read by Claude Code
  08:32  Desk      rules for agents, 5 parts          works, read by Claude Code

Plan 7 is done. 28 of 28 things work, 0 are broken, 0 wait for you.
```

A plan that was begun goes on when the computer is back. Loading Dock looks again first. What the map says otherwise by then is left out, and what somebody changed by hand is not touched (part 6). If that leaves nothing to do, the plan stops, and `check` says so: `Plan 7 stopped for good on 16 March: the map has other rules for Booth and Desk by now. Attic is done; Booth and Desk are not. What to do: loading-dock plan`.

Closing the terminal window or ending the conversation does not stop a plan. While one runs, Loading Dock keeps its computers awake, except when a lid is closed. A lost connection reads the same as sleep.

---

## 11. Day by day

Every computer looks at itself every ten minutes, and at a background job whenever one ends.

**Who hears of it.** The lead of the area that the computer works for, the first on its card, hears first and mends what needs no yes. You hear at once of a broken wall and of a fault that only you can end. You hear of the rest when the lead has not taken the message within 10 minutes, or when the fault is still there two hours later. Without a `lead` on the card you hear of everything.

| It says something by itself when | After | First to |
|---|---|---|
| somebody got through the wall | at once | you, in every place that `tell` names |
| a computer that should always be on is silent | 45 minutes; `check` calls it broken at once | you |
| a sign-in that worked has run out | an hour, once | you |
| a computer that may sleep has not answered | 7 days, once | you |
| a plan that was begun has stopped for good | at once | the lead |
| there is less room on the disk than the card asks for | at once; it is over when there are 5 GB more than that | the lead |
| a program that must always run is down | 20 minutes | the lead |
| a look of a brick is broken | an hour | the lead |
| a background job fails | every run for an hour, and at least two | the lead |
| a background job does not start | two of its times have passed while the computer was awake, and at least an hour | the lead |
| one program takes more than half of the processor or memory, and Engine Room, the brick that queues heavy jobs, names none | an hour | the lead |

One trouble is one message when it begins and one when it is over. When Attic is silent, its nine things are not reported one by one. Of things changed by hand, newer versions, open steps and what tidying took, Marta hears only when she asks.

**Where the lead hears it.** Loading Dock gives the message to a brick that takes messages for leads, on a computer where agents work for the area. For Marta that is `claude-code` on Attic.

**Where you hear it.** In the places that `tell` names, in Marta's map `["front-desk", "Desk"]`: first a message on the Front Desk of Attic, which she sees on her phone. There it stands with the computers and calls out. It is no question and does not count among those that wait. If Front Desk does not take it, a notification on Desk. Loading Dock can see that a message was taken, and when she last opened one. `check` says no more than that: `Front Desk takes messages; you opened the last one on 2 March`. With an empty `tell` it says `waits: no message reaches you`.

**A client's computer keeps its messages.** They go to the lead of its area there. The station has no lead, so Marta finds them on the Front Desk of Booth. Her other computers show in `check` that something on Booth is broken. Only a broken wall is told on them too, because that message names nothing but computers and doors.

A computer that is off cannot say so. Another one of the same map notices the silence. If Attic is silent, Front Desk and the lead are too, and the message comes on Desk, as soon as Desk is open.

On Wednesday, 17 March, at 08:52 this comes to `Own work • Lead`:

```
Attic has 24 GB free. Its card asks for 30.
Most of it is night-copy: 16 copies, 344 GB.
Everything still works. To make room: loading-dock tidy Attic
```

And this comes to Marta in both places on a bad day:

```
The wall: Booth got into night-copy on Attic at 09:12. Booth works for Tallow Street Radio and may not go there.
Loading Dock has closed door 7410. Until it is open again, Desk sends no copies.
To open it again, ask an agent for: loading-dock plan Attic.
That plan opens it for one trial and closes it if Booth still gets in.
```

A message names computers, bricks, jobs, sizes and times. It never carries the output of a job, because that can hold anything.

---

## 12. Making room

Each night at 04:00 a computer tidies up after finished work. On one that was in use before it joined, the first run takes nothing and makes a list. The nightly tidying begins there when Marta has done a plan of `loading-dock tidy` once.

| Goes by itself | When |
|---|---|
| a working copy of a repository | its branch is merged or deleted, everything in it is saved and lies on the server, and nobody has touched it for 7 days |
| images and stopped containers | nothing has used them for 7 days, and they can be downloaded or built again |
| files in the system's temporary folder | they are 2 days old and no program has them open |
| former versions of bricks | nothing runs from them, and the plan that replaced them is older than 30 days |

When there is less room than the card asks for, 2 days are enough instead of 7, except for a working copy in which nothing was done yet. It may be waiting for its first change.

| Never goes by itself | Why |
|---|---|
| a working copy with changes, commits or a stash that lie nowhere else | it is the only one |
| a working copy with files that git is told to ignore, such as `take1.wav` or `.env` | git calls it clean, and they lie nowhere else. Folders that a download fills again, such as `node_modules`, do not count. |
| a container in which something was written | the image comes back, what was written does not |
| a folder whose name or owner Loading Dock does not know | somebody may miss it |
| anything a brick calls its data | only you can say, with a step or with a setting such as how many copies stay |
| anything, when the program that knows what is in use does not answer | not knowing means no |

Whether a thing is in use is asked again in the moment before it goes. The lead asks for it because of the message of 08:52:

```
$ loading-dock tidy Attic
Plan 9 · Wednesday 17 March 2027, 09:05 · Attic · 24 GB free, the card asks for 30

Goes: it can be had again, it is kept somewhere else, or it was temporary
  5 GB     2 working copies: tape-index, hum-filter      merged and on the server, untouched for 3 days
  9 GB     4 images that no container uses               they are downloaded again when something needs them
  2 GB     temporary files older than 2 days             no program has them open

Stays
  4 GB     1 working copy: speed-correction              12 changed files that nobody saved
  344 GB   night-copy: 16 copies                         they are data, see A

You choose
  A  night-copy: its 8 oldest copies, of 2 to 9 March, 172 GB. The 8 newest stay.
       A=delete    they go for good, and "back" cannot bring them back. It becomes a step for you.
     Without an answer they stay.

Afterwards 40 GB are free. With A=delete, 212 GB.

Waits for your yes: it has a choice (A).
```

So the lead puts the plan before Marta on Front Desk:

> **Lead:** If the old copies stay, Attic is short again tomorrow. Your storage at example.net has them too. Shall they go?
>
> **Marta:** Yes. Eight are plenty, from now on.

After `loading-dock do 9 A=delete` the first three lines are gone, and Attic has 40 GB free. The copies are step 11, for Marta's own window:

```
$ loading-dock step 11
These 8 copies of night-copy go from Attic for good. Nothing can bring them back.
  2 March  20 GB     3 March  20 GB     4 March  21 GB     5 March  21 GB
  6 March  22 GB     7 March  22 GB     8 March  23 GB     9 March  23 GB
They are as they were when plan 9 was made.
To delete them, type delete. Anything else leaves them and ends this step: delete
Gone: 8 copies, 172 GB. Attic has 212 GB free.
```

Only what stands there goes, also when Attic goes off halfway and she types it again. If one of the things has changed since the plan, the step says so and asks for that one by itself. Like the window for a secret, this stops an agent's mistake and no more.

For "from now on" the lead writes `"copies": 8` into the settings of Night Copy. That is plan 10. With this setting Night Copy lets its oldest copy go for good every night, so Loading Dock takes `do 10` only in Marta's own window, like step 11.

---

## 13. Something leaves

### A brick

Marta buys a disk that makes copies by itself. On Monday, 5 April, the agent takes Night Copy out of the map.

```
$ loading-dock plan
Plan 11 · Monday 5 April 2027, 10:30 · Attic, Desk

Attic
  goes      night-copy 1.4.0    keeps     its program, its settings, door 7410, the job "reading back",
                                          and the key of your storage at example.net
  changes   rules for agents, 6 parts -> 5: Night Copy goes

Desk
  goes      night-copy 1.4.0    sends     its program, its settings, and the job "sending"
  changes   rules for agents, 5 parts -> 4: Night Copy goes

Stays as it is
  ~/Recordings on Desk. Night Copy only read it.
  The second copies at example.net. Without the key Loading Dock has no way in there.

You choose
  A  The copies on Attic, in /srv/night-copy: 8 copies of ~/Recordings, 184 GB
       A=delete    they go for good, and "back" cannot bring them back. It becomes a step for you.
     Without an answer they stay where they are, and nobody looks after them any more.

Only you can do this, after your yes
  12  end the key of your storage at example.net

Waits for your yes: it has a choice (A) and a step for you.
```

Marta wants to see the new disk work first, so she says yes without A. By 10:36 Night Copy is gone from both computers, and 26 of 26 things work. Step 12 stays open: at example.net the key is good until she deletes it there, and Loading Dock cannot see whether she has.

Loading Dock says "gone" after it has asked the system whether a program, a job or a door of the brick is left. From then on `check` ends with one more line, which is not counted: `Left behind: the copies of night-copy on Attic, 184 GB in /srv/night-copy, since 5 April.` In May, when the new disk has proved itself, `loading-dock tidy Attic` offers them with a letter.

### A client whose work has ended, with their computer

Friday, 30 April. The station's work is finished and handed over.

> **Marta:** We're done with Tallow Street Radio. Clear them away.
>
> **Agent:** I take Booth out of the map. The station's card stays, on Desk too. It says that nobody works for them now and that nothing may be sent out. If something of theirs turns up later, I can tell whose it is.

```
$ loading-dock plan
Plan 12 · Friday 30 April 2027, 16:00 · Booth, Desk

Booth     leaves your map
  goes      claude-code 2.1.355 with its sign-in; front-desk 1.4.0; house-rules 1.1.0; lawcheck 0.2.0
  goes      the rules for agents, the job "tidy", the card of Tallow Street Radio
  stays     Loading Dock's own service and Booth's key, so that Booth can still be looked at. They go with Booth.
Desk
  changes   virtual-machines 2.0.1    hosts     Booth is switched off and no longer starts by itself
  changes   the card of Tallow Street Radio, which Desk still holds: "agents_on" and "send_to" are empty

You choose
  A  Booth itself, 31 GB on the disk of Desk. On it are 26 GB of the station's own folders, changed last on 28 April,
     and 37 questions with their answers. 1 working copy has commits that lie nowhere else.
       A=delete    all of it goes for good, and "back" cannot bring it back. It becomes a step for you.
     Without an answer Booth stays on Desk, switched off, and keeps its key. "tidy Desk" offers it later.

Only you can do this, after your yes
  13  take Booth out of your private network, when Booth is gone
  14  end the access that the station gave you. Loading Dock does not know which accounts those are.

Waits for your yes: it has a choice (A) and two steps for you.
```

> **Agent:** One working copy on Booth was never sent to the station's server. Do they have everything they need?
>
> **Marta:** They confirmed it yesterday, and that one was only a try. Delete it.

After `do 12 A=delete` the bricks are gone, and 18 of 18 things work. Step 15 deletes Booth in Marta's own window. It starts Booth once more to look, and names every folder and the working copy, which no plan on Desk may do. It writes the names down nowhere. If a file on Booth has changed since plan 12 was made, it says so and asks once more.

A server or a Mac that leaves the map keeps nothing of Loading Dock. Its service goes last, and the rights with it.

### A computer that is lost

Tuesday, 11 May. Desk is stolen on a train. From her phone Marta asks the lead on Attic to take it out of the map. The plan says what that means:

```
Desk      leaves your map. It does not answer, so nothing can be taken away from it. What is on it stays on it.
          Attic refuses it from your yes on. It can read and change your map until you have done step 16.

Only you can do this, after your yes
  16  at git.example.com: end the key of Desk
  17  take Desk out of your private network
  18  at your account for Claude Code: sign Desk out
```

Every sign-in and key that Loading Dock knows was there becomes a step, the one to the map first. Had Booth still lived on Desk, the plan would name it too, and Tallow Street Radio, whose recordings would be gone with it.

A new laptop takes the place of the old one with a card and the line of part 3, made on Attic. The new Mac first needs a key to read the map, and knowing the map is not enough to join:

```
$ loading-dock start git.example.com/marta/map
git.example.com/marta/map lets nobody in without a key, and this Mac has none there yet.
Let this key read and write it:
  ssh-ed25519 AAAAC3NzExampleOnlyNewMac Loading Dock on a new Mac
Then type the same line again.

$ loading-dock start git.example.com/marta/map
Your map is here: ~/Map, for Marta Quill, saved last on 11 May by plan 13.
This Mac has not joined it. Write a card for it on Attic and make a plan there. A step then has the line for this Mac.
If no computer of the map is left, type here: loading-dock join Desk
The others then have to join again, each at its own keyboard and with its password.
```

The keys were never in the map, so each comes back as a step.

---

## 14. A second person

Edwin Thistle has a laptop, `Bench`, and an old Mac that he leaves on, `Shelf`. He wants what Marta has. She sends him the address of the page, and that is all he needs from her.

Saturday, 20 March. He has no agent yet, so he types the first commands himself, the same as in part 2. His plan 1 has no "You choose", because no rules were on Bench, and one step more.

```
$ loading-dock do 1
Plan 1 · Bench

  11:34  The map   saved, 3 files
  11:35  Bench     claude-code 2.1.355                waits for step 3
  11:35  Bench     house-rules 1.1.0                  works
  11:35  Bench     lawcheck 0.2.0                     works
  11:35  Bench     rules for agents, 3 parts          waits for step 3: whether Claude Code reads them
  11:36  Bench     background job: tidy               works; 7 things are on its list, 11 GB. Nothing went.

Plan 1 is not done yet. 4 of 9 things work, 0 are broken, 5 wait for you:
the three steps below, and the wall of Bench, which nobody can try until a second computer joins.
```

The steps follow. 1 and 2 are those of part 2, and 3 is the sign-in to Claude Code. Edwin's map lies in his own private place, and his sign-ins go to his own accounts. Nothing on Bench knows Marta, and no computer of hers knows Bench. What the two have in common is public: Loading Dock and the bricks.

### A Mac joins that was used before

From then on an agent on Bench types for him. On Sunday he makes a private network, puts Bench, Shelf and his phone into it, and pastes the line on Shelf:

```
$ curl -fsSL https://example.com/loading-dock/install | sh -s -- join Shelf bench.example.com 6HJD-3VKT
Loading Dock 1.0.0 is in ~/.local/bin. One line in ~/.zshrc lets new windows find it.
This computer: macOS, 8 cores, 16 GB of memory, 212 GB free. It was used before. Found, and left as it is:
  claude-code 2.1.298, set up by hand
  ~/.claude/CLAUDE.md, 22 lines, written by hand
The next plan asks you about them. What does not touch them goes on now.
Your password on Shelf, nothing is shown while you type:
Shelf has joined the map of Edwin Thistle.
Stay at the screen: macOS asks something in a window of its own. That is step 8.

  8  On the screen of Shelf: let front-desk answer
     macOS asks whether "front-desk" may accept incoming network connections. Click Allow.
     If the window is gone: System Settings, Network, Firewall, Options, front-desk.
     Done when Bench can open the page of Front Desk.
     Waits for it: Front Desk on Shelf, for Bench and your phone.
```

What was found is the next plan:

```
$ loading-dock plan
Plan 3 · Sunday 21 March 2027, 15:24 · Shelf · what was found there when it joined
Still open from plan 2: steps 7 and 9.

Shelf
  changes   claude-code 2.1.298 -> 2.1.355    it was here already, set up by hand

You choose
  A  ~/.claude/CLAUDE.md is here already: 22 lines, written by hand.
       A=keep      they become Shelf's own part, Computers/Shelf.md in the map, and stay on Shelf
       A=replace   the 22 lines go; for 30 days they lie in the folder of this plan
     Without an answer the file stays as it is, and the new rules do not reach Claude Code on Shelf.

Waits for your yes: it has a choice (A).
```

Edwin has no lead, so he hears of every fault himself. When Shelf runs short of room, the message comes to his phone, and he asks his agent to make some.

### What the two cannot share

Edwin copies a line from Marta's map, for a brick she wrote for herself. `plan` answers: `Refused: the brick "hum-filter" cannot be read. git.example.com/marta/hum-filter is private and does not let you in. Ask its owner for it, or take the brick out of Map.json.`

A computer belongs to one map. When Marta tries to let Bench into hers:

```
$ curl -fsSL https://example.com/loading-dock/install | sh -s -- join Bench desk.example.com 4HTN-8WQC
Refused: Bench belongs to the map of Edwin Thistle since 20 March 2027. Nothing was changed.
To leave that map, Edwin takes the card of Bench out of it and does the plan.
```

If Edwin's map were lost and no longer answered, the same line would say so and ask for the password. Typed at Bench itself, it lets Bench leave the lost map and join the new one.

---

## 15. What else it may say

Each of these ends with 3, and nothing was changed.

| When | It says |
|---|---|
| there is no map on this computer | `Refused: there is no map here. A new one: loading-dock start. One you already have: loading-dock start <address>` |
| the command needs the map, and this computer belongs to a client | `Refused: the map is not on Booth. Booth belongs to Tallow Street Radio. Type this on a computer of your own work.` |
| somebody saved a newer map from another computer, and the two do not go together | `Refused: the map was changed here and at git.example.com/marta/map, both in Computers/Attic.json. Settle that file first, then: loading-dock plan` |
| a card has a word that nobody knows | `Refused: Computers/Attic.json gives front-desk the role "server". front-desk knows: serves.` |
| a card has a newer form | `Refused: Computers/Attic.json has form 2, and Loading Dock 1.0.0 knows form 1. Next: loading-dock refresh` |
| a program that was there before has the door | `Refused: front-desk needs door 7400 on Shelf, and "python3" listens there. End that program, or take front-desk out of Computers/Shelf.json.` |
| there is not enough room to begin | `Refused: plan 2 needs about 3 GB on Attic, and 2 GB are free. Make room first: loading-dock tidy Attic` |
| the line to paste was used, or its hour is over | `Refused: this line worked until 11:49. A new one, on a computer of the map: loading-dock step 4` |
| the answer to a letter is wrong | `Refused: plan 5 knows A=keep and A=replace. You typed A=yes.` |
| `back 5`, and a later plan changed the same thing | `Refused: plan 10 changed the settings of night-copy after plan 5. Take plan 10 back first: loading-dock back 10` |

These end with 0:

| When | It says |
|---|---|
| the place of the map does not answer | Above the plan: `git.example.com does not answer. This plan has a number of Desk's own, Desk-13. The map is saved here and sent when the place answers again.` |
| nothing is to be shown | One line, such as `Nothing can go. Attic has 212 GB free, the card asks for 30.` |

Loading Dock does not say how agents work, which is House Rules, and it does not decide where heavy work runs, which is Engine Room. It never ends a program that clogs a computer. It knows nothing of the inside of a brick.
