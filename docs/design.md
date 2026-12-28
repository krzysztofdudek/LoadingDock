# Loading Dock: design

(not built yet)

Loading Dock sets up your computers from a map and keeps them working. The map is a private git repository of yours. It says which computers you have, what stands on each of them and whose work is done there.

It is for somebody with more than one computer. With it you can:

- set up a new computer from nothing;
- see what will change before it changes;
- find everything that only you can do in one list, while the rest goes on without you;
- ask whether everything works, and hear of a fault without asking;
- keep a client's work on the client's computer.

The people here are invented. Marta Quill restores old sound recordings. `Desk` is her laptop, a Mac. `Attic` is a small computer that is always on. In March a client comes, Tallow Street Radio, and with it `Booth`. Addresses such as `git.example.com` stand for real ones, and the version numbers are invented too.

Marta asks an agent for almost everything, and the agent types the commands. It cannot type a password, click in a window or sign in anywhere.

## 1. Words and commands

| Word | What it is |
|---|---|
| map | your private repository |
| card | one file in it about one computer, or about one area |
| area | work that is kept apart from other work: your own, or that of a client |
| brick | something that is set up on a computer, such as Front Desk or Lawcheck |
| manifest | a file in the repository of Loading Dock that says how one version of a brick is set up. The brick itself knows nothing of Loading Dock. |
| role | what a brick does on one computer only. Front Desk is on all of Marta's computers, and its desk is on Attic. |
| step | something that only you can do |
| door | a port where a computer lets others of your private network in |
| lead | a standing conversation with an agent that looks after one area |

```
$ loading-dock
Loading Dock 1.0.0 sets up your computers from your map and keeps them working.

  plan                    what would change, and where. It changes nothing
  plan newer              puts the newest versions into ~/Map, and then the same
  do [mark]               do all of it that needs no yes
  do [mark] yes <mark> [A=replace]
                          the same, with your yes. A plan ends with the whole line
  check [computer]        what works, what is broken, what waits for you
  step                    what only you can do
  tidy [yes]              what can go to make room; "yes" takes it
Begin
  start [address]         a new map, or the one you already have
  join <name> <address>   let this computer into a map
```

| A command ends with | It means |
|---|---|
| 0 | done, or everything works |
| 1 | something is broken |
| 2 | nothing is broken, and something waits for you |
| 3 | refused, and nothing was changed |

## 2. The first five minutes

> **Marta:** I'd like Loading Dock to look after my computers. The page is example.com/loading-dock.

```
$ curl -fsSL https://example.com/loading-dock/install | sh
Loading Dock 1.0.0 is on Desk. Nothing else has changed.
Next: loading-dock start

$ loading-dock start
There was no map on this computer, so there is a new one: ~/Map, for Marta Quill.

  Map.json                   which bricks, in which version, on which computers
  Computers/Desk.json        this Mac
  Areas/Own work/Area.json   your own work

The map is only on Desk. Make an empty private repository where you keep your code, then type:
  loading-dock start git.example.com/marta/map
To see what Desk would get: loading-dock plan
```

`start` asks no questions and writes what it can see. If anybody can read that repository without signing in, it refuses, and the map stays on Desk. The same holds for the small repositories of part 4.

```
$ loading-dock plan
Plan · Tuesday 2 March 2027, 10:09
The map: 3 new files. "do" saves them.

Desk
  new       house-rules 0.1.0
  new       lawcheck 0.2.0
  new       rules for agents: your own part
  new       Loading Dock looks at Desk every 5 minutes
  stays     claude-code, which was here already. It goes on updating itself.

You choose
  A  ~/.claude/CLAUDE.md is here already: 14 lines, written by hand.
       A=keep      they become your own part, Person/Rules.md in the map, and go to all your computers
       A=replace   they go out of use. Loading Dock keeps them, and puts them back if it ever leaves Desk
     Without an answer the file stays as it is, and Claude Code does not get the new rules.

Waits for your yes: only you can choose (A).
Nothing has changed yet. To do it, with A=keep or A=replace:
  loading-dock do 3b90 yes 7c1f A=keep
```

House Rules tells agents how to work. Lawcheck holds the files of a repository against rules written down in it.

> **Marta:** Yes, and keep my lines.

