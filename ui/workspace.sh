#!/usr/bin/env bash
# ui/workspace.sh - the exam-like tmux workspace:
#
#   ┌──────── question (40%) ───────┬──────────── shell (60%) ───────────┐
#   │ live question, redrawn on     │ your terminal: kubectl, helm, vim  │
#   │ every change                  │                                    │
#   └───────────────────────────────┴────────────────────────────────────┘
#    status bar: CKAD │ Q 3/16 │ ⚑ 2 │ ⏱ 01:23:45
#
# Everything is driven by keys that work from any pane (Ctrl-b <key>), so
# focus never has to move away from the shell.
set -uo pipefail

CKAD_HOME="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SESSION="${CKAD_TMUX_SESSION:-ckad}"
UI="$CKAD_HOME/ui"

# No terminal, or already inside tmux: just give a shell.
if [ -n "${TMUX:-}" ] || [ ! -t 0 ] || [ ! -t 1 ] || ! command -v tmux >/dev/null 2>&1; then
  exec bash -l -i
fi
export TERM="${TERM:-xterm-256color}"

if tmux has-session -t "$SESSION" 2>/dev/null; then
  exec tmux attach-session -t "$SESSION"
fi

tmux new-session -d -s "$SESSION" -n ckad -x "$(tput cols)" -y "$(tput lines)" bash -l -i
SHELL_PANE=$(tmux display-message -p -t "$SESSION:ckad.0" '#{pane_id}')
PANEL_PANE=$(tmux split-window -h -b -l '40%' -t "$SHELL_PANE" -P -F '#{pane_id}' "$UI/panel.sh")
tmux select-pane -t "$PANEL_PANE" -T question
tmux select-pane -t "$SHELL_PANE" -T terminal

tmux set -g @ckad_shell "$SHELL_PANE"

# Appearance and keys live in a generated tmux config so every binding is
# parsed by tmux itself (quoting a whole command inside one bind-key argument
# is fragile).
CONF=$(mktemp /tmp/ckad-tmux.XXXXXX)
POP="display-popup -E -w 90% -h 85%"
cat > "$CONF" <<TMUXCONF
set -g mouse on
set -g history-limit 20000
set -g escape-time 10
set -g default-terminal tmux-256color
set -g status-interval 1
set -g status-style 'bg=colour236,fg=colour252'
set -g status-left-length 30
set -g status-right-length 90
set -g status-left '#[bg=colour61,fg=colour255,bold] CKAD #[default] '
set -g status-right '#($UI/status.sh) #[fg=colour240]│#[fg=colour245] ^b m menu '
set -g window-status-format ''
set -g window-status-current-format ''
set -g pane-border-status top
set -g pane-border-format ' #{?pane_active,#[bold],}#{pane_title} '
set -g pane-active-border-style 'fg=colour61'
set -g pane-border-style 'fg=colour238'
set -g message-style 'bg=colour61,fg=colour255'
set -g display-time 1500

# Ctrl-b <key> works from any pane. Some tmux defaults that are useless in a
# single-window workspace are reused (n, p, l, c, f, g).
bind-key m   run-shell -b "$UI/menu.sh"
bind-key -n F1 run-shell -b "$UI/menu.sh"
bind-key n   run-shell -b "CKAD_QUIET=1 ckad next >/dev/null 2>&1 || tmux display-message 'No exam in progress'"
bind-key p   run-shell -b "CKAD_QUIET=1 ckad prev >/dev/null 2>&1 || tmux display-message 'No exam in progress'"
bind-key f   run-shell -b "ckad flag >/dev/null 2>&1 && tmux display-message 'Flag toggled' || tmux display-message 'No exam in progress'"
bind-key g   command-prompt -p 'Go to question:' "run-shell -b 'CKAD_QUIET=1 ckad goto %1 >/dev/null 2>&1 || tmux display-message \"No such question\"'"
bind-key P   run-shell -b "ckad exam toggle-pause >/dev/null 2>&1 || tmux display-message 'No exam in progress'"
bind-key l   $POP -T ' Questions ' "$UI/popup.sh status"
bind-key c   $POP -T ' Check '     "$UI/popup.sh check"
bind-key h   $POP -T ' Hint '      "$UI/popup.sh hint"
bind-key S   $POP -T ' Solution '  "$UI/popup.sh solution"
bind-key E   $POP -T ' Results '   "$UI/popup.sh exam end"
bind-key ?   $POP -T ' Help '      "$UI/popup.sh help"
bind-key Tab select-pane -t :.+
bind-key q   confirm-before -p 'Quit the CKAD workspace? (y/n)' kill-session
# Ctrl-b z (tmux default) zooms the shell to full width; again to restore.
TMUXCONF
tmux source-file "$CONF"
rm -f "$CONF"

tmux select-pane -t "$SHELL_PANE"
tmux send-keys -t "$SHELL_PANE" 'clear; ckad welcome' Enter
exec tmux attach-session -t "$SESSION"
