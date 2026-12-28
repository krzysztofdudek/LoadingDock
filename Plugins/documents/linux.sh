up() {
  # Without uv ours could not come in its place.
  ours=
  ! have uv || ours=$version
  if taken markitdown "$ours"; then return 0; fi
  if [ "$(cat "$PROGRAM/installed" 2>/dev/null)" != "$version $as_of $python" ] || [ ! -x "$PROGRAM/bin/markitdown" ]; then
    have uv || return 0
    act "markitdown $version in ~/.oma/documents" bring_markitdown
  fi
  # A library under it reports its use to its maker. Jobs that run by themselves read no shell files, so the switch is here.
  launcher markitdown env ORT_DISABLE_TELEMETRY=1 "$PROGRAM/bin/markitdown"
}

bring_markitdown() {
  rm -rf "${PROGRAM:?}"
  env UV_TOOL_DIR="$PROGRAM/tools" UV_TOOL_BIN_DIR="$PROGRAM/bin" UV_PYTHON_INSTALL_DIR="$PROGRAM/python" \
    UV_PYTHON_INSTALL_BIN=0 UV_CACHE_DIR="$CACHE/uv" \
    uv tool install -q --python "$python" --exclude-newer "${as_of}T23:59:59Z" "markitdown[pdf,docx,pptx,xlsx]==$version" </dev/null
  echo "$version $as_of $python" > "$PROGRAM/installed"
  did "installed markitdown $version"
}

check() {
  if taken markitdown || [ -x "$PROGRAM/bin/markitdown" ]; then return 0; fi
  waits "$COMPUTER has no uv for markitdown. The plugin tools brings it: name it before documents in the same set"
}
