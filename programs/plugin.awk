# Reads the plugin.json of one plugin, and holds against it the settings that the sets and the card give.
# Runs behind json.awk with these variables:
#   file     the plugin.json
#   given    what the sets and the card give, as part.awk wrote it
#   free     names of settings that need not stand in the plugin.json
#   out      a folder. Written there: settings, for the shell, and about (what, opens, system, costs, means, needs, looks, secret,
#            opens_by, opens_empty, opens_not).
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

BEGIN {
  n = split(file, parts, "/")
  name = parts[n - 1]
  text = ""
  while ((getline line < file) > 0) text = text line "\n"
  if (!read_json(text, 1)) stop("has a plugin.json that is no JSON")
  if (VALUE[1, "plugin"] != "1") stop("has a plugin.json of another form than 1")

  while ((getline line < given) > 0) {
    at = index(line, "\t")
    if (substr(line, 1, at - 1) == "key") {
      key = substr(line, at + 1)
      KEY[++keys] = key
      VALUES[key] = 0
    }
    else GIVEN[key] = GIVEN[key] (VALUES[key]++ ? "\n" : "") substr(line, at + 1)
  }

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
  for (i = 1; i <= COUNT[1, "needs"]; i++) print "needs\t" VALUE[1, "needs." i] > (out "/about")
}