```
$ loading-dock do 3b90 yes 7c1f A=keep
  10:12  The map   saved
  10:12  Desk      house-rules 0.1.0     works
  10:13  Desk      lawcheck 0.2.0        works
  10:13  Desk      rules for agents      works

Done. 5 of 5 things on Desk work.
```

Typed again, `do` answers `Nothing to do. Every computer is as the map says.`

## 3. A new computer from nothing

**What has to be there first.** The computer has its operating system, and for a virtual machine an agent types the command of the program that runs it. You also need a private network that gives each computer a name and lets nobody else in. Today that is Tailscale. You let each computer in yourself. Loading Dock does not support Windows.

> **Marta:** Now the little computer in the attic. It has only a fresh Linux. I want to answer your questions on my phone, and talk to agents that work there.

That is Front Desk, a page where agents put their questions to her, and T3, the program in which she talks to agents.

```
$ loading-dock plan
Plan · Tuesday 2 March 2027, 10:46
The map: 1 new file, 1 changed. "do" saves them.

Attic     is new. Nobody has looked at it, so this plan takes it for empty.
          What is found there stays as it is, and you are asked about it.
  new       front-desk 0.2.0         with the desk; opens door 4600
  new       t3-code                  opens door 443. Set up once, then you update it
  new       claude-code              set up once, then it updates itself
  new       house-rules 0.1.0, lawcheck 0.2.0
  new       rules for agents: your own part
  new       the whole map, because Map.json names Attic among those that hold it
Desk
  new       front-desk 0.2.0

Waits for your yes: two new doors, open to the computers and phones of your private network.
Nothing has changed yet. To do it: loading-dock do e6a5 yes 52ae
```

After her yes, one list shows what is left for her. Everything else goes on meanwhile.

```
$ loading-dock step
Only you can do this. Everything else goes on without you.

On Attic, in a terminal there
  1  Type this line. It asks for your password:
       sudo apt-get install -y git curl && curl -fsSL https://tailscale.com/install.sh | sh && sudo tailscale up
     It prints a link. Open it in any browser and let Attic into your private network.
  2  Sign git in at git.example.com, the way that host says.
  3  Paste this block. It puts Loading Dock, Claude Code and T3 there:
       curl -fsSL https://example.com/loading-dock/install | sh -s -- join Attic git.example.com/marta/map
       curl -fsSL https://claude.ai/install.sh | bash
       curl -fsSL https://t3.codes/install.sh | sh && t3 service install

Attic has not joined yet. What it needs afterwards comes here by itself.
```

When Attic has joined, the list goes on:

```
On Attic
  claude-code 1   Type claude there and sign in.
  front-desk 1    Type front-desk first-key there, and type the digits that it prints on your phone.
  front-desk 2    Type front-desk key there, and have the line that it prints put into the map, under computer_keys.
                  Then type front-desk trust there, with your name and the 20 digits that the page shows.
  t3-code 1       Link T3 on Attic with T3 on Desk.
```

A step closes by itself when its command shows that it is done. Where nothing can show it, the list ends the step with a line for saying so, such as `loading-dock step t3-code 1 done`.

**Passwords and keys.** Loading Dock never asks for one and never holds one. A brick that needs a secret asks for it in its own command, on the computer where it belongs. So a password for Attic is typed on Attic.

| Kind of computer | What is different for you |
|---|---|
| a Mac | You install Apple's command line tools and the Tailscale app, and click what macOS asks. |
| a computer that does not hold your map | Its line names a small repository instead of the map (part 4). |
| a client's computer | It gets a key for its one small repository, and you add that key at the git host. |

**No program of Loading Dock has administrator's rights or runs all the time.** A timer starts it every five minutes, it does what there is to do, and it ends. It opens no door of its own.

## 4. The map

In `~/Map` lie `Map.json`, a card for each computer in `Computers/`, a folder for each area in `Areas/` and Marta's own part of the rules, `Person/Rules.md`. This is `Map.json` on 8 March:

