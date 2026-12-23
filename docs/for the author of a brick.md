# For the author of a brick

(not built yet)

This page belongs to the [design of Loading Dock](<design.md>), which explains the words map, plan, step, role and door.

Tilda Voss wrote Night Copy, which copies folders of one computer to another every night. Both are invented. A brick is a folder. The file `brick.json` says everything that Loading Dock has to know, and the commands do what only the brick can do. A command may be written in any language that is there on the computer.

```
night-copy/
  brick.json
  Agents.md          its part of the rules: how an agent brings a file back
  bin/
    set-up   check   take-down   try   back   old      Loading Dock calls these
    store    send    read-back                         the brick's own programs
```

## The file

`brick.json`, whole:

```json
{
  "brick": 1,
  "name": "night-copy",
  "title": "Night Copy",
  "version": "1.4.0",
  "about": "Copies folders of one computer to another every night.",
  "new": "The copies take a third less room.",
  "way_back": "until the first night",
  "systems": ["linux", "macos"],
  "rules": "Agents.md",
  "back": "bin/back",
  "roles": {
    "keeps": {
      "about": "Keeps the copies, and reads one back every day to see that it is whole.",
      "account": "its own",
      "set_up": "bin/set-up keeps",
      "take_down": "bin/take-down keeps",
      "check": "bin/check keeps",
      "looks": ["the program answers", "a copy was read back", "the second copy is at the storage"],
      "runs": { "store": { "run": "bin/store" } },
      "jobs": { "reading back": { "run": "bin/read-back", "at": "05:00", "longest_minutes": 60 } },
      "doors": { "7410": { "for": "sends", "try": "bin/try" } },
      "asks": {
        "storage key": {
          "kind": "secret",
          "about": "The key of your storage at example.net. You find it there under Account, Keys.",
          "waits_for_it": "the second copy of your recordings. The first one works without it.", "done_when": "example.net accepts the key"
        }
      },
      "settings": {
        "copies": { "about": "how many copies stay; without it all of them", "needed": false, "deletes": "the copies" },
        "mb_per_second": { "about": "how fast it takes a copy; without it 100", "needed": false }
      },
      "data": { "the copies": { "in": "/srv/night-copy", "older": "bin/old list", "delete": "bin/old delete" } }
    },
    "sends": {
      "about": "Sends its folders to the computer that keeps the copies.",
      "gives_to": "keeps",
      "set_up": "bin/set-up sends",
      "take_down": "bin/take-down sends",
      "check": "bin/check sends",
      "looks": ["every folder is there", "the other computer takes a copy", "last night's copy is whole"],
      "jobs": { "sending": { "run": "bin/send", "at": "02:00", "or_when_awake": true, "longest_minutes": 360 } },
      "settings": { "folders": { "about": "the folders to copy", "needed": true } }
    }
  }
}
```

| Field | What comes of it |
|---|---|
| `title` | the name in sentences and over the brick's part of the rules |
| `new`, `way_back` | the words in `refresh` and in the plan. `way_back` says until when the former version can take over; `never` is allowed. Without it there is always a way back. |
| `costs` | what the person starts to pay for with this brick, in one sentence. A plan that brings it waits for their yes. |
| `systems` | a plan is refused for a computer with another system |
| `needs` | other bricks, by name, that have to work on the same computer first. If one of them fails, this one waits. |
| `rules` | the brick's part of the rules for agents |
| `account` | `its own`: Loading Dock makes an account for this role and gives it the folders under `data`. That needs an administrator. Without the field, everything runs under the person's account. |
| `looks` | how many answers the check has to bring, and which one is missing |
| `runs` | a program that must always run. Loading Dock starts it, watches it and names it in a message. |
| `jobs` | a background job. Loading Dock runs it once at the set-up, sets the time, ends it after `longest_minutes` and notices when it is late. |
| `doors` | a door in the plan, and a trial from outside. `for` is a role of this brick or `owner`: the person, on their phone and on the computers that `tell` names in the map. Everybody else has to be refused, the person's other computers too. |
| `gives_to` | things go from this role to that one, so the cards are compared before anything is sent |
| `asks` | a step. The kinds are `secret`, `sign-in` and `click`. `about` says where to go and what to press, `done_when` what ends the step. A `sign-in` also has `begin`, a command that starts it. The step is done when the check no longer says `waits` for it. |
| `settings` | what may stand under `settings` in `Map.json`. `deletes` names the data that a setting lets go by itself. A plan that sets or changes such a setting is done only in the person's own window. |
| `data` | what goes only when the person deletes it, or by a setting with `deletes`. `older` and `delete` are needed when the brick can offer its oldest things. |

Loading Dock knows no brick by its name. A brick that does one of these four things says so in its role:

| Field of a role | For a brick such as | What stands there |
|---|---|---|
| `reads_rules` | an agent program | `file`, where it reads its rules, and `ask`, a command that asks it once whether it has read them |
| `takes_messages` | Front Desk, an agent program | `for`, which is `owner` or `lead`; `send`, a command that takes one message; and for the `owner` `opened`, which prints when the last one was opened |
| `names_heavy_jobs` | Engine Room | a command that prints the heavy jobs that run now, one on a line |
| `makes_computers` | virtual machines | `make`, `start`, `stop` and `delete`. `make` is given the line with which the new computer joins. |

## What a command is given

Each command and each program under `runs` and `jobs` finds the path of one file in `$LOADING_DOCK`. On Attic it says:

