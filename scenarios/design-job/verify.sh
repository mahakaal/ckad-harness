#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin

check  10 "Job checksum exists"            kubectl -n batch-work get job checksum
expect 15 "completions is 4"           4   jp batch-work job/checksum .spec.completions
expect 15 "parallelism is 2"           2   jp batch-work job/checksum .spec.parallelism
expect 10 "backoffLimit is 2"          2   jp batch-work job/checksum .spec.backoffLimit
expect 10 "activeDeadlineSeconds is 120" 120 jp batch-work job/checksum .spec.activeDeadlineSeconds
expect 10 "container worker uses busybox:1.36" "worker busybox:1.36" jp batch-work job/checksum '.spec.template.spec.containers[0].name} {.spec.template.spec.containers[0].image'
expect 30 "Job succeeded 4 times"      4   jp batch-work job/checksum .status.succeeded

finish
