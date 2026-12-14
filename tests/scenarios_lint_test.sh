#!/usr/bin/env bash
# Static checks over every scenario: metadata, files, syntax, points, namespaces.
source "$(dirname "$0")/lib.sh"
source "$ROOT/lib/core.sh"

echo "scenario lint"
declare -A seen_ns
for dir in "$ROOT"/scenarios/*/; do
  id=$(basename "$dir")
  problems=()
  for f in task.json question.md solve.sh verify.sh; do [ -f "$dir/$f" ] || problems+=("missing $f"); done
  for f in "$dir"*; do
    case "$(basename "$f")" in task.json|question.md|setup.sh|solve.sh|verify.sh|cleanup.sh) ;; *) problems+=("unexpected file $(basename "$f")") ;; esac
  done
  if jq -e . "$dir/task.json" >/dev/null 2>&1; then
    [ "$(jq -r .id "$dir/task.json")" = "$id" ] || problems+=("task.json id != folder")
    domain=$(jq -r .domain "$dir/task.json")
    domain_ids | grep -qx "$domain" || problems+=("unknown domain $domain")
    for k in title difficulty weight minutes; do jq -e ".$k" "$dir/task.json" >/dev/null || problems+=("no $k"); done
    jq -e '.difficulty | IN("easy","medium","hard")' "$dir/task.json" >/dev/null || problems+=("bad difficulty")
    jq -e '(.hints | length) > 0' "$dir/task.json" >/dev/null || problems+=("no hints")
    while IFS= read -r ns; do
      [ -n "${seen_ns[$ns]:-}" ] && problems+=("namespace $ns also used by ${seen_ns[$ns]}")
      seen_ns[$ns]=$id
    done < <(jq -r '.namespaces[]?' "$dir/task.json")
  else
    problems+=("task.json is not valid JSON")
  fi
  for s in "$dir"*.sh; do bash -n "$s" 2>/dev/null || problems+=("syntax error in $(basename "$s")"); done
  grep -q 'lib/grade.sh' "$dir/verify.sh" && grep -q '^finish' "$dir/verify.sh" || problems+=("verify.sh must source grade.sh and call finish")
  points=$(grep -E '^(check|check_sh|expect|expect_match)[[:space:]]+[0-9]+' "$dir/verify.sh" | awk '{s += $2} END {print s + 0}')
  [ "$points" = 100 ] || problems+=("points sum to $points, not 100")
  grep -q '^# ' "$dir/question.md" || problems+=("question.md needs a '# Title'")
  if [ "${#problems[@]}" -eq 0 ]; then pass "$id"; else fail "$id" "$(IFS='; '; echo "${problems[*]}")"; fi
done

total=$(ls -d "$ROOT"/scenarios/*/ | wc -l)
for d in $(domain_ids); do
  n=$(grep -l "\"domain\": \"$d\"" "$ROOT"/scenarios/*/task.json | wc -l)
  [ "$n" -ge 4 ] && pass "domain $d has $n scenarios" || fail "domain $d has only $n scenarios"
done
echo "  ($total scenarios)"
done_testing
