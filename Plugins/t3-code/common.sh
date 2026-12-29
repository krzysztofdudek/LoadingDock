. "$PLUGIN/read-links.sh"

# Inside a git copy T3 looks for the server of that copy. On a Mac the app renews its own command, and one on the PATH may be old.
t3_do() (
  cd "$HOME" || exit 1
  if [ "$SYSTEM" = mac ] && [ -x "$HOME/.t3/bin/t3" ]; then "$HOME/.t3/bin/t3" "$@"; else t3 "$@"; fi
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

  if [ -n "$route_to" ] && [ -z "$route" ]; then
    broken "the setting route_to needs route" "write \"route\": true too, or leave route_to empty"
    return 1
  fi
  printf '%s\n' "$route_to" | while IFS= read -r _name; do
    [ -z "$_name" ] || printf '%s\n' "$links" | grep -q "^$_name=" || {
      broken "route_to has \"$_name\", and links has no such computer" "write it as it stands in links"
      exit 1
    }
  done || return 1

  t3_more || return 1
  if [ -n "$worker" ]; then
    fields "$_settings" \
      providerInstances.claudeWorker.driver '"claudeAgent"' \
      providerInstances.claudeWorker.displayName '"Claude worker"' \
      providerInstances.claudeWorker.enabled true \
      providerInstances.claudeWorker.config.autoCompactWindow "\"$worker\""
    follow_agent
  fi
  if [ -n "$route" ]; then
    lay "$PLUGIN/route.sh" "$PROGRAM/route.sh"
    lay "$TOOLS/json.awk" "$PROGRAM/json.awk"
    lay "$TOOLS/field.awk" "$PROGRAM/field.awk"
    if [ -n "$route_to" ]; then
      # When T3 does not say it now, what it said the last time holds.
      if ask_links; then routed_to > "$CACHE/environments"
      else cat "$PROGRAM/environments" > "$CACHE/environments" 2>/dev/null || :
      fi
      lay "$CACHE/environments" "$PROGRAM/environments"
    fi
    ! reaches claude || item .claude/settings.json hooks.PreToolUse \
      '{"matcher": "mcp__t3-code__delegate_task", "hooks": [{"type": "command", "command": "f=\"$HOME/.oma/t3-code/program/route.sh\"; [ ! -f \"$f\" ] || sh \"$f\""}]}'
  fi
  if [ -z "$worker" ] && _listed "field$_tab$_settings${_tab}providerInstances.claudeWorker.driver"; then
    act "the end of the profile claudeWorker in $(_short "$_settings")" no_worker
  fi
}

# The fields of "more". T3 leaves a field out whose value is its default, and names the defaults itself.
t3_more() {
  [ -n "$more" ] || return 0
  t3_do policy settings > "$WORK/defaults" 2>/dev/null || :
  _home=$(quoted "$HOME/")
  _in_home='"~/'
  _further=
  set --
  while IFS= read -r _one; do
    [ -n "$_one" ] || continue
    _name=${_one%%=*} _value=${_one#*=}
    printf '{"x": %s}\n' "$_value" > "$WORK/value.json"
    _is=$(_get field "$WORK/value.json" x 2>/dev/null) || _is=
    case $_one in *=*) ;; *) _is= ;; esac
    case $_name in '' | .* | *. | *..* | *[!A-Za-z0-9_.\"-]*) _is= ;; esac
    if [ -z "$_is" ] || [ "$(_plain "$_is")" != "$(_plain "$_value")" ]; then
      waits "The setting more of t3-code has \"$_one\", which is not <field>=<value in JSON>"
      return 1
    fi
    case $_name in
      providerInstances | providerInstances.claudeWorker | providerInstances.claudeWorker.* | providerModelPreferences | providerModelPreferences.claudeWorker | providerModelPreferences.claudeWorker.*)
        waits "The setting more of t3-code has \"$_one\", and worker writes there. Name a single field beside it, or take it out"
        return 1 ;;
    esac
    for _other in $_further; do
      case $_name. in "$_other".*) ;; *) case $_other. in "$_name".*) ;; *) continue ;; esac ;; esac
      waits "The setting more of t3-code has $_other and $_name, which set the same thing. Write only one of them"
      return 1
    done
    _further="$_further $_name"
    # The home has another path on each computer of a set.
    case $_value in "$_in_home"*) _value=${_home%\"}${_value#"$_in_home"} ;; esac
    _usual=$(_NAME="$_name = " awk 'index($0, ENVIRON["_NAME"]) == 1 { print substr($0, length(ENVIRON["_NAME"]) + 1); exit }' "$WORK/defaults")
    [ "$_usual" != "(no default)" ] || _usual=
    set -- "$@" "$_name${_usual:+=$_usual}" "$_value"
  done <<LIST
$more
LIST
  fields "$_settings" "$@"
}

