#!/usr/bin/env bash
# lib/exam.sh - mock exam lifecycle.
#
# exam.json:
# { "active": true, "phase": "preparing|running", "assist": false,
#   "started_at": 0, "duration_seconds": 7200, "paused_at": null,
#   "paused_seconds": 0, "current": 1,
#   "tasks": [{"index": 1, "id": "...", "domain": "...", "title": "...",
#              "weight": 6, "flagged": false, "visited": true}] }
#
# Unlike a per-switch reset, every task is prepared once at exam start, so
# moving between questions never wipes the candidate's work.

exam_active() { [ -f "$EXAM_FILE" ] && jq -e '.active == true' "$EXAM_FILE" >/dev/null 2>&1; }
exam_running() { exam_active && jq -e '.phase == "running"' "$EXAM_FILE" >/dev/null 2>&1; }
exam_current_index() { jq -r '.current' "$EXAM_FILE"; }
exam_total() { jq -r '.tasks | length' "$EXAM_FILE"; }
exam_task_field() { jq -r --argjson i "$1" ".tasks[] | select(.index == \$i) | $2" "$EXAM_FILE"; }
exam_assist() { jq -e '.assist == true' "$EXAM_FILE" >/dev/null 2>&1; }

require_exam() { exam_active || die "No exam in progress. Start one with: ckad exam start"; }

