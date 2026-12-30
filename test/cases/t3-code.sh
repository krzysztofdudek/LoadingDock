# A T3 that answers from two files of the bed. $1 is what it lists as links.
t3_bed() {
  fleet
  cat > "$BED/tools/t3" <<'END'
#!/bin/sh
# Invented: T3 as far as the plugin asks it.
case "$1 $2" in
  "environment list") cat "$BED/links.json" ;;
  "policy settings") cat "$BED/defaults" 2>/dev/null ;;
  "doctor --dry-run")
    [ ! -f "$BED/hangs" ] || exec /bin/sleep 50
    [ ! -f "$BED/mute" ] || { echo "Nothing to repair."; exit 1; }
    # As 0.1.18 does it: a profile without its driver, a wrong kind, and half of a pair.
    said=$(tr -d ' \n' < "$4/userdata/settings.json" | awk '
      match($0, /"(codex|claudeWorker)":\{[^{}]*(\{[^{}]*\}[^{}]*)*\}/) && substr($0, RSTART, RLENGTH) !~ /"driver"/ { print "  Missing key\n    at [\"providerInstances\"][\"a profile\"][\"driver\"]"; exit }
      /"workflowsEnabled":"/ { print "  Expected boolean | undefined\n    at [\"workflowsEnabled\"]"; exit }
      /"textGenerationModelSelection":\{"model":"[^"]*"\}/ { print "  Expected string\n    at [\"textGenerationModelSelection\"][\"instanceId\"]" }')
    [ -n "$said" ] || ! grep -q '"no name"' "$4/userdata/settings.json" ||
      printf 'Settings file skipped invalid provider instance keys: %s\n  T3 Code loaded the other settings and skipped:\n  no name\n' "$4"
    [ -z "$said" ] || printf 'Settings file rejected: %s\n  T3 Code is using default settings and cannot save changes until this file is fixed:\n%s\n' "$4" "$said"
    echo "[10:00:00.000] ERROR (#1): DatabaseMissingError: No existing T3 Code database was found in this data directory."
    exit 1 ;;
  "connect status") cat "$BED/connect.json" ;;
esac
END
  chmod +x "$BED/tools/t3"
  mkdir -p "$BED/desk/.t3/userdata" "$BED/desk/.config/systemd/user" "$BED/desk/.tools/running"
  : > "$BED/desk/.tools/running/t3code"
  echo "${1:-[]}" > "$BED/links.json"
  echo '{ "linked": false, "desired": false, "authenticated": false, "publishAgentActivity": false }' > "$BED/connect.json"
}

an_app_with_another_name_counts_as_there() { # case
  fleet macos
  echo '{ "plugins": { "t3-code": {} } }' > Sets/Everyday.json
  swap Computers/Attic.json ', "plugins": { "lamp": { "port": 4600 } }' ''
  mkdir -p "$BED/desk/Applications/T3 Code (Beta).app"
  printf '#!/bin/sh\n' > "$BED/tools/xcode-select"; chmod +x "$BED/tools/xcode-select"
  dock up Desk
  has "works    basics, t3-code"
}

a_second_claude_profile_and_its_hook_come_and_go() { # case
  t3_bed
  echo '{ "defaultAutoPull": true }' > "$BED/desk/.t3/userdata/settings.json"
  swap Sets/Everyday.json '"tape-names": {} }' '"tape-names": {}, "t3-code": { "worker": 400000, "route": true } }'
  dock up Desk
  said=$(cat "$BED/desk/.t3/userdata/settings.json")
  has '"autoCompactWindow": "400000"'
  has '"driver": "claudeAgent"'
  hook=$BED/desk/.oma/t3-code/program/route.sh
  said=$(echo '{"tool_name":"x","tool_input":{"task":"say \"hello\"","target":{"model":"opus"}}}' | HOME=$BED/desk sh "$hook")
  has '"updatedInput":{"task":"say \"hello\"","target":{"model":"opus",'
  has '"providerInstanceId": "claudeWorker"}}}}'
  hasnt permissionDecision
  is "$(echo '{"tool_input":{"task":"a","target":{"providerInstanceId":"codex"}}}' | sh "$hook")" "" "a named provider"
  is "$(echo '{"tool_input":{"task":"a","target":{"model":"gpt"}}}' | sh "$hook")" "" "a model of another maker"
  is "$(echo 'not json' | sh "$hook" 2>&1; echo $?)" 0 "broken input"
  is "$(echo '{"permission_mode":"auto","tool_input":{"task":"a","target":{}}}' | sh "$hook")" "" "auto mode"
  is "$(echo '{"tool_input":{"task":"a","target":{"environmentId":"id-attic"}}}' | sh "$hook")" "" "another computer that nobody named"
  # As T3 does it: a field of its own in the profile.
  swap "$BED/desk/.t3/userdata/settings.json" '"driver": "claudeAgent"' '"usageAccess": "allowed", "driver": "claudeAgent"'
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Desk
  is "$(tr -d ' \n' < "$BED/desk/.t3/userdata/settings.json")" '{"defaultAutoPull":true}' "what is left"
  gone "$hook"

  # What the person set in the profile stays, and the profile with it.
  swap Sets/Everyday.json '{ "plugins": {} }' '{ "plugins": { "t3-code": { "worker": 400000 } } }'
  dock up Desk
  swap "$BED/desk/.t3/userdata/settings.json" '"autoCompactWindow"' '"homePath": "~/other", "autoCompactWindow"'
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Desk
  has "left the profile claudeWorker"
  said=$(cat "$BED/desk/.t3/userdata/settings.json")
  has '"homePath": "~/other"'
  has '"driver": "claudeAgent"'
}

# T3 writes its settings anew without what has its default. $1 is the field.
t3_drops() {
  _FILE=$BED/desk/.t3/userdata/settings.json _KEY=$1 _ENDS=yes _PARENTS=/dev/null awk -v op=del -f "$FIELDS/json.awk" -f "$FIELDS/field.awk" > "$BED/dropped" &&
    cp "$BED/dropped" "$BED/desk/.t3/userdata/settings.json"
}

