# git.sh <config folder> <ai_signature> <arguments of git>   stands before git, and looks only at commit and push
# git.sh --hook <first|again> <folder of this push> <ai_signature> <config folder> <remote> <address>   its pre-push hook

say() { echo "git-guard: $1" >&2; }

# --- the push, asked by git itself ------------------------------------------------------------------------------------

# Takes an address apart into $host and $repo. Fails for a folder of this computer.
address_of() {
  repo=$1
  case $1 in
    file://*) return 1 ;;
    *://*) at=${1#*://}; at=${at#*@}; host=${at%%/*}; repo=${at#*/} ;;
    /* | .*) return 1 ;;
    *:*) at=${1%%:*}; [ "$at" = "${at#*/}" ] || return 1; host=${at#*@}; repo=${1#*:} ;;
    *) return 1 ;;
  esac
  repo=${repo#/}; repo=${repo%/}; repo=${repo%.git}
}

# Whether everybody can read the repository at this address. What cannot be told counts as yes. Sets $repo.
is_public() {
  address_of "$1" || return 1
  case ${host%%:*} in github.com | *.github.com) ;; *) return 0 ;; esac
  code=$(curl -q -s -o /dev/null -w '%{http_code}' --max-time 10 "https://github.com/$repo.git/info/refs?service=git-upload-pack")
  case $code in 401 | 404) return 1 ;; esac
  return 0
}

# Whether a push to this address of this remote goes to a computer of the setting own, inside a private network. What cannot be
# told counts as no. Sets $why when the setting names the host, and it still does not count.
is_own() {
  why= port=
  case $2 in
    ssh://*/*)
      at=${2#ssh://}; path=/${at#*/}; at=${at%%/*}
      case $path in "/~"*) path=${path#/} ;; esac
      case ${at##*@} in *:*) port=${at##*:}; at=${at%:*} ;; esac ;;
    # Behind two colons git calls a program of its own, as for ext::
    *://* | *::*) return 1 ;;
    *:*) at=${2%%:*} path=${2#*:} ;;
    *) return 1 ;;
  esac
  name=${at#*@}
  # No option reaches ssh, neither as the host nor as the user.
  case $name in '' | -* | *[!A-Za-z0-9._-]*) return 1 ;; esac
  LC_ALL=C grep -qsixF -e "$name" "$CONFIG/own" || return 1
  why="nobody can tell where its address leads"
  case $port in *[!0-9]*) return 1 ;; esac
  [ "$at" = "$name" ] || case ${at%%@*} in '' | -* | *[!A-Za-z0-9._-]*) return 1 ;; esac
  why="git goes there with a command of its own (GIT_SSH_COMMAND, GIT_SSH, core.sshCommand or remote.<name>.vcs), and nobody can tell where that leads"
  [ -z "${GIT_SSH_COMMAND+set}${GIT_SSH+set}" ] || return 1
  for key in core.sshCommand "remote.$1.vcs"; do
    "$GG_REAL" config "$key" > /dev/null 2>&1
    [ $? = 1 ] || return 1
  done
  why="ssh -G does not say where it leads"
  case $path in *\'* | *!*) return 1 ;; esac
  # With the command that git gives it: a "Match" in the settings of ssh may go by that, and lead elsewhere.
  leads=$(ssh -G ${port:+-p "$port"} -- "$at" "git-receive-pack '$path'" 2>/dev/null < /dev/null) || return 1
  why=$(printf '%s\n' "$leads" | LC_ALL=C awk '
    function private(name,   p, i) {
      if (name ~ /^[a-z0-9_-]+$/) return name ~ /[a-z]/ && name !~ /^0x/ && name !~ /^(ip6-)?(localhost|loopback)[0-9]*$/
      if (name ~ /^[0-9]+[.][0-9]+[.][0-9]+[.][0-9]+$/) {
        split(name, p, ".")
        for (i = 1; i <= 4; i++) if (p[i] > 255 || p[i] ~ /^0./) return 0
        return p[1] == 10 || (p[1] == 172 && p[2] >= 16 && p[2] <= 31) || (p[1] == 192 && p[2] == 168) || (p[1] == 100 && p[2] >= 64 && p[2] <= 127)
      }
      return name ~ /^f[cd][0-9a-f][0-9a-f]:[0-9a-f:]+$/ || name ~ /[.](ts[.]net|local)$/
    }
    $1 == "hostname" { name = tolower($2) }
    ($1 == "proxyjump" || $1 == "proxycommand") && $2 != "none" { through = 1 }
    END {
      if (name == "") print "ssh -G does not say where it leads"
      else if (through) print "ssh goes there through something else (ProxyJump or ProxyCommand), and nobody can tell where that leads"
      else if (!private(name)) print "ssh leads to " name ", which is no name or address of a private network"
      else print "own"
    }')
  [ "$why" = own ]
}

