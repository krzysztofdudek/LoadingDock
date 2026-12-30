# The repository

Marta Quill restores old recordings. Desk is her laptop. Attic is a small computer that is always on. Booth is a virtual machine for one client, Tallow Street Radio.

```
Computers/Desk.json
Computers/Attic.json
Sets/Everyday.json
Areas/Own work.json
Plugins/tape-names/                      her own plugin (skill write-a-plugin)
Clients/Tallow Street Radio/             laid out like the whole
  Computers/Booth.json
  Sets/Broadcasts.json
  Areas/Tallow Street Radio.json
```

## A computer

`Computers/Desk.json`, where she sits:

```json
{ "computer": 1, "name": "Desk", "system": "macos",
  "works_for": ["Own work"], "sets": ["agent-programs", "t3-code", "Everyday"],
  "plugins": { "tailscale": {} } }
```

`Computers/Attic.json`:

```json
{ "computer": 1, "name": "Attic", "system": "linux", "always_on": true, "reach": { "ssh": "attic" },
  "works_for": ["Own work"], "sets": ["agent-programs", "t3-code", "Everyday"],
  "plugins": {
    "codex": false,
    "tailscale": {},
    "front-desk": { "computers": ["Desk=BKedvx…@Own work"] }
  } }
```

| Field | |
|---|---|
| `computer` | the form of the card, now 1 |
| `name` | the name of the file. Never the same twice, clients included |
| `system` | `linux` or `macos` |
| `works_for` | the areas whose work is done there, the main one first |
| `sets` | the names of the sets, from `Sets/` or the public list |
| `plugins` | what only this computer has, or has in another way. `false` takes one away. A plugin that changes the system comes only when it is named here |
| `reach` | how ssh gets there from here. Without it, it is the computer where the person sits |
| `always_on` | `true` when silence of this computer means that something is broken |
| `terminal` | `false` when the person's own terminal there is not to find the commands in `~/.oma/bin` |

**Additions for a separate machine.** Beside the card of a computer with `orbstack-machine`, a file of the same name with `.md`, such as `Computers/Booth.md` (a client's in the client's folder), holds what the person wants every agent there to know. It follows the plugin's note. Without that plugin the computer stops.

## A set

Plugins with their settings, under one name. `Sets/Everyday.json`:

```json
{ "plugins": {
    "house-rules": {},
    "front-desk": { "page": "https://attic.example.ts.net:4600", "desk_on": "Attic", "person": "Marta Quill" },
    "tape-names": {}
} }
```

**A plugin that changes the system never comes with a set.** The card names it itself, as `"awake": {}`. What a set gives it as settings still counts then.

**What wins:** the card over the set, a later set over an earlier one, a set over the plugin's own default. A setting that is missing, or a field or setting that nobody knows, stops that computer before its first change. The program names it.

**What a setting takes** stands behind `takes` in the `plugin.json`: `true or false`, a `number`, a `port`, or one of the words in a list. A number, `true` and `false` may stand with or without quotes. Another value stops that computer too.

**Further settings of a program** (`more` of `caretaker`, `engine-room` and `t3-code`) and `may` of `concierge` take `{ }`, as the program itself has them:

```json
{ "plugins": {
    "caretaker": { "more": { "tell": { "jobs": false }, "limits": { "disk_free_gb": 60 } } },
    "concierge": { "laptop": "Desk", "hosts": ["Attic=attic: garden"],
      "may": { "Attic": { "sites": ["https://garden.example"], "scripts": { "new-tools": ["days"] } } } }
} }
```

The older form, a list of texts such as `["tell.jobs=false", "limits.disk_free_gb=60"]`, means the same and stays valid. One setting has one form, and the card's takes the place of the whole one of a set.

**Where a plugin comes from:** `Plugins/` of the repository, else the public list. With `"from"` it comes from a git repository of somebody else, which has it in `Plugins/<name>/` too, and then `"version"` names a commit, as in

```json
{ "plugins": { "tallow-tools": { "from": "https://git.example.org/tallow/agent-tools", "version": "4be1c09" } } }
```

**Every plugin takes `"data"`,** a path for its large data when that has to lie elsewhere. It begins with `/` or `~/`.

**Every plugin takes `"agents"`,** the agent programs it reaches, by the names of their plugins: `claude-code`, `codex`, `copilot`, `antigravity`, `grok`. Without it every agent program of the computer gets the plugin. Here `tape-names` stays out of Copilot:

```json
{ "plugins": { "tape-names": { "agents": ["claude-code", "codex"] } } }
```

