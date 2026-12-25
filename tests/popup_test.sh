#!/usr/bin/env bash
# Popups must show a confirmation question before it is answered.
source "$(dirname "$0")/lib.sh"

if ! command -v tmux >/dev/null 2>&1; then
  echo '  skipped: tmux not installed'; exit 0
fi

SOCK="ckad-popup-test-$$"
trap 'tmux -L "$SOCK" kill-server 2>/dev/null; rm -rf "$TEST_TMP"' EXIT
mkdir -p "$TEST_TMP/bin"
ln -s "$ROOT/ckad" "$TEST_TMP/bin/ckad"

# wait_screen <text> - poll the pane until the text shows up (max 10s).
wait_screen() {
  local i
  for ((i = 0; i < 50; i++)); do
    screen=$(tmux -L "$SOCK" capture-pane -p -t popup 2>/dev/null) || return 1
    [[ "$screen" == *"$1"* ]] && return 0
    sleep 0.2
  done
  return 1
}

for cmd in end abort; do
  if [ "$cmd" = end ]; then question='End the exam and grade all tasks? [y/N]'
  else question='Abort the exam without grading? [y/N]'; fi
  jq -n '{active: true, phase: "running", started_at: 1, duration_seconds: 7200, paused_seconds: 0, paused_at: null, current: 1, tasks: []}' \
    > "$CKAD_STATE_DIR/exam.json"
  tmux -L "$SOCK" -f /dev/null new-session -d -s popup -x 100 -y 30 \
    "PATH='$TEST_TMP/bin:$PATH' CKAD_IN_CONTAINER=1 CKAD_STATE_DIR='$CKAD_STATE_DIR' '$ROOT/ui/popup.sh' exam $cmd"
  wait_screen "$question"
  assert_contains "exam $cmd: question visible before answering" "$question" "$screen"
  tmux -L "$SOCK" send-keys -t popup Enter
  wait_screen 'press any key'
  assert_contains "exam $cmd: Enter closes the question" 'press any key' "$screen"
  assert_ok "exam $cmd: Enter keeps the exam running" test -f "$CKAD_STATE_DIR/exam.json"
  tmux -L "$SOCK" kill-server 2>/dev/null; sleep 0.3
done

done_testing
