# --- agent programs ---------------------------------------------------------------------------------------------------

_some_agent() {
  _named=
  for _agent in $AGENTS; do
    reaches "$_agent" || continue
    if have "$_agent"; then return 0; fi
    _named="$_named, $(_listed_as "$_agent")"
  done
  # Whom the setting "agents" shuts out must lose what they had, so the script goes on when it leaves nobody here.
  if [ "$agents" != all ]; then
    [ -z "$_named" ] || _told "no agent program got $1, because $COMPUTER has none of those that agents names: ${_named#, }"
    return 0
  fi
  if [ -n "$LOOK" ]; then see unknown "" "$1, because there is no agent program yet that could take it"; return 0; fi
  waits "There is no agent program on $COMPUTER yet that could take $1. When its sets name one, see first what that waits for. Else name one, such as claude-code"
  return 1
}

# With EARLIER=yes before it, one with the files of an earlier commit is the same too, and "up" renews it. With a folder in
# EARLIER it is one with the files of the release in that folder.
agent_plugin() {
  _market=
  # What one program is given is no reason to give it to the next one.
  _new_here=$CHANGED
  [ ! -f "$PROGRAM/.claude-plugin/marketplace.json" ] ||
    _market=$(LC_ALL=C awk -v file="$PROGRAM/.claude-plugin/marketplace.json" -f "$TOOLS/json.awk" -f "$TOOLS/marketplace.awk")
  _some_agent "$1"
  [ -n "$LOOK" ] || _note_given "$1" || return 1
  for _agent in $AGENTS; do
    reaches "$_agent" && have "$_agent" || continue
    _line="agent$_tab$_agent$_tab$_market$_tab$1"
    _was_theirs=
    if ! _listed "$_line"; then
      _agent_stands "$1"
      if [ $_stands = other ] && _agreed agent "$_agent $1@$_market"; then _give_way "$1" || return 1
      elif [ $_stands = other ]; then
        _has_plugin || return 1
        _show_agent "$1"
        [ "$_whose" = "$_market" ] || printf 'row\tagent\t%s\n' "$_agent $1@$_whose" >> "$WORK/seen"
      elif [ -n "$LOOK" ] && [ -n "$_untold" ] && [ -n "$_market" ]; then
        printf 'unknown\tagent\t%s\t%s\n' "$_agent $1@$_market" \
          "agent plugin $1@$_market in $_agent, whose files do not tell whether it has one already (if it has, up waits until it is taken out: $(_out_of "$_agent" "$1" "$_market"))" >> "$WORK/seen"
      elif [ -n "$LOOK" ]; then see $_stands agent "$_agent $1${_market:+@$_market}"
      elif [ $_stands = same ]; then
        [ -n "$TAKES" ] || _has_plugin || return 1
        taken_over agent "$_agent $1@$_market"
        _was_theirs=yes
      elif [ -z "$_was_theirs" ] && _there "$_line"; then
        _has_plugin
        return 1
      fi
    fi
    _note "$_line"
    [ -z "$LOOK" ] || continue
    [ "$_agent" != codex ] || _shrink_codex "$1"
    _agent_reads "$_agent" "$_market" "$1"
    # Each program would switch it on again with what gives it anew.
    if [ $_reads = off ] && [ -z "$_was_theirs" ] && _there "$_line"; then
      [ -z "$_new_here" ] || _told "$1 is switched off in $_agent, and stays so"
      continue
    fi
    if [ -z "$_new_here$_was_theirs" ] && [ $_reads != other ] && _there "$_line"; then
      [ "$_agent" != codex ] || _trust "$1@$_market"
      continue
    fi
    _again=
    ! _there "$_line" || _again=yes
    # One that is taken over is the same, but the program still reads its marketplace elsewhere.
    _remember_told "$_agent" "$_market" "$1"
    agent "$_agent" add "$PROGRAM" "$_market" "$1" </dev/null > "$CACHE/$_agent.txt" 2>&1 || :
    _still_found "$_agent" "$_market" "$1"
    _agent_reads "$_agent" "$_market" "$1"
    if [ $_reads = other ]; then
      broken "$_agent still loads another version of the agent plugin $1 than the one that stands here" "read $(_short "$CACHE/$_agent.txt") on $COMPUTER"
    elif _there "$_line"; then
      if [ -n "$_was_theirs" ]; then _told "$_agent has the agent plugin $1 from $(_short "$PROGRAM") now"
      elif [ -n "$_again" ]; then _told "gave $1 to $_agent anew"
      else did "gave $1 to $_agent"
      fi
      [ "$_agent" != codex ] || _trust "$1@$_market"
    else
      broken "$_agent did not take the agent plugin $1" "read $(_short "$CACHE/$_agent.txt") on $COMPUTER"
    fi
  done
}

