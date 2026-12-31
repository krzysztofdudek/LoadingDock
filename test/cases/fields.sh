# What a person wrote into the settings of an agent program, hooks of their own included.
own_settings() {
  put "$BED/desk/.claude/settings.json" <<'END'
{
    "theme": "dark",
    "permissions": { "allow": ["Bash(ls:*)"] },
    "hooks": {
        "SessionStart": [ { "hooks": [ { "type": "command", "command": "echo \"mine\"" } ] } ]
    }
}
END
}

agent_settings() {
  swap Sets/Everyday.json '"tape-names": {} }' '"tape-names": {}, "claude-code": { "ask": false, "model": "fable", "context": 200000, "memory": false }, "codex": { "ask": false }, "copilot": { "skill_room": 40000 } }'
}

fields_are_set_beside_those_of_the_person_and_off_puts_back() { # case
  fleet
  own_settings
  cp "$BED/desk/.claude/settings.json" "$BED/before"
  echo 'alias ll="ls -l"' > "$BED/desk/.profile"
  agent_settings
  dock plan Desk
  has "* means    claude-code: Claude Code on this computer will run commands and change files without asking first"
  dock up Desk
  said=$(cat "$BED/desk/.claude/settings.json")
  has '"theme": "dark",'
  has '"allow": ["Bash(ls:*)"], "defaultMode": "bypassPermissions"'
  has '"command": "echo \"mine\""'
  has '"autoCompactWindow": 200000'
  has '"autoMemoryEnabled": false'
  said=$(cat "$BED/desk/.codex/config.toml")
  has '"approval_policy": "never"'
  is "$(sed -n 2p "$BED/desk/.profile")" "export SKILL_CHAR_BUDGET=40000" "the line in .profile"
  before=$(all_of desk)
  dock up Desk
  same "$before" "$(all_of desk)" "the second up changed something"
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Desk
  same "$(cat "$BED/before")" "$(cat "$BED/desk/.claude/settings.json")" "the settings of the person are not as before"
  is "$(cat "$BED/desk/.profile")" 'alias ll="ls -l"' ".profile"
  gone "$BED/desk/.codex/config.toml"
  # Copilot has its marketplaces in there, so the file was not made for this, and stays.
  is "$(tr -d ' \n' < "$BED/desk/.copilot/settings.json")" '{"enabledPlugins":{"lamp@lamp-market":false}}' "the settings of Copilot, which keeps what was uninstalled as switched off"
}

a_field_of_the_person_waits_and_a_changed_one_is_not_put_back() { # case
  fleet
  echo '{ "model": "opus" }' | put "$BED/desk/.claude/settings.json"
  agent_settings
  dock up Desk
  has "waits    claude-code: On Desk the field model in ~/.claude/settings.json is set already"
  said=$(cat "$BED/desk/.claude/settings.json")
  has '{ "model": "opus",'
  hasnt "autoMemoryEnabled"
  echo '{}' > "$BED/desk/.claude/settings.json"
  dock up Desk
  swap "$BED/desk/.claude/settings.json" '"fable"' '"haiku"'
  dock check Desk
  has "somebody has changed the field model"
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Desk
  has "left model in ~/.claude/settings.json"
  is "$(tr -d ' \n' < "$BED/desk/.claude/settings.json")" '{"model":"haiku"}' "what is left"
}

broken_settings_are_said_and_not_touched() { # case
  fleet
  echo '{ "theme": ' | put "$BED/desk/.claude/settings.json"
  agent_settings
  dock up Desk
  has "~/.claude/settings.json cannot be read"
  is "$(cat "$BED/desk/.claude/settings.json")" '{ "theme": ' "the broken file"
  # Nobody can tell which of two a program reads.
  echo "{ \"model\": 1, \"model\": 2 }" > "$BED/desk/.claude/settings.json"
  dock up Desk
  has "~/.claude/settings.json has a field twice"
  said=$(cat "$BED/desk/.claude/settings.json")
  has '{ "model": 1, "model": 2'
}

beside_a_field_that_stands_twice_nothing_is_taken_out() { # case
  shelf
  file=$BED/attic/Shelf/a.json
  while IFS='|' read -r field words text; do
    shelf_makes "fields Shelf/a.json $field 4"
    echo '{}' | put "$file"
    dock up Attic
    has "works    shelf"
    echo "$text" > "$file"
    shelf_off
    has "$words"
    is "$(cat "$file")" "$text" "the file"
    has "still there: field"
    # Once it is mended, the field goes.
    echo "{ \"$field\": 4, \"deny\": [2] }" | sed 's/"box.level": 4/"box": { "level": 4 }/' > "$file"
    dock up Attic
    has "shelf: gone"
    is "$(tr -d ' \n' < "$file")" '{"deny":[2]}' "what is left"
    shelf_again
  done <<'END'
level|~/Shelf/a.json has the field deny twice, so nothing in it was changed|{ "level": 4, "deny": [1], "mine": true, "deny": [2] }
level|~/Shelf/a.json has the field deny twice, so nothing in it was changed|{ "deny": [1], "level": 4, "mine": true, "deny": [2] }
box.level|~/Shelf/a.json has the field deny twice, so nothing in it was changed|{ "box": { "level": 4 }, "deny": [1], "mine": true, "deny": [2] }
box.level|because the file cannot be read|{ "box": { "level": 4 }, "mine": true, "box": { "level": 4 } }
END
}

codex_trusts_the_hooks_of_what_it_was_given_and_again_after_a_change() { # case
  fleet
  dock up Desk
  has "lamp: trusted the hooks of lamp in codex"
  dock up Desk
  hasnt "trusted the hooks"
  echo two > "$BED/hook"
  dock up Desk
  has "trusted the hooks of lamp in codex"
}
