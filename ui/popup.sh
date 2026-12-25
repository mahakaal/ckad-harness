#!/usr/bin/env bash
# ui/popup.sh <ckad args...> - run a ckad command inside a tmux popup, then
# wait for a key so the output can be read. Long output is paged with less.
out=$(mktemp)
trap 'rm -f "$out"' EXIT
export CKAD_FORCE_COLOR=1 COLUMNS="$(tput cols)"

# Commands that ask for confirmation must show their output while they run,
# otherwise the question stays hidden until it has been answered.
case "$*" in
  'exam end'*|'exam abort'*) live=true;  ckad "$@" 2>&1 | tee "$out" ;;
  *)                         live=false; ckad "$@" > "$out" 2>&1 ;;
esac

if [ "$(wc -l < "$out")" -ge "$(( $(tput lines) - 2 ))" ]; then
  less -R -P ' ↑/↓ scroll · q close ' "$out"
else
  [ "$live" = true ] || cat "$out"
  printf '\n\033[90m press any key to close\033[0m'
  read -r -s -n 1
fi
