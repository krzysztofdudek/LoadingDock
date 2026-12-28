# Reads and changes single fields of one JSON file and leaves every other byte as it was. Runs behind json.awk.
#   op      get, set, del or plain
# and in the environment, where awk does not read a \ anew:
#   _FILE      the file
#   _KEY       the field, names with a . between
#   _VALUE     the new value, as it stands in JSON
#   _ENDS      "yes" when the file ends with a new line
#   _PARENTS   a file that says how many objects around the field were made for it
# Ends with 2 when the file is no JSON object, or something on the way to the field is none.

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

function parse(   i) {
  for (i in KIND) delete KIND[i]
  PATHS[1] = 0
  if (!read_json(TEXT, 1) || KIND[1, ""] != "object") exit 2
}

# How many names of the field are there. AT_PATH becomes the last of them.
function reach(   path, deep, further) {
  for (deep = 0; deep < NAMES; deep++) {
    further = deep ? path SEP NAME[deep + 1] : NAME[1]
    if (!((1, further) in KIND)) break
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
  if (deep == NAMES) return ENVIRON["_VALUE"]
  if (!wide) return "{\"" NAME[deep + 1] "\": " nested(deep + 1, indent, wide) "}"
  return "{\n" indent "  \"" NAME[deep + 1] "\": " nested(deep + 1, indent "  ", wide) "\n" indent "}"
}

function set_field(   deep, n, indent, outer, wide, member, from, to) {
  deep = reach()
  if (deep == NAMES) {
    TEXT = substr(TEXT, 1, FROM[1, AT_PATH] - 1) ENVIRON["_VALUE"] substr(TEXT, UPTO[1, AT_PATH])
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
  if (NAMES - 1 - deep > 0) print NAMES - 1 - deep > ENVIRON["_PARENTS"]
}

# Takes the member at a path out, with its comma.
function cut_out(path, outer,   n, i) {
  n = children(outer)
  for (i = 1; i <= n && CHILD[i] != path; i++) {}
  if (n == 1) TEXT = substr(TEXT, 1, FROM[1, outer]) substr(TEXT, UPTO[1, outer] - 1)
  else if (i == 1) TEXT = substr(TEXT, 1, KEYAT[1, path] - 1) substr(TEXT, KEYAT[1, CHILD[2]])
  else TEXT = substr(TEXT, 1, UPTO[1, CHILD[i - 1]] - 1) substr(TEXT, UPTO[1, path])
}

function outer_of(path,   at) {
  for (at = length(path); at > 0; at--) if (substr(path, at, 1) == SEP) return substr(path, 1, at - 1)
  return ""
}

function delete_field(   path, outer, parents, line) {
  if (reach() != NAMES) return
  if ((getline line < ENVIRON["_PARENTS"]) > 0) parents = line + 0
  path = AT_PATH
  while (1) {
    outer = outer_of(path)
    cut_out(path, outer)
    parse()
    if (parents-- < 1 || outer == "" || children(outer)) return
    path = outer
  }
}

BEGIN {
  if (op == "plain") {
    print plain(ENVIRON["_VALUE"])
    exit
  }
  SEP = "\034"
  file = ENVIRON["_FILE"]
  while ((getline line < file) > 0) TEXT = TEXT (lines++ ? "\n" : "") line
  if (TEXT ~ /^[ \t\r\n]*$/) TEXT = "{}"
  NAMES = split(ENVIRON["_KEY"], NAME, ".")
  parse()
  if (op == "get") {
    if (reach() == NAMES) print substr(TEXT, FROM[1, AT_PATH], UPTO[1, AT_PATH] - FROM[1, AT_PATH])
    exit
  }
  if (op == "set") set_field()
  else delete_field()
  printf "%s%s", TEXT, (ENVIRON["_ENDS"] == "yes" ? "\n" : "")
}
