# Rules, hooks and MCP servers

## Rules, with a part for some computers

Codex and Copilot each read one file of rules, so the parts are put together before they are laid. What all computers may know stands in the folder of the plugin. What is private stands in a set, and what is for one computer on its card.

`Plugins/tape-rules/plugin.json`

```json
{ "plugin": 1, "looks": true, "what": "The rules that every agent keeps",
  "settings": {
    "private": { "say": "rules for the person's own computers, a line each", "is": [] },
    "here":    { "say": "rules for this computer alone, a line each", "is": [] } } }
```

`Plugins/tape-rules/linux.sh`

```sh
up() {
  {
    cat "$PLUGIN/everywhere.md"
    [ -z "$private" ] || printf '\n## My own work\n\n%s\n' "$private"
    [ -z "$here" ] || printf '\n## On %s\n\n%s\n' "$COMPUTER" "$here"
  } > "$CACHE/rules.md"
  ! reaches claude || lay "$CACHE/rules.md" .claude/rules/tapes.md
  ! reaches codex || lay "$CACHE/rules.md" .codex/AGENTS.md
  ! reaches copilot || lay "$CACHE/rules.md" .copilot/copilot-instructions.md
}
```

`Plugins/tape-rules/mac.sh`

```sh
. "$PLUGIN/linux.sh"
```

`Plugins/tape-rules/everywhere.md`

```
# Tapes

- Never play an original twice. Work on the copy.
```

`Sets/Everyday.json`

```json
{ "plugins": { "tape-rules": { "private": ["- The harbour tapes are a gift. Tell nobody of them."] } } }
```

`Computers/Attic.json`

```json
{ "computer": 1, "name": "Attic", "system": "linux", "reach": { "ssh": "attic" },
  "works_for": ["Own work"], "sets": ["Everyday"],
  "plugins": { "tape-rules": { "here": ["- The tape machine is loud. Not after ten at night."] } } }
```

A file with rules that the person already has there is `other` in `plan`. Take its text into the plugin first.

## What crosses to a client's computer

`Clients/Tallow Street Radio/Sets/Broadcasts.json`

```json
{ "plugins": { "tape-rules": { "from": "own" } } }
```

**The whole folder of the plugin goes there, and stays there** in `~/.oma/loading-dock/data/tape-rules/plugin` as long as the plugin does: each file, whether or not the script lays it, with its comments and the defaults in its `plugin.json`. An `if` in the script keeps nothing back.

**Settings do not cross.** That computer gets those in the client's folder and the defaults. So `private` above is empty there, while a `private.md` in the folder would lie there for all to read.

What is private and too long for a set becomes a plugin of its own, such as a `skill`, that no client's set names. Before a yes to a crossing, read every file of the folder.

What the plugin `needs` comes from the client's folder or the public list. Another one of the person's own has to stand in the client's set too, with `"from": "own"`.

## A hook and an MCP server for Claude Code, Codex and Copilot

One agent plugin gives both to all three, and `agent_plugin` has Codex trust its hooks.

`Plugins/tape-tools/plugin.json`

```json
{ "plugin": 1, "looks": true, "what": "Agents can ask for the tapes, and hear of it when they start", "needs": ["node"] }
```

`Plugins/tape-tools/linux.sh`

```sh
up() {
  bring tools .
  launcher tape-tools node "$PROGRAM/server.mjs"
  agent_plugin tape-tools
}
```

`Plugins/tape-tools/mac.sh`

```sh
. "$PLUGIN/linux.sh"
```

`Plugins/tape-tools/tools/.claude-plugin/marketplace.json`

```json
{ "name": "marta-tapes", "owner": { "name": "Marta Quill" },
  "plugins": [{ "name": "tape-tools", "source": "./", "description": "The tapes, for agents" }] }
```

`Plugins/tape-tools/tools/.claude-plugin/plugin.json`

```json
{ "name": "tape-tools", "version": "0.0.1", "description": "The tapes, for agents",
  "hooks": "./hooks/start.json",
  "mcpServers": {
    "tapes": { "command": "sh", "args": ["-c", "PATH=\"$HOME/.oma/bin:$PATH\"; exec tape-tools"] } } }
```

