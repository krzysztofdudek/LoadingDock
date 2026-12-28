# How to write a manifest

(not built yet)

A manifest says how Loading Dock sets up one version of a brick. It is one JSON file in this repository, `Manifests/<Brick>/<version>.json`, and only its name says the version. In a map, `Proving Ground` is called `proving-ground`. The brick knows nothing of Loading Dock, so whoever knows the brick can write its manifest.

**It is a brick when the map names its version** and Loading Dock brings the files, whoever wrote it. A program that updates itself, or that its maker's own line sets up, is one of the [programs of others](#programs-of-others).

For a new version you copy the last file, give it the new number and change the commit or the sum. Three manifests here are real: [Lawcheck](<../Manifests/Lawcheck/0.2.0.json>), [Whycheck](<../Manifests/Whycheck/0.1.0.json>) and [Proving Ground](<../Manifests/Proving Ground/0.3.0.json>).

The computers in the examples are invented. The [design](<design.md>) explains the words map, role, step and door.

## The file

| Field | What it says |
|---|---|
| `form` | `1`, the number of this form. A Loading Dock that is too old for it changes nothing. |
| `title` | the name in sentences |
| `files` | where this version comes from. It names exactly these files, by a commit or a sum. |
| `programs` | a short name for each program, and the words that start it. Paths begin in the folder of this version. `node` is the Node that Loading Dock brings. |
| `values` | what the map has to give, each with one line that a person reads |
| `back_to` | the oldest version that can still read what this one writes. Without it every older one can. |
| `asks_first` | `{ "costs": "…" }` when this version makes the person pay for what was free, or `{ "loses": "…" }` when old data cannot be kept until it works. The sentence stands in the plan, and the plan waits for a yes. A new form of the data that keeps the old one is neither. |
| `everywhere` | what happens on every computer that has the brick |
| `roles` | what comes on top on the computer that has a role |

`everywhere` and each role hold operations and these fields:

| Field | What it says |
|---|---|
| `needs` | what has to be there already: `git`, `curl`, `tailscale`, `macos 13.5`. Everything that is missing on a computer becomes one line for the person. |
| `check` | a command of the brick that ends with 0 when it works. It also has to notice when a job of the brick did not run in time. |
| `order` | `first` or `last`: when computers with this role change |
| `before_removal` | commands that run before this part goes, each beside the one that undoes it. When one fails, the removal stops and waits for the person, who can let it go on without. So let it end with 0 when there is nothing to end. |
| `stays` | values that may not change while this part stands there. In a list, more may be added. |

**Where a role and `everywhere` use one name,** the role's entry counts, also while the role still waits for a value.

**`{page}`** stands for a value of the map. `{lasting?}` may be missing, and then its field is left out. `{computer}`, `{version}`, `{system}` (`linux` or `macos`) and `{processor}` (`x64` or `arm64`) are always known. A computer gets only the values that its own parts use.

**No password, no private key and nothing about one person** stands in a manifest. Addresses, names and public keys are values, and they come from the map.

## The eight operations

There are no others. Whatever does not fit is a step.

| Operation | You write | Loading Dock does | It is undone by |
|---|---|---|---|
| `files` | one or more of these: `git` with a `commit`; `npm` with a `sum` and `before`, the day after which no package of others is taken; `archive` with `sums`, one for each system | lays them into `~/.local/share/<brick>/<version>/`, and `current` names the version that counts. The files of `git` and of an archive lie at its top, and a package of npm under `node_modules/<name>/`. | deleting the folder once no program runs from it |
| `settings` | a path, and the whole text; or a path, and `fields` with single ones | writes the file so that only this account can read it, or sets only these fields in a file of somebody else | deleting the file, or putting back what stood in the fields |
| `services` | a name, a program and its words | keeps it running, and starts it again after a change of files or settings | stopping it and deleting its files |
| `commands` | names out of `programs` | puts each into `~/.local/bin` | deleting them |
| `plugin` | `folder`, and `into`: the agent programs it is made for | adds it to those of them that are installed | removing it with all that the agent program kept of it |
| `doors` | a port, where it leads (`to`), and what a `stranger` gets | opens it to the private network. Without `to` the brick opens the port itself. Loading Dock only has it tried and cannot close it. | closing it |
| `steps` | `say`, or `line` for a terminal; `until`, a command that ends with 0 when it is done; `back`, how to take it back | shows it and goes on with the rest | showing `back`, and waiting for it before the files go |
| `leftovers` | `goes`: what the brick wrote for itself. `asks`: what may matter to somebody | nothing, until the brick goes | deleting `goes`. What lies under `asks` stays until the person deletes it, so it may not lie inside `goes`. |