```json
{
  "form": 1,
  "owner": "Marta Quill",
  "loading-dock": "1.0.0",
  "manifests": "7c1f0e52a94b6d3388f1c0a7e5d24b90613fa8de",
  "held_by": ["Desk", "Attic"],
  "small": { "Tallow Street Radio": "git.example.com/marta/tallow" },
  "bricks": {
    "claude-code": { "version": "1", "on": ["Desk", "Attic", "Booth"] },
    "front-desk": {
      "version": "0.2.0",
      "on": ["Desk", "Attic", "Booth"],
      "roles": { "desk": "Attic" },
      "values": { "desk": "Marta's desk", "page": "https://attic.example.ts.net:4600", "port": 4600, "area": "Own work" },
      "values_on": { "Booth": { "area": "Tallow Street Radio" } }
    },
    "house-rules": { "version": "0.1.0", "on": ["Desk", "Attic", "Booth"] },
    "lawcheck": { "version": "0.2.0", "on": ["Desk", "Attic", "Booth"] },
    "t3-code": { "version": "1", "on": ["Attic"] }
  },
  "tell": {
    "Own work": {
      "lead": { "tell": ["tell-lead", "Own work"] },
      "person": {
        "tell": ["tell-me", "{name}", "--from", "{from}", "--since", "{since}"],
        "at_night": ["tell-me", "{name}", "--from", "{from}", "--since", "{since}", "--night"],
        "over": ["tell-me", "{name}", "--from", "{from}", "--since", "{since}", "--over"]
      }
    }
  }
}
```

- `loading-dock` is the version of the program. `manifests` is the commit of its repository from which manifests are read. So a new version of a brick does not need a new Loading Dock.
- `on` says which computers have the brick, `roles` which one has a role. `values` are what the manifest asks for, and `values_on` changes one for one computer.
- `tell` names the commands that carry a message (part 11). `tell-lead` and `tell-me` stand for real ones.

A computer's card says its name, its system, whether it is always on, whom it works for and how much room it should have:

```json
{ "computer": 1, "name": "Booth", "reach": { "tailnet": "booth" }, "system": "linux", "always_on": true,
  "works_for": ["Tallow Street Radio"], "holds": [], "limits": { "disk_free_gb": 30 } }
```

An area's card says where agents may work for it, and by which words its things are recognised:

```json
{ "area": 1, "name": "Tallow Street Radio", "kind": "client", "agents_on": ["Booth"],
  "recognise": { "computers": ["Booth"], "repositories": ["git.example.org/tallow/*"], "words": ["tallow"] } }
```

House Rules says what all fields of a card mean. Loading Dock lays the cards that a computer needs in `~/.config/areas/`, where agents and other bricks read them.

**The rules for agents** are put together from three parts: the computer (`Computers/Booth.md`), its area (`Areas/<name>/Rules.md`) and the person. Two sentences stand at the top: the later part holds where two differ, and what one part forbids stays forbidden. Loading Dock adds [a short part about itself](<what agents are told.md>). How a brick is used, its own plugin says.

**Its history is the history of git.** `do` saves the map and pushes it. If two computers decide something at the same moment, git refuses the second, and its agent makes the plan again. Where both changed one line, git leaves both texts in the file, and the agent settles it first. When git.example.com does not answer, what runs goes on, and nothing new can be decided until it answers.

**No password or key stands in the map.** `plan` looks for the usual forms of keys and can miss one. When it finds one, it refuses and names the line.

### Who holds the map

Only the computers under `held_by` have the map, and changes begin there. A client's computer is never among them.

Every other computer reads a small private repository with nothing in it but its own part. Computers that work for exactly the same areas share one, and `small` names it. Marta makes each of them once. So a new client is a new card and one empty repository.

**One thing in them names clients.** `private_words` is the list of words that may not leave Marta's computers, for [the guards](<guards.md>). Every computer that works for no client gets it whole. So the small repository of those computers holds the names of her clients too, in that list and nowhere else. A computer that works for a client gets nothing of it.

On a computer without the map, `check`, `step` and `tidy` work for that computer, and `plan` and `do yes` only for what was found on it (part 8). For everything else they say: `Refused: the map is not on Booth. Type this on Desk or Attic.`

**The small repositories guard against a mistake.** They do not guard against an agent that means to get round them. Marta's own computers are all signed in at the git host as Marta, so an agent there can fetch the map if it wants to.

## 5. A client comes

> **Marta:** Tallow Street Radio has hired me to clean up their old broadcasts. I have made a virtual machine for them, Booth.

**When two cards disagree, or one lacks something, there is no plan:**

