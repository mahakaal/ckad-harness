#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin

NS=design-job-fix
expect 15 "backoffLimit is 2" 2 jp $NS job/db-migrate .spec.backoffLimit
expect 15 "ttlSecondsAfterFinished is 600" 600 jp $NS job/db-migrate .spec.ttlSecondsAfterFinished
expect 30 "Job db-migrate completed" "True 1" jp $NS job/db-migrate '.status.conditions[?(@.type=="Complete")].status} {.status.succeeded'
check_sh 10 "Completed Job has no failed pods, container migrate on busybox:1.36" "
  kubectl -n $NS get job db-migrate -o json | jq -e '(.status.succeeded == 1) and ((.status.failed // 0) == 0)
    and (.spec.template.spec.containers[0].name == \"migrate\") and (.spec.template.spec.containers[0].image == \"busybox:1.36\")' >/dev/null"
check_sh 30 "Pod log is 'schema v42 applied'" "
  pod=\$(kubectl -n $NS get pods -l job-name=db-migrate -o json | jq -r '[.items[] | select(.status.phase == \"Succeeded\")][0].metadata.name // empty')
  [ -n \"\$pod\" ] && kubectl -n $NS logs \"\$pod\" | grep -qx 'schema v42 applied'"

finish