# exam_remaining - seconds left (negative once time is up).
exam_remaining() {
  jq -r --argjson now "$(date +%s)" '
    if .phase != "running" then .duration_seconds
    else .duration_seconds - (
      (if .paused_at then .paused_at else $now end) - .started_at - (.paused_seconds // 0))
    end | floor' "$EXAM_FILE"
}

# ----------------------------------------------------------- selection ---

# exam_pick <count> [domain...] - choose scenarios in proportion to the CKAD
# domain weights (largest-remainder method), at most one per topic, then shuffle.
exam_pick() {
  local count="$1"; shift
  local domains=("$@") d w sum=0 assigned=0 i
  [ "${#domains[@]}" -eq 0 ] && mapfile -t domains < <(domain_ids)
  declare -A want avail rem
  for d in "${domains[@]}"; do
    w=$(domain_weight "$d"); sum=$((sum + w))
    avail[$d]=$(catalog | jq --arg d "$d" '[.[] | select(.domain == $d) | (.topic // .id)] | unique | length')
  done
  [ "$sum" -gt 0 ] || { err "Unknown domain(s): ${domains[*]}"; return 1; }
  for d in "${domains[@]}"; do
    w=$(domain_weight "$d")
    want[$d]=$(( count * w / sum ))
    rem[$d]=$(( count * w % sum ))
    assigned=$((assigned + want[$d]))
  done
  # Hand out what is left to the largest remainders, then respect availability.
  while [ "$assigned" -lt "$count" ]; do
    local best='' bestrem=-1
    for d in "${domains[@]}"; do
      if [ "${rem[$d]}" -gt "$bestrem" ] && [ "${want[$d]}" -lt "${avail[$d]}" ]; then best=$d; bestrem=${rem[$d]}; fi
    done
    [ -n "$best" ] || break
    want[$best]=$(( want[$best] + 1 )); rem[$best]=-1; assigned=$((assigned + 1))
    # once every remainder is used, cycle through domains that still have room
    local any=false
    for d in "${domains[@]}"; do [ "${rem[$d]}" -ge 0 ] && any=true; done
    [ "$any" = false ] && for d in "${domains[@]}"; do rem[$d]=$(domain_weight "$d"); done
  done
  local passed='[]'
  [ "${EXAM_FRESH:-0}" = 1 ] && passed=$(best_scores | jq -c '[to_entries[] | select(.value >= 100) | .key]')
  for d in "${domains[@]}"; do
    [ "${want[$d]}" -gt "${avail[$d]}" ] && want[$d]=${avail[$d]}
    [ "${want[$d]}" -gt 0 ] || continue
    # One random scenario per topic, then a random subset of topics. With
    # EXAM_FRESH=1, variants not yet passed (3rd column 0) are preferred, and
    # so are topics that still have one; `sort -s` keeps the shuffle otherwise.
    catalog | jq -r --arg d "$d" --argjson passed "$passed" \
        '.[] | select(.domain == $d) | .id as $i | [(.topic // .id), .id, (if ($passed | index($i)) then 1 else 0 end)] | @tsv' \
      | shuf | { if [ "${EXAM_FRESH:-0}" = 1 ]; then sort -s -t$'\t' -k3,3n; else cat; fi; } \
      | awk -F'\t' '!seen[$1]++' \
      | { if [ "${EXAM_FRESH:-0}" = 1 ]; then sort -s -t$'\t' -k3,3n | head -n "${want[$d]}"; else shuf -n "${want[$d]}"; fi; } \
      | cut -f2
  done | shuf
}

# ------------------------------------------------------------ lifecycle ---

exam_start() {
  local count=16 duration=120 assist=false domains=() ids=() id
  while [ "$#" -gt 0 ]; do
    case "$1" in
      -n|--tasks) count="$2"; shift ;;
      -d|--duration) duration="$2"; shift ;;
      --domain) domains+=("$2"); shift ;;
      --assist) assist=true ;;
      --fresh) export EXAM_FRESH=1 ;;
      *) die "Unknown option '$1'. Usage: ckad exam start [--tasks N] [--duration MIN] [--domain D]... [--assist] [--fresh]" ;;
    esac
    shift
  done
  [[ "$count" =~ ^[1-9][0-9]*$ ]] || die "--tasks must be a positive number"
  [[ "$duration" =~ ^[1-9][0-9]*$ ]] || die "--duration must be a positive number of minutes"
  for id in "${domains[@]}"; do domain_ids | grep -qx "$id" || die "Unknown domain '$id'. Domains: $(domain_ids | tr '\n' ' ')"; done
  exam_active && die "An exam is already in progress. Finish it with 'ckad exam end' or drop it with 'ckad exam abort'."
  cluster_reachable || die "The cluster is not reachable. Run: ckad cluster up"

  mapfile -t ids < <(exam_pick "$count" "${domains[@]}")
  [ "${#ids[@]}" -gt 0 ] || die "No scenarios available for that selection."
  [ "${#ids[@]}" -lt "$count" ] && warn "Only ${#ids[@]} distinct topics available; the exam has ${#ids[@]} tasks."

  local tasks='[]' i=1
  for id in "${ids[@]}"; do
    tasks=$(jq -c --argjson i "$i" --arg id "$id" --arg d "$(meta "$id" .domain)" \
      --arg t "$(meta "$id" .title)" --argjson w "$(meta "$id" .weight)" \
      '. + [{index: $i, id: $id, domain: $d, title: $t, weight: $w, flagged: false, visited: ($i == 1)}]' <<<"$tasks")
    i=$((i + 1))
  done
  practice_clear
  jq -n --argjson tasks "$tasks" --argjson dur "$((duration * 60))" --argjson assist "$assist" \
    '{active: true, phase: "preparing", assist: $assist, started_at: null, duration_seconds: $dur,
      paused_at: null, paused_seconds: 0, current: 1, tasks: $tasks}' > "$EXAM_FILE"

  printf '\n%sCKAD mock exam%s · %s tasks · %s minutes%s\n\n' "$C_BOLD" "$C_RESET" "${#ids[@]}" "$duration" \
    "$([ "$assist" = true ] && printf ' · assist mode (check & hints on)')"
  prepare_tasks "${ids[@]}" || { warn "Some tasks failed to prepare; see $LOG_DIR. The exam continues."; }

  json_update "$EXAM_FILE" '.phase = "running" | .started_at = $now' --argjson now "$(date +%s)"
  echo
  ok "Timer started. Good luck!"
  printf '  %sNavigate: ckad next · ckad prev · ckad goto N · ckad flag   (tmux: Ctrl-b m for the menu)%s\n\n' "$C_GREY" "$C_RESET"
  exam_show_current
}

