#!/usr/bin/env bash
# tests/run.sh - offline test suite (no cluster needed). Run inside the
# container with ./sim test, or directly with bash >= 4 and GNU coreutils.
cd "$(dirname "$0")" || exit 1
failed=0
for t in ./*_test.sh; do
  printf '\n\033[1m%s\033[0m\n' "${t#./}"
  bash "$t" || failed=$((failed + 1))
done
echo
if [ "$failed" -eq 0 ]; then printf '\033[32mAll test files passed.\033[0m\n'; else printf '\033[31m%s test file(s) failed.\033[0m\n' "$failed"; exit 1; fi
