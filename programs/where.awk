# Prints where an agent program has an agent plugin: the folder that it reads, the marketplace, and why it cannot be taken
# over as it is, or nothing, the folder that the marketplace leads to, or nothing, and "known" when its files name that
# marketplace, a line each. When it has the plugin and nobody can tell where its files lie, the first line is "-" and a sixth is
# "unread". Prints nothing when it has none, and ends with 1 when its files do not tell.
# When it has none, but something else of the same marketplace, or knows the marketplace from elsewhere, the first line is empty.
# In Claude Code a plugin of a single project counts as something else too: one marketplace of a name serves every scope.
# Runs behind json.awk. In the environment: _PROGRAM, _HOME, _NAME, _MARKET, the marketplace that would bring it, _LEADS, its
# folder, and _OURS, what Loading Dock itself gave the program out of that marketplace, a name a line.
# For codex the folder holds one more for each version.
# With _ASKED=state it prints only whether the one of _MARKET is on or off, and the folder, or nothing when it has none.

BEGIN {
  # Names of plugins and marketplaces may hold a dot.
  SEP = "\n"
  HOME = ENVIRON["_HOME"]
  if (ENVIRON["_PROGRAM"] == "claude") claude()
  if (ENVIRON["_PROGRAM"] == "copilot") copilot()
  if (ENVIRON["_PROGRAM"] == "codex") codex()
  if (ENVIRON["_ASKED"] == "state") {
    if (Untold) exit 1
    asked = ENVIRON["_NAME"] "@" ENVIRON["_MARKET"]
    # Copilot reads a marketplace in a folder of this computer where it lies, whatever an older one has copied.
    at = "extraKnownMarketplaces" SEP ENVIRON["_MARKET"] SEP "source" SEP
    if (ENVIRON["_PROGRAM"] == "copilot" && VALUE[1, at "source"] == "directory") Folder[asked] = in_market(VALUE[1, at "path"], ENVIRON["_NAME"])
    if (asked in On) print (On[asked] ? "on" : "off") "\n" Folder[asked]
    exit 0
  }
  choose()
  why = beside()
  if (Best != "") {
    if (why == "" && !On[Best]) why = "it is switched off"
    else if (why == "" && From != ENVIRON["_MARKET"] && elsewhere(ENVIRON["_MARKET"])) why = "it has the marketplace " ENVIRON["_MARKET"] " from elsewhere too"
    else if (why == "" && Folder[Best] == "") why = unread = "its files are not where its marketplace says"
    print (Folder[Best] == "" ? "-" : Folder[Best]) "\n" From "\n" why "\n" Leads[From] "\n" ((From in Known) ? "known" : "") (unread == "" ? "" : "\nunread")
    exit 0
  }
  if (why != "" || elsewhere(ENVIRON["_MARKET"])) {
    print "\n" ENVIRON["_MARKET"] "\n" why "\n" Leads[ENVIRON["_MARKET"]] "\n" ((ENVIRON["_MARKET"] in Known) ? "known" : "")
    exit 0
  }
  exit (Untold + 0)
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

# A program lets go of a marketplace only with all that came from it, also with what is switched off or stands in one project.
function beside(   key, name, n, i, ours) {
  n = split(ENVIRON["_OURS"], ours, "\n")
  for (key in Brought) {
    parted(key)
    if (From != ENVIRON["_MARKET"]) continue
    for (i = 1; i <= n && ours[i] != Named; i++) {}
    if (i > n && (name == "" || Named < name)) name = Named
  }
  parted(Best)
  if (name == "" && Projects != "") return "it is installed for single projects too, " Projects ". Claude Code has one marketplace of a name for all of them, so they would read ours, and lose it when ours goes"
  return name == "" ? "" : "its marketplace has brought " name " too, which would go with it"
}

# Whether the program knows a marketplace of that name that is not our folder.
function elsewhere(market) { return market != "" && (market in Leads) && (Leads[market] == "" || Leads[market] != ENVIRON["_LEADS"]) }

# The marketplaces that the file number n names under a path, with their folder when they are one.
function markets(n, path,   i, part, deep) {
  deep = split(path, part, SEP) + 1
  if (path == "") deep = 1
  for (i = 1; i <= PATHS[n]; i++) {
    if (split(PATH_AT[n, i], part, SEP) != deep || KIND[n, PATH_AT[n, i]] != "object") continue
    if (path != "" && index(PATH_AT[n, i], path SEP) != 1) continue
    Known[part[deep]]
    Leads[part[deep]] = VALUE[n, PATH_AT[n, i] SEP "source" SEP "source"] == "directory" ? VALUE[n, PATH_AT[n, i] SEP "source" SEP "path"] : ""
  }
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
  if (load(HOME "/.claude/plugins/known_marketplaces.json", 2)) markets(2, "")
  if (!load(HOME "/.claude/plugins/installed_plugins.json", 1)) return
  load(HOME "/.claude/settings.json", 3)
  for (n = 1; n <= PATHS[1]; n++) {
    at = PATH_AT[1, n]
    if (split(at, part, SEP) != 2 || part[1] != "plugins") continue
    key = part[2]
    parted(key)
    if (KIND[1, at] != "list" && Named == ENVIRON["_NAME"]) Untold = 1
    if (Named != ENVIRON["_NAME"]) Brought[key]
    for (i = 1; i <= COUNT[1, at]; i++) {
      if (VALUE[1, at SEP i SEP "scope"] != "user") {
        if (Named != ENVIRON["_NAME"]) Brought[key]
        else if (From == ENVIRON["_MARKET"]) Projects = Projects (Projects == "" ? "" : ", ") VALUE[1, at SEP i SEP "projectPath"] " (" VALUE[1, at SEP i SEP "scope"] ")"
        continue
      }
      On[key] = VALUE[3, "enabledPlugins" SEP key] != "false"
      Folder[key] = VALUE[1, at SEP i SEP "installPath"]
      if (Named == ENVIRON["_NAME"] && VALUE[2, From SEP "source" SEP "source"] == "directory")
        Folder[key] = in_market(VALUE[2, From SEP "source" SEP "path"], Named)
    }
  }
}

function copilot(   n, i, at, key, part) {
  if (load(HOME "/.copilot/settings.json", 1)) markets(1, "extraKnownMarketplaces")
  load(HOME "/.copilot/config.json", 2)
  for (i = 1; i <= COUNT[2, "installedPlugins"]; i++) {
    at = "installedPlugins" SEP i SEP
    key = VALUE[2, at "name"] "@" VALUE[2, at "marketplace"]
    On[key] = VALUE[2, at "enabled"] != "false"
    Folder[key] = VALUE[2, at "cache_path"]
    if (VALUE[2, at "name"] != ENVIRON["_NAME"]) Brought[key]
  }
  for (n = 1; n <= PATHS[1]; n++) {
    if (split(PATH_AT[1, n], part, SEP) != 2 || part[1] != "enabledPlugins") continue
    key = part[2]
    parted(key)
    On[key] = VALUE[1, PATH_AT[1, n]] == "true"
    # One that was taken out stays there as false, also after its marketplace has gone.
    if (Named != ENVIRON["_NAME"] && (On[key] || (From in Leads))) Brought[key]
    at = "extraKnownMarketplaces" SEP From SEP "source" SEP
    if (Named == ENVIRON["_NAME"] && VALUE[1, at "source"] == "directory") Folder[key] = in_market(VALUE[1, at "path"], Named)
  }
}

function codex(   line, key, market) {
  while ((getline line < (HOME "/.codex/config.toml")) > 0) {
    if (line ~ /^[ \t]*\[/) {
      key = market = ""
      if (line ~ /^[ \t]*\[marketplaces\./) {
        market = line
        gsub(/^[ \t]*\[marketplaces\.["']?|["']?\].*$/, "", market)
        Known[market]
        Leads[market] = ""
      }
      if (line !~ /^[ \t]*\[plugins\.["'][^"']+["']\]/) continue
      key = line
      gsub(/^[^"']*["']|["'].*$/, "", key)
      parted(key)
      On[key] = 1
      if (Named != ENVIRON["_NAME"]) Brought[key]
      Folder[key] = HOME "/.codex/plugins/cache/" From "/" Named
    }
    else if (market != "" && line ~ /^[ \t]*source[ \t]*=[ \t]*["']\//) {
      sub(/^[^"']*["']/, "", line)
      sub(/["'][ \t]*$/, "", line)
      Leads[market] = line
    }
    else if (key != "" && line ~ /^[ \t]*enabled[ \t]*=[ \t]*false/) On[key] = 0
  }
}