a_field_of_t3_from_the_card_stands_also_when_t3_leaves_it_out() { # case
  t3_bed
  settings=$BED/desk/.t3/userdata/settings.json
  printf '%s\n' 'defaultAutoPull = false' 'deleteOldToolCalls = false' 'environmentIcon = (no default)' 'environmentName = ""' 'workflowsEnabled = true' > "$BED/defaults"
  echo '{ "defaultAutoPull": true, "providerInstances": { "codex": { "driver": "codex", "enabled": true } } }' > "$settings"
  cat > Sets/Everyday.json <<'END'
{ "plugins": { "t3-code": { "more": ["workflowsEnabled=false", "deleteOldToolCalls=false", "environmentName=\"Attic = 1\"",
  "providerInstances.codex.enabled=true", "providerInstances.codex.config.binaryPath=\"~/.local/bin/codex\""] } } }
END
  swap Computers/Desk.json '"sets"' '"plugins": {}, "sets"'
  dock plan Desk
  has "* opens    t3-code: more is set, and is not shown"
  has "workflowsEnabled=false"
  has "environmentName, whose value is not shown"
  hasnt "Attic = 1"
  dock up Desk
  said=$(cat "$settings")
  has '"workflowsEnabled": false'
  has '"environmentName": "Attic = 1"'
  has "\"binaryPath\": \"$BED/desk/.local/bin/codex\""
  has '"defaultAutoPull": true'
  # It has that value already without being there.
  hasnt deleteOldToolCalls
  dock check Desk
  has "works    basics, t3-code"

  # A newer T3 has another default, so it leaves the field out now.
  swap "$BED/defaults" 'workflowsEnabled = true' 'workflowsEnabled = false'
  dock up Desk
  t3_drops workflowsEnabled
  before=$(cat "$settings")
  dock check Desk
  has "works    basics, t3-code"
  dock up Desk
  hasnt "t3-code: "
  same "$before" "$(cat "$settings")" "it was written again"

  # Here the field is missing because somebody gave it the default, which is not what the card says.
  t3_drops environmentName
  dock check Desk
  has "somebody has changed the field environmentName"
  dock up Desk
  has "set environmentName"

  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Desk
  is "$(tr -d ' \n' < "$settings")" '{"defaultAutoPull":true,"providerInstances":{"codex":{"driver":"codex"}}}' "what is left"

  # T3 keeps this one with ~/ itself.
  echo '{ "addProjectBaseDirectory": "~/repos/prototypes" }' > "$settings"
  echo '{ "plugins": { "t3-code": { "more": ["addProjectBaseDirectory=\"~/repos/prototypes\""] } } }' > Sets/Everyday.json
  dock plan Desk
  has "same     field addProjectBaseDirectory"
  before=$(cat "$settings")
  dock up Desk
  same "$before" "$(cat "$settings")" "it was written again"
  dock check Desk
  has "works    basics, t3-code"
  swap Sets/Everyday.json prototypes trials
  dock up Desk
  said=$(cat "$settings")
  has "\"addProjectBaseDirectory\": \"$BED/desk/repos/trials\""
}

more_of_t3_takes_no_field_twice_and_none_of_the_worker() { # case
  t3_bed
  swap Sets/Everyday.json '"tape-names": {} }' '"tape-names": {}, "t3-code": { "worker": 400000, "more": ["providerInstances.claudeWorker.enabled=false"] } }'
  dock up Desk
  has "and worker writes there"
  swap Sets/Everyday.json 'providerInstances.claudeWorker.enabled=false' 'providerInstances.\\"claudeWorker\\".enabled=false'
  dock up Desk
  has "and worker writes there"
  swap Sets/Everyday.json 'providerInstances.*.enabled=false' 'providerInstances.claudeWorker.enabled=false'
  swap Sets/Everyday.json 'providerInstances.claudeWorker.enabled=false' 'a.b=1", "a={}'
  dock up Desk
  has "a.b and a, which set the same thing"
  swap Sets/Everyday.json 'a.b=1", "a={}' 'a=yes'
  dock up Desk
  has 'has a with a value that is no JSON'
  hasnt '"a=yes"'
  gone "$BED/desk/.t3/userdata/settings.json"
}

# Out of a plan: the sign with which claudeWorker follows.
follow_sign() { sign=$(printf '%s\n' "$said" | sed -n 's/^\* waits  *t3-code: claudeWorker .*  \[\(.*\)\]$/\1/p'); }

# A claudeAgent with something in each of its fields, and what claudeWorker has of its own.
agent_bed() {
  t3_bed
  settings=$BED/desk/.t3/userdata/settings.json
  cat > "$settings" <<'END'
{
  "providerInstances": {
    "claudeAgent": {
      "driver": "claudeAgent", "displayName": "Mine", "accentColor": "red",
      "environment": [{ "name": "ROOM", "value": "two words", "sensitive": false }],
      "config": { "homePath": "~/other", "autoCompactWindow": "900000", "enabled": false }
    },
    "claudeWorker": { "driver": "claudeAgent", "accentColor": "blue" }
  },
  "providerModelPreferences": { "claudeAgent": { "hiddenModels": ["x-5.6"] } }
}
END
  value() { tr -d ' \n' < "$settings" | sed 's/.*"claudeWorker":{\("driver".*\)/\1/'; }
  swap Sets/Everyday.json '"tape-names": {} }' '"tape-names": {}, "t3-code": { "worker": 400000 } }'
  dock up Desk
}

a_new_worker_of_t3_is_like_the_usual_profile_of_claude() { # case
  agent_bed
  said=$(value)
  has '"config":{"autoCompactWindow":"400000","homePath":"~/other"}'
  has '"environment":[{"name":"ROOM"'
  has '"accentColor":"blue"'
  has '"autoCompactWindow":"400000"'
  has '"displayName":"Claudeworker"'
  has '"claudeWorker":{"hiddenModels":["x-5.6"]}'
  dock check Desk
  has "works    lamp, tape-names, basics, t3-code"
  dock up Desk
  hasnt "t3-code: "

  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Desk
  said=$(value)
  has '"claudeWorker":{"accentColor":"blue","driver":"claudeAgent"}}'
}

the_worker_of_t3_follows_with_its_sign_alone() { # case
  agent_bed
  # One is another one there, one goes and one comes.
  swap "$settings" '"hiddenModels": \["x-5.6"\]' '"hiddenModels": ["y"]'
  swap "$settings" '"displayName": "Mine", "accentColor": "red"' '"displayName": "Mine", "usageAccess": "allowed"'
  dock check Desk
  has "claudeWorker is no longer like claudeAgent. Other: "
  has "usageAccess"
  has "nothing that runs ends by that"
  before=$(cat "$settings")
  dock up Desk
  same "$before" "$(cat "$settings")" "it followed without a sign"
  swap "$settings" '"homePath": "~/other", "autoCompactWindow": "900000"' '"homePath": "~/third", "autoCompactWindow": "900000"'
  dock plan Desk
  has "* waits    t3-code: claudeWorker is no longer like claudeAgent. Other: "
  has "config.homePath"
  has "that ends the child threads that run in claudeWorker  ["
  follow_sign
  dock up Desk
  said=$(value)
  has '"homePath":"~/other"'
  dock up Desk "$sign"
  hasnt "stopped"
  said=$(value)
  has '"usageAccess":"allowed"'
  has '"accentColor":"blue"'
  has '"claudeWorker":{"hiddenModels":["y"]}'
  dock check Desk
  has "works    lamp, tape-names, basics, t3-code"

  # T3 keeps a secret elsewhere, for each profile alone.
  swap "$settings" '"environment": \[{ "name": "ROOM", "value": "two words", "sensitive": false }\],' '"environment": [{ "name": "ROOM", "value": "", "sensitive": true, "valueRedacted": true }],'
  dock plan Desk
  follow_sign
  dock up Desk "$sign"
  has "waits    t3-code: claudeAgent on Desk has a secret in its environment"
}

