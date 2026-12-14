#!/usr/bin/env bash
# tests/lib.sh - tiny assertion helpers for the offline test suite.
set -uo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TESTS_FAILED=0
TESTS_RUN=0

pass() { TESTS_RUN=$((TESTS_RUN + 1)); printf '  \033[32m✔\033[0m %s\n' "$1"; }
fail() { TESTS_RUN=$((TESTS_RUN + 1)); TESTS_FAILED=$((TESTS_FAILED + 1)); printf '  \033[31m✘\033[0m %s\n' "$1"; [ -n "${2:-}" ] && printf '      %s\n' "$2"; }

assert_eq() { # assert_eq <name> <expected> <actual>
  if [ "$2" = "$3" ]; then pass "$1"; else fail "$1" "expected: $2 | actual: $3"; fi
}
assert_contains() { # assert_contains <name> <needle> <haystack>
  if printf '%s' "$3" | grep -qF -- "$2"; then pass "$1"; else fail "$1" "missing '$2' in: $(printf '%s' "$3" | head -c 300)"; fi
}
assert_ok()   { local n="$1"; shift; if "$@" >/dev/null 2>&1; then pass "$n"; else fail "$n" "command failed: $*"; fi; }
assert_fail() { local n="$1"; shift; if "$@" >/dev/null 2>&1; then fail "$n" "command succeeded: $*"; else pass "$n"; fi; }

# Isolated state for every test file.
TEST_TMP=$(mktemp -d)
trap 'rm -rf "$TEST_TMP"' EXIT
export CKAD_STATE_DIR="$TEST_TMP/state" CKAD_COURSE_DIR="$TEST_TMP/course" NO_COLOR=1
mkdir -p "$CKAD_STATE_DIR" "$CKAD_COURSE_DIR"

done_testing() {
  [ "$TESTS_FAILED" -eq 0 ] || exit 1
}