# "check" has to know the folder too, and a script may set PROGRAM only while it gives the plugin. "given": plugin, folder.
_note_given() {
  ! grep -qsxF "$1$_tab$PROGRAM" "$ON/given" || return 0
  { _NAME=$1 awk -F "$_tab" '$1 != ENVIRON["_NAME"]' "$ON/given" 2>/dev/null || :; printf '%s\t%s\n' "$1" "$PROGRAM"; } > "$ON/given.new" &&
    mv -f "$ON/given.new" "$ON/given" || { _not_written "$ON/given"; return 1; }
}

# Prints the folder that agent_plugin was given. Where an older Loading Dock noted none, the public plugins have it in these places.
_given_to_agents() { # marketplace, plugin
  _noted=$(_NAME=$2 awk -F "$_tab" '$1 == ENVIRON["_NAME"] { print $2 }' "$ON/given" 2>/dev/null) || _noted=
  for _place_of in "$_noted" "$CACHE/plugin" "$CACHE/source" "$PROGRAM"; do
    _file=$_place_of/.claude-plugin/marketplace.json
    [ -n "$_place_of" ] && [ -f "$_file" ] || continue
    [ "$(LC_ALL=C awk -v file="$_file" -f "$TOOLS/json.awk" -f "$TOOLS/marketplace.awk")" != "$1" ] || { printf '%s\n' "$_place_of"; return 0; }
  done
  printf '%s\n' "$PROGRAM"
}

# What a program loads the next time, into _reads, out of its files alone: same, other, off, or unknown.
_agent_reads() { # program, marketplace, plugin
  _reads=unknown
  _found=$(agent "$1" state "$2" "$3" 2>/dev/null) && [ -n "$_found" ] || return 0
  { IFS= read -r _on_or_off; IFS= read -r _is_at || :; } <<END
$_found
END
  if [ "$_on_or_off" = off ]; then _reads=off; return 0; fi
  _ours=$(_plugin_folder "$PROGRAM" "$3") && [ -d "$_ours" ] || return 0
  if [ -n "$_is_at" ] && [ -d "$_is_at" ] && ! _is_other_version "$_ours" "$_is_at"; then _reads=same; else _reads=other; fi
}

# Whether a file that both folders have is not the same in them. Only the maker's files count, where we know them: what runs in
# our folder may write there too.
_is_other_version() { # ours, theirs
  ! [ "$1" -ef "$2" ] || return 1
  if [ -s "$PROGRAM.commit" ]; then
    _BELOW=$(_below_program "$1") awk 'BEGIN { below = ENVIRON["_BELOW"]; if (below != "") below = below "/" } NR > 2 && index($0, below) == 1 { print "./" substr($0, length(below) + 1) }' "$PROGRAM.commit"
  else _files_in "$1" | grep -v '\.pyc$'
  fi | tr '\n' '\0' > "$WORK/compared"
  {
    (cd "$1" && xargs -0 cksum < "$WORK/compared") 2>/dev/null
    echo
    (cd "$2" && xargs -0 cksum < "$WORK/compared") 2>/dev/null
  } | awk '
    $0 == "" { theirs = 1; next }
    { sum = $1 " " $2; sub(/^[0-9]+ [0-9]+ /, "") }
    !theirs { is[$0] = sum; next }
    ($0 in is) && is[$0] != sum { other = 1 }
    END { exit !other }'
}