# Writes down each content that settings.json of T3 gets, a line each, into $BED/written.
t3_writes() {
  cat > "$BED/tools/mv" <<'END'
#!/bin/sh
/bin/mv "$@" || exit
for last; do :; done
case $last in */.t3/userdata/settings.json) tr -d ' \n' < "$last" >> "$BED/written"; echo >> "$BED/written" ;; esac
END
  chmod +x "$BED/tools/mv"
  : > "$BED/written"
}

a_profile_of_t3_changes_in_one_write_that_a_plan_has_told_of() { # case
  t3_bed
  settings=$BED/desk/.t3/userdata/settings.json
  echo '{ "providerInstances": { "claudeAgent": { "driver": "claudeAgent", "config": { "homePath": "~/other" } } } }' > "$settings"
  swap Sets/Everyday.json '"tape-names": {} }' '"tape-names": {}, "t3-code": { "worker": 400000 } }'
  t3_writes
  dock plan Desk
  hasnt "ends the"
  dock up Desk
  is "$(wc -l < "$BED/written" | tr -d ' ')" 1 "writes for a new profile"
  dock up Desk
  is "$(wc -l < "$BED/written" | tr -d ' ')" 1 "writes when nothing changes"

  # What runs there ends, and "up" alone does not do that.
  swap Sets/Everyday.json 400000 300000
  typed up Desk
  has "waits    t3-code: No plan has shown that this ends the child threads that run in claudeWorker"
  is "$(wc -l < "$BED/written" | tr -d ' ')" 1 "writes without a plan"
  typed plan Desk
  has "* means    t3-code: ends the child threads that run in claudeWorker"
  typed up Desk
  has "works    lamp, tape-names, basics, t3-code"
  has "set providerInstances.claudeWorker.config.autoCompactWindow"
  is "$(wc -l < "$BED/written" | tr -d ' ')" 2 "writes for another size"
  # Also when the card has not changed.
  swap "$settings" '"autoCompactWindow": "300000"' '"other": 1'
  dock plan Desk
  has "* means    t3-code: ends the child threads that run in claudeWorker"
  typed up Desk
}

a_profile_of_t3_goes_in_one_write_and_never_without_its_driver() { # case
  t3_bed
  settings=$BED/desk/.t3/userdata/settings.json
  echo '{ "providerInstances": { "claudeAgent": { "driver": "claudeAgent", "config": { "homePath": "~/other" } } } }' > "$settings"
  swap Sets/Everyday.json '"tape-names": {} }' '"tape-names": {}, "t3-code": { "worker": 300000 } }'
  dock up Desk
  # T3 has added fields of its own.
  swap "$settings" '"enabled": true' '"accentColor": "blue", "enabled": true'
  swap "$settings" '"autoCompactWindow": "300000"' '"other": 1, "autoCompactWindow": "300000"'
  t3_writes
  swap Sets/Everyday.json '"worker": 300000' ''
  dock plan Desk
  has "* means    t3-code: ends the child threads that run in claudeWorker"
  typed up Desk
  is "$(cat "$BED/written")" '{"providerInstances":{"claudeAgent":{"driver":"claudeAgent","config":{"homePath":"~/other"}},"claudeWorker":{"accentColor":"blue","config":{"other":1},"driver":"claudeAgent"}}}' "what was written"

  swap "$settings" ', "claudeWorker"' ', "mine"'
  swap Sets/Everyday.json '"t3-code": {  }' '"t3-code": { "worker": 300000 }'
  dock up Desk
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock plan Desk
  has "* goes     t3-code"
  has "* means    t3-code: ends the child threads that run in claudeWorker"
  hasnt "may end threads"
  # 0.0.23 noted nothing of it.
  rm "$BED/desk/.oma/loading-dock/data/t3-code/ends-work"
  dock plan Desk
  has "* means    t3-code: may end threads that run in T3 on this computer"
}

a_plugin_of_the_name_t3_code_from_elsewhere_ends_no_threads() { # case
  fleet
  echo '{ "plugin": 1, "what": "A shelf for tapes", "older": { "has": "launcher", "ends": "ends the evening" } }' | put Plugins/t3-code/plugin.json
  echo 'up() { launcher shelf echo tapes; }' | put Plugins/t3-code/linux.sh
  echo '{ "plugins": { "t3-code": {} } }' > Sets/Everyday.json
  dock up Desk
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock plan Desk
  has "* goes     t3-code"
  hasnt "* means    t3-code"
}

what_t3_saves_while_its_fields_are_written_stays() { # case
  t3_bed
  settings=$BED/desk/.t3/userdata/settings.json
  echo '{ "defaultAutoPull": true }' > "$settings"
  # T3 saves between the reading and the writing.
  cat > "$BED/tools/cp" <<'END'
#!/bin/sh
/bin/cp "$@" || exit
for last; do :; done
case $last in
  */.t3/userdata/settings.json.loading-dock-new)
    [ -f "$BED/saves" ] || exit 0
    n=$(($(cat "$BED/saves") - 1))
    echo $n > "$BED/saves"
    [ $n -lt 0 ] || echo "{ \"defaultAutoPull\": true, \"savedMeanwhile\": $n }" > "${last%.loading-dock-new}" ;;
esac
END
  chmod +x "$BED/tools/cp"
  echo 2 > "$BED/saves"
  swap Sets/Everyday.json '"tape-names": {} }' '"tape-names": {}, "t3-code": { "worker": 400000 } }'
  dock up Desk
  has "works    lamp, tape-names, basics, t3-code"
  said=$(cat "$settings")
  has '"savedMeanwhile": 0'
  has '"autoCompactWindow": "400000"'
  echo 99 > "$BED/saves"
  swap Sets/Everyday.json 400000 300000
  dock up Desk
  has "was saved by its program again and again, so nothing in it was changed"
  hasnt "set providerInstances"
  rm "$BED/saves"
  echo '{ "defaultAutoPull": true }' > "$settings"
  dock up Desk
  has "works    lamp, tape-names, basics, t3-code"
  said=$(cat "$settings")
  has '"autoCompactWindow": "300000"'
}

