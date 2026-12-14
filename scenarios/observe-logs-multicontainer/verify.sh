#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin

NS=observe-logs-multicontainer
F="$COURSE/auth.log"
check_sh 20 "auth.log exists and contains the auth log" "grep -q 'ERROR auth login denied user=mallory reason=locked' '$F'"
check_sh 15 "auth.log has no lines of the other containers" "[ -s '$F' ] && ! grep -Eq 'proxy|audit' '$F'"
check_sh 15 "auth.log is the complete auth log" "diff -q <(kubectl -n $NS logs gateway -c auth) '$F' >/dev/null"
expect   50 "proxy-warn-count.txt is 8" 8 bash -c "tr -d ' \n' < '$COURSE/proxy-warn-count.txt'"

finish
