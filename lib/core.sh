#!/usr/bin/env bash
# lib/core.sh - paths, colours and small UI helpers shared by every module.
# Sourced, never executed. Requires bash >= 4 (associative arrays, mapfile).

if [ -z "${BASH_VERSINFO:-}" ] || [ "${BASH_VERSINFO[0]}" -lt 4 ]; then
  echo "ckad-harness needs bash >= 4 (macOS: run it inside the container, or 'brew install bash')." >&2
  exit 1
fi

CKAD_HOME="${CKAD_HOME:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
CKAD_SCENARIOS="${CKAD_SCENARIOS:-$CKAD_HOME/scenarios}"
CKAD_CLUSTER="${CKAD_CLUSTER:-ckad-sim}"
CKAD_CONTEXT="kind-${CKAD_CLUSTER}"
CKAD_K8S_VERSION="${CKAD_K8S_VERSION:-v1.35.8}"
CKAD_COURSE_DIR="${CKAD_COURSE_DIR:-/opt/course}"
CKAD_PASS_THRESHOLD="${CKAD_PASS_THRESHOLD:-66}"

# State lives on a Docker volume inside the container; fall back to $HOME when
# the global directory is not writable (host use, tests).
CKAD_STATE_DIR="${CKAD_STATE_DIR:-/var/lib/ckad}"
if ! mkdir -p "$CKAD_STATE_DIR" 2>/dev/null || [ ! -w "$CKAD_STATE_DIR" ]; then
  CKAD_STATE_DIR="$HOME/.ckad"
  mkdir -p "$CKAD_STATE_DIR"
fi
EXAM_FILE="${CKAD_EXAM_FILE:-$CKAD_STATE_DIR/exam.json}"
PRACTICE_FILE="${CKAD_PRACTICE_FILE:-$CKAD_STATE_DIR/practice.json}"
HISTORY_FILE="${CKAD_HISTORY_FILE:-$CKAD_STATE_DIR/history.jsonl}"
EXAMS_FILE="${CKAD_EXAMS_FILE:-$CKAD_STATE_DIR/exams.jsonl}"
HINTS_FILE="${CKAD_HINTS_FILE:-$CKAD_STATE_DIR/hints.json}"
LOG_DIR="$CKAD_STATE_DIR/logs"
CKAD_REPORTS_DIR="${CKAD_REPORTS_DIR:-$CKAD_STATE_DIR/reports}"
mkdir -p "$LOG_DIR"

# CKAD curriculum domains: id|weight|label. Order is the curriculum order.
CKAD_DOMAINS=(
  "design|20|Application Design and Build"
  "deploy|20|Application Deployment"
  "observe|15|Application Observability and Maintenance"
  "config|25|Application Environment, Configuration and Security"
  "network|20|Services and Networking"
)

domain_ids()    { local d; for d in "${CKAD_DOMAINS[@]}"; do printf '%s\n' "${d%%|*}"; done; }
domain_weight() { local d; for d in "${CKAD_DOMAINS[@]}"; do [ "${d%%|*}" = "$1" ] && { d=${d#*|}; printf '%s' "${d%%|*}"; return; }; done; printf 0; }
domain_label()  { local d; for d in "${CKAD_DOMAINS[@]}"; do [ "${d%%|*}" = "$1" ] && { printf '%s' "${d##*|}"; return; }; done; printf '%s' "$1"; }

# ---------------------------------------------------------------- colours ---
if [ -t 1 ] && [ -z "${NO_COLOR:-}" ] || [ -n "${CKAD_FORCE_COLOR:-}" ]; then
  C_RESET=$'\033[0m'; C_BOLD=$'\033[1m'; C_DIM=$'\033[2m'; C_ITAL=$'\033[3m'
  C_RED=$'\033[31m'; C_GREEN=$'\033[32m'; C_YELLOW=$'\033[33m'
  C_BLUE=$'\033[34m'; C_MAGENTA=$'\033[35m'; C_CYAN=$'\033[36m'; C_GREY=$'\033[90m'
else
  C_RESET=''; C_BOLD=''; C_DIM=''; C_ITAL=''; C_RED=''; C_GREEN=''; C_YELLOW=''
  C_BLUE=''; C_MAGENTA=''; C_CYAN=''; C_GREY=''
fi

info()  { printf '%s›%s %s\n' "$C_CYAN" "$C_RESET" "$*"; }
ok()    { printf '%s✔%s %s\n' "$C_GREEN" "$C_RESET" "$*"; }
warn()  { printf '%s!%s %s\n' "$C_YELLOW" "$C_RESET" "$*" >&2; }
err()   { printf '%s✘%s %s\n' "$C_RED" "$C_RESET" "$*" >&2; }
die()   { err "$*"; exit 1; }

# hr [width] - a dim horizontal rule.
hr() {
  local w="${1:-$(term_cols)}"
  printf '%s%s%s\n' "$C_GREY" "$(printf '─%.0s' $(seq 1 "$w"))" "$C_RESET"
}

term_cols() {
  local c="${COLUMNS:-}"
  [[ "$c" =~ ^[0-9]+$ ]] || c=$(tput cols 2>/dev/null || echo 80)
  [[ "$c" =~ ^[0-9]+$ ]] && [ "$c" -gt 0 ] || c=80
  printf '%s' "$c"
}

# bar <earned> <max> <width> - a progress bar such as ███████░░░.
bar() {
  local earned="$1" max="$2" width="${3:-20}" filled i out=''
  [ "$max" -gt 0 ] || max=1
  filled=$(( earned * width / max ))
  for ((i = 0; i < width; i++)); do
    if [ "$i" -lt "$filled" ]; then out+='█'; else out+='░'; fi
  done
  printf '%s' "$out"
}

# fmt_clock <seconds> - HH:MM:SS
fmt_clock() {
  local s="$1"
  [ "$s" -lt 0 ] && s=0
  printf '%02d:%02d:%02d' $((s / 3600)) $(((s % 3600) / 60)) $((s % 60))
}

confirm() {
  local prompt="$1" answer
  [ -t 0 ] || return 1
  read -r -p "$prompt [y/N] " answer || return 1
  [[ "$answer" =~ ^[YySs]$ ]]
}

# Atomically rewrite a JSON file with a jq filter: json_update file filter [jq args...]
json_update() {
  local file="$1" filter="$2" tmp
  shift 2
  tmp=$(mktemp "${file}.XXXXXX")
  if jq "$@" "$filter" "$file" > "$tmp"; then
    mv -f "$tmp" "$file"
  else
    rm -f "$tmp"
    return 1
  fi
}

in_container() { [ -f /.dockerenv ] || [ -n "${CKAD_IN_CONTAINER:-}" ]; }
