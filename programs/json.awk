# Reads one JSON file. Every value gets a path, such as "recognise.folders.1" for the first folder under recognise:
#   KIND[file, path]    object, list, text or word (a number, true, false, null)
#   VALUE[file, path]   what stands there, for a text or a word
#   COUNT[file, path]   how many things a list holds
#   PATHS[file]         how many paths there are, and PATH_AT[file, n] is each of them in its order
#   TWICE[file, path]   there when a name stands twice in one object. The last one counts, as with every program
#   DOTTED[file]        a path in which a name holds the sign between two names, so that it could be taken for another path
#   FROM, UPTO, KEYAT   where a value begins, where it has ended, and where its name begins
# A caller whose names may hold a . sets SEP to another sign.
# `file` is a number of the caller's own.
# Run it with LC_ALL=C: with the letters of the person the awk of a Mac stops at a piece of text that ends inside of a letter.

# Gives 1 when the text is JSON and nothing else.
function read_json(text, file) {
  if (SEP == "") SEP = "."
  JSON = text
  AT = 1
  WRONG = 0
  read_value(file, "", 0)
  pass_space()
  return !WRONG && AT > length(JSON)
}

function next_sign() {
  return substr(JSON, AT, 1)
}

function pass_space() {
  while (next_sign() ~ /[ \t\r\n]/) AT++
}

function note(file, path, kind) {
  KIND[file, path] = kind
  PATHS[file]++
  PATH_AT[file, PATHS[file]] = path
}

function read_value(file, path, depth) {
  if (depth > 20) {
    WRONG = 1
    return
  }
  pass_space()
  FROM[file, path] = AT
  if (next_sign() == "{") read_object(file, path, depth)
  else if (next_sign() == "[") read_list(file, path, depth)
  else if (next_sign() == "\"") {
    note(file, path, "text")
    VALUE[file, path] = read_text()
  }
  else {
    note(file, path, "word")
    VALUE[file, path] = read_word()
  }
  UPTO[file, path] = AT
}

function read_object(file, path, depth,   key, at, inner) {
  note(file, path, "object")
  if (is_empty("}")) return
  while (!WRONG) {
    pass_space()
    if (next_sign() != "\"") {
      WRONG = 1
      return
    }
    at = AT
    key = read_text()
    pass_space()
    if (next_sign() != ":") {
      WRONG = 1
      return
    }
    AT++
    inner = path == "" ? key : path SEP key
    if (index(key, SEP)) DOTTED[file] = inner
    if ((file, inner) in KIND) TWICE[file, inner] = 1
    KEYAT[file, inner] = at
    read_value(file, inner, depth + 1)
    if (is_last("}")) return
  }
}

function read_list(file, path, depth) {
  note(file, path, "list")
  COUNT[file, path] = 0
  if (is_empty("]")) return
  while (!WRONG) {
    COUNT[file, path]++
    read_value(file, path SEP COUNT[file, path], depth + 1)
    KEYAT[file, path SEP COUNT[file, path]] = FROM[file, path SEP COUNT[file, path]]
    if (is_last("]")) return
  }
}

# Passes the opening bracket. Gives 1 when the closing one follows at once.
function is_empty(closing) {
  AT++
  pass_space()
  if (next_sign() != closing) return 0
  AT++
  return 1
}

# Passes what stands behind a value: the closing bracket, or a comma before the next value.
function is_last(closing,   sign) {
  pass_space()
  sign = next_sign()
  AT++
  if (sign == closing) return 1
  if (sign != ",") WRONG = 1
  return 0
}

function read_word(   word) {
  word = ""
  while (next_sign() ~ /[-+.0-9a-zA-Z]/) {
    word = word next_sign()
    AT++
  }
  if (word !~ /^(true|false|null|-?[0-9][-+.0-9eE]*)$/) WRONG = 1
  return word
}

# The awk of a Mac counts through the whole file at each substr, so what is plain is taken in pieces.
function read_text(   text, sign, piece) {
  text = ""
  AT++
  while (AT <= length(JSON)) {
    piece = substr(JSON, AT, 500)
    if (match(piece, /["\\]/)) piece = substr(piece, 1, RSTART - 1)
    if (piece != "") {
      text = text piece
      AT += length(piece)
      continue
    }
    sign = next_sign()
    AT++
    if (sign == "\"") return text
    text = text (sign == "\\" ? read_escape() : sign)
  }
  WRONG = 1
  return text
}

function read_escape(   sign, n, low) {
  sign = next_sign()
  AT++
  if (sign == "n") return "\n"
  if (sign == "t") return "\t"
  if (sign == "r") return "\r"
  if (sign == "b") return "\b"
  if (sign == "f") return "\f"
  if (sign == "u" && (n = number_at(AT)) >= 0) {
    AT += 4
    # A letter above 65535 stands there as two halves, one behind the other.
    if (n >= 55296 && n < 56320 && substr(JSON, AT, 2) == "\\u") {
      low = number_at(AT + 2)
      if (low >= 56320 && low < 57344) {
        AT += 6
        return letter_with_number(65536 + (n - 55296) * 1024 + low - 56320)
      }
    }
    # A half alone is no letter, and the awk of a Mac stops at one. A 0 ends a text in some awk. Both stay as they are written.
    if (!n || (n >= 55296 && n < 57344)) return "\\u" tolower(substr(JSON, AT - 4, 4))
    return letter_with_number(n)
  }
  if (sign != "" && index("\"\\/", sign)) return sign
  WRONG = 1
  return ""
}

# The number that four signs name, or -1.
function number_at(at,   digits, n, i) {
  digits = substr(JSON, at, 4)
  if (digits !~ /^[0-9a-fA-F][0-9a-fA-F][0-9a-fA-F][0-9a-fA-F]$/) return -1
  for (i = 1; i <= 4; i++) n = n * 16 + index("0123456789abcdef", tolower(substr(digits, i, 1))) - 1
  return n
}

function letter_with_number(n) {
  # One awk writes a letter for a number, another a byte, whatever it counts as a letter.
  if (n < 128 || sprintf("%c", 233) == "é") return sprintf("%c", n)
  if (n < 2048) return sprintf("%c%c", 192 + int(n / 64), 128 + n % 64)
  if (n < 65536) return sprintf("%c%c%c", 224 + int(n / 4096), 128 + int(n / 64) % 64, 128 + n % 64)
  return sprintf("%c%c%c%c", 240 + int(n / 262144), 128 + int(n / 4096) % 64, 128 + int(n / 64) % 64, 128 + n % 64)
}
