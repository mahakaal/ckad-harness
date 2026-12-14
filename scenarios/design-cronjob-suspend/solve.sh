#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

NS=design-cronjob-suspend
# 1. suspend first, so no new Job appears while we edit
kubectl -n $NS patch cronjob log-rotate --type=merge -p '{"spec":{"suspend":true}}'
# 2-4. schedule, time zone, deadline and history limits (kubectl edit works as well)
kubectl -n $NS patch cronjob log-rotate --type=merge -p '{
  "spec": {
    "schedule": "30 2 * * *",
    "timeZone": "Europe/Rome",
    "startingDeadlineSeconds": 120,
    "successfulJobsHistoryLimit": 2,
    "failedJobsHistoryLimit": 4
  }
}'
# 5. delete every Job owned by the CronJob (manual ones from --from=cronjob too)
kubectl -n $NS get jobs -o json \
  | jq -r '.items[] | select(any(.metadata.ownerReferences[]?; .kind == "CronJob" and .name == "log-rotate")) | .metadata.name' \
  | xargs -r kubectl -n $NS delete job
kubectl -n $NS get cronjob log-rotate
