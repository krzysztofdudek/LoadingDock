. "$PLUGIN/read-links.sh"

# Inside a git copy T3 looks for the server of that copy. On a Mac the app renews its own command, and one on the PATH may be old.
t3_do() (
  cd "$HOME" || exit 1
  exec "$(t3_command)" "$@"
) </dev/null

t3_command() { if [ "$SYSTEM" = mac ] && [ -x "$HOME/.t3/bin/t3" ]; then echo "$HOME/.t3/bin/t3"; else echo t3; fi; }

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
  if [ -n "$LOOK" ]; then
    t3_fields || return 1
    look_at_what_comes
    return
  fi
  one_write "$_settings" t3_write t3_last || return 1
  # The next "plan" looks here again, also when nothing else has changed.
  [ -z "$worker$more" ] || : > "$ON/offers"
  what_goes_with_it > "$ON/ends-work"
}

t3_fields() {
  _first=yes
  if _listed "field$_tab$_settings${_tab}providerInstances.claudeWorker.driver" && [ -n "$(_get field "$_settings" providerInstances.claudeWorker)" ]; then _first=; fi
  if [ -n "$worker" ]; then
    fields "$_settings" \
      providerInstances.claudeWorker.driver '"claudeAgent"' \
      providerInstances.claudeWorker.displayName '"Claude worker"' \
      providerInstances.claudeWorker.enabled true \
      providerInstances.claudeWorker.config.autoCompactWindow "\"$worker\"" || return 1
    follow_agent || return 1
  fi
  [ -s "$WORK/more" ] || return 0
  set --
  while IFS= read -r _one && IFS= read -r _value; do set -- "$@" "$_one" "$_value"; done < "$WORK/more"
  fields "$_settings" "$@"
}

_of_settings() { [ ! -f "$1" ] || _START="field$_tab$_settings$_tab" awk 'index($0, ENVIRON["_START"]) == 1 { print substr($0, length(ENVIRON["_START"]) + 1) }' "$1"; }

t3_write() {
  t3_fields || return 1
  _of_settings "$ON/now" > "$WORK/settings.stays"
  [ -n "$(_of_settings "$ON/made" | awk -v stays="$WORK/settings.stays" 'BEGIN { while ((getline line < stays) > 0) has[line] = 1 } !($0 in has)')" ] || return 0
  take_left || { [ -s "$ANSWER" ] || broken "what it no longer sets is not taken out of $(_short "$_settings")" "read what stands above, then loading-dock up $COMPUTER"; return 1; }
}

# --- before the file is written ---------------------------------------------------------------------------------------
# With a file that T3 rejects it runs on its defaults, without the profiles of the person, and saves nothing any more.

t3_last() {
  no_stub
  if must_be_judged "$1" "$WORK/one.old"; then say_unjudged; return 1; fi
  _why=$(rejects_anew "$1")
  [ -z "$_why" ] || { say_rejected "$_why"; return 1; }
}

# A profile with a name that T3 does not take is only passed over, so one that stood there before is no reason.
rejects_anew() {
  _why=$(rejects "$1")
  case $_why in "it passes over "*) [ "$_why" != "$(rejects "$_settings")" ] || _why= ;; esac
  printf '%s' "$_why"
}

# What "more" sets nobody but T3 can judge. So when T3 does not, nothing is written while the card has a "more".
must_be_judged() { # the file as it would be, the file as it is
  [ -n "$more" ] && ! _is_as_read "$1" "$2" && ! judges
}

say_unjudged() {
  waits "T3 on $COMPUTER does not say which settings it rejects, so nobody knows whether it takes what more has. Nothing in $(_short "$_settings") was changed. See what t3 doctor --dry-run says there. An older T3 has to be renewed first"
}

# Whether T3 finds the fault in settings that surely have one. Its number at the end is the same for good ones.
judges() {
  [ -f "$WORK/t3.judges" ] || {
    echo '{ "providerInstances": { "codex": {} } }' > "$WORK/t3.wrong"
    _found=$(rejects "$WORK/t3.wrong")
    [ -f "$WORK/t3.judges" ] || { [ -n "$_found" ] && echo yes || echo no; } > "$WORK/t3.judges"
  }
  [ "$(cat "$WORK/t3.judges")" = yes ]
}

