#!/usr/bin/env bash
# ui/status.sh - tmux status-right: question, flags and the exam clock.
# Called every second by tmux, so it reads the state files with one jq call.
set -uo pipefail

STATE_DIR="${CKAD_STATE_DIR:-/var/lib/ckad}"
[ -w "$STATE_DIR" ] || STATE_DIR="$HOME/.ckad"
EXAM_FILE="${CKAD_EXAM_FILE:-$STATE_DIR/exam.json}"
PRACTICE_FILE="${CKAD_PRACTICE_FILE:-$STATE_DIR/practice.json}"
NOW="${CKAD_NOW:-$(date +%s)}"

if [ -f "$EXAM_FILE" ] && line=$(jq -er --argjson now "$NOW" '
    select(.active == true) |
    [ .phase, (.current|tostring), (.tasks|length|tostring),
      ([.tasks[] | select(.flagged)] | length | tostring),
      (if .phase == "running"
         then .duration_seconds - ((if .paused_at then .paused_at else $now end) - .started_at - (.paused_seconds // 0))
         else .duration_seconds end | floor | tostring),
      (if .paused_at then "1" else "0" end) ] | @tsv' "$EXAM_FILE" 2>/dev/null); then
  IFS=$'\t' read -r phase cur total flags left paused <<<"$line"
  if [ "$phase" = preparing ]; then
    printf '#[fg=colour214,bold] PREPARING EXAM… #[default]'
    exit 0
  fi
  if [ "$left" -le 0 ]; then
    clock='#[fg=colour255,bg=colour160,bold] TIME UP #[default]'
  else
    printf -v hms '%02d:%02d:%02d' $((left / 3600)) $(((left % 3600) / 60)) $((left % 60))
    if [ "$paused" = 1 ]; then clock="#[fg=colour214,bold] ⏸ $hms #[default]"
    elif [ "$left" -le 900 ]; then clock="#[fg=colour196,bold] ⏱ $hms #[default]"
    else clock="#[fg=colour46,bold] ⏱ $hms #[default]"; fi
  fi
  flagtxt=''
  [ "$flags" -gt 0 ] && flagtxt="#[fg=colour214]⚑ $flags #[default]│ "
  printf '#[fg=colour252]Q #[bold]%s#[nobold]/%s #[default]│ %s%s' "$cur" "$total" "$flagtxt" "$clock"
elif [ -f "$PRACTICE_FILE" ] && id=$(jq -er '.id' "$PRACTICE_FILE" 2>/dev/null); then
  printf '#[fg=colour117]PRACTICE #[bold]%s#[default]' "$id"
else
  printf '#[fg=colour245]no task · Ctrl-b m menu#[default]'
fi
