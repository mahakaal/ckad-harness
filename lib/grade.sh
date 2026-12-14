#!/usr/bin/env bash
# lib/grade.sh - assertion library for verify.sh.
#
#   source "$(dirname "$0")/../../lib/grade.sh"
#   begin
#   check        10 "Namespace exists"     kubectl get ns web
#   expect       20 "Three replicas"   3   jp web deploy/api .spec.replicas
#   expect_match 10 "Uses nginx 1.26" '^nginx:1\.26$' jp web deploy/api '.spec.template.spec.containers[0].image'
#   check_sh     10 "Pipeline check"       'kubectl -n web get pods | grep -q Running'
#   finish
#
# Commands are run as argument vectors (no eval), each with a timeout. finish
# prints the JSON report and exits 0 only when every point was earned:
#   {"task": id, "total_points": N, "earned_points": N,
#    "checks": [{"name", "points", "passed", "reason"}]}

source "$(dirname "$0")/../../lib/kit.sh"

GRADE_TIMEOUT="${GRADE_TIMEOUT:-60}"
_G_TOTAL=0
_G_EARNED=0
_G_CHECKS=()

begin() {
  _G_TOTAL=0; _G_EARNED=0; _G_CHECKS=()
  [ -n "${1:-}" ] && TASK_ID="$1"
  return 0
}

_record() {
  local passed="$1" points="$2" name="$3" reason="$4"
  _G_TOTAL=$((_G_TOTAL + points))
  [ "$passed" = true ] && _G_EARNED=$((_G_EARNED + points))
  _G_CHECKS+=("$(jq -cn --arg n "$name" --argjson p "$points" --argjson ok "$passed" --arg r "$reason" \
    '{name: $n, points: $p, passed: $ok, reason: $r}')")
}

_short() {
  # Last meaningful output line, trimmed for display.
  local s
  s=$(printf '%s' "$1" | sed '/^[[:space:]]*$/d' | tail -n 1 | tr -d '\r')
  [ "${#s}" -gt 110 ] && s="${s:0:107}..."
  printf '%s' "$s"
}

# Shell functions (jp, can_i, probe...) cannot be run by `timeout`; they run
# directly and rely on their own kubectl timeouts.
_run() {
  if declare -F "$1" >/dev/null; then "$@"
  else timeout "$GRADE_TIMEOUT" "$@"; fi
}

# check <points> <name> <cmd...> - passes when the command exits 0.
check() {
  local points="$1" name="$2" out; shift 2
  if out=$(_run "$@" 2>&1); then _record true "$points" "$name" ""
  else _record false "$points" "$name" "$(_short "$out")"; fi
}

# check_sh <points> <name> <shell-snippet> - for pipelines.
check_sh() {
  local points="$1" name="$2" out
  if out=$(_run bash -c "$3" 2>&1); then _record true "$points" "$name" ""
  else _record false "$points" "$name" "$(_short "$out")"; fi
}

# expect <points> <name> <expected> <cmd...> - command output equals expected.
expect() {
  local points="$1" name="$2" want="$3" got; shift 3
  got=$(_run "$@" 2>/dev/null | sed -e 's/[[:space:]]*$//')
  if [ "$got" = "$want" ]; then _record true "$points" "$name" ""
  else _record false "$points" "$name" "expected '$want', got '$(_short "$got")'"; fi
}

# expect_match <points> <name> <extended-regex> <cmd...>
expect_match() {
  local points="$1" name="$2" re="$3" got; shift 3
  got=$(_run "$@" 2>/dev/null)
  if printf '%s' "$got" | grep -Eq -- "$re"; then _record true "$points" "$name" ""
  else _record false "$points" "$name" "expected /$re/, got '$(_short "$got")'"; fi
}

# jp <ns|-> <kind/name> <jsonpath-without-braces>
#   jp web deploy/api .spec.replicas  ->  kubectl -n web get deploy/api -o jsonpath='{.spec.replicas}'
# Use "-" as namespace for cluster-scoped objects.
jp() {
  local ns="$1" obj="$2" path="$3"
  if [ "$ns" = "-" ]; then kubectl get "$obj" -o "jsonpath={$path}"
  else kubectl -n "$ns" get "$obj" -o "jsonpath={$path}"; fi
}

# jq_obj <ns|-> <kind/name> <jq-filter> - like jp but with jq (-e: false/null fail).
jq_obj() {
  local ns="$1" obj="$2" filter="$3"
  if [ "$ns" = "-" ]; then kubectl get "$obj" -o json | jq -er "$filter"
  else kubectl -n "$ns" get "$obj" -o json | jq -er "$filter"; fi
}

# can_i <ns> <serviceaccount> <verb> <resource> - RBAC check.
can_i() {
  [ "$(kubectl auth can-i "$3" "$4" -n "$1" --as="system:serviceaccount:$1:$2" 2>/dev/null)" = yes ]
}

finish() {
  local checks
  checks=$(printf '%s\n' "${_G_CHECKS[@]}" | jq -cs '.')
  jq -n --arg t "$TASK_ID" --argjson total "$_G_TOTAL" --argjson earned "$_G_EARNED" \
    --argjson checks "$checks" \
    '{task: $t, total_points: $total, earned_points: $earned, checks: $checks}'
  [ "$_G_TOTAL" -gt 0 ] && [ "$_G_EARNED" -eq "$_G_TOTAL" ]
  exit $?
}
export -f jp jq_obj can_i