what_somebody_sets_in_t3_while_it_is_written_is_judged_and_stays() { # case
  t3_bed
  settings=$BED/desk/.t3/userdata/settings.json
  worker='"providerInstances": { "claudeWorker": { "driver": "claudeAgent", "displayName": "Claude worker", "enabled": true, "config": { "autoCompactWindow":'
  swap Sets/Everyday.json '"tape-names": {} }' '"tape-names": {}, "t3-code": { "worker": 400000 } }'
  dock up Desk
  # Somebody saves once between the reading and the writing.
  cat > "$BED/tools/cp" <<'END'
#!/bin/sh
/bin/cp "$@" || exit
for last; do :; done
case $last in
  */.t3/userdata/settings.json.loading-dock-new) [ ! -f "$BED/saved" ] || mv "$BED/saved" "${last%.loading-dock-new}" ;;
esac
END
  chmod +x "$BED/tools/cp"
  swap Sets/Everyday.json 400000 300000
  echo "{ $worker \"500000\" } } } }" > "$BED/saved"
  dock up Desk
  gone "$BED/saved"
  has "was saved by its program again and again, so nothing in it was changed"
  hasnt "set providerInstances"
  said=$(cat "$settings")
  has '"autoCompactWindow": "500000"'
  # Our fields are as they were, and T3 would reject what stands beside them now.
  echo "{ $worker \"400000\" } } } }" > "$settings"
  echo "{ \"workflowsEnabled\": \"no\", $worker \"400000\" } } } }" > "$BED/saved"
  dock up Desk
  gone "$BED/saved"
  has "T3 rejects ~/.t3/userdata/settings.json as it stands: Expected boolean"
  said=$(cat "$settings")
  has '"autoCompactWindow": "400000"'
}

nothing_is_written_that_t3_would_reject() { # case
  t3_bed
  settings=$BED/desk/.t3/userdata/settings.json
  echo '{ "defaultAutoPull": true }' > "$settings"
  before=$(cat "$settings")
  cp Sets/Everyday.json "$BED/set"
  while IFS='|' read -r fields words; do
    cp "$BED/set" Sets/Everyday.json
    swap Sets/Everyday.json '"tape-names": {} }' "\"tape-names\": {}, \"t3-code\": { \"more\": [$fields] } }"
    dock plan Desk
    has "$words"
    dock up Desk
    has "$words"
    same "$before" "$(cat "$settings")" "it was written with $fields"
  done <<'END'
"providerInstances.codex.config.binaryPath=\\"/opt/codex\\""|T3 has no driver for codex in its settings
"workflowsEnabled=\\"no\\""|T3 would reject its settings with more as the card has it: Expected boolean
"textGenerationModelSelection.model=\\"x\\""|at ["textGenerationModelSelection"]["instanceId"]
END
  cp "$BED/set" Sets/Everyday.json
  swap Sets/Everyday.json '"tape-names": {} }' '"tape-names": {}, "t3-code": { "more": ["providerInstances.codex.driver=\\"codex\\"", "providerInstances.codex.config.binaryPath=\\"~/.local/bin/codex\\""] } }'
  dock plan Desk
  has "* means    t3-code: ends the threads that run in codex"
  dock up Desk
  has "works    lamp, tape-names, basics, t3-code"
  # A profile that T3 passes over stops nothing.
  swap "$settings" '"codex": {' '"no name": { "driver": "codex" }, "codex": {'
  swap Sets/Everyday.json 'bin/codex' 'bin/other'
  dock up Desk
  has "set providerInstances.codex.config.binaryPath"
  has "works    lamp, tape-names, basics, t3-code"
  # Somebody else has written there what T3 rejects.
  swap "$settings" '"defaultAutoPull": true' '"workflowsEnabled": "no"'
  dock check Desk
  has "broken   t3-code: T3 rejects ~/.t3/userdata/settings.json: Expected boolean"
}

a_refused_write_takes_nothing_off() { # case
  t3_bed
  settings=$BED/desk/.t3/userdata/settings.json
  echo '{ "defaultAutoPull": true }' > "$settings"
  cp Sets/Everyday.json "$BED/set"
  swap Sets/Everyday.json '"tape-names": {} }' '"tape-names": {}, "t3-code": { "worker": 400000 } }'
  dock up Desk
  before=$(cat "$settings")
  # worker goes in the same "up" in which T3 would reject what comes.
  cp "$BED/set" Sets/Everyday.json
  swap Sets/Everyday.json '"tape-names": {} }' '"tape-names": {}, "t3-code": { "more": ["workflowsEnabled=\\"no\\""] } }'
  dock up Desk
  has "T3 would reject its settings with more"
  hasnt "took providerInstances"
  same "$before" "$(cat "$settings")" "T3 rejects it, and it was written"
  dock check Desk
  has "broken   t3-code: T3 would reject its settings with more"
  # And when T3 saves all the time.
  cat > "$BED/tools/cp" <<'END'
#!/bin/sh
/bin/cp "$@" || exit
for last; do :; done
case $last in
  */.t3/userdata/settings.json.loading-dock-new) echo >> "${last%.loading-dock-new}" ;;
esac
END
  chmod +x "$BED/tools/cp"
  cp "$BED/set" Sets/Everyday.json
  swap Sets/Everyday.json '"tape-names": {} }' '"tape-names": {}, "t3-code": {} }'
  dock up Desk
  has "was saved by its program again and again"
  hasnt "took providerInstances"
  same "$before" "$(cat "$settings")" "T3 saves all the time, and it was written"
  dock check Desk
  has "broken   t3-code: ~/.t3/userdata/settings.json was saved by its program again and again"
  rm "$BED/tools/cp"
  dock up Desk
  has "works    lamp, tape-names, basics, t3-code"
  is "$(tr -d ' \n' < "$settings")" '{"defaultAutoPull":true}' "what is left"
}

