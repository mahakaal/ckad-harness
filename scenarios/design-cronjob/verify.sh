#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin

expect 15 "Schedule is */30 * * * *" "*/30 * * * *" jp cron-work cronjob/report .spec.schedule
expect 15 "concurrencyPolicy Forbid" Forbid jp cron-work cronjob/report .spec.concurrencyPolicy
expect 10 "3 successful / 1 failed history" "3/1" jp cron-work cronjob/report '.spec.successfulJobsHistoryLimit}/{.spec.failedJobsHistoryLimit'
expect 10 "restartPolicy OnFailure" OnFailure jp cron-work cronjob/report .spec.jobTemplate.spec.template.spec.restartPolicy
expect 10 "Container report runs busybox:1.36 date" "report busybox:1.36 date" jp cron-work cronjob/report '.spec.jobTemplate.spec.template.spec.containers[0].name} {.spec.jobTemplate.spec.template.spec.containers[0].image} {.spec.jobTemplate.spec.template.spec.containers[0].command[0]'
expect 20 "report-now was created from the CronJob" "CronJob/report" jp cron-work job/report-now '.metadata.ownerReferences[0].kind}/{.metadata.ownerReferences[0].name'
expect 20 "report-now completed" 1 jp cron-work job/report-now .status.succeeded

finish
