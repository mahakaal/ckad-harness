#!/usr/bin/env bash
# ui/menu.sh - context-aware tmux menu (Ctrl-b m). Entries change with the
# state: exam navigation during an exam, practice actions otherwise.
set -uo pipefail

CKAD_HOME="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$CKAD_HOME/lib/core.sh"
source "$CKAD_HOME/lib/scenario.sh"
source "$CKAD_HOME/lib/exam.sh"

UI="$CKAD_HOME/ui"
# popup <title> <command> - run a ckad command in a popup that waits for a key.
popup() { printf "display-popup -E -w 90%% -h 85%% -T ' %s ' \"%s/popup.sh %s\"" "$1" "$UI" "$2"; }
prompt_goto="command-prompt -p 'Go to question:' \"run-shell -b 'ckad goto %1 >/dev/null 2>&1 || tmux display-message \\\"No such question\\\"'\""

SHELL_PANE=$(tmux show-option -gqv @ckad_shell)
[ -n "$SHELL_PANE" ] || SHELL_PANE="{last}"
type_in() { printf "send-keys -t '%s' '%s' Enter" "$SHELL_PANE" "$1"; }

items=()
add() { items+=("$1" "$2" "$3"); }
sep() { items+=(""); }

if exam_active; then
  add "Next question"        n "run-shell -b 'CKAD_QUIET=1 ckad next'"
  add "Previous question"    p "run-shell -b 'CKAD_QUIET=1 ckad prev'"
  add "Go to question…"      g "$prompt_goto"
  add "Flag / unflag"        f "run-shell -b 'ckad flag >/dev/null'"
  add "Question list"        l "$(popup 'Questions' 'exam list')"
  sep
  if exam_assist; then
    add "Check this task"    c "$(popup 'Check' 'check')"
    add "Hint"               h "$(popup 'Hint' 'hint')"
    sep
  fi
  add "Pause / resume timer" P "run-shell -b 'ckad exam toggle-pause >/dev/null'"
  add "End exam and grade"   E "$(popup 'Results' 'exam end')"
  add "Abort exam"           A "$(popup 'Abort' 'exam abort')"
else
  add "New mock exam (2h, 16 tasks)" x "$(type_in 'ckad exam start')"
  add "Short exam (45m, 6 tasks)"    s "$(type_in 'ckad exam start --tasks 6 --duration 45')"
  add "Random practice task"         r "$(type_in 'ckad random')"
  sep
  if [ -n "$(practice_current)" ]; then
    add "Check this task"   c "$(popup 'Check' 'check')"
    add "Next hint"         h "run-shell -b 'ckad hint >/dev/null'"
    add "Show solution"     S "$(popup 'Solution' 'solution')"
    add "Reset this task"   R "$(type_in "ckad start $(practice_current)")"
    sep
  fi
  add "All scenarios"       L "$(popup 'Scenarios' 'list')"
  add "My progress"         t "$(popup 'Progress' 'stats')"
  add "Last exam report"    o "$(popup 'Last exam' 'exam report')"
fi
sep
add "Keys & commands"       '?' "$(popup 'Help' 'help')"
add "Quit workspace"        q "confirm-before -p 'Quit the CKAD workspace? (y/n)' kill-session"

tmux display-menu -T "#[align=centre,bold] CKAD " -x C -y C "${items[@]}"
