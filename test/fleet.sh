# The invented repository of the real run. Marta reads this at her home.
mkdir -p fleet ~/.oma/loading-dock/config && echo Desk > ~/.oma/loading-dock/config/name && cd fleet || exit 1
put() { mkdir -p "$(dirname "$1")"; cat > "$1"; }
put Computers/Desk.json <<'END'
{ "computer": 1, "name": "Desk", "system": "linux", "works_for": ["Own work"], "sets": ["agent-programs", "Everyday"] }
END
put Computers/Attic.json <<'END'
{ "computer": 1, "name": "Attic", "system": "linux", "always_on": true, "reach": { "ssh": "attic" },
  "works_for": ["Own work"], "sets": ["Everyday"],
  "plugins": { "claude-code": {}, "t3-code": {}, "odd-words": { "words": "it's \"5%\" $HOME \\d" },
    "front-desk": { "page": "http://localhost:4710", "desk_on": "Attic", "person": "Marta Quill" } } }
END
put Sets/Everyday.json <<'END'
{ "plugins": { "house-rules": {}, "tape-names": {} } }
END
put "Areas/Own work.json" <<'END'
{ "area": 1, "name": "Own work", "kind": "own", "lead": "Marta Quill", "agents_on": ["Desk", "Attic"] }
END
put Plugins/tape-names/plugin.json <<'END'
{ "plugin": 1, "what": "How Marta names a recording" }
END
put Plugins/tape-names/linux.sh <<'END'
up() { skill tape-names; }
END
put Plugins/tape-names/tape-names/SKILL.md <<'END'
---
name: tape-names
description: How a recording is named.
---

Year, place, number.
END
put Plugins/odd-words/plugin.json <<'END'
{ "plugin": 1, "what": "Hands odd words to a service and to a command", "settings": { "words": { "say": "the words" } } }
END
put Plugins/odd-words/linux.sh <<'END'
up() {
  launcher odd-words printf '%s\n' "$words"
  service odd-words sh -c 'printf "%s\n" "$1" > "$2"; exec sleep 1000000' odd "$words" "$DATA/heard"
}
END
put "Clients/Tallow Street Radio/Computers/Booth.json" <<'END'
{ "computer": 1, "name": "Booth", "system": "linux", "reach": { "ssh": "booth" },
  "works_for": ["Tallow Street Radio"], "sets": ["Broadcasts"] }
END
put "Clients/Tallow Street Radio/Sets/Broadcasts.json" <<'END'
{ "plugins": { "claude-code": {}, "house-rules": {}, "tape-names": { "from": "own" } } }
END
put "Clients/Tallow Street Radio/Areas/Tallow Street Radio.json" <<'END'
{ "area": 1, "name": "Tallow Street Radio", "kind": "client", "agents_on": ["Booth"], "recognise": { "words": ["tallow"] } }
END
