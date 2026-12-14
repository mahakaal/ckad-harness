#!/usr/bin/env bash
# lib/scenario.sh - scenario catalogue, lifecycle (prepare/check/solve/reset),
# hints and practice state.
#
# A scenario is scenarios/<id>/ with:
#   task.json    metadata (required)   question.md (required)
#   solve.sh     reference solution     verify.sh   grader (lib/grade.sh)
#   setup.sh     optional: starting state, run after namespaces are created
#   cleanup.sh   optional: cluster-scoped leftovers; namespaces and the
#                course folder listed in task.json are removed by the harness

# ------------------------------------------------------------ catalogue ---

# All task.json files as one JSON array (cached for the process lifetime).
_CATALOG=''
catalog() {
  if [ -z "$_CATALOG" ]; then
    _CATALOG=$(find "$CKAD_SCENARIOS" -mindepth 2 -maxdepth 2 -name task.json -print0 \
      | sort -z | xargs -0 cat | jq -cs 'sort_by(.id)')
  fi
  printf '%s' "$_CATALOG"
}

scenario_exists() { [ -n "$1" ] && [ -f "$CKAD_SCENARIOS/$1/task.json" ]; }

# meta <id> <jq-filter> - a field of the scenario's task.json.
meta() { jq -r "$2 // empty" "$CKAD_SCENARIOS/$1/task.json"; }

scenario_ids() { catalog | jq -r '.[].id'; }

# resolve_scenario <query> - exact id, unique prefix or unique substring.
resolve_scenario() {
  local q="$1" matches
  [ -n "$q" ] || { err "No scenario given."; return 1; }
  if scenario_exists "$q"; then printf '%s' "$q"; return 0; fi
  # "job" -> design-job (exact topic name) before design-cronjob (substring)
  mapfile -t matches < <(scenario_ids | grep -E -- "-$q\$" || true)
  if [ "${#matches[@]}" -eq 1 ]; then printf '%s' "${matches[0]}"; return 0; fi
  mapfile -t matches < <(scenario_ids | grep -F -- "$q" | grep -E -- "^$q" || true)
  [ "${#matches[@]}" -eq 0 ] && mapfile -t matches < <(scenario_ids | grep -F -- "$q" || true)
  if [ "${#matches[@]}" -eq 1 ]; then printf '%s' "${matches[0]}"; return 0; fi
  if [ "${#matches[@]}" -eq 0 ]; then
    err "No scenario matches '$q'. Try: ckad list"
  else
    err "'$q' matches ${#matches[@]} scenarios:"
    printf '    %s\n' "${matches[@]}" >&2
  fi
  return 1
}

# random_scenario [domain] - a random id, preferring ones not yet passed.
random_scenario() {
  local domain="${1:-}" passed
  passed=$(best_scores | jq -c '[to_entries[] | select(.value >= 100) | .key]')
  catalog | jq -r --arg d "$domain" --argjson passed "$passed" '
    [ .[] | select($d == "" or .domain == $d) ] as $all
    | ([ $all[] | select(.id as $i | $passed | index($i) | not) ] | if length > 0 then . else $all end)
    | .[].id' | shuf -n 1
}

# ------------------------------------------------------------- history ---

record_result() {
  local id="$1" mode="$2" json="$3"
  jq -cn --arg id "$id" --arg mode "$mode" --argjson ts "$(date +%s)" --argjson r "$json" \
    '{ts: $ts, id: $id, mode: $mode, earned: $r.earned_points, total: $r.total_points}' \
    >> "$HISTORY_FILE"
}

# best_scores - {"<id>": best percentage} over all recorded checks.
best_scores() {
  [ -s "$HISTORY_FILE" ] || { echo '{}'; return; }
  jq -cs 'map(select(.total > 0)) | group_by(.id)
          | map({key: .[0].id, value: (map(.earned * 100 / .total) | max | floor)})
          | from_entries' "$HISTORY_FILE"
}

# ------------------------------------------------------------- practice ---

practice_current() { [ -f "$PRACTICE_FILE" ] && jq -r '.id // empty' "$PRACTICE_FILE"; }
practice_set() { jq -n --arg id "$1" --argjson ts "$(date +%s)" '{id: $id, started_at: $ts}' > "$PRACTICE_FILE"; }
practice_clear() { rm -f "$PRACTICE_FILE"; }

# current_task_id - the exam's current task, otherwise the practice task.
current_task_id() {
  if exam_active; then exam_task_field "$(exam_current_index)" .id
  else practice_current; fi
}

# task_or_current <query?> - resolve an explicit argument or fall back to current.
task_or_current() {
  local id
  if [ -n "${1:-}" ]; then resolve_scenario "$1"; return; fi
  id=$(current_task_id)
  [ -n "$id" ] || { err "No current task. Start one with: ckad start <id>  (or ckad list)"; return 1; }
  printf '%s' "$id"
}

# ------------------------------------------------------------ lifecycle ---

_scenario_env() {
  export TASK_ID="$1" COURSE="$CKAD_COURSE_DIR/$1" CKAD_HOME CKAD_CLUSTER CKAD_COURSE_DIR
}

