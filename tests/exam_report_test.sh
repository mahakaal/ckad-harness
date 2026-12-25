#!/usr/bin/env bash
# Markdown exam reports: written by `ckad exam end`, or later from the history.
source "$(dirname "$0")/lib.sh"
export CKAD_REPORTS_DIR="$TEST_TMP/reports" TZ=Europe/Rome
source "$ROOT/lib/core.sh"
source "$ROOT/lib/render.sh"
source "$ROOT/lib/scenario.sh"
source "$ROOT/lib/report.sh"
source "$ROOT/lib/exam.sh"

# No cluster: grade from canned results.
scenario_grade() {
  case "$1" in
    design-job) echo '{"task":"design-job","total_points":100,"earned_points":100,"checks":[{"name":"ok","points":100,"passed":true,"reason":""}]}' ;;
    *) echo '{"task":"'"$1"'","total_points":100,"earned_points":25,"checks":[{"name":"ok","points":25,"passed":true,"reason":""},{"name":"a|b <x>","points":75,"passed":false,"reason":"expected `4`, got | 1"}]}' ;;
  esac
}
scenario_cleanup_many() { :; }
new_exam() {
  jq -n --argjson s "$(($(date +%s) - 600))" '{active: true, phase: "running", assist: false, started_at: $s,
    duration_seconds: 7200, paused_at: null, paused_seconds: 0, current: 1, tasks: [
      {index: 1, id: "design-job", domain: "design", title: "Job", weight: 4, flagged: false, visited: true},
      {index: 2, id: "network-dns", domain: "network", title: "Small", weight: 2, flagged: false, visited: true},
      {index: 3, id: "config-rbac", domain: "config", title: "Big | pipe", weight: 8, flagged: true, visited: true}]}' > "$EXAM_FILE"
}

echo "report at exam end"
new_exam
out=$(exam_end --yes 2>&1)
files=("$CKAD_REPORTS_DIR"/*.md)
assert_eq "one file" 1 "${#files[@]}"
stamp=$(date -d "@$(jq -r .finished_at "$EXAMS_FILE")" '+%Y-%m-%d_%H-%M')
assert_eq "named after the local date and time" "ckad-$stamp.md" "${files[0]##*/}"
assert_contains "path shown" "ckad-$stamp.md" "$out"
md=$(cat "${files[0]}")
assert_contains "score and verdict" "**46.4%: non superato** (soglia 66%)" "$md"
assert_contains "domain label" "| Application Design and Build | 100% |" "$md"
assert_contains "pipes escaped in tables" '| 3 | Big \| pipe | `config-rbac` | config | 8% | 25% | ⚑ |' "$md"
assert_contains "missed check with reason" "- a\\|b \\<x\\> (75 pt): \`expected '4', got | 1\`" "$md"
assert_eq "heaviest loss first, passed task left out" "3 2" "$(grep -oP '^### \K\d+' "${files[0]}" | paste -sd' ')"

echo "reports from the history"
rm -f "$CKAD_REPORTS_DIR"/*.md
jq -c '.finished_at = 1798207800' "$EXAMS_FILE" > "$TEST_TMP/old"
cat "$EXAMS_FILE" >> "$TEST_TMP/old"; cp "$TEST_TMP/old" "$EXAMS_FILE"
bash "$ROOT/ckad" exam report --save >/dev/null
assert_eq "--save writes the last exam" "ckad-$stamp.md" "$(ls "$CKAD_REPORTS_DIR")"
bash "$ROOT/ckad" exam report --save-all >/dev/null
assert_eq "--save-all writes every exam" 2 "$(ls "$CKAD_REPORTS_DIR" | wc -l | tr -d ' ')"
assert_ok "old exam keeps its own date" test -f "$CKAD_REPORTS_DIR/ckad-$(date -d @1798207800 '+%Y-%m-%d_%H-%M').md"
assert_fail "unknown option rejected" bash "$ROOT/ckad" exam report --nope

echo "unwritable folder"
touch "$TEST_TMP/file"
new_exam
out=$(CKAD_REPORTS_DIR="$TEST_TMP/file/x"; exam_end --yes 2>&1); rc=$?
assert_eq "exam still ends" 0 "$rc"
assert_contains "warns" "Could not write the report" "$out"
assert_eq "result kept in the history" 3 "$(wc -l < "$EXAMS_FILE" | tr -d ' ')"
done_testing
