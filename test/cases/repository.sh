# The laptop has two copies: "fleet", where the lens comes to Attic and is committed, and "older", a worktree from before that.
two_copies() {
  fleet
  echo '{ "plugin": 1, "what": "A lens" }' | put Plugins/lens/plugin.json
  echo 'up() { launcher lens echo glass; }' | put Plugins/lens/linux.sh
  saved . "the lamp"
  git worktree add -q -b older "$BED/desk/older"
  swap Computers/Attic.json '"plugins": { ' '"plugins": { "lens": {}, '
}

an_older_copy_of_the_repository_changes_nothing() { # case
  two_copies
  saved . "the lens"
  dock up
  has "Reached: Attic, Desk"
  is "$(cat "$BED/attic/.oma/loading-dock/config/commit")" "$(git rev-parse HEAD)" "what attic keeps"
  is "$(grep -rl -e Marta -e "the lens" -e older -e desk/fleet "$BED/attic/.oma/loading-dock/config")" "" "more than the commit"
  git clone -q -b older . "$BED/desk/clone" 2>/dev/null
  before=$(all_of attic)
  for copy in older clone; do
    for word in plan up; do
      in_copy "$BED/desk/$copy" typed $word Attic
      is "$ended" 1 "the end of $word in the $copy"
      has "Not reached: Attic: it was last set up from a commit that this copy of the repository does not have"
      has "Type git pull in $(cd "$BED/desk/$copy" && pwd -P), or merge the main branch there, then loading-dock plan"
      hasnt "lens"
    done
  done
  same "$before" "$(all_of attic)" "an older copy changed attic"
  in_copy "$BED/desk/older" dock check Attic
  hasnt "Not reached"
  main=$(git rev-parse --abbrev-ref HEAD)
  git -C "$BED/desk/older" merge -q "$main"
  in_copy "$BED/desk/older" dock up Attic
  has "works    lamp, tape-names, lens"
}

up_does_nothing_with_what_is_not_committed() { # case
  two_copies
  dock plan Attic
  has "commit   first: Computers/Attic.json. Until that is committed, up does nothing on Attic"
  has "comes    lens"
  before=$(all_of attic)
  typed up Attic
  is "$ended" 1 "the end of up"
  has "Not reached: Attic: not committed yet: Computers/Attic.json. Nothing was done there"
  same "$before" "$(all_of attic)" "what is not committed changed attic"
  # What is not read for Desk keeps nobody there from it.
  dock up Desk
  is "$ended" 0 "up of another computer: $said"
  for one in Sets/Everyday.json Plugins/lens/linux.sh "Areas/Own work.json"; do
    saved . "all"
    echo >> "$one"
    typed plan Attic
    has "commit   first: "
    has "$one"
  done
  saved . "all"
  echo '{ "plugin": 1, "what": "Not named" }' | put Plugins/reel/plugin.json
  dock up Attic
  has "works    lamp, tape-names, lens"
}

up_sees_what_is_ignored_linked_or_leads_out() { # case
  two_copies
  mkdir Shared
  mv Sets/Everyday.json Shared/Everyday.json
  ln -s ../Shared/Everyday.json Sets/Everyday.json
  echo '*.log' > .gitignore
  saved . "the lens"
  # A Mac makes one in each folder that somebody opens, and none of them is sent.
  : > Plugins/lens/.DS_Store
  dock up Attic
  has "works    lamp, tape-names, lens"
  : > Plugins/lens/last.log
  typed plan Attic
  has "commit   first: Plugins/lens/last.log. Until"
  typed up Attic
  has "Not reached: Attic: not committed yet: Plugins/lens/last.log. Nothing was done there"
  rm Plugins/lens/last.log
  echo >> Shared/Everyday.json
  typed up Attic
  has "Not reached: Attic: not committed yet: Shared/Everyday.json. Nothing was done there"
  mv Shared/Everyday.json "$BED/desk/Everyday.json"
  ln -sf ../../Everyday.json Sets/Everyday.json
  saved . "a set from elsewhere"
  typed up Attic
  has "Sets/Everyday.json (it leads out of the repository)"
  rm Sets/Everyday.json
  cp "$BED/desk/Everyday.json" Sets/Everyday.json
  saved . "back"
  # A new folder is named once, and not each file in it.
  mkdir Plugins/lens/more
  : > Plugins/lens/more/one
  : > Plugins/lens/more/two
  typed plan Attic
  has "commit   first: Plugins/lens/more/. Until"
}

