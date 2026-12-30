# Puts together what one computer gets: its card over its sets, plugin by plugin, those that another one needs first.
# Runs behind json.awk with these variables:
#   root     the folder in which the card lies: the repository, or the folder of one client in it
#   own      the repository, for a plugin that says "from": "own"
#   public   the folder of Loading Dock
#   card     the card
#   out      an empty folder. Written there: order, sources (name, where from, version) and given/<name>, one for each plugin.
# Prints "read" lines, the places in the repository that it asks for something, whether or not it is there. Then "system", "ssh",
# "always_on", "terminal", "area", "named" and "off" lines, or one line that begins with "stop". "named"
# is a plugin that the card itself names under "plugins", "off" one that is set to false.

function stop(why) {
  print "stop\t" why
  exit 1
}

function text_of(path,   line, text) {
  text = ""
  while ((getline line < path) > 0) text = text line "\n"
  close(path)
  return text
}

function is_there(path,   line, answer) {
  answer = (getline line < path) >= 0
  close(path)
  return answer
}

function load(path) {
  if (!(path in FILE)) {
    FILE[path] = ++files
    TEXT[files] = text_of(path)
    if (!read_json(TEXT[files], files)) stop(path " is no JSON. Look for a comma or a quote that is missing")
  }
  return FILE[path]
}

# A misspelt field would count as one that is not there, and "set" for "sets" would take everything off.
function fields(path, known,   file, i, parts, n, field) {
  file = load(path)
  no_dots(file, path)
  for (i = 1; i <= PATHS[file]; i++) {
    n = split(PATH_AT[file, i], parts, SEP)
    field = parts[1]
    if (field == "reach" && n > 1) field = "reach." parts[2]
    if (field != "" && index(" " known " ", " " field " ") == 0) stop(path ": nobody knows the field \"" field "\". There are " known)
  }
  return file
}

# A key that is passed over may be the one that keeps somebody out. Only inside of a setting written with { } a name may hold a dot.
function no_dots(file, path,   i, j, n, parts) {
  if (file in DOTTED) stop(path ": a key there holds a control character")
  for (i = 1; i <= PATHS[file]; i++) {
    n = split(PATH_AT[file, i], parts, SEP)
    if (n > 3 && in_object(file, parts)) n = 3
    for (j = 1; j <= n; j++)
      if (index(parts[j], ".")) stop(path ": a key there holds a dot: " in_words(PATH_AT[file, i]) ". Write each name by itself, one in the other")
  }
}

function in_object(file, parts) {
  return parts[1] == "plugins" && KIND[file, at_setting(parts[2], parts[3])] == "object"
}

function at_setting(name, key) {
  return "plugins" SEP name SEP key
}

function in_words(at) {
  gsub(SEP, ".", at)
  return at
}

# The { } of a setting on one line, always with the same spaces, however the card is laid out.
function one_line(text,   i, sign, inside, line) {
  for (i = 1; i <= length(text); i++) {
    sign = substr(text, i, 1)
    if (inside) {
      if (sign == "\\") sign = sign substr(text, ++i, 1)
      else if (sign == "\"") inside = 0
    }
    else if (sign ~ /[ \t\r\n]/) continue
    else if (sign == "\"") inside = 1
    else if (sign == "," || sign == ":") sign = sign " "
    line = line sign
  }
  return line
}

function set_file(name) {
  print "read\t" root "/Sets/" name ".json"
  if (is_there(root "/Sets/" name ".json")) return root "/Sets/" name ".json"
  if (is_there(public "/Sets/" name ".json")) return public "/Sets/" name ".json"
  stop("there is no set " name ", neither in " root "/Sets nor in the public list")
}

function folder_of(name, from,   folder) {
  if (from == "own") {
    folder = own "/Plugins/" name
    print "read\t" folder
    if (own == "" || !is_there(folder "/plugin.json")) stop("no plugin " name " lies in the person's own Plugins/")
    return folder
  }
  print "read\t" root "/Plugins/" name
  if (is_there(root "/Plugins/" name "/plugin.json")) return root "/Plugins/" name
  if (is_there(public "/Plugins/" name "/plugin.json")) return public "/Plugins/" name
  stop("there is no plugin " name ", neither in " root "/Plugins nor in the public list")
}

# Takes the plugins that a set or a card names. What comes later wins, setting by setting.
function take(file, path,   i, at, parts, n, name, key) {
  if (KIND[file, "plugins"] !~ /^(object)?$/) stop(path ": behind plugins belongs { } with the names of plugins")
  for (i = 1; i <= PATHS[file]; i++) {
    at = PATH_AT[file, i]
    n = split(at, parts, SEP)
    if ((file, at) in TWICE) stop(path ": " in_words(at) " stands there twice. Take one of them out")
    if (parts[1] != "plugins" || n < 2) continue
    name = parts[2]
    key = parts[3]
    if (n == 2) {
      if (name !~ /^[a-z][a-z0-9-]*$/) stop(path ": \"" name "\" is no name of a plugin. It has small letters, numbers and hyphens")
      if (VALUE[file, at] == "false") OFF[name] = 1
      else if (KIND[file, at] != "object") stop(path ": behind " name " belongs { } with its settings, or false")
      else {
        delete OFF[name]
        if (!(name in WANTED)) ORDER[++wanted] = name
        WANTED[name] = 1
      }
    }
    else if (n == 3) {
      if (key !~ /^[a-z][a-z_]*$/) stop(path ": " name " knows no setting \"" key "\"")
      if (key == "from" && KIND[file, at] ~ /^(object|list)$/) stop(path ": " name " takes one text as from")
      if (!((name, key) in GIVEN)) KEYS[name, ++KEYS_OF[name]] = key
      GIVEN[name, key] = file SUBSEP at
    }
    else if (in_object(file, parts)) continue
    # What lies deeper stands in an entry of a list, and that one was refused before it.
    else if (KIND[file, at] ~ /^(object|list)$/)
      stop(name ": entry " parts[4] " of " key " stands in { } or [ ]. Each entry of that list has to be one text or number, in quotes when it holds { } itself")
    else if (VALUE[file, at] ~ /^[ ]*$/)
      stop(name ": entry " parts[4] " of " key " is empty. Write what it should say, or take it out. An empty list is []")
  }
}