```
$ loading-dock plan
Refused: the cards do not fit together. Nothing has changed on any computer.

1  Two cards disagree about where agents may work for Tallow Street Radio.
     Computers/Attic.json                   "works_for": ["Own work", "Tallow Street Radio"]
     Areas/Tallow Street Radio/Area.json    "agents_on": ["Booth"]
   Take the area out of the first, or add "Attic" to the second.

2  Map.json names no repository for the computers that work for Tallow Street Radio alone.
     Make an empty private one and put its address under "small".
```

**Two parts of the rules under one heading** are both shown, and the agent reads them before Marta says yes:

```
Booth: two parts of the rules have the heading "Questions". They may contradict each other:
  Tallow Street Radio:   "Questions about a broadcast go to the editor on duty."
  Marta Quill:           "Put every question to me on Front Desk."
```

Loading Dock compares headings and does not understand the text. Two parts that contradict each other under different headings are not found here.

**What goes to a computer without the map** is held against the cards of the clients that it does not work for: their names, their `words` and their `repositories`. That goes for the values, the cards and the rules. A line with one of these is left out, and the plan says which it was. The one exception is `private_words` (part 4).

**The wall is tried.** After each change, and once a day, another computer of the private network knocks at every open door without any key. The manifest says what a stranger gets there:

```
The wall, tried from Desk at 14:56
  front-desk on Attic, door 4600    a stranger gets the page and nothing in it, as it should be
```

| What happened | What it says |
|---|---|
| A stranger gets in where the manifest says "refused". | Broken. The knocking computer takes the door out of the map, so it closes within minutes, and Marta is called, also at night. Opening it again is a new door and needs her yes. |
| The door answers in another way than it should. | broken, without closing it |
| Nobody could knock. | waits: `not tried since 14:56` |

Where a brick opens its door itself, Loading Dock cannot close it. The door is called broken, and Marta is called.

It knocks from inside the private network and not from the internet. It tries the doors that a manifest names, and does not search for others.

**What Booth tells the others** is words and numbers: works, broken or waits, versions, counts, sizes, times. Nothing from inside a file leaves it. When something is broken there, Desk shows which brick it is, and Booth itself shows the rest.

## 6. What a plan promises

**It shows first.** `plan` changes nothing on any computer. It compares the map with the last look of each computer, and says how old that look is when the computer sleeps. Right before it changes something, each computer looks again. A second run changes nothing.

**`do` does only what a plan has shown.** So the last line of a plan holds two marks, such as `loading-dock do 3b90 yes 7c1f A=keep`:

- **The first is for the files in `~/Map`,** which all agents on a computer share. If they have changed since, `do` refuses: `Refused: the files in ~/Map are not those of your plan any more. Nothing was done. Next: loading-dock plan`. A plan with nothing to save there has no such mark.
- **The second is for all that waits for the yes,** and its letters. If any of that has changed since, `do` refuses: `Refused: something else waits for a yes now. Nothing was done. Next: loading-dock plan`.

When only the files have changed, the next plan has the same second mark, and Marta's yes still counts.

**Four things wait for your yes, and nothing else does:**

| Reason | For example |
|---|---|
| Something goes for good. | A version that cannot keep the old data until it works. |
| Something costs. | A version that makes you pay for what was free before. |
| A new door opens. | Front Desk on Attic. |
| Only you can choose. | A file that somebody changed by hand. |

Without an answer nothing of that brick changes on that computer, and the rest goes on. Newer versions, repairs and what you asked for go without waiting. The last line of a plan says which it is: `Waits for your yes: a new door.` or `Needs no yes. To do it: loading-dock do 91fc`.

An agent can write down where the yes came from: `loading-dock do e6a5 yes 52ae --because "Front Desk 12"`. The words then stand in the history of the map. Loading Dock does not check them, and cannot see whether Marta said yes at all.

**A yes works from any computer that holds the map,** also for a file on another one. It holds for exactly what the plan showed. If somebody has changed the file once more since, it waits again.

**Three things are done on the spot:** typing a password, deleting for good, and answering for what was found on a client's computer (part 8).

**Deleting for good** needs a person in a terminal window of their own, who types the word `delete` (part 13). Loading Dock refuses when it sees an agent, and when it cannot tell. This stops a mistake. An agent that wants to get round it can.