# Reads commits, each as "\1<hash>", author, committer and message, and prints the hashes of those that an AI has signed.
# With an address behind it only those count that this person, or an AI in their place, has committed: what others did is
# theirs, and nobody here can take a signature out of it without writing their history anew.
signed() {
  LC_ALL=C _MINE=${1:-} awk '
    BEGIN { mine = tolower(ENVIRON["_MINE"]) }
    function name_of_ai(s) { return s ~ /@(anthropic|openai)\.com>|copilot.*@users\.noreply\.github\.com>|^(claude|claude code|github copilot|copilot|chatgpt|codex) </ }
    /^\001/ { id = substr($0, 2); n = 0; held = 0; theirs = 0; next }
    { line = tolower($0); n++; found = 0 }
    n == 2 && mine != "" && !index(line, "<" mine ">") && !name_of_ai(line) { theirs = 1; delete told[id] }
    n == 1 && mine != "" { held = name_of_ai(line) || line ~ /\[bot\] </; next }
    n == 2 && held && !theirs { found = 1 }
    theirs { next }
    n < 3 && (name_of_ai(line) || line ~ /\[bot\] </) { found = 1 }
    # A person may be called Claude too.
    n > 2 && line ~ /^(co-authored-by|generated-by|assisted-by):.*(copilot|anthropic|openai|chatgpt|codex|cursor|gemini|[ \t:]claude([ \t]*(<|\(|\[|\.|,|$)|[ \t-]*([0-9]|(code|opus|sonnet|haiku|fable|ai|agent|assistant|bot)([^a-z]|$))))/ { found = 1 }
    n > 2 && line ~ /^[a-z-]+-by:[ \t]*ai[ \t]*(<|$)/ { found = 1 }
    n > 2 && (line ~ /generated (with|by) .*(claude|copilot|chatgpt|codex|cursor)/ || index($0, "\360\237\244\226")) { found = 1 }
    n > 2 && line ~ /^[^a-z0-9]*generated (with|by):?[ \t]+\[?ai(\]|[ \t]*([.!]?$|\(|<))/ { found = 1 }
    found && !(id in told) { told[id] = 1; print id }
  '
}

# Ends with 1 when a commit that no remote has, as far as is known here, is signed by an AI. Sets $by to their hashes.
unsigned() {
  awk '$2 !~ /^0+$/ { print $2 }' "$work/refs" > "$work/revs"
  [ -s "$work/revs" ] || return 0
  { awk '$4 !~ /^0+$/ { print $4 }' "$work/refs"; [ ! -f "$work/there" ] || cat "$work/there"; } |
    "$GG_REAL" cat-file --batch-check='%(objectname)' | grep -v missing | sed 's/^/^/' >> "$work/revs"
  "$GG_REAL" for-each-ref --format='^%(objectname)' refs/remotes >> "$work/revs" || return 2
  "$GG_REAL" --no-replace-objects -c log.showsignature=false log --stdin --format='%x01%h%n%an <%ae>%n%cn <%ce>%n%B' \
    < "$work/revs" > "$work/log" || return 2
  me=$("$GG_REAL" var GIT_COMMITTER_IDENT 2>/dev/null | sed 's/.*<\([^<>]*\)>.*/\1/')
  by=$(signed "${me:-nobody}" < "$work/log") || return 2
  [ -n "$by" ] || return 0
  signature_allowed
}

# Whether the person has allowed signatures for this repository.
signature_allowed() {
  _REPO=$repo awk -F '|' '
    function trim(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return tolower(s) }
    trim($1) == "signature" && trim($3) != "" && (trim($2) == "*" || trim($2) == tolower(ENVIRON["_REPO"])) { found = 1 }
    END { exit !found }' "$CONFIG/allow"
}

# Writes into $work/text all that would be new at the other end.
gather() {
  zero='^0*$'
  : > "$work/tips"
  : > "$work/text"
  while read -r _ sha ref old; do
    ! expr "$sha" : "$zero" >/dev/null || continue
    ! expr "$old" : "$zero" >/dev/null || printf '\001ref %s\n' "$ref" >> "$work/text"
    echo "$sha" >> "$work/tips"
    expr "$old" : "$zero" >/dev/null || echo "$old" >> "$work/there"
    while [ "$("$GG_REAL" cat-file -t "$sha")" = tag ]; do
      printf '\001tag %s\n' "$sha" >> "$work/text"
      "$GG_REAL" cat-file tag "$sha" >> "$work/text" || return 1
      sha=$("$GG_REAL" cat-file tag "$sha" | sed -n 's/^object //p;q')
    done
    case $("$GG_REAL" cat-file -t "$sha") in commit) ;; *) return 1 ;; esac
  done < "$work/refs"
  [ -s "$work/tips" ] || return 0
  # What the other end has now. Branches that track it may be old, or speak of another address.
  "$GG_REAL" ls-remote "$1" 2>/dev/null | cut -f 1 >> "$work/there"
  if [ -s "$work/there" ]; then
    "$GG_REAL" cat-file --batch-check='%(objectname)' < "$work/there" | grep -v missing | sed 's/^/^/' >> "$work/tips"
  fi
  # Before 2.35 git cannot show only what a merge itself changed. Then it shows all that the merge brought.
  merges=remerge
  "$GG_REAL" log -0 --diff-merges=remerge HEAD >/dev/null 2>&1 || merges=first-parent
  # Settings of the person change what a diff looks like, so each one that would is set here.
  "$GG_REAL" --no-replace-objects -c core.quotepath=false -c diff.noprefix=false -c diff.mnemonicprefix=false \
    -c diff.interhunkcontext=0 -c log.showroot=true -c log.showsignature=false log --stdin --raw -p -M -U0 --text \
    --no-textconv --no-ext-diff --no-color --diff-merges=$merges --src-prefix=a/ --dst-prefix=b/ \
    --format='%x01commit %h%n%x01who %an <%ae>%n%x01who %cn <%ce>%n%B%n%x01diff' < "$work/tips" >> "$work/text"
}

# scan [rule]   looks for all rules, or for this one alone.
# Ends with 0 when nothing was found, with 3 after it printed what was, and with anything else when it failed.
scan() {
  LC_ALL=C awk -v words="$CONFIG/words" -v allow="$CONFIG/allow" -v repo="$repo" -v only="${1:-}" '
    function trim(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s }
    # A letter beyond ASCII is made here by its number, because the law lets none of some languages stand in this file.
    function chr(c) {
      if (wide) return sprintf("%c", c)
      if (c < 2048) return sprintf("%c%c", 192 + int(c / 64), 128 + c % 64)
      return sprintf("%c%c%c", 224 + int(c / 4096), 128 + int(c / 64) % 64, 128 + c % 64)
    }
    function pair(u, l) { UP[++folds] = chr(u); LOW[folds] = l == 32 ? " " : chr(l) }
    function pairs(from, to, step, add,   c) { for (c = from; c <= to; c += step) if (c != 215 && c != 304 && c != 930) pair(c, c + add) }
    function fold(s,   i) {
      if (s ~ /[^\t -~]/) for (i = 1; i <= folds; i++) if (index(s, UP[i])) gsub(UP[i], LOW[i], s)
      return s
    }
    function plain(s, humps) {
      if (humps) while (match(s, /[a-z][A-Z]|[A-Za-z][0-9]|[0-9][A-Za-z]/)) s = substr(s, 1, RSTART) " " substr(s, RSTART + 1)
      s = tolower(fold(s))
      gsub(/[[:space:][:punct:]]+/, " ", s)
      return " " trim(s) " "
    }
    function hit(rule, found) {
      if (only != "" && rule != only) return
      if ((tolower(rule) in ok) || (tolower(found) in ok)) return
      HIT[++hits] = rule
    }
    function valid(kind, m, before,   p, n, name) {
      if (kind == "key") {
        if (before ~ /[A-Za-z0-9_-]/ || m ~ /EXAMPLE|FAKE/) return 0
        if (m ~ /^gh[pousr]_/) return length(m) >= 36
        if (m ~ /^github_pat_/) return length(m) >= 40
        if (m ~ /^sk-(proj|svcacct|admin|ant)-/) return length(m) >= 30
        if (m ~ /^sk-/) return length(m) >= 35 && m !~ /^sk-.*[-_]/
        if (m ~ /^A[KS]IA/) return length(m) == 20
        if (m ~ /^AIza/) return length(m) == 39
        if (m ~ /^npm_/) return length(m) >= 40
        return length(m) >= 20
      }
      if (kind == "name") {
        split(m, p, ".")
        return p[1] !~ /^(example|example-tailnet|example-tail|tail0000|your-tailnet)$/
      }
      if (kind == "four") {
        if (before ~ /[0-9.]/) return 0
        split(m, p, ".")
        if (p[2] < 64 || p[2] > 127 || p[3] > 255 || p[4] > 255) return 0
        return m !~ /^100\.64\.0\./ && m !~ /^100\.100\.100\.100$/
      }
      if (kind == "six") return tolower(m) !~ /^fd7a:115c:a1e0::[0-9a-f]?[0-9a-f]?$/
      if (kind == "home") {
        if (m ~ /^\// && before ~ /[A-Za-z0-9_.~-]/) return 0
        name = m
        sub(/.*[\/\\]/, "", name)
        sub(/[.]+$/, "", name)
        return length(name) > 1 && !(tolower(name) in madeup)
      }
      return 1
    }
    function member(s, name,   v) {
      while (match(s, "\"" name "\"[ \t]*:[ \t]*\"[A-Za-z0-9_-]+")) {
        v = substr(s, RSTART, RLENGTH)
        sub(/.*"/, "", v)
        if (length(v) >= 16) return 1
        s = substr(s, RSTART + RLENGTH)
      }
      return 0
    }
    # A private JWK may stand on several lines, so what one hunk or message has shown is kept until the next one.
    function jwk(s,   type, d, k) {
      gsub(/\\/, "", s)
      type = s ~ /"kty"[ \t]*:/
      d = member(s, "d")
      k = member(s, "k")
      if (type) KTY = 1
      if (s ~ /"kty"[ \t]*:[ \t]*"oct"/) OCT = 1
      if (d) D = 1
      if (k) K = 1
      if ((type || d || k) && ((KTY && D) || (OCT && K))) hit("key", "private key")
    }
    function fresh() { KTY = OCT = D = K = 0 }
    function each(s, re, kind, rule,   rest, off, m, before, found) {
      rest = s
      while (match(rest, re)) {
        m = substr(rest, RSTART, RLENGTH)
        before = off + RSTART > 1 ? substr(s, off + RSTART - 1, 1) : ""
        off += RSTART + RLENGTH - 1
        rest = substr(rest, RSTART + RLENGTH)
        if (!valid(kind, m, before)) continue
        found = m
        if (kind == "home") { sub(/.*[\/\\]/, "", found); sub(/[.]+$/, "", found) }
        hit(rule, found)
      }
    }
    function look(s,   i, a, b) {
      hits = 0
      if (s ~ /_|sk-|AKIA|ASIA|AIza|xox|hooks\.slack|AGE-SECRET/) {
        each(s, "gh[pousr]_[A-Za-z0-9]+", "key", "key")
        each(s, "github_pat_[A-Za-z0-9_]+", "key", "key")
        each(s, "sk-[A-Za-z0-9_-]+", "key", "key")
        each(s, "A[KS]IA[0-9A-Z]+", "key", "key")
        each(s, "AIza[0-9A-Za-z_-]+", "key", "key")
        each(s, "npm_[A-Za-z0-9]+", "key", "key")
        each(s, "xox[abprs]-[0-9A-Za-z-]+", "key", "key")
        each(s, "hooks\\.slack\\.com/services/T[A-Z0-9]+/B[A-Z0-9]+/[A-Za-z0-9]+", "key", "key")
        each(s, "AGE-SECRET-KEY-1[0-9A-Z]+", "key", "key")
      }
      if (s ~ /-----BEGIN [A-Z0-9 ]*PRIVATE KEY( BLOCK)?-----|PuTTY-User-Key-File-[0-9]/) hit("key", "private key")
      if (s ~ /kty|"[dk]\\*"/) jwk(s)
      if (index(s, ".ts.net")) each(tolower(s), "[a-z0-9-]+\\.ts\\.net", "name", "address")
      if (index(s, "100.")) each(s, "100\\.[0-9]+\\.[0-9]+\\.[0-9]+", "four", "address")
      if (index(tolower(s), "fd7a:")) each(tolower(s), "fd7a:115c:a1e0:[0-9a-f:]+", "six", "address")
      if (s ~ /home|Users/) each(s, "(/(home|Users)/|[A-Za-z]:\\\\+Users\\\\+)[A-Za-z0-9_][A-Za-z0-9._-]*", "home", "home")
      if (count) {
        a = plain(s, 0); b = plain(s, 1)
        for (i = 1; i <= count; i++) if (index(a, W0[i]) || (!EXACT[i] && index(b, W1[i]))) hit("word", WORD[i])
      }
      return hits
    }
    function tell(s, where,   i) {
      if (!look(s)) return
      for (i = 1; i <= hits; i++) if (!((HIT[i] where) in told)) {
        told[HIT[i] where] = 1
        if (++total <= 20) print "git-guard:   " TITLE[HIT[i]] " in " where > "/dev/stderr"
      }
    }
    function file_of(path) { return look(path) ? "a file whose name is not shown" : "file " path }
    BEGIN {
      TITLE["key"] = "a key or token (rule key)"
      TITLE["address"] = "an address of a private network (rule address)"
      TITLE["home"] = "a home folder of somebody (rule home)"
      TITLE["word"] = "a word of your list (rule word)"
      split("alice bob carol example user username you yourname name someone shared runner runneradmin other me node ubuntu linuxbrew vscode codespace circleci app dev test pi dashboard john jane johndoe admin ec2-user vagrant docker git www postgres deploy build agent", list, " ")
      for (i in list) madeup[list[i]] = 1
      wide = sprintf("%c", 260) == "\304\204"
      # Western and Central European Latin, Greek and Cyrillic capitals, then spaces and marks that are no ASCII.
      pairs(192, 222, 1, 32); pairs(256, 310, 2, 1); pairs(313, 327, 2, 1); pairs(330, 374, 2, 1); pairs(377, 381, 2, 1)
      pair(376, 255); pair(536, 537); pair(538, 539); pair(7838, 223)
      pairs(913, 939, 1, 32); pair(902, 940); pairs(904, 906, 1, 37); pair(908, 972); pairs(910, 911, 1, 63); pair(962, 963)
      pairs(1024, 1039, 1, 80); pairs(1040, 1071, 1, 32); pair(1168, 1169)
      pair(160, 32); pair(171, 32); pair(187, 32); pair(8239, 32)
      for (c = 8208; c <= 8231; c++) pair(c, 32)
      while ((got = (getline line < words)) > 0) {
        w = line = trim(line)
        exact = sub(/^=/, "", w)
        start = !exact && sub(/[*]+$/, "", w)
        a = plain(w, 0); b = plain(w, 1)
        if (a == "  ") continue
        if (start) { sub(/ $/, "", a); sub(/ $/, "", b) }
        WORD[++count] = line; EXACT[count] = exact; W0[count] = a; W1[count] = b
        used = used a
      }
      if (got < 0) { broke = 1; exit 1 }
      # Only what a word of the list can need is folded in the text, which is much less work.
      all = folds
      folds = 0
      for (i = 1; i <= all; i++) if (LOW[i] == " " || index(used, LOW[i])) { UP[++folds] = UP[i]; LOW[folds] = LOW[i] }
      while ((got = (getline line < allow)) > 0) if (split(line, part, "|") >= 3 && trim(part[3]) != "") {
        if (trim(part[2]) == "*" || tolower(trim(part[2])) == tolower(repo)) ok[tolower(trim(part[1]))] = 1
      }
      if (got < 0) { broke = 1; exit 1 }
    }
    /^\001(ref|tag|commit) |^@@ / { fresh() }
    /^\001ref / { tell(substr($0, 6), "the name of a new branch or tag"); next }
    /^\001tag / { id = "tag " substr($0, 6, 7); state = "message"; next }
    /^\001commit / { id = "commit " substr($0, 9); state = "message"; next }
    /^\001who / { tell(substr($0, 6), id ", its author or committer"); next }
    /^\001diff$/ { state = "raw"; next }
    state == "message" { tell($0, id ", its message"); next }
    /^diff / { state = "head"; next }
    state == "raw" && /^:/ {
      n = split($0, f, "\t")
      split(f[1], g, " ")
      if (g[5] ~ /^[ACR]/ && look(f[n])) tell(f[n], id ", the name of a file")
      next
    }
    state == "head" && /^\+\+\+ / { path = substr($0, 7); sub(/\t$/, "", path); shown = file_of(path); next }
    /^@@ / { match($0, /\+[0-9]+/); at = substr($0, RSTART + 1, RLENGTH - 1) + 0; state = "hunk"; next }
    state == "hunk" && /^\+/ { if (look(substr($0, 2))) tell(substr($0, 2), id ", " shown ", line " at); at++ }
    END {
      if (broke) exit 1
      if (total > 20) print "git-guard:   and " total - 20 " more" > "/dev/stderr"
      if (total) exit 3
    }
  ' "$work/text"
}

hook() {
  place=$1
  work=$2
  shift 2
  AI=$1
  CONFIG=$2
  shift
  # git added the folder of this hook last. Without that the repository finds its own hooks and settings again.
  GIT_CONFIG_PARAMETERS=${GIT_CONFIG_PARAMETERS%\'core.hooks*}
  [ -n "$GIT_CONFIG_PARAMETERS" ] || unset GIT_CONFIG_PARAMETERS
  cat > "$work/refs" || exit 1
  rm -f "$work/there"
  if [ -z "$GG_LOOKED" ] && [ "$AI" = false ]; then
    address_of "$3" || :
    unsigned
    status=$?
    # A branch that tracks the other end may be missing or old, so it is asked itself before anything is refused.
    if [ $status = 1 ]; then
      "$GG_REAL" ls-remote "$3" < /dev/null 2>/dev/null | cut -f 1 > "$work/there"
      unsigned
      status=$?
      rm -f "$work/there"
    fi
    case $status in
      0) ;;
      1)
        # shellcheck disable=SC2116
        say "not pushed: an AI or a bot has signed, as author, committer or in the message: $(echo $by)"
        say "Was it you, just now? Take the signature out of those commits (git commit --amend, with --reset-author when the AI stands there as the author, or git rebase -i) and push again."
        say "Did somebody else write one, or does it stand somewhere else already? Then do not rewrite it. Ask the person for a line in the setting allow: signature | $repo | why"
        exit 1 ;;
      *)
        say "not pushed: the guard itself failed. Tell the person, with what stands above."
        exit 1 ;;
    esac
  fi
  if [ -z "$GG_LOOKED" ] && is_public "$3"; then
    only= why=
    ! is_own "$2" "$3" || only=key
    gather "$3" < /dev/null && scan "$only"
    case $? in
      0) ;;
      3)
        if [ -n "$only" ]; then
          say "not pushed: $repo lies at a place of the setting own, but a key goes to no other computer, and new there would be what stands above."
        else
          say "not pushed: $repo can be read by everybody, or nobody could tell, and new there would be what stands above."
          [ -z "$why" ] || say "The setting own names $name, and it does not count here: $why."
        fi
        say "Take it out of those commits (git commit --amend, or git rebase -i) and push again. A commit that only removes it is not enough."
        say "Should it go there after all, ask the person for a line in the setting allow: what | $repo | why"
        exit 1 ;;
      *)
        say "not pushed: the guard itself failed, and $repo may be public. Tell the person, with what stands above."
        exit 1 ;;
    esac
  fi
  if [ "$place" = again ]; then
    export GG_LOOKED=yes
  else
    unset GG_LOOKED
    [ -z "$GG_SKIP" ] || exit 0
  fi
  own=$("$GG_REAL" rev-parse --git-path hooks)/pre-push
  [ ! -x "$own" ] || exec "$own" "$2" "$3" < "$work/refs"
  exit 0
}