# What claudeAgent has of its own and claudeWorker gets too, into $WORK/followed: the field of claudeWorker, and its value. Not
# what somebody has set in claudeWorker by hand. Sets _untold when T3 holds a value back, which no copy brings along.
what_follows() {
  _untold=
  : > "$WORK/followed"
  [ -f "$_settings" ] || return 0
  _FILE=$_settings LC_ALL=C awk "$(cat "$TOOLS/json.awk")"'
    BEGIN {
      SEP = "\034"
      while ((getline line < ENVIRON["_FILE"]) > 0) text = text line "\n"
      if (!read_json(text, 1)) exit
      for (i = 1; i <= PATHS[1]; i++) {
        n = split(PATH_AT[1, i], p, SEP)
        if (p[2] != "claudeAgent") continue
        if (p[1] == "providerModelPreferences") { if (n != 3) continue }
        else if (p[1] != "providerInstances") continue
        else if (n == 3) { if (p[3] ~ /^(driver|displayName|enabled|config)$/) continue }
        else if (n != 4 || p[3] != "config" || p[4] == "autoCompactWindow") continue
        rest = ""
        for (j = 3; j <= n; j++) rest = rest "." (p[j] ~ /\./ ? "\"" p[j] "\"" : p[j])
        print p[1] "\t" rest
      }
    }' > "$WORK/follows"
  while IFS=$_tab read -r _group _rest; do
    _value=$(_plain "$(_get field "$_settings" "$_group.claudeAgent$_rest")")
    _look field "$_settings" "$_group.claudeWorker$_rest" || return 1
    if [ -n "$_raw" ] && [ "$_now" != "$_value" ]; then
      _listed "field$_tab$_settings$_tab$_key" && _was_set || continue
    fi
    # Such a value lies elsewhere, under the name of its profile.
    case $_value in *'"sensitive":true'*) [ -n "$_raw" ] || _untold=yes; continue ;; esac
    printf '%s\t%s\n' "$_key" "$_value" >> "$WORK/followed"
  done < "$WORK/follows"
}

follow_agent() {
  what_follows
  set --
  while IFS=$_tab read -r _name _value; do set -- "$@" "$_name" "$_value"; done < "$WORK/followed"
  [ $# = 0 ] || fields "$_settings" "$@"
}

look_at_worker() {
  what_follows
  _off=
  while IFS=$_tab read -r _name _value; do
    [ "$(_plain "$(_get field "$_settings" "$_name")")" = "$_value" ] || _off="$_off, $_name"
  done < "$WORK/followed"
  # What claudeAgent has no more.
  sed -n "s|^field$_tab$_settings$_tab||p" "$ON/made" | grep -E '^provider(Instances|ModelPreferences)\.claudeWorker\.' > "$WORK/has" || :
  while IFS= read -r _name; do
    case $_name in *.claudeWorker.driver | *.claudeWorker.displayName | *.claudeWorker.enabled | *.claudeWorker.config.autoCompactWindow) continue ;; esac
    cut -f 1 "$WORK/followed" | grep -qxF "$_name" || _off="$_off, $_name"
  done < "$WORK/has"
  [ -z "$_off" ] || broken "claudeWorker is no longer like claudeAgent. Other: ${_off#, }" "loading-dock up $COMPUTER"
  [ -z "$_untold" ] || waits "claudeAgent on $COMPUTER has a secret in its environment, which T3 shows to nobody, so claudeWorker lacks it. Open T3, Settings, Providers, Claude worker, and type the variables of claudeAgent there too"
}

no_worker() {
  take_left
  no_stub
}

# T3 adds fields of its own to a profile. Without its driver what is left is no profile.
no_stub() {
  [ -n "$(_get field "$_settings" providerInstances.claudeWorker)" ] || return 0
  [ -z "$(_get field "$_settings" providerInstances.claudeWorker.driver)" ] || return 0
  if [ -n "$(_get field "$_settings" providerInstances.claudeWorker.config)$(_get field "$_settings" providerInstances.claudeWorker.environment)$(_get field "$_settings" providerInstances.claudeWorker.accentColor)" ]; then
    _put field "$_settings" providerInstances.claudeWorker.driver '"claudeAgent"'
    did "left the profile claudeWorker in $(_short "$_settings"), because somebody has set more in it"
    return 0
  fi
  _put field "$_settings" providerInstances.claudeWorker ""
  [ "$(_plain "$(_get field "$_settings" providerInstances)")" != "{}" ] || _put field "$_settings" providerInstances ""
  did "took what was left of the profile claudeWorker out of $(_short "$_settings")"
}

t3_look() {
  [ -z "$worker" ] || look_at_worker
  [ -z "$links" ] || look_at_links
  [ -z "$phone" ] || look_at_phone
}

ask_links() {
  t3_do environment list --json > "$WORK/links.json" 2>/dev/null &&
    links_of "$TOOLS/json.awk" "$WORK/links.json" "$links" "$COMPUTER" 7 > "$WORK/links"
}

# The ids of the computers in route_to, as they stand in a call.
routed_to() {
  _TO=$route_to awk -F "$_tab" 'BEGIN { n = split(ENVIRON["_TO"], to, "\n"); for (i = 1; i <= n; i++) goes[to[i]] = 1 }
    ($2 in goes) && $5 != "" && $5 != "-" { print "\"" $5 "\"" }' "$WORK/links"
}

look_at_links() {
  if ! ask_links; then
    broken "T3 does not say which computers it is linked to" "type t3 environment list on $COMPUTER and read what it says"
    return 0
  fi
  while IFS=$_tab read -r _state _name _url _date _; do
    _anew="ask the person, then type where they sit: sh <folder of Loading Dock>/Plugins/t3-code/link.sh <ssh word of $COMPUTER> <ssh word of $_name> $_url"
    case $_state in
      missing) broken "$COMPUTER has no link to $_name at $_url" "$_anew" ;;
      expired) broken "the link from $COMPUTER to $_name has ended" "$_anew" ;;
      ends) broken "the link from $COMPUTER to $_name ends on $_date" "$_anew" ;;
      unreachable) waits "$COMPUTER does not reach $_name at $_url. See that $_name is on and T3 runs there" ;;
      unread) broken "T3 lists its links in a form that Loading Dock does not know" "type t3 environment list on $COMPUTER and look at them yourself" ;;
    esac
  done < "$WORK/links"
  if [ -n "$route_to" ]; then
    routed_to > "$WORK/environments"
    cmp -s "$WORK/environments" "$PROGRAM/environments" ||
      broken "the links of $COMPUTER are other ones now, and the hook of route does not know them yet" "loading-dock up $COMPUTER"
  fi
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