`[]` is nobody, and the rest of the plugin stands all the same. What an agent program has already from a plugin and is shut out of later, `plan` names with `goes`, when the `plugin.json` says `looks`; what somebody else put into that program stays. When none of the named programs is on a computer, nobody gets it there, and `up` says so. In a plugin of the person's own, what the script itself writes into a program's files heeds `agents` only behind `reaches`, as the skill write-a-plugin says. A plugin that reaches fewer programs by itself, such as `agent-desktops`, gets no more by it. The list says where Loading Dock puts things: a program that also reads another one's folders still finds them there.

## The public list

It lies beside this skill, in `../../Plugins` and `../../Sets`. The settings of a plugin stand in its `plugin.json`, each with what it says and its default. What it needs comes by itself.

| Set | What it holds |
|---|---|
| `agent-programs` | `claude-code`, `codex`, `copilot`. Take away with `false` what the person does not use |
| `t3-code` | `t3-code`. The phone and the other computers reach it by `tailscale`, which each card names itself |
| `tools` | `tools`, the commands agents look for; `documents`, which turns PDF and Office files into text |

| Plugin | What it is |
|---|---|
| `house-rules` | how agents and people work together. It reads the areas below |
| `front-desk` | one page on which agents ask, and the person answers, also from the phone |
| `lawcheck` | checks the code of a repository against its own rules |
| `whycheck` | keeps the agreed sentences about how a product works |
| `caretaker` | sees which conversation takes too much of a computer, and tells its agent to end what it no longer needs |
| `engine-room` | heavy commands of agents, such as a whole test suite or a build, take turns, on one computer or on several that share a queue |
| `mail-room` | pages and sign-ins that agents open on other computers come up where the person sits, and files go both ways |
| `concierge` | a signed-in browser for agents, for pages without an API. Signing in is on the computer where the person sits; the others in `hosts` use that browser to read |
| `stenographer` | records the person's meetings on the Mac where they hold them, and writes down who said what |
| `records-room` | an archive of what the person and their agents said at work. One computer with Linux keeps it (`store`), the others bring to it and ask it. Set up that one first |
| `tailscale` | the private network, and `address <name>`, which finds a service in it. Changes the system |
| `docker` | says whether Docker works, and gives the line that brings it. Changes the system |
| `watched-files` | on Linux, browsers and dev servers can watch enough files. Changes the system |
| `git-guard` | stops an agent that is about to push a key, or a word of the person's list, to a public repository. With `before` it asks a command of the person's own before every git command, not only commit and push: its `Agent.md` shows one |
| `awake` | a computer on its charger does not sleep, so agents go on working. On battery as before. Changes the system |
| `orbstack-machine` | only on a separate Linux machine in OrbStack: makes it ready, and tells agents what it is. Changes the system |
| `agent-desktops` | only in such a machine: a desktop for each agent, which the person watches in their browser. Changes the system |
| `antigravity` | Antigravity CLI, the agent program of Google |
| `grok` | Grok Build, formerly Cursor, the agent program of xAI |
| `node`, `basics` | what others need |

## An area

Work that is kept apart. `Areas/Own work.json`:

```json
{ "area": 1, "name": "Own work", "kind": "own", "lead": "Marta Quill",
  "agents_on": ["Desk", "Attic"] }
```

Each computer gets the cards that stand under `works_for`, in `~/.oma/areas`. They tell agents whose work they have in front of them. The skill `areas` of House Rules explains every field. Nothing here makes a Workspace, so `workspace_folder` stays off the card until that folder is on each computer of `agents_on`.

## A client

A client's folder is laid out like the whole. A computer in it is put together from that folder and the public list, and from nothing else, so that nothing of the person or of another client gets there by mistake. The client's own things lie in the client's repository, and that computer fetches them with its own sign-in.

`Clients/Tallow Street Radio/Computers/Booth.json`:

```json
{ "computer": 1, "name": "Booth", "system": "linux", "reach": { "ssh": "booth" },
  "works_for": ["Tallow Street Radio"], "sets": ["Broadcasts"] }
```

Should one plugin of the person stand there too, the client's set says so by name, and only that plugin crosses. Ask the person before you write it. `Clients/Tallow Street Radio/Sets/Broadcasts.json`:

```json
{ "plugins": { "claude-code": {}, "house-rules": {}, "tape-names": { "from": "own" } } }
```

`Clients/Tallow Street Radio/Areas/Tallow Street Radio.json`:

```json
{ "area": 1, "name": "Tallow Street Radio", "kind": "client", "agents_on": ["Booth"],
  "recognise": { "computers": ["Booth"], "repositories": ["git.example.org/tallow/*"], "words": ["tallow"] } }
```

## What lies on each computer

```
~/.oma/
  areas/          the cards for this computer, and its name
  front-desk/     config  data  cache  program
  house-rules/    the same four, as for every plugin
  loading-dock/   what stands here, with the scripts that take it off
```

A backup is `config` and `data` of each, without `data/local`, where a plugin keeps sign-ins.