## 7. Works, broken, waits

| Word | Means | Beside it stands |
|---|---|---|
| works | Somebody looked, and it does what it is for. | |
| broken | It does not, or its check brought no answer, or something of it is missing. | what mends it, in the words of its own check |
| waits | It needs you, and nothing is wrong. | what to do |

```
$ loading-dock check
Wednesday 10 March 2027, 09:20

  Attic     7 work, 1 waits
              front-desk 0.2.0    waits    a settings file was changed by hand on 9 March, 21:14
                                           What to do: loading-dock plan
  Booth     6 work
  Desk      5 work, 1 is broken
              front-desk 0.2.0    broken   "front-desk status" ended with 5 and says:
                                           this computer has no key. Type front-desk key

18 work, 1 is broken, 1 waits for you.
```

**A computer is held against the version that it has,** as long as it waits for its turn, and after a newer one failed there. What is missing of that version is put back. Beside `works` then stands `0.3.0 comes after Booth` or `0.3.0 failed here on 12 March, 16:12`.

A thing is a brick on a computer. Each computer has two or three more: the rules for agents, room on the disk, and its doors if it has any. The number comes from the map, so what is missing is missed.

**"I could not look" is never "works":**

| What happened | Word |
|---|---|
| A computer that is always on does not answer. | broken |
| A computer that may sleep does not answer. | waits. `Desk sleeps since 17:58. At 17:50 all 6 worked.` |
| A check stops, or takes longer than a minute. | broken |
| A sign-in has run out. | waits |

**A job inside a brick** at a set time is the brick's own matter. `check` knows of it only when the brick's own check does.

**House Rules and the skills** have no check of their own. For them `works` means that each agent program lists the plugin in the right version and names no error in it. Where one refuses it, the brick is broken, and no version goes back for that. Where one takes it and names an error, the version has failed.

## 8. Changed by hand

Somebody changed a settings file of Front Desk on Attic. The next plan asks:

```
You choose
  A  ~/.config/front-desk/computer.json on Attic was changed by hand on 9 March, 21:14.
       It has another value for: area. To see both, type loading-dock plan on Attic.
       A=replace   the file gets the text of the map again
     Without an answer nothing of front-desk changes on Attic. To keep the change, put it into the map.

Waits for your yes: only you can choose (A).
```

Of `private_words` a plan gives only the name, also on the computer itself. No word of the list is ever shown.

The same holds for a program, a service or a plugin that something else has put where a brick belongs. The old thing is kept. It comes back if the new one does not work, and when the brick leaves.

In a file that another program writes too, such as the settings of an agent program, Loading Dock sets only the fields that it names and watches nothing else in it. When it leaves, it puts back what stood there.

A plan on another computer never shows what stands in the file. For a client's computer the plan on Desk says only `1 file of front-desk on Booth was changed by hand`. There `plan` on Booth shows the rest, and `do yes` with the mark and the letter is typed on Booth too.

## 9. Newer versions and the way back

The map names one version of each brick, and nothing becomes newer until somebody changes that number. `plan newer` does it: it puts the newest numbers into `~/Map` and shows the plan.

```
$ loading-dock plan newer
Plan · Friday 12 March 2027, 16:05
The map: 1 file changed. "do" saves it.

Attic     goes last, because the desk is there
  changes   front-desk 0.2.0 -> 0.3.0
Booth, Desk
  changes   front-desk 0.2.0 -> 0.3.0
  changes   lawcheck 0.2.0 -> 0.2.1

Needs no yes. To do it: loading-dock do 91fc
```

**The computers change one after the other.** The next one begins when the one before has the new version. An open step, a missing answer and a computer that sleeps hold up nobody. A version that failed on one computer begins on no other. One that worked and breaks later is broken there, and holds up nobody.

**When a version fails its check, it goes back by itself:**

```
$ loading-dock do 91fc
  16:08  Desk      front-desk 0.2.0 -> 0.3.0     works
  16:09  Desk      lawcheck 0.2.0 -> 0.2.1       works
  16:12  Booth     front-desk 0.2.0 -> 0.3.0     broken: its check ended with 1 for two minutes
  16:13  Booth     front-desk 0.3.0 -> 0.2.0     put back, works

Not done to the end. front-desk 0.3.0 failed on Booth, so it begins nowhere else.
Attic keeps 0.2.0, and Desk keeps 0.3.0.
Next: put 0.2.0 or a mended version into Map.json.
```

