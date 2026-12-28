check() {
  missing=
  have git || missing="$missing git"
  have curl || missing="$missing curl ca-certificates"
  [ -n "$missing" ] || return 0
  if have apt-get; then line="sudo apt-get update && sudo apt-get install -y$missing"
  elif have dnf; then line="sudo dnf install -y$missing"
  elif have pacman; then line="sudo pacman -Sy --needed$missing"
  else line="what this system uses to install$missing"
  fi
  waits "Type on $COMPUTER: $line"
}
