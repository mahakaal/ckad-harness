#!/usr/bin/env bash
# Exam engine without a cluster: domain-weighted selection, navigation, flags,
# pause/resume and the status bar.
source "$(dirname "$0")/lib.sh"
source "$ROOT/lib/core.sh"
source "$ROOT/lib/render.sh"
source "$ROOT/lib/scenario.sh"
source "$ROOT/lib/exam.sh"

echo "exam selection"
# Real catalogue: 16 tasks split 3/3/3/4/3 by domain weight (20/20/15/25/20).
mapfile -t picked < <(exam_pick 16)
assert_eq "16 tasks picked" 16 "${#picked[@]}"
assert_eq "no duplicates" 16 "$(printf '%s\n' "${picked[@]}" | sort -u | wc -l | tr -d ' ')"
counts=$(for id in "${picked[@]}"; do meta "$id" .domain; done | sort | uniq -c | awk '{printf "%s=%s ", $2, $1}')
assert_eq "domain split follows the weights" "config=4 deploy=3 design=3 network=3 observe=3 " "$counts"
mapfile -t picked < <(exam_pick 5 network)
assert_eq "single-domain exam" "network" "$(for id in "${picked[@]}"; do meta "$id" .domain; done | sort -u | tr -d '\n')"
mapfile -t picked < <(exam_pick 99)
assert_eq "capped at the number of topics" "$(catalog | jq '[.[] | (.topic // .id)] | unique | length')" "${#picked[@]}"
assert_eq "at most one scenario per topic" "${#picked[@]}" "$(for id in "${picked[@]}"; do meta "$id" .topic; done | sort -u | wc -l | tr -d ' ')"

echo "exam navigation"
jq -n '{active: true, phase: "running", assist: false, started_at: 1000, duration_seconds: 7200,
        paused_at: null, paused_seconds: 0, current: 1,
        tasks: [range(1;5) as $i | {index: $i, id: "design-job", domain: "design", title: "t", weight: 4, flagged: false, visited: ($i == 1)}]}' > "$EXAM_FILE"
export CKAD_QUIET=1
exam_step 1;  assert_eq "next" 2 "$(exam_current_index)"
exam_step -1; exam_step -1; assert_eq "prev wraps around" 4 "$(exam_current_index)"
exam_goto 3;  assert_eq "goto" 3 "$(exam_current_index)"
assert_eq "visited marked" true "$(exam_task_field 3 .visited)"
exam_flag >/dev/null; assert_eq "flag current" true "$(exam_task_field 3 .flagged)"
exam_flag 3 >/dev/null; assert_eq "unflag" false "$(exam_task_field 3 .flagged)"
assert_fail "goto out of range fails" bash -c "source '$ROOT/lib/core.sh'; source '$ROOT/lib/render.sh'; source '$ROOT/lib/scenario.sh'; source '$ROOT/lib/exam.sh'; CKAD_QUIET=1 exam_goto 9"

echo "timer"
now=$(date +%s)
json_update "$EXAM_FILE" '.started_at = $s' --argjson s "$((now - 600))"
left=$(exam_remaining); [ "$left" -le 6600 ] && [ "$left" -ge 6595 ] && pass "remaining = duration - elapsed" || fail "remaining" "$left"
json_update "$EXAM_FILE" '.paused_at = $p | .paused_seconds = 0' --argjson p "$((now - 300))"
left=$(exam_remaining); [ "$left" -ge 6895 ] && [ "$left" -le 6900 ] && pass "paused time does not count" || fail "paused" "$left"
exam_resume >/dev/null
left=$(exam_remaining); [ "$left" -ge 6895 ] && [ "$left" -le 6900 ] && pass "resume keeps the paused time out" || fail "resume" "$left"

echo "status bar"
s=$(CKAD_EXAM_FILE="$EXAM_FILE" CKAD_NOW="$((now))" bash "$ROOT/ui/status.sh")
assert_contains "shows question" "Q #[bold]3#[nobold]/4" "$s"
assert_contains "shows the clock" "01:5" "$s"
json_update "$EXAM_FILE" '.started_at = 0'
s=$(CKAD_EXAM_FILE="$EXAM_FILE" bash "$ROOT/ui/status.sh")
assert_contains "time up" "TIME UP" "$s"
rm -f "$EXAM_FILE"
s=$(CKAD_EXAM_FILE="$EXAM_FILE" CKAD_PRACTICE_FILE="$TEST_TMP/none" bash "$ROOT/ui/status.sh")
assert_contains "idle" "no task" "$s"

echo "rendering"
out=$(COLUMNS=40 render_markdown "$ROOT/scenarios/design-job/question.md" 40)
assert_contains "heading kept" "Run a parallel Job" "$out"
assert_contains "bullets rendered" "  • container name worker" "$out"
long=$(printf '%s\n' "$out" | awk 'length > 40' | wc -l | tr -d ' ')
assert_eq "wrapped to width" 0 "$long"
out=$(CKAD_PANEL_ONCE=1 COLUMNS=60 bash "$ROOT/ui/panel.sh" 2>&1 | sed 's/\x1b\[[0-9;?]*[a-zA-Z]//g')
assert_contains "panel welcome without a task" "CKAD SIMULATOR" "$out"
done_testing
