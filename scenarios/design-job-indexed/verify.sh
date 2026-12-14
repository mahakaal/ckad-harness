#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin

NS=design-job-indexed
expect 20 "completionMode is Indexed" Indexed jp $NS job/shard-processor .spec.completionMode
expect 15 "completions 3, parallelism 3, backoffLimit 2" "3 3 2" jp $NS job/shard-processor '.spec.completions} {.spec.parallelism} {.spec.backoffLimit'
expect 10 "container worker uses busybox:1.36" "worker busybox:1.36" jp $NS job/shard-processor '.spec.template.spec.containers[0].name} {.spec.template.spec.containers[0].image'
expect 25 "Job completed with 3 succeeded pods" "3 0-2" jp $NS job/shard-processor '.status.succeeded} {.status.completedIndexes'
check_sh 30 "Every pod prints 'processing shard <its index>'" '
  for i in 0 1 2; do
    pod=$(kubectl -n design-job-indexed get pods -l job-name=shard-processor,batch.kubernetes.io/job-completion-index=$i -o json \
      | jq -r "[.items[] | select(.status.phase == \"Succeeded\")][0].metadata.name // empty")
    [ -n "$pod" ] || { echo "no succeeded pod for index $i"; exit 1; }
    kubectl -n design-job-indexed logs "$pod" | grep -qx "processing shard $i" || { echo "pod $pod does not print processing shard $i"; exit 1; }
  done'

finish
