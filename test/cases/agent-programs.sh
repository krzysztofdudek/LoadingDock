# Antigravity stands beside the three only here.
with_antigravity() {
  fleet
  cp "$BED/tools/more/agy" "$BED/tools/"
}

antigravity_takes_skills_and_a_plugin_and_off_takes_them_back() { # case
  with_antigravity
  dock up Desk
  there "$BED/desk/.gemini/config/skills/tape-names/SKILL.md"
  is "$(cat "$BED/desk/.tools/agy")" lamp "the plugin of Antigravity"
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Desk
  gone "$BED/desk/.gemini/config/skills/tape-names"
  is "$(cat "$BED/desk/.tools/agy")" "" "the plugin of Antigravity after it went"
}

antigravity_gets_its_fields_and_waits_for_a_sign_in() { # case
  with_antigravity
  swap Sets/Everyday.json '"tape-names": {} }' '"tape-names": {}, "antigravity": { "ask": false } }'
  dock up Desk
  has "waits    antigravity: Type on Desk: agy login --no-browser"
  said=$(cat "$BED/desk/.gemini/antigravity-cli/settings.json")
  has '"toolPermission": "always-proceed"'
  : > "$BED/desk/.tools/signed-in"
  dock up Desk
  has "works    basics, antigravity, lamp, tape-names"
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Desk
  gone "$BED/desk/.gemini/antigravity-cli/settings.json"
}

# Grok Build stands beside the three only here.
with_grok() {
  fleet
  cp "$BED/tools/more/grok" "$BED/tools/"
}

grok_takes_skills_and_a_plugin_and_off_takes_them_back() { # case
  with_grok
  dock up Desk
  there "$BED/desk/.grok/skills/tape-names/SKILL.md"
  is "$(cat "$BED/desk/.tools/grok")" lamp "the plugin of Grok Build"
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Desk
  gone "$BED/desk/.grok/skills/tape-names"
  is "$(cat "$BED/desk/.tools/grok")" "" "the plugin of Grok Build after it went"
}

grok_gets_its_settings_and_waits_for_a_sign_in() { # case
  with_grok
  swap Sets/Everyday.json '"tape-names": {} }' '"tape-names": {}, "grok": { "ask": false, "effort": "high" } }'
  dock up Desk
  has "waits    grok: Type on Desk: grok login --device-auth"
  said=$(cat "$BED/desk/.grok/managed_config.toml")
  has 'permission_mode = "always-approve"'
  has 'default_reasoning_effort = "high"'
  hasnt '[memory]'
  : > "$BED/desk/.tools/signed-in"
  dock up Desk
  has "works    basics, grok, lamp, tape-names"
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Desk
  gone "$BED/desk/.grok/managed_config.toml"
}

a_plugin_reaches_only_the_agent_programs_that_its_card_names() { # case
  fleet
  swap Sets/Everyday.json '"tape-names": {}' '"tape-names": { "agents": ["claude-code", "codex"] }'
  swap Sets/Everyday.json '"colour"' '"agents": [], "colour"'
  # One of the same name, and other, in a program that is shut out: nobody looks at it.
  echo theirs | put "$BED/desk/.copilot/skills/tape-names/SKILL.md"
  dock up Desk
  has "works    lamp, tape-names"
  there "$BED/desk/.claude/skills/tape-names/SKILL.md"
  there "$BED/desk/.codex/skills/tape-names/SKILL.md"
  is "$(cat "$BED/desk/.copilot/skills/tape-names/SKILL.md")" theirs "the skill of the program that is shut out"
  is "$(cat "$BED/desk/.tools/claude" "$BED/desk/.tools/codex" "$BED/desk/.tools/copilot" 2>/dev/null)" "" "the agent plugins when nobody is named"
  there "$BED/desk/.tools/running/lamp"
  dock check Desk
  has "works    lamp, tape-names"
  swap Sets/Everyday.json '"codex"' '"cursor"'
  dock plan Desk
  has 'tape-names knows no agent program "cursor" in agents. There are claude-code, codex, copilot, antigravity and grok'
}

what_a_program_is_shut_out_of_later_goes_and_what_others_put_there_stays() { # case
  fleet
  for one in lamp tape-names; do swap Plugins/$one/plugin.json '"plugin": 1,' '"plugin": 1, "looks": true,'; done
  dock up Desk
  echo mine | put "$BED/desk/.copilot/skills/mine/SKILL.md"
  HOME=$BED/desk copilot plugin install mine@elsewhere
  swap Sets/Everyday.json '"tape-names": {}' '"tape-names": { "agents": ["claude-code", "codex"] }'
  swap Sets/Everyday.json '"colour"' '"agents": ["claude-code", "codex"], "colour"'
  before=$(all_of desk)
  dock plan Desk
  has "goes     agent plugin lamp@lamp-market in copilot"
  has "goes     ~/.copilot/skills/tape-names/SKILL.md"
  hasnt ".claude/skills"
  same "$before" "$(all_of desk)" "plan changed something"
  dock up Desk
  has "works    lamp, tape-names"
  gone "$BED/desk/.copilot/skills/tape-names"
  there "$BED/desk/.claude/skills/tape-names/SKILL.md"
  there "$BED/desk/.copilot/skills/mine/SKILL.md"
  is "$(cat "$BED/desk/.tools/copilot")" mine@elsewhere "the agent plugins of the program that is shut out"
  is "$(cat "$BED/desk/.tools/codex")" lamp@lamp-market "the agent plugins of one that is named"
}

