# Desktops are for a Linux machine of OrbStack. On a Mac the person has their own screen.
up() { broken "$COMPUTER is not a machine of OrbStack, so nothing was changed" "take agent-desktops off its card"; return 1; }
check() { up || :; }
