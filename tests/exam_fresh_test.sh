#!/usr/bin/env bash
# --fresh prefers scenarios not passed yet: tested on a fake catalogue.
source "$(dirname "$0")/lib.sh"
export CKAD_SCENARIOS="$TEST_TMP/scenarios"
for spec in a1:a b1:b b2:b c1:c d1:d; do
  id="design-${spec%%:*}"; topic="${spec##*:}"
  mkdir -p "$CKAD_SCENARIOS/$id"
  jq -n --arg id "$id" --arg t "$topic" '{id: $id, title: $id, domain: "design", topic: $t, difficulty: "easy", weight: 4, minutes: 5, namespaces: [], hints: ["h"]}' > "$CKAD_SCENARIOS/$id/task.json"
done
source "$ROOT/lib/core.sh"; source "$ROOT/lib/render.sh"; source "$ROOT/lib/scenario.sh"; source "$ROOT/lib/exam.sh"
# passed: a1, b1, c1  -> unpassed: b2 (topic b), d1 (topic d)
for id in design-a1 design-b1 design-c1; do echo "{\"ts\":1,\"id\":\"$id\",\"mode\":\"practice\",\"earned\":100,\"total\":100}" >> "$HISTORY_FILE"; done

echo "exam --fresh"
ok_runs=0
for i in $(seq 1 10); do
  got=$(EXAM_FRESH=1 exam_pick 2 design | sort | tr '\n' ' ')
  [ "$got" = "design-b2 design-d1 " ] && ok_runs=$((ok_runs + 1))
done
assert_eq "fresh picks the unpassed variants (10/10 runs)" 10 "$ok_runs"
mapfile -t picked < <(EXAM_FRESH=1 exam_pick 4 design)
assert_eq "one scenario per topic" 4 "$(printf '%s\n' "${picked[@]}" | sort -u | wc -l | tr -d ' ')"
got=$(EXAM_FRESH=1 exam_pick 4 design | grep -c 'design-b')
assert_eq "topic b represented once, by b2" 1 "$got"
assert_ok "topic b uses the unpassed b2" bash -c "EXAM_FRESH=1 CKAD_SCENARIOS='$CKAD_SCENARIOS' bash -c 'source $ROOT/lib/core.sh; source $ROOT/lib/render.sh; source $ROOT/lib/scenario.sh; source $ROOT/lib/exam.sh; exam_pick 4 design' | grep -qx design-b2"
done_testing