# rejects <file>: why T3 would reject it, or nothing, also where T3 cannot be asked. It is asked in a folder of its own, and
# not again once it took too long.
rejects() {
  [ -s "$1" ] || return 0
  _judged=$WORK/judged.$(cksum < "$1" | tr ' ' .)
  if [ ! -f "$_judged" ]; then
    mkdir -p "$WORK/judge/userdata"
    cat "$1" > "$WORK/judge/userdata/settings.json"
    [ "$(cat "$WORK/t3.judges" 2>/dev/null)" != no ] || return 0
    (cd "$HOME" && exec "$(t3_command)" doctor --dry-run --base-dir "$WORK/judge") > "$WORK/judge/said" 2>/dev/null </dev/null &
    _number=$!
    (_stops_after_20 $_number -9) >/dev/null 2>&1 &
    _ended=0
    wait $_number 2>/dev/null || _ended=$?
    _call_off $!
    [ $_ended -lt 128 ] || { echo no > "$WORK/t3.judges"; return 0; }
    awk '
      /^Settings file (rejected|skipped)/ { open = 1; if ($3 == "skipped") begin = "it passes over "; next }
      !open || /^  T3 Code / { next }
      /^  / { sub(/^ +/, ""); words = words (words == "" ? "" : ", ") $0; next }
      { open = 0 }
      END { if (words != "") print begin words }' "$WORK/judge/said" > "$_judged"
  fi
  cat "$_judged"
}

say_rejected() {
  _why_now=
  [ ! -f "$_settings" ] || _why_now=$(rejects "$_settings")
  if [ "$1" = "$_why_now" ]; then broken "T3 rejects $(_short "$_settings") as it stands: $1. Nothing in it was changed" "mend that with the person, then loading-dock up $COMPUTER"
  else broken "T3 would reject its settings with more as the card has it: $1. Nothing in $(_short "$_settings") was changed" "mend more on the card of $COMPUTER, then loading-dock up $COMPUTER"
  fi
}

# Only a look calls it. It makes in the throwaway folder what "up" would make, all of what is other included.
look_at_what_comes() {
  (
    LOOK= ANSWER=$WORK/try.answer _now_there=$_settings
    rm -rf "$WORK/try"
    mkdir -p "$WORK/try/on/fields$WORK/try"
    _of_settings "$ON/made" > "$WORK/try/names"
    [ ! -d "$ON/fields$_settings" ] || cp -R "$ON/fields$_settings" "$WORK/try/on/fields$WORK/try/settings.json"
    [ ! -f "$_settings" ] || cat "$_settings" > "$WORK/try/settings.json"
    mkdir "$WORK/try/own"
    OWN=$WORK/try/own ON=$WORK/try/on KEPT=$WORK/try/kept _settings=$WORK/try/settings.json
    while IFS= read -r _name; do printf 'field\t%s\t%s\n' "$_settings" "$_name"; done < "$WORK/try/names" > "$ON/made"
    : > "$ON/now"
    _agreed() { [ "$1" != profile ]; }
    _hold_as() { :; }
    _lay_aside() { _beside=; }
    t3_fields
    while IFS= read -r _name; do
      _line="field$_tab$_settings$_tab$_name"
      grep -qxF "$_line" "$ON/now" || _put_back field "$_settings" "$_name"
    done < "$WORK/try/names"
    no_stub
    what_ends "$_now_there" "$_settings" > "$WORK/try/ends"
  ) > /dev/null
  while IFS= read -r _words; do printf 'means\t\t\t%s\n' "$_words" >> "$WORK/seen"; done < "$WORK/try/ends"
  show_more
  # Where T3 is yet to come, "up" asks it.
  if command -v "$(t3_command)" >/dev/null 2>&1; then
    _why=$(rejects_anew "$WORK/try/settings.json")
    if [ -n "$_why" ]; then say_rejected "$_why"
    elif must_be_judged "$WORK/try/settings.json" "$_settings"; then say_unjudged
    fi
  fi
  [ -z "$worker" ] || [ -n "$_first" ] || look_at_follow
}

