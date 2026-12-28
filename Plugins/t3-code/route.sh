# A PreToolUse hook of Claude Code: a child thread for which no provider is named goes to the profile claudeWorker.
# It decides nothing about permission. When anything is not as expected it says nothing, and the call stays as it was.

dir=${0%/*}
work=$(mktemp -d) || exit 0
trap 'rm -rf "${work:?}"' EXIT

field() { _FILE=$1 _KEY=$2 _VALUE=$3 _PARENTS=/dev/null LC_ALL=C awk -v op="$4" -f "$dir/json.awk" -f "$dir/field.awk" 2>/dev/null; }

cat > "$work/call"
input=$(field "$work/call" tool_input "" get) || exit 0
[ -n "$input" ] || exit 0
printf '%s' "$input" > "$work/input"
# environmentId: another computer may have no such profile.
for key in providerInstanceId driverKind environmentId; do
  named=$(field "$work/input" "target.$key" "" get) || exit 0
  [ -z "$named" ] || exit 0
done
# A model of another maker finds its own provider.
model=$(field "$work/input" target.model "" get) || exit 0
case $model in '' | '"claude'* | '"fable'* | '"opus'* | '"sonnet'* | '"haiku'*) ;; *) exit 0 ;; esac
changed=$(field "$work/input" target.providerInstanceId '"claudeWorker"' set) || exit 0
[ -n "$changed" ] || exit 0
printf '{"hookSpecificOutput":{"hookEventName":"PreToolUse","updatedInput":%s}}\n' "$changed"
exit 0