# --- before git -------------------------------------------------------------------------------------------------------

if [ "$1" = --hook ]; then shift; hook "$@"; fi

CONFIG=$1
AI=$2
shift 2
# Programs start git with a HOME of their own, or with none. So the home is the one that the path of the settings names.
home=${CONFIG%/.oma/git-guard/config}

# The command of the person, asked before what an agent types. GG_CALLED marks what git itself starts, and GG_ASKING what that
# command starts, so neither is asked again. A refusal ends with 128, as git's own faults do: 1 is an answer of git diff --quiet,
# check-ignore and config --get.
if [ -z "$GG_CALLED$GG_ASKING" ] && [ -f "$CONFIG/before" ]; then
  IFS= read -r ask < "$CONFIG/before"
  written=$ask
  case $ask in '~/'*) ask=$home/${ask#'~/'} ;; esac
  case $ask in /*) ;; *) ask= ;; esac
  if [ ! -f "$ask" ] || [ ! -x "$ask" ]; then
    say "not run: $written is not there or may not run. It is the command of the setting before, and has to be asked first. Tell the person."
    exit 128
  fi
  # Its input is empty, or it would take what was meant for git.
  answer=$(GG_ASKING=yes "$ask" "$@" 2>&1 < /dev/null) || {
    [ -z "$answer" ] || printf '%s\n' "$answer" >&2
    say "not run: the command of the setting before, $ask, refused it."
    exit 128
  }
fi

# Another program may stand before git in the same way, and call the next git on the PATH. That is this one again, and
# they would call each other for ever. So GG_CALLED lists whom it has called, and it never calls one of them twice. When it
# is called again it only looks at a push: the other one may have put its own hooks in the place of the first ones here.
real=
_ifs=$IFS
IFS=:
for dir in $PATH; do
  one=${dir:-.}/git
  [ -x "$one" ] && [ ! "$one" -ef "$home/.oma/bin/git" ] || continue
  for called in $GG_CALLED; do [ ! "$one" -ef "$called" ] || continue 2; done
  real=$one
  break
done
IFS=$_ifs
[ -n "$real" ] || real=/usr/bin/git
again=$GG_CALLED
export GG_CALLED="$GG_CALLED${GG_CALLED:+:}$real"

# Finds the command behind the options that git takes before it.
command= skip=0
for word; do
  if [ $skip = 1 ]; then skip=2; fi
  case $skip$word in
    2*) skip=0 ;;
    0-C | 0-c | 0--git-dir | 0--work-tree | 0--namespace | 0--config-env | 0--attr-source) skip=1 ;;
    0-*) ;;
    *) command=$word; break ;;
  esac
done

[ -z "$again" ] || [ "$command" = push ] || exec "$real" "$@"
case $command in
  commit) [ "$AI" = false ] || exec "$real" "$@" ;;
  push) ;;
  '' | status | diff | log | show | add | branch | checkout | switch | fetch | pull | rev-parse | config | remote | stash | merge | rebase | reset | restore | clone | init | tag | worktree | ls-files)
    exec "$real" "$@" ;;
esac

quoted() {
  _left=$1 _done=
  while case $_left in *\'*) true ;; *) false ;; esac; do
    _done=$_done${_left%%\'*}"'\\''"
    _left=${_left#*\'}
  done
  printf "'%s'" "$_done$_left"
}

# The options before the command, kept as text, so that every git here is asked about the same repository.
options=
while [ "$1" != "$command" ]; do
  case $1 in
    -C | -c | --git-dir | --work-tree | --namespace | --config-env | --attr-source) options="$options $(quoted "$1") $(quoted "$2")"; shift 2 ;;
    *) options="$options $(quoted "$1")"; shift ;;
  esac
done
shift
g() { eval "\"\$real\" $options \"\$@\""; }

typed=$command alias=
case $command in
  commit | push) ;;
  *)
    alias=$(g config --get "alias.$command")
    case $alias in
      commit | 'commit '*) [ "$AI" = false ] || { g "$command" "$@"; exit; } ;;
      push | 'push '*) ;;
      *) g "$command" "$@"; exit ;;
    esac
    # Git itself opens the alias, because it alone knows how it reads the quotes in one.
    command=${alias%% *} ;;
esac

if [ "$command" = commit ]; then
  before=$(g rev-parse -q --verify HEAD)
  dir=$(g rev-parse --absolute-git-dir 2>/dev/null)
  merging=$(cat "$dir/MERGE_HEAD" 2>/dev/null)
  g "$typed" "$@" || exit
  after=$(g rev-parse -q --verify HEAD)
  [ "$before" != "$after" ] || exit 0
  if [ -n "$(g -c log.showsignature=false log -1 --format='%x01%h%n%an <%ae>%n%cn <%ce>%n%B' HEAD | signed)" ]
  then
    if [ -n "$before" ]; then g reset -q --soft "$before"; else g update-ref -d HEAD; fi
    [ -z "$merging" ] || printf '%s\n' "$merging" > "$dir/MERGE_HEAD"
    say "not committed: an AI has signed it, in the message, the author or the committer. Your changes are still staged. Commit again without the signature."
    exit 1
  fi
  exit 0
fi

# --no-verify would skip the guard too. Here it skips only the hook of the repository.
[ -n "$again" ] || GG_SKIP=
n=$#
while [ $n -gt 0 ]; do
  case $1 in
    --no-veri | --no-verif | --no-verify) GG_SKIP=yes ;;
    --verify) [ -n "$again" ] || GG_SKIP=; set -- "$@" "$1" ;;
    *) set -- "$@" "$1" ;;
  esac
  shift
  n=$((n - 1))
done

GG_WORK=$(mktemp -d) || { say "not pushed: the guard cannot make a temporary folder."; exit 1; }
trap 'rm -rf "${GG_WORK:?}"' EXIT
trap 'exit 1' HUP INT TERM
export GG_REAL="$real" GG_SKIP
# "first" is the call that the person or the agent typed. Its hook runs last of the ones here.
place=first
[ -z "$again" ] || place=again
printf '#!/bin/sh\nexec sh %s --hook %s %s %s %s "$@"\n' "$(quoted "$0")" "$place" "$(quoted "$GG_WORK")" "$(quoted "$AI")" "$(quoted "$CONFIG")" > "$GG_WORK/pre-push"
chmod +x "$GG_WORK/pre-push"
case " $alias " in
  *' --no-veri'*) GG_SKIP=yes; set -- --verify "$@" ;;
esac
g -c "core.hooksPath=$GG_WORK" "$typed" "$@"