# _run_step <id> <step> - run an optional scenario script, logging its output.
_run_step() {
  local id="$1" step="$2" script="$CKAD_SCENARIOS/$1/$2.sh"
  [ -f "$script" ] || return 0
  ( _scenario_env "$id"; cd "$CKAD_SCENARIOS/$id" && bash "$script" ) >>"$LOG_DIR/$id.log" 2>&1
}

# scenario_cleanup_many <id...> - remove artifacts of several scenarios at once
# (a single namespace deletion is much faster than one per scenario).
scenario_cleanup_many() {
  local id namespaces=()
  for id in "$@"; do
    _run_step "$id" cleanup || true
    mapfile -t -O "${#namespaces[@]}" namespaces < <(meta "$id" '.namespaces[]?')
    rm -rf "${CKAD_COURSE_DIR:?}/$id"
  done
  if [ "${#namespaces[@]}" -gt 0 ]; then
    # Pods such as `sleep` ignore SIGTERM and would hold each namespace for the
    # full 30s grace period: remove them immediately first.
    local ns
    for ns in "${namespaces[@]}"; do
      kubectl -n "$ns" delete pods --all --grace-period=0 --force --wait=false >/dev/null 2>&1 &
    done
    wait
    kubectl delete namespace "${namespaces[@]}" --ignore-not-found --wait=true --timeout=180s \
      >>"$LOG_DIR/cleanup.log" 2>&1 || true
  fi
}

# scenario_prepare <id> - create namespaces and course folder, run setup.sh.
scenario_prepare() {
  local id="$1" ns
  : > "$LOG_DIR/$id.log"
  while IFS= read -r ns; do
    [ -n "$ns" ] && kubectl create namespace "$ns" >>"$LOG_DIR/$id.log" 2>&1
  done < <(meta "$id" '.namespaces[]?')
  mkdir -p "$CKAD_COURSE_DIR/$id"
  _run_step "$id" setup
}

# scenario_grade <id> - run verify.sh, print its JSON.
scenario_grade() {
  local id="$1" out
  out=$( _scenario_env "$id"; cd "$CKAD_SCENARIOS/$id" && bash ./verify.sh 2>>"$LOG_DIR/$id.log" )
  if ! jq -e '.total_points' >/dev/null 2>&1 <<<"$out"; then
    out=$(jq -cn --arg t "$id" '{task: $t, total_points: 100, earned_points: 0,
      checks: [{name: "Grader ran", points: 100, passed: false, reason: "verify.sh produced no report (see logs)"}]}')
  fi
  printf '%s\n' "$out"
}

scenario_solve() { _run_step "$1" solve; }

# ------------------------------------------------------------- display ---

# print_task_header <id> [label]
print_task_header() {
  local id="$1" label="${2:-}" title domain diff minutes
  title=$(meta "$id" .title); domain=$(meta "$id" .domain)
  diff=$(meta "$id" .difficulty); minutes=$(meta "$id" .minutes)
  printf '%s%s%s%s\n' "$C_BOLD" "${label:+$label  }" "$title" "$C_RESET"
  printf '%s%s · %s · ~%s min · %s%s\n' "$C_GREY" "$id" "$(domain_label "$domain")" "${minutes:-?}" "${diff:-?}" "$C_RESET"
}

print_question() {
  local id="$1"
  render_markdown "$CKAD_SCENARIOS/$id/question.md" "$(term_cols)"
}

# print_grade <json> - human-readable grade report.
print_grade() {
  local json="$1" earned total pct name points passed reason mark colour
  earned=$(jq -r .earned_points <<<"$json"); total=$(jq -r .total_points <<<"$json")
  while IFS=$'\t' read -r passed points name reason; do
    if [ "$passed" = true ]; then mark="✔"; colour="$C_GREEN"; else mark="✘"; colour="$C_RED"; fi
    printf '  %s%s%s %-52s %s%3s pt%s\n' "$colour" "$mark" "$C_RESET" "${name:0:52}" "$C_GREY" "$points" "$C_RESET"
    [ "$passed" != true ] && [ -n "$reason" ] && printf '      %s↳ %s%s\n' "$C_GREY" "$reason" "$C_RESET"
  done < <(jq -r '.checks[] | [(.passed|tostring), (.points|tostring), .name, .reason] | @tsv' <<<"$json")
  pct=0; [ "$total" -gt 0 ] && pct=$((earned * 100 / total))
  if [ "$earned" -eq "$total" ]; then colour="$C_GREEN"; mark="PASSED"; else colour="$C_YELLOW"; mark="NOT YET"; fi
  [ "$earned" -eq 0 ] && colour="$C_RED"
  echo
  printf '  %sScore %s/%s%s  %s%s%s  %s%s%s\n' "$C_BOLD" "$earned" "$total" "$C_RESET" \
    "$colour" "$(bar "$earned" "$total" 24)" "$C_RESET" "$C_BOLD$colour" "$mark" "$C_RESET"
}

# ---------------------------------------------------------------- hints ---

hints_seen() { [ -f "$HINTS_FILE" ] && jq -r --arg id "$1" '.[$id] // 0' "$HINTS_FILE" || echo 0; }

hints_set() {
  [ -f "$HINTS_FILE" ] || echo '{}' > "$HINTS_FILE"
  json_update "$HINTS_FILE" '.[$id] = $n' --arg id "$1" --argjson n "$2"
}
