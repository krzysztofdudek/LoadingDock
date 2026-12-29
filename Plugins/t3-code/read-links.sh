# What T3 says of its links, for the plugin and for link.sh.

# links_of <json.awk> <file of t3 environment list --json> <Computer=address, one on each line> <this computer> <days>
# A line for each: missing, expired, ends (in fewer days than that), unreachable or good; the name, the address, the day on
# which it ends, the id of that T3, and what the link may do there. Or the one word unread.
links_of() {
  _FILE=$2 _LINKS=$3 _HERE=$4 _DAYS=$5 _TODAY=$(date -u +%Y-%m-%d) LC_ALL=C awk "$(cat "$1")"'
function day(date,   p) {
  split(date, p, "-")
  if (p[2] < 3) { p[1]--; p[2] += 12 }
  return 365 * p[1] + int(p[1] / 4) - int(p[1] / 100) + int(p[1] / 400) + int((153 * p[2] - 457) / 5) + p[3]
}
function bare(url) { sub(/\/+$/, "", url); return url }
function told(what) { return what == "" ? "-" : what }
BEGIN {
  while ((getline line < ENVIRON["_FILE"]) > 0) text = text line "\n"
  if (!read_json(text, 1) || KIND[1, ""] != "list") { print "unread"; exit }
  wanted = split(ENVIRON["_LINKS"], want, "\n")
  for (w = 1; w <= wanted; w++) {
    at = index(want[w], "=")
    if (!at) continue
    name = substr(want[w], 1, at - 1)
    url = bare(substr(want[w], at + 1))
    if (name == ENVIRON["_HERE"]) continue
    found = 0
    ends = ""
    for (i = 1; i <= COUNT[1, ""]; i++) {
      here = VALUE[1, "." i ".label"] == name
      for (u = 1; u <= COUNT[1, "." i ".urls"]; u++) if (bare(VALUE[1, "." i ".urls." u]) == url) here = 1
      if (!here) continue
      date = substr(VALUE[1, "." i ".expiresAt"], 1, 10)
      if (!found || date > ends) { found = i; ends = date; status = VALUE[1, "." i ".status"] }
    }
    if (!found) state = "missing"
    else if (status == "expired") state = "expired"
    else if (day(ends) - day(ENVIRON["_TODAY"]) < ENVIRON["_DAYS"]) state = "ends"
    else if (status != "reachable") state = "unreachable"
    else state = "good"
    print state "\t" name "\t" url "\t" told(ends) "\t" told(VALUE[1, "." found ".environmentId"]) "\t" told(VALUE[1, "." found ".access"])
  }
}'
}
