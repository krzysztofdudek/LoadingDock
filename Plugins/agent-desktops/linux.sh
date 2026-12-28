# Only a machine of OrbStack. desktops/packages.sh holds all that needs root, and the person, or their agent, types its
# line. The programs in desktops/ are taken from t3os (MIT, see LICENSE.t3os) and are for Linux alone.
# ORB_ROOT is empty on a real machine. The tests put their throwaway folder there.
python=${ORB_ROOT:-}/usr/bin/python3
novnc=https://github.com/novnc/noVNC/archive/refs/tags/v1.6.0.tar.gz
novnc_sum=5066103959ef4e9b10f37e5a148627360dd8414e4cf8a7db92bdbd022e728aaa
sentence="Other agents on this computer can use a sign-in you make here while this desktop is open, and the sign-in goes with the desktop. After five wrong tries wait a minute."

up() {
  orbstack || { not_orbstack; return 1; }
  number port "$port" || return 1
  if [ -e "${ORB_ROOT:-}/usr/local/bin/t3os-space" ]; then
    waits "$COMPUTER has t3os, which brings desktops of its own. Take agent-desktops off its card"
    return 1
  fi
  # Before all that can wait: the list holds at once, and a page that asks nobody is closed.
  let_in
  ready || return 1
  # A restart of the service closes every desktop, and whatever was signed in there.
  if [ -f "$PROGRAM/desktops/t3os-space" ]; then
    open=$(open_desktops) || open=
    if [ -n "$open" ] && { [ -n "$CHANGED" ] || ! diff -r "$PLUGIN/desktops" "$PROGRAM/desktops" >/dev/null 2>&1; }; then
      waits "Desktops are open on $COMPUTER, and a change now would close them: $open. When they are gone, loading-dock up $COMPUTER"
      return 1
    fi
  fi
  archive "$novnc" "$novnc_sum"
  if ! diff -r "$PLUGIN/desktops" "$PROGRAM/desktops" >/dev/null 2>&1; then
    rm -rf "${PROGRAM:?}/desktops"
    cp -R "$PLUGIN/desktops" "$PROGRAM/desktops"
    did "brought the programs of the desktops"
  fi
  say_on_page || return 1
  # One desktop in place of four, so that the bar shows every window.
  sed 's|<number>4</number>|<number>1</number>|' "${ORB_ROOT:-}/etc/xdg/openbox/rc.xml" > "$CACHE/openbox-rc.xml"
  lay "$CACHE/openbox-rc.xml" "$CONFIG/openbox-rc.xml"
  printf '%s\n' "$port" > "$CACHE/port"
  lay "$CACHE/port" "$CONFIG/port"
  lay "$PLUGIN/desktops/90-limit.conf" .config/systemd/user/t3os-space-.slice.d/90-limit.conf
  lay "$PLUGIN/desktops/com.google.Chrome.desktop" .local/share/applications/com.google.Chrome.desktop
  launcher google-chrome sh "$PROGRAM/desktops/google-chrome"
  mkdir -p "$CACHE/tokens"
  page_folder || return 1
  local_port=${port:-6080}
  service agent-desktops "$python" "$PROGRAM/desktops/t3os-space" daemon
  service agent-desktops-page PYTHONDONTWRITEBYTECODE=1 "PYTHONPATH=$PROGRAM/desktops" websockify \
    --web "$PROGRAM/page" --file-only --web-auth --auth-plugin door_for.DoorFor --auth-source "$CONFIG/for" --token-plugin TokenFile --token-source "$CACHE/tokens" "127.0.0.1:$local_port"
  # Else the port may be that of another program, and would open to the private network.
  _service_runs agent-desktops-page || return 1
  [ -z "$port" ] || [ -n "$shut_out" ] || door "$port" "http://127.0.0.1:$port"
  password
  marketplace
  agent_plugin agent-desktops
}

