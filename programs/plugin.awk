# Reads the plugin.json of one plugin, and holds against it the settings that the sets and the card give.
# Runs behind json.awk with these variables:
#   file     the plugin.json
#   given    what the sets and the card give, as part.awk wrote it
#   free     names of settings that need not stand in the plugin.json
#   out      a folder. Written there: settings, for the shell, and about (what, opens, system, costs, means, needs, looks, beside,
#            joins, secret, opens_by, opens_empty, opens_not).
# Prints nothing, or one line that begins with "stop".

function stop(why) {
  print "stop\t" name " " why
  exit 1
}

# A value for the shell. Inside of ' ' only the ' itself has a meaning.
# No split: the awk of a Mac also splits at a line end when the separator is one character.
function quoted(text,   at, whole) {
  while ((at = index(text, "'")) > 0) {
    whole = whole substr(text, 1, at - 1) "'\\''"
    text = substr(text, at + 1)
  }
  return "'" whole text "'"
}

function write_setting(key, value) {
  print key "=" quoted(value) > (out "/settings")
}

# --- what a setting takes ---------------------------------------------------------------------------------------------

function takes_of(path,   i, words) {
  if (KIND[1, path] != "list") return VALUE[1, path]
  for (i = 1; i <= COUNT[1, path]; i++) words = words (i == 1 ? "" : i == COUNT[1, path] ? " or " : ", ") VALUE[1, path "." i]
  return words
}

function fits(path, kind, value,   i) {
  if (KIND[1, path] == "list") {
    for (i = 1; i <= COUNT[1, path]; i++) if (VALUE[1, path "." i] "" == value "") return 1
    return 0
  }
  if (kind == "true or false") return value == "true" || value == "false"
  if (value !~ /^[0-9]+$/) return 0
  return kind == "number" || (value + 0 > 0 && value + 0 < 65536)
}

# Holds what the card gives against the word behind "takes". Its own default is not judged.
function judge(key, path,   kind, said, nothing, list, n, i, entry) {
  said = kind = takes_of(path ".takes")
  if (kind == "") return
  list = KIND[1, path ".is"] == "list"
  nothing = list || (KIND[1, path ".is"] != "" && VALUE[1, path ".is"] == "")
  if (KIND[1, path ".takes"] != "list") {
    nothing = sub(/ or nothing$/, "", kind) || nothing
    if (kind !~ /^(true or false|number|port|fields|entries)$/)
      stop("says that " key " takes \"" kind "\". There are true or false, number, port, fields, entries, and a list of words")
    if (kind == "fields" || kind == "entries") return
    said = kind == "number" ? "a whole number" : kind == "port" ? "a port from 1 to 65535" : kind
  }
  if (nothing && !list) said = said ", or nothing,"
  if (!(key in VALUES)) return
  if (GIVEN[key] == "" && nothing) return
  n = split(GIVEN[key], entry, "\n")
  if (n > 1 && !list) stop("takes one value as " key ", and a list stands there")
  if (n == 0) entry[n = 1] = ""
  for (i = 1; i <= n; i++) if (!fits(path ".takes", kind, entry[i])) {
    if (VALUE[1, path ".secret"] == "true") stop("takes " said " as " key ", and something else stands there")
    stop("takes " said " as " key ", and \"" entry[i] "\" stands there")
  }
}

# --- a setting written with { } ---------------------------------------------------------------------------------------

# Makes of it the entries <name>=<value in JSON> that a list would have: with "entries" one for each name, with "fields" one for
# each field however deep it lies, a.b=<value in JSON>. The scripts know no other form.
function take_apart(key, kind,   file, i, j, n, at, p, name, whole, done) {
  if (kind != "fields" && kind != "entries") stop("takes a text, a number or a list as " key)
  file = ++files
  SEP = "\035"
  if (!read_json(OBJECT[key], file)) stop("has { } as " key " that is no JSON")
  if (file in DOTTED) bad_name(key)
  # Within "entries" { } behind a name gives it nothing, so a bare { } would read as the same for all.
  if (kind == "entries" && PATHS[file] < 2) stop("has an empty { } as " key ", which could mean nobody or no limit. Write [] for none of it, or a name with what it gets")
  for (i = 2; i <= PATHS[file]; i++) {
    at = PATH_AT[file, i]
    if (whole != "" && index(at, whole SEP) == 1) continue
    n = split(at, p, SEP)
    name = ""
    if (!n) bad_name(key)
    for (j = 1; j <= n; j++) {
      if (p[j] == "" || p[j] ~ /[="\\\001-\037\177]/) bad_name(key)
      name = name (j > 1 ? "." : "") (kind == "fields" && index(p[j], ".") ? "\"" p[j] "\"" : p[j])
    }
    # An object with nothing in it is a value of its own.
    if (kind == "fields" && KIND[file, at] == "object" && i < PATHS[file] && index(PATH_AT[file, i + 1], at SEP) == 1) continue
    whole = at
    done = name "=" substr(OBJECT[key], FROM[file, at], UPTO[file, at] - FROM[file, at])
    if (is_secret(done)) stop("has " name " in " key ", which looks like a password or a key, and none belongs into this repository. Take it out. Whoever could read the repository has it, so the person should also make a new one")
    GIVEN[key] = GIVEN[key] (VALUES[key]++ ? "\n" : "") done
  }
}

function bad_name(key) {
  stop("has a name in " key " that is empty, or holds a =, a \", a \\ or a control character")
}

# What loading-dock looks for in the files before anything else, for a name and a value that stand on two lines there, or
# deeper than its look goes.
function is_secret(entry,   word) {
  entry = tolower(entry)
  word = "(password|passwd|passphrase|secret|token|([_.\"-]|api|access|private)key|credentials?|authorization)"
  return entry ~ ("^[a-z0-9_.\"-]*" word "\"?([.][a-z0-9_.\"-]*)?=(\"[^\"]|[[{]|[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9])") ||
    entry ~ /"[a-z0-9_-]*(password|passwd|passphrase|secret|token|api[_-]?key)": ("[^"]|[0-9])/ ||
    entry ~ /"name": "([^"]*[_-])?(password|passwd|passphrase|secret|token|key|credentials?|authorization)"/ ||
    entry ~ /"sensitive": true/
}