A file that Loading Dock did not write, or that somebody changed since, is replaced only after a yes.

### What a stranger gets

After each change another computer knocks at the door without any key. So the manifest has to say what is right:

```json
"doors": { "{port}": { "to": "http://127.0.0.1:{port}", "stranger": { "/": 200, "POST /look": 404 } } }
```

- Name one address that anybody may see, so that a silent door is not taken for a closed one.
- Name one that refuses. It has to be one that would let in somebody with a key, asked in the same way. An address that does not exist answers 404 too and proves nothing.
- A door that does not speak to strangers at all says `"stranger": "nothing"`.

A stranger who gets less than 400 where the manifest says 400 or more, or anything where it says `nothing`, has got in.

### Steps

- **Put into the text every value that opens the step again.** A step that is done opens again when a value in its text changes. When the desk of Front Desk moves, every computer has to trust the new page, so `{page}` stands in the text.
- **A step waits for what it names, and the rest goes on.** While one is open, the brick waits, and a failing `check` is not called broken.
- **At a first setup** a value that the map lacks is an open step too. At an update a missing value stops the brick before anything changes.
- **A key that has to go from one computer to another** is a step for the person, unless the brick has a command for it. An agent that carries a key takes it through its conversation.

### Jobs at a set time

There is no field for them. A brick runs them itself, in a service, and its `check` says when the last one is too old.

## An example: Front Desk

This uses almost everything. Front Desk has no public release yet, so the commit is made of zeros. The names of its commands, settings and files may change, here and in the design, because its public pages do not show all of them yet.

```json
{
  "form": 1,
  "title": "Front Desk",
  "back_to": "0.1.0",
  "files": { "git": "https://github.com/krzysztofdudek/FrontDesk", "commit": "0000000000000000000000000000000000000000" },
  "programs": {
    "front-desk": ["node", "src/programs/front-desk.ts"],
    "service": ["node", "src/programs/service.ts"],
    "copies": ["node", "src/programs/copies.ts"]
  },
  "values": {
    "desk": "the name of the desk",
    "page": "the one https address of the page, with its port. Keys are tied to it",
    "network": "the name of the private network that stands in that address",
    "port": "the port of the page",
    "area": "the area whose questions are asked on this computer",
    "areas": "the areas on the desk",
    "computer_keys": "each computer with its area and the public half of its key",
    "people": "who answers. Keys here are for the first start only; add later devices on the page"
  },
  "everywhere": {
    "settings": {
      "~/.config/front-desk/computer.json": {
        "form": 1,
        "server": { "address": "{page}", "key_file": "~/.config/front-desk/key" },
        "desk": "{desk}", "area": "{area}", "name": "{computer}", "network": "{network}", "pages": ["{page}"]
      }
    },
    "services": { "front-desk": { "run": ["service"] } },
    "commands": ["front-desk"],
    "plugin": { "folder": "plugin", "into": ["claude-code", "codex", "copilot"] },
    "check": ["front-desk", "status"],
    "steps": [
      {
        "say": "Type front-desk key on {computer} and have the line that it prints put into the map, under computer_keys. Then type front-desk trust there, with --person, your name, and the 20 digits that {page} shows.",
        "until": ["front-desk", "status"],
        "back": "Take {computer} out of computer_keys in the map."
      }
    ],
    "leftovers": { "goes": ["~/.config/front-desk"] }
  },
  "roles": {
    "desk": {
      "order": "last",
      "needs": ["tailscale"],
      "stays": ["page", "people"],
      "settings": {
        "~/.local/state/front-desk/desk/desk.json": {
          "form": 1,
          "desk": "{desk}", "address": "{page}", "network": "{network}", "port": "{port}",
          "areas": "{areas}", "computers": "{computer_keys}", "people": "{people}", "first_keys": ["{computer}"]
        }
      },
      "services": { "front-desk": { "run": ["service", "~/.local/state/front-desk/desk"] } },
      "doors": { "{port}": { "to": "http://127.0.0.1:{port}", "stranger": { "/": 200, "POST /look": 404 } } },
      "steps": [
        {
          "say": "With no key under people nobody can answer yet. Type front-desk first-key on {computer} and type the digits that it prints on your phone, at {page}."
        }
      ],
      "leftovers": { "asks": { "~/.local/state/front-desk/desk": "every question and every signed answer" } }
    },
    "copies": {
      "services": { "front-desk.copies": { "run": ["copies"] } },
      "leftovers": { "asks": { "~/.local/state/front-desk/copies": "the daily copies of the desk" } }
    }
  }
}
```