a_plugin_whose_agent_programs_are_not_here_leaves_the_others_and_works() { # case
  fleet
  for one in lamp tape-names; do swap Plugins/$one/plugin.json '"plugin": 1,' '"plugin": 1, "looks": true,'; done
  dock up Desk
  swap Sets/Everyday.json '"tape-names": {}' '"tape-names": { "agents": ["grok"] }'
  swap Sets/Everyday.json '"colour"' '"agents": ["grok"], "colour"'
  dock plan Desk
  has "goes     ~/.claude/skills/tape-names/SKILL.md"
  dock up Desk
  has "tape-names: no agent program got tape-names, because Desk has none of those that agents names: grok"
  has "works    lamp, tape-names"
  gone "$BED/desk/.claude/skills/tape-names"
  is "$(cat "$BED/desk/.tools/claude" "$BED/desk/.tools/codex" "$BED/desk/.tools/copilot")" "" "the agent plugins of the programs that are shut out"
  there "$BED/desk/.tools/running/lamp"
  dock check Desk
  has "works    lamp, tape-names"
}

# Gives the lamp a second version, in our folder and as the number that the agent programs read.
newer_lamp() {
  echo second > "$BED/lamp/lamp.sh"
  echo 2.0 > "$BED/version"
  swap Sets/Everyday.json "$first" "$(commit_lamp)"
  first=$(git -C "$BED/lamp" rev-parse HEAD)
}

# What the next conversation of each program reads, and what claude says of its version.
loaded_lamp() {
  read_helpers
  HOME=$BED/attic TOOLS=$FIELDS PLACE=$BED/attic/.oma/lamp
  for one in claude codex copilot; do
    found=$(agent $one state lamp-market lamp)
    echo "$one $(printf '%s\n' "$found" | sed -n 1p) $(cat "$(printf '%s\n' "$found" | sed -n 2p)/lamp.sh")"
  done
  grep -o '"version": "[^"]*"' "$HOME/.claude/plugins/installed_plugins.json"
}

a_new_version_of_an_agent_plugin_reaches_the_next_conversation_of_each_program() { # case
  fleet
  dock up Attic
  is "$( (loaded_lamp) )" 'claude on first
codex on first
copilot on first
"version": "1.0"' "what they load at first"
  newer_lamp
  dock up Attic
  for one in claude codex copilot; do has "lamp: gave lamp to $one anew"; done
  is "$( (loaded_lamp) )" 'claude on second
codex on second
copilot on second
"version": "2.0"' "what they load after a new version"
}

an_agent_plugin_that_somebody_switched_off_stays_off() { # case
  fleet
  dock up Attic
  for one in claude copilot; do HOME=$BED/attic $one plugin disable lamp@lamp-market; done
  swap "$BED/attic/.codex/config.toml" "enabled = true" "enabled = false"
  newer_lamp
  dock up Attic
  has "works    lamp"
  hasnt anew
  for one in claude codex copilot; do has "lamp: lamp is switched off in $one, and stays so"; done
  is "$( (loaded_lamp) | grep -c ' off ')" 3 "the programs in which it is off"
  dock up Attic
  hasnt "switched off"
  # Codex has a copy of its own, which is the old one until the plugin is on again.
  swap "$BED/attic/.codex/config.toml" "enabled = false" "enabled = true"
  dock check Attic
  has "codex loads another version of the agent plugin lamp than the one that stands here"
  dock up Attic
  has "lamp: gave lamp to codex anew"
  hasnt "to copilot anew"
  is "$( (loaded_lamp) | sed -n 2p)" "codex on second" "what Codex loads once it is on again"
}

check_names_a_program_that_loads_another_version_and_up_mends_it() { # case
  fleet
  dock up Attic
  cp -R "$BED/attic/.oma/lamp/program" "$BED/old-lamp"
  newer_lamp
  dock up Attic
  dock check Attic
  has "works    lamp"
  HOME=$BED/attic claude plugin marketplace add "$BED/old-lamp"
  swap "$BED/attic/.copilot/settings.json" "$BED/attic/.oma/lamp/program" "$BED/old-lamp"
  cp "$BED/old-lamp/lamp.sh" "$BED/attic/.codex/plugins/cache/lamp-market/lamp/2.0/lamp.sh"
  dock check Attic
  for one in claude codex copilot; do
    has "$one loads another version of the agent plugin lamp than the one that stands here. To mend it: loading-dock up Attic"
  done
  dock up Attic
  has "works    lamp"
  for one in claude codex copilot; do has "lamp: gave lamp to $one anew"; done
  is "$( (loaded_lamp) | sed '$d')" 'claude on second
codex on second
copilot on second' "what they load after up"
  dock up Attic
  hasnt anew
}