# Which fields of "more" change. Its values may be secrets that nobody knows by their name. So only that of a field is shown for
# which T3 names a number, true or false as its default, and which is one itself.
show_more() {
  while IFS= read -r _one && IFS= read -r _value; do
    _name=${_one%%=*} _usual=
    case $_one in *=*) _usual=${_one#*=} ;; esac
    _has=$(_plain "$(_get field "$_settings" "$_name")") || continue
    [ "${_has:-$_usual}" != "$(_plain "$_value")" ] || continue
    if _is_word "$_usual" && _is_word "$_value"; then _name="$_name=$_value"; else _name="$_name, whose value is not shown"; fi
    printf 'new\t\t%s\t%s\n' "$_name" "$_name" >> "$WORK/seen"
  done < "$WORK/more"
}

_is_word() { case $1 in true | false) ;; '' | *[!0-9.-]*) return 1 ;; esac; }

# T3 stops what runs in a profile when more of it changes than its name, its colour, whether its usage is read, and its models.
# Other models end it too when what is said of its usage changes with them.
# A profile that T3 has by itself has the name of its driver, and stands in no file.
what_ends() { # the file before, the file after
  _OLD=$1 _NEW=$2 LC_ALL=C awk "$(cat "$TOOLS/json.awk")"'
    function read(file, from,   line, text, i, n, p) {
      while ((getline line < from) > 0) text = text line "\n"
      if (!read_json(text, file)) return
      for (i = 1; i <= PATHS[file]; i++) {
        n = split(PATH_AT[file, i], p, SEP)
        if (p[1] != "providerInstances" || n < 2) continue
        if (n == 2) { has[file, p[2]] = 1; if (!(p[2] in id)) { id[p[2]] = 1; order[++ids] = p[2] }; continue }
        if (p[3] == "usageAccess") usage[file, p[2]] = VALUE[file, PATH_AT[file, i]]
        if (p[3] == "config" && p[4] == "customModels") models[file, p[2]] = models[file, p[2]] "\n" PATH_AT[file, i] " " VALUE[file, PATH_AT[file, i]]
        if (p[3] ~ /^(displayName|accentColor|usageAccess)$/ || (p[3] == "config" && (n == 3 || p[4] == "customModels"))) continue
        what[file, PATH_AT[file, i]] = KIND[file, PATH_AT[file, i]] " " VALUE[file, PATH_AT[file, i]]
      }
    }
    function by_itself(file, one,   path) {
      path = "providerInstances" SEP one SEP "driver"
      if (!has[file, one] && what[3 - file, path] == "text " one) { has[file, one] = 1; what[file, path] = "text " one }
    }
    BEGIN {
      SEP = "\034"
      read(1, ENVIRON["_OLD"])
      read(2, ENVIRON["_NEW"])
      for (i = 1; i <= ids; i++) { by_itself(1, order[i]); by_itself(2, order[i]) }
      for (one in what) {
        at = index(one, SUBSEP)
        file = substr(one, 1, at - 1)
        path = substr(one, at + 1)
        split(path, p, SEP)
        if (what[file, path] != what[3 - file, path]) other[p[2]] = 1
      }
      for (i = 1; i <= ids; i++) {
        one = order[i]
        if (has[1, one] && ((one in other) || (models[1, one] != models[2, one] && usage[1, one] != usage[2, one]))) print words(one)
      }
    }
    function words(one) { return "ends the " (one == "claudeWorker" ? "child " : "") "threads that run in " one }' </dev/null
}