# prepare_tasks <id...> - clean leftovers, then run every setup in parallel.
prepare_tasks() {
  local ids=("$@") id pids=() failed=0 i n=${#ids[@]} done_count=0
  info "Cleaning previous state..."
  scenario_cleanup_many "${ids[@]}"
  info "Preparing $n task environments..."
  for id in "${ids[@]}"; do
    ( scenario_prepare "$id" ) &
    pids+=("$!")
  done
  for i in "${!pids[@]}"; do
    if wait "${pids[$i]}"; then
      done_count=$((done_count + 1))
      printf '  %s✔%s %-34s %s[%d/%d]%s\n' "$C_GREEN" "$C_RESET" "${ids[$i]}" "$C_GREY" "$done_count" "$n" "$C_RESET"
    else
      done_count=$((done_count + 1)); failed=1
      printf '  %s✘%s %-34s %ssetup failed, see %s%s\n' "$C_RED" "$C_RESET" "${ids[$i]}" "$C_GREY" "$LOG_DIR/${ids[$i]}.log" "$C_RESET"
    fi
  done
  return "$failed"
}

exam_show_current() {
  local idx id total flag=''
  idx=$(exam_current_index); total=$(exam_total); id=$(exam_task_field "$idx" .id)
  [ "$(exam_task_field "$idx" .flagged)" = true ] && flag="  ${C_YELLOW}⚑ flagged${C_RESET}"
  printf '%sQuestion %s of %s%s · weight %s%%%s\n' "$C_BOLD" "$idx" "$total" "$C_RESET" "$(exam_task_field "$idx" .weight)" "$flag"
  hr 60
  print_question "$id"
}

exam_goto() {
  require_exam
  local target="$1" total
  total=$(exam_total)
  [[ "$target" =~ ^[0-9]+$ ]] && [ "$target" -ge 1 ] && [ "$target" -le "$total" ] \
    || die "Question number must be between 1 and $total."
  json_update "$EXAM_FILE" '.current = $i | (.tasks[] | select(.index == $i)).visited = true' --argjson i "$target"
  [ "${CKAD_QUIET:-}" = 1 ] || exam_show_current
}

exam_step() {
  require_exam
  local idx total
  idx=$(exam_current_index); total=$(exam_total)
  idx=$(( (idx - 1 + $1 + total) % total + 1 ))
  exam_goto "$idx"
}

exam_flag() {
  require_exam
  local idx="${1:-$(exam_current_index)}" state
  json_update "$EXAM_FILE" '(.tasks[] | select(.index == $i)).flagged |= not' --argjson i "$idx"
  state=$(exam_task_field "$idx" .flagged)
  if [ "$state" = true ]; then ok "Question $idx flagged for review."; else ok "Question $idx unflagged."; fi
}

exam_pause() {
  require_exam
  jq -e '.paused_at' "$EXAM_FILE" >/dev/null && { info "Already paused."; return; }
  json_update "$EXAM_FILE" '.paused_at = $now' --argjson now "$(date +%s)"
  ok "Timer paused. Resume with: ckad exam resume"
}

exam_resume() {
  require_exam
  jq -e '.paused_at' "$EXAM_FILE" >/dev/null || { info "Not paused."; return; }
  json_update "$EXAM_FILE" '.paused_seconds += ($now - .paused_at) | .paused_at = null' --argjson now "$(date +%s)"
  ok "Timer resumed."
}

exam_toggle_pause() {
  if jq -e '.paused_at' "$EXAM_FILE" >/dev/null 2>&1; then exam_resume; else exam_pause; fi
}

exam_list() {
  require_exam
  local cur rem clock
  cur=$(exam_current_index); rem=$(exam_remaining)
  if [ "$rem" -le 0 ]; then clock="${C_RED}TIME UP${C_RESET}"; else clock=$(fmt_clock "$rem"); fi
  jq -e '.paused_at' "$EXAM_FILE" >/dev/null && clock+=" ${C_YELLOW}(paused)${C_RESET}"
  printf '%sCKAD mock exam%s · time left %s\n' "$C_BOLD" "$C_RESET" "$clock"
  hr 72
  jq -r '.tasks[] | [(.index|tostring), .id, .domain, (.weight|tostring), (.flagged|tostring), (.visited|tostring), .title] | @tsv' "$EXAM_FILE" |
  while IFS=$'\t' read -r i id domain weight flagged visited title; do
    local mark=' ' f=' ' v="$C_GREY"
    [ "$i" = "$cur" ] && mark="${C_CYAN}▶${C_RESET}"
    [ "$flagged" = true ] && f="${C_YELLOW}⚑${C_RESET}"
    [ "$visited" = true ] && v=''
    printf ' %s %s %s%2s. %-44s %-8s %2s%%%s\n' "$mark" "$f" "$v" "$i" "${title:0:44}" "$domain" "$weight" "$C_RESET"
  done
  hr 72
  printf '%s▶ current  ⚑ flagged  grey = not opened yet%s\n' "$C_GREY" "$C_RESET"
}

# exam_end [--yes] [--keep] - grade everything, print and store the report.
exam_end() {
  require_exam
  local yes=false keep=false
  for a in "$@"; do case "$a" in -y|--yes) yes=true ;; --keep) keep=true ;; esac; done
  if [ "$yes" != true ] && [ -t 0 ]; then
    confirm "End the exam and grade all tasks?" || { info "Exam continues."; return 0; }
  fi
  jq -e '.paused_at' "$EXAM_FILE" >/dev/null && exam_resume >/dev/null
  local now used tmpdir ids=() id i
  now=$(date +%s)
  used=$(jq -r --argjson now "$now" 'if .started_at then $now - .started_at - .paused_seconds else 0 end' "$EXAM_FILE")
  mapfile -t ids < <(jq -r '.tasks[].id' "$EXAM_FILE")
  tmpdir=$(mktemp -d)
  info "Grading ${#ids[@]} tasks..."
  for id in "${ids[@]}"; do ( scenario_grade "$id" > "$tmpdir/$id.json" ) & done
  wait

  local results='[]'
  for id in "${ids[@]}"; do
    results=$(jq -c --slurpfile r "$tmpdir/$id.json" '. + $r' <<<"$results")
    record_result "$id" exam "$(cat "$tmpdir/$id.json")"
  done
  rm -rf "$tmpdir"

  local report
  report=$(jq -c --argjson results "$results" --argjson ts "$now" --argjson used "$used" \
    --argjson threshold "$CKAD_PASS_THRESHOLD" '
    . as $exam
    | [ .tasks[] | . as $t | ($results[] | select(.task == $t.id)) as $r
        | $t + {earned: $r.earned_points, total: $r.total_points,
                pct: (if $r.total_points > 0 then $r.earned_points * 100 / $r.total_points else 0 end),
                missed: [ $r.checks[] | select(.passed | not) ]} ] as $tasks
    | ($tasks | map(.weight) | add) as $wsum
    | ($tasks | map(.pct * .weight) | add / $wsum) as $score
    | {finished_at: $ts, used_seconds: $used, duration_seconds: $exam.duration_seconds,
       score: ($score * 10 | round / 10), threshold: $threshold, passed: ($score >= $threshold),
       tasks: $tasks,
       domains: ($tasks | group_by(.domain)
                 | map({domain: .[0].domain,
                        score: ((map(.pct * .weight) | add) / (map(.weight) | add) | round)}))}' "$EXAM_FILE")
  printf '%s\n' "$report" >> "$EXAMS_FILE"
  rm -f "$EXAM_FILE"
  exam_print_report "$report"
  echo
  report_save_and_tell "$report" || true

  if [ "$keep" != true ]; then
    if [ "$yes" = true ] || ! [ -t 0 ] || confirm "Clean up the exam namespaces now?"; then
      info "Cleaning up..."; scenario_cleanup_many "${ids[@]}"; ok "Cluster cleaned."
    else
      info "Kept. Review your work, then run: ckad reset --all"
    fi
  fi
}

