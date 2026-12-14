#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin

NS=design-cronjob-suspend
expect 20 "CronJob is suspended" true jp $NS cronjob/log-rotate .spec.suspend
expect 15 "schedule is '30 2 * * *'" "30 2 * * *" jp $NS cronjob/log-rotate .spec.schedule
expect 15 "timeZone is Europe/Rome" Europe/Rome jp $NS cronjob/log-rotate .spec.timeZone
expect 15 "startingDeadlineSeconds is 120" 120 jp $NS cronjob/log-rotate .spec.startingDeadlineSeconds
expect 15 "history limits: 2 successful, 4 failed" "2 4" jp $NS cronjob/log-rotate '.spec.successfulJobsHistoryLimit} {.spec.failedJobsHistoryLimit'
check_sh 10 "No Jobs owned by log-rotate remain (with the CronJob suspended)" "
  [ \"\$(kubectl -n $NS get cronjob log-rotate -o jsonpath='{.spec.suspend}')\" = true ] &&
  kubectl -n $NS get jobs -o json | jq -e '[.items[] | select(.metadata.deletionTimestamp == null)
    | select(any(.metadata.ownerReferences[]?; .kind == \"CronJob\" and .name == \"log-rotate\"))] | length == 0' >/dev/null"
check_sh 10 "Image and command unchanged" "
  kubectl -n $NS get cronjob log-rotate -o json | jq -e '.spec.suspend == true and
    (.spec.jobTemplate.spec.template.spec.containers[0] | .image == \"busybox:1.36\" and (.command | join(\" \")) == \"sh -c echo rotating logs; sleep 5\")' >/dev/null"

finish