BEGIN {
  n = split(file, parts, "/")
  name = parts[n - 1]
  text = ""
  while ((getline line < file) > 0) text = text line "\n"
  files = 1
  if (!read_json(text, 1)) stop("has a plugin.json that is no JSON")
  if (VALUE[1, "plugin"] != "1") stop("has a plugin.json of another form than 1")

  while ((getline line < given) > 0) {
    at = index(line, "\t")
    if (substr(line, 1, at - 1) == "key") {
      key = substr(line, at + 1)
      KEY[++keys] = key
      VALUES[key] = 0
    }
    else if (substr(line, 1, at - 1) == "object") OBJECT[key] = substr(line, at + 1)
    else GIVEN[key] = GIVEN[key] (VALUES[key]++ ? "\n" : "") substr(line, at + 1)
  }

  # Those that no plugin.json names are texts or lists.
  for (i = split("data agents " free, parts, " "); i > 0; i--) if (parts[i] in OBJECT) take_apart(parts[i], "")
  printf "" > (out "/settings")
  printf "" > (out "/about")
  if (GIVEN["data"] !~ /^(\/.*|~\/.*)?$/) stop("wants as data a path that begins with / or ~/")
  write_setting("data", GIVEN["data"])
  # Not written when nobody gave it: then an empty list, which is nobody, stays apart, and settings from before stay the same.
  if ("agents" in VALUES) {
    n = split(GIVEN["agents"], parts, "\n")
    reached = ""
    for (i = 1; i <= n; i++) {
      if (index(" claude-code codex copilot antigravity grok ", " " parts[i] " ") == 0 || parts[i] ~ / /)
        stop("knows no agent program \"" parts[i] "\" in agents. There are claude-code, codex, copilot, antigravity and grok")
      reached = reached (i > 1 ? " " : "") parts[i]
    }
    write_setting("agents", reached)
  }
  for (i = split("data agents " free, parts, " "); i > 0; i--) KNOWN[parts[i]] = 1
  for (i = 1; i <= PATHS[1]; i++) {
    n = split(PATH_AT[1, i], parts, ".")
    if (parts[1] != "settings" || n != 2) continue
    key = parts[2]
    path = "settings." key
    if (key == "data" || key == "agents") stop("has a setting " key ", which every plugin has already")
    # The one name with small letters in front by which a helper tells a script something.
    if (key == "own_at") stop("has a setting own_at, which the helpers use themselves. Give it another name")
    if (key !~ /^[a-z][a-z_]*$/) stop("has a setting \"" key "\". A name has small letters and _")
    KNOWN[key] = 1
    if (key in OBJECT) take_apart(key, VALUE[1, path ".takes"])
    judge(key, path)
    if (key in VALUES && VALUES[key] && KIND[1, path ".is"] == "list" && GIVEN[key] ~ /^[ ]*$/) stop("takes a list as " key ", and an empty text stands there. An empty list is []")
    if (key in VALUES) value = GIVEN[key]
    else if (KIND[1, path ".is"] == "list") {
      value = ""
      for (j = 1; j <= COUNT[1, path ".is"]; j++) value = value (j > 1 ? "\n" : "") VALUE[1, path ".is." j]
    }
    else if (KIND[1, path ".is"] != "") value = VALUE[1, path ".is"]
    else stop("wants the setting " key ": " VALUE[1, path ".say"])
    write_setting(key, value)
    # Where nothing is not what stands there by itself, somebody wrote it, and it may open to all.
    if (value == "" && VALUE[1, path ".opens"] == "true" && !(KIND[1, path ".is"] == "list" ? !COUNT[1, path ".is"] : KIND[1, path ".is"] != "" && VALUE[1, path ".is"] == ""))
      print "opens_empty\t" key > (out "/about")
    # Its own default is the word "false": off, unless somebody turns it on.
    if (value == "false" && KIND[1, path ".is"] != "list" && VALUE[1, path ".is"] == "false" && VALUE[1, path ".opens"] == "true") print "opens_not\t" key > (out "/about")
    if (VALUE[1, path ".secret"] == "true") print "secret\t" key > (out "/about")
    if (VALUE[1, path ".opens"] == "true") print "opens_by\t" key > (out "/about")
    means = VALUE[1, path ".means." value]
    if (means != "") print "means\t" means > (out "/about")
  }
  for (i = 1; i <= keys; i++) {
    if (!(KEY[i] in KNOWN)) stop("knows no setting " KEY[i])
  }

  for (i = split("what opens costs", parts, " "); i > 0; i--) {
    if (VALUE[1, parts[i]] != "") print parts[i] "\t" VALUE[1, parts[i]] > (out "/about")
  }
  if (VALUE[1, "changes_system"] != "") print "system\t" VALUE[1, "changes_system"] > (out "/about")
  if (VALUE[1, "looks"] == "true") print "looks\ttrue" > (out "/about")
  if (VALUE[1, "beside_card"] == "true") print "beside\ttrue" > (out "/about")
  if (VALUE[1, "joins_network"] == "true") print "joins\ttrue" > (out "/about")
  for (i = 1; i <= COUNT[1, "needs"]; i++) print "needs\t" VALUE[1, "needs." i] > (out "/about")
}
