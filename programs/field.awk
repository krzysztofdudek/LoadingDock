# Reads and changes single fields of one JSON file and leaves every other byte as it was. Runs behind json.awk.
#   op      get, set, del or plain; and for one entry of a list: has, append or drop
# and in the environment, where awk does not read a \ anew:
#   _FILE      the file
#   _KEY       the field, names with a . between. A name that holds a . itself stands in "", as in models."x-5.6".effort
#   _VALUE     the new value, as it stands in JSON
#   _ENDS      "yes" when the file ends with a new line
#   _PARENTS   a file that says how many objects around the field were made for it
# Ends with 2 when the file is no JSON object, or something on the way to the field is none, or stands there twice: a program
# may read the other one.

# A value on one line, so that the same value written in another way compares as equal.
function plain(value,   i, sign, inside, out) {
  for (i = 1; i <= length(value); i++) {
    sign = substr(value, i, 1)
    if (inside && sign == "\\") {
      out = out sign substr(value, ++i, 1)
      continue
    }
    if (sign == "\"") inside = !inside
    if (inside || sign !~ /[ \t\r\n]/) out = out sign
  }
  return out
}

function names_of(key,   n, ends) {
  while (key != "") {
    if (substr(key, 1, 1) == "\"" && (ends = index(substr(key, 2), "\""))) {
      NAME[++n] = substr(key, 2, ends - 1)
      key = substr(key, ends + 3)
      continue
    }
    ends = index(key, ".")
    if (!ends) ends = length(key) + 1
    NAME[++n] = substr(key, 1, ends - 1)
    key = substr(key, ends + 1)
  }
  return n
}

function parse(   i) {
  for (i in KIND) delete KIND[i]
  for (i in TWICE) delete TWICE[i]
  PATHS[1] = 0
  if (!read_json(TEXT, 1) || KIND[1, ""] != "object") exit 2
}

# How many names of the field are there. AT_PATH becomes the last of them.
function reach(   path, deep, further) {
  for (deep = 0; deep < NAMES; deep++) {
    further = deep ? path SEP NAME[deep + 1] : NAME[1]
    if (!((1, further) in KIND)) break
    if ((1, further) in TWICE) exit 2
    if (deep + 1 < NAMES && KIND[1, further] != "object") exit 2
    path = further
  }
  AT_PATH = path
  return deep
}

# The names directly inside of an object, in their order, into CHILD.
function children(path,   i, one, rest, n) {
  for (i = 1; i <= PATHS[1]; i++) {
    one = PATH_AT[1, i]
    if (one == "" || one == path) continue
    if (path != "" && index(one, path SEP) != 1) continue
    rest = path == "" ? one : substr(one, length(path) + 2)
    if (index(rest, SEP) == 0) CHILD[++n] = one
  }
  return n
}

# The white signs that begin the line in which a place lies.
function indent_at(at,   from, to) {
  for (from = at; from > 1 && substr(TEXT, from - 1, 1) != "\n"; from--) {}
  for (to = from; substr(TEXT, to, 1) ~ /[ \t]/; to++) {}
  return substr(TEXT, from, to - from)
}

function nested(deep, indent, wide) {
  if (deep == NAMES) return NEW
  if (!wide) return "{\"" NAME[deep + 1] "\": " nested(deep + 1, indent, wide) "}"
  return "{\n" indent "  \"" NAME[deep + 1] "\": " nested(deep + 1, indent "  ", wide) "\n" indent "}"
}

function set_field(   deep, n, indent, outer, wide, member, from, to) {
  deep = reach()
  if (deep == NAMES) {
    TEXT = substr(TEXT, 1, FROM[1, AT_PATH] - 1) NEW substr(TEXT, UPTO[1, AT_PATH])
    return
  }
  n = children(AT_PATH)
  from = FROM[1, AT_PATH]
  to = UPTO[1, AT_PATH]
  if (n) {
    indent = indent_at(KEYAT[1, CHILD[1]])
    wide = index(substr(TEXT, from, KEYAT[1, CHILD[1]] - from), "\n")
  }
  else {
    outer = indent_at(from)
    indent = outer "  "
    wide = AT_PATH == "" || index(TEXT, "\n")
  }
  member = "\"" NAME[deep + 1] "\": " nested(deep + 1, indent, wide)
  if (n) TEXT = substr(TEXT, 1, UPTO[1, CHILD[n]] - 1) (wide ? ",\n" indent : ", ") member substr(TEXT, UPTO[1, CHILD[n]])
  else TEXT = substr(TEXT, 1, from - 1) (wide ? "{\n" indent member "\n" outer "}" : "{" member "}") substr(TEXT, to)
  MADE = NAMES - 1 - deep
}

