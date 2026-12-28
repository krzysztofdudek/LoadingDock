#!/bin/sh
# print.sh <claude|codex|copilot>   what a conversation on this machine is told when it starts

note=${HOME:?}/.oma/loading-dock/data/machine.md
[ -f "$note" ] || exit 0

if [ "$1" = copilot ]; then
  tab=$(printf '\t')
  text=$(sed "s/\\\\/\\\\\\\\/g; s/\"/\\\\\"/g; s/$tab/\\\\t/g; s/\$/\\\\n/" "$note" | tr -d '\001-\037')
  printf '{"additionalContext":"%s"}\n' "$text"
else
  cat "$note"
fi