function write_given(name,   i, j, key, where, file) {
  file = out "/given/" name
  printf "" > file
  for (i = 1; i <= KEYS_OF[name]; i++) {
    key = KEYS[name, i]
    split(GIVEN[name, key], where, SUBSEP)
    if (key == "from") continue
    print "key\t" key > file
    if (KIND[where[1], where[2]] == "object")
      write_value(name, key, one_line(substr(TEXT[where[1]], FROM[where[1], where[2]], UPTO[where[1], where[2]] - FROM[where[1], where[2]])), file, "object")
    else if (KIND[where[1], where[2]] == "list") {
      for (j = 1; j <= COUNT[where[1], where[2]]; j++) write_value(name, key, VALUE[where[1], where[2] SEP j], file)
    }
    else write_value(name, key, VALUE[where[1], where[2]], file)
  }
  close(file)
}

function write_value(name, key, value, file, word) {
  # One that moves the cursor could write over what "plan" shows for a yes. A bell does not, and its plugin judges it.
  if (value ~ /[\001-\006\010-\037\177]/) stop(name ": " key " has to stand on one line, without a tab or another control character")
  print (word == "" ? "value" : word) "\t" value > file
}

function given(name, key,   where) {
  if (!((name, key) in GIVEN)) return ""
  split(GIVEN[name, key], where, SUBSEP)
  return VALUE[where[1], where[2]]
}

function is_agent_program(name,   from) {
  from = given(name, "from")
  if (from != "" && from != "own") return 0
  return VALUE[load(folder_of(name, from) "/plugin.json"), "agent_program"] == "true"
}

function put(name, asked_by,   from, version, file, i) {
  if (name in PUT) return
  if (name in OFF) stop(asked_by " needs " name ", which is set to false")
  if (name in OPEN) stop(name " needs itself")
  OPEN[name] = 1
  from = given(name, "from")
  version = given(name, "version")
  if (from != "" && from != "own") {
    if (version == "") stop(name " comes from " from ". Name a commit of it as version")
    print name "\taddress\t" from "\t" version > (out "/sources")
  }
  else {
    from = folder_of(name, from) (from == "own" && own != root ? "\tcrosses" : "")
    split(from, parts_of_from, "\t")
    file = load(parts_of_from[1] "/plugin.json")
    for (i = 1; i <= COUNT[file, "needs"]; i++) put(VALUE[file, "needs" SEP i], name)
    print name "\tfolder\t" from > (out "/sources")
  }
  write_given(name)
  print name > (out "/order")
  PUT[name] = 1
}

BEGIN {
  SEP = "\035"
  file = fields(card, "computer name system always_on reach reach.ssh works_for sets plugins terminal")
  if (KIND[file, "sets"] != "list" && KIND[file, "sets"] != "") stop(card ": sets has to be a list")
  for (i = 1; i <= COUNT[file, "sets"]; i++) {
    path = set_file(VALUE[file, "sets" SEP i])
    take(fields(path, "plugins"), path)
  }
  take(file, card)
  printf "" > (out "/order")
  printf "" > (out "/sources")
  # The others give them their agent plugins and skills, so they have to be there by then.
  for (i = 1; i <= wanted; i++) if (!(ORDER[i] in OFF) && is_agent_program(ORDER[i])) put(ORDER[i], card)
  for (i = 1; i <= wanted; i++) if (!(ORDER[i] in OFF)) put(ORDER[i], card)

  for (i = 1; i <= PATHS[file]; i++) {
    if (split(PATH_AT[file, i], parts, SEP) == 2 && parts[1] == "plugins" && KIND[file, PATH_AT[file, i]] == "object") print "named\t" parts[2]
  }
  for (name in OFF) print "off\t" name

  system_name = VALUE[file, "system"]
  if (system_name != "linux" && system_name != "macos") stop(card ": system has to be linux or macos")
  if (VALUE[file, "terminal"] !~ /^(true|false)?$/) stop(card ": terminal has to be true or false")
  print "system\t" system_name
  print "terminal\t" VALUE[file, "terminal"]
  print "ssh\t" VALUE[file, "reach" SEP "ssh"]
  print "always_on\t" VALUE[file, "always_on"]
  for (i = 1; i <= COUNT[file, "works_for"]; i++) {
    print "area\t" VALUE[file, "works_for" SEP i]
    print "read\t" root "/Areas/" VALUE[file, "works_for" SEP i] ".json"
  }
}