a_client_in_a_submodule_is_looked_at_in_there() { # case
  fleet
  client
  radio="Clients/Tallow Street Radio"
  mv "$radio" "$BED/radio"
  saved "$BED/radio" "the mixer"
  git init -q
  git -c protocol.file.allow=always submodule -q add "$BED/radio" "$radio" 2>/dev/null
  saved . "with the client"
  dock up Booth
  has "works    mixer, tape-names"
  echo more >> "$radio/Plugins/mixer/mixing/SKILL.md"
  typed up Booth
  has "Not reached: Booth: not committed yet: $radio/Plugins/mixer/mixing/SKILL.md. Nothing was done there"
  # Committed there, and not yet here.
  saved "$radio" "louder"
  typed plan Booth
  has "commit   first: $radio. Until"
  saved . "with the louder client"
  dock up Booth
  has "works    mixer, tape-names"
  # What nobody reads for Booth keeps nobody from it.
  echo note > "$radio/README.md"
  dock up Booth
  is "$ended" 0 "up beside a note of the client: $said"
}

a_commit_that_comes_while_the_cards_are_read_stops_up() { # case
  two_copies
  saved . "the lens"
  dock up Attic
  noted=$(cat "$BED/attic/.oma/loading-dock/config/commit")
  # In the moment in which the cards have been read, somebody types git pull.
  put "$BED/tools/find" <<'END'
#!/bin/sh
if [ -f "$BED/pulls" ]; then
  /bin/rm "$BED/pulls"
  git -C "$BED/desk/fleet" -c user.name=Marta -c user.email=marta@example.org commit -q --allow-empty -m "from elsewhere"
fi
PATH=/usr/bin:/bin exec find "$@"
END
  chmod +x "$BED/tools/find"
  for word in plan up; do
    : > "$BED/pulls"
    typed $word Attic
    gone "$BED/pulls"
    is "$ended" 1 "the end of $word"
    has "Not reached: Attic: the repository got another commit while it was read here"
  done
  is "$(cat "$BED/attic/.oma/loading-dock/config/commit")" "$noted" "what attic keeps"
  dock up Attic
  is "$ended" 0 "up after it: $said"
}

a_repository_without_a_commit_waits_for_the_first_and_one_without_git_goes_on() { # case
  fleet
  dock up Attic
  is "$ended" 0 "up without git"
  gone "$BED/attic/.oma/loading-dock/config/commit"
  git init -q
  dock up Attic
  has "Not reached: Attic: not committed yet: "
  saved . "the lamp"
  # Attic was set up without a commit, and the first one is noted.
  dock up Attic
  is "$(cat "$BED/attic/.oma/loading-dock/config/commit")" "$(git rev-parse HEAD)" "the first commit"
  mkdir "$BED/desk/unpacked"
  cp -R Areas Computers Plugins Sets "$BED/desk/unpacked"
  in_copy "$BED/desk/unpacked" dock up Attic
  has "this folder has no history, so nobody can tell whether it is older"
}

a_branch_waits_for_a_merge_and_a_way_back_is_a_new_commit() { # case
  two_copies
  saved . "the lens"
  dock up Attic
  echo note > "$BED/desk/older/README.md"
  saved "$BED/desk/older" "another branch"
  in_copy "$BED/desk/older" dock plan Attic
  has "this copy is older, or another branch"
  main=$(git rev-parse --abbrev-ref HEAD)
  git checkout -q --detach HEAD~1
  dock up Attic
  has "Not reached: Attic: it was last set up from a commit"
  git checkout -q "$main"
  git -c user.name=Marta -c user.email=marta@example.org revert --no-edit HEAD > /dev/null
  dock up Attic
  has "works    lamp, tape-names"
  gone "$BED/attic/.oma/bin/lens"
  # The history written anew has no commit that attic knows, and the note goes by hand.
  git checkout -q --orphan anew
  saved . "all anew"
  dock up Attic
  has "Not reached: Attic: it was last set up from a commit"
  rm "$BED/attic/.oma/loading-dock/config/commit"
  dock up Attic
  is "$ended" 0 "up after the note went: $said"
}

