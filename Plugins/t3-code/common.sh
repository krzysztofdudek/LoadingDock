# Inside a git copy T3 looks for the server of that copy. On a Mac the command may not be on the PATH.
t3_do() (
  cd "$HOME" || exit 1
  if have t3; then t3 "$@"; else "$HOME/.t3/bin/t3" "$@"; fi
) </dev/null

# T3 reads it while it runs, and writes it anew.
_settings=$HOME/.t3/userdata/settings.json

t3_settings() {
  only route "$route" true
  only phone "$phone" true
  number worker "$worker"
  if [ -n "$worker" ] && { [ "$worker" -lt 100000 ] || [ "$worker" -gt 1000000 ]; }; then
    broken "the setting worker cannot be \"$worker\"" "write a number from 100000 to 1000000, or leave it empty"
    return 1
  fi
  if [ -n "$route" ] && [ -z "$worker" ]; then
    broken "the setting route has nowhere to send a child thread" "give worker a size too, or leave route empty"
    return 1
  fi
  printf '%s\n' "$links" | while IFS= read -r _link; do
    case $_link in
      '' | ?*=http://?* | ?*=https://?*) ;;
      *) broken "links has \"$_link\"" "write it as Computer=address, with https://"; exit 1 ;;
    esac
  done || return 1

  if [ -n "$worker" ]; then
    fields "$_settings" \
      providerInstances.claudeWorker.driver '"claudeAgent"' \
      providerInstances.claudeWorker.displayName '"Claude worker"' \
      providerInstances.claudeWorker.enabled true \
      providerInstances.claudeWorker.config.autoCompactWindow "\"$worker\""
  fi
  if [ -n "$route" ]; then
    lay "$PLUGIN/route.sh" "$PROGRAM/route.sh"
    lay "$TOOLS/json.awk" "$PROGRAM/json.awk"
    lay "$TOOLS/field.awk" "$PROGRAM/field.awk"
    ! reaches claude || item .claude/settings.json hooks.PreToolUse \
      '{"matcher": "mcp__t3-code__delegate_task", "hooks": [{"type": "command", "command": "f=\"$HOME/.oma/t3-code/program/route.sh\"; [ ! -f \"$f\" ] || sh \"$f\""}]}'
  fi
  if [ -z "$worker" ] && _listed "field$_tab$_settings${_tab}providerInstances.claudeWorker.driver"; then
    act "the end of the profile claudeWorker in $(_short "$_settings")" no_worker
  fi
}

no_worker() {
  take_left
  no_stub
}

# T3 adds fields of its own to a profile. Without its driver what is left is no profile.
no_stub() {
  [ -n "$(_get field "$_settings" providerInstances.claudeWorker)" ] || return 0
  [ -z "$(_get field "$_settings" providerInstances.claudeWorker.driver)" ] || return 0
  if [ -n "$(_get field "$_settings" providerInstances.claudeWorker.config)$(_get field "$_settings" providerInstances.claudeWorker.environment)" ]; then
    _put field "$_settings" providerInstances.claudeWorker.driver '"claudeAgent"'
    did "left the profile claudeWorker in $(_short "$_settings"), because somebody has set more in it"
    return 0
  fi
  _put field "$_settings" providerInstances.claudeWorker ""
  [ "$(_plain "$(_get field "$_settings" providerInstances)")" != "{}" ] || _put field "$_settings" providerInstances ""
  did "took what was left of the profile claudeWorker out of $(_short "$_settings")"
}

t3_look() {
  [ -z "$links" ] || look_at_links
  [ -z "$phone" ] || look_at_phone
}

look_at_links() {
  if ! t3_do environment list --json > "$WORK/links.json" 2>/dev/null; then
    broken "T3 does not say which computers it is linked to" "type t3 environment list on $COMPUTER and read what it says"
    return 0
  fi
  cat > "$WORK/links.awk" <<'END'
function day(date,   p) {
  split(date, p, "-")
  if (p[2] < 3) { p[1]--; p[2] += 12 }
  return 365 * p[1] + int(p[1] / 4) - int(p[1] / 100) + int(p[1] / 400) + int((153 * p[2] - 457) / 5) + p[3]
}
function bare(url) { sub(/\/+$/, "", url); return url }
BEGIN {
  while ((getline line < ENVIRON["_FILE"]) > 0) text = text line "\n"
  if (!read_json(text, 1) || KIND[1, ""] != "list") { print "unread"; exit }
  wanted = split(ENVIRON["_LINKS"], want, "\n")
  for (w = 1; w <= wanted; w++) {
    at = index(want[w], "=")
    if (!at) continue
    name = substr(want[w], 1, at - 1)
    url = bare(substr(want[w], at + 1))
    if (name == ENVIRON["_HERE"]) continue
    found = 0
    ends = ""
    for (i = 1; i <= COUNT[1, ""]; i++) {
      here = VALUE[1, "." i ".label"] == name
      for (u = 1; u <= COUNT[1, "." i ".urls"]; u++) if (bare(VALUE[1, "." i ".urls." u]) == url) here = 1
      if (!here) continue
      date = substr(VALUE[1, "." i ".expiresAt"], 1, 10)
      if (!found || date > ends) { found = i; ends = date; status = VALUE[1, "." i ".status"] }
    }
    if (!found) print "missing\t" name "\t" url
    else if (status == "expired") print "expired\t" name "\t" url
    else if (day(ends) - day(ENVIRON["_TODAY"]) < 7) print "ends\t" name "\t" url "\t" ends
    else if (status != "reachable") print "unreachable\t" name "\t" url
  }
}
END
  _FILE=$WORK/links.json _LINKS=$links _HERE=$COMPUTER _TODAY=$(date -u +%Y-%m-%d) LC_ALL=C \
    awk -f "$TOOLS/json.awk" -f "$WORK/links.awk" > "$WORK/links"
  _anew="link them anew as Agent.md of t3-code says"
  while IFS=$_tab read -r _state _name _url _date; do
    case $_state in
      missing) broken "$COMPUTER has no link to $_name at $_url" "link them as Agent.md of t3-code says" ;;
      expired) broken "the link from $COMPUTER to $_name has ended" "$_anew" ;;
      ends) broken "the link from $COMPUTER to $_name ends on $_date" "$_anew" ;;
      unreachable) waits "$COMPUTER does not reach $_name at $_url. See that $_name is on and T3 runs there" ;;
      unread) broken "T3 lists its links in a form that Loading Dock does not know" "type t3 environment list on $COMPUTER and look at them yourself" ;;
    esac
  done < "$WORK/links"
}

look_at_phone() {
  if ! t3_do connect status --json > "$WORK/connect.json" 2>/dev/null; then
    broken "T3 does not say whether it sends notifications" "type t3 connect status on $COMPUTER and read what it says"
    return 0
  fi
  # A computer that only publishes its notifications is linked too, and "unlink" would end them.
  if [ "$(_get field "$WORK/connect.json" linkMode)" != '"publish_only"' ] &&
    { [ "$(_get field "$WORK/connect.json" linked)" = true ] || [ "$(_get field "$WORK/connect.json" desired)" = true ]; }; then
    waits "A tunnel of T3 Connect is on for $COMPUTER, which opens it beyond your private network. To close it, type there: t3 connect unlink"
  fi
  if [ "$(_get field "$WORK/connect.json" authenticated)" != true ] || [ "$(_get field "$WORK/connect.json" publishAgentActivity)" != true ]; then
    waits "Notifications to the phone are off on $COMPUTER. Ask your agent to turn them on: you approve one link"
  fi
}
