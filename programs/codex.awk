# Reads what "codex app-server" answered. Runs behind json.awk.
#   op   layer       the config that the person's own file holds
#        untrusted   for hooks.state: the hooks of one plugin that Codex does not trust yet
#        forget      edits that take out of hooks.state what stands there for the hooks of one plugin
# In the environment: _FILE, the answer, and _PLUGIN, as name@marketplace.

function raw(path) {
  return substr(TEXT, FROM[1, path], UPTO[1, path] - FROM[1, path])
}

BEGIN {
  file = ENVIRON["_FILE"]
  while ((getline line < file) > 0) TEXT = TEXT line "\n"
  if (!read_json(TEXT, 1)) exit 2
  if (op == "layer") {
    for (i = 1; i <= COUNT[1, "result.layers"]; i++) {
      if (VALUE[1, "result.layers." i ".name.type"] != "user") continue
      print raw("result.layers." i ".config")
      exit
    }
    print "{}"
    exit
  }
  for (i = 1; i <= COUNT[1, "result.data"]; i++) {
    for (j = 1; j <= COUNT[1, "result.data." i ".hooks"]; j++) {
      hook = "result.data." i ".hooks." j
      if (VALUE[1, hook ".pluginId"] != ENVIRON["_PLUGIN"]) continue
      key = raw(hook ".key")
      if (op == "forget")
        out = out (out == "" ? "" : ",") "{\"keyPath\":\"hooks.state.\\\"" substr(key, 2, length(key) - 2) "\\\"\",\"value\":null,\"mergeStrategy\":\"replace\"}"
      else if (VALUE[1, hook ".trustStatus"] != "trusted" && VALUE[1, hook ".trustStatus"] != "managed")
        out = out (out == "" ? "" : ",") key ":{\"trusted_hash\":" raw(hook ".currentHash") "}"
    }
  }
  print out
}
