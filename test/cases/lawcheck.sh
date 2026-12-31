# Lawcheck and Whycheck, invented: a repository with the agent plugin for each, and an npm that lays the version that the
# lock names, as a command that says it.
checks_makers() {
  for one in Lawcheck Whycheck; do
    at=$BED/checks/$one
    name=$(echo "$one" | tr 'LW' 'lw')
    source='"./plugin"'
    # The marketplace of the real Lawcheck sends to GitHub for its plugin.
    [ "$one" != Lawcheck ] || source='{ "source": "git-subdir", "url": "https://example.org/x.git", "path": "plugin" }'
    echo "{ \"name\": \"$name-marketplace\", \"plugins\": [ { \"name\": \"$name\", \"source\": $source } ] }" | put "$at/.claude-plugin/marketplace.json"
    echo "What $name is for." | put "$at/plugin/skills/$name/SKILL.md"
    git -C "$at" init -q
    commit_checks "$one" first > /dev/null
  done
  export GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0="url.$BED/checks/.insteadOf" GIT_CONFIG_VALUE_0=https://github.com/krzysztofdudek/
  put "$BED/tools/node" <<'END'
#!/bin/sh
case $1 in --version) echo v24.0.0 ;; *) sh "$@" ;; esac
END
  put "$BED/tools/npm" <<'END'
#!/bin/sh
given=$*
name=$(sed -n -e 's/.*"\(lawcheck\)": "\([^"]*\)".*/\1 \2/p' -e 's/.*"\(whycheck\)": "\([^"]*\)".*/\1 \2/p' package.json)
set -- $name
# What the person has set for their own installs would stop this one without these.
for one in --global=false --location=project --before=null --min-release-age=null; do
  case " $given " in *" $one "*) ;; *) exit 1 ;; esac
done
case $1 in lawcheck) file=bin.cjs ;; *) file=cli.js ;; esac
grep -q "\"node_modules/$1\": { \"version\": \"$2\"" package-lock.json || exit 1
mkdir -p "node_modules/$1/dist"
echo "{ \"name\": \"$1\", \"version\": \"$2\" }" > "node_modules/$1/package.json"
echo "echo $2" > "node_modules/$1/dist/$file"
END
  chmod +x "$BED/tools/node" "$BED/tools/npm"
}

commit_checks() { # maker, what its skill says more
  echo "$2" >> "$BED/checks/$1/plugin/skills/$(echo "$1" | tr 'LW' 'lw')/SKILL.md"
  git -C "$BED/checks/$1" add -A
  git -C "$BED/checks/$1" -c user.name=Maker -c user.email=maker@example.org commit -q -m "$2"
  git -C "$BED/checks/$1" rev-parse HEAD
}

checks_card() { # version
  on_desk "\"lawcheck\": $(checks_given lawcheck Lawcheck "$1"), \"whycheck\": $(checks_given whycheck Whycheck "$1")"
}

checks_given() {
  printf '{ "commit": "%s", "packages": ["%s %s sha512-x", "yaml 2.0.0 sha512-y"] }' "$(git -C "$BED/checks/$2" rev-parse HEAD)" "$1" "$3"
}

# As "npm install -g" lays it with the prefix ~/.local.
by_npm() { # command, its file, version
  at=$BED/desk/.local/lib/node_modules/$1
  echo "{ \"name\": \"$1\", \"version\": \"$3\" }" | put "$at/package.json"
  printf '#!/bin/sh\necho %s\n' "$3" | put "$at/dist/$2"
  chmod +x "$at/dist/$2"
  mkdir -p "$BED/desk/.local/bin"
  ln -sf "../lib/node_modules/$1/dist/$2" "$BED/desk/.local/bin/$1"
}

says_version() { HOME=$BED/desk "$BED/desk/$1" --version; }