what_t3_does_not_judge_is_not_written() { # case
  t3_bed
  settings=$BED/desk/.t3/userdata/settings.json
  echo '{ "defaultAutoPull": true }' > "$settings"
  before=$(cat "$settings")
  # The time that T3 gets passes sooner.
  printf '#!/bin/sh\n[ "$1" != 20 ] || set -- 1\nexec /bin/sleep "$1"\n' > "$BED/tools/sleep"
  chmod +x "$BED/tools/sleep"
  swap Sets/Everyday.json '"tape-names": {} }' '"tape-names": {}, "t3-code": { "worker": 400000, "more": ["workflowsEnabled=true"] } }'
  for how in mute hangs; do
    : > "$BED/$how"
    dock plan Desk
    has "waits    T3 on Desk does not say which settings it rejects"
    dock up Desk
    has "waits    t3-code: T3 on Desk does not say which settings it rejects"
    same "$before" "$(cat "$settings")" "it was written, and T3 is $how"
    rm "$BED/$how"
  done
  dock up Desk
  has "works    lamp, tape-names, basics, t3-code"
  # What stands already needs nobody to judge it, and what worker sets is known.
  : > "$BED/mute"
  dock check Desk
  has "works    lamp, tape-names, basics, t3-code"
  swap Sets/Everyday.json ', "more": \["workflowsEnabled=true"\]' ''
  dock up Desk
  has "works    lamp, tape-names, basics, t3-code"
}

other_models_end_threads_only_with_other_usage() { # case
  t3_bed
  settings=$BED/desk/.t3/userdata/settings.json
  profile() { echo "{ \"providerInstances\": { \"claudeAgent\": { \"driver\": \"claudeAgent\", \"usageAccess\": \"$2\", \"config\": { \"customModels\": [\"$1\"] } }, \"codex\": { \"driver\": \"codex\" } } }"; }
  profile one allowed > "$settings"
  swap Sets/Everyday.json '"tape-names": {} }' '"tape-names": {}, "t3-code": { "worker": 400000 } }'
  dock up Desk
  swap "$settings" '"customModels": \["one"\] } }, "codex"' '"customModels": ["two"] } }, "codex"'
  dock plan Desk
  has "nothing that runs ends by that"
  swap "$settings" '"claudeAgent", "usageAccess": "allowed", "config": { "customModels": \["two"' '"claudeAgent", "usageAccess": "denied", "config": { "customModels": ["two"'
  dock plan Desk
  has "Other: usageAccess, config.customModels"
  has "that ends the child threads that run in claudeWorker"
  # The same for a profile of the card.
  cp Sets/Everyday.json "$BED/set"
  swap Sets/Everyday.json '"worker": 400000' '"worker": 400000, "more": ["providerInstances.codex.config.customModels=[\\"x\\"]"]'
  dock plan Desk
  hasnt "ends the threads that run in codex"
  cp "$BED/set" Sets/Everyday.json
  swap Sets/Everyday.json '"worker": 400000' '"worker": 400000, "more": ["providerInstances.codex.config.customModels=[\\"x\\"]", "providerInstances.codex.usageAccess=\\"allowed\\""]'
  dock plan Desk
  has "* means    t3-code: ends the threads that run in codex"
}

a_secret_for_t3_does_not_come_by_the_card() { # case
  t3_bed
  cp Sets/Everyday.json "$BED/set"
  # Before anything of it goes to a computer.
  while IFS= read -r field; do
    cp "$BED/set" Sets/Everyday.json
    swap Sets/Everyday.json '"tape-names": {} }' "\"tape-names\": {}, \"t3-code\": { \"more\": [$field] } }"
    for word in plan up; do
      typed $word Desk
      has "Here stands what looks like a password or a key"
      hasnt marble
    done
  done <<'END'
"cloudSpeechCredentials.openai=\\"marble\\""
"textGenerators.x.\\"apiKey\\"=[\\"marble\\"]"
"textGenerators={\\"x\\": {\\"apiKey\\": \\"marble\\"}}"
"textGenerators.x.token=\\"marble-hall\\""
"providerInstances.codex.environment=[{\\"name\\": \\"ROOM\\", \\"value\\": \\"marble\\", \\"sensitive\\" : true}]"
"providerInstances.codex.environment=[{\\"name\\": \\"OPENAI_KEY\\", \\"value\\": \\"marble\\"}]"
"providerInstances.codex.environment=[{\\"name\\": \\"AWS_SECRET_ACCESS_KEY\\", \\"value\\": \\"marble\\"}]"
END
  is "$(grep -rl marble "$BED/desk/.oma" "$BED/desk/.t3" 2>/dev/null)" "" "a file with the secret"

  # The plugin knows more names than the search. And of one that nobody can know no value is shown.
  while IFS='|' read -r field words; do
    cp "$BED/set" Sets/Everyday.json
    swap Sets/Everyday.json '"tape-names": {} }' "\"tape-names\": {}, \"t3-code\": { \"more\": [$field] } }"
    typed plan Desk
    has "$words"
    hasnt marble
    typed up Desk
    hasnt marble
    is "$(grep -rl marble "$BED/desk/.oma/loading-dock/cache" 2>/dev/null)" "" "a plan with the value"
  done <<'END'
"textGenerators.x.sshKey=\\"marble\\""|which holds a secret
"marble"|entry 1 is not <field>=<value in JSON>
"environmentName=marble"|environmentName with a value that is no JSON
"environmentName=\\"marble\\""|environmentName, whose value is not shown
END
  # Also not beside what the person has there.
  echo '{ "environmentName": "granite" }' > "$BED/desk/.t3/userdata/settings.json"
  swap Sets/Everyday.json marble marble2
  dock plan Desk
  has "other    field environmentName"
  hasnt marble
  hasnt granite
}

a_child_thread_of_t3_for_a_named_computer_goes_to_its_worker() { # case
  t3_bed '[{"environmentId":"id-attic","label":"attic","urls":["https://attic.example.ts.net/"],"status":"reachable","expiresAt":"2999-01-01T00:00:00.000Z"},
    {"environmentId":"id-loft","label":"Loft","urls":["https://loft.example.ts.net"],"status":"reachable","expiresAt":"2999-01-01T00:00:00.000Z"}]'
  swap Sets/Everyday.json '"tape-names": {} }' '"tape-names": {}, "t3-code": { "worker": 400000, "route": true, "route_to": ["Attic"], "links": ["Attic=https://attic.example.ts.net", "Loft=https://loft.example.ts.net"] } }'
  dock up Desk
  has "works    lamp, tape-names, basics, t3-code"
  hook=$BED/desk/.oma/t3-code/program/route.sh
  said=$(echo '{"permission_mode":"default","tool_input":{"task":"a","target":{"environmentId":"id-attic"}}}' | sh "$hook")
  has '"environmentId":"id-attic", "providerInstanceId": "claudeWorker"'
  is "$(echo '{"tool_input":{"task":"a","target":{"environmentId":"id-loft"}}}' | sh "$hook")" "" "a computer that is not named"
  is "$(echo '{"tool_input":{"task":"a","target":{"environmentId":"id-desk"}}}' | HOME=$BED/desk sh "$hook")" "" "this computer while T3 has no id"
  echo id-desk > "$BED/desk/.t3/userdata/environment-id"
  said=$(echo '{"tool_input":{"task":"a","target":{"environmentId":"id-desk"}}}' | HOME=$BED/desk sh "$hook")
  has '"environmentId":"id-desk", "providerInstanceId": "claudeWorker"'
  # T3 there was set up anew.
  swap "$BED/links.json" id-attic id-new
  dock check Desk
  has "the hook of route does not know them yet"
  dock up Desk
  is "$(cat "$BED/desk/.oma/t3-code/program/environments")" '"id-new"' "the ids"
  # T3 does not answer, so what it said the last time holds.
  rm "$BED/links.json"
  dock up Desk
  is "$(cat "$BED/desk/.oma/t3-code/program/environments")" '"id-new"' "the ids without an answer"
  swap Sets/Everyday.json '"route_to": \["Attic"\]' '"route_to": ["Cellar"]'
  dock up Desk
  has 'route_to has "Cellar", and links has no such computer'
}