# Codex copies the folder of a marketplace with all that is in it. An older Loading Dock gave it one with its history, and that
# goes without giving the plugin anew: conversations read out of that folder.
_shrink_codex() {
  _copied=$(agent codex where "$_market" "$1" 2>/dev/null | sed -n 1p)
  [ -s "$_copied/.git/loading-dock" ] || return 0
  case $_copied in "$HOME/.codex"/*) ;; *) return 0 ;; esac
  ! _link_above "$_copied/.git" >/dev/null || return 0
  # In one step, or a cut would leave half of it without the mark that it is ours.
  _remove "$OWN/cache/gone-history"
  mkdir -p "$OWN/cache" && mv "$_copied/.git" "$OWN/cache/gone-history" && _remove "$OWN/cache/gone-history" || :
}

_has_plugin() {
  _way="On $COMPUTER $_agent has the agent plugin ${_line##*"$_tab"} already, and Loading Dock did not put it there. Take it out of $_agent, when this one may stand in its place: $(_out_of "$_agent" "${_line##*"$_tab"}" "${_whose:-$_market}")"
  case ${_why:-} in *"for single projects"*) _projects=yes ;; *) _projects= ;; esac
  if [ -n "$_projects" ]; then
    _way="On $COMPUTER $_agent has the agent plugin ${_line##*"$_tab"} for single projects, and $_why. Either take it out of each: in its folder, $(_out_of "$_agent" "${_line##*"$_tab"}" "$_market") --keep-data --scope <the word in ( ) behind it>. One for the person counts in every folder. Or name in the setting agents of $NAME only the other programs, and all of $_agent stays as it is"
  elif [ -z "${_at:-}" ] && [ -n "${_can:-}" ]; then
    _way="On $COMPUTER $_agent has a marketplace $_market already, and it is not the one of ${_line##*"$_tab"}. Take it out of $_agent, or leave ${_line##*"$_tab"} out"
  elif [ -z "${_at:-}" ] && [ -n "${_why:-}" ]; then
    _way="On $COMPUTER $_agent has something else from the marketplace $_market, and it would go when ${_line##*"$_tab"} goes. Take it out of $_agent, or leave ${_line##*"$_tab"} out"
  fi
  in_the_way "$_way" agent "$_agent ${_line##*"$_tab"}@$_market"
}

# The line that takes an agent plugin out of a program by hand.
_out_of() { # program, plugin, marketplace
  case $1 in
    codex) echo "codex plugin remove $2@$3" ;;
    claude | copilot) echo "$1 plugin uninstall $2@$3" ;;
    *) echo "$1 plugin uninstall $2" ;;
  esac
}

# How the agent plugin $1 stands in $_agent, into _stands: new, same, other, or unknown. Where it lies comes into _at, its
# marketplace into _whose, the folder of that into _source, and why it is other into _why, when it is not for its files. With
# _can a yes may take it out: all that goes with it is seen. _was_theirs becomes yes for what is given anew. _untold says that the files of the program do not tell.
_agent_stands() {
  _stands=unknown
  _at= _why= _can= _source= _whose= _unread= _untold=yes _gone_from=
  _ours_there=$(cat "$ON/made" "$ON/now" 2>/dev/null | awk -F "$_tab" -v agent="$_agent" '$1 == "agent" && $2 == agent { print $4 }')
  _found=$(agent "$_agent" where "$_market" "$1" 2>/dev/null) || return 0
  _untold=
  if [ -z "$_found" ]; then _stands=new; return 0; fi
  { IFS= read -r _at; IFS= read -r _whose || :; IFS= read -r _why || :; IFS= read -r _source || :; IFS= read -r _known || :; IFS= read -r _unread || :; } <<END
$_found
END
  if [ -n "$_unread" ]; then
    # What an "off" of ours has left behind: its folder is gone, or this run has brought it anew. Nobody else uses our cache.
    if [ "$_whose" = "$_market" ] && _in_our_place "$_source"; then
      case $([ -d "$_source" ] || echo gone).$_source in gone.* | ."$PLACE"/cache/*) _stands=new _was_theirs=yes; return 0 ;; esac
    fi
    _can=yes
    [ "$_whose" = "$_market" ] || _why="it comes from the marketplace $_whose, and $_why"
  fi
  _ours=
  if [ -n "$_market" ] && ! _is_stale "$PROGRAM/."; then _ours=$(_plugin_folder "$PROGRAM" "$1") || _ours=; fi
  if [ -z "$_at" ]; then
    [ -n "$_why" ] || { _can=yes _why="nothing of its marketplace is there, and that leads to $(_short "${_source:-something that is no folder of this computer}")"; }
  elif [ -z "$_why" ]; then
    # What the program copied into its own folder it deletes there.
    case $_at in
      "$HOME/$(dirname "$(agent "$_agent" skills)")"/*) ! _above=$(_link_above "$_at") || _why="it lies behind the link $(_short "$_above")" ;;
    esac
    if [ -z "$_why" ] && [ -n "$_market" ] && [ "$_whose" != "$_market" ]; then
      _why="it comes from the marketplace ${_whose:-of nobody}"
      [ -z "$_whose" ] || _can=yes
    fi
  fi
  # Out of a folder that is gone nothing comes back.
  [ -z "$_source" ] || [ -d "$_source" ] || { _gone_from=$_source _source=; }
  if [ -n "$_why" ]; then _stands=other
  elif [ -z "$_ours" ]; then :
  elif _file=$(_same_plugin_files "$_ours" "$_at"); then _stands=same
  elif [ -d "${EARLIER:-}" ] && _before=$(_plugin_folder "$EARLIER" "$1") && _same_plugin_files "$_before" "$_at" >/dev/null; then _stands=same
  elif [ "${EARLIER:-}" = yes ] && _commit_with "$_at" "$(_below_program "$_ours")" HEAD yes >/dev/null; then _stands=same
  else _stands=other _can=yes
  fi
}

# Takes what stands in the place of the agent plugin $1 out of $_agent, and writes down how it comes back. Its own marketplace
# stays when it is another one: more may have come from it.
_give_way() {
  mkdir -p "$ON/before/agents" || return 1
  _from=$_source _name=$1 _lost=
  if [ -z "$_at" ]; then _name=-; fi
  if [ "$_whose" = "$_market" ]; then [ -n "$_source" ] || _lost=lost; else _from=; [ -z "$_gone_from" ] || _lost=lost; fi
  _held=$ON/before/agents/$_agent
  _line_of="$_market$_tab$1"
  _origin=$(printf 'back\t%s\t%s\t%s\t%s' "$_line_of" "$_whose" "${_from:--}" "$_name")
  if grep -qsxF "name$_tab$_line_of" "$_held"; then
    # After a cut it may be the same one.
    if [ -z "$_lost" ] && ! grep -qxF "$_origin" "$_held"; then
      printf 'agent program: %s\nagent plugin: %s\nmarketplace: %s\nits folder: %s\n' "$_agent" "$_name" "$_whose" "${_from:--}" > "$WORK/agent.later" &&
        _hold_as later "$WORK/agent.later" "agents/$_agent $1@$_market" || { _not_kept "$_held"; return 1; }
    fi
  else
    { [ -n "$_lost" ] || printf '%s\n' "$_origin" >> "$_held"; } &&
      printf 'name\t%s\n' "$_line_of" >> "$_held" || { _not_kept "$_held"; return 1; }
  fi
  _replaced agent "$_agent $1@$_market" || return 1
  [ "$_whose" = "$_market" ] || _take_row "agent$_tab$_agent $1@$_whose$_tab"
  _lost=
  # Copilot's is led to ours as it stands.
  if [ "$_agent" != copilot ] || [ "$_whose" != "$_market" ] || [ "$_name" = - ]; then
    _remember_told "$_agent" "$_whose" "$1"
    [ "$_name" = - ] || agent "$_agent" drop "" "$_whose" "$1" </dev/null >/dev/null 2>&1 || :
    [ "$_whose" != "$_market" ] || agent "$_agent" leave "" "$_whose" "$1" </dev/null >/dev/null 2>&1 || :
    _still_found "$_agent" "$_whose" "$1"
  fi
  did "took $([ "$_name" = - ] && echo "the marketplace $_whose" || echo "its own $1") out of $_agent"
}

# A conversation that runs was told of paths in the folder of an agent plugin. Codex deletes that folder with each new version,
# and Copilot when a plugin is taken out. So its content is kept in $OWN/told, and a link stands at the old path. Codex passes
# over a link when it looks which version it has. "list" there: when, program, marketplace, plugin, path, copy.

_remember_told() { # program, marketplace, plugin
  _told_at=$(agent "$1" where "$2" "$3" 2>/dev/null | sed -n 1p) || _told_at=
  # What lies elsewhere the program does not delete, and Claude Code keeps an old folder for 7 days by itself.
  case $1.$_told_at in codex."$HOME/.codex"/* | copilot."$HOME/.copilot"/*) ;; *) _told_at= ;; esac
  [ -n "$_told_at" ] || return 0
  _told_copy=$OWN/told/$1-$(printf '%s' "$_told_at" | cksum | tr ' ' -)
  _whole_copy "$_told_at" "$_told_copy" || {
    _told_at=
    _told "could not keep the folder that conversations of $1 may still use"
  }
}

_still_found() {
  if [ -n "$_told_at" ]; then
    # An earlier line of this path names the same copy, and would clear it too early.
    if [ -f "$OWN/told/list" ]; then
      _PATH=$_told_at awk -F "$_tab" '$5 != ENVIRON["_PATH"]' "$OWN/told/list" > "$OWN/told/list.new" && mv -f "$OWN/told/list.new" "$OWN/told/list" || return 1
      [ -s "$OWN/told/list" ] || rm -f "$OWN/told/list"
    fi
    if [ -e "$_told_at" ]; then
      rm -rf "${_told_copy:?}"
      rmdir "$OWN/told" 2>/dev/null || :
    else printf '%s\t%s\t%s\t%s\t%s\t%s\n' "$(date +%s)" "$1" "$2" "$3" "$_told_at" "$_told_copy" >> "$OWN/told/list"
    fi
  fi
  [ -f "$OWN/told/list" ] || return 0
  while IFS=$_tab read -r _when _program _of _plugin _path _copy; do
    [ "$_program.$_of.$_plugin" = "$1.$2.$3" ] && [ ! -e "$_path" ] && [ -d "$_copy" ] || continue
    rm -f "$_path"
    mkdir -p "$(dirname "$_path")" && ln -s "$_copy" "$_path" || :
  done < "$OWN/told/list"
}

# Nobody needs one any more when 7 days have gone by, as Claude Code counts too, and no process of its program is older than it.
clear_told() {
  [ -f "$OWN/told/list" ] || return 0
  for _one in "$OWN/told"/*/.git; do [ ! -s "$_one/loading-dock" ] || _remove "$_one"; done
  ps -A -o etime= -o args= > "$WORK/processes" 2>/dev/null || return 0
  _today=$(date +%s)
  : > "$WORK/told"
  while IFS=$_tab read -r _when _program _of _plugin _path _copy; do
    _age=$((_today - _when))
    if [ $_age -lt 604800 ] || awk -v age=$_age -v program="$_program" '
      $0 ~ "(^|[ /])" program "([ /]|$)" {
        n = split($1, part, /[-:]/)
        for (i = n; i < 4; i++) $1 = "0:" $1
        split($1, part, /[-:]/)
        if (((part[1] * 24 + part[2]) * 60 + part[3]) * 60 + part[4] >= age) found = 1
      }
      END { exit !found }' "$WORK/processes"; then printf '%s\t%s\t%s\t%s\t%s\t%s\n' "$_when" "$_program" "$_of" "$_plugin" "$_path" "$_copy" >> "$WORK/told"
    else
      [ "$(readlink "$_path")" != "$_copy" ] || { rm -f "$_path"; rmdir "$(dirname "$_path")" 2>/dev/null || :; }
      case $_copy in "$OWN/told"/*) rm -rf "$_copy" ;; esac
    fi
  done < "$OWN/told/list"
  if [ -s "$WORK/told" ]; then cp "$WORK/told" "$OWN/told/list.new" && mv -f "$OWN/told/list.new" "$OWN/told/list"
  else rm -rf "${OWN:?}/told"
  fi
}

# Fails with the first of our files that is not there as it is here. The programs lay some of their own beside them.
_same_plugin_files() {
  _files_in "$1" | grep -v '^\./\.git/' | while IFS= read -r _file; do
    [ ! -f "$1/$_file" ] || cmp -s "$1/$_file" "$2/$_file" || { printf '%s' "${_file#./}"; exit 1; }
  done
}

_show_agent() {
  if [ -n "$_why" ]; then differs "$_why"
  else
    _theirs=$_file
    _show_skill "$_ours" "$_at"
    _theirs=
  fi
  [ -n "$_can" ] || return 0
  ! grep -qsxF "name$_tab$_market$_tab$1" "$KEPT/agents/$_agent" || _says_not_this_one
  if [ -n "$_gone_from" ]; then differs "it does not come back when $NAME goes: the folder of its marketplace, $(_short "$_gone_from"), is gone"
  elif [ "$_whose" = "$_market" ] && [ -z "$_source" ]; then
    differs "it does not come back when $NAME goes: its marketplace is no folder of this computer"
  fi
  if [ -n "$_why" ]; then { printf '%s\n%s\n%s\n' "$NAME" "$_other" "$_why"; } | _signed; else _sign_folder "$_at" "$_ours" ours; fi
}

skill() {
  _some_agent "$1"
  for _agent in $AGENTS; do
    reaches "$_agent" && have "$_agent" || continue
    _skill "$1" "$HOME/$(agent "$_agent" skills)/$1"
  done
}

# A skill is one thing. One of somebody is the same only when it has the same files, and no further one.
_skill() {
  (cd "$PLUGIN" && find "$1" -type f) > "$WORK/skill"
  _folder=$2
  [ -z "$LOOK" ] || _lays "skill$_tab$_folder" "skill $(_short "$_folder")" "$(_sum_folder "$PLUGIN/$1")"
  _as=file
  if ! cat "$ON/made" "$ON/now" 2>/dev/null | grep -qF "file$_tab$_folder/"; then
    _as=part
    if [ -L "$_folder" ] || { [ -e "$_folder" ] && [ -n "$(_files_in "$_folder")" ]; }; then
      if ! _theirs=$(_same_skill "$PLUGIN/$1" "$_folder"); then
        if ! _agreed skill "$(_short "$_folder")"; then
          in_the_way "On $COMPUTER the skill $(_short "$_folder") is there already, and Loading Dock did not write it. Take it in, or move it away" \
            skill "$(_short "$_folder")" || return 1
          _show_skill "$PLUGIN/$1" "$_folder"
          if _above=$(_link_above "$_folder"); then _no_yes_behind_a_link
          elif _cannot_be_kept "$_folder"; then :
          else
            _not_this_one "files$_folder"
            _sign_folder "$_folder" "$PLUGIN/$1"
          fi
          return 0
        fi
        _keep "$_folder" && _replaced skill "$(_short "$_folder")" || return 1
        _moves_away "$_folder" || return 1
      elif _above=$(_link_above "$_folder"); then _behind_a_link skill "$_folder"; return
      elif [ -n "$LOOK" ]; then see same skill "$(_short "$_folder")"; _note_skill "${2%"$1"}"; return 0
      elif [ -z "$TAKES" ]; then
        waits "On $COMPUTER the skill $(_short "$_folder") is there already, and Loading Dock did not write it. Take it in, or move it away"
        return 1
      else
        taken_over skill "$(_short "$_folder")"
        [ ! -L "$_folder" ] || _no_link "${2%"$1"}" || return 1
      fi
    elif [ -n "$LOOK" ]; then see new skill "$(_short "$_folder")"; _note_skill "${2%"$1"}"; return 0
    fi
  fi
  while IFS= read -r _file; do _lay $_as "$PLUGIN/$_file" "${2%"$1"}$_file" "" skill || return 1; done < "$WORK/skill"
}

_note_skill() {
  while IFS= read -r _file; do _note "file$_tab$1$_file"; done < "$WORK/skill"
}

_files_in() { (cd "$1" 2>/dev/null && find . ! -type d ! -name .DS_Store | sort); }

# Fails with the first file that is not the same.
_same_skill() {
  { _files_in "$1"; _files_in "$2"; } | sort -u | while IFS= read -r _file; do
    [ -f "$1/$_file" ] && [ -f "$2/$_file" ] && cmp -s "$1/$_file" "$2/$_file" && _same_right "$1/$_file" "$2/$_file" ||
      { printf '%s' "${_file#./}"; exit 1; }
  done
}

_show_skill() {
  if [ ! -d "$2" ]; then differs "no folder stands there"
  elif [ ! -e "$2/$_theirs" ] && [ ! -L "$2/$_theirs" ]; then differs "it has no $_theirs"
  elif [ ! -e "$1/$_theirs" ]; then differs "it has a further file, $_theirs"
  else
    differs "in $_theirs:"
    differ "$2/$_theirs" "$1/$_theirs" "$_theirs"
  fi
}

# A folder in place of a link to one, with the same files and their times. The old tool's copy behind it is not touched.
# On the list before the files come back: what a cut leaves out is then written anew.
_no_link() {
  rm -rf "$WORK/behind"
  mkdir "$WORK/behind"
  cp -RpL "$_folder/." "$WORK/behind" || { _not_written "$_folder"; return 1; }
  rm -f "$_folder"
  _note_skill "$1"
  mkdir -p "$_folder"
  cp -Rp "$WORK/behind/." "$_folder" || { _not_written "$_folder"; return 1; }
  _told "put a folder in place of the link $(_short "$_folder")"
}