lawcheck_and_whycheck_come_stay_are_renewed_and_go() { # case
  fleet
  echo '{ "plugins": {} }' > Sets/Everyday.json
  checks_makers
  checks_card 1.0.0
  dock up Desk
  has "works    basics, node, lawcheck, whycheck"
  is "$(says_version .oma/bin/lawcheck) $(says_version .oma/bin/whycheck)" "1.0.0 1.0.0" "the versions"
  is "$(sort "$BED/desk/.tools/claude" | tr '\n' ' ')" "lawcheck@lawcheck-marketplace whycheck@whycheck-marketplace " "the agent plugins"
  before=$(all_of desk)
  dock up Desk
  same "$before" "$(all_of desk)" "the second up changed something"
  commit_checks Lawcheck second > /dev/null
  commit_checks Whycheck second > /dev/null
  checks_card 1.1.0
  dock up Desk
  is "$(says_version .oma/bin/lawcheck) $(says_version .oma/bin/whycheck)" "1.1.0 1.1.0" "the renewed versions"
  has "lawcheck: gave lawcheck to claude anew"
  on_desk ''
  dock up Desk
  gone "$BED/desk/.oma/bin/lawcheck"
  gone "$BED/desk/.oma/bin/whycheck"
  is "$(cat "$BED/desk/.tools/claude")" "" "the agent plugins after off"
}

check_sees_another_version_of_lawcheck_and_whycheck() { # case
  fleet
  echo '{ "plugins": {} }' > Sets/Everyday.json
  checks_makers
  checks_card 1.0.0
  dock up Desk
  dock check Desk
  has "works    basics, node, lawcheck, whycheck"
  for one in lawcheck whycheck; do
    cp -R "$BED/desk/.oma/$one/cache/plugin" "$BED/old-$one"
    echo other >> "$BED/old-$one/plugin/skills/$one/SKILL.md"
    HOME=$BED/desk claude plugin marketplace add "$BED/old-$one"
  done
  see_both() {
    dock check Desk
    for one in lawcheck whycheck; do
      has "$one: claude loads another version of the agent plugin $one than the one that stands here. To mend it: loading-dock up Desk"
    done
  }
  see_both
  # An older Loading Dock noted no folder.
  rm "$BED/desk/.oma/loading-dock/data/lawcheck/given" "$BED/desk/.oma/loading-dock/data/whycheck/given"
  see_both
  dock up Desk
  for one in lawcheck whycheck; do has "$one: gave $one to claude anew"; done
  dock check Desk
  has "works    basics, node, lawcheck, whycheck"
}

