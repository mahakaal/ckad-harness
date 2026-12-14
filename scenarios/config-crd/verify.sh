#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin

expect 35 "Backup nightly has the right spec" "0 2 * * * 7" jp crd-ns backups.data.ckad.io/nightly '.spec.schedule} {.spec.retentionDays'
check_sh 30 "Backup obsolete deleted" "! kubectl -n crd-ns get backups.data.ckad.io obsolete >/dev/null 2>&1"
expect 35 "shortname.txt is bkp" bkp cat "$COURSE/shortname.txt"

finish
