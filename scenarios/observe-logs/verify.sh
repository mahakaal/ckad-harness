#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin

expect 40 "pod.txt names the crashing pod" worker-b cat "$COURSE/pod.txt"
expect 60 "error.txt has the full ERROR line" "ERROR [payments] connection to db:5432 refused (code=E4711)" cat "$COURSE/error.txt"

finish