lawcheck_and_whycheck_from_npm_are_renewed_and_come_back_or_wait() { # case
  fleet
  echo '{ "plugins": {} }' > Sets/Everyday.json
  checks_makers
  by_npm lawcheck bin.cjs 0.9.0
  by_npm whycheck cli.js 2.0.0
  cp -R "$BED/checks/Lawcheck" "$BED/old-lawcheck"
  swap "$BED/old-lawcheck/.claude-plugin/marketplace.json" '"source": {[^}]*}' '"source": "./plugin"'
  HOME=$BED/desk claude plugin marketplace add "$BED/old-lawcheck"
  HOME=$BED/desk claude plugin install lawcheck@lawcheck-marketplace
  commit_checks Lawcheck second > /dev/null
  checks_card 1.0.0
  dock up Desk
  has "waits    whycheck: On Desk whycheck 2.0.0 at ~/.local/bin/whycheck is newer than 1.0.0"
  is "$(says_version .local/bin/whycheck)" 2.0.0 "the newer one"
  gone "$BED/desk/.oma/bin/whycheck"
  is "$(says_version .local/bin/lawcheck)" 1.0.0 "what the old place says"
  has "works    basics, node, lawcheck"
  grep -q second "$BED/desk/.claude/plugins/cache/lawcheck-marketplace/lawcheck"/*/skills/lawcheck/SKILL.md || wrong "the older agent plugin stays"
  dock up Desk
  is "$(says_version .local/bin/lawcheck)" 1.0.0 "what the old place says after a second up"
  # "npm install -g" of a newer one writes over our link.
  by_npm lawcheck bin.cjs 3.0.0
  dock up Desk
  has "waits    lawcheck: On Desk lawcheck 3.0.0"
  gone "$BED/desk/.oma/bin/lawcheck"
  is "$(says_version .local/bin/lawcheck)" 3.0.0 "theirs, which is newer"
  checks_card 3.0.0
  dock up Desk
  has "works    basics, node, lawcheck"
  is "$(says_version .oma/bin/lawcheck) $(says_version .local/bin/lawcheck)" "3.0.0 3.0.0" "ours is back"
  on_desk ''
  dock up Desk
  is "$(readlink "$BED/desk/.local/bin/lawcheck")" "../lib/node_modules/lawcheck/dist/bin.cjs" "the link of npm after off"
}

lawcheck_and_whycheck_of_the_same_version_from_npm_are_taken_over() { # case
  fleet
  echo '{ "plugins": {} }' > Sets/Everyday.json
  checks_makers
  by_npm lawcheck bin.cjs 1.0.0
  by_npm whycheck cli.js 1.0.0
  checks_card 1.0.0
  before=$(all_of desk)
  dock plan Desk
  same "$before" "$(all_of desk)" "plan changed something"
  has "a link to ours in place of ~/.local/bin/lawcheck, which is lawcheck 1.0.0 from npm"
  hasnt "which stays"
  dock up Desk
  is "$(readlink "$BED/desk/.local/bin/whycheck")" "$BED/desk/.oma/bin/whycheck" "the old place"
  # A cut between the two renamings of a renewal, and an npm that reaches nothing.
  program=$(find "$BED/desk/.oma" -type d -path '*/node_modules/lawcheck' | sed 's|/node_modules/lawcheck$||')
  mv "$program" "$program.old"
  put "$BED/tools/npm" <<'END'
#!/bin/sh
exit 1
END
  dock up Desk
  has "works    basics, node, lawcheck, whycheck"
  is "$(says_version .oma/bin/lawcheck)" 1.0.0 "the program after a cut"
}

lawcheck_link_in_place_of_one_from_npm_stays_off_the_path() { # case
  fleet
  echo '{ "plugins": {} }' > Sets/Everyday.json
  checks_makers
  mkdir -p "$BED/desk/.npm-global/bin" "$BED/desk/.npm-global/lib/node_modules/lawcheck/dist"
  echo '{ "name": "lawcheck", "version": "0.9.0" }' > "$BED/desk/.npm-global/lib/node_modules/lawcheck/package.json"
  printf '#!/bin/sh\necho 0.9.0\n' | put "$BED/desk/.npm-global/lib/node_modules/lawcheck/dist/bin.cjs"
  chmod +x "$BED/desk/.npm-global/lib/node_modules/lawcheck/dist/bin.cjs"
  ln -s ../lib/node_modules/lawcheck/dist/bin.cjs "$BED/desk/.npm-global/bin/lawcheck"
  checks_card 1.0.0
  short=$PATH
  PATH=$BED/desk/.npm-global/bin:$short
  dock up Desk
  is "$(readlink "$BED/desk/.npm-global/bin/lawcheck")" "$BED/desk/.oma/bin/lawcheck" "the link"
  PATH=$short
  dock up Desk
  is "$(readlink "$BED/desk/.npm-global/bin/lawcheck")" "$BED/desk/.oma/bin/lawcheck" "the link on a shorter PATH"
  # A newer one with npm under another prefix, found where the older link is not on the PATH.
  by_npm lawcheck bin.cjs 3.0.0
  dock up Desk
  has "waits    lawcheck: On Desk lawcheck 3.0.0"
  gone "$BED/desk/.oma/bin/lawcheck"
  is "$(readlink "$BED/desk/.npm-global/bin/lawcheck")" "../lib/node_modules/lawcheck/dist/bin.cjs" "the older one of npm is back"
  PATH=$short
}