`Plugins/tape-tools/tools/hooks/start.json`

```json
{ "hooks": { "SessionStart": [
    { "hooks": [{ "type": "command", "command": "sh \"$HOME/.oma/tape-tools/program/greet.sh\"" }] } ] } }
```

`Plugins/tape-tools/tools/greet.sh`

```sh
# What a conversation hears when it starts. Copilot takes it only in this form, and the others as it is.
text="Ask the tool tapes before you name a recording."
if [ -n "${COPILOT_PLUGIN_ROOT:-}" ]; then printf '{"additionalContext":"%s"}\n' "$text"; else echo "$text"; fi
```

`Plugins/tape-tools/tools/server.mjs`

```js
import { createInterface } from "node:readline";

const tools = [{ name: "tapes", description: "Prints the names of the tapes", inputSchema: { type: "object", properties: {} } }];
const does = {
  initialize: ({ protocolVersion }) => ({ protocolVersion, capabilities: { tools: {} }, serverInfo: { name: "tapes", version: "0.0.1" } }),
  "tools/list": () => ({ tools }),
  "tools/call": () => ({ content: [{ type: "text", text: "1974, Harbour, 3" }] }),
};
createInterface({ input: process.stdin }).on("line", (line) => {
  const { id, method, params } = JSON.parse(line);
  if (id === undefined) return;
  const said = does[method] ? { result: does[method](params) } : { error: { code: -32601, message: `There is no ${method}` } };
  console.log(JSON.stringify({ jsonrpc: "2.0", id, ...said }));
});
```

- **Put no `plugin.json` at the root of `tools`.** Codex 0.180.0 and Copilot 1.0.129 then read that one and leave out the MCP server in `.claude-plugin/plugin.json`.
- **A bare `node` in an entry is the first one on the `PATH` of the agent program,** often the person's own, and too old. Or there is none, when that program was not started in a terminal. So the entry puts `~/.oma/bin` first and calls a command of `launcher`. That finds the Node of Loading Dock, and where the person's own serves in its place, that one. A hook that needs Node is written the same way.
- The hook names its script by the path in `~/.oma`, because `${CLAUDE_PLUGIN_ROOT}` may be a copy that goes with the next version.
- Copilot 1.0.129 does not run this hook in a conversation that starts in the home folder itself, because the plugin lies below it. In every other folder it does.

## Straight into the files of a program

For a server that somebody else runs, an entry is enough:

`Plugins/tape-prices/plugin.json`

```json
{ "plugin": 1, "looks": true, "what": "Agents can ask what a tape is worth",
  "settings": { "server": { "say": "the address of the MCP server", "is": "https://prices.example/mcp" } } }
```

`Plugins/tape-prices/linux.sh`

```sh
up() {
  at=$(quoted "$server")
  ! reaches claude || fields .claude.json mcpServers.tape-prices "{ \"type\": \"http\", \"url\": $at }"
  ! reaches copilot || fields .copilot/mcp-config.json mcpServers.tape-prices "{ \"type\": \"http\", \"url\": $at, \"tools\": [\"*\"] }"
  if reaches codex && have codex; then codex_fields mcp_servers.tape-prices.url "$at"; fi
  ! reaches claude || item .claude/settings.json hooks.SessionStart \
    '{ "hooks": [{ "type": "command", "command": "echo Prices are in the tool tape-prices." }] }'
}
```

`Plugins/tape-prices/mac.sh`

```sh
. "$PLUGIN/linux.sh"
```

- Codex checks its config after each field. A server that it starts itself needs `command` before `args`: `codex_fields mcp_servers.tapes.command '"sh"' mcp_servers.tapes.args '["-c", "…"]'`.
- A hook is one entry of a list, so it comes with `item`, and those of others stay. For Copilot `lay` a file of its own in `.copilot/hooks/`. Codex runs a hook in its own files only after the person has trusted it with `/hooks`, so for Codex take an agent plugin.
- A key does not belong into such an entry: the repository would have it. Give the program the path of a file, as in [A service of one's own](A%20service%20of%20one's%20own.md).
