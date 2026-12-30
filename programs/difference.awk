# Prints what differs between two files, in at most 6 lines of 100 characters, and no secret. Reads the output of "diff",
# and in the environment:
#   _OLD, _NEW   the two files
#   _NAME        the path or the field that they are the content of
#   _WHAT        what to call it when nothing of it is shown
#   _SECRETS     a file with the values of secret settings, one a line
# With op=veil it prints both files whole, and a word in place of each line that is hidden: what a sign is made of, so that
# nobody can try out secrets on it.
# With op=lines it prints the lines of _NEW instead, and an empty one for each that may hold a secret.
# A line that may hold a secret is only called other. When in doubt it is hidden: nobody can take a printed one back.

function named(text) {
  return tolower(text) ~ /token|secret|pass|pwd|key|auth|credential|cookie|bearer|(^|[^a-z])pin([^a-z]|$)/
}

# Without {n}, which an older awk of a Mac does not know.
function run_of(text, set, least) {
  while (match(text, set)) {
    if (RLENGTH >= least) return 1
    text = substr(text, RSTART + RLENGTH)
  }
  return 0
}

function holds_secret_setting(text,   i) {
  for (i = 1; i <= secrets; i++) if (index(text, SECRET[i])) return 1
  return 0
}

# A secret, and how a file may write it: in JSON, between two ' for a shell, and in XML, as a service of a Mac does.
function add_secret(text) {
  SECRET[++secrets] = text
  if (text ~ /["\\]/) SECRET[++secrets] = with(with(text, "\\", "\\\\"), "\"", "\\\"")
  if (index(text, "'")) SECRET[++secrets] = with(text, "'", "'\\''")
  if (text ~ /[&<]/) SECRET[++secrets] = with(with(text, "&", "&amp;"), "<", "&lt;")
}

# Without gsub, in which a \ and a & of the new text mean something else.
function with(text, old, new,   at, whole) {
  while ((at = index(text, old)) > 0) {
    whole = whole substr(text, 1, at - 1) new
    text = substr(text, at + length(old))
  }
  return whole text
}

function hidden(text) {
  return named(text) || holds_secret_setting(text) || text ~ /:\/\/[^\/" ]*@/ || text ~ /(^|[ \t])(-u|--user)[ \t=]*[^ \t]*:/ ||
    run_of(text, "(gh[pousr]_|github_pat_|glpat-|sk-|xox[abprs]-|tskey-|AKIA)[A-Za-z0-9_-]+", 16) ||
    run_of(text, "[A-Za-z0-9_+=-]*[A-Za-z0-9][A-Za-z0-9_+=-]*", 24) || run_of(text, "[A-Za-z0-9_+=\\/-]*[A-Za-z0-9][A-Za-z0-9_+=\\/-]*", 40)
}

# Marks the lines of a file that are hidden: also what is nested below a name of a secret, or below "env", and what follows
# a line that ends before its value.
function mark(file, into,   line, n, deep, at, open, below) {
  deep = -1
  while ((getline line < file) > 0) {
    n++
    at = match(line, /[^ \t]/) - 1
    if (line ~ /BEGIN .*PRIVATE KEY/) all = 1
    below = deep >= 0 && (at < 0 || at > deep)
    if (!below) {
      deep = -1
      if (named(line) || tolower(line) ~ /(^|[^a-z])(env|environment|headers)["']?[ \t]*[:=]/) deep = at
    }
    if (below || open || hidden(line)) into[n] = 1
    open = (n in into) && line ~ /[:=|>,\\][ \t]*$/
  }
  close(file)
}

function veil(file, hides,   line, n) {
  while ((getline line < file) > 0) print (all || (++n in hides)) ? "hidden" : line
  print "end of " file_word[++files]
}

function shown(text) {
  gsub(/[[:cntrl:]]/, " ", text)
  if (length(text) <= 98) return text
  text = substr(text, 1, 95)
  # Not half a letter at its end.
  sub(/[\200-\377]+$/, "", text)
  return text "..."
}

function say(text) {
  if (text == before) return
  before = text
  out[++count] = text
}

BEGIN {
  while ((getline line < ENVIRON["_SECRETS"]) > 0) if (line != "") add_secret(line)
  if (named(ENVIRON["_NAME"])) all = 1
  while ((getline line < ENVIRON["_NEW"]) > 0) if (holds_secret_setting(line)) all = 1
  close(ENVIRON["_NEW"])
  mark(ENVIRON["_OLD"], OLD)
  mark(ENVIRON["_NEW"], NEW)
  if (op == "veil") {
    file_word[1] = "the old one"
    file_word[2] = "the new one"
    # "mark" has read them to their end.
    close(ENVIRON["_OLD"])
    close(ENVIRON["_NEW"])
    veil(ENVIRON["_OLD"], OLD)
    veil(ENVIRON["_NEW"], NEW)
    exit
  }
  if (op == "lines") {
    while ((getline line < ENVIRON["_NEW"]) > 0) if (++at_line && line != "") print (all || (at_line in NEW)) ? "" : line
    exit
  }
}

/^[0-9]/ {
  split($0, side, /[acd]/)
  old = side[1] + 0
  new = side[2] + 0
}
/^</ { say((old++ in OLD) ? "- a line that is not shown" : "- " shown(substr($0, 3))) }
/^>/ { say((new++ in NEW) ? "+ a line that is not shown" : "+ " shown(substr($0, 3))) }

END {
  if (op != "") exit
  if (all) print (ENVIRON["_WHAT"] == "" ? "what differs" : ENVIRON["_WHAT"]) " is not shown"
  else if (!count) print "it is no text"
  else for (i = 1; i <= count; i++) {
    if (i == 6 && count > 6) {
      print "and " count - 5 " more lines"
      break
    }
    print out[i]
  }
}