```json
{
  "computer": "Attic",
  "role": "keeps",
  "settings": { "mb_per_second": 20 },
  "home": "/var/lib/loading-dock/night-copy",
  "secrets": { "storage key": "/var/lib/loading-dock/night-copy/secrets/storage key" },
  "key": "/var/lib/loading-dock/night-copy/key",
  "others": [
    {
      "computer": "Desk", "role": "sends", "address": "desk.example.com",
      "key": "/var/lib/loading-dock/night-copy/others/Desk"
    }
  ]
}
```

- `settings` holds what the map says for this computer. What the map does not say is missing here, and the brick uses its own.
- `home` is the brick's own place for programs and settings. It goes with the brick. What must not go belongs under `data`.
- `secrets` names a file for each secret, readable only by the account of this role. Until the person has done the step, the entry is missing, and the check says `waits`. Never print a secret, and never pass one on as an argument.
- `key` is this computer's own key for this brick. `others` are the computers with the other role, each with its address and its public key. For a door that is for the `owner`, they are the computers that `tell` names. A door lets in whoever has one of these keys, and never goes by the address. A phone has none of them: how the brick knows the person's phone is the brick's own matter.

## What a command prints

Loading Dock calls the commands and reads what they print. Two or more spaces, or a tab, separate the columns of a line. No answer is never a good answer: a command that prints nothing, or stops with an error, counts as broken.

| It calls | The brick prints |
|---|---|
| `bin/set-up keeps look` | One line for each thing it would change: the thing, how it is, how it would be. Or `nothing to do`. It changes nothing. These lines go into the plan. Each check asks this too, and so finds what somebody changed by hand. From a client's computer only the number of lines goes out. |
| `bin/set-up keeps do` | Does it and prints `done`, or one sentence that says what failed. |
| `bin/check keeps` | One line for each look: `works`, `broken` or `waits`, then the look, then what mends it. With `waits` the last column is the name of one of the `asks`. |
| `bin/take-down keeps` | Takes away everything except the data and prints `done`, or one sentence that says what failed. |
| `bin/try <address>` | Knocks from another computer and prints `let in`, `refused`, or `no answer` when nobody was there to refuse. It also runs on computers without the brick, with a key made for the trial. For a trial without a key, `key` is missing in the file. |
| `bin/back 1.3.0` | `can go back` when that version can take over now, or `cannot go back` and one sentence that says why. |
| `bin/old list` | One line for each thing it would give up when room is short, the oldest first: name, size, date. |
| `bin/old delete <name> …` | Deletes the things with these names and no others, and prints each when it is gone. The names are those the person agreed to. Never count again. |
| `begin` of a `sign-in` | One line in three columns: the address to open, the code to type there, and until when it works. A `-` stands for what there is not. |
| `ask` | `read` or `not read`, or `not asked` and one sentence that says why, such as an account with nothing left. |
| `send` | It finds the message on standard input, and for a `lead` it is given the title of the conversation. It prints `taken`, or one sentence that says why not. A message is no question and is not counted as one. |
| `opened` | The day and the hour, such as `2027-03-17 08:55`, or `never`. |
| `make`, `start`, `stop`, `delete`, each with the name of the computer | `done`, or one sentence that says what failed. `make` finds the line for joining on standard input. |

**On a client's computer** Loading Dock passes on the fixed words of this table, the names under `looks`, the address and the code of a sign-in, and numbers. Every other name and every sentence that a command prints is shown on that computer alone.

A check of `keeps` on a bad day:

```
$ bin/check keeps
works    the program answers
broken   a copy was read back                the copy of 24 March is damaged; send a new one: night-copy send, on Desk
waits    the second copy is at the storage   storage key
```

A check has a minute. What takes longer belongs into a job, and the check reports the job's last result.

**Two versions meet.** A computer that sleeps gets the new version when it wakes. Until then the old `sends` talks to the new `keeps`, for days if need be. So a new version has to understand the one before it.

## Try it, then publish it

Tilda types this in the folder of the brick. At first the file still had three faults:

```
$ loading-dock brick .
night-copy 1.4.0 has 3 faults in brick.json. As long as they are there, no plan takes it.

  line 19   the role "keeps" has an empty "looks".
            Write one short sentence for each look, such as "the program answers".

  line 22   door 7410 has no "try".
            Name a command that knocks at it from another computer and says "let in", "refused" or "no answer".

  line 43   "bin/sned" is not in the folder.
            There is "bin/send". Is that the one?

Mend them and type it again: loading-dock brick .
```

When they are mended, the same command says `night-copy 1.4.0 is right` and lists what somebody gets who sets it up. It reads only the file. Whether the commands do what they say is seen at a set-up.

To try it on her own computers, she writes the folder into her map as the place it comes from: `"from": "~/Bricks/night-copy"`. The plan then says `night-copy 1.4.0, from a folder, not published`. Everything else is as it will be for others.

To publish it, she puts the folder into a repository that others can read and gives the commit the tag `1.4.0`. `from` is the address of that repository, and `refresh` finds a new version by its tag.

At a set-up Loading Dock takes the author at their word and looks:

- After `do` it asks `look` again. If something is still left to do, a second run would change something, and the brick is broken.
- It looks whether a program of the brick listens at a door that the file does not name. That is broken too.
- After `take-down` it looks for programs, jobs and doors of the brick, and says which is left.
- Two different sets of files under one number are refused.

## A new brick changes nothing in Loading Dock

Somebody adds the brick to `Map.json` with `from` and `version`, writes its role on a computer's card and makes a plan. A program that somebody else makes, such as Claude Code, becomes a brick the same way.