# Takes the member at a path out, with its comma. Beside a name that stands twice no place is sure, so it is said and nothing done.
function cut_out(path, outer,   n, i) {
  n = children(outer)
  for (i = 1; i <= n; i++) if ((1, CHILD[i]) in TWICE) {
    print "twice: " (outer == "" ? CHILD[i] : substr(CHILD[i], length(outer) + 2))
    exit 2
  }
  for (i = 1; i <= n && CHILD[i] != path; i++) {}
  if (n == 1) TEXT = substr(TEXT, 1, FROM[1, outer]) substr(TEXT, UPTO[1, outer] - 1)
  else if (i == 1) TEXT = substr(TEXT, 1, KEYAT[1, path] - 1) substr(TEXT, KEYAT[1, CHILD[2]])
  else TEXT = substr(TEXT, 1, UPTO[1, CHILD[i - 1]] - 1) substr(TEXT, UPTO[1, path])
}

function outer_of(path,   at) {
  for (at = length(path); at > 0; at--) if (substr(path, at, 1) == SEP) return substr(path, 1, at - 1)
  return ""
}

function delete_field() {
  if (reach() == NAMES) remove(AT_PATH, made())
}

# Where in the list under the field the value stands, or 0.
function place(   n, i) {
  if (reach() != NAMES) return 0
  if (KIND[1, AT_PATH] != "list") exit 2
  n = children(AT_PATH)
  for (i = 1; i <= n; i++) if (plain(substr(TEXT, FROM[1, CHILD[i]], UPTO[1, CHILD[i]] - FROM[1, CHILD[i]])) == plain(NEW)) return i
  return 0
}

function append_item(   deep, n, wide) {
  deep = reach()
  if (deep < NAMES) {
    NEW = "[" NEW "]"
    set_field()
    MADE = NAMES - deep
    return
  }
  if (KIND[1, AT_PATH] != "list") exit 2
  n = children(AT_PATH)
  if (!n) {
    TEXT = substr(TEXT, 1, FROM[1, AT_PATH] - 1) "[" NEW "]" substr(TEXT, UPTO[1, AT_PATH])
    return
  }
  wide = index(substr(TEXT, FROM[1, AT_PATH], FROM[1, CHILD[1]] - FROM[1, AT_PATH]), "\n")
  TEXT = substr(TEXT, 1, UPTO[1, CHILD[n]] - 1) (wide ? ",\n" indent_at(FROM[1, CHILD[1]]) : ", ") NEW substr(TEXT, UPTO[1, CHILD[n]])
}

# Takes a member out, and as many objects and lists around it as were made for it and are empty now.
function remove(path, parents,   outer) {
  while (1) {
    outer = outer_of(path)
    cut_out(path, outer)
    parse()
    if (parents-- < 1 || outer == "" || children(outer)) return
    path = outer
  }
}

function made(   line) {
  return (getline line < ENVIRON["_PARENTS"]) > 0 ? line + 0 : 0
}

function drop_item(   i, list, parents) {
  i = place()
  if (!i) return
  list = AT_PATH
  parents = made()
  cut_out(CHILD[i], list)
  parse()
  if (parents > 0 && !children(list)) remove(list, parents - 1)
}

BEGIN {
  NEW = ENVIRON["_VALUE"]
  if (op == "plain") {
    print plain(ENVIRON["_VALUE"])
    exit
  }
  SEP = "\034"
  file = ENVIRON["_FILE"]
  while ((getline line < file) > 0) TEXT = TEXT (lines++ ? "\n" : "") line
  if (TEXT ~ /^[ \t\r\n]*$/) TEXT = "{}"
  NAMES = names_of(ENVIRON["_KEY"])
  parse()
  if (op == "get") {
    if (reach() == NAMES) print substr(TEXT, FROM[1, AT_PATH], UPTO[1, AT_PATH] - FROM[1, AT_PATH])
    exit
  }
  if (op == "has") exit (place() ? 0 : 1)
  if (op == "set") set_field()
  else if (op == "append") append_item()
  else if (op == "drop") drop_item()
  else delete_field()
  if (MADE > 0) print MADE > ENVIRON["_PARENTS"]
  printf "%s%s", TEXT, (ENVIRON["_ENDS"] == "yes" ? "\n" : "")
}
