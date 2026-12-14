#!/usr/bin/env bash
# The grading library: JSON shape, points, reasons and exit codes.
source "$(dirname "$0")/lib.sh"

echo "grade library"
mkdir -p "$TEST_TMP/h/lib" "$TEST_TMP/h/scenarios/fake"
cp "$ROOT/lib/kit.sh" "$ROOT/lib/grade.sh" "$TEST_TMP/h/lib/"

cat > "$TEST_TMP/h/scenarios/fake/verify.sh" <<'EOF'
#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin
check        10 "true passes"       true
check        10 "false fails"       false
expect       20 "echo equals"   abc echo abc
expect       20 "echo differs"  abc echo xyz
expect_match 20 "regex matches" '^v[0-9]+$' echo v12
check_sh     20 "pipeline"      'printf "a\nb\n" | grep -q b'
finish
EOF
out=$(bash "$TEST_TMP/h/scenarios/fake/verify.sh"); rc=$?
assert_eq "exit code is 1 when points are missing" 1 "$rc"
assert_eq "task id from folder" fake "$(jq -r .task <<<"$out")"
assert_eq "total points" 100 "$(jq -r .total_points <<<"$out")"
assert_eq "earned points" 70 "$(jq -r .earned_points <<<"$out")"
assert_eq "six checks" 6 "$(jq '.checks | length' <<<"$out")"
assert_eq "reason for expect" "expected 'abc', got 'xyz'" "$(jq -r '.checks[3].reason' <<<"$out")"

cat > "$TEST_TMP/h/scenarios/fake/verify.sh" <<'EOF'
#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin
check 60 "a" true
expect 40 "b" "x y" echo "x y  "
finish
EOF
out=$(bash "$TEST_TMP/h/scenarios/fake/verify.sh"); rc=$?
assert_eq "exit code 0 at 100/100" 0 "$rc"
assert_eq "trailing spaces ignored by expect" 100 "$(jq -r .earned_points <<<"$out")"

cat > "$TEST_TMP/h/scenarios/fake/verify.sh" <<'EOF'
#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin
myfn() { echo hello; }
expect 100 "functions are callable" hello myfn
finish
EOF
out=$(bash "$TEST_TMP/h/scenarios/fake/verify.sh")
assert_eq "shell functions work as check commands" 100 "$(jq -r .earned_points <<<"$out")"

cat > "$TEST_TMP/h/scenarios/fake/verify.sh" <<'EOF'
#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin
check_sh 50 "kit helpers reachable from check_sh" 'declare -F probe_blocked >/dev/null && declare -F jp >/dev/null'
check_sh 50 "missing command is a failure" '! no_such_command_ckad'
finish
EOF
out=$(bash "$TEST_TMP/h/scenarios/fake/verify.sh")
assert_eq "helpers exported to check_sh" true "$(jq -r '.checks[0].passed' <<<"$out")"
done_testing