check() {
  orbstack || { not_orbstack; return 0; }
  ready || return 0
  password
  open_desktops >/dev/null || broken "the service of the desktops does not answer" "loading-dock up $COMPUTER, and if that does not help, read why as the skill look-after says"
  curl -fs -o /dev/null "http://127.0.0.1:${port:-6080}/vnc.html" </dev/null ||
    broken "the page of the desktops does not answer" "loading-dock up $COMPUTER, and if that does not help, read why as the skill look-after says"
  [ -n "$port" ] && in_network || return 0
  if ! now=$(addresses); then waits "$now"
  elif [ "$now" != "$(cat "$CONFIG/for" 2>/dev/null)" ]; then
    broken "a device of the setting for has another address in the private network now" "loading-dock up $COMPUTER"
  fi
}

# Writes the addresses that may open the page. Sets shut_out when it may not be opened.
let_in() {
  shut_out=
  : > "$CACHE/for"
  if [ -n "$port" ] && { [ -z "$for" ] || in_network; }; then
    if said=$(addresses); then printf '%s\n' "$said" > "$CACHE/for"
    else waits "$said"; shut_out=yes
    fi
  fi
  was=$CHANGED
  lay "$CACHE/for" "$CONFIG/for" || shut_out=yes
  # The page reads the list at each call, so a new one is no reason to restart, which would close desktops.
  CHANGED=$was
  # A page from before 0.0.6 asks nobody who they are.
  if [ -n "$shut_out" ] || ! grep -qs -e --auth-plugin "$HOME/.config/systemd/user/agent-desktops-page.service"; then
    _made | grep "^door$_tab" | while IFS= read -r line; do _take "$line"; done
  fi
}

# The addresses of the devices in the setting for, one on each line. Fails with what the person has to hear.
addresses() {
  if [ -z "$for" ]; then
    echo "The page of the desktops on $COMPUTER is open to no other device. Under agent-desktops write \"for\": the names that tailscale status gives the devices that may open it, such as [\"Desk\", \"Phone\"], or an empty port to open nothing"
    return 1
  fi
  # A device that another network shares into this one may have the same name, so only names of this network count.
  _tailscale status --json 2>/dev/null | _WANT=$for awk -F '"' -v computer="$COMPUTER" '
    $2 == "DNSName" {
      dot = index($4, ".")
      if (domain == "") domain = substr($4, dot)
      device = dot && substr($4, dot) == domain ? substr($4, 1, dot - 1) : ""
      if (device != "") there = there (there == "" ? "" : ", ") device
    }
    $2 == "TailscaleIPs" && /\[[ \t]*$/ { inside = 1; next }
    inside && /\]/ { inside = 0; device = "" }
    inside && device != "" { at[device] = at[device] $2 "\n" }
    END {
      count = split(ENVIRON["_WANT"], wanted, "\n")
      for (i = 1; i <= count; i++) {
        name = tolower(wanted[i])
        gsub(/[^a-z0-9]+/, "-", name)
        if (name in at) out = out at[name]
        else missing = missing (missing == "" ? "" : ", ") wanted[i]
      }
      if (missing == "") { printf "%s", out; exit }
      printf "The private network of %s has no device %s, which for of agent-desktops names. It has: %s\n", computer, missing, there
      exit 1
    }'
}

off() {
  # Without them nothing of this plugin ever ran here, and what runs is another t3os.
  [ -f "$PROGRAM/desktops/t3os-space" ] || { undo; return; }
  open=$(open_desktops) || open=
  [ -z "$open" ] || did "these desktops close, with their sign-ins: $open"
  # The desktops outlive their service, so they are stopped on their own, after it.
  systemctl --user stop agent-desktops 2>/dev/null || :
  systemctl --user stop 't3os-space-*.slice' 2>/dev/null || :
  undo
  systemctl --user stop t3os.slice 2>/dev/null || :
  rm -rf "${ORB_ROOT:-}/tmp/agent-desktops"
  did "the packages stay. To remove those that you use for nothing else, type on $COMPUTER: sudo apt-get remove google-chrome-stable tigervnc-standalone-server tigervnc-tools websockify openbox tint2 xdotool imagemagick x11-utils x11-xserver-utils fonts-noto-core fonts-noto-mono fonts-noto-color-emoji fonts-noto-cjk fonts-liberation2 fonts-dejavu-core && sudo apt-get autoremove && sudo rm -f /etc/apt/apt.conf.d/52agent-desktops-chrome /etc/apt/sources.list.d/google-chrome.sources"
}