**When the desk moves to another computer,** the page gets another address. Type `front-desk first-key --again` at the old address first. Then the role goes to the other computer in the map, with the new `page`. Afterwards come `front-desk first-key` there and `front-desk trust` on every computer, and both steps open by themselves. The questions stay where they were.

### What belongs to a brick

Loading Dock calls nobody when the work of a brick takes much of a computer, and tidies nothing away that a brick has made in Docker. What runs in a service of the manifest is known. For everything else that the brick starts or makes, it sets a mark itself. There is no field for it. The mark is a name that begins with the name of the brick in the map:

| Where | The mark | At Engine Room it will be |
|---|---|---|
| Docker | a label with a value, and a dot after the name of the brick | `engine-room.run` |
| Linux | a slice of systemd, without the `-`, which means "inside of" there | `engineroom.slice` |
| macOS | the label of a service of launchd, with a dot after the name of the brick | `engine-room.worker.…` |

A label without a value is no mark, because an image hands its labels on to every container.

## What other bricks need

**Engine Room** will need three things that Front Desk does not:

```json
"services": { "engine-room.receiver": { "run": ["receiver"], "mac": ["SessionCreate", "AbandonProcessGroup"] } },
"before_removal": [ { "run": ["lease", "out"], "undo": ["lease", "in"] } ],
"doors": { "{port}": { "stranger": "nothing" } }
```

- **`mac`** takes these two words and no others. They are keys of launchd.
- **`before_removal`** runs before anything else changes, while the old settings still name the old queue.
- **Every service is started through one script,** quoted as `'<home>/.local/share/<brick>/start' <program>`, and the words after the program are passed on. Engine Room will find its own service by that text.

**Records Room** will come as an archive for each system:

```json
"files": {
  "archive": "https://github.com/krzysztofdudek/RecordsRoom/releases/download/v{version}/records-room-{system}-{processor}.tar.gz",
  "sums": { "linux-arm64": "…", "linux-x64": "…", "macos-arm64": "…" }
}
```

An archive is for a brick whose releases use the words of `{system}` and `{processor}`.

## Programs of others

Claude Code, Codex, Copilot and T3 have a manifest without `files`. The number in its name counts the manifest and not the program. Its step holds the line of the program's maker, and Loading Dock leaves the program alone from then on. T3's is for Linux, because on a Mac T3 is an app. This is [Claude Code's](<../Manifests/Claude Code/1.json>):

```json
{
  "form": 1,
  "title": "Claude Code",
  "everywhere": {
    "needs": ["curl"],
    "steps": [
      {
        "line": "curl -fsSL https://claude.ai/install.sh | bash",
        "until": ["claude", "--version"],
        "back": "rm ~/.local/bin/claude && rm -r ~/.local/share/claude"
      },
      { "say": "Type claude auth login on {computer}.", "until": ["claude", "auth", "status"] }
    ]
  }
}
```

Never write a setting that switches off the program's own updating.

## Before you publish it

- **Try it.** Push the draft to a branch or a pull request here. Use a map made for this, with one computer that you can spare, and put the commit of the draft under `manifests`. Set the brick up there from nothing, and once more over the version before. Then take it out, and look for what is still there. In your own map a shorter `on` takes the brick off the other computers.
- **A mistake may be mended** under the same number. Another commit or sum needs a new number.
- **Whoever can write a manifest reaches every computer that takes it.** Read the commit that it names.