# For "plan" when the plugin goes one day.
what_goes_with_it() {
  if brought; then echo "ends all work that runs in T3 on this computer"; return; fi
  _of_settings "$ON/now" | sed -n 's/^providerInstances\.//p' | grep -Ev '\.(displayName|accentColor|usageAccess|config\.customModels)(\.|$)' |
    sed 's/\..*//' | sort -u | while IFS= read -r _name; do
      if [ "$_name" = claudeWorker ]; then echo "ends the child threads that run in claudeWorker"; else echo "ends the threads that run in $_name"; fi
    done
}

# The fields of "more", into $WORK/more: the field and its value, a line each. T3 leaves a field out whose value is its default, and
# names the defaults itself.
t3_more() {
  : > "$WORK/more"
  [ -n "$more" ] || return 0
  [ -f "$WORK/defaults" ] || t3_do policy settings > "$WORK/defaults" 2>/dev/null || :
  _home=$(quoted "$HOME/")
  _in_home='"~/'
  _secret='(password|passwd|passphrase|secret|token|key|credentials?|authorization)'
  _further=
  _number_of=0
  while IFS= read -r _one; do
    [ -n "$_one" ] || continue
    _number_of=$((_number_of + 1))
    _name=${_one%%=*} _value=${_one#*=}
    # "" stands only around a name that holds a . itself.
    _name=$(printf '%s\n' "$_name" | sed 's/"\([^".]*\)"/\1/g')
    # No message has the value: it may be a secret.
    case $_one in *=*) ;; *) _name= ;; esac
    case $_name in '' | .* | *. | *..* | *[!A-Za-z0-9_.\"-]*)
      waits "In the setting more of t3-code, entry $_number_of is not <field>=<value in JSON>"
      return 1 ;;
    esac
    if holds_secret; then
      waits "The setting more of t3-code has $_name, which holds a secret. A secret does not belong into this repository: take it out, and type it into the settings of T3 on $COMPUTER"
      return 1
    fi
    printf '{"x": %s}\n' "$_value" > "$WORK/value.json"
    _is=$(_get field "$WORK/value.json" x 2>/dev/null) || _is=
    _is=$(_plain "$_is")
    if [ -z "$_is" ] || [ "$_is" != "$(_plain "$_value")" ]; then
      waits "The setting more of t3-code has $_name with a value that is no JSON. A text stands in \" there"
      return 1
    fi
    case $_name in
      providerInstances | providerInstances.claudeWorker | providerInstances.claudeWorker.* | providerModelPreferences | providerModelPreferences.claudeWorker | providerModelPreferences.claudeWorker.*)
        waits "The setting more of t3-code has $_name, and worker writes there. Name a single field beside it, or take it out"
        return 1 ;;
    esac
    for _other in $_further; do
      case $_name. in "$_other".*) ;; *) case $_other. in "$_name".*) ;; *) continue ;; esac ;; esac
      waits "The setting more of t3-code has $_other and $_name, which set the same thing. Write only one of them"
      return 1
    done
    _further="$_further $_name"
    # The home has another path on each computer of a set.
    # T3 itself keeps some fields with ~/, and what stands there as the card has it stays.
    case $_value in "$_in_home"*)
      [ "$(_plain "$(_get field "$_settings" "$_name" 2>/dev/null)")" = "$_is" ] || _value=${_home%\"}${_value#"$_in_home"} ;;
    esac
    _usual=$(_NAME="$_name = " awk 'index($0, ENVIRON["_NAME"]) == 1 { print substr($0, length(ENVIRON["_NAME"]) + 1); exit }' "$WORK/defaults")
    [ "$_usual" != "(no default)" ] || _usual=
    printf '%s\n%s\n' "$_name${_usual:+=$_usual}" "$_value" >> "$WORK/more"
    # In a look: a line with one of these is only called other.
    [ -z "$LOOK" ] || _is_word "$_value" || { printf '%s\n' "$_value"; _get field "$_settings" "$_name" 2>/dev/null; } |
      sed 's/^"//; s/"$//' | grep . >> "$WORK/secrets" || :
  done <<LIST
$more
LIST
  for _name in $_further; do
    case $_name in providerInstances.*.*) ;; *) continue ;; esac
    _profile=${_name#providerInstances.}
    _profile=${_profile%%.*}
    case " $_further " in *" providerInstances.$_profile.driver "*) continue ;; esac
    [ -z "$(_get field "$_settings" "providerInstances.$_profile.driver" 2>/dev/null)" ] || continue
    waits "The setting more of t3-code has $_name, and T3 has no driver for $_profile in its settings, so it would reject all of them. Write providerInstances.$_profile.driver=\"<driver>\" too. For a profile that T3 has by itself that is its own name, as in providerInstances.codex.driver=\"codex\""
    return 1
  done
}