a_copy_with_half_a_history_is_told_how_to_get_the_rest() { # case
  two_copies
  saved . "the lens"
  dock up Attic
  saved . "one more"
  git clone -q --depth 1 "file://$BED/desk/fleet" "$BED/desk/short"
  in_copy "$BED/desk/short" dock plan Attic
  has "git fetch --unshallow, typed there, brings the rest"
  git -C "$BED/desk/short" fetch -q --unshallow
  in_copy "$BED/desk/short" dock up Attic
  is "$ended" 0 "up with the whole history: $said"
}

a_client_goes_by_the_history_of_the_whole_repository() { # case
  fleet
  client
  saved . "the mixer"
  git worktree add -q -b older "$BED/desk/older"
  saved . "Marta Quill moves"
  dock up Booth
  has "works    mixer, tape-names"
  is "$(cat "$BED/booth/.oma/loading-dock/config/commit")" "$(git rev-parse HEAD)" "what booth keeps"
  is "$(grep -rl -e "Marta Quill" -e "the mixer" -e example.org -e desk/fleet "$BED/booth/.oma/loading-dock")" "" "files with something of the repository"
  mkdir "$BED/sent"
  tar -xf "$BED/sent-booth.tar" -C "$BED/sent"
  is "$(tr -d '0-9a-f\n' < "$BED/sent/history")" "" "what is sent beside ids"
  in_copy "$BED/desk/older" dock up Booth
  has "Not reached: Booth: it was last set up from a commit"
  echo more >> "Clients/Tallow Street Radio/Plugins/mixer/mixing/SKILL.md"
  dock up Booth
  has "Not reached: Booth: not committed yet: Clients/Tallow Street Radio/Plugins/mixer/mixing/SKILL.md"
}

a_plan_counts_only_for_the_copy_it_was_typed_in() { # case
  two_copies
  saved . "the lens"
  main=$(git rev-parse --abbrev-ref HEAD)
  git -C "$BED/desk/older" merge -q "$main"
  typed plan Attic
  in_copy "$BED/desk/older" typed up Attic
  is "$ended" 1 "up after the plan of another copy"
  has "or only one from another copy of the repository"
  gone "$BED/attic/.oma/bin/lens"
  typed up Attic
  is "$ended" 0 "up after its own plan: $said"
}

several_up_at_once_never_work_side_by_side() { # case
  fleet
  echo 'up() { mkdir "$HOME/inside" || : > "$HOME/together"; skill tape-names; rmdir "$HOME/inside"; }' > Plugins/tape-names/linux.sh
  dock up Desk
  has "works    lamp, tape-names"
  # The lock of one that was cut stands there.
  (exit 0) &
  wait $!
  echo $! | put "$BED/desk/.oma/loading-dock/lock/number"
  for one in 1 2 3 4 5 6; do (typed up Desk; printf '%s\n' "$said" > "$BED/up-$one") & done
  wait
  gone "$BED/desk/together"
  is "$(cat "$BED"/up-* | grep -c -e '^Reached: Desk' -e 'an "up" is still at work there')" 6 "those that did it or were told"
  grep -q '^Reached: Desk' "$BED"/up-* || wrong "nobody got the lock"
  gone "$BED/desk/.oma/loading-dock/lock"
}

a_worktree_is_used_only_while_somebody_stands_in_it() { # case
  two_copies
  noted=$BED/desk/.oma/loading-dock/config/repository
  in_copy "$BED/desk/older" dock up Desk
  is "$(cat "$noted")" "$(pwd -P)" "the copy that is noted after up in a worktree"
  git clone -q . "$BED/desk/clone"
  in_copy "$BED/desk/clone" dock up Desk
  is "$(cat "$noted")" "$(pwd -P)" "the copy that is noted after up in a clone"
  # An older Loading Dock noted the worktree.
  echo "$BED/desk/older" > "$noted"
  in_copy "$BED" dock plan Attic
  has "comes    lens"
  saved . "the lens"
  dock up Desk
  is "$(cat "$noted")" "$(pwd -P)" "the note of before after up"
  rm -rf "$BED/desk/gone"
  echo "$BED/desk/gone" > "$noted"
  dock up Desk
  is "$(cat "$noted")" "$(pwd -P)" "the note after its copy was deleted"
}

what_goes_stands_first_in_plan() { # case
  fleet
  dock up Attic
  echo 0.0.0 > "$BED/attic/.oma/loading-dock/config/version"
  swap Sets/Everyday.json ', "tape-names": {}' ''
  swap Sets/Everyday.json warm cold
  dock plan Attic
  is "$(printf '%s\n' "$said" | sed -n 2p)" "* goes     tape-names" "the first line of Attic"
}