So for a while two versions may run side by side. The lead hears of it and settles it in the map.

**The way back by hand** is the old number in the map, then `plan` and `do`. Rules and values go back the same way, through the history of git.

**A brick may say that it cannot go back.** Its manifest names the oldest version that can still read its data. Then a new version that fails stays and is called broken. The plan says it before: `front-desk 0.3.0 -> 0.4.0, no way back`. By hand it is refused too: `Refused: front-desk 0.4.0 cannot go back to 0.3.0. The oldest that can read its data is 0.4.0.`

**Programs of others** are set up once and then left alone: Claude Code, Codex, Copilot and T3. Loading Dock names no version of theirs, and `check` only looks whether they are there.

| Set up by its maker's installer | How it becomes newer |
|---|---|
| Claude Code | by itself, in the background |
| Copilot | by itself, at its next start |
| Codex | It says at the start that there is a newer one, and offers it. If nobody takes it, the old one goes on, and Loading Dock says nothing of it. |
| T3 | when you say so, in T3 or with `t3 update`. A restart ends the work of every agent on that computer. |

**Loading Dock itself** becomes newer by its number in the map, like a brick. If the new version cannot finish its first rounds, a small script beside it starts the old one again.

## 10. A computer that sleeps

Marta closes the lid of Desk and takes the train. When Desk wakes, it goes straight to the newest state of the map, also when it slept through several.

If it falls asleep in the middle of a change, it goes on when it wakes. The time asleep does not count against a version that is being tried.

If the power fails at any moment, the next round finishes the change or takes it back. In the end the computer is as if nothing had happened.

When a disk is full, that computer waits and says how much is missing.

## 11. Day by day

**Who hears of it.** The lead of the area hears of a fault first, and mends what needs no yes. Marta hears of what only she can end, and of everything that is still broken two hours later.

| It says something by itself when | After | First to |
|---|---|---|
| a stranger got in at a door | at once, also at night | Marta |
| a computer that is always on is silent | 45 minutes | the lead, or Marta when the lead is on that computer |
| a brick or its service is broken | an hour | the lead |
| a version failed and went back | at once | the lead |
| there is less room on the disk than the card asks for | at once | the lead |
| one program that is not the work of a brick takes more than half of the processor or the memory | an hour | the lead |
| a sign-in has run out | an hour, or two at the git host, once | Marta |
| an answer is missing | a day, once | Marta |
| a computer that may sleep has not been seen | 7 days, once | Marta |

One trouble is one message when it begins and one when it is over. At night, from 23:00 to 7:00 by the clock of her computers, she is called only for the first row.

**The work of a brick** is what runs in one of its services, or carries [its mark](<how to write a manifest.md>). So a job of Engine Room will call nobody, however long it takes. When it is too much, the check of the brick has to say so. One kind will have no mark: on a Mac a job typed with `lease --here` will stand in the group of its terminal. Such a job is told like any other program.

Each computer looks at itself, and an always-on one watches the others. Another one watches that one, so if Attic is silent, the message comes from Desk as soon as Desk is open.

**Silence is no good news.** Loading Dock tells Front Desk of faults and never that a computer is well. To know that, type `check`.

**A client's computer** tells its own faults, with commands that `tell` names for its area.

## 12. Making room

Each night a computer tidies up after finished work. On one that was in use before it joined, it only makes a list until Marta has said yes to `loading-dock tidy` once.

| Goes by itself | When |
|---|---|
| a working copy of a repository | its branch is merged or gone, everything in it is on the server, and nobody has touched it for 7 days |
| images and stopped containers | nothing has used them for 7 days, and they can be had again |
| files in the system's temporary folder | they are 2 days old, and no program has them open |
| former versions of bricks | nothing runs from them, and a newer one than the one that replaced them works |

When there is less room than the card asks for, 2 days are enough instead of 7.

