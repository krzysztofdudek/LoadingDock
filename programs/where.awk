# Prints where an agent program has an agent plugin: the folder that it reads, the marketplace, and why it cannot be taken
# over as it is, or nothing, a line each. Prints nothing when it has none, and ends with 1 when its files do not tell.
# Runs behind json.awk. In the environment: _PROGRAM, _HOME, _NAME, and _MARKET, the marketplace that would bring it.
# For codex the folder holds one more for each version.

BEGIN {
  # Names of plugins and marketplaces may hold a dot.
  SEP = "\n"
  HOME = ENVIRON["_HOME"]
  if (ENVIRON["_PROGRAM"] == "claude") claude()
  if (ENVIRON["_PROGRAM"] == "copilot") copilot()
  if (ENVIRON["_PROGRAM"] == "codex") codex()
  choose()
  if (Best != "" && Folder[Best] != "") {
    print Folder[Best] "\n" From "\n" (On[Best] ? beside() : "it is switched off")
    exit 0
  }
  exit (Best != "" || Untold)
}

# Gives 1 when the file is there and is JSON. Copilot begins its own with lines of remarks.
function load(path, file,   text, line, some) {
  while ((getline line < path) > 0) {
    some = 1
    if (line !~ /^[ \t]*\/\//) text = text line "\n"
  }
  close(path)
  if (!some) return 0
  if (read_json(text, file)) return 1
  Untold = 1
  return 0
}

# Sets Named and From for "name@market".
function parted(key,   at) {
  at = index(key, "@")
  Named = substr(key, 1, at - 1)
  From = substr(key, at + 1)
}

# The one of the marketplace that is asked for counts before any other, and one that is switched off only there.
function choose(   key) {
  for (key in On) {
    parted(key)
    if (!On[key] && Folder[key] == "") continue
    if (Named == ENVIRON["_NAME"] && (From == ENVIRON["_MARKET"] || (On[key] && Best == ""))) Best = key
  }
  parted(Best)
}

# A program lets go of a marketplace only with all that came from it.
function beside(   key, market, name) {
  market = From
  for (key in On) {
    parted(key)
    if (On[key] && From == market && Named != ENVIRON["_NAME"]) name = Named
  }
  parted(Best)
  return name == "" ? "" : "its marketplace has brought " name " too, which would go with it"
}

# A marketplace that is a folder of this computer is read where it lies.
function in_market(folder, name,   i, at) {
  if (!load(folder "/.claude-plugin/marketplace.json", 9)) return ""
  for (i = 1; i <= COUNT[9, "plugins"]; i++) {
    at = "plugins" SEP i SEP
    if (VALUE[9, at "name"] == name && KIND[9, at "source"] == "text") return folder "/" VALUE[9, at "source"]
  }
  return ""
}

function claude(   n, i, at, key, part) {
  if (!load(HOME "/.claude/plugins/installed_plugins.json", 1)) return
  load(HOME "/.claude/plugins/known_marketplaces.json", 2)
  load(HOME "/.claude/settings.json", 3)
  for (n = 1; n <= PATHS[1]; n++) {
    at = PATH_AT[1, n]
    if (split(at, part, SEP) != 2 || part[1] != "plugins") continue
    key = part[2]
    parted(key)
    if (KIND[1, at] != "list" && Named == ENVIRON["_NAME"]) Untold = 1
    for (i = 1; i <= COUNT[1, at]; i++) {
      if (VALUE[1, at SEP i SEP "scope"] != "user") continue
      On[key] = VALUE[3, "enabledPlugins" SEP key] != "false"
      Folder[key] = VALUE[1, at SEP i SEP "installPath"]
      if (Named == ENVIRON["_NAME"] && VALUE[2, From SEP "source" SEP "source"] == "directory")
        Folder[key] = in_market(VALUE[2, From SEP "source" SEP "path"], Named)
    }
  }
}

function copilot(   n, i, at, key, part) {
  load(HOME "/.copilot/settings.json", 1)
  load(HOME "/.copilot/config.json", 2)
  for (i = 1; i <= COUNT[2, "installedPlugins"]; i++) {
    at = "installedPlugins" SEP i SEP
    key = VALUE[2, at "name"] "@" VALUE[2, at "marketplace"]
    On[key] = VALUE[2, at "enabled"] != "false"
    Folder[key] = VALUE[2, at "cache_path"]
  }
  for (n = 1; n <= PATHS[1]; n++) {
    if (split(PATH_AT[1, n], part, SEP) != 2 || part[1] != "enabledPlugins") continue
    key = part[2]
    parted(key)
    On[key] = VALUE[1, PATH_AT[1, n]] == "true"
    at = "extraKnownMarketplaces" SEP From SEP "source" SEP
    if (Named == ENVIRON["_NAME"] && VALUE[1, at "source"] == "directory") Folder[key] = in_market(VALUE[1, at "path"], Named)
  }
}

function codex(   line, key) {
  while ((getline line < (HOME "/.codex/config.toml")) > 0) {
    if (line ~ /^[ \t]*\[/) {
      key = ""
      if (line !~ /^[ \t]*\[plugins\.["'][^"']+["']\]/) continue
      key = line
      gsub(/^[^"']*["']|["'].*$/, "", key)
      parted(key)
      On[key] = 1
      Folder[key] = HOME "/.codex/plugins/cache/" From "/" Named
    }
    else if (key != "" && line ~ /^[ \t]*enabled[ \t]*=[ \t]*false/) On[key] = 0
  }
}