# Whether the field $_name with $_value is one for a secret, by its name, by one inside, or because T3 is told so. A name such
# as sshKey counts too, and one such as monkey does not.
holds_secret() {
  # shellcheck disable=SC2020
  _names=$(printf '%s\n' "$_name" | sed 's/\([a-z0-9]\)\([A-Z]\)/\1_\2/g' | tr '."' '\n\n')
  # shellcheck disable=SC1083
  case $_value in [\[{]*)
    _names="$_names
$(printf '%s\n' "$_value" | sed 's/\([a-z0-9]\)\([A-Z]\)/\1_\2/g' | tr '"' '\n')"
    ! printf '%s\n' "$_value" | tr -d ' \t' | grep -q '"sensitive":true' || return 0 ;;
  esac
  printf '%s\n' "$_names" | grep -qiE "(^|[_-])$_secret\$"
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
        else if (n != 4 || p[3] != "config" || p[4] ~ /^(autoCompactWindow|enabled)$/) continue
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

# At the first time it comes along. Later T3 would end what runs there, so what is other by then comes only with its sign, and what
# was copied stays until then.
follow_agent() {
  what_follows
  if [ -n "$_first" ] || _agreed profile claudeWorker; then
    set --
    while IFS=$_tab read -r _name _value; do set -- "$@" "$_name" "$_value"; done < "$WORK/followed"
    [ $# = 0 ] || fields "$_settings" "$@"
    return
  fi
  copied > "$WORK/copied"
  while IFS= read -r _name; do
    _look field "$_settings" "$_name" && [ -n "$_raw" ] && _was_set || continue
    _note "field$_tab$_settings$_tab$_name"
  done < "$WORK/copied"
}

# The fields of claudeWorker that came from claudeAgent.
copied() {
  _of_settings "$ON/made" | grep -E '^provider(Instances|ModelPreferences)\.claudeWorker\.' |
    grep -vxF -e providerInstances.claudeWorker.driver -e providerInstances.claudeWorker.displayName \
      -e providerInstances.claudeWorker.enabled -e providerInstances.claudeWorker.config.autoCompactWindow || :
}

# Sets _off to the fields that are other there, and leaves both sides in $WORK/worker.old and worker.new.
is_like_agent() {
  what_follows
  _off=
  : > "$WORK/worker.old"
  : > "$WORK/worker.new"
  while IFS=$_tab read -r _name _value; do
    _has=$(_plain "$(_get field "$_settings" "$_name")")
    [ "$_has" = "$_value" ] || _is_off "$_has" "$_value"
  done < "$WORK/followed"
  # What claudeAgent has no more.
  copied > "$WORK/copied"
  while IFS= read -r _name; do
    cut -f 1 "$WORK/followed" | grep -qxF "$_name" && continue
    _look field "$_settings" "$_name" && [ -n "$_raw" ] && _was_set || continue
    _is_off "$_now" ""
  done < "$WORK/copied"
}

_is_off() {
  _off="$_off, ${_name#*.claudeWorker.}"
  printf '%s %s\n' "$_name" "$1" >> "$WORK/worker.old"
  printf '%s %s\n' "$_name" "$2" >> "$WORK/worker.new"
}

# What is said of it. See "what_ends".
_follows() {
  printf 'claudeWorker is no longer like claudeAgent. Other: %s. ' "${_off#, }"
  if grep -E '^providerInstances\.claudeWorker\.(environment|config\.)' "$WORK/worker.old" | grep -qv '\.config\.customModels ' ||
    { grep -q '\.config\.customModels ' "$WORK/worker.old" && grep -q '\.usageAccess ' "$WORK/worker.old"; }; then
    printf '%s' "It follows only with its sign, and that ends the child threads that run in claudeWorker"
  else printf '%s' "It follows only with its sign, and nothing that runs ends by that"
  fi
}

look_at_follow() {
  is_like_agent
  [ -n "$_off" ] || return 0
  printf 'follow\tprofile\tclaudeWorker\t%s\n' "$(_follows)" >> "$WORK/seen"
  _other="profile${_tab}claudeWorker"
  _sign "$WORK/worker.old" "$WORK/worker.new" claudeWorker
}

look_at_worker() {
  is_like_agent
  [ -z "$_off" ] || waits "$(_follows). loading-dock plan $COMPUTER shows it"
  [ -z "$_untold" ] || waits "claudeAgent on $COMPUTER has a secret in its environment, which T3 shows to nobody, so claudeWorker lacks it. Open T3, Settings, Providers, Claude worker, and type the variables of claudeAgent there too"
}

# T3 adds fields of its own to a profile. Where one of them stays without the driver, T3 rejects the whole file.
no_stub() {
  { _of_settings "$ON/made"; _of_settings "$ON/now"; } | sed -n 's/^\(providerInstances\.[^.]*\)\.driver$/\1/p' | sort -u > "$WORK/profiles"
  while IFS= read -r _profile; do
    [ -n "$(_get field "$_settings" "$_profile")" ] || continue
    [ -z "$(_get field "$_settings" "$_profile.driver")" ] || continue
    if [ -n "$(_get field "$_settings" "$_profile.config")$(_get field "$_settings" "$_profile.environment")$(_get field "$_settings" "$_profile.accentColor")" ]; then
      _put field "$_settings" "$_profile.driver" "$(cat "$ON/fields$_settings/$_profile.driver.ours")"
      did "left the profile ${_profile#*.} in $(_short "$_settings"), because somebody has set more in it"
      continue
    fi
    _put field "$_settings" "$_profile" ""
    [ "$(_plain "$(_get field "$_settings" providerInstances)")" != "{}" ] || _put field "$_settings" providerInstances ""
    did "took what was left of the profile ${_profile#*.} out of $(_short "$_settings")"
  done < "$WORK/profiles"
}

t3_look() {
  _why=
  [ ! -f "$_settings" ] || _why=$(rejects "$_settings")
  case $_why in '' | "it passes over "*) ;; *) broken "T3 rejects $(_short "$_settings"): $_why. It runs with its defaults, without the profiles there, and cannot save a change" "mend that with the person" ;; esac
  [ -z "$worker" ] || look_at_worker
  [ -z "$links" ] || look_at_links
  [ -z "$phone" ] || look_at_phone
}

ask_links() {
  t3_do environment list --json > "$WORK/links.json" 2>/dev/null &&
    links_of "$TOOLS/json.awk" "$WORK/links.json" "$links" "$COMPUTER" 7 > "$WORK/t3.links"
}

# The ids of the computers in route_to, as they stand in a call.
routed_to() {
  _TO=$route_to awk -F "$_tab" 'BEGIN { n = split(ENVIRON["_TO"], to, "\n"); for (i = 1; i <= n; i++) goes[to[i]] = 1 }
    ($2 in goes) && $5 != "" && $5 != "-" { print "\"" $5 "\"" }' "$WORK/t3.links"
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
      ends) broken "the link from $COMPUTER to $_name ends on $_date, because nobody uses it" "$_anew" ;;
      unreachable) waits "$COMPUTER does not reach $_name at $_url. See that $_name is on and T3 runs there" ;;
      unread) broken "T3 lists its links in a form that Loading Dock does not know" "type t3 environment list on $COMPUTER and look at them yourself" ;;
    esac
  done < "$WORK/t3.links"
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
