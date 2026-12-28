# Prints the name of a marketplace file of an agent plugin. Runs behind json.awk with the variable "file".

BEGIN {
  while ((getline line < file) > 0) text = text line "\n"
  read_json(text, 1)
  print VALUE[1, "name"]
}