# A T3 on each of two computers. It writes down what it is asked, and gives a code that nobody may see.
linked_bed() {
  cat > "$BED/tools/t3" <<'END'
#!/bin/sh
echo "$(basename "$HOME"): $(pwd | sed 's|.*/||') $*" >> "$BED/asked"
case "$1 $2" in
  "environment list") echo "a word of the shell"; cat "$BED/links.json" ;;
  "pair --label")
    [ ! -f "$BED/silent" ] || exec /bin/sleep 50
    [ ! -f "$BED/asleep" ] || { printf '\nERROR\n  No running T3 Code server found.\n' >&2; exit 1; }
    printf 'Pairing with attic.\nToken: %s\n' "C0DE-$((40 + 2))" ;;
  "environment link")
    [ "$3" != --from ] || {
      read -r url code
      echo "$url with $code" >> "$BED/read"
      [ ! -f "$BED/refuses" ] || { printf '%s: failed: %s\n\n0 of 1 linked.\n\nERROR\n  1 of 1 environments were not linked.\n' "$url" "$(cat "$BED/refuses")"; exit 1; }
      [ ! -f "$BED/elsewhere" ] || { echo "$url: already linked as attic (id-attic), left as it is"; exit 0; }
      printf '%s: linked attic (id-attic) with full-access access\n\n1 of 1 linked.\n' "$url"
      exit 0
    }
    [ ! -f "$BED/refuses" ] || { printf '[1] INFO a log {\n\nERROR\n  %s\n' "$(cat "$BED/refuses")" >&2; exit 1; }
    echo "Linked attic (id-attic) with full-access access, until 2999-02-01T00:00:00.000Z." ;;
esac
END
  # The time in which a code has to come passes at once where T3 gives none.
  cat > "$BED/tools/sleep" <<'END'
#!/bin/sh
[ "$1" != 10 ] || [ ! -f "$BED/silent" ] || exit 0
exec /bin/sleep "$1"
END
  chmod +x "$BED/tools/t3" "$BED/tools/sleep"
  echo "${1:-[]}" > "$BED/links.json"
  : > "$BED/asked"
}

one_link() { # shell, words
  shell=$1
  shift
  said=$(HOME=$BED/desk "$shell" "$here/Plugins/t3-code/link.sh" "$@" 2>&1 </dev/null)
  ended=$?
}

a_link_of_t3_is_made_without_showing_its_code() { # case
  linked_bed
  one_link sh here attic https://attic.example.ts.net
  is "$ended" 0 "how it ended"
  has "Linked: agents on this computer reach attic with full-access"
  is "$(cat "$BED/read")" "https://attic.example.ts.net with C0DE-42" "what T3 read"
  is "$(grep -c C0DE "$BED/asked")" 0 "the code in a command"
  rm "$BED/read"

  # T3 takes several addresses only as words of the command.
  one_link sh here attic https://attic.example.ts.net https://attic.example.com
  is "$ended" 0 "how it ended"
  has "Linked: agents on this computer reach attic with full-access, until 2999-02-01"
  hasnt C0DE
  said=$(cat "$BED/asked")
  has "attic: attic pair --label"
  has "desk: desk environment link https://attic.example.ts.net --url https://attic.example.com --pairing-code C0DE-42 --access full-access"
  is "$(grep -rl C0DE "$BED" | grep -v -e /asked -e /tools/)" "" "a file with the code"
  is "$(ls -A "$BED/tmp")" "" "what is left in the temporary folder"

  # The other way round, and from bash.
  one_link bash attic here https://desk.example.ts.net
  has "Linked: agents on attic reach this computer"

  linked_bed '[{"environmentId":"id-attic","label":"Attic","urls":["https://attic.example.ts.net/"],"access":"read-only","status":"reachable","expiresAt":"2999-01-01T00:00:00.000Z"}]'
  one_link sh here attic https://attic.example.ts.net
  has "is good until 2999-01-01, so nothing was changed"
  is "$(grep -c -e pair -e 'environment link' "$BED/asked")" 0 "what it asked for with a good link"

  # Another computer has the same name, and says nothing of the access here.
  swap "$BED/links.json" Attic attic
  one_link sh here attic https://loft.example.ts.net
  has "agents on this computer reach attic with full-access"
  said=$(cat "$BED/asked")
  has "environment link --from - --access full-access"

  # It ends soon, and gets no more access than it had.
  swap "$BED/links.json" 2999 2000
  one_link sh here attic https://attic.example.ts.net
  is "$ended" 0 "how renewing ended"
  said=$(cat "$BED/asked")
  has "--access read-only"
}

a_link_of_t3_says_why_it_cannot_be_made() { # case
  linked_bed
  one_link sh here cellar https://cellar.example.ts.net
  is "$ended" 1 "without ssh"
  has "ssh does not reach cellar: ssh: connect to host cellar port 22: Connection refused"
  : > "$BED/asleep"
  one_link sh here attic https://attic.example.ts.net
  is "$ended" 1 "without a server"
  has "T3 does not run on attic"
  rm "$BED/asleep"
  : > "$BED/silent"
  one_link sh attic here https://desk.example.ts.net
  is "$ended" 1 "without an answer"
  has "this computer has not answered in time, when asked for a code"
  rm "$BED/silent"
  for reason in "https://attic.example.ts.net did not answer (ECONNREFUSED)." "The policy of Tallow Street Radio does not allow linked environments."; do
    echo "$reason" > "$BED/refuses"
    one_link sh here attic https://attic.example.ts.net
    is "$ended" 1 "with a refusal"
    has "It says: $reason"
  done
  rm "$BED/refuses"
  : > "$BED/elsewhere"
  one_link sh here attic https://attic.example.ts.net
  is "$ended" 1 "with a link at another address"
  has "is linked to attic already, at another address"
  rm "$BED/elsewhere"
  echo "C0DE-42 is unknown" > "$BED/refuses"
  one_link sh here attic https://attic.example.ts.net
  hasnt C0DE
  one_link sh here attic 'https://x.example.com;touch y'
  has "is no address"
  one_link sh here -oProxyCommand=x https://x.example.com
  has "is no word for ssh"
}