exam_abort() {
  require_exam
  confirm "Abort the exam without grading?" || [ "${1:-}" = --yes ] || return 0
  local ids=()
  mapfile -t ids < <(jq -r '.tasks[].id' "$EXAM_FILE")
  rm -f "$EXAM_FILE"
  info "Cleaning up..."; scenario_cleanup_many "${ids[@]}"
  ok "Exam aborted."
}

# exam_print_report <report-json>
exam_print_report() {
  local r="$1" score passed colour d s label
  score=$(jq -r .score <<<"$r"); passed=$(jq -r .passed <<<"$r")
  echo
  printf '%sCKAD mock exam · results%s   %s%s%s\n' "$C_BOLD" "$C_RESET" "$C_GREY" \
    "$(date -d "@$(jq -r .finished_at <<<"$r")" '+%Y-%m-%d %H:%M' 2>/dev/null || date '+%Y-%m-%d %H:%M')" "$C_RESET"
  hr 78
  printf '%s  #  %-40s %-8s %6s %7s%s\n' "$C_GREY" "Task" "Domain" "Weight" "Score" "$C_RESET"
  jq -r '.tasks[] | [(.index|tostring), .title, .domain, (.weight|tostring), (.pct|floor|tostring), (.flagged|tostring)] | @tsv' <<<"$r" |
  while IFS=$'\t' read -r i title domain weight pct flagged; do
    if [ "$pct" -ge 100 ]; then colour="$C_GREEN"; elif [ "$pct" -gt 0 ]; then colour="$C_YELLOW"; else colour="$C_RED"; fi
    printf '  %2s  %-40s %-8s %5s%% %s%6s%%%s %s\n' "$i" "${title:0:40}" "$domain" "$weight" "$colour" "$pct" "$C_RESET" \
      "$([ "$flagged" = true ] && printf '%s⚑%s' "$C_YELLOW" "$C_RESET")"
  done
  hr 78
  printf '%sBy domain%s\n' "$C_BOLD" "$C_RESET"
  while IFS=$'\t' read -r d s; do
    label=$(domain_label "$d")
    if [ "$s" -ge "$CKAD_PASS_THRESHOLD" ]; then colour="$C_GREEN"; else colour="$C_RED"; fi
    printf '  %-52s %s%s%s %3s%%\n' "${label:0:52}" "$colour" "$(bar "$s" 100 16)" "$C_RESET" "$s"
  done < <(jq -r '.domains[] | [.domain, (.score|tostring)] | @tsv' <<<"$r")
  hr 78
  if [ "$passed" = true ]; then colour="$C_GREEN"; label="PASSED"; else colour="$C_RED"; label="NOT PASSED"; fi
  printf '  %sTotal %s%%%s   %s%s%s (pass mark %s%%)   time used %s of %s\n' "$C_BOLD" "$score" "$C_RESET" \
    "$C_BOLD$colour" "$label" "$C_RESET" "$(jq -r .threshold <<<"$r")" \
    "$(fmt_clock "$(jq -r .used_seconds <<<"$r")")" "$(fmt_clock "$(jq -r .duration_seconds <<<"$r")")"

  if jq -e '[.tasks[].missed[]] | length > 0' >/dev/null <<<"$r"; then
    echo
    printf '%sWhat you missed%s\n' "$C_BOLD" "$C_RESET"
    local last=''
    while IFS=$'\t' read -r i id name reason; do
      [ "$id" != "$last" ] && printf '  %s%s. %s%s\n' "$C_BOLD" "$i" "$id" "$C_RESET"
      last="$id"
      printf '     %s✘%s %s%s\n' "$C_RED" "$C_RESET" "$name" "${reason:+ $C_GREY— $reason$C_RESET}"
    done < <(jq -r '.tasks[] | . as $t | .missed[] | [($t.index|tostring), $t.id, .name, .reason] | @tsv' <<<"$r")
    printf '\n  %sStudy a task again with: ckad start <id> · ckad solution <id>%s\n' "$C_GREY" "$C_RESET"
  fi
}

# exam_last_report [--save|--save-all] - print the last report, or write the
# Markdown file for the last exam / for every exam in the history.
exam_last_report() {
  [ -s "$EXAMS_FILE" ] || die "No exam has been completed yet."
  local r failed=0
  case "${1:-}" in
    '') ;;
    --save) report_save_and_tell "$(tail -n 1 "$EXAMS_FILE")"; return ;;
    --save-all)
      while IFS= read -r r; do report_save_and_tell "$r" || failed=1; done < "$EXAMS_FILE"
      return "$failed" ;;
    *) die "Usage: ckad exam report [--save|--save-all]" ;;
  esac
  exam_print_report "$(tail -n 1 "$EXAMS_FILE")"
}
