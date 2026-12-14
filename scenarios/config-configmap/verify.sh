#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin

expect 10 "ConfigMap literal keys" "debug on" jp cm-ns cm/app-settings '.data.LOG_LEVEL} {.data.FEATURE_X'
check_sh 15 "ConfigMap key app.properties matches the file" "diff <(kubectl -n cm-ns get cm app-settings -o jsonpath='{.data.app\.properties}') '$COURSE/app.properties'"
expect 10 "Pod is Ready" True jp cm-ns pod/settings-pod '.status.conditions[?(@.type=="Ready")].status'
expect 25 "Env LOG_LEVEL and FEATURE_X are set" "debug on" kubectl -n cm-ns exec settings-pod -- sh -c 'echo $LOG_LEVEL $FEATURE_X'
check 25 "/etc/app/app.properties holds the file" kubectl -n cm-ns exec settings-pod -- grep -q cache.size=256 /etc/app/app.properties
expect 15 "Only app.properties is mounted" "app.properties" kubectl -n cm-ns exec settings-pod -- ls /etc/app

finish