check_says_which_link_and_which_notifications_are_missing() { # case
  t3_bed '[{"label":"attic","urls":["https://attic.example.ts.net/"],"status":"reachable","expiresAt":"2999-01-01T00:00:00.000Z"},
    {"label":"Cellar","urls":["https://cellar.example.ts.net"],"status":"reachable","expiresAt":"2000-01-01T00:00:00.000Z"},
    {"label":"Loft","urls":["https://other.example.ts.net"],"status":"reachable","expiresAt":"2999-01-01T00:00:00.000Z"}]'
  swap Sets/Everyday.json '"tape-names": {} }' '"tape-names": {}, "t3-code": { "phone": true, "links": ["Desk=https://desk.example.ts.net", "Attic=https://attic.example.ts.net", "Cellar=https://cellar.example.ts.net", "Loft=https://loft.example.ts.net"] } }'
  dock up Desk
  has "Desk has no link to Loft at https://loft.example.ts.net"
  has "/Plugins/t3-code/link.sh <ssh word of Desk> <ssh word of Loft> https://loft.example.ts.net"
  has "the link from Desk to Cellar ends on 2000-01-01"
  hasnt "link to Attic"
  hasnt "to Desk at"
  has "Notifications to the phone are off on Desk"
  hasnt "A tunnel"
  echo '{ "linked": true, "desired": true, "authenticated": true, "publishAgentActivity": true }' > "$BED/connect.json"
  dock check Desk
  has "A tunnel of T3 Connect is on for Desk"
  hasnt "Notifications to the phone"
  echo '{ "linked": true, "desired": true, "authenticated": true, "publishAgentActivity": true, "linkMode": "publish_only" }' > "$BED/connect.json"
  dock check Desk
  has "lamp, tape-names, basics"
  hasnt "A tunnel"
}

a_t3_server_from_elsewhere_stays_alone_and_none_is_put_beside_it() { # case
  # A Linux shows there which files a program has open, and a Mac runs the plugin's other script.
  [ -d /proc/self/fd ] || return 0
  t3_bed
  rm "$BED/desk/.tools/running/t3code"
  : > "$BED/desk/.t3/userdata/statev2.sqlite"
  /bin/sleep 600 < "$BED/desk/.t3/userdata/statev2.sqlite" > /dev/null 2>&1 &
  server=$!
  echo "{\"pid\":$server}" > "$BED/desk/.t3/userdata/server-runtime.json"
  swap Sets/Everyday.json '"tape-names": {} }' '"tape-names": {}, "t3-code": { "worker": 400000 } }'
  dock plan Desk
  has "T3 that was started from elsewhere"
  hasnt "T3 as a service"
  dock up Desk
  has "works    lamp, tape-names, basics, t3-code"
  has "a T3 server that was started from elsewhere runs here"
  hasnt "started T3 as a service"
  said=$(cat "$BED/desk/.t3/userdata/settings.json")
  has '"driver": "claudeAgent"'
  kill $server
  # None runs now, but the app of another computer has started it here before.
  mkdir -p "$BED/desk/.t3/ssh-launch/1a2b"
  : > "$BED/desk/.t3/ssh-launch/1a2b/run-t3.sh"
  dock check Desk
  has "works    lamp, tape-names, basics, t3-code"
  has "by the T3 app of another computer"
  rm -r "$BED/desk/.t3/ssh-launch"
  # The person starts it by hand, and has not done so yet.
  dock check Desk
  has "waits    t3-code: T3 does not run on Desk. It was started there from elsewhere, so it has no service. Start it as you did before"
  dock plan Desk
  hasnt "T3 as a service"
  swap Sets/Everyday.json 400000 300000
  dock up Desk
  hasnt "started T3 as a service"
  : > "$BED/desk/.config/systemd/user/t3code.service"
  dock check Desk
  has "the service of T3 does not run"
  # Now there is a service, so the note of the other start goes, and a look leaves it.
  swap Sets/Everyday.json 300000 200000
  still desk
  before=$(whole_of desk | grep -v fleet)
  typed takes Desk
  same "$before" "$(whole_of desk | grep -v fleet)" "a look changed something"
  typed plan Desk
  hasnt "calls rm"
  hasnt "did not come to its end while it only looked, so more may stand here
  changes  t3-code"
  there "$BED/desk/.oma/t3-code/config/started-elsewhere"
  typed up Desk
  gone "$BED/desk/.oma/t3-code/config/started-elsewhere"
}

# A T3 that knows its service, and a server that something else started. The unit is there once it was installed.
serviced_bed() {
  t3_bed
  rm "$BED/desk/.tools/running/t3code"
  cat > "$BED/tools/t3" <<'END'
#!/bin/sh
echo "$*" >> "$BED/asked"
unit=$HOME/.config/systemd/user/t3code.service
case "$1 $2" in
  "service status") [ -f "$unit" ] && echo installed || echo "not installed" ;;
  "service install")
    [ ! -f "$BED/no-linger" ] || { echo 'Lingering is disabled. Run `sudo loginctl enable-linger "$(id -un)"` on this machine'; exit 1; }
    : > "$unit"; : > "$HOME/.tools/running/t3code" ;;
  "service uninstall") rm -f "$unit" "$HOME/.tools/running/t3code" ;;
esac
END
  : > "$BED/asked"
  : > "$BED/desk/.t3/userdata/statev2.sqlite"
  t3_serves
  swap Sets/Everyday.json '"tape-names": {} }' '"tape-names": {}, "t3-code": { "service": "true" } }'
}

t3_serves() { # what the note says beside the number
  /bin/sleep 600 < "$BED/desk/.t3/userdata/statev2.sqlite" > /dev/null 2>&1 &
  server=$!
  echo "{\"pid\":$server${1:-}}" > "$BED/desk/.t3/userdata/server-runtime.json"
}

