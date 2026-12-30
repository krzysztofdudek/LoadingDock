# A PreToolUse hook of Claude Code: a child thread for which no provider is named goes to the profile claudeWorker.
# It decides nothing about permission. When anything is not as expected it says nothing, and the call stays as it was.

dir=${0%/*}
work=$(mktemp -d) || exit 0
trap 'rm -rf "${work:?}"' EXIT

field() { _FILE=$1 _KEY=$2 _VALUE=$3 _PARENTS=/dev/null LC_ALL=C awk -v op="$4" -f "$dir/json.awk" -f "$dir/field.awk" 2>/dev/null; }

cat > "$work/call"
input=$(field "$work/call" tool_input "" get) || exit 0
[ -n "$input" ] || exit 0
# There a changed call may be refused.
[ "$(field "$work/call" permission_mode "" get)" != '"auto"' ] || exit 0
printf '%s' "$input" > "$work/input"
for key in providerInstanceId driverKind; do
  named=$(field "$work/input" "target.$key" "" get) || exit 0
  [ -z "$named" ] || exit 0
done
# Another computer may have no such profile. Those that have it stand in a list, and this one has it too.
named=$(field "$work/input" target.environmentId "" get) || exit 0
if [ -n "$named" ] && ! grep -qsxF -e "$named" "$dir/environments"; then
  own=$(cat "$HOME/.t3/userdata/environment-id" 2>/dev/null) && [ -n "$own" ] && [ "$named" = "\"$own\"" ] || exit 0
fi
# A model of another maker finds its own provider.
model=$(field "$work/input" target.model "" get) || exit 0
case $model in '' | '"claude'* | '"fable'* | '"opus'* | '"sonnet'* | '"haiku'*) ;; *) exit 0 ;; esac
changed=$(field "$work/input" target.providerInstanceId '"claudeWorker"' set) || exit 0
[ -n "$changed" ] || exit 0
printf '{"hookSpecificOutput":{"hookEventName":"PreToolUse","updatedInput":%s}}\n' "$changed"
exit 0