| Never goes by itself | Why |
|---|---|
| a working copy with changes, commits or a stash that lie nowhere else | it is the only one |
| a working copy with ignored files, such as `take1.wav` or `.env` | git calls it clean, and they lie nowhere else. Folders that a download fills again do not count. |
| a container in which something was written | the image comes back, what was written does not |
| a folder whose name or owner is unknown | somebody may miss it |
| the data of a brick | only you can say |
| what carries the mark of a brick in Docker | The brick tidies it. Engine Room will keep a stopped container for its next job. |
| a volume in Docker | It may be a store of packages that many jobs share, and it need not carry a mark. |
| anything, when the program that knows what is in use does not answer | not knowing means no |

`loading-dock tidy` shows both lists with sizes and changes nothing. `loading-dock tidy yes` takes what is on the first.

## 13. Something leaves

**A brick** leaves a computer when Map.json does not name it there any more. Its services stop, its door closes, and its commands, settings and plugin go. What may matter to Marta stays until she deletes it herself:

```
Attic
  goes      front-desk 0.3.0, with the desk     its services, door 4600, its command, its settings, its plugin
  stays     ~/.local/state/front-desk/desk      every question and every signed answer, 40 MB
            To delete it, in a window of your own on Attic: loading-dock tidy ~/.local/state/front-desk/desk

$ loading-dock tidy ~/.local/state/front-desk/desk
Every question and every signed answer of front-desk, 40 MB, last changed on 5 April.
This goes for good. To delete it, type delete: delete
Gone.
```

If a brick has to end something first and cannot, the removal stops, says what failed and how to undo what already ran, and waits for Marta. With a letter she lets it go on without that.

**A client whose work has ended.** The agent takes Booth out of the map and keeps the station's card, so that nothing of theirs is sent out by mistake later. The bricks go from Booth, and Loading Dock last, with its timer, its command and its folder. What it had replaced comes back. When Booth has said that nothing is left, the list has the steps: take Booth out of the private network, end its key at the git host, delete the small repository, and end the access that the station gave her. The virtual machine itself she deletes with the program that made it.

**A computer that is lost.** On another computer that holds the map, the agent takes its card out. Nothing can be taken away from a computer that does not answer. The list names every sign-in to end: the git host first, then the private network, then each agent program. `git log` shows what was pushed from it and when.

**A new laptop** gets the same card and the lines of part 3. If no computer with the map is left, `loading-dock start git.example.com/marta/map` brings it from the git host.

## 14. A second person, and whom they trust

Edwin Thistle has computers of his own. He starts a map as Marta did, in a repository of his. He needs no key and no account of hers, and neither of them sees the other's map.

**Edwin should know this before he begins:**

- **His agent may take a newer version of Loading Dock, or of any brick, without asking him.** That is no reason of its own for a yes (part 6).
- **Whoever can write into the repository of Loading Dock reaches everybody who takes that version.** The program and the manifests come from there, and they run with the rights of Edwin's account.
- **Nothing comes in by itself.** His map names one version of the program and one commit of the manifests, and each manifest names exactly the files of its brick. So a stranger who takes over the account of a brick's author reaches nobody until a manifest names their files.
- **Whoever has his sign-in at the git host can change all his computers,** by a push into the map.

## 15. What else it may say

Each of these ends with 3.

- `Refused: there is no map here. A new one: loading-dock start. One you already have: loading-dock start <address>`
- `Refused: Map.json, line 17, looks like a key. The map was not saved.`
- `Refused: git.example.com/marta/map can be read without signing in. Make it private first.`
- `Refused: git.example.com does not answer. Nothing new can be decided until it does. What runs goes on.`
- `Refused: the history of the map was rewritten. Attic stays as it is. To take the new one: loading-dock start git.example.com/marta/map`
- `Refused: Map.json on Attic has changes that are not saved, and the new history would drop them. Put them somewhere else first.`
- `Refused: the manifest of front-desk 0.4.0 has form 2, and Loading Dock 1.0.0 knows form 1. Take a newer Loading Dock first.`
- `Refused: the map gives front-desk no value for "page": the one https address of the page, with its port.`
- `Refused: "page" of front-desk may not change while the desk stands on Attic. Keys are tied to it.`
- `Refused: Loading Dock needs Linux with systemd, or macOS 13.5. Nothing was put on this computer.`

**What it leaves to others.** Engine Room decides where heavy work runs. Loading Dock never ends a program that clogs a computer; it only says so. One brick comes from its own repository, [the guards](<guards.md>), which stop an agent before it deletes, ends or commits what it should not.