the_service_of_t3_waits_behind_a_server_from_elsewhere() { # case
  [ -d /proc/self/fd ] || return 0
  serviced_bed
  # What systemd is asked stands among what T3 is asked, in the order of both.
  mv "$BED/tools/systemctl" "$BED/tools/systemctl.real"
  printf '%s\n' '#!/bin/sh' 'case $* in *daemon-reload*) echo daemon-reload >> "$BED/asked" ;; esac' 'exec "$BED/tools/systemctl.real" "$@"' > "$BED/tools/systemctl"
  chmod +x "$BED/tools/systemctl"
  : > "$BED/no-linger"
  dock plan Desk
  has "It waits behind the server that runs now"
  is "$(grep -c install "$BED/asked")" 0 "installs in a plan"
  dock up Desk
  has "waits    t3-code: Type on Desk: sudo loginctl enable-linger $(id -un). Then loading-dock up Desk"
  rm "$BED/no-linger"
  dock up Desk
  has "started T3 as a service"
  is "$(grep -B1 'service install' "$BED/asked" | tail -n 2 | head -n 1)" daemon-reload "what comes before the install"
  has "started from elsewhere serves now. The service waits"
  has "works    lamp, tape-names, basics, t3-code"
  kill -0 $server || wrong "the server was ended"
  dock up Desk
  hasnt "started T3"
  is "$(grep -c 'service install' "$BED/asked")" 2 "installs"
  is "$(grep -c -e restart -e uninstall "$BED/asked")" 0 "restarts"

  # A variable that came after the start of the service, which only waits.
  : | put "$BED/desk/.config/environment.d/own.conf"
  echo @9999999999 > "$BED/desk/.tools/t3code.started"
  dock check Desk
  hasnt environment.d
  echo @1 > "$BED/desk/.tools/t3code.started"
  dock check Desk
  has "waits    t3-code: A file in ~/.config/environment.d on Desk is newer"
  has "systemctl --user daemon-reload && systemctl --user restart t3code"
  rm "$BED/desk/.config/environment.d/own.conf"

  # It stands in the group of the first process.
  cat > "$BED/tools/grep" <<'END'
#!/bin/sh
for last; do :; done
case $last in /proc/*/cgroup) [ ! -f "$BED/init-scope" ]; exit $((! $?)) ;; esac
exec /usr/bin/grep "$@"
END
  chmod +x "$BED/tools/grep"
  dock check Desk
  hasnt init.scope
  : > "$BED/init-scope"
  dock check Desk
  has "that server runs in /init.scope, where the start of an agent may fail"
  has "works    lamp, tape-names, basics, t3-code"
  rm "$BED/tools/grep"

  # The one from elsewhere has ended, and the service has not taken over.
  kill $server
  wait $server 2>/dev/null
  dock check Desk
  has "broken   t3-code: the service of T3 waits, and no server of T3 runs"
  t3_serves ',"serviceManaged":true'
  dock check Desk
  has "the service of T3 serves now"
  has "works    lamp, tape-names, basics, t3-code"

  # While it serves it stays, also without the plugin.
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Desk
  has "left the service of T3, because it serves now"
  there "$BED/desk/.config/systemd/user/t3code.service"
  is "$(grep -c uninstall "$BED/asked")" 0 "uninstalls"
  kill $server
}

a_service_of_t3_that_only_waits_goes_with_its_setting() { # case
  [ -d /proc/self/fd ] || return 0
  serviced_bed
  dock up Desk
  swap Sets/Everyday.json '"service": "true"' ''
  dock plan Desk
  has "the end of the service of T3, which waits"
  dock up Desk
  has "took the service of T3 off, which only waited"
  gone "$BED/desk/.config/systemd/user/t3code.service"
  has "a T3 server that was started from elsewhere runs here"
  kill -0 $server || wrong "the server was ended"

  # And with the plugin. One that somebody else installed stays.
  swap Sets/Everyday.json '"t3-code": {  }' '"t3-code": { "service": "true" }'
  dock up Desk
  has "started T3 as a service"
  cp Sets/Everyday.json "$BED/with"
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Desk
  has "took the service of T3 off, which only waited"
  : | put "$BED/desk/.config/systemd/user/t3code.service"
  : | put "$BED/desk/.tools/running/t3code"
  cp "$BED/with" Sets/Everyday.json
  dock up Desk
  hasnt "started T3 as a service"
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Desk
  there "$BED/desk/.config/systemd/user/t3code.service"
  kill $server
}

a_service_of_t3_that_may_be_needed_stays() { # case
  [ -d /proc/self/fd ] || return 0
  serviced_bed
  # Nothing was installed, so a service that the person lays later is theirs.
  : > "$BED/no-linger"
  dock up Desk
  gone "$BED/desk/.oma/t3-code/config/service-added"
  rm "$BED/no-linger"
  dock up Desk
  there "$BED/desk/.oma/t3-code/config/service-added"
  cp Sets/Everyday.json "$BED/with"

  # No other server runs, so it may be about to serve.
  kill $server
  wait $server 2>/dev/null
  swap Sets/Everyday.json '"service": "true"' ''
  dock plan Desk
  hasnt "the end of the service"
  dock up Desk
  has "left the service of T3, because no other server of T3 runs now"
  there "$BED/desk/.config/systemd/user/t3code.service"
  echo '{ "plugins": {} }' > Sets/Everyday.json
  dock up Desk
  has "left the service of T3, because no other server of T3 runs now"
  is "$(grep -c uninstall "$BED/asked")" 0 "uninstalls"

  # Once it has served it is as if the person had installed it.
  rm "$BED/desk/.config/systemd/user/t3code.service" "$BED/desk/.tools/running/t3code"
  t3_serves
  cp "$BED/with" Sets/Everyday.json
  dock up Desk
  has "started T3 as a service"
  kill $server
  t3_serves ',"serviceManaged":true'
  dock up Desk
  gone "$BED/desk/.oma/t3-code/config/service-added"
  kill $server
  t3_serves
  swap Sets/Everyday.json '"service": "true"' ''
  dock up Desk
  there "$BED/desk/.config/systemd/user/t3code.service"
  is "$(grep -c uninstall "$BED/asked")" 0 "uninstalls"
  kill $server
}

a_mac_has_no_service_of_t3() { # case
  fleet macos
  echo '{ "plugins": { "t3-code": { "service": "true" } } }' > Sets/Everyday.json
  swap Computers/Attic.json ', "plugins": { "lamp": { "port": 4600 } }' ''
  mkdir -p "$BED/desk/Applications/T3 Code.app"
  printf '#!/bin/sh\n' > "$BED/tools/xcode-select"; chmod +x "$BED/tools/xcode-select"
  dock up Desk
  has "the setting service is for Linux"
}
