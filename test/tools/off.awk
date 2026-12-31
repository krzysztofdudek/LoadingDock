# Runs behind json.awk. Prints what the settings of Copilot in the variable "file" have switched off out of a marketplace that they name.
BEGIN {
  SEP = "\n"
  while ((getline line < file) > 0) text = text line "\n"
  if (text == "" || !read_json(text, 1)) exit
  for (i = 1; i <= PATHS[1]; i++) {
    if (split(PATH_AT[1, i], part, SEP) != 2 || part[1] != "enabledPlugins" || VALUE[1, PATH_AT[1, i]] != "false") continue
    market = part[2]
    sub(/^.*@/, "", market)
    if (KIND[1, "extraKnownMarketplaces" SEP market] == "object") print part[2]
  }
}
