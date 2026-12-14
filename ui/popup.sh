#!/usr/bin/env bash
# ui/popup.sh <ckad args...> - run a ckad command inside a tmux popup, then
# wait for a key so the output can be read. Long output is paged with less.
out=$(CKAD_FORCE_COLOR=1 COLUMNS="$(tput cols)" ckad "$@" 2>&1)
lines=$(printf '%s\n' "$out" | wc -l)
if [ "$lines" -ge "$(( $(tput lines) - 2 ))" ]; then
  printf '%s\n' "$out" | less -R -P ' ↑/↓ scroll · q close '
else
  printf '%s\n\n\033[90m press any key to close\033[0m' "$out"
  read -r -s -n 1
fi
