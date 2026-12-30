# The files that a page of the texts shows: each in a block of its own, behind a line that holds nothing but its path.
files_of() { # page, the system for the cards
  awk '
    /^```/ { if (inside) { inside = 0; path = "" } else if (path != "") inside = 1; next }
    inside { print path "\t" $0; next }
    /^`(Computers|Sets|Areas|Clients|Plugins)\/[^`]*`$/ { path = substr($0, 2, length($0) - 2); next }
    NF { path = "" }
  ' "$1" > "$BED/blocks"
  cut -f 1 "$BED/blocks" | sort -u > "$BED/paths"
  while IFS= read -r path; do rm -f "$path"; done < "$BED/paths"
  while IFS= read -r line; do
    path=${line%%"$(printf '\t')"*}
    mkdir -p "$(dirname "$path")"
    printf '%s\n' "${line#*"$(printf '\t')"}" >> "$path"
  done < "$BED/blocks"
  for path in Computers/*.json; do [ ! -f "$path" ] || swap "$path" '"system": "[a-z]*"' "\"system\": \"$2\""; done
}

# What the examples need besides: an area, a network, and a Node that Loading Dock brought.
around_an_example() {
  cd "$BED/desk/fleet" || exit 1
  echo '{ "area": 1, "name": "Own work", "kind": "own" }' | put "Areas/Own work.json"
  echo '{ "plugins": {} }' | put Sets/Everyday.json
  for one in basics node tailscale; do
    echo "{ \"plugin\": 1, \"looks\": true, \"what\": \"An invented $one\" }" | put Plugins/$one/plugin.json
    echo ':' | tee Plugins/$one/linux.sh > Plugins/$one/mac.sh
  done
  echo 'up() { launcher node echo the node of Loading Dock; }' | tee Plugins/node/linux.sh > Plugins/node/mac.sh
}

# The second "up" of an example changes nothing, and says nothing.
quiet() {
  before=$(all_of desk; all_of attic)
  dock up
  is "$ended" 0 "the end of the second up"
  is "$(printf '%s\n' "$said" | grep '^  [a-z-]*: ')" "" "lines about changes in the second up"
  same "$before" "$(all_of desk; all_of attic)" "the second up changed something"
}

network_of_attic() { # the names of the others
  mkdir -p "$BED/attic/.tools"
  {
    printf '{\n"Self": {\n"DNSName": "attic.example.ts.net.",\n"TailscaleIPs": [\n"192.0.2.1"\n]\n}'
    at=2
    for one; do
      printf ',\n"%s": {\n"DNSName": "%s.example.ts.net.",\n"TailscaleIPs": [\n"192.0.2.%s"\n]\n}' "$one" "$one" $at
      at=$((at + 1))
    done
    printf '\n}\n'
  } > "$BED/attic/.tools/status.json"
}

tape_desk_on() { # system
  around_an_example
  files_of "$here/skills/write-a-plugin/A service of one's own.md" "$1"
  network_of_attic desk phone
  echo here | put "$BED/web/127.0.0.1:4610"
  dock plan
  is "$ended" 0 "the end of plan"
  has "* opens    tape-desk: The list of your tapes, to the computers that you name in guests"
  has '* opens    tape-desk: guests is "Desk"'
  has "service tape-desk"
  has "port 4610"
  hasnt "unknown"
  dock up
  is "$ended" 0 "the end of up"
  has "opened port 4610 to the private network"
  has "waits    tape-desk: Type on Attic: ~/.oma/bin/tape-desk-key. It asks for the key of the tape archive"
  hasnt "broken"
  is "$(printf '%s\n' "$said" | grep -c '^  waits')" 1 "the lines that wait, and none of Desk"
  is "$(cat "$BED/attic/.oma/tape-desk/config/guests")" 192.0.2.2 "who may ask"
  # The line that check gives, typed on Attic.
  typed_key=$(echo invented-word | HOME=$BED/attic "$BED/attic/.oma/bin/tape-desk-key")
  case $typed_key in *invented-word*) wrong "the key is shown" ;; esac
  key=$BED/attic/.oma/tape-desk/data/local/key
  is "$(cat "$key")" invented-word "the key"
  is "$(ls -l "$key" | cut -c 1-10)" -rw------- "who may read the key"
  dock check
  hasnt "waits"
  hasnt "broken"
  is "$(grep -rl invented-word "$BED/desk" "$BED/attic" | sed "s|$BED/||")" attic/.oma/tape-desk/data/local/key "where the key lies"
  quiet
  hasnt "waits"
  gone "$BED/desk/.tools/running/tape-desk"
  gone "$BED/desk/.tools/doors"

  # What each side calls.
  printf '#!/bin/sh\nfor last; do :; done\necho "$last"\n' > "$BED/tools/curl"
  is "$(HOME=$BED/desk "$BED/desk/.oma/bin/tape-desk")" https://attic.example.ts.net:4610/tapes "what Desk calls"
  is "$(HOME=$BED/attic "$BED/attic/.oma/bin/tape-desk")" http://127.0.0.1:4610/tapes "what Attic calls"

  # A guest comes, and goes.
  swap Sets/Tapes.json '"Desk"\]' '"Desk", "Phone"]'
  dock up
  hasnt "closed port"
  is "$(paste -s -d , "$BED/attic/.oma/tape-desk/config/guests")" 192.0.2.2,192.0.2.3 "who may ask, with the phone"
  swap Sets/Tapes.json ', "Phone"\]' ']'
  dock up
  has "closed port 4610"
  has "opened port 4610"
  is "$(cat "$BED/attic/.oma/tape-desk/config/guests")" 192.0.2.2 "who may ask, without the phone"
  # Desk gets another address.
  network_of_attic phone desk
  dock check
  has "broken   tape-desk: a computer in guests has another address in the private network now"
  dock up
  is "$(cat "$BED/attic/.oma/tape-desk/config/guests")" 192.0.2.3 "the new address"

  for one in Attic Desk; do swap Computers/$one.json ', "Tapes"' ''; done
  dock up
  has "the key of the tape archive stays. To delete it, type on Attic: rm '"
  has "tape-desk: gone"
  gone "$BED/attic/.tools/running/tape-desk"
  is "$(cat "$BED/attic/.tools/doors")" "" "the open ports of attic"
  is "$(find "$BED/desk" "$BED/attic" -path '*tape-desk*' ! -type d ! -path '*/fleet/*' | sed "s|$BED/||")" attic/.oma/tape-desk/data/local/key "what is left"
}

the_service_in_the_text_stands_and_goes() { # case
  tape_desk_on linux
}

the_service_in_the_text_stands_and_goes_on_a_mac() { # case
  tape_desk_on macos
}

# The program of that service itself, with a Node of this computer and an invented archive. Without a Node there is nothing to run.
the_service_in_the_text_lets_in_only_its_guests() { # case
  [ -n "$real_node" ] || { echo "skipped: no Node here"; return 0; }
  cd "$BED/desk/fleet" || exit 1
  files_of "$here/skills/write-a-plugin/A service of one's own.md" linux
  echo 192.0.2.2 > "$BED/guests"
  put "$BED/ask.mjs" <<'END'
import http from "node:http";
import { rmSync, writeFileSync } from "node:fs";
const [program, socket, guests, key] = process.argv.slice(2);
globalThis.fetch = async (to, { headers }) => new Response(`${to} ${headers.authorization}\n`);
// The desk listens on a file in place of its port, so that tests side by side do not meet.
const listen = http.Server.prototype.listen;
const ready = new Promise((done) => {
  http.Server.prototype.listen = function (port, host) {
    console.log(port, host);
    return listen.call(this, socket, () => done(this));
  };
});
process.argv = ["node", program, "4610", guests, key, "https://archive.example/tapes"];
await import(program);
const desk = await ready;
const call = (headers, path = "/tapes") => new Promise((done) => http.get({ socketPath: socket, path, headers, agent: false }, (answer) => {
  let text = "";
  answer.on("data", (part) => { text += part; }).on("end", () => { console.log(answer.statusCode, text.trim()); done(); });
}));
await call({});
writeFileSync(key, "invented-word\n");
await call({});
await call({ "x-forwarded-for": "192.0.2.2" });
await call({ "x-forwarded-for": "192.0.2.9" });
await call({ "x-forwarded-for": ["192.0.2.9", "192.0.2.2"] });
await call({ "x-forwarded-for": "" });
await call({}, "/");
rmSync(guests);
await call({ "x-forwarded-for": "192.0.2.2" });
desk.close();
END
  said=$("$real_node" "$BED/ask.mjs" "$PWD/Plugins/tape-desk/program/desk.mjs" "$BED/s" "$BED/guests" "$BED/key" 2>&1)
  same "4610 127.0.0.1
502 The key is missing, or the archive does not answer.
200 https://archive.example/tapes Bearer invented-word
200 https://archive.example/tapes Bearer invented-word
403 This computer is not in guests.
403 This computer is not in guests.
403 This computer is not in guests.
404 Ask for /tapes.
502 The key is missing, or the archive does not answer." "$said" "what the desk answers"
}

rules_on() { # system
  around_an_example
  files_of "$here/skills/write-a-plugin/Rules, hooks and MCP servers.md" "$1"
  echo "{ \"computer\": 1, \"name\": \"Desk\", \"system\": \"$1\", \"works_for\": [\"Own work\"], \"sets\": [\"Everyday\"] }" > Computers/Desk.json
  client
  rm -r "Clients/Tallow Street Radio/Plugins"
  files_of "$here/skills/write-a-plugin/Rules, hooks and MCP servers.md" "$1"
  swap "Clients/Tallow Street Radio/Computers/Booth.json" '"system": "[a-z]*"' "\"system\": \"$1\""
  dock plan
  is "$ended" 0 "the end of plan"
  has "comes    tape-rules: The rules that every agent keeps"
  has "new      ~/.claude/rules/tapes.md, ~/.codex/AGENTS.md, ~/.copilot/copilot-instructions.md"
  has "(one of your own plugins, which crosses to this client's computer)"
  dock up
  is "$ended" 0 "the end of up"
  hasnt "broken"
  hasnt "waits"
  for file in .claude/rules/tapes.md .codex/AGENTS.md .copilot/copilot-instructions.md; do
    said=$(cat "$BED/attic/$file")
    has "Never play an original twice"
    has "- The harbour tapes are a gift"
    has "## On Attic"
    has "- The tape machine is loud"
    said=$(cat "$BED/desk/$file")
    has "- The harbour tapes are a gift"
    hasnt "## On"
    is "$(cat "$BED/booth/$file")" "$(cat Plugins/tape-rules/everywhere.md)" "the rules of the client's computer"
  done
  # What the page says of a crossing: no setting of Marta, and each file of the folder.
  is "$(grep -rl -e harbour -e 'tape machine' "$BED/booth")" "" "files with private rules at the client"
  echo "not for others" > Plugins/tape-rules/private.md
  dock up Booth
  there "$BED/booth/.oma/loading-dock/data/tape-rules/plugin/private.md"
  rm Plugins/tape-rules/private.md
  dock up
  quiet
  echo '{ "plugins": {} }' > Sets/Everyday.json
  swap Computers/Attic.json '"tape-rules": {.*' '} }'
  dock up
  has "tape-rules: gone"
  is "$(find "$BED/desk" "$BED/attic" -name 'tapes.md' -o -name AGENTS.md -o -name copilot-instructions.md)" "" "rules that are left"
}

the_rules_in_the_text_have_a_part_for_each_computer() { # case
  rules_on linux
}

the_rules_in_the_text_have_a_part_for_each_computer_on_a_mac() { # case
  rules_on macos
}

tools_on() { # system
  around_an_example
  files_of "$here/skills/write-a-plugin/Rules, hooks and MCP servers.md" "$1"
  echo '{ "plugins": { "tape-tools": {}, "tape-prices": {} } }' > Sets/Everyday.json
  swap Computers/Attic.json '"tape-rules": {.*' '"node": {} } }'
  echo '{ "theme": "dark", "hooks": { "SessionStart": [{ "hooks": [] }] } }' | put "$BED/attic/.claude/settings.json"
  dock plan
  is "$ended" 0 "the end of plan"
  has "field mcpServers.tape-prices in ~/.claude.json, field mcpServers.tape-prices in ~/.copilot/mcp-config.json, field mcp_servers.tape-prices.url in ~/.codex/config.toml, entry in hooks.SessionStart of ~/.claude/settings.json"
  hasnt "unknown"
  dock up
  is "$ended" 0 "the end of up"
  hasnt "broken"
  hasnt "waits"
  for one in claude codex copilot; do is "$(cat "$BED/attic/.tools/$one")" tape-tools@marta-tapes "the agent plugin in $one"; done
  there "$BED/attic/.codex/trusted"
  said=$(cat "$BED/attic/.claude.json") && has '"tape-prices": { "type": "http", "url": "https://prices.example/mcp" }'
  said=$(cat "$BED/attic/.copilot/mcp-config.json") && has '"tools": ["*"]'
  said=$(cat "$BED/attic/.codex/config.toml") && has 'https://prices.example/mcp'
  said=$(cat "$BED/attic/.claude/settings.json") && has "Prices are in the tool tape-prices." && has '"theme": "dark"' && has '{ "hooks": [] }'
  program=$BED/attic/.oma/tape-tools/program
  gone "$program/plugin.json"

  # The hook, as each program starts it.
  hook=$(_KEY=hooks.SessionStart.1.hooks.1.command value_at "$program/hooks/start.json")
  is "$(HOME=$BED/attic sh -c "$hook")" "Ask the tool tapes before you name a recording." "what a conversation hears"
  is "$(HOME=$BED/attic COPILOT_PLUGIN_ROOT=x sh -c "$hook")" '{"additionalContext":"Ask the tool tapes before you name a recording."}' "what one of Copilot hears"
  # The entry, with an older Node of the person first on the PATH.
  mkdir "$BED/older"
  printf '#!/bin/sh\necho an older node\n' > "$BED/older/node"
  chmod +x "$BED/older/node"
  entry=$(_KEY=mcpServers.tapes.args.2 value_at "$program/.claude-plugin/plugin.json")
  is "$(HOME=$BED/attic PATH=$BED/older:$PATH sh -c "$entry")" "the node of Loading Dock $program/server.mjs" "the Node that the entry starts"
  is "$(HOME=$BED/attic PATH=$BED/older:$PATH "$BED/attic/.oma/bin/tape-tools")" "an older node" "the Node without the entry's PATH"
  quiet

  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up
  has "tape-tools: gone"
  has "tape-prices: gone"
  is "$(cat "$BED/attic/.tools/claude" "$BED/attic/.tools/codex" "$BED/attic/.tools/copilot")" "" "agent plugins that are left"
  said=$(cat "$BED/attic/.claude/settings.json") && has '"theme": "dark"' && has '{ "hooks": [] }' && hasnt "Prices"
  is "$(grep -rl tape-prices "$BED/attic" "$BED/desk/.claude" "$BED/desk/.codex" "$BED/desk/.copilot" 2>/dev/null)" "" "files with the entry"
}

# A text out of a JSON file, as a program reads it. In _KEY lists count from 1.
value_at() {
  awk -v file="$1" -f "$FIELDS/json.awk" -f - <<'END'
BEGIN {
  while ((getline line < file) > 0) text = text line "\n"
  read_json(text, 1)
  print VALUE[1, ENVIRON["_KEY"]]
}
END
}

the_hook_and_the_servers_in_the_text_come_and_go() { # case
  tools_on linux
}

the_hook_and_the_servers_in_the_text_come_and_go_on_a_mac() { # case
  tools_on macos
}

the_mcp_server_in_the_text_answers() { # case
  [ -n "$real_node" ] || { echo "skipped: no Node here"; return 0; }
  cd "$BED/desk/fleet" || exit 1
  files_of "$here/skills/write-a-plugin/Rules, hooks and MCP servers.md" linux
  said=$("$real_node" Plugins/tape-tools/tools/server.mjs <<'END'
{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-06-18"}}
{"jsonrpc":"2.0","method":"notifications/initialized"}
{"jsonrpc":"2.0","id":2,"method":"tools/list"}
{"jsonrpc":"2.0","id":3,"method":"tools/call","params":{"name":"tapes"}}
{"jsonrpc":"2.0","id":4,"method":"resources/list"}
END
)
  is "$(printf '%s\n' "$said" | wc -l | tr -d ' ')" 4 "the answers"
  has '"id":1,"result":{"protocolVersion":"2025-06-18"'
  has '"name":"tapes"'
  has '1974, Harbour, 3'
  has 'There is no resources/list'
}

no_force_on() { # system
  around_an_example
  files_of "$here/Plugins/git-guard/Agent.md" "$1"
  echo "{ \"computer\": 1, \"name\": \"Desk\", \"system\": \"$1\", \"works_for\": [\"Own work\"], \"sets\": [\"Guards\"] }" | put Computers/Desk.json
  dock up Desk
  is "$ended" 0 "the end of up"
  has "works    no-force, basics, git-guard"
  before=$(all_of desk)
  dock up Desk
  is "$(printf '%s\n' "$said" | grep '^  [a-z-]*: ')" "" "lines about changes in the second up"
  same "$before" "$(all_of desk)" "the second up changed something"
  git init -q "$BED/work"
  git init -q --bare "$BED/tape.git"
  cd "$BED/work" || exit 1
  git remote add origin "$BED/tape.git"
  saved . start
  guard status
  is "$ended" 0 "status: $said"
  hasnt "Marta"
  guard push -q origin HEAD:push
  is "$ended" 0 "a push: $said"
  for one in -f --force; do
    guard push $one origin HEAD:other
    is "$ended" 128 "a forced push"
    has "Nobody pushes by force here. Ask Marta"
    has "git-guard: not run"
  done
  is "$(git -C "$BED/tape.git" for-each-ref --format='%(refname:short)')" push "the branches over there"
  cd "$BED/desk/fleet" || exit 1
  echo '{ "plugins": { "git-guard": {} } }' > Sets/Guards.json
  dock up Desk
  has "no-force: gone"
  gone "$BED/desk/.oma/bin/no-force"
  gone "$BED/desk/.oma/git-guard/config/before"
}

the_command_before_git_in_the_text_refuses_a_forced_push() { # case
  no_force_on linux
}

the_command_before_git_in_the_text_refuses_a_forced_push_on_a_mac() { # case
  no_force_on macos
}
