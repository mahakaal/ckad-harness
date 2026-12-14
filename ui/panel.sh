#!/usr/bin/env bash
# ui/panel.sh - the left tmux pane: always shows the current question.
# It takes no input; it redraws whenever the exam/practice state or the pane
# size changes, so the candidate never has to switch focus to read the task.
set -uo pipefail

CKAD_HOME="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CKAD_FORCE_COLOR=1
source "$CKAD_HOME/lib/core.sh"
source "$CKAD_HOME/lib/render.sh"
source "$CKAD_HOME/lib/scenario.sh"
source "$CKAD_HOME/lib/exam.sh"

key() { printf '%s%s%s %s' "$C_BOLD$C_CYAN" "$1" "$C_RESET" "$2"; }

render_welcome() {
  printf '%s  CKAD SIMULATOR%s\n\n' "$C_BOLD$C_MAGENTA" "$C_RESET"
  printf 'Nothing in progress. In the shell on the right:\n\n'
  printf '  %sckad exam start%s   mock exam (2h, 16 tasks)\n' "$C_CYAN" "$C_RESET"
  printf '  %sckad random%s       a random practice task\n' "$C_CYAN" "$C_RESET"
  printf '  %sckad list%s         all scenarios\n' "$C_CYAN" "$C_RESET"
  printf '  %sckad stats%s        your progress\n\n' "$C_CYAN" "$C_RESET"
  printf '%sOr press Ctrl-b m for the menu.%s\n\n' "$C_GREY" "$C_RESET"
  printf '%sThis pane shows the question. Scroll it\nwith the mouse wheel; q leaves scrolling.%s\n' "$C_GREY" "$C_RESET"
}

render_exam() {
  local width="$1" idx total id weight flagged domain
  if jq -e '.phase == "preparing"' "$EXAM_FILE" >/dev/null 2>&1; then
    printf '%sPreparing the exam environments...%s\n\nFollow the progress in the shell.\n' "$C_BOLD" "$C_RESET"
    return
  fi
  idx=$(exam_current_index); total=$(exam_total); id=$(exam_task_field "$idx" .id)
  weight=$(exam_task_field "$idx" .weight); flagged=$(exam_task_field "$idx" .flagged)
  domain=$(exam_task_field "$idx" .domain)
  printf '%s QUESTION %s / %s %s' "$C_BOLD$C_MAGENTA" "$idx" "$total" "$C_RESET"
  printf '  %sweight %s%%%s' "$C_GREY" "$weight" "$C_RESET"
  [ "$flagged" = true ] && printf '  %s⚑ flagged%s' "$C_YELLOW" "$C_RESET"
  printf '\n%s%s%s\n' "$C_GREY" "$(domain_label "$domain")" "$C_RESET"
  # question strip: ■ current, ⚑ flagged, ● visited, ○ not yet opened
  local strip=''
  while IFS=$'\t' read -r i f v; do
    if [ "$i" = "$idx" ]; then strip+="${C_CYAN}■${C_RESET}"
    elif [ "$f" = true ]; then strip+="${C_YELLOW}⚑${C_RESET}"
    elif [ "$v" = true ]; then strip+="${C_GREEN}●${C_RESET}"
    else strip+="${C_GREY}○${C_RESET}"; fi
  done < <(jq -r '.tasks[] | [(.index|tostring), (.flagged|tostring), (.visited|tostring)] | @tsv' "$EXAM_FILE")
  printf '%s\n' "$strip"
  hr "$width"
  render_markdown "$CKAD_SCENARIOS/$id/question.md" "$width"
  hr "$width"
  printf '%s  %s  %s  %s\n' "$(key '^b n' next)" "$(key '^b p' prev)" "$(key '^b g' goto)" "$(key '^b f' flag)"
  printf '%s  %s' "$(key '^b l' list)" "$(key '^b m' menu)"
  exam_assist && printf '  %s' "$(key '^b c' check)"
  printf '\n'
}

render_practice() {
  local width="$1" id="$2" seen n
  printf '%s PRACTICE %s ' "$C_BOLD$C_MAGENTA" "$C_RESET"
  printf '%s%s · ~%s min%s\n' "$C_GREY" "$(meta "$id" .difficulty)" "$(meta "$id" .minutes)" "$C_RESET"
  printf '%s%s%s\n' "$C_GREY" "$(domain_label "$(meta "$id" .domain)")" "$C_RESET"
  hr "$width"
  render_markdown "$CKAD_SCENARIOS/$id/question.md" "$width"
  seen=$(hints_seen "$id"); n=$(jq '.hints | length' "$CKAD_SCENARIOS/$id/task.json")
  if [ "$seen" -gt 0 ]; then
    echo
    local i
    for ((i = 0; i < seen && i < n; i++)); do
      _wrap "$width" "${C_YELLOW}💡 ${C_RESET}" "   " "$(jq -r --argjson i "$i" '.hints[$i]' "$CKAD_SCENARIOS/$id/task.json")"
    done
  fi
  hr "$width"
  printf '%s  %s  %s\n' "$(key '^b c' check)" "$(key '^b h' hint)" "$(key '^b m' menu)"
}

render() {
  local width
  width=$(tput cols 2>/dev/null || echo 60); width=$((width - 1))
  printf '\033[H\033[2J\033[3J'
  if exam_active; then render_exam "$width"
  elif [ -n "$(practice_current)" ] && scenario_exists "$(practice_current)"; then render_practice "$width" "$(practice_current)"
  else render_welcome; fi
}

# Signature of everything that affects the drawing.
signature() {
  { cat "$EXAM_FILE" "$PRACTICE_FILE" "$HINTS_FILE" 2>/dev/null; tput cols; tput lines; } | cksum
}

[ "${CKAD_PANEL_ONCE:-}" = 1 ] && { render; exit 0; }

printf '\033[?25l'   # hide the cursor
trap 'printf "\033[?25h"' EXIT
last=''
while true; do
  sig=$(signature)
  if [ "$sig" != "$last" ]; then
    # Do not redraw while the user is scrolling this pane in copy mode.
    if [ "$(tmux display-message -p -t "${TMUX_PANE:-}" '#{pane_in_mode}' 2>/dev/null)" != 1 ]; then
      render; last="$sig"
    fi
  fi
  sleep 0.5
done
