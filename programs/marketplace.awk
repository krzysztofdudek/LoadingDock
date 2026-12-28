# Prints the name of a marketplace file of an agent plugin, or with the variable "wanted" where the plugin of that name
# lies, when it lies beside the file. Runs behind json.awk with the variable "file".

BEGIN {
  while ((getline line < file) > 0) text = text line "\n"
  read_json(text, 1)
  if (wanted == "") print VALUE[1, "name"]
  else for (i = 1; i <= COUNT[1, "plugins"]; i++)
    if (VALUE[1, "plugins." i ".name"] == wanted && KIND[1, "plugins." i ".source"] == "text") print VALUE[1, "plugins." i ".source"]
}