orbstack() { case $(uname -r) in *orbstack*) ;; *) return 1 ;; esac; }

not_orbstack() { broken "$COMPUTER is not a machine of OrbStack, so nothing was changed" "take agent-desktops off its card"; }

# Says what only the person, or their agent, can do first.
ready() {
  missing=$(sh "$PLUGIN/desktops/packages.sh" look | tr '\n' ' ' | sed 's/ $//')
  [ -x "$python" ] || missing="python3 $missing"
  if [ -n "$missing" ]; then
    waits "$COMPUTER lacks programs for the desktops ($missing). Type on $COMPUTER: sudo sh '$PLUGIN/desktops/packages.sh'"
    return 1
  fi
}

# All else is set up without it. The daemon opens no desktop until it is there, and reads it at each new one.
password() {
  [ -s "$CONFIG/vncpasswd" ] ||
    waits "Choose the password of the desktops, without which none opens. Type on $COMPUTER: vncpasswd ~/.oma/agent-desktops/config/vncpasswd (6 to 8 characters, and n to its last question)"
}

# One line for each open desktop. Fails when the service does not answer.
open_desktops() {
  list=$("$python" "$PROGRAM/desktops/t3os-space" list 2>/dev/null) || return 1
  printf '%s\n' "$list" | awk -F '\t' 'NF > 3 { printf "%s%s (DISPLAY=%s)", sep, $4, $2; sep = ", " }'
}

# noVNC as it comes, with one sentence for the person beside the password.
say_on_page() {
  if grep -q 'id="loading_dock_note"' "$PROGRAM/vnc.html"; then return 0; fi
  awk -v said="$sentence" '/id="noVNC_password_block"/ && !done { print "        <p id=\"loading_dock_note\" style=\"max-width: 22em\">" said "</p>"; done = 1 } { print }' \
    "$PROGRAM/vnc.html" > "$CACHE/vnc.html"
  if ! grep -q 'id="loading_dock_note"' "$CACHE/vnc.html"; then
    broken "the page of noVNC has no field for the password where it was" "tell the person that agent-desktops does not fit this noVNC"
    return 1
  fi
  cp "$CACHE/vnc.html" "$PROGRAM/vnc.html"
}

# The page's port gives out all of its folder without a password, so it holds nothing but noVNC.
page_folder() {
  mkdir -p "$PROGRAM/page"
  for one in vnc.html app core vendor package.json defaults.json mandatory.json; do
    [ ! -e "$PROGRAM/$one" ] || ln -sfn "../$one" "$PROGRAM/page/$one"
  done
}

# The agent plugin names one command, the same for all three agent programs.
marketplace() {
  mkdir -p "$PROGRAM/.claude-plugin"
  cat > "$PROGRAM/.claude-plugin/marketplace.json" <<'END'
{
  "name": "loading-dock-desktops",
  "owner": { "name": "Krzysztof Dudek" },
  "plugins": [ { "name": "agent-desktops", "source": "./", "description": "A desktop for each agent." } ]
}
END
  cat > "$PROGRAM/.claude-plugin/plugin.json" <<'END'
{
  "name": "agent-desktops",
  "version": "0.0.1",
  "description": "A desktop for each agent.",
  "author": { "name": "Krzysztof Dudek", "url": "https://github.com/krzysztofdudek" },
  "license": "MIT",
  "mcpServers": {
    "desktop": { "command": "sh", "args": ["-c", "exec /usr/bin/python3 \"$HOME/.oma/agent-desktops/program/desktops/desktop_mcp.py\""] }
  }
}
END
}
